//! Aggregates and vectors.
use super::*;
use crate::simplify::{as_intrin, is_const, is_op};

impl Cx<'_> {
    pub(super) fn vector(&mut self, i: &Inst) -> R {
        match i.op {
            Op::ExtractValue => self.extract_value(i),
            Op::InsertValue => self.insert_value(i),
            Op::ExtractElt => self.extract_elt(i),
            Op::InsertElt => self.insert_elt(i),
            _ => self.shuffle(i),
        }
    }

    fn extract_value(&mut self, i: &Inst) -> R {
        use Intrinsic::*;
        let a = i.va();
        // Under other insertions.
        let mut v = a;
        for _ in 0..16 {
            let d = *self.f.inst(v);
            if d.op != Op::InsertValue || d.c == i.b {
                break;
            }
            v = d.va();
        }
        if v != a {
            return Some(To::Inst(Inst { a: v.0, ..*i }));
        }
        let (n, args) = as_intrin(self.f, a)?;
        if !matches!(n, SAddO | UAddO | SSubO | USubO | SMulO | UMulO) || self.uses(a) != 1 {
            return None;
        }
        let (x, y) = (args[0], args[1]);
        let ty = self.f.ty(x);
        if i.b == 0 {
            let op = match n {
                SAddO | UAddO => Op::Add,
                SSubO | USubO => Op::Sub,
                _ => Op::Mul,
            };
            return Some(To::Inst(Inst::bin(op, ty, x, y)));
        }
        let cmp = |p: IPred, x: Val, y: Val| Some(To::Inst(Inst { sub: p as u16, ..Inst::bin(Op::ICmp, i.ty, x, y) }));
        match n {
            USubO => cmp(IPred::Ult, x, y),
            UAddO => {
                if let Some(k) = fold::splat(self.f, y) {
                    let k = self.int(ty, !k);
                    return cmp(IPred::Ugt, x, k);
                }
                let s = self.bin(Op::Add, x, y);
                cmp(IPred::Ult, s, x)
            }
            UMulO => {
                let k = fold::splat(self.f, y).filter(|&k| k != 0)?;
                let k = self.int(ty, fold::mask(ty.scalar().bits()) / k);
                cmp(IPred::Ugt, x, k)
            }
            SAddO | SSubO => {
                // Against the limit that can be passed.
                let k = fold::splat(self.f, y)?;
                let w = ty.scalar().bits();
                let k = fold::sx(k, w);
                let k = if n == SAddO { k } else { k.checked_neg()? };
                if w > 64 {
                    return None;
                }
                let (lo, hi) = (-(1i128 << (w - 1)), (1i128 << (w - 1)) - 1);
                if k >= 0 {
                    let k = self.int(ty, (hi - k) as u128);
                    cmp(IPred::Sgt, x, k)
                } else {
                    let k = self.int(ty, (lo - k) as u128);
                    cmp(IPred::Slt, x, k)
                }
            }
            _ => None,
        }
    }

    fn insert_value(&mut self, i: &Inst) -> R {
        // Every field taken from the same aggregate: the aggregate itself.
        let n = self.ctx.types.fields(i.ty);
        if n > 8 {
            return None;
        }
        let e = is_op(self.f, i.vb(), Op::ExtractValue)?;
        let whole = e.va();
        if self.f.ty(whole) != i.ty || e.b != i.c {
            return None;
        }
        let mut seen = 1u32 << i.c;
        let mut v = i.va();
        while seen != (1 << n) - 1 {
            let d = *self.f.inst(v);
            if d.op != Op::InsertValue {
                return None;
            }
            if seen >> d.c & 1 == 0 {
                let e = is_op(self.f, d.vb(), Op::ExtractValue)?;
                if e.va() != whole || e.b != d.c {
                    return None;
                }
                seen |= 1 << d.c;
            }
            v = d.va();
        }
        Some(To::Val(whole))
    }

    fn extract_elt(&mut self, i: &Inst) -> R {
        let (v, ix) = (i.va(), i.vb());
        let k = self.f.as_iconst(ix);
        let d = *self.f.inst(v);
        let vt = self.f.ty(v);
        // Follow the lane as far as it goes.
        if let Some(k) = k {
            let (mut u, mut n) = (v, k as u32);
            for _ in 0..16 {
                let d = *self.f.inst(u);
                match d.op {
                    Op::InsertElt => match self.f.as_iconst(d.vc()) {
                        Some(j) if j != n as u64 => u = d.va(),
                        _ => break,
                    },
                    Op::Shuffle => {
                        let l = self.f.extra[(d.c + n) as usize];
                        if l == u32::MAX {
                            break;
                        }
                        let w = self.f.ty(d.va()).lanes();
                        (u, n) = if l < w { (d.va(), l) } else { (d.vb(), l - w) };
                    }
                    _ => break,
                }
            }
            if u != v {
                let n = self.f.iconst(Ty::I64, n as u64);
                return Some(To::Inst(Inst { a: u.0, b: n.0, ..*i }));
            }
            // Part of an integer.
            if d.op == Op::BitCast {
                let from = self.f.ty(d.va());
                let e = i.ty.bits();
                if from.is_int() && from.bits() <= 64 && i.ty.is_int() {
                    let mut x = d.va();
                    if k > 0 {
                        let s = self.f.iconst(from, k * e as u64);
                        x = self.bin(Op::LShr, x, s);
                    }
                    return Some(To::Inst(Inst::un(Op::Trunc, i.ty, x)));
                }
            }
        }
        // One lane of an operation used for nothing else: the operation on that lane.
        if self.once(v) && k.is_some() {
            let scalar = |cx: &mut Self, x: Val| cx.emit(Inst { a: x.0, ty: cx.f.ty(x).scalar(), ..*i });
            let cheap = |cx: &Cx, x: Val| is_const(cx.f, x) || matches!(cx.f.op(x), Op::InsertElt | Op::Shuffle);
            if (d.op.is_int_bin() && !d.op.is_div() || d.op.is_float_bin() || matches!(d.op, Op::ICmp | Op::FCmp))
                && (cheap(self, d.va()) || cheap(self, d.vb()))
            {
                let (x, y) = (scalar(self, d.va()), scalar(self, d.vb()));
                return Some(To::Inst(Inst { a: x.0, b: y.0, ty: i.ty, ..d }));
            }
            if d.op.is_cast() && d.op != Op::BitCast && self.f.ty(d.va()).lanes() == vt.lanes() || d.op == Op::FNeg {
                let x = scalar(self, d.va());
                return Some(To::Inst(Inst { a: x.0, ty: i.ty, ..d }));
            }
        }
        None
    }

    fn insert_elt(&mut self, i: &Inst) -> R {
        // The same lane written twice in a row.
        let d = *self.f.inst(i.va());
        if d.op == Op::InsertElt && d.vc() == i.vc() {
            return Some(To::Inst(Inst { a: d.a, ..*i }));
        }
        // The last of a chain that puts one value in every lane (`_mm_set1_epi8`): once, then a shuffle.
        let (x, n) = (i.vb(), i.ty.lanes());
        if d.op != Op::InsertElt || d.vb() != x || n < 3 || n > 64 || is_const(self.f, x) {
            return None;
        }
        let mut seen = 1u64.checked_shl(self.f.as_iconst(i.vc())? as u32)?;
        let mut v = i.va();
        while self.f.op(v) == Op::InsertElt && self.f.inst(v).vb() == x {
            seen |= 1u64.checked_shl(self.f.as_iconst(self.f.inst(v).vc())? as u32)?;
            v = self.f.inst(v).va();
        }
        if seen.count_ones() != n {
            return None;
        }
        let (p, zero) = (self.f.poison(i.ty), self.int(Ty::I32, 0));
        let one = self.emit(Inst::new(Op::InsertElt, i.ty, p.0, x.0, zero.0));
        let c = self.f.extra.len() as u32;
        self.f.extra.extend(std::iter::repeat_n(0, n as usize));
        Some(To::Inst(Inst::new(Op::Shuffle, i.ty, one.0, p.0, c)))
    }

    fn shuffle(&mut self, i: &Inst) -> R {
        let (a, b) = (i.va(), i.vb());
        let n = self.f.ty(a).lanes();
        let len = i.ty.lanes() as usize;
        let mut mask: Vec<u32> = self.f.extra[i.c as usize..][..len].to_vec();
        let undef = |f: &Func, v: Val| matches!(f.op(v), Op::Undef | Op::Poison);
        let (mut x, mut y) = (a, b);
        let mut changed = false;
        // Lanes of nothing.
        for l in &mut mask {
            if *l != u32::MAX && undef(self.f, if *l < n { a } else { b }) && self.f.op(if *l < n { a } else { b }) == Op::Poison {
                *l = u32::MAX;
                changed = true;
            }
        }
        let uses = |m: &[u32]| (m.iter().any(|&l| l < n), m.iter().any(|&l| l != u32::MAX && l >= n));
        let (ua, ub) = uses(&mask);
        if a == b && ub {
            for l in &mut mask {
                if *l != u32::MAX && *l >= n {
                    *l -= n;
                }
            }
            y = self.f.poison(self.f.ty(a));
            changed = true;
        } else if !ua && ub {
            for l in &mut mask {
                if *l != u32::MAX {
                    *l -= n;
                }
            }
            (x, y) = (b, self.f.poison(self.f.ty(a)));
            changed = true;
        } else if ua && !ub && self.f.op(b) != Op::Poison {
            y = self.f.poison(self.f.ty(a));
            changed = true;
        }
        // Two shuffles in one, when machines surely do that one in one instruction. Others are what somebody chose with the
        // target in mind (the vectorizer): what looks simpler here can cost more there.
        if !changed {
            let d = *self.f.inst(x);
            if d.op == Op::Shuffle && !uses(&mask).1 {
                let inner: Vec<u32> = self.f.extra[d.c as usize..][..d.ty.lanes() as usize].to_vec();
                for l in &mut mask {
                    if *l != u32::MAX {
                        *l = inner[*l as usize];
                    }
                }
                (x, y) = (d.va(), d.vb());
                let src = self.f.ty(x);
                let one = !mask.iter().any(|&l| l != u32::MAX && l >= src.lanes());
                let first = mask.iter().zip(0..).find(|m| *m.0 != u32::MAX).map_or(0, |m| m.0.wrapping_sub(m.1));
                let run = mask.iter().zip(0..).all(|(&l, k)| l == u32::MAX || l == first.wrapping_add(k));
                let small = src.scalar().bits() >= 32 && src.bits() <= 128 && i.ty.bits() <= 128;
                if !(one && (small || run) || mask == inner) {
                    return None;
                }
                changed = true;
            }
        }
        if !changed {
            return None;
        }
        let c = self.f.add_extra(&mask);
        Some(To::Inst(Inst { a: x.0, b: y.0, c, ..*i }))
    }

    pub(super) fn vector_intrin(&mut self, i: &Inst, n: Intrinsic, a: Val, b: Val) -> R {
        use Intrinsic::*;
        let _ = b;
        let ty = i.ty;
        let d = *self.f.inst(a);
        match n {
            // Bits of a comparison.
            X86Pmovmskb128 | X86Pmovmskb256 | X86Movmskps | X86Movmskpd | X86Movmskps256 | X86Movmskpd256 => {
                let vt = self.f.ty(a);
                let mut s = d;
                if s.op == Op::BitCast && self.f.ty(s.va()).is_vec() && self.f.ty(s.va()).lanes() == vt.lanes() {
                    s = *self.f.inst(s.va());
                }
                if s.op == Op::SExt && self.f.ty(s.va()).scalar() == Ty::I1 {
                    let bits = Ty::int(vt.lanes());
                    let x = self.un(Op::BitCast, bits, s.va());
                    return Some(To::Inst(Inst::un(Op::ZExt, ty, x)));
                }
                None
            }
            ReduceAnd | ReduceOr if self.f.ty(a).scalar() == Ty::I1 && self.f.ty(a).lanes() <= 64 => {
                let t = Ty::int(self.f.ty(a).lanes());
                let x = self.un(Op::BitCast, t, a);
                let k = if n == ReduceOr { self.int(t, 0) } else { fold::all_ones(self.f, t) };
                let p = if n == ReduceOr { IPred::Ne } else { IPred::Eq };
                Some(To::Inst(Inst::icmp(p, x, k)))
            }
            ReduceAdd if d.op == Op::ZExt && self.f.ty(d.va()).scalar() == Ty::I1 && self.f.ty(d.va()).lanes() <= 64 => {
                let t = Ty::int(self.f.ty(d.va()).lanes());
                let x = self.un(Op::BitCast, t, d.va());
                let c = self.call(Ctpop, t, &[x]);
                if t == ty {
                    return Some(To::Val(c));
                }
                Some(To::Inst(Inst::un(if t.bits() < ty.bits() { Op::ZExt } else { Op::Trunc }, ty, c)))
            }
            _ => None,
        }
    }
}
