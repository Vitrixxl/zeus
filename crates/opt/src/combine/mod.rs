//! The combiner: one walk in reverse postorder that does at once what LLVM spreads over InstCombine, GVN, EarlyCSE, SCCP,
//! CorrelatedValuePropagation and the forwarding part of its memory passes.
//!
//! For each instruction: its operands are replaced by what they are known to be here, algebraic rules rewrite it until none
//! applies, then an identical instruction that dominates it takes its place. Facts (known bits, ranges, relations) flow
//! forward from the operands and from the branches that lead to each block.
mod calls;
mod cmp;
mod float;
mod int;
mod load;
mod logic;
mod phi;
mod pre;
mod select;
mod vector;
#[cfg(test)]
mod check;

pub(crate) use pre::goes_on;
pub(crate) use select::implied_by;

use crate::{
    alias::{self, Alias},
    bits::{self, Bits},
    clean, dce, fold,
    fwd::Fwd,
    libc::Libs,
    memory::{Memory, Version, View},
    simplify::{self, Know},
};
use zeus_ir::util::{BitSet, mix};
use zeus_ir::*;

const NONE: u32 = u32::MAX;

/// What an instruction becomes.
#[derive(Copy, Clone, Debug)]
pub(crate) enum To {
    Val(Val),
    Inst(Inst),
}
pub(crate) type R = Option<To>;

/// Something that holds in the blocks `block` dominates.
#[derive(Copy, Clone)]
struct Fact {
    block: Block,
    next: u32,
    what: What,
}
#[derive(Copy, Clone)]
enum What {
    /// Equal to that value, better known.
    Is(Val),
    Bits(Bits),
    /// `value pred other`
    Rel(IPred, Val),
}

/// Which late decisions are allowed.
#[derive(Copy, Clone, Default)]
pub struct Options {
    /// Last run: assumptions are dropped, `is.constant` is answered.
    pub last: bool,
    /// Loads may be added on some paths to remove others.
    pub partial: bool,
}

#[derive(Default)]
pub struct Combine {
    pub cfg: Cfg,
    pub dom: Dom,
    pub alias: Alias,
    pub mem: Memory,
    pub libs: Libs,
    pub uses: Vec<u32>,
    pub(crate) stack: Vec<Val>,
    fwd: Fwd,
    bits: Vec<Bits>,
    /// Visited, or made during this walk.
    done: Vec<bool>,
    live: BitSet,
    /// By block: how many cases of the switches seen so far lead there, and the last one.
    cases: Vec<(u32, u64)>,
    heads: Vec<u32>,
    chain: Vec<u32>,
    /// Part of the hash of each value in the table: tells most different ones apart without looking at them.
    tag: Vec<u32>,
    fact_of: Vec<u32>,
    facts: Vec<Fact>,
    /// Facts computed by the previous walk of the same function can be used for values not visited yet.
    warm: bool,
    /// Loads that stayed, in the order of the walk.
    loads: Vec<Val>,
    pub changes: u32,
    /// Changes and instructions seen by each walk of the current function, for tuning.
    pub log: Vec<(u32, u32)>,
}

const UNSET: Bits = Bits { zero: 0, one: 0, lo: 1, hi: 0, slo: 0, shi: 0 };

pub(crate) struct Cx<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a mut Func,
    pub s: &'a mut Combine,
    pub opt: Options,
    /// The instruction being visited: new ones go right before it.
    pub at: Val,
    pub block: Block,
    pub version: Version,
    depth: u32,
    /// The first operands of the instruction being visited, as they were when the visit began.
    root: [Val; 3],
}

/// Facts from the tables of the combiner.
struct Table<'a> {
    s: &'a Combine,
    block: Block,
}

impl Table<'_> {
    #[inline]
    fn get(&self, ctx: &Ctx, f: &Func, v: Val) -> Bits {
        let i = f.inst(v);
        let Some(w) = bits::width(i.ty) else { return Bits::top(64) };
        if i.op == Op::IConst {
            return Bits::konst(i.imm(), w);
        }
        if i.op.is_const() {
            return bits::of_const(ctx, f, v, w);
        }
        let mut b = match self.s.bits.get(v.ix()) {
            Some(b) if b.lo <= b.hi => *b,
            _ if i.op == Op::Param => bits::transfer(ctx, f, i, |_| Bits::top(64)),
            _ => Bits::top(w),
        };
        let mut n = self.s.fact_of.get(v.ix()).copied().unwrap_or(NONE);
        let mut limit = 24;
        while n != NONE && limit > 0 {
            let x = &self.s.facts[n as usize];
            if let What::Bits(k) = &x.what
                && self.s.dom.dominates(x.block, self.block)
            {
                b = b.meet(*k, w);
            }
            n = x.next;
            limit -= 1;
        }
        b
    }
}
impl Know for Table<'_> {
    #[inline]
    fn bits(&self, ctx: &Ctx, f: &Func, v: Val) -> Bits {
        self.get(ctx, f, v)
    }
}

impl Combine {
    /// One walk over a function without unreachable blocks. Returns true if it changed something.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, opt: Options) -> bool {
        self.libs.update(ctx);
        if self.alias.quiet.len() != ctx.syms.len() {
            self.alias.quiet = (0..ctx.syms.len() as u32).map(|s| self.libs.never_calls_back(Sym(s))).collect();
        }
        dce::dce(ctx, f, &mut self.uses, &mut self.stack);
        self.cfg.compute(f);
        self.dom.compute(&self.cfg);
        self.changes = 0;
        self.fwd.reset();
        self.copies(f);
        self.fwd.apply(f);
        self.alias.compute(ctx, f, &self.cfg);
        self.mem.compute(ctx, f, &self.cfg);
        self.fwd.reset();
        let n = f.insts.len();
        if !self.warm {
            self.bits.clear();
        }
        self.bits.resize(n, UNSET);
        self.done.clear();
        self.done.resize(n, false);
        self.live.reset(f.blocks.len());
        self.cases.clear();
        self.cases.resize(f.blocks.len(), (0, 0));
        self.live.add(f.entry().ix());
        let size = (n / 2).next_power_of_two().max(64);
        self.heads.clear();
        self.heads.resize(size, NONE);
        self.chain.clear();
        self.chain.resize(n, NONE);
        self.tag.resize(n.max(self.tag.len()), 0);
        self.fact_of.clear();
        self.fact_of.resize(n, NONE);
        self.facts.clear();
        self.loads.clear();
        let entry = f.entry();
        let mut cx = Cx { ctx, f, s: self, opt, at: Val::NONE, block: entry, version: Version::ENTRY, depth: 0, root: [Val::NONE; 3] };
        let mut dead = false;
        for k in 0..cx.s.cfg.rpo.len() {
            let b = cx.s.cfg.rpo[k];
            // A cycle can be entered elsewhere, from a block that comes later in this order.
            let later = |s: &Combine| {
                s.cfg.preds(b).iter().any(|&p| s.cfg.order[p.ix()] >= k as u32 && !s.dom.dominates(b, p))
            };
            if !cx.s.live.has(b.ix()) && !later(cx.s) {
                cx.kill_block(b);
                dead = true;
                continue;
            }
            // Those that ask later whether this block can run: kept for a jump still to come, it can.
            cx.s.live.add(b.ix());
            cx.block = b;
            cx.version = cx.s.mem.block_in[b.ix()];
            cx.at = cx.f.first(b);
            cx.enter(b);
            let mut v = cx.f.first(b);
            while v.is_some() {
                let next = cx.f.next(v);
                cx.at = v;
                cx.visit(v);
                // What was visited may have moved: phis turned into plain instructions.
                v = next;
            }
            let (s, f) = (&mut *cx.s, &*cx.f);
            let t = f.term(b);
            f.each_succ(t, |t| _ = s.live.add(t.ix()));
            if f.op(t) == Op::Switch {
                for (k, to) in f.switch_cases(t) {
                    let c = &mut s.cases[to.ix()];
                    *c = (c.0 + 1, k);
                }
            }
        }
        let mut everywhere = false;
        if opt.partial && !dead && !cx.s.loads.is_empty() {
            let before = cx.s.changes;
            cx.partial_loads();
            everywhere = cx.s.changes != before;
        }
        let changes = self.changes;
        if dead {
            let gone = |f: &Func, b: &Block| f.first(*b).is_none();
            let mut layout = std::mem::take(&mut f.layout);
            layout.retain(|b| !gone(f, b));
            f.layout = layout;
            let mut taken = std::mem::take(&mut f.addr_taken);
            taken.retain(|b| !gone(f, b));
            f.addr_taken = taken;
        }
        if everywhere {
            // Values replaced after the walk: any instruction can name them.
            self.fwd.apply(f);
        } else if !self.fwd.is_empty() {
            // Values forwarded after a phi that uses them was visited.
            for &b in &self.cfg.rpo {
                let mut v = f.first(b);
                while v.is_some() && f.op(v) == Op::Phi {
                    let fwd = &mut self.fwd;
                    f.map_operands(v, |o| fwd.get(o));
                    v = f.next(v);
                }
            }
        }
        changes > 0 || dead
    }

    /// Phis that can only hold one value, even when they feed each other around loops.
    fn copies(&mut self, f: &mut Func) {
        let mut phis = std::mem::take(&mut self.stack);
        phis.clear();
        for &b in &self.cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() && f.op(v) == Op::Phi {
                phis.push(v);
                v = f.next(v);
            }
        }
        // `chain` holds the only value seen so far: none, that value, or the phi itself.
        self.chain.clear();
        self.chain.resize(f.insts.len(), NONE);
        let get = |chain: &[u32], f: &Func, v: Val| if f.op(v) == Op::Phi { chain[v.ix()] } else { v.0 };
        // Entries without a value were ignored: what remains may not be computed on every path to a phi, or may be there what it was one turn of a
        // loop before. Such a phi is a value of its own, for those it feeds too.
        let here = |x: Val, p: Val| {
            let (h, b) = (f.block_of(x), f.block_of(p));
            f.op(x).is_global() || h != b && self.dom.dominates(h, b)
        };
        let mut again = !phis.is_empty();
        while again {
            again = false;
            for &p in &phis {
                if self.chain[p.ix()] == p.0 {
                    continue;
                }
                let mut one = NONE;
                for (o, _) in f.phi_pairs(p) {
                    let x = get(&self.chain, f, o);
                    if x == NONE || x == p.0 || x == one || f.op(o) == Op::Poison {
                        continue;
                    }
                    if one != NONE {
                        one = p.0;
                        break;
                    }
                    one = x;
                }
                if one != self.chain[p.ix()] {
                    self.chain[p.ix()] = one;
                    again = true;
                }
            }
            if !again {
                for &p in &phis {
                    let x = self.chain[p.ix()];
                    if x != p.0 && x != NONE && !here(Val(x), p) {
                        self.chain[p.ix()] = p.0;
                        again = true;
                    }
                }
            }
        }
        for &p in &phis {
            let x = self.chain[p.ix()];
            if x != p.0 && x != NONE {
                self.fwd.set(p, Val(x));
                self.uses[x as usize] += self.uses[p.ix()];
                self.uses[p.ix()] = 0;
                f.remove(p);
                self.changes += 1;
            }
        }
        phis.clear();
        self.stack = phis;
    }

    /// Walks until nothing changes much, `most` times at most. Leaves a graph without unreachable blocks.
    pub fn run_many(&mut self, ctx: &Ctx, f: &mut Func, opt: Options, most: u32, clean: &mut clean::Clean) -> bool {
        let mut any = false;
        self.warm = false;
        for _ in 0..most {
            let changed = self.run(ctx, f, opt);
            if cfg!(feature = "log") {
                let n: usize = f.layout.iter().map(|&b| f.block_insts(b).count()).sum();
                self.log.push((self.changes, n as u32));
            }
            any |= changed;
            self.warm = true;
            if !changed {
                break;
            }
            clean.run(f);
            // Worth another walk? One is nearly always enough: operands come before what uses them.
            if self.changes < 8 + f.insts.len() as u32 / 4 {
                break;
            }
        }
        self.warm = false;
        any
    }
}

impl<'a> Cx<'a> {
    // ---- facts ----

    #[inline]
    pub fn bits(&self, v: Val) -> Bits {
        Table { s: self.s, block: self.block }.get(self.ctx, self.f, v)
    }
    /// As seen at the end of another block.
    pub fn bits_in(&self, v: Val, b: Block) -> Bits {
        Table { s: self.s, block: b }.get(self.ctx, self.f, v)
    }
    pub fn view(&mut self) -> (View<'_>, &mut Memory, &Libs) {
        let s = &mut *self.s;
        (View { ctx: self.ctx, f: self.f, cfg: &s.cfg, dom: &s.dom, alias: &s.alias }, &mut s.mem, &s.libs)
    }
    fn width(&self, v: Val) -> Option<u32> {
        bits::width(self.f.ty(v))
    }

    fn add_fact(&mut self, v: Val, block: Block, what: What) {
        if self.f.op(v).is_const() {
            return;
        }
        if self.s.fact_of.len() <= v.ix() {
            self.s.fact_of.resize(self.f.insts.len(), NONE);
        }
        let next = std::mem::replace(&mut self.s.fact_of[v.ix()], self.s.facts.len() as u32);
        self.s.facts.push(Fact { block, next, what });
    }

    /// The facts on `v` that hold in block `b`, latest first.
    fn facts_on(&self, v: Val, b: Block) -> impl Iterator<Item = What> + '_ {
        let mut n = self.s.fact_of.get(v.ix()).copied().unwrap_or(NONE);
        let mut limit = 24;
        std::iter::from_fn(move || {
            while n != NONE && limit > 0 {
                let x = &self.s.facts[n as usize];
                n = x.next;
                limit -= 1;
                if self.s.dom.dominates(x.block, b) {
                    return Some(x.what);
                }
            }
            None
        })
    }

    /// Entering a block: what the branch that leads to it tells.
    fn enter(&mut self, b: Block) {
        let [p] = *self.s.cfg.preds(b) else { return };
        self.learn_edge(p, b, b);
    }

    /// Facts known when going from `p` to `b`, recorded for the blocks `scope` dominates. It must be the only edge between them.
    fn learn_edge(&mut self, p: Block, b: Block, scope: Block) {
        let t = self.f.term(p);
        if t.is_none() {
            return;
        }
        let i = *self.f.inst(t);
        match i.op {
            Op::CondBr if i.b != i.c => self.learn(i.va(), i.b == b.0, scope, 0),
            Op::Switch => {
                let x = i.va();
                // Noted when the switch was visited: reading all its cases again for each of its targets would be quadratic.
                let (n, k) = self.s.cases[b.ix()];
                let only = Some(k);
                let default = self.f.switch_default(t) == b;
                if n == 1 && !default {
                    let ty = self.f.ty(x);
                    let k = self.f.iconst(ty, only.unwrap());
                    self.add_fact(x, scope, What::Is(k));
                    let w = ty.bits();
                    self.learn_range(x, Bits::konst(only.unwrap(), w), scope, 0);
                } else if n == 0 && default && i.b <= 64 {
                    // None of the cases: cut the ends of the range.
                    let w = self.f.ty(x).bits();
                    let mut cases: Vec<u64> = self.f.switch_cases(t).map(|c| c.0).collect();
                    cases.sort_unstable();
                    let r = self.bits_in(x, p);
                    let (mut lo, mut hi) = (r.lo, r.hi);
                    for &c in &cases {
                        if c == lo && lo < hi {
                            lo += 1;
                        }
                    }
                    for &c in cases.iter().rev() {
                        if c == hi && hi > lo {
                            hi -= 1;
                        }
                    }
                    if (lo, hi) != (r.lo, r.hi) {
                        self.learn_range(x, Bits::range(lo, hi, w), scope, 0);
                    }
                }
            }
            _ => {}
        }
    }

    /// `cond` is known to be `truth` in the blocks `scope` dominates.
    pub(crate) fn learn(&mut self, cond: Val, truth: bool, scope: Block, depth: u32) {
        let i = *self.f.inst(cond);
        if i.op.is_const() || i.ty != Ty::I1 {
            return;
        }
        let k = self.f.iconst(Ty::I1, truth as u64);
        self.add_fact(cond, scope, What::Is(k));
        if depth > 6 {
            return;
        }
        if let Some(x) = simplify::as_not(self.f, cond) {
            return self.learn(x, !truth, scope, depth + 1);
        }
        if let Some((and, x, y)) = self.as_logic(cond) {
            if and == truth {
                self.learn(x, truth, scope, depth + 1);
                self.learn(y, truth, scope, depth + 1);
            }
            return;
        }
        match i.op {
            Op::ICmp => {
                let p = if truth { i.ipred() } else { i.ipred().inverse() };
                self.learn_cmp(p, i.va(), i.vb(), scope, depth);
            }
            Op::FCmp => {
                let p = if truth { i.fpred() } else { i.fpred().inverse() };
                // x == c, c not being a zero of either sign.
                if p == FPred::Oeq && fold::as_f64(self.f, i.vb()).is_some_and(|c| c != 0.0) {
                    self.add_fact(i.va(), scope, What::Is(i.vb()));
                }
            }
            Op::Trunc => {
                // The low bit.
                if let Some(w) = self.width(i.va()) {
                    let b = Bits::mask(!truth as u64, truth as u64, w);
                    self.learn_range(i.va(), b, scope, depth + 1);
                }
            }
            _ => {}
        }
    }

    fn learn_cmp(&mut self, p: IPred, a: Val, b: Val, scope: Block, depth: u32) {
        let Some(w) = self.width(a) else { return };
        if let Some(k) = self.f.as_iconst(b) {
            let ty = self.f.ty(a);
            if p == IPred::Eq && (!ty.is_ptr() || k == 0) {
                self.add_fact(a, scope, What::Is(b));
            }
            if p == IPred::Ne {
                self.add_fact(a, scope, What::Rel(p, b));
                let i = *self.f.inst(a);
                // One bit tested.
                if k == 0
                    && i.op == Op::And
                    && let Some(m) = self.f.as_iconst(i.vb())
                    && m.is_power_of_two()
                {
                    self.learn_range(i.va(), Bits::mask(0, m, w), scope, depth + 1);
                }
                // An end of what is known already: not 0, then not 1.
                let (x, t, sk) = (self.bits(a), Bits::top(w), sext(k, w));
                let mut r = t;
                if x.lo == k && x.lo < x.hi {
                    r.lo = k + 1;
                } else if x.hi == k && x.lo < x.hi {
                    r.hi = k - 1;
                }
                if x.slo == sk && x.slo < x.shi {
                    r.slo = sk + 1;
                } else if x.shi == sk && x.slo < x.shi {
                    r.shi = sk - 1;
                }
                if r != t {
                    return self.learn_range(a, r.tidy(w), scope, depth);
                }
            }
            return self.learn_range(a, Bits::from_cmp(p, k, w), scope, depth);
        }
        if self.f.op(b).is_const() || self.f.op(a).is_const() {
            if self.f.op(a).is_const() && !self.f.op(b).is_const() {
                self.add_fact(b, scope, What::Rel(p.swapped(), a));
            } else {
                self.add_fact(a, scope, What::Rel(p, b));
            }
            return;
        }
        if p == IPred::Eq && self.f.ty(a).is_int() {
            // The older one stands for both.
            let (old, new) = if a.0 < b.0 { (a, b) } else { (b, a) };
            if self.s.dom.dominates(self.home(old), self.home(new)) {
                self.add_fact(new, scope, What::Is(old));
            }
        }
        self.add_fact(a, scope, What::Rel(p, b));
        self.add_fact(b, scope, What::Rel(p.swapped(), a));
        // Each bounds the other.
        let (x, y) = (self.bits(a), self.bits(b));
        for (v, p, x, o) in [(a, p, x, y), (b, p.swapped(), y, x)] {
            let t = Bits::top(w);
            let r = match p {
                IPred::Eq => o,
                IPred::Ult if o.hi > 0 => Bits { hi: o.hi - 1, ..t },
                IPred::Ule => Bits { hi: o.hi, ..t },
                IPred::Ugt if o.lo < t.hi => Bits { lo: o.lo + 1, ..t },
                IPred::Uge => Bits { lo: o.lo, ..t },
                IPred::Slt if o.shi > t.slo => Bits { shi: o.shi - 1, ..t },
                IPred::Sle => Bits { shi: o.shi, ..t },
                IPred::Sgt if o.slo < t.shi => Bits { slo: o.slo + 1, ..t },
                IPred::Sge => Bits { slo: o.slo, ..t },
                _ => continue,
            };
            let r = r.tidy(w);
            if x.meet(r, w) != x {
                self.learn_range(v, r, scope, depth + 1);
            }
        }
    }

    /// Is `v`, computed before `b`, there on every way to it? A cycle nobody enters any more, with two heads, is still visited: it can name
    /// values of blocks already removed.
    fn reaches(&self, v: Val, b: Block) -> bool {
        self.f.op(v).is_global() || {
            let h = self.f.block_of(v);
            !h.is_none() && h != b && self.s.dom.dominates(h, b)
        }
    }

    /// The block where a value is available from.
    fn home(&self, v: Val) -> Block {
        if self.f.op(v).is_global() { self.f.entry() } else { self.f.block_of(v) }
    }

    /// A range on `v`, and what it tells on the values it is computed from.
    fn learn_range(&mut self, v: Val, r: Bits, scope: Block, depth: u32) {
        let i = *self.f.inst(v);
        let Some(w) = bits::width(i.ty) else { return };
        if i.op.is_const() || i.ty.is_vec() {
            return;
        }
        if r != Bits::top(w) {
            self.add_fact(v, scope, What::Bits(r));
        }
        if depth > 6 {
            return;
        }
        let kb = |cx: &Cx| cx.f.as_iconst(i.vb());
        match i.op {
            Op::Add => {
                let Some(k) = kb(self) else { return };
                // The range moved back, when it does not wrap.
                let (lo, hi) = (r.lo.wrapping_sub(k), r.hi.wrapping_sub(k));
                let m = u64::MAX >> (64 - w);
                let (lo, hi) = (lo & m, hi & m);
                let mut b = if lo <= hi { Bits::range(lo, hi, w) } else { Bits::top(w) };
                // Or around zero.
                if lo > hi {
                    let (slo, shi) = (sext(lo, w), sext(hi, w));
                    if slo <= shi {
                        b = Bits::srange(slo, shi, w);
                    }
                }
                if i.flags.has(Fl::NSW) {
                    let k = sext(k, w);
                    let t = Bits::top(w);
                    let (slo, shi) = (r.slo as i128 - k as i128, r.shi as i128 - k as i128);
                    let s = Bits::srange(slo.max(t.slo as i128) as i64, shi.min(t.shi as i128) as i64, w);
                    b = b.meet(s, w);
                }
                self.learn_range(i.va(), b, scope, depth + 1);
            }
            Op::And => {
                let Some(m) = kb(self) else {
                    // All the ones of the result are in both.
                    if r.one != 0 {
                        let b = Bits::mask(0, r.one, w);
                        self.learn_range(i.va(), b, scope, depth + 1);
                        self.learn_range(i.vb(), b, scope, depth + 1);
                    }
                    return;
                };
                let b = Bits { lo: r.lo, ..Bits::mask(r.zero & m, r.one, w) }.tidy(w);
                self.learn_range(i.va(), b, scope, depth + 1);
            }
            Op::Or => {
                let b = Bits { hi: r.hi, ..Bits::mask(r.zero, 0, w) }.tidy(w);
                for x in [i.va(), i.vb()] {
                    if r.is_const() == Some(0) && !self.f.op(x).is_const() {
                        let z = self.f.zero(i.ty);
                        self.add_fact(x, scope, What::Is(z));
                    }
                    self.learn_range(x, b, scope, depth + 1);
                }
            }
            Op::Xor => {
                let Some(m) = kb(self) else { return };
                let b = Bits::mask(r.zero & !m | r.one & m, r.one & !m | r.zero & m, w);
                self.learn_range(i.va(), b, scope, depth + 1);
            }
            Op::LShr => {
                let Some(k) = kb(self) else { return };
                if k < w as u64 {
                    let m = u64::MAX >> (64 - w);
                    let b = Bits::range(r.lo << k & m, (r.hi << k | ((1 << k) - 1)) & m, w);
                    self.learn_range(i.va(), b, scope, depth + 1);
                }
            }
            Op::ZExt | Op::SExt => {
                let Some(fw) = self.width(i.va()) else { return };
                let t = Bits::top(fw);
                let b = if i.op == Op::ZExt {
                    if r.lo > t.hi {
                        return;
                    }
                    Bits { lo: r.lo, hi: r.hi.min(t.hi), ..Bits::mask(r.zero & t.hi, r.one & t.hi, fw) }
                } else {
                    if r.slo > t.shi || r.shi < t.slo {
                        return;
                    }
                    Bits { slo: r.slo.max(t.slo), shi: r.shi.min(t.shi), ..t }
                };
                self.learn_range(i.va(), b.tidy(fw), scope, depth + 1);
            }
            Op::Trunc => {
                let Some(fw) = self.width(i.va()) else { return };
                let known = self.bits(i.va());
                let mut b = Bits::mask(r.zero, r.one, fw);
                if known.hi <= u64::MAX >> (64 - w) {
                    // Nothing was cut.
                    b = b.meet(Bits::range(r.lo, r.hi, fw), fw);
                }
                self.learn_range(i.va(), b, scope, depth + 1);
            }
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::UMin if r.lo > 0 => {
                    let b = Bits::range(r.lo, Bits::top(w).hi, w);
                    let a: [Val; 2] = self.f.args(v).try_into().unwrap();
                    for x in a {
                        self.learn_range(x, b, scope, depth + 1);
                    }
                }
                Intrinsic::UMax if r.hi < Bits::top(w).hi => {
                    let b = Bits::range(0, r.hi, w);
                    let a: [Val; 2] = self.f.args(v).try_into().unwrap();
                    for x in a {
                        self.learn_range(x, b, scope, depth + 1);
                    }
                }
                _ => {}
            },
            _ => {}
        }
    }

    /// `x && y` (true, x, y) or `x || y` (false, x, y), written with And/Or or with a select.
    pub fn as_logic(&self, v: Val) -> Option<(bool, Val, Val)> {
        let i = self.f.inst(v);
        if i.ty != Ty::I1 {
            return None;
        }
        match i.op {
            Op::And => Some((true, i.va(), i.vb())),
            Op::Or => Some((false, i.va(), i.vb())),
            Op::Select if self.f.as_iconst(i.vc()) == Some(0) => Some((true, i.va(), i.vb())),
            Op::Select if self.f.as_iconst(i.vb()) == Some(1) => Some((false, i.va(), i.vc())),
            _ => None,
        }
    }

    /// Answers a comparison from the relations the dominating branches established.
    pub fn implied(&self, p: IPred, a: Val, b: Val) -> Option<bool> {
        // Possible orders: equal, then (unsigned, signed) less or greater.
        const fn set(p: IPred) -> u8 {
            use IPred::*;
            match p {
                Eq => 0b00001,
                Ne => 0b11110,
                Ult => 0b00110,
                Ugt => 0b11000,
                Ule => 0b00111,
                Uge => 0b11001,
                Slt => 0b01010,
                Sgt => 0b10100,
                Sle => 0b01011,
                Sge => 0b10101,
            }
        }
        let mut can = 0b11111;
        let (v, o, p) = if self.f.op(a).is_const() { (b, a, p.swapped()) } else { (a, b, p) };
        for w in self.facts_on(v, self.block) {
            if let What::Rel(q, x) = w
                && x == o
            {
                can &= set(q);
            }
        }
        if can & !set(p) == 0 {
            Some(true)
        } else if can & set(p) == 0 {
            Some(false)
        } else {
            None
        }
    }

    // ---- values ----

    #[inline]
    pub fn uses(&self, v: Val) -> u32 {
        self.s.uses.get(v.ix()).copied().unwrap_or(0)
    }
    /// Would `v` go away if the instruction being rewritten did not use it?
    #[inline]
    pub fn once(&self, v: Val) -> bool {
        self.uses(v) <= 1 && (self.root.contains(&v) || !self.kept_by_root(v))
    }
    /// A rule went through an operand, `zext v` or `v + 1`, and reads `v` now: its only use counted so far may be that operand, which stays if
    /// something else uses it.
    fn kept_by_root(&self, v: Val) -> bool {
        self.root.iter().any(|&o| {
            if o.is_none() || self.f.op(o).is_const() {
                return false;
            }
            let i = self.f.inst(o);
            if !i.op.is_pure() || i.op == Op::Phi {
                return false;
            }
            let more = self.uses(o) > 1;
            let mut found = false;
            self.f.each_operand(o, |x| {
                found |= more && x == v;
                if !found && x != v && !self.f.op(x).is_const() && (more || self.uses(x) > 1) && self.f.inst(x).op.is_pure() && self.f.op(x) != Op::Phi {
                    self.f.each_operand(x, |y| found |= y == v);
                }
            });
            found
        })
    }
    fn use_more(&mut self, v: Val, n: u32) {
        if self.s.uses.len() <= v.ix() {
            self.s.uses.resize(self.f.insts.len(), 0);
        }
        self.s.uses[v.ix()] += n;
    }
    /// One use less; removes what nothing uses any more.
    fn release(&mut self, v: Val) {
        let u = &mut self.s.uses[v.ix()];
        *u = u.saturating_sub(1);
        if *u == 0 && self.s.done.get(v.ix()).copied().unwrap_or(false) && v != self.at && self.f.block_of(v) != Block::NONE {
            self.drop(v);
        }
    }
    /// Removes an instruction without uses, if it has no effect, then its operands likewise.
    fn drop(&mut self, v: Val) {
        if self.f.block_of(v).is_none() || !dce::removable_call(self.ctx, self.f, v) {
            return;
        }
        let mut stack = std::mem::take(&mut self.s.stack);
        let base = stack.len();
        stack.push(v);
        while stack.len() > base {
            let v = stack.pop().unwrap();
            if self.f.block_of(v).is_none() || v == self.at {
                continue;
            }
            let (f, s) = (&*self.f, &mut *self.s);
            f.each_operand(v, |o| {
                let u = &mut s.uses[o.ix()];
                *u = u.saturating_sub(1);
                if *u == 0
                    && s.done.get(o.ix()).copied().unwrap_or(false)
                    && !f.block_of(o).is_none()
                    && dce::removable_call(self.ctx, f, o)
                {
                    stack.push(o);
                }
            });
            self.f.remove(v);
        }
        self.s.stack = stack;
    }

    /// From now on `v` is `new`, and `v` goes away.
    pub(crate) fn replace(&mut self, v: Val, new: Val) {
        debug_assert_ne!(v, new);
        self.s.changes += 1;
        let n = self.uses(v);
        self.use_more(new, n);
        self.s.uses[v.ix()] = 0;
        self.s.fwd.set(v, new);
        let ty = self.f.ty(v);
        if ty.is_ptr() {
            self.s.alias.renamed(self.f, v, new);
        }
        self.erase(v);
        // Instructions not visited yet still name it, and walks through loops look at them.
        self.f.inst_mut(v).ty = ty;
    }
    /// Removes `v`, which nothing uses, whatever it does.
    pub(crate) fn erase(&mut self, v: Val) {
        let mut ops = std::mem::take(&mut self.s.stack);
        let base = ops.len();
        self.f.each_operand(v, |o| ops.push(o));
        self.f.remove(v);
        while ops.len() > base {
            let o = ops.pop().unwrap();
            self.s.stack = ops;
            self.release(o);
            ops = std::mem::take(&mut self.s.stack);
        }
        self.s.stack = ops;
    }

    /// Writes `new` in place of the instruction `v`.
    fn install(&mut self, v: Val, new: Inst) {
        self.s.changes += 1;
        let mut ops = std::mem::take(&mut self.s.stack);
        let base = ops.len();
        self.f.each_operand(v, |o| ops.push(o));
        *self.f.inst_mut(v) = new;
        self.count_operands(v);
        while ops.len() > base {
            let o = ops.pop().unwrap();
            self.s.stack = ops;
            self.release(o);
            ops = std::mem::take(&mut self.s.stack);
        }
        self.s.stack = ops;
    }

    pub(super) fn count_operands(&mut self, v: Val) {
        if self.s.uses.len() < self.f.insts.len() {
            self.s.uses.resize(self.f.insts.len(), 0);
        }
        let s = &mut *self.s;
        self.f.each_operand(v, |o| s.uses[o.ix()] += 1);
    }

    /// What an operand is known to be here.
    fn resolve(&mut self, o: Val, b: Block) -> Val {
        let mut o = self.s.fwd.get(o);
        for _ in 0..4 {
            if self.s.fact_of.get(o.ix()).is_none_or(|&n| n == NONE) {
                break;
            }
            let Some(What::Is(k)) = self.facts_on(o, b).find(|w| matches!(w, What::Is(_))) else { break };
            o = self.s.fwd.get(k);
        }
        o
    }

    // ---- the walk ----

    fn kill_block(&mut self, b: Block) {
        let mut v = self.f.first(b);
        while v.is_some() {
            let s = &mut *self.s;
            self.f.each_operand(v, |o| {
                if let Some(u) = s.uses.get_mut(o.ix()) {
                    *u = u.saturating_sub(1);
                }
            });
            v = self.f.next(v);
        }
        clean::clear_block(self.f, b);
    }

    fn visit(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if self.uses(v) == 0 && dce::removable_call(self.ctx, self.f, v) {
            self.erase(v);
            return;
        }
        self.s.done[v.ix()] = true;
        if i.op == Op::Phi {
            return self.visit_phi(v);
        }
        // Operands first.
        let b = self.block;
        let mut changed = false;
        let mut stack = std::mem::take(&mut self.s.stack);
        let base = stack.len();
        self.f.each_operand(v, |o| stack.push(o));
        for k in base..stack.len() {
            let o = stack[k];
            let n = self.resolve(o, b);
            if n != o {
                stack[k] = n;
                changed = true;
                self.use_more(n, 1);
                let u = &mut self.s.uses[o.ix()];
                *u = u.saturating_sub(1);
            }
        }
        if changed {
            let mut k = base;
            self.f.map_operands(v, |_| {
                k += 1;
                stack[k - 1]
            });
        }
        for k in 0..3 {
            self.root[k] = stack.get(base + k).copied().unwrap_or(Val::NONE);
        }
        stack.truncate(base);
        self.s.stack = stack;
        match i.op {
            op if op.is_pure() => self.visit_pure(v, changed),
            Op::Intrin if Intrinsic::from(i.sub).is_pure() => self.visit_pure(v, changed),
            Op::Load => self.visit_load(v),
            Op::Store => self.visit_store(v),
            Op::MemCpy | Op::MemMove | Op::MemSet => self.visit_bulk(v),
            Op::Call | Op::Invoke => self.visit_call(v),
            Op::Intrin => self.visit_effect(v),
            Op::CondBr | Op::Switch => self.visit_branch(v),
            Op::Alloca => self.set_bits(v),
            _ => {}
        }
        // Instructions that write: the chain was made from the original code.
        if self.f.op(v) != Op::Nop && self.is_def(v) {
            self.version = Version(v.0);
        }
    }

    /// Does `v` have its own memory version?
    fn is_def(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        self.s.mem.before[v.ix()] != Version::UNSET
            && !(i.op == Op::Load && i.mem().order <= Order::Monotonic)
            && !(i.op == Op::Call && alias::call_attrs(self.ctx, self.f, v).any(FnAttr::READNONE | FnAttr::READONLY))
    }

    fn set_bits(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if bits::width(i.ty).is_some() {
            let t = Table { s: self.s, block: self.block };
            let b = bits::transfer(self.ctx, self.f, &i, |o| t.get(self.ctx, self.f, o));
            self.s.bits[v.ix()] = b;
        }
    }

    fn visit_pure(&mut self, v: Val, changed: bool) {
        let old = *self.f.inst(v);
        match self.reduce(old) {
            To::Val(w) => {
                self.replace(v, w);
                return;
            }
            To::Inst(new) => {
                if new != old {
                    self.install(v, new);
                }
                if new.ty.is_ptr() {
                    if changed || new != old {
                        self.s.alias.add(self.ctx, self.f, v, v);
                    } else {
                        // What its operands are made of may have changed.
                        self.s.alias.refresh(self.ctx, self.f, v);
                    }
                }
            }
        }
        if let Some(w) = self.find(v) {
            self.merge(w, v);
            return;
        }
        self.set_bits(v);
        self.remember(v);
    }

    /// `v` computes the same as `w`, which dominates it.
    fn merge(&mut self, w: Val, v: Val) {
        let (a, b) = (*self.f.inst(w), *self.f.inst(v));
        if a.flags != b.flags && a.op != Op::Load {
            self.f.inst_mut(w).flags = Fl(a.flags.0 & b.flags.0);
        }
        // The uses of `v` were promised no more than what `v` guaranteed.
        if bits::width(b.ty).is_some() && a.op != Op::Load {
            self.set_bits(v);
            let (x, y) = (self.s.bits[w.ix()], self.s.bits[v.ix()]);
            if x != y && x.lo <= x.hi {
                self.s.bits[w.ix()] = x.join(y);
            }
        }
        self.replace(v, w);
    }

    /// Applies rules until none changes the instruction.
    pub(crate) fn reduce(&mut self, mut i: Inst) -> To {
        if fold::too_wide(self.f, &i) {
            return To::Inst(i);
        }
        for _ in 0..24 {
            canonical(self.f, &mut i);
            // Constants are on the right: both are, or the left one is not.
            let plain = i.op.is_int_bin() || i.op.is_float_bin() || i.op.is_cast() || matches!(i.op, Op::ICmp | Op::FCmp);
            if !(plain && !self.f.op(i.va()).is_const())
                && let Some(v) = fold::inst(self.ctx, self.f, &i)
            {
                return To::Val(v);
            }
            let t = Table { s: self.s, block: self.block };
            if let Some(v) = simplify::simplify_with(self.ctx, self.f, &t, &i) {
                return To::Val(self.s.fwd.get(v));
            }
            if self.depth > 6 {
                break;
            }
            match self.rules(&i) {
                Some(To::Inst(n)) => {
                    if n == i {
                        break;
                    }
                    i = n;
                }
                Some(To::Val(v)) => return To::Val(v),
                None => break,
            }
        }
        To::Inst(i)
    }

    fn rules(&mut self, i: &Inst) -> R {
        self.rules_of(i).or_else(|| if i.op.is_int_bin() { self.into_select(i) } else { None })
    }
    /// `(c ? 1 : x) >> 31` is `c ? 0 : x >> 31`: with a number on one side, the operation is done there now. What compares two keys gives -1, 0 or 1,
    /// and only its sign is read.
    fn into_select(&mut self, i: &Inst) -> R {
        let (a, b) = (i.va(), i.vb());
        if !i.ty.is_int() || i.ty == Ty::I1 || i.op.is_div() {
            return None;
        }
        let (s, left) = if self.f.as_iconst(b).is_some() {
            (a, true)
        } else if self.f.as_iconst(a).is_some() {
            (b, false)
        } else {
            return None;
        };
        let d = *self.f.inst(s);
        if d.op != Op::Select || self.f.as_iconst(d.vb()).is_none() && self.f.as_iconst(d.vc()).is_none() || !self.once(s) {
            return None;
        }
        let mut arm = |x: Val| self.emit(if left { Inst { a: x.0, ..*i } } else { Inst { b: x.0, ..*i } });
        let (x, y) = (arm(d.vb()), arm(d.vc()));
        Some(To::Inst(Inst::select(i.ty, d.va(), x, y)))
    }
    fn rules_of(&mut self, i: &Inst) -> R {
        use Op::*;
        match i.op {
            Add => self.add(i),
            Sub => self.sub(i),
            Mul => self.mul(i),
            UDiv | SDiv | URem | SRem => self.div(i),
            Shl | LShr | AShr => self.shift(i),
            And => self.and(i),
            Or => self.or(i),
            Xor => self.xor(i),
            ICmp => self.icmp(i),
            Select => self.select(i),
            FAdd | FSub | FMul | FDiv | FRem | FNeg => self.float(i),
            FCmp => self.fcmp(i),
            Gep => self.gep(i),
            Freeze => self.freeze(i),
            ExtractValue | InsertValue | ExtractElt | InsertElt | Shuffle => self.vector(i),
            op if op.is_cast() => self.cast(i),
            Intrin => self.intrinsic(i),
            _ => None,
        }
    }

    /// The value of an instruction, simplified, found or put before the one being visited.
    pub(crate) fn emit(&mut self, i: Inst) -> Val {
        self.depth += 1;
        let r = self.reduce(i);
        self.depth -= 1;
        match r {
            To::Val(v) => v,
            To::Inst(i) => {
                let v = self.f.detached(i);
                self.grow();
                if let Some(w) = self.find(v) {
                    let a = self.f.inst(w).flags.0;
                    if a & !i.flags.0 != 0 {
                        self.f.inst_mut(w).flags = Fl(a & i.flags.0);
                    }
                    if bits::width(i.ty).is_some() {
                        self.set_bits(v);
                        let (x, y) = (self.s.bits[w.ix()], self.s.bits[v.ix()]);
                        if x != y && x.lo <= x.hi {
                            self.s.bits[w.ix()] = x.join(y);
                        }
                    }
                    *self.f.inst_mut(v) = Inst::NOP;
                    return w;
                }
                let at = self.place();
                self.f.place_before(at, v);
                self.count_operands(v);
                self.s.done[v.ix()] = true;
                if i.ty.is_ptr() || matches!(i.op, Select) && i.ty.is_ptr() {
                    self.s.alias.add(self.ctx, self.f, v, at);
                }
                self.set_bits(v);
                self.remember(v);
                v
            }
        }
    }

    /// Where new instructions go: phis stay first in their block.
    fn place(&self) -> Val {
        if self.f.op(self.at) == Op::Phi { self.f.first_non_phi(self.f.block_of(self.at)) } else { self.at }
    }

    /// Makes the tables as long as `insts`.
    pub(crate) fn grow(&mut self) {
        let n = self.f.insts.len();
        if self.s.bits.len() < n {
            // By steps, constants being added one at a time.
            let m = n + 64;
            self.s.bits.resize(m, UNSET);
            self.s.done.resize(m, false);
            self.s.chain.resize(m, NONE);
            self.s.tag.resize(m.max(self.s.tag.len()), 0);
            self.s.fact_of.resize(m, NONE);
            self.s.uses.resize(m, 0);
            self.s.mem.before.resize(m, Version::UNSET);
        }
    }

    // ---- identical instructions ----

    fn hash(&self, v: Val) -> u64 {
        let i = self.f.inst(v);
        let mut h = mix(i.op as u64 | (i.sub as u64) << 8, i.ty.0 as u64);
        match i.op {
            Op::Intrin => {
                for a in self.f.extra_vals(i.a, i.b) {
                    h = mix(h, a.0 as u64);
                }
            }
            Op::Call => {
                for a in self.f.extra_vals(i.a, i.b + 1) {
                    h = mix(h, a.0 as u64);
                }
            }
            Op::Shuffle => {
                h = mix(h, i.a as u64 | (i.b as u64) << 32);
                for &l in &self.f.extra[i.c as usize..][..i.ty.lanes() as usize] {
                    h = mix(h, l as u64);
                }
            }
            _ => h = mix(mix(h, i.a as u64 | (i.b as u64) << 32), i.c as u64),
        }
        h
    }

    fn same(&self, v: Val, w: Val) -> bool {
        let (i, j) = (self.f.inst(v), self.f.inst(w));
        if i.op != j.op || i.sub != j.sub || i.ty != j.ty {
            return false;
        }
        match i.op {
            Op::Intrin => i.b == j.b && self.f.extra_vals(i.a, i.b) == self.f.extra_vals(j.a, j.b),
            Op::Call => i.b == j.b && i.c == j.c && self.f.extra_vals(i.a, i.b + 1) == self.f.extra_vals(j.a, j.b + 1),
            Op::Shuffle => {
                let n = i.ty.lanes() as usize;
                i.a == j.a && i.b == j.b && self.f.extra[i.c as usize..][..n] == self.f.extra[j.c as usize..][..n]
            }
            _ => i.a == j.a && i.b == j.b && i.c == j.c,
        }
    }

    /// An instruction equal to `v` in a block that dominates this one.
    fn find(&self, v: Val) -> Option<Val> {
        let h = self.hash(v);
        let slot = h >> (64 - self.s.heads.len().trailing_zeros());
        let mut n = self.s.heads[slot as usize];
        let mut limit = 32;
        while n != NONE && limit > 0 {
            let w = Val(n);
            if self.s.tag[w.ix()] == h as u32
                && w != v
                && self.f.op(w) != Op::Nop
                && self.s.dom.dominates(self.f.block_of(w), self.block)
                && self.same(v, w)
            {
                return Some(w);
            }
            n = self.s.chain[w.ix()];
            limit -= 1;
        }
        None
    }

    fn remember(&mut self, v: Val) {
        let h = self.hash(v);
        self.remember_as(v, h);
    }
    fn remember_as(&mut self, v: Val, h: u64) {
        let slot = (h >> (64 - self.s.heads.len().trailing_zeros())) as usize;
        self.s.tag[v.ix()] = h as u32;
        self.s.chain[v.ix()] = std::mem::replace(&mut self.s.heads[slot], v.0);
    }

    // ---- branches ----

    fn visit_branch(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let b = self.block;
        if clean::fold_term(self.f, b) {
            let c = i.va();
            self.s.changes += 1;
            self.release(c);
            return;
        }
        if i.op == Op::CondBr {
            if let Some(x) = simplify::as_not(self.f, i.va()) {
                let j = Inst { a: x.0, b: i.c, c: i.b, sub: if i.sub == 0 { 0 } else { i.sub.wrapping_neg().max(1) }, ..i };
                self.install(v, j);
                return self.visit_branch(v);
            }
            return;
        }
        self.visit_switch(v);
    }

    fn visit_switch(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let x = i.va();
        let b = self.block;
        let r = self.bits(x);
        // Cases that cannot happen.
        let w = self.f.ty(x).bits();
        let can = |k: u64| k >= r.lo && k <= r.hi && k & r.zero == 0 && !k & r.one == 0 && sext(k, w) >= r.slo && sext(k, w) <= r.shi;
        if self.f.switch_cases(v).any(|c| !can(c.0)) {
            let d = self.f.switch_default(v);
            let (keep, out): (Vec<_>, Vec<_>) = self.f.switch_cases(v).partition(|c| can(c.0));
            for (_, to) in out {
                self.f.remove_phi_pred(to, b, false);
            }
            let j = self.f.switch(x, d, &keep);
            *self.f.inst_mut(v) = j;
            self.s.changes += 1;
            return self.visit_branch(v);
        }
        // A switch on x + k, x ^ k or an extension is one on x.
        let d = *self.f.inst(x);
        let map: Option<Box<dyn Fn(u64) -> u64>> = match d.op {
            Op::Add | Op::Xor => match (d.op, self.f.as_iconst(d.vb())) {
                (Op::Add, Some(k)) => Some(Box::new(move |c| trunc(c.wrapping_sub(k), w))),
                (Op::Xor, Some(k)) => Some(Box::new(move |c| c ^ k)),
                _ => None,
            },
            Op::ZExt | Op::SExt => {
                let from = self.f.ty(d.va()).bits();
                if from >= 8 { Some(Box::new(move |c| trunc(c, from))) } else { None }
            }
            Op::Trunc if self.width(d.va()).is_some() && self.bits(d.va()).hi <= u64::MAX >> (64 - w) => Some(Box::new(|c| c)),
            _ => None,
        };
        if let Some(map) = map {
            let cases: Vec<(u64, Block)> = self.f.switch_cases(v).map(|c| (map(c.0), c.1)).collect();
            let j = self.f.switch(d.va(), self.f.switch_default(v), &cases);
            self.install(v, j);
            self.visit_branch(v);
        }
    }

    fn visit_effect(&mut self, v: Val) {
        let n = Intrinsic::from(self.f.inst(v).sub);
        if n == Intrinsic::Assume {
            let c = self.f.args(v)[0];
            let known = self.f.as_iconst(c);
            if known == Some(1) || self.opt.last {
                self.s.changes += 1;
                self.erase(v);
                return;
            }
            self.learn(c, true, self.block, 0);
        } else if matches!(n, Intrinsic::MaskedStore | Intrinsic::MaskedLoad) {
            self.visit_masked(v);
        }
    }
}

/// One way to write each instruction: constants on the right, the older operand first otherwise.
fn canonical(f: &Func, i: &mut Inst) {
    let rank = |v: Val| if f.op(v).is_const() { u32::MAX } else { v.0 };
    if i.op.is_commutative() {
        if rank(i.va()) > rank(i.vb()) {
            std::mem::swap(&mut i.a, &mut i.b);
        }
    } else if i.op == Op::ICmp {
        if rank(i.va()) > rank(i.vb()) {
            std::mem::swap(&mut i.a, &mut i.b);
            i.sub = i.ipred().swapped() as u16;
        }
    } else if i.op == Op::FCmp && rank(i.va()) > rank(i.vb()) {
        std::mem::swap(&mut i.a, &mut i.b);
        i.sub = i.fpred().swapped() as u16;
    }
}

use Op::Select;
