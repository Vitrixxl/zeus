//! Copies of the body of loops: all of them for short constant counts, the first ones apart when they are special, several per turn when
//! the overhead of the loop is what costs.
use crate::an::{Analyses, Cx, NO_LOOP};
use crate::copy::Copier;
use crate::expr::{Ek, Ex, Scev};
use crate::fork::{Fork, Plan, copy_simplified, counted_exits, expected_turns, is_cold, rarely_loops};
use crate::form::place;
use crate::scev::{always_goes_on, both_of};
use crate::ssa::Repair;
use crate::unswitch::{copy_size, escaping, escaping_too, fold_branches, join_exits};
use zeus_ir::{Block, Ctx, FnAttr, Func, IPred, Inst, Intrinsic, Op, Ty, Val, util::BitSet};
use zeus_opt::fwd::Fwd;

/// How far full unrolling and peeling go: before the vectorizers, only what gives them something better to work on.
#[derive(Copy, Clone)]
pub struct Limits {
    /// Iterations, and instructions left after unrolling.
    pub turns: u64,
    pub size: u32,
    pub peel: u32,
}

impl Limits {
    pub const TINY: Limits = Limits { turns: 8, size: 48, peel: 0 };
    pub const EARLY: Limits = Limits { turns: 8, size: 64, peel: 48 };
    pub const LATE: Limits = Limits { turns: 64, size: 200, peel: 0 };
}

/// The same for a loop that reads a table of pointers.
const TABLE_TURNS: u64 = 32;
const TABLE_SIZE: u32 = 300;

/// The same for two loops at once, when the turns of the inner one depend on the outer one: no vectorizer does anything with so few, and
/// a small array they work on ends in registers.
const NEST_TURNS: u64 = 8;
/// Instructions left: more when the two are themselves repeated.
const NEST_SIZE: u64 = 300;
const NEST_SIZE_INSIDE: u64 = 600;

/// The same for a loop that calls what a constant table says.
pub const CALLER_TURNS: u64 = 16;
const CALLER_SIZE: u32 = 500;

/// Instructions that all the copies of a loop leave, its counter and those of the loops inside being constants in each. `times` tells how many
/// copies of a block there will be.
fn weigh(cx: Cx, l: u32, times: impl Fn(Block) -> u64) -> u64 {
    let f = cx.f;
    let mut fixed: Vec<Val> = Vec::new();
    // Places in local variables: what is written there is then known where it is read.
    let mut cells: Vec<Val> = Vec::new();
    let blocks = sorted(cx.an, l);
    let calls = blocks.iter().any(|&b| f.block_insts(b).any(|v| matches!(f.op(v), Op::Call | Op::Invoke)));
    let mut sum = 0;
    for b in blocks {
        // Phis that start from a constant and move by constants.
        let m = cx.an.loops.of[b.ix()];
        if cx.an.header(m) == b
            && let (Some(pre), Some(latch)) = (cx.an.preheader(m), cx.an.latch(m))
        {
            for p in f.block_insts(b).take_while(|&v| f.op(v) == Op::Phi) {
                let (Some(s), Some(n)) = (f.phi_from(p, pre), f.phi_from(p, latch)) else { continue };
                let i = f.inst(n);
                if (f.op(s).is_const() || fixed.contains(&s)) && (i.op.is_int_bin() || i.op == Op::Gep) && (i.va() == p || i.vb() == p) {
                    let o = if i.va() == p { i.vb() } else { i.va() };
                    if o.is_none() || f.op(o).is_const() {
                        fixed.push(p);
                    }
                }
            }
        }
        let mut left = 0;
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if matches!(i.op, Op::Phi | Op::Br) {
                continue;
            }
            let mut known = true;
            let mut some = false;
            f.each_operand(v, |o| {
                let k = fixed.contains(&o);
                some |= k;
                known &= k || f.op(o).is_const();
            });
            if known && some && (i.op.is_pure() || i.op == Op::CondBr) {
                if fixed.len() < 64 {
                    fixed.push(v);
                }
                continue;
            }
            let local = |p: Val| !calls && (f.op(p) == Op::Alloca || cells.contains(&p));
            // An address at a constant offset costs nothing.
            if i.op == Op::Gep && (some || local(i.va())) {
                let at = i.vb();
                if cells.len() < 64 && local(i.va()) && (at.is_none() || f.op(at).is_const() || fixed.contains(&at)) {
                    cells.push(v);
                }
                continue;
            }
            if i.op == Op::Load && local(i.va()) || i.op == Op::Store && local(i.vb()) {
                continue;
            }
            left += if i.op == Op::Call { 8 } else { 1 };
        }
        sum += left * times(b);
    }
    sum
}

/// Blocks and values made by [`full`] and [`peel`], put together at the end.
#[derive(Default)]
struct Work {
    placed: Vec<(Block, Block, bool)>,
    repair: Repair,
    out: Option<BitSet>,
    /// Copies of the headers of the loops inside.
    inner: Vec<Block>,
}

impl Work {
    fn note(&mut self, f: &mut Func, blocks: &[Block], c: &Copier) {
        let out = self.out.as_ref().unwrap();
        for &b in blocks {
            for v in f.block_insts(b) {
                if v.ix() / 64 < out.words.len() && out.has(v.ix()) {
                    self.repair.add(f, v, c.block(b), c.get(v));
                }
            }
        }
    }
    fn finish(mut self, f: &mut Func, an: &mut Analyses, fwd: &mut Fwd) -> bool {
        if self.placed.is_empty() {
            return false;
        }
        place(f, &self.placed);
        fold_branches(f);
        an.update(f);
        if crate::form::drop_unreachable(f, an) {
            an.update(f);
        }
        fwd.reset();
        self.repair.run(f, an, fwd);
        fwd.apply(f);
        true
    }
}

/// Unrolls completely the short loops, peels the iterations that are not like the others. Run it again while it changes something: a
/// loop that disappears can make the one around it short. `tables` tells if one that read a table of pointers is gone. The loops whose header is in `chosen` were weighed by [`nested`].
#[allow(clippy::too_many_arguments)]
pub fn small(
    ctx: &Ctx,
    f: &mut Func,
    an: &mut Analyses,
    se: &mut Scev,
    copier: &mut Copier,
    fwd: &mut Fwd,
    lim: Limits,
    chosen: &[Block],
    tables: &mut bool,
) -> bool {
    se.start(f);
    let mut w = Work::default();
    let mut freq = None;
    let mut total = 0;
    // The last ones first: see `escaping_too`.
    for l in (0..an.loops.loops.len() as u32).rev() {
        if !an.is_innermost(l) {
            continue;
        }
        let (Some(pre), Some(_)) = (an.preheader(l), an.latch(l)) else { continue };
        let cx = Cx { ctx, f, an };
        let consts = constant_exits(cx, se, l);
        let turns = consts.iter().map(|e| e.2).min().map(|n| n.saturating_add(1));
        let agreed = chosen.contains(&an.header(l));
        // No vector comes out of a loop that finds an address of its own at each turn; the loop around it can become one, once this is gone.
        let mut table = |n: u64| lim.peel > 0 && n <= TABLE_TURNS && reads_table(cx, se, l);
        if let Some(n) = turns
            && (n <= lim.turns || table(n))
            && total < 4000
            && let Some(size) = copy_size(ctx, f, an, l, 400)
        {
            let left = weigh(cx, l, |_| n) as u32;
            let grows = left > size;
            let most = if n <= lim.turns { lim.size } else { TABLE_SIZE };
            let small = n <= lim.turns;
            if agreed || (left <= most.max(size) || n == 1) && !(grows && is_cold(ctx, f, an, l, &mut freq)) {
                total += left;
                w.out.get_or_insert_with(|| escaping(f, an));
                full(ctx, f, an, l, pre, n, &consts, copier, &mut w);
                *tables |= !small;
                continue;
            }
        }
        if lim.peel > 0 && total < 4000 && !rarely_loops(f, an, l) {
            let k = special(cx, se, l);
            if k > 0
                && !is_cold(ctx, f, an, l, &mut freq)
                && turns.is_none_or(|n| n > k as u64 + 1)
                && let Some(size) = copy_size(ctx, f, an, l, lim.peel / k)
            {
                total += size * k;
                w.out.get_or_insert_with(|| escaping(f, an));
                peel(ctx, f, an, l, pre, k, copier, &mut w);
            }
        }
    }
    w.finish(f, an, fwd)
}

/// In a loop inside another one, does each turn read a pointer at a place of its own, the same ones for all the turns around, and go through it?
fn reads_table(cx: Cx, se: &mut Scev, l: u32) -> bool {
    let up = cx.an.loops.loops[l as usize].parent;
    if up == NO_LOOP {
        return false;
    }
    let mut ptrs: Vec<Val> = Vec::new();
    for &b in &cx.an.loops.loops[l as usize].blocks {
        for v in cx.f.block_insts(b) {
            let i = cx.f.inst(v);
            if i.op == Op::Load && i.ty.is_ptr() {
                let a = se.of(cx, i.va());
                if !se.invariant(cx, a, l) && se.affine_in(a, cx.an.header(l)).is_some_and(|(s, _)| se.invariant(cx, s, up)) {
                    ptrs.push(v);
                }
            }
        }
    }
    !ptrs.is_empty()
        && cx.an.loops.loops[l as usize].blocks.iter().any(|&b| {
            cx.f.block_insts(b).any(|v| {
                let i = cx.f.inst(v);
                let from = |p: Val| ptrs.contains(&p) || cx.f.op(p) == Op::Gep && ptrs.contains(&cx.f.inst(p).va());
                i.op == Op::Load && from(i.va())
            })
        })
}

/// Exits met at each turn and taken after a constant number of them.
fn constant_exits(cx: Cx, se: &mut Scev, l: u32) -> Vec<(Block, Block, u64)> {
    let exits = se.trip(cx, l).exits.clone();
    exits.iter().filter(|e| e.always).filter_map(|e| Some((e.from, e.to, se.as_const(e.count?)?))).collect()
}

/// Unrolls completely `for i in 0..5 { for j in i + 1..5 {} }`: the turns of the inner loop are only known once the outer one is gone. Returns
/// the headers of the inner loops left, all short: for [`small`], after [`crate::form`].
pub fn nested(ctx: &Ctx, f: &mut Func, an: &mut Analyses, se: &mut Scev, copier: &mut Copier, fwd: &mut Fwd) -> Vec<Block> {
    // (loop, loop right inside), sorted.
    let mut pairs: Vec<(u32, u32)> = (0..).zip(&an.loops.loops).filter(|(_, x)| x.parent != NO_LOOP).map(|(m, x)| (x.parent, m)).collect();
    if pairs.is_empty() {
        return Vec::new();
    }
    pairs.sort_unstable();
    let kids = |l: u32| {
        let a = pairs.partition_point(|p| p.0 < l);
        &pairs[a..a + pairs[a..].partition_point(|p| p.0 == l)]
    };
    se.start(f);
    let mut w = Work::default();
    let mut freq = None;
    let mut total = 0;
    for l in (0..an.loops.loops.len() as u32).rev() {
        let inside = kids(l);
        if inside.is_empty() || inside.len() > 4 || inside.iter().any(|&(_, m)| !kids(m).is_empty() || an.latch(m).is_none()) {
            continue;
        }
        let (Some(pre), Some(_)) = (an.preheader(l), an.latch(l)) else { continue };
        let cx = Cx { ctx, f, an };
        let consts = constant_exits(cx, se, l);
        let Some(n) = consts.iter().map(|e| e.2 + 1).min().filter(|n| (2..=NEST_TURNS).contains(n)) else { continue };
        // Those with a constant count of their own do not need this.
        if inside.iter().all(|&(_, m)| !constant_exits(cx, se, m).is_empty()) {
            continue;
        }
        let turns = inside.iter().map(|&(_, m)| (0..n).map(|k| turns_at(cx, se, l, m, k)).sum()).collect::<Option<Vec<u64>>>();
        let Some(turns) = turns else { continue };
        let max = if an.loops.loops[l as usize].parent == NO_LOOP { NEST_SIZE } else { NEST_SIZE_INSIDE };
        if copy_size(ctx, f, an, l, max as u32).is_none() {
            continue;
        }
        let size = weigh(cx, l, |b| match an.loops.of[b.ix()] {
            m if m == l => n,
            m => turns[inside.iter().position(|p| p.1 == m).unwrap()],
        });
        if size > max || size + total > 2 * NEST_SIZE_INSIDE || is_cold(ctx, f, an, l, &mut freq) {
            continue;
        }
        total += size;
        w.out.get_or_insert_with(|| escaping(f, an));
        full(ctx, f, an, l, pre, n, &consts, copier, &mut w);
    }
    let made = std::mem::take(&mut w.inner);
    w.finish(f, an, fwd);
    made
}

/// Unrolls completely the loops that call through a constant table of functions, at another place of it at each turn: what each copy calls is
/// known then, and can go in line. A loop inside does not matter, however long: it is copied as it is.
pub fn callers(ctx: &Ctx, f: &mut Func, an: &mut Analyses, se: &mut Scev, copier: &mut Copier, fwd: &mut Fwd) -> bool {
    let loops = &an.loops.loops;
    se.start(f);
    let mut w = Work::default();
    let (mut freq, mut total) = (None, 0);
    let mut done: Vec<u32> = Vec::new();
    for l in (0..loops.len() as u32).rev() {
        let inside: Vec<u32> = (0..loops.len() as u32).filter(|&m| loops[m as usize].parent == l).collect();
        if inside.iter().any(|&m| done.contains(&m) || an.latch(m).is_none() || loops.iter().any(|x| x.parent == m)) {
            continue;
        }
        let (Some(pre), Some(_)) = (an.preheader(l), an.latch(l)) else { continue };
        let cx = Cx { ctx, f, an };
        if !calls_table(cx, se, l) {
            continue;
        }
        let consts = constant_exits(cx, se, l);
        let Some(n) = consts.iter().map(|e| e.2 + 1).min().filter(|n| (2..=CALLER_TURNS).contains(n)) else { continue };
        let Some(size) = copy_size(ctx, f, an, l, CALLER_SIZE / n as u32) else { continue };
        if total + size * n as u32 > 2 * CALLER_SIZE || is_cold(ctx, f, an, l, &mut freq) {
            continue;
        }
        total += size * n as u32;
        done.push(l);
        w.out.get_or_insert_with(|| escaping(f, an));
        full(ctx, f, an, l, pre, n, &consts, copier, &mut w);
    }
    w.finish(f, an, fwd)
}

/// Does each turn of `l` call a function read at a place of its own of a constant?
fn calls_table(cx: Cx, se: &mut Scev, l: u32) -> bool {
    let mut read = |v: Val| {
        let i = cx.f.inst(v);
        if i.op != Op::Load || !cx.an.defined_in(cx.f, v, l) {
            return false;
        }
        let a = se.of(cx, i.va());
        let Some((start, _)) = se.affine_in(a, cx.an.header(l)).filter(|_| !se.invariant(cx, a, l)) else { return false };
        let (mut table, mut other) = (false, false);
        se.walk(start, &mut |_, n| {
            match n.kind {
                Ek::Sym => table |= zeus_opt::fold::constant_data(cx.ctx, zeus_ir::Sym(n.a)).is_some(),
                Ek::Unknown | Ek::Rec => other = true,
                _ => {}
            }
            true
        });
        table && !other
    };
    let blocks = &cx.an.loops.loops[l as usize].blocks;
    blocks.iter().any(|&b| cx.f.block_insts(b).any(|v| matches!(cx.f.op(v), Op::Call | Op::Invoke) && read(cx.f.callee(v))))
}

/// How many times the loop `m` turns during turn `k` of `l`, the one around it. `None` when this is not known, or too many.
fn turns_at(cx: Cx, se: &mut Scev, l: u32, m: u32, k: u64) -> Option<u64> {
    let turn = se.konst(cx, k, 64);
    let value = |se: &mut Scev, e| se.replace_recs(cx, e, l, turn).and_then(|e| se.as_const(e));
    // Not at all, when a test on the way there says no.
    let mut x = cx.an.preheader(m)?;
    for _ in 0..8 {
        if x == cx.an.header(l) {
            break;
        }
        let d = cx.an.dom.idom[x.ix()];
        let t = cx.f.inst(cx.f.term(d));
        if t.op == Op::CondBr && t.b != t.c && cx.an.cfg.preds(x) == [d] {
            let c = *cx.f.inst(t.va());
            if c.op == Op::ICmp && Scev::handles(cx.f, c.va()) {
                let (a, b) = (se.at(cx, c.va(), d), se.at(cx, c.vb(), d));
                if let (Some(p), Some(q)) = (value(se, a), value(se, b))
                    && c.ipred().eval(p, q, se.bits(a) as u32) != (t.b == x.0)
                {
                    return Some(0);
                }
            }
        }
        x = d;
    }
    let exits = se.trip(cx, m).exits.clone();
    let count = exits.iter().filter(|e| e.always).filter_map(|e| value(se, e.count?)).min()?;
    (count < NEST_TURNS).then_some(count + 1)
}

fn sorted(an: &Analyses, l: u32) -> Vec<Block> {
    let mut blocks = an.loops.loops[l as usize].blocks.clone();
    blocks.sort_unstable_by_key(|b| an.cfg.order[b.ix()]);
    blocks
}

/// One copy of the loop, whose phis are `vals`, entered from `from` (its only successor is where the copy starts). `vals` gets what the
/// phis become after it. Returns the header and the latch of the copy; the edge back still goes to that header.
#[allow(clippy::too_many_arguments)]
fn one_copy(
    ctx: &Ctx,
    f: &mut Func,
    an: &Analyses,
    l: u32,
    blocks: &[Block],
    phis: &[Val],
    dropped: u64,
    vals: &mut Vec<Val>,
    copier: &mut Copier,
    w: &mut Work,
    prev: &mut Block,
) -> (Block, Block) {
    let latch = an.latch(l).unwrap();
    let from = f.insts.len();
    copier.start(f, dropped);
    for (&p, &v) in phis.iter().zip(vals.iter()) {
        copier.set(p, v);
    }
    let new = copy_simplified(ctx, f, copier, blocks);
    escaping_too(f, an, l, blocks, copier, from, w.out.as_mut().unwrap());
    join_exits(f, an, l, copier);
    w.note(f, blocks, copier);
    vals.clear();
    vals.extend(phis.iter().map(|&p| copier.get(f.phi_from(p, latch).unwrap())));
    for &b in &new {
        w.placed.push((b, *prev, true));
        *prev = b;
    }
    (new[0], copier.block(latch))
}

#[allow(clippy::too_many_arguments)]
fn full(
    ctx: &Ctx,
    f: &mut Func,
    an: &Analyses,
    l: u32,
    pre: Block,
    turns: u64,
    counts: &[(Block, Block, u64)],
    copier: &mut Copier,
    w: &mut Work,
) {
    let h = an.header(l);
    let blocks = sorted(an, l);
    let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
    let mut vals: Vec<Val> = phis.iter().map(|&p| f.phi_from(p, pre).unwrap()).collect();
    let dropped = crate::copy::scopes_declared(f, &blocks);
    let mut prev = pre;
    // Where the next copy hangs: a block, and the target to replace there.
    let mut hook = (pre, h);
    for k in 0..turns {
        let (head, latch) = one_copy(ctx, f, an, l, &blocks, &phis, dropped, &mut vals, copier, w, &mut prev);
        let inside = blocks[1..].iter().filter(|&&b| an.header(an.loops.of[b.ix()]) == b);
        w.inner.extend(inside.map(|&b| copier.block(b)));
        let t = f.term(hook.0);
        f.map_succs(t, |s| if s == hook.1 { head } else { s });
        for &(b, x, n) in counts {
            let b = copier.block(b);
            let t = f.term(b);
            let i = *f.inst(t);
            if i.op != Op::CondBr {
                continue;
            }
            let on = if i.b == x.0 { Block(i.c) } else { Block(i.b) };
            if k < n {
                *f.inst_mut(t) = Inst::br(on);
                f.remove_phi_pred(x, b, true);
            } else {
                *f.inst_mut(t) = Inst::br(x);
                f.remove_phi_pred(on, b, true);
            }
        }
        hook = (latch, head);
    }
    // The last copy leaves before its end.
    let t = f.term(hook.0);
    let mut back = false;
    f.each_succ(t, |s| back |= s == hook.1);
    if back {
        if f.op(t) == Op::Br {
            *f.inst_mut(t) = Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0);
        } else {
            let b = f.new_block();
            f.push(b, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
            f.map_succs(t, |s| if s == hook.1 { b } else { s });
            w.placed.push((b, prev, true));
        }
    }
}

/// How many first iterations differ from all the next ones: until a phi stops changing, or a test always gives the same answer.
fn special(cx: Cx, se: &mut Scev, l: u32) -> u32 {
    let f = cx.f;
    let pre = cx.an.preheader(l).unwrap();
    let h = cx.an.header(l);
    let latch = cx.an.latch(l).unwrap();
    let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
    // A phi that receives something invariant is constant from the second iteration, one that receives it from the third…
    let mut most = 0;
    for &p in &phis {
        let mut x = p;
        for k in 1..=2 {
            let n = f.phi_from(x, latch).unwrap();
            if n == p {
                break;
            }
            if !cx.an.defined_in(f, n, l) {
                let first = f.phi_from(p, pre).unwrap();
                let equal = Scev::handles(f, n) && {
                    let (a, b) = (se.of(cx, first), se.of(cx, n));
                    se.same(a, b)
                };
                if first != n && !equal {
                    most = most.max(k);
                }
                break;
            }
            if !phis.contains(&n) {
                break;
            }
            x = n;
        }
    }
    // Tests on a counter, other than those that leave.
    for &b in &cx.an.loops.loops[l as usize].blocks {
        let t = f.inst(f.term(b));
        if t.op != Op::CondBr || !cx.an.loops.contains(l, Block(t.b)) || !cx.an.loops.contains(l, Block(t.c)) {
            continue;
        }
        let mut todo = vec![t.va()];
        let mut left = 4;
        while let Some(c) = todo.pop() {
            left -= 1;
            if left == 0 {
                break;
            }
            if let Some((x, y)) = both_of(f, c, true).or_else(|| both_of(f, c, false)) {
                todo.extend([x, y]);
                continue;
            }
            let i = *f.inst(c);
            if i.op != Op::ICmp || !Scev::handles(f, i.va()) {
                continue;
            }
            let at = f.block_of(c);
            if at.is_none() {
                continue;
            }
            let (mut a, mut k, mut p) = (se.at(cx, i.va(), at), se.at(cx, i.vb(), at), i.ipred());
            if se.affine_in(a, h).is_none() {
                (a, k, p) = (k, a, p.swapped());
            }
            let Some((s, step)) = se.affine_in(a, h) else { continue };
            if !se.invariant(cx, k, l) {
                continue;
            }
            let fl = se.node(a).flags;
            let mut s = s;
            if se.known(cx, p, a, k, at).is_some() {
                continue;
            }
            for n in 1..=3 {
                s = se.add(cx, s, step, fl);
                let r = se.rec(cx, s, step, h, fl);
                let (same, not) = match p {
                    // Met once, never again: past it, and going away from it.
                    IPred::Eq | IPred::Ne => {
                        let gone = se.known(cx, IPred::Sgt, r, k, h) == Some(true) || se.known(cx, IPred::Ugt, r, k, h) == Some(true);
                        (gone, gone)
                    }
                    p => (se.known(cx, p, r, k, h) == Some(true), se.known(cx, p.inverse(), r, k, h) == Some(true)),
                };
                if same || not {
                    most = most.max(n);
                    break;
                }
            }
        }
    }
    most
}

#[allow(clippy::too_many_arguments)]
fn peel(ctx: &Ctx, f: &mut Func, an: &Analyses, l: u32, pre: Block, k: u32, copier: &mut Copier, w: &mut Work) {
    let h = an.header(l);
    let latch = an.latch(l).unwrap();
    let blocks = sorted(an, l);
    let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
    let mut vals: Vec<Val> = phis.iter().map(|&p| f.phi_from(p, pre).unwrap()).collect();
    let dropped = crate::copy::scopes_declared(f, &blocks);
    let mut prev = pre;
    let mut hook = (pre, h);
    for _ in 0..k {
        let (head, end) = one_copy(ctx, f, an, l, &blocks, &phis, dropped, &mut vals, copier, w, &mut prev);
        let t = f.term(hook.0);
        f.map_succs(t, |s| if s == hook.1 { head } else { s });
        hook = (end, head);
    }
    // The loop starts where the last copy ends, behind a preheader of its own.
    let b = f.new_block();
    f.push(b, Inst::br(h));
    let c = f.counts.get(pre.ix()).copied().unwrap_or(0);
    f.set_count(b, c);
    let t = f.term(hook.0);
    f.map_succs(t, |s| if s == hook.1 { b } else { s });
    w.placed.push((b, prev, true));
    for (&p, &v) in phis.iter().zip(&vals) {
        let i = f.phi(f.ty(p), &[(v, b), (f.phi_from(p, latch).unwrap(), latch)]);
        *f.inst_mut(p) = i;
    }
}

// ---- several iterations per turn ----

/// What one iteration costs on a recent out-of-order core: operations issued, and the longest chain from one iteration to the next.
struct Cost {
    ops: u32,
    chain: u32,
    /// The same for chains that several copies make in one step: `x * 3125 % 65536` done twice is `x * 9765625 % 65536`.
    leap: u32,
    /// Branches that do not leave.
    inner: u32,
    /// Inside another loop, and all that is carried from one turn to the next starts again at each turn of that one: a sum by row.
    again: bool,
}

fn latency(i: &Inst) -> u32 {
    match i.op {
        // As clang writes `s += a * b`: what it waits for is the sum.
        Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::FMulAdd | Intrinsic::Fma) => 4,
        Op::Trunc | Op::BitCast | Op::PtrToInt | Op::IntToPtr | Op::Freeze | Op::Phi => 0,
        Op::Mul => 3,
        Op::FAdd | Op::FSub | Op::FMul => 4,
        Op::FDiv | Op::FRem => 13,
        Op::UDiv | Op::SDiv | Op::URem | Op::SRem => 12,
        Op::Load => 5,
        Op::SiToFp | Op::UiToFp | Op::FpToSi | Op::FpToUi | Op::FpExt | Op::FpTrunc => 4,
        _ => 1,
    }
}

/// Is `next` made of `p` by products and sums with constants, keeping low bits at most? Random numbers are often made so.
fn leaps(f: &Func, next: Val, p: Val) -> bool {
    let mut v = next;
    for _ in 0..6 {
        if v == p {
            return true;
        }
        let i = f.inst(v);
        let Some(k) = i.vb().is_some().then(|| f.as_iconst(i.vb())).flatten() else { return false };
        match i.op {
            Op::Mul | Op::Add if i.ty.is_int() => {}
            Op::And if k & k.wrapping_add(1) == 0 => {}
            _ => return false,
        }
        v = i.va();
    }
    v == p
}

fn cost(ctx: &Ctx, f: &Func, an: &Analyses, l: u32) -> Option<Cost> {
    let blocks = sorted(an, l);
    let h = an.header(l);
    let latch = an.latch(l)?;
    let mut all: Vec<Val> = Vec::new();
    for &b in &blocks {
        all.extend(f.block_insts(b));
    }
    if all.len() > 100 {
        return None;
    }
    let at = |v: Val| all.iter().position(|&x| x == v);
    // Who reads each value: an address or a comparison may be part of its reader.
    let mut readers = vec![(0u32, 0u32); all.len()];
    for &v in &all {
        let i = f.inst(v);
        f.each_operand(v, |o| {
            if let Some(k) = at(o) {
                let folds = matches!(i.op, Op::Load) || i.op == Op::Store && i.vb() == o || i.op == Op::CondBr;
                if folds {
                    readers[k].1 += 1;
                } else {
                    readers[k].0 += 1;
                }
            }
        });
    }
    let inner = |b: Block| {
        let t = f.inst(f.term(b));
        t.op == Op::CondBr && an.loops.contains(l, Block(t.b)) && an.loops.contains(l, Block(t.c)) && b != latch
    };
    let inner = blocks.iter().filter(|&&b| inner(b)).count() as u32;
    if inner > MOST_INNER {
        return None;
    }
    let mut ops = 0;
    for (k, &v) in all.iter().enumerate() {
        let i = f.inst(v);
        let (plain, folded) = readers[k];
        ops += match i.op {
            Op::Phi | Op::Br | Op::Trunc | Op::BitCast | Op::PtrToInt | Op::IntToPtr | Op::Freeze => 0,
            Op::Gep | Op::ICmp if plain == 0 && folded > 0 => 0,
            Op::ZExt | Op::SExt if at(i.va()).is_some_and(|k| f.op(all[k]) == Op::Load && readers[k].0 == 1) => 0,
            // Folds into the operation that reads it.
            Op::Load if plain == 1 && !loads_address(f, &all, v) => 0,
            Op::Call | Op::Asm | Op::Invoke | Op::MemCpy | Op::MemMove | Op::MemSet => return None,
            Op::Switch | Op::IndirectBr => return None,
            op if op.is_div() || matches!(op, Op::FDiv | Op::FRem) => return None,
            Op::Intrin => {
                let g = Intrinsic::from(i.sub);
                if !g.is_pure() || !always_goes_on(ctx, f, v) {
                    return None;
                }
                2
            }
            _ => 1,
        };
    }
    // For each phi, how long after it its next value is ready. Copies share the counters: those do not count.
    let (mut chain, mut leap) = (0, 0);
    let (pre, up) = (an.preheader(l)?, an.loops.loops[l as usize].parent);
    let mut again = up != NO_LOOP;
    for &p in all.iter().take_while(|&&v| f.op(v) == Op::Phi) {
        if f.block_of(p) != h {
            break;
        }
        let Some(n) = f.phi_from(p, latch).and_then(at) else { continue };
        let i = f.inst(all[n]);
        if matches!(i.op, Op::Add | Op::Gep) && i.va() == p && (i.vb().is_none() || f.op(i.vb()).is_const()) {
            continue;
        }
        let mut when = vec![None::<u32>; all.len()];
        when[at(p)?] = Some(0);
        for (k, &v) in all.iter().enumerate() {
            if when[k].is_some() {
                continue;
            }
            let i = f.inst(v);
            let mut t = None;
            f.each_operand(v, |o| {
                if let Some(x) = at(o).and_then(|j| when[j]) {
                    t = t.max(Some(x));
                }
            });
            when[k] = t.map(|t| t + latency(i));
        }
        let long = when[n].unwrap_or(0);
        again &= f.phi_from(p, pre).is_some_and(|v| !an.defined_in(f, v, up));
        if leaps(f, all[n], p) { leap = leap.max(long) } else { chain = chain.max(long) }
    }
    Some(Cost { ops, chain, leap, inner, again })
}

/// Is it a pointer or an index read by an address?
fn loads_address(f: &Func, all: &[Val], v: Val) -> bool {
    all.iter().any(|&u| matches!(f.op(u), Op::Gep | Op::Load) && {
        let mut reads = false;
        f.each_operand(u, |o| reads |= o == v);
        reads
    })
}

/// Operations to count the turns of a loop, worth it whatever their number.
const COUNTING: u32 = 4;
/// Branches inside of a loop worth several copies.
const MOST_INNER: u32 = 2;

/// Iterations per turn worth having, 1 for none. The counter and its test cost two operations per turn, and at most one jump is taken
/// per cycle.
fn factor(c: &Cost, tests: u32, long: bool) -> u32 {
    // Hundredths of a cycle per iteration, six operations per cycle.
    // The jump back costs more behind another branch, even when both are predicted. Measured on Lion Cove, `if (b[i] > 0) a[n++] = b[i]` takes
    // 1.72 cycles alone, 1.22 by two and 1.03 by four; the same when the test is a coin toss, whatever the number of copies.
    let jump = if c.inner > 0 { 70 } else { 0 };
    let time = |u: u32| ((c.ops - tests.min(c.ops)) * 17 + (2 + tests) * 17 / u).max(c.chain * 100).max(c.leap * 100 / u).max(100 / u) + jump / u;
    let mut best = (1, time(1));
    for u in [2, 4, 8] {
        if c.ops * u > 40 {
            break;
        }
        let t = time(u);
        // A count nobody knows is often small: the iterations left over and the work before the loop must be paid for.
        if t * 100 <= best.1 * if long { 88 } else { 78 } {
            best = (u, t);
        }
    }
    best.0
}

/// Operations to compute a count before the loop. The counters of the loops around it are there already.
fn counting(se: &Scev, e: Ex) -> u32 {
    let mut there = 0;
    se.walk(e, &mut |_, n| {
        there += 2 * (n.kind == Ek::Rec) as u32;
        true
    });
    se.cost(e).saturating_sub(there)
}

/// Small loops whose count is known before they start.
pub fn runtime(ctx: &Ctx, f: &mut Func, an: &mut Analyses, se: &mut Scev, copier: &mut Copier, fwd: &mut Fwd) -> bool {
    if f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE | FnAttr::COLD) {
        return false;
    }
    se.start(f);
    let mut freq = None;
    let mut grown = 0;
    let mut plans = Vec::new();
    for l in 0..an.loops.loops.len() as u32 {
        if !an.is_innermost(l) || an.preheader(l).is_none() || an.latch(l).is_none() || rarely_loops(f, an, l) {
            continue;
        }
        if f.counts.get(an.header(l).ix()) == Some(&0) || plans.len() >= 64 {
            continue;
        }
        let cx = Cx { ctx, f, an };
        let max = se.trip(cx, l).max;
        if max.is_some_and(|m| m < 16) || copy_size(ctx, f, an, l, 100).is_none() {
            continue;
        }
        let counted = counted_exits(cx, se, l);
        if counted.is_empty() {
            continue;
        }
        let Some(c) = cost(ctx, f, an, l) else { continue };
        // Two turns of the copies at least, or it is the way in and the iterations left over that count.
        let turns = expected_turns(f, an, l);
        let long = max.is_some_and(|m| (64..1 << 20).contains(&m)) || turns.is_some_and(|n| n >= 64.0);
        // A search (it only looks, and stops where the data says) often ends after a few turns, and each copy of its test is learnt apart: two
        // of them at most. The search in a B-tree node is faster with one, one that seldom finds (em3d) loses a third without the second.
        let open = an.exits(l).any(|e| !counted.iter().any(|&(b, ..)| b == e.0));
        let mut by = factor(&c, counted.len() as u32 - 1, long);
        if open && !long && by > 2 && !crate::indvars::has_effects(cx, l) {
            by = 2;
        }
        // Copies of a branch are learnt one by one; but the processor guesses from the last jumps taken, and sees further back with one less every two turns.
        if c.inner > 0 && by > 2 && !se.trip(cx, l).exact.and_then(|e| se.as_const(e)).is_some_and(|n| n >= 64) {
            by = 2;
        }
        // How many turns there are must be known before the first one: when that takes as long as a few turns, only for those that last.
        if by > 1 && !long && counted.iter().map(|c| counting(se, c.2)).sum::<u32>() > COUNTING {
            by = 1;
        }
        // Sums by row, in strict order: the chain is what limits each of them, but the processor works on several rows at once, and one jump taken out
        // of two lets it see further. By two, a sparse product wins 7 % on fast cores and 20 % on small ones; by four, it loses 9 % on the fast ones.
        if by == 1 && !long && c.again && c.chain >= 4 && c.inner == 0 && counted.len() == 1 && c.ops <= 20 {
            by = 2;
        }
        while by > 1 && turns.is_some_and(|n| n < (2.0 * by as f32).max(8.0)) {
            by /= 2;
        }
        if by > 1 && grown + c.ops * by <= 800 && !is_cold(ctx, f, an, l, &mut freq) {
            grown += c.ops * by;
            plans.push(Plan { l, by, counted });
        }
    }
    let mut fork = Fork::default();
    for p in plans.iter().rev() {
        fork.fork(ctx, f, an, se, copier, p);
    }
    fork.finish(f, an, fwd)
}
