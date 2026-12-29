//! Clean-ups on the final code, block by block: zeros with xor, comparisons next to their branch, copies nobody needs.
use crate::finish::Fin;
use crate::mir::*;

/// Registers an instruction of the final code reads and writes (memory operands included).
fn effects(m: &MFunc, i: &MInst) -> (Mask, Mask) {
    let (mut u, d, c) = m.implicit(i);
    let mut d = d | c;
    for r in i.uses() {
        if r.is_p() {
            u |= r.bit();
        }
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

pub fn run(m: &MFunc, f: &mut Fin) {
    for b in 0..f.blocks.len() {
        let bl = f.blocks[b];
        let insts = &mut f.insts[bl.first as usize..bl.end as usize];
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
            if fl.has(OFl::SETS) {
                live = false;
            }
            if fl.has(OFl::READS) {
                live = true;
            }
        }
    }
}
