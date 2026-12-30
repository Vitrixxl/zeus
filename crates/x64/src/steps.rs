//! `*p++`: the pointer is stepped, then read where it was. Two registers and a copy, when one is enough if the step comes after the last read. Before registers are
//! chosen, inside a block: a step by a constant goes down to the last reader of the old value, if that is where the old value ends and nobody wants the new one yet.
use crate::live::{Live, edge_args, each_use};
use crate::mir::*;
use zeus_obj::Size;

const NONE: u32 = u32::MAX;

#[derive(Default)]
pub struct Steps {
    /// First and last reader of each vreg in the current block.
    first: Vec<u32>,
    last: Vec<u32>,
}

/// d = a + constant: a.
fn step(i: &MInst) -> Option<R> {
    let plain = i.size() >= Size::D && i.d.is_v();
    match i.op {
        O::ADD if plain && i.has(MFl::IMM) && !i.has(MFl::MEM) && !i.has(MFl::FLAGS) && i.a.is_v() => Some(i.a),
        O::LEA if plain && i.base.is_v() && i.idx.is_none() => Some(i.base),
        _ => None,
    }
}

impl Steps {
    pub fn run(&mut self, m: &mut MFunc, l: &Live) {
        self.first.clear();
        self.first.resize(m.vregs.len(), NONE);
        self.last.clear();
        self.last.resize(m.vregs.len(), NONE);
        let mut met: Vec<u32> = Vec::new();
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            if !m.insts[bl.first as usize..bl.end as usize].iter().any(|i| step(i).is_some()) {
                continue;
            }
            for v in met.drain(..) {
                (self.first[v as usize], self.last[v as usize]) = (NONE, NONE);
            }
            for n in bl.first..bl.end {
                each_use(m, &m.insts[n as usize], |r| {
                    if self.last[r.v()] == NONE {
                        self.first[r.v()] = n;
                        met.push(r.v() as u32);
                    }
                    self.last[r.v()] = n;
                });
            }
            // From the end: a step that moves crosses none that is still to be looked at.
            for n in (bl.first..bl.end).rev() {
                let i = m.insts[n as usize];
                let Some(a) = step(&i) else { continue };
                let to = self.last[a.v()];
                if to == NONE || to <= n || self.first[i.d.v()] <= to || m.insts[to as usize].op.flags().has(OFl::END) {
                    continue;
                }
                let ends = m.succs(b).iter().all(|e| !l.is_live_in(e.to as usize, a.v()) && !edge_args(m, e).contains(&a));
                // A comparison and its jump are one operation: nothing goes between them.
                let sets = |k: u32| m.insts[k as usize].op.flags().has(OFl::SETS) || m.insts[k as usize].op.is_vec() && m.insts[k as usize].op.shape() == Shape::Flags;
                if matches!(bl.term, Term::If(_) | Term::IfOeq) && sets(to) && !(to + 1..bl.end).any(sets) {
                    continue;
                }
                // (Its reader may also be the one that makes a copy of it, for a register that must hold it.)
                if !ends || m.insts[to as usize].d == i.d {
                    continue;
                }
                m.insts[n as usize..=to as usize].rotate_left(1);
                // The flags may be wanted there.
                if i.op == O::ADD {
                    m.insts[to as usize] = MInst::new(O::LEA, i.size()).d(i.d).mem(Addr::base(a, i.imm));
                }
                // What was in between is one place higher.
                for k in n..to {
                    let x = m.insts[k as usize];
                    each_use(m, &x, |r| {
                        if self.first[r.v()] == k + 1 {
                            self.first[r.v()] = k;
                        }
                        if self.last[r.v()] == k + 1 {
                            self.last[r.v()] = k;
                        }
                    });
                }
                self.last[a.v()] = to;
                if self.first[a.v()] == n {
                    // (The step itself was its first reader.)
                    self.first[a.v()] = (n..to).find(|&k| {
                        let mut hit = false;
                        each_use(m, &m.insts[k as usize], |r| hit |= r == a);
                        hit
                    }).unwrap_or(to);
                }
            }
        }
    }
}
