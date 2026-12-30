//! Chooses registers. The spiller made sure there are enough of them at every point, so what is at stake here is only copies.
//!
//! `occ` has one word per point with the registers taken there: the registers free over a whole live range are the complement of
//! an OR, and all of it costs a few cycles per instruction since no more than 32 values overlap. Values that cross hot blocks go
//! first, each one preferring the registers that save copies with its phis, two-address operands and fixed registers. One that
//! finds no register for its whole life is cut in pieces, at the coldest places that work.
use crate::live::{Live, NONE, each_def, edge_args};
use crate::mir::*;

/// Location of a value without any.
pub const NOWHERE: u8 = 255;
/// See `pieces`.
pub const SPLIT: u8 = 254;
/// In its spill slot (pieces only).
pub const SLOT: u8 = 253;

#[derive(Copy, Clone, Debug)]
pub struct Piece {
    pub s: u32,
    pub e: u32,
    pub reg: u8,
}

/// Two registers that would save a copy by being the same.
#[derive(Copy, Clone)]
struct Link {
    v: u32,
    /// The other one, virtual or physical, what the copy costs, and where both are read or written: `v` and the other one.
    o: R,
    w: f32,
    at: u32,
    there: u32,
}

struct Chunk {
    s: u32,
    e: u32,
    mask: Mask,
    freq: f32,
    block: u32,
}

#[derive(Default)]
pub struct Color {
    pub occ: Vec<Mask>,
    /// By vreg: register, NOWHERE or SPLIT.
    pub loc: Vec<u8>,
    pub pieces: Vec<Piece>,
    /// By vreg: range in `pieces`.
    piece_at: Vec<(u32, u32)>,
    /// Vregs cut in pieces.
    pub split: Vec<u32>,
    pairs: Vec<Link>,
    aff_at: Vec<u32>,
    aff: Vec<Link>,
    /// Weight of the strongest link of each vreg.
    strongest: Vec<f32>,
    /// Fixed register each vreg would like, by itself or through the values it is linked to.
    wish: Vec<(u8, f32)>,
    order: Vec<(u32, u32, u32)>,
    grow: Vec<u32>,
    chunks: Vec<Chunk>,
    urgent: Vec<u32>,
    stuck: u32,
    /// Registers that must be saved on entry, in use so far.
    pub saved: Mask,
    /// What the function must give back.
    kept: Mask,
    saved_cost: f32,
}

/// Preference among equals: cheap encodings first, then the registers instructions ask for the least.
const ORDER: [u8; 16] = [0, 1, 2, 9, 15, 11, 3, 4, 5, 6, 7, 8, 12, 13, 10, 14];

#[inline]
fn class_mask(m: &MFunc, v: usize) -> Mask {
    if m.vregs[v].xmm { XMMS } else { GPRS }
}

impl Color {
    fn used(&self, l: &Live, v: usize) -> Mask {
        let mut h = l.head[v];
        let mut x = 0;
        while h != NONE {
            let r = &l.ranges[h as usize];
            x = self.occ[r.s as usize..r.e as usize].iter().fold(x, |a, b| a | b);
            h = r.next;
        }
        x
    }
    #[inline]
    fn free(&self, m: &MFunc, l: &Live, v: usize) -> Mask {
        !self.used(l, v) & class_mask(m, v)
    }
    fn take(&mut self, l: &Live, v: usize, reg: u8) {
        let mut h = l.head[v];
        while h != NONE {
            let r = &l.ranges[h as usize];
            self.occ[r.s as usize..r.e as usize].iter_mut().for_each(|o| *o |= 1 << reg);
            h = r.next;
        }
        self.loc[v] = reg;
        self.saved |= 1 << reg & self.kept;
    }

    fn affinities(&mut self, m: &MFunc, l: &Live) {
        let nv = m.vregs.len();
        self.pairs.clear();
        let mut pairs = std::mem::take(&mut self.pairs);
        let mut link = |a: R, at: u32, b: R, there: u32, w: f32| {
            if a.is_v() && (b.is_v() || b.is_p()) {
                pairs.push(Link { v: a.v() as u32, o: b, w, at, there });
            }
            if b.is_v() && (a.is_v() || a.is_p()) {
                pairs.push(Link { v: b.v() as u32, o: a, w, at: there, there: at });
            }
        };
        for (b, bl) in m.blocks.iter().enumerate() {
            for e in m.succs(b) {
                let to = &m.blocks[e.to as usize];
                for (&p, &a) in m.phis[to.phis.0 as usize..to.phis.1 as usize].iter().zip(edge_args(m, e)) {
                    if p != a {
                        link(p, 2 * to.first, a, 2 * bl.end - 1, bl.freq * e.prob);
                    }
                }
                // before = now; now = next: with `next` where `before` goes, that would be a swap.
                let phis = &m.phis[to.phis.0 as usize..to.phis.1 as usize];
                for (&before, &now) in phis.iter().zip(edge_args(m, e)) {
                    if before != now
                        && now.is_v()
                        && l.def_block[now.v()] == e.to
                        && let Some(k) = phis.iter().position(|&p| p == now)
                        && let next = edge_args(m, e)[k]
                        && next != now
                        && next != before
                    {
                        link(before, 2 * to.first, next, 2 * bl.end - 1, -bl.freq * e.prob);
                    }
                }
            }
            for n in bl.first..bl.end {
                let i = &m.insts[n as usize];
                let mut link = |d: R, a: R, w: f32| link(d, 2 * n + 1, a, 2 * n, w);
                if i.op == O::PCOPY {
                    for p in m.pairs(i).chunks_exact(2) {
                        link(R(p[0]), R(p[1]), bl.freq);
                    }
                } else if i.op == O::COPY {
                    link(i.d, i.a, bl.freq);
                } else if i.op == O::LEA && i.idx.is_none() {
                    link(i.d, i.base, 0.3 * bl.freq);
                } else if i.tied(m.vex) {
                    let w = if i.lea_able() { 0.3 * bl.freq } else { bl.freq };
                    if i.b.is_v() && i.op.flags().has(OFl::COMM) {
                        // Either operand will do, if it ends here: losing one costs nothing as long as the other is free.
                        let short = |r: R| {
                            r.is_v() && l.head[r.v()] != NONE && {
                                let x = l.ranges[l.head[r.v()] as usize];
                                x.next == NONE && x.s > 2 * bl.first && x.e < 2 * bl.end
                            }
                        };
                        let ends = |r: R| !r.is_v() || l.ranges_of(r.v()).any(|x| x.e == 2 * n + 1);
                        let (a, b) = match (ends(i.a), ends(i.b)) {
                            // The one made for this, in this block, has nothing else to agree with.
                            (true, true) => match (short(i.a), short(i.b)) {
                                (true, false) => (0.6, 0.15),
                                (false, true) => (0.15, 0.6),
                                _ => (0.4, 0.35),
                            },
                            (false, true) => (0.1, 1.0),
                            _ => (1.0, 0.1),
                        };
                        link(i.d, i.a, a * w);
                        link(i.d, i.b, b * w);
                    } else {
                        link(i.d, i.a, w);
                    }
                    if i.op.is_vec() && i.op.shape() == Shape::Fma {
                        link(i.d, i.b, 0.9 * w);
                        link(i.d, i.base, 0.9 * w);
                    }
                }
            }
        }
        self.aff_at.clear();
        self.aff_at.resize(nv + 2, 0);
        self.strongest.clear();
        self.strongest.resize(nv, 0.0);
        for p in &pairs {
            self.aff_at[p.v as usize + 2] += 1;
            self.strongest[p.v as usize] = self.strongest[p.v as usize].max(p.w);
        }
        for i in 2..nv + 2 {
            self.aff_at[i] += self.aff_at[i - 1];
        }
        self.aff.clear();
        self.aff.resize(pairs.len(), Link { v: 0, o: R::NONE, w: 0.0, at: 0, there: 0 });
        for p in &pairs {
            let at = &mut self.aff_at[p.v as usize + 1];
            self.aff[*at as usize] = *p;
            *at += 1;
        }
        // Wishes travel along the links: a chain of two-address operations that ends in a shift count starts in rcx.
        self.wish.clear();
        self.wish.resize(nv, (NOWHERE, 0.0));
        for p in &pairs {
            if p.o.is_p() && p.w > self.wish[p.v as usize].1 {
                self.wish[p.v as usize] = (p.o.0 as u8, p.w);
            }
        }
        let mut pass = |k: usize| {
            let Link { v: a, o: b, w, .. } = pairs[k];
            if b.is_v() {
                let (r, x) = self.wish[b.v()];
                let x = 0.9 * x.min(w);
                if x > self.wish[a as usize].1 {
                    self.wish[a as usize] = (r, x);
                }
            }
        };
        (0..pairs.len()).rev().for_each(&mut pass);
        (0..pairs.len()).for_each(&mut pass);
        (0..pairs.len()).rev().for_each(&mut pass);
        self.pairs = pairs;
    }

    /// The best register of `free` for `v`, or for the part of its life from `part.0` to `part.1`, cut from the rest, that knows more
    /// (`near`: what each register would save).
    fn choose(&self, m: &MFunc, l: &Live, v: usize, free: Mask, hot: f32, part: Option<(u32, u32)>, near: &[f32; 32]) -> u8 {
        if free.is_power_of_two() {
            return free.trailing_zeros() as u8;
        }
        let mut score = *near;
        let (r, w) = self.wish[v];
        if r < 32 {
            score[r as usize] += 0.5 * w;
        }
        let mut ahead = 0;
        for &Link { o, w, at, there, .. } in &self.aff[self.aff_at[v] as usize..self.aff_at[v + 1] as usize] {
            if part.is_some_and(|(s, e)| at < s || at >= e) {
                continue;
            }
            if o.is_p() {
                score[o.0 as usize] += w;
                continue;
            }
            let u = o.v();
            match if self.loc[u] == SPLIT { self.at(u, there).min(SPLIT) } else { self.loc[u] } {
                SPLIT | SLOT => {}
                NOWHERE => {
                    if ahead == 8 {
                        continue;
                    }
                    ahead += 1;
                    // Not placed yet: prefer a register it could share.
                    let mut f = self.free(m, l, u) & free;
                    if f != free {
                        while f != 0 {
                            score[f.trailing_zeros() as usize] += 0.6 * w;
                            f &= f - 1;
                        }
                    }
                    for &Link { o: p, w: pw, there, .. } in
                        self.aff[self.aff_at[u] as usize..self.aff_at[u + 1] as usize].iter().take(8)
                    {
                        let r = if p.is_p() {
                            p.0 as u8
                        } else if p.v() != v {
                            self.at(p.v(), there)
                        } else {
                            NOWHERE
                        };
                        if r < 32 {
                            score[r as usize] += 0.5 * pw.min(w);
                        }
                    }
                    }
                r => {
                    score[r as usize] += w;
                    }
            }
        }
        let mut best = (f32::NEG_INFINITY, 0);
        let mut f = free;
        while f != 0 {
            let r = f.trailing_zeros() as usize;
            f &= f - 1;
            let mut s = score[r];
            if r < 16 {
                s -= 1e-5 * ORDER[r] as f32 + if r >= 8 { 0.03 * hot } else { 0.0 };
                if 1 << r & self.kept & !self.saved != 0 {
                    s -= self.saved_cost;
                }
            } else {
                s -= 1e-5 * r as f32 + if r >= 24 { 0.01 * hot } else { 0.0 };
                if 1 << r & self.kept & !self.saved != 0 {
                    s -= self.saved_cost;
                }
            }
            if s > best.0 {
                best = (s, r);
            }
        }
        best.1 as u8
    }

    pub fn run(&mut self, m: &MFunc, l: &Live, saved_cost: f32) -> Result<(), String> {
        self.urgent.clear();
        self.affinities(m, l);
        // A value read by an instruction that also overwrites registers can be left without any: it then goes first.
        loop {
            self.stuck = NONE;
            match self.attempt(m, l, saved_cost) {
                Err(_) if self.stuck != NONE && !self.urgent.contains(&self.stuck) && self.urgent.len() < 64 => {
                    self.urgent.push(self.stuck);
                }
                r => return r,
            }
        }
    }

    fn attempt(&mut self, m: &MFunc, l: &Live, saved_cost: f32) -> Result<(), String> {
        let nv = m.vregs.len();
        self.occ.clear();
        self.occ.extend_from_slice(&l.fixed);
        self.loc.clear();
        self.loc.resize(nv, NOWHERE);
        self.pieces.clear();
        self.piece_at.clear();
        self.piece_at.resize(nv, (0, 0));
        self.split.clear();
        self.kept = m.kept;
        self.saved = if m.sjlj { m.kept } else { l.written & m.kept };
        for a in &m.asms {
            self.saved |= (a.uses | a.defs | a.clobbers) & m.kept;
        }
        self.saved_cost = saved_cost;
        for k in (0..self.urgent.len()).rev() {
            let v = self.urgent[k] as usize;
            if self.loc[v] == NOWHERE {
                self.place(m, l, v, 1.0)?;
            }
        }
        // Values with more than one block or a phi first.
        let mut order = std::mem::take(&mut self.order);
        order.clear();
        for (b, bl) in m.blocks.iter().enumerate() {
            for &p in &m.phis[bl.phis.0 as usize..bl.phis.1 as usize] {
                self.enqueue(m, l, b, p.v(), &mut order);
            }
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_def(m, i, |r| self.enqueue(m, l, b, r.v(), &mut order));
                // (Made in its slot: no register holds it here, but one may later.)
                if i.base == R::SLOT
                    && let Some(v) = i.b.as_slot()
                {
                    self.enqueue(m, l, b, v, &mut order);
                }
            }
        }
        // Hottest first, then the longest. The number breaks ties, so that the result never depends on the sort.
        order.sort_unstable_by(|a, b| b.cmp(a));
        order.dedup();
        for &(key, _, v) in &order {
            let v = !v as usize;
            if self.loc[v] == NOWHERE {
                self.place(m, l, v, f32::from_bits(key << 24))?;
            }
        }
        self.order = order;
        // Among those that live inside a block, the ones that end in a fixed register first: the others can go anywhere.
        for bl in &m.blocks {
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                each_def(m, i, |r| {
                    let v = r.v();
                    let (w, weight) = self.wish[v];
                    if self.loc[v] == NOWHERE && w < 32 && weight >= 0.4 * bl.freq && l.head[v] != NONE && self.free(m, l, v) >> w & 1 != 0 {
                        self.take(l, v, w);
                    }
                });
            }
        }
        // Then the rest, in order: optimal by itself.
        for bl in &m.blocks {
            for i in &m.insts[bl.first as usize..bl.end as usize] {
                let mut err = Ok(());
                each_def(m, i, |r| {
                    if self.loc[r.v()] == NOWHERE && err.is_ok() {
                        err = self.place(m, l, r.v(), bl.freq);
                    }
                });
                err?;
            }
        }
        Ok(())
    }

    fn enqueue(&mut self, m: &MFunc, l: &Live, b: usize, v: usize, order: &mut Vec<(u32, u32, u32)>) {
        let h = l.head[v];
        if h == NONE {
            return;
        }
        let r = l.ranges[h as usize];
        let bl = &m.blocks[b];
        if r.next == NONE && r.s > 2 * bl.first && r.e < 2 * bl.end {
            return;
        }
        // The hottest block it crosses.
        let (mut hot, mut len, mut h) = (0f32, 0, h);
        while h != NONE {
            let r = l.ranges[h as usize];
            len += r.e - r.s;
            let mut b = m.blocks.partition_point(|b| 2 * b.end <= r.s);
            while b < m.blocks.len() && 2 * m.blocks[b].first < r.e {
                hot = hot.max(m.blocks[b].freq);
                b += 1;
            }
            h = r.next;
        }
        // Exponent and one more bit: values about as hot go by length.
        order.push((hot.max(1e-20).to_bits() >> 24, len, !(v as u32)));
    }

    /// Gives a register to `v`, then to the values it would be copied to or from.
    fn place(&mut self, m: &MFunc, l: &Live, v: usize, hot: f32) -> Result<(), String> {
        let free = self.free(m, l, v);
        if free == 0 {
            return self.cut(m, l, v, class_mask(m, v));
        }
        // A cold value is not worth a push and a pop on every call of the function: in memory across what overwrites its register.
        let unsaved = self.kept & !self.saved;
        if free & !unsaved == 0 && 4.0 * hot < self.saved_cost && self.urgent.is_empty() {
            if self.cut(m, l, v, class_mask(m, v) & !unsaved).is_ok() {
                return Ok(());
            }
            self.stuck = NONE;
        }
        let reg = self.choose(m, l, v, free, hot, None, &[0.0; 32]);
        self.take(l, v, reg);
        self.spread(m, l, v);
        Ok(())
    }

    /// Gives the values linked to `v` the register it has where they meet, if they can take it for their whole life.
    fn spread(&mut self, m: &MFunc, l: &Live, v: usize) {
        self.grow.clear();
        self.grow.push(v as u32);
        while let Some(v) = self.grow.pop() {
            let v = v as usize;
            for k in self.aff_at[v]..self.aff_at[v + 1] {
                let Link { o, w, at, .. } = self.aff[k as usize];
                if !o.is_v() || self.loc[o.v()] != NOWHERE || w < 0.6 * self.strongest[o.v()] || l.head[o.v()] == NONE {
                    continue;
                }
                let reg = self.at(v, at);
                if reg >= 32 {
                    continue;
                }
                if m.vregs[o.v()].xmm == (reg >= 16) && self.used(l, o.v()) >> reg & 1 == 0 {
                    self.take(l, o.v(), reg);
                    self.grow.push(o.v() as u32);
                }
            }
        }
    }

    /// Cuts the life of `v` in pieces that each find a register.
    fn cut(&mut self, m: &MFunc, l: &Live, v: usize, class: Mask) -> Result<(), String> {
        let mut chunks = std::mem::take(&mut self.chunks);
        chunks.clear();
        for r in l.ranges_of(v) {
            let mut b = m.blocks.partition_point(|b| 2 * b.end <= r.s);
            let mut s = r.s;
            while s < r.e {
                let bl = &m.blocks[b];
                let e = r.e.min(2 * bl.end);
                let or = |s: u32, e: u32| self.occ[s as usize..e as usize].iter().fold(0, |a, b| a | b);
                let mask = !or(s, e) & class;
                if mask != 0 {
                    chunks.push(Chunk { s, e, mask, freq: bl.freq, block: b as u32 });
                } else {
                    // Instruction by instruction.
                    while s < e {
                        let n = (s | 1) + 1;
                        let n = n.min(e);
                        let mask = !or(s, n) & class;
                        if mask != 0 {
                            chunks.push(Chunk { s, e: n, mask, freq: bl.freq, block: b as u32 });
                        } else {
                            // Clobbered here: in memory across this instruction.
                            let i = &m.insts[s as usize / 2];
                            let r = R::virt(v as u32);
                            let mut read = s % 2 == 0 && i.uses().contains(&r) && i.op != O::PCOPY;
                            if i.op == O::PCOPY {
                                read = s % 2 == 0 && m.pairs(i).chunks_exact(2).any(|p| R(p[1]) == r);
                            }
                            let mut defined = false;
                            each_def(m, i, |d| defined |= d == r && l.ranges_of(v).any(|r| r.s == s | 1));
                            let (late_b, late_m) = i.late(m.vex);
                            let late = late_b && i.b == r || late_m && (i.base == r || i.idx == r);
                            let m0 = !self.occ[s as usize] & class;
                            if defined && s % 2 == 1 || read && (m0 == 0 || late && n - s == 2) {
                                self.stuck = v as u32;
                                return Err("register allocation: no register for an operand".into());
                            }
                            if read {
                                chunks.push(Chunk { s, e: s + 1, mask: m0, freq: bl.freq, block: b as u32 });
                                if n > s + 1 {
                                    chunks.push(Chunk { s: s + 1, e: n, mask: 0, freq: bl.freq, block: b as u32 });
                                }
                            } else {
                                chunks.push(Chunk { s, e: n, mask: 0, freq: bl.freq, block: b as u32 });
                            }
                        }
                        s = n;
                    }
                }
                s = e;
                b += 1;
            }
        }
        let first = self.pieces.len() as u32;
        let mut start = 0;
        while start < chunks.len() {
            if chunks[start].mask == 0 {
                let mut end = start + 1;
                while end < chunks.len() && chunks[end].mask == 0 {
                    end += 1;
                }
                self.pieces.extend(chunks[start..end].iter().map(|c| Piece { s: c.s, e: c.e, reg: SLOT }));
                start = end;
                continue;
            }
            // As far as one register goes...
            let mut mask = chunks[start].mask;
            let mut end = start + 1;
            while end < chunks.len() && mask & chunks[end].mask != 0 {
                mask &= chunks[end].mask;
                end += 1;
            }
            // ... or less far, if cutting earlier is cheaper and the next register also gets there.
            if end < chunks.len() && chunks[end].mask != 0 {
                let cost = |j: usize| {
                    let (a, b) = (&chunks[j - 1], &chunks[j]);
                    if a.block == b.block { a.freq } else { a.freq.min(b.freq) }
                };
                let mut next = chunks[end].mask;
                let mut best = (cost(end), end);
                let mut j = end;
                while j > start + 1 && end - j < 64 {
                    j -= 1;
                    next &= chunks[j].mask;
                    if next == 0 {
                        break;
                    }
                    if cost(j) < 0.99 * best.0 {
                        best = (cost(j), j);
                    }
                }
                if best.1 != end {
                    end = best.1;
                    mask = chunks[start..end].iter().fold(class, |a, c| a & c.mask);
                }
            }
            let hot = chunks[start..end].iter().fold(0f32, |a, c| a.max(c.freq));
            // What the pieces already placed hold where control comes in or goes out.
            let mut near = [0f32; 32];
            for c in &chunks[start..end] {
                let bl = &m.blocks[c.block as usize];
                let mut add = |p: u32, w: f32| {
                    let ps = &self.pieces[first as usize..];
                    let k = ps.partition_point(|x| x.s <= p);
                    if k > 0 && ps[k - 1].e > p && ps[k - 1].reg < 32 {
                        near[ps[k - 1].reg as usize] += w;
                    }
                };
                if c.s == 2 * bl.first && l.def_block[v] != c.block {
                    for &e in m.pred_edges(c.block as usize) {
                        let e = &m.edges[e as usize];
                        let from = &m.blocks[e.from as usize];
                        add(2 * from.end - 1, from.freq * e.prob);
                    }
                }
                if c.e == 2 * bl.end {
                    m.succs(c.block as usize).iter().for_each(|e| add(2 * m.blocks[e.to as usize].first, bl.freq * e.prob));
                }
            }
            let reg = self.choose(m, l, v, mask, hot, Some((chunks[start].s, chunks[end - 1].e)), &near);
            for c in &chunks[start..end] {
                self.occ[c.s as usize..c.e as usize].iter_mut().for_each(|o| *o |= 1 << reg);
                match self.pieces[first as usize..].last_mut() {
                    Some(p) if p.reg == reg && p.e == c.s => p.e = c.e,
                    _ => self.pieces.push(Piece { s: c.s, e: c.e, reg }),
                }
            }
            self.saved |= 1 << reg & self.kept;
            start = end;
        }
        self.piece_at[v] = (first, self.pieces.len() as u32);
        self.loc[v] = SPLIT;
        self.split.push(v as u32);
        self.chunks = chunks;
        self.spread(m, l, v);
        Ok(())
    }

    pub fn pieces_of(&self, v: usize) -> &[Piece] {
        &self.pieces[self.piece_at[v].0 as usize..self.piece_at[v].1 as usize]
    }
    /// Where `v` is at a point of its life: a register, SLOT, or NOWHERE if it is cut and has no piece there.
    #[inline]
    pub fn at(&self, v: usize, p: u32) -> u8 {
        let r = self.loc[v];
        if r != SPLIT {
            return r;
        }
        let ps = self.pieces_of(v);
        let k = ps.partition_point(|x| x.s <= p);
        if k > 0 && ps[k - 1].e > p { ps[k - 1].reg } else { NOWHERE }
    }
}
