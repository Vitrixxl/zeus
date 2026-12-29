//! The control-flow facts loop passes share.
use zeus_ir::{Block, Cfg, Ctx, Dom, Func, Loops, Op};

pub struct Analyses {
    pub cfg: Cfg,
    pub dom: Dom,
    pub loops: Loops,
}

/// What an analysis looks at. Cheap to copy.
#[derive(Copy, Clone)]
pub struct Cx<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a Func,
    pub an: &'a Analyses,
}

pub const NO_LOOP: u32 = u32::MAX;

impl Analyses {
    pub fn new(f: &Func) -> Analyses {
        let cfg = Cfg::new(f);
        let dom = Dom::new(&cfg);
        let loops = Loops::new(&cfg, &dom);
        Analyses { cfg, dom, loops }
    }
    /// To call after a change of the control flow.
    pub fn update(&mut self, f: &Func) {
        self.cfg.compute(f);
        self.dom = Dom::new(&self.cfg);
        self.loops = Loops::new(&self.cfg, &self.dom);
    }
    #[inline]
    pub fn header(&self, l: u32) -> Block {
        self.loops.loops[l as usize].header
    }
    /// The only predecessor of the header out of the loop.
    pub fn entering(&self, l: u32) -> Option<Block> {
        let mut found = None;
        for &p in self.cfg.preds(self.header(l)) {
            if !self.loops.contains(l, p) {
                if found.is_some_and(|f| f != p) {
                    return None;
                }
                found = Some(p);
            }
        }
        found
    }
    /// The block that only leads to the header, and the only one from out of the loop.
    pub fn preheader(&self, l: u32) -> Option<Block> {
        self.entering(l).filter(|&p| self.cfg.succs(p).len() == 1)
    }
    /// The only block that jumps back to the header.
    pub fn latch(&self, l: u32) -> Option<Block> {
        match self.loops.loops[l as usize].latches[..] {
            [b] => Some(b),
            _ => None,
        }
    }
    /// Edges out of the loop, by block in the loop's order.
    pub fn exits(&self, l: u32) -> impl Iterator<Item = (Block, Block)> + '_ {
        let blocks = &self.loops.loops[l as usize].blocks;
        blocks
            .iter()
            .flat_map(move |&b| self.cfg.succs(b).iter().filter(move |&&s| !self.loops.contains(l, s)).map(move |&s| (b, s)))
    }
    /// The only block the loop leaves to.
    pub fn exit_block(&self, l: u32) -> Option<Block> {
        let mut found = None;
        for (_, s) in self.exits(l) {
            if found.is_some_and(|f| f != s) {
                return None;
            }
            found = Some(s);
        }
        found
    }
    /// No loop inside.
    pub fn is_innermost(&self, l: u32) -> bool {
        !self.loops.loops[l as usize + 1..].iter().any(|o| o.parent == l)
    }
    /// The loop whose header is `h`.
    #[inline]
    pub fn loop_at(&self, h: Block) -> u32 {
        self.loops.of[h.ix()]
    }
    /// Is `v` computed inside loop `l`?
    #[inline]
    pub fn defined_in(&self, f: &Func, v: zeus_ir::Val, l: u32) -> bool {
        let b = f.block_of(v);
        !b.is_none() && self.loops.contains(l, b)
    }
}

/// Is it a branch on a condition with two different targets?
pub fn is_real_branch(f: &Func, term: zeus_ir::Val) -> bool {
    let i = f.inst(term);
    i.op == Op::CondBr && i.b != i.c
}
