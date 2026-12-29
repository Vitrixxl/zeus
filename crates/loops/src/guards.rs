//! Branches decided by one that dominates them: rotated nested loops all start with the same "is there anything to do".
use crate::an::{Analyses, Cx};
use crate::scev::Scev;
use zeus_ir::{Block, Ctx, Func, IPred, Op, Ty, Val};

/// Branches looked at on the way up.
const UP: u32 = 24;

/// Does `a p b` being true give the answer of `a q b`?
fn implies(p: IPred, q: IPred) -> Option<bool> {
    use IPred::*;
    if p == q {
        return Some(true);
    }
    if p == q.inverse() {
        return Some(false);
    }
    // On the pairs (less, equal, greater), signed and unsigned apart; equality belongs to both.
    let cases = |x: IPred| match x {
        Eq => 0b010,
        Ne => 0b101,
        Ult | Slt => 0b001,
        Ule | Sle => 0b011,
        Ugt | Sgt => 0b100,
        Uge | Sge => 0b110,
    };
    let equal = |x: IPred| matches!(x, Eq | Ne);
    if !equal(p) && !equal(q) && p.is_signed() != q.is_signed() {
        return None;
    }
    let (a, b) = (cases(p), cases(q));
    if a & !b == 0 {
        Some(true)
    } else if a & b == 0 {
        Some(false)
    } else {
        None
    }
}

/// Replaces the conditions already decided. The branches stay: [`crate::unswitch::fold_branches`] removes them.
pub fn run(f: &mut Func, an: &Analyses) -> bool {
    let mut found: Vec<(Val, bool)> = Vec::new();
    for &b in &an.cfg.rpo {
        let t = f.term(b);
        let i = f.inst(t);
        if i.op != Op::CondBr || i.b == i.c || f.op(i.va()) != Op::ICmp {
            continue;
        }
        let c = i.va();
        let ci = *f.inst(c);
        let (mut x, mut left) = (b, UP);
        while x != f.entry() && left > 0 {
            left -= 1;
            let d = an.dom.idom[x.ix()];
            if an.cfg.preds(x) == [d] {
                let di = f.inst(f.term(d));
                if di.op == Op::CondBr && di.b != di.c {
                    let truth = di.b == x.0;
                    let o = f.inst(di.va());
                    let known = if di.va() == c {
                        Some(truth)
                    } else if o.op == Op::ICmp {
                        let p = if truth { o.ipred() } else { o.ipred().inverse() };
                        if (o.a, o.b) == (ci.a, ci.b) {
                            implies(p, ci.ipred())
                        } else if (o.b, o.a) == (ci.a, ci.b) {
                            implies(p.swapped(), ci.ipred())
                        } else {
                            None
                        }
                    } else {
                        None
                    };
                    if let Some(k) = known {
                        found.push((t, k));
                        break;
                    }
                }
            }
            x = d;
        }
    }
    for &(t, k) in &found {
        let k = f.iconst(Ty::I1, k as u64);
        f.inst_mut(t).a = k.0;
    }
    !found.is_empty()
}

/// The test in front of each loop, with all that is known of its operands.
pub fn before_loops(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev) -> bool {
    let mut found: Vec<(Val, bool)> = Vec::new();
    for l in 0..an.loops.loops.len() as u32 {
        let Some(pre) = an.preheader(l) else { continue };
        let g: Block = an.dom.idom[pre.ix()];
        let t = f.term(g);
        let i = f.inst(t);
        if i.op != Op::CondBr || i.b == i.c || f.op(i.va()) != Op::ICmp {
            continue;
        }
        let c = *f.inst(i.va());
        if !Scev::handles(f, c.va()) {
            continue;
        }
        let cx = Cx { ctx, f, an };
        let (a, b) = (se.at(cx, c.va(), g), se.at(cx, c.vb(), g));
        if let Some(k) = se.known(cx, c.ipred(), a, b, g) {
            found.push((t, k));
        }
    }
    for &(t, k) in &found {
        let k = f.iconst(Ty::I1, k as u64);
        f.inst_mut(t).a = k.0;
    }
    !found.is_empty()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn implication() {
        for &p in IPred::ALL {
            for &q in IPred::ALL {
                let r = implies(p, q);
                let pairs = (0..8u64).flat_map(|a| (0..8u64).map(move |b| (a, b))).filter(|&(a, b)| p.eval(a, b, 3));
                if let Some(r) = r {
                    assert!(pairs.clone().all(|(a, b)| q.eval(a, b, 3) == r), "{p:?} {q:?}");
                }
            }
        }
        assert_eq!(implies(IPred::Slt, IPred::Ne), Some(true));
        assert_eq!(implies(IPred::Ugt, IPred::Eq), Some(false));
    }
}
