//! Comparisons of integers and pointers.
use super::int::{as_add_const, with_const};
use super::*;
use crate::simplify::{as_intrin, as_neg, as_not, icmp as known_cmp, is_const, is_num};

impl Cx<'_> {
    fn cmp(&mut self, p: IPred, a: Val, b: Val) -> R {
        let t = self.f.ty(a).with_scalar(Ty::I1);
        Some(To::Inst(Inst { sub: p as u16, ..Inst::bin(Op::ICmp, t, a, b) }))
    }
    pub(super) fn emit_cmp(&mut self, p: IPred, a: Val, b: Val) -> Val {
        let t = self.f.ty(a).with_scalar(Ty::I1);
        self.emit(Inst { sub: p as u16, ..Inst::bin(Op::ICmp, t, a, b) })
    }

    /// Is `a pred b` settled here?
    pub(crate) fn decide(&mut self, p: IPred, a: Val, b: Val) -> Option<bool> {
        let t = Table { s: self.s, block: self.block };
        known_cmp(self.ctx, self.f, &t, p, a, b).or_else(|| self.implied(p, a, b))
    }

    pub(super) fn icmp(&mut self, i: &Inst) -> R {
        let (p, a, b) = (i.ipred(), i.va(), i.vb());
        let vt = self.f.ty(a);
        let yes = |cx: &mut Self, r: bool| Some(To::Val(fold::int(cx.f, i.ty, r as u128)));
        if let Some(r) = self.implied(p, a, b) {
            return yes(self, r);
        }
        let eq = matches!(p, IPred::Eq | IPred::Ne);
        if let Some(k) = fold::splat(self.f, b) {
            if let Some(r) = self.icmp_const(i, p, a, k) {
                return Some(r);
            }
        } else if vt.is_ptr() && self.f.op(b).is_const() {
            // Against the address of a global.
            return self.icmp_ptr(p, a, b);
        }
        if vt.scalar().is_ptr() {
            return self.icmp_ptr(p, a, b);
        }
        // Addresses read as numbers: the ends of Rust's slices.
        if vt == Ty::I64
            && let (Some(x), Some(y)) = (crate::simplify::is_op(self.f, a, Op::PtrToInt), crate::simplify::is_op(self.f, b, Op::PtrToInt))
            && self.f.ty(x.va()) == Ty::PTR
            && self.f.ty(y.va()) == Ty::PTR
        {
            return self.cmp(p, x.va(), y.va());
        }
        if is_const(self.f, b) {
            return None;
        }
        // x < x + k says if the sum went past the end: x < -k, or for signed numbers x < min - k.
        if !eq && vt.is_int() {
            for (x, y, p) in [(a, b, p), (b, a, p.swapped())] {
                if let Some((v, k)) = with_const(self.f, y, Op::Add)
                    && v == x
                    && k != 0
                {
                    let w = vt.bits();
                    let from = if p.is_signed() { 1 << (w - 1) } else { 0u128 };
                    let n = self.int(vt, from.wrapping_sub(k) & fold::mask(w));
                    let less = matches!(p, IPred::Ult | IPred::Ule | IPred::Slt | IPred::Sle);
                    let q = match (p.is_signed(), less) {
                        (false, true) => IPred::Ult,
                        (false, false) => IPred::Uge,
                        (true, true) => IPred::Slt,
                        (true, false) => IPred::Sge,
                    };
                    return self.cmp(q, x, n);
                }
            }
        }
        // Equal but for the order: known bits may settle signedness.
        if p.is_signed() && bits::width(vt).is_some() {
            let (x, y) = (self.bits(a), self.bits(b));
            if x.nonneg() && y.nonneg() || x.neg() && y.neg() {
                let u = match p {
                    IPred::Slt => IPred::Ult,
                    IPred::Sle => IPred::Ule,
                    IPred::Sgt => IPred::Ugt,
                    _ => IPred::Uge,
                };
                return self.cmp(u, a, b);
            }
        }
        // Bounds that touch: x < y with x at its largest... becomes a test for equality.
        if !eq && bits::width(vt).is_some() {
            let (x, y) = (self.bits(a), self.bits(b));
            let r = match p {
                IPred::Uge if x.hi == y.lo => Some(IPred::Eq),
                IPred::Ule if x.lo == y.hi => Some(IPred::Eq),
                IPred::Ult if x.lo == y.hi.wrapping_sub(1) && y.hi > 0 && false => Some(IPred::Ne),
                IPred::Ugt if x.lo == y.lo && y.lo == y.hi => Some(IPred::Ne),
                _ => None,
            };
            if let Some(r) = r {
                return self.cmp(r, a, b);
            }
            // Never equal here: the strict form.
            if matches!(p, IPred::Uge | IPred::Ule | IPred::Sge | IPred::Sle) && self.implied(IPred::Ne, a, b) == Some(true) {
                let s = match p {
                    IPred::Uge => IPred::Ugt,
                    IPred::Ule => IPred::Ult,
                    IPred::Sge => IPred::Sgt,
                    _ => IPred::Slt,
                };
                return self.cmp(s, a, b);
            }
        }
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        // The same conversion on both sides.
        if x.op == y.op && matches!(x.op, Op::ZExt | Op::SExt) && self.f.ty(x.va()) == self.f.ty(y.va()) {
            let q = if x.op == Op::ZExt || self.f.ty(x.va()).scalar() == Ty::I1 && !p.is_signed() { unsigned(p) } else { p };
            return self.cmp(q, x.va(), y.va());
        }
        if matches!((x.op, y.op), (Op::ZExt, Op::ZExt) | (Op::SExt, Op::SExt)) {
            // Different widths: the shorter one extended less.
            let (s, t) = (self.f.ty(x.va()), self.f.ty(y.va()));
            if self.once(a) && self.once(b) {
                let q = if x.op == Op::ZExt { unsigned(p) } else { p };
                if s.scalar().bits() < t.scalar().bits() {
                    let v = self.un(x.op, t, x.va());
                    return self.cmp(q, v, y.va());
                }
                let v = self.un(x.op, s, y.va());
                return self.cmp(q, x.va(), v);
            }
        }
        // One side extended, the other one small enough: compare the narrow values.
        for (d, v, o, q) in [(&x, a, b, p), (&y, b, a, p.swapped())] {
            if d.op == Op::ZExt && self.once(v) && (eq || !p.is_signed()) && bits::width(vt).is_some() && !is_const(self.f, o) {
                let t = self.f.ty(d.va());
                if t.scalar().bits() >= 8 && self.bits(o).hi as u128 <= fold::mask(t.scalar().bits()) {
                    let o = self.un(Op::Trunc, t, o);
                    return self.cmp(q, d.va(), o);
                }
            }
        }
        if x.op == Op::Trunc && y.op == Op::Trunc && self.f.ty(x.va()) == self.f.ty(y.va()) && self.once(a) && self.once(b) {
            // Nothing cut on either side.
            let need = if p.is_signed() { Fl::NSW } else { Fl::NUW };
            if x.flags.has(need) && y.flags.has(need) {
                return self.cmp(p, x.va(), y.va());
            }
        }
        // The same thing added to, or subtracted from both sides.
        let keep = |f: Fl| eq || f.has(if p.is_signed() { Fl::NSW } else { Fl::NUW });
        for (o, d, other, q) in [(a, &x, b, p), (b, &y, a, p.swapped())] {
            // d q other
            let _ = o;
            if matches!(d.op, Op::Add | Op::Or) && (d.op == Op::Add || d.flags.has(Fl::DISJOINT)) {
                let fl = if d.op == Op::Or { Fl::NUW } else { d.flags };
                let ok = eq || fl.has(if p.is_signed() { Fl::NSW } else { Fl::NUW }) && !(d.op == Op::Or && p.is_signed());
                if ok {
                    for (u, v) in [(d.va(), d.vb()), (d.vb(), d.va())] {
                        if u == other {
                            let z = self.f.zero(vt);
                            return self.cmp(q, v, z);
                        }
                    }
                }
                // x + c <u x: did it wrap?
                if d.op == Op::Add && !eq && !p.is_signed() && d.va() == other {
                    if let Some(c) = fold::splat(self.f, d.vb()) {
                        let w = vt.scalar().bits();
                        // x + c < x if x > ~c.
                        if q == IPred::Ult && c != 0 {
                            let k = self.int(vt, !c);
                            return self.cmp(IPred::Ugt, other, k);
                        }
                        if q == IPred::Uge && c != 0 {
                            let k = self.int(vt, !c);
                            return self.cmp(IPred::Ule, other, k);
                        }
                        let _ = w;
                    }
                }
            }
            if d.op == Op::Sub && d.va() == other {
                // y - z q y
                if eq {
                    let z = self.f.zero(vt);
                    return self.cmp(q, d.vb(), z);
                }
                if d.flags.has(Fl::NSW) && p.is_signed() {
                    let z = self.f.zero(vt);
                    return self.cmp(q.swapped(), d.vb(), z);
                }
                // y - z >u y if z >u y.
                if q == IPred::Ugt {
                    return self.cmp(IPred::Ugt, d.vb(), other);
                }
                if q == IPred::Ule {
                    return self.cmp(IPred::Ule, d.vb(), other);
                }
            }
            if d.op == Op::Xor && eq {
                for (u, v) in [(d.va(), d.vb()), (d.vb(), d.va())] {
                    if u == other {
                        let z = self.f.zero(vt);
                        return self.cmp(q, v, z);
                    }
                }
            }
            // (y & z) == y: no bit out of z. With z constant: (y & ~z) == 0.
            if d.op == Op::And && eq && d.va() == other && self.once(o) && is_num(self.f, d.vb()) {
                let n = self.not(d.vb());
                let r = self.bin(Op::And, other, n);
                let z = self.f.zero(vt);
                return self.cmp(q, r, z);
            }
            if d.op == Op::Or && eq && d.va() == other && self.once(o) && is_num(self.f, d.vb()) {
                let r = self.bin(Op::And, other, d.vb());
                return self.cmp(q, r, d.vb());
            }
            // x % n == x is x < n.
            if d.op == Op::URem && eq && d.va() == other {
                let r = if q == IPred::Eq { IPred::Ult } else { IPred::Uge };
                return self.cmp(r, other, d.vb());
            }
            // min(x, y) == x and the like.
            if d.op == Op::Intrin && eq {
                let (n, args) = as_intrin(self.f, o)?;
                if matches!(n, Intrinsic::SMin | Intrinsic::SMax | Intrinsic::UMin | Intrinsic::UMax) && args.contains(&other) {
                    let z = if args[0] == other { args[1] } else { args[0] };
                    let r = match n {
                        Intrinsic::SMin => IPred::Sle,
                        Intrinsic::SMax => IPred::Sge,
                        Intrinsic::UMin => IPred::Ule,
                        _ => IPred::Uge,
                    };
                    return self.cmp(if q == IPred::Eq { r } else { r.inverse() }, other, z);
                }
            }
        }
        if x.op == y.op && matches!(x.op, Op::Add | Op::Sub | Op::Xor | Op::Mul | Op::Shl | Op::And) {
            let once = self.once(a) || self.once(b);
            match x.op {
                Op::Add if keep(x.flags) && keep(y.flags) => {
                    for (u, v) in [(x.va(), x.vb()), (x.vb(), x.va())] {
                        for (s, t) in [(y.va(), y.vb()), (y.vb(), y.va())] {
                            if v == t {
                                return self.cmp(p, u, s);
                            }
                        }
                    }
                }
                Op::Sub if keep(x.flags) && keep(y.flags) => {
                    if x.b == y.b {
                        return self.cmp(p, x.va(), y.va());
                    }
                    if x.a == y.a {
                        return self.cmp(p.swapped(), x.vb(), y.vb());
                    }
                }
                Op::Xor if eq => {
                    for (u, v) in [(x.va(), x.vb()), (x.vb(), x.va())] {
                        for (s, t) in [(y.va(), y.vb()), (y.vb(), y.va())] {
                            if v == t {
                                return self.cmp(p, u, s);
                            }
                        }
                    }
                }
                Op::Mul | Op::Shl if x.b == y.b && keep(x.flags) && keep(y.flags) => {
                    let c = fold::splat(self.f, x.vb());
                    let pos = c.is_some_and(|c| c != 0 && (!p.is_signed() || fold::sx(c, vt.scalar().bits()) > 0) || x.op == Op::Shl);
                    let odd = c.is_some_and(|c| c & 1 == 1);
                    let fl = Fl(x.flags.0 & y.flags.0);
                    if pos && (!eq || fl.any(Fl::NUW | Fl::NSW) || x.op == Op::Mul && odd) {
                        return self.cmp(p, x.va(), y.va());
                    }
                }
                Op::And if eq && once && x.b == y.b => {
                    // (u & m) == (v & m) is ((u ^ v) & m) == 0.
                    let r = self.bin(Op::Xor, x.va(), y.va());
                    let r = self.bin(Op::And, r, x.vb());
                    let z = self.f.zero(vt);
                    return self.cmp(p, r, z);
                }
                _ => {}
            }
        }
        // x - 1 >= y and x + 1 <= y: strict comparisons.
        for (d, other, q) in [(a, b, p), (b, a, p.swapped())] {
            if let Some((v, c, fl)) = as_add_const(self.f, d) {
                let w = vt.scalar().bits();
                let c = fold::sx(c, w);
                let r = match q {
                    IPred::Sle if c == 1 && fl.has(Fl::NSW) => IPred::Slt,
                    IPred::Sgt if c == 1 && fl.has(Fl::NSW) => IPred::Sge,
                    IPred::Sge if c == -1 && fl.has(Fl::NSW) => IPred::Sgt,
                    IPred::Slt if c == -1 && fl.has(Fl::NSW) => IPred::Sle,
                    IPred::Ule if c == 1 && fl.has(Fl::NUW) => IPred::Ult,
                    IPred::Ugt if c == 1 && fl.has(Fl::NUW) => IPred::Uge,
                    _ => continue,
                };
                return self.cmp(r, v, other);
            }
        }
        // Negations on both sides.
        if let (Some(u), Some(v)) = (as_not(self.f, a), as_not(self.f, b)) {
            return self.cmp(p.swapped(), u, v);
        }
        if eq && let (Some(u), Some(v)) = (as_neg(self.f, a), as_neg(self.f, b)) {
            return self.cmp(p, u, v);
        }
        // Booleans.
        if vt.scalar() == Ty::I1 {
            let t = i.ty;
            let (op, inv) = match p {
                IPred::Ne => (Op::Xor, None),
                IPred::Eq => {
                    let r = self.bin(Op::Xor, a, b);
                    let ones = fold::all_ones(self.f, t);
                    return Some(To::Inst(Inst::bin(Op::Xor, t, r, ones)));
                }
                IPred::Ult | IPred::Sgt => (Op::And, Some(a)),
                IPred::Ugt | IPred::Slt => (Op::And, Some(b)),
                IPred::Ule | IPred::Sge => (Op::Or, Some(a)),
                IPred::Uge | IPred::Sle => (Op::Or, Some(b)),
            };
            let (u, v) = match inv {
                None => (a, b),
                Some(n) => (self.not(n), if n == a { b } else { a }),
            };
            return Some(To::Inst(Inst::bin(op, t, u, v)));
        }
        None
    }

    /// Against a number.
    fn icmp_const(&mut self, i: &Inst, p: IPred, a: Val, k: u128) -> R {
        let vt = self.f.ty(a);
        let e = vt.scalar();
        let w = e.bits();
        let m = fold::mask(w);
        let min = 1u128 << (w - 1);
        let b = i.vb();
        let eq = matches!(p, IPred::Eq | IPred::Ne);
        let yes = |cx: &mut Self, r: bool| Some(To::Val(fold::int(cx.f, i.ty, r as u128)));
        // Strict forms only.
        let (next, q) = match p {
            IPred::Ule if k < m => (k + 1, IPred::Ult),
            IPred::Uge if k > 0 => (k - 1, IPred::Ugt),
            IPred::Sle if k != min - 1 => (k.wrapping_add(1) & m, IPred::Slt),
            IPred::Sge if k != min => (k.wrapping_sub(1) & m, IPred::Sgt),
            _ => (k, p),
        };
        if q != p {
            let c = self.int(vt, next);
            return self.cmp(q, a, c);
        }
        if bits::width(vt).is_some() {
            let x = self.bits(a);
            // One value left on one side: a test for equality.
            let one = match p {
                IPred::Ult if x.lo as u128 + 1 == k => Some((IPred::Eq, x.lo)),
                IPred::Ult if x.hi as u128 == k => Some((IPred::Ne, x.hi)),
                IPred::Ugt if x.lo as u128 == k => Some((IPred::Ne, x.lo)),
                IPred::Ugt if x.hi > 0 && x.hi as u128 - 1 == k => Some((IPred::Eq, x.hi)),
                IPred::Slt if x.slo as i128 + 1 == fold::sx(k, w) => Some((IPred::Eq, x.slo as u64)),
                IPred::Slt if x.shi as i128 == fold::sx(k, w) => Some((IPred::Ne, x.shi as u64)),
                IPred::Sgt if x.slo as i128 == fold::sx(k, w) => Some((IPred::Ne, x.slo as u64)),
                IPred::Sgt if x.shi as i128 - 1 == fold::sx(k, w) => Some((IPred::Eq, x.shi as u64)),
                _ => None,
            };
            if let Some((q, c)) = one {
                let c = self.int(vt, c as u128);
                return self.cmp(q, a, c);
            }
            if p.is_signed() && fold::sx(k, w) >= 0 && x.nonneg() {
                return self.cmp(unsigned(p), a, b);
            }
            // Two values possible: equal to one is different from the other. Prefer comparing with zero.
            if eq && k != 0 && x.lo == 0 && (!x.zero as u128 & m).is_power_of_two() && k == !x.zero as u128 & m {
                let z = self.f.zero(vt);
                return self.cmp(p.inverse(), a, z);
            }
        }
        // Unsigned tests of the sign.
        if p == IPred::Ult && k == min {
            let c = fold::all_ones(self.f, vt);
            return self.cmp(IPred::Sgt, a, c);
        }
        if p == IPred::Ugt && k == min - 1 {
            let z = self.f.zero(vt);
            return self.cmp(IPred::Slt, a, z);
        }
        if e.is_ptr() {
            return None;
        }
        let d = *self.f.inst(a);
        let c = if d.op.is_int_bin() { fold::splat(self.f, d.vb()) } else { None };
        let once = self.once(a);
        match (d.op, c) {
            (Op::ICmp | Op::FCmp, _) if e == Ty::I1 => {
                // The simple cases are gone: b == 0, b != 1.
                if matches!((p, k), (IPred::Eq, 0) | (IPred::Ne, 1)) {
                    let ones = fold::all_ones(self.f, vt);
                    return Some(To::Inst(Inst::bin(Op::Xor, vt, a, ones)));
                }
            }
            (Op::Add, Some(c)) => {
                if eq {
                    let n = self.int(vt, k.wrapping_sub(c));
                    return self.cmp(p, d.va(), n);
                }
                let (sk, sc) = (fold::sx(k, w), fold::sx(c, w));
                if p.is_signed() && d.flags.has(Fl::NSW) {
                    let n = sk.wrapping_sub(sc);
                    if fold::sx(n as u128 & m, w) == n && !(w == 128 && sk.checked_sub(sc).is_none()) {
                        let n = self.int(vt, n as u128);
                        return self.cmp(p, d.va(), n);
                    }
                    return None;
                }
                if !p.is_signed() && d.flags.has(Fl::NUW) && k >= c {
                    let n = self.int(vt, k - c);
                    return self.cmp(p, d.va(), n);
                }
                // A range that starts or ends at an extreme.
                if !p.is_signed() && w <= 64 {
                    // v + c < k: v in [-c, k - c).
                    let lo = c.wrapping_neg() & m;
                    let (from, to) = if p == IPred::Ult { (lo, k.wrapping_sub(c) & m) } else { (k.wrapping_add(1).wrapping_sub(c) & m, lo) };
                    let (q, n) = if from == 0 {
                        (IPred::Ult, to)
                    } else if to == 0 {
                        (IPred::Ugt, from - 1)
                    } else if from == min {
                        (IPred::Slt, to)
                    } else if to == min {
                        (IPred::Sgt, from.wrapping_sub(1) & m)
                    } else {
                        return self.icmp_range_mask(p, d.va(), c, k, w);
                    };
                    let n = self.int(vt, n);
                    return self.cmp(q, d.va(), n);
                }
            }
            (Op::Sub, None) => {
                // c - v
                if let Some(c) = fold::splat(self.f, d.va()) {
                    if eq {
                        let n = self.int(vt, c.wrapping_sub(k));
                        return self.cmp(p, d.vb(), n);
                    }
                    let (sk, sc) = (fold::sx(k, w), fold::sx(c, w));
                    if p.is_signed()
                        && d.flags.has(Fl::NSW)
                        && let Some(n) = sc.checked_sub(sk)
                        && fold::sx(n as u128 & m, w) == n
                    {
                        let n = self.int(vt, n as u128);
                        return self.cmp(p.swapped(), d.vb(), n);
                    }
                    if !p.is_signed() && d.flags.has(Fl::NUW) && c >= k {
                        let n = self.int(vt, c - k);
                        return self.cmp(p.swapped(), d.vb(), n);
                    }
                } else if k == 0 && eq {
                    return self.cmp(p, d.va(), d.vb());
                } else if d.flags.has(Fl::NSW) && p.is_signed() {
                    // u - v < 0, u - v > -1 and u - v > 0, < 1.
                    match (p, fold::sx(k, w)) {
                        (_, 0) => return self.cmp(p, d.va(), d.vb()),
                        (IPred::Sgt, -1) => return self.cmp(IPred::Sge, d.va(), d.vb()),
                        (IPred::Slt, 1) => return self.cmp(IPred::Sle, d.va(), d.vb()),
                        _ => {}
                    }
                }
            }
            (Op::Mul, Some(c)) if c != 0 => {
                if eq {
                    if d.flags.has(Fl::NUW) {
                        if k % c != 0 {
                            return yes(self, p == IPred::Ne);
                        }
                        let n = self.int(vt, k / c);
                        return self.cmp(p, d.va(), n);
                    }
                    let (sk, sc) = (fold::sx(k, w), fold::sx(c, w));
                    if d.flags.has(Fl::NSW) && sc != -1 {
                        if sk % sc != 0 {
                            return yes(self, p == IPred::Ne);
                        }
                        let n = self.int(vt, (sk / sc) as u128);
                        return self.cmp(p, d.va(), n);
                    }
                    // Odd: multiplying is one to one.
                    if c & 1 == 1 && w <= 64 {
                        let mut inv = c;
                        for _ in 0..6 {
                            inv = inv.wrapping_mul(2u128.wrapping_sub(c.wrapping_mul(inv)));
                        }
                        let n = self.int(vt, k.wrapping_mul(inv));
                        return self.cmp(p, d.va(), n);
                    }
                    return None;
                }
                let (sk, sc) = (fold::sx(k, w), fold::sx(c, w));
                if !p.is_signed() && d.flags.has(Fl::NUW) {
                    // v * c < k is v < ceil(k / c); v * c > k is v > floor(k / c).
                    let n = if p == IPred::Ult { k.div_ceil(c) } else { k / c };
                    let n = self.int(vt, n);
                    return self.cmp(p, d.va(), n);
                }
                if p.is_signed() && d.flags.has(Fl::NSW) && sc > 0 {
                    let floor = sk.div_euclid(sc);
                    let n = if p == IPred::Slt { floor + (sk.rem_euclid(sc) != 0) as i128 } else { floor };
                    let n = self.int(vt, n as u128);
                    return self.cmp(p, d.va(), n);
                }
            }
            (Op::Shl, Some(c)) if c < w as u128 => {
                let c = c as u32;
                if d.flags.has(Fl::NUW) && !p.is_signed() || d.flags.has(Fl::NUW) && eq {
                    if eq && k & ((1 << c) - 1) != 0 {
                        return yes(self, p == IPred::Ne);
                    }
                    let n = if p == IPred::Ult { k.div_ceil(1 << c) } else { k >> c };
                    let n = self.int(vt, n);
                    return self.cmp(p, d.va(), n);
                }
                if d.flags.has(Fl::NSW) && (p.is_signed() || eq) {
                    let sk = fold::sx(k, w);
                    if eq && k & ((1 << c) - 1) != 0 {
                        return yes(self, p == IPred::Ne);
                    }
                    let up = (p == IPred::Slt && k & ((1 << c) - 1) != 0) as i128;
                    let n = self.int(vt, ((sk >> c) + up) as u128);
                    return self.cmp(p, d.va(), n);
                }
                if eq && once {
                    // The bits that stay.
                    if k & ((1 << c) - 1) != 0 {
                        return yes(self, p == IPred::Ne);
                    }
                    let mask = self.int(vt, m >> c);
                    let x = self.bin(Op::And, d.va(), mask);
                    let n = self.int(vt, k >> c);
                    return self.cmp(p, x, n);
                }
            }
            (Op::LShr, Some(c)) if c < w as u128 => {
                let c = c as u32;
                if k >= 1 << (w - c) {
                    if eq || !p.is_signed() {
                        return yes(self, matches!(p, IPred::Ne | IPred::Ult));
                    }
                    return None;
                }
                match p {
                    IPred::Ult => {
                        // k << c may be 2^w: then always true, found above.
                        let n = self.int(vt, k << c);
                        return self.cmp(IPred::Ult, d.va(), n);
                    }
                    IPred::Ugt => {
                        let n = self.int(vt, (k << c) | ((1 << c) - 1));
                        return self.cmp(IPred::Ugt, d.va(), n);
                    }
                    IPred::Eq | IPred::Ne if d.flags.has(Fl::EXACT) => {
                        let n = self.int(vt, k << c);
                        return self.cmp(p, d.va(), n);
                    }
                    IPred::Eq | IPred::Ne if k == 0 => {
                        let n = self.int(vt, 1 << c);
                        let q = if p == IPred::Eq { IPred::Ult } else { IPred::Uge };
                        return self.cmp(q, d.va(), n);
                    }
                    IPred::Eq | IPred::Ne if once => {
                        // The high bits.
                        let mask = self.int(vt, m << c);
                        let x = self.bin(Op::And, d.va(), mask);
                        let n = self.int(vt, k << c);
                        return self.cmp(p, x, n);
                    }
                    _ => {}
                }
            }
            (Op::AShr, Some(c)) if c < w as u128 => {
                let c = c as u32;
                let sk = fold::sx(k, w);
                let back = |x: i128| fold::sx((x << c) as u128 & m, w) >> c == x && (x << c) >> c == x;
                match p {
                    IPred::Slt if back(sk) => {
                        let n = self.int(vt, (sk << c) as u128);
                        return self.cmp(IPred::Slt, d.va(), n);
                    }
                    IPred::Sgt if back(sk) => {
                        let n = self.int(vt, (sk << c) as u128 | ((1 << c) - 1));
                        return self.cmp(IPred::Sgt, d.va(), n);
                    }
                    IPred::Eq | IPred::Ne if back(sk) => {
                        if d.flags.has(Fl::EXACT) {
                            let n = self.int(vt, (sk << c) as u128);
                            return self.cmp(p, d.va(), n);
                        }
                        if c == w - 1 {
                            // Only the sign: -1 or 0.
                            let z = self.f.zero(vt);
                            let q = if (p == IPred::Eq) == (sk == -1) { IPred::Slt } else { IPred::Sge };
                            return self.cmp(q, d.va(), z);
                        }
                    }
                    _ => {}
                }
            }
            (Op::And, Some(c)) => return self.icmp_and(p, a, &d, c, k, w),
            (Op::Or, Some(c)) if eq => {
                if c & !k & m != 0 {
                    return yes(self, p == IPred::Ne);
                }
                if once && k == c {
                    // Only bits of c: x & ~c == 0.
                    let n = self.int(vt, !c);
                    let x = self.bin(Op::And, d.va(), n);
                    let z = self.f.zero(vt);
                    return self.cmp(p, x, z);
                }
            }
            (Op::Xor, Some(c)) => {
                if eq {
                    let n = self.int(vt, k ^ c);
                    return self.cmp(p, d.va(), n);
                }
                // Not reverses the order; flipping the sign bit swaps the orders.
                if c == m {
                    let n = self.int(vt, !k);
                    return self.cmp(p.swapped(), d.va(), n);
                }
                if c == min {
                    let q = other_order(p);
                    let n = self.int(vt, k ^ min);
                    return self.cmp(q, d.va(), n);
                }
                // The sign test does not see the other bits.
                if (p == IPred::Slt && k == 0 || p == IPred::Sgt && k == m) && c < min {
                    return self.cmp(p, d.va(), b);
                }
            }
            (Op::Xor, None) if eq && k == 0 => return self.cmp(p, d.va(), d.vb()),
            (Op::UDiv, Some(c)) if c != 0 => {
                // v / c == k: a range.
                let lo = k.checked_mul(c).filter(|&x| x <= m);
                let hi = lo.and_then(|x| x.checked_add(c)).filter(|&x| x <= m);
                match (p, lo) {
                    (IPred::Eq, None) => return yes(self, false),
                    (IPred::Ne, None) => return yes(self, true),
                    (IPred::Ult, None) => return yes(self, true),
                    (IPred::Ugt, None) => return yes(self, false),
                    (IPred::Ult, Some(lo)) => {
                        let n = self.int(vt, lo);
                        return self.cmp(IPred::Ult, d.va(), n);
                    }
                    (IPred::Ugt, Some(_)) => match hi {
                        Some(hi) => {
                            let n = self.int(vt, hi - 1);
                            return self.cmp(IPred::Ugt, d.va(), n);
                        }
                        None => return yes(self, false),
                    },
                    (IPred::Eq | IPred::Ne, Some(lo)) => {
                        if k == 0 {
                            let q = if p == IPred::Eq { IPred::Ult } else { IPred::Uge };
                            let n = self.int(vt, c);
                            return self.cmp(q, d.va(), n);
                        }
                        let n = self.int(vt, lo.wrapping_neg());
                        let x = self.bin(Op::Add, d.va(), n);
                        let q = if p == IPred::Eq { IPred::Ult } else { IPred::Uge };
                        let n = self.int(vt, if hi.is_some() { c } else { m - lo + 1 });
                        return self.cmp(q, x, n);
                    }
                    _ => {}
                }
            }
            (Op::SDiv, Some(c)) if w <= 64 => {
                let (sk, sc) = (fold::sx(k, w), fold::sx(c, w));
                if sc > 1 && (d.flags.has(Fl::EXACT) && eq) {
                    let n = sk * sc;
                    if fold::sx(n as u128 & m, w) != n {
                        return yes(self, p == IPred::Ne);
                    }
                    let n = self.int(vt, n as u128);
                    return self.cmp(p, d.va(), n);
                }
                if sc > 1 {
                    // The values that round toward zero to k: from lo to hi.
                    let lo = if sk > 0 { sk * sc } else { (sk - 1) * sc + 1 };
                    let hi = if sk >= 0 { (sk + 1) * sc - 1 } else { sk * sc };
                    let (tmin, tmax) = (-(1i128 << (w - 1)), (1i128 << (w - 1)) - 1);
                    match p {
                        IPred::Slt => {
                            if lo > tmax {
                                return yes(self, true);
                            }
                            if lo <= tmin {
                                return yes(self, false);
                            }
                            let n = self.int(vt, lo as u128);
                            return self.cmp(IPred::Slt, d.va(), n);
                        }
                        IPred::Sgt => {
                            if hi >= tmax {
                                return yes(self, false);
                            }
                            if hi < tmin {
                                return yes(self, true);
                            }
                            let n = self.int(vt, hi as u128);
                            return self.cmp(IPred::Sgt, d.va(), n);
                        }
                        IPred::Eq | IPred::Ne if once => {
                            let (lo, hi) = (lo.max(tmin), hi.min(tmax));
                            if lo > hi {
                                return yes(self, p == IPred::Ne);
                            }
                            let n = self.int(vt, lo.wrapping_neg() as u128);
                            let x = self.bin(Op::Add, d.va(), n);
                            let n = self.int(vt, (hi - lo + 1) as u128);
                            let q = if p == IPred::Eq { IPred::Ult } else { IPred::Uge };
                            return self.cmp(q, x, n);
                        }
                        _ => {}
                    }
                }
            }
            (Op::SRem, Some(c)) if eq && k == 0 && c.is_power_of_two() => {
                let n = self.int(vt, c - 1);
                let x = self.bin(Op::And, d.va(), n);
                return self.cmp(p, x, b);
            }
            // Odd or even tests of the remainder: x % 2 == 1 needs the sign.
            (Op::ZExt, _) => {
                let t = self.f.ty(d.va());
                let fw = t.scalar().bits();
                if k <= fold::mask(fw) && (eq || !p.is_signed()) {
                    let n = self.int(t, k);
                    return self.cmp(p, d.va(), n);
                }
                if eq {
                    return yes(self, p == IPred::Ne);
                }
            }
            (Op::SExt, _) => {
                let t = self.f.ty(d.va());
                let fw = t.scalar().bits();
                let s = fold::sx(k & fold::mask(fw), fw);
                if s == fold::sx(k, w) {
                    let n = self.int(t, k);
                    return self.cmp(p, d.va(), n);
                }
                if eq {
                    return yes(self, p == IPred::Ne);
                }
                if !p.is_signed() {
                    // k is between the largest non-negative and the smallest negative: a test of the sign.
                    let z = self.f.zero(t);
                    let q = if p == IPred::Ult { IPred::Sge } else { IPred::Slt };
                    return self.cmp(q, d.va(), z);
                }
            }
            (Op::Trunc, _) => {
                let t = self.f.ty(d.va());
                if bits::width(t).is_some() && once {
                    let x = self.bits(d.va());
                    let fw = t.scalar().bits();
                    // Nothing was cut, or only bits that cannot be set.
                    if (x.hi as u128) <= m && (eq || !p.is_signed()) || d.flags.has(Fl::NUW) && (eq || !p.is_signed()) {
                        let n = self.int(t, k);
                        return self.cmp(p, d.va(), n);
                    }
                    if d.flags.has(Fl::NSW) && (eq || p.is_signed()) {
                        let n = self.int(t, fold::sx(k, w) as u128);
                        return self.cmp(p, d.va(), n);
                    }
                    // A mask in the wide type is as good, and more things can join it. When it comes from a mask already.
                    if eq && k == 0 && self.f.op(d.va()) == Op::And {
                        let n = self.int(t, m);
                        let x = self.bin(Op::And, d.va(), n);
                        let z = self.f.zero(t);
                        return self.cmp(p, x, z);
                    }
                    let _ = fw;
                }
            }
            (Op::Select, _) => {
                // Constants on the arms: the condition, or what is left of it.
                let (x, y) = (d.vb(), d.vc());
                if (is_num(self.f, x) || is_num(self.f, y)) && !i.ty.is_vec() {
                    let (r, s) = (self.decide(p, x, b), self.decide(p, y, b));
                    let konst = |cx: &mut Self, r: bool| cx.f.iconst(Ty::I1, r as u64);
                    match (r, s) {
                        (Some(true), Some(false)) => return Some(To::Val(d.va())),
                        (Some(false), Some(true)) => {
                            let ones = self.f.iconst(Ty::I1, 1);
                            return Some(To::Inst(Inst::bin(Op::Xor, Ty::I1, d.va(), ones)));
                        }
                        (Some(r), Some(_)) => return yes(self, r),
                        (Some(r), None) if once => {
                            let (r, s) = (konst(self, r), self.emit_cmp(p, y, b));
                            return Some(To::Inst(Inst::select(Ty::I1, d.va(), r, s)));
                        }
                        (None, Some(s)) if once => {
                            let (s, r) = (konst(self, s), self.emit_cmp(p, x, b));
                            return Some(To::Inst(Inst::select(Ty::I1, d.va(), r, s)));
                        }
                        _ => {}
                    }
                }
            }
            (Op::Call, _) if eq && k == 0 => {
                let x = self.equal_bytes(a)?;
                let z = self.f.zero(self.f.ty(x));
                return self.cmp(p, x, z);
            }
            (Op::Intrin, _) => return self.icmp_intrin(p, a, k, w),
            _ => {}
        }
        // A sign test of something wider or narrower was handled above; low bits do not matter to it.
        if matches!((p, k), (IPred::Slt, 0)) || p == IPred::Sgt && k == m {
            if let Some(x) = self.demand(a, min as u64, 2)
                && w <= 64
            {
                return self.cmp(p, x, b);
            }
        }
        None
    }

    /// `v + c < k` (or `>`) that is a test of the high bits.
    fn icmp_range_mask(&mut self, p: IPred, v: Val, c: u128, k: u128, w: u32) -> R {
        let vt = self.f.ty(v);
        // v + c <u k with k a power of two and c a multiple of it: (v & -k) == -c.
        let n = if p == IPred::Ult { k } else { k + 1 };
        if n.is_power_of_two() && c & (n - 1) == 0 && w <= 64 {
            let mask = self.int(vt, n.wrapping_neg());
            let x = self.bin(Op::And, v, mask);
            let q = if p == IPred::Ult { IPred::Eq } else { IPred::Ne };
            let r = self.int(vt, c.wrapping_neg());
            return self.cmp(q, x, r);
        }
        None
    }

    /// `(v & c) pred k`
    fn icmp_and(&mut self, p: IPred, a: Val, d: &Inst, c: u128, k: u128, w: u32) -> R {
        let vt = d.ty;
        let m = fold::mask(w);
        let min = 1u128 << (w - 1);
        let eq = matches!(p, IPred::Eq | IPred::Ne);
        let v = d.va();
        if eq {
            if k & !c != 0 {
                return Some(To::Val(fold::int(self.f, vt.with_scalar(Ty::I1), (p == IPred::Ne) as u128)));
            }
            // One bit: compared with zero.
            if k == c && c.is_power_of_two() && c != 0 {
                let z = self.f.zero(vt);
                return self.cmp(p.inverse(), a, z);
            }
            // The sign bit.
            if c == min && k == 0 {
                let z = self.f.zero(vt);
                return self.cmp(if p == IPred::Eq { IPred::Sge } else { IPred::Slt }, v, z);
            }
            // High bits all ones: x >= 11110000.
            if k == c && c != 0 && c.wrapping_neg() & m == 1 << c.trailing_zeros() {
                let n = self.int(vt, c);
                return self.cmp(if p == IPred::Eq { IPred::Uge } else { IPred::Ult }, v, n);
            }
            // High bits all zero: x < 2^n.
            if k == 0 && c != 0 && c.wrapping_neg() & m == 1 << c.trailing_zeros() {
                let n = self.int(vt, 1 << c.trailing_zeros());
                return self.cmp(if p == IPred::Eq { IPred::Ult } else { IPred::Uge }, v, n);
            }
            let i = *self.f.inst(v);
            if self.once(a) {
                match i.op {
                    // ((x >> n) & c) == k is (x & (c << n)) == k << n.
                    Op::LShr | Op::AShr => {
                        if let Some(n) = fold::splat(self.f, i.vb())
                            && n < w as u128
                        {
                            let n = n as u32;
                            if (c << n & m) >> n == c {
                                let mask = self.int(vt, c << n);
                                let x = self.bin(Op::And, i.va(), mask);
                                let r = self.int(vt, k << n);
                                return self.cmp(p, x, r);
                            }
                        } else if i.op == Op::LShr && c == 1 && k == 0 && fold::splat(self.f, i.vb()).is_none() && self.once(v) {
                            // Bit test: kept as (x >> n) & 1, which machines know.
                        }
                    }
                    Op::Shl => {
                        if let Some(n) = fold::splat(self.f, i.vb())
                            && n < w as u128
                        {
                            let n = n as u32;
                            if k & ((1 << n) - 1) == 0 {
                                let mask = self.int(vt, c >> n);
                                let x = self.bin(Op::And, i.va(), mask);
                                let r = self.int(vt, k >> n);
                                return self.cmp(p, x, r);
                            }
                        }
                    }
                    // ((x ^ n) & c) == k is (x & c) == k ^ (n & c).
                    Op::Xor => {
                        if let Some(n) = fold::splat(self.f, i.vb()) {
                            let x = self.bin(Op::And, i.va(), d.vb());
                            let r = self.int(vt, k ^ n & c);
                            return self.cmp(p, x, r);
                        }
                    }
                    Op::Add => {
                        // Low bits: ((x + n) & (2^j - 1)) == k.
                        if let Some(n) = fold::splat(self.f, i.vb())
                            && (c + 1).is_power_of_two()
                        {
                            let x = self.bin(Op::And, i.va(), d.vb());
                            let r = self.int(vt, k.wrapping_sub(n) & c);
                            return self.cmp(p, x, r);
                        }
                    }
                    Op::Trunc | Op::ZExt => {
                        let t = self.f.ty(i.va());
                        if i.op == Op::ZExt && c <= fold::mask(t.scalar().bits()) && t.scalar().bits() >= 8 {
                            let mask = self.int(t, c);
                            let x = self.bin(Op::And, i.va(), mask);
                            let r = self.int(t, k);
                            return self.cmp(p, x, r);
                        }
                    }
                    _ => {}
                }
            }
            return None;
        }
        // Low bits that cannot change the answer. (v & -8) < 16 is v < 16.
        if c.wrapping_neg() & m == c & c.wrapping_neg() && c != 0 {
            let low = (c & c.wrapping_neg()) - 1;
            if p == IPred::Ult && k & low == 0 {
                let r = self.int(vt, k);
                return self.cmp(p, v, r);
            }
            if p == IPred::Ugt {
                let r = self.int(vt, k | low);
                return self.cmp(p, v, r);
            }
        }
        // The sign test only sees the sign.
        if p == IPred::Slt && k == 0 && c & min != 0 || p == IPred::Sgt && k == m && c & min != 0 {
            let r = self.int(vt, k);
            return self.cmp(p, v, r);
        }
        None
    }

    fn icmp_intrin(&mut self, p: IPred, a: Val, k: u128, w: u32) -> R {
        use Intrinsic::*;
        let (n, args) = as_intrin(self.f, a)?;
        let x = *args.first()?;
        let y = args.get(1).copied().unwrap_or(Val::NONE);
        let vt = self.f.ty(a);
        let xt = self.f.ty(x);
        let eq = matches!(p, IPred::Eq | IPred::Ne);
        let m = fold::mask(w);
        match n {
            Ctpop if eq && k == 0 => {
                let z = self.f.zero(xt);
                self.cmp(p, x, z)
            }
            Ctpop if eq && k == w as u128 => {
                let z = fold::all_ones(self.f, xt);
                self.cmp(p, x, z)
            }
            Ctpop if (p == IPred::Ult && k == 2 || p == IPred::Ugt && k == 1) && self.once(a) => {
                // x & (x - 1) == 0
                let ones = fold::all_ones(self.f, xt);
                let r = self.bin(Op::Add, x, ones);
                let r = self.bin(Op::And, x, r);
                let z = self.f.zero(xt);
                self.cmp(if p == IPred::Ult { IPred::Eq } else { IPred::Ne }, r, z)
            }
            Cttz | Ctlz if eq && k == w as u128 => {
                let z = self.f.zero(xt);
                self.cmp(p, x, z)
            }
            Cttz if eq && k < w as u128 && self.once(a) => {
                let mask = self.int(vt, if k as u32 == w - 1 { m } else { (2 << k) - 1 });
                let r = self.bin(Op::And, x, mask);
                let c = self.int(vt, 1 << k);
                self.cmp(p, r, c)
            }
            Ctlz if p == IPred::Ult && k > 0 && k <= w as u128 => {
                // Leading zeros < k: x >= 2^(w - k).
                let c = self.int(vt, (1 << (w as u128 - k)) - 1);
                self.cmp(IPred::Ugt, x, c)
            }
            Ctlz if p == IPred::Ugt && k < w as u128 => {
                let c = self.int(vt, 1 << (w as u128 - k - 1));
                self.cmp(IPred::Ult, x, c)
            }
            Bswap if eq => {
                let c = self.int(vt, k.swap_bytes() >> (128 - w));
                self.cmp(p, x, c)
            }
            BitReverse if eq => {
                let c = self.int(vt, k.reverse_bits() >> (128 - w));
                self.cmp(p, x, c)
            }
            Fshl if eq && x == y => {
                let j = fold::splat(self.f, self.f.args(a)[2])?;
                let j = (j % w as u128) as u32;
                let c = if j == 0 { k } else { (k >> j | k << (w - j)) & m };
                let c = self.int(vt, c);
                self.cmp(p, x, c)
            }
            Abs if eq && k == 0 => {
                let z = self.f.zero(xt);
                self.cmp(p, x, z)
            }
            USubSat if k == 0 => {
                // max(x - y, 0) != 0 is x > y.
                match p {
                    IPred::Eq => self.cmp(IPred::Ule, x, y),
                    IPred::Ne | IPred::Ugt => self.cmp(IPred::Ugt, x, y),
                    _ => None,
                }
            }
            UMin | UMax | SMin | SMax => {
                // One side settles it.
                let c = self.int(vt, k);
                for (u, v) in [(x, y), (y, x)] {
                    let Some(r) = self.decide(p, u, c) else { continue };
                    // min(u, v) < k: true if u < k; otherwise v decides.
                    let lower = matches!(n, UMin | SMin);
                    let same = p.is_signed() == matches!(n, SMin | SMax);
                    if !same {
                        continue;
                    }
                    let wins = match p {
                        IPred::Ult | IPred::Slt => lower,
                        IPred::Ugt | IPred::Sgt => !lower,
                        _ => continue,
                    };
                    if r == wins {
                        return Some(To::Val(fold::int(self.f, vt.with_scalar(Ty::I1), r as u128)));
                    }
                    return self.cmp(p, v, c);
                }
                None
            }
            UCmp | SCmp => {
                // The result of a three-way comparison against 0, or -1 and 1.
                let s = n == SCmp;
                let pick = |u, t| if s { t } else { u };
                let sk = fold::sx(k, w);
                let q = match (p, sk) {
                    (IPred::Eq | IPred::Ne, 0) => p,
                    (IPred::Slt, 0) | (IPred::Eq, -1) => pick(IPred::Ult, IPred::Slt),
                    (IPred::Sgt, 0) | (IPred::Eq, 1) => pick(IPred::Ugt, IPred::Sgt),
                    (IPred::Slt, 1) | (IPred::Ne, 1) => pick(IPred::Ule, IPred::Sle),
                    (IPred::Sgt, -1) | (IPred::Ne, -1) => pick(IPred::Uge, IPred::Sge),
                    _ => return None,
                };
                self.cmp(q, x, y)
            }
            _ => None,
        }
    }

    fn icmp_ptr(&mut self, p: IPred, a: Val, b: Val) -> R {
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        let eq = matches!(p, IPred::Eq | IPred::Ne);
        let off = |f: &Func, v: Val| {
            let i = f.inst(v);
            if i.op == Op::Gep && i.vb().is_none() { (i.va(), i.disp() as i64, i.flags) } else { (v, 0, Fl::INBOUNDS | Fl::NUW) }
        };
        let ((u, du, fu), (v, dv, fv)) = (off(self.f, a), off(self.f, b));
        let inb = |f: Fl| f.any(Fl::INBOUNDS);
        if u == v && (eq || !p.is_signed() && inb(fu) && inb(fv)) {
            let r = match p {
                IPred::Eq => du == dv,
                IPred::Ne => du != dv,
                IPred::Ult => du < dv,
                IPred::Ule => du <= dv,
                IPred::Ugt => du > dv,
                _ => du >= dv,
            };
            return Some(To::Val(self.f.iconst(Ty::I1, r as u64)));
        }
        if eq && x.op == Op::SymAddr && y.op == Op::SymAddr && x.a == y.a {
            let same = x.sym_off() == y.sym_off();
            return Some(To::Val(self.f.iconst(Ty::I1, (same == (p == IPred::Eq)) as u64)));
        }
        // p + i against p, or p + i against p + j: the indices.
        for (d, other, q) in [(&x, b, p), (&y, a, p.swapped())] {
            if d.op == Op::Gep && d.vb().is_some() && d.va() == other && d.disp() == 0 && (eq || !p.is_signed() && inb(d.flags)) {
                let z = self.f.iconst(Ty::I64, 0);
                let odd = d.sub.trailing_zeros() == 0;
                // The product may wrap without `inbounds`.
                if eq && !inb(d.flags) && !odd {
                    continue;
                }
                let q = if eq { q } else { signed(q) };
                return self.cmp(q, d.vb(), z);
            }
        }
        if x.op == Op::Gep
            && y.op == Op::Gep
            && x.a == y.a
            && x.vb().is_some()
            && y.vb().is_some()
            && x.sub == y.sub
            && x.c == y.c
            && inb(x.flags)
            && inb(y.flags)
            && !p.is_signed()
        {
            return self.cmp(if eq { p } else { signed(p) }, x.vb(), y.vb());
        }
        // Both moved by the same constant.
        if eq && du == dv && du != 0 && self.f.op(a) == Op::Gep && self.f.op(b) == Op::Gep {
            return self.cmp(p, u, v);
        }
        // The address of a local object that never leaves, against a pointer from somewhere else.
        if eq {
            for (o, q) in [(a, b), (b, a)] {
                let (r, s) = (self.s.alias.of(self.f, o).root, self.s.alias.of(self.f, q).root);
                if r != s
                    && r >> 31 == 0
                    && self.f.op(Val(r)) == Op::Alloca
                    && (s >> 31 != 0 || matches!(self.f.op(Val(s)), Op::Param | Op::Alloca))
                    && self.s.alias.of(self.f, o).idx == NONE
                {
                    let a = self.s.alias.of(self.f, o);
                    let n = self.f.inst(Val(r)).a as i64;
                    // Not one past the end, which could be the start of another object.
                    if a.off >= 0 && a.off < n && s >> 31 == 0 && self.f.op(Val(s)) == Op::Param {
                        return Some(To::Val(self.f.iconst(Ty::I1, (p == IPred::Ne) as u64)));
                    }
                }
            }
        }
        None
    }

    // ---- floats ----

    pub(super) fn join_fcmps(&mut self, both: bool, x: &Inst, y: &Inst) -> R {
        let q = if x.a == y.a && x.b == y.b {
            y.fpred()
        } else if x.a == y.b && x.b == y.a {
            y.fpred().swapped()
        } else {
            // x is a number && y is a number: one test on both.
            let (p, q) = (x.fpred(), y.fpred());
            let want = if both { FPred::Ord } else { FPred::Uno };
            let num = |cx: &Cx, v: Val| fold::as_f64(cx.f, v).is_some_and(|c| !c.is_nan());
            if p == want && q == want && num(self, x.vb()) && num(self, y.vb()) && self.f.ty(x.va()) == self.f.ty(y.va()) {
                return Some(To::Inst(Inst { b: y.a, flags: Fl(x.flags.0 & y.flags.0), ..*x }));
            }
            return None;
        };
        let (p, q) = (x.fpred() as u16, q as u16);
        let r = if both { p & q } else { p | q };
        Some(To::Inst(Inst { sub: r, flags: Fl(x.flags.0 & y.flags.0), ..*x }))
    }
}

pub(super) fn unsigned(p: IPred) -> IPred {
    match p {
        IPred::Slt => IPred::Ult,
        IPred::Sle => IPred::Ule,
        IPred::Sgt => IPred::Ugt,
        IPred::Sge => IPred::Uge,
        p => p,
    }
}
fn signed(p: IPred) -> IPred {
    match p {
        IPred::Ult => IPred::Slt,
        IPred::Ule => IPred::Sle,
        IPred::Ugt => IPred::Sgt,
        IPred::Uge => IPred::Sge,
        p => p,
    }
}
fn other_order(p: IPred) -> IPred {
    if p.is_signed() { unsigned(p) } else { signed(p) }
}
