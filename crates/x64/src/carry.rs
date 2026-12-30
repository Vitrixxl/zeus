//! Carries stay in the flags. An `adc` whose carry comes from an operation above of the same block asked for it in a register: `setb c` there, and `add c, -1`
//! here to put it back. When nothing in between needs the flags, or can go before, both disappear: a sum of n words is `add` and n - 1 `adc`.
use crate::mir::*;
use crate::reuse::{NONE, Reuse, touches};
use zeus_obj::{Cc, Size};

/// Farther than this, values would wait too long in registers.
const FAR: u32 = 48;
/// Instructions that may move for one carry.
const MOVED: u32 = 12;

/// `add c, -1`: carry = c, a byte that is 0 or 1.
fn puts_back(i: &MInst) -> bool {
    i.op == O::ADD && i.size() == Size::B && i.has(MFl::FLAGS) && i.has(MFl::IMM) && i.imm == -1 && i.a.is_v()
}

/// Of the flags that `n` sets, only the carry is read.
fn only_carry(m: &MFunc, b: usize, n: u32) -> bool {
    let carry = |c: Cc| matches!(c, Cc::B | Cc::Ae);
    for i in &m.insts[n as usize + 1..m.blocks[b].end as usize] {
        let f = i.op.flags();
        if f.has(OFl::READS) && !matches!(i.op, O::ADC | O::SBB | O::ADCM | O::SBBM) && !carry(i.cond()) {
            return false;
        }
        if f.any(OFl::SETS | OFl::IMPL) || i.op.is_vec() && i.op.shape() == Shape::Flags {
            return true;
        }
    }
    !matches!(m.blocks[b].term, Term::IfOeq) && !matches!(m.blocks[b].term, Term::If(c) if !carry(c))
}

/// Computes a value from others, or the flags, and nothing else.
fn moves(i: &MInst) -> bool {
    let plain = matches!(
        i.op,
        O::COPY | O::MOVI | O::LEA | O::LD | O::MOVZX | O::MOVSX | O::ADD | O::OR | O::AND | O::SUB | O::XOR | O::CMP | O::TEST | O::CMPM | O::BT | O::NEG | O::NOT
            | O::IMUL | O::IMULI | O::SHL | O::SHR | O::SAR | O::ROL | O::ROR | O::SHLX | O::SHRX | O::SARX | O::RORX | O::SETCC | O::CMOV | O::BSWAP | O::BSF
            | O::BSR | O::TZCNT | O::LZCNT | O::POPCNT
    );
    plain && ![i.d, i.a, i.b, i.base, i.idx].iter().any(|r| r.is_p())
}

impl Reuse {
    pub(crate) fn carries(&mut self, m: &mut MFunc, counted: &mut bool) {
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            for n in bl.first..bl.end {
                let i = m.insts[n as usize];
                if !puts_back(&i) {
                    continue;
                }
                if !*counted {
                    self.count(m);
                    *counted = true;
                }
                if i.d.is_v() && self.left[i.d.v()] != 0 || !only_carry(m, b, n) {
                    continue;
                }
                let s = self.def[i.a.v()];
                if s == NONE || s < bl.first || s >= n {
                    continue;
                }
                let c = m.insts[s as usize];
                if c.op != O::SETCC || c.cond() != Cc::B {
                    continue;
                }
                let Some(p) = sets_before(m, bl.first, s) else { continue };
                if self.clear(m, bl.first, p, n).is_none() {
                    continue;
                }
                self.gone(m, n);
                if self.left[i.a.v()] == 0 {
                    self.gone(m, self.def[i.a.v()]);
                    if c.a.is_v() && self.left[c.a.v()] == 0 && self.def[c.a.v()] != NONE && m.insts[self.def[c.a.v()] as usize].op == O::MOVI {
                        self.gone(m, self.def[c.a.v()]);
                    }
                }
            }
        }
    }
    fn gone(&mut self, m: &mut MFunc, n: u32) {
        let i = m.insts[n as usize];
        for r in [i.a, i.b, i.base, i.idx] {
            if r.is_v() {
                self.left[r.v()] -= 1;
            }
        }
        m.insts[n as usize] = MInst::new(O::NOP, Size::D);
    }

    /// The flags that `p` sets are wanted at `n`: whatever overwrites them in between goes before `p` (before the operation that `p` takes its own carry from, if
    /// any), with what it needs. Returns the new place of `p`; None, and nothing has moved, if something must stay.
    pub(crate) fn clear(&mut self, m: &mut MFunc, first: u32, p: u32, n: u32) -> Option<u32> {
        // (An addition that nobody asks for its flags is a lea if it has to be.)
        let writes = |i: &MInst| !is_lea(i) && (i.op.flags().any(OFl::SETS | OFl::IMPL) || i.op.is_vec() && i.op.shape() == Shape::Flags);
        let mut plain = |m: &mut MFunc, from: u32| {
            for i in &mut m.insts[from as usize + 1..n as usize] {
                if is_lea(i) {
                    let to = if i.has(MFl::IMM) { Addr::base(i.a, i.imm) } else { Addr { base: i.a, idx: i.b, scale: 0, disp: 0 } };
                    *i = MInst::new(O::LEA, i.size()).d(i.d).mem(to);
                }
            }
        };
        if (p + 1..n).all(|k| !writes(&m.insts[k as usize])) {
            plain(m, p);
            return Some(p);
        }
        let mut head = p;
        while m.insts[head as usize].op.flags().has(OFl::READS) {
            head = sets_before(m, first, head)?;
        }
        if n - head > FAR {
            return None;
        }
        let bit = |k: u32| 1u64 << (k - head);
        let mut moved = 0u64;
        let mut todo: Vec<u32> = (p + 1..n).filter(|&k| writes(&m.insts[k as usize])).collect();
        while let Some(k) = todo.pop() {
            if moved & bit(k) != 0 {
                continue;
            }
            moved |= bit(k);
            let i = m.insts[k as usize];
            let f = i.op.flags();
            if k <= p && f.any(OFl::SETS | OFl::READS) || moved.count_ones() > MOVED || !moves(&i) {
                return None;
            }
            // (Accesses to memory keep their order.)
            if touches(&i) && (head..k).any(|q| touches(&m.insts[q as usize]) && moved & bit(q) == 0) {
                return None;
            }
            for r in [i.a, i.b, i.base, i.idx] {
                if r.is_v() {
                    let d = self.def[r.v()];
                    if d != NONE && d >= head && d < k {
                        todo.push(d);
                    }
                }
            }
            if f.has(OFl::READS) {
                todo.push(sets_before(m, first, k).filter(|&s| s > p)?);
            }
            if writes(&i) {
                for q in k + 1..n {
                    let g = m.insts[q as usize].op.flags();
                    if g.has(OFl::READS) {
                        todo.push(q);
                    }
                    if g.has(OFl::SETS) {
                        break;
                    }
                }
            }
        }
        // An access that stays may not have been passed by one decided later.
        for k in head..n {
            if moved & bit(k) != 0 && touches(&m.insts[k as usize]) && (head..k).any(|q| touches(&m.insts[q as usize]) && moved & bit(q) == 0) {
                return None;
            }
        }
        let old: Vec<MInst> = m.insts[head as usize..n as usize].to_vec();
        let mut at = head;
        let mut to = p;
        for stays in [false, true] {
            for (k, i) in old.iter().enumerate() {
                if (moved >> k & 1 == 0) == stays {
                    if head + k as u32 == p {
                        to = at;
                    }
                    m.insts[at as usize] = *i;
                    if i.d.is_v() {
                        self.def[i.d.v()] = at;
                    }
                    at += 1;
                }
            }
        }
        plain(m, to);
        Some(to)
    }
}

/// a + b, or a + constant, between registers not chosen yet, whose flags nobody has asked for.
pub(crate) fn is_lea(i: &MInst) -> bool {
    i.op == O::ADD && i.lea_able() && i.d.is_v() && i.a.is_v() && (i.has(MFl::IMM) || i.b.is_v())
}

/// The last instruction before `n` that sets the flags.
pub(crate) fn sets_before(m: &MFunc, first: u32, n: u32) -> Option<u32> {
    (first..n).rev().find(|&k| {
        let i = &m.insts[k as usize];
        i.op.flags().any(OFl::SETS | OFl::IMPL) || i.op.is_vec() && i.op.shape() == Shape::Flags
    })
}
