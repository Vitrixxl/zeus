//! Order of the operations of a sum: `(a + b) + c` where b is ready last becomes `(a + c) + b`, so that what the rest waits for goes
//! through one operation instead of two. Before registers are chosen, inside a block, for integer operations that associate; the number
//! of instructions stays the same.
use crate::live::{each_def, each_use};
use crate::mir::*;
use zeus_obj::{Size, V};

/// Only pairs of operations this close: what is read later stays in a register longer.
const NEAR: u32 = 3;

#[derive(Default)]
pub struct Chain {
    /// Cycles from the start of the block until each vreg is ready, by the longest path; which block it was computed for.
    ready: Vec<(u32, u32)>,
    uses: Vec<u32>,
    def: Vec<u32>,
    /// Readers met in the block that defines it (only meaningful there).
    seen: Vec<u32>,
}

/// Can the operands of several of them be taken in any order?
fn associates(i: &MInst) -> bool {
    if i.op.is_vec() {
        return i.op.shape() == Shape::V3
            && matches!(i.op.vop(), V::Paddb | V::Paddw | V::Paddd | V::Paddq | V::Pxor | V::Por | V::Pand)
            && i.a.is_v();
    }
    matches!(i.op, O::ADD | O::XOR | O::AND | O::OR | O::IMUL) && i.size() >= Size::D && !i.has(MFl::FLAGS) && i.a.is_v()
}

fn latency(i: &MInst) -> u32 {
    let load = if i.has(MFl::MEM) && !i.op.flags().any(OFl::LEA | OFl::STORES) { 5 } else { 0 };
    load + if i.op.is_vec() {
        match i.op.shape() {
            Shape::V3 | Shape::V3I | Shape::V2 | Shape::V2I => match i.op.vop() {
                V::Movaps | V::Movups | V::Movdqa | V::Movss | V::Movsd => 0,
                v if v.row().name.starts_with('p') => 1,
                _ => 4,
            },
            Shape::ShiftI | Shape::Blend => 1,
            Shape::Fma => 4,
            _ => 3,
        }
    } else {
        match i.op {
            O::COPY | O::PCOPY | O::MOVI | O::UNDEF | O::LD => 0,
            O::IMUL | O::IMULI | O::MULW | O::IMULW | O::POPCNT | O::BSF | O::BSR | O::TZCNT | O::LZCNT | O::PDEP | O::PEXT => 3,
            O::DIV | O::IDIV => 12,
            _ => 1,
        }
    }
}

impl Chain {
    pub fn run(&mut self, m: &mut MFunc) {
        // Two in the same block, one reading the other: most blocks have none.
        self.uses.clear();
        self.ready.clear();
        self.ready.resize(m.vregs.len(), (0, u32::MAX));
        self.def.clear();
        self.def.resize(m.vregs.len(), u32::MAX);
        self.seen.clear();
        self.seen.resize(m.vregs.len(), 0);
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            let many = m.insts[bl.first as usize..bl.end as usize].iter().filter(|i| associates(i)).take(2).count();
            if many < 2 {
                continue;
            }
            if self.uses.is_empty() {
                self.count(m);
            }
            if bl.header {
                // What comes from the turn before is what the whole loop waits for.
                m.phis[bl.phis.0 as usize..bl.phis.1 as usize].iter().for_each(|p| self.ready[p.v()] = (8, b as u32));
            }
            for n in bl.first..bl.end {
                if associates(&m.insts[n as usize]) {
                    self.turn(m, b as u32, bl.first, n);
                }
                let i = m.insts[n as usize];
                let mut t = 0;
                each_use(m, &i, |r| {
                    t = t.max(self.at(r, b as u32));
                    self.seen[r.v()] += 1;
                });
                let t = t + latency(&i);
                each_def(m, &i, |r| {
                    self.seen[r.v()] = 0;
                    self.ready[r.v()] = (t, b as u32);
                    self.def[r.v()] = n;
                });
            }
        }
    }
    fn count(&mut self, m: &MFunc) {
        self.uses.resize(m.vregs.len(), 0);
        for i in &m.insts {
            each_use(m, i, |r| self.uses[r.v()] += 1);
        }
        m.args.iter().filter(|a| a.is_v()).for_each(|a| self.uses[a.v()] += 1);
    }
    /// When a register is ready (0 if it comes from before the block).
    fn at(&self, r: R, b: u32) -> u32 {
        match self.ready[r.v()] {
            (t, x) if x == b => t,
            _ => 0,
        }
    }

    /// `n` is (a op b) op c: puts the one of a and b that comes last at the end, if c is ready before.
    fn turn(&mut self, m: &mut MFunc, b: u32, first: u32, n: u32) {
        let i = m.insts[n as usize];
        // The operation inside, as either operand.
        let inner = |this: &Self, r: R| -> Option<u32> {
            let d = if r.is_v() { this.def[r.v()] } else { u32::MAX };
            let ok = d != u32::MAX && d >= first && d < n && n - d <= NEAR && this.uses[r.v()] == 1 && {
                let k = &m.insts[d as usize];
                k.d == r && k.op == i.op && k.w == i.w && associates(k) && k.has(MFl::Y) == i.has(MFl::Y)
                    && k.b.is_v() && !k.has(MFl::MEM) && !k.has(MFl::IMM)
            };
            ok.then_some(d)
        };
        let (k, swap) = match (inner(self, i.a), inner(self, i.b)) {
            (Some(k), _) => (k, false),
            (None, Some(k)) => (k, true),
            _ => return,
        };
        let t = m.insts[k as usize];
        let c = if swap { i.a } else { i.b };
        if !i.has(MFl::MEM) && !i.has(MFl::IMM) && !c.is_v() {
            return;
        }
        // (The address counts too: the load starts when it is there.)
        let mut rc = if i.has(MFl::MEM) { 5 } else { 0 };
        for r in [c, i.base, i.idx] {
            if r.is_v() {
                rc = rc.max(self.at(r, b) + if i.has(MFl::MEM) { 5 } else { 0 });
            }
        }
        let (ra, rb) = (self.at(t.a, b), self.at(t.b, b));
        let one = if i.op == O::IMUL { 3 } else { 1 };
        let now = (ra.max(rb) + one).max(rc) + one;
        let (early, late) = if ra <= rb { (t.a, t.b) } else { (t.b, t.a) };
        let then = (ra.min(rb).max(rc) + one).max(ra.max(rb)) + one;
        // Without one more copy: one of the operands put together first must end there.
        let here = |r: R| r.is_v() && self.def[r.v()] != u32::MAX && self.def[r.v()] >= first;
        let ends = |r: R, left: u32| here(r) && self.uses[r.v()] == self.seen[r.v()] + left;
        if then >= now || t.a == t.b || !(ends(early, 0) || !i.has(MFl::MEM) && ends(c, 1)) {
            return;
        }
        // The first operation goes down next to the second one, where all of its operands are.
        let mut x = i;
        (x.d, x.a) = (t.d, early);
        if swap {
            x.b = c;
        }
        let mut y = t;
        (y.d, y.a, y.b) = (i.d, t.d, late);
        m.insts[k as usize..n as usize].rotate_left(1);
        for q in k..n - 1 {
            let i = m.insts[q as usize];
            each_def(m, &i, |r| self.def[r.v()] = q);
        }
        m.insts[n as usize - 1] = x;
        m.insts[n as usize] = y;
        let t0 = ra.min(rb).max(rc) + one;
        self.ready[t.d.v()] = (t0, b);
        self.def[t.d.v()] = n - 1;
    }
}
