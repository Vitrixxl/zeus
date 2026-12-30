//! Chooses the counters of each loop again, from what the code generator is good at: addresses `base + index * {1, 2, 4, 8} + offset`, and
//! an addition whose result sets the flags of the branch that ends the loop. Everything derived from the old counters is computed
//! from the new ones; when that is not cheaper, the loop stays as it is.
use crate::an::{Analyses, Cx, NO_LOOP};
use crate::expr::{Ek, Ex, Nw, Scev};
use crate::indvars::Outside;
use zeus_ir::{Block, Ctx, Fl, Func, IPred, Inst, Op, Ty, Val};
use zeus_opt::fwd::Fwd;

/// A use of something derived from the counters, by something that is not.
#[derive(Copy, Clone, Debug)]
struct Use {
    user: Val,
    /// What it reads now.
    v: Val,
    e: Ex,
    start: Ex,
    step: Ex,
    /// The step, when it is a constant.
    k: Option<i64>,
    kind: Kind,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
enum Kind {
    /// The address of a load or a store.
    Address,
    Value,
    /// Read after the loop only.
    After,
}

/// A counter to make.
#[derive(Clone, Debug)]
struct Counter {
    start: Ex,
    step: Ex,
    k: Option<i64>,
    /// Ends at zero with the loop: its last addition is the test.
    ends: bool,
    phi: Val,
    next: Val,
}

/// How a use is computed: `base + counter * scale + disp`. `base` is NONE for nothing.
#[derive(Copy, Clone, Debug)]
struct Form {
    counter: usize,
    scale: i64,
    base: Ex,
    disp: i64,
    /// The counter after one more step.
    next: bool,
}

/// Loops must be in form; the control flow stays. True if something changed: dead code is left.
pub fn run(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, fwd: &mut Fwd) -> bool {
    se.start(f);
    fwd.reset();
    let mut outside = Outside::new(f, an);
    let mut changed = false;
    for l in (0..an.loops.loops.len() as u32).rev() {
        if an.preheader(l).is_none() || an.latch(l).is_none() || an.loops.loops[l as usize].blocks.len() > 150 {
            continue;
        }
        if one(ctx, f, an, se, l, &outside, fwd) {
            changed = true;
            se.reset(f);
            outside.grow(f, an);
        }
    }
    fwd.apply(f);
    changed
}

/// Offsets of offsets, as [`run`] writes them: `(x + 3) - 1`, `(p + 8)[i]`, `&p[i] - 8`. No optimizer comes after. Only when the inner one has no other
/// reader: a value of the end of a loop is taken from the next one of its counter on purpose, and the counter itself must not live on for it.
/// `uses`: how many readers each value has, as [`zeus_opt::dce::dce`] leaves it.
pub fn fold_offsets(f: &mut Func, an: &Analyses, uses: &[u32], fwd: &mut Fwd) -> bool {
    let mut changed = false;
    fwd.reset();
    for &b in &an.cfg.rpo {
        let mut v = f.first(b);
        while v.is_some() {
            let next = f.next(v);
            let i = *f.inst(v);
            let x = match i.op {
                Op::Add | Op::Gep => i.va(),
                _ => Val::NONE,
            };
            if x.is_some() && uses.get(x.ix()) == Some(&1) && !f.block_of(x).is_none() {
                let j = *f.inst(x);
                let new = match (i.op, j.op) {
                    (Op::Add, Op::Add) if i.ty.is_int() => match (f.as_sconst(i.vb()), f.as_sconst(j.vb())) {
                        (Some(a), Some(c)) => {
                            // What both promise is true of the sum, if they go the same way.
                            let same = (a < 0) == (c < 0) && a.checked_add(c).is_some_and(|s| i.ty.bits() == 64 || s >> (i.ty.bits() - 1) == s >> 63);
                            let flags = if same { Fl(i.flags.0 & j.flags.0).without(Fl::NUW) } else { Fl::NONE };
                            let k = f.iconst(i.ty, a.wrapping_add(c) as u64);
                            Some(Inst::bin(Op::Add, i.ty, j.va(), k).with(flags))
                        }
                        _ => None,
                    },
                    // One of the two at most has an index.
                    (Op::Gep, Op::Gep) if i.ty == Ty::PTR && j.ty == Ty::PTR && (i.vb().is_none() || j.vb().is_none()) => i.disp().checked_add(j.disp()).map(|d| {
                        let own = if i.vb().is_none() { j } else { i };
                        Inst::gep(j.va(), own.vb(), own.sub, d)
                    }),
                    _ => None,
                };
                if let Some(new) = new {
                    f.remove(x);
                    let nothing = if new.op == Op::Add { f.as_iconst(new.vb()) == Some(0) } else { new.vb().is_none() && new.disp() == 0 };
                    if nothing {
                        fwd.set(v, new.va());
                        f.remove(v);
                    } else {
                        *f.inst_mut(v) = new;
                    }
                    changed = true;
                }
            }
            v = next;
        }
    }
    fwd.apply(f);
    changed
}

/// `while ((x >>= 1) != 0)` was read as `x > 1`: with what `x` becomes, the old value need not live past its last step. Digits (`n /= 10`), bits.
pub fn after_step(ctx: &Ctx, f: &mut Func, an: &Analyses) -> bool {
    let mut changed = false;
    for lp in &an.loops.loops {
        if let [b] = lp.latches[..] {
            changed |= next_in_test(ctx, f, &lp.blocks, lp.header, b);
        }
        for &b in &lp.blocks {
            let t = *f.inst(f.term(b));
            if t.op != Op::CondBr || f.block_of(t.va()) != b {
                continue;
            }
            let (test, i) = (t.va(), *f.inst(t.va()));
            let Some(k) = (i.op == Op::ICmp).then(|| f.as_iconst(i.vb())).flatten() else { continue };
            let bits = f.ty(i.vb()).bits();
            // The first number that is not zero after the step, and is it signed?
            let (at, sign, zero) = match i.ipred() {
                IPred::Ugt => (k.checked_add(1), false, false),
                IPred::Uge => (Some(k), false, false),
                IPred::Ult => (Some(k), false, true),
                IPred::Ule => (k.checked_add(1), false, true),
                IPred::Sgt if k >> (bits - 1) == 0 => (k.checked_add(1), true, false),
                IPred::Slt if k >> (bits - 1) == 0 => (Some(k), true, true),
                _ => continue,
            };
            let Some(at) = at.filter(|&a| a > 1) else { continue };
            let step = |f: &Func, n: Val| {
                let s = f.inst(n);
                s.va() == i.va()
                    && match s.op {
                        Op::LShr if !sign => f.as_iconst(s.vb()).is_some_and(|c| c < 63 && 1 << c == at),
                        Op::AShr if sign => f.as_iconst(s.vb()).is_some_and(|c| c < 63 && 1 << c == at),
                        Op::UDiv if !sign => f.as_iconst(s.vb()) == Some(at),
                        Op::SDiv if sign => f.as_iconst(s.vb()) == Some(at),
                        _ => false,
                    }
            };
            let Some(n) = f.block_insts(b).find(|&n| step(f, n)) else { continue };
            // Nobody else wants the old value later.
            let last = |f: &Func, u: Val| f.block_of(u) == b && (u == test || u == n || f.op(u) != Op::Phi && before(f, u, test));
            if f.layout.iter().any(|&c| f.block_insts(c).any(|u| uses(f, u, i.va()) && !last(f, u))) {
                continue;
            }
            if !before(f, n, test) {
                f.move_before(test, n);
            }
            // `exact` was only a promise about the turns that go on.
            f.inst_mut(n).flags = Fl::NONE;
            let none = f.iconst(f.ty(n), 0);
            let p = match (sign, zero) {
                (false, false) => IPred::Ne,
                (false, true) => IPred::Eq,
                (true, false) => IPred::Sgt,
                (true, true) => IPred::Sle,
            };
            *f.inst_mut(test) = Inst::icmp(p, n, none);
            changed = true;
        }
    }
    changed
}
/// `i < 8192` at the end of a loop, before `i + 1`: with `i + 1 < 8193`, one register does, and the comparison goes with its branch.
fn next_in_test(ctx: &Ctx, f: &mut Func, blocks: &[Block], h: Block, b: Block) -> bool {
    let t = *f.inst(f.term(b));
    if t.op != Op::CondBr || f.block_of(t.va()) != b || t.b == t.c {
        return false;
    }
    let (test, i) = (t.va(), *f.inst(t.va()));
    let v = i.va();
    if i.op != Op::ICmp || f.op(v) != Op::Phi || f.block_of(v) != h || !f.ty(v).is_int() || f.ty(v).bits() > 64 {
        return false;
    }
    let (Some(c), Some(n)) = (f.as_sconst(i.vb()), f.phi_from(v, b)) else { return false };
    let next = *f.inst(n);
    if next.op != Op::Add || next.va() != v || f.block_of(n) != b {
        return false;
    }
    let Some(k) = f.as_sconst(next.vb()).filter(|&k| k != 0) else { return false };
    let w = f.ty(v).bits();
    // Never further than where the test lets it go on, plus a step: the next one must not wrap, or it would say the contrary.
    let stay = if t.b == h.0 { i.ipred() } else { i.ipred().inverse() };
    let (c, k) = (c as i128, k as i128);
    let (low, high) = if stay.is_signed() { (-(1i128 << (w - 1)), (1i128 << (w - 1)) - 1) } else { (0, (1i128 << w) - 1) };
    let c = if stay.is_signed() { c } else { c & high };
    let up = matches!(stay, IPred::Ult | IPred::Ule | IPred::Slt | IPred::Sle);
    if !matches!(stay, IPred::Eq | IPred::Ne) {
        if up != (k > 0) {
            return false;
        }
        let mut far = c + k;
        for (x, p) in f.phi_pairs(v) {
            if p != b {
                let s = zeus_opt::bits::known(ctx, f, x);
                let e = match (stay.is_signed(), up) {
                    (true, true) => s.shi as i128,
                    (true, false) => s.slo as i128,
                    (false, true) => s.hi as i128,
                    (false, false) => s.lo as i128,
                };
                far = if up { far.max(e) } else { far.min(e) };
            }
        }
        if far + k < low || far + k > high {
            return false;
        }
    }
    // Nobody wants the old value later. (The other blocks of the loop come before this one.)
    let last = |f: &Func, u: Val| {
        let at = f.block_of(u);
        u == test || u == n || if f.op(u) == Op::Phi { f.phi_pairs(u).all(|(x, p)| x != v || p != b && blocks.contains(&p)) } else if at == b { before(f, u, test) } else { blocks.contains(&at) }
    };
    if f.layout.iter().any(|&c| f.block_insts(c).any(|u| uses(f, u, v) && !last(f, u))) {
        return false;
    }
    // Others may read the comparison: it says the same.
    if !before(f, n, test) {
        f.move_before(test, n);
    }
    f.inst_mut(n).flags = Fl::NONE;
    let c = f.iconst(f.ty(v), (c + k) as u64 & zeus_ir::trunc(u64::MAX, w));
    *f.inst_mut(test) = Inst::icmp(i.ipred(), n, c);
    true
}
fn uses(f: &Func, u: Val, v: Val) -> bool {
    let mut x = false;
    f.each_operand(u, |o| x |= o == v);
    x
}
/// Of two instructions of one block, is `a` the first one?
fn before(f: &Func, a: Val, b: Val) -> bool {
    let mut v = f.next(a);
    while v.is_some() {
        if v == b {
            return true;
        }
        v = f.next(v);
    }
    false
}

fn is_web(f: &Func, v: Val) -> bool {
    use Op::*;
    matches!(f.op(v), Add | Sub | Mul | Shl | Gep | ZExt | SExt | Trunc | Or | Phi)
}

struct Loop<'a> {
    an: &'a Analyses,
    l: u32,
    pre: Block,
    latch: Block,
    head: Block,
}

fn one(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, outside: &Outside, fwd: &mut Fwd) -> bool {
    let lp = Loop { an, l, pre: an.preheader(l).unwrap(), latch: an.latch(l).unwrap(), head: an.header(l) };
    let blocks = &an.loops.loops[l as usize].blocks;
    // What is derived from the counters of this loop, by linear expressions.
    let mut web: Vec<(Val, Ex)> = Vec::new();
    {
        let cx = Cx { ctx, f, an };
        for &b in blocks {
            if an.loops.of[b.ix()] != l {
                continue;
            }
            for v in f.block_insts(b) {
                if is_web(f, v) && Scev::handles(f, v) {
                    let e = se.of(cx, v);
                    if se.affine_in(e, lp.head).is_some() {
                        web.push((v, e));
                    }
                }
            }
            if web.len() > 200 {
                return false;
            }
        }
    }
    if web.is_empty() {
        return false;
    }
    web.sort_unstable_by_key(|w| w.0);
    let find = |v: Val| web.binary_search_by_key(&v, |w| w.0).ok();
    // The test of the latch, when it can be another one.
    let test = latch_test(ctx, f, &lp, se);
    let mut uses: Vec<Use> = Vec::new();
    // Per element of the web: read by something else than an address?
    let mut plain = vec![false; web.len()];
    let mut read = vec![false; web.len()];
    let mut ok = true;
    for &b in blocks {
        for u in f.block_insts(b) {
            if test.as_ref().is_some_and(|t| t.cmp == u) {
                continue;
            }
            let i = *f.inst(u);
            let mine = find(u);
            let mut see = |v: Val, address: bool| {
                let Some(k) = find(v) else { return };
                read[k] = true;
                plain[k] |= !address;
                if mine.is_some() {
                    return;
                }
                let e = web[k].1;
                let (start, step) = se.affine_in(e, lp.head).unwrap();
                let kind = if address { Kind::Address } else { Kind::Value };
                uses.push(Use { user: u, v, e, start, step, k: se.as_sconst(step), kind });
            };
            match i.op {
                Op::Load => see(i.va(), true),
                Op::Store => {
                    see(i.va(), false);
                    see(i.vb(), true);
                }
                _ => f.each_operand(u, |v| see(v, false)),
            }
        }
    }
    for (k, &(v, e)) in web.iter().enumerate() {
        for u in outside.of(f, v) {
            if an.loops.contains(l, f.block_of(u)) {
                continue;
            }
            read[k] = true;
            let (start, step) = se.affine_in(e, lp.head).unwrap();
            let kind = if after_place(f, &lp, u, v).is_some() { Kind::After } else { Kind::Value };
            uses.push(Use { user: u, v, e, start, step, k: se.as_sconst(step), kind });
        }
    }
    if uses.len() > 100 {
        return false;
    }
    // ---- what it costs now ----
    let mut before = 0;
    let mut before_regs = 0;
    let mut fixed: Vec<Val> = Vec::new();
    for (k, &(v, _)) in web.iter().enumerate() {
        let i = f.inst(v);
        if !read[k] {
            continue;
        }
        before += match i.op {
            Op::Phi if f.block_of(v) == lp.head => {
                before_regs += 1;
                0
            }
            Op::Phi | Op::Trunc => 0,
            // Part of the instructions that access memory there.
            Op::Gep if !plain[k] && matches!(i.sub, 0 | 1 | 2 | 4 | 8) => {
                // Unless its own parts are addresses that also need a register: counted by themselves.
                0
            }
            Op::Mul => 2,
            // An index that no address can scale by itself.
            Op::Gep if i.vb().is_some() && i.sub > 8 => if i.sub.is_power_of_two() { 2 } else { 3 },
            _ => 1,
        };
        f.each_operand(v, |o| {
            if find(o).is_none() && !f.op(o).is_const() && !fixed.contains(&o) {
                fixed.push(o);
            }
        });
    }
    before_regs += fixed.len() as u32;
    if let Some(t) = &test {
        before += !t.free as u32;
    }
    // ---- what it could cost ----
    let cx = Cx { ctx, f, an };
    let end = f.term(lp.pre);
    let mut counters: Vec<Counter> = Vec::new();
    let mut forms: Vec<Option<Form>> = vec![None; uses.len()];
    let mut after = 0;
    let blank = |start, step, k| Counter { start, step, k, ends: false, phi: Val::NONE, next: Val::NONE };
    // Values first: each needs a register, which addresses can then use. Wide indices that move by one come first: the others can be
    // computed from them.
    let mut order: Vec<usize> = (0..uses.len()).filter(|&n| uses[n].kind == Kind::Value).collect();
    order.sort_by_key(|&n| {
        let u = &uses[n];
        (f.ty(u.v).is_ptr(), u8::MAX - se.bits(u.e), u.k.map_or(i64::MAX, |k| k.saturating_abs()))
    });
    // Values computed at each iteration, or where they are needed: counted once each.
    let mut made: Vec<Val> = Vec::new();
    let mut bases: Vec<Ex> = Vec::new();
    for &n in &order {
        let u = uses[n];
        let bits = se.bits(u.e);
        // A pointer can be read as a number, not the other way around.
        let wants_ptr = f.ty(u.v).is_ptr();
        let have = counters.iter().position(|c| {
            let cb = se.bits(c.start);
            cb == bits && se.node(c.start).ptr == wants_ptr && se.same(c.step, u.step) && se.const_distance(u.start, c.start).is_some()
        });
        // The low part of a wider counter.
        let have = have.or_else(|| {
            (0..counters.len()).find(|&c| {
                let (s, t) = (counters[c].start, counters[c].step);
                se.bits(s) > bits && !se.node(s).ptr && {
                    let (s, t) = (se.trunc(cx, s, bits), se.trunc(cx, t, bits));
                    se.same(t, u.step) && se.const_distance(u.start, s).is_some()
                }
            })
        });
        if have.is_none()
            && let Some(x) = derive(cx, se, &counters, &u, &uses, &bases, &lp)
        {
            if !made.contains(&u.v) {
                made.push(u.v);
                after += 1;
            }
            if x.base != Ex::NONE && !bases.contains(&x.base) {
                bases.push(x.base);
            }
            forms[n] = Some(x);
            continue;
        }
        // The test at the end reads the counter after a step that is no constant: a counter that starts one step before gives it for free.
        if have.is_none() && u.k.is_none() && !wants_ptr && steps_there(f, &lp, &u) {
            let early = se.sub(cx, u.start, u.step);
            let c = counters.iter().position(|c| se.bits(c.start) == bits && se.same(c.step, u.step) && se.same(c.start, early)).unwrap_or_else(|| {
                counters.push(blank(early, u.step, None));
                counters.len() - 1
            });
            forms[n] = Some(Form { counter: c, scale: 1, base: Ex::NONE, disp: 0, next: true });
            continue;
        }
        let c = have.unwrap_or_else(|| {
            counters.push(blank(u.start, u.step, u.k));
            counters.len() - 1
        });
        let s = if se.bits(counters[c].start) > bits { se.trunc(cx, counters[c].start, bits) } else { counters[c].start };
        let d = se.const_distance(u.start, s).unwrap();
        let disp = zeus_ir::sext(d, bits as u32);
        if d != 0 && !made.contains(&u.v) {
            made.push(u.v);
            // The next value is computed anyway.
            let is_next = u.k == Some(disp) && an.dom.dominates(f.block_of(u.user), lp.latch) && f.op(u.user) != Op::Phi
                || u.k == Some(disp) && f.op(u.user) == Op::Phi && f.block_of(u.user) == lp.head;
            after += !is_next as u32;
        }
        forms[n] = Some(Form { counter: c, scale: 1, base: Ex::NONE, disp, next: false });
    }
    let mut can_end = test.is_some();
    // Then addresses, by step. Bases that differ by a constant share a register.
    let mut left: Vec<usize> = (0..uses.len()).filter(|&n| uses[n].kind == Kind::Address).collect();
    let fits = |s: i64, u: i64| u != 0 && s % u == 0 && matches!(s / u, 1 | 2 | 4 | 8);
    while !left.is_empty() {
        // A 64-bit counter that is there already.
        let mut group: Vec<usize> = Vec::new();
        let mut with = usize::MAX;
        for (c, x) in counters.iter().enumerate() {
            if se.bits(x.start) != 64 || se.node(x.start).ptr {
                continue;
            }
            if let Some(t) = x.k {
                group = left.iter().copied().filter(|&n| uses[n].k.is_some_and(|s| fits(s, t))).collect();
            } else {
                group = left.iter().copied().filter(|&n| se.same(uses[n].step, x.step)).collect();
            }
            if !group.is_empty() {
                with = c;
                break;
            }
        }
        if with == usize::MAX {
            let first = uses[left[0]];
            if let Some(s0) = first.k {
                // The unit that serves the most.
                let sign = s0.signum();
                let mut best = (0, s0);
                for u in [sign, s0, s0 / 2, s0 / 4, s0 / 8] {
                    if fits(s0, u) {
                        let n = left.iter().filter(|&&n| uses[n].k.is_some_and(|s| fits(s, u))).count();
                        if n > best.0 {
                            best = (n, u);
                        }
                    }
                }
                let unit = best.1;
                group = left.iter().copied().filter(|&n| uses[n].k.is_some_and(|s| fits(s, unit))).collect();
                let distinct = count_bases(se, &uses, &group);
                let exact = unit.abs() == 1 || test.as_ref().is_some_and(|t| t.few(unit));
                if can_end && exact {
                    // Counts up to zero: the bases move to the end of what is accessed.
                    can_end = false;
                    let t = test.as_ref().unwrap();
                    let step = se.konst(cx, unit as u64, 64);
                    let start = se.scale(cx, t.turns, unit.wrapping_neg() as u64, Nw::NONE);
                    counters.push(Counter { ends: true, ..blank(start, step, Some(unit)) });
                } else if distinct > 1 {
                    let (zero, step) = (se.konst(cx, 0, 64), se.konst(cx, unit as u64, 64));
                    counters.push(blank(zero, step, Some(unit)));
                } else {
                    // One pointer that moves.
                    let lead = group[0];
                    group.retain(|&n| uses[n].k == Some(s0));
                    counters.push(blank(uses[lead].start, uses[lead].step, Some(s0)));
                }
            } else {
                group = left.iter().copied().filter(|&n| se.same(uses[n].step, first.step)).collect();
                if count_bases(se, &uses, &group) > 1 {
                    let zero = se.konst(cx, 0, 64);
                    counters.push(blank(zero, first.step, None));
                } else {
                    counters.push(blank(first.start, first.step, None));
                }
            }
            with = counters.len() - 1;
        }
        let c = counters[with].clone();
        for &n in &group {
            let u = uses[n];
            let scale = match (u.k, c.k) {
                (Some(s), Some(t)) => s / t,
                _ => 1,
            };
            // base + scale × start = the first address
            let back = se.scale(cx, c.start, scale.wrapping_neg() as u64, Nw::NONE);
            let r = se.add(cx, u.start, back, Nw::NONE);
            let (base, disp) = split(cx, se, r);
            if disp as i32 as i64 != disp {
                return false;
            }
            let base = if se.is_const(base, 0) { Ex::NONE } else { base };
            // A counter that is the pointer has nothing to add; any other needs one to start from.
            if base == Ex::NONE && !se.node(c.start).ptr || base != Ex::NONE && !se.node(base).ptr {
                return false;
            }
            if base != Ex::NONE && !bases.iter().any(|&b| se.same(b, base)) {
                bases.push(base);
            }
            forms[n] = Some(Form { counter: with, scale, base, disp, next: false });
        }
        left.retain(|n| !group.contains(n));
    }
    // The test: on a counter that ends at zero, on one that is kept, or on one of its own.
    let mut keep_test = false;
    if let Some(t) = &test
        && can_end
    {
        let kept = counters.iter().position(|c| {
            se.bits(c.start) == se.bits(t.e) && se.same(c.step, t.step) && se.const_distance(t.start, c.start).is_some()
        });
        if let Some(c) = kept {
            keep_test = true;
            let d = se.const_distance(t.start, counters[c].start).unwrap();
            let disp = zeus_ir::sext(d, se.bits(t.e) as u32);
            uses.push(Use { user: t.cmp, v: t.v, e: t.e, start: t.start, step: t.step, k: se.as_sconst(t.step), kind: Kind::Value });
            forms.push(Some(Form { counter: c, scale: 1, base: Ex::NONE, disp, next: false }));
            after += !t.free as u32 + (d != 0 && se.as_sconst(t.step) != Some(disp)) as u32;
        } else {
            let one = se.konst(cx, 1, 64);
            let start = se.neg(cx, t.turns);
            counters.push(Counter { ends: true, ..blank(start, one, Some(1)) });
        }
    }
    // What is read after the loop.
    let mut finals: Vec<Option<Ex>> = vec![None; uses.len()];
    for n in 0..uses.len() {
        let u = uses[n];
        if u.kind != Kind::After {
            continue;
        }
        let e = se.at_exit(cx, u.e, l);
        if let Some(e) = e
            && se.cost(e) <= 4
            && se.can_expand(cx, e, end)
        {
            finals[n] = Some(e);
            continue;
        }
        let bits = se.bits(u.e);
        let from = counters.iter().position(|c| {
            // From an index, or from the very same pointer.
            let ptr = se.node(c.start).ptr;
            se.bits(c.start) == bits
                && if ptr {
                    se.same(c.step, u.step) && se.const_distance(u.start, c.start).is_some()
                } else {
                    se.same(c.step, u.step) || matches!((c.k, u.k), (Some(a), Some(b)) if b % a == 0)
                }
        });
        let c = match from {
            Some(c) => c,
            None => {
                counters.push(blank(u.start, u.step, u.k));
                counters.len() - 1
            }
        };
        let scale = match (counters[c].k, u.k) {
            (Some(a), Some(b)) => b / a,
            _ => 1,
        };
        let back = se.scale(cx, counters[c].start, scale.wrapping_neg() as u64, Nw::NONE);
        let base = se.add(cx, u.start, back, Nw::NONE);
        forms[n] = Some(Form { counter: c, scale, base, disp: 0, next: false });
    }
    if counters.is_empty() {
        return false;
    }
    after += counters.len() as u32;
    let mut setup = 0;
    for c in &counters {
        for e in [c.start, c.step] {
            ok &= se.can_expand(cx, e, end);
            // What moves out of the loops around is paid once.
            setup += if ok && se.outermost(cx, e, end) != end { 0 } else { se.cost(e) };
        }
    }
    for &b in &bases {
        ok &= se.can_expand(cx, b, end);
        setup += if ok && se.outermost(cx, b, end) != end { 0 } else { se.cost(b) };
    }
    for f in forms.iter().flatten() {
        if f.base != Ex::NONE {
            ok &= se.can_expand(cx, f.base, end);
        }
    }
    let after_regs = (counters.len() + bases.len()) as u32;
    let better = after < before || after == before && after_regs < before_regs;
    // The starts of the counters that go away are no longer computed.
    let mut spared = 0;
    for &(v, e) in &web {
        if f.op(v) == Op::Phi && f.block_of(v) == lp.head {
            let (s, _) = se.affine_in(e, lp.head).unwrap();
            spared += if se.outermost(cx, s, end) != end { 0 } else { se.cost(s) };
        }
    }
    let setup = setup - spared.min(setup);
    // Iterations it takes to pay for what is done before the loop.
    let runs = se.trip(cx, l).max.map_or(12, |m| m.min(12) as u32 + 1);
    let paid = after == before || (before - after.min(before)) * runs >= setup;
    if !ok || !better || !paid || after_regs > before_regs.max(9) + 2 {
        return false;
    }
    se.share(true);
    rewrite(ctx, f, &lp, se, &uses, &forms, &finals, &mut counters, test, keep_test, fwd);
    se.share(false);
    true
}

/// Is this a comparison at the end of the loop, that reads what a phi of the header takes from there?
fn steps_there(f: &Func, lp: &Loop, u: &Use) -> bool {
    f.op(u.user) == Op::ICmp
        && f.block_of(u.user) == lp.latch
        && f.block_insts(lp.head).take_while(|&p| f.op(p) == Op::Phi).any(|p| f.phi_from(p, lp.latch) == Some(u.v))
}

/// The block, in the loop but in none inside, that dominates everything that reads `v` as a value.
fn place(f: &Func, lp: &Loop, uses: &[Use], v: Val) -> Block {
    let mut b = Block::NONE;
    let mut add = |x: Block| b = crate::licm::common(lp.an, b, x);
    for u in uses.iter().filter(|u| u.v == v && u.kind == Kind::Value) {
        if f.op(u.user) == Op::Phi {
            f.phi_pairs(u.user).filter(|p| p.0 == v).for_each(|p| add(p.1));
        } else {
            add(f.block_of(u.user));
        }
    }
    while lp.an.loops.of[b.ix()] != lp.l {
        b = lp.an.dom.idom[b.ix()];
    }
    b
}

/// Computes a value from a counter that is there with one more instruction, when that is no more work than a counter of its own:
/// it is not needed at every iteration, or it takes no other register.
fn derive(cx: Cx, se: &mut Scev, counters: &[Counter], u: &Use, uses: &[Use], bases: &[Ex], lp: &Loop) -> Option<Form> {
    let bits = se.bits(u.e);
    let ptr = se.node(u.start).ptr;
    let k = u.k?;
    let rare = !lp.an.dom.dominates(place(cx.f, lp, uses, u.v), lp.latch);
    for (n, c) in counters.iter().enumerate() {
        let Some(t) = c.k else { continue };
        if se.node(c.start).ptr || se.bits(c.start) < bits || k % t != 0 {
            continue;
        }
        let scale = k / t;
        let start = se.trunc(cx, c.start, bits);
        let back = se.scale(cx, start, scale.wrapping_neg() as u64, Nw::NONE);
        let r = se.add(cx, u.start, back, Nw::NONE);
        let (base, disp) = split(cx, se, r);
        let free = se.is_const(base, 0);
        // What one address computation can do.
        let simple = matches!(scale, 1 | 2 | 4 | 8) || matches!(scale, 3 | 5 | 9) && free;
        if !simple || disp as i32 as i64 != disp || ptr && !se.node(base).ptr || ptr && bits != 64 {
            continue;
        }
        if free || rare || bases.contains(&base) {
            return Some(Form { counter: n, scale, base: if free { Ex::NONE } else { base }, disp, next: false });
        }
    }
    None
}

/// How many registers these addresses start from, those at a constant distance counted once.
fn count_bases(se: &Scev, uses: &[Use], group: &[usize]) -> usize {
    let mut seen: Vec<Ex> = Vec::new();
    for &n in group {
        let s = uses[n].start;
        if !seen.iter().any(|&x| se.const_distance(x, s).is_some()) {
            seen.push(s);
        }
    }
    seen.len()
}

/// Cuts a constant off an invariant.
fn split(cx: Cx, se: &mut Scev, e: Ex) -> (Ex, i64) {
    let n = *se.node(e);
    if n.kind == Ek::Sum && n.k != 0 {
        let k = n.k as i64;
        if k as i32 as i64 == k {
            return (se.add_const(cx, e, k.wrapping_neg()), k);
        }
    }
    (e, 0)
}

/// Where the value `v` read by `u`, out of the loop, can be computed again: only when the loop is over for sure.
fn after_place(f: &Func, lp: &Loop, u: Val, v: Val) -> Option<Val> {
    let b = f.block_of(u);
    let inside = |p: Block| lp.an.loops.contains(lp.l, p);
    if f.op(u) == Op::Phi {
        // At the end of the block it comes from, when that is the only one, out of any loop inside the one around.
        let mut from = Block::NONE;
        for (o, p) in f.phi_pairs(u) {
            if o == v {
                if inside(p) || !from.is_none() && from != p {
                    from = Block::NONE;
                    break;
                }
                from = p;
            }
        }
        if !from.is_none() && lp.an.loops.depth(from) < lp.an.loops.depth(lp.head) {
            return Some(f.term(from));
        }
        // A copy at the exit: the phi itself is replaced.
        let one = lp.an.cfg.preds(b).len() == 1 && lp.an.cfg.preds(b).iter().all(|&p| inside(p));
        return one.then(|| f.first_non_phi(b));
    }
    match lp.an.exit_block(lp.l) {
        Some(x) if lp.an.cfg.preds(x).iter().all(|&p| inside(p)) => Some(f.first_non_phi(x)),
        // Not in a loop that would compute it again and again.
        _ if lp.an.loops.depth(b) < lp.an.loops.depth(lp.head) => Some(u),
        _ => None,
    }
}

/// The comparison that ends the loop at its latch, alone in deciding that.
struct Test {
    cmp: Val,
    /// The side of it that moves.
    v: Val,
    e: Ex,
    start: Ex,
    step: Ex,
    /// Iterations when it is what ends the loop, on 64 bits.
    turns: Ex,
    max: Option<u64>,
    /// Already an addition compared with zero.
    free: bool,
}

impl Test {
    /// Can a counter that moves by `unit` only be zero at the end?
    fn few(&self, unit: i64) -> bool {
        self.max.is_some_and(|m| (m as u128 + 1) * unit.unsigned_abs() as u128 <= u64::MAX as u128)
    }
}

fn latch_test(ctx: &Ctx, f: &Func, lp: &Loop, se: &mut Scev) -> Option<Test> {
    let cx = Cx { ctx, f, an: lp.an };
    let t = *f.inst(f.term(lp.latch));
    if t.op != Op::CondBr || t.b == t.c || (t.b != lp.head.0 && t.c != lp.head.0) {
        return None;
    }
    let cmp = t.va();
    let i = *f.inst(cmp);
    if i.op != Op::ICmp || lp.an.loops.of.get(f.block_of(cmp).ix()).copied().unwrap_or(NO_LOOP) != lp.l || !Scev::handles(f, i.va()) {
        return None;
    }
    // Read by this branch only.
    let mut reads = 0;
    for &b in &lp.an.loops.loops[lp.l as usize].blocks {
        for u in f.block_insts(b) {
            f.each_operand(u, |o| reads += (o == cmp) as u32);
        }
    }
    let count = se.trip(cx, lp.l).exits.iter().find(|e| e.from == lp.latch)?.count?;
    let max = se.trip(cx, lp.l).max;
    let at = f.block_of(cmp);
    let (mut v, mut o) = (i.va(), i.vb());
    let mut e = se.at(cx, v, at);
    if se.affine_in(e, lp.head).is_none() {
        (v, o) = (o, v);
        e = se.at(cx, v, at);
    }
    let (start, step) = se.affine_in(e, lp.head)?;
    // One more than the count: before the extension when that does not wrap, n - 1 + 1 is then n.
    let turns = if se.range_at(cx, count, lp.head).umax() < crate::range::mask(se.bits(count)) {
        let n = se.add_const(cx, count, 1);
        se.zext(cx, n, 64)
    } else {
        let n = se.zext(cx, count, 64);
        se.add_const(cx, n, 1)
    };
    let free = f.as_iconst(o) == Some(0) && matches!(f.op(v), Op::Add | Op::Sub) && matches!(i.ipred(), IPred::Eq | IPred::Ne);
    let ok = reads == 1 && se.can_expand(cx, turns, f.term(lp.pre)) && se.cost(turns) <= 12;
    ok.then_some(Test { cmp, v, e, start, step, turns, max, free })
}

#[allow(clippy::too_many_arguments)]
fn rewrite(
    ctx: &Ctx,
    f: &mut Func,
    lp: &Loop,
    se: &mut Scev,
    uses: &[Use],
    forms: &[Option<Form>],
    finals: &[Option<Ex>],
    counters: &mut [Counter],
    test: Option<Test>,
    keep_test: bool,
    fwd: &mut Fwd,
) {
    let an = lp.an;
    let end = f.term(lp.pre);
    // Bases first: the new phis then read values that exist.
    let mut regs: Vec<(Ex, Val)> = Vec::new();
    for x in forms.iter().flatten() {
        if x.base != Ex::NONE && !regs.iter().any(|r| r.0 == x.base) {
            let bits = se.bits(x.base);
            let ty = if se.node(x.base).ptr { Ty::PTR } else { Ty::int(bits as u32) };
            let at = se.outermost(Cx { ctx, f, an }, x.base, end);
            let v = se.expand(ctx, f, an, x.base, ty, at);
            regs.push((x.base, v));
        }
    }
    // Left from its end only: the counters have moved then.
    let at_end = an.exits(lp.l).all(|e| e.0 == lp.latch);
    let base_of = |regs: &[(Ex, Val)], e: Ex| regs.iter().find(|r| r.0 == e).unwrap().1;
    for c in counters.iter_mut() {
        let ptr = se.node(c.start).ptr;
        let ty = if ptr { Ty::PTR } else { Ty::int(se.bits(c.start) as u32) };
        let at = se.outermost(Cx { ctx, f, an }, c.start, end);
        let s = se.expand(ctx, f, an, c.start, ty, at);
        let at = se.outermost(Cx { ctx, f, an }, c.step, end);
        let by = se.expand(ctx, f, an, c.step, Ty::int(se.bits(c.step) as u32), at);
        let i = f.phi(ty, &[(s, lp.pre), (s, lp.latch)]);
        let first = f.first(lp.head);
        c.phi = f.insert_before(first, i);
        let next = match c.k {
            Some(k) if ptr && k as i32 as i64 == k => Inst::offset(c.phi, k as i32),
            _ if ptr => Inst::gep(c.phi, by, 1, 0),
            _ => Inst::bin(Op::Add, ty, c.phi, by),
        };
        // As late as possible, except when something in the loop reads it: see below.
        c.next = f.insert_before(f.term(lp.latch), next);
        crate::set_phi_from(f, c.phi, lp.latch, c.next);
    }
    let mut made: Vec<(Val, Val)> = Vec::new();
    for (n, u) in uses.iter().enumerate() {
        if u.kind == Kind::After {
            let Some(at) = after_place(f, lp, u.user, u.v) else { unreachable!("place of a value read after the loop") };
            let ty = f.ty(u.v);
            let v = match (finals[n], forms[n]) {
                (Some(e), _) => se.expand(ctx, f, an, e, ty, at),
                (_, Some(x)) => {
                    let base = (x.base != Ex::NONE).then(|| base_of(&regs, x.base));
                    let c = &counters[x.counter];
                    match c.k.filter(|&k| at_end && k.checked_mul(x.scale).is_some_and(|d| i32::try_from(d).is_ok())) {
                        // From the value after the last step: the one before would need a register of its own, and a copy at each turn.
                        Some(k) => {
                            // Zero, for a counter that ends there.
                            let next = if c.ends && test.is_some() && !keep_test && !f.ty(c.next).is_ptr() { f.iconst(f.ty(c.next), 0) } else { c.next };
                            let moved = Counter { phi: next, ..c.clone() };
                            let v = value(ctx, f, &moved, x, base, ty, at);
                            let back = -(k * x.scale);
                            if ty.is_ptr() {
                                far(ctx, f, v, back, at)
                            } else {
                                let d = f.iconst(ty, back as u64);
                                zeus_opt::simplify::emit(ctx, f, at, Inst::bin(Op::Add, ty, v, d))
                            }
                        }
                        None => value(ctx, f, c, x, base, ty, at),
                    }
                }
                _ => unreachable!(),
            };
            // A copy at the exit goes; any other phi gets it from the block the value comes from.
            if f.op(u.user) == Op::Phi && f.block_of(at) == f.block_of(u.user) {
                fwd.set(u.user, v);
            } else {
                f.map_operands(u.user, |o| if o == u.v { v } else { o });
            }
            continue;
        }
        let x = forms[n].unwrap();
        let c = &counters[x.counter];
        if u.kind == Kind::Address {
            let (b, i, s) = if x.base == Ex::NONE { (c.phi, Val::NONE, 0) } else { (base_of(&regs, x.base), c.phi, x.scale as u16) };
            let (b, i) = as_address(ctx, f, b, i, s, u.user, if x.base == Ex::NONE { u.user } else { end });
            let p = if x.disp == 0 && i.is_none() { b } else { f.insert_before(u.user, Inst::gep(b, i, s, x.disp as i32)) };
            let i = f.inst_mut(u.user);
            if i.op == Op::Load { i.a = p.0 } else { i.b = p.0 }
            continue;
        }
        // A value: the counter, its next value, or one computed from it, once, where the old one was.
        let ty = f.ty(u.v);
        let simple = x.scale == 1 && x.base == Ex::NONE;
        let shared = if simple && (x.disp == 0 || x.next || c.k == Some(x.disp)) {
            None
        } else {
            Some(match made.iter().find(|m| m.0 == u.v) {
                Some(m) => m.1,
                None => {
                    // Where the old one was, or later if nothing needs it before.
                    let b = place(f, lp, uses, u.v);
                    let at = if f.block_of(u.v) == b && f.op(u.v) != Op::Phi { u.v } else { f.first_non_phi(b) };
                    let base = (x.base != Ex::NONE).then(|| base_of(&regs, x.base));
                    let v = derived(ctx, f, c, x, base, ty, at);
                    made.push((u.v, v));
                    v
                }
            })
        };
        if f.op(u.user) == Op::Phi {
            let pairs: Vec<(Val, Block)> = f.phi_pairs(u.user).collect();
            for (o, p) in pairs {
                if o == u.v {
                    let at = f.term(p);
                    let v = shared.unwrap_or_else(|| near(ctx, f, lp, c, x, ty, at));
                    crate::set_phi_from(f, u.user, p, v);
                }
            }
        } else {
            let v = shared.unwrap_or_else(|| near(ctx, f, lp, c, x, ty, u.user));
            f.map_operands(u.user, |o| if o == u.v { v } else { o });
        }
    }
    if test.is_some() && !keep_test {
        let c = counters.iter().find(|c| c.ends).expect("a counter that ends");
        let zero = f.iconst(Ty::I64, 0);
        let term = f.term(lp.latch);
        // Right after the addition, right before the branch.
        f.move_before(term, c.next);
        let more = f.insert_before(term, Inst::icmp(IPred::Ne, c.next, zero));
        let i = f.inst_mut(term);
        if i.b != lp.head.0 {
            (i.b, i.c) = (i.c, i.b);
            i.sub = 0u16.wrapping_sub(i.sub);
        }
        i.a = more.0;
    }
}

/// A pointer plus a constant of any size: an address only has room for 32 bits of it.
fn far(ctx: &Ctx, f: &mut Func, p: Val, disp: i64, at: Val) -> Val {
    let i = if disp as i32 as i64 == disp {
        Inst::offset(p, disp as i32)
    } else {
        let k = f.iconst(Ty::I64, disp as u64);
        Inst::gep(p, k, 1, 0)
    };
    zeus_opt::simplify::emit(ctx, f, at, i)
}

/// counter + disp, or its next value, in the type asked for.
fn near(ctx: &Ctx, f: &mut Func, lp: &Loop, c: &Counter, x: Form, ty: Ty, at: Val) -> Val {
    use zeus_opt::simplify::emit;
    let disp = x.disp;
    let from = f.ty(c.phi);
    let v = if disp == 0 && !x.next {
        c.phi
    } else if (x.next || c.k == Some(disp)) && ready(f, lp, c.next, at) {
        c.next
    } else if x.next {
        let i = *f.inst(c.next);
        emit(ctx, f, at, i)
    } else if from.is_ptr() {
        far(ctx, f, c.phi, disp, at)
    } else {
        let k = f.iconst(from, disp as u64);
        emit(ctx, f, at, Inst::bin(Op::Add, from, c.phi, k))
    };
    if from == ty { v } else { convert(ctx, f, v, ty, at) }
}

/// The counter in another type. An address built on null is a number until it is used.
fn convert(ctx: &Ctx, f: &mut Func, v: Val, ty: Ty, at: Val) -> Val {
    let op = match (f.ty(v).is_ptr(), ty.is_ptr()) {
        (true, _) => Op::PtrToInt,
        (_, true) => Op::IntToPtr,
        _ => Op::Trunc,
    };
    zeus_opt::simplify::emit(ctx, f, at, Inst::un(op, ty, v))
}

/// Base and index of an address `b + i * scale`: the pointer first, if one of them is; both may be numbers when what they come from was a
/// difference of pointers, or built on null. What is converted is at `at`, or at `early` for the base.
fn as_address(ctx: &Ctx, f: &mut Func, b: Val, i: Val, scale: u16, at: Val, early: Val) -> (Val, Val) {
    let ptr = |f: &Func, v: Val| f.ty(v).is_ptr();
    if ptr(f, b) {
        let i = if i.is_some() && ptr(f, i) { convert(ctx, f, i, Ty::I64, at) } else { i };
        return (b, i);
    }
    if i.is_some() && ptr(f, i) {
        if scale == 1 {
            return (i, b);
        }
        let i = convert(ctx, f, i, Ty::I64, at);
        return (convert(ctx, f, b, Ty::PTR, early), i);
    }
    (convert(ctx, f, b, Ty::PTR, early), i)
}

/// Is `next` computed before `at`? If its block allows it, it is moved there.
fn ready(f: &mut Func, lp: &Loop, next: Val, at: Val) -> bool {
    let (b, a) = (f.block_of(next), f.block_of(at));
    if b == a {
        // The same block: already before, or now it is.
        let mut x = f.next(at);
        while x.is_some() {
            if x == next {
                f.move_before(at, next);
                return true;
            }
            x = f.next(x);
        }
        return true;
    }
    if lp.an.dom.dominates(b, a) {
        return true;
    }
    if lp.an.dom.dominates(a, b) && lp.an.loops.of[a.ix()] == lp.l {
        f.move_before(at, next);
        return true;
    }
    false
}

/// A pointer where the program reads its address as a number.
fn read_as(ctx: &Ctx, f: &mut Func, v: Val, ty: Ty, at: Val) -> Val {
    if f.ty(v).is_ptr() && !ty.is_ptr() { zeus_opt::simplify::emit(ctx, f, at, Inst::un(Op::PtrToInt, ty, v)) } else { v }
}

/// base + counter × scale + disp, in the loop.
fn derived(ctx: &Ctx, f: &mut Func, c: &Counter, x: Form, base: Option<Val>, ty: Ty, at: Val) -> Val {
    use zeus_opt::simplify::emit;
    if ty.is_ptr() {
        return match base {
            // `derive` only takes a displacement that fits.
            Some(b) => {
                let (b, i) = as_address(ctx, f, b, c.phi, x.scale as u16, at, at);
                emit(ctx, f, at, Inst::gep(b, i, x.scale as u16, x.disp as i32))
            }
            None if f.ty(c.phi).is_ptr() => far(ctx, f, c.phi, x.disp, at),
            None => {
                let p = convert(ctx, f, c.phi, ty, at);
                far(ctx, f, p, x.disp, at)
            }
        };
    }
    let mut v = c.phi;
    let from = f.ty(v);
    if from != ty {
        v = convert(ctx, f, v, ty, at);
    }
    if x.scale != 1 {
        let i = if x.scale > 0 && (x.scale as u64).is_power_of_two() {
            Inst::bin(Op::Shl, ty, v, f.iconst(ty, x.scale.trailing_zeros() as u64))
        } else {
            Inst::bin(Op::Mul, ty, v, f.iconst(ty, x.scale as u64))
        };
        v = emit(ctx, f, at, i);
    }
    if let Some(b) = base {
        let b = read_as(ctx, f, b, ty, at);
        v = emit(ctx, f, at, Inst::bin(Op::Add, ty, v, b));
    }
    if x.disp != 0 {
        let k = f.iconst(ty, x.disp as u64);
        v = emit(ctx, f, at, Inst::bin(Op::Add, ty, v, k));
    }
    v
}

/// base + counter × scale, after the loop.
fn value(ctx: &Ctx, f: &mut Func, c: &Counter, x: Form, base: Option<Val>, ty: Ty, at: Val) -> Val {
    use zeus_opt::simplify::emit;
    if let Some(b) = base
        && f.ty(b).is_ptr()
    {
        let v = if (1..=u16::MAX as i64).contains(&x.scale) {
            emit(ctx, f, at, Inst::gep(b, c.phi, x.scale as u16, 0))
        } else {
            let k = f.iconst(Ty::I64, x.scale as u64);
            let m = emit(ctx, f, at, Inst::bin(Op::Mul, Ty::I64, c.phi, k));
            emit(ctx, f, at, Inst::gep(b, m, 1, 0))
        };
        return read_as(ctx, f, v, ty, at);
    }
    let from = f.ty(c.phi);
    if from.is_ptr() {
        // The rest is an integer: base + pointer.
        let v = match base {
            Some(b) => emit(ctx, f, at, Inst::gep(c.phi, b, 1, 0)),
            None => c.phi,
        };
        return read_as(ctx, f, v, ty, at);
    }
    // (In few bits, -1 may have been kept as a large number.)
    if zeus_ir::sext(x.scale as u64, from.bits()) == -1 {
        let b = base.unwrap_or_else(|| f.iconst(from, 0));
        let v = emit(ctx, f, at, Inst::bin(Op::Sub, from, b, c.phi));
        return if from == ty { v } else { convert(ctx, f, v, ty, at) };
    }
    let k = f.iconst(from, x.scale as u64);
    let m = emit(ctx, f, at, Inst::bin(Op::Mul, from, c.phi, k));
    let v = match base {
        Some(b) => emit(ctx, f, at, Inst::bin(Op::Add, from, m, b)),
        None => m,
    };
    if from == ty { v } else { convert(ctx, f, v, ty, at) }
}
