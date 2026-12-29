//! A value stored by one iteration and loaded back by the next one stays in a register: `a[i] = a[i - 1] + x` then waits for an addition,
//! not for the memory.
use crate::an::{Analyses, Cx};
use crate::expr::{Ex, Scev};
use crate::scev::always_goes_on;
use zeus_ir::{Block, Ctx, Fl, Func, Inst, Mem, Op, Order, Ty, Val};
use zeus_opt::alias::Alias;
use zeus_opt::fwd::Fwd;

/// An access of the loop, in the order of its blocks.
struct Access {
    v: Val,
    store: bool,
    ty: Ty,
    size: i64,
    /// Address at the first iteration and bytes per iteration, when that is known.
    at: Option<(Ex, i64)>,
    /// Runs at every iteration that does not leave before its end.
    always: bool,
}

/// Loops must be in form. The control flow stays.
pub fn run(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, alias: &mut Alias, fwd: &mut Fwd) -> bool {
    se.reset(f);
    fwd.reset();
    let mut ready = false;
    for l in 0..an.loops.loops.len() as u32 {
        if !an.is_innermost(l) {
            continue;
        }
        let (Some(pre), Some(latch)) = (an.preheader(l), an.latch(l)) else { continue };
        let Some(list) = accesses(ctx, f, an, se, l, latch) else { continue };
        let mut made = 0;
        for t in 0..list.len() {
            let Some(from) = source(&list, t, se) else { continue };
            if made >= 6 || !first_runs(ctx, f, an, l, list[t].v) {
                continue;
            }
            if !ready {
                alias.compute(ctx, f, &an.cfg);
                ready = true;
            }
            if !(0..list.len()).all(|w| w == from || harmless(ctx, f, alias, se, &list, t, from, w)) {
                continue;
            }
            let (load, start) = (list[t].v, list[t].at.unwrap().0);
            let end = f.term(pre);
            if !se.can_expand(Cx { ctx, f, an }, start, end) {
                continue;
            }
            // What it reads the first time, then what the store wrote.
            let p = se.expand(ctx, f, an, start, Ty::PTR, end);
            let i = *f.inst(load);
            let first = f.insert_before(end, Inst { c: 0, ..Inst::load(i.ty, p, Mem::plain(i.mem().align)) });
            let next = f.inst(list[from].v).va();
            let phi = f.phi(i.ty, &[(first, pre), (next, latch)]);
            let top = f.first(an.header(l));
            let phi = f.insert_before(top, phi);
            fwd.set(load, phi);
            f.remove(load);
            made += 1;
        }
    }
    let changed = !fwd.is_empty();
    fwd.apply(f);
    changed
}

fn accesses(ctx: &Ctx, f: &Func, an: &Analyses, se: &mut Scev, l: u32, latch: Block) -> Option<Vec<Access>> {
    let mut blocks = an.loops.loops[l as usize].blocks.clone();
    blocks.sort_unstable_by_key(|b| an.cfg.order[b.ix()]);
    let h = an.header(l);
    let cx = Cx { ctx, f, an };
    let mut out = Vec::new();
    let (mut loads, mut stores) = (0, 0);
    for &b in &blocks {
        let always = an.dom.dominates(b, latch);
        for v in f.block_insts(b) {
            let i = f.inst(v);
            let (ptr, ty) = match i.op {
                Op::Load => (i.va(), i.ty),
                Op::Store => (i.vb(), f.ty(i.va())),
                Op::MemCpy | Op::MemMove | Op::MemSet | Op::CmpXchg | Op::AtomicRmw | Op::Fence | Op::VaArg => return None,
                Op::Call | Op::Asm | Op::Invoke => return None,
                Op::Intrin if !zeus_ir::Intrinsic::from(i.sub).is_pure() => return None,
                _ => continue,
            };
            if i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) || i.mem().order != Order::NotAtomic || out.len() >= 40 {
                return None;
            }
            let e = se.of(cx, ptr);
            let at = se.affine_in(e, h).and_then(|(s, t)| Some((s, se.as_sconst(t)?)));
            let store = i.op == Op::Store;
            loads += !store as u32;
            stores += store as u32;
            out.push(Access { v, store, ty, size: ty.store_bytes() as i64, at, always });
        }
    }
    (loads > 0 && stores > 0).then_some(out)
}

/// The store that writes, at each iteration, what the load `t` reads at the next one.
fn source(list: &[Access], t: usize, se: &Scev) -> Option<usize> {
    let load = &list[t];
    let (start, step) = load.at?;
    if load.store || step.abs() < load.size {
        return None;
    }
    // The last one of them in the iteration.
    (0..list.len()).rev().find(|&x| {
        let s = &list[x];
        s.store
            && s.always
            && s.ty == load.ty
            && s.at.is_some_and(|(b, k)| k == step && se.const_distance(b, start).is_some_and(|d| d as i64 == step))
    })
}

/// Does access `w` leave alone what `t` will read, between the store `from` of the iteration before and `t`?
#[allow(clippy::too_many_arguments)]
fn harmless(ctx: &Ctx, f: &Func, alias: &Alias, se: &Scev, list: &[Access], t: usize, from: usize, w: usize) -> bool {
    let (a, x) = (&list[w], &list[t]);
    if !a.store {
        return true;
    }
    let (start, step) = x.at.unwrap();
    if let Some((b, k)) = a.at
        && k == step
        && let Some(d) = se.const_distance(b, start)
    {
        // It writes at iteration j what is `d + (j - k) × step` bytes after what the load reads at iteration k. Only the iteration of
        // the store, after it, and the iteration of the load, before it, count.
        let d = d as i64;
        let overlaps = |d: i64| d > -a.size && d < x.size;
        let between = w > from && overlaps(d.wrapping_sub(step));
        let before = w < t && overlaps(d);
        return !between && !before;
    }
    !alias.mod_ref(ctx, f, a.v, &alias.loc(f, x.v), false).writes
}

/// Does this load run at the first iteration for sure, so that loading it before the loop is no new access?
fn first_runs(ctx: &Ctx, f: &Func, an: &Analyses, l: u32, v: Val) -> bool {
    let b = f.block_of(v);
    let every = an.loops.loops[l as usize].latches.iter().all(|&x| an.dom.dominates(b, x))
        && an.exits(l).all(|(x, _)| an.dom.dominates(b, x));
    if !every {
        return false;
    }
    // Nothing before it may stop.
    an.loops.loops[l as usize].blocks.iter().filter(|x| an.dom.dominates(**x, b)).all(|&x| {
        f.block_insts(x).take_while(|&i| i != v).all(|i| always_goes_on(ctx, f, i))
    })
}
