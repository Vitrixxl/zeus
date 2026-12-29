//! `while (a[i] < x) i++;` tests at the bottom of the loop, where the next `i` is computed already: if the loop ends, it is the old one that is wanted, so
//! both live at the same time, two registers and a copy at each turn. Counting before anything else needs one: the variable starts one step behind,
//! and its value after the step is the only one that is read.
use crate::an::Analyses;
use zeus_ir::{Block, Fl, Func, Inst, Op, Val};
use zeus_opt::fwd::Fwd;

/// The step of `n`, when it is `p` plus a constant.
fn step(f: &Func, n: Val, p: Val) -> Option<i64> {
    let i = f.inst(n);
    match i.op {
        Op::Add if i.va() == p => f.as_sconst(i.vb()),
        Op::Gep if i.va() == p && i.vb().is_none() => Some(i.disp() as i64),
        _ => None,
    }
    .filter(|&c| c != 0 && c as i32 as i64 == c && c != i32::MIN as i64)
}

/// The comparison the jump at the end of a block reads.
fn test(f: &Func, b: Block) -> Option<Val> {
    let i = f.inst(f.term(b));
    (i.op == Op::CondBr && f.block_of(i.va()) == b).then(|| i.va())
}

/// `v - c`, before the instruction `at`.
fn less(f: &mut Func, v: Val, c: i64, at: Val) -> Val {
    let i = *f.inst(v);
    let ty = f.ty(v);
    if !ty.is_ptr() {
        if let Some(k) = f.as_iconst(v) {
            return f.iconst(ty, k.wrapping_sub(c as u64));
        }
        let (x, k) = match i.op {
            Op::Add if f.as_iconst(i.vb()).is_some() => (i.va(), f.as_iconst(i.vb()).unwrap()),
            _ => (v, 0),
        };
        let k = f.iconst(ty, k.wrapping_sub(c as u64));
        return if f.as_iconst(k) == Some(0) { x } else { f.insert_before(at, Inst::bin(Op::Add, ty, x, k)) };
    }
    match i.op {
        Op::SymAddr => f.sym_addr(zeus_ir::Sym(i.a), i.sym_off().wrapping_sub(c)),
        Op::Gep if i32::try_from(i.disp() as i64 - c).is_ok() => {
            let d = (i.disp() as i64 - c) as i32;
            if d == 0 && i.vb().is_none() {
                return i.va();
            }
            f.insert_before(at, Inst { c: d as u32, flags: Fl(0), ..i })
        }
        _ => f.insert_before(at, Inst::offset(v, -c as i32)),
    }
}

/// The control flow stays, and `an` stays right.
pub fn run(f: &mut Func, an: &Analyses, fwd: &mut Fwd) -> bool {
    fwd.reset();
    // Users of every value: how many, and those out of the loop of the value.
    let mut uses = vec![0u32; f.insts.len()];
    let mut out: Vec<(Val, Block)> = Vec::new();
    let away = |f: &Func, o: Val, at: Block| {
        let d = f.block_of(o);
        f.op(o) == Op::Phi && !d.is_none() && an.loops.of[d.ix()] != u32::MAX && an.header(an.loops.of[d.ix()]) == d && !an.loops.contains(an.loops.of[d.ix()], at)
    };
    for &b in &an.cfg.rpo {
        for v in f.block_insts(b) {
            if f.op(v) == Op::Phi {
                for (o, p) in f.phi_pairs(v) {
                    uses[o.ix()] += 1;
                    // Read at the end of the block it comes from.
                    if away(f, o, b) {
                        out.push((o, p));
                    }
                }
            } else {
                f.each_operand(v, |o| {
                    uses[o.ix()] += 1;
                    if away(f, o, b) {
                        out.push((o, b));
                    }
                });
            }
        }
    }
    if out.is_empty() {
        return false;
    }
    let mut kept: Vec<(Val, Val)> = Vec::new();
    // (reader, variable, displacement from the old value)
    let mut early: Vec<(Val, Val, i32)> = Vec::new();
    for l in 0..an.loops.loops.len() as u32 {
        let (Some(pre), Some(latch)) = (an.preheader(l), an.latch(l)) else { continue };
        let h = an.header(l);
        let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
        for p in phis {
            let ty = f.ty(p);
            if !(ty.is_ptr() || ty.is_int() && ty.bits() <= 64) {
                continue;
            }
            let Some(n) = f.phi_from(p, latch) else { continue };
            if uses[n.ix()] != 1 || f.block_of(n).is_none() || an.loops.of[f.block_of(n).ix()] != l {
                continue;
            }
            let Some(c) = step(f, n, p) else { continue };
            // Is the old value read after a way out that comes after the step?
            let b = f.block_of(n);
            let late: Vec<(Block, Block)> = an.exits(l).filter(|e| an.dom.dominates(b, e.0)).collect();
            let read = out.iter().any(|&(v, at)| v == p && late.iter().any(|&(e, x)| at == e || an.dom.dominates(x, at)));
            if !read {
                continue;
            }
            let end = f.term(pre);
            let start = f.phi_from(p, pre).unwrap();
            let start = less(f, start, c, end);
            crate::set_phi_from(f, p, pre, start);
            // Loads at the start of the loop reach one step further from the old value, and need not wait for the addition: what they read often
            // decides a jump nobody can predict.
            let mut at = f.first_non_phi(h);
            loop {
                if at == n {
                    at = f.next(at);
                    continue;
                }
                let i = *f.inst(at);
                let mut reads = false;
                f.each_operand(at, |o| reads |= o == p);
                if f.op(at).is_term() || Some(at) == test(f, h) {
                    break;
                }
                if reads {
                    let scale = if i.op == Op::Gep && i.va() == p && i.vb() != p { 1 } else { i.sub as i64 };
                    let far = (i.disp() as i64).checked_add(c.wrapping_mul(scale)).and_then(|d| i32::try_from(d).ok());
                    match i.op {
                        Op::Load if i.va() == p => early.push((at, p, c as i32)),
                        Op::Gep if ty.bits() == 64 && (i.va() == p) != (i.vb() == p) && far.is_some() => early.push((at, p, far.unwrap())),
                        _ => break,
                    }
                }
                at = f.next(at);
            }
            if at != n {
                f.move_before(at, n);
            }
            f.inst_mut(n).flags = Fl(0);
            fwd.set(p, n);
            kept.push((n, p));
        }
    }
    if kept.is_empty() {
        return false;
    }
    fwd.apply(f);
    // The step itself reads the old one.
    for &(n, p) in &kept {
        f.inst_mut(n).a = p.0;
    }
    for (v, p, disp) in early {
        let n = kept.iter().find(|k| k.1 == p).unwrap().0;
        if f.op(v) == Op::Load {
            let q = f.insert_before(v, Inst::offset(p, disp));
            f.inst_mut(v).a = q.0;
        } else {
            f.map_operands(v, |o| if o == n { p } else { o });
            let i = f.inst_mut(v);
            (i.c, i.flags) = (disp as u32, Fl(0));
        }
    }
    true
}
