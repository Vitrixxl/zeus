//! Order of the blocks: chains of likely successors, hot ones first, so that hot paths fall through and loops test at their end.
use crate::mir::{MFunc, Term};

const NONE: u32 = u32::MAX;

#[derive(Default)]
pub struct Layout {
    edges: Vec<(f32, u32, u32)>,
    next: Vec<u32>,
    prev: Vec<u32>,
    chain: Vec<u32>,
    pub order: Vec<u32>,
}

impl Layout {
    /// `blocks`: frequency, end and range of outgoing edges of each block; block 0 is the entry.
    pub fn run(&mut self, m: &MFunc, blocks: impl Iterator<Item = (f32, Term, (u32, u32))>) {
        let blocks: Vec<_> = blocks.collect();
        let n = blocks.len();
        // A condition known during selection leaves blocks that nothing reaches: they are dropped.
        let mut reached = vec![false; n];
        reached[0] = true;
        let mut work = vec![0usize];
        while let Some(b) = work.pop() {
            let (s, e) = blocks[b].2;
            for x in &m.edges[s as usize..e as usize] {
                if !std::mem::replace(&mut reached[x.to as usize], true) {
                    work.push(x.to as usize);
                }
            }
        }
        self.edges.clear();
        for (b, &(f, term, (s, e))) in blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for x in &m.edges[s as usize..e as usize] {
                let w = f * x.prob;
                // What falling through saves: a jump of its own, or only the fact that a branch is taken.
                let gain = match term {
                    Term::Jmp | Term::Invoke => w,
                    Term::If(_) | Term::IfOeq => 0.9 * w,
                    // Tables never fall through; close is still good.
                    Term::End => 0.001 * w,
                };
                if x.to != 0 && x.to != b as u32 {
                    self.edges.push((gain, b as u32, x.to));
                }
            }
        }
        // Ties: in the order of the blocks.
        self.edges.sort_by(|a, b| b.0.total_cmp(&a.0));
        for v in [&mut self.next, &mut self.prev] {
            v.clear();
            v.resize(n, NONE);
        }
        self.chain.clear();
        self.chain.extend(0..n as u32);
        for k in 0..self.edges.len() {
            let (_, a, b) = self.edges[k];
            if self.next[a as usize] != NONE || self.prev[b as usize] != NONE {
                continue;
            }
            let (x, y) = (self.find(a), self.find(b));
            if x == y {
                continue;
            }
            self.next[a as usize] = b;
            self.prev[b as usize] = a;
            self.chain[y as usize] = x;
        }
        self.rotate(m, &blocks, &reached);
        // Chains one after the other: from what is placed, the hottest way out leads to the next one.
        self.order.clear();
        let mut placed = vec![false; n];
        let mut heap = std::collections::BinaryHeap::new();
        let mut head = 0u32;
        // First block of each chain.
        let mut heads: Vec<u32> = (0..n as u32).filter(|&b| reached[b as usize] && self.prev[b as usize] == NONE).collect();
        let mut first = vec![NONE; n];
        for &h in &heads {
            let c = self.find(h);
            first[c as usize] = h;
        }
        heads.sort_by(|&a, &b| blocks[b as usize].0.total_cmp(&blocks[a as usize].0).then(a.cmp(&b)));
        let mut rest = heads.into_iter();
        loop {
            let mut b = head;
            while b != NONE {
                placed[b as usize] = true;
                self.order.push(b);
                let (f, _, (s, e)) = blocks[b as usize];
                for x in &m.edges[s as usize..e as usize] {
                    let w = f * x.prob;
                    heap.push(((w.to_bits()), !x.to));
                }
                b = self.next[b as usize];
            }
            head = NONE;
            while let Some((_, t)) = heap.pop() {
                let c = self.find(!t);
                if !placed[!t as usize] {
                    head = first[c as usize];
                    break;
                }
            }
            if head == NONE {
                match rest.find(|&h| !placed[h as usize]) {
                    Some(h) => head = h,
                    None => break,
                }
            }
        }
    }
    /// A chain that is a loop can start anywhere: cuts it where jumps cost the least.
    fn rotate(&mut self, m: &MFunc, blocks: &[(f32, Term, (u32, u32))], reached: &[bool]) {
        let mut c: Vec<u32> = Vec::new();
        for h in 1..blocks.len() as u32 {
            if !reached[h as usize] || self.prev[h as usize] != NONE || self.next[h as usize] == NONE {
                continue;
            }
            c.clear();
            let mut b = h;
            while b != NONE && c.len() <= 48 {
                c.push(b);
                b = self.next[b as usize];
            }
            let last = *c.last().unwrap();
            let (s, e) = blocks[last as usize].2;
            // Only when its end leads back to its start: the other cuts would break what was joined for nothing.
            if c.len() > 48 || c.contains(&0) || !m.edges[s as usize..e as usize].iter().any(|x| x.to == h) {
                continue;
            }
            // Cost of the end of a block given what follows: a taken branch is 1, a jump of its own 2.
            let cost = |b: u32, next: u32| -> f32 {
                let (f, term, (s, e)) = blocks[b as usize];
                let to = &m.edges[s as usize..e as usize];
                let inside = |t: u32| c.contains(&t);
                match term {
                    Term::End => 0.0,
                    Term::Jmp | Term::Invoke => if to[0].to == next { 0.0 } else { 2.0 * f },
                    Term::If(_) | Term::IfOeq => {
                        let (a, b) = (to[0], to[1]);
                        if a.to == next || next == NONE && !inside(a.to) {
                            f * b.prob
                        } else if b.to == next || next == NONE && !inside(b.to) {
                            f * a.prob
                        } else {
                            f * (a.prob.max(b.prob) + 2.0 * a.prob.min(b.prob))
                        }
                    }
                }
            };
            let n = c.len();
            // What each block costs in the ring, and what it costs as the last one.
            let ring: Vec<f32> = (0..n).map(|k| cost(c[k], c[(k + 1) % n])).collect();
            let total: f32 = ring.iter().sum();
            let at = |k: usize| total - ring[k] + cost(c[k], NONE);
            let mut best = (at(n - 1), n - 1);
            for k in 0..n - 1 {
                if at(k) < 0.98 * best.0 {
                    best = (at(k), k);
                }
            }
            if best.1 != n - 1 {
                let (tail, head) = (c[best.1], c[best.1 + 1]);
                self.next[last as usize] = h;
                self.prev[h as usize] = last;
                self.next[tail as usize] = NONE;
                self.prev[head as usize] = NONE;
            }
        }
    }
    fn find(&mut self, mut b: u32) -> u32 {
        while self.chain[b as usize] != b {
            let up = self.chain[self.chain[b as usize] as usize];
            self.chain[b as usize] = up;
            b = up;
        }
        b
    }
}
