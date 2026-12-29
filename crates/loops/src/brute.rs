//! Runs a loop at compile time, when it starts from constants and only computes on them.
use crate::an::{Cx, NO_LOOP};
use zeus_ir::{Block, Op, Val, sext, trunc};

const MAX_RUNS: u64 = 128;
const MAX_INSTS: usize = 24;

/// How many times the back edge of `l` is taken, for a loop of any shape of recurrence (x = x * 3, x >>= 1...) whose first
/// exit tested at every iteration only depends on constants.
pub fn count(cx: Cx, l: u32) -> Option<u64> {
    let latch = cx.an.latch(l)?;
    let from = cx.an.entering(l)?;
    let h = cx.an.header(l);
    let mut exits = cx.an.exits(l).filter(|e| cx.an.dom.dominates(e.0, latch) && cx.an.loops.of[e.0.ix()] == l);
    let (b, to) = exits.next()?;
    if exits.next().is_some() {
        return None;
    }
    let t = *cx.f.inst(cx.f.term(b));
    if t.op != Op::CondBr || t.b == t.c {
        return None;
    }
    // The instructions the condition needs, operands first; then those of the phis it reads.
    let mut slice: Vec<Val> = Vec::new();
    let mut phis: Vec<(Val, Val, u64)> = Vec::new();
    gather(cx, l, h, t.va(), &mut slice, &mut phis, from, latch)?;
    let mut i = 0;
    while i < phis.len() {
        let next = phis[i].1;
        gather(cx, l, h, next, &mut slice, &mut phis, from, latch)?;
        i += 1;
    }
    if phis.is_empty() {
        return None;
    }
    // Operands before users: the walk above gives that order within each gathering, and phis are read from their own list.
    let mut vals = vec![0u64; slice.len()];
    for n in 0..MAX_RUNS {
        for i in 0..slice.len() {
            vals[i] = eval(cx, slice[i], &|v| {
                read(cx, v, &slice, &vals, &phis)
            })?;
        }
        let get = |v: Val| read(cx, v, &slice, &vals, &phis);
        let c = get(t.va())? & 1 != 0;
        if (if c { t.b } else { t.c }) == to.0 {
            return Some(n);
        }
        let next: Option<Vec<u64>> = phis.iter().map(|p| get(p.1)).collect();
        for (p, v) in phis.iter_mut().zip(next?) {
            p.2 = v;
        }
    }
    None
}

fn read(cx: Cx, v: Val, slice: &[Val], vals: &[u64], phis: &[(Val, Val, u64)]) -> Option<u64> {
    if let Some(k) = cx.f.as_iconst(v) {
        return Some(k);
    }
    if let Some(p) = phis.iter().find(|p| p.0 == v) {
        return Some(p.2);
    }
    slice.iter().position(|&s| s == v).map(|i| vals[i])
}

#[allow(clippy::too_many_arguments)]
fn gather(
    cx: Cx,
    l: u32,
    h: Block,
    v: Val,
    slice: &mut Vec<Val>,
    phis: &mut Vec<(Val, Val, u64)>,
    from: Block,
    latch: Block,
) -> Option<()> {
    let f = cx.f;
    if f.as_iconst(v).is_some() || slice.contains(&v) || phis.iter().any(|p| p.0 == v) {
        return Some(());
    }
    let i = *f.inst(v);
    if !i.ty.is_int() || i.ty.bits() > 64 || slice.len() + phis.len() >= MAX_INSTS || !cx.an.defined_in(f, v, l) {
        return None;
    }
    if i.op == Op::Phi {
        if f.block_of(v) != h || cx.an.loops.of[h.ix()] == NO_LOOP {
            return None;
        }
        let k = f.as_iconst(f.phi_from(v, from)?)?;
        phis.push((v, f.phi_from(v, latch)?, k));
        return Some(());
    }
    if !(i.op.is_int_bin() || matches!(i.op, Op::ICmp | Op::Select | Op::Trunc | Op::ZExt | Op::SExt)) {
        return None;
    }
    // A chain of at most MAX_INSTS: the recursion is that deep at most.
    let mut ok = Some(());
    f.each_operand(v, |o| {
        if ok.is_some() {
            ok = gather(cx, l, h, o, slice, phis, from, latch);
        }
    });
    ok?;
    if !slice.contains(&v) {
        slice.push(v);
    }
    Some(())
}

/// One integer instruction of 64 bits or less. `None` for poison, traps and what is not handled.
pub(crate) fn eval(cx: Cx, v: Val, get: &dyn Fn(Val) -> Option<u64>) -> Option<u64> {
    let i = cx.f.inst(v);
    let bits = i.ty.bits();
    let a = get(i.va())?;
    let from = cx.f.ty(i.va()).bits();
    Some(match i.op {
        Op::Trunc => trunc(a, bits),
        Op::ZExt => a,
        Op::SExt => trunc(sext(a, from) as u64, bits),
        Op::Select => get(if a & 1 != 0 { i.vb() } else { i.vc() })?,
        Op::ICmp => i.ipred().eval(a, get(i.vb())?, from) as u64,
        _ => {
            let b = get(i.vb())?;
            let (sa, sb) = (sext(a, bits), sext(b, bits));
            let r = match i.op {
                Op::Add => a.wrapping_add(b),
                Op::Sub => a.wrapping_sub(b),
                Op::Mul => a.wrapping_mul(b),
                Op::And => a & b,
                Op::Or => a | b,
                Op::Xor => a ^ b,
                Op::Shl if b < bits as u64 => a << b,
                Op::LShr if b < bits as u64 => a >> b,
                Op::AShr if b < bits as u64 => (sa >> b) as u64,
                Op::UDiv if b != 0 => a / b,
                Op::URem if b != 0 => a % b,
                Op::SDiv if b != 0 && sb != -1 => (sa / sb) as u64,
                Op::SRem if b != 0 && sb != -1 => (sa % sb) as u64,
                _ => return None,
            };
            trunc(r, bits)
        }
    })
}
