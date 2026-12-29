//! Loops that look for something: left as soon as a condition holds. A whole vector is tested at a time; where one lane answers, the original
//! loop takes over at that very iteration, and does what it does there.
//!
//! The lanes after the one that answers are read too soon, maybe too far. That is only done inside objects of known size, or in aligned
//! vectors of which the program reads the first lane: they do not leave its page, so they cannot fault.
use crate::cost::{Cost, NEVER};
use crate::emit::{Gen, Way};
use crate::leaf::{accesses_of, split_edge};
use crate::lift::{Kind, NOR, Nest, R};
use crate::poly::{Atom, Poly, Polys};
use zeus_ir::{Block, Ctx, Fl, Func, IPred, Init, Inst, Intrinsic, Op, SymKind, Ty, Val};

pub struct Search {
    pub vf: u32,
    /// The access to align, when reads are not known to be fine. Its element size.
    pub align: Option<(u32, i64)>,
    pub need: Vec<u8>,
    pub nodes: Vec<u32>,
    pub each: f64,
    pub scalar: i32,
}

/// Bytes of the object this symbol or allocation is, when its size is known here.
pub fn size_of(ctx: &Ctx, f: &Func, polys: &Polys, p: &Poly) -> Option<i64> {
    let base = crate::mem::base_atom(f, polys, p)?;
    match polys.kind(base) {
        Atom::Sym(s) => {
            let s = &ctx.syms[s as usize];
            match s.kind {
                SymKind::Data { size, init, .. } if !(s.linkage.is_interposable() || init == Init::Extern) => i64::try_from(size).ok(),
                _ => None,
            }
        }
        Atom::Val(v, _) => {
            let i = f.inst(v);
            (i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC)).then_some(i.a as i64)
        }
        Atom::Iv(_) => None,
    }
}

pub fn plan(ctx: &Ctx, f: &Func, nest: &Nest, polys: &Polys, cost: Cost) -> Option<Search> {
    let lp = &nest.loops[0];
    if nest.breaks.is_empty() || !lp.recs.is_empty() || lp.trip.exact.is_some_and(|n| n < 16) {
        return None;
    }
    let nodes = crate::leaf::body(nest, 0);
    if nodes.iter().any(|&n| nest.nodes[n as usize].kind == Kind::Store) {
        return None;
    }
    // What the conditions need.
    let mut need = vec![0u8; nest.nodes.len()];
    let mut todo: Vec<R> = nest.breaks.iter().flat_map(|b| [b.cond, b.pred]).collect();
    let mut loads: Vec<u32> = Vec::new();
    while let Some(r) = todo.pop() {
        let Some(n) = nest.node(r) else { continue };
        if std::mem::replace(&mut need[r as usize], 1) != 0 {
            continue;
        }
        match n.kind {
            Kind::Op => {
                if n.pred != NOR || Nest::flag_arg(n) {
                    return None;
                }
                todo.extend(n.args);
            }
            Kind::Load => {
                // An address that depends on what was read may lead anywhere.
                if !nest.poly_nodes[n.poly as usize].is_empty() {
                    return None;
                }
                loads.push(r);
            }
            Kind::Affine if nest.poly_nodes[n.poly as usize].is_empty() => {}
            _ => return None,
        }
    }
    let first_break = nest.breaks.iter().map(|b| b.at).min().unwrap();
    let last = lp.trip.exact.map(|n| n as i64 - 1);
    let mut stream: Option<(u32, i64)> = None;
    let mut small = 64;
    for &id in &loads {
        let n = &nest.nodes[id as usize];
        let p = nest.poly(n);
        let (c, rest) = p.split(lp.atom)?;
        let c = c.as_const()?;
        let size = n.ty.store_bytes() as i64;
        small = small.min(size);
        if c != size && c != 0 {
            return None;
        }
        if c == 0 && n.pred == NOR && id < first_break {
            continue;
        }
        let known = size_of(ctx, f, polys, p).zip(last).is_some_and(|(bytes, last)| {
            rest.terms.len() == 1 && rest.k >= 0 && rest.k.checked_add(c * last + size).is_some_and(|e| e <= bytes)
        });
        if known {
            continue;
        }
        // One stream can be aligned; the program reads its first lane, for sure.
        let same = stream.is_none_or(|s| nest.poly(&nest.nodes[s.0 as usize]) == p && s.1 == size);
        if c != size || n.pred != NOR || id >= first_break || !same {
            return None;
        }
        stream.get_or_insert((id, size));
    }
    if loads.is_empty() {
        return None;
    }
    let vf = cost.width() / 8 / small as u32;
    if let Some((_, size)) = stream
        && size as u32 * vf * 8 != cost.width()
    {
        return None;
    }
    if vf < 4 || lp.trip.exact.is_some_and(|n| n < 2 * vf as u64) {
        return None;
    }
    let mut c = 3 + 4;
    let mut scalar = 1;
    for (id, n) in nest.nodes.iter().enumerate() {
        if need[id] == 0 || n.vary & 1 == 0 {
            continue;
        }
        c += match n.kind {
            Kind::Load => 2 * cost.regs(n.ty, vf),
            Kind::Affine => 2 * cost.regs(n.ty, vf),
            _ if n.ty == Ty::I1 && n.op != Op::ICmp && n.op != Op::FCmp => 2 * (small as u32 * 8 * vf).div_ceil(cost.width()) as i32,
            _ => accesses_of(f, nest, cost, n, vf),
        };
        if c >= NEVER {
            return None;
        }
        scalar += match n.kind {
            Kind::Affine => 0,
            Kind::Op if n.src.is_none() => 0,
            _ => 2,
        };
    }
    // A test and a jump for each way out.
    scalar += 2 * nest.breaks.len() as i32 + 2;
    let each = c as f64 / vf as f64;
    (each * 3.0 < scalar as f64).then_some(Search { vf, align: stream, need, nodes, each, scalar })
}

pub fn emit(ctx: &Ctx, f: &mut Func, nest: &Nest, polys: &Polys, cost: Cost, p: &Search) -> Result<(), &'static str> {
    let lp = nest.loops[0].clone();
    let none = [0; 4];
    let mut g = Gen::new(ctx, f, nest, polys, cost);
    let scalar = split_edge(g.f, lp.from, lp.header);
    let start = g.f.add_block();
    g.f.map_succs(g.f.term(lp.from), |s| if s == scalar { start } else { s });
    g.dims = vec![0];
    (g.vloop, g.vf) = (0, p.vf);
    g.need = p.need.clone();
    for &id in &p.nodes {
        let n = &nest.nodes[id as usize];
        if n.kind == Kind::Load {
            let c = nest.poly(n).split(lp.atom).and_then(|(c, _)| c.as_const());
            g.ways.insert(id, if c == Some(0) { Way::Same } else { Way::Row });
        }
    }
    g.enter(start);
    // Blocks that go to the original loop, and the iteration it starts from.
    let mut into: Vec<(Block, Val)> = Vec::new();
    let zero = g.f.iconst(Ty::I64, 0);
    let step = g.f.iconst(Ty::I64, p.vf as u64);
    let leave = |g: &mut Gen, cond: Val, at: Val, into: &mut Vec<(Block, Val)>| {
        let (next, from) = (g.f.add_block(), g.cur);
        g.f.push(from, Inst::cond_br(cond, scalar, next));
        into.push((from, at));
        g.cur = next;
    };
    // The last iteration, at least, is left to the original loop: it knows how to end.
    let end = if lp.exiting.is_none() {
        None
    } else {
        let count = g.count(0, &none);
        let few = g.icmp(IPred::Ule, count, step);
        leave(&mut g, few, zero, &mut into);
        let one = g.f.iconst(Ty::I64, 1);
        Some(g.here(Inst::bin(Op::Sub, Ty::I64, count, one)))
    };
    let mut first = zero;
    if let Some((id, size)) = p.align {
        // The first vector is read where it is, if it does not reach the next page; the others are aligned.
        let (_, r) = nest.poly(&nest.nodes[id as usize]).split(lp.atom).unwrap();
        let base = g.whole(&r, &none);
        let bytes = p.vf as u64 * size as u64;
        let page = g.f.iconst(Ty::I64, 4095);
        let limit = g.f.iconst(Ty::I64, 4096 - bytes);
        let within = g.here(Inst::bin(Op::And, Ty::I64, base, page));
        let mut bad = g.icmp(IPred::Ugt, within, limit);
        if size > 1 {
            // Elements that are not aligned themselves never will be.
            let low = g.f.iconst(Ty::I64, size as u64 - 1);
            let off = g.here(Inst::bin(Op::And, Ty::I64, base, low));
            let odd = g.icmp(IPred::Ne, off, zero);
            bad = g.here(Inst::bin(Op::Or, Ty::I1, bad, odd));
        }
        leave(&mut g, bad, zero, &mut into);
        let x = test(&mut g, nest, p, Some(zero));
        found(&mut g, scalar, x, zero, &mut into);
        // Iterations up to the next aligned address.
        let mask = g.f.iconst(Ty::I64, bytes - 1);
        let past = g.here(Inst::bin(Op::And, Ty::I64, base, mask));
        let full = g.f.iconst(Ty::I64, bytes);
        let left = g.here(Inst::bin(Op::Sub, Ty::I64, full, past));
        first = if size > 1 {
            let k = g.f.iconst(Ty::I64, size.trailing_zeros() as u64);
            g.here(Inst::bin(Op::LShr, Ty::I64, left, k))
        } else {
            left
        };
    }
    // Is there a whole vector left before the last iteration?
    let room = |g: &mut Gen, at: Val, end: Val| {
        let to = g.here(Inst::bin(Op::Add, Ty::I64, at, step));
        g.icmp(IPred::Ugt, to, end)
    };
    if let Some(end) = end
        && p.align.is_some()
    {
        let no = room(&mut g, first, end);
        leave(&mut g, no, first, &mut into);
    }
    g.open(0, first, p.vf);
    let iv = g.levels.last().unwrap().iv;
    let x = test(&mut g, nest, p, None);
    found(&mut g, scalar, x, iv, &mut into);
    let next = g.next_iv();
    let more = match end {
        None => g.f.iconst(Ty::I1, 1),
        Some(end) => {
            let to = g.here(Inst::bin(Op::Add, Ty::I64, next, step));
            g.icmp(IPred::Ule, to, end)
        }
    };
    g.close(more);
    let after = g.cur;
    if end.is_some() {
        g.f.push(after, Inst::br(scalar));
        into.push((after, next));
    } else {
        // Never reached.
        g.f.push(after, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
    }

    // The original loop, from there.
    let pairs: Vec<(Val, Block)> = into.iter().map(|x| (x.1, x.0)).collect();
    let i = g.f.phi(Ty::I64, &pairs);
    let n = g.f.push(scalar, i);
    let mark = g.f.push(scalar, Inst::br(lp.header));
    let resume: Vec<(Val, Val)> = lp
        .ivs
        .iter()
        .map(|i| {
            let init = g.f.phi_from(i.phi, scalar).unwrap();
            let ty = g.f.ty(init);
            let c = i.step.as_const().unwrap_or(0);
            let k = g.f.iconst(Ty::I64, c as u64);
            let m = if c == 1 { n } else { g.f.insert_before(mark, Inst::bin(Op::Mul, Ty::I64, n, k)) };
            let v = if ty.is_ptr() {
                g.f.insert_before(mark, Inst::gep(init, m, 1, 0))
            } else {
                let m = if ty.bits() < 64 { g.f.insert_before(mark, Inst::un(Op::Trunc, ty, m)) } else { m };
                g.f.insert_before(mark, Inst::bin(Op::Add, ty, init, m))
            };
            (i.phi, v)
        })
        .collect();
    for (phi, v) in resume {
        let (a, k) = (g.f.inst(phi).a as usize, g.f.inst(phi).b as usize);
        for e in g.f.extra[a..a + 2 * k].chunks_exact_mut(2) {
            if e[1] == scalar.0 {
                e[0] = v.0;
            }
        }
    }
    match g.failed {
        Some(why) => Err(why),
        None => Ok(()),
    }
}

/// The conditions of one group of iterations: a mask, true where the loop is left. `at`: outside of the loop, the first iteration.
fn test(g: &mut Gen, nest: &Nest, p: &Search, at: Option<Val>) -> Val {
    if let Some(at) = at {
        // As if the loop were open on its first group.
        g.pretend(0, at, p.vf);
    }
    let c = [0; 4];
    for &id in &p.nodes {
        if nest.nodes[id as usize].kind == Kind::Load && p.need[id as usize] != 0 {
            g.access(id, &[c]);
            if p.align.is_some_and(|a| nest.nodes[a.0 as usize].poly == nest.nodes[id as usize].poly || a.0 == id) {
                // Lanes past the answer are none of the program's business: keep every pass from reasoning on them.
                if let Some(v) = g.known(id, c, true)
                    && g.f.op(v) == Op::Load
                {
                    g.f.inst_mut(v).flags.set(Fl::VOLATILE);
                }
            }
        }
    }
    let mut any = Val::NONE;
    for b in &nest.breaks {
        let mut m = g.vector(b.cond, c);
        if b.pred != NOR {
            let q = g.vector(b.pred, c);
            let ty = g.f.ty(m);
            m = g.here(Inst::un(Op::Freeze, ty, m));
            m = g.here(Inst::bin(Op::And, ty, q, m));
        }
        any = if any.is_none() {
            m
        } else {
            let ty = g.f.ty(m);
            g.here(Inst::bin(Op::Or, ty, any, m))
        };
    }
    if at.is_some() {
        g.drop_pretended();
    }
    any
}

/// Goes on in a new block, unless some lane of `mask` is set: then to the original loop, at the iteration of the first one.
fn found(g: &mut Gen, scalar: Block, mask: Val, at: Val, into: &mut Vec<(Block, Val)>) {
    let vf = g.vf;
    let bits = Ty::int(vf);
    let m = g.here(Inst::un(Op::BitCast, bits, mask));
    let zero = g.f.iconst(bits, 0);
    let some = g.icmp(IPred::Ne, m, zero);
    let (hit, next, from) = (g.f.add_block(), g.f.add_block(), g.cur);
    g.f.push(from, Inst { sub: 6000, ..Inst::cond_br(some, hit, next) });
    let sure = g.f.iconst(Ty::I1, 1);
    let wide = if vf < 32 { Ty::I32 } else { bits };
    let m = if wide != bits { g.f.push(hit, Inst::un(Op::ZExt, wide, m)) } else { m };
    let args = g.f.add_extra_vals(&[m, sure]);
    let lane = g.f.push(hit, Inst { sub: Intrinsic::Cttz as u16, ..Inst::new(Op::Intrin, wide, args, 2, 0) });
    let lane = if wide == Ty::I64 { lane } else { g.f.push(hit, Inst::un(Op::ZExt, Ty::I64, lane)) };
    let n = g.f.push(hit, Inst::bin(Op::Add, Ty::I64, at, lane));
    g.f.push(hit, Inst::br(scalar));
    into.push((hit, n));
    g.cur = next;
}
