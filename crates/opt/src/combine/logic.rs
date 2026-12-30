//! And, Or, Xor: masks, comparisons joined by logic, bytes put back together.
use super::int::with_const;
use super::*;
use crate::simplify::{as_intrin, as_not, is_const, is_num, is_op};

impl Cx<'_> {
    pub(super) fn and(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        let all = fold::mask(w);
        let bits = |op, x, y| Some(To::Inst(Inst::bin(op, ty, x, y)));
        if ty.scalar() == Ty::I1
            && let Some(r) = self.join_tests(true, a, b, ty)
        {
            return Some(r);
        }
        if let Some(k) = fold::splat(self.f, b) {
            let d = *self.f.inst(a);
            if let Some((x, c)) = with_const(self.f, a, Op::And) {
                let m = self.int(ty, c & k);
                return bits(Op::And, x, m);
            }
            match d.op {
                Op::Or | Op::Xor if is_num(self.f, d.vb()) && self.once(a) => {
                    let c = fold::splat(self.f, d.vb());
                    if let Some(c) = c {
                        if d.op == Op::Or && c & k == k {
                            return Some(To::Val(b));
                        }
                        // Constants last: (x | c) & k is (x & k) | (c & k). Fewer bits in the constant.
                        if c & !k != 0 {
                            let m = self.int(ty, c & k);
                            let x = self.bin(d.op, d.va(), m);
                            return bits(Op::And, x, b);
                        }
                    }
                }
                // Low bits only: extensions and truncations go through.
                Op::ZExt if self.once(a) => {
                    let from = self.f.ty(d.va());
                    if from.scalar().bits() >= 8 {
                        let m = self.int(from, k);
                        let x = self.bin(Op::And, d.va(), m);
                        return Some(To::Inst(Inst::un(Op::ZExt, ty, x)));
                    }
                }
                Op::SExt => {
                    let from = self.f.ty(d.va());
                    let fw = from.scalar().bits();
                    if k <= fold::mask(fw) && fw > 1 {
                        let x = self.un(Op::ZExt, ty, d.va());
                        return bits(Op::And, x, b);
                    }
                    if fw == 1 {
                        let z = self.f.zero(ty);
                        return Some(To::Inst(Inst::select(ty, d.va(), b, z)));
                    }
                }
                // The sign bit alone.
                Op::AShr if k == 1 => {
                    if let Some(c) = fold::splat(self.f, d.vb())
                        && c == w as u128 - 1
                    {
                        return bits(Op::LShr, d.va(), d.vb());
                    }
                }
                // -x & 1 is x & 1.
                Op::Sub if k == 1 && fold::splat(self.f, d.va()) == Some(0) => return bits(Op::And, d.vb(), b),
                _ => {}
            }
            if bits::width(ty).is_some() {
                if let Some(x) = self.demand(a, k as u64, 4) {
                    return bits(Op::And, x, b);
                }
                // Ones that make no difference: the mask shorter, or low.
                let known = self.bits(a).zero as u128;
                let short = k & !known;
                if short != k && short != 0 {
                    let low = fold::mask(128 - short.leading_zeros());
                    let better = if low & !known == short { low } else { short };
                    if better != k && (better.wrapping_add(1).is_power_of_two() || !k.wrapping_add(1).is_power_of_two() && better < k) {
                        let m = self.int(ty, better);
                        return bits(Op::And, a, m);
                    }
                }
            }
            return None;
        }
        for (x, y) in [(a, b), (b, a)] {
            let d = *self.f.inst(x);
            // (~y | z) & y, (y ^ z) & y, (z - 1)...
            if d.op == Op::Or {
                for (p, q) in [(d.va(), d.vb()), (d.vb(), d.va())] {
                    if as_not(self.f, p) == Some(y) || as_not(self.f, y) == Some(p) {
                        return bits(Op::And, q, y);
                    }
                }
            }
            if d.op == Op::Xor && self.once(x) {
                for (p, q) in [(d.va(), d.vb()), (d.vb(), d.va())] {
                    // (y ^ z) & y is y & ~z.
                    if p == y && !is_const(self.f, q) {
                        let n = self.not(q);
                        return bits(Op::And, y, n);
                    }
                }
            }
            // sext(bool) & y is a choice.
            if d.op == Op::SExt && self.f.ty(d.va()) == Ty::I1 {
                let z = self.f.zero(ty);
                return Some(To::Inst(Inst::select(ty, d.va(), y, z)));
            }
            // Constants last: (p & c) & y is (p & y) & c.
            if let Some((p, c)) = with_const(self.f, x, Op::And)
                && self.once(x)
                && !is_const(self.f, y)
            {
                let s = self.bin(Op::And, p, y);
                let m = self.int(ty, c);
                return bits(Op::And, s, m);
            }
        }
        // ~x & ~y is ~(x | y).
        if let (Some(x), Some(y)) = (as_not(self.f, a), as_not(self.f, b))
            && (self.once(a) || self.once(b))
        {
            let o = self.bin(Op::Or, x, y);
            let ones = fold::all_ones(self.f, ty);
            return bits(Op::Xor, o, ones);
        }
        // (x | y) & ~(x & y) is x ^ y.
        for (x, y) in [(a, b), (b, a)] {
            if let Some(n) = as_not(self.f, y)
                && let (Some(p), Some(q)) = (is_op(self.f, x, Op::Or), is_op(self.f, n, Op::And))
                && ((p.a, p.b) == (q.a, q.b) || (p.a, p.b) == (q.b, q.a))
            {
                return bits(Op::Xor, p.va(), p.vb());
            }
        }
        let _ = all;
        self.common(Op::And, a, b, ty)
    }

    /// `(x op z) & (y op z)` and the like: the common part taken out.
    fn common(&mut self, op: Op, a: Val, b: Val, ty: Ty) -> R {
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        if x.op != y.op || !(self.once(a) && self.once(b)) {
            return None;
        }
        match x.op {
            // Casts: do the operation in the source type.
            Op::ZExt | Op::SExt | Op::Trunc | Op::BitCast if self.f.ty(x.va()) == self.f.ty(y.va()) => {
                let t = self.f.ty(x.va());
                if !t.scalar().is_int() {
                    return None;
                }
                let r = self.bin(op, x.va(), y.va());
                Some(To::Inst(Inst::un(x.op, ty, r)))
            }
            Op::Shl | Op::LShr | Op::AShr if x.b == y.b => {
                let r = self.bin(op, x.va(), y.va());
                Some(To::Inst(Inst::bin(x.op, ty, r, x.vb())))
            }
            Op::And | Op::Or if x.op != op && op != Op::Xor => {
                // Distribution: (p & z) | (q & z) is (p | q) & z.
                let (p, q, z) = if x.b == y.b {
                    (x.va(), y.va(), x.vb())
                } else if x.a == y.a {
                    (x.vb(), y.vb(), x.va())
                } else if x.a == y.b {
                    (x.vb(), y.va(), x.va())
                } else if x.b == y.a {
                    (x.va(), y.vb(), x.vb())
                } else {
                    return None;
                };
                let r = self.bin(op, p, q);
                Some(To::Inst(Inst::bin(x.op, ty, r, z)))
            }
            Op::And if op == Op::Xor => {
                let (p, q, z) = if x.b == y.b {
                    (x.va(), y.va(), x.vb())
                } else if x.a == y.a {
                    (x.vb(), y.vb(), x.va())
                } else {
                    return None;
                };
                let r = self.bin(op, p, q);
                Some(To::Inst(Inst::bin(Op::And, ty, r, z)))
            }
            _ => None,
        }
    }

    pub(super) fn or(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        let bits = |op, x, y| Some(To::Inst(Inst::bin(op, ty, x, y)));
        if ty.scalar() == Ty::I1
            && let Some(r) = self.join_tests(false, a, b, ty)
        {
            return Some(r);
        }
        let disjoint = i.flags.has(Fl::DISJOINT);
        if let Some(k) = fold::splat(self.f, b) {
            if let Some((x, c)) = with_const(self.f, a, Op::Or) {
                let m = self.int(ty, c | k);
                let fl = Fl(i.flags.0 & self.f.inst(a).flags.0);
                return Some(To::Inst(Inst::bin(Op::Or, ty, x, m).with(fl)));
            }
            // (x & c) | k where k covers what the mask clears.
            if let Some((x, c)) = with_const(self.f, a, Op::And)
                && c | k == fold::mask(w)
            {
                return bits(Op::Or, x, b);
            }
            // (x ^ c) | k, no bit of k being set before: x ^ (c ^ k).
            if let Some((x, c)) = with_const(self.f, a, Op::Xor)
                && (disjoint || bits::width(ty).is_some() && self.bits(a).zero as u128 & k == k)
            {
                let m = self.int(ty, c ^ k);
                return bits(Op::Xor, x, m);
            }
            // (x ^ c) | k: the bits of c inside k do not matter.
            if let Some((x, c)) = with_const(self.f, a, Op::Xor)
                && c & k != 0
                && self.once(a)
            {
                let m = self.int(ty, c & !k);
                let x = self.bin(Op::Xor, x, m);
                return bits(Op::Or, x, b);
            }
            if disjoint {
                // An addition in disguise: x + c | k.
                if let Some((x, c, fl)) = super::int::as_add_const(self.f, a)
                    && self.f.op(a) == Op::Add
                {
                    let (s, u, o) = fold::add_ov(c, k, w);
                    let s = self.int(ty, s);
                    let mut f = Fl(0);
                    if fl.has(Fl::NUW) && !u {
                        f |= Fl::NUW;
                    }
                    if fl.has(Fl::NSW) && !o && (fold::sx(c, w) < 0) == (fold::sx(k, w) < 0) {
                        f |= Fl::NSW;
                    }
                    return Some(To::Inst(Inst::bin(Op::Add, ty, x, s).with(f)));
                }
            }
            if let Some(r) = self.gather(a, b, ty) {
                return Some(r);
            }
            return self.set_disjoint(i);
        }
        for (x, y) in [(a, b), (b, a)] {
            let d = *self.f.inst(x);
            if d.op == Op::And {
                for (p, q) in [(d.va(), d.vb()), (d.vb(), d.va())] {
                    // (~y & z) | y is z | y.
                    if as_not(self.f, p) == Some(y) || as_not(self.f, y) == Some(p) {
                        return bits(Op::Or, q, y);
                    }
                }
            }
            if d.op == Op::Xor && (d.va() == y || d.vb() == y) {
                // (y ^ z) | y is y | z.
                let z = if d.va() == y { d.vb() } else { d.va() };
                if !is_const(self.f, z) {
                    return bits(Op::Or, y, z);
                }
            }
            if d.op == Op::SExt && self.f.ty(d.va()) == Ty::I1 {
                let m = fold::all_ones(self.f, ty);
                return Some(To::Inst(Inst::select(ty, d.va(), m, y)));
            }
            if let Some((p, c)) = with_const(self.f, x, Op::Or)
                && self.once(x)
                && !is_const(self.f, y)
            {
                let s = self.bin(Op::Or, p, y);
                let m = self.int(ty, c);
                return bits(Op::Or, s, m);
            }
        }
        if let (Some(x), Some(y)) = (as_not(self.f, a), as_not(self.f, b))
            && (self.once(a) || self.once(b))
        {
            let o = self.bin(Op::And, x, y);
            let ones = fold::all_ones(self.f, ty);
            return bits(Op::Xor, o, ones);
        }
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        let same = (x.a, x.b) == (y.a, y.b) || (x.a, x.b) == (y.b, y.a);
        // (x ^ y) | (x & y) is x | y; (x & y) | ~(x | y) is ~(x ^ y).
        if same && matches!((x.op, y.op), (Op::Xor, Op::And) | (Op::And, Op::Xor)) {
            return bits(Op::Or, x.va(), x.vb());
        }
        // (x & ~y) | (y & ~x) is x ^ y.
        if x.op == Op::And && y.op == Op::And {
            for (p, q) in [(x.va(), x.vb()), (x.vb(), x.va())] {
                if let Some(n) = as_not(self.f, q) {
                    for (r, s) in [(y.va(), y.vb()), (y.vb(), y.va())] {
                        if r == n && as_not(self.f, s) == Some(p) {
                            return bits(Op::Xor, p, n);
                        }
                    }
                }
            }
            // (x & c) | (y & ~c) with x and y already masked: nothing.
            if let (Some((p, c)), Some((q, d))) = (with_const(self.f, a, Op::And), with_const(self.f, b, Op::And))
                && p == q
            {
                let m = self.int(ty, c | d);
                return bits(Op::And, p, m);
            }
        }
        if let Some(r) = self.rotate(a, b, ty) {
            return Some(r);
        }
        if let Some(r) = self.gather(a, b, ty) {
            return Some(r);
        }
        if let Some(r) = self.merge_by_mask(a, b, ty) {
            return Some(r);
        }
        if let Some(r) = self.common(Op::Or, a, b, ty) {
            return Some(r);
        }
        self.set_disjoint(i)
    }

    fn set_disjoint(&mut self, i: &Inst) -> R {
        let w = bits::width(i.ty)?;
        if i.flags.has(Fl::DISJOINT) {
            return None;
        }
        let (x, y) = (self.bits(i.va()), self.bits(i.vb()));
        ((x.zero | y.zero) as u128 & fold::mask(w) == fold::mask(w)).then_some(To::Inst(i.with(Fl::DISJOINT)))
    }

    /// `(x << n) | (y >> (w - n))`.
    fn rotate(&mut self, a: Val, b: Val, ty: Ty) -> R {
        let w = ty.scalar().bits();
        if ty.is_vec() || !matches!(w, 8 | 16 | 32 | 64) {
            return None;
        }
        let (p, q) = (*self.f.inst(a), *self.f.inst(b));
        let (l, r) = match (p.op, q.op) {
            (Op::Shl, Op::LShr) => (p, q),
            (Op::LShr, Op::Shl) => (q, p),
            _ => return None,
        };
        let (n, m) = (l.vb(), r.vb());
        if let (Some(j), Some(k)) = (fold::splat(self.f, n), fold::splat(self.f, m)) {
            if j + k == w as u128 && (l.a == r.a || self.once(a) && self.once(b)) {
                return Some(To::Inst(self.intrin(Intrinsic::Fshl, ty, &[l.va(), r.va(), n])));
            }
            return None;
        }
        if l.a != r.a {
            return None;
        }
        // Amounts n and (w - n) or (-n & (w - 1)).
        let strip = |f: &Func, v: Val| match with_const(f, v, Op::And) {
            Some((x, c)) if c == w as u128 - 1 => (x, true),
            _ => (v, false),
        };
        let ((n0, mask_n), (m0, mask_m)) = (strip(self.f, n), strip(self.f, m));
        let opposite = |f: &Func, x: Val, y: Val, masked: bool| {
            // y == k - x, k being the width (or 0 when masked).
            is_op(f, y, Op::Sub).is_some_and(|s| {
                s.vb() == x && fold::splat(f, s.va()).is_some_and(|k| if masked { k % w as u128 == 0 } else { k == w as u128 })
            })
        };
        // Without a mask on both, a shift by 0 meets one by w: poison there, so a rotation is right too.
        if opposite(self.f, n0, m0, mask_m) || opposite(self.f, n, m0, mask_m) {
            let _ = mask_n;
            return Some(To::Inst(self.intrin(Intrinsic::Fshl, ty, &[l.va(), l.va(), n])));
        }
        if opposite(self.f, m0, n0, mask_n) || opposite(self.f, m, n0, mask_n) {
            return Some(To::Inst(self.intrin(Intrinsic::Fshr, ty, &[l.va(), l.va(), m])));
        }
        None
    }

    /// Bytes taken from one value and put in another order: a byte swap, a rotation, or the value itself.
    fn gather(&mut self, a: Val, b: Val, ty: Ty) -> R {
        let w = ty.bits();
        if ty.is_vec() || !matches!(w, 16 | 32 | 64) {
            return None;
        }
        // Only at the root of the tree, and when it looks like one.
        let shape = |f: &Func, v: Val| matches!(f.op(v), Op::Shl | Op::LShr | Op::Or | Op::And | Op::ZExt | Op::Intrin);
        if !shape(self.f, a) || !shape(self.f, b) {
            return None;
        }
        let n = (w / 8) as usize;
        let mut from = [Byte::Zero; 8];
        let mut src = Val::NONE;
        let mut many = false;
        let mut budget = 40;
        for k in 0..n {
            let x = self.byte(a, k as u32, &mut budget)?;
            let y = self.byte(b, k as u32, &mut budget)?;
            from[k] = match (x, y) {
                (Byte::Zero, z) | (z, Byte::Zero) => z,
                _ => return None,
            };
            if let Byte::Of(v, _) = from[k] {
                if src.is_some() && src != v {
                    many = true;
                }
                src = v;
            }
        }
        if many {
            return self.gather_loads(&from[..n], ty);
        }
        if src.is_none() {
            return None;
        }
        let st = self.f.ty(src);
        let sn = st.bits() / 8;
        let at = |k: usize| if let Byte::Of(_, j) = from[k] { Some(j) } else { None };
        // Reversed bytes, over the whole width or its low or high part.
        for m in [n, n / 2] {
            if m < 2 || sn as usize != m && sn as usize != n {
                continue;
            }
            for base in [0, n - m] {
                let rest = (0..n).all(|k| (k >= base && k < base + m) || at(k).is_none());
                let rev = |lo: u32| (0..m).all(|k| at(base + k) == Some(lo + (m - 1 - k) as u32));
                if !rest {
                    continue;
                }
                for lo in [0, sn - m as u32] {
                    if rev(lo) {
                        let t = Ty::int(8 * m as u32);
                        let mut x = src;
                        if lo > 0 {
                            let k = self.f.iconst(st, 8 * lo as u64);
                            x = self.bin(Op::LShr, x, k);
                        }
                        if st != t {
                            x = self.un(Op::Trunc, t, x);
                        }
                        x = self.call(Intrinsic::Bswap, t, &[x]);
                        if t != ty {
                            x = self.un(Op::ZExt, ty, x);
                        }
                        if base > 0 {
                            let k = self.f.iconst(ty, 8 * base as u64);
                            x = self.bin(Op::Shl, x, k);
                        }
                        return Some(To::Val(x));
                    }
                }
            }
        }
        // Partial swap: some bytes missing, a mask does it.
        if sn as usize == n && (0..n).all(|k| at(k).is_none_or(|j| j == (n - 1 - k) as u32)) && (0..n).filter(|&k| at(k).is_some()).count() >= 3 {
            let x = self.call(Intrinsic::Bswap, ty, &[src]);
            let m: u64 = (0..n).filter(|&k| at(k).is_some()).map(|k| 0xff << (8 * k)).sum();
            let m = self.f.iconst(ty, m);
            return Some(To::Inst(Inst::bin(Op::And, ty, x, m)));
        }
        if sn as usize == n && (0..n).all(|k| at(k) == Some(k as u32)) {
            return Some(To::Val(src));
        }
        // All of a narrower source in place: an extension.
        if (sn as usize) < n && (0..n).all(|k| if k < sn as usize { at(k) == Some(k as u32) } else { at(k).is_none() }) {
            return Some(To::Inst(Inst::un(Op::ZExt, ty, src)));
        }
        None
    }

    /// Bytes read one by one from neighbouring places: one load, swapped if they are in the other order.
    fn gather_loads(&mut self, from: &[Byte], ty: Ty) -> R {
        // Only the low bytes, a power of two of them; the rest is zero.
        let m = from.iter().take_while(|b| **b != Byte::Zero).count();
        if !matches!(m, 2 | 4 | 8) || from[m..].iter().any(|b| *b != Byte::Zero) {
            return None;
        }
        let mut loads: Vec<Val> = Vec::with_capacity(m);
        let mut place = Vec::with_capacity(m);
        for b in &from[..m] {
            let Byte::Of(v, j) = *b else { return None };
            let i = self.f.inst(v);
            if i.op != Op::Load || i.flags.any(Fl::VOLATILE) || i.mem().order != Order::NotAtomic || i.ty.is_vec() || i.ty.bits() % 8 != 0 {
                return None;
            }
            if !loads.contains(&v) {
                loads.push(v);
            }
            let a = self.s.alias.of(self.f, i.va());
            place.push((a, a.off + j as i64));
        }
        // Reading them all at once must not cost more than before: nobody else reads them.
        if loads.iter().any(|&l| self.uses(l) > 1) {
            return None;
        }
        let (a, first) = place[0];
        if place.iter().any(|(b, _)| (b.base, b.idx, b.scale) != (a.base, a.idx, a.scale)) {
            return None;
        }
        let up = place.iter().zip(0..).all(|(p, k)| p.1 == first + k);
        let down = place.iter().zip(0..).all(|(p, k)| p.1 == first - k);
        if !up && !down {
            return None;
        }
        // All in one block, and no write from the first to the last.
        let b = self.f.block_of(loads[0]);
        if loads.iter().any(|&l| self.f.block_of(l) != b) {
            return None;
        }
        let mut v = *loads.iter().find(|&&l| {
            // The first one: no other before it, near.
            let mut w = self.f.prev(l);
            let mut n = 0;
            while w.is_some() && n < 48 {
                if loads.contains(&w) {
                    return false;
                }
                w = self.f.prev(w);
                n += 1;
            }
            true
        })?;
        let mut left = loads.len() - 1;
        let mut last = v;
        let mut steps = 0;
        while left > 0 {
            v = self.f.next(v);
            steps += 1;
            if v.is_none() || steps > 64 {
                return None;
            }
            if loads.contains(&v) {
                left -= 1;
                last = v;
            } else if !(self.f.op(v).is_pure() || self.f.op(v) == Op::Load && self.f.inst(v).mem().order == Order::NotAtomic) {
                return None;
            }
        }
        // The address of the lowest byte is that of the load that starts there.
        let low = if up { first } else { first - (m as i64 - 1) };
        let start = *loads.iter().find(|&&l| self.s.alias.of(self.f, self.f.inst(l).va()).off == low)?;
        let l = *self.f.inst(start);
        let t = Ty::int(8 * m as u32);
        // Its address is known at the last load: it comes before it, or is it.
        let x = self.f.insert_before(last, Inst { ty: t, c: 0, flags: Fl(0), sub: Mem::plain(l.mem().align).pack(), ..l });
        self.grow();
        self.count_operands(x);
        self.s.done[x.ix()] = true;
        self.s.alias.add(self.ctx, self.f, x, last);
        let x = if up { x } else { self.call(Intrinsic::Bswap, t, &[x]) };
        Some(if t == ty { To::Val(x) } else { To::Inst(Inst::un(Op::ZExt, ty, x)) })
    }

    /// The low bytes of `a`, when they are bytes that follow each other in one value, taken apart and put back in the same order: Rust's
    /// `Result<[u8; 4], _>` is an i40, with the tag in its first byte.
    pub(super) fn same_bytes(&mut self, a: Val, ty: Ty) -> R {
        let n = ty.bits() / 8;
        if !matches!(ty.bits(), 16 | 32 | 64) || self.f.ty(a).bits() > 128 {
            return None;
        }
        let mut budget = 60;
        let Byte::Of(src, lo) = self.byte(a, 0, &mut budget)? else { return None };
        for k in 1..n {
            match self.byte(a, k, &mut budget)? {
                Byte::Of(v, j) if v == src && j == lo + k => {}
                _ => return None,
            }
        }
        let i = self.f.inst(a);
        if src == a || i.op == Op::LShr && i.va() == src {
            return None;
        }
        let st = self.f.ty(src);
        let mut x = src;
        if lo > 0 {
            let k = crate::fold::int(self.f, st, 8 * lo as u128);
            x = self.bin(Op::LShr, x, k);
        }
        Some(if st == ty { To::Val(x) } else { To::Inst(Inst::un(Op::Trunc, ty, x)) })
    }

    /// Where byte `k` of `v` comes from.
    fn byte(&self, v: Val, k: u32, budget: &mut u32) -> Option<Byte> {
        if *budget == 0 {
            return None;
        }
        *budget -= 1;
        let i = self.f.inst(v);
        let n = i.ty.bits() / 8;
        if k >= n {
            return Some(Byte::Zero);
        }
        if let Some(c) = self.f.as_iconst(v) {
            return (c >> (8 * k) & 0xff == 0).then_some(Byte::Zero);
        }
        let shift = |v: Val| self.f.as_iconst(v).filter(|c| c % 8 == 0 && *c < i.ty.bits() as u64).map(|c| c as u32 / 8);
        match i.op {
            Op::Or => {
                let (x, y) = (self.byte(i.va(), k, budget)?, self.byte(i.vb(), k, budget)?);
                match (x, y) {
                    (Byte::Zero, z) | (z, Byte::Zero) => Some(z),
                    _ => None,
                }
            }
            Op::Shl => match shift(i.vb()) {
                Some(s) if k < s => Some(Byte::Zero),
                Some(s) => self.byte(i.va(), k - s, budget),
                None => Some(Byte::Of(v, k)),
            },
            Op::LShr => match shift(i.vb()) {
                Some(s) if k + s >= n => Some(Byte::Zero),
                Some(s) => self.byte(i.va(), k + s, budget),
                None => Some(Byte::Of(v, k)),
            },
            Op::And => {
                let Some(m) = self.f.as_iconst(i.vb()) else { return Some(Byte::Of(v, k)) };
                match m >> (8 * k) & 0xff {
                    0 => Some(Byte::Zero),
                    0xff => self.byte(i.va(), k, budget),
                    _ => Some(Byte::Of(v, k)),
                }
            }
            Op::ZExt | Op::Trunc if self.f.ty(i.va()).bits() % 8 == 0 => self.byte(i.va(), k, budget),
            Op::Intrin if i.sub == Intrinsic::Bswap as u16 => self.byte(self.f.args(v)[0], n - 1 - k, budget),
            _ => Some(Byte::Of(v, k)),
        }
    }

    pub(super) fn xor(&mut self, i: &Inst) -> R {
        let (a, b, ty) = (i.va(), i.vb(), i.ty);
        let w = ty.scalar().bits();
        let bits = |op, x, y| Some(To::Inst(Inst::bin(op, ty, x, y)));
        if let Some(k) = fold::splat(self.f, b) {
            if let Some((x, c)) = with_const(self.f, a, Op::Xor) {
                let m = self.int(ty, c ^ k);
                return bits(Op::Xor, x, m);
            }
            let d = *self.f.inst(a);
            let not = k == fold::mask(w);
            // The opposite of a test, as a number. (Of another boolean: written this way, see `cast`.)
            if k == 1 && d.op == Op::ZExt && w > 1 && matches!(self.f.op(d.va()), Op::ICmp | Op::FCmp) && self.once(a) && self.once(d.va()) {
                let ones = self.f.ty(d.va());
                let ones = fold::all_ones(self.f, ones);
                let x = self.emit(Inst::bin(Op::Xor, self.f.ty(d.va()), d.va(), ones));
                return Some(To::Inst(Inst::un(Op::ZExt, ty, x)));
            }
            if not {
                match d.op {
                    // The opposite test.
                    Op::ICmp if self.once(a) => return Some(To::Inst(Inst { sub: d.ipred().inverse() as u16, ..d })),
                    Op::FCmp if self.once(a) => return Some(To::Inst(Inst { sub: d.fpred().inverse() as u16, ..d })),
                    // ~(x + c) is (-1 - c) - x.
                    Op::Add => {
                        if let Some(c) = fold::splat(self.f, d.vb()) {
                            let m = self.int(ty, !c);
                            return bits(Op::Sub, m, d.va());
                        }
                    }
                    Op::Sub => {
                        if let Some(c) = fold::splat(self.f, d.va()) {
                            // ~(c - x) is x + ~c.
                            let m = self.int(ty, !c);
                            return bits(Op::Add, d.vb(), m);
                        }
                        // ~(x - y) is y - x - 1: no better.
                    }
                    Op::AShr if self.once(a) => {
                        // ~(~x >> n)
                        if let Some(x) = as_not(self.f, d.va()) {
                            return bits(Op::AShr, x, d.vb());
                        }
                    }
                    // De Morgan, when one side is already negated.
                    Op::And | Op::Or if self.once(a) => {
                        let (x, y) = (as_not(self.f, d.va()), as_not(self.f, d.vb()));
                        let op = if d.op == Op::And { Op::Or } else { Op::And };
                        let flip = |cx: &Cx, v: Val| {
                            matches!(cx.f.op(v), Op::ICmp | Op::FCmp) && cx.once(v) || is_num(cx.f, v)
                        };
                        if x.is_some() && (y.is_some() || flip(self, d.vb())) || y.is_some() && flip(self, d.va())
                            || flip(self, d.va()) && flip(self, d.vb())
                        {
                            let x = x.unwrap_or_else(|| self.not(d.va()));
                            let y = y.unwrap_or_else(|| self.not(d.vb()));
                            return bits(op, x, y);
                        }
                    }
                    // !(c ? x : y), written as logic.
                    Op::Select if self.once(a) && ty == Ty::I1 => {
                        let easy = |cx: &Cx, v: Val| {
                            is_const(cx.f, v) || as_not(cx.f, v).is_some() || matches!(cx.f.op(v), Op::ICmp | Op::FCmp) && cx.once(v)
                        };
                        if easy(self, d.vb()) && easy(self, d.vc()) {
                            let (x, y) = (self.not(d.vb()), self.not(d.vc()));
                            return Some(To::Inst(Inst::select(ty, d.va(), x, y)));
                        }
                    }
                    Op::Intrin if self.once(a) => {
                        // ~min(~x, y) is max(x, ~y).
                        let (n, args) = as_intrin(self.f, a)?;
                        use Intrinsic::*;
                        let m = match n {
                            SMin => SMax,
                            SMax => SMin,
                            UMin => UMax,
                            UMax => UMin,
                            _ => return None,
                        };
                        let (p, q) = (args[0], args[1]);
                        let (x, y) = (as_not(self.f, p), as_not(self.f, q));
                        if x.is_some() && (y.is_some() || is_num(self.f, q)) || y.is_some() && is_num(self.f, p) {
                            let x = x.unwrap_or_else(|| self.not(p));
                            let y = y.unwrap_or_else(|| self.not(q));
                            return Some(To::Inst(self.intrin(m, ty, &[x, y])));
                        }
                    }
                    _ => {}
                }
            }
            // (x | c) ^ c is x & ~c; (x & c) ^ c is ~x & c.
            if d.op == Op::Or && fold::splat(self.f, d.vb()) == Some(k) {
                let m = self.int(ty, !k);
                return bits(Op::And, d.va(), m);
            }
            // Extended booleans: 0 or 1, flipped.
            if bits::width(ty).is_some() {
                let r = self.bits(a);
                // All the bits are known apart from what is flipped: an Or, or an And.
                if r.zero as u128 & k == k {
                    return Some(To::Inst(Inst::bin(Op::Or, ty, a, b).with(Fl::DISJOINT)));
                }
                if r.one as u128 & k == k {
                    let m = self.int(ty, !k);
                    return bits(Op::And, a, m);
                }
            }
            return None;
        }
        for (x, y) in [(a, b), (b, a)] {
            let d = *self.f.inst(x);
            // ~x ^ y is ~(x ^ y).
            if let Some(p) = as_not(self.f, x)
                && self.once(x)
            {
                let r = self.bin(Op::Xor, p, y);
                let ones = fold::all_ones(self.f, ty);
                return bits(Op::Xor, r, ones);
            }
            if let Some((p, c)) = with_const(self.f, x, Op::Xor)
                && self.once(x)
            {
                let r = self.bin(Op::Xor, p, y);
                let m = self.int(ty, c);
                return bits(Op::Xor, r, m);
            }
            // (y & z) ^ y is y & ~z; (y | z) ^ y is z & ~y.
            if matches!(d.op, Op::And | Op::Or) && self.once(x) && (d.va() == y || d.vb() == y) {
                let z = if d.va() == y { d.vb() } else { d.va() };
                let (p, q) = if d.op == Op::And { (y, z) } else { (z, y) };
                let n = self.not(q);
                return bits(Op::And, p, n);
            }
            // (x + s) ^ s with s = x >> 31: the absolute value.
            if d.op == Op::Add
                && let Some(s) = is_op(self.f, y, Op::AShr)
                && fold::splat(self.f, s.vb()) == Some(w as u128 - 1)
            {
                let v = s.va();
                if d.va() == v && d.vb() == y || d.vb() == v && d.va() == y {
                    let p = self.f.iconst(Ty::I1, d.flags.has(Fl::NSW) as u64);
                    return Some(To::Inst(self.intrin(Intrinsic::Abs, ty, &[v, p])));
                }
            }
        }
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        let same = (x.a, x.b) == (y.a, y.b) || (x.a, x.b) == (y.b, y.a);
        if same && matches!((x.op, y.op), (Op::Or, Op::And) | (Op::And, Op::Or)) {
            return bits(Op::Xor, x.va(), x.vb());
        }
        // Two tests of the same values.
        if ty == Ty::I1
            && x.op == Op::ICmp
            && y.op == Op::ICmp
            && fold::splat(self.f, x.vb()) == Some(0)
            && fold::splat(self.f, y.vb()) == Some(0)
            && self.f.ty(x.va()) == self.f.ty(y.va())
            && self.f.ty(x.va()).is_int()
            && self.once(a)
            && self.once(b)
        {
            // Signs: (x < 0) ^ (y < 0) is (x ^ y) < 0.
            let neg = |i: &Inst| i.ipred() == IPred::Slt;
            if neg(&x) && neg(&y) {
                let r = self.bin(Op::Xor, x.va(), y.va());
                return Some(To::Inst(Inst::icmp(IPred::Slt, r, x.vb())));
            }
        }
        if bits::width(ty).is_some() {
            let (p, q) = (self.bits(a), self.bits(b));
            if (p.zero | q.zero) as u128 & fold::mask(w) == fold::mask(w) {
                return Some(To::Inst(Inst::bin(Op::Or, ty, a, b).with(Fl::DISJOINT)));
            }
        }
        self.merge_by_mask(a, b, ty).or_else(|| self.common(Op::Xor, a, b, ty))
    }

    /// `(x & y) | (~x & z)`, the bits of `y` where `x` has ones and those of `z` elsewhere, is `((y ^ z) & x) ^ z`: three operations, not four.
    fn merge_by_mask(&mut self, a: Val, b: Val, ty: Ty) -> R {
        if !self.opt.last || !ty.is_int() || ty == Ty::I1 {
            return None;
        }
        let (p, q) = (is_op(self.f, a, Op::And)?, is_op(self.f, b, Op::And)?);
        if !self.once(a) || !self.once(b) {
            return None;
        }
        for (p, q) in [(p, q), (q, p)] {
            for (n, z) in [(q.va(), q.vb()), (q.vb(), q.va())] {
                let Some(x) = as_not(self.f, n) else { continue };
                if is_const(self.f, x) || !self.once(n) {
                    continue;
                }
                let y = if p.va() == x {
                    p.vb()
                } else if p.vb() == x {
                    p.va()
                } else {
                    continue;
                };
                let d = self.bin(Op::Xor, y, z);
                let d = self.bin(Op::And, d, x);
                return Some(To::Inst(Inst::bin(Op::Xor, ty, d, z)));
            }
        }
        None
    }

    /// The instruction `v`; `!(x == y)`, there when `x == y` is used elsewhere, is a comparison too.
    pub(super) fn test_of(&self, v: Val) -> Inst {
        let i = *self.f.inst(v);
        if i.op == Op::Xor
            && let Some(n) = as_not(self.f, v)
            && let n = *self.f.inst(n)
            && n.op == Op::ICmp
        {
            return Inst { sub: n.ipred().inverse() as u16, ..n };
        }
        i
    }

    /// Two tests on the same values joined by And (`both`) or by Or: one test when possible.
    pub(super) fn join_tests(&mut self, both: bool, a: Val, b: Val, ty: Ty) -> R {
        let (x, y) = (self.test_of(a), self.test_of(b));
        if x.op == Op::FCmp && y.op == Op::FCmp {
            return self.join_fcmps(both, &x, &y);
        }
        if x.op != Op::ICmp || y.op != Op::ICmp || ty.is_vec() {
            // One of them may tell the other: a && (a || c).
            return None;
        }
        let (p, q) = (x.ipred(), y.ipred());
        let vt = self.f.ty(x.va());
        // The same operands: one predicate.
        if x.a == y.a && x.b == y.b || x.a == y.b && x.b == y.a {
            let q = if x.a == y.a { q } else { q.swapped() };
            if let Some(r) = join_preds(both, p, q) {
                return Some(match r {
                    Ok(r) => To::Inst(Inst { sub: r as u16, ..x }),
                    Err(k) => To::Val(self.f.iconst(Ty::I1, k as u64)),
                });
            }
        }
        let once = self.once(a) || self.once(b);
        let zero = |cx: &Cx, v: Val| fold::splat(cx.f, v) == Some(0);
        // Both zero, or one of them not: (x | y) == 0.
        let eq = if both { IPred::Eq } else { IPred::Ne };
        if p == eq && q == eq && zero(self, x.vb()) && zero(self, y.vb()) && once && vt.is_int() && self.f.ty(y.va()) == vt {
            let o = self.bin(Op::Or, x.va(), y.va());
            return Some(To::Inst(Inst::icmp(eq, o, x.vb())));
        }
        // Bits all set: (x & m) == m && (x & n) == n.
        // Signs: x < 0 && y < 0 is (x & y) < 0; x < 0 || y < 0 is (x | y) < 0, and the same with >= 0.
        if vt.is_int() && self.f.ty(y.va()) == vt && once {
            let sign = |cx: &Cx, i: &Inst| match i.ipred() {
                IPred::Slt if zero(cx, i.vb()) => Some(true),
                IPred::Sgt if fold::splat(cx.f, i.vb()) == Some(fold::mask(vt.bits())) => Some(false),
                _ => None,
            };
            if let (Some(s), Some(t)) = (sign(self, &x), sign(self, &y))
                && s == t
            {
                // Negative together, or not negative together.
                let op = if both == s { Op::And } else { Op::Or };
                let r = self.bin(op, x.va(), y.va());
                return Some(To::Inst(Inst { a: r.0, ..x }));
            }
        }
        // Ranges of one value.
        if let (Some(k), Some(l)) = (self.f.as_iconst(x.vb()), self.f.as_iconst(y.vb()))
            && vt.is_int()
        {
            let w = vt.bits();
            let (v, dv) = self.minus_const(x.va());
            let (u, du) = self.minus_const(y.va());
            if v == u {
                // Each test as a circular interval of v: start and length.
                let (r, s) = (interval(p, k, dv, w), interval(q, l, du, w));
                if let (Some(r), Some(s)) = (r, s) {
                    let m = fold::mask(w) as u64;
                    let whole = 1u128 << w;
                    let not = |(lo, n): (u64, u128)| ((lo as u128 + n) as u64 & m, whole - n);
                    // The union, or the opposite of the union of the opposites.
                    let (r2, s2) = if both { (not(r), not(s)) } else { (r, s) };
                    if let Some(t) = union(r2, s2, w) {
                        let t = if both { not(t) } else { t };
                        if once || t.1 == 0 || t.1 == whole {
                            return Some(self.test_interval(v, t, w));
                        }
                    }
                }
            }
            // x == a || x == b with a and b one bit apart: (x & ~bit) == a.
            if p == q && x.a == y.a && once && p == if both { IPred::Ne } else { IPred::Eq } {
                let d = k ^ l;
                if d.is_power_of_two() {
                    let m = self.f.iconst(vt, !d);
                    let r = self.bin(Op::And, x.va(), m);
                    let k = self.f.iconst(vt, k & !d);
                    return Some(To::Inst(Inst::icmp(p, r, k)));
                }
                // Or a power of two apart: ((x - a) & ~d) == 0.
                let low = if k.wrapping_sub(l) & fold::mask(w) as u64 <= l.wrapping_sub(k) & fold::mask(w) as u64 { l } else { k };
                let d = (k ^ l ^ low).wrapping_sub(low) & fold::mask(w) as u64;
                if d.is_power_of_two() {
                    let by = self.f.iconst(vt, low.wrapping_neg());
                    let r = self.bin(Op::Add, x.va(), by);
                    let m = self.f.iconst(vt, !d);
                    let r = self.bin(Op::And, r, m);
                    let zero = self.f.zero(vt);
                    return Some(To::Inst(Inst::icmp(p, r, zero)));
                }
            }
            // (x & m) == 0 && (x & n) == 0
            if p == eq
                && q == eq
                && once
                && let (Some((r, m)), Some((s, n))) = (with_const(self.f, x.va(), Op::And), with_const(self.f, y.va(), Op::And))
                && r == s
            {
                let (k, l) = (k as u128, l as u128);
                // Fields tested for equality, compatible where they overlap.
                if k & !m == 0 && l & !n == 0 && (k ^ l) & m & n == 0 {
                    let mask = self.int(vt, m | n);
                    let r = self.bin(Op::And, r, mask);
                    let k = self.int(vt, k | l);
                    return Some(To::Inst(Inst::icmp(eq, r, k)));
                }
            }
            // A field test and a test of the rest of the same value, one being a sign test: left.
            // (x & p) != 0 && (x & q) != 0, p and q being single bits: (x & (p | q)) == (p | q).
            let ne = if both { IPred::Ne } else { IPred::Eq };
            if p == ne
                && q == ne
                && k == 0
                && l == 0
                && once
                && let (Some((r, m)), Some((s, n))) = (with_const(self.f, x.va(), Op::And), with_const(self.f, y.va(), Op::And))
                && r == s
                && m.is_power_of_two()
                && n.is_power_of_two()
            {
                let mask = self.int(vt, m | n);
                let r = self.bin(Op::And, r, mask);
                return Some(To::Inst(Inst::icmp(ne.inverse(), r, mask)));
            }
        }
        // 0 <= x && x < n with n not negative: x <u n.
        for (x, y) in [(&x, &y), (&y, &x)] {
            let low = if both { IPred::Sgt } else { IPred::Slt };
            let limit = if both { fold::mask(vt.bits().max(1)) } else { 0 };
            if x.ipred() == low && fold::splat(self.f, x.vb()) == Some(limit) && vt.is_int() && vt.bits() <= 64 && once {
                let v = x.va();
                // y: v < n, or n > v; negated for Or.
                let (r, n) = if y.va() == v {
                    (y.ipred(), y.vb())
                } else if y.vb() == v {
                    (y.ipred().swapped(), y.va())
                } else {
                    continue;
                };
                let r = match (both, r) {
                    (true, IPred::Slt) => IPred::Ult,
                    (true, IPred::Sle) => IPred::Ule,
                    (false, IPred::Sge) => IPred::Uge,
                    (false, IPred::Sgt) => IPred::Ugt,
                    _ => continue,
                };
                if self.bits(n).nonneg() {
                    return Some(To::Inst(Inst::icmp(r, v, n)));
                }
            }
        }
        // x != 0 && y < x: the second is enough.
        for (x, y) in [(&x, &y), (&y, &x)] {
            let v = x.va();
            if !zero(self, x.vb()) {
                continue;
            }
            let r = if y.va() == v {
                y.ipred().swapped()
            } else if y.vb() == v {
                y.ipred()
            } else {
                continue;
            };
            // `r`: other r v.
            if both && x.ipred() == IPred::Ne && r == IPred::Ult {
                return Some(To::Inst(*y));
            }
            if !both && x.ipred() == IPred::Eq && r == IPred::Uge {
                return Some(To::Inst(*y));
            }
        }
        None
    }

    /// `v` as `u - k`: (u, k).
    fn minus_const(&self, v: Val) -> (Val, u64) {
        match with_const(self.f, v, Op::Add) {
            Some((u, c)) => (u, trunc((c as u64).wrapping_neg(), self.f.ty(v).bits())),
            None => (v, 0),
        }
    }

    /// `v` in the circular interval.
    fn test_interval(&mut self, v: Val, (lo, n): (u64, u128), w: u32) -> To {
        let ty = self.f.ty(v);
        if n == 0 || n == 1 << w {
            return To::Val(self.f.iconst(Ty::I1, (n != 0) as u64));
        }
        if n == 1 {
            let k = self.f.iconst(ty, lo);
            return To::Inst(Inst::icmp(IPred::Eq, v, k));
        }
        if n == (1 << w) - 1 {
            let k = self.f.iconst(ty, lo.wrapping_sub(1));
            return To::Inst(Inst::icmp(IPred::Ne, v, k));
        }
        let m = fold::mask(w) as u64;
        let end = (lo as u128 + n) as u64 & m;
        let min = 1u64 << (w - 1);
        if lo == 0 {
            let k = self.f.iconst(ty, end);
            return To::Inst(Inst::icmp(IPred::Ult, v, k));
        }
        if end == 0 {
            let k = self.f.iconst(ty, lo - 1);
            return To::Inst(Inst::icmp(IPred::Ugt, v, k));
        }
        if lo == min {
            let k = self.f.iconst(ty, end);
            return To::Inst(Inst::icmp(IPred::Slt, v, k));
        }
        if end == min {
            let k = self.f.iconst(ty, lo.wrapping_sub(1));
            return To::Inst(Inst::icmp(IPred::Sgt, v, k));
        }
        let d = self.f.iconst(ty, lo.wrapping_neg());
        let x = self.bin(Op::Add, v, d);
        let k = self.f.iconst(ty, n as u64);
        To::Inst(Inst::icmp(IPred::Ult, x, k))
    }
}

#[derive(Copy, Clone, PartialEq, Debug)]
enum Byte {
    Zero,
    /// That byte of that value.
    Of(Val, u32),
}

/// The predicate equal to both (or either) of two on the same operands. `Err`: always that.
fn join_preds(both: bool, p: IPred, q: IPred) -> Option<Result<IPred, bool>> {
    use IPred::*;
    // less, equal, greater; and the order they speak of.
    let split = |p: IPred| match p {
        Eq => (0b010, None),
        Ne => (0b101, None),
        Ult => (0b001, Some(false)),
        Ule => (0b011, Some(false)),
        Ugt => (0b100, Some(false)),
        Uge => (0b110, Some(false)),
        Slt => (0b001, Some(true)),
        Sle => (0b011, Some(true)),
        Sgt => (0b100, Some(true)),
        Sge => (0b110, Some(true)),
    };
    let ((x, s), (y, t)) = (split(p), split(q));
    let signed = match (s, t) {
        (Some(s), Some(t)) if s != t => return None,
        (Some(s), _) | (_, Some(s)) => s,
        _ => false,
    };
    let m = if both { x & y } else { x | y };
    Some(Ok(match (m, signed) {
        (0, _) => return Some(Err(false)),
        (0b111, _) => return Some(Err(true)),
        (0b010, _) => Eq,
        (0b101, _) => Ne,
        (0b001, false) => Ult,
        (0b011, false) => Ule,
        (0b100, false) => Ugt,
        (0b110, false) => Uge,
        (0b001, true) => Slt,
        (0b011, true) => Sle,
        (0b100, true) => Sgt,
        _ => Sge,
    }))
}

/// The values of v for which `(v - d) pred k`, as a circular interval: first value and number of values.
fn interval(p: IPred, k: u64, d: u64, w: u32) -> Option<(u64, u128)> {
    let m = fold::mask(w) as u64;
    let min = 1u64 << (w - 1);
    let whole = 1u128 << w;
    let above = |lo: u64, base: u64| {
        // From lo up to the largest number of the order that starts at base.
        let n = whole - (lo.wrapping_sub(base) & m) as u128;
        (lo, n)
    };
    let (lo, n) = match p {
        IPred::Eq => (k, 1),
        IPred::Ne => (k.wrapping_add(1) & m, whole - 1),
        IPred::Ult => (0, k as u128),
        IPred::Ule => (0, k as u128 + 1),
        IPred::Ugt if k == m => (0, 0),
        IPred::Ugt => above(k + 1, 0),
        IPred::Uge => above(k, 0),
        IPred::Slt => (min, (k.wrapping_sub(min) & m) as u128),
        IPred::Sle => (min, (k.wrapping_sub(min) & m) as u128 + 1),
        IPred::Sgt if k == min - 1 => (0, 0),
        IPred::Sgt => above(k.wrapping_add(1) & m, min),
        IPred::Sge => above(k, min),
    };
    Some((lo.wrapping_add(d) & m, n))
}

/// Two circular intervals as one, when they touch.
fn union(a: (u64, u128), b: (u64, u128), w: u32) -> Option<(u64, u128)> {
    let m = fold::mask(w) as u64;
    let whole = 1u128 << w;
    if a.1 == 0 || b.1 == whole {
        return Some(b);
    }
    if b.1 == 0 || a.1 == whole {
        return Some(a);
    }
    for (a, b) in [(a, b), (b, a)] {
        // b starts inside a, or right after it.
        let d = (b.0.wrapping_sub(a.0) & m) as u128;
        if d <= a.1 {
            let n = a.1.max(d + b.1);
            return Some(if n >= whole { (0, whole) } else { (a.0, n) });
        }
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn intervals() {
        const W: u32 = 4;
        let has = |(lo, n): (u64, u128), v: u64| ((v.wrapping_sub(lo) & 15) as u128) < n;
        for &p in IPred::ALL {
            for k in 0..16 {
                for d in [0, 1, 7, 8, 15] {
                    let r = interval(p, k, d, W).unwrap();
                    for v in 0..16u64 {
                        assert_eq!(has(r, v), p.eval(v.wrapping_sub(d) & 15, k, W), "{p:?} {k} {d} {v} {r:?}");
                    }
                }
            }
        }
        for a in 0..16u64 {
            for n in 0..=16u128 {
                for b in 0..16u64 {
                    for m in 0..=16u128 {
                        if let Some(u) = union((a, n), (b, m), W) {
                            for v in 0..16 {
                                assert_eq!(has(u, v), has((a, n), v) || has((b, m), v), "{a} {n} {b} {m}");
                            }
                        }
                    }
                }
            }
        }
    }

    #[test]
    fn predicates() {
        for &p in IPred::ALL {
            for &q in IPred::ALL {
                for both in [false, true] {
                    let Some(r) = join_preds(both, p, q) else { continue };
                    for x in 0..8 {
                        for y in 0..8 {
                            let (s, t) = (p.eval(x, y, 3), q.eval(x, y, 3));
                            let want = if both { s && t } else { s || t };
                            let got = match r {
                                Ok(r) => r.eval(x, y, 3),
                                Err(k) => k,
                            };
                            assert_eq!(want, got, "{p:?} {q:?} {both} {x} {y}");
                        }
                    }
                }
            }
        }
    }
}
