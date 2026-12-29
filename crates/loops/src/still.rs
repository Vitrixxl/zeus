//! What holds for a loop only when it is supposed to hold for all its phis at once: they are true together, or none is.
//!
//! [`run`]: phis that never leave their first value, which only shows when all of them are supposed not to at once: `j = 1, k = 2;
//! for (..) { j = j * (k - j); k = k * j; }`, an error flag that nothing sets, a state that comes back to itself.
//!
//! [`positive`]: numbers that start positive and stay so, `x = 3125 * x % 65536`: their signed remainders and divisions are unsigned ones.
use crate::an::{Analyses, NO_LOOP};
use zeus_ir::util::Map;
use zeus_ir::{Ctx, Fl, Func, Inst, Op, Val};
use zeus_opt::{fold, fwd::Fwd};

/// Instructions looked at for one loop, and how far behind each other.
const MOST: usize = 200;
const DEEP: u32 = 24;
/// Times that supposed phis are thrown out before giving up.
const TURNS: usize = 16;

struct Trial<'a> {
    ctx: &'a Ctx,
    an: &'a Analyses,
    l: u32,
    /// What each value is worth, if the phis are what they are supposed to be. None: not one number.
    known: Map<Val, Option<Val>>,
}

impl Trial<'_> {
    fn value(&mut self, f: &mut Func, v: Val, deep: u32) -> Option<Val> {
        if f.op(v).is_const() {
            return Some(v);
        }
        if let Some(&k) = self.known.get(&v) {
            return k;
        }
        let b = f.block_of(v);
        if b.is_none() || !self.an.loops.contains(self.l, b) || deep == 0 || self.known.len() > MOST {
            return None;
        }
        // Round a cycle that is not the one of the loop: no.
        self.known.insert(v, None);
        let i = *f.inst(v);
        let k = if i.op == Op::Phi {
            let mut one: Option<Val> = None;
            for (o, _) in f.phi_pairs(v).collect::<Vec<_>>() {
                let x = self.value(f, o, deep - 1)?;
                if one.is_some_and(|y| y != x) {
                    return None;
                }
                one = Some(x);
            }
            one
        } else if i.op == Op::Select {
            match self.value(f, i.va(), deep - 1).and_then(|c| f.as_iconst(c)) {
                Some(c) => self.value(f, if c != 0 { i.vb() } else { i.vc() }, deep - 1),
                None => {
                    let x = self.value(f, i.vb(), deep - 1)?;
                    (self.value(f, i.vc(), deep - 1)? == x).then_some(x)
                }
            }
        } else if i.op.is_int_bin() || i.op.is_float_bin() || i.op.is_cast() || matches!(i.op, Op::ICmp | Op::FCmp | Op::FNeg) {
            let a = self.value(f, i.va(), deep - 1)?;
            let b = if i.op.is_cast() || i.op == Op::FNeg { i.b } else { self.value(f, i.vb(), deep - 1)?.0 };
            let j = Inst { a: a.0, b, ..i };
            fold::inst(self.ctx, f, &j).filter(|&k| matches!(f.op(k), Op::IConst | Op::FConst))
        } else {
            None
        };
        self.known.insert(v, k);
        k
    }
}

/// Fills `fwd` with the phis that are constants. True if there are.
pub fn run(ctx: &Ctx, f: &mut Func, an: &Analyses, fwd: &mut Fwd) -> bool {
    fwd.reset();
    for l in 0..an.loops.loops.len() as u32 {
        let (Some(pre), Some(latch)) = (an.preheader(l), an.latch(l)) else { continue };
        debug_assert_ne!(l, NO_LOOP);
        let mut still: Vec<(Val, Val, Val)> = Vec::new();
        for p in f.block_insts(an.header(l)).take_while(|&v| f.op(v) == Op::Phi) {
            if let (Some(first), Some(next)) = (f.phi_from(p, pre), f.phi_from(p, latch))
                && matches!(f.op(first), Op::IConst | Op::FConst)
                && !f.op(next).is_const()
            {
                still.push((p, first, next));
            }
        }
        // The ones that move are no longer supposed to stay, and what was found with them is worth nothing.
        while !still.is_empty() {
            let mut t = Trial { ctx, an, l, known: still.iter().map(|s| (s.0, Some(s.1))).collect() };
            let before = still.len();
            still.retain(|s| t.value(f, s.2, DEEP) == Some(s.1));
            if still.len() == before {
                break;
            }
        }
        for (p, first, _) in still {
            fwd.set(p, first);
        }
    }
    let any = !fwd.is_empty();
    fwd.apply(f);
    any
}

/// Numbers that are not negative, if the phis in `known` are not.
struct Signs<'a> {
    f: &'a Func,
    known: Map<Val, bool>,
    /// Instructions that may still be looked at.
    left: usize,
}

impl Signs<'_> {
    fn plus(&mut self, v: Val, deep: u32) -> bool {
        let i = *self.f.inst(v);
        if i.op == Op::IConst {
            return self.f.as_sconst(v).is_some_and(|k| k >= 0);
        }
        if let Some(&k) = self.known.get(&v) {
            return k;
        }
        if deep == 0 || self.left == 0 || !i.ty.is_int() || i.ty.bits() > 64 {
            return false;
        }
        self.left -= 1;
        // Round a cycle that no supposed phi is on: no.
        self.known.insert(v, false);
        let nsw = i.flags.has(Fl::NSW);
        let k = match i.op {
            Op::Phi => {
                let from: Vec<Val> = self.f.phi_pairs(v).map(|p| p.0).collect();
                from.iter().all(|&o| self.plus(o, deep - 1))
            }
            Op::Select => self.plus(i.vb(), deep - 1) && self.plus(i.vc(), deep - 1),
            Op::Add | Op::Mul => nsw && self.plus(i.va(), deep - 1) && self.plus(i.vb(), deep - 1),
            Op::Or | Op::Xor | Op::SDiv => self.plus(i.va(), deep - 1) && self.plus(i.vb(), deep - 1),
            Op::And => self.plus(i.va(), deep - 1) || self.plus(i.vb(), deep - 1),
            Op::URem => self.plus(i.vb(), deep - 1),
            Op::SRem | Op::AShr | Op::SExt => self.plus(i.va(), deep - 1),
            Op::ZExt => true,
            Op::LShr => self.f.as_iconst(i.vb()).is_some_and(|k| k > 0 && k < i.ty.bits() as u64),
            _ => false,
        };
        self.known.insert(v, k);
        k
    }
}

/// Signed remainders and divisions by constants of numbers that loops keep positive. True if there were some.
pub fn positive(f: &mut Func, an: &Analyses) -> bool {
    let mut signed: Vec<Val> = Vec::new();
    for &b in &an.cfg.rpo {
        if an.loops.of[b.ix()] != NO_LOOP {
            signed.extend(f.block_insts(b).filter(|&v| {
                let i = f.inst(v);
                matches!(i.op, Op::SRem | Op::SDiv) && i.ty.is_int() && i.ty.bits() <= 64 && f.as_sconst(i.vb()).is_some_and(|k| k > 0)
            }));
        }
    }
    if signed.is_empty() {
        return false;
    }
    // All the loops at once: a state goes from one to the next. Those that fail do not count for the others.
    let mut stay: Vec<Val> = Vec::new();
    for lp in &an.loops.loops {
        stay.extend(f.block_insts(lp.header).take_while(|&v| f.op(v) == Op::Phi).filter(|&p| f.ty(p).is_int() && f.ty(p).bits() <= 64));
    }
    for turn in 0.. {
        if stay.is_empty() || turn == TURNS {
            return false;
        }
        let mut t = Signs { f, known: stay.iter().map(|&p| (p, true)).collect(), left: 20 * MOST };
        let before = stay.len();
        stay.retain(|&p| {
            let from: Vec<Val> = f.phi_pairs(p).map(|x| x.0).collect();
            from.iter().all(|&o| t.plus(o, DEEP))
        });
        if stay.len() == before {
            break;
        }
    }
    let mut t = Signs { f, known: stay.iter().map(|&p| (p, true)).collect(), left: 20 * MOST };
    signed.retain(|&v| t.plus(f.inst(v).va(), DEEP));
    for &v in &signed {
        let i = f.inst_mut(v);
        i.op = if i.op == Op::SRem { Op::URem } else { Op::UDiv };
    }
    !signed.is_empty()
}
