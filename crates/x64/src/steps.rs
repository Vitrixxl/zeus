//! `*p++`: the pointer is stepped, then read where it was. Two registers and a copy, when one is enough if the step comes after the last read. Before registers are
//! chosen, inside a block: a step by a constant goes down to the last reader of the old value, if that is where the old value ends and nobody wants the new one yet.
//! Where the old value lives on but for addresses only (`rebase`), they start from the new one: again one register, and a step in place, which a processor does for nothing.
//! And a load goes before the `lea` of its address (`early`): it does not wait for it, others do.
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

/// Reads memory, and does nothing else but give a register or the flags.
fn loads(i: &MInst) -> bool {
    i.has(MFl::MEM) && !i.op.flags().any(OFl::STORES | OFl::LEA | OFl::END | OFl::IMPL) && (i.d.is_v() || i.op == O::CMP)
}

/// `i`, which reads `a`, from `d = a + c` instead: only in addresses and additions of a constant.
fn moved(i: &MInst, a: R, d: R, c: i32) -> Option<MInst> {
    if i.op == O::ADD && i.size() == Size::Q && i.has(MFl::IMM) && !i.has(MFl::MEM) && !i.has(MFl::FLAGS) && i.a == a {
        let k = i.imm.checked_sub(c)?;
        return Some(if k == 0 { MInst::copy(i.d, d) } else { MInst { a: d, imm: k, ..*i } });
    }
    if !i.has(MFl::MEM) && i.op != O::LEA || i.a == a || i.b == a || i.op == O::LEA && i.size() != Size::Q {
        return None;
    }
    let mut m = i.addr();
    if m.base == a {
        (m.base, m.disp) = (d, m.disp.checked_sub(c)?);
    }
    if m.idx == a {
        (m.idx, m.disp) = (d, m.disp.checked_sub(c.checked_mul(1 << m.scale)?)?);
    }
    if i.op == O::LEA && m.idx.is_none() && m.disp == 0 {
        return Some(MInst::copy(i.d, d));
    }
    Some(i.mem(m))
}

impl Steps {
    /// d = a + c, in the block that makes `a`, where all that reads `a` later is an address: it reads `d`. The live sets follow.
    pub fn rebase(&mut self, m: &mut MFunc, l: &mut Live) {
        let mut to: Vec<(u32, MInst)> = Vec::new();
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            for n in bl.first..bl.end {
                let i = m.insts[n as usize];
                let Some(a) = step(&i) else { continue };
                if i.size() != Size::Q || l.def_block[a.v()] != b as u32 || l.gnum[a.v()] == NONE || m.vregs[a.v()].remat != 0 {
                    continue;
                }
                let c = if i.op == O::LEA { i.disp } else { i.imm };
                to.clear();
                let g = l.gnum[a.v()] as usize;
                let (w, bit) = (g / 64, 1u64 << (g % 64));
                let mut ok = true;
                for k in 0..m.blocks.len() {
                    let own = k == b;
                    if !own && l.live_in[k * l.words + w] & bit == 0 {
                        continue;
                    }
                    let x = &m.blocks[k];
                    ok = m.succs(k).iter().all(|e| !edge_args(m, e).contains(&a));
                    for u in if own { n + 1 } else { x.first }..x.end {
                        if !ok {
                            break;
                        }
                        let mut reads = false;
                        each_use(m, &m.insts[u as usize], |r| reads |= r == a);
                        if reads {
                            match moved(&m.insts[u as usize], a, i.d, c) {
                                Some(new) if m.insts[u as usize].op != O::PCOPY && to.len() < 64 => to.push((u, new)),
                                _ => ok = false,
                            }
                        }
                    }
                    if !ok {
                        break;
                    }
                }
                if !ok {
                    continue;
                }
                to.iter().for_each(|&(u, new)| m.insts[u as usize] = new);
                // `d` is alive where `a` was; `a` is only read in this block.
                let h = l.gnum[i.d.v()];
                l.gnum[a.v()] = NONE;
                if h == NONE {
                    l.gnum[i.d.v()] = g as u32;
                    l.globals[g] = i.d.v() as u32;
                } else {
                    for k in 0..m.blocks.len() {
                        let x = &mut l.live_in[k * l.words + w];
                        if *x & bit != 0 {
                            *x &= !bit;
                            l.live_in[k * l.words + h as usize / 64] |= 1 << (h % 64);
                        }
                    }
                }
            }
        }
    }
    /// At `n`, an address in a register that the next instructions read from: the load first, with the whole address.
    fn early(&mut self, m: &mut MFunc, l: &Live, b: usize, n: u32) {
        let i = m.insts[n as usize];
        let bl = m.blocks[b];
        let sum = i.size() == Size::Q && i.d.is_v() && (i.op == O::LEA && (i.base.is_v() || i.base.is_none()) && i.idx.is_v() || i.op == O::ADD && i.lea_able() && i.a.is_v() && i.b.is_v());
        if !sum {
            return;
        }
        let k = self.first[i.d.v()];
        if k == NONE || k <= n || k > n + 3 || k >= bl.end {
            return;
        }
        let x = m.insts[k as usize];
        if !loads(&x) || x.base != i.d || [x.a, x.b, x.idx].iter().any(|r| *r == i.d || r.is_v() && *r == x.base) || x.idx.is_some() {
            return;
        }
        let mut at = if i.op == O::LEA { i.addr() } else { Addr { base: i.a, idx: i.b, scale: 0, disp: 0 } };
        let stays = m.succs(b).iter().any(|e| l.is_live_in(e.to as usize, i.d.v()) || edge_args(m, e).contains(&i.d));
        // Fields of one element of a table: with the whole address in each load, there is no sum left.
        let last = self.last[i.d.v()];
        let fields = |x: &MInst| loads(x) && x.base == i.d && x.idx.is_none() && ![x.a, x.b].contains(&i.d) && at.disp.checked_add(x.disp).is_some();
        if !stays && last <= n + 14 && m.insts[n as usize + 1..=last as usize].iter().all(|x| x.op != O::PCOPY && (!x.uses().contains(&i.d) || fields(x))) {
            for x in &mut m.insts[n as usize + 1..=last as usize] {
                if x.base == i.d {
                    *x = x.mem(Addr { disp: at.disp + x.disp, ..at });
                }
            }
            m.insts[n as usize] = MInst::new(O::NOP, Size::D);
            for r in [at.base, at.idx] {
                if r.is_v() {
                    self.last[r.v()] = self.last[r.v()].max(last);
                }
            }
            return;
        }
        let Some(disp) = at.disp.checked_add(x.disp) else { return };
        at.disp = disp;
        // Both ends of the sum would stay a little longer.
        let on = |r: R| r.is_v() && (self.last[r.v()] > k || m.succs(b).iter().any(|e| l.is_live_in(e.to as usize, r.v()) || edge_args(m, e).contains(&r)));
        // (Worth it for the number that a jump waits for: each wrong guess is known that much sooner.)
        let decides = || k == n + 1 && m.insts[k as usize + 1..bl.end.min(k + 6) as usize].iter().any(|c| matches!(c.op, O::CMP | O::TEST) && [c.a, c.b].contains(&x.d));
        if at.base.is_v() && !on(at.base) && !on(at.idx) && !decides() {
            return;
        }
        // The addition overwrites the flags: they must not have been set in between.
        if i.op == O::ADD && m.insts[n as usize + 1..=k as usize].iter().any(|x| x.op.flags().any(OFl::SETS | OFl::IMPL) || x.op.is_vec() && x.op.shape() == Shape::Flags) {
            return;
        }
        let mut gone = !on(i.d);
        m.insts[k as usize] = x.mem(at);
        m.insts[n as usize..=k as usize].rotate_left(1);
        // The next load from there, a few instructions later, does not wait for the sum either.
        let full = Addr { disp: if i.op == O::LEA { i.disp } else { 0 }, ..at };
        for u in k + 1..(k + 9).min(bl.end) {
            let x = m.insts[u as usize];
            if !x.uses().contains(&i.d) && x.op != O::PCOPY {
                continue;
            }
            if loads(&x) && x.base == i.d && x.idx.is_none() && ![x.a, x.b].contains(&i.d) && let Some(disp) = full.disp.checked_add(x.disp) {
                m.insts[u as usize] = x.mem(Addr { disp, ..full });
                for r in [full.base, full.idx] {
                    if r.is_v() && (self.last[r.v()] < u || self.last[r.v()] == NONE) {
                        self.last[r.v()] = u;
                    }
                }
                gone |= !stays && self.last[i.d.v()] == u;
            }
            break;
        }
        if gone {
            m.insts[k as usize] = MInst::new(O::NOP, Size::D);
        }
        // First and last readers in these few instructions.
        let mut seen: [(R, u32, u32); 16] = [(R::NONE, 0, 0); 16];
        for u in n..=k {
            each_use(m, &m.insts[u as usize], |r| {
                if let Some(s) = seen.iter_mut().find(|s| s.0 == r || s.0.is_none()) {
                    *s = (r, if s.0.is_none() { u } else { s.1 }, u);
                }
            });
        }
        for (r, first, last) in seen.into_iter().take_while(|s| s.0.is_some()) {
            if self.first[r.v()] >= n {
                self.first[r.v()] = first;
            }
            if self.last[r.v()] <= k {
                self.last[r.v()] = last;
            }
        }
    }
    pub fn run(&mut self, m: &mut MFunc, l: &Live) {
        self.first.clear();
        self.first.resize(m.vregs.len(), NONE);
        self.last.clear();
        self.last.resize(m.vregs.len(), NONE);
        let mut met: Vec<u32> = Vec::new();
        for b in 0..m.blocks.len() {
            let bl = m.blocks[b];
            let sums = |i: &MInst| i.size() == Size::Q && (i.op == O::LEA && i.idx.is_v() || i.op == O::ADD && i.a.is_v() && i.b.is_v());
            let mut any = [false; 2];
            m.insts[bl.first as usize..bl.end as usize].iter().for_each(|i| any = [any[0] | step(i).is_some(), any[1] | sums(i)]);
            if any == [false; 2] {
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
            if any[1] {
                for n in (bl.first..bl.end).rev() {
                    self.early(m, l, b, n);
                }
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
