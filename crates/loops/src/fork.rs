//! Runs most of a loop in a copy without the tests whose outcome is known in advance, unrolled if asked. The original loop then
//! does what is left: one iteration or more, with all its tests, so that every way out keeps its exact behaviour. This removes range
//! checks and shares the cost of the counter among several iterations.
use crate::an::{Analyses, Cx};
use crate::copy::{Copier, scopes_declared};
use crate::expr::{Ek, Ex, Scev};
use crate::form::place;
use crate::ssa::Repair;
use crate::unswitch::{copy_size, escaping, escaping_too, fold_branches, join_exits};
use zeus_ir::{Block, Ctx, Freq, Func, IPred, Inst, Op, Ty, Val, util::BitSet};
use zeus_opt::fwd::Fwd;
use zeus_opt::simplify::{emit, simplify};

/// One loop to fork.
pub(crate) struct Plan {
    pub l: u32,
    /// Iterations per turn of the copy.
    pub by: u32,
    /// Exits whose count is known: these are tested only by the original loop.
    pub counted: Vec<(Block, Block, Ex)>,
}

#[derive(Default)]
pub(crate) struct Fork {
    placed: Vec<(Block, Block, bool)>,
    repair: Repair,
    out: Option<BitSet>,
}

/// The exits of `l` that can go in a [`Plan`]: computable before the loop, for a reasonable price.
pub(crate) fn counted_exits(cx: Cx, se: &mut Scev, l: u32) -> Vec<(Block, Block, Ex)> {
    let Some(pre) = cx.an.preheader(l) else { return Vec::new() };
    let at = cx.f.term(pre);
    let exits = se.trip(cx, l).exits.clone();
    let mut out = Vec::new();
    let mut cost = 0;
    for e in exits {
        if let Some(c) = e.count
            && e.always
            && cx.an.loops.of[e.from.ix()] == l
            && cx.f.op(cx.f.term(e.from)) == Op::CondBr
            && se.can_expand(cx, c, at)
        {
            cost += se.cost(c);
            if cost > 24 {
                break;
            }
            out.push((e.from, e.to, c));
        }
    }
    out
}

/// How many times the body of the loop is expected to run each time it is entered, when something tells: counts of a profile, or
/// the branch weight of its latch, which whoever leaves a few iterations to a loop sets as well.
pub(crate) fn expected_turns(f: &Func, an: &Analyses, l: u32) -> Option<f32> {
    let h = an.header(l);
    if let (Some(p), Some(&n)) = (an.preheader(l).and_then(|p| f.counts.get(p.ix())), f.counts.get(h.ix()))
        && *p > 0
    {
        return Some(n as f32 / *p as f32);
    }
    let t = f.inst(f.term(an.latch(l)?));
    if t.op != Op::CondBr || t.sub == 0 || t.b == t.c {
        return None;
    }
    let again = if t.b == h.0 { t.sub as f32 } else if t.c == h.0 { 65536.0 - t.sub as f32 } else { return None };
    Some(65536.0 / (65536.0 - again).max(1.0))
}

/// Is it supposed to end almost at once?
pub(crate) fn rarely_loops(f: &Func, an: &Analyses, l: u32) -> bool {
    expected_turns(f, an, l).is_some_and(|n| n < 1.34)
}

/// Does this loop run much less often than the function it is in? `freq` is made on the first call.
pub(crate) fn is_cold(ctx: &Ctx, f: &Func, an: &Analyses, l: u32, freq: &mut Option<Freq>) -> bool {
    let q = freq.get_or_insert_with(|| Freq::new(ctx, f, &an.cfg, &an.loops));
    an.preheader(l).is_none_or(|p| q.of(p) < 1.0 / 32.0)
}

impl Fork {
    /// Makes the copy. `se` must know the function as it is; after all forks, the last loop first, call [`Fork::finish`].
    pub fn fork(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, copier: &mut Copier, plan: &Plan) {
        let l = plan.l;
        let (h, pre, latch) = (an.header(l), an.preheader(l).unwrap(), an.latch(l).unwrap());
        let out = self.out.get_or_insert_with(|| escaping(f, an));
        let from = f.insts.len();
        let mut blocks = an.loops.loops[l as usize].blocks.clone();
        blocks.sort_unstable_by_key(|b| an.cfg.order[b.ix()]);
        // How many turns the copy does: iterations known to go on until their end.
        let end = f.term(pre);
        let mut n = Val::NONE;
        for &(_, _, c) in &plan.counted {
            let c = {
                let cx = Cx { ctx, f, an };
                se.zext(cx, c, 64)
            };
            let known = se.kind(c) == Ek::Const;
            let mut v = se.expand(ctx, f, an, c, Ty::I64, end);
            // A test that an earlier exit skips may read anything.
            if !known && plan.counted.len() > 1 {
                v = f.insert_before(end, Inst::un(Op::Freeze, Ty::I64, v));
            }
            n = if n.is_none() {
                v
            } else {
                let args = f.add_extra_vals(&[n, v]);
                let i = Inst { sub: zeus_ir::Intrinsic::UMin as u16, ..Inst::new(Op::Intrin, Ty::I64, args, 2, 0) };
                emit(ctx, f, end, i)
            };
        }
        if plan.by > 1 {
            let d = f.iconst(Ty::I64, plan.by as u64);
            n = emit(ctx, f, end, Inst::bin(Op::UDiv, Ty::I64, n, d));
        }
        let zero = f.iconst(Ty::I64, 0);
        let one = f.iconst(Ty::I64, 1);
        // pre → main (its preheader) → copies → rest (preheader of the original loop)
        let (main, rest) = (f.new_block(), f.new_block());
        let some = emit(ctx, f, end, Inst::icmp(IPred::Ne, n, zero));
        f.remove(end);
        f.push(pre, Inst::cond_br(some, main, rest));
        let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
        let starts: Vec<Val> = phis.iter().map(|&p| f.phi_from(p, pre).unwrap()).collect();
        let nexts: Vec<Val> = phis.iter().map(|&p| f.phi_from(p, latch).unwrap()).collect();
        let dropped = scopes_declared(f, &blocks);
        let mut order = Vec::new();
        let mut first_header = Block::NONE;
        let mut heads: Vec<Val> = Vec::new();
        let mut last_latch = Block::NONE;
        let mut vals = Vec::new();
        for k in 0..plan.by {
            copier.start(f, dropped);
            if k > 0 {
                // The phis of the header are what the previous copy ends with.
                for (&p, &v) in phis.iter().zip(&vals) {
                    copier.set(p, v);
                }
            }
            let new = if k == 0 { copier.blocks(f, &blocks) } else { copy_simplified(ctx, f, copier, &blocks) };
            escaping_too(f, an, l, &blocks, copier, from, out);
            let head = copier.block(h);
            if k == 0 {
                first_header = head;
                heads = phis.iter().map(|&p| copier.get(p)).collect();
            } else {
                // The previous copy goes on here.
                let t = f.term(last_latch);
                *f.inst_mut(t) = Inst::br(head);
            }
            join_exits(f, an, l, copier);
            for &(b, x, _) in &plan.counted {
                stay(f, copier.block(b), x);
            }
            let end = copier.block(latch);
            let t = *f.inst(f.term(end));
            // Whatever is left of the latch's test leaves by its own exits; the back edge comes next.
            last_latch = if t.op == Op::Br {
                end
            } else {
                let b = f.new_block();
                f.push(b, Inst::br(head));
                let t = f.term(end);
                f.map_succs(t, |s| if s == head || k > 0 && s == copier.block(h) { b } else { s });
                b
            };
            vals = nexts.iter().map(|&v| copier.get(v)).collect();
            for &b in &blocks {
                for v in f.block_insts(b).collect::<Vec<_>>() {
                    if v.ix() / 64 < out.words.len() && out.has(v.ix()) {
                        self.repair.add(f, v, copier.block(b), copier.get(v));
                    }
                }
            }
            order.extend(new);
            if last_latch != end {
                order.push(last_latch);
            }
        }
        // The counter of the copy.
        let i = f.phi(Ty::I64, &[(zero, main), (zero, last_latch)]);
        let at = f.first(first_header);
        let turn = f.insert_before(at, i);
        let t = f.term(last_latch);
        f.remove(t);
        let next = f.push(last_latch, Inst::bin(Op::Add, Ty::I64, turn, one).with(zeus_ir::Fl::NUW));
        crate::set_phi_from(f, turn, last_latch, next);
        let more = f.push(last_latch, Inst::icmp(IPred::Ult, next, n));
        f.push(last_latch, Inst::cond_br(more, first_header, rest));
        for ((&p, &s), &v) in heads.iter().zip(&starts).zip(&vals) {
            let i = f.phi(f.ty(p), &[(s, main), (v, last_latch)]);
            *f.inst_mut(p) = i;
        }
        f.push(main, Inst::br(first_header));
        // The original loop starts where the copy stops.
        for (&p, (&s, &v)) in phis.iter().zip(starts.iter().zip(&vals)) {
            let i = f.phi(f.ty(p), &[(s, pre), (v, last_latch)]);
            let x = if s == v { s } else { f.push(rest, i) };
            let i = f.phi(f.ty(p), &[(x, rest), (f.phi_from(p, latch).unwrap(), latch)]);
            *f.inst_mut(p) = i;
        }
        f.push(rest, Inst::br(h));
        let c = f.counts.get(pre.ix()).copied().unwrap_or(0);
        f.set_count(main, c);
        f.set_count(rest, c);
        self.placed.push((rest, h, false));
        let mut prev = main;
        self.placed.push((main, rest, false));
        for b in order {
            self.placed.push((b, prev, true));
            prev = b;
        }
        mark_short(f, h, latch, plan.by);
    }
    /// Puts everything together. `an` is up to date after it. True if there was a fork.
    pub fn finish(mut self, f: &mut Func, an: &mut Analyses, fwd: &mut Fwd) -> bool {
        if self.placed.is_empty() {
            return false;
        }
        place(f, &self.placed);
        fold_branches(f);
        an.update(f);
        if crate::form::drop_unreachable(f, an) {
            an.update(f);
        }
        fwd.reset();
        self.repair.run(f, an, fwd);
        fwd.apply(f);
        true
    }
}

/// The branch of this block never leaves to `x`. Its edge goes, with what the phis of `x` had for it.
fn stay(f: &mut Func, b: Block, x: Block) {
    let t = f.term(b);
    let i = *f.inst(t);
    let to = if i.b == x.0 { i.c } else { i.b };
    *f.inst_mut(t) = Inst::br(Block(to));
    f.remove_phi_pred(x, b, true);
}

/// The original loop only does the few iterations left.
fn mark_short(f: &mut Func, h: Block, latch: Block, by: u32) {
    let t = f.term(latch);
    let i = *f.inst(t);
    if i.op == Op::CondBr {
        let again = if by == 1 { 1 } else { 65536 * (by / 2) / (by / 2 + 1) } as u16;
        f.inst_mut(t).sub = if i.b == h.0 { again } else { 0u16.wrapping_sub(again) };
    }
}

/// As [`Copier::blocks`], but what gets simpler in this copy is not copied. Values are replaced as they are met: blocks must be in
/// reverse postorder.
pub(crate) fn copy_simplified(ctx: &Ctx, f: &mut Func, c: &mut Copier, blocks: &[Block]) -> Vec<Block> {
    let new: Vec<Block> = blocks
        .iter()
        .map(|&b| {
            let n = f.new_block();
            if let Some(&k) = f.counts.get(b.ix()) {
                f.set_count(n, k);
            }
            c.set_block(b, n);
            n
        })
        .collect();
    let mut later: Vec<(Val, Val)> = Vec::new();
    let head = blocks[0];
    for (&b, &n) in blocks.iter().zip(&new) {
        let mut v = f.first(b);
        while v.is_some() {
            let next = f.next(v);
            let i = *f.inst(v);
            if i.op == Op::Phi {
                // Those of the header were set by the caller. The others may read what is not copied yet.
                if b != head || c.get(v) == v {
                    let p = f.push(n, i);
                    c.set(v, p);
                    later.push((v, p));
                }
            } else if i.op == Op::Intrin && i.sub == zeus_ir::Intrinsic::NoAliasScope as u16 {
                // Its scopes are gone from this copy.
            } else {
                let i = c.inst(f, v);
                let same = if i.op.is_pure() && i.op != Op::Freeze { simplify(ctx, f, i) } else { None };
                let x = same.unwrap_or_else(|| f.push(n, i));
                if !i.ty.is_void() {
                    c.set(v, x);
                }
            }
            v = next;
        }
    }
    for (v, p) in later {
        let i = c.inst(f, v);
        *f.inst_mut(p) = i;
    }
    new
}

/// Range checks: loops that test a counter in several places. The copy tests it once.
pub fn split_checks(ctx: &Ctx, f: &mut Func, an: &mut Analyses, se: &mut Scev, copier: &mut Copier, fwd: &mut Fwd) -> bool {
    se.start(f);
    let mut plans = Vec::new();
    let mut freq = None;
    let mut total = 0;
    for l in 0..an.loops.loops.len() as u32 {
        if !an.is_innermost(l) || an.preheader(l).is_none() || an.latch(l).is_none() || rarely_loops(f, an, l) {
            continue;
        }
        if an.exits(l).take(2).count() < 2 || f.counts.get(an.header(l).ix()) == Some(&0) {
            continue;
        }
        let cx = Cx { ctx, f, an };
        // Short loops gain nothing.
        if se.trip(cx, l).max.is_some_and(|m| m < 8) || expected_turns(f, an, l).is_some_and(|n| n < 6.0) {
            continue;
        }
        let counted = counted_exits(cx, se, l);
        if counted.len() < 2 {
            continue;
        }
        let Some(size) = copy_size(ctx, f, an, l, 80) else { continue };
        if is_cold(ctx, f, an, l, &mut freq) {
            continue;
        }
        total += size;
        if total > 1000 {
            break;
        }
        plans.push(Plan { l, by: 1, counted });
    }
    let mut fork = Fork::default();
    for p in plans.iter().rev() {
        fork.fork(ctx, f, an, se, copier, p);
    }
    fork.finish(f, an, fwd)
}
