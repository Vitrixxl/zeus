//! Cuts functions in two: the short test at the start and the long rest, so that the test alone gets inlined; the code that often
//! runs and the one that hardly ever does.
use crate::calls::CallGraph;
use crate::{Options, copy, cost, par};
use zeus_ir::util::BitSet;
use zeus_ir::*;

/// Most that may stay in front of the cut, and least worth moving out, in the units of `cost`.
const FRONT: u32 = 60;
const COLD_PART: u32 = 150;
/// Most values handed over: what fits in registers.
const PASSED: usize = 6;

/// The part of a function to move out: all that is reached from `head`.
struct Cut {
    head: Block,
    blocks: Vec<Block>,
    /// Returns that both parts reach: the new function gets its own.
    shared: Vec<Block>,
    inputs: Vec<Val>,
    /// Slots only it uses.
    slots: Vec<Val>,
    cold: bool,
}

/// True if a function was cut. The new ones are local.
pub fn run(m: &mut Module, opts: &Options) -> bool {
    let cg = CallGraph::new(m, opts.threads);
    run_with(m, opts, &cg)
}

pub(crate) fn run_with(m: &mut Module, opts: &Options, cg: &CallGraph) -> bool {
    let ctx = &m.ctx;
    let cuts: Vec<Option<Cut>> = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, _: &mut ()| {
        let s = ctx.sym(f.sym);
        let never = FnAttr::OPTNONE | FnAttr::NAKED | FnAttr::RETURNS_TWICE | FnAttr::MINSIZE | FnAttr::COLD | FnAttr::NOINLINE | FnAttr::ALWAYSINLINE;
        let sig = ctx.get_sig(f.sig);
        if f.attrs.any(never)
            || s.linkage.is_interposable()
            || s.linkage == Linkage::AvailableExternally
            || !f.addr_taken.is_empty()
            || sig.vararg
            || sig.ret.is_agg()
            || sig.cc != CallConv::C && sig.cc != CallConv::Fast
            || sig.param_attrs.iter().any(|p| p.attrs.any(ParamAttr::BYVAL | ParamAttr::SWIFTERROR | ParamAttr::INREG | ParamAttr::NEST))
        {
            return None;
        }
        find(ctx, f, cg.ncalls[k], opts)
    });
    let mut any = false;
    for (k, cut) in cuts.into_iter().enumerate() {
        let Some(c) = cut else { continue };
        any = true;
        apply(m, k, &c);
    }
    any
}

fn find(ctx: &Ctx, f: &Func, calls: u32, opts: &Options) -> Option<Cut> {
    // Nothing costs more than a call, a few times an instruction.
    if f.layout.len() < 3 || f.insts.len() as u32 * cost::INST < opts.inline_limit / 2 {
        return None;
    }
    let cfg = Cfg::new(f);
    let costs: Vec<u32> = {
        let mut c = vec![0u32; f.blocks.len()];
        for &b in &cfg.rpo {
            c[b.ix()] = f.block_insts(b).map(|v| cost::unit(ctx, f, v)).sum();
        }
        c
    };
    let total: u32 = costs.iter().sum();
    if total < opts.inline_limit {
        // Goes in whole.
        return None;
    }
    // Without a return near the start nor anything cold, there is nothing to look for.
    let near = |b: Block| f.op(f.term(b)) == Op::Ret;
    let starts = calls > 0 && costs[f.entry().ix()] <= FRONT && f.layout.iter().any(|&b| near(b) && costs[b.ix()] <= FRONT);
    if !starts && total < 2 * COLD_PART {
        return None;
    }
    let dom = Dom::new(&cfg);
    let loops = Loops::new(&cfg, &dom);
    let freq = Freq::new(ctx, f, &cfg, &loops);
    // The test in front: a few blocks from the entry, one of them leading to the rest.
    if calls > 0 {
        let mut front = vec![f.entry()];
        let mut seen = BitSet::new(f.blocks.len());
        seen.add(f.entry().ix());
        let mut spent = costs[f.entry().ix()];
        let mut i = 0;
        let mut heads: Vec<Block> = Vec::new();
        while i < front.len() && spent <= FRONT {
            for &s in cfg.succs(front[i]) {
                if !seen.add(s.ix()) {
                    continue;
                }
                if spent + costs[s.ix()] <= FRONT && loops.of[s.ix()] == u32::MAX && !has_call(f, s) {
                    spent += costs[s.ix()];
                    front.push(s);
                } else {
                    heads.push(s);
                }
            }
            i += 1;
        }
        // Only worth it if a return is often reached without the rest.
        if let [h] = heads[..]
            && spent <= FRONT
            && freq.of(h) <= 0.75
            && front.iter().any(|&b| f.op(f.term(b)) == Op::Ret)
            && let Some(c) = cut(f, &cfg, h, false)
        {
            return Some(c);
        }
    }
    // Something large and cold that ends the function.
    let mut best: Option<(u32, Block)> = None;
    if total >= 2 * COLD_PART {
        for &b in &cfg.rpo[1..] {
            if freq.of(b) >= 0.02 || dom.idom[b.ix()] == b || freq.of(dom.idom[b.ix()]) < 0.02 || loops.of[b.ix()] != u32::MAX {
                continue;
            }
            let part: u32 = cfg.rpo[cfg.order[b.ix()] as usize..].iter().filter(|&&c| dom.dominates(b, c)).map(|c| costs[c.ix()]).sum();
            if part >= COLD_PART && best.is_none_or(|x| part > x.0) {
                best = Some((part, b));
            }
        }
    }
    cut(f, &cfg, best?.1, true)
}

fn has_call(f: &Func, b: Block) -> bool {
    f.block_insts(b).any(|v| matches!(f.op(v), Op::Call | Op::Invoke | Op::Asm))
}

/// A block that only returns, perhaps with a phi: cheap to have twice.
fn only_returns(f: &Func, b: Block) -> bool {
    f.block_insts(b).all(|v| matches!(f.op(v), Op::Phi | Op::Ret))
}

fn cut(f: &Func, cfg: &Cfg, head: Block, cold: bool) -> Option<Cut> {
    if f.op(f.first(head)) == Op::LandingPad || has_pad(f, head) {
        return None;
    }
    let mut inside = BitSet::new(f.blocks.len());
    inside.add(head.ix());
    let mut blocks = vec![head];
    let mut shared = Vec::new();
    let mut i = 0;
    while i < blocks.len() {
        for &s in cfg.succs(blocks[i]) {
            if inside.add(s.ix()) {
                blocks.push(s);
            }
        }
        i += 1;
    }
    for &b in &blocks {
        if b == head || cfg.preds(b).iter().all(|p| inside.has(p.ix())) {
            continue;
        }
        if !only_returns(f, b) {
            return None;
        }
        shared.push(b);
    }
    if inside.has(f.entry().ix()) {
        return None;
    }
    // What it needs from the outside.
    let mut inputs: Vec<Val> = Vec::new();
    let mut slots: Vec<Val> = Vec::new();
    let mut need = |v: Val| {
        let outside = match f.op(v) {
            Op::Param => true,
            op if op.is_const() => false,
            _ => !inside.has(f.block_of(v).ix()),
        };
        if outside {
            let list = if f.op(v) == Op::Alloca { &mut slots } else { &mut inputs };
            // Far too many already: refused below.
            if list.len() <= 4 * PASSED && !list.contains(&v) {
                list.push(v);
            }
        }
    };
    for &b in &blocks {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            match i.op {
                Op::Phi => {
                    // From outside, a phi of the head is computed before the call; one of a shared return stays there.
                    for (x, from) in f.phi_pairs(v) {
                        if inside.has(from.ix()) {
                            need(x);
                        }
                    }
                    if b == head {
                        need(v);
                    }
                    continue;
                }
                Op::Alloca if !i.flags.has(Fl::DYNAMIC) => return None,
                Op::Call if i.flags.has(Fl::MUSTTAIL) => return None,
                Op::IndirectBr => return None,
                Op::Intrin if Intrinsic::from(i.sub).is_bound() => return None,
                _ => {}
            }
            f.each_operand(v, &mut need);
        }
    }
    // The phis of the head are inputs of their own.
    inputs.retain(|&v| !(f.op(v) == Op::Phi && f.block_of(v) == head));
    for v in f.block_insts(head).take_while(|&v| f.op(v) == Op::Phi) {
        inputs.push(v);
    }
    let (ints, floats) = inputs.iter().fold((0, 0), |(i, x), &v| if f.ty(v).is_int_or_ptr() { (i + f.ty(v).bits().div_ceil(64), x) } else { (i, x + 1) });
    if slots.len() > 4 * PASSED || ints as usize > PASSED || floats > 8 || inputs.iter().any(|&v| f.ty(v).is_agg() || f.ty(v).bits() > 128 || f.ty(v).is_void()) {
        return None;
    }
    // Slots go along if nothing else touches them.
    if !slots.is_empty() {
        for &b in cfg.rpo.iter().filter(|b| !inside.has(b.ix())) {
            for v in f.block_insts(b) {
                let mut used = false;
                f.each_operand(v, |o| used |= slots.contains(&o));
                if used {
                    return None;
                }
            }
        }
    }
    Some(Cut { head, blocks, shared, inputs, slots, cold })
}

fn has_pad(f: &Func, b: Block) -> bool {
    f.block_insts(b).take_while(|&v| matches!(f.op(v), Op::Phi | Op::LandingPad)).any(|v| f.op(v) == Op::LandingPad)
}

fn apply(m: &mut Module, k: usize, c: &Cut) {
    let mut inside = BitSet::new(m.funcs[k].blocks.len());
    c.blocks.iter().for_each(|b| _ = inside.add(b.ix()));
    let old = m.ctx.sym(m.funcs[k].sym).clone();
    let sig = m.ctx.get_sig(m.funcs[k].sig).clone();
    let f = &m.funcs[k];
    // A signature with what was known of the parameters handed over.
    let attrs = c.inputs.iter().map(|&v| {
        if f.op(v) != Op::Param {
            return Param::default();
        }
        let p = sig.attr(f.inst(v).a as usize);
        // What it points to may be freed by now.
        Param { attrs: p.attrs.without(ParamAttr::RETURNED | ParamAttr::SRET | ParamAttr::SWIFTSELF), size: 0, ..p }
    });
    let new_sig = Sig {
        ret: sig.ret,
        params: c.inputs.iter().map(|&v| f.ty(v)).collect(),
        vararg: false,
        cc: CallConv::C,
        ret_attr: sig.ret_attr,
        param_attrs: crate::calls::trim(attrs.collect()),
    };
    let returns = c.blocks.iter().any(|&b| f.op(f.term(b)) == Op::Ret);
    let new_sig = m.ctx.sig(new_sig);
    let mut name = m.ctx.bytes(old.name).to_vec();
    name.extend_from_slice(if c.cold { b".cold" } else { b".rest" });
    let name = m.ctx.str(&name);
    // It has one caller, which would take it back at once.
    let mut attrs = m.funcs[k].attrs.without(FnAttr::INLINEHINT | FnAttr::HOT | FnAttr::NORETURN | FnAttr::ALLOC) | FnAttr::NOINLINE;
    if c.cold {
        attrs |= FnAttr::COLD;
    }
    if !returns {
        attrs |= FnAttr::NORETURN;
    }
    let sym = m.ctx.add_sym(Symbol {
        name,
        kind: SymKind::Func { sig: new_sig, body: Some(m.funcs.len() as u32), attrs },
        linkage: Linkage::Internal,
        visibility: Visibility::Default,
        dso_local: true,
        unnamed_addr: true,
        used: false,
        comdat: 0,
        prefix: Str::default(),
        ..old
    });
    let g = &mut m.funcs[k];
    let mut f = Func::new(&m.ctx, sym, new_sig);
    (f.attrs, f.personality, f.nscopes) = (attrs, g.personality, g.nscopes);
    f.alias.clone_from(&g.alias);

    // The new function: a start that has the slots, then the blocks.
    let mut map = vec![Val::NONE; g.insts.len()];
    c.inputs.iter().enumerate().for_each(|(i, &v)| map[v.ix()] = Val(i as u32));
    let start = f.add_block();
    for &s in &c.slots {
        map[s.ix()] = f.push(start, *g.inst(s));
    }
    let mut blocks = vec![Block::NONE; g.blocks.len()];
    // The head comes first, whatever the layout was.
    let rest = g.layout.iter().copied().filter(|&b| b != c.head && inside.has(b.ix()));
    let order: Vec<Block> = std::iter::once(c.head).chain(rest).collect();
    for &b in &order {
        blocks[b.ix()] = f.add_block();
    }
    f.push(start, Inst::br(blocks[c.head.ix()]));
    // Phis of the head with inputs from the inside stay phis; the others are the parameter itself.
    let mut heads: Vec<(Val, Val)> = Vec::new();
    for v in g.block_insts(c.head).take_while(|&v| g.op(v) == Op::Phi) {
        if g.phi_pairs(v).any(|(_, b)| !blocks[b.ix()].is_none()) {
            heads.push((v, map[v.ix()]));
            map[v.ix()] = Val::NONE;
        }
    }
    for &b in &order {
        for v in g.block_insts(b) {
            if map[v.ix()].is_none() {
                map[v.ix()] = f.push(blocks[b.ix()], Inst::NOP);
            }
        }
    }
    for &b in &order {
        for v in g.block_insts(b) {
            let to = map[v.ix()];
            if to.0 < f.nparams {
                continue;
            }
            if g.op(v) == Op::Phi {
                let mut pairs: Vec<(Val, Block)> = Vec::new();
                for (x, from) in g.phi_pairs(v) {
                    if !blocks[from.ix()].is_none() {
                        let x = if g.op(x).is_const() { copy::constant(&mut f, g, &mut map, x) } else { map[x.ix()] };
                        pairs.push((x, blocks[from.ix()]));
                    }
                }
                if let Some(h) = heads.iter().find(|h| h.0 == v) {
                    pairs.push((h.1, start));
                }
                let phi = f.phi(g.ty(v), &pairs);
                *f.inst_mut(to) = phi;
                continue;
            }
            copy::inst(&mut f, g, &mut map, v, to);
            if f.op(to).is_term() {
                f.map_succs(to, |b| blocks[b.ix()]);
            }
        }
    }
    if let Some(d) = &g.debug {
        let n = f.nparams;
        f.debug = Some(Box::new(d.renumbered(|v| map.get(v.ix()).copied().filter(|t| t.is_some() && t.0 >= n))));
    }
    let count = |g: &Func, b: Block| g.counts.get(b.ix()).copied();
    if let Some(n) = count(g, c.head) {
        f.entry_count = Some(n);
        f.counts = vec![0; f.blocks.len()];
        f.counts[start.ix()] = n;
        order.iter().for_each(|&b| f.counts[blocks[b.ix()].ix()] = g.counts[b.ix()]);
    }

    // What is left: the head becomes the call.
    let phis: Vec<Val> = g.block_insts(c.head).take_while(|&v| g.op(v) == Op::Phi).collect();
    for &b in &c.shared {
        // Still there for the front, without what came from the part moved out.
        for v in g.block_insts(b).take_while(|&v| g.op(v) == Op::Phi).collect::<Vec<_>>() {
            let pairs: Vec<(Val, Block)> = g.phi_pairs(v).filter(|p| !inside.has(p.1.ix())).collect();
            let phi = g.phi(g.ty(v), &pairs);
            *g.inst_mut(v) = phi;
        }
    }
    for &v in &phis {
        let pairs: Vec<(Val, Block)> = g.phi_pairs(v).filter(|p| !inside.has(p.1.ix())).collect();
        let phi = g.phi(g.ty(v), &pairs);
        *g.inst_mut(v) = phi;
    }
    let mut v = g.first_non_phi(c.head);
    let moved = v;
    while v.is_some() {
        let next = g.next(v);
        g.remove(v);
        v = next;
    }
    g.layout.retain(|b| *b == c.head || !inside.has(b.ix()) || c.shared.contains(b));
    let mut run = vec![g.sym_addr(sym, 0)];
    run.extend_from_slice(&c.inputs);
    c.inputs.iter().for_each(|&v| m.ctx.lend(g, v));
    let a = g.add_extra_vals(&run);
    let slots = !g.block_insts(g.entry()).all(|v| g.op(v) != Op::Alloca);
    let call = Inst {
        sub: (attrs.0 & crate::calls::FACTS.0) as u16,
        flags: if slots { Fl::NONE } else { Fl::TAIL },
        ..Inst::new(Op::Call, sig.ret, a, c.inputs.len() as u32, new_sig.0)
    };
    let r = g.push(c.head, call);
    g.same_place(moved, r);
    if returns {
        g.push(c.head, Inst::ret(if sig.ret.is_void() { Val::NONE } else { r }));
    } else {
        g.push(c.head, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
    }
    m.funcs.push(f);
}
