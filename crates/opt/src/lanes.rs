//! Lanes read one by one from a vector that was just loaded: loads of their own. To take an integer out of a vector register costs two operations, and a
//! wide load right after a narrow store into the same bytes waits for that store to leave.
use crate::fwd::Fwd;
use zeus_ir::*;

/// True if something changed. The loads nothing uses any more are left to the next cleaning.
pub fn run(f: &mut Func) -> bool {
    // (load, lane, extraction)
    let mut found: Vec<(Val, u32, Val)> = Vec::new();
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if i.op == Op::ExtractElt
                && let Some(k) = f.as_iconst(i.vb())
                && let l = f.inst(i.va())
                && l.op == Op::Load
                && !l.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL)
                && l.mem().order == Order::NotAtomic
                && k < l.ty.lanes() as u64
                && (i.ty.is_ptr() || i.ty.bits().is_multiple_of(8))
            {
                found.push((i.va(), k as u32, v));
            }
        }
    }
    if found.is_empty() {
        return false;
    }
    found.sort_unstable();
    let mut uses = vec![0u32; f.insts.len()];
    for k in 0..f.layout.len() {
        for v in f.block_insts(f.layout[k]) {
            f.each_operand(v, |o| uses[o.ix()] += 1);
        }
    }
    let mut fwd = Fwd::default();
    for group in found.chunk_by(|a, b| a.0 == b.0) {
        let load = group[0].0;
        let l = *f.inst(load);
        let home = f.block_of(load);
        // The vector goes away; if not, a lane of floats is there for free or almost.
        let all = uses[load.ix()] as usize == group.len();
        if !all && l.ty.scalar().is_float() || group.iter().any(|g| all && f.block_of(g.2) != home) {
            continue;
        }
        for lane in group.chunk_by(|a, b| a.1 == b.1) {
            if lane.iter().all(|g| f.block_of(g.2) != home) {
                continue;
            }
            let e = l.ty.scalar();
            let off = lane[0].1 * e.store_bytes();
            let mut at = l.va();
            if off != 0 {
                at = f.insert_before(load, Inst::offset(at, off as i32));
            }
            let mut mem = l.mem();
            if off != 0 {
                mem.align = mem.align.min(off.trailing_zeros() as u8);
            }
            let new = f.insert_before(load, Inst { c: l.c, flags: l.flags, ..Inst::load(e, at, mem) });
            for g in lane {
                fwd.set(g.2, new);
                f.remove(g.2);
            }
        }
    }
    fwd.apply(f);
    !fwd.is_empty()
}
