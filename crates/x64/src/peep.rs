//! Clean-ups on the final code, block by block: zeros with xor, comparisons next to their branch, copies nobody needs.
use crate::finish::Fin;
use crate::mir::*;
use zeus_obj::Size;

/// Registers an instruction of the final code reads and writes (memory operands included).
fn effects(m: &MFunc, i: &MInst) -> (Mask, Mask) {
    let (mut u, d, c) = m.implicit(i);
    let mut d = d | c;
    for r in i.uses() {
        if r.is_p() {
            u |= r.bit();
        }
    }
    if i.op == O::XCHG && i.b.is_p() && !i.has(MFl::MEM) {
        d |= i.b.bit();
    }
    if i.d.is_p() {
        d |= i.d.bit();
        // The destination is also an operand.
        if i.op.is_vec() && i.op.shape() == Shape::Fma {
            u |= i.d.bit();
        }
    }
    (u, d)
}

/// Can be moved over a comparison: neither flags nor memory written.
fn is_move(i: &MInst) -> bool {
    matches!(i.op, O::COPY | O::MOVI | O::LEA | O::LD | O::MOVZX | O::MOVSX | O::VZERO)
        || i.op.is_vec() && i.op.shape() == Shape::V2 && !i.op.vop().row().flags.has(zeus_obj::vec::VFl::GR)
}

/// Comparisons and arithmetic that the processor fuses with the jump right after them.
fn fuses(i: &MInst) -> bool {
    matches!(i.op, O::CMP | O::TEST | O::CMPM | O::ADD | O::SUB | O::AND) && !(i.has(MFl::MEM) && i.has(MFl::IMM))
}

/// Where a value comes from or goes: a register, 32 + a slot, or `CONST` + a small constant.
fn place(r: R) -> u32 {
    r.0
}
const CONST: u32 = 1 << 31;
fn slot_of(i: &MInst) -> Option<u32> {
    (i.base == R::SLOT && i.has(MFl::MEM)).then(|| 32 + i.disp as u32)
}
/// A copy as (to, from, bytes): between registers, or with a spill slot.
fn copy_of(i: &MInst) -> Option<(u32, u32, u8)> {
    use zeus_obj::V;
    let sz = |i: &MInst| i.size().bytes() as u8;
    match i.op {
        O::COPY => Some((place(i.d), place(i.a), sz(i))),
        // (The whole register, whatever the size of the instruction.)
        O::MOVI if i.disp == 0 && i.imm >= 0 => Some((place(i.d), CONST + i.imm as u32, 8)),
        O::LD => slot_of(i).map(|s| (place(i.d), s, sz(i))),
        O::ST if !i.has(MFl::IMM) => slot_of(i).map(|s| (s, place(i.a), sz(i))),
        o if o.is_vec() && matches!(o.vop(), V::Movaps | V::Movups | V::Movsd | V::Movss) => {
            let n = match o.vop() {
                V::Movsd => 8,
                V::Movss => 4,
                _ if i.has(MFl::Y) => 32,
                _ => 16,
            };
            match o.shape() {
                Shape::V2 if i.b.is_p() && !i.has(MFl::MEM) => Some((place(i.d), place(i.b), n)),
                Shape::V2 => slot_of(i).map(|s| (place(i.d), s, n)),
                Shape::Store => slot_of(i).map(|s| (s, place(i.a), n)),
                _ => None,
            }
        }
        _ => None,
    }
}

/// Drops copies, constants, stores and reloads of what is already there. Follows blocks that have a single way in from what is known at the
/// end of the block before.
fn same_places(m: &MFunc, f: &mut Fin) {
    const NONE: u32 = u32::MAX;
    let n = f.blocks.len();
    // The only predecessor of each block, or NONE.
    let mut from = vec![(NONE, 0u32); n];
    let ways = |f: &Fin, b: usize| -> Vec<u32> {
        let bl = &f.blocks[b];
        match bl.term {
            Term::End if b < m.blocks.len() => (m.blocks[b].succs.0..m.blocks[b].succs.1).map(|e| f.edge_to[e as usize]).collect(),
            Term::End => Vec::new(),
            Term::Jmp => vec![bl.to[0]],
            _ => bl.to.iter().copied().filter(|&t| t != NONE).collect(),
        }
    };
    for b in 0..n {
        for t in ways(f, b) {
            from[t as usize] = (b as u32, from[t as usize].1 + 1);
        }
    }
    let mut ends: Vec<Option<Vec<(u32, u32, u8)>>> = vec![None; n];
    let mut todo: Vec<u32> = Vec::new();
    for start in 0..n {
        if ends[start].is_some() {
            continue;
        }
        // From the top of its tree of single predecessors.
        todo.clear();
        let mut b = start;
        loop {
            todo.push(b as u32);
            let (p, k) = from[b];
            if k != 1 || p as usize == b || todo.contains(&p) || ends[p as usize].is_some() || todo.len() > 200 {
                break;
            }
            b = p as usize;
        }
        while let Some(b) = todo.pop() {
            let b = b as usize;
            let bl = f.blocks[b];
            let (p, k) = from[b];
            // (An unwinder or a jump through an address changes registers on the way.)
            let straight = k == 1 && bl.pad.is_none() && !matches!(f.blocks[p as usize].term, Term::Invoke);
            let mut eq: Vec<(u32, u32, u8)> = if straight { ends[p as usize].clone().unwrap_or_default() } else { Vec::new() };
            for i in &mut f.insts[bl.first as usize..bl.end as usize] {
                if let Some((to, src, size)) = copy_of(i) {
                    let same = |a: u32, b: u32| eq.iter().any(|x| x.0 == a && x.1 == b && x.2 == size);
                    // (Back in the register it came from, a 32-bit copy would still clear the top half.)
                    let back = size != 4 || to >= 16 || src >= 32;
                    if to == src && size >= 8 || same(to, src) || back && same(src, to) {
                        *i = MInst::new(O::NOP, i.size());
                        continue;
                    }
                    // What was equal to the source is now also equal to the target.
                    let more: Vec<u32> = eq.iter().filter(|x| x.1 == src && x.2 == size && x.0 != to).map(|x| x.0).collect();
                    let also: Vec<u32> = eq.iter().filter(|x| x.0 == src && x.2 == size && x.1 != to).map(|x| x.1).collect();
                    eq.retain(|x| x.0 != to && x.1 != to);
                    if eq.len() < 48 {
                        eq.push((to, src, size));
                        eq.extend(more.into_iter().chain(also).map(|o| (to, o, size)));
                    }
                    continue;
                }
                let (_, d) = effects(m, i);
                if d != 0 {
                    eq.retain(|x| (x.0 >= 32 || d >> x.0 & 1 == 0) && (x.1 >= 32 || d >> x.1 & 1 == 0));
                }
                // Another kind of store in a slot (none exists today) would end what is known of it.
                if let (Some(s), true) = (slot_of(i), i.op.flags().has(OFl::STORES)) {
                    eq.retain(|x| x.0 != s && x.1 != s);
                }
            }
            ends[b] = Some(eq);
        }
    }
    f.squeeze();
}

/// `mov r11, [table]; jmp r11` at the end of a function: `jmp [table]`. The address must still be there once the registers of the caller are back, and must not be in the frame.
fn jump_through(m: &MFunc, insts: &mut [MInst]) {
    let Some((j, rest)) = insts.split_last_mut() else { return };
    if j.op != O::TAILCALL || !j.a.is_p() || j.has(MFl::MEM) || m.alloca_size != 0 || m.dynamic {
        return;
    }
    let (mut written, mut stored) = (0, false);
    for k in (0..rest.len()).rev().take(12) {
        let i = rest[k];
        if i.op == O::LD && i.size() == Size::Q && i.d == j.a && i.has(MFl::MEM) {
            let plain = |r: R| r.is_none() || r.is_p() && r.bit() & (m.kept | written | 1 << 4 | 1 << 5) == 0;
            // (A table at a fixed address, or a register that nobody has written since.)
            if !stored && plain(i.base) && (plain(i.idx) || i.idx.as_sym().is_some()) {
                *j = MInst { a: R::NONE, ..j.mem(i.addr()) };
                rest[k] = MInst::new(O::NOP, Size::Q);
            }
            return;
        }
        let (u, d) = effects(m, &i);
        if (u | d) & j.a.bit() != 0 {
            return;
        }
        written |= d;
        stored |= i.op.flags().any(OFl::STORES | OFl::IMPL);
    }
}

pub fn run(m: &MFunc, f: &mut Fin) {
    same_places(m, f);
    for b in 0..f.blocks.len() {
        let bl = f.blocks[b];
        let insts = &mut f.insts[bl.first as usize..bl.end as usize];
        jump_through(m, insts);
        let branch = matches!(bl.term, Term::If(_) | Term::IfOeq);
        if branch {
            // The last instruction that sets the flags, and only moves after it: they go first when they can.
            if let Some(k) = insts.iter().rposition(|i| i.op.flags().has(OFl::SETS) || i.op.is_vec() && i.op.shape() == Shape::Flags)
                && k + 1 < insts.len()
                && fuses(&insts[k])
                && insts[k + 1..].iter().all(is_move)
            {
                let (mut u, mut d) = effects(m, &insts[k]);
                let mut at = k;
                for n in k + 1..insts.len() {
                    let (iu, id) = effects(m, &insts[n]);
                    if id & (u | d) == 0 && iu & d == 0 {
                        insts[at..=n].rotate_right(1);
                        at += 1;
                    } else {
                        // It stays after: what follows must not cross it either.
                        u |= iu;
                        d |= id;
                    }
                }
            }
        }
        // Zeros, where nobody waits for the flags.
        let mut live = branch;
        for i in insts.iter_mut().rev() {
            let fl = i.op.flags();
            if i.op == O::MOVI && i.imm == 0 && i.disp == 0 && !live {
                i.op = O::ZERO;
                continue;
            }
            // x * 2 is x + x: one cycle instead of two for `lea`, and a displacement of one byte.
            if (i.op == O::LEA || i.has(MFl::MEM)) && i.base.is_none() && i.idx.is_p() && i.addr().scale == 1 {
                *i = i.mem(Addr { base: i.idx, scale: 0, ..i.addr() });
            }
            // A processor adds a small constant to 64 bits when it renames the registers, for nothing: not with `lea`.
            if i.op == O::LEA && i.size() == Size::Q && !live && i.base == i.d && i.d.is_p() && i.idx.is_none() && (-1024..1024).contains(&i.disp) && i.disp != 0 {
                *i = MInst::new(O::ADD, Size::Q).d(i.d).a(i.d).i(i.disp);
                live = false;
                continue;
            }
            if fl.has(OFl::SETS) {
                live = false;
            }
            if fl.has(OFl::READS) {
                live = true;
            }
        }
    }
}
