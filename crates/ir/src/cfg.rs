//! Control-flow analyses shared by the optimizer and the code generators. Recomputed when needed: they are linear and cheap.
use crate::{Block, Func, util::BitSet};
use std::cell::{Cell, RefCell};
use std::sync::atomic::{AtomicU64, Ordering};

const NONE: u32 = u32::MAX;

/// The last graph computed by this thread, and its dominators: from one pass to the next, most of the time, no edge has changed.
#[derive(Default)]
struct Last {
    cfg: Cfg,
    dom: Dom,
    /// `dom` is that of `cfg`.
    known: bool,
}

thread_local! {
    static LAST: RefCell<Last> = RefCell::default();
    static NAME: Cell<u64> = const { Cell::new(0) };
}

/// A number no other graph has, in any thread.
fn fresh_name() -> u64 {
    static NEXT: AtomicU64 = AtomicU64::new(1);
    const MANY: u64 = 1 << 20;
    NAME.with(|n| {
        let v = n.get();
        let v = if v % MANY == 0 { NEXT.fetch_add(1, Ordering::Relaxed) * MANY + 1 } else { v };
        n.set(v + 1);
        v
    })
}

/// Edges and reverse postorder. Indexed by block number; unreachable blocks have no entry in `rpo`.
#[derive(Default, Clone)]
pub struct Cfg {
    pub(crate) succ_at: Vec<u32>,
    pub(crate) succs: Vec<Block>,
    pred_at: Vec<u32>,
    preds: Vec<Block>,
    pub rpo: Vec<Block>,
    /// Position in `rpo`, or `u32::MAX` when unreachable.
    pub order: Vec<u32>,
    stack: Vec<(Block, u32)>,
    /// Two graphs with the same name are the same.
    name: u64,
}

impl Cfg {
    pub fn new(f: &Func) -> Cfg {
        let mut c = Cfg::default();
        c.compute(f);
        c
    }
    /// Recomputes everything, reusing the allocations.
    pub fn compute(&mut self, f: &Func) {
        let n = f.blocks.len();
        self.succ_at.clear();
        self.succs.clear();
        self.succ_at.resize(n + 1, 0);
        // Successors, in block-number order.
        for b in 0..n {
            self.succ_at[b] = self.succs.len() as u32;
            let term = f.blocks[b].last;
            if term.is_some() {
                f.each_succ(term, |s| self.succs.push(s));
            }
        }
        self.succ_at[n] = self.succs.len() as u32;
        let same = LAST.with_borrow(|l| {
            let c = &l.cfg;
            let same = c.succs == self.succs && c.succ_at == self.succ_at && c.rpo.first() == Some(&f.entry());
            if same {
                self.pred_at.clone_from(&c.pred_at);
                self.preds.clone_from(&c.preds);
                self.rpo.clone_from(&c.rpo);
                self.order.clone_from(&c.order);
                self.name = c.name;
            }
            same
        });
        if same {
            return;
        }
        // Depth-first postorder.
        self.rpo.clear();
        self.order.clear();
        self.order.resize(n, NONE);
        let mut stack = std::mem::take(&mut self.stack);
        stack.push((f.entry(), 0u32));
        self.order[f.entry().ix()] = 0;
        while let Some(top) = stack.last_mut() {
            let (b, i) = *top;
            let at = self.succ_at[b.ix()] + i;
            if at < self.succ_at[b.ix() + 1] {
                top.1 += 1;
                // The last successor first: in reverse postorder, the first one then follows its predecessor.
                let last = self.succ_at[b.ix() + 1] - 1 - i;
                let s = self.succs[last as usize];
                if self.order[s.ix()] == NONE {
                    self.order[s.ix()] = 0;
                    stack.push((s, 0));
                }
            } else {
                self.rpo.push(b);
                stack.pop();
            }
        }
        self.stack = stack;
        self.rpo.reverse();
        for (i, b) in self.rpo.iter().enumerate() {
            self.order[b.ix()] = i as u32;
        }
        // Predecessors, reachable ones only.
        self.pred_at.clear();
        self.pred_at.resize(n + 2, 0);
        for &b in &self.rpo {
            for s in self.succ_at[b.ix()]..self.succ_at[b.ix() + 1] {
                self.pred_at[self.succs[s as usize].ix() + 2] += 1;
            }
        }
        for i in 2..n + 2 {
            self.pred_at[i] += self.pred_at[i - 1];
        }
        self.preds.clear();
        self.preds.resize(self.pred_at[n + 1] as usize, Block::NONE);
        for &b in &self.rpo {
            for s in self.succ_at[b.ix()]..self.succ_at[b.ix() + 1] {
                let at = &mut self.pred_at[self.succs[s as usize].ix() + 1];
                self.preds[*at as usize] = b;
                *at += 1;
            }
        }
        self.pred_at.pop();
        self.name = fresh_name();
        LAST.with_borrow_mut(|l| {
            let c = &mut l.cfg;
            c.succ_at.clone_from(&self.succ_at);
            c.succs.clone_from(&self.succs);
            c.pred_at.clone_from(&self.pred_at);
            c.preds.clone_from(&self.preds);
            c.rpo.clone_from(&self.rpo);
            c.order.clone_from(&self.order);
            c.name = self.name;
            l.known = false;
        });
    }
    /// One entry per edge.
    #[inline]
    pub fn succs(&self, b: Block) -> &[Block] {
        &self.succs[self.succ_at[b.ix()] as usize..self.succ_at[b.ix() + 1] as usize]
    }
    /// One entry per edge from a reachable block.
    #[inline]
    pub fn preds(&self, b: Block) -> &[Block] {
        &self.preds[self.pred_at[b.ix()] as usize..self.pred_at[b.ix() + 1] as usize]
    }
    #[inline]
    pub fn reachable(&self, b: Block) -> bool {
        self.order[b.ix()] != NONE
    }
}

/// Dominators, with constant-time queries.
#[derive(Default, Clone)]
pub struct Dom {
    /// Immediate dominator by block number; the entry is its own.
    pub idom: Vec<Block>,
    enter: Vec<u32>,
    leave: Vec<u32>,
    /// Blocks in a preorder walk of the dominator tree.
    pub preorder: Vec<Block>,
    // Kept for their allocations.
    up: Vec<u32>,
    child: Vec<u32>,
    sibling: Vec<u32>,
}

impl Dom {
    /// Cooper, Harvey and Kennedy's algorithm.
    pub fn new(cfg: &Cfg) -> Dom {
        let mut d = Dom::default();
        d.compute(cfg);
        d
    }
    /// Recomputes everything, reusing the allocations.
    pub fn compute(&mut self, cfg: &Cfg) {
        let copy = |to: &mut Dom, from: &Dom| {
            to.idom.clone_from(&from.idom);
            to.enter.clone_from(&from.enter);
            to.leave.clone_from(&from.leave);
            to.preorder.clone_from(&from.preorder);
        };
        let same = LAST.with_borrow(|l| {
            let same = l.known && l.cfg.name == cfg.name;
            if same {
                copy(self, &l.dom);
            }
            same
        });
        if same {
            return;
        }
        self.recompute(cfg);
        LAST.with_borrow_mut(|l| {
            if l.cfg.name == cfg.name {
                copy(&mut l.dom, self);
                l.known = true;
            }
        });
    }
    fn recompute(&mut self, cfg: &Cfg) {
        let n = cfg.order.len();
        let mut idom = std::mem::take(&mut self.up);
        idom.clear();
        idom.resize(cfg.rpo.len(), NONE);
        idom[0] = 0;
        loop {
            let mut changed = false;
            for (i, &b) in cfg.rpo.iter().enumerate().skip(1) {
                let mut new = NONE;
                for p in cfg.preds(b) {
                    let mut p = cfg.order[p.ix()];
                    if idom[p as usize] == NONE {
                        continue;
                    }
                    if new == NONE {
                        new = p;
                        continue;
                    }
                    while p != new {
                        while p > new {
                            p = idom[p as usize];
                        }
                        while new > p {
                            new = idom[new as usize];
                        }
                    }
                }
                if idom[i] != new {
                    idom[i] = new;
                    changed = true;
                }
            }
            if !changed {
                break;
            }
        }
        // Children lists, then a numbering of the tree.
        let (mut child, mut sibling) = (std::mem::take(&mut self.child), std::mem::take(&mut self.sibling));
        for l in [&mut child, &mut sibling] {
            l.clear();
            l.resize(idom.len(), NONE);
        }
        for i in (1..idom.len()).rev() {
            let p = idom[i] as usize;
            sibling[i] = child[p];
            child[p] = i as u32;
        }
        self.idom.clear();
        self.idom.resize(n, Block::NONE);
        self.enter.clear();
        self.enter.resize(n, NONE);
        self.leave.clear();
        self.leave.resize(n, 0);
        self.preorder.clear();
        // Down to the first child, along the siblings, back up.
        let mut i = 0u32;
        loop {
            let b = cfg.rpo[i as usize];
            self.enter[b.ix()] = self.preorder.len() as u32;
            self.idom[b.ix()] = cfg.rpo[idom[i as usize] as usize];
            self.preorder.push(b);
            if child[i as usize] != NONE {
                i = child[i as usize];
                continue;
            }
            loop {
                self.leave[cfg.rpo[i as usize].ix()] = self.preorder.len() as u32;
                if i == 0 || sibling[i as usize] != NONE {
                    break;
                }
                i = idom[i as usize];
            }
            if i == 0 {
                break;
            }
            i = sibling[i as usize];
        }
        (self.up, self.child, self.sibling) = (idom, child, sibling);
    }
    /// Does every path to `b` go through `a`? (A block dominates itself.) False if one is unreachable.
    #[inline]
    pub fn dominates(&self, a: Block, b: Block) -> bool {
        let (e, x) = (self.enter[a.ix()], self.enter[b.ix()]);
        x != NONE && e <= x && x < self.leave[a.ix()]
    }
}

pub struct Loop {
    pub header: Block,
    /// Index of the enclosing loop, or `u32::MAX`.
    pub parent: u32,
    /// 1 for an outermost loop.
    pub depth: u32,
    /// Its blocks, header first, those of inner loops included.
    pub blocks: Vec<Block>,
    /// Blocks that jump back to the header.
    pub latches: Vec<Block>,
}

/// Natural loops. Irreducible cycles are not loops here.
#[derive(Default)]
pub struct Loops {
    /// Outer loops come before the ones they contain.
    pub loops: Vec<Loop>,
    /// Innermost loop of each block, or `u32::MAX`.
    pub of: Vec<u32>,
    /// True if there is a cycle that is not a natural loop.
    pub irreducible: bool,
}

impl Loops {
    pub fn new(cfg: &Cfg, dom: &Dom) -> Loops {
        let n = cfg.order.len();
        let mut l = Loops { loops: Vec::new(), of: vec![NONE; n], irreducible: false };
        let mut seen = BitSet::new(n);
        for &h in &cfg.rpo {
            let mut latches: Vec<Block> = Vec::new();
            for &p in cfg.preds(h) {
                if dom.dominates(h, p) {
                    if !latches.contains(&p) {
                        latches.push(p);
                    }
                } else if cfg.order[p.ix()] >= cfg.order[h.ix()] {
                    l.irreducible = true;
                }
            }
            if latches.is_empty() {
                continue;
            }
            // Headers come in reverse postorder, so an enclosing loop has already claimed this header.
            let parent = l.of[h.ix()];
            let id = l.loops.len() as u32;
            seen.reset(n);
            seen.add(h.ix());
            let mut blocks = vec![h];
            for &p in &latches {
                if seen.add(p.ix()) {
                    blocks.push(p);
                }
            }
            let mut i = 1;
            while i < blocks.len() {
                for &p in cfg.preds(blocks[i]) {
                    if seen.add(p.ix()) {
                        blocks.push(p);
                    }
                }
                i += 1;
            }
            for b in &blocks {
                l.of[b.ix()] = id;
            }
            let depth = if parent == NONE { 1 } else { l.loops[parent as usize].depth + 1 };
            l.loops.push(Loop { header: h, parent, depth, blocks, latches });
        }
        l
    }
    /// 0 out of any loop.
    #[inline]
    pub fn depth(&self, b: Block) -> u32 {
        match self.of[b.ix()] {
            NONE => 0,
            l => self.loops[l as usize].depth,
        }
    }
    /// Is `b` in loop `l`, or in one it contains?
    pub fn contains(&self, l: u32, b: Block) -> bool {
        let mut x = self.of[b.ix()];
        while x != NONE && x != l {
            x = self.loops[x as usize].parent;
        }
        x == l
    }
}

#[cfg(test)]
mod tests {
    use crate::*;

    /// 0 -> 1 -> 2 -> {2, 3}, 3 -> {1, 4}: two nested loops.
    #[test]
    fn nested_loops() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I1].into(), ..Default::default() });
        let mut f = Func::new(&ctx, Sym(0), sig);
        let b: Vec<Block> = (0..5).map(|_| f.add_block()).collect();
        let c = Val(0);
        f.push(b[0], Inst::br(b[1]));
        f.push(b[1], Inst::br(b[2]));
        f.push(b[2], Inst::cond_br(c, b[2], b[3]));
        f.push(b[3], Inst::cond_br(c, b[1], b[4]));
        f.push(b[4], Inst::ret(Val::NONE));
        let cfg = Cfg::new(&f);
        assert_eq!(cfg.rpo, b);
        assert_eq!(cfg.preds(b[2]), [b[1], b[2]]);
        let dom = Dom::new(&cfg);
        assert!(dom.dominates(b[1], b[4]) && dom.dominates(b[2], b[2]) && !dom.dominates(b[3], b[2]));
        let l = Loops::new(&cfg, &dom);
        assert_eq!(b.iter().map(|&b| l.depth(b)).collect::<Vec<_>>(), [0, 1, 2, 1, 0]);
        assert!(l.contains(0, b[2]) && !l.contains(1, b[3]) && !l.irreducible);
    }

    /// Against the definition: `a` dominates `b` when removing `a` cuts `b` off.
    #[test]
    fn dominators_of_random_graphs() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I1].into(), ..Default::default() });
        let mut x = 88172645463325252u64;
        let mut next = |n: usize| {
            x ^= x << 13;
            x ^= x >> 7;
            x ^= x << 17;
            (x >> 33) as usize % n
        };
        let (mut cfg, mut dom) = (Cfg::default(), Dom::default());
        for _ in 0..400 {
            let n = 1 + next(12);
            let mut f = Func::new(&ctx, Sym(0), sig);
            let b: Vec<Block> = (0..n).map(|_| f.add_block()).collect();
            for &p in &b {
                // Never back to the entry.
                let mut to = || b[if n > 1 { 1 + next(n - 1) } else { 0 }];
                let (s, t) = (to(), to());
                let i = if n == 1 || next(5) == 0 { Inst::ret(Val::NONE) } else { Inst::cond_br(Val(0), s, t) };
                f.push(p, i);
            }
            cfg.compute(&f);
            dom.compute(&cfg);
            let reach = |without: Option<Block>| {
                let mut seen = vec![false; n];
                let mut todo = vec![b[0]];
                while let Some(p) = todo.pop() {
                    if Some(p) != without && !std::mem::replace(&mut seen[p.ix()], true) {
                        f.each_succ(f.term(p), |s| todo.push(s));
                    }
                }
                seen
            };
            let all = reach(None);
            assert_eq!(dom.preorder.len(), all.iter().filter(|&&r| r).count());
            for &p in &b {
                let left = reach(Some(p));
                for &q in &b {
                    let want = all[p.ix()] && all[q.ix()] && !left[q.ix()];
                    assert_eq!(dom.dominates(p, q), want, "{p:?} {q:?}");
                }
            }
        }
    }

    #[test]
    fn lists_and_phis() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I32].into(), ..Default::default() });
        let mut f = Func::new(&ctx, Sym(0), sig);
        let (a, b) = (f.add_block(), f.add_block());
        let one = f.iconst(Ty::I32, 1);
        assert_eq!(one, f.iconst(Ty::I32, 1 | 1 << 40));
        let x = f.push(a, Inst::bin(Op::Add, Ty::I32, Val(0), one));
        f.push(a, Inst::br(b));
        let y = f.insert_before(x, Inst::bin(Op::Mul, Ty::I32, Val(0), one));
        assert_eq!(f.block_insts(a).count(), 3);
        assert_eq!(f.first(a), y);
        let p = f.phi(Ty::I32, &[(x, a), (y, b)]);
        let p = f.push(b, p);
        f.push(b, Inst::ret(p));
        assert_eq!(f.phi_from(p, b), Some(y));
        f.remove_phi_pred(b, b, true);
        assert_eq!(f.phi_pairs(p).collect::<Vec<_>>(), [(x, a)]);
        let n = f.split_block(x);
        assert_eq!((f.block_of(x), f.term(a), f.first(n)), (n, y, x));
        f.layout.push(n);
        assert_eq!(f.use_counts()[0], 2);
        f.map_operands(x, |_| one);
        assert_eq!(f.inst(x).va(), one);
        f.remove(y);
        assert!(f.first(a).is_none());
    }
}
