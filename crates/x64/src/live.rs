//! Liveness, live ranges and register pressure.
//!
//! Instruction `i` has two points: `2i` where it reads its operands and `2i + 1` where it writes its results. A range `s..e`
//! covers the points from `s` to `e - 1`. A block goes from `2 * first` to `2 * end`; the copies of its outgoing edges happen
//! after its last point, those of its incoming edges before its first one.
use crate::mir::*;
use crate::spill::Spill;

pub const NONE: u32 = u32::MAX;

#[derive(Copy, Clone, Debug, PartialEq, Eq)]
pub struct Range {
    pub s: u32,
    pub e: u32,
    /// Next range of the same register, later in the function.
    pub next: u32,
}

#[derive(Default)]
pub struct Live {
    /// Blocks in reverse postorder, and the position of each one in it.
    pub rpo: Vec<u32>,
    pub order: Vec<u32>,
    /// Block that defines each vreg (the only one, before spilling).
    pub def_block: Vec<u32>,
    /// Number of each vreg that lives across blocks, or NONE, and the reverse. Numbers grow with the defining block.
    pub gnum: Vec<u32>,
    pub globals: Vec<u32>,
    /// First global number defined in each block.
    pub gfirst: Vec<u32>,
    /// `words` words per block: globals live at its start (its own phis excluded).
    pub words: usize,
    pub live_in: Vec<u64>,
    /// Ranges of each vreg: first one, in increasing order.
    pub head: Vec<u32>,
    pub ranges: Vec<Range>,
    /// By point: physical registers taken by instructions themselves (arguments, clobbers) or never to be used.
    pub fixed: Vec<Mask>,
    /// By block: the smallest number of free registers at any point, for each class. Negative: too many values.
    pub room: Vec<[i32; 2]>,
    pub min_room: [i32; 2],
    /// Calls: frequency, and integer values that live across.
    pub calls: Vec<(f32, i32)>,
    /// By block: the most integer registers in use at a point other than a call.
    pub press: Vec<i32>,
    /// Sum of the frequencies of its definitions and uses.
    pub weight: Vec<f32>,
    /// Registers never used by values.
    pub reserved: Mask,
    /// Registers that some instruction writes by name.
    pub written: Mask,
    /// Blocks that run without the frame: no callee-saved register there.
    bare: Vec<u32>,
    stack: Vec<(u32, u32)>,
    outs: Vec<u32>,
    seen: Vec<u32>,
}

impl Live {
    #[inline]
    pub fn row(&self, b: usize) -> &[u64] {
        &self.live_in[b * self.words..(b + 1) * self.words]
    }
    #[inline]
    pub fn is_live_in(&self, b: usize, v: usize) -> bool {
        let g = self.gnum[v];
        g != NONE && self.row(b)[g as usize / 64] >> (g % 64) & 1 != 0
    }

    pub fn compute_rpo(&mut self, m: &MFunc) {
        let n = m.blocks.len();
        self.rpo.clear();
        self.order.clear();
        self.order.resize(n, NONE);
        self.stack.clear();
        self.stack.push((0, 0));
        self.order[0] = 0;
        while let Some(top) = self.stack.last_mut() {
            let (b, i) = *top;
            let (s, e) = m.blocks[b as usize].succs;
            if s + i < e {
                top.1 += 1;
                let to = m.edges[(e - 1 - i) as usize].to;
                if self.order[to as usize] == NONE {
                    self.order[to as usize] = 0;
                    self.stack.push((to, 0));
                }
            } else {
                self.rpo.push(b);
                self.stack.pop();
            }
        }
        self.rpo.reverse();
        for (i, &b) in self.rpo.iter().enumerate() {
            self.order[b as usize] = i as u32;
        }
    }

    /// Which values live across blocks, and where.
    pub fn compute_sets(&mut self, m: &MFunc) {
        let (nb, nv) = (m.blocks.len(), m.vregs.len());
        self.def_block.clear();
        self.def_block.resize(nv, NONE);
        for (b, bl) in m.blocks.iter().enumerate() {
            for &p in &m.phis[bl.phis.0 as usize..bl.phis.1 as usize] {
                self.def_block[p.v()] = b as u32;
            }
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_def(m, i, |r| self.def_block[r.v()] = b as u32);
            }
        }
        // Mark those used elsewhere, then number them block by block.
        self.gnum.clear();
        self.gnum.resize(nv, NONE);
        for (b, bl) in m.blocks.iter().enumerate() {
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_use(m, i, |r| {
                    if self.def_block[r.v()] != b as u32 {
                        self.gnum[r.v()] = 0;
                    }
                });
            }
            for e in m.succs(b) {
                for a in edge_args(m, e) {
                    if a.is_v() && self.def_block[a.v()] != b as u32 {
                        self.gnum[a.v()] = 0;
                    }
                }
            }
        }
        self.globals.clear();
        self.gfirst.clear();
        for bl in &m.blocks {
            self.gfirst.push(self.globals.len() as u32);
            let (gnum, globals) = (&mut self.gnum, &mut self.globals);
            let mut add = |r: R| {
                if gnum[r.v()] != NONE {
                    gnum[r.v()] = globals.len() as u32;
                    globals.push(r.v() as u32);
                }
            };
            for &p in &m.phis[bl.phis.0 as usize..bl.phis.1 as usize] {
                add(p);
            }
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_def(m, i, &mut add);
            }
        }
        self.gfirst.push(self.globals.len() as u32);
        self.words = self.globals.len().div_ceil(64);
        self.live_in.clear();
        self.live_in.resize(nb * self.words, 0);
        if self.words == 0 {
            return;
        }
        // Uses, all upward exposed as their definition is in another block.
        for (b, bl) in m.blocks.iter().enumerate() {
            let at = b * self.words;
            let (def_block, gnum, live_in) = (&self.def_block, &self.gnum, &mut self.live_in);
            let mut mark = |r: R| {
                if def_block[r.v()] != b as u32 {
                    let g = gnum[r.v()] as usize;
                    live_in[at + g / 64] |= 1 << (g % 64);
                }
            };
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_use(m, i, &mut mark);
            }
            for e in m.succs(b) {
                edge_args(m, e).iter().filter(|a| a.is_v()).for_each(|&a| mark(a));
            }
        }
        // live_in |= live_out - definitions, to the fixed point.
        loop {
            let mut changed = false;
            for &b in self.rpo.iter().rev() {
                let b = b as usize;
                let (d0, d1) = (self.gfirst[b] as usize, self.gfirst[b + 1] as usize);
                for e in m.succs(b) {
                    let (to, from) = (e.to as usize * self.words, b * self.words);
                    if to == from {
                        continue;
                    }
                    for w in 0..self.words {
                        let mut x = self.live_in[to + w];
                        // The numbers of what b defines are contiguous.
                        if x != 0 && d0 < (w + 1) * 64 && d1 > w * 64 {
                            x &= !span(d0.max(w * 64) - w * 64, d1.min((w + 1) * 64) - w * 64);
                        }
                        let old = self.live_in[from + w];
                        if x & !old != 0 {
                            self.live_in[from + w] = old | x;
                            changed = true;
                        }
                    }
                }
            }
            if !changed {
                break;
            }
        }
    }

    /// Makes `v` live over `s..e`, `s` being the start of the current block. True if it was not live yet.
    #[inline]
    fn add(&mut self, v: usize, bs: u32, s: u32, e: u32) -> bool {
        let h = self.head[v];
        if h != NONE {
            let r = &mut self.ranges[h as usize];
            if r.s <= bs {
                return false;
            }
            if r.s <= e {
                r.s = s;
                return true;
            }
        }
        self.ranges.push(Range { s, e, next: h });
        self.head[v] = self.ranges.len() as u32 - 1;
        true
    }

    /// Builds the ranges backwards, from the sets or from what the spiller keeps in registers.
    pub fn build(&mut self, m: &MFunc, reserved: Mask, mut spill: Option<&mut Spill>) {
        self.reserved = reserved;
        let nv = m.vregs.len();
        self.written = 0;
        self.head.clear();
        self.head.resize(nv, NONE);
        self.weight.clear();
        self.weight.resize(nv, 0.0);
        self.seen.clear();
        self.seen.resize(nv, NONE);
        self.ranges.clear();
        self.fixed.clear();
        self.fixed.resize(2 * m.insts.len(), reserved);
        if spill.is_some() {
            for &b in &self.bare {
                let bl = &m.blocks[b as usize];
                self.fixed[2 * bl.first as usize..2 * bl.end as usize].iter_mut().for_each(|f| *f |= m.kept);
            }
        }
        self.room.clear();
        self.room.resize(m.blocks.len(), [16; 2]);
        self.min_room = [16; 2];
        self.calls.clear();
        self.press.clear();
        self.press.resize(m.blocks.len(), 0);
        let kept = reserved.count_ones() as i32;
        let mut outs = std::mem::take(&mut self.outs);
        for b in (0..m.blocks.len()).rev() {
            let bl = &m.blocks[b];
            let (bs, be) = (2 * bl.first, 2 * bl.end);
            outs.clear();
            match &spill {
                Some(s) => s.live_out(m, b, &mut outs),
                None => self.live_out(m, b, &mut outs),
            }
            // Number of live values of each class.
            let mut live = [0i32; 2];
            for &v in &outs {
                live[m.vregs[v as usize].xmm as usize] += self.add(v as usize, bs, bs, be) as i32;
            }
            let mut pl: Mask = m.succs(b).iter().fold(0, |p, e| p | m.blocks[e.to as usize].live_in);
            let mut room = [16i32; 2];
            for n in (bl.first..bl.end).rev() {
                let i = &m.insts[n as usize];
                let (iu, id, ic) = m.implicit(i);
                let (mut u, mut d) = (iu, id);
                each_phys(m, i, &mut u, &mut d);
                let (late_b, late_m) = i.late(m.vex);
                let mut f1 = pl | ic | d;
                if late_b && i.b.is_p() {
                    f1 |= i.b.bit();
                }
                if late_m && i.idx.is_p() {
                    f1 |= i.idx.bit();
                }
                self.written |= ic | d;
                self.fixed[2 * n as usize + 1] |= f1;
                pl = pl & !d | u;
                self.fixed[2 * n as usize] |= pl;
                // Definitions.
                let after = live;
                let mut ndef = [0i32; 2];
                let mut dead = [0i32; 2];
                each_def(m, i, |r| {
                    let v = r.v();
                    let x = m.vregs[v].xmm as usize;
                    self.weight[v] += bl.freq;
                    ndef[x] += 1;
                    let h = self.head[v];
                    if h != NONE && self.ranges[h as usize].s <= bs {
                        self.ranges[h as usize].s = 2 * n + 1;
                        live[x] -= 1;
                    } else {
                        self.add(v, bs, 2 * n + 1, 2 * n + 2);
                        dead[x] += 1;
                    }
                });
                // Uses.
                let mut late = [0i32; 2];
                let mut used = |this: &mut Live, r: R, is_late: bool| {
                    let v = r.v();
                    let x = m.vregs[v].xmm as usize;
                    this.weight[v] += bl.freq;
                    let new = this.add(v, bs, bs, 2 * n + 1 + is_late as u32);
                    if new {
                        live[x] += 1;
                        late[x] += is_late as i32;
                    } else if is_late {
                        // Read twice, first seen as an ordinary use.
                        let h = this.head[v] as usize;
                        if this.ranges[h].e == 2 * n + 1 {
                            this.ranges[h].e = 2 * n + 2;
                            late[x] += 1;
                        }
                    }
                };
                if i.op == O::PCOPY {
                    for p in m.pairs(i).chunks_exact(2) {
                        if R(p[1]).is_v() {
                            used(self, R(p[1]), false);
                        }
                    }
                } else {
                    for (r, l) in [(i.b, late_b), (i.base, late_m), (i.idx, late_m), (i.a, false)] {
                        if r.is_v() {
                            used(self, r, l);
                        }
                    }
                }
                let (f0, f1) = (self.fixed[2 * n as usize], self.fixed[2 * n as usize + 1]);
                for x in 0..2 {
                    let half = 16 * x as u32;
                    let cnt = |f: Mask| (f >> half & 0xffff).count_ones() as i32;
                    let through = after[x] - (ndef[x] - dead[x]);
                    let r0 = 16 - cnt(f0) - live[x];
                    let r1 = 16 - cnt(f1) - after[x] - dead[x] - late[x];
                    let rt = 16 - cnt(f0 | f1) - through - late[x];
                    room[x] = room[x].min(r0).min(r1).min(rt);
                    if x == 0 {
                        let p = 16 - kept;
                        self.press[b] = self.press[b].max(p - r0);
                        if (ic & GPRS).count_ones() > 6 {
                            self.calls.push((bl.freq, through));
                        } else {
                            self.press[b] = self.press[b].max(p - r1);
                        }
                    }
                }
            }
            // A value brought here in a register that nothing reads before it is dropped need not come.
            if let Some(s) = &mut spill {
                s.entry.keep(b, |v| self.head[v as usize] != NONE && self.ranges[self.head[v as usize] as usize].s <= bs);
            }
            self.room[b] = room;
            self.min_room = [self.min_room[0].min(room[0]), self.min_room[1].min(room[1])];
        }
        self.outs = outs;
    }

    /// Decides how many callee-saved registers this function deserves: each one costs a push and a pop (`cost`, by call of the
    /// function), not having it costs a store and reloads around calls. Forbids the others, and all of them in the blocks that run
    /// without the frame.
    pub fn budget(&mut self, m: &MFunc, reserved: Mask, cost: f32, framed: Option<&[bool]>) {
        if m.kept & 1 << 3 == 0 {
            // Nothing to give back: they cost nothing.
            self.reserved = reserved;
            self.bare.clear();
            return;
        }
        const ORDER: [Mask; 6] = [1 << 3, 1 << 14, 1 << 15, 1 << 12, 1 << 13, 1 << 5];
        let most = self.calls.iter().map(|c| c.1).max().unwrap_or(0);
        let mut n = 6;
        if most > 0 {
            n = 0;
            for j in 1..=6 {
                let calls: f32 = self.calls.iter().filter(|c| c.1 >= j).map(|c| c.0).sum();
                let tight: f32 = m.blocks.iter().zip(&self.press).filter(|p| *p.1 >= 9 + j).map(|p| p.0.freq).sum();
                // A reload by call, and the store before the first of them: as much as the pop and the push when the call is always made.
                if calls + calls.min(0.5 * cost) + tight < 0.98 * cost {
                    break;
                }
                n = j;
            }
            if n >= most {
                n = 6;
            }
        }
        let extra = ORDER[n as usize..].iter().fold(0, |a, b| a | b) & !reserved;
        if extra != 0 {
            self.fixed.iter_mut().for_each(|f| *f |= extra);
            self.room.iter_mut().for_each(|r| r[0] -= extra.count_ones() as i32);
        }
        self.reserved = reserved | extra;
        self.bare.clear();
        if let Some(on) = framed {
            let left = m.kept & GPRS & !self.reserved;
            for (b, bl) in m.blocks.iter().enumerate() {
                if !on[b] {
                    self.bare.push(b as u32);
                    self.fixed[2 * bl.first as usize..2 * bl.end as usize].iter_mut().for_each(|f| *f |= left);
                    self.room[b][0] -= left.count_ones() as i32;
                }
            }
        }
        self.min_room[0] = self.room.iter().map(|r| r[0]).min().unwrap_or(16);
    }

    /// Virtual registers whose value is needed at the end of a block: live into a successor, or input of its phis.
    pub fn live_out(&mut self, m: &MFunc, b: usize, outs: &mut Vec<u32>) {
        let succs = m.succs(b);
        for w in 0..self.words {
            let mut x = succs.iter().fold(0, |x, e| x | self.live_in[e.to as usize * self.words + w]);
            while x != 0 {
                let g = w * 64 + x.trailing_zeros() as usize;
                x &= x - 1;
                outs.push(self.globals[g]);
            }
        }
        for e in succs {
            for a in edge_args(m, e) {
                if !a.is_v() || self.seen[a.v()] == b as u32 {
                    continue;
                }
                self.seen[a.v()] = b as u32;
                if !succs.iter().any(|e| self.is_live_in(e.to as usize, a.v())) {
                    outs.push(a.v() as u32);
                }
            }
        }
    }
    pub fn ranges_of(&self, v: usize) -> impl Iterator<Item = Range> + '_ {
        let mut h = self.head[v];
        std::iter::from_fn(move || {
            if h == NONE {
                return None;
            }
            let r = self.ranges[h as usize];
            h = r.next;
            Some(r)
        })
    }
}

/// Bits `a..b` of a word (b at most 64).
#[inline]
fn span(a: usize, b: usize) -> u64 {
    if a >= b { 0 } else { (u64::MAX >> (64 - (b - a))) << a }
}

/// Inputs of the phis of the target of an edge.
#[inline]
pub fn edge_args<'a>(m: &'a MFunc, e: &Edge) -> &'a [R] {
    let (a, b) = m.blocks[e.to as usize].phis;
    &m.args[e.args as usize..(e.args + b - a) as usize]
}

/// Calls `f` with every virtual register an instruction reads.
#[inline]
pub fn each_use(m: &MFunc, i: &MInst, mut f: impl FnMut(R)) {
    if i.op == O::PCOPY {
        for p in m.pairs(i).chunks_exact(2) {
            if R(p[1]).is_v() {
                f(R(p[1]));
            }
        }
        return;
    }
    for r in i.uses() {
        if r.is_v() {
            f(r);
        }
    }
}

/// Calls `f` with every virtual register an instruction writes.
#[inline]
pub fn each_def(m: &MFunc, i: &MInst, mut f: impl FnMut(R)) {
    if i.op == O::PCOPY {
        for p in m.pairs(i).chunks_exact(2) {
            if R(p[0]).is_v() {
                f(R(p[0]));
            }
        }
    } else if i.d.is_v() {
        f(i.d);
    }
}

/// Adds the physical registers named by the operands of an instruction to what it uses and defines.
#[inline]
pub fn each_phys(m: &MFunc, i: &MInst, u: &mut Mask, d: &mut Mask) {
    if i.op == O::PCOPY {
        for p in m.pairs(i).chunks_exact(2) {
            if R(p[0]).is_p() {
                *d |= R(p[0]).bit();
            }
            if R(p[1]).is_p() {
                *u |= R(p[1]).bit();
            }
        }
        return;
    }
    if i.d.is_p() {
        *d |= i.d.bit();
    }
    for r in i.uses() {
        if r.is_p() {
            *u |= r.bit();
        }
    }
}
