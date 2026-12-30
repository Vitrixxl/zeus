//! Floating point. Nothing here changes a result, the sign of a zero or a NaN unless the flags allow it.
use super::*;
use crate::simplify::{as_intrin, float_nonneg, is_op, mantissa};

impl Cx<'_> {
    fn fbin(&mut self, op: Op, a: Val, b: Val, fl: Fl) -> Val {
        let ty = self.f.ty(a);
        self.emit(Inst::bin(op, ty, a, b).with(fl))
    }
    fn fneg(&mut self, a: Val) -> Val {
        let ty = self.f.ty(a);
        self.emit(Inst::un(Op::FNeg, ty, a))
    }

    pub(super) fn float(&mut self, i: &Inst) -> R {
        let (a, b, ty, fl) = (i.va(), i.vb(), i.ty, i.flags);
        let reassoc = fl.has(Fl::REASSOC | Fl::NSZ);
        let bin = |op, x, y| Some(To::Inst(Inst::bin(op, ty, x, y).with(fl)));
        let neg = |f: &Func, v: Val| is_op(f, v, Op::FNeg).map(|n| n.va());
        if i.op == Op::FNeg {
            let d = *self.f.inst(a);
            if !self.once(a) {
                return None;
            }
            return match d.op {
                Op::FSub if d.flags.has(Fl::NSZ) || fl.has(Fl::NSZ) => {
                    Some(To::Inst(Inst::bin(Op::FSub, ty, d.vb(), d.va()).with(d.flags)))
                }
                // The sign goes into the constant.
                Op::FMul | Op::FDiv if fold::as_f64(self.f, d.vb()).is_some_and(|c| !c.is_nan()) => {
                    let k = self.fneg(d.vb());
                    Some(To::Inst(Inst::bin(d.op, ty, d.va(), k).with(d.flags)))
                }
                Op::FDiv if fold::as_f64(self.f, d.va()).is_some_and(|c| !c.is_nan()) => {
                    let k = self.fneg(d.va());
                    Some(To::Inst(Inst::bin(d.op, ty, k, d.vb()).with(d.flags)))
                }
                _ => None,
            };
        }
        let (ca, cb) = (fold::as_f64(self.f, a), fold::as_f64(self.f, b));
        match i.op {
            Op::FAdd => {
                if let Some(x) = neg(self.f, b) {
                    return bin(Op::FSub, a, x);
                }
                if let Some(x) = neg(self.f, a) {
                    return bin(Op::FSub, b, x);
                }
                // x + y * -k is x - y * k.
                for (x, y) in [(a, b), (b, a)] {
                    let d = *self.f.inst(y);
                    if matches!(d.op, Op::FMul | Op::FDiv)
                        && self.once(y)
                        && fold::as_f64(self.f, d.vb()).is_some_and(|c| c.is_sign_negative() && !c.is_nan())
                    {
                        let k = self.fneg(d.vb());
                        let y = self.fbin(d.op, d.va(), k, d.flags);
                        return bin(Op::FSub, x, y);
                    }
                }
                if reassoc {
                    return self.freassoc(i);
                }
            }
            Op::FSub => {
                if ca.is_some_and(|c| c == 0.0 && (c.is_sign_negative() || fl.has(Fl::NSZ))) {
                    return Some(To::Inst(Inst::un(Op::FNeg, ty, b).with(fl)));
                }
                if cb.is_some_and(|c| !c.is_nan()) {
                    let k = self.fneg(b);
                    return bin(Op::FAdd, a, k);
                }
                if let Some(x) = neg(self.f, b) {
                    return bin(Op::FAdd, a, x);
                }
                if reassoc {
                    let (x, y) = (*self.f.inst(a), *self.f.inst(b));
                    // (x + z) - z, (x + z) - x.
                    if x.op == Op::FAdd {
                        if x.vb() == b {
                            return Some(To::Val(x.va()));
                        }
                        if x.va() == b {
                            return Some(To::Val(x.vb()));
                        }
                    }
                    // a - (a + z), a - (a - z).
                    if y.op == Op::FSub && y.va() == a {
                        return Some(To::Val(y.vb()));
                    }
                    if y.op == Op::FAdd && (y.va() == a || y.vb() == a) {
                        let z = if y.va() == a { y.vb() } else { y.va() };
                        return Some(To::Inst(Inst::un(Op::FNeg, ty, z).with(fl)));
                    }
                    return self.freassoc(i);
                }
            }
            Op::FMul => {
                if cb == Some(-1.0) {
                    return Some(To::Inst(Inst::un(Op::FNeg, ty, a).with(fl)));
                }
                if let Some(x) = neg(self.f, a) {
                    if let Some(y) = neg(self.f, b) {
                        return bin(Op::FMul, x, y);
                    }
                    if cb.is_some_and(|c| !c.is_nan()) {
                        let k = self.fneg(b);
                        return bin(Op::FMul, x, k);
                    }
                }
                if let (Some((Intrinsic::Fabs, x)), Some((Intrinsic::Fabs, y))) = (as_intrin(self.f, a), as_intrin(self.f, b)) {
                    let (x, y) = (x[0], y[0]);
                    if x == y {
                        return bin(Op::FMul, x, x);
                    }
                }
                if fl.has(Fl::REASSOC | Fl::NNAN) && a == b {
                    if let Some((Intrinsic::Sqrt, x)) = as_intrin(self.f, a) {
                        return Some(To::Val(x[0]));
                    }
                }
                if fl.has(Fl::REASSOC) {
                    return self.freassoc(i);
                }
            }
            Op::FDiv => {
                if let (Some(x), Some(y)) = (neg(self.f, a), neg(self.f, b)) {
                    return bin(Op::FDiv, x, y);
                }
                if let Some(c) = cb {
                    if c == -1.0 {
                        return Some(To::Inst(Inst::un(Op::FNeg, ty, a).with(fl)));
                    }
                    // By a power of two, or when asked not to care.
                    let r = 1.0 / c;
                    let e = ty.scalar();
                    let back = fold::to_f64(if e.bits() <= 64 { e } else { Ty::F64 }, fold::from_f64(if e.bits() <= 64 { e } else { Ty::F64 }, r));
                    let normal = |x: f64| match e {
                        Ty::F64 => x.is_normal(),
                        Ty::F32 => (x as f32).is_normal(),
                        _ => false,
                    };
                    let exact = normal(c) && normal(r) && c.to_bits() & ((1 << 52) - 1) == 0;
                    if exact || fl.has(Fl::ARCP) && normal(c) && normal(back) {
                        let k = fold::float(self.f, ty, r);
                        return bin(Op::FMul, a, k);
                    }
                    if let Some(x) = neg(self.f, a) {
                        let k = self.fneg(b);
                        return bin(Op::FDiv, x, k);
                    }
                    if fl.has(Fl::REASSOC) && fl.has(Fl::ARCP) {
                        // (x * k) / c
                        if let Some(d) = is_op(self.f, a, Op::FMul)
                            && let Some(k) = fold::as_f64(self.f, d.vb())
                            && self.once(a)
                            && normal(k / c)
                        {
                            let k = fold::float(self.f, ty, k / c);
                            return bin(Op::FMul, d.va(), k);
                        }
                    }
                }
                if fl.has(Fl::REASSOC) && fl.has(Fl::ARCP) {
                    let (x, y) = (*self.f.inst(a), *self.f.inst(b));
                    // (x / y) / z is x / (y * z); x / (y / z) is x * z / y.
                    if x.op == Op::FDiv && self.once(a) {
                        let d = self.fbin(Op::FMul, x.vb(), b, fl);
                        return bin(Op::FDiv, x.va(), d);
                    }
                    if y.op == Op::FDiv && self.once(b) {
                        let n = self.fbin(Op::FMul, a, y.vb(), fl);
                        return bin(Op::FDiv, n, y.va());
                    }
                }
            }
            _ => {}
        }
        None
    }

    /// Constants together, common factors out. The flags allow any order.
    fn freassoc(&mut self, i: &Inst) -> R {
        let (a, b, ty, fl) = (i.va(), i.vb(), i.ty, i.flags);
        let bin = |op, x, y| Some(To::Inst(Inst::bin(op, ty, x, y).with(fl)));
        let free = |f: &Func, v: Val, op: Op| is_op(f, v, op).filter(|d| d.flags.has(Fl::REASSOC));
        let konst = |f: &Func, v: Val| fold::as_f64(f, v).filter(|c| c.is_finite());
        if matches!(i.op, Op::FAdd | Op::FMul) {
            if let Some(k) = konst(self.f, b)
                && let Some(d) = free(self.f, a, i.op)
                && let Some(c) = konst(self.f, d.vb())
            {
                let _ = (k, c);
                let r = self.fbin(i.op, d.vb(), b, fl);
                return bin(i.op, d.va(), r);
            }
            for (x, y) in [(a, b), (b, a)] {
                if let Some(d) = free(self.f, x, i.op)
                    && konst(self.f, d.vb()).is_some()
                    && konst(self.f, y).is_none()
                    && self.once(x)
                {
                    let r = self.fbin(i.op, d.va(), y, fl);
                    return bin(i.op, r, d.vb());
                }
            }
        }
        if i.op != Op::FMul {
            // x * y + x * z, x * k + x.
            let split = |f: &Func, v: Val| free(f, v, Op::FMul).map(|d| (d.va(), d.vb()));
            let (p, q) = (split(self.f, a), split(self.f, b));
            if let (Some((x, y)), Some((u, v))) = (p, q)
                && self.once(a)
                && self.once(b)
            {
                for (x, y) in [(x, y), (y, x)] {
                    for (u, v) in [(u, v), (v, u)] {
                        if x == u {
                            let s = self.fbin(i.op, y, v, fl);
                            return bin(Op::FMul, x, s);
                        }
                    }
                }
            }
            if let Some((x, k)) = p
                && x == b
                && let Some(k) = konst(self.f, k)
            {
                let k = fold::float(self.f, ty, if i.op == Op::FAdd { k + 1.0 } else { k - 1.0 });
                return bin(Op::FMul, x, k);
            }
            if let Some((x, k)) = q
                && x == a
                && let Some(k) = konst(self.f, k)
            {
                let k = fold::float(self.f, ty, if i.op == Op::FAdd { k + 1.0 } else { 1.0 - k });
                return bin(Op::FMul, x, k);
            }
        }
        None
    }

    pub(super) fn fcmp(&mut self, i: &Inst) -> R {
        let (p, a, b) = (i.fpred(), i.va(), i.vb());
        let vt = self.f.ty(a);
        let e = vt.scalar();
        let cmp = |p: FPred, x: Val, y: Val| Some(To::Inst(Inst { sub: p as u16, a: x.0, b: y.0, ..*i }));
        let k = fold::as_f64(self.f, b);
        let d = *self.f.inst(a);
        if let Some(k) = k {
            // One zero.
            if k == 0.0 && k.is_sign_negative() {
                let z = self.f.zero(vt);
                return cmp(p, a, z);
            }
            if matches!(p, FPred::Ord | FPred::Uno) && k != 0.0 {
                let z = self.f.zero(vt);
                return cmp(p, a, z);
            }
        }
        if matches!(p, FPred::Ord | FPred::Uno) {
            if a == b {
                let z = self.f.zero(vt);
                return cmp(p, a, z);
            }
            // A NaN stays one through these.
            if matches!(d.op, Op::FNeg | Op::FpExt) || matches!(as_intrin(self.f, a), Some((Intrinsic::Fabs, _))) {
                let x = if d.op == Op::Intrin { self.f.args(a)[0] } else { d.va() };
                let t = self.f.ty(x);
                if k.is_some() {
                    let z = self.f.zero(t);
                    return cmp(p, x, z);
                }
            }
        }
        let y = *self.f.inst(b);
        if d.op == Op::FNeg {
            if y.op == Op::FNeg {
                return cmp(p.swapped(), d.va(), y.va());
            }
            if k.is_some() {
                let n = self.fneg(b);
                return cmp(p.swapped(), d.va(), n);
            }
        }
        if d.op == Op::FpExt {
            if y.op == Op::FpExt && self.f.ty(y.va()) == self.f.ty(d.va()) {
                return cmp(p, d.va(), y.va());
            }
            let t = self.f.ty(d.va());
            if let Some(k) = k
                && t.scalar().bits() <= 64
            {
                let r = fold::from_f64(t.scalar(), k);
                if fold::to_f64(t.scalar(), r) == k {
                    let k = fold::float(self.f, t, k);
                    return cmp(p, d.va(), k);
                }
            }
        }
        if let Some((Intrinsic::Fabs, x)) = as_intrin(self.f, a)
            && k == Some(0.0)
        {
            let x = x[0];
            // |x| against 0: only equal or greater.
            let q = match p {
                FPred::Ogt | FPred::One => FPred::One,
                FPred::Ugt | FPred::Une => FPred::Une,
                FPred::Oeq | FPred::Ole => FPred::Oeq,
                FPred::Ueq | FPred::Ule => FPred::Ueq,
                FPred::Oge => FPred::Ord,
                FPred::Ult => FPred::Uno,
                FPred::Olt => return Some(To::Val(fold::int(self.f, i.ty, 0))),
                FPred::Uge => return Some(To::Val(fold::int(self.f, i.ty, 1))),
                q => q,
            };
            return cmp(q, x, b);
        }
        // Integers: compare them as such.
        if matches!(d.op, Op::SiToFp | Op::UiToFp) {
            let t = self.f.ty(d.va());
            let w = t.scalar().bits();
            let signed = d.op == Op::SiToFp;
            let exact = w - signed as u32 <= mantissa(e);
            let q = match p as u16 & 7 {
                1 => IPred::Eq,
                2 => IPred::Sgt,
                3 => IPred::Sge,
                4 => IPred::Slt,
                5 => IPred::Sle,
                6 => IPred::Ne,
                // Ordered or not: the other side alone says it.
                n if crate::simplify::not_nan(self.f, b, 2) => return Some(To::Val(fold::int(self.f, i.ty, (n == 7) as u128))),
                _ => {
                    let z = self.f.zero(vt);
                    return cmp(p, b, z);
                }
            };
            let q = if signed { q } else { super::cmp::unsigned(q) };
            let icmp = |x: Val, y: Val, q: IPred| Some(To::Inst(Inst { sub: q as u16, ..Inst::bin(Op::ICmp, i.ty, x, y) }));
            if exact && y.op == d.op && self.f.ty(y.va()) == t {
                return icmp(d.va(), y.va(), q);
            }
            if exact && let Some(k) = k && w <= 64 {
                let yes = |cx: &mut Self, r: bool| Some(To::Val(fold::int(cx.f, i.ty, r as u128)));
                if k.is_nan() {
                    return None;
                }
                // Limits of the type.
                let (lo, hi) = if signed {
                    (-(2f64.powi(w as i32 - 1)), 2f64.powi(w as i32 - 1))
                } else {
                    (0.0, 2f64.powi(w as i32))
                };
                if k >= hi {
                    return yes(self, matches!(q, IPred::Slt | IPred::Sle | IPred::Ult | IPred::Ule | IPred::Ne));
                }
                if k < lo {
                    return yes(self, matches!(q, IPred::Sgt | IPred::Sge | IPred::Ugt | IPred::Uge | IPred::Ne));
                }
                let r = k.trunc();
                let n = self.int(t, r as i128 as u128);
                if r == k {
                    return icmp(d.va(), n, q);
                }
                // Between two integers.
                let up = k < 0.0;
                let q = match q {
                    IPred::Eq => return yes(self, false),
                    IPred::Ne => return yes(self, true),
                    // x < k: x <= trunc for k > 0, x < trunc for k < 0.
                    IPred::Slt | IPred::Sle => if up { IPred::Slt } else { IPred::Sle },
                    IPred::Ult | IPred::Ule => IPred::Ule,
                    IPred::Sgt | IPred::Sge => if up { IPred::Sge } else { IPred::Sgt },
                    _ => IPred::Ugt,
                };
                return icmp(d.va(), n, q);
            }
        }
        // A difference against zero.
        if d.op == Op::FSub && k == Some(0.0) && self.once(a) && (i.flags.has(Fl::NINF) || d.flags.has(Fl::NINF)) {
            return cmp(p, d.va(), d.vb());
        }
        None
    }

    pub(super) fn float_intrin(&mut self, i: &Inst, n: Intrinsic, a: Val, b: Val, c: Val) -> R {
        use Intrinsic::*;
        let (ty, fl) = (i.ty, i.flags);
        let d = *self.f.inst(a);
        let ka = fold::as_f64(self.f, a);
        let kb = if b.is_some() { fold::as_f64(self.f, b) } else { None };
        // Extended for nothing.
        if matches!(n, Fabs | Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven) && d.op == Op::FpExt && self.once(a) {
            let t = self.f.ty(d.va());
            if t.scalar() == Ty::F32 {
                let x = self.call(n, t, &[d.va()]);
                return Some(To::Inst(Inst::un(Op::FpExt, ty, x)));
            }
        }
        match n {
            Fabs => {
                if d.op == Op::FNeg {
                    return Some(To::Inst(self.intrin(Fabs, ty, &[d.va()]).with(fl)));
                }
                if let Some((Copysign, x)) = as_intrin(self.f, a) {
                    let x = x[0];
                    return Some(To::Inst(self.intrin(Fabs, ty, &[x]).with(fl)));
                }
                if d.op == Op::FMul && d.a == d.b && fl.has(Fl::NNAN) {
                    return Some(To::Val(a));
                }
            }
            Copysign => {
                if let Some(k) = kb {
                    let x = self.call(Fabs, ty, &[a]);
                    return Some(if k.is_sign_negative() { To::Inst(Inst::un(Op::FNeg, ty, x)) } else { To::Val(x) });
                }
                // The sign of the first does not matter.
                if d.op == Op::FNeg || matches!(as_intrin(self.f, a), Some((Fabs | Copysign, _))) {
                    let x = if d.op == Op::FNeg { d.va() } else { self.f.args(a)[0] };
                    return Some(To::Inst(self.intrin(Copysign, ty, &[x, b])));
                }
                if float_nonneg(self.f, b) && !matches!(as_intrin(self.f, b), Some((Fabs, _))) && kb.is_none() && self.f.op(b) == Op::UiToFp {
                    return Some(To::Inst(self.intrin(Fabs, ty, &[a])));
                }
            }
            Cos | Cosh => {
                if d.op == Op::FNeg || matches!(as_intrin(self.f, a), Some((Fabs, _))) {
                    let x = if d.op == Op::FNeg { d.va() } else { self.f.args(a)[0] };
                    return Some(To::Inst(self.intrin(n, ty, &[x]).with(fl)));
                }
            }
            Pow => return self.pow(i, a, b),
            Powi => {
                let k = self.f.as_sconst(b)?;
                return match k {
                    0 => Some(To::Val(fold::float(self.f, ty, 1.0))),
                    1 => Some(To::Val(a)),
                    2 => Some(To::Inst(Inst::bin(Op::FMul, ty, a, a).with(fl))),
                    3 => {
                        let s = self.fbin(Op::FMul, a, a, fl);
                        Some(To::Inst(Inst::bin(Op::FMul, ty, s, a).with(fl)))
                    }
                    4 => {
                        let s = self.fbin(Op::FMul, a, a, fl);
                        Some(To::Inst(Inst::bin(Op::FMul, ty, s, s).with(fl)))
                    }
                    -1 => {
                        let one = fold::float(self.f, ty, 1.0);
                        Some(To::Inst(Inst::bin(Op::FDiv, ty, one, a).with(fl)))
                    }
                    _ => None,
                };
            }
            FMulAdd | Fma => {
                if kb == Some(1.0) {
                    return Some(To::Inst(Inst::bin(Op::FAdd, ty, a, c).with(fl)));
                }
                if ka == Some(1.0) {
                    return Some(To::Inst(Inst::bin(Op::FAdd, ty, b, c).with(fl)));
                }
                // Nothing added: -0 changes nothing, and 0 only turns -0 into 0, which a square is not.
                if fold::as_f64(self.f, c).is_some_and(|k| k == 0.0 && (k.is_sign_negative() || a == b || fl.has(Fl::NSZ))) {
                    return Some(To::Inst(Inst::bin(Op::FMul, ty, a, b).with(fl)));
                }
                let (x, y) = (is_op(self.f, a, Op::FNeg), is_op(self.f, b, Op::FNeg));
                if let (Some(x), Some(y)) = (x, y) {
                    return Some(To::Inst(self.intrin(n, ty, &[x.va(), y.va(), c]).with(fl)));
                }
            }
            MinNum | MaxNum | Minimum | Maximum => {
                if ka.is_some() && kb.is_none() {
                    return Some(To::Inst(self.intrin(n, ty, &[b, a]).with(fl)));
                }
                if let Some(k) = kb {
                    if k.is_nan() {
                        return Some(To::Val(if matches!(n, MinNum | MaxNum) { a } else { b }));
                    }
                    if let Some((m, x)) = as_intrin(self.f, a)
                        && m == n
                        && let Some(j) = fold::as_f64(self.f, x[1])
                    {
                        let x = x[0];
                        let k = if matches!(n, MinNum | Minimum) == (k < j) { k } else { j };
                        let k = fold::float(self.f, ty, k);
                        return Some(To::Inst(self.intrin(n, ty, &[x, k]).with(fl)));
                    }
                }
            }
            Sqrt => {
                // sqrt(x * x) is |x|, when infinities and lost bits do not matter.
                if fl.has(Fl::REASSOC | Fl::NNAN) && d.op == Op::FMul && d.a == d.b {
                    return Some(To::Inst(self.intrin(Fabs, ty, &[d.va()]).with(fl)));
                }
            }
            Exp | Exp2 | Exp10 | Log | Log2 | Log10 => {
                if fl.has(Fl::REASSOC) || fl.has(Fl::AFN) {
                    let inverse = match n {
                        Exp => Log,
                        Exp2 => Log2,
                        Exp10 => Log10,
                        Log => Exp,
                        Log2 => Exp2,
                        _ => Exp10,
                    };
                    if let Some((m, x)) = as_intrin(self.f, a)
                        && m == inverse
                        && fl.has(Fl::REASSOC)
                    {
                        return Some(To::Val(x[0]));
                    }
                }
                // 2^n of an integer: an exponent.
                if n == Exp2 && matches!(d.op, Op::SiToFp | Op::UiToFp) && !ty.is_vec() {
                    let t = self.f.ty(d.va());
                    let w = t.bits();
                    if d.op == Op::SiToFp && w <= 32 || w < 32 {
                        let k = if w < 32 {
                            self.un(if d.op == Op::SiToFp { Op::SExt } else { Op::ZExt }, Ty::I32, d.va())
                        } else {
                            d.va()
                        };
                        let one = fold::float(self.f, ty, 1.0);
                        return Some(To::Inst(self.intrin(Ldexp, ty, &[one, k]).with(fl)));
                    }
                }
            }
            IsFpClass => {
                let mask = self.f.as_iconst(b)? & 0x3ff;
                let z = self.f.zero(self.f.ty(a));
                let test = |p: FPred, x: Val, y: Val| Some(To::Inst(Inst { sub: p as u16, ..Inst::bin(Op::FCmp, ty, x, y) }));
                match mask {
                    0 => return Some(To::Val(fold::int(self.f, ty, 0))),
                    0x3ff => return Some(To::Val(fold::int(self.f, ty, 1))),
                    3 => return test(FPred::Uno, a, z),
                    0x3fc => return test(FPred::Ord, a, z),
                    0x60 => return test(FPred::Oeq, a, z),
                    0x204 | 0x207 | 0x1f8 | 0x1fb if self.f.ty(a).scalar().bits() <= 64 => {
                        let t = self.f.ty(a);
                        let x = self.call(Fabs, t, &[a]);
                        let inf = fold::float(self.f, t, f64::INFINITY);
                        let p = match mask {
                            0x204 => FPred::Oeq,
                            0x207 => FPred::Ueq,
                            0x1f8 => FPred::One,
                            _ => FPred::Une,
                        };
                        return test(p, x, inf);
                    }
                    _ => {}
                }
            }
            _ => {}
        }
        None
    }

    /// Powers that are something simpler.
    pub(super) fn pow(&mut self, i: &Inst, a: Val, b: Val) -> R {
        use Intrinsic::*;
        let (ty, fl) = (i.ty, i.flags);
        let k = fold::as_f64(self.f, b);
        let base = fold::as_f64(self.f, a);
        if let Some(k) = k {
            if k == 0.0 {
                return Some(To::Val(fold::float(self.f, ty, 1.0)));
            }
            if k == 1.0 {
                return Some(To::Val(a));
            }
            if k == 2.0 {
                return Some(To::Inst(Inst::bin(Op::FMul, ty, a, a).with(fl)));
            }
            if k == -1.0 {
                let one = fold::float(self.f, ty, 1.0);
                return Some(To::Inst(Inst::bin(Op::FDiv, ty, one, a).with(fl)));
            }
            // pow(-0, .5) is +0 and pow(-inf, .5) is +inf: sqrt says otherwise.
            if k == 0.5 && fl.has(Fl::NINF) {
                let s = self.intrin(Sqrt, ty, &[a]).with(fl);
                if fl.has(Fl::NSZ) {
                    return Some(To::Inst(s));
                }
                let s = self.emit(s);
                return Some(To::Inst(self.intrin(Fabs, ty, &[s])));
            }
            // Small integers, rounding differently.
            if fl.has(Fl::AFN) && k.fract() == 0.0 && k.abs() <= 32.0 {
                let n = k.abs() as u32;
                let mut acc = Val::NONE;
                let mut p = a;
                let mut m = n;
                while m != 0 {
                    if m & 1 != 0 {
                        acc = if acc.is_none() { p } else { self.fbin(Op::FMul, acc, p, fl) };
                    }
                    m >>= 1;
                    if m != 0 {
                        p = self.fbin(Op::FMul, p, p, fl);
                    }
                }
                if k > 0.0 {
                    return Some(To::Val(acc));
                }
                let one = fold::float(self.f, ty, 1.0);
                return Some(To::Inst(Inst::bin(Op::FDiv, ty, one, acc).with(fl)));
            }
            if fl.has(Fl::AFN | Fl::NINF | Fl::NNAN | Fl::NSZ) && k.abs().fract() == 0.5 && k.abs() <= 8.5 && k != 0.5 {
                let whole = fold::float(self.f, ty, k.abs() - 0.5);
                let p = self.call_fl(Pow, ty, &[a, whole], fl);
                let s = self.call_fl(Sqrt, ty, &[a], fl);
                let r = self.fbin(Op::FMul, p, s, fl);
                if k > 0.0 {
                    return Some(To::Val(r));
                }
                let one = fold::float(self.f, ty, 1.0);
                return Some(To::Inst(Inst::bin(Op::FDiv, ty, one, r).with(fl)));
            }
        }
        if base == Some(1.0) {
            return Some(To::Val(a));
        }
        if base == Some(2.0) {
            return Some(To::Inst(self.intrin(Exp2, ty, &[b]).with(fl)));
        }
        None
    }

    fn call_fl(&mut self, n: Intrinsic, ty: Ty, args: &[Val], fl: Fl) -> Val {
        let i = self.intrin(n, ty, args).with(fl);
        self.emit(i)
    }
}
