//! The first iteration taken out of a loop, when what stands in the way of vectors only happens there:
//! - a value of the iteration before that is, from the second one on, the counter less a step (`last = i`) or always the same;
//! - a load from one place that only the first store of the loop can touch (`a[i] = a[0]`).
//!
//! Tried on a copy, and kept only if vectors take the loop that is left.
use crate::cost::Cost;
use crate::dep::accesses;
use crate::leaf::{Leaf, split_edge};
use crate::lift;
use crate::mem::{Mem, is_simple};
use crate::poly::Polys;
use crate::{Graph, leaf};
use zeus_ir::util::Map;
use zeus_ir::{Block, Cfg, Ctx, Dom, Feat, Fl, Func, IPred, Inst, Intrinsic, Loops, Op, Val};

/// Instructions of a loop worth copying.
const MAX_SIZE: usize = 200;
/// Iterations taken out of one loop at most.
const MAX_PEELED: usize = 3;

/// A loop with one way in, one way back and one way out.
struct Ends {
    from: Block,
    latch: Block,
    exiting: Block,
    exit: Block,
}

fn ends(f: &Func, g: &Graph, l: u32) -> Option<Ends> {
    let lp = &g.loops.loops[l as usize];
    let &[a, b] = g.cfg.preds(lp.header) else { return None };
    let (from, latch) = if g.loops.contains(l, a) { (b, a) } else { (a, b) };
    if g.loops.contains(l, from) || !g.loops.contains(l, latch) {
        return None;
    }
    let mut out = lp.blocks.iter().flat_map(|&b| g.cfg.succs(b).iter().map(move |&s| (b, s))).filter(|e| !g.loops.contains(l, e.1));
    let (exiting, exit) = out.next()?;
    if out.next().is_some() {
        return None;
    }
    let size: usize = lp.blocks.iter().map(|&b| f.block_insts(b).count()).sum();
    // Scopes declared in there hold for one iteration: a copy next to the loop would lie.
    let scopes = lp.blocks.iter().any(|&b| f.block_insts(b).any(|v| f.op(v) == Op::Intrin && f.inst(v).sub == Intrinsic::NoAliasScope as u16));
    (size <= MAX_SIZE && !scopes).then_some(Ends { from, latch, exiting, exit })
}

/// `v` as `q + by`, maybe cut to fewer bits, `q` being a counter: a phi, to which `step` is added each time.
struct Counter {
    q: Val,
    step: i64,
    by: i64,
}

fn plus(f: &Func, v: Val) -> Option<(Val, i64)> {
    let i = f.inst(v);
    match i.op {
        Op::Add => Some((i.va(), f.as_sconst(i.vb())?)),
        Op::Gep if i.vb().is_none() => Some((i.va(), i.disp() as i64)),
        _ => None,
    }
}

fn counter(f: &Func, header: Block, latch: Block, v: Val) -> Option<Counter> {
    let phi = |v: Val| f.op(v) == Op::Phi && f.block_of(v) == header;
    let wide = if f.op(v) == Op::Trunc { f.inst(v).va() } else { v };
    let (q, by) = if phi(wide) { (wide, 0) } else { plus(f, wide)? };
    if !phi(q) {
        return None;
    }
    let (from, step) = plus(f, f.phi_from(q, latch)?)?;
    (from == q && step != 0 && i32::try_from(by - step).is_ok()).then_some(Counter { q, step, by })
}

/// Made before the loop: constants and parameters, which are in no block, included.
fn outside(f: &Func, g: &Graph, l: u32, v: Val) -> bool {
    let b = f.block_of(v);
    b.is_none() || !g.loops.contains(l, b)
}

/// Phis of the header that are known from the second iteration on.
fn late(f: &Func, g: &Graph, l: u32, e: &Ends) -> Vec<Val> {
    let header = g.loops.loops[l as usize].header;
    let phis = f.block_insts(header).take_while(|&v| f.op(v) == Op::Phi);
    phis.filter(|&p| {
        let Some(v) = f.phi_from(p, e.latch) else { return false };
        v != p && (outside(f, g, l, v) || counter(f, header, e.latch, v).is_some_and(|c| c.q != p))
    })
    .collect()
}

/// A quick look: is there a load from a fixed place, and a store elsewhere of the same type?
fn fixed_load(f: &Func, g: &Graph, l: u32) -> bool {
    let fixed = |p: Val| outside(f, g, l, p);
    let all = || g.loops.loops[l as usize].blocks.iter().flat_map(|&b| f.block_insts(b));
    all().any(|v| {
        f.op(v) == Op::Load && fixed(f.inst(v).va()) && is_simple(f, v) && {
            let ty = f.ty(v);
            all().any(|s| f.op(s) == Op::Store && f.ty(f.inst(s).va()) == ty && !fixed(f.inst(s).vb()))
        }
    })
}

/// Loops where it might help, by header.
pub(crate) fn wanted(ctx: &Ctx, f: &Func, g: &Graph, polys: &mut Polys) -> Vec<Block> {
    let mut holds = vec![false; g.loops.loops.len()];
    g.loops.loops.iter().filter(|x| x.parent != u32::MAX).for_each(|x| holds[x.parent as usize] = true);
    let mut out = Vec::new();
    for (l, lp) in g.loops.loops.iter().enumerate().filter(|x| !holds[x.0]) {
        if lift::hopeless(f, &lp.blocks) {
            continue;
        }
        let Some(e) = ends(f, g, l as u32) else { continue };
        if !late(f, g, l as u32, &e).is_empty() || fixed_load(f, g, l as u32) && first_store_only(ctx, f, g, polys, l as u32) {
            out.push(lp.header);
        }
    }
    out
}

fn graph(f: &Func) -> Graph {
    let cfg = Cfg::new(f);
    let dom = Dom::new(&cfg);
    let loops = Loops::new(&cfg, &dom);
    Graph::new(cfg, dom, loops)
}

/// Does what [`wanted`] found, where vectors then pay with the instructions `feat` has.
pub fn run(ctx: &Ctx, f: &mut Func, feat: Feat, headers: &[Block], polys: &mut Polys) -> bool {
    let mut changed = false;
    let mut left = (crate::MAX_REBUILT + crate::MAX_CHANGES * f.insts.len()) / 8;
    for &h in headers {
        if left < f.insts.len() {
            break;
        }
        left -= f.insts.len();
        // Cost of an iteration by vectors.
        let mut each = |f: &Func| {
            let g = graph(f);
            let l = g.loops.loops.iter().position(|x| x.header == h)? as u32;
            let mut nest = lift::lift(ctx, f, &g.cfg, &g.dom, &g.loops, g.leaving(f), polys, l)?;
            let p = Leaf { ctx, f, polys, mem: &mut Mem::default(), cost: Cost::new(feat), graph: Some(&g) }.plan(&mut nest, 0)?;
            Some(p.each)
        };
        let alone = each(f);
        let mut before = None;
        // A value may come from two or three iterations before.
        for turn in 0..MAX_PEELED {
            let g = graph(f);
            let Some(l) = g.loops.loops.iter().position(|x| x.header == h) else { break };
            let Some(e) = ends(f, &g, l as u32) else { break };
            let phis = late(f, &g, l as u32, &e);
            if phis.is_empty() && turn > 0 {
                break;
            }
            before.get_or_insert_with(|| f.clone());
            apply(f, &g, l as u32, &e, &phis);
        }
        let Some(before) = before else { continue };
        if each(f).is_some_and(|c| alone.is_none_or(|a| c < 0.8 * a)) {
            leaf::why("first iterations taken out");
            f.counts.clear();
            changed = true;
        } else {
            *f = before;
        }
    }
    changed
}

/// Is there a load from one place that the store of the first iteration meets, and no other one?
fn first_store_only(ctx: &Ctx, f: &Func, g: &Graph, polys: &mut Polys, l: u32) -> bool {
    let Some(nest) = lift::lift(ctx, f, &g.cfg, &g.dom, &g.loops, g.leaving(f), polys, l) else { return false };
    let accs = accesses(f, &nest, polys, 0, &leaf::body(&nest, 0));
    let coef = |a: &crate::dep::Acc| a.coef.as_ref().and_then(|c| c.as_const());
    accs.iter().filter(|a| !a.write && coef(a) == Some(0)).any(|a| {
        accs.iter().filter(|b| b.write).any(|b| match (coef(b), b.rest.distance(&a.rest)) {
            (Some(c), Some(d)) if c != 0 => {
                let meets = |x: i64| c.checked_mul(x).and_then(|m| m.checked_add(d)).is_some_and(|m| m < a.size && -m < b.size);
                meets(0) && !meets(1)
            }
            _ => false,
        })
    })
}

/// The values of the counter `q`, if it starts from a positive constant and goes up to a known bound: the least, and one never passed.
fn range(f: &Func, e: &Ends, q: Val, step: i64, header: Block) -> Option<(i64, i64)> {
    let start = f.as_sconst(f.phi_from(q, e.from)?)?;
    let t = f.inst(f.term(e.exiting));
    // Tested by each iteration.
    let each = e.exiting == e.latch || e.exiting == header;
    if !each || start < 0 || step <= 0 || t.op != Op::CondBr || f.op(t.va()) != Op::ICmp || f.block_of(q) != header {
        return None;
    }
    let c = f.inst(t.va());
    // Goes on while `x < end`.
    let p = if Block(t.b) == e.exit { c.ipred().inverse() } else { c.ipred() };
    if c.va() != q && Some(c.va()) != f.phi_from(q, e.latch) {
        return None;
    }
    let k = f.inst(c.vb());
    let end = match k.op {
        Op::IConst => f.as_sconst(c.vb())?,
        Op::SExt if matches!(p, IPred::Slt | IPred::Sle) && f.ty(k.va()).bits() <= 32 => i32::MAX as i64,
        _ => return None,
    };
    let up = matches!(p, IPred::Ult | IPred::Slt | IPred::Ule | IPred::Sle) || p == IPred::Ne && step == 1 && end > start;
    (up && end >= 0).then(|| (start, end.max(start).saturating_add(step)))
}

/// Copies the loop once in front of itself, and says what the phis of `known` are from then on.
fn apply(f: &mut Func, g: &Graph, l: u32, e: &Ends, known: &[Val]) {
    let lp = &g.loops.loops[l as usize];
    let header = lp.header;
    let blocks: Vec<Block> = g.cfg.rpo.iter().copied().filter(|&b| g.loops.contains(l, b)).collect();
    let mut vals: Map<Val, Val> = Map::default();
    let mut copies: Map<Block, Block> = Map::default();
    let phis: Vec<Val> = f.block_insts(header).take_while(|&v| f.op(v) == Op::Phi).collect();
    for &p in &phis {
        vals.insert(p, f.phi_from(p, e.from).unwrap());
    }
    // One place where the values of the loop meet those of the copy.
    let out = split_edge(f, e.exiting, e.exit);
    f.push(out, Inst::br(e.exit));
    // In the order of the layout: the code before the loop, the copy, the loop.
    for &b in &blocks {
        copies.insert(b, f.add_block());
    }
    // Before anything moves: do the values taken from counters fit in one bit less than they have, or in all of them?
    let fits: Vec<Fl> = known
        .iter()
        .map(|&p| {
            let v = f.phi_from(p, e.latch).unwrap();
            // What it promised one iteration before still holds.
            let mut fl = if f.op(v) == Op::Trunc { Fl(f.inst(v).flags.0 & (Fl::NSW.0 | Fl::NUW.0)) } else { Fl::NONE };
            if let Some(c) = counter(f, header, e.latch, v)
                && let Some((low, high)) = range(f, e, c.q, c.step, header)
                && low + c.by >= 0
            {
                let (bits, top) = (f.ty(p).bits(), high.saturating_add(c.by));
                if bits < 64 && top < 1 << (bits - 1) {
                    fl.set(Fl::NSW);
                }
                if bits < 64 && top < 1 << bits {
                    fl.set(Fl::NUW);
                }
            }
            fl
        })
        .collect();
    let mut made: Vec<Val> = Vec::new();
    for &b in &blocks {
        let insts: Vec<Val> = f.block_insts(b).filter(|&v| b != header || f.op(v) != Op::Phi).collect();
        for v in insts {
            let mut i = *f.inst(v);
            if matches!(i.op, Op::Intrin | Op::Phi) {
                // Operands of its own.
                let n = if i.op == Op::Phi { 2 * i.b } else { i.b };
                let words = f.extra[i.a as usize..(i.a + n) as usize].to_vec();
                i.a = f.add_extra(&words);
            }
            let c = f.push(copies[&b], i);
            vals.insert(v, c);
            made.push(c);
        }
    }
    let of = |vals: &Map<Val, Val>, v: Val| vals.get(&v).copied().unwrap_or(v);
    for c in made {
        f.map_operands(c, |o| of(&vals, o));
        let i = *f.inst(c);
        if i.op == Op::Phi {
            for k in 0..i.b {
                let at = (i.a + 2 * k + 1) as usize;
                f.extra[at] = copies[&Block(f.extra[at])].0;
            }
        } else if i.op.is_term() {
            // Back to the header: into the loop.
            f.map_succs(c, |s| if s == header { header } else { copies.get(&s).copied().unwrap_or(s) });
        }
    }
    let (latch, exiting) = (copies[&e.latch], copies[&e.exiting]);
    f.map_succs(f.term(e.from), |s| if s == header { copies[&header] } else { s });
    // What the code after the loop uses.
    let inside = |b: Block| blocks.contains(&b);
    let mut lives: Vec<Val> = Vec::new();
    let after: Vec<Block> = f.layout.iter().copied().filter(|&b| !inside(b) && b != out && !copies.iter().any(|c| *c.1 == b)).collect();
    for &b in &after {
        for v in f.block_insts(b) {
            f.each_operand(v, |o| {
                if !f.op(o).is_const() && !f.block_of(o).is_none() && inside(f.block_of(o)) && !lives.contains(&o) {
                    lives.push(o);
                }
            });
        }
    }
    let first = f.first(out);
    let merged: Map<Val, Val> = lives
        .iter()
        .map(|&v| {
            let i = f.phi(f.ty(v), &[(v, e.exiting), (of(&vals, v), exiting)]);
            (v, f.insert_before(first, i))
        })
        .collect();
    if !merged.is_empty() {
        for &b in &after {
            let mut v = f.first(b);
            while v.is_some() {
                f.map_operands(v, |o| of(&merged, o));
                v = f.next(v);
            }
        }
    }
    // The loop starts from what the copy leaves.
    for &p in &phis {
        let mut next = of(&vals, f.phi_from(p, e.latch).unwrap());
        // Known when the first value was.
        if f.op(next) == Op::Add
            && let (Some(a), Some(b)) = (f.as_iconst(f.inst(next).va()), f.as_iconst(f.inst(next).vb()))
        {
            next = f.iconst(f.ty(next), a.wrapping_add(b));
        }
        let i = f.phi(f.ty(p), &[(next, latch), (f.phi_from(p, e.latch).unwrap(), e.latch)]);
        *f.inst_mut(p) = i;
    }
    let at = f.first_non_phi(header);
    let mut instead: Map<Val, Val> = Map::default();
    for (&p, fl) in known.iter().zip(fits) {
        let v = f.phi_from(p, e.latch).unwrap();
        let x = match counter(f, header, e.latch, v) {
            Some(Counter { q, step, by }) => {
                // What `v` was one step before.
                let ty = f.ty(q);
                let x = if by == step {
                    q
                } else if ty.is_ptr() {
                    f.insert_before(at, Inst::gep(q, Val::NONE, 0, (by - step) as i32))
                } else {
                    let k = f.iconst(ty, (by - step) as u64);
                    // The counter had that value, if `v` is the counter itself.
                    let next = *f.inst(f.phi_from(q, e.latch).unwrap());
                    let exact = if by == 0 { Fl(next.flags.0 & Fl::NSW.0) } else { Fl::NONE };
                    f.insert_before(at, Inst::bin(Op::Add, ty, q, k).with(exact))
                };
                if f.op(v) == Op::Trunc { f.insert_before(at, Inst::un(Op::Trunc, f.ty(v), x).with(fl)) } else { x }
            }
            None => v,
        };
        instead.insert(p, x);
    }
    for &b in blocks.iter().chain([&out]) {
        let mut v = f.first(b);
        while v.is_some() {
            f.map_operands(v, |o| of(&instead, o));
            v = f.next(v);
        }
    }
    for &p in known {
        f.remove(p);
    }
}
