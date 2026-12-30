//! A test inside a loop that never changes goes before it, with one copy of the loop for each answer.
use crate::an::{Analyses, NO_LOOP};
use crate::copy::{Copier, scopes_declared};
use crate::form::place;
use crate::scev::{always_goes_on, both_of};
use crate::ssa::Repair;
use zeus_ir::{Block, Ctx, Func, Inst, Op, Ty, Val, util::BitSet};
use zeus_opt::fwd::Fwd;
use zeus_opt::simplify::simplify;

/// Instructions in a loop worth copying, and in all copies made in one function by one run.
const MAX_LOOP: u32 = 80;
const MAX_TOTAL: u32 = 600;

/// Values read out of the innermost loop they are computed in.
pub(crate) fn escaping(f: &Func, an: &Analyses) -> BitSet {
    let mut out = BitSet::new(f.insts.len());
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let mut see = |o: Val, at: Block| {
                let home = f.block_of(o);
                if !home.is_none() && home != at {
                    let l = an.loops.of[home.ix()];
                    if l != NO_LOOP && !an.loops.contains(l, at) {
                        out.add(o.ix());
                    }
                }
            };
            if f.op(v) == Op::Phi {
                f.phi_pairs(v).for_each(|(o, p)| see(o, p));
            } else {
                f.each_operand(v, |o| see(o, b));
            }
        }
    }
    out
}

/// The same for what was made since there were `from` instructions, to replace loop `l` (of these blocks, just copied) or in front of it. An operation made
/// simpler may read a value of an earlier loop that nothing read out of it before, or be that value: so the last loop is copied first, and the earlier ones know.
pub(crate) fn escaping_too(f: &Func, an: &Analyses, l: u32, blocks: &[Block], copier: &Copier, from: usize, out: &mut BitSet) {
    let known = |b: Block| an.loops.of.get(b.ix()).copied().unwrap_or(NO_LOOP);
    let mut see = |o: Val| {
        let home = f.block_of(o);
        if !home.is_none() && o.ix() / 64 < out.words.len() {
            let m = known(home);
            if m != NO_LOOP && (m == l || !an.loops.contains(m, an.header(l))) {
                out.add(o.ix());
            }
        }
    };
    for v in (from..f.insts.len()).map(|n| Val(n as u32)) {
        if !f.block_of(v).is_none() {
            f.each_operand(v, &mut see);
        }
    }
    for &b in blocks {
        for v in f.block_insts(b) {
            let o = copier.get(v);
            if o != v && o.ix() < from {
                see(o);
            }
        }
    }
}

/// Weight of the code of a loop, inner ones included; `None` when over `max` or when it cannot be copied.
pub(crate) fn copy_size(ctx: &Ctx, f: &Func, an: &Analyses, l: u32, max: u32) -> Option<u32> {
    let mut n = 0;
    for &b in &an.loops.loops[l as usize].blocks {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            n += match i.op {
                Op::Phi | Op::Br => 0,
                Op::LandingPad | Op::Alloca | Op::IndirectBr => return None,
                Op::Asm => return None,
                Op::Call | Op::Invoke => {
                    if zeus_opt::alias::call_attrs(ctx, f, v).has(zeus_ir::FnAttr::RETURNS_TWICE) {
                        return None;
                    }
                    8
                }
                Op::Intrin if matches!(zeus_ir::Intrinsic::from(i.sub), zeus_ir::Intrinsic::SetJmp) => return None,
                _ if matches!(i.ty, Ty::TOKEN | Ty::METADATA) => return None,
                _ => 1,
            };
        }
        if n > max || f.addr_taken.contains(&b) {
            return None;
        }
    }
    Some(n)
}

/// Gives the phis of the blocks `l` leaves to the values that come from the copy of the loop.
pub(crate) fn join_exits(f: &mut Func, an: &Analyses, l: u32, c: &Copier) {
    let mut outs: Vec<Block> = an.exits(l).map(|e| e.1).collect();
    outs.sort_unstable();
    outs.dedup();
    for x in outs {
        let mut v = f.first(x);
        while f.op(v) == Op::Phi {
            let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
            for i in 0..pairs.len() {
                let (o, p) = pairs[i];
                // Not the entries of copies made before this one.
                if p.ix() < an.loops.of.len() && an.loops.contains(l, p) {
                    pairs.push((c.get(o), c.block(p)));
                }
            }
            let i = f.phi(f.ty(v), &pairs);
            *f.inst_mut(v) = i;
            v = f.next(v);
        }
    }
}

/// One test per loop at most: call again for more. The loops must be in form; run [`crate::form`] after. `an` is kept up to date.
pub fn run(ctx: &Ctx, f: &mut Func, an: &mut Analyses, copier: &mut Copier, fwd: &mut Fwd) -> bool {
    let mut out = None;
    let mut placed = Vec::new();
    let mut repair = Repair::default();
    let mut total = 0;
    let mut touched = vec![false; an.loops.loops.len()];
    fwd.reset();
    for l in 0..an.loops.loops.len() as u32 {
        let parent = an.loops.loops[l as usize].parent;
        if parent != NO_LOOP && touched[parent as usize] {
            touched[l as usize] = true;
            continue;
        }
        let (Some(pre), Some(_)) = (an.preheader(l), an.latch(l)) else { continue };
        if f.counts.get(an.header(l).ix()) == Some(&0) {
            continue;
        }
        let Some((c, sure)) = candidate(ctx, f, an, l) else { continue };
        let Some(size) = copy_size(ctx, f, an, l, MAX_LOOP) else { continue };
        if total + size > MAX_TOTAL {
            break;
        }
        total += size;
        touched[l as usize] = true;
        let out = out.get_or_insert_with(|| escaping(f, an));
        split(f, an, l, pre, c, sure, copier, out, &mut repair, &mut placed, fwd, ctx);
    }
    if placed.is_empty() {
        return false;
    }
    place(f, &placed);
    fwd.apply(f);
    fold_branches(f);
    an.update(f);
    crate::form::drop_unreachable(f, an);
    an.update(f);
    fwd.reset();
    repair.run(f, an, fwd);
    fwd.apply(f);
    true
}

/// A condition that does not change in `l` and decides a branch there, alone or with others; true with it when that branch
/// runs whenever the loop does.
fn candidate(ctx: &Ctx, f: &Func, an: &Analyses, l: u32) -> Option<(Val, bool)> {
    let h = an.header(l);
    for &b in &an.loops.loops[l as usize].blocks {
        let i = f.inst(f.term(b));
        if i.op != Op::CondBr || i.b == i.c {
            continue;
        }
        // Down the And / Or it is made of.
        let mut todo = vec![i.va()];
        let mut left = 8;
        while let Some(c) = todo.pop() {
            left -= 1;
            if left == 0 {
                break;
            }
            if f.op(c).is_const() {
                continue;
            }
            if !an.defined_in(f, c, l) {
                // From the header, without anything that may stop before.
                let sure = c == i.va() && b == h && f.block_insts(h).all(|v| always_goes_on(ctx, f, v));
                return Some((c, sure));
            }
            if let Some((x, y)) = both_of(f, c, true).or_else(|| both_of(f, c, false)) {
                todo.extend([x, y]);
            }
        }
    }
    None
}

#[allow(clippy::too_many_arguments)]
fn split(
    f: &mut Func,
    an: &Analyses,
    l: u32,
    pre: Block,
    c: Val,
    sure: bool,
    copier: &mut Copier,
    out: &BitSet,
    repair: &mut Repair,
    placed: &mut Vec<(Block, Block, bool)>,
    fwd: &mut Fwd,
    ctx: &Ctx,
) {
    let h = an.header(l);
    let mut blocks = an.loops.loops[l as usize].blocks.clone();
    blocks.sort_unstable_by_key(|b| an.cfg.order[b.ix()]);
    let (p1, p2) = (f.new_block(), f.new_block());
    copier.start(f, scopes_declared(f, &blocks));
    copier.set_block(pre, p2);
    let yes = f.iconst(Ty::I1, 1);
    let no = f.iconst(Ty::I1, 0);
    copier.set(c, no);
    let new = copier.blocks(f, &blocks);
    join_exits(f, an, l, copier);
    for &b in &blocks {
        let mut v = f.first(b);
        while v.is_some() {
            if v.ix() / 64 < out.words.len() && out.has(v.ix()) {
                repair.add(f, v, copier.block(b), copier.get(v));
            }
            v = f.next(v);
        }
    }
    let t = f.term(pre);
    f.remove(t);
    let cond = if sure { c } else { f.push(pre, Inst::un(Op::Freeze, Ty::I1, c)) };
    f.push(pre, Inst::cond_br(cond, p1, p2));
    f.push(p1, Inst::br(h));
    f.push(p2, Inst::br(copier.block(h)));
    let n = f.counts.get(pre.ix()).copied().unwrap_or(0);
    f.set_count(p1, n);
    f.set_count(p2, n);
    f.rename_phi_pred(h, pre, p1);
    let last = *blocks.iter().max_by_key(|b| an.cfg.order[b.ix()]).unwrap();
    placed.push((p1, h, false));
    // The copy after the loop, in the same order.
    let mut prev = p2;
    placed.push((p2, last, true));
    for &n in &new {
        placed.push((n, prev, true));
        prev = n;
    }
    // Each copy knows the answer.
    for (list, k) in [(&blocks, yes), (&new, no)] {
        for &b in list {
            let mut v = f.first(b);
            while v.is_some() {
                let mut uses = false;
                f.map_operands(v, |o| {
                    let o = fwd.get(o);
                    uses |= o == c || o == k;
                    if o == c { k } else { o }
                });
                let i = *f.inst(v);
                // One read after the loop keeps its name: it is the one `repair` knows.
                if uses
                    && !(v.ix() / 64 < out.words.len() && out.has(v.ix()))
                    && (i.op.is_pure() && i.op != Op::Freeze)
                    && let Some(x) = simplify(ctx, f, i)
                    && x != v
                {
                    fwd.set(v, x);
                }
                v = f.next(v);
            }
        }
    }
}

/// Branches on constants become jumps.
pub(crate) fn fold_branches(f: &mut Func) -> bool {
    let mut changed = false;
    for bi in 0..f.layout.len() {
        let b = f.layout[bi];
        let t = f.term(b);
        let i = *f.inst(t);
        if i.op != Op::CondBr {
            continue;
        }
        let (to, not) = match f.as_iconst(i.va()) {
            Some(k) if i.b != i.c => {
                if k & 1 != 0 {
                    (i.b, i.c)
                } else {
                    (i.c, i.b)
                }
            }
            _ => continue,
        };
        *f.inst_mut(t) = Inst::br(Block(to));
        f.remove_phi_pred(Block(not), b, true);
        changed = true;
    }
    changed
}
