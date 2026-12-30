//! Finding an existing value or a constant equal to an instruction. Nothing is ever added to a block here, except by
//! [`emit`].
use crate::{alias, bits, bits::Bits, fold};
use zeus_ir::*;

/// Where facts on operands come from.
pub trait Know {
    fn bits(&self, ctx: &Ctx, f: &Func, v: Val) -> Bits;
}

/// Looks at the operands each time.
pub struct OnDemand;
impl Know for OnDemand {
    fn bits(&self, ctx: &Ctx, f: &Func, v: Val) -> Bits {
        bits::known_to(ctx, f, v, 4)
    }
}

/// An existing value or a constant equal to this instruction (which need not be in a block).
pub fn simplify(ctx: &Ctx, f: &mut Func, i: Inst) -> Option<Val> {
    fold::inst(ctx, f, &i).or_else(|| simplify_with(ctx, f, &OnDemand, &i))
}

/// The value of an instruction: simplified, or put right before `at`.
pub fn emit(ctx: &Ctx, f: &mut Func, at: Val, i: Inst) -> Val {
    match simplify(ctx, f, i) {
        Some(v) => v,
        None => f.insert_before(at, i),
    }
}

// ---- small matchers shared by the combiner ----

#[inline]
pub fn is_op(f: &Func, v: Val, op: Op) -> Option<Inst> {
    let i = f.inst(v);
    (i.op == op).then_some(*i)
}
/// `x ^ -1`: x.
pub fn as_not(f: &Func, v: Val) -> Option<Val> {
    let i = is_op(f, v, Op::Xor)?;
    (fold::splat(f, i.vb())? == fold::mask(i.ty.scalar().bits())).then_some(i.va())
}
/// `0 - x`: x.
pub fn as_neg(f: &Func, v: Val) -> Option<Val> {
    let i = is_op(f, v, Op::Sub)?;
    (fold::splat(f, i.va())? == 0).then_some(i.vb())
}
/// The intrinsic and its arguments.
pub fn as_intrin(f: &Func, v: Val) -> Option<(Intrinsic, &[Val])> {
    let i = f.inst(v);
    (i.op == Op::Intrin).then(|| (Intrinsic::from(i.sub), f.args(v)))
}
pub fn intrin_is(f: &Func, v: Val, n: Intrinsic) -> bool {
    let i = f.inst(v);
    i.op == Op::Intrin && i.sub == n as u16
}
#[inline]
pub fn is_const(f: &Func, v: Val) -> bool {
    f.op(v).is_const()
}
/// A constant that is a number (no address, not undefined).
pub fn is_num(f: &Func, v: Val) -> bool {
    matches!(f.op(v), Op::IConst | Op::FConst | Op::WConst | Op::Zero)
}

/// Undefined in every lane, or poison.
fn is_undef(f: &Func, v: Val) -> bool {
    matches!(f.op(v), Op::Undef | Op::Poison)
}

pub fn simplify_with<K: Know>(ctx: &Ctx, f: &mut Func, k: &K, i: &Inst) -> Option<Val> {
    if fold::too_wide(f, i) {
        return None;
    }
    use Op::*;
    match i.op {
        op if op.is_int_bin() => int_bin(ctx, f, k, i),
        op if op.is_float_bin() => float_bin(f, i),
        FNeg => is_op(f, i.va(), FNeg).map(|n| n.va()),
        ICmp => {
            if let Some(r) = icmp(ctx, f, k, i.ipred(), i.va(), i.vb()) {
                return Some(fold::int(f, i.ty, r as u128));
            }
            let (a, b) = (i.va(), i.vb());
            if f.ty(a).scalar() == Ty::I1
                && let Some(c) = fold::splat(f, b)
            {
                match (i.ipred(), c) {
                    (IPred::Ne, 0) | (IPred::Eq, 1) | (IPred::Ugt, 0) | (IPred::Slt, 0) => return Some(a),
                    _ => {}
                }
            }
            None
        }
        FCmp => fcmp(f, i),
        Select => select(ctx, f, k, i),
        Freeze => bits::not_poison(ctx, f, i.va(), 4).then(|| i.va()),
        op if op.is_cast() => cast(ctx, f, k, i),
        Gep => {
            if i.vb().is_none() && i.disp() == 0 {
                return Some(i.va());
            }
            if is_undef(f, i.va()) {
                return Some(f.poison(i.ty));
            }
            None
        }
        Phi => {
            let mut same = Val::NONE;
            for (o, _) in f.phi_pairs_of(i) {
                if f.op(o) == Poison || o == same {
                    continue;
                }
                if same.is_some() {
                    return None;
                }
                same = o;
            }
            // Another instruction would have to dominate the phi, which is not known here.
            if same.is_none() {
                return Some(f.poison(i.ty));
            }
            f.op(same).is_global().then_some(same)
        }
        ExtractValue => extract_value(f, i),
        InsertValue => {
            if f.op(i.vb()) == Undef && f.op(i.va()) != Poison || f.op(i.vb()) == Poison {
                return Some(i.va());
            }
            let e = is_op(f, i.vb(), ExtractValue)?;
            (e.a == i.a && e.b == i.c).then(|| i.va())
        }
        ExtractElt => extract_elt(ctx, f, i),
        InsertElt => {
            if f.op(i.vb()) == Poison {
                return Some(i.va());
            }
            if let Some(n) = f.as_iconst(i.vc())
                && n >= i.ty.lanes() as u64
            {
                return Some(f.poison(i.ty));
            }
            let e = is_op(f, i.vb(), ExtractElt)?;
            (e.a == i.a && e.b == i.c).then(|| i.va())
        }
        Shuffle => shuffle(f, i),
        Intrin => intrin(ctx, f, k, i),
        _ => None,
    }
}

fn int_bin<K: Know>(ctx: &Ctx, f: &mut Func, k: &K, i: &Inst) -> Option<Val> {
    use Op::*;
    let (a, b) = (i.va(), i.vb());
    let w = i.ty.scalar().bits();
    let ones = fold::mask(w);
    if f.op(a) == Poison || f.op(b) == Poison {
        return Some(f.poison(i.ty));
    }
    let ca = fold::splat(f, a);
    let cb = fold::splat(f, b);
    // (x op y): its operands, when `v` is that operation.
    let pair = |f: &Func, v: Val, op: Op| is_op(f, v, op).map(|i| (i.va(), i.vb()));
    match i.op {
        Add => {
            if cb == Some(0) {
                return Some(a);
            }
            if ca == Some(0) {
                return Some(b);
            }
            if as_neg(f, a) == Some(b) || as_neg(f, b) == Some(a) {
                return Some(f.zero(i.ty));
            }
            if as_not(f, a) == Some(b) || as_not(f, b) == Some(a) {
                return Some(fold::all_ones(f, i.ty));
            }
            for (x, y) in [(a, b), (b, a)] {
                if let Some((p, q)) = pair(f, x, Sub)
                    && q == y
                {
                    return Some(p);
                }
            }
        }
        Sub => {
            if cb == Some(0) {
                return Some(a);
            }
            if a == b {
                return Some(f.zero(i.ty));
            }
            if let Some((p, q)) = pair(f, a, Add) {
                if q == b {
                    return Some(p);
                }
                if p == b {
                    return Some(q);
                }
            }
            if let Some((p, q)) = pair(f, b, Sub)
                && p == a
            {
                return Some(q);
            }
            if i.flags.has(Fl::NUW) && ca == Some(0) {
                return Some(f.zero(i.ty));
            }
        }
        Mul => {
            if cb == Some(1) {
                return Some(a);
            }
            if ca == Some(1) {
                return Some(b);
            }
            if cb == Some(0) || ca == Some(0) {
                return Some(f.zero(i.ty));
            }
            for (x, y) in [(a, b), (b, a)] {
                let d = *f.inst(x);
                if matches!(d.op, UDiv | SDiv) && d.flags.has(Fl::EXACT) && d.vb() == y {
                    return Some(d.va());
                }
            }
        }
        UDiv | SDiv | URem | SRem => {
            let rem = matches!(i.op, URem | SRem);
            if cb == Some(0) {
                return Some(f.poison(i.ty));
            }
            if cb == Some(1) || w == 1 {
                return Some(if rem { f.zero(i.ty) } else { a });
            }
            if ca == Some(0) {
                return Some(f.zero(i.ty));
            }
            if a == b {
                return Some(if rem { f.zero(i.ty) } else { fold::int(f, i.ty, 1) });
            }
            let signed = matches!(i.op, SDiv | SRem);
            if let Some(m) = is_op(f, a, Mul)
                && m.flags.has(if signed { Fl::NSW } else { Fl::NUW })
                && (m.va() == b || m.vb() == b)
            {
                return Some(if rem {
                    f.zero(i.ty)
                } else if m.va() == b {
                    m.vb()
                } else {
                    m.va()
                });
            }
            if rem
                && let Some((_, q)) = pair(f, a, i.op)
                && q == b
            {
                return Some(a);
            }
            if bits::width(i.ty).is_some() {
                let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
                let small = if signed {
                    x.nonneg() && y.nonneg() && x.hi < y.lo
                        || y.slo > 0 && x.slo > -y.slo && x.shi < y.slo
                } else {
                    x.hi < y.lo
                };
                if small {
                    return Some(if rem { a } else { f.zero(i.ty) });
                }
            }
        }
        Shl | LShr | AShr => {
            if cb == Some(0) {
                return Some(a);
            }
            if ca == Some(0) {
                return Some(f.zero(i.ty));
            }
            if cb.is_some_and(|c| c >= w as u128) {
                return Some(f.poison(i.ty));
            }
            if i.op == AShr && ca == Some(ones) {
                return Some(a);
            }
            let d = *f.inst(a);
            if i.op == Shl && matches!(d.op, LShr | AShr) && d.flags.has(Fl::EXACT) && d.vb() == b
                || i.op == LShr && d.op == Shl && d.flags.has(Fl::NUW) && d.vb() == b
                || i.op == AShr && d.op == Shl && d.flags.has(Fl::NSW) && d.vb() == b
            {
                return Some(d.va());
            }
            if bits::width(i.ty).is_some() {
                let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
                if y.lo >= w as u64 {
                    return Some(f.poison(i.ty));
                }
                if i.op == LShr && x.hi >> y.lo == 0 {
                    return Some(f.zero(i.ty));
                }
                if i.op == Shl && x.trailing_zeros() as u64 + y.lo >= w as u64 {
                    return Some(f.zero(i.ty));
                }
                if i.op == AShr && x.slo >= -1 && x.shi <= 0 {
                    return Some(a);
                }
            }
        }
        And => {
            if a == b || cb == Some(ones) {
                return Some(a);
            }
            if ca == Some(ones) {
                return Some(b);
            }
            if cb == Some(0) || ca == Some(0) {
                return Some(f.zero(i.ty));
            }
            if is_undef(f, a) || is_undef(f, b) {
                return Some(f.zero(i.ty));
            }
            if as_not(f, a) == Some(b) || as_not(f, b) == Some(a) {
                return Some(f.zero(i.ty));
            }
            for (x, y) in [(a, b), (b, a)] {
                if let Some((p, q)) = pair(f, x, Or)
                    && (p == y || q == y)
                {
                    return Some(y);
                }
                if let Some((p, q)) = pair(f, x, And)
                    && (p == y || q == y)
                {
                    return Some(x);
                }
            }
            if bits::width(i.ty).is_some() {
                let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
                // Nothing a mask clears was set.
                let all = ones as u64;
                if (x.zero | y.zero) & all == all {
                    return Some(f.zero(i.ty));
                }
                if (x.zero | y.one) & all == all {
                    return Some(a);
                }
                if (y.zero | x.one) & all == all {
                    return Some(b);
                }
            }
        }
        Or => {
            if a == b || cb == Some(0) {
                return Some(a);
            }
            if ca == Some(0) {
                return Some(b);
            }
            if cb == Some(ones) || ca == Some(ones) {
                return Some(fold::all_ones(f, i.ty));
            }
            if is_undef(f, a) || is_undef(f, b) {
                return Some(fold::all_ones(f, i.ty));
            }
            if as_not(f, a) == Some(b) || as_not(f, b) == Some(a) {
                return Some(fold::all_ones(f, i.ty));
            }
            for (x, y) in [(a, b), (b, a)] {
                if let Some((p, q)) = pair(f, x, And)
                    && (p == y || q == y)
                {
                    return Some(y);
                }
                if let Some((p, q)) = pair(f, x, Or)
                    && (p == y || q == y)
                {
                    return Some(x);
                }
            }
            if bits::width(i.ty).is_some() {
                let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
                let all = ones as u64;
                if (x.one | y.one) & all == all {
                    return Some(fold::all_ones(f, i.ty));
                }
                if (y.zero | x.one) & all == all {
                    return Some(a);
                }
                if (x.zero | y.one) & all == all {
                    return Some(b);
                }
            }
        }
        _ => {
            if a == b {
                return Some(f.zero(i.ty));
            }
            if cb == Some(0) {
                return Some(a);
            }
            if ca == Some(0) {
                return Some(b);
            }
            for (x, y) in [(a, b), (b, a)] {
                if let Some((p, q)) = pair(f, x, Xor) {
                    if p == y {
                        return Some(q);
                    }
                    if q == y {
                        return Some(p);
                    }
                }
            }
        }
    }
    if matches!(i.op, Add | Sub | Xor) && (is_undef(f, a) || is_undef(f, b)) {
        return Some(f.undef(i.ty));
    }
    if i.op == Mul && (is_undef(f, a) || is_undef(f, b)) {
        return Some(f.zero(i.ty));
    }
    if let Some(w) = bits::width(i.ty) {
        // Every bit known.
        let r = bits::transfer(ctx, f, i, |v| k.bits(ctx, f, v));
        if let Some(c) = r.is_const() {
            let _ = w;
            return Some(fold::int(f, i.ty, c as u128));
        }
    }
    None
}

/// Cannot be -0.0.
pub fn not_neg_zero(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::UiToFp | Op::SiToFp => true,
        // A square.
        Op::FMul => i.a == i.b,
        Op::FAdd => i.flags.has(Fl::NSZ) || fold::as_f64(f, i.vb()).is_some_and(|c| c.to_bits() != 1 << 63),
        Op::Intrin => Intrinsic::from(i.sub) == Intrinsic::Fabs,
        _ => fold::as_f64(f, v).is_some_and(|c| c.to_bits() != 1 << 63),
    }
}

fn float_bin(f: &mut Func, i: &Inst) -> Option<Val> {
    use Op::*;
    let (a, b) = (i.va(), i.vb());
    if f.op(a) == Poison || f.op(b) == Poison {
        return Some(f.poison(i.ty));
    }
    let (ca, cb) = (fold::as_f64(f, a), fold::as_f64(f, b));
    if ca.is_some_and(f64::is_nan) {
        return Some(a);
    }
    if cb.is_some_and(f64::is_nan) {
        return Some(b);
    }
    let nsz = i.flags.has(Fl::NSZ);
    let nnan = i.flags.has(Fl::NNAN);
    let neg0 = |c: Option<f64>| c.is_some_and(|c| c == 0.0 && c.is_sign_negative());
    let pos0 = |c: Option<f64>| c.is_some_and(|c| c == 0.0 && c.is_sign_positive());
    match i.op {
        FAdd => {
            if neg0(cb) || pos0(cb) && (nsz || not_neg_zero(f, a)) {
                return Some(a);
            }
            if neg0(ca) || pos0(ca) && (nsz || not_neg_zero(f, b)) {
                return Some(b);
            }
            if nnan && (is_op(f, a, FNeg).is_some_and(|n| n.va() == b) || is_op(f, b, FNeg).is_some_and(|n| n.va() == a)) {
                return Some(f.zero(i.ty));
            }
            if nsz && i.flags.has(Fl::REASSOC) {
                for (x, y) in [(a, b), (b, a)] {
                    if let Some(s) = is_op(f, x, FSub)
                        && s.vb() == y
                    {
                        return Some(s.va());
                    }
                }
            }
        }
        FSub => {
            if pos0(cb) || neg0(cb) && (nsz || not_neg_zero(f, a)) {
                return Some(a);
            }
            if nnan && a == b {
                return Some(f.zero(i.ty));
            }
        }
        FMul => {
            if cb == Some(1.0) {
                return Some(a);
            }
            if ca == Some(1.0) {
                return Some(b);
            }
            if nnan && nsz && (cb == Some(0.0) || ca == Some(0.0)) {
                return Some(f.zero(i.ty));
            }
        }
        FDiv => {
            if cb == Some(1.0) {
                return Some(a);
            }
            if nnan && a == b {
                return Some(fold::float(f, i.ty, 1.0));
            }
            if nnan && nsz && ca == Some(0.0) {
                return Some(f.zero(i.ty));
            }
        }
        _ => {}
    }
    None
}

/// The result of an integer comparison, when it is always the same.
pub fn icmp<K: Know>(ctx: &Ctx, f: &Func, k: &K, p: IPred, a: Val, b: Val) -> Option<bool> {
    use IPred::*;
    if a == b {
        return Some(matches!(p, Eq | Uge | Ule | Sge | Sle));
    }
    let t = f.ty(a);
    if let Some(w) = bits::width(t) {
        let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
        if let Some(r) = x.compare(p, &y) {
            return Some(r);
        }
        let _ = w;
    } else if t.scalar().is_int()
        && let Some(c) = fold::splat(f, b)
    {
        // Wide numbers: against the first and the last one.
        let m = fold::mask(t.scalar().bits());
        let min = m ^ m >> 1;
        match p {
            Ule if c == m => return Some(true),
            Ugt if c == m => return Some(false),
            Uge if c == 0 => return Some(true),
            Ult if c == 0 => return Some(false),
            Sle if c == min - 1 => return Some(true),
            Sgt if c == min - 1 => return Some(false),
            Sge if c == min => return Some(true),
            Slt if c == min => return Some(false),
            _ => {}
        }
    }
    if t.is_ptr()
        && let Some(r) = icmp_ptr(ctx, f, p, a, b)
    {
        return Some(r);
    }
    // One operand is made from the other.
    for (x, y, p) in [(a, b, p), (b, a, p.swapped())] {
        // x pred y, x being computed from y.
        let i = *f.inst(x);
        let uses = |v: Val| v == y;
        let below = match i.op {
            Op::And => uses(i.va()) || uses(i.vb()),
            Op::LShr | Op::UDiv => uses(i.va()),
            Op::URem => uses(i.va()),
            Op::Sub => uses(i.va()) && i.flags.has(Fl::NUW),
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::UMin => f.extra_vals(i.a, 2).contains(&y),
                Intrinsic::USubSat => f.extra_vals(i.a, 1)[0] == y,
                _ => false,
            },
            _ => false,
        };
        if below {
            match p {
                Ule => return Some(true),
                Ugt => return Some(false),
                _ => {}
            }
        }
        if i.op == Op::URem && uses(i.vb()) {
            match p {
                Ult | Ule | Ne => return Some(true),
                Uge | Ugt | Eq => return Some(false),
                _ => {}
            }
        }
        let above = match i.op {
            Op::Or => uses(i.va()) || uses(i.vb()),
            Op::Add => (uses(i.va()) || uses(i.vb())) && i.flags.has(Fl::NUW),
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::UMax => f.extra_vals(i.a, 2).contains(&y),
                Intrinsic::UAddSat => f.extra_vals(i.a, 2).contains(&y),
                _ => false,
            },
            _ => false,
        };
        if above {
            match p {
                Uge => return Some(true),
                Ult => return Some(false),
                _ => {}
            }
        }
        if i.op == Op::Intrin {
            let n = Intrinsic::from(i.sub);
            if matches!(n, Intrinsic::SMin | Intrinsic::SMax) && f.extra_vals(i.a, 2).contains(&y) {
                match (n, p) {
                    (Intrinsic::SMin, Sle) | (Intrinsic::SMax, Sge) => return Some(true),
                    (Intrinsic::SMin, Sgt) | (Intrinsic::SMax, Slt) => return Some(false),
                    _ => {}
                }
            }
        }
        // x = y + c without signed overflow, c of known sign.
        if i.op == Op::Add && i.flags.has(Fl::NSW) && uses(i.va()) && bits::width(t).is_some() {
            let c = k.bits(ctx, f, i.vb());
            match p {
                Sgt | Ne if c.slo > 0 => return Some(true),
                Sge if c.slo >= 0 => return Some(true),
                Slt if c.slo >= 0 => return Some(false),
                Sle | Eq if c.slo > 0 => return Some(false),
                Slt | Ne if c.shi < 0 => return Some(true),
                Sge | Eq if c.shi < 0 => return Some(false),
                Sle if c.shi <= 0 => return Some(true),
                Sgt if c.shi <= 0 => return Some(false),
                _ => {}
            }
        }
        // x = y + c, c never 0, or x = y ^ c.
        if matches!(p, Eq | Ne)
            && matches!(i.op, Op::Add | Op::Xor)
            && bits::width(t).is_some()
            && (uses(i.va()) && k.bits(ctx, f, i.vb()).nonzero() || uses(i.vb()) && k.bits(ctx, f, i.va()).nonzero())
        {
            return Some(p == Ne);
        }
    }
    None
}

/// Same object: compares the offsets. Distinct objects: never equal.
fn icmp_ptr(ctx: &Ctx, f: &Func, p: IPred, a: Val, b: Val) -> Option<bool> {
    let base = |mut v: Val| {
        let mut off = 0i64;
        let mut inbounds = true;
        for _ in 0..8 {
            let i = f.inst(v);
            if i.op != Op::Gep || i.vb().is_some() {
                break;
            }
            off = off.wrapping_add(i.disp() as i64);
            inbounds &= i.flags.has(Fl::INBOUNDS);
            v = i.va();
        }
        (v, off, inbounds)
    };
    let ((x, dx, ix), (y, dy, iy)) = (base(a), base(b));
    let (ox, oy) = (*f.inst(x), *f.inst(y));
    let eq = matches!(p, IPred::Eq | IPred::Ne);
    let same = x == y || ox.op == Op::SymAddr && oy.op == Op::SymAddr && ox.a == oy.a;
    if same {
        let (dx, dy) = if x == y { (dx, dy) } else { (dx + ox.sym_off(), dy + oy.sym_off()) };
        if eq {
            return Some((dx == dy) == (p == IPred::Eq));
        }
        let global = ox.op == Op::SymAddr;
        // Inside one object, addresses are ordered as offsets are.
        if ix && iy && (!p.is_signed()) && (!global || x == y) {
            return Some(IPred::eval(
                match p {
                    IPred::Ugt => IPred::Sgt,
                    IPred::Uge => IPred::Sge,
                    IPred::Ult => IPred::Slt,
                    _ => IPred::Sle,
                },
                dx as u64,
                dy as u64,
                64,
            ));
        }
        return None;
    }
    if !eq {
        return None;
    }
    // Offsets that stay inside each object, so that the end of one is not the start of the other.
    let room = |v: Val, i: &Inst, d: i64| match i.op {
        Op::Alloca if !i.flags.has(Fl::DYNAMIC) => d >= 0 && (d as u64) < i.a as u64,
        Op::SymAddr => {
            let d = d + i.sym_off();
            let Some(s) = ctx.syms.get(i.a as usize) else { return false };
            let own = !s.unnamed_addr && !s.linkage.is_interposable() && s.linkage != Linkage::AvailableExternally;
            own && match s.kind {
                SymKind::Data { size, init, .. } => init != Init::Extern && d >= 0 && (d as u64) < size,
                SymKind::Func { .. } => d == 0 && !s.is_decl(),
                _ => false,
            }
        }
        Op::Call => alias::is_alloc(ctx, f, v) && d == 0 && false,
        _ => false,
    };
    if room(x, &ox, dx) && room(y, &oy, dy) {
        return Some(p == IPred::Ne);
    }
    None
}

/// Never a NaN.
pub fn not_nan(f: &Func, v: Val, depth: u32) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::SiToFp | Op::UiToFp => true,
        Op::FConst => fold::as_f64(f, v).is_some_and(|c| !c.is_nan()),
        Op::Zero => true,
        Op::FAdd | Op::FSub | Op::FMul | Op::FDiv => i.flags.has(Fl::NNAN),
        Op::FNeg | Op::FpExt if depth > 0 => not_nan(f, i.va(), depth - 1),
        Op::Intrin if depth > 0 => {
            i.flags.has(Fl::NNAN)
                || match Intrinsic::from(i.sub) {
                    Intrinsic::Fabs | Intrinsic::Floor | Intrinsic::Ceil | Intrinsic::TruncF | Intrinsic::Rint => {
                        not_nan(f, f.args(v)[0], depth - 1)
                    }
                    _ => false,
                }
        }
        _ => false,
    }
}

fn fcmp(f: &mut Func, i: &Inst) -> Option<Val> {
    use FPred::*;
    let (a, b, p) = (i.va(), i.vb(), i.fpred());
    let yes = |f: &mut Func, r: bool| Some(fold::int(f, i.ty, r as u128));
    if p == False || p == True {
        return yes(f, p == True);
    }
    if f.op(a) == Op::Poison || f.op(b) == Op::Poison {
        return Some(f.poison(i.ty));
    }
    let nan = |f: &Func, v: Val| fold::as_f64(f, v).is_some_and(f64::is_nan);
    if nan(f, a) || nan(f, b) {
        return yes(f, p as u16 & 8 != 0);
    }
    if a == b {
        // Equal, or a NaN.
        let (eq, un) = (p as u16 & 1 != 0, p as u16 & 8 != 0);
        if eq == un {
            return yes(f, eq);
        }
        if i.flags.has(Fl::NNAN) || not_nan(f, a, 2) {
            return yes(f, eq);
        }
    }
    if matches!(p, Ord | Uno) && (i.flags.has(Fl::NNAN) || not_nan(f, a, 2) && not_nan(f, b, 2)) {
        return yes(f, p == Ord);
    }
    None
}

fn select<K: Know>(ctx: &Ctx, f: &mut Func, k: &K, i: &Inst) -> Option<Val> {
    let (c, t, e) = (i.va(), i.vb(), i.vc());
    if t == e {
        return Some(t);
    }
    if f.op(t) == Op::Poison {
        return Some(e);
    }
    if f.op(e) == Op::Poison {
        return Some(t);
    }
    if f.op(t) == Op::Undef && bits::not_poison(ctx, f, e, 2) {
        return Some(e);
    }
    if f.op(e) == Op::Undef && bits::not_poison(ctx, f, t, 2) {
        return Some(t);
    }
    if f.ty(c) == Ty::I1 && !i.ty.is_vec() {
        if i.ty == Ty::I1 {
            let (ct, ce) = (f.as_iconst(t), f.as_iconst(e));
            if ct == Some(1) && ce == Some(0) {
                return Some(c);
            }
            if ce == Some(0) && t == c || ct == Some(1) && e == c {
                return Some(c);
            }
        }
        let b = k.bits(ctx, f, c);
        if let Some(x) = b.is_const() {
            return Some(if x != 0 { t } else { e });
        }
    }
    let q = *f.inst(c);
    if q.op == Op::ICmp && matches!(q.ipred(), IPred::Eq | IPred::Ne) {
        let (eq, ne) = if q.ipred() == IPred::Eq { (t, e) } else { (e, t) };
        // x == y ? x : y is y, and x == y ? y : x is x.
        if eq == q.va() && ne == q.vb() || eq == q.vb() && ne == q.va() {
            // Equal pointers may come from different objects.
            if !f.ty(eq).scalar().is_ptr() || is_const(f, eq) || is_const(f, ne) {
                return Some(ne);
            }
        }
        // (x & m) == 0 ? x : x & ~m, and the like, are left to the combiner.
    }
    None
}

fn cast<K: Know>(ctx: &Ctx, f: &mut Func, k: &K, i: &Inst) -> Option<Val> {
    use Op::*;
    let a = i.va();
    let from = f.ty(a);
    if f.op(a) == Poison {
        return Some(f.poison(i.ty));
    }
    if f.op(a) == Undef {
        return Some(if matches!(i.op, Trunc | BitCast | PtrToInt | IntToPtr) { f.undef(i.ty) } else { f.zero(i.ty) });
    }
    if from == i.ty && matches!(i.op, BitCast | FpTrunc | FpExt | Trunc | ZExt | SExt) {
        return Some(a);
    }
    let d = *f.inst(a);
    let src = if d.op.is_cast() { f.ty(d.va()) } else { Ty::VOID };
    let back = src == i.ty
        && match (d.op, i.op) {
            (ZExt | SExt, Trunc) | (BitCast, BitCast) | (FpExt, FpTrunc) => true,
            (PtrToInt, IntToPtr) => from.scalar().bits() == 64,
            (IntToPtr, PtrToInt) => src.scalar().bits() == 64,
            (Trunc, ZExt) => d.flags.has(Fl::NUW),
            (Trunc, SExt) => d.flags.has(Fl::NSW),
            (SiToFp, FpToSi) | (UiToFp, FpToUi) => src.scalar().bits() <= mantissa(from.scalar()),
            _ => false,
        };
    if back {
        return Some(d.va());
    }
    if matches!(i.op, Trunc | ZExt | SExt)
        && bits::width(i.ty).is_some()
        && let Some(c) = bits::transfer(ctx, f, i, |v| k.bits(ctx, f, v)).is_const()
    {
        return Some(fold::int(f, i.ty, c as u128));
    }
    None
}

/// Integers of that many bits (sign apart) are exact in this float type.
pub fn mantissa(t: Ty) -> u32 {
    match t {
        Ty::F16 => 11,
        Ty::BF16 => 8,
        Ty::F32 => 24,
        Ty::F64 => 53,
        Ty::F80 => 64,
        _ => 113,
    }
}

/// Field of an aggregate being built.
fn extract_value(f: &Func, i: &Inst) -> Option<Val> {
    let mut a = i.va();
    for _ in 0..64 {
        let d = f.inst(a);
        if d.op != Op::InsertValue {
            return None;
        }
        if d.c == i.b {
            return Some(d.vb());
        }
        a = d.va();
        if f.op(a).is_const() && f.op(a) == Op::AggConst {
            return Some(f.extra_vals(f.inst(a).a, f.inst(a).b)[i.b as usize]);
        }
    }
    None
}

/// Lane `n` of a vector, when some value already holds it.
pub fn find_lane(ctx: &Ctx, f: &mut Func, mut v: Val, mut n: u32) -> Option<Val> {
    for _ in 0..32 {
        let d = *f.inst(v);
        match d.op {
            Op::InsertElt => {
                let k = f.as_iconst(d.vc())?;
                if k == n as u64 {
                    return Some(d.vb());
                }
                v = d.va();
            }
            Op::Shuffle => {
                let l = f.extra[(d.c + n) as usize];
                if l == u32::MAX {
                    return Some(f.poison(d.ty.scalar()));
                }
                let w = f.ty(d.va()).lanes();
                (v, n) = if l < w { (d.va(), l) } else { (d.vb(), l - w) };
            }
            op if op.is_const() => return fold::field(ctx, f, v, n),
            _ => return None,
        }
    }
    None
}

fn extract_elt(ctx: &Ctx, f: &mut Func, i: &Inst) -> Option<Val> {
    let Some(n) = f.as_iconst(i.vb()) else {
        let d = is_op(f, i.va(), Op::InsertElt)?;
        return (d.vc() == i.vb()).then(|| d.vb());
    };
    if n >= f.ty(i.va()).lanes() as u64 {
        return Some(f.poison(i.ty));
    }
    find_lane(ctx, f, i.va(), n as u32)
}

fn shuffle(f: &mut Func, i: &Inst) -> Option<Val> {
    let (a, b) = (i.va(), i.vb());
    let n = f.ty(a).lanes();
    let lanes = &f.extra[i.c as usize..][..i.ty.lanes() as usize];
    if lanes.iter().all(|&l| l == u32::MAX) {
        return Some(f.poison(i.ty));
    }
    if i.ty.lanes() == n {
        if lanes.iter().enumerate().all(|(k, &l)| l == k as u32 || l == u32::MAX) {
            return Some(a);
        }
        if lanes.iter().enumerate().all(|(k, &l)| l == k as u32 + n || l == u32::MAX) {
            return Some(b);
        }
        // A splat shuffled is itself.
        let d = *f.inst(a);
        if d.op == Op::Shuffle && lanes.iter().all(|&l| l < n || l == u32::MAX) {
            let s = &f.extra[d.c as usize..][..d.ty.lanes() as usize];
            if s[0] != u32::MAX && s.iter().all(|&l| l == s[0]) {
                return Some(a);
            }
        }
    }
    None
}

/// Known to be positive or zero (or a NaN).
pub fn float_nonneg(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::UiToFp => true,
        Op::Intrin => matches!(Intrinsic::from(i.sub), Intrinsic::Fabs | Intrinsic::Exp | Intrinsic::Exp2),
        _ => fold::as_f64(f, v).is_some_and(|c| c.is_sign_positive()),
    }
}

fn intrin<K: Know>(ctx: &Ctx, f: &mut Func, k: &K, i: &Inst) -> Option<Val> {
    use Intrinsic::*;
    let n = Intrinsic::from(i.sub);
    let arg = |f: &Func, k: usize| Val(f.extra[i.a as usize + k]);
    if i.b == 0 {
        return None;
    }
    let a = arg(f, 0);
    let b = if i.b > 1 { arg(f, 1) } else { Val::NONE };
    let w = bits::width(i.ty);
    match n {
        SMin | SMax | UMin | UMax => {
            if a == b {
                return Some(a);
            }
            // min(max(x, y), x) is x.
            let other = match n {
                SMin => SMax,
                SMax => SMin,
                UMin => UMax,
                _ => UMin,
            };
            for (x, y) in [(a, b), (b, a)] {
                if let Some((m, args)) = as_intrin(f, x)
                    && args.contains(&y)
                {
                    if m == n {
                        return Some(x);
                    }
                    if m == other {
                        return Some(y);
                    }
                }
            }
            let p = match n {
                SMin => IPred::Sle,
                SMax => IPred::Sge,
                UMin => IPred::Ule,
                _ => IPred::Uge,
            };
            if let Some(r) = icmp(ctx, f, k, p, a, b) {
                return Some(if r { a } else { b });
            }
            if let Some(r) = icmp(ctx, f, k, p, b, a) {
                return Some(if r { b } else { a });
            }
        }
        Abs => {
            w?;
            if k.bits(ctx, f, a).nonneg() {
                return Some(a);
            }
        }
        Bswap | BitReverse => {
            let (m, x) = as_intrin(f, a)?;
            if m == n {
                return Some(x[0]);
            }
        }
        Fshl | Fshr => {
            let c = fold::splat(f, arg(f, 2))?;
            if c % i.ty.scalar().bits() as u128 == 0 {
                return Some(if n == Fshl { a } else { b });
            }
        }
        USubSat => {
            if a == b {
                return Some(f.zero(i.ty));
            }
            if fold::splat(f, b) == Some(0) {
                return Some(a);
            }
            w?;
            if k.bits(ctx, f, a).hi <= k.bits(ctx, f, b).lo {
                return Some(f.zero(i.ty));
            }
        }
        UAddSat | SAddSat | SSubSat | UShlSat | SShlSat => {
            if fold::splat(f, b) == Some(0) {
                return Some(a);
            }
        }
        UCmp | SCmp => {
            if a == b {
                return Some(f.zero(i.ty));
            }
            let (lt, gt) = if n == UCmp { (IPred::Ult, IPred::Ugt) } else { (IPred::Slt, IPred::Sgt) };
            if icmp(ctx, f, k, lt, a, b) == Some(true) {
                return Some(fold::all_ones(f, i.ty));
            }
            if icmp(ctx, f, k, gt, a, b) == Some(true) {
                return Some(fold::int(f, i.ty, 1));
            }
        }
        Fabs => {
            if float_nonneg(f, a) && !intrin_is(f, a, Exp) && !intrin_is(f, a, Exp2) {
                return Some(a);
            }
        }
        Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven => {
            // Already an integer.
            if matches!(f.op(a), Op::SiToFp | Op::UiToFp) {
                return Some(a);
            }
            if let Some((Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven, _)) = as_intrin(f, a) {
                return Some(a);
            }
        }
        Copysign => {
            if a == b {
                return Some(a);
            }
        }
        MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum => {
            if a == b {
                return Some(a);
            }
        }
        Expect | LaunderInvariant | StripInvariant => return Some(a),
        PtrMask => {
            let (x, y) = (k.bits(ctx, f, a), k.bits(ctx, f, b));
            if x.zero | y.one == u64::MAX {
                return Some(a);
            }
        }
        Ctpop | Ctlz | Cttz => {
            w?;
            if let Some(c) = bits::transfer(ctx, f, i, |v| k.bits(ctx, f, v)).is_const() {
                return Some(fold::int(f, i.ty, c as u128));
            }
        }
        TypeTest => return Some(fold::int(f, i.ty, 1)),
        X86Pmovmskb128 | X86Movmskps | X86Movmskpd => {}
        _ => {}
    }
    None
}
