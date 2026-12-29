//! Induction variables: tests that are always true go, 32-bit counters used as 64-bit indices become 64-bit ones, values a loop
//! leaves are computed directly, and loops left with nothing to do disappear.
use crate::an::{Analyses, Cx, NO_LOOP};
use crate::expr::{Ex, Scev};
use crate::form::drop_unreachable;
use crate::range::{mask, smax_of, smin_of};
use crate::scev::always_goes_on;
use zeus_ir::{Block, Ctx, Fl, FnAttr, Func, IPred, Inst, Op, Order, Ty, Val};
use zeus_opt::fwd::Fwd;
use zeus_opt::simplify::emit;

/// Cost of an exit value worth computing when the loop stays anyway.
const CHEAP: u32 = 4;
/// The same when it makes the loop useless.
const CLOSED_FORM: u32 = 24;

/// Who reads values out of the loop they come from. The blocks must not change while it is used.
pub(crate) struct Outside {
    /// (value, instruction that reads it), sorted.
    uses: Vec<(Val, Val)>,
    /// The ones made since, sorted too.
    new: Vec<(Val, Val)>,
    /// Instructions from this number on have not been looked at.
    seen: usize,
}

impl Outside {
    pub(crate) fn new(f: &Func, an: &Analyses) -> Outside {
        let mut uses = Vec::new();
        for &b in &f.layout {
            for v in f.block_insts(b) {
                escapes(f, an, v, |o| uses.push((o, v)));
            }
        }
        uses.sort_unstable();
        uses.dedup();
        Outside { uses, new: Vec::new(), seen: f.insts.len() }
    }
    /// Takes in the instructions added since: what one loop is rewritten with may read a value of another.
    pub(crate) fn grow(&mut self, f: &Func, an: &Analyses) {
        for v in (self.seen..f.insts.len()).map(|n| Val(n as u32)) {
            if !f.block_of(v).is_none() {
                self.note(f, an, v);
            }
        }
        self.seen = f.insts.len();
    }
    /// Looks at an instruction again after its operands changed.
    fn note(&mut self, f: &Func, an: &Analyses, v: Val) {
        let new = &mut self.new;
        escapes(f, an, v, |o| {
            if let Err(at) = new.binary_search(&(o, v)) {
                new.insert(at, (o, v));
            }
        });
    }
    /// Is anything of this loop still read out of it?
    fn reads(&self, f: &Func, an: &Analyses, l: u32) -> bool {
        an.loops.loops[l as usize]
            .blocks
            .iter()
            .any(|&b| f.block_insts(b).any(|v| self.of(f, v).any(|u| !an.loops.contains(l, f.block_of(u)))))
    }
    /// The instructions that read `v` out of its loop.
    pub(crate) fn of<'a>(&'a self, f: &'a Func, v: Val) -> impl Iterator<Item = Val> + 'a {
        let list = |all: &'a [(Val, Val)]| {
            let a = all.partition_point(|u| u.0 < v);
            all[a..].iter().take_while(move |u| u.0 == v).map(|u| u.1)
        };
        // Some have been rewritten since.
        list(&self.uses).chain(list(&self.new)).filter(move |&u| {
            let mut reads = false;
            f.each_operand(u, |o| reads |= o == v);
            reads && !f.block_of(u).is_none()
        })
    }
}

/// The operands of `v` that come from a loop it is not in.
fn escapes(f: &Func, an: &Analyses, v: Val, mut out: impl FnMut(Val)) {
    let at = f.block_of(v);
    // The value a phi takes leaves on the edge: it is the phi's block that counts.
    f.each_operand(v, |o| {
        let home = f.block_of(o);
        if !home.is_none() && home != at {
            let l = an.loops.of[home.ix()];
            if l != NO_LOOP && !an.loops.contains(l, at) {
                out(o);
            }
        }
    });
}

/// Loops must be in form. The blocks stay, but for loops that disappear; `an` is up to date after.
pub fn run(ctx: &Ctx, f: &mut Func, an: &mut Analyses, se: &mut Scev, fwd: &mut Fwd) -> bool {
    se.start(f);
    fwd.reset();
    let mut changed = crate::guards::before_loops(ctx, f, an, se);
    let mut dead: Vec<u32> = Vec::new();
    let mut outside = Outside::new(f, an);
    for l in (0..an.loops.loops.len() as u32).rev() {
        let (Some(pre), Some(latch)) = (an.preheader(l), an.latch(l)) else { continue };
        changed |= decide_tests(ctx, f, an, se, l, fwd);
        changed |= widen(ctx, f, an, se, l, &mut outside, fwd);
        changed |= merge_counters(ctx, f, an, se, l, latch, fwd);
        outside.grow(f, an);
        match exit_values(ctx, f, an, se, l, pre, &mut outside) {
            Exits::Dead => {
                dead.push(l);
                changed = true;
            }
            Exits::Changed => changed = true,
            Exits::Same => {}
        }
    }
    fwd.apply(f);
    if !dead.is_empty() {
        // An expression can also have found its value already made in a loop that goes: that loop stays.
        outside = Outside::new(f, an);
        for &l in &dead {
            if !outside.reads(f, an, l) {
                delete(f, an, l);
            }
        }
    }
    if changed {
        crate::unswitch::fold_branches(f);
        an.update(f);
        if drop_unreachable(f, an) {
            an.update(f);
        }
    }
    changed
}

// ---- tests ----

/// Comparisons whose answer is known, exits that another one always precedes.
fn decide_tests(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, fwd: &mut Fwd) -> bool {
    let mut found: Vec<(Val, bool)> = Vec::new();
    let cx = Cx { ctx, f, an };
    let mut left = 200;
    for &b in &an.loops.loops[l as usize].blocks {
        if an.loops.of[b.ix()] != l {
            continue;
        }
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if i.op != Op::ICmp || !Scev::handles(f, i.va()) || left == 0 {
                continue;
            }
            let (x, y) = (se.at(cx, i.va(), b), se.at(cx, i.vb(), b));
            if se.as_affine(x).is_none() && se.as_affine(y).is_none() {
                continue;
            }
            left -= 1;
            if let Some(r) = se.known(cx, i.ipred(), x, y, b) {
                found.push((v, r));
            }
        }
    }
    // Exits never taken, because another one is before.
    let exits = se.trip(cx, l).exits.clone();
    let mut gone = vec![false; exits.len()];
    if exits.len() > 1 && exits.len() <= 16 {
        for i in 0..exits.len() {
            let Some(c) = exits[i].count else { continue };
            for j in 0..exits.len() {
                let (e, o) = (&exits[i], &exits[j]);
                if i == j || gone[j] || !o.always || e.from == o.from {
                    continue;
                }
                let Some(d) = o.count else { continue };
                let bits = se.bits(c).max(se.bits(d));
                let (c, d) = (se.zext(cx, c, bits), se.zext(cx, d, bits));
                // At the same iteration, the one tested first wins.
                let p = if an.dom.dominates(o.from, e.from) { IPred::Ule } else { IPred::Ult };
                if se.known(cx, p, d, c, an.header(l)) == Some(true) {
                    gone[i] = true;
                    let t = f.inst(f.term(e.from));
                    let stay = t.b != e.to.0;
                    if an.defined_in(f, t.va(), l) {
                        found.push((f.term(e.from), stay));
                    }
                    break;
                }
            }
        }
    }
    let any = !found.is_empty();
    for (v, r) in found {
        let k = f.iconst(Ty::I1, r as u64);
        if f.op(v) == Op::CondBr {
            f.inst_mut(v).a = k.0;
        } else if fwd.get(v) == v {
            fwd.set(v, k);
        }
    }
    any
}

// ---- counters ----

/// A phi of the header that goes up by the same amount at each iteration.
#[derive(Copy, Clone)]
struct Counter {
    phi: Val,
    e: Ex,
}

fn counters(cx: Cx, se: &mut Scev, l: u32) -> Vec<Counter> {
    let h = cx.an.header(l);
    let mut out = Vec::new();
    let mut v = cx.f.first(h);
    while cx.f.op(v) == Op::Phi {
        if Scev::handles(cx.f, v) {
            let e = se.of(cx, v);
            if se.affine_in(e, h).is_some() {
                out.push(Counter { phi: v, e });
            }
        }
        v = cx.f.next(v);
    }
    out
}

/// The flags of `a + b`, when the ranges alone tell that it is exact. A range holds as long as the narrow value it comes from is not
/// poison; past that, what replaces that value may be poison as well.
fn exact_sum(cx: Cx, se: &mut Scev, a: Ex, b: Ex) -> Fl {
    let bits = se.bits(a);
    let (x, y) = (se.range(cx, a), se.range(cx, b));
    let mut fl = Fl::NONE;
    let (lo, hi) = (x.smin() as i128 + y.smin() as i128, x.smax() as i128 + y.smax() as i128);
    if lo >= smin_of(bits) as i128 && hi <= smax_of(bits) as i128 {
        fl |= Fl::NSW;
    }
    if x.umax() as u128 + y.umax() as u128 <= mask(bits) as u128 {
        fl |= Fl::NUW;
    }
    fl
}

/// A value equal to `e` before `at`, from a counter at a constant distance.
fn from_counter(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, list: &[Counter], e: Ex, at: Val) -> Option<Val> {
    let (c, d) = list.iter().filter_map(|c| Some((*c, se.const_distance(e, c.e)?))).min_by_key(|x| x.1 != 0)?;
    if d == 0 {
        return Some(c.phi);
    }
    let ty = f.ty(c.phi);
    if ty.is_ptr() {
        let d = d as i64;
        return (d as i32 as i64 == d).then(|| emit(ctx, f, at, Inst::offset(c.phi, d as i32)));
    }
    let fl = {
        let cx = Cx { ctx, f, an };
        let d = se.konst(cx, d, se.bits(c.e));
        exact_sum(cx, se, c.e, d)
    };
    let k = f.iconst(ty, d);
    Some(emit(ctx, f, at, Inst::bin(Op::Add, ty, c.phi, k).with(fl)))
}

/// The addition that moves a counter, if it gives `e` and is in the block of `at` or before.
fn next_counter(cx: Cx, se: &mut Scev, list: &[Counter], e: Ex, at: Val, l: u32) -> Option<Val> {
    let h = cx.an.header(l);
    let latch = cx.an.latch(l)?;
    let (s, t) = se.affine_in(e, h)?;
    for c in list {
        let Some((cs, ct)) = se.affine_in(c.e, h) else { continue };
        if se.bits(cs) != se.bits(s) || !se.same(ct, t) {
            continue;
        }
        let first = se.add(cx, cs, ct, crate::scev::Nw::NONE);
        let n = cx.f.phi_from(c.phi, latch)?;
        let i = cx.f.inst(n);
        // Its operands are the phi and something from before the loop.
        let ready = i.op == Op::Add && (i.va() == c.phi && !cx.an.defined_in(cx.f, i.vb(), l) || i.vb() == c.phi && !cx.an.defined_in(cx.f, i.va(), l));
        if se.same(first, s) && ready && (cx.f.block_of(n) == cx.f.block_of(at) || crate::available(cx, n, at)) {
            return Some(n);
        }
    }
    None
}

/// 32-bit counters extended at each iteration are replaced by 64-bit ones.
fn widen(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, outside: &mut Outside, fwd: &mut Fwd) -> bool {
    let h = an.header(l);
    let mut exts: Vec<(Val, Ex)> = Vec::new();
    let mut narrow: Vec<Counter>;
    let mut wide: Vec<Counter>;
    // Already wide, but a test still reads its low part.
    let mut cut = false;
    {
        let cx = Cx { ctx, f, an };
        for &b in &an.loops.loops[l as usize].blocks {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                cut |= i.op == Op::Trunc && f.op(i.va()) == Op::Phi && f.block_of(i.va()) == h;
                if matches!(i.op, Op::SExt | Op::ZExt) && Scev::handles(f, v) && i.ty.bits() > 8 {
                    let e = se.of(cx, v);
                    if se.affine_in(e, h).is_some() && f.op(i.va()) != Op::ICmp {
                        exts.push((v, e));
                    }
                }
            }
        }
        if exts.is_empty() && !cut {
            return false;
        }
        narrow = counters(cx, se, l);
        wide = narrow.clone();
    }
    let at = f.first_non_phi(h);
    let mut replaced = false;
    for (v, e) in exts {
        let bits = se.bits(e);
        let signed = f.op(v) == Op::SExt;
        let have = |se: &Scev, w: &[Counter]| w.iter().any(|c| se.bits(c.e) == bits && se.const_distance(e, c.e).is_some());
        if !have(se, &wide) {
            // The wide form of the counter it comes from, or its own.
            let mut base = e;
            let cx = Cx { ctx, f, an };
            let mut from = None;
            let mut kept = Fl::NONE;
            for (k, c) in narrow.iter().enumerate() {
                if se.bits(c.e) >= bits || se.node(c.e).ptr {
                    continue;
                }
                let first = if signed { se.sext(cx, c.e, bits) } else { se.zext(cx, c.e, bits) };
                let second = if signed { se.zext(cx, c.e, bits) } else { se.sext(cx, c.e, bits) };
                if let Some(x) = [first, second].into_iter().find(|&x| se.const_distance(e, x).is_some())
                    && se.affine_in(x, h).is_some() {
                        base = x;
                        from = Some(k);
                        kept = if signed == (x == first) { Fl::NSW } else { Fl::NUW };
                        break;
                    }
            }
            let cx = Cx { ctx, f, an };
            if !can_start(cx, se, base, l) {
                continue;
            }
            let fl = match se.affine_in(base, h) {
                Some((_, step)) => exact_sum(cx, se, base, step),
                None => Fl::NONE,
            };
            let (phi, next) = se.expand_rec(ctx, f, an, base);
            if f.op(next) == Op::Add {
                f.inst_mut(next).flags = fl;
            }
            wide.push(Counter { phi, e: base });
            if let Some(k) = from {
                // The narrow one is now the low part of the wide one.
                let c = narrow.remove(k);
                let ty = f.ty(c.phi);
                let t = f.insert_before(at, Inst::un(Op::Trunc, ty, phi).with(kept));
                fwd.set(c.phi, t);
            }
        }
        if let Some(x) = from_counter(ctx, f, an, se, &wide, e, v)
            && x != v {
                fwd.set(v, x);
                replaced = true;
            }
    }
    if replaced || cut {
        replaced |= widen_tests(ctx, f, an, se, l, &wide, outside);
    }
    replaced
}

/// Can the start and the step of this Rec be computed before the loop?
fn can_start(cx: Cx, se: &mut Scev, e: Ex, l: u32) -> bool {
    let (Some((s, t, _)), Some(pre)) = (se.as_affine(e), cx.an.preheader(l)) else { return false };
    let at = cx.f.term(pre);
    se.can_expand(cx, s, at) && se.can_expand(cx, t, at)
}

/// Comparisons of narrow counters with something that does not change now read the wide ones.
fn widen_tests(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, wide: &[Counter], outside: &mut Outside) -> bool {
    let h = an.header(l);
    let Some(pre) = an.preheader(l) else { return false };
    let mut changed = false;
    let mut work: Vec<(Val, Val, Val, IPred)> = Vec::new();
    for &b in &an.loops.loops[l as usize].blocks {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if i.op == Op::ICmp && Scev::handles(f, i.va()) && f.ty(i.va()).bits() < 64 {
                work.push((v, i.va(), i.vb(), i.ipred()));
            }
        }
    }
    for (v, x, y, p) in work {
        let b = f.block_of(v);
        let cx = Cx { ctx, f, an };
        let (mut a, mut c) = (se.at(cx, x, b), se.at(cx, y, b));
        let (mut p, mut limit) = (p, y);
        if se.affine_in(a, h).is_none() {
            (a, c, p, limit) = (c, a, p.swapped(), x);
        }
        if se.affine_in(a, h).is_some() && se.affine_in(c, h).is_some() {
            // Both move: both wide, or nothing.
            let signed = p.is_signed() || matches!(p, IPred::Eq | IPred::Ne);
            let (wa, wc) = (se.resize(cx, a, 64, signed), se.resize(cx, c, 64, signed));
            if let Some(m) = from_counter(ctx, f, an, se, wide, wa, v)
                && let Some(n) = from_counter(ctx, f, an, se, wide, wc, v)
            {
                *f.inst_mut(v) = Inst::icmp(p, m, n);
                changed = true;
            }
            continue;
        }
        if se.affine_in(a, h).is_none() || !se.invariant(cx, c, l) {
            continue;
        }
        let tries: &[bool] = match p {
            IPred::Eq | IPred::Ne => &[true, false],
            p if p.is_signed() => &[true],
            // Extending both signs keeps the unsigned order too: the negative ones stay above, in the same order.
            _ => &[false, true],
        };
        for &signed in tries {
            let bits = 64;
            let (wa, wc) = (se.resize(cx, a, bits, signed), se.resize(cx, c, bits, signed));
            let near = wide.iter().any(|w| se.bits(w.e) == bits && se.const_distance(wa, w.e).is_some());
            // Or its value at the next iteration, when the step is not a constant.
            let next = if near { None } else { next_counter(cx, se, wide, wa, v, l) };
            let end = f.term(pre);
            if !near && next.is_none() {
                continue;
            }
            // Computed anew, or what is there already, extended.
            let k = if se.can_expand(cx, wc, end) && se.cost(wc) <= CHEAP {
                se.expand(ctx, f, an, wc, Ty::I64, end)
            } else if !an.defined_in(f, limit, l) {
                f.insert_before(end, Inst::un(if signed { Op::SExt } else { Op::ZExt }, Ty::I64, limit))
            } else {
                continue;
            };
            if let Some(n) = next {
                if !crate::available(Cx { ctx, f, an }, n, v) {
                    f.move_before(v, n);
                }
                *f.inst_mut(v) = Inst::icmp(p, n, k);
                changed = true;
            } else if let Some(n) = from_counter(ctx, f, an, se, wide, wa, v) {
                *f.inst_mut(v) = Inst::icmp(p, n, k);
                changed = true;
            }
            // `k` may come straight from another loop.
            outside.note(f, an, v);
            break;
        }
    }
    changed
}

/// Counters that always hold the same number become one.
fn merge_counters(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, latch: Block, fwd: &mut Fwd) -> bool {
    let list = counters(Cx { ctx, f, an }, se, l);
    let mut changed = false;
    for i in 1..list.len() {
        let x = list[i];
        if fwd.get(x.phi) != x.phi {
            continue;
        }
        for &y in &list[..i] {
            if fwd.get(y.phi) != y.phi || !se.same(x.e, y.e) || f.ty(x.phi) != f.ty(y.phi) {
                continue;
            }
            // The one that stays must not be poison where the other is not.
            let (Some(nx), Some(ny)) = (f.phi_from(x.phi, latch), f.phi_from(y.phi, latch)) else { continue };
            let (ix, iy) = (*f.inst(nx), *f.inst(ny));
            let simple = |i: &Inst, p: Val| matches!(i.op, Op::Add | Op::Gep) && (i.va() == p || i.vb() == p && i.op == Op::Add);
            if !simple(&ix, x.phi) || !simple(&iy, y.phi) {
                continue;
            }
            f.inst_mut(ny).flags = Fl(ix.flags.0 & iy.flags.0);
            fwd.set(x.phi, y.phi);
            changed = true;
            break;
        }
    }
    changed
}

// ---- values after the loop ----

enum Exits {
    Same,
    Changed,
    /// Nothing of the loop matters any more: [`delete`] can remove it.
    Dead,
}

/// Computes what the loop leaves from its trip count.
fn exit_values(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, pre: Block, outside: &mut Outside) -> Exits {
    let cx = Cx { ctx, f, an };
    // What leaves, with the value it ends with if that is known.
    let mut leaving: Vec<(Val, Option<Ex>)> = Vec::new();
    let effects = has_effects(cx, l);
    let exact = se.trip(cx, l).exact.is_some();
    let ends = exact || f.attrs.has(FnAttr::MUSTPROGRESS);
    let sole = an.exit_block(l).filter(|_| crate::form::dedicated(an, l));
    for &b in &an.loops.loops[l as usize].blocks {
        for v in f.block_insts(b) {
            if outside.of(f, v).all(|u| an.loops.contains(l, f.block_of(u))) {
                continue;
            }
            let mut end = None;
            if exact && Scev::handles(f, v) && an.loops.of[b.ix()] == l {
                let e = se.of(cx, v);
                let x = se.at_exit(cx, e, l);
                end = x.filter(|&x| se.can_expand(cx, x, f.term(pre)));
            }
            leaving.push((v, end));
            if leaving.len() > 32 {
                return Exits::Same;
            }
        }
    }
    let known = leaving.iter().all(|x| x.1.is_some());
    let total: u32 = leaving.iter().map(|x| x.1.map_or(0, |e| se.cost(e))).sum();
    // The ends of its values are all that is left of it?
    let useless = !effects && ends && known && sole.is_some() && total <= CLOSED_FORM;
    let mut changed = false;
    for (v, end) in leaving {
        let Some(e) = end else { continue };
        if !useless && se.cost(e) > CHEAP {
            continue;
        }
        let ty = f.ty(v);
        let mut made: Option<Val> = None;
        let mut before: Option<Val> = None;
        let users: Vec<Val> = outside.of(f, v).collect();
        for u in users {
            let ub = f.block_of(u);
            if ub.is_none() || an.loops.contains(l, ub) {
                continue;
            }
            // After the loop when it can only be reached that way, else before it.
            let after = sole.filter(|&x| !useless && (f.op(u) != Op::Phi || !an.cfg.preds(ub).iter().any(|&p| an.loops.contains(l, p)) && x != ub));
            // Before the loop it runs even if that way out is not taken: only for free.
            if after.is_none() && !useless && se.cost(e) > 0 {
                continue;
            }
            let n = match after {
                Some(x) => *made.get_or_insert_with(|| {
                    let at = f.first_non_phi(x);
                    se.expand(ctx, f, an, e, ty, at)
                }),
                None => *before.get_or_insert_with(|| {
                    let at = f.term(pre);
                    se.expand(ctx, f, an, e, ty, at)
                }),
            };
            f.map_operands(u, |o| if o == v { n } else { o });
            changed = true;
            // The new value may itself leave a loop around.
            outside.note(f, an, u);
        }
    }
    if changed {
        // Readers of these values can now be read better, and the new instructions are known.
        se.reset(f);
    }
    if useless {
        Exits::Dead
    } else if changed {
        Exits::Changed
    } else {
        Exits::Same
    }
}

/// Does running this loop do anything but compute its values?
pub(crate) fn has_effects(cx: Cx, l: u32) -> bool {
    cx.an.loops.loops[l as usize].blocks.iter().any(|&b| {
        cx.f.block_insts(b).any(|v| {
            let i = cx.f.inst(v);
            match i.op {
                Op::Load => i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Monotonic,
                Op::Br | Op::CondBr | Op::Switch | Op::Phi => false,
                Op::Call => !zeus_opt::dce::removable_call(cx.ctx, cx.f, v),
                // What it says of the loop's accesses goes with them.
                Op::Intrin if i.sub == zeus_ir::Intrinsic::NoAliasScope as u16 => false,
                Op::Intrin => !zeus_ir::Intrinsic::from(i.sub).is_removable(),
                _ => !(i.op.is_pure() || cx.f.is_removable(v)) || !always_goes_on(cx.ctx, cx.f, v),
            }
        })
    })
}

/// Removes a loop that only leads to its exit.
fn delete(f: &mut Func, an: &Analyses, l: u32) {
    let (Some(pre), Some(x)) = (an.preheader(l), an.exit_block(l)) else { return };
    if f.first(pre).is_none() || f.op(f.term(pre)) != Op::Br {
        return;
    }
    // What the exit's phis take from the loop must be known before it, and one value.
    let mut new = Vec::new();
    let mut v = f.first(x);
    while f.op(v) == Op::Phi {
        let mut one = Val::NONE;
        let mut pairs = Vec::new();
        for (o, p) in f.phi_pairs(v) {
            if an.loops.contains(l, p) {
                if one.is_some() && one != o || an.defined_in(f, o, l) {
                    return;
                }
                one = o;
            } else {
                pairs.push((o, p));
            }
        }
        pairs.push((one, pre));
        new.push((v, pairs));
        v = f.next(v);
    }
    for (v, pairs) in new {
        let i = f.phi(f.ty(v), &pairs);
        *f.inst_mut(v) = i;
    }
    let t = f.term(pre);
    *f.inst_mut(t) = Inst::br(x);
    // Its blocks no longer count as predecessors of the exit: the phis are done.
    for &b in &an.loops.loops[l as usize].blocks {
        let t = f.term(b);
        let own: Vec<Block> = {
            let mut s = Vec::new();
            f.each_succ(t, |s2| s.push(s2));
            s
        };
        if own.contains(&x) {
            *f.inst_mut(t) = Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0);
        }
    }
}
