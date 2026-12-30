//! Loops that a library routine or an instruction does better: fills, copies, bit counting.
use crate::an::{Analyses, Cx};
use crate::expr::{Ex, Nw, Scev};
use crate::scev::always_goes_on;
use zeus_ir::{Block, Ctx, Feat, Fl, FnAttr, Func, IPred, Inst, Intrinsic, Op, Order, Target, Ty, Val};
use zeus_opt::alias::{Alias, Rel, UNKNOWN};
use zeus_opt::simplify::emit;

#[derive(Default)]
pub struct Idiom {
    alias: Alias,
}

/// A store of the loop that writes the next bytes at each iteration.
#[derive(Copy, Clone)]
struct Run {
    store: Val,
    /// Address at the first iteration.
    start: Ex,
    step: i64,
    size: i64,
}

impl Idiom {
    /// True if something changed: the loops may be left with nothing to do, which [`crate::indvars`] sees.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, target: &Target) -> bool {
        let mut changed = false;
        let mut ready = false;
        let calls = makes_calls(ctx, f);
        se.start(f);
        for l in 0..an.loops.loops.len() as u32 {
            if !an.is_innermost(l) || an.preheader(l).is_none() || an.latch(l).is_none() {
                continue;
            }
            if count_bits(ctx, f, an, se, l, target) {
                changed = true;
                se.reset(f);
                continue;
            }
            if !calls || !has_store(f, an, l) {
                continue;
            }
            if !ready {
                self.alias.compute(ctx, f, &an.cfg);
                ready = true;
            }
            if self.blocks(ctx, f, an, se, l) {
                changed = true;
                se.reset(f);
                self.alias.compute(ctx, f, &an.cfg);
            }
        }
        changed
    }

    /// Fills and copies.
    fn blocks(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32) -> bool {
        let pre = an.preheader(l).unwrap();
        let h = an.header(l);
        let blocks = &an.loops.loops[l as usize].blocks;
        let end = f.term(pre);
        // Everything in the loop must be known, and run at every iteration until the loop is over.
        let mut mems = Vec::new();
        for &b in blocks {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                match i.op {
                    Op::Load | Op::Store if !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic => {
                        mems.push(v)
                    }
                    Op::Load | Op::Store => return false,
                    Op::Intrin if Intrinsic::from(i.sub).is_pure() => {}
                    _ if i.op.is_term() && !matches!(i.op, Op::Invoke) => {}
                    _ if i.op == Op::Phi || i.op.is_pure() && always_goes_on(ctx, f, v) => {}
                    _ => return false,
                }
            }
            if mems.len() > 16 {
                return false;
            }
        }
        let latch = an.latch(l).unwrap();
        let each = |f: &Func, v: Val| {
            let b = f.block_of(v);
            an.dom.dominates(b, latch) && an.exits(l).all(|(x, _)| an.dom.dominates(b, x))
        };
        let count = {
            let cx = Cx { ctx, f, an };
            let Some(n) = se.trip(cx, l).exact else { return false };
            // Two or three iterations are better unrolled.
            if se.trip(cx, l).max.is_some_and(|m| m < 4) || !se.can_expand(cx, n, end) || se.cost(n) > 12 {
                return false;
            }
            n
        };
        let mut runs: Vec<Run> = Vec::new();
        for &s in &mems {
            if f.op(s) != Op::Store || !each(f, s) {
                continue;
            }
            let cx = Cx { ctx, f, an };
            let i = *f.inst(s);
            let e = se.of(cx, i.vb());
            let Some((start, step)) = se.affine_in(e, h) else { continue };
            let Some(step) = se.as_sconst(step) else { continue };
            let bits = f.ty(i.va()).bits();
            if !bits.is_multiple_of(8) || !se.can_expand(cx, start, end) {
                continue;
            }
            runs.push(Run { store: s, start, step, size: bits as i64 / 8 });
        }
        let mut done: Vec<Val> = Vec::new();
        for r in runs.clone() {
            if done.contains(&r.store) {
                continue;
            }
            let v = f.inst(r.store).va();
            if let Some(byte) = byte_of(f, v)
                && !an.defined_in(f, byte, l)
            {
                // With others, it may fill each step completely.
                let mut group = vec![r];
                for &o in &runs {
                    if o.store != r.store && o.step == r.step && byte_of(f, f.inst(o.store).va()) == Some(byte) && !done.contains(&o.store) {
                        group.push(o);
                    }
                }
                if let Some((first, size)) = covers(se, &group) {
                    let own: Vec<Val> = group.iter().map(|g| g.store).collect();
                    if self.alone(ctx, f, &own, Val::NONE, &mems) {
                        let (to, len) = self.span(ctx, f, an, se, count, first.start, r.step, size, end);
                        let align = if r.step > 0 { f.inst(first.store).mem().align } else { 0 };
                        f.insert_before(end, Inst { sub: align as u16, ..Inst::new(Op::MemSet, Ty::VOID, to.0, byte.0, len.0) });
                        done.extend(own);
                        mems.retain(|m| !done.contains(m));
                        continue;
                    }
                }
                continue;
            }
            // The value just read elsewhere at the same pace?
            if f.op(v) != Op::Load || r.step.abs() != r.size || !mems.contains(&v) || !each(f, v) {
                continue;
            }
            let li = *f.inst(v);
            let cx = Cx { ctx, f, an };
            let e = se.of(cx, li.va());
            let Some((from, step)) = se.affine_in(e, h) else { continue };
            if se.as_sconst(step) != Some(r.step) || !se.can_expand(cx, from, end) {
                continue;
            }
            let (a, b) = (self.alias.loc(f, v), self.alias.loc(f, r.store));
            let whole = |mut x: zeus_opt::alias::Loc| {
                x.size = UNKNOWN;
                x
            };
            let apart = self.alias.relate(ctx, f, &whole(a), &whole(b), false) == Rel::No;
            // Reading ahead of the writes, in the same array: that is what memmove does.
            let ahead = se.const_distance(from, r.start).is_some_and(|d| (d as i64) * r.step.signum() > 0);
            if !(apart || ahead) || !self.alone(ctx, f, &[r.store], v, &mems) {
                continue;
            }
            // Someone else reading what was loaded keeps the load, not the store. Not when the copy, made before, has written there.
            if !apart && read_by_others(f, v, r.store) {
                continue;
            }
            let (to, len) = self.span(ctx, f, an, se, count, r.start, r.step, r.size, end);
            let (src, _) = self.span(ctx, f, an, se, count, from, r.step, r.size, end);
            let align = |v: Val| if r.step > 0 { f.inst(v).mem().align as u16 } else { 0 };
            let sub = align(r.store) | align(v) << 8;
            let op = if apart { Op::MemCpy } else { Op::MemMove };
            f.insert_before(end, Inst { sub, ..Inst::new(op, Ty::VOID, to.0, src.0, len.0) });
            done.push(r.store);
            mems.retain(|m| *m != r.store);
        }
        for &s in &done {
            f.remove(s);
        }
        !done.is_empty()
    }
    /// Does nothing else in the loop touch what this store writes over the whole loop? `src`: the load it copies.
    fn alone(&self, ctx: &Ctx, f: &Func, own: &[Val], src: Val, mems: &[Val]) -> bool {
        own.iter().all(|&s| {
            let mut l = self.alias.loc(f, s);
            l.size = UNKNOWN;
            l.addr.idx = u32::MAX;
            l.addr.base = u32::MAX;
            mems.iter().all(|&m| {
                own.contains(&m) || m == src || {
                    let mut o = self.alias.loc(f, m);
                    o.size = UNKNOWN;
                    self.alias.relate(ctx, f, &o, &l, false) == Rel::No
                }
            }) && (src.is_none() || {
                // What is read must not be written by the others either.
                let mut l = self.alias.loc(f, src);
                l.size = UNKNOWN;
                mems.iter().all(|&m| {
                    f.op(m) != Op::Store || own.contains(&m) || {
                        let mut o = self.alias.loc(f, m);
                        o.size = UNKNOWN;
                        self.alias.relate(ctx, f, &o, &l, false) == Rel::No
                    }
                })
            })
        })
    }
    /// First byte and length of what is touched, before the loop.
    #[allow(clippy::too_many_arguments)]
    fn span(
        &self,
        ctx: &Ctx,
        f: &mut Func,
        an: &Analyses,
        se: &mut Scev,
        count: Ex,
        start: Ex,
        step: i64,
        size: i64,
        end: Val,
    ) -> (Val, Val) {
        let (first, len) = {
            let cx = Cx { ctx, f, an };
            let n = se.zext(cx, count, 64);
            let turns = se.scale(cx, n, step.unsigned_abs(), Nw::NUW);
            let len = se.add_const(cx, turns, size);
            let back = se.scale(cx, n, step as u64, Nw::NONE);
            (if step > 0 { start } else { se.add(cx, start, back, Nw::NONE) }, len)
        };
        (se.expand(ctx, f, an, first, Ty::PTR, end), se.expand(ctx, f, an, len, Ty::I64, end))
    }
}

fn has_store(f: &Func, an: &Analyses, l: u32) -> bool {
    an.loops.loops[l as usize].blocks.iter().any(|&b| f.block_insts(b).any(|v| f.op(v) == Op::Store))
}

/// Can calls to memset and the like be made up here? Not in a function that may be one of them.
fn makes_calls(ctx: &Ctx, f: &Func) -> bool {
    !f.attrs.has(FnAttr::NOBUILTIN)
        && !matches!(ctx.name(f.sym), b"memset" | b"memcpy" | b"memmove" | b"bzero" | b"bcopy" | b"__memset_chk" | b"__memcpy_chk")
}

/// The i8 whose copies make up this value.
fn byte_of(f: &mut Func, v: Val) -> Option<Val> {
    let ty = f.ty(v);
    if ty == Ty::I8 {
        return Some(v);
    }
    if matches!(f.op(v), Op::Undef | Op::Poison) {
        return None;
    }
    let b = f.const_bytes(v)?;
    b.iter().all(|&x| x == b[0]).then(|| f.iconst(Ty::I8, b[0] as u64))
}

/// Do these stores fill all the bytes of a step, once each? Then the one at the lowest address, and the size of a step.
fn covers(se: &Scev, group: &[Run]) -> Option<(Run, i64)> {
    let step = group[0].step.abs();
    let mut at: Vec<(i64, Run)> = Vec::new();
    for g in group {
        at.push((se.const_distance(g.start, group[0].start)? as i64, *g));
    }
    at.sort_by_key(|x| x.0);
    let mut next = at[0].0;
    for (o, g) in &at {
        if *o != next {
            return None;
        }
        next = o + g.size;
    }
    (next - at[0].0 == step).then_some((at[0].1, step))
}

/// `while (x) { n++; x &= x - 1; }` turns as many times as x has ones, `while (x >>= 1)` as x has bits: that number becomes a value
/// from an instruction, in a new counter the loop ends on, and everything else follows.
fn count_bits(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, l: u32, target: &Target) -> bool {
    let h = an.header(l);
    let (pre, latch) = (an.preheader(l).unwrap(), an.latch(l).unwrap());
    let mut exits = an.exits(l);
    let (Some((from, to)), None) = (exits.next(), exits.next()) else { return false };
    drop(exits);
    let t = *f.inst(f.term(from));
    if t.op != Op::CondBr || !an.dom.dominates(from, latch) {
        return false;
    }
    let c = *f.inst(t.va());
    if c.op != Op::ICmp || f.as_iconst(c.vb()) != Some(0) || !an.defined_in(f, t.va(), l) {
        return false;
    }
    // Leaves when the value tested is zero.
    let leaves = if t.b == to.0 { c.ipred() } else { c.ipred().inverse() };
    if leaves != IPred::Eq || !f.ty(c.va()).is_int() || !matches!(f.ty(c.va()).bits(), 8 | 16 | 32 | 64) {
        return false;
    }
    let feat = target.feat | ctx.sym(f.sym).feat;
    for phi in f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect::<Vec<_>>() {
        let (Some(x0), Some(next)) = (f.phi_from(phi, pre), f.phi_from(phi, latch)) else { continue };
        if c.va() != phi && c.va() != next {
            continue;
        }
        let i = *f.inst(next);
        let ty = f.ty(phi);
        let is_dec = |v: Val| {
            let d = f.inst(v);
            d.op == Op::Add && d.va() == phi && f.as_sconst(d.vb()) == Some(-1)
        };
        let ones = i.op == Op::And && (i.va() == phi && is_dec(i.vb()) || i.vb() == phi && is_dec(i.va()));
        let shift = i.op == Op::LShr && i.va() == phi && f.as_iconst(i.vb()) == Some(1);
        // Without the instruction, counting takes about ten operations.
        if !(ones && feat.has(Feat::POPCNT) || shift && feat.any(Feat::LZCNT | Feat::BMI1)) {
            continue;
        }
        // Only when nothing is left of the loop then: what is read after must be counters.
        let cx = Cx { ctx, f, an };
        if se.trip(cx, l).exact.is_some() || crate::indvars::has_effects(cx, l) {
            return false;
        }
        let out = crate::unswitch::escaping(f, an);
        for &b in &an.loops.loops[l as usize].blocks {
            for v in f.block_insts(b) {
                if out.has(v.ix()) {
                    let e = se.of(cx, v);
                    let one = se.konst(cx, 1, 64);
                    if !Scev::handles(f, v) || se.replace_recs(cx, e, l, one).is_none() {
                        return false;
                    }
                }
            }
        }
        let end = f.term(pre);
        let call = |f: &mut Func, g: Intrinsic, args: &[Val]| {
            let a = f.add_extra_vals(args);
            let i = Inst { sub: g as u16, ..Inst::new(Op::Intrin, ty, a, args.len() as u32, 0) };
            emit(ctx, f, end, i)
        };
        // How many times the value is replaced before it is zero.
        let turns = if ones {
            call(f, Intrinsic::Ctpop, &[x0])
        } else {
            let no = f.iconst(Ty::I1, 0);
            let z = call(f, Intrinsic::Ctlz, &[x0, no]);
            let w = f.iconst(ty, ty.bits() as u64);
            emit(ctx, f, end, Inst::bin(Op::Sub, ty, w, z))
        };
        // A counter that goes down to zero with it. The phi is zero after `turns` steps; its next value, one iteration sooner. At
        // least one iteration runs, even for zero.
        let one = f.iconst(ty, 1);
        let first = f.first(h);
        let p = f.phi(ty, &[(turns, pre), (turns, latch)]);
        let p = f.insert_before(first, p);
        let at = f.term(latch);
        let less = f.iconst(ty, u64::MAX);
        let n = f.insert_before(at, Inst::bin(Op::Add, ty, p, less));
        crate::set_phi_from(f, p, latch, n);
        let zero = f.iconst(ty, 0);
        let test = if c.va() == phi {
            Inst::icmp(IPred::Eq, p, zero)
        } else {
            // max(turns, 1) iterations: p ≤ 1.
            Inst::icmp(IPred::Ule, p, one)
        };
        let exit = f.term(from);
        let test = f.insert_before(exit, test);
        let i = Inst { sub: 0, ..Inst::cond_br(test, to, other(f, exit, to)) };
        *f.inst_mut(exit) = i;
        return true;
    }
    false
}

/// The other target of a conditional branch.
fn other(f: &Func, term: Val, to: Block) -> Block {
    let i = f.inst(term);
    if i.b == to.0 { Block(i.c) } else { Block(i.b) }
}

fn read_by_others(f: &Func, v: Val, but: Val) -> bool {
    f.layout.iter().any(|&b| {
        f.block_insts(b).any(|u| {
            let mut read = false;
            f.each_operand(u, |o| read |= o == v);
            read && u != but
        })
    })
}
