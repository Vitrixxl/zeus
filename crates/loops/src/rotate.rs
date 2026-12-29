//! `while (c) body` becomes `if (c) do body while (c)`: one branch per iteration, and what the body starts with always runs.
use crate::an::Analyses;
use crate::copy::Copier;
use crate::form::{append_block, merge_edges, place};
use crate::ssa::Repair;
use zeus_ir::{Block, Ctx, Func, Inst, Intrinsic, Op, Val};
use zeus_opt::fwd::Fwd;
use zeus_opt::simplify::emit;

/// Instructions of a header worth copying in front of its loop.
const MAX_HEADER: usize = 16;

/// Rotates every loop that leaves from its header and not from its latch. The loops must be in the form of [`crate::form`];
/// it must run again after this. True if something changed; `an` is then up to date.
pub fn run(ctx: &Ctx, f: &mut Func, an: &mut Analyses, copier: &mut Copier, fwd: &mut Fwd) -> bool {
    let mut placed = Vec::new();
    let mut joined = Vec::new();
    let mut repair = Repair::default();
    fwd.reset();
    for l in (0..an.loops.loops.len() as u32).rev() {
        if let Some((exit, body)) = wanted(f, an, l) {
            rotate(ctx, f, an, l, exit, body, copier, &mut repair, &mut placed, &mut joined);
        }
    }
    if placed.is_empty() {
        return false;
    }
    place(f, &placed);
    an.update(f);
    repair.run(f, an, fwd);
    for (latch, h) in joined {
        if an.cfg.reachable(h) {
            append_block(f, latch, h, fwd);
            an.cfg.order[h.ix()] = u32::MAX;
        }
    }
    fwd.apply(f);
    // `order` tells the blocks to keep.
    f.layout.retain(|b| an.cfg.order[b.ix()] != u32::MAX || f.blocks[b.ix()].last.is_some());
    an.update(f);
    if crate::form::drop_unreachable(f, an) {
        an.update(f);
    }
    true
}

/// (where the header leaves to, the block of the loop it continues with) for a loop to rotate.
fn wanted(f: &Func, an: &Analyses, l: u32) -> Option<(Block, Block)> {
    let h = an.header(l);
    let (_, latch) = (an.preheader(l)?, an.latch(l)?);
    let t = f.inst(f.term(h));
    if h == latch || t.op != Op::CondBr || f.inst(f.term(latch)).op != Op::Br {
        return None;
    }
    let (x, y) = (Block(t.b), Block(t.c));
    // A block made by the rotation of a loop inside: this header only got the guard of that one.
    if x.ix().max(y.ix()) >= an.cfg.order.len() {
        return None;
    }
    let (exit, body) = match (an.loops.contains(l, x), an.loops.contains(l, y)) {
        (false, true) => (x, y),
        (true, false) => (y, x),
        _ => return None,
    };
    if body == h || crate::form::starts_with_pad(f, exit) {
        return None;
    }
    let mut n = 0;
    for v in f.block_insts(h) {
        let i = f.inst(v);
        match i.op {
            Op::Phi => continue,
            Op::Alloca | Op::LandingPad | Op::Asm => return None,
            Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::SetJmp | Intrinsic::NoAliasScope) => return None,
            Op::Call if i.call_attrs().any(zeus_ir::FnAttr::RETURNS_TWICE) => return None,
            Op::Call => n += 4,
            _ => n += 1,
        }
        if n > MAX_HEADER {
            return None;
        }
    }
    // Tokens and the like cannot go through phis.
    f.block_insts(h).all(|v| !matches!(f.ty(v), zeus_ir::Ty::TOKEN | zeus_ir::Ty::METADATA)).then_some((exit, body))
}

#[allow(clippy::too_many_arguments)]
fn rotate(
    ctx: &Ctx,
    f: &mut Func,
    an: &Analyses,
    l: u32,
    exit: Block,
    body: Block,
    copier: &mut Copier,
    repair: &mut Repair,
    placed: &mut Vec<(Block, Block, bool)>,
    joined: &mut Vec<(Block, Block)>,
) {
    let (h, pre, latch) = (an.header(l), an.preheader(l).unwrap(), an.latch(l).unwrap());
    // The first test, in the preheader.
    copier.start(f, 0);
    let end = f.term(pre);
    let mut v = f.first(h);
    while v.is_some() {
        let i = *f.inst(v);
        if i.op == Op::Phi {
            let x = f.phi_from(v, pre).expect("phi input");
            copier.set(v, x);
            repair.add(f, v, pre, x);
        } else if !i.op.is_term() && f.can_speculate(v) && {
            let mut fixed = true;
            f.each_operand(v, |o| fixed &= !an.defined_in(f, o, l));
            fixed
        } {
            // It never changes in the loop: once in front is enough.
            let next = f.next(v);
            f.move_before(end, v);
            v = next;
            continue;
        } else if !i.op.is_term() {
            let c = copier.inst(f, v);
            let x = if c.op.is_pure() { emit(ctx, f, end, c) } else { f.insert_before(end, c) };
            copier.set(v, x);
            if !i.ty.is_void() {
                repair.add(f, v, pre, x);
            }
        }
        v = f.next(v);
    }
    let t = *f.inst(f.term(h));
    let cond = copier.get(t.va());
    // The new preheader, and the block the loop now starts with.
    let start = f.new_block();
    f.push(start, Inst::br(body));
    placed.push((start, h, false));
    let count = |f: &Func, b: Block| f.counts.get(b.ix()).copied().unwrap_or(0);
    let entries = count(f, pre);
    f.set_count(start, entries);
    let known = f.as_iconst(cond);
    let (on_true, on_false) = if t.b == exit.0 { (exit, start) } else { (start, exit) };
    let enters = known.map(|k| if k & 1 != 0 { on_true } else { on_false });
    f.remove(end);
    match enters {
        Some(b) => f.push(pre, Inst::br(b)),
        None => {
            // Zero iterations is the rare case, unless the profile of the test says that the loop hardly runs.
            let mut i = Inst::cond_br(cond, on_true, on_false);
            i.sub = t.sub;
            f.push(pre, i)
        }
    };
    let falls = enters != Some(start);
    let mut add = Vec::new();
    // Phis of the exit get what the first test gives.
    let mut v = f.first(exit);
    while falls && f.op(v) == Op::Phi {
        let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
        let x = f.phi_from(v, h).expect("phi input");
        pairs.push((copier.get(x), pre));
        add.push((v, pairs));
        v = f.next(v);
    }
    for (v, pairs) in add {
        let i = f.phi(f.ty(v), &pairs);
        *f.inst_mut(v) = i;
    }
    // Other blocks of the loop may lead to the body: it then needs one entry of its own.
    if an.cfg.preds(body).len() > 1 {
        let first = merge_edges(f, &[h], body);
        placed.push((first, h, false));
        let s = f.term(start);
        *f.inst_mut(s) = Inst::br(first);
    } else {
        // One predecessor: its phis become those of the new header.
        let mut v = f.first(body);
        while f.op(v) == Op::Phi {
            let x = f.phi_from(v, h).expect("phi input");
            let i = f.phi(f.ty(v), &[(copier.get(x), start), (x, h)]);
            *f.inst_mut(v) = i;
            v = f.next(v);
        }
    }
    // The old header is only reached from the latch: it goes at its end, once its phis have been used to repair the uses.
    f.remove_phi_pred(h, pre, true);
    joined.push((latch, h));
}
