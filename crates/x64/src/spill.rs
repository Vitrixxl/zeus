//! Spilling, before registers are chosen: decides at each point which values sit in a register, so that there are always enough
//! of them. Belady's rule (drop what is needed last) over the whole function, as Braun and Hack do, with distances weighted by
//! branch probabilities: a value only used on a cold path is far away, so the cold path pays for its reloads.
use crate::live::{Live, NONE, each_def, edge_args};
use crate::mir::*;
use zeus_obj::{Size, V, vec::VFl};

const DEAD: u32 = u32::MAX;
/// Distance to a use that is never met.
const FAR: f32 = 1_000_000.0;
/// Values met later than this are not used by the loop they cross, when it has registers to spare...
const NOT_IN_LOOP: f32 = 0.6 * FAR;
/// ... and when it has not: a value that some turns do without is better brought back where it is used than at every turn.
const NOT_EVERY_TURN: f32 = 0.15 * FAR;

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
    /// Phis that only exist in their slot at the start of their block.
    pub mem_phi: Vec<bool>,
    /// Stores to do on edges: (edge, vreg), sorted.
    pub edge_stores: Vec<(u32, u32)>,
    cand: Vec<(f32, u32)>,
    has: Vec<f32>,
    out: Vec<MInst>,
    lazy: Vec<bool>,
    pub active: bool,
    /// Trying: nothing is written into the function.
    dry: bool,
    /// What the ends of the blocks held at the first try.
    tried: Lists,
    kept: Vec<f32>,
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

/// Fills in the free registers of each loop, from those of its blocks.
pub fn loop_room(m: &mut MFunc, l: &Live) {
    // How often each loop is entered.
    let mut enter = vec![0f32; m.loops.len()];
    for (b, bl) in m.blocks.iter().enumerate() {
        if !bl.header {
            continue;
        }
        for &e in m.pred_edges(b) {
            let e = &m.edges[e as usize];
            if !inside(m, m.blocks[e.from as usize].lp, bl.lp) {
                enter[bl.lp as usize] += e.prob * m.blocks[e.from as usize].freq;
            }
        }
    }
    for b in 0..m.blocks.len() {
        let mut k = m.blocks[b].lp;
        while k != NONE {
            if m.blocks[b].freq >= enter[k as usize] {
                let r = &mut m.loops[k as usize].room;
                *r = [r[0].min(l.room[b][0]), r[1].min(l.room[b][1])];
            }
            k = m.loops[k as usize].parent;
        }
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
        self.start(m);
    }

    /// Nothing decided yet.
    fn start(&mut self, m: &MFunc) {
        let nv = m.vregs.len();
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
        self.mem_phi.clear();
        self.mem_phi.resize(nv, false);
        self.edge_stores.clear();
        self.has.clear();
        self.has.resize(nv, 0.0);
        self.kept.clear();
        self.kept.resize(nv, 0.0);
        self.w[0].clear();
        self.w[1].clear();
    }

    /// Distances at the end of a block, then backwards through it.
    fn scan(&mut self, m: &MFunc, l: &Live, b: usize) {
        let bl = &m.blocks[b];
        let len = bl.end - bl.first;
        let tag = b as u32;
        let mut list = std::mem::take(&mut self.cand);
        list.clear();
        for e in m.succs(b) {
            let mut k = self.dist_at[e.to as usize] as usize;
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
                    let a = &mut self.acc[v as usize];
                    a.0 += e.prob * self.dist[k];
                    a.1 += e.prob;
                    k += 1;
                }
            }
            for a in edge_args(m, e) {
                if a.is_v() {
                    let v = a.v();
                    if self.stamp[v] != tag {
                        self.stamp[v] = tag;
                        self.acc[v] = (0.0, 0.0);
                        list.push((0.0, v as u32));
                    }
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

    /// Values in registers at the start of a block, given what its predecessors leave.
    fn choose_entry(&mut self, m: &MFunc, l: &Live, b: usize) {
        let bl = &m.blocks[b];
        let mut cand = std::mem::take(&mut self.cand);
        // What the predecessors already walked have, by frequency.
        let mut total = 0.0;
        for &e in m.pred_edges(b) {
            let e = &m.edges[e as usize];
            if l.order[e.from as usize] >= l.order[b] {
                continue;
            }
            let f = (e.prob * m.blocks[e.from as usize].freq).max(1e-9);
            total += f;
            for i in self.exit.at[e.from as usize].0..self.exit.at[e.from as usize].1 {
                self.has[self.exit.all[i as usize] as usize] += f;
            }
        }
        let k: [usize; 2] = std::array::from_fn(|x| 16 - count(l.fixed[2 * bl.first as usize], x));
        let mut chosen: [Vec<u32>; 2] = [Vec::new(), Vec::new()];
        let again = bl.header && !self.dry && !self.tried.at.is_empty();
        let turns = if again { self.end_of_turn(m, l, b) } else { 0.0 };
        for x in 0..2 {
            cand.clear();
            let tight = bl.header && m.loops[bl.lp as usize].room[x] < 0;
            let used = if tight { NOT_EVERY_TURN } else { NOT_IN_LOOP };
            // Phis first: they are defined here.
            for p in bl.phis.0..bl.phis.1 {
                let v = m.phis[p as usize].v() as u32;
                let d = self.phi_dist[p as usize];
                if class(m, v) == x && d.is_finite() {
                    cand.push((d, v));
                }
            }
            let mut crossing = 0;
            let mut n = self.dist_at[b] as usize;
            for (w, &bits) in l.row(b).iter().enumerate() {
                let mut bits = bits;
                while bits != 0 {
                    let v = l.globals[w * 64 + bits.trailing_zeros() as usize];
                    bits &= bits - 1;
                    let d = self.dist[n];
                    n += 1;
                    if class(m, v) != x {
                        continue;
                    }
                    let has = self.has[v as usize];
                    if bl.header {
                        if d < used {
                            cand.push((d, v));
                        } else {
                            crossing += 1;
                            if has >= 0.5 * total {
                                cand.push((d + FAR, v));
                            }
                        }
                    } else if has >= 0.999 * total || has >= 0.5 * total && d < 0.9 * FAR {
                        cand.push((d, v));
                    }
                }
            }
            if again {
                // To hold it at the start of each turn costs a reload on every turn that ends without it; to leave it in memory, one
                // on every turn that uses it (and for a phi, a store on every turn that computes it).
                cand.retain(|&(d, v)| {
                    let used = 1.0 - (d.min(FAR) / FAR).sqrt();
                    let kept = self.kept[v as usize];
                    let phi = l.def_block[v as usize] == b as u32;
                    if std::env::var_os("ZX_H").is_some() { eprintln!("b{b} f{:.1} v{v} d{:.0} used {:.3} kept {:.3} phi{phi} tight{tight}", bl.freq, d, used, kept/turns); }
                    turns - kept <= used * bl.freq + if phi { kept } else { 0.0 }
                });
            }
            cand.sort_unstable_by(|a, b| a.0.total_cmp(&b.0).then(a.1.cmp(&b.1)));
            let mut keep = k[x];
            if bl.header {
                // Values that cross the loop unused only stay if they never cost a reload in it.
                let allowed = (crossing + m.loops[bl.lp as usize].room[x].min(0)).max(0) as usize;
                let used = cand.iter().take_while(|c| c.0 < FAR).count();
                keep = keep.min(used + allowed);
            }
            chosen[x].extend(cand.iter().take(keep).map(|c| c.1));
        }
        if again {
            self.forget_turn(m, l, b);
        }
        for &e in m.pred_edges(b) {
            let from = m.edges[e as usize].from as usize;
            for i in self.exit.at[from].0..self.exit.at[from].1 {
                self.has[self.exit.all[i as usize] as usize] = 0.0;
            }
        }
        self.cand = cand;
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
    }

    /// How often each value was still in its register when a turn of the loop of header `b` ended, at the first try; returns how
    /// often a turn ends.
    fn end_of_turn(&mut self, m: &MFunc, l: &Live, b: usize) -> f32 {
        let mut turns = 0.0;
        let phis = &m.phis[m.blocks[b].phis.0 as usize..m.blocks[b].phis.1 as usize];
        for &tag in m.pred_edges(b) {
            let e = &m.edges[tag as usize];
            if l.order[e.from as usize] < l.order[b] || l.order[e.from as usize] == NONE {
                continue;
            }
            let f = e.prob * m.blocks[e.from as usize].freq;
            turns += f;
            for i in self.tried.at[e.from as usize].0..self.tried.at[e.from as usize].1 {
                let v = self.tried.all[i as usize] as usize;
                self.kept[v] += f;
                self.stamp[v] = tag;
            }
            for (p, a) in phis.iter().zip(edge_args(m, e)) {
                if !a.is_v() || self.stamp[a.v()] == tag || m.vregs[a.v()].remat != 0 {
                    self.kept[p.v()] += f;
                }
            }
        }
        turns
    }
    fn forget_turn(&mut self, m: &MFunc, l: &Live, b: usize) {
        for p in &m.phis[m.blocks[b].phis.0 as usize..m.blocks[b].phis.1 as usize] {
            self.kept[p.v()] = 0.0;
        }
        for &e in m.pred_edges(b) {
            let from = m.edges[e as usize].from as usize;
            if l.order[from] != NONE {
                for i in self.tried.at[from].0..self.tried.at[from].1 {
                    self.kept[self.tried.all[i as usize] as usize] = 0.0;
                }
            }
        }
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
                        if !self.dry {
                            m.extra[k] = if rem != 0 { R::remat(rem - 1).0 } else { R::slot_of(r.v()).0 };
                        }
                        self.in_slot[r.v()] |= rem == 0;
                    }
                }
            } else {
                // An operand that is not in a register may be read from memory by the instruction itself: worth it when it is not
                // needed again before anything kept.
                for k in 1..5 {
                    let r = [i.d, i.a, i.b, i.base, i.idx][k];
                    if !r.is_v() || self.inw[r.v()] {
                        continue;
                    }
                    let x = class(m, r.v() as u32);
                    let full = self.w[x].len() >= 16 - count(f0, x);
                    let far = nx[k] == DEAD || full && self.w[x].iter().all(|&o| self.cur[o as usize] <= nx[k]);
                    if far && let Some(swapped) = fold(m, &mut i, k, r) {
                        self.in_slot[r.v()] |= m.vregs[r.v()].remat == 0;
                        if !self.dry {
                            m.insts[n as usize] = i;
                        }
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
        // Distances: a second round sees what the first one found around the loops.
        let rounds = if m.loops.is_empty() { 1 } else { 2 };
        for r in 0..rounds {
            if r > 0 {
                self.stamp.fill(NONE);
            }
            for &b in l.rpo.iter().rev() {
                self.scan(m, l, b as usize);
            }
        }
        // With loops, a first try says what their turns end with.
        self.tried.at.clear();
        if !m.loops.is_empty() {
            self.dry = true;
            self.turn(m, l)?;
            self.dry = false;
            std::mem::swap(&mut self.tried, &mut self.exit);
            self.start(m);
        }
        self.turn(m, l)?;
        self.edges(m, l);
        self.rewrite(m, l);
        self.active = true;
        Ok(())
    }

    fn turn(&mut self, m: &mut MFunc, l: &Live) -> Result<(), String> {
        self.stamp.fill(NONE);
        for &b in &l.rpo {
            let b = b as usize;
            self.choose_entry(m, l, b);
            let w: Vec<u32> = self.w.iter().flatten().copied().collect();
            self.entry.set(b, w.into_iter());
            self.walk(m, l, b)?;
        }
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
            if self.in_slot[v] && !self.mem_phi[v] {
                let def = m.blocks[l.def_block[v] as usize].freq;
                self.lazy[v] = self.evict_cost[v] < 0.9 * def;
            }
        }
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
                if self.in_slot[p.v()] && !self.lazy[p.v()] && !self.mem_phi[p.v()] {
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
