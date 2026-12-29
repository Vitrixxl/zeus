//! Runs a loop at compile time, when it starts from constants and only computes on them.
use crate::an::{Cx, NO_LOOP};
use zeus_ir::{Block, Fl, Op, Order, Sym, Ty, Val, sext, trunc};
use zeus_opt::fold;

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
        let first = f.phi_from(v, from)?;
        // Any value will do for an undefined one: the condition cannot depend on it.
        let k = if matches!(f.op(first), Op::Undef | Op::Poison) { 0 } else { f.as_iconst(first)? };
        phis.push((v, f.phi_from(v, latch)?, k));
        return Some(());
    }
    // A place in a constant, chosen by what the loop computes.
    if i.op == Op::Load {
        let (.., places) = place(cx, i.va())?;
        if i.flags.has(Fl::VOLATILE) || i.mem().order != Order::NotAtomic || i.ty.bits() % 8 != 0 {
            return None;
        }
        for (o, _) in places {
            gather(cx, l, h, o, slice, phis, from, latch)?;
        }
        if !slice.contains(&v) {
            slice.push(v);
        }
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

/// An address in a constant variable: the variable, an offset, and indices with their scales.
fn place(cx: Cx, mut p: Val) -> Option<(Sym, i64, Vec<(Val, i64)>)> {
    let f = cx.f;
    let (mut off, mut idx) = (0i64, Vec::new());
    for _ in 0..4 {
        let i = f.inst(p);
        match i.op {
            Op::SymAddr => {
                let s = Sym(i.a);
                fold::constant_data(cx.ctx, s)?;
                return Some((s, off.checked_add(i.sym_off())?, idx));
            }
            Op::Gep => {
                off = off.checked_add(i.disp() as i64)?;
                if i.vb().is_some() {
                    if f.ty(i.vb()) != Ty::I64 {
                        return None;
                    }
                    idx.push((i.vb(), i.sub as i64));
                }
                p = i.va();
            }
            _ => return None,
        }
    }
    None
}

/// One integer instruction of 64 bits or less. `None` for poison, traps and what is not handled.
pub(crate) fn eval(cx: Cx, v: Val, get: &dyn Fn(Val) -> Option<u64>) -> Option<u64> {
    let i = cx.f.inst(v);
    let bits = i.ty.bits();
    if i.op == Op::Load {
        let (s, mut off, idx) = place(cx, i.va())?;
        for (o, scale) in idx {
            off = off.checked_add((get(o)? as i64).checked_mul(scale)?)?;
        }
        let b = fold::constant_bytes(cx.ctx, s, off, bits as u64 / 8)?;
        return Some(b.iter().rev().fold(0, |v, &b| v << 8 | b as u64));
    }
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
