//! Keeps the graph of blocks tidy: no constant branch, no unreachable block, no block that only jumps, no chain of blocks
//! that could be one.
use crate::{fold, fwd::Fwd};
use zeus_ir::*;

#[derive(Default)]
pub struct Clean {
    cfg: Cfg,
    fwd: Fwd,
    npreds: Vec<u32>,
    stack: Vec<Block>,
    seen: Vec<bool>,
}

/// [`Clean::run`] with its own buffers.
pub fn cfg(f: &mut Func) -> bool {
    Clean::default().run(f)
}

/// Removes the edge from `from` to `to` in the phis (one entry).
fn drop_edge(f: &mut Func, from: Block, to: Block) {
    f.remove_phi_pred(to, from, false);
}

/// Turns a branch whose target is known into a plain one. True if it changed.
pub fn fold_term(f: &mut Func, b: Block) -> bool {
    let t = f.term(b);
    let i = *f.inst(t);
    let go = |f: &mut Func, to: Block| {
        // Keep one edge to `to`, drop the others.
        let mut kept = false;
        let mut out = Vec::new();
        f.each_succ(t, |s| {
            if s == to && !kept {
                kept = true;
            } else {
                out.push(s);
            }
        });
        for s in out {
            drop_edge(f, b, s);
        }
        *f.inst_mut(t) = Inst::br(to);
        true
    };
    match i.op {
        Op::CondBr => {
            if i.b == i.c {
                return go(f, Block(i.b));
            }
            match f.op(i.va()) {
                Op::IConst => {
                    let to = if f.inst(i.va()).imm() != 0 { i.b } else { i.c };
                    go(f, Block(to))
                }
                _ => false,
            }
        }
        Op::Switch => {
            let d = f.switch_default(t);
            if let Some(k) = f.as_iconst(i.va()) {
                let to = f.switch_cases(t).find(|c| c.0 == k).map_or(d, |c| c.1);
                return go(f, to);
            }
            if f.switch_cases(t).all(|c| c.1 == d) {
                return go(f, d);
            }
            false
        }
        _ => false,
    }
}

/// Empties a block that is not reachable any more, and takes it out of the phis of its successors.
pub fn clear_block(f: &mut Func, b: Block) {
    let t = f.term(b);
    if t.is_some() {
        let mut out = Vec::new();
        f.each_succ(t, |s| out.push(s));
        for s in out {
            f.remove_phi_pred(s, b, true);
        }
    }
    let mut v = f.first(b);
    while v.is_some() {
        let n = f.next(v);
        f.remove(v);
        v = n;
    }
}

impl Clean {
    /// Returns true if something changed. Afterwards every block of the layout is reachable.
    pub fn run(&mut self, f: &mut Func) -> bool {
        let mut changed = false;
        // Reachable blocks, folding branches on the way.
        let nb = f.blocks.len();
        self.seen.clear();
        self.seen.resize(nb, false);
        self.stack.clear();
        self.stack.push(f.entry());
        self.seen[f.entry().ix()] = true;
        // Blocks whose address is taken by data can be reached from anywhere an indirect branch is: they are successors of it.
        while let Some(b) = self.stack.pop() {
            changed |= fold_term(f, b);
            let (seen, stack) = (&mut self.seen, &mut self.stack);
            f.each_succ(f.term(b), |s| {
                if !seen[s.ix()] {
                    seen[s.ix()] = true;
                    stack.push(s);
                }
            });
        }
        if f.layout.iter().any(|b| !self.seen[b.ix()]) {
            changed = true;
            for k in 0..f.layout.len() {
                let b = f.layout[k];
                if !self.seen[b.ix()] {
                    clear_block(f, b);
                }
            }
            let seen = &self.seen;
            f.layout.retain(|b| seen[b.ix()]);
            f.addr_taken.retain(|b| seen[b.ix()]);
        }
        self.fwd.reset();
        changed |= self.skip_empty(f);
        changed |= self.merge_chains(f);
        self.fwd.apply(f);
        changed
    }

    fn count_preds(&mut self, f: &Func) {
        self.npreds.clear();
        self.npreds.resize(f.blocks.len(), 0);
        for &b in &f.layout {
            f.each_succ(f.term(b), |s| self.npreds[s.ix()] += 1);
        }
    }

    /// Blocks that only jump: their predecessors go straight to the target.
    fn skip_empty(&mut self, f: &mut Func) -> bool {
        let entry = f.entry();
        if !f.layout.iter().any(|&b| b != entry && f.op(f.first(b)) == Op::Br) {
            return false;
        }
        self.cfg.compute(f);
        let mut changed = false;
        let mut gone = false;
        let mut preds: Vec<Block> = Vec::new();
        // Successors first: chains of empty blocks go in one pass.
        for k in (0..self.cfg.rpo.len()).rev() {
            let b = self.cfg.rpo[k];
            let t = f.first(b);
            if b == entry || f.op(t) != Op::Br || f.addr_taken.contains(&b) {
                continue;
            }
            let to = Block(f.inst(t).a);
            // An infinite loop, or the only latch of a loop: worth keeping.
            if to == b || self.cfg.order[to.ix()] <= self.cfg.order[b.ix()] && self.cfg.preds(b).len() > 1 {
                continue;
            }
            // Its predecessors now: earlier steps of this loop may have moved some.
            preds.clear();
            let mut ok = true;
            for &p in self.cfg.preds(b) {
                let mut p = p;
                // A skipped predecessor was replaced by its own ones: too rare to follow.
                if f.first(p).is_none() {
                    ok = false;
                    break;
                }
                let mut hit = false;
                f.each_succ(f.term(p), |s| hit |= s == b);
                if !hit {
                    p = Block::NONE;
                }
                if !p.is_none() && !preds.contains(&p) {
                    preds.push(p);
                }
            }
            if !ok || preds.is_empty() {
                continue;
            }
            let has_phi = f.op(f.first(to)) == Op::Phi;
            for &p in &preds {
                let term = f.op(f.term(p));
                if matches!(term, Op::IndirectBr | Op::Invoke) {
                    ok = false;
                    break;
                }
                // Already a predecessor: the phis must agree.
                let mut direct = false;
                f.each_succ(f.term(p), |s| direct |= s == to);
                if direct && has_phi {
                    let mut v = f.first(to);
                    while f.op(v) == Op::Phi {
                        if f.phi_from(v, p) != f.phi_from(v, b) {
                            ok = false;
                            break;
                        }
                        v = f.next(v);
                    }
                }
            }
            if !ok || has_phi && preds.len() > 64 {
                continue;
            }
            let mut edges: Vec<Block> = Vec::new();
            for &p in &preds {
                f.map_succs(f.term(p), |s| {
                    if s == b {
                        edges.push(p);
                        to
                    } else {
                        s
                    }
                });
            }
            let mut v = f.first(to);
            while v.is_some() && f.op(v) == Op::Phi {
                let ty = f.ty(v);
                let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).filter(|q| q.1 != b).collect();
                let x = f.phi_from(v, b).unwrap();
                pairs.extend(edges.iter().map(|&p| (x, p)));
                *f.inst_mut(v) = f.phi(ty, &pairs);
                v = f.next(v);
            }
            f.remove(t);
            changed = true;
            gone = true;
        }
        if gone {
            f.layout.retain(|&b| f.blocks[b.ix()].first.is_some());
        }
        changed
    }

    /// A block and its only successor, whose only predecessor it is, become one.
    fn merge_chains(&mut self, f: &mut Func) -> bool {
        self.count_preds(f);
        let entry = f.entry();
        let mut changed = false;
        for k in 0..f.layout.len() {
            let b = f.layout[k];
            if f.first(b).is_none() {
                continue;
            }
            loop {
                let t = f.term(b);
                let i = f.inst(t);
                if i.op != Op::Br {
                    break;
                }
                let s = Block(i.a);
                if s == b || s == entry || self.npreds[s.ix()] != 1 || !f.addr_taken.is_empty() && f.addr_taken.contains(&s) {
                    break;
                }
                merge_into(f, b, s, &mut self.fwd);
                changed = true;
            }
        }
        // Phis of the blocks with one edge left.
        for k in 0..f.layout.len() {
            let b = f.layout[k];
            if f.first(b).is_some() && self.npreds[b.ix()] == 1 {
                changed |= drop_single_phis(f, b, &mut self.fwd);
            }
        }
        if changed {
            f.layout.retain(|&b| f.blocks[b.ix()].first.is_some());
        }
        changed
    }
}

/// Replaces the phis of a block with one incoming edge by their value.
pub fn drop_single_phis(f: &mut Func, b: Block, fwd: &mut Fwd) -> bool {
    let mut changed = false;
    let mut v = f.first(b);
    while v.is_some() && f.op(v) == Op::Phi {
        let n = f.next(v);
        let x = f.phi_pairs(v).next().map(|p| p.0);
        let x = match x {
            Some(x) if fwd.get(x) != v => fwd.get(x),
            _ => f.poison(f.ty(v)),
        };
        fwd.set(v, x);
        f.remove(v);
        changed = true;
        v = n;
    }
    changed
}

/// Appends block `s`, whose only predecessor is `b`, to `b`. `s` is left empty; the caller takes it out of the layout.
pub fn merge_into(f: &mut Func, b: Block, s: Block, fwd: &mut Fwd) {
    drop_single_phis(f, s, fwd);
    f.remove(f.term(b));
    let mut out = [Block::NONE; 2];
    let mut many = Vec::new();
    let mut n = 0;
    f.each_succ(f.term(s), |x| {
        if n < 2 { out[n] = x } else { many.push(x) }
        n += 1;
    });
    for x in out.into_iter().take(n).chain(many) {
        f.rename_phi_pred(x, s, b);
    }
    // Chain the two lists.
    let (first, last) = (f.blocks[s.ix()].first, f.blocks[s.ix()].last);
    let mut v = first;
    while v.is_some() {
        f.links[v.ix()].block = b;
        v = f.links[v.ix()].next;
    }
    let end = f.blocks[b.ix()].last;
    f.links[first.ix()].prev = end;
    if end.is_none() {
        f.blocks[b.ix()].first = first;
    } else {
        f.links[end.ix()].next = first;
    }
    f.blocks[b.ix()].last = last;
    f.blocks[s.ix()] = BlockData { first: Val::NONE, last: Val::NONE };
}

/// A branch on `fold`ed constants only: true when the terminator of `b` can go to one block only.
pub fn is_fixed(f: &Func, b: Block) -> bool {
    let i = f.inst(f.term(b));
    i.op == Op::CondBr && fold::splat(f, i.va()).is_some()
}
