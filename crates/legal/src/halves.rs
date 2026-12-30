//! A 64-bit counter and `trunc(i) + c`, when i steps by c: that is the low half of its next value, not a second number to compute at each turn. After the last loop pass,
//! which looks for counters as they were.
use zeus_ir::*;

/// `trunc(x) + c`, x a counter that steps by c: its step.
fn step_of(f: &Func, v: Val) -> Option<Val> {
    let i = f.inst(v);
    if i.op != Op::Add || i.ty != Ty::I32 || f.op(i.va()) != Op::Trunc {
        return None;
    }
    let x = f.inst(i.va()).va();
    let c = f.as_sconst(i.vb())?;
    if f.op(x) != Op::Phi || f.ty(x) != Ty::I64 {
        return None;
    }
    f.phi_pairs(x).map(|p| p.0).find(|&n| {
        let k = f.inst(n);
        k.op == Op::Add && k.va() == x && f.as_sconst(k.vb()) == Some(c)
    })
}

pub fn run(f: &mut Func) -> bool {
    let mut found: Vec<(Val, Val, bool)> = Vec::new();
    for &b in &f.layout {
        let mut v = f.first(b);
        while v.is_some() {
            if let Some(n) = step_of(f, v) {
                found.push((v, n, false));
            }
            v = f.next(v);
        }
    }
    if found.is_empty() {
        return false;
    }
    // What only a phi reads is computed on the way there (x64, `exits.rs`).
    for &b in &f.layout {
        let mut v = f.first_non_phi(b);
        while v.is_some() {
            f.each_operand(v, |o| found.iter_mut().filter(|x| x.0 == o).for_each(|x| x.2 = true));
            v = f.next(v);
        }
    }
    let mut dom = None;
    let mut changed = false;
    for (v, next, read) in found {
        let (home, b) = (f.block_of(next), f.block_of(v));
        if !read || home.is_none() {
            continue;
        }
        if home == b {
            // First there: it only reads the counter.
            let mut k = f.next(v);
            while k.is_some() && k != next {
                k = f.next(k);
            }
            if k.is_some() {
                f.move_before(v, next);
            }
        } else if !dom.get_or_insert_with(|| Dom::new(&Cfg::new(f))).dominates(home, b) {
            continue;
        }
        let i = *f.inst(v);
        let cut = f.inst(i.va()).flags;
        // The step now runs, or is read, where it did not: it must not overflow where the 32-bit one was right.
        let up = f.as_sconst(i.vb()).is_some_and(|d| d >= 0);
        let mut keep = f.inst(next).flags;
        if !cut.any(Fl::NUW | Fl::NSW) {
            keep = keep.without(Fl::NSW);
        }
        if !(up && cut.has(Fl::NUW)) {
            keep = keep.without(Fl::NUW);
        }
        f.inst_mut(next).flags = keep;
        *f.inst_mut(v) = Inst::un(Op::Trunc, Ty::I32, next);
        changed = true;
    }
    changed
}
