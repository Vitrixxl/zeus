//! Spilling, before registers are chosen: decides at each point which values sit in a register, so that there are always enough
//! of them. Belady's rule (drop what is needed last) over the whole function, as Braun and Hack do, with distances weighted by
//! branch probabilities: a value only used on a cold path is far away, so the cold path pays for its reloads.
use crate::live::{Live, NONE, each_def, edge_args};
use crate::mir::*;
use zeus_obj::{Size, V, vec::VFl};

const DEAD: u32 = u32::MAX;
/// Distance to a use that is never met.
const FAR: f32 = 1_000_000.0;

#[derive(Copy, Clone)]
struct Edit {
    /// Before this instruction.
    at: u32,
    /// 0: store right after the definition just before, 1: store of a phi at the start of its block, 2: store, 3: reload.
    kind: u8,
    v: u32,
}

/// A value leaves its register while still needed: `at` is an instruction or, with `edge`, an edge.
#[derive(Copy, Clone)]
struct Evict {
    v: u32,
    at: u32,
    edge: bool,
}

#[derive(Default)]
pub struct Spill {
    /// By instruction: when d, a, b, base and idx are used next, as instructions from the start of the block.
    next: Vec<[u32; 5]>,
    /// The same for the pairs of parallel copies, by index in `extra`.
    next_pair: Vec<u32>,
    /// Distance from the start of each block to the first use of each value live in it, in the order of its set.
    dist_at: Vec<u32>,
    dist: Vec<f32>,
    phi_dist: Vec<f32>,
    acc: Vec<(f32, f32)>,
    /// Next use of each vreg while walking a block.
    cur: Vec<u32>,
    stamp: Vec<u32>,
    /// In a register now?
    inw: Vec<bool>,
    w: [Vec<u32>; 2],
    /// The slot is known to be up to date in this block.
    clean: Vec<u32>,
    /// Instruction after the last one that used or made each value (only meaningful inside the current block).
    touched: Vec<u32>,
    pub entry: Lists,
    pub exit: Lists,
    edits: Vec<Edit>,
    evicts: Vec<Evict>,
    evict_cost: Vec<f32>,
    /// The value is read from its slot somewhere.
    pub in_slot: Vec<bool>,
    /// Values made in their slot, by an instruction on memory.
    made: Vec<bool>,
    /// Phis that only exist in their slot at the start of their block.
    pub mem_phi: Vec<bool>,
    /// The vreg that names the slot of each one: those that phis join share it when no two of them are ever alive together, so that
    /// a value that only passes through a phi can stay where it is.
    pub home: Vec<u32>,
    /// Stores to do on edges: (edge, vreg), sorted.
    pub edge_stores: Vec<(u32, u32)>,
    cand: Vec<(f32, u32)>,
    has: Vec<f32>,
    phi_has: Vec<(f32, f32)>,
    /// Last edge looked at whose source had this value in a register.
    here: Vec<u32>,
    step: u32,
    /// Number of calls of `scan`.
    scans: u32,
    out: Vec<MInst>,
    lazy: Vec<bool>,
    /// Phis that the edges put in a register and in their slot.
    pub both: Vec<bool>,
    /// `dist` and `phi_dist` as seen within one turn of each loop: far when the header comes first.
    turn: Vec<f32>,
    phi_turn: Vec<f32>,
    /// What each loop header keeps in registers, chosen before the walk.
    kept: Lists,
    /// By loop: what its header keeps, and what the end of a turn hands over for it; then the share of its turns that come back.
    wanted: Vec<(Vec<u32>, f32)>,
    crowd: Vec<[f32; 17]>,
    /// By loop header: the share of its turns that enter the loop.
    enter: Vec<f32>,
    /// `kept` is known.
    chosen: bool,
    /// Block and rank of each phi, by vreg.
    place: Vec<(u32, u32)>,
    pub active: bool,
}

/// One small list of registers per block.
#[derive(Default)]
pub struct Lists {
    at: Vec<(u32, u32)>,
    all: Vec<u32>,
}
impl Lists {
    fn reset(&mut self, n: usize) {
        self.at.clear();
        self.at.resize(n, (0, 0));
        self.all.clear();
    }
    fn set(&mut self, b: usize, v: impl Iterator<Item = u32>) {
        let s = self.all.len() as u32;
        self.all.extend(v);
        self.at[b] = (s, self.all.len() as u32);
    }
    /// Drops the elements that do not satisfy `f`.
    pub fn keep(&mut self, b: usize, f: impl Fn(u32) -> bool) {
        let (s, e) = self.at[b];
        let mut n = s;
        for k in s..e {
            let v = self.all[k as usize];
            if f(v) {
                self.all[n as usize] = v;
                n += 1;
            }
        }
        self.at[b].1 = n;
    }
    #[inline]
    pub fn of(&self, b: usize) -> &[u32] {
        &self.all[self.at[b].0 as usize..self.at[b].1 as usize]
    }
}

fn inside(m: &MFunc, mut l: u32, outer: u32) -> bool {
    while l != NONE && l != outer {
        l = m.loops[l as usize].parent;
    }
    l == outer
}

#[inline]
fn class(m: &MFunc, v: u32) -> usize {
    m.vregs[v as usize].xmm as usize
}
#[inline]
fn count(f: Mask, x: usize) -> usize {
    (f >> (16 * x) & 0xffff).count_ones() as usize
}

impl Spill {
    fn begin(&mut self, m: &MFunc, l: &Live) {
        let nv = m.vregs.len();
        self.next.clear();
        self.next.resize(m.insts.len(), [DEAD; 5]);
        self.next_pair.clear();
        self.next_pair.resize(m.extra.len(), DEAD);
        self.dist_at.clear();
        let mut n = 0;
        for b in 0..m.blocks.len() {
            self.dist_at.push(n);
            n += l.row(b).iter().map(|w| w.count_ones()).sum::<u32>();
        }
        self.dist.clear();
        self.dist.resize(n as usize, FAR);
        self.phi_dist.clear();
        self.phi_dist.resize(m.phis.len(), FAR);
        self.acc.clear();
        self.acc.resize(nv, (0.0, 0.0));
        self.cur.clear();
        self.cur.resize(nv, DEAD);
        self.stamp.clear();
        self.stamp.resize(nv, NONE);
        self.inw.clear();
        self.inw.resize(nv, false);
        self.clean.clear();
        self.clean.resize(nv, NONE);
        self.touched.clear();
        self.touched.resize(nv, 0);
        self.entry.reset(m.blocks.len());
        self.exit.reset(m.blocks.len());
        self.edits.clear();
        self.evicts.clear();
        self.evict_cost.clear();
        self.evict_cost.resize(nv, 0.0);
        self.in_slot.clear();
        self.in_slot.resize(nv, false);
        self.made.clear();
        self.made.resize(nv, false);
        self.mem_phi.clear();
        self.mem_phi.resize(nv, false);
        self.edge_stores.clear();
        self.has.clear();
        self.has.resize(nv, 0.0);
        self.here.clear();
        self.here.resize(nv, 0);
        self.step = 0;
        self.scans = 0;
        self.kept.reset(m.blocks.len());
        self.place.clear();
        self.place.resize(nv, (NONE, 0));
        for (b, bl) in m.blocks.iter().enumerate() {
            for (p, k) in m.phis[bl.phis.0 as usize..bl.phis.1 as usize].iter().zip(0..) {
                self.place[p.v()] = (b as u32, k);
            }
        }
        self.w[0].clear();
        self.w[1].clear();
    }

    /// Distances at the end of a block, then backwards through it.
    fn scan(&mut self, m: &MFunc, l: &Live, b: usize) {
        let bl = &m.blocks[b];
        let len = bl.end - bl.first;
        self.scans += 1;
        let tag = self.scans;
        let mut list = std::mem::take(&mut self.cand);
        list.clear();
        for e in m.succs(b) {
            let mut k = self.dist_at[e.to as usize] as usize;
            let back = l.order[e.to as usize] <= l.order[b];
            for (w, &x) in l.row(e.to as usize).iter().enumerate() {
                let mut x = x;
                while x != 0 {
                    let v = l.globals[w * 64 + x.trailing_zeros() as usize];
                    x &= x - 1;
                    if self.stamp[v as usize] != tag {
                        self.stamp[v as usize] = tag;
                        self.acc[v as usize] = (0.0, 0.0);
                        list.push((0.0, v));
                    }
                    let d = if back { self.at_header(e.to, v) } else { self.through(e.to, self.dist[k]) };
                    let a = &mut self.acc[v as usize];
                    a.0 += e.prob * d;
                    a.1 += e.prob;
                    k += 1;
                }
            }
            // The input of a phi is used when the phi is.
            for (n, a) in (m.blocks[e.to as usize].phis.0..).zip(edge_args(m, e)) {
                if a.is_v() {
                    let v = a.v();
                    if self.stamp[v] != tag {
                        self.stamp[v] = tag;
                        self.acc[v] = (0.0, 0.0);
                        list.push((0.0, v as u32));
                    }
                    let d = if back { self.at_header(e.to, m.phis[n as usize].v() as u32) } else { self.through(e.to, self.phi_dist[n as usize].min(FAR)) };
                    self.acc[v].0 += e.prob * d;
                    self.acc[v].1 += e.prob;
                }
            }
        }
        for &(_, v) in &list {
            let (d, p) = self.acc[v as usize];
            self.cur[v as usize] = (len as f32 + d + (1.0 - p).max(0.0) * FAR).min(FAR) as u32;
        }
        self.cand = list;
        // Whatever has no stamp is dead at the end.
        let get = |s: &mut Spill, r: R| -> u32 {
            if !r.is_v() {
                return DEAD;
            }
            if s.stamp[r.v()] != tag { DEAD } else { s.cur[r.v()] }
        };
        let set = |s: &mut Spill, r: R, t: u32| {
            if r.is_v() {
                s.stamp[r.v()] = tag;
                s.cur[r.v()] = t;
            }
        };
        for n in (bl.first..bl.end).rev() {
            let i = &m.insts[n as usize];
            let t = n - bl.first;
            if i.op == O::PCOPY {
                let at = i.disp as usize;
                let end = at + 2 * i.imm as usize;
                for k in at..end {
                    self.next_pair[k] = get(self, R(m.extra[k]));
                }
                for k in (at + 1..end).step_by(2) {
                    set(self, R(m.extra[k]), t);
                }
                continue;
            }
            let r = [i.d, i.a, i.b, i.base, i.idx];
            let mut nx = [DEAD; 5];
            for k in 0..5 {
                nx[k] = get(self, r[k]);
            }
            self.next[n as usize] = nx;
            for r in &r[1..] {
                set(self, *r, t);
            }
        }
        let mut k = self.dist_at[b] as usize;
        for (w, &x) in l.row(b).iter().enumerate() {
            let mut x = x;
            while x != 0 {
                let v = l.globals[w * 64 + x.trailing_zeros() as usize] as usize;
                x &= x - 1;
                self.dist[k] = if self.stamp[v] == tag && self.cur[v] != DEAD { self.cur[v] as f32 } else { FAR };
                k += 1;
            }
        }
        for p in bl.phis.0..bl.phis.1 {
            let v = m.phis[p as usize].v();
            self.phi_dist[p as usize] =
                if self.stamp[v] == tag && self.cur[v] != DEAD { self.cur[v] as f32 } else { f32::INFINITY };
        }
    }

    /// Distance of a value at the end of a turn: none if the header wants it in a register, for ever if not (or not decided yet).
    fn at_header(&self, h: u32, v: u32) -> f32 {
        if self.kept.of(h as usize).contains(&v) { 0.0 } else { FAR }
    }

    /// Distance `d` from the start of block `b`, seen by who comes from outside: what one turn of a loop has little chance to read, because it is after the loop, all
    /// the turns together read for sure.
    #[inline]
    fn through(&self, b: u32, d: f32) -> f32 {
        let once = self.enter[b as usize];
        if once == 0.0 || self.chosen || !(0.5 * FAR..FAR).contains(&d) { d } else { FAR * (1.0 - ((1.0 - d / FAR) / once).min(0.999)) }
    }

    /// By number of values kept in registers through the loop of header `h`: the share of turns on which one of them loses its
    /// register, `all` values wanting one.
    fn crowds(&mut self, m: &MFunc, l: &Live, h: usize, x: usize, all: usize) -> [f32; 17] {
        let lp = m.blocks[h].lp;
        let first = l.order[h] as usize;
        for &b in l.rpo[first..].iter().rev() {
            let b = b as usize;
            if !inside(m, m.blocks[b].lp, lp) {
                continue;
            }
            let mut r = [0f32; 17];
            let mut total = 0.0;
            for e in m.succs(b) {
                let to = e.to as usize;
                if l.order[to] <= l.order[b] && to != h {
                    // Another turn of a loop inside: only what follows it matters.
                    continue;
                }
                total += e.prob;
                if to != h && inside(m, m.blocks[to].lp, lp) {
                    r.iter_mut().zip(&self.crowd[to]).for_each(|(r, c)| *r += e.prob * c);
                }
            }
            if total > 0.0 {
                r.iter_mut().for_each(|r| *r /= total);
            }
            let fits = (all as i32 + l.room[b][x]).clamp(0, 16) as usize;
            r[fits + 1..].fill(1.0);
            if b != h && m.blocks[b].header {
                // All the turns of a loop inside.
                let turns = 1.0 / self.enter[b].max(1e-6);
                r.iter_mut().filter(|r| **r > 0.0 && **r < 1.0).for_each(|r| *r = 1.0 - (1.0 - *r).powf(turns));
            }
            self.crowd[b] = r;
        }
        self.crowd[h]
    }

    /// Share of the ways to `a` on which it is not the value `p`: phis that only pass it on do not count as changes.
    fn changes(&self, m: &MFunc, p: R, a: R, depth: u32) -> f32 {
        if a == p || a.is_none() {
            return 0.0;
        }
        let (b, k) = if a.is_v() { self.place[a.v()] } else { (NONE, 0) };
        if depth == 0 || b == NONE || m.blocks[b as usize].header {
            return 1.0;
        }
        let (mut all, mut other) = (1e-9, 0.0);
        for &e in m.pred_edges(b as usize) {
            let e = &m.edges[e as usize];
            let f = e.prob * m.blocks[e.from as usize].freq;
            all += f;
            other += f * self.changes(m, p, m.args[(e.args + k) as usize], depth - 1);
        }
        other / all
    }

    /// Chooses what each loop header keeps in registers: a value that few turns use and that many turns would take the register of is
    /// better read from memory where it is used, and written there by the turns that change it.
    fn headers(&mut self, m: &MFunc, l: &Live) {
        std::mem::swap(&mut self.turn, &mut self.dist);
        self.dist.clear();
        self.dist.resize(self.turn.len(), FAR);
        self.phi_turn.clear();
        self.phi_turn.extend_from_slice(&self.phi_dist);
        self.phi_dist.fill(FAR);
        self.crowd.clear();
        self.crowd.resize(m.blocks.len(), [0.0; 17]);
        self.wanted.clear();
        self.wanted.resize(m.loops.len(), (Vec::new(), 0.0));
        self.has.fill(0.0);
        let mut cand = std::mem::take(&mut self.cand);
        for &b in &l.rpo {
            let b = b as usize;
            let bl = &m.blocks[b];
            if !bl.header {
                continue;
            }
            // What the loop around keeps in registers must be there at the end of its turn, read or not: brought back after this loop if it is not kept here.
            let around = m.loops[bl.lp as usize].parent;
            let outer = if around == NONE { (Vec::new(), 0.0) } else { std::mem::take(&mut self.wanted[around as usize]) };
            let once = self.enter[b];
            for &v in &outer.0 {
                self.has[v as usize] = outer.1;
            }
            // (Read after this loop, it comes back there and stays.) And one that has just been made costs a store too, if it leaves its register now.
            let after = |s: &Self, v: u32, d: f32| {
                let used = 1.0 - (d / FAR).min(1.0);
                let made = if m.vregs[v as usize].remat != 0 { 0.0 } else { (m.blocks[l.def_block[v as usize] as usize].freq / (once * bl.freq).max(1e-9)).min(1.0) };
                let more = once * (s.has[v as usize] * (1.0 - (used / once).min(1.0)) + 0.9 * made);
                (used + more).min(1.0)
            };
            let mut keep: Vec<u32> = Vec::new();
            let mut wanted: Vec<u32> = Vec::new();
            for x in 0..2 {
                cand.clear();
                for p in bl.phis.0..bl.phis.1 {
                    let v = m.phis[p as usize].v() as u32;
                    let d = self.phi_turn[p as usize];
                    if class(m, v) == x && d.is_finite() {
                        // Left in memory, it is stored by the turns that change it.
                        let mut change = 0.0;
                        for &e in m.pred_edges(b) {
                            let e = &m.edges[e as usize];
                            if l.order[e.from as usize] >= l.order[b] {
                                let a = m.args[(e.args + self.place[v as usize].1) as usize];
                                change += e.prob * m.blocks[e.from as usize].freq / bl.freq * self.changes(m, R::virt(v), a, 3);
                            }
                        }
                        let (used, change) = (1.0 - (d / FAR).min(1.0), change.min(1.0));
                        self.acc[v as usize] = (used, change);
                        cand.push((-used, v));
                    }
                }
                let mut n = self.dist_at[b] as usize;
                for (w, &bits) in l.row(b).iter().enumerate() {
                    let mut bits = bits;
                    while bits != 0 {
                        let v = l.globals[w * 64 + bits.trailing_zeros() as usize];
                        bits &= bits - 1;
                        if class(m, v) == x {
                            let used = after(self, v, self.turn[n]);
                            self.acc[v as usize] = (used, 0.0);
                            cand.push((-used, v));
                        }
                        n += 1;
                    }
                }
                cand.sort_unstable_by(|a, b| a.0.total_cmp(&b.0).then(a.1.cmp(&b.1)));
                let crowd = self.crowds(m, l, b, x, cand.len());
                let most = 16 - count(l.fixed[2 * bl.first as usize], x);
                for (k, &(_, v)) in cand.iter().take(most).enumerate() {
                    // Brought back by the turns that take its register, and stored if it changed, against brought back by those that use
                    // it, and stored by those that change it. When all is equal, one that stays the same gains nothing in a register.
                    let (used, change) = self.acc[v as usize];
                    if used + change < (1.02 - 0.04 * change) * crowd[k + 1] * (1.0 + change) {
                        continue;
                    }
                    keep.push(v);
                    wanted.push(v);
                    if self.place[v as usize].0 == b as u32 {
                        for &e in m.pred_edges(b) {
                            let e = &m.edges[e as usize];
                            let a = m.args[(e.args + self.place[v as usize].1) as usize];
                            if l.order[e.from as usize] >= l.order[b] && a.is_v() && a.v() != v as usize {
                                wanted.push(a.v() as u32);
                            }
                        }
                    }
                }
            }
            for &v in &outer.0 {
                self.has[v as usize] = 0.0;
            }
            if around != NONE {
                self.wanted[around as usize] = outer;
            }
            self.wanted[bl.lp as usize] = (wanted, 1.0 - once);
            self.kept.set(b, keep.into_iter());
        }
        self.cand = cand;
    }

    /// Gives one slot to the values that phis join.
    fn homes(&mut self, m: &MFunc, l: &Live) {
        let nv = m.vregs.len();
        self.home.clear();
        self.home.extend(0..nv as u32);
        // (There, a slot must keep the same value all along.)
        if m.setjmp || m.phis.is_empty() {
            return;
        }
        // The phis each value goes in, and where each phi is.
        let mut at = vec![0u32; nv + 2];
        let mut into: Vec<(u32, u32)> = Vec::new();
        for b in 0..m.blocks.len() {
            for e in m.succs(b) {
                let p0 = m.blocks[e.to as usize].phis.0;
                into.extend((p0..).zip(edge_args(m, e)).filter(|x| x.1.is_v()).map(|(p, a)| (a.v() as u32, m.phis[p as usize].v() as u32)));
            }
        }
        into.sort_unstable();
        into.dedup();
        into.iter().for_each(|x| at[x.0 as usize + 1] += 1);
        for k in 1..nv + 2 {
            at[k] += at[k - 1];
        }
        let mut hot: Vec<(u32, u32)> = Vec::with_capacity(m.phis.len());
        for bl in &m.blocks {
            hot.extend(m.phis[bl.phis.0 as usize..bl.phis.1 as usize].iter().map(|p| (!bl.freq.to_bits(), p.v() as u32)));
        }
        hot.sort_unstable();
        // Points where a member of the family being built is alive.
        let mut busy = vec![0u64; (2 * m.insts.len()).div_ceil(64) + 1];
        let mask = |s: u32, e: u32, w: u32| -> u64 {
            let (a, b) = (s.max(64 * w) - 64 * w, e.min(64 * w + 64) - 64 * w);
            (u64::MAX >> (64 - (b - a))) << a
        };
        let words = |s: u32, e: u32| s / 64..(e - 1) / 64 + 1;
        let mut taken = vec![false; nv];
        let mut family: Vec<u32> = Vec::new();
        for &(_, p) in &hot {
            if taken[p as usize] || m.vregs[p as usize].remat != 0 || l.head[p as usize] == NONE {
                continue;
            }
            family.clear();
            family.push(p);
            taken[p as usize] = true;
            let mut k = 0;
            while k < family.len() {
                let v = family[k] as usize;
                k += 1;
                for r in l.ranges_of(v) {
                    words(r.s, r.e).for_each(|w| busy[w as usize] |= mask(r.s, r.e, w));
                }
                let mut join = |o: usize, family: &mut Vec<u32>| {
                    let (a, b) = (&m.vregs[o], &m.vregs[p as usize]);
                    if taken[o] || (a.xmm, a.size, a.remat) != (b.xmm, b.size, 0) || l.head[o] == NONE {
                        return;
                    }
                    if l.ranges_of(o).any(|r| words(r.s, r.e).any(|w| busy[w as usize] & mask(r.s, r.e, w) != 0)) {
                        return;
                    }
                    taken[o] = true;
                    self.home[o] = p;
                    for r in l.ranges_of(o) {
                        words(r.s, r.e).for_each(|w| busy[w as usize] |= mask(r.s, r.e, w));
                    }
                    family.push(o as u32);
                };
                for &(_, o) in &into[at[v] as usize..at[v + 1] as usize] {
                    join(o as usize, &mut family);
                }
                let (b, n) = self.place[v];
                if b != NONE {
                    for &e in m.pred_edges(b as usize) {
                        let a = m.args[(m.edges[e as usize].args + n) as usize];
                        if a.is_v() {
                            join(a.v(), &mut family);
                        }
                    }
                }
            }
            for &v in &family {
                for r in l.ranges_of(v as usize) {
                    words(r.s, r.e).for_each(|w| busy[w as usize] = 0);
                }
            }
        }
    }
    /// Is the slot of `v` up to date wherever `v` is alive?
    pub fn stored(&self, v: usize) -> bool {
        self.mem_phi[v] || self.in_slot[v] && !self.lazy[v]
    }

    /// Phis in a register whose slot is also read: their inputs are often in it already, so only the edges that bring something else
    /// write it, if that is the cheapest.
    fn both_ways(&mut self, m: &MFunc) {
        self.both.clear();
        self.both.resize(m.vregs.len(), false);
        let phis = |b: usize| m.phis[m.blocks[b].phis.0 as usize..m.blocks[b].phis.1 as usize].iter().map(|p| p.v());
        let mut some = false;
        for b in 0..m.blocks.len() {
            for p in phis(b) {
                self.both[p] = self.in_slot[p] && !self.mem_phi[p];
                some |= self.both[p];
            }
        }
        // All of them to start with, less those that turn out to cost more: each one that leaves can take others with it.
        while some {
            some = false;
            for (b, bl) in m.blocks.iter().enumerate() {
                for (k, p) in phis(b).enumerate() {
                    if !self.both[p] {
                        continue;
                    }
                    let mut cost = 0.0;
                    for &e in m.pred_edges(b) {
                        let e = &m.edges[e as usize];
                        let a = m.args[e.args as usize + k];
                        let there = a.is_v() && self.home[a.v()] == self.home[p] && (self.both[a.v()] || self.stored(a.v()));
                        if a.is_some() && !there {
                            // (An edge that needs a block of its own costs a jump too.)
                            let alone = if m.succs(e.from as usize).len() > 1 { 1.3 } else { 1.0 };
                            cost += alone * e.prob * m.blocks[e.from as usize].freq;
                        }
                    }
                    if cost > 0.9 * bl.freq.min(self.evict_cost[p]) {
                        self.both[p] = false;
                        some = true;
                    }
                }
            }
        }
        for b in 0..m.blocks.len() {
            for p in phis(b) {
                self.lazy[p] &= !self.both[p];
            }
        }
    }

    /// Values in registers at the start of a block, given what its predecessors leave. True if a loop header keeps less than planned.
    fn choose_entry(&mut self, m: &MFunc, l: &Live, b: usize) -> bool {
        let mut less = false;
        let bl = &m.blocks[b];
        // What the predecessors already walked have, by frequency: values that go through, then inputs of the phis (and those of
        // them that memory has not).
        let mut total = 0.0;
        let (p0, p1) = bl.phis;
        self.phi_has.clear();
        self.phi_has.resize((p1 - p0) as usize, (0.0, 0.0));
        for &n in m.pred_edges(b) {
            let e = &m.edges[n as usize];
            if l.order[e.from as usize] >= l.order[b] {
                continue;
            }
            let f = (e.prob * m.blocks[e.from as usize].freq).max(1e-9);
            total += f;
            self.step += 1;
            for i in self.exit.at[e.from as usize].0..self.exit.at[e.from as usize].1 {
                let v = self.exit.all[i as usize] as usize;
                self.has[v] += f;
                self.here[v] = self.step;
            }
            for ((h, a), p) in self.phi_has.iter_mut().zip(edge_args(m, e)).zip(&m.phis[p0 as usize..p1 as usize]) {
                if !a.is_v() || m.vregs[a.v()].remat != 0 {
                    h.0 += f;
                } else if self.here[a.v()] == self.step {
                    h.0 += f;
                    h.1 += if self.mem_phi[a.v()] && self.home[a.v()] == self.home[p.v()] { 0.0 } else { f };
                }
            }
        }
        // Chances that a value is read before its register goes to another one.
        let used = |d: f32| 1.0 - (d / FAR).min(1.0);
        let mut chosen: [Vec<u32>; 2] = [Vec::new(), Vec::new()];
        if bl.header {
            for &v in self.kept.of(b) {
                chosen[class(m, v)].push(v);
            }
            // Not in a register before, and hardly read more often in there than it would be brought back on the way in: it stays where it is.
            let few = 1.5 * self.enter[b];
            let mut n = self.dist_at[b] as usize;
            for (w, &bits) in l.row(b).iter().enumerate() {
                let mut bits = bits;
                while bits != 0 {
                    let v = l.globals[w * 64 + bits.trailing_zeros() as usize];
                    bits &= bits - 1;
                    if 1.0 - self.turn[n] / FAR < few && self.has[v as usize] < 0.5 * total {
                        let c = &mut chosen[class(m, v)];
                        let n = c.len();
                        c.retain(|&c| c != v);
                        less |= c.len() != n;
                    }
                    n += 1;
                }
            }
        } else {
            let mut cand = std::mem::take(&mut self.cand);
            for x in 0..2 {
                cand.clear();
                // Phis first: they are defined here.
                for (p, h) in (p0..p1).zip(&self.phi_has) {
                    let v = m.phis[p as usize].v() as u32;
                    let d = self.phi_dist[p as usize];
                    // In a register, some paths have to bring it back, and it will be stored later if nothing reads it first; in memory,
                    // some paths have to store it, and it will be brought back later if something does.
                    let (share, store) = (h.0 / total, h.1 / total);
                    let worth = d.is_finite() && 1.0 - share + 1.0 - used(d) <= store + used(d) + 0.001;
                    if class(m, v) == x && worth {
                        cand.push((d, v));
                    }
                }
                let mut n = self.dist_at[b] as usize;
                for (w, &bits) in l.row(b).iter().enumerate() {
                    let mut bits = bits;
                    while bits != 0 {
                        let v = l.globals[w * 64 + bits.trailing_zeros() as usize];
                        bits &= bits - 1;
                        let d = self.dist[n];
                        n += 1;
                        if class(m, v) == x && self.has[v as usize] > 0.0 {
                            let share = self.has[v as usize] / total;
                            // (Its slot, if it needs one, is written once for all.)
                            if share >= 0.999 || 1.0 - share < 0.95 * used(d) {
                                cand.push((d, v));
                            }
                        }
                    }
                }
                cand.sort_unstable_by(|a, b| a.0.total_cmp(&b.0).then(a.1.cmp(&b.1)));
                let most = 16 - count(l.fixed[2 * bl.first as usize], x);
                chosen[x].extend(cand.iter().take(most).map(|c| c.1));
            }
            self.cand = cand;
        }
        for &e in m.pred_edges(b) {
            let from = m.edges[e as usize].from as usize;
            for i in self.exit.at[from].0..self.exit.at[from].1 {
                self.has[self.exit.all[i as usize] as usize] = 0.0;
            }
        }
        for x in 0..2 {
            for v in self.w[x].drain(..) {
                self.inw[v as usize] = false;
            }
            for &v in &chosen[x] {
                self.inw[v as usize] = true;
            }
            self.w[x].extend_from_slice(&chosen[x]);
        }
        for p in bl.phis.0..bl.phis.1 {
            let v = m.phis[p as usize].v();
            if self.phi_dist[p as usize].is_finite() && !self.inw[v] {
                self.mem_phi[v] = true;
                self.in_slot[v] = true;
                self.clean[v] = b as u32;
            }
        }
        less
    }

    /// Drops the value of class `x` needed last, not one of `pinned`.
    fn evict(&mut self, m: &MFunc, x: usize, pinned: &[u32], at: u32, b: usize) -> Result<(), String> {
        let mut best = (0u64, usize::MAX);
        for (k, &v) in self.w[x].iter().enumerate() {
            if pinned.contains(&v) {
                continue;
            }
            // A value that can be computed again costs no store.
            let score = (self.cur[v as usize] as u64) << (m.vregs[v as usize].remat != 0) as u32;
            if best.1 == usize::MAX || score > best.0 {
                best = (score, k);
            }
        }
        if best.1 == usize::MAX {
            return Err("register allocation: an instruction needs too many registers".into());
        }
        let v = self.w[x].swap_remove(best.1);
        self.inw[v as usize] = false;
        if self.cur[v as usize] != DEAD {
            // Stored as soon as it is no longer used: the register is free that much earlier.
            let at = self.touched[v as usize].clamp(m.blocks[b].first, at);
            self.note_evict(m, v, at, false, m.blocks[b].freq, b);
        }
        Ok(())
    }
    fn note_evict(&mut self, m: &MFunc, v: u32, at: u32, edge: bool, freq: f32, b: usize) {
        if m.vregs[v as usize].remat == 0 && self.clean[v as usize] != b as u32 {
            self.evicts.push(Evict { v, at, edge });
            self.evict_cost[v as usize] += freq;
        }
    }

    /// `n = v + x` where v is in memory, and n is only wanted later, in the same place (a counter that has no register): one instruction on memory. It
    /// names n in `b`, for the checker.
    fn in_place(&mut self, m: &MFunc, i: &MInst, next: u32, len: u32) -> Option<MInst> {
        let op = match i.op {
            O::ADD => O::ADDM,
            O::SUB => O::SUBM,
            O::AND => O::ANDM,
            O::OR => O::ORM,
            O::XOR => O::XORM,
            O::SHL if i.has(MFl::IMM) => O::SHLM,
            O::SHR if i.has(MFl::IMM) => O::SHRM,
            O::SAR if i.has(MFl::IMM) => O::SARM,
            _ => return None,
        };
        if i.has(MFl::MEM) || !i.d.is_v() || next == DEAD || next < len || (next as f32) < 0.3 * FAR {
            return None;
        }
        let n = i.d.v();
        // Out of a register, in the slot that n will have. (They are then never alive together.)
        let there = |s: &Self, r: R| r.is_v() && !s.inw[r.v()] && s.home[r.v()] == s.home[n] && m.vregs[r.v()].remat == 0;
        let (v, x) = if there(self, i.a) {
            (i.a, i.b)
        } else if i.op.flags().has(OFl::COMM) && there(self, i.b) {
            (i.b, i.a)
        } else {
            return None;
        };
        let whole = if i.size() == Size::Q { 3 } else { 2 };
        if i.size() < Size::D || m.vregs[n].size != whole || m.vregs[v.v()].size != whole || m.vregs[n].remat != 0 {
            return None;
        }
        let mut j = MInst::new(op, i.size()).mem(Addr::base(R::SLOT, v.v() as i32));
        if i.has(MFl::FLAGS) {
            j = j.fl(MFl::FLAGS);
        }
        if i.has(MFl::IMM) {
            j = j.i(i.imm);
        } else if x.is_v() && x != v && self.inw[x.v()] {
            j = j.a(x);
        } else {
            return None;
        }
        j.b = R::slot_of(n);
        self.in_slot[v.v()] = true;
        self.in_slot[n] = true;
        self.made[n] = true;
        Some(j)
    }

    fn walk(&mut self, m: &mut MFunc, l: &Live, b: usize) -> Result<(), String> {
        let bl = m.blocks[b];
        // Distances on entry.
        let mut n = self.dist_at[b] as usize;
        for (w, &bits) in l.row(b).iter().enumerate() {
            let mut bits = bits;
            while bits != 0 {
                self.cur[l.globals[w * 64 + bits.trailing_zeros() as usize] as usize] = self.dist[n] as u32;
                bits &= bits - 1;
                n += 1;
            }
        }
        for p in bl.phis.0..bl.phis.1 {
            let d = self.phi_dist[p as usize];
            self.cur[m.phis[p as usize].v()] = if d.is_finite() { d as u32 } else { DEAD };
        }
        let mut uses: Vec<(u32, u32)> = Vec::with_capacity(8);
        let mut pinned: Vec<u32> = Vec::with_capacity(8);
        let mut need: Vec<u32> = Vec::new();
        for n in bl.first..bl.end {
            let mut i = m.insts[n as usize];
            let (f0, f1) = (l.fixed[2 * n as usize], l.fixed[2 * n as usize + 1]);
            let mut nx = self.next[n as usize];
            uses.clear();
            need.clear();
            if i.op == O::PCOPY {
                for k in (i.disp as usize + 1..i.disp as usize + 2 * i.imm as usize).step_by(2) {
                    let r = R(m.extra[k]);
                    if !r.is_v() {
                        continue;
                    }
                    if self.inw[r.v()] {
                        uses.push((r.v() as u32, self.next_pair[k]));
                    } else {
                        // Straight from memory.
                        let rem = m.vregs[r.v()].remat;
                        m.extra[k] = if rem != 0 { R::remat(rem - 1).0 } else { R::slot_of(r.v()).0 };
                        self.in_slot[r.v()] |= rem == 0;
                    }
                }
            } else {
                if let Some(j) = self.in_place(m, &i, nx[0], bl.end - bl.first) {
                    i = j;
                    // (The register operand, if there is one, was either.)
                    let old = std::mem::replace(&mut m.insts[n as usize], i);
                    nx = [DEAD, if i.a.is_v() { nx[if old.a == i.a { 1 } else { 2 }] } else { DEAD }, DEAD, DEAD, DEAD];
                }
                // An operand that is not in a register may be read from memory by the instruction itself: worth it when it is not
                // needed again before anything kept, or probably not before it loses that register.
                for k in 1..5 {
                    let r = [i.d, i.a, i.b, i.base, i.idx][k];
                    if !r.is_v() || self.inw[r.v()] {
                        continue;
                    }
                    let x = class(m, r.v() as u32);
                    let full = self.w[x].len() >= 16 - count(f0, x);
                    let far = nx[k] == DEAD || nx[k] as f32 > 0.3 * FAR || full && self.w[x].iter().all(|&o| self.cur[o as usize] <= nx[k]);
                    if far && let Some(swapped) = fold(m, &mut i, k, r) {
                        self.in_slot[r.v()] |= m.vregs[r.v()].remat == 0;
                        m.insts[n as usize] = i;
                        if swapped {
                            nx.swap(1, 2);
                        }
                        break;
                    }
                }
                for k in 1..5 {
                    let r = [i.d, i.a, i.b, i.base, i.idx][k];
                    if r.is_v() {
                        let v = r.v() as u32;
                        if !self.inw[r.v()] && !need.contains(&v) {
                            need.push(v);
                        }
                        uses.push((v, nx[k]));
                    }
                }
            }
            pinned.clear();
            pinned.extend(uses.iter().map(|u| u.0));
            // Room for what must be brought back.
            for x in 0..2 {
                let more = need.iter().filter(|&&v| class(m, v) == x).count();
                while self.w[x].len() + more > 16 - count(f0, x) {
                    self.evict(m, x, &pinned, n, b)?;
                }
            }
            for &v in &need {
                self.edits.push(Edit { at: n, kind: 3, v });
                self.in_slot[v as usize] |= m.vregs[v as usize].remat == 0;
                self.clean[v as usize] = b as u32;
                self.inw[v as usize] = true;
                self.w[class(m, v)].push(v);
            }
            // Those read for the last time leave, but operands that must stay clear of the result count until after it.
            let (late_b, late_m) = i.late(m.vex);
            let mut late = [0usize; 2];
            for u in 0..uses.len() {
                let (v, t) = uses[u];
                self.cur[v as usize] = t;
                self.touched[v as usize] = n;
                if t == DEAD && self.inw[v as usize] {
                    let x = class(m, v);
                    self.inw[v as usize] = false;
                    let k = self.w[x].iter().position(|&o| o == v).unwrap();
                    self.w[x].swap_remove(k);
                    let r = R::virt(v);
                    late[x] += (late_b && i.b == r || late_m && (i.base == r || i.idx == r)) as usize;
                }
            }
            let mut defs = [0usize; 2];
            each_def(m, &i, |r| defs[class(m, r.v() as u32)] += 1);
            for x in 0..2 {
                let through = 16 - count(f0 | f1, x);
                let after = 16 - count(f1, x);
                let max = through.saturating_sub(late[x]).min(after.saturating_sub(late[x] + defs[x]));
                if late[x] + defs[x] > after {
                    return Err("register allocation: an instruction needs too many registers".into());
                }
                while self.w[x].len() > max {
                    self.evict(m, x, &[], n, b)?;
                }
            }
            let def = |s: &mut Spill, r: R, t: u32| {
                if r.is_v() && t != DEAD {
                    s.cur[r.v()] = t;
                    s.touched[r.v()] = n + 1;
                    s.inw[r.v()] = true;
                    s.w[class(m, r.v() as u32)].push(r.v() as u32);
                }
            };
            if i.op == O::PCOPY {
                for k in (i.disp as usize..i.disp as usize + 2 * i.imm as usize).step_by(2) {
                    def(self, R(m.extra[k]), self.next_pair[k]);
                }
            } else {
                def(self, i.d, nx[0]);
            }
        }
        // What is still needed after the block.
        let w: Vec<u32> = self.w.iter().flatten().copied().filter(|&v| self.cur[v as usize] != DEAD).collect();
        self.exit.set(b, w.into_iter());
        Ok(())
    }

    /// Everything: fills `entry` and `exit`, rewrites the instructions with stores and reloads.
    pub fn run(&mut self, m: &mut MFunc, l: &Live) -> Result<(), String> {
        self.begin(m, l);
        // Distances: within one turn of each loop, which tells what its header keeps, then for good.
        self.chosen = false;
        self.enter.clear();
        self.enter.resize(m.blocks.len(), 0.0);
        let rounds = if m.loops.is_empty() { 1 } else { 2 };
        if rounds == 2 {
            for (b, bl) in m.blocks.iter().enumerate().filter(|b| b.1.header && l.order[b.0] != NONE) {
                let from = m.pred_edges(b).iter().map(|&e| &m.edges[e as usize]).filter(|e| l.order[e.from as usize] < l.order[b]);
                self.enter[b] = (from.map(|e| e.prob * m.blocks[e.from as usize].freq).sum::<f32>() / bl.freq.max(1e-9)).clamp(1e-6, 1.0);
            }
        }
        for r in 0..rounds {
            if r > 0 {
                self.headers(m, l);
                self.chosen = true;
            }
            for &b in l.rpo.iter().rev() {
                self.scan(m, l, b as usize);
            }
        }
        self.homes(m, l);
        for &b in &l.rpo {
            let b = b as usize;
            if self.choose_entry(m, l, b) {
                // What comes back from the end of each turn is not what it was: the distances inside change.
                let kept = self.w.concat();
                self.kept.set(b, kept.into_iter());
                for &c in l.rpo[l.order[b] as usize + 1..].iter().rev() {
                    if inside(m, m.blocks[c as usize].lp, m.blocks[b].lp) {
                        self.scan(m, l, c as usize);
                    }
                }
            }
            let w: Vec<u32> = self.w.iter().flatten().copied().collect();
            self.entry.set(b, w.into_iter());
            self.walk(m, l, b)?;
        }
        self.edges(m, l);
        self.rewrite(m, l);
        self.active = true;
        Ok(())
    }

    /// What each edge must bring back or save.
    fn edges(&mut self, m: &MFunc, l: &Live) {
        self.stamp.fill(NONE);
        for (n, e) in m.edges.iter().enumerate() {
            let (from, to) = (e.from as usize, e.to as usize);
            if l.order[from] == NONE {
                continue;
            }
            for &v in self.exit.of(from) {
                self.stamp[v as usize] = 2 * n as u32;
            }
            for a in edge_args(m, e) {
                if a.is_v() && self.stamp[a.v()] != 2 * n as u32 && m.vregs[a.v()].remat == 0 {
                    self.in_slot[a.v()] = true;
                }
            }
            for k in self.entry.at[to].0..self.entry.at[to].1 {
                let v = self.entry.all[k as usize] as usize;
                // (Phis are not live in: they come from the arguments.)
                if self.stamp[v] != 2 * n as u32 && l.def_block[v] != to as u32 && m.vregs[v].remat == 0 {
                    self.in_slot[v] = true;
                }
                self.stamp[v] = 2 * n as u32 + 1;
            }
            // In a register before, still needed, not in a register after: it must be in its slot.
            for k in self.exit.at[from].0..self.exit.at[from].1 {
                let v = self.exit.all[k as usize];
                if self.stamp[v as usize] == 2 * n as u32 && l.is_live_in(to, v as usize) {
                    let f = e.prob * m.blocks[from].freq;
                    self.note_evict(m, v, n as u32, true, f, from);
                }
            }
        }
    }

    /// Chooses where each value is stored, then inserts stores and reloads.
    fn rewrite(&mut self, m: &mut MFunc, l: &Live) {
        // Where it leaves its register for the first time on each path, when that is colder than its definition.
        self.lazy.clear();
        self.lazy.resize(m.vregs.len(), false);
        for v in 0..m.vregs.len() {
            if self.in_slot[v] && !self.mem_phi[v] && !self.made[v] {
                let def = m.blocks[l.def_block[v] as usize].freq;
                self.lazy[v] = self.evict_cost[v] < 0.9 * def;
            }
        }
        self.both_ways(m);
        for n in 0..self.evicts.len() {
            let e = self.evicts[n];
            if !self.lazy[e.v as usize] || !self.in_slot[e.v as usize] {
                continue;
            }
            if e.edge {
                self.edge_stores.push((e.at, e.v));
            } else {
                self.edits.push(Edit { at: e.at, kind: 2, v: e.v });
            }
        }
        self.edge_stores.sort_unstable();
        // The others right after their definition.
        for bl in &m.blocks {
            for &p in &m.phis[bl.phis.0 as usize..bl.phis.1 as usize] {
                if self.in_slot[p.v()] && !self.lazy[p.v()] && !self.mem_phi[p.v()] && !self.both[p.v()] {
                    self.edits.push(Edit { at: bl.first, kind: 1, v: p.v() as u32 });
                }
            }
        }
        for n in 0..m.insts.len() {
            let i = m.insts[n];
            each_def(m, &i, |r| {
                if self.in_slot[r.v()] && !self.lazy[r.v()] && m.vregs[r.v()].remat == 0 {
                    self.edits.push(Edit { at: n as u32 + 1, kind: 0, v: r.v() as u32 });
                }
            });
        }
        self.edits.sort_by_key(|e| (e.at, e.kind));
        self.out.clear();
        self.out.reserve(m.insts.len() + self.edits.len());
        let mut k = 0;
        for bl in &mut m.blocks {
            let first = self.out.len() as u32;
            for n in bl.first..=bl.end {
                while let Some(e) = self.edits.get(k)
                    && e.at == n
                    // At the end of a block: only what follows its last definition.
                    && (n < bl.end || e.kind == 0)
                {
                    let r = R::virt(e.v);
                    let rem = m.vregs[e.v as usize].remat;
                    self.out.push(if e.kind != 3 {
                        MInst::new(O::SPILL, Size::Q).a(r).mem(Addr::base(R::SLOT, e.v as i32))
                    } else if rem != 0 {
                        m.remat[rem as usize - 1].d(r)
                    } else {
                        MInst::new(O::RELOAD, Size::Q).d(r).mem(Addr::base(R::SLOT, e.v as i32))
                    });
                    k += 1;
                }
                if n < bl.end {
                    self.out.push(m.insts[n as usize]);
                }
            }
            bl.first = first;
            bl.end = self.out.len() as u32;
        }
        debug_assert_eq!(k, self.edits.len());
        std::mem::swap(&mut m.insts, &mut self.out);
    }

    /// Registers that must still hold their value at the end of a block.
    pub fn live_out(&self, m: &MFunc, b: usize, out: &mut Vec<u32>) {
        let exit = self.exit.of(b);
        for (n, e) in (m.blocks[b].succs.0..).zip(m.succs(b)) {
            let to = e.to as usize;
            let stores = self.edge_stores.partition_point(|s| s.0 < n);
            for &v in exit {
                let r = R::virt(v);
                let needed = self.entry.of(to).contains(&v)
                    || edge_args(m, e).contains(&r)
                    || self.edge_stores[stores..].iter().take_while(|s| s.0 == n).any(|s| s.1 == v);
                if needed && !out.contains(&v) {
                    out.push(v);
                }
            }
        }
    }
}

/// Lets an instruction read operand `k` (1: a, 2: b, 3: base) from the slot of `r`, or from the memory it is a copy of. Returns
/// whether `a` and `b` were exchanged first.
fn fold(m: &MFunc, i: &mut MInst, k: usize, r: R) -> Option<bool> {
    let info = m.vregs[r.v()];
    let bytes = 1u32 << info.size;
    let (mem, aligned) = if info.remat != 0 {
        let x = &m.remat[info.remat as usize - 1];
        // Only what is a load of the same width can be read in place.
        let is_load = x.op == O::LD && !info.xmm
            || x.op.is_vec() && x.op.shape() == Shape::V2 && x.has(MFl::MEM) && {
                let v = x.op.vop();
                matches!(v, V::Movaps | V::Movups | V::Movdqa | V::Movss | V::Movsd)
            };
        if !is_load {
            return None;
        }
        (x.addr(), bytes == 16)
    } else {
        (Addr::base(R::SLOT, r.v() as i32), bytes == 16)
    };
    if i.has(MFl::MEM) || i.uses().iter().filter(|&&u| u == r).count() != 1 {
        return None;
    }
    if i.op == O::COPY && k == 1 {
        if info.remat != 0 {
            let d = i.d;
            *i = m.remat[info.remat as usize - 1].d(d);
        } else {
            *i = MInst::new(O::RELOAD, Size::Q).d(i.d).mem(mem);
        }
        return Some(false);
    }
    let comm = i.op.flags().has(OFl::COMM);
    if !i.op.is_vec() {
        if i.size().bytes() > bytes {
            return None;
        }
        let src_is_b = matches!(
            i.op,
            O::ADD | O::OR | O::ADC | O::SBB | O::AND | O::SUB | O::XOR | O::CMP | O::TEST | O::IMUL | O::CMOV | O::ANDN
                | O::MOVZX | O::MOVSX | O::BSF | O::BSR | O::TZCNT | O::LZCNT | O::POPCNT | O::BLSR | O::BLSI | O::BLSMSK
                | O::PDEP | O::PEXT | O::MULW | O::IMULW | O::DIV | O::IDIV
        );
        if k == 2 && src_is_b {
            i.b = R::NONE;
            *i = i.mem(mem);
            return Some(false);
        }
        if k == 1 {
            match i.op {
                O::CMP => i.op = O::CMPM,
                O::CMOV => return None,
                O::IMULI | O::SHLX | O::SHRX | O::SARX | O::RORX | O::BZHI | O::BEXTR => {}
                O::TEST if i.has(MFl::IMM) => {}
                _ if comm && i.b.is_v() => {
                    i.a = i.b;
                    i.b = R::NONE;
                    *i = i.mem(mem);
                    return Some(true);
                }
                _ => return None,
            }
            // The other operand keeps its place, but for a comparison: memory comes first there.
            let swapped = i.op == O::CMPM;
            i.a = if swapped { i.b } else { R::NONE };
            if swapped {
                i.b = R::NONE;
            }
            *i = i.mem(mem);
            return Some(swapped);
        }
        return None;
    }
    let v = i.op.vop();
    let row = v.row();
    let fits = v.mem_bytes(i.has(MFl::Y)) <= bytes && (aligned || v.unaligned_ok(m.vex));
    if !fits || row.flags.has(VFl::RO) || matches!(v, V::Movss | V::Movsd | V::Insertps) {
        return None;
    }
    match i.op.shape() {
        Shape::V3 | Shape::V3I | Shape::V2 | Shape::V2I | Shape::Flags if k == 2 => {
            i.b = R::NONE;
            *i = i.mem(mem);
            Some(false)
        }
        Shape::V3 if k == 1 && comm && i.b.is_v() => {
            i.a = i.b;
            i.b = R::NONE;
            *i = i.mem(mem);
            Some(true)
        }
        Shape::Fma if k == 3 => {
            i.base = R::NONE;
            *i = i.mem(mem);
            Some(false)
        }
        _ => None,
    }
}
