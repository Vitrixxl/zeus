//! Integer arithmetic, conversions, addresses.
use super::*;
use crate::simplify::{as_intrin, as_neg, as_not, is_const, is_num, is_op};

/// `v` as an operation with a numeric constant on the right: (x, constant).
pub(crate) fn with_const(f: &Func, v: Val, op: Op) -> Option<(Val, u128)> {
    let i = f.inst(v);
    if i.op != op {
        return None;
    }
    Some((i.va(), fold::splat(f, i.vb())?))
}

/// Add, or Or of values without common bits.
pub(crate) fn as_add(f: &Func, v: Val) -> Option<Inst> {
    let i = f.inst(v);
    (i.op == Op::Add || i.op == Op::Or && i.flags.has(Fl::DISJOINT)).then_some(*i)
}
/// `x + constant`.
pub(crate) fn as_add_const(f: &Func, v: Val) -> Option<(Val, u128, Fl)> {
    let i = as_add(f, v)?;
    // Without common bits, an addition wraps in no way.
    let fl = if i.op == Op::Or { Fl::NUW | Fl::NSW } else { i.flags };
    Some((i.va(), fold::splat(f, i.vb())?, fl))
}

/// Keeps the wrapping flags of `x + a + b` as `x + (a + b)`: right only when the constants add without wrapping and, for the
/// signed one, have the same sign.
fn sum_flags(x: Fl, y: Fl, a: u128, b: u128, w: u32) -> Fl {
    let both = Fl(x.0 & y.0);
    let (_, u, s) = fold::add_ov(a, b, w);
    let mut r = Fl(0);
    if both.has(Fl::NUW) && !u {
        r |= Fl::NUW;
    }
    if both.has(Fl::NSW) && !s && (fold::sx(a, w) < 0) == (fold::sx(b, w) < 0) {
        r |= Fl::NSW;
    }
    r
}

impl Cx<'_> {
    pub(super) fn int(&mut self, ty: Ty, v: u128) -> Val {
        fold::int(self.f, ty, v)
    }
    pub(super) fn bin(&mut self, op: Op, a: Val, b: Val) -> Val {
        let ty = self.f.ty(a);
        self.emit(Inst::bin(op, ty, a, b))
    }
    pub(super) fn bin_fl(&mut self, op: Op, a: Val, b: Val, fl: Fl) -> Val {
        let ty = self.f.ty(a);
        self.emit(Inst::bin(op, ty, a, b).with(fl))
    }
    pub(super) fn un(&mut self, op: Op, ty: Ty, a: Val) -> Val {
        self.emit(Inst::un(op, ty, a))
    }
    pub(super) fn not(&mut self, a: Val) -> Val {
        let ty = self.f.ty(a);
        let ones = fold::all_ones(self.f, ty);
        self.bin(Op::Xor, a, ones)
    }
    pub(super) fn call(&mut self, n: Intrinsic, ty: Ty, args: &[Val]) -> Val {
        let i = self.intrin(n, ty, args);
        self.emit(i)
    }
    pub(super) fn intrin(&mut self, n: Intrinsic, ty: Ty, args: &[Val]) -> Inst {
        let a = self.f.add_extra_vals(args);
        Inst { sub: n as u16, ..Inst::new(Op::Intrin, ty, a, args.len() as u32, 0) }
    }

    /// Flags an addition, a subtraction or a multiplication deserves, from what is known of the operands.
    fn wrap_flags(&self, i: &Inst) -> Fl {
        let Some(w) = bits::width(i.ty) else { return i.flags };
        if i.flags.has(Fl::NUW | Fl::NSW) {
            return i.flags;
        }
        let (a, b) = (self.bits(i.va()), self.bits(i.vb()));
        let t = Bits::top(w);
        let mut fl = i.flags;
        let fits = |lo: i128, hi: i128| lo >= t.slo as i128 && hi <= t.shi as i128;
        match i.op {
            Op::Add => {
                if a.hi as u128 + b.hi as u128 <= t.hi as u128 {
                    fl |= Fl::NUW;
                }
                if fits(a.slo as i128 + b.slo as i128, a.shi as i128 + b.shi as i128) {
                    fl |= Fl::NSW;
                }
            }
            Op::Sub => {
                if a.lo >= b.hi {
                    fl |= Fl::NUW;
                }
                if fits(a.slo as i128 - b.shi as i128, a.shi as i128 - b.slo as i128) {
                    fl |= Fl::NSW;
                }
            }
            Op::Mul => {
                if a.hi as u128 * b.hi as u128 <= t.hi as u128 {
                    fl |= Fl::NUW;
                }
                let c = [
                    a.slo as i128 * b.slo as i128,
                    a.slo as i128 * b.shi as i128,
                    a.shi as i128 * b.slo as i128,
                    a.shi as i128 * b.shi as i128,
                ];
                if fits(*c.iter().min().unwrap(), *c.iter().max().unwrap()) {
                    fl |= Fl::NSW;
                }
            }
            Op::Shl => {
                if let Some(k) = b.is_const().filter(|&k| k < w as u64) {
                    if a.hi <= t.hi >> k {
                        fl |= Fl::NUW;
                    }
                    if a.slo >= t.slo >> k && a.shi <= t.shi >> k {
                        fl |= Fl::NSW;
                    }
                }
            }
            _ => {}
        }
        fl
    }

    pub(super) fn add(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        if ty.scalar() == Ty::I1 {
            return Some(To::Inst(Inst::bin(Op::Xor, ty, a, b)));
        }
        if let Some(k) = fold::splat(self.f, b) {
            if let Some((x, c, fl)) = as_add_const(self.f, a) {
                let s = self.int(ty, k.wrapping_add(c));
                return Some(To::Inst(Inst::bin(Op::Add, ty, x, s).with(sum_flags(i.flags, fl, k, c, w))));
            }
            let d = *self.f.inst(a);
            match d.op {
                // (c - x) + k
                Op::Sub => {
                    if let Some(c) = fold::splat(self.f, d.va()) {
                        let s = self.int(ty, k.wrapping_add(c));
                        return Some(To::Inst(Inst::bin(Op::Sub, ty, s, d.vb())));
                    }
                }
                Op::Xor => {
                    // ~x + k is (k - 1) - x.
                    if let Some(x) = as_not(self.f, a) {
                        let s = self.int(ty, k.wrapping_sub(1));
                        return Some(To::Inst(Inst::bin(Op::Sub, ty, s, x)));
                    }
                    // Flipping the sign bit and adding it are the same.
                    let sign = 1u128 << (w - 1);
                    if let Some((x, c)) = with_const(self.f, a, Op::Xor)
                        && c == sign
                    {
                        let s = self.int(ty, k ^ sign);
                        return Some(To::Inst(Inst::bin(Op::Add, ty, x, s)));
                    }
                    }
                // zext(x + c) + k with nuw: the constants meet in the wide type.
                Op::ZExt | Op::SExt if self.once(a) => {
                    let need = if d.op == Op::ZExt { Fl::NUW } else { Fl::NSW };
                    if let Some((x, c, fl)) = as_add_const(self.f, d.va())
                        && fl.has(need)
                        && self.once(d.va())
                    {
                        let fw = self.f.ty(x).scalar().bits();
                        let c = if d.op == Op::ZExt { c } else { fold::sx(c, fw) as u128 };
                        let x = self.un(d.op, ty, x);
                        let s = self.int(ty, k.wrapping_add(c));
                        return Some(To::Inst(Inst::bin(Op::Add, ty, x, s)));
                    }
                }
                _ => {}
            }
        }
        if a == b {
            let one = self.int(ty, 1);
            return Some(To::Inst(Inst::bin(Op::Shl, ty, a, one).with(i.flags)));
        }
        for (x, y) in [(a, b), (b, a)] {
            // x + (0 - z) is x - z.
            if let Some(z) = as_neg(self.f, y) {
                return Some(To::Inst(Inst::bin(Op::Sub, ty, x, z)));
            }
            // Constants go out: (p + c) + y is (p + y) + c.
            if let Some((p, c, fl)) = as_add_const(self.f, x)
                && !is_const(self.f, y)
                && self.once(x)
            {
                let both = Fl(fl.0 & i.flags.0);
                // Nothing wraps on the way when the sum does not in both readings, and c only makes it larger.
                let keep = if both.has(Fl::NUW | Fl::NSW) && fold::sx(c, w) >= 0 { Fl::NUW | Fl::NSW } else { Fl(both.0 & Fl::NUW.0) };
                // An index narrower than an address is worth more with its signed flag: its extension goes through it.
                if !(both.has(Fl::NSW) && !keep.has(Fl::NSW) && w == 32) {
                    let s = self.bin_fl(Op::Add, p, y, keep);
                    let c = self.int(ty, c);
                    return Some(To::Inst(Inst::bin(Op::Add, ty, s, c).with(keep)));
                }
            }
            // (c - p) + y is (y - p) + c.
            if let Some(d) = is_op(self.f, x, Op::Sub)
                && is_num(self.f, d.va())
                && !is_const(self.f, y)
                && self.once(x)
            {
                let s = self.bin(Op::Sub, y, d.vb());
                return Some(To::Inst(Inst::bin(Op::Add, ty, s, d.va())));
            }
            // p * c + p is p * (c + 1).
            if let Some((p, c)) = self.as_mul(x) {
                if p == y {
                    let c = self.int(ty, c.wrapping_add(1));
                    return Some(To::Inst(Inst::bin(Op::Mul, ty, p, c)));
                }
                if let Some((q, d)) = self.as_mul(y)
                    && p == q
                    && (self.once(x) || self.once(y))
                {
                    let c = self.int(ty, c.wrapping_add(d));
                    return Some(To::Inst(Inst::bin(Op::Mul, ty, p, c)));
                }
            }
            // x - x / c * c, written as x + x / c * -c.
            if let Some((q, c)) = self.as_mul(y)
                && let Some(d) = [Op::UDiv, Op::SDiv].into_iter().find_map(|o| is_op(self.f, q, o))
                && d.va() == x
                && let Some(k) = fold::splat(self.f, d.vb())
                && k == c.wrapping_neg() & fold::mask(w)
                && self.once(y)
            {
                let op = if d.op == Op::UDiv { Op::URem } else { Op::SRem };
                return Some(To::Inst(Inst::bin(op, ty, x, d.vb())));
            }
        }
        // (p * z) + (q * z) is (p + q) * z.
        if let Some(j) = self.factor(Op::Add, a, b) {
            return Some(To::Inst(j));
        }
        // (x & y) + (x | y) is x + y; (x ^ y) + (x & y) is x | y.
        for (x, y) in [(a, b), (b, a)] {
            let (p, q) = (*self.f.inst(x), *self.f.inst(y));
            let same = |p: &Inst, q: &Inst| (p.a, p.b) == (q.a, q.b) || (p.a, p.b) == (q.b, q.a);
            if p.op == Op::And && q.op == Op::Or && same(&p, &q) {
                return Some(To::Inst(Inst::bin(Op::Add, ty, p.va(), p.vb())));
            }
            if p.op == Op::And && q.op == Op::Xor && same(&p, &q) {
                return Some(To::Inst(Inst::bin(Op::Or, ty, p.va(), p.vb())));
            }
        }
        if bits::width(ty).is_some() {
            let (x, y) = (self.bits(a), self.bits(b));
            if (x.zero | y.zero) as u128 & fold::mask(w) == fold::mask(w) {
                return Some(To::Inst(Inst::bin(Op::Or, ty, a, b).with(Fl::DISJOINT)));
            }
        }
        self.reflag(i)
    }

    fn reflag(&self, i: &Inst) -> R {
        let fl = self.wrap_flags(i);
        (fl != i.flags).then_some(To::Inst(i.with(fl)))
    }

    /// `x * constant`, a shift being a multiplication.
    pub(super) fn as_mul(&self, v: Val) -> Option<(Val, u128)> {
        if let Some(r) = with_const(self.f, v, Op::Mul) {
            return Some(r);
        }
        let (x, k) = with_const(self.f, v, Op::Shl)?;
        (k < self.f.ty(v).scalar().bits() as u128).then(|| (x, 1 << k))
    }

    /// `(p * z) op (q * z)`, or the same with shifts and ands.
    fn factor(&mut self, op: Op, a: Val, b: Val) -> Option<Inst> {
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        if x.op != y.op || !self.once(a) || !self.once(b) || !matches!(x.op, Op::Mul | Op::Shl) {
            return None;
        }
        let (p, q, z) = if x.b == y.b {
            (x.va(), y.va(), x.vb())
        } else if x.op == Op::Mul && x.a == y.a {
            (x.vb(), y.vb(), x.va())
        } else if x.op == Op::Mul && x.a == y.b {
            (x.vb(), y.va(), x.va())
        } else if x.op == Op::Mul && x.b == y.a {
            (x.va(), y.vb(), x.vb())
        } else {
            return None;
        };
        let s = self.bin(op, p, q);
        Some(Inst::bin(x.op, x.ty, s, z))
    }

    pub(super) fn sub(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        if ty.scalar() == Ty::I1 {
            return Some(To::Inst(Inst::bin(Op::Xor, ty, a, b)));
        }
        if let Some(k) = fold::splat(self.f, b) {
            let n = self.int(ty, k.wrapping_neg());
            // k is not the smallest number: its opposite keeps the signed flag.
            let fl = if i.flags.has(Fl::NSW) && k != 1 << (w - 1) { Fl::NSW } else { Fl(0) };
            return Some(To::Inst(Inst::bin(Op::Add, ty, a, n).with(fl)));
        }
        let ca = fold::splat(self.f, a);
        if let Some(k) = ca {
            if let Some((x, c, _)) = as_add_const(self.f, b) {
                let s = self.int(ty, k.wrapping_sub(c));
                return Some(To::Inst(Inst::bin(Op::Sub, ty, s, x)));
            }
            if let Some(d) = is_op(self.f, b, Op::Sub)
                && let Some(c) = fold::splat(self.f, d.va())
            {
                let s = self.int(ty, k.wrapping_sub(c));
                return Some(To::Inst(Inst::bin(Op::Add, ty, d.vb(), s)));
            }
            if k == fold::mask(w) {
                return Some(To::Inst(Inst::bin(Op::Xor, ty, b, a)));
            }
            if let Some(x) = as_not(self.f, b) {
                let s = self.int(ty, k.wrapping_add(1));
                return Some(To::Inst(Inst::bin(Op::Add, ty, x, s)));
            }
            // Low mask minus something inside it.
            if bits::width(ty).is_some() && (k + 1).is_power_of_two() && self.bits(b).zero as u128 | k == fold::mask(w) {
                return Some(To::Inst(Inst::bin(Op::Xor, ty, b, a)));
            }
            if k == 0 {
                let d = *self.f.inst(b);
                // -(x - y) is y - x.
                if d.op == Op::Sub && self.once(b) {
                    return Some(To::Inst(Inst::bin(Op::Sub, ty, d.vb(), d.va())));
                }
                if let Some((x, c)) = self.as_mul(b)
                    && self.once(b)
                {
                    let c = self.int(ty, c.wrapping_neg());
                    return Some(To::Inst(Inst::bin(Op::Mul, ty, x, c)));
                }
                // -(zext i1) is a sign extension.
                if d.op == Op::ZExt && self.f.ty(d.va()).scalar() == Ty::I1 {
                    return Some(To::Inst(Inst::un(Op::SExt, ty, d.va())));
                }
                if d.op == Op::SExt && self.f.ty(d.va()).scalar() == Ty::I1 {
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, d.va())));
                }
                // -(x >> 31): the sign bit either way.
                if let Some((x, c)) = with_const(self.f, b, Op::AShr)
                    && c == w as u128 - 1
                {
                    return Some(To::Inst(Inst::bin(Op::LShr, ty, x, d.vb())));
                }
                if let Some((x, c)) = with_const(self.f, b, Op::LShr)
                    && c == w as u128 - 1
                {
                    return Some(To::Inst(Inst::bin(Op::AShr, ty, x, d.vb())));
                }
            }
        }
        // a - (0 - x) is a + x.
        if let Some(x) = as_neg(self.f, b) {
            return Some(To::Inst(Inst::bin(Op::Add, ty, a, x)));
        }
        // Constants go out.
        match (as_add_const(self.f, a), as_add_const(self.f, b)) {
            (Some((x, c, _)), Some((y, d, _))) => {
                let s = self.bin(Op::Sub, x, y);
                let k = self.int(ty, c.wrapping_sub(d));
                return Some(To::Inst(Inst::bin(Op::Add, ty, s, k)));
            }
            (Some((x, c, _)), None) if self.once(a) => {
                let s = self.bin(Op::Sub, x, b);
                let k = self.int(ty, c);
                return Some(To::Inst(Inst::bin(Op::Add, ty, s, k)));
            }
            (None, Some((y, d, _))) if self.once(b) => {
                let s = self.bin(Op::Sub, a, y);
                let k = self.int(ty, d.wrapping_neg());
                return Some(To::Inst(Inst::bin(Op::Add, ty, s, k)));
            }
            _ => {}
        }
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        // (x + z) - (y + z), in any order.
        if x.op == Op::Add && y.op == Op::Add {
            for (p, z) in [(x.va(), x.vb()), (x.vb(), x.va())] {
                for (q, t) in [(y.va(), y.vb()), (y.vb(), y.va())] {
                    if z == t {
                        return Some(To::Inst(Inst::bin(Op::Sub, ty, p, q)));
                    }
                }
            }
        }
        // a - (a + z) is -z.
        if y.op == Op::Add && (y.va() == a || y.vb() == a) {
            let z = if y.va() == a { y.vb() } else { y.va() };
            let zero = self.f.zero(ty);
            return Some(To::Inst(Inst::bin(Op::Sub, ty, zero, z)));
        }
        // (a - z) - a is -z.
        if x.op == Op::Sub && x.va() == b {
            let zero = self.f.zero(ty);
            return Some(To::Inst(Inst::bin(Op::Sub, ty, zero, x.vb())));
        }
        // ~x - ~y is y - x.
        if let (Some(p), Some(q)) = (as_not(self.f, a), as_not(self.f, b)) {
            return Some(To::Inst(Inst::bin(Op::Sub, ty, q, p)));
        }
        // a - (a & z) is a & ~z; (a | z) - z is a & ~z.
        if y.op == Op::And && (y.va() == a || y.vb() == a) && self.once(b) {
            let z = if y.va() == a { y.vb() } else { y.va() };
            let n = self.not(z);
            return Some(To::Inst(Inst::bin(Op::And, ty, a, n)));
        }
        if x.op == Op::Or && (x.va() == b || x.vb() == b) && self.once(a) {
            let z = if x.va() == b { x.vb() } else { x.va() };
            let n = self.not(b);
            return Some(To::Inst(Inst::bin(Op::And, ty, z, n)));
        }
        // (a | z) - (a & z) is a ^ z; (a | z) - (a ^ z) is a & z.
        let same = (x.a, x.b) == (y.a, y.b) || (x.a, x.b) == (y.b, y.a);
        if x.op == Op::Or && same {
            match y.op {
                Op::And => return Some(To::Inst(Inst::bin(Op::Xor, ty, x.va(), x.vb()))),
                Op::Xor => return Some(To::Inst(Inst::bin(Op::And, ty, x.va(), x.vb()))),
                _ => {}
            }
        }
        // x - x / k * k is x % k.
        if let Some((q, c)) = self.as_mul(b)
            && let Some(d) = [Op::UDiv, Op::SDiv].into_iter().find_map(|o| is_op(self.f, q, o))
            && d.va() == a
            && fold::splat(self.f, d.vb()) == Some(c)
        {
            let op = if d.op == Op::UDiv { Op::URem } else { Op::SRem };
            return Some(To::Inst(Inst::bin(op, ty, a, d.vb())));
        }
        if y.op == Op::Mul && self.once(b) {
            for (q, z) in [(y.va(), y.vb()), (y.vb(), y.va())] {
                if let Some(d) = [Op::UDiv, Op::SDiv].into_iter().find_map(|o| is_op(self.f, q, o))
                    && d.va() == a
                    && d.vb() == z
                {
                    let op = if d.op == Op::UDiv { Op::URem } else { Op::SRem };
                    return Some(To::Inst(Inst::bin(op, ty, a, z)));
                }
            }
        }
        // x * c - x, x - x * c, x * c - x * d.
        let (ma, mb) = (self.as_mul(a), self.as_mul(b));
        if let Some((p, c)) = ma
            && p == b
        {
            let c = self.int(ty, c.wrapping_sub(1));
            return Some(To::Inst(Inst::bin(Op::Mul, ty, p, c)));
        }
        if let Some((p, c)) = mb
            && p == a
        {
            let c = self.int(ty, 1u128.wrapping_sub(c));
            return Some(To::Inst(Inst::bin(Op::Mul, ty, p, c)));
        }
        if let (Some((p, c)), Some((q, d))) = (ma, mb)
            && p == q
        {
            let c = self.int(ty, c.wrapping_sub(d));
            return Some(To::Inst(Inst::bin(Op::Mul, ty, p, c)));
        }
        // a - x * c is a + x * -c, which can meet other additions. Not for shifts: they are cheaper.
        if let Some(j) = self.factor(Op::Sub, a, b) {
            return Some(To::Inst(j));
        }
        // Distance between two addresses in the same object.
        if x.op == Op::PtrToInt && y.op == Op::PtrToInt && ty == Ty::I64
            && let Some(d) = self.distance(x.va(), y.va())
        {
            return Some(To::Val(d));
        }
        // The other way round of an absolute value: (x ^ s) - s with s = x >> 31.
        if x.op == Op::Xor && y.op == Op::AShr && fold::splat(self.f, y.vb()) == Some(w as u128 - 1) {
            let v = y.va();
            if (x.va() == v && x.vb() == b || x.vb() == v && x.va() == b) && self.once(a) {
                let p = self.f.iconst(Ty::I1, i.flags.has(Fl::NSW) as u64);
                return Some(To::Inst(self.intrin(Intrinsic::Abs, ty, &[v, p])));
            }
        }
        // max(a, b) - b is a saturated subtraction.
        if let Some((n, args)) = as_intrin(self.f, a)
            && n == Intrinsic::UMax
            && self.once(a)
        {
            let o = if args[0] == b {
                Some(args[1])
            } else if args[1] == b {
                Some(args[0])
            } else {
                None
            };
            if let Some(o) = o {
                return Some(To::Inst(self.intrin(Intrinsic::USubSat, ty, &[o, b])));
            }
        }
        if let Some((n, args)) = as_intrin(self.f, b)
            && n == Intrinsic::UMin
            && self.once(b)
        {
            let o = if args[0] == a {
                Some(args[1])
            } else if args[1] == a {
                Some(args[0])
            } else {
                None
            };
            if let Some(o) = o {
                return Some(To::Inst(self.intrin(Intrinsic::USubSat, ty, &[a, o])));
            }
        }
        self.reflag(i)
    }

    /// `p - q` in bytes, when both are the same address plus something.
    fn distance(&mut self, p: Val, q: Val) -> Option<Val> {
        let strip = |f: &Func, v: Val| {
            let i = f.inst(v);
            if i.op == Op::Gep { (i.va(), i.vb(), i.sub, i.disp() as i64) } else { (v, Val::NONE, 0, 0) }
        };
        let (a, b) = (strip(self.f, p), strip(self.f, q));
        // One may be the base of the other.
        let ((x, y), rel) = if a.0 == b.0 {
            ((a, b), true)
        } else if a.0 == q {
            ((a, (q, Val::NONE, 0, 0)), true)
        } else if b.0 == p {
            (((p, Val::NONE, 0, 0), b), true)
        } else {
            ((a, b), false)
        };
        if !rel {
            return None;
        }
        let scaled = |cx: &mut Self, (_, i, s, _): (Val, Val, u16, i64)| {
            if i.is_none() {
                return None;
            }
            let k = cx.f.iconst(Ty::I64, s as u64);
            Some(cx.bin(Op::Mul, i, k))
        };
        if x.1.is_some() && y.1.is_some() && !(self.once(p) || self.once(q)) {
            return None;
        }
        let k = self.f.iconst(Ty::I64, x.3.wrapping_sub(y.3) as u64);
        let d = if x.2 == y.2 && x.1.is_some() && y.1.is_some() {
            let d = self.bin(Op::Sub, x.1, y.1);
            let s = self.f.iconst(Ty::I64, x.2 as u64);
            self.bin(Op::Mul, d, s)
        } else {
            match (scaled(self, x), scaled(self, y)) {
                (Some(m), Some(n)) => self.bin(Op::Sub, m, n),
                (Some(m), None) => m,
                (None, Some(n)) => {
                    let z = self.f.iconst(Ty::I64, 0);
                    self.bin(Op::Sub, z, n)
                }
                _ => return Some(k),
            }
        };
        Some(self.bin(Op::Add, d, k))
    }

    pub(super) fn mul(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        if ty.scalar() == Ty::I1 {
            return Some(To::Inst(Inst::bin(Op::And, ty, a, b)));
        }
        let flags = i.flags;
        if let Some(k) = fold::splat(self.f, b) {
            if k == fold::mask(w) {
                let z = self.f.zero(ty);
                return Some(To::Inst(Inst::bin(Op::Sub, ty, z, a).with(Fl(flags.0 & Fl::NSW.0))));
            }
            if k.is_power_of_two() {
                let n = k.trailing_zeros();
                let s = self.int(ty, n as u128);
                // The smallest number is a power of two only without sign.
                let fl = if n == w - 1 { Fl(flags.0 & Fl::NUW.0) } else { flags };
                return Some(To::Inst(Inst::bin(Op::Shl, ty, a, s).with(fl)));
            }
            if let Some((x, c)) = self.as_mul(a) {
                let (_, u, s) = fold::mul_ov(k, c, w);
                let both = Fl(flags.0 & self.f.inst(a).flags.0);
                let mut fl = Fl(0);
                if both.has(Fl::NUW) && !u {
                    fl |= Fl::NUW;
                }
                if both.has(Fl::NSW) && !s && self.f.op(a) == Op::Mul {
                    fl |= Fl::NSW;
                }
                let c = self.int(ty, k.wrapping_mul(c));
                return Some(To::Inst(Inst::bin(Op::Mul, ty, x, c).with(fl)));
            }
            // (x + c) * k is x * k + c * k.
            if let Some((x, c, _)) = as_add_const(self.f, a)
                && self.once(a)
            {
                let m = self.bin(Op::Mul, x, b);
                let c = self.int(ty, k.wrapping_mul(c));
                return Some(To::Inst(Inst::bin(Op::Add, ty, m, c)));
            }
            if let Some(x) = as_neg(self.f, a) {
                let c = self.int(ty, k.wrapping_neg());
                return Some(To::Inst(Inst::bin(Op::Mul, ty, x, c)));
            }
        }
        if let (Some(x), Some(y)) = (as_neg(self.f, a), as_neg(self.f, b)) {
            return Some(To::Inst(Inst::bin(Op::Mul, ty, x, y)));
        }
        for (x, y) in [(a, b), (b, a)] {
            let d = *self.f.inst(x);
            // By 0 or 1: a choice. By a shifted one: a shift.
            if d.op == Op::ZExt && self.f.ty(d.va()).scalar() == Ty::I1 && !ty.is_vec() {
                let z = self.f.zero(ty);
                return Some(To::Inst(Inst::select(ty, d.va(), y, z)));
            }
            if d.op == Op::Shl && fold::splat(self.f, d.va()) == Some(1) {
                let fl = Fl(flags.0 & Fl::NUW.0);
                return Some(To::Inst(Inst::bin(Op::Shl, ty, y, d.vb()).with(fl)));
            }
            // (x / y) * y is x - x % y.
            if matches!(d.op, Op::UDiv | Op::SDiv) && d.vb() == y && self.once(x) && fold::splat(self.f, y).is_none() {
                let op = if d.op == Op::UDiv { Op::URem } else { Op::SRem };
                let r = self.bin(op, d.va(), y);
                return Some(To::Inst(Inst::bin(Op::Sub, ty, d.va(), r)));
            }
        }
        self.reflag(i)
    }

    pub(super) fn div(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        let signed = matches!(i.op, Op::SDiv | Op::SRem);
        let rem = matches!(i.op, Op::URem | Op::SRem);
        let known = bits::width(ty).is_some();
        let k = fold::splat(self.f, b);
        // Unsigned is cheaper.
        if signed && known && self.bits(a).nonneg() && self.bits(b).nonneg() {
            let op = if rem { Op::URem } else { Op::UDiv };
            return Some(To::Inst(Inst::bin(op, ty, a, b).with(i.flags)));
        }
        if let Some(k) = k {
            if !signed && k.is_power_of_two() {
                if rem {
                    let m = self.int(ty, k - 1);
                    return Some(To::Inst(Inst::bin(Op::And, ty, a, m)));
                }
                let s = self.int(ty, k.trailing_zeros() as u128);
                return Some(To::Inst(Inst::bin(Op::LShr, ty, a, s).with(i.flags)));
            }
            if i.op == Op::SDiv {
                if k == fold::mask(w) {
                    let z = self.f.zero(ty);
                    return Some(To::Inst(Inst::bin(Op::Sub, ty, z, a)));
                }
                if i.flags.has(Fl::EXACT) && k.is_power_of_two() && k != 1 << (w - 1) {
                    let s = self.int(ty, k.trailing_zeros() as u128);
                    return Some(To::Inst(Inst::bin(Op::AShr, ty, a, s).with(Fl::EXACT)));
                }
                // By the smallest number: 1 for itself, 0 otherwise.
                if k == 1 << (w - 1) {
                    let c = self.emit(Inst { sub: IPred::Eq as u16, ..Inst::bin(Op::ICmp, ty.with_scalar(Ty::I1), a, b) });
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, c)));
                }
            }
            // x % -k is x % k.
            if i.op == Op::SRem && fold::sx(k, w) < 0 && k != 1 << (w - 1) {
                let n = self.int(ty, k.wrapping_neg());
                return Some(To::Inst(Inst::bin(Op::SRem, ty, a, n)));
            }
            if !rem {
                // (x / c) / k is x / (c * k).
                if let Some((x, c)) = with_const(self.f, a, i.op) {
                    let (r, u, s) = fold::mul_ov(c, k, w);
                    if !(if signed { s } else { u }) {
                        let r = self.int(ty, r);
                        return Some(To::Inst(Inst::bin(i.op, ty, x, r)));
                    }
                    if !signed {
                        return Some(To::Val(self.f.zero(ty)));
                    }
                }
                if i.op == Op::UDiv
                    && let Some((x, c)) = with_const(self.f, a, Op::LShr)
                    && c < w as u128
                {
                    let (r, u, _) = fold::mul_ov(1 << c, k, w);
                    if !u {
                        let r = self.int(ty, r);
                        return Some(To::Inst(Inst::bin(Op::UDiv, ty, x, r)));
                    }
                }
                // (x * c) / k without wrapping.
                if let Some((x, c)) = self.as_mul(a)
                    && c != 0
                    && self.f.inst(a).flags.has(if signed { Fl::NSW } else { Fl::NUW })
                    && !(signed && self.f.op(a) == Op::Shl && fold::sx(c, w) < 0)
                {
                    let (sc, sk) = (fold::sx(c, w), fold::sx(k, w));
                    let whole = if signed { sc % sk == 0 } else { c % k == 0 };
                    if whole {
                        let q = if signed { (sc / sk) as u128 } else { c / k };
                        let q = self.int(ty, q);
                        let fl = if signed { Fl::NSW } else { Fl::NUW };
                        return Some(To::Inst(Inst::bin(Op::Mul, ty, x, q).with(fl)));
                    }
                    let part = if signed { sk % sc == 0 && !(sc == -1) } else { k % c == 0 };
                    if part {
                        let q = if signed { (sk / sc) as u128 } else { k / c };
                        let q = self.int(ty, q);
                        return Some(To::Inst(Inst::bin(i.op, ty, x, q).with(i.flags)));
                    }
                }
            }
            // The low bits of both are zero: a smaller division.
            if !signed && known {
                let x = self.bits(a);
                // x < 2k: the quotient is 0 or 1.
                if !rem && k > 1 && (x.hi as u128) < 2 * k {
                    let c = self.emit(Inst { sub: IPred::Uge as u16, ..Inst::bin(Op::ICmp, ty.with_scalar(Ty::I1), a, b) });
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, c)));
                }
            }
        }
        if !signed {
            // By 1 << n.
            let d = *self.f.inst(b);
            if d.op == Op::Shl && fold::splat(self.f, d.va()).is_some_and(|c| c.is_power_of_two()) {
                if rem {
                    let ones = fold::all_ones(self.f, ty);
                    let m = self.bin(Op::Add, b, ones);
                    return Some(To::Inst(Inst::bin(Op::And, ty, a, m)));
                }
                let c = fold::splat(self.f, d.va()).unwrap().trailing_zeros();
                let c = self.int(ty, c as u128);
                let s = self.bin(Op::Add, d.vb(), c);
                return Some(To::Inst(Inst::bin(Op::LShr, ty, a, s)));
            }
            if rem && self.is_pow2(b, 3) {
                let ones = fold::all_ones(self.f, ty);
                let m = self.bin(Op::Add, b, ones);
                return Some(To::Inst(Inst::bin(Op::And, ty, a, m)));
            }
        }
        // Both extended from the same narrow type: divide there.
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        if !signed && x.op == Op::ZExt && self.once(a) {
            let from = self.f.ty(x.va());
            let fw = from.scalar().bits();
            let y = if y.op == Op::ZExt && self.f.ty(y.va()) == from {
                Some(y.va())
            } else {
                k.filter(|&k| k <= fold::mask(fw)).map(|k| self.int(from, k))
            };
            if let Some(y) = y
                && fw >= 32
            {
                let q = self.emit(Inst::bin(i.op, from, x.va(), y).with(i.flags));
                return Some(To::Inst(Inst::un(Op::ZExt, ty, q)));
            }
        }
        // 64-bit divisions of small numbers.
        if known && w == 64 && !ty.is_vec() {
            let (x, y) = (self.bits(a), self.bits(b));
            if !signed && x.hi >> 32 == 0 && y.hi >> 32 == 0 {
                let (p, q) = (self.un(Op::Trunc, Ty::I32, a), self.un(Op::Trunc, Ty::I32, b));
                let r = self.emit(Inst::bin(i.op, Ty::I32, p, q).with(i.flags));
                return Some(To::Inst(Inst::un(Op::ZExt, ty, r)));
            }
            let fits = |b: &Bits| b.slo >= i32::MIN as i64 && b.shi <= i32::MAX as i64;
            if signed && fits(&x) && fits(&y) && (x.slo > i32::MIN as i64 || y.slo > -1 || y.shi < -1) {
                let (p, q) = (self.un(Op::Trunc, Ty::I32, a), self.un(Op::Trunc, Ty::I32, b));
                let r = self.emit(Inst::bin(i.op, Ty::I32, p, q).with(i.flags));
                return Some(To::Inst(Inst::un(Op::SExt, ty, r)));
            }
        }
        None
    }

    /// A power of two, or zero.
    pub(super) fn is_pow2(&self, v: Val, depth: u32) -> bool {
        let i = self.f.inst(v);
        if let Some(k) = fold::splat(self.f, v) {
            return k == 0 || k.is_power_of_two();
        }
        match i.op {
            Op::Shl => fold::splat(self.f, i.va()).is_some_and(|k| k.is_power_of_two()),
            Op::LShr => fold::splat(self.f, i.va()) == Some(1 << (i.ty.scalar().bits() - 1)),
            Op::And => {
                // x & -x
                as_neg(self.f, i.va()) == Some(i.vb())
                    || as_neg(self.f, i.vb()) == Some(i.va())
                    || depth > 0 && (self.is_pow2(i.va(), depth - 1) || self.is_pow2(i.vb(), depth - 1))
            }
            Op::ZExt => depth > 0 && self.is_pow2(i.va(), depth - 1),
            Op::Select => depth > 0 && self.is_pow2(i.vb(), depth - 1) && self.is_pow2(i.vc(), depth - 1),
            _ => false,
        }
    }

    pub(super) fn shift(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        let known = bits::width(ty).is_some();
        if i.op == Op::AShr && known && self.bits(a).nonneg() {
            return Some(To::Inst(Inst { op: Op::LShr, ..*i }));
        }
        // The amount: extensions do not matter, nor do masks that keep it all (left to the code generator, which knows that the
        // machine masks it).
        let Some(k) = fold::splat(self.f, b) else {
            return self.reflag(i);
        };
        let k = k as u32;
        if k >= w {
            return None;
        }
        let d = *self.f.inst(a);
        let inner = if matches!(d.op, Op::Shl | Op::LShr | Op::AShr) {
            fold::splat(self.f, d.vb()).filter(|&c| c < w as u128).map(|c| c as u32)
        } else {
            None
        };
        if let Some(c) = inner {
            match (i.op, d.op) {
                (Op::Shl, Op::Shl) | (Op::LShr, Op::LShr) => {
                    if c + k >= w {
                        return Some(To::Val(self.f.zero(ty)));
                    }
                    let s = self.int(ty, (c + k) as u128);
                    return Some(To::Inst(Inst::bin(i.op, ty, d.va(), s).with(Fl(i.flags.0 & d.flags.0))));
                }
                (Op::AShr, Op::AShr) => {
                    let s = self.int(ty, (c + k).min(w - 1) as u128);
                    return Some(To::Inst(Inst::bin(Op::AShr, ty, d.va(), s).with(Fl(i.flags.0 & d.flags.0))));
                }
                // Both ways: a mask, and what remains of the shift.
                (Op::Shl, Op::LShr | Op::AShr) if c == k => {
                    let m = self.int(ty, fold::mask(w) << k);
                    return Some(To::Inst(Inst::bin(Op::And, ty, d.va(), m)));
                }
                (Op::LShr, Op::Shl) if c == k => {
                    let m = self.int(ty, fold::mask(w - k));
                    return Some(To::Inst(Inst::bin(Op::And, ty, d.va(), m)));
                }
                (Op::Shl, Op::LShr | Op::AShr) if d.flags.has(Fl::EXACT) => {
                    // The low bits are zero.
                    return Some(To::Inst(if c < k {
                        let s = self.int(ty, (k - c) as u128);
                        Inst::bin(Op::Shl, ty, d.va(), s).with(i.flags)
                    } else {
                        let s = self.int(ty, (c - k) as u128);
                        Inst::bin(d.op, ty, d.va(), s).with(Fl::EXACT)
                    }));
                }
                (Op::LShr, Op::Shl) if d.flags.has(Fl::NUW) => {
                    return Some(To::Inst(if c > k {
                        let s = self.int(ty, (c - k) as u128);
                        Inst::bin(Op::Shl, ty, d.va(), s).with(Fl::NUW)
                    } else {
                        let s = self.int(ty, (k - c) as u128);
                        Inst::bin(Op::LShr, ty, d.va(), s).with(i.flags)
                    }));
                }
                (Op::AShr, Op::Shl) if d.flags.has(Fl::NSW) => {
                    return Some(To::Inst(if c > k {
                        let s = self.int(ty, (c - k) as u128);
                        Inst::bin(Op::Shl, ty, d.va(), s).with(Fl::NSW)
                    } else {
                        let s = self.int(ty, (k - c) as u128);
                        Inst::bin(Op::AShr, ty, d.va(), s).with(i.flags)
                    }));
                }
                (Op::Shl, Op::LShr) if self.once(a) => {
                    let m = self.int(ty, fold::mask(w) << k & (fold::mask(w) >> c << k));
                    let x = if c < k {
                        let s = self.int(ty, (k - c) as u128);
                        self.bin(Op::Shl, d.va(), s)
                    } else {
                        let s = self.int(ty, (c - k) as u128);
                        self.bin(Op::LShr, d.va(), s)
                    };
                    return Some(To::Inst(Inst::bin(Op::And, ty, x, m)));
                }
                (Op::LShr, Op::Shl) if self.once(a) => {
                    let m = self.int(ty, fold::mask(w) >> k & (fold::mask(w) << c & fold::mask(w)) >> k);
                    let x = if c > k {
                        let s = self.int(ty, (c - k) as u128);
                        self.bin(Op::Shl, d.va(), s)
                    } else {
                        let s = self.int(ty, (k - c) as u128);
                        self.bin(Op::LShr, d.va(), s)
                    };
                    return Some(To::Inst(Inst::bin(Op::And, ty, x, m)));
                }
                // Sign extension of the low bits.
                (Op::AShr, Op::Shl) if c == k && matches!(w - k, 8 | 16 | 32) => {
                    let t = ty.with_scalar(Ty::int(w - k));
                    let x = self.un(Op::Trunc, t, d.va());
                    return Some(To::Inst(Inst::un(Op::SExt, ty, x)));
                }
                // The sign bit does not depend on what an arithmetic shift did.
                (Op::LShr, Op::AShr) if k == w - 1 => {
                    return Some(To::Inst(Inst::bin(Op::LShr, ty, d.va(), b)));
                }
                _ => {}
            }
        }
        match (i.op, d.op) {
            // The bits shifted out do not matter.
            (Op::Shl, Op::And | Op::Or | Op::Xor | Op::Add) if self.once(a) && is_num(self.f, d.vb()) => {
                // (x op c) << k is (x << k) op (c << k).
                let c = fold::splat(self.f, d.vb())?;
                if d.op == Op::And && ty.is_vec() {
                    return None;
                }
                let x = self.bin(Op::Shl, d.va(), b);
                let c = self.int(ty, c << k);
                let fl = Fl(d.flags.0 & Fl::DISJOINT.0);
                return Some(To::Inst(Inst::bin(d.op, ty, x, c).with(if d.op == Op::Or { fl } else { Fl(0) })));
            }
            (Op::LShr | Op::AShr, Op::And | Op::Or | Op::Xor) if self.once(a) && is_num(self.f, d.vb()) => {
                let c = fold::splat(self.f, d.vb())?;
                let x = self.bin(i.op, d.va(), b);
                let c = if i.op == Op::LShr { c >> k } else { (fold::sx(c, w) >> k) as u128 };
                let c = self.int(ty, c);
                return Some(To::Inst(Inst::bin(d.op, ty, x, c)));
            }
            // zext(x) << k when the bits stay inside: shift first. The other direction helps addresses more: left alone.
            (Op::LShr, Op::ZExt) => {
                let t = self.f.ty(d.va());
                let fw = t.scalar().bits();
                if k >= fw {
                    return Some(To::Val(self.f.zero(ty)));
                }
                if self.once(a) && fw >= 8 {
                    let s = self.int(t, k as u128);
                    let x = self.emit(Inst::bin(Op::LShr, t, d.va(), s).with(i.flags));
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, x)));
                }
            }
            (Op::AShr, Op::SExt) => {
                let t = self.f.ty(d.va());
                let fw = t.scalar().bits();
                if self.once(a) && fw >= 8 {
                    let s = self.int(t, k.min(fw - 1) as u128);
                    let x = self.bin(Op::AShr, d.va(), s);
                    return Some(To::Inst(Inst::un(Op::SExt, ty, x)));
                }
            }
            (Op::LShr, Op::SExt) => {
                let t = self.f.ty(d.va());
                let fw = t.scalar().bits();
                // Only the sign.
                if k == w - 1 && self.once(a) && fw > 1 {
                    let s = self.int(t, fw as u128 - 1);
                    let x = self.bin(Op::LShr, d.va(), s);
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, x)));
                }
                if fw == 1 {
                    let m = self.int(ty, fold::mask(w) >> k);
                    let z = self.f.zero(ty);
                    return Some(To::Inst(Inst::select(ty, d.va(), m, z)));
                }
            }
            // The high half of a product: mul i128 >> 64 is left as it is.
            (Op::LShr, Op::Intrin) => {
                // ctlz(x) >> log2(w) tests for zero.
                let (n, args) = as_intrin(self.f, a)?;
                if matches!(n, Intrinsic::Ctlz | Intrinsic::Cttz) && w.is_power_of_two() && k == w.trailing_zeros() {
                    let x = args[0];
                    if self.f.as_iconst(args[1]) == Some(0) {
                        let z = self.f.zero(ty);
                        let c = self.emit(Inst { sub: IPred::Eq as u16, ..Inst::bin(Op::ICmp, ty.with_scalar(Ty::I1), x, z) });
                        return Some(To::Inst(Inst::un(Op::ZExt, ty, c)));
                    }
                }
            }
            // (x * c) >> k with nuw and c a multiple of 2^k.
            (Op::LShr, Op::Mul) if d.flags.has(Fl::NUW) => {
                let c = fold::splat(self.f, d.vb())?;
                if c.trailing_zeros() >= k {
                    let c = self.int(ty, c >> k);
                    return Some(To::Inst(Inst::bin(Op::Mul, ty, d.va(), c).with(Fl::NUW)));
                }
            }
            // (x + y) >> 31 of booleans and the like: known bits do it.
            (Op::LShr, Op::Sub) if known && k == w - 1 => {
                // Sign of a - b without signed overflow.
                if d.flags.has(Fl::NSW) && self.once(a) {
                    let c = self.emit(Inst { sub: IPred::Slt as u16, ..Inst::bin(Op::ICmp, ty.with_scalar(Ty::I1), d.va(), d.vb()) });
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, c)));
                }
            }
            _ => {}
        }
        // Operands with bits nobody will see.
        if known {
            let all = fold::mask(w) as u64;
            let need = if i.op == Op::Shl { all >> k } else { all << k & all };
            if i.op != Op::Shl && !i.flags.has(Fl::EXACT) || i.op == Op::Shl && !i.flags.any(Fl::NUW | Fl::NSW) {
                if let Some(x) = self.demand(a, need, 3) {
                    return Some(To::Inst(Inst { a: x.0, ..*i }));
                }
            }
            if i.op != Op::Shl && !i.flags.has(Fl::EXACT) && self.bits(a).trailing_zeros() >= k {
                return Some(To::Inst(i.with(i.flags | Fl::EXACT)));
            }
        }
        if i.op == Op::Shl { self.reflag(i) } else { None }
    }

    /// Something simpler than `v` with the same bits where `need` has ones.
    pub(super) fn demand(&mut self, v: Val, need: u64, depth: u32) -> Option<Val> {
        let i = *self.f.inst(v);
        let w = bits::width(i.ty)?;
        let all = u64::MAX >> (64 - w);
        if need & all == all || i.op.is_const() {
            return None;
        }
        let k = if i.op.is_int_bin() { fold::splat(self.f, i.vb()).map(|k| k as u64) } else { None };
        // Low bits only: carries go up, what is above does not matter.
        let low = if need == 0 { 0 } else { u64::MAX >> need.leading_zeros() };
        match i.op {
            Op::And => {
                if let Some(k) = k {
                    if k & need == need {
                        return Some(i.va());
                    }
                }
                let (x, y) = (self.bits(i.va()), self.bits(i.vb()));
                if (y.one | x.zero) & need == need {
                    return Some(i.va());
                }
                if (x.one | y.zero) & need == need {
                    return Some(i.vb());
                }
            }
            Op::Or | Op::Xor => {
                if let Some(k) = k
                    && k & need == 0
                {
                    return Some(i.va());
                }
                let (x, y) = (self.bits(i.va()), self.bits(i.vb()));
                if y.zero & need == need {
                    return Some(i.va());
                }
                if x.zero & need == need {
                    return Some(i.vb());
                }
            }
            Op::Add | Op::Sub => {
                if self.bits(i.vb()).zero & low == low {
                    return Some(i.va());
                }
                if i.op == Op::Add && self.bits(i.va()).zero & low == low {
                    return Some(i.vb());
                }
            }
            Op::ZExt | Op::SExt => {
                // Handled by the casts.
            }
            Op::AShr => {
                // The copies of the sign do not matter.
                if let Some(k) = k
                    && k < w as u64
                    && need & !(all >> k) == 0
                    && self.once(v)
                {
                    return Some(self.bin(Op::LShr, i.va(), i.vb()));
                }
            }
            _ => {}
        }
        // Deeper, when nothing else uses it.
        if depth == 0 || !self.once(v) || i.ty.is_vec() {
            return None;
        }
        match i.op {
            Op::And | Op::Or | Op::Xor => {
                let inner = match (i.op, k) {
                    (Op::And, Some(k)) => need & k,
                    (Op::Or, Some(k)) => need & !k,
                    _ => need,
                };
                let (x, y) = (self.demand(i.va(), inner, depth - 1), self.demand(i.vb(), need, depth - 1));
                if x.is_none() && y.is_none() {
                    return None;
                }
                Some(self.emit(Inst::bin(i.op, i.ty, x.unwrap_or(i.va()), y.unwrap_or(i.vb()))))
            }
            Op::Add | Op::Sub | Op::Mul => {
                let (x, y) = (self.demand(i.va(), low, depth - 1), self.demand(i.vb(), low, depth - 1));
                if x.is_none() && y.is_none() {
                    return None;
                }
                Some(self.emit(Inst::bin(i.op, i.ty, x.unwrap_or(i.va()), y.unwrap_or(i.vb()))))
            }
            Op::Shl if k.is_some_and(|k| k < w as u64) => {
                let x = self.demand(i.va(), need >> k.unwrap(), depth - 1)?;
                Some(self.bin(Op::Shl, x, i.vb()))
            }
            Op::LShr if k.is_some_and(|k| k < w as u64) => {
                let x = self.demand(i.va(), need << k.unwrap() & all, depth - 1)?;
                Some(self.bin(Op::LShr, x, i.vb()))
            }
            Op::Select => {
                let (x, y) = (self.demand(i.vb(), need, depth - 1), self.demand(i.vc(), need, depth - 1));
                if x.is_none() && y.is_none() {
                    return None;
                }
                Some(self.emit(Inst::select(i.ty, i.va(), x.unwrap_or(i.vb()), y.unwrap_or(i.vc()))))
            }
            _ => None,
        }
    }

    // ---- conversions ----

    pub(super) fn cast(&mut self, i: &Inst) -> R {
        use Op::*;
        let a = i.va();
        let d = *self.f.inst(a);
        let ty = i.ty;
        let from = self.f.ty(a);
        let (w, fw) = (ty.scalar().bits(), from.scalar().bits());
        if d.op == Select
            && self.once(a)
            && is_num(self.f, d.vb())
            && is_num(self.f, d.vc())
            && i.op != BitCast
        {
            let (x, y) = (self.un(i.op, ty, d.vb()), self.un(i.op, ty, d.vc()));
            return Some(To::Inst(Inst::select(ty, d.va(), x, y)));
        }
        // A conversion of a conversion.
        if d.op.is_cast() {
            let src = self.f.ty(d.va());
            let sw = src.scalar().bits();
            let x = d.va();
            let r = match (d.op, i.op) {
                (Trunc, Trunc) => Some((Trunc, Fl(i.flags.0 & d.flags.0))),
                (ZExt, ZExt) => Some((ZExt, d.flags)),
                (SExt, SExt) => Some((SExt, Fl(0))),
                // The sign bit of a zero extension is 0.
                (ZExt, SExt) if fw > sw => Some((ZExt, d.flags)),
                (SExt, ZExt) if i.flags.has(Fl::NNEG) => Some((ZExt, Fl::NNEG)),
                (ZExt | SExt, Trunc) if src.is_int() || src.is_vec() => {
                    if sw < w {
                        Some((d.op, d.flags))
                    } else {
                        Some((Trunc, Fl(0)))
                    }
                }
                (BitCast, BitCast) => Some((BitCast, Fl(0))),
                (FpExt, FpExt) => Some((FpExt, Fl(0))),
                (FpExt, FpTrunc) if sw > w => Some((FpTrunc, Fl(0))),
                (FpExt, FpTrunc) if sw < w => Some((FpExt, Fl(0))),
                (FpExt, FpToSi | FpToUi) => Some((i.op, Fl(0))),
                (ZExt, UiToFp | SiToFp) if fw > sw => Some((UiToFp, d.flags)),
                (SExt, SiToFp) => Some((SiToFp, Fl(0))),
                // Nothing was cut.
                (Trunc, ZExt) if d.flags.has(Fl::NUW) => Some((if w > sw { ZExt } else { Trunc }, Fl(0))),
                (Trunc, SExt) if d.flags.has(Fl::NSW) => Some((if w > sw { SExt } else { Trunc }, Fl(0))),
                _ => None,
            };
            if let Some((op, fl)) = r {
                return Some(To::Inst(Inst::un(op, ty, x).with(fl)));
            }
        }
        match i.op {
            Trunc => self.trunc(i),
            ZExt => {
                let known = bits::width(from).is_some();
                if known && !i.flags.has(Fl::NNEG) && from.scalar() != Ty::I1 && self.bits(a).nonneg() {
                    return Some(To::Inst(i.with(Fl::NNEG)));
                }
                // zext(trunc x) is a mask.
                if d.op == Trunc {
                    let src = self.f.ty(d.va());
                    let sw = src.scalar().bits();
                    let x = d.va();
                    let m = fold::mask(fw);
                    if sw == w {
                        let m = self.int(ty, m);
                        return Some(To::Inst(Inst::bin(And, ty, x, m)));
                    }
                    if self.once(a) || bits::width(src).is_some() && self.bits(x).hi as u128 <= m {
                        if sw > w {
                            let x = self.un(Trunc, ty, x);
                            let m = self.int(ty, m);
                            return Some(To::Inst(Inst::bin(And, ty, x, m)));
                        }
                        let m = self.int(src, m);
                        let x = self.bin(And, x, m);
                        return Some(To::Inst(Inst::un(ZExt, ty, x)));
                    }
                }
                if from.scalar() == Ty::I1 {
                    // !b, extended: 1 - b.
                    if let Some(x) = as_not(self.f, a)
                        && self.once(a)
                    {
                        let x = self.un(ZExt, ty, x);
                        let one = self.int(ty, 1);
                        return Some(To::Inst(Inst::bin(Xor, ty, x, one)));
                    }
                    return self.zext_bool(i, &d);
                }
                // Done in the wide type when all the inputs are there already.
                if self.once(a) && w <= 64 && !ty.is_vec() && fw >= 8 {
                    if let Some(x) = self.widen(a, ty, 0) {
                        let m = self.int(ty, fold::mask(fw));
                        return Some(To::Inst(Inst::bin(And, ty, x, m)));
                    }
                }
                None
            }
            SExt => {
                if bits::width(from).is_some() && from.scalar() != Ty::I1 && self.bits(a).nonneg() {
                    return Some(To::Inst(Inst::un(ZExt, ty, a).with(Fl::NNEG)));
                }
                // sext(trunc x) with x wide enough: two shifts otherwise; nothing to gain.
                if d.op == Trunc && self.f.ty(d.va()) == ty && bits::width(ty).is_some() {
                    let x = self.bits(d.va());
                    let t = Bits::top(fw);
                    if x.slo >= t.slo && x.shi <= t.shi {
                        return Some(To::Val(d.va()));
                    }
                }
                // sext((x << k) >> k) is the same thing from a narrower type.
                None
            }
            PtrToInt if ty == Ty::I64 => {
                // Offsets of a null pointer are plain numbers.
                if d.op == Gep && fold::splat(self.f, d.va()) == Some(0) {
                    let k = self.f.iconst(Ty::I64, d.disp() as i64 as u64);
                    if d.vb().is_none() {
                        return Some(To::Val(k));
                    }
                    let s = self.f.iconst(Ty::I64, d.sub as u64);
                    let m = self.bin(Mul, d.vb(), s);
                    return Some(To::Inst(Inst::bin(Add, ty, m, k)));
                }
                None
            }
            IntToPtr => {
                // p + n computed on integers.
                if let Some(s) = as_add(self.f, a)
                    && self.f.ty(a) == Ty::I64
                {
                    for (x, y) in [(s.va(), s.vb()), (s.vb(), s.va())] {
                        if let Some(p) = is_op(self.f, x, PtrToInt) {
                            return Some(To::Inst(Inst::gep(p.va(), y, 1, 0)));
                        }
                    }
                }
                None
            }
            FpTrunc => {
                // Computed in double for nothing.
                if ty.scalar() == Ty::F32 && from.scalar() == Ty::F64 && self.once(a) {
                    if matches!(d.op, FAdd | FSub | FMul | FDiv) {
                        let (Some(x), Some(y)) = (self.shrink(d.va()), self.shrink(d.vb())) else { return None };
                        return Some(To::Inst(Inst::bin(d.op, ty, x, y).with(d.flags)));
                    }
                    if d.op == FNeg {
                        let x = self.un(FpTrunc, ty, d.va());
                        return Some(To::Inst(Inst::un(FNeg, ty, x).with(d.flags)));
                    }
                    if d.op == Intrin {
                        let (n, args) = as_intrin(self.f, a)?;
                        use Intrinsic::*;
                        if matches!(n, Sqrt | Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven | Fabs) {
                            let x = args[0];
                            let x = self.shrink(x)?;
                            return Some(To::Inst(self.intrin(n, ty, &[x]).with(d.flags)));
                        }
                    }
                }
                None
            }
            SiToFp => {
                if bits::width(from).is_some() && from.scalar() != Ty::I1 && self.bits(a).nonneg() {
                    return Some(To::Inst(Inst::un(UiToFp, ty, a).with(Fl::NNEG)));
                }
                None
            }
            UiToFp if !i.flags.has(Fl::NNEG) => {
                if bits::width(from).is_some() && from.scalar() != Ty::I1 && self.bits(a).nonneg() {
                    return Some(To::Inst(i.with(Fl::NNEG)));
                }
                None
            }
            _ => None,
        }
    }

    /// A double that is an extended float: the float.
    pub(super) fn shrink(&mut self, v: Val) -> Option<Val> {
        let ty = self.f.ty(v).with_scalar(Ty::F32);
        if let Some(e) = is_op(self.f, v, Op::FpExt) {
            return (self.f.ty(e.va()).scalar() == Ty::F32).then(|| e.va());
        }
        // Small integers are exact in both.
        if let Some(c) = [Op::SiToFp, Op::UiToFp].into_iter().find_map(|o| is_op(self.f, v, o)) {
            let from = self.f.ty(c.va()).scalar().bits();
            if from + (c.op == Op::UiToFp) as u32 <= 24 && self.once(v) {
                return Some(self.emit(Inst::un(c.op, ty, c.va()).with(c.flags)));
            }
        }
        let c = fold::as_f64(self.f, v)?;
        ((c as f32) as f64 == c).then(|| fold::float(self.f, ty, c))
    }

    fn zext_bool(&mut self, i: &Inst, c: &Inst) -> R {
        if c.op != Op::ICmp || i.ty.is_vec() {
            return None;
        }
        let (x, ty) = (c.va(), i.ty);
        let t = self.f.ty(x);
        if !t.is_int() || t.bits() > 64 {
            return None;
        }
        let k = self.f.as_iconst(c.vb())?;
        let w = t.bits();
        // One bit: moved down instead of tested.
        let sign = match c.ipred() {
            IPred::Slt if k == 0 => Some(false),
            IPred::Sgt if k == u64::MAX >> (64 - w) => Some(true),
            _ => None,
        };
        let resize = |cx: &mut Self, v: Val| {
            let op = if ty.bits() > w { Op::ZExt } else { Op::Trunc };
            if ty == t { v } else { cx.un(op, ty, v) }
        };
        if let Some(not) = sign {
            let s = self.f.iconst(t, w as u64 - 1);
            let b = self.bin(Op::LShr, x, s);
            let b = resize(self, b);
            if not {
                let one = self.int(ty, 1);
                return Some(To::Inst(Inst::bin(Op::Xor, ty, b, one)));
            }
            return Some(To::Val(b));
        }
        if !matches!(c.ipred(), IPred::Eq | IPred::Ne) {
            return None;
        }
        let r = self.bits(x);
        let can = !r.zero & (u64::MAX >> (64 - w));
        if can.is_power_of_two() && (k == 0 || k == can) {
            let mut b = x;
            if can > 1 {
                let s = self.f.iconst(t, can.trailing_zeros() as u64);
                b = self.bin(Op::LShr, x, s);
            }
            b = resize(self, b);
            // Set when it differs from 0 or equals the bit.
            if (c.ipred() == IPred::Ne) != (k == 0) {
                let one = self.int(ty, 1);
                return Some(To::Inst(Inst::bin(Op::Xor, ty, b, one)));
            }
            return Some(To::Val(b));
        }
        None
    }

    /// `v` computed in the wider type `ty`, its high bits being whatever they are. Only when that adds no instruction.
    fn widen(&mut self, v: Val, ty: Ty, depth: u32) -> Option<Val> {
        if !self.can_widen(v, ty, depth) {
            return None;
        }
        Some(self.do_widen(v, ty))
    }
    fn can_widen(&self, v: Val, ty: Ty, depth: u32) -> bool {
        let i = self.f.inst(v);
        if is_num(self.f, v) {
            return true;
        }
        match i.op {
            Op::Trunc => self.f.ty(i.va()) == ty,
            Op::Add | Op::Sub | Op::Mul | Op::And | Op::Or | Op::Xor => {
                depth < 4
                    && self.once(v)
                    && self.can_widen(i.va(), ty, depth + 1)
                    && self.can_widen(i.vb(), ty, depth + 1)
            }
            Op::Shl => {
                let k = fold::splat(self.f, i.vb());
                depth < 4 && self.once(v) && k.is_some_and(|k| k < i.ty.bits() as u128) && self.can_widen(i.va(), ty, depth + 1)
            }
            _ => false,
        }
    }
    fn do_widen(&mut self, v: Val, ty: Ty) -> Val {
        let i = *self.f.inst(v);
        if i.op.is_const() {
            return self.un(Op::ZExt, ty, v);
        }
        if i.op == Op::Trunc {
            return i.va();
        }
        let (x, y) = (self.do_widen(i.va(), ty), self.do_widen(i.vb(), ty));
        self.bin(i.op, x, y)
    }

    /// `trunc(ext(x) * ext(y) >> 16)` on lanes of 16 bits is one instruction (`_mm_mulhi_epu16`). Only at the end: nobody else knows it.
    fn high_product(&mut self, a: Val, ty: Ty) -> Option<To> {
        use Intrinsic::*;
        let i = *self.f.inst(a);
        let wide = ty.is_vec() && ty.lanes() == 16;
        let fits = self.opt.last && ty.is_vec() && ty.scalar() == Ty::I16 && (ty.lanes() == 8 || wide && self.ctx.sym(self.f.sym).feat.has(Feat::AVX2));
        if !fits || !matches!(i.op, Op::LShr | Op::AShr) || i.ty.scalar() != Ty::I32 || fold::splat(self.f, i.vb()) != Some(16) {
            return None;
        }
        let m = *self.f.inst(i.va());
        if m.op != Op::Mul || !self.once(a) || !self.once(i.va()) {
            return None;
        }
        // A factor on 16 bits: what was extended, or a constant.
        let factor = |s: &mut Self, v: Val, op: Op| {
            let e = *s.f.inst(v);
            if e.op == op {
                return (s.f.ty(e.va()) == ty).then(|| e.va());
            }
            let k = fold::splat(s.f, v)? as u32;
            let same = if op == Op::ZExt { k <= 0xffff } else { k as i32 as i16 as i32 == k as i32 };
            same.then(|| s.int(ty, k as u128 & 0xffff))
        };
        let op = [m.va(), m.vb()].into_iter().map(|v| self.f.op(v)).find(|o| matches!(o, Op::ZExt | Op::SExt))?;
        let (x, y) = (factor(self, m.va(), op)?, factor(self, m.vb(), op)?);
        let which = match (op == Op::SExt, wide) {
            (false, false) => X86Pmulhuw128,
            (false, true) => X86Pmulhuw256,
            (true, false) => X86Pmulhw128,
            (true, true) => X86Pmulhw256,
        };
        Some(To::Inst(self.intrin(which, ty, &[x, y])))
    }
    fn trunc(&mut self, i: &Inst) -> R {
        let (a, ty) = (i.va(), i.ty);
        let d = *self.f.inst(a);
        let from = self.f.ty(a);
        let (w, fw) = (ty.scalar().bits(), from.scalar().bits());
        if ty.scalar() == Ty::I1 && !ty.is_vec() && fw <= 64 {
            // A boolean that went through a number, and its opposite: `x as usize ^ 1`.
            let (b, not) = match with_const(self.f, a, Op::Xor) {
                Some((x, 1)) => (x, true),
                _ => (a, false),
            };
            if let Some(b) = crate::simplify::is_op(self.f, b, Op::ZExt).map(|z| z.va()).filter(|&b| self.f.ty(b) == Ty::I1) {
                let not = self.f.iconst(Ty::I1, not as u64);
                return Some(To::Inst(Inst::bin(Op::Xor, ty, b, not)));
            }
            // A test of the low bit. Known to be the only one: already as simple as it gets.
            if i.flags.has(Fl::NUW) {
                return None;
            }
            let one = self.f.iconst(from, 1);
            let zero = self.f.iconst(from, 0);
            let b = self.bits(a);
            if b.hi <= 1 {
                return Some(To::Inst(Inst::icmp(IPred::Ne, a, zero)));
            }
            let x = self.bin(Op::And, a, one);
            return Some(To::Inst(Inst::icmp(IPred::Ne, x, zero)));
        }
        if let Some(x) = self.high_product(a, ty) {
            return Some(x);
        }
        if !ty.is_vec() && matches!(d.op, Op::LShr | Op::Or) && let Some(x) = self.same_bytes(a, ty) {
            return Some(x);
        }
        // Operations whose low bits only depend on the low bits of their operands.
        if self.once(a) && self.narrows(a, ty, 0) {
            return Some(To::Val(self.narrow(a, ty)));
        }
        if d.op == Op::LShr && let Some(k) = fold::splat(self.f, d.vb()) {
            // Part of something extended: trunc(zext(x) >> k).
            let e = *self.f.inst(d.va());
            if matches!(e.op, Op::ZExt | Op::SExt) && self.once(a) {
                let t = self.f.ty(e.va());
                let sw = t.scalar().bits();
                // The bits taken are all inside x.
                if t == ty && e.op == Op::ZExt {
                    if k >= sw as u128 {
                        return Some(To::Val(self.f.zero(ty)));
                    }
                    let k = self.int(ty, k);
                    return Some(To::Inst(Inst::bin(Op::LShr, ty, e.va(), k)));
                }
                if t == ty && e.op == Op::SExt && k + w as u128 <= fw as u128 {
                    let k = self.int(ty, k.min(sw as u128 - 1));
                    return Some(To::Inst(Inst::bin(Op::AShr, ty, e.va(), k)));
                }
            }
        }
        if d.op == Op::AShr && self.once(a) && let Some(k) = fold::splat(self.f, d.vb()) {
            let e = *self.f.inst(d.va());
            if e.op == Op::SExt && self.f.ty(e.va()) == ty {
                let k = self.int(ty, k.min(w as u128 - 1));
                return Some(To::Inst(Inst::bin(Op::AShr, ty, e.va(), k)));
            }
            // The copies of the sign are cut.
            if k + w as u128 <= fw as u128 {
                let x = self.bin(Op::LShr, d.va(), d.vb());
                return Some(To::Inst(Inst::un(Op::Trunc, ty, x)));
            }
        }
        // Low lane of a vector seen as an integer: extract it. Left to the vector rules.
        if bits::width(from).is_some() {
            if let Some(x) = self.demand(a, (fold::mask(w)) as u64, 3) {
                return Some(To::Inst(Inst::un(Op::Trunc, ty, x)));
            }
            let b = self.bits(a);
            let mut fl = i.flags;
            if b.hi as u128 <= fold::mask(w) {
                fl |= Fl::NUW;
            }
            let t = Bits::top(w);
            if b.slo >= t.slo && b.shi <= t.shi {
                fl |= Fl::NSW;
            }
            if fl != i.flags {
                return Some(To::Inst(i.with(fl)));
            }
        }
        None
    }

    /// Can `v` be computed in the narrower type `ty` without adding instructions?
    fn narrows(&self, v: Val, ty: Ty, depth: u32) -> bool {
        let i = self.f.inst(v);
        if is_num(self.f, v) {
            return true;
        }
        let w = ty.scalar().bits();
        match i.op {
            Op::ZExt | Op::SExt => {
                // Goes away, or becomes shorter.
                let t = self.f.ty(i.va());
                t == ty || t.scalar().bits() < w && self.once(v)
            }
            Op::Trunc => self.once(v),
            Op::Add | Op::Sub | Op::Mul | Op::And | Op::Or | Op::Xor => {
                depth < 5
                    && self.once(v)
                    // Multiplying bytes is no cheaper; 8-bit code is no better than 32-bit code either way.
                    && self.narrows(i.va(), ty, depth + 1)
                    && self.narrows(i.vb(), ty, depth + 1)
            }
            Op::Shl => {
                let k = fold::splat(self.f, i.vb());
                depth < 5 && self.once(v) && k.is_some_and(|k| k < w as u128) && self.narrows(i.va(), ty, depth + 1)
            }
            Op::LShr => {
                // Nothing above the narrow type.
                let k = fold::splat(self.f, i.vb());
                depth < 5
                    && self.once(v)
                    && bits::width(i.ty).is_some()
                    && k.is_some_and(|k| k < w as u128)
                    && self.bits(i.va()).hi as u128 <= fold::mask(w)
                    && self.narrows(i.va(), ty, depth + 1)
            }
            Op::Select => {
                depth < 5 && self.once(v) && self.narrows(i.vb(), ty, depth + 1) && self.narrows(i.vc(), ty, depth + 1)
            }
            _ => false,
        }
    }
    fn narrow(&mut self, v: Val, ty: Ty) -> Val {
        let i = *self.f.inst(v);
        let n = match i.op {
            op if op.is_const() || op == Op::Trunc => Inst::un(Op::Trunc, ty, v),
            Op::ZExt | Op::SExt if self.f.ty(i.va()) == ty => return i.va(),
            Op::ZExt | Op::SExt => Inst::un(i.op, ty, i.va()),
            Op::Select => {
                let (x, y) = (self.narrow(i.vb(), ty), self.narrow(i.vc(), ty));
                Inst::select(ty, i.va(), x, y)
            }
            _ => {
                let (x, y) = (self.narrow(i.va(), ty), self.narrow(i.vb(), ty));
                Inst::bin(i.op, ty, x, y)
            }
        };
        self.emit(n)
    }

    // ---- addresses ----

    pub(super) fn gep(&mut self, i: &Inst) -> R {
        let (p, x) = (i.va(), i.vb());
        let keep = Fl(i.flags.0 & (Fl::INBOUNDS | Fl::NUW).0);
        let disp = i.disp() as i64;
        let fits = |d: i64| i32::try_from(d).ok();
        let b = *self.f.inst(p);
        if x.is_some() {
            if let Some(k) = self.f.as_sconst(x) {
                let d = k.wrapping_mul(i.sub as i64).wrapping_add(disp);
                if let Some(d) = fits(d) {
                    return Some(To::Inst(Inst::offset(p, d).with(keep)));
                }
                if i.sub != 1 || disp != 0 {
                    let k = self.f.iconst(Ty::I64, d as u64);
                    return Some(To::Inst(Inst::gep(p, k, 1, 0).with(keep)));
                }
                return None;
            }
            let s = i.sub as i64;
            // Constants of the index go to the displacement.
            let split = |k: i64| k.checked_mul(s).and_then(|k| k.checked_add(disp)).and_then(fits);
            if let Some((y, c, _)) = as_add_const(self.f, x)
                && let Some(d) = split(c as u64 as i64)
            {
                return Some(To::Inst(Inst::gep(p, y, i.sub, d)));
            }
            let e = *self.f.inst(x);
            if matches!(e.op, Op::SExt | Op::ZExt) {
                let need = if e.op == Op::SExt || e.flags.has(Fl::NNEG) { Fl::NSW } else { Fl::NUW };
                if let Some((y, c, fl)) = as_add_const(self.f, e.va()) {
                    let w = self.f.ty(y).bits();
                    let signed = e.op == Op::SExt || !fl.has(Fl::NUW);
                    let k = if signed { fold::sx(c, w) as i64 } else { c as i64 };
                    // zext nneg (y + c): a sign extension does as well when nothing wraps.
                    let ok = fl.has(need) || e.op == Op::ZExt && fl.has(Fl::NUW);
                    if ok && let Some(d) = split(k) {
                        let op = if signed { Op::SExt } else { Op::ZExt };
                        let y = self.un(op, Ty::I64, y);
                        return Some(To::Inst(Inst::gep(p, y, i.sub, d)));
                    }
                }
            }
            if let Some((y, c)) = self.as_mul(x)
                && let Some(t) = (c as u64).checked_mul(i.sub as u64)
                && t <= u16::MAX as u64
                && (self.once(x) || t <= 8)
            {
                return Some(To::Inst(Inst::gep(p, y, t as u16, i.disp()).with(keep)));
            }
            // Distances in elements: (a >> 3 exact) * 8.
            if matches!(e.op, Op::AShr | Op::LShr | Op::SDiv | Op::UDiv)
                && e.flags.has(Fl::EXACT)
                && let Some(k) = self.f.as_iconst(e.vb())
            {
                let k = if matches!(e.op, Op::AShr | Op::LShr) { 1u64.checked_shl(k as u32) } else { Some(k) };
                if k == Some(i.sub as u64) {
                    return Some(To::Inst(Inst::gep(p, e.va(), 1, i.disp())));
                }
            }
            // p + (q - p) is q.
            if i.sub == 1
                && let Some(s) = is_op(self.f, x, Op::Sub)
                && let Some(m) = is_op(self.f, s.vb(), Op::PtrToInt)
                && m.va() == p
                && let Some(q) = is_op(self.f, s.va(), Op::PtrToInt)
            {
                if disp == 0 {
                    return Some(To::Val(q.va()));
                }
                return Some(To::Inst(Inst::offset(q.va(), i.disp())));
            }
        }
        if b.op == Op::Gep {
            let d = disp.checked_add(b.disp() as i64).and_then(fits);
            let fl = Fl(keep.0 & b.flags.0);
            if let Some(d) = d {
                // (q + a) + b
                if b.vb().is_none() {
                    // Both offsets must have the same sign for the result to stay in the object all along.
                    let fl = if (disp < 0) != (b.disp() < 0) && disp != 0 { Fl(fl.0 & Fl::NUW.0) } else { fl };
                    return Some(To::Inst(Inst { a: b.a, c: d as u32, ..*i }.with(if x.is_none() { fl } else { Fl(0) })));
                }
                if x.is_none() && (self.once(p) || disp == 0) {
                    return Some(To::Inst(Inst { c: d as u32, ..b }.with(Fl(fl.0 & Fl::NUW.0))));
                }
                // The same index twice: q + i * a + i * b.
                if b.vb() == x && self.once(p) && b.sub as u32 + i.sub as u32 <= u16::MAX as u32 {
                    return Some(To::Inst(Inst::gep(b.va(), x, b.sub + i.sub, d)));
                }
            }
        }
        None
    }

    pub(super) fn freeze(&mut self, i: &Inst) -> R {
        // Freeze the inputs instead, when only one of them can be poison: the operation then can be seen through.
        let a = i.va();
        let d = *self.f.inst(a);
        if !self.once(a) || !(d.op.is_int_bin() && !d.op.is_div() || d.op.is_cast() || matches!(d.op, Op::ICmp | Op::Gep)) {
            return None;
        }
        let clean = Inst { flags: Fl(0), ..d };
        if bits::can_make_poison(self.f, &clean) {
            return None;
        }
        let mut dirty = Vec::new();
        self.f.each_operand(a, |o| {
            if !dirty.contains(&o) {
                dirty.push(o)
            }
        });
        dirty.retain(|&o| !bits::not_poison(self.ctx, self.f, o, 3));
        let [x] = dirty[..] else { return None };
        let y = self.un(Op::Freeze, self.f.ty(x), x);
        let mut n = clean;
        if n.a == x.0 {
            n.a = y.0;
        }
        if !d.op.is_cast() && n.b == x.0 {
            n.b = y.0;
        }
        Some(To::Inst(n))
    }

    // ---- integer intrinsics ----

    pub(super) fn intrinsic(&mut self, i: &Inst) -> R {
        use Intrinsic::*;
        let n = Intrinsic::from(i.sub);
        let args: [Val; 3] =
            std::array::from_fn(|k| if (k as u32) < i.b { Val(self.f.extra[i.a as usize + k]) } else { Val::NONE });
        let [a, b, c] = args;
        let ty = i.ty;
        let w = ty.scalar().bits();
        let known = bits::width(ty).is_some();
        match n {
            SMin | SMax | UMin | UMax => {
                let k = fold::splat(self.f, b);
                // Constants on the right, then together.
                if is_const(self.f, a) && !is_const(self.f, b) || !is_const(self.f, b) && a.0 > b.0 {
                    return Some(To::Inst(self.intrin(n, ty, &[b, a])));
                }
                if let Some(k) = k
                    && let Some((m, x)) = as_intrin(self.f, a)
                    && m == n
                    && let Some(c) = fold::splat(self.f, x[1])
                {
                    let x = x[0];
                    let pick = match n {
                        SMin => fold::sx(k, w) < fold::sx(c, w),
                        SMax => fold::sx(k, w) > fold::sx(c, w),
                        UMin => k < c,
                        _ => k > c,
                    };
                    let k = self.int(ty, if pick { k } else { c });
                    return Some(To::Inst(self.intrin(n, ty, &[x, k])));
                }
                // Same thing without sign.
                if known && matches!(n, SMin | SMax) && self.bits(a).nonneg() && self.bits(b).nonneg() {
                    let m = if n == SMin { UMin } else { UMax };
                    return Some(To::Inst(self.intrin(m, ty, &[a, b])));
                }
                // Of booleans.
                if w == 1 {
                    let op = if matches!(n, SMin | UMax) { Op::Or } else { Op::And };
                    return Some(To::Inst(Inst::bin(op, ty, a, b)));
                }
                // min(~x, ~y) is ~max(x, y).
                if let (Some(x), Some(y)) = (as_not(self.f, a), as_not(self.f, b))
                    && self.once(a)
                    && self.once(b)
                {
                    let m = match n {
                        SMin => SMax,
                        SMax => SMin,
                        UMin => UMax,
                        _ => UMin,
                    };
                    let r = self.call(m, ty, &[x, y]);
                    let ones = fold::all_ones(self.f, ty);
                    return Some(To::Inst(Inst::bin(Op::Xor, ty, r, ones)));
                }
                // In the narrow type, both being extended the same way.
                let (x, y) = (*self.f.inst(a), *self.f.inst(b));
                if matches!(x.op, Op::ZExt | Op::SExt) && self.once(a) {
                    let from = self.f.ty(x.va());
                    let fw = from.scalar().bits();
                    let z = if y.op == x.op && self.f.ty(y.va()) == from && self.once(b) {
                        Some(y.va())
                    } else {
                        k.filter(|&k| if x.op == Op::ZExt { k <= fold::mask(fw) } else { fold::sx(k & fold::mask(fw), fw) == fold::sx(k, w) })
                            .map(|k| self.int(from, k))
                    };
                    if let Some(z) = z
                        && fw > 1
                    {
                        let m = match (x.op, n) {
                            (Op::ZExt, SMin) => UMin,
                            (Op::ZExt, SMax) => UMax,
                            (_, n) => n,
                        };
                        let r = self.call(m, from, &[x.va(), z]);
                        return Some(To::Inst(Inst::un(x.op, ty, r)));
                    }
                }
            }
            Abs => {
                // |-x| is |x|, | |x| | is |x|.
                if let Some(x) = as_neg(self.f, a) {
                    return Some(To::Inst(self.intrin(n, ty, &[x, b])));
                }
                if let Some((Abs, _)) = as_intrin(self.f, a) {
                    return Some(To::Val(a));
                }
                if known && self.bits(a).neg() {
                    let z = self.f.zero(ty);
                    return Some(To::Inst(Inst::bin(Op::Sub, ty, z, a)));
                }
                if let Some(e) = is_op(self.f, a, Op::SExt)
                    && self.once(a)
                {
                    let from = self.f.ty(e.va());
                    if from.scalar().bits() >= 8 {
                        let no = self.f.iconst(Ty::I1, 0);
                        let r = self.call(Abs, from, &[e.va(), no]);
                        return Some(To::Inst(Inst::un(Op::ZExt, ty, r)));
                    }
                }
            }
            Ctpop => {
                if known {
                    let x = self.bits(a);
                    let can = !x.zero & fold::mask(w) as u64;
                    // One possible bit.
                    if can.is_power_of_two() {
                        let k = self.int(ty, can.trailing_zeros() as u128);
                        return Some(To::Inst(Inst::bin(Op::LShr, ty, a, k)));
                    }
                }
                if let Some((Bswap | BitReverse, x)) = as_intrin(self.f, a) {
                    let x = x[0];
                    return Some(To::Inst(self.intrin(n, ty, &[x])));
                }
                if let Some(e) = is_op(self.f, a, Op::ZExt)
                    && self.once(a)
                    && self.f.ty(e.va()).scalar().bits() >= 16
                {
                    let r = self.call(Ctpop, self.f.ty(e.va()), &[e.va()]);
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, r)));
                }
            }
            Ctlz | Cttz => {
                if known && self.bits(a).nonzero() && self.f.as_iconst(b) == Some(0) {
                    let yes = self.f.iconst(Ty::I1, 1);
                    return Some(To::Inst(self.intrin(n, ty, &[a, yes])));
                }
                if let Some((BitReverse, x)) = as_intrin(self.f, a) {
                    let x = x[0];
                    let m = if n == Ctlz { Cttz } else { Ctlz };
                    return Some(To::Inst(self.intrin(m, ty, &[x, b])));
                }
                if n == Cttz {
                    if let Some(x) = as_neg(self.f, a) {
                        return Some(To::Inst(self.intrin(n, ty, &[x, b])));
                    }
                    // x & -x has the same lowest bit.
                    if let Some(d) = is_op(self.f, a, Op::And) {
                        if as_neg(self.f, d.va()) == Some(d.vb()) {
                            return Some(To::Inst(self.intrin(n, ty, &[d.vb(), b])));
                        }
                        if as_neg(self.f, d.vb()) == Some(d.va()) {
                            return Some(To::Inst(self.intrin(n, ty, &[d.va(), b])));
                        }
                    }
                }
            }
            Bswap => {
                // Of an extended or a shifted narrow value.
                if let Some(e) = is_op(self.f, a, Op::ZExt)
                    && self.once(a)
                {
                    let from = self.f.ty(e.va());
                    let fw = from.scalar().bits();
                    if fw >= 16 && fw % 16 == 0 {
                        let r = self.call(Bswap, from, &[e.va()]);
                        let r = self.un(Op::ZExt, ty, r);
                        let k = self.int(ty, (w - fw) as u128);
                        return Some(To::Inst(Inst::bin(Op::Shl, ty, r, k)));
                    }
                    if fw == 8 {
                        let r = self.un(Op::ZExt, ty, e.va());
                        let k = self.int(ty, (w - 8) as u128);
                        return Some(To::Inst(Inst::bin(Op::Shl, ty, r, k)));
                    }
                }
            }
            Fshl | Fshr => {
                if let Some(k) = fold::splat(self.f, c) {
                    let k = (k % w as u128) as u32;
                    // Always written to the left.
                    if n == Fshr {
                        let k = self.int(ty, (w - k) as u128);
                        return Some(To::Inst(self.intrin(Fshl, ty, &[a, b, k])));
                    }
                    if fold::splat(self.f, c) != Some(k as u128) {
                        let k = self.int(ty, k as u128);
                        return Some(To::Inst(self.intrin(Fshl, ty, &[a, b, k])));
                    }
                    if fold::splat(self.f, b) == Some(0) {
                        let k = self.int(ty, k as u128);
                        return Some(To::Inst(Inst::bin(Op::Shl, ty, a, k)));
                    }
                    if fold::splat(self.f, a) == Some(0) {
                        let k = self.int(ty, (w - k) as u128);
                        return Some(To::Inst(Inst::bin(Op::LShr, ty, b, k)));
                    }
                    if w == 16 && k == 8 && a == b {
                        return Some(To::Inst(self.intrin(Bswap, ty, &[a])));
                    }
                    // A rotation of a rotation.
                    if a == b
                        && let Some((Fshl, x)) = as_intrin(self.f, a)
                        && x[0] == x[1]
                        && let Some(j) = fold::splat(self.f, x[2])
                    {
                        let x = x[0];
                        let k = self.int(ty, (k as u128 + j) % w as u128);
                        return Some(To::Inst(self.intrin(Fshl, ty, &[x, x, k])));
                    }
                }
            }
            USubSat if known => {
                let (x, y) = (self.bits(a), self.bits(b));
                if x.lo >= y.hi {
                    return Some(To::Inst(Inst::bin(Op::Sub, ty, a, b).with(Fl::NUW)));
                }
            }
            UAddSat if known => {
                let (x, y) = (self.bits(a), self.bits(b));
                if x.hi as u128 + y.hi as u128 <= fold::mask(w) {
                    return Some(To::Inst(Inst::bin(Op::Add, ty, a, b).with(Fl::NUW)));
                }
            }
            SAddSat | SSubSat if known => {
                let op = if n == SAddSat { Op::Add } else { Op::Sub };
                let j = Inst::bin(op, ty, a, b);
                if self.wrap_flags(&j).has(Fl::NSW) {
                    return Some(To::Inst(j.with(Fl::NSW)));
                }
            }
            SAddO | UAddO | SSubO | USubO | SMulO | UMulO => return self.overflow(i, n, a, b),
            UCmp | SCmp => {}
            IsConstant if self.opt.last => {
                return Some(To::Val(self.f.iconst(Ty::I1, 0)));
            }
            ObjectSize => {
                let root = self.s.alias.of(self.f, a);
                let size = self.s.alias.object_size(self.ctx, self.f, root.root);
                let min = self.f.as_iconst(b) == Some(1);
                if let Some(s) = size
                    && root.idx == u32::MAX
                    && root.base == root.root
                {
                    let left = if root.off < 0 || root.off as u64 > s { 0 } else { s - root.off as u64 };
                    return Some(To::Val(self.int(ty, left as u128)));
                }
                if self.opt.last {
                    return Some(To::Val(self.int(ty, if min { 0 } else { u128::MAX })));
                }
            }
            ThreadLocalAddress => {}
            _ if ty.scalar().is_float() || (b.is_none() && self.f.ty(a).scalar().is_float()) => {
                return self.float_intrin(i, n, a, b, c);
            }
            _ => return self.vector_intrin(i, n, a, b),
        }
        None
    }

    /// Operations that also tell if they overflow.
    fn overflow(&mut self, i: &Inst, n: Intrinsic, a: Val, b: Val) -> R {
        use Intrinsic::*;
        let ty = self.f.ty(a);
        if is_const(self.f, a) && !is_const(self.f, b) && !matches!(n, SSubO | USubO) {
            return Some(To::Inst(self.intrin(n, i.ty, &[b, a])));
        }
        bits::width(ty)?;
        if ty.is_vec() {
            return None;
        }
        let (op, signed) = match n {
            SAddO => (Op::Add, true),
            UAddO => (Op::Add, false),
            SSubO => (Op::Sub, true),
            USubO => (Op::Sub, false),
            SMulO => (Op::Mul, true),
            _ => (Op::Mul, false),
        };
        let j = Inst::bin(op, ty, a, b);
        let fl = if signed { Fl::NSW } else { Fl::NUW };
        let never = self.wrap_flags(&j).has(fl);
        let (x, y) = (self.bits(a), self.bits(b));
        let always = n == USubO && x.hi < y.lo;
        if never || always {
            let r = self.emit(if never { j.with(fl) } else { j });
            let o = self.f.iconst(Ty::I1, always as u64);
            let u = self.f.poison(i.ty);
            let s = self.emit(Inst::new(Op::InsertValue, i.ty, u.0, r.0, 0));
            return Some(To::Inst(Inst::new(Op::InsertValue, i.ty, s.0, o.0, 1)));
        }
        None
    }
}
