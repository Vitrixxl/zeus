//! Choices.
use super::int::{as_add_const, with_const};
use super::*;
use crate::simplify::{as_intrin, as_neg, as_not, intrin_is, is_const, is_num};

impl Cx<'_> {
    pub(super) fn select(&mut self, i: &Inst) -> R {
        let (c, t, e, ty) = (i.va(), i.vb(), i.vc(), i.ty);
        // `!x && t` and `!x || t` are written that way: see `select_bool`.
        let logic = ty == Ty::I1 && (self.f.as_iconst(e) == Some(0) || self.f.as_iconst(t) == Some(1));
        if !logic && let Some(x) = as_not(self.f, c) {
            return Some(To::Inst(Inst::select(ty, x, e, t)));
        }
        if self.f.ty(c).is_vec() {
            let q = *self.f.inst(c);
            return if q.op == Op::ICmp && ty.scalar().is_int() { self.select_cmp(&q, t, e, ty) } else { None };
        }
        if ty == Ty::I1 {
            return self.select_bool(i);
        }
        let q = *self.f.inst(c);
        // What the condition says inside each arm.
        for (arm, truth) in [(t, true), (e, false)] {
            let d = *self.f.inst(arm);
            let new = if (d.op == Op::ZExt || d.op == Op::SExt) && d.va() == c {
                let k = if !truth { 0 } else if d.op == Op::ZExt { 1 } else { u128::MAX };
                Some(self.int(ty, k))
            } else if d.op == Op::Select && d.va() == c {
                Some(if truth { d.vb() } else { d.vc() })
            } else if q.op == Op::ICmp
                && q.ipred() == (if truth { IPred::Eq } else { IPred::Ne })
                && arm == q.va()
                && is_num(self.f, q.vb())
                && !ty.is_ptr()
            {
                Some(q.vb())
            } else {
                None
            };
            if let Some(n) = new {
                return Some(To::Inst(if truth { Inst::select(ty, c, n, e) } else { Inst::select(ty, c, t, n) }));
            }
        }
        // Another choice on one arm, sharing the other: one condition.
        let (x, y) = (*self.f.inst(t), *self.f.inst(e));
        if x.op == Op::Select && self.f.ty(x.va()) == Ty::I1 && self.once(t) {
            if x.vc() == e {
                let both = self.and_then(c, x.va());
                return Some(To::Inst(Inst::select(ty, both, x.vb(), e)));
            }
            if x.vb() == e {
                let n = self.not(x.va());
                let both = self.and_then(c, n);
                return Some(To::Inst(Inst::select(ty, both, x.vc(), e)));
            }
        }
        if y.op == Op::Select && self.f.ty(y.va()) == Ty::I1 && self.once(e) {
            if y.vb() == t {
                let any = self.or_else(c, y.va());
                return Some(To::Inst(Inst::select(ty, any, t, y.vc())));
            }
            if y.vc() == t {
                let n = self.not(y.va());
                let any = self.or_else(c, n);
                return Some(To::Inst(Inst::select(ty, any, t, y.vb())));
            }
        }
        if ty.is_int() {
            if let Some(r) = self.select_consts(c, t, e, ty) {
                return Some(r);
            }
        }
        if q.op == Op::ICmp && ty.scalar().is_int_or_ptr() {
            if let Some(r) = self.select_cmp(&q, t, e, ty) {
                return Some(r);
            }
        }
        // The same operation on both arms.
        if x.op == y.op && self.once(t) && self.once(e) && t != e {
            if let Some(r) = self.select_ops(c, &x, &y, ty) {
                return Some(r);
            }
        }
        // c ? x op k : x is x op (c ? k : neutral), when the choice of constants is easy.
        for (o, other, first) in [(t, e, true), (e, t, false)] {
            let d = *self.f.inst(o);
            if !matches!(d.op, Op::Add | Op::Sub | Op::Or | Op::Xor | Op::Shl | Op::LShr | Op::AShr)
                || d.va() != other
                || !self.once(o)
                || !ty.is_int()
                || ty.bits() > 64
            {
                continue;
            }
            let Some(k) = self.f.as_iconst(d.vb()) else { continue };
            let easy = !matches!(d.op, Op::Shl | Op::LShr | Op::AShr) && (k == 1 || k == fold::mask(ty.bits()) as u64);
            if !easy {
                continue;
            }
            let z = self.f.zero(ty);
            let amount = self.emit(if first { Inst::select(ty, c, d.vb(), z) } else { Inst::select(ty, c, z, d.vb()) });
            return Some(To::Inst(Inst::bin(d.op, ty, other, amount)));
        }
        None
    }

    /// `a && b`, `b` being looked at only when `a` is true.
    pub(crate) fn and_then(&mut self, a: Val, b: Val) -> Val {
        let no = self.f.iconst(Ty::I1, 0);
        self.emit(Inst::select(Ty::I1, a, b, no))
    }
    pub(crate) fn or_else(&mut self, a: Val, b: Val) -> Val {
        let yes = self.f.iconst(Ty::I1, 1);
        self.emit(Inst::select(Ty::I1, a, yes, b))
    }

    /// Is `a` poison whenever `b` is? Then both can be read at the same time.
    fn implies_poison(&self, b: Val, a: Val, depth: u32) -> bool {
        if bits::not_poison(self.ctx, self.f, b, 3) || a == b {
            return true;
        }
        // `a` is computed from b.
        let mut hit = false;
        let j = self.f.inst(a);
        let through = |i: &Inst| i.op.is_int_bin() || i.op.is_cast() || matches!(i.op, Op::ICmp | Op::FCmp | Op::Gep) || i.op.is_float_bin();
        if through(j) {
            self.f.each_operand(a, |o| {
                hit |= o == b || through(self.f.inst(o)) && {
                    let mut h = false;
                    self.f.each_operand(o, |p| h |= p == b);
                    h
                }
            });
        }
        if hit {
            return true;
        }
        // Everything `b` is made of is in that case.
        let i = self.f.inst(b);
        if depth == 0 || !i.op.is_pure() || i.op == Op::Select || bits::can_make_poison(self.f, i) {
            return false;
        }
        let mut all = true;
        self.f.each_operand(b, |o| all = all && self.implies_poison(o, a, depth - 1));
        all
    }

    fn select_bool(&mut self, i: &Inst) -> R {
        let (c, t, e) = (i.va(), i.vb(), i.vc());
        let (kt, ke) = (self.f.as_iconst(t), self.f.as_iconst(e));
        let ones = self.f.iconst(Ty::I1, 1);
        let bin = |op, x, y| Some(To::Inst(Inst::bin(op, Ty::I1, x, y)));
        match (kt, ke) {
            (Some(0), Some(1)) => return bin(Op::Xor, c, ones),
            // !c && e, !c || t.
            (Some(0), None) => {
                let n = self.not(c);
                let no = self.f.iconst(Ty::I1, 0);
                return Some(To::Inst(Inst::select(Ty::I1, n, e, no)));
            }
            (None, Some(1)) => {
                let n = self.not(c);
                return Some(To::Inst(Inst::select(Ty::I1, n, ones, t)));
            }
            (None, Some(0)) => {
                if self.implies_poison(t, c, 2) {
                    return bin(Op::And, c, t);
                }
                // `t` is only seen when c is true.
                if let Some(x) = self.assuming(c, true, t) {
                    return Some(To::Inst(Inst::select(Ty::I1, c, x, e)));
                }
                if self.same_inputs(c, t) {
                    return self.join_tests(true, c, t, Ty::I1);
                }
            }
            (Some(1), None) => {
                if self.implies_poison(e, c, 2) {
                    return bin(Op::Or, c, e);
                }
                if let Some(x) = self.assuming(c, false, e) {
                    return Some(To::Inst(Inst::select(Ty::I1, c, t, x)));
                }
                if self.same_inputs(c, e) {
                    return self.join_tests(false, c, e, Ty::I1);
                }
            }
            _ => {
                if as_not(self.f, e) == Some(t) || as_not(self.f, t) == Some(e) {
                    // c ? x : !x is c == x.
                    let (x, inv) = if as_not(self.f, e) == Some(t) { (t, true) } else { (e, false) };
                    let r = self.bin(Op::Xor, c, x);
                    return if inv { bin(Op::Xor, r, ones) } else { Some(To::Val(r)) };
                }
                if t == c {
                    return Some(To::Inst(Inst::select(Ty::I1, c, ones, e)));
                }
                if e == c {
                    let no = self.f.iconst(Ty::I1, 0);
                    return Some(To::Inst(Inst::select(Ty::I1, c, t, no)));
                }
            }
        }
        None
    }

    /// Two comparisons of the same values (with constants): joined, they see no more poison than the first alone.
    fn same_inputs(&self, a: Val, b: Val) -> bool {
        let (x, y) = (self.test_of(a), self.test_of(b));
        if !matches!(x.op, Op::ICmp | Op::FCmp) || x.op != y.op {
            return false;
        }
        let root = |v: Val| match with_const(self.f, v, Op::Add).or(with_const(self.f, v, Op::And)) {
            Some((u, _)) if !bits::can_make_poison(self.f, self.f.inst(v)) => u,
            _ => v,
        };
        let (p, q) = (root(x.va()), root(x.vb()));
        let ok = |v: Val| is_const(self.f, v) || root(v) == p || root(v) == q || bits::not_poison(self.ctx, self.f, v, 2);
        ok(y.va()) && ok(y.vb())
    }

    /// `v`, a test, when `c` is known to be `truth`: its answer, if that settles it.
    fn assuming(&mut self, c: Val, truth: bool, v: Val) -> Option<Val> {
        let d = *self.f.inst(v);
        if v == c {
            return Some(self.f.iconst(Ty::I1, truth as u64));
        }
        if d.op != Op::ICmp {
            return None;
        }
        // The comparisons known true.
        let mut known = Vec::new();
        let mut todo = vec![(c, truth)];
        while let Some((c, truth)) = todo.pop() {
            if known.len() + todo.len() > 8 {
                break;
            }
            if let Some(x) = as_not(self.f, c) {
                todo.push((x, !truth));
            } else if let Some((and, x, y)) = self.as_logic(c) {
                if and == truth {
                    todo.push((x, truth));
                    todo.push((y, truth));
                }
            } else {
                let q = self.f.inst(c);
                if q.op == Op::ICmp {
                    known.push((if truth { q.ipred() } else { q.ipred().inverse() }, q.va(), q.vb()));
                }
            }
        }
        let w = bits::width(self.f.ty(d.va()));
        for (p, a, b) in known {
            let r = if (a, b) == (d.va(), d.vb()) {
                implied_by(p, d.ipred())
            } else if (b, a) == (d.va(), d.vb()) {
                implied_by(p.swapped(), d.ipred())
            } else if a == d.va()
                && let Some(w) = w
                && let (Some(j), Some(k)) = (self.f.as_iconst(b), self.f.as_iconst(d.vb()))
            {
                let r = self.bits(a).meet(Bits::from_cmp(p, j, w), w);
                r.compare(d.ipred(), &Bits::konst(k, w))
            } else {
                None
            };
            if let Some(r) = r {
                return Some(self.f.iconst(Ty::I1, r as u64));
            }
        }
        None
    }

    /// Between two numbers.
    fn select_consts(&mut self, c: Val, t: Val, e: Val, ty: Ty) -> R {
        let (x, y) = (fold::splat(self.f, t)?, fold::splat(self.f, e)?);
        let w = ty.bits();
        let m = fold::mask(w);
        let one = |cx: &mut Self, op: Op| cx.un(op, ty, c);
        match (x, y) {
            (1, 0) => return Some(To::Inst(Inst::un(Op::ZExt, ty, c))),
            (x, 0) if x == m => return Some(To::Inst(Inst::un(Op::SExt, ty, c))),
            (0, 1) => {
                let n = self.not(c);
                return Some(To::Inst(Inst::un(Op::ZExt, ty, n)));
            }
            (0, y) if y == m => {
                let n = self.not(c);
                return Some(To::Inst(Inst::un(Op::SExt, ty, n)));
            }
            _ => {}
        }
        if w > 64 {
            return None;
        }
        let q = *self.f.inst(c);
        // The sign copied.
        if q.op == Op::ICmp && self.f.ty(q.va()) == ty && q.ipred() == IPred::Slt && fold::splat(self.f, q.vb()) == Some(0) {
            if (x, y) == (m, 1) {
                let k = self.int(ty, w as u128 - 1);
                let s = self.bin(Op::AShr, q.va(), k);
                return Some(To::Inst(Inst::bin(Op::Or, ty, s, e)));
            }
        }
        let d = x.wrapping_sub(y) & m;
        if d == 1 {
            let z = one(self, Op::ZExt);
            return Some(To::Inst(Inst::bin(Op::Add, ty, z, e)));
        }
        if d == m {
            let s = one(self, Op::SExt);
            return Some(To::Inst(Inst::bin(Op::Add, ty, s, e)));
        }
        if d.is_power_of_two() && y == 0 {
            let z = one(self, Op::ZExt);
            let k = self.int(ty, d.trailing_zeros() as u128);
            return Some(To::Inst(Inst::bin(Op::Shl, ty, z, k)));
        }
        // 0 or a power of two, the other way round.
        if x == 0 && y.is_power_of_two() && self.once(c) {
            let n = self.not(c);
            let z = self.un(Op::ZExt, ty, n);
            let k = self.int(ty, y.trailing_zeros() as u128);
            return Some(To::Inst(Inst::bin(Op::Shl, ty, z, k)));
        }
        // Small multiples: one address computation.
        if matches!(d, 2 | 4 | 8) {
            let z = one(self, Op::ZExt);
            let k = self.int(ty, d.trailing_zeros() as u128);
            let s = self.bin(Op::Shl, z, k);
            return Some(To::Inst(Inst::bin(Op::Add, ty, s, e)));
        }
        None
    }

    /// Choices driven by a comparison of integers.
    fn select_cmp(&mut self, q: &Inst, t: Val, e: Val, ty: Ty) -> R {
        use Intrinsic::*;
        let (p, a, b) = (q.ipred(), q.va(), q.vb());
        let w = ty.scalar().bits();
        let vt = self.f.ty(a);
        let int = ty.scalar().is_int();
        // Smaller or larger of two.
        if int && vt == ty {
            let (mut x, mut p2) = (None, p);
            if (t, e) == (a, b) || (t, e) == (b, a) {
                x = Some((a, b));
                if t == b {
                    p2 = p.swapped();
                }
            } else if let (Some(k), Some(k2)) = (fold::splat(self.f, b), fold::splat(self.f, if t == a { e } else { t }))
                && (t == a || e == a)
            {
                // x > 9 ? x : 10 is max(x, 10).
                let up = matches!(p, IPred::Ugt | IPred::Sgt) && k2 == k.wrapping_add(1) & fold::mask(w);
                let down = matches!(p, IPred::Ult | IPred::Slt) && k2 == k.wrapping_sub(1) & fold::mask(w);
                let last = match p {
                    IPred::Ugt => k == fold::mask(w),
                    IPred::Sgt => k == fold::mask(w) >> 1,
                    IPred::Ult => k == 0,
                    IPred::Slt => k == 1 << (w - 1),
                    _ => true,
                };
                if (up || down) && !last {
                    x = Some((a, if t == a { e } else { t }));
                    if e == a {
                        p2 = p.swapped();
                    }
                }
            }
            if let Some((x, y)) = x {
                let n = match p2 {
                    IPred::Ult | IPred::Ule => Some(UMin),
                    IPred::Ugt | IPred::Uge => Some(UMax),
                    IPred::Slt | IPred::Sle => Some(SMin),
                    IPred::Sgt | IPred::Sge => Some(SMax),
                    _ => None,
                };
                if let Some(n) = n {
                    return Some(To::Inst(self.intrin(n, ty, &[x, y])));
                }
            }
        }
        if int && vt == ty
            && let Some(r) = self.clamp(q, t, e, ty)
        {
            return Some(r);
        }
        let zero = fold::splat(self.f, b) == Some(0);
        let ones = fold::splat(self.f, b) == Some(fold::mask(vt.scalar().bits()));
        // Absolute value.
        if int && vt == ty && (zero && p == IPred::Slt || ones && p == IPred::Sgt) {
            let (neg, pos) = if p == IPred::Slt { (t, e) } else { (e, t) };
            if pos == a && as_neg(self.f, neg) == Some(a) {
                let strict = self.f.inst(neg).flags.has(Fl::NSW);
                let k = self.f.iconst(Ty::I1, strict as u64);
                return Some(To::Inst(self.intrin(Abs, ty, &[a, k])));
            }
            if neg == a && as_neg(self.f, pos) == Some(a) {
                let no = self.f.iconst(Ty::I1, 0);
                let x = self.call(Abs, ty, &[a, no]);
                let z = self.f.zero(ty);
                return Some(To::Inst(Inst::bin(Op::Sub, ty, z, x)));
            }
        }
        // Saturated operations.
        if int && vt == ty && !p.is_signed() {
            // x > y ? x - y : 0, however it is written.
            let (d, z, p) = if fold::splat(self.f, e) == Some(0) { (t, e, p) } else { (e, t, p.inverse()) };
            if fold::splat(self.f, z) == Some(0) {
                let (x, y) = match p {
                    IPred::Ugt | IPred::Uge => (a, b),
                    IPred::Ult | IPred::Ule => (b, a),
                    _ => (Val::NONE, Val::NONE),
                };
                if x.is_some() {
                    let s = *self.f.inst(d);
                    if s.op == Op::Sub && s.va() == x && s.vb() == y {
                        return Some(To::Inst(self.intrin(USubSat, ty, &[x, y])));
                    }
                    // x > k ? x - k : 0, with the constant on either side of the limit.
                    if let (Some((u, n, _)), Some(k)) = (as_add_const(self.f, d), fold::splat(self.f, y))
                        && u == x
                    {
                        let n = n.wrapping_neg() & fold::mask(w);
                        let lim = if p == IPred::Ugt { k } else { k.wrapping_sub(1) };
                        if n == lim || n == lim.wrapping_add(1) {
                            let n = self.int(ty, n);
                            return Some(To::Inst(self.intrin(USubSat, ty, &[x, n])));
                        }
                    }
                }
            }
        }
        // x == 0 ? bits : cttz(x)
        if matches!(p, IPred::Eq | IPred::Ne) && zero {
            let (at_zero, other) = if p == IPred::Eq { (t, e) } else { (e, t) };
            let x = self.f.inst(other);
            let wide = if x.op == Op::ZExt || x.op == Op::Trunc { x.va() } else { other };
            if let Some((n @ (Cttz | Ctlz), args)) = as_intrin(self.f, wide)
                && args[0] == a
                && fold::splat(self.f, at_zero) == Some(vt.scalar().bits() as u128)
            {
                if self.f.as_iconst(args[1]) == Some(0) {
                    return Some(To::Val(other));
                }
                let no = self.f.iconst(Ty::I1, 0);
                let r = self.call(n, vt, &[a, no]);
                if wide == other {
                    return Some(To::Val(r));
                }
                let op = self.f.op(other);
                return Some(To::Inst(Inst::un(op, ty, r)));
            }
            // x == 0 ? 0 : x & y, x * y (y not poison), popcount(x)...
            if fold::splat(self.f, at_zero) == Some(0) && int {
                let d = *self.f.inst(other);
                let absorbs = match d.op {
                    Op::And | Op::Mul => d.va() == a || d.vb() == a,
                    Op::Shl | Op::LShr | Op::AShr => d.va() == a,
                    Op::ZExt | Op::SExt | Op::Trunc => d.va() == a,
                    Op::Intrin => intrin_is(self.f, other, Ctpop) && self.f.args(other)[0] == a,
                    _ => false,
                };
                if absorbs {
                    let safe = d.op.is_cast()
                        || d.op == Op::Intrin
                        || {
                            let y = if d.va() == a { d.vb() } else { d.va() };
                            bits::not_poison(self.ctx, self.f, y, 2) && !matches!(d.op, Op::Shl | Op::LShr | Op::AShr)
                                || is_num(self.f, y)
                        };
                    if safe {
                        return Some(To::Val(other));
                    }
                }
            }
        }
        // One bit tested, moved where the constant wants it: (x & b) != 0 ? k : 0.
        if int && !ty.is_vec() && zero && matches!(p, IPred::Eq | IPred::Ne) && vt.is_int() && vt.bits() <= 64 && ty.bits() <= 64 {
            let (set, clear) = if p == IPred::Ne { (t, e) } else { (e, t) };
            if let (Some(k), Some(0), Some((_, m))) =
                (self.f.as_iconst(set), self.f.as_iconst(clear), with_const(self.f, a, Op::And))
                && m.is_power_of_two()
                && k.is_power_of_two()
            {
                let (from, to) = (m.trailing_zeros(), k.trailing_zeros());
                let r = if vt == ty {
                    a
                } else {
                    let op = if vt.bits() < ty.bits() { Op::ZExt } else { Op::Trunc };
                    if op == Op::Trunc && from >= ty.bits() {
                        return None;
                    }
                    self.un(op, ty, a)
                };
                if from == to {
                    return Some(To::Val(r));
                }
                let n = self.f.iconst(ty, from.abs_diff(to) as u64);
                let op = if to > from { Op::Shl } else { Op::LShr };
                if op == Op::Shl || from < ty.bits() {
                    return Some(To::Inst(Inst::bin(op, ty, r, n)));
                }
            }
        }
        None
    }

    /// `x > C ? C : max(x, L)` is `min(max(x, L), C)`, and the like: a clamp whose second test looks at the original value.
    fn clamp(&mut self, q: &Inst, t: Val, e: Val, ty: Ty) -> R {
        use Intrinsic::*;
        let w = ty.scalar().bits();
        let all = fold::mask(w);
        let x = q.va();
        let k = fold::splat(self.f, q.vb())?;
        // The constant when the test holds, whatever the way it is written.
        let (p, c, other) = if let Some(c) = fold::splat(self.f, t) {
            (q.ipred(), c, e)
        } else {
            (q.ipred().inverse(), fold::splat(self.f, e)?, t)
        };
        let (n, args) = as_intrin(self.f, other)?;
        if !matches!(n, SMin | SMax | UMin | UMax) || args[0] != x {
            return None;
        }
        let l = fold::splat(self.f, args[1])?;
        // In the order of the comparison: from the smallest number up.
        let flip = if p.is_signed() { 1u128 << (w - 1) } else { 0 };
        let (k, l, c0) = (k ^ flip, l ^ flip, c ^ flip);
        // As x > k or x < k.
        let (up, k) = match p {
            IPred::Sgt | IPred::Ugt => (true, k),
            IPred::Sge | IPred::Uge if k > 0 => (true, k - 1),
            IPred::Slt | IPred::Ult => (false, k),
            IPred::Sle | IPred::Ule if k < all => (false, k + 1),
            _ => return None,
        };
        let want = match (p.is_signed(), up) {
            (true, true) => (SMax, SMin),
            (true, false) => (SMin, SMax),
            (false, true) => (UMax, UMin),
            (false, false) => (UMin, UMax),
        };
        // At the limit itself both arms agree, so the test may include it or not.
        let limit = if up { k == c0 || k + 1 == c0 } else { k == c0 || k == c0 + 1 };
        let inside = if up { l <= c0 } else { l >= c0 };
        if n != want.0 || !limit || !inside {
            return None;
        }
        let c = self.int(ty, c);
        Some(To::Inst(self.intrin(want.1, ty, &[other, c])))
    }

    /// `c ? x op z : y op z`
    fn select_ops(&mut self, c: Val, x: &Inst, y: &Inst, ty: Ty) -> R {
        if x.sub != y.sub {
            return None;
        }
        let fl = Fl(x.flags.0 & y.flags.0);
        match x.op {
            op if op.is_cast() && op != Op::BitCast => {
                let from = self.f.ty(x.va());
                if from != self.f.ty(y.va()) || from == Ty::I1 || from.is_vec() {
                    return None;
                }
                let s = self.emit(Inst::select(from, c, x.va(), y.va()));
                Some(To::Inst(Inst::un(op, ty, s).with(fl)))
            }
            Op::FNeg => {
                let s = self.emit(Inst::select(ty, c, x.va(), y.va()));
                Some(To::Inst(Inst::un(Op::FNeg, ty, s).with(fl)))
            }
            op if op.is_int_bin() && !op.is_div() || op.is_float_bin() => {
                let (mut p, mut q, mut z, mut left) = (Val::NONE, Val::NONE, Val::NONE, true);
                if x.b == y.b {
                    (p, q, z) = (x.va(), y.va(), x.vb());
                } else if x.a == y.a {
                    (p, q, z, left) = (x.vb(), y.vb(), x.va(), false);
                } else if op.is_commutative() && x.a == y.b {
                    (p, q, z) = (x.vb(), y.va(), x.va());
                } else if op.is_commutative() && x.b == y.a {
                    (p, q, z) = (x.va(), y.vb(), x.vb());
                }
                if p.is_none() {
                    return None;
                }
                let s = self.emit(Inst::select(ty, c, p, q));
                let (l, r) = if left { (s, z) } else { (z, s) };
                Some(To::Inst(Inst::bin(op, ty, l, r).with(fl)))
            }
            Op::Gep => {
                if x.c != y.c {
                    // Constant offsets: a choice between two addresses of the same object, cheap when close to a shift.
                    if x.a == y.a && x.vb().is_none() && y.vb().is_none() {
                        let (k, l) = (x.disp() as i64 as u64, y.disp() as i64 as u64);
                        let d = k.wrapping_sub(l);
                        if d.is_power_of_two() || d.wrapping_neg().is_power_of_two() {
                            let (k, l) = (self.f.iconst(Ty::I64, k), self.f.iconst(Ty::I64, l));
                            let s = self.emit(Inst::select(Ty::I64, c, k, l));
                            return Some(To::Inst(Inst::gep(x.va(), s, 1, 0)));
                        }
                    }
                    return None;
                }
                let fl = Fl(x.flags.0 & y.flags.0);
                if x.b == y.b {
                    let s = self.emit(Inst::select(Ty::PTR, c, x.va(), y.va()));
                    return Some(To::Inst(Inst { a: s.0, ..*x }.with(fl)));
                }
                if x.a == y.a && x.vb().is_some() && y.vb().is_some() {
                    let s = self.emit(Inst::select(Ty::I64, c, x.vb(), y.vb()));
                    return Some(To::Inst(Inst { b: s.0, ..*x }.with(fl)));
                }
                None
            }
            _ => None,
        }
    }
}

/// Is `q` settled on the operands of `p`, which holds?
pub(crate) fn implied_by(p: IPred, q: IPred) -> Option<bool> {
    // Equal, then (unsigned, signed): less less, less greater, greater less, greater greater.
    let set = |p: IPred| -> u8 {
        (0..5).filter(|&k| {
            let (a, b): (u64, u64) = [(1, 1), (0, 1), (1, 2), (2, 1), (1, 0)][k as usize];
            p.eval(a, b, 2)
        }).fold(0, |s, k| s | 1 << k)
    };
    let (p, q) = (set(p), set(q));
    if p & !q == 0 {
        Some(true)
    } else if p & q == 0 {
        Some(false)
    } else {
        None
    }
}
