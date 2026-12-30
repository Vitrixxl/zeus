//! What the branches taken to reach a block tell about integers.
use crate::poly::{Atom, Ext, Poly, Polys};
use zeus_ir::{Block, Cfg, Dom, Func, IPred, Intrinsic, Op, Val};

/// `lo + 1 <= hi` when strict, `lo <= hi` otherwise, both widened the same way: as signed or as unsigned numbers.
#[derive(Clone, Debug)]
pub struct Fact {
    pub signed: bool,
    pub lo: Poly,
    pub hi: Poly,
    pub strict: bool,
}

#[derive(Default, Clone, Debug)]
pub struct Facts {
    pub less: Vec<Fact>,
    pub differ: Vec<Poly>,
}

/// The value and the domain of a comparison operand.
pub fn side(polys: &mut Polys, f: &Func, v: Val, signed: bool) -> Poly {
    polys.ext(f, v, if signed { Ext::S } else { Ext::Z })
}

impl Facts {
    /// Conditions that hold in `b`, looking at a few dominating branches.
    pub fn at(f: &Func, cfg: &Cfg, dom: &Dom, polys: &mut Polys, b: Block) -> Facts {
        let mut facts = Facts::default();
        let mut x = b;
        for _ in 0..12 {
            let d = dom.idom[x.ix()];
            if d == x {
                break;
            }
            let t = *f.inst(f.term(d));
            // The ways back of a loop come from what `x` dominates: the condition held on the way in, and what it compares does not change.
            if t.op == Op::CondBr && t.b != t.c && cfg.preds(x).iter().all(|&p| p == d || dom.dominates(x, p)) {
                facts.learn(f, polys, t.va(), t.b == x.0, 0);
            }
            x = d;
        }
        // Conditions that came along when a loop was moved to a function of its own.
        let mut v = f.first(f.entry());
        for _ in 0..60 {
            if v.is_none() {
                break;
            }
            let i = f.inst(v);
            if i.op == Op::Intrin && Intrinsic::from(i.sub) == Intrinsic::Assume {
                facts.learn(f, polys, f.args(v)[0], true, 0);
            }
            v = f.next(v);
        }
        facts
    }
    fn learn(&mut self, f: &Func, polys: &mut Polys, c: Val, holds: bool, depth: u32) {
        let i = *f.inst(c);
        match i.op {
            Op::And if holds && depth < 4 => {
                self.learn(f, polys, i.va(), true, depth + 1);
                self.learn(f, polys, i.vb(), true, depth + 1);
            }
            Op::Or if !holds && depth < 4 => {
                self.learn(f, polys, i.va(), false, depth + 1);
                self.learn(f, polys, i.vb(), false, depth + 1);
            }
            Op::ICmp if f.ty(i.va()).is_int_or_ptr() && f.ty(i.va()).bits() <= 64 => {
                let p = if holds { i.ipred() } else { i.ipred().inverse() };
                self.add(f, polys, p, i.va(), i.vb());
            }
            _ => {}
        }
    }
    fn add(&mut self, f: &Func, polys: &mut Polys, p: IPred, a: Val, b: Val) {
        let mut both = |signed| (side(polys, f, a, signed), side(polys, f, b, signed));
        match p {
            IPred::Ne => {
                let (x, y) = both(true);
                self.differ.push(x.sub(&y));
                let (x, y) = both(false);
                self.differ.push(x.sub(&y));
            }
            IPred::Eq => {
                for signed in [true, false] {
                    let (x, y) = both(signed);
                    self.less.push(Fact { signed, lo: x.clone(), hi: y.clone(), strict: false });
                    self.less.push(Fact { signed, lo: y, hi: x, strict: false });
                }
            }
            _ => {
                let signed = p.is_signed();
                let (x, y) = both(signed);
                let (lo, hi) = if matches!(p, IPred::Slt | IPred::Sle | IPred::Ult | IPred::Ule) { (x, y) } else { (y, x) };
                let strict = matches!(p, IPred::Slt | IPred::Ult | IPred::Sgt | IPred::Ugt);
                self.less.push(Fact { signed, lo, hi, strict });
            }
        }
    }

    /// What is known of `x` said of `v`, when it is `x + k` in few bits: `n != 2` makes `n - 2` something else than zero, even if it wraps.
    pub fn moved(&mut self, f: &Func, polys: &mut Polys, v: Val) {
        let i = *f.inst(v);
        let bits = f.ty(v).bits();
        if i.op != Op::Add || !f.ty(v).is_int() || bits >= 64 {
            return;
        }
        let Some(k) = f.as_iconst(i.vb()) else { return };
        let zero = k.wrapping_neg() & ((1 << bits) - 1);
        let x = side(polys, f, i.va(), false).offset(-(zero as i64));
        if self.differ.contains(&x) || self.differ.contains(&x.scale(-1)) {
            let y = side(polys, f, v, false);
            self.differ.push(y);
        }
    }

    /// Is `lo < hi` (or `<=`) certain?
    pub fn prove(&self, f: &Func, polys: &Polys, signed: bool, lo: &Poly, hi: &Poly, strict: bool) -> bool {
        let need = strict as i64;
        // Constants, exactly.
        if let (Some(a), Some(b)) = (lo.as_const(), hi.as_const()) {
            let (a, b) = if signed { (a as i128, b as i128) } else { (a as u64 as i128, b as u64 as i128) };
            return a + need as i128 <= b;
        }
        if !signed && !strict && lo.as_const() == Some(0) {
            return true;
        }
        let small = narrow(f, polys, lo) && narrow(f, polys, hi);
        let want = hi.sub(lo);
        if small && want.as_const().is_some_and(|d| d >= need) {
            return true;
        }
        if lo == hi {
            return !strict;
        }
        for k in &self.less {
            // Narrow values are the same number in both domains as soon as they are extended: the facts mix.
            let same = k.signed == signed || small && narrow(f, polys, &k.lo) && narrow(f, polys, &k.hi);
            if !same {
                continue;
            }
            let have = k.strict as i64;
            if small && narrow(f, polys, &k.lo) && narrow(f, polys, &k.hi) {
                // hi - lo = (k.hi - k.lo) + c, and k.hi - k.lo >= have.
                if want.distance(&k.hi.sub(&k.lo)).is_some_and(|c| c.saturating_add(have) >= need) {
                    return true;
                }
            } else if k.lo == *lo && k.hi == *hi {
                if have >= need {
                    return true;
                }
            } else if k.hi == *hi
                && let (Some(a), Some(b)) = (lo.as_const(), k.lo.as_const())
            {
                // lo <= k.lo, k.lo + have <= hi.
                let gap = if signed { b as i128 - a as i128 } else { b as u64 as i128 - a as u64 as i128 };
                if gap + have as i128 >= need as i128 {
                    return true;
                }
            }
        }
        // `n != 0` and `n >= 0` make `n > 0`.
        if strict && (!signed || small) && lo.as_const() == Some(0) && self.differ.contains(hi) {
            return !signed || self.prove(f, polys, signed, lo, hi, false);
        }
        false
    }
    pub fn differ(&self, f: &Func, polys: &Polys, a: &Poly, b: &Poly) -> bool {
        let d = a.sub(b);
        d.as_const().is_some_and(|c| c != 0)
            || self.differ.contains(&d)
            || self.differ.contains(&d.scale(-1))
            || self.prove(f, polys, true, a, b, true)
            || self.prove(f, polys, true, b, a, true)
            || self.prove(f, polys, false, a, b, true)
            || self.prove(f, polys, false, b, a, true)
    }
}

/// Made of small constants times values of 32 bits or less: sums and differences are exact in 64 bits.
pub fn narrow(f: &Func, polys: &Polys, p: &Poly) -> bool {
    p.k.unsigned_abs() < 1 << 40
        && p.terms.iter().all(|&(m, c)| {
            m[1] == 0
                && c.unsigned_abs() < 1 << 16
                && matches!(polys.kind(m[0]), Atom::Val(v, _) if f.ty(v).is_int() && f.ty(v).bits() <= 32)
        })
}
