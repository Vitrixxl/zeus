//! Flags that are there already: before registers are chosen, drops the comparisons whose answer an instruction above has left in
//! the flags, then does in memory the `load; operation; store` that only the comparison kept apart (`if (--p->count <= 0)`).
//! Virtual registers have one definition: two instructions that read the same ones read the same values.
use crate::carry::is_lea;
use crate::live::{each_def, each_use};
use crate::mir::*;
use zeus_obj::{Cc, Size};

pub(crate) const NONE: u32 = u32::MAX;

#[derive(Default)]
pub struct Reuse {
    /// Readers of each vreg not met yet, and the instruction of the current block that defines it.
    pub(crate) left: Vec<u32>,
    pub(crate) def: Vec<u32>,
}

/// What a comparison asks, in terms of the flags left by an instruction above.
#[derive(Copy, Clone, PartialEq, Eq)]
enum Same {
    /// All of them.
    All,
    /// The operands are the other way around.
    Swapped,
    /// Zero and sign.
    ZeroSign,
    /// `a + k` left them and `a` is compared with `-k` plus this (-1, 0 or 1): all but the carry, which is the opposite.
    Sum(i32),
    /// `a + b` left them and is compared with `a`, or `a` with it: only the carry.
    Carry(bool),
}

impl Same {
    fn cond(self, c: Cc) -> Option<Cc> {
        match self {
            Same::All => Some(c),
            Same::Swapped => Some(match c {
                Cc::E | Cc::Ne => c,
                Cc::L => Cc::G,
                Cc::G => Cc::L,
                Cc::Le => Cc::Ge,
                Cc::Ge => Cc::Le,
                Cc::B => Cc::A,
                Cc::A => Cc::B,
                Cc::Be => Cc::Ae,
                Cc::Ae => Cc::Be,
                _ => return None,
            }),
            Same::ZeroSign => matches!(c, Cc::E | Cc::Ne | Cc::S | Cc::Ns).then_some(c),
            Same::Sum(d) => Some(match (d, c) {
                (0, Cc::E | Cc::Ne | Cc::L | Cc::Le | Cc::G | Cc::Ge) => c,
                (0, Cc::B) => Cc::Ae,
                (0, Cc::Ae) => Cc::B,
                (1, Cc::L) => Cc::Le,
                (1, Cc::Ge) => Cc::G,
                (-1, Cc::Le) => Cc::L,
                (-1, Cc::G) => Cc::Ge,
                _ => return None,
            }),
            Same::Carry(swapped) => match (swapped, c) {
                (false, Cc::B) | (true, Cc::A) => Some(Cc::B),
                (false, Cc::Ae) | (true, Cc::Be) => Some(Cc::Ae),
                _ => None,
            },
        }
    }
}

/// Reads memory, writes it, or may do anything.
pub(crate) fn touches(i: &MInst) -> bool {
    let f = i.op.flags();
    f.any(OFl::STORES | OFl::IMPL | OFl::END) || i.has(MFl::MEM) && !f.has(OFl::LEA) || matches!(i.op, O::RELOAD | O::X87LD | O::X87OP)
}

/// Do the flags of `i` answer the comparison `c`?
fn answers(i: &MInst, c: &MInst) -> Option<Same> {
    if i.has(MFl::MEM) || c.has(MFl::MEM) || i.op.is_vec() != c.op.is_vec() {
        return None;
    }
    let regs = |i: &MInst| [i.a, i.b].iter().all(|r| r.is_v() || r.is_none());
    if !regs(i) || !regs(c) {
        return None;
    }
    let imm = |i: &MInst| i.has(MFl::IMM).then_some(i.imm);
    if i.op == c.op && matches!(c.op, O::CMP | O::TEST | O::BT) | c.op.is_vec() {
        if (i.w, i.fl, i.a, i.b, i.imm) == (c.w, c.fl, c.a, c.b, c.imm) {
            return Some(Same::All);
        }
        let swapped = c.op == O::CMP && imm(i).is_none() && imm(c).is_none() && i.size() == c.size() && (i.a, i.b) == (c.b, c.a);
        return swapped.then_some(Same::Swapped);
    }
    if i.op.is_vec() || i.size() != c.size() || i.size() < Size::D {
        return None;
    }
    // A test of a register with itself compares it with zero.
    let against = if c.op == O::TEST && c.a == c.b && !c.has(MFl::IMM) { Some(0) } else { imm(c) };
    let compares = c.op == O::CMP || c.op == O::TEST && c.a == c.b && !c.has(MFl::IMM);
    if !compares {
        return None;
    }
    if against == Some(0) && i.d == c.a {
        return match i.op {
            O::AND | O::OR | O::XOR => Some(Same::All),
            O::ADD | O::SUB | O::NEG => Some(Same::ZeroSign),
            // (A count of zero leaves the flags as they were.)
            O::SHL | O::SHR | O::SAR if imm(i).is_some_and(|n| n as u32 & (8 * i.size().bytes() - 1) != 0) => Some(Same::ZeroSign),
            _ => None,
        };
    }
    match (i.op, imm(i), against) {
        (O::SUB, None, None) if (i.a, i.b) == (c.a, c.b) => Some(Same::All),
        (O::SUB, None, None) if (i.a, i.b) == (c.b, c.a) => Some(Same::Swapped),
        (O::SUB, Some(k), Some(n)) if k == n && c.a == i.a => Some(Same::All),
        (O::ADD, Some(k), Some(n)) if k != 0 && k != i32::MIN && c.a == i.a => {
            let d = n as i64 + k as i64;
            (d.abs() <= 1).then_some(Same::Sum(d as i32))
        }
        (O::ADD, _, None) if c.a == i.d && (c.b == i.a || c.b == i.b) => Some(Same::Carry(false)),
        (O::ADD, _, None) if c.b == i.d && (c.a == i.a || c.a == i.b) => Some(Same::Carry(true)),
        _ => None,
    }
}

/// The end of a short loop that may also be left in the middle, `add i, 16; jne`, where i is an address too: a `test i, i` in between. A processor adds a small constant for nothing, but not when the addition
/// and the jump are one operation: that one waits for the unit that takes jumps, and the loads of the next turn wait for it. Measured on a loop of 7 instructions: 1.8
/// cycles a turn without the test, 1.2 with it. In a longer one, the instruction costs more than it gives.
fn short_turn(m: &MFunc, b: usize) -> Option<u32> {
    let bl = &m.blocks[b];
    if bl.lp == NONE || !matches!(bl.term, Term::If(Cc::E | Cc::Ne | Cc::S | Cc::Ns)) {
        return None;
    }
    let h = m.succs(b).iter().map(|e| e.to as usize).find(|&h| m.blocks[h].header && m.blocks[h].lp == bl.lp && h <= b && b - h < 6)?;
    let add = (bl.first..bl.end).rev().find(|&n| m.insts[n as usize].op.flags().any(OFl::SETS | OFl::READS))?;
    let i = &m.insts[add as usize];
    if !matches!(i.op, O::ADD | O::SUB) || !i.has(MFl::IMM) || i.has(MFl::MEM) || !i.has(MFl::FLAGS) || i.size() != Size::Q || !i.a.is_v() || !i.d.is_v() {
        return None;
    }
    let (mut size, mut jumps, mut address) = (0, 0, false);
    for x in &m.blocks[h..=b] {
        if x.lp != bl.lp {
            return None;
        }
        for j in &m.insts[x.first as usize..x.end as usize] {
            size += !matches!(j.op, O::NOP | O::COPY) as u32;
            address |= (j.has(MFl::MEM) || j.op.flags().has(OFl::STORES)) && [j.base, j.idx].iter().any(|&r| r.is_v() && (r == i.a || r == i.d));
        }
        jumps += matches!(x.term, Term::If(_) | Term::IfOeq) as u32;
    }
    // Every jump out in the middle wants the same unit. (Without one, the loads or the arithmetic are the limit in real loops: nothing won, 4 % lost on poly-trisolv.)
    (address && jumps > 1 && size + jumps <= 5 + 2 * jumps).then_some(add)
}

impl Reuse {
    /// See `short_turn`.
    fn turns(&self, m: &mut MFunc) {
        let found: Vec<(usize, u32)> = (0..m.blocks.len()).filter_map(|b| short_turn(m, b).map(|n| (b, n))).collect();
        if found.is_empty() {
            return;
        }
        let old = std::mem::take(&mut m.insts);
        m.insts.reserve(old.len() + found.len());
        let mut k = 0;
        for (b, bl) in m.blocks.iter_mut().enumerate() {
            let first = m.insts.len() as u32;
            m.insts.extend_from_slice(&old[bl.first as usize..bl.end as usize]);
            if let Some(&(_, n)) = found.get(k).filter(|f| f.0 == b) {
                k += 1;
                let i = &mut m.insts[(first + n - bl.first) as usize];
                i.fl = i.fl.without(MFl::FLAGS);
                let (d, sz) = (i.d, i.size());
                m.insts.push(MInst::new(O::TEST, sz).a(d).b(d));
            }
            (bl.first, bl.end) = (first, m.insts.len() as u32);
        }
    }
    pub fn run(&mut self, m: &mut MFunc) {
        // Most functions have nothing here: the counts are only made when they are needed.
        let mut counted = false;
        self.carries(m, &mut counted);
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            // The last instruction that set the flags.
            let mut last = NONE;
            for n in bl.first..bl.end {
                let i = m.insts[n as usize];
                if !i.op.flags().has(OFl::SETS) {
                    continue;
                }
                if last != NONE && matches!(i.op, O::CMP | O::TEST) || last != NONE && answers(&m.insts[last as usize], &i).is_some() {
                    // The closest one that answers, past the additions that can do without flags; farther if it saves a register too.
                    let far = if self.wants_carry(m, bl.end, n) { 24 } else { 0 };
                    let mut met = 0;
                    let mut found = None;
                    for p in (bl.first..=last).rev() {
                        let q = &m.insts[p as usize];
                        if !q.op.flags().has(OFl::SETS) {
                            continue;
                        }
                        if let Some(how) = answers(q, &i) {
                            found = Some((p, how));
                            break;
                        }
                        met += !is_lea(q) as u32;
                        if met > 0 && n - p > far || n - p > 40 {
                            break;
                        }
                    }
                    if let Some((p, how)) = found {
                        if !counted {
                            self.count(m);
                            counted = true;
                        }
                        if let Some(p) = self.drop(m, b, p, n, how) {
                            last = p;
                            continue;
                        }
                    }
                }
                last = n;
            }
        }
        self.turns(m);
    }

    pub(crate) fn count(&mut self, m: &MFunc) {
        self.left.clear();
        self.left.resize(m.vregs.len(), 0);
        self.def.clear();
        self.def.resize(m.vregs.len(), NONE);
        for bl in &m.blocks {
            // (A phi is there from the start.)
            m.phis[bl.phis.0 as usize..bl.phis.1 as usize].iter().for_each(|p| self.def[p.v()] = bl.first);
            for n in bl.first..bl.end {
                each_use(m, &m.insts[n as usize], |r| self.left[r.v()] += 1);
                each_def(m, &m.insts[n as usize], |r| self.def[r.v()] = n);
            }
        }
        for a in &m.args {
            if a.is_v() {
                self.left[a.v()] += 1;
            }
        }
    }
    /// Exchanges the operands of the comparison `p`, whose readers are all before `n` and only ask a question of it.
    fn turn_around(&mut self, m: &mut MFunc, p: u32, n: u32) -> bool {
        let i = m.insts[p as usize];
        if i.op != O::CMP || i.has(MFl::MEM) || i.has(MFl::IMM) {
            return false;
        }
        let mut readers = Vec::new();
        for k in p + 1..n {
            let q = &m.insts[k as usize];
            if q.op.flags().has(OFl::READS) {
                if !matches!(q.op, O::CMOV | O::SETCC | O::SETCCM) || Same::Swapped.cond(q.cond()).is_none() {
                    return false;
                }
                readers.push(k);
            }
            if q.op.flags().has(OFl::SETS) && !is_lea(q) {
                return false;
            }
        }
        for k in readers {
            let q = &mut m.insts[k as usize];
            *q = q.cc(Same::Swapped.cond(q.cond()).unwrap());
        }
        let x = &mut m.insts[p as usize];
        (x.a, x.b) = (i.b, i.a);
        true
    }
    /// Is the carry of the comparison `n` added to something?
    fn wants_carry(&self, m: &MFunc, end: u32, n: u32) -> bool {
        for i in &m.insts[n as usize + 1..end as usize] {
            if matches!(i.op, O::ADC | O::SBB) {
                return true;
            }
            if i.op.flags().has(OFl::SETS) {
                return false;
            }
        }
        false
    }
    /// Readers of `r` from `from` to the instruction before `to`.
    fn readers(&self, m: &MFunc, r: R, from: u32, to: u32) -> u32 {
        let mut n = 0;
        for i in &m.insts[from as usize..to as usize] {
            each_use(m, i, |o| n += (o == r) as u32);
        }
        n
    }

    /// Removes the comparison `n`, whose answer is in the flags of `last`; returns where `last` is now. None if someone wants something
    /// else from it, or if nothing would be gained.
    fn drop(&mut self, m: &mut MFunc, b: usize, last: u32, n: u32, how: Same) -> Option<u32> {
        let bl = m.blocks[b];
        let mut how = how;
        if how == Same::Swapped && self.wants_carry(m, bl.end, n) && self.turn_around(m, last, n) {
            how = Same::All;
        }
        // Who reads the flags of the comparison?
        let mut end = n + 1;
        let mut sets = false;
        while end < bl.end && !sets {
            let i = &m.insts[end as usize];
            let f = i.op.flags();
            let kept = match i.op {
                O::CMOV | O::SETCC | O::SETCCM => how.cond(i.cond()).is_some(),
                // The carry as it is, or its opposite if a constant can make up for it.
                O::ADC | O::SBB => match how.cond(Cc::B) {
                    Some(Cc::B) => true,
                    Some(Cc::Ae) => i.has(MFl::IMM) && !i.has(MFl::FLAGS),
                    _ => false,
                },
                _ => false,
            };
            if f.has(OFl::READS) && !kept {
                return None;
            }
            sets = f.has(OFl::SETS);
            end += 1;
        }
        let term = match bl.term {
            Term::If(c) if !sets => match how.cond(c) {
                Some(c) => Term::If(c),
                None => return None,
            },
            Term::IfOeq if !sets && how != Same::All => return None,
            t => t,
        };
        let cmp = m.insts[n as usize];
        let i = m.insts[last as usize];
        if i.lea_able() {
            // An addition that leaves its operands alone is a lea, which says nothing: it is only worth losing when one of them has no
            // other use than the comparison.
            let dies = |r: R| {
                r.is_v() && {
                    let d = self.def[r.v()];
                    d != NONE && d >= bl.first && d <= last && self.readers(m, r, d, n + 1) == self.left[r.v()]
                }
            };
            let dies = dies(i.a) || i.op == O::ADD && dies(i.b);
            if !dies {
                return None;
            }
        }
        // (Nothing to move when `last` really is the last.)
        let last = self.clear(m, bl.first, last, n)?;
        each_use(m, &cmp, |r| self.left[r.v()] -= 1);
        m.insts[n as usize] = MInst::new(O::NOP, Size::D);
        for k in n + 1..end {
            let i = &mut m.insts[k as usize];
            if matches!(i.op, O::ADC | O::SBB) {
                if how.cond(Cc::B) == Some(Cc::Ae) {
                    // a + k + !c = a - !k - c, and the reverse.
                    i.op = if i.op == O::ADC { O::SBB } else { O::ADC };
                    i.imm = !i.imm;
                }
            } else if i.op.flags().has(OFl::READS) {
                *i = i.cc(how.cond(i.cond()).unwrap());
            }
        }
        m.blocks[b].term = term;
        let is_cmp = |o: O| o.is_vec() || matches!(o, O::CMP | O::TEST | O::BT);
        if !is_cmp(i.op) {
            m.insts[last as usize].fl.set(MFl::FLAGS);
            if !self.in_memory(m, bl.first, last, n) && i.d.is_v() && self.left[i.d.v()] == 0 && !i.has(MFl::MEM) {
                // Only the flags were wanted.
                let op = match i.op {
                    O::AND => O::TEST,
                    O::SUB => O::CMP,
                    _ => return Some(last),
                };
                let x = &mut m.insts[last as usize];
                (x.op, x.d) = (op, R::NONE);
                x.fl = MFl(x.fl.0 & !MFl::FLAGS.0);
            }
        }
        Some(last)
    }

    /// `x = load p; y = x op z; store p, y`, the operation being at `at` and the store before `end`, in one instruction if nobody else
    /// wants x or y.
    fn in_memory(&mut self, m: &mut MFunc, first: u32, at: u32, end: u32) -> bool {
        let i = m.insts[at as usize];
        let op = match i.op {
            O::ADD => O::ADDM,
            O::SUB => O::SUBM,
            O::AND => O::ANDM,
            O::OR => O::ORM,
            O::XOR => O::XORM,
            _ => return false,
        };
        if i.has(MFl::MEM) || !i.a.is_v() || i.a == i.b || self.left[i.a.v()] != 1 || self.left[i.d.v()] != 1 {
            return false;
        }
        let load = self.def[i.a.v()];
        if load == NONE || load < first || load >= at {
            return false;
        }
        let l = m.insts[load as usize];
        if l.op != O::LD || l.d != i.a || l.size() != i.size() {
            return false;
        }
        // The next access to memory after the load is the store. (Order and number of accesses stay what they were, whatever kind of
        // load it was.)
        let Some(store) = (load + 1..end).find(|&k| touches(&m.insts[k as usize])) else { return false };
        let s = m.insts[store as usize];
        if store < at || s.op != O::ST || s.has(MFl::IMM) || s.a != i.d || s.size() != i.size() || s.addr() != l.addr() {
            return false;
        }
        if s.base.is_p() || s.idx.is_p() {
            return false;
        }
        // Nobody sets or reads the flags on the way.
        if m.insts[at as usize + 1..store as usize].iter().any(|k| k.op.flags().any(OFl::SETS | OFl::READS)) {
            return false;
        }
        let nop = MInst::new(O::NOP, Size::D);
        let x = MInst::new(op, i.size()).mem(l.addr()).fl(MFl::FLAGS);
        m.insts[store as usize] = if i.has(MFl::IMM) { x.i(i.imm) } else { x.a(i.b) };
        m.insts[at as usize] = nop;
        m.insts[load as usize] = nop;
        for r in [l.base, l.idx] {
            if r.is_v() {
                self.left[r.v()] -= 1;
            }
        }
        (self.left[i.a.v()], self.left[i.d.v()]) = (0, 0);
        true
    }
}
