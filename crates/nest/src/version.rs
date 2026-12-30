//! Hot loops compiled a second time for processors with AVX2, FMA and BMI2, in functions of their own that are called when a flag
//! says so. The flag is set by a constructor; until then, and on older processors, the first version runs.
use crate::cost::Cost;
use crate::leaf::Leaf;
use crate::lift;
use crate::mem::{Mem, root};
use crate::poly::Polys;
use zeus_ir::util::Map;
use zeus_ir::{
    Block, Cfg, ComdatKind, Ctx, Dom, Feat, FnAttr, Freq, Func, IPred, Init, Inst, InlineAsm, Intrinsic, Linkage, Loops, Mem as Access,
    Module, Op, Param, ParamAttr, Sig, Sym, SymKind, Symbol, Target, Ty, Val, Visibility,
};

/// Name of the flag: 0 before the constructor ran, 1 on old processors, 2 on x86-64-v3.
pub const FLAG: &[u8] = b"__zeus_v3";
const INIT: &[u8] = b"__zeus_v3_init";

/// The functions `multiversion` made and changed, as indices in [`Module::funcs`].
#[derive(Default, Debug)]
pub struct Changed {
    pub new: std::ops::Range<usize>,
    pub touched: Vec<usize>,
}

/// What the second versions may use on top of the target. Not FMA: a program must give the same results on every computer.
pub const EXTRA: Feat = Feat(Feat::V3.0 & !Feat::FMA.0);

/// Work, in half micro-operations, under which a loop is not worth a test and a call.
const MIN_WORK: i64 = 800;

/// What a second version must save, in half micro-operations: each time the loop is entered; and as a part of all that the function does, unless
/// its loops are a large part of it. A function often has one loop for each case, all of them seldom seen from its start: what counts is a call
/// that comes to this one.
const UNKNOWN_TURNS: f64 = 256.0;
const LEAST_SAVED: f64 = 5.0;
const LEAST_PART: f64 = 0.005;
const LARGE_PART: f64 = 0.3;

/// Loops of a function worth a second version, by header. Only reads: can run in parallel on all functions.
pub fn candidates(ctx: &Ctx, f: &Func, target: &Target) -> Vec<Block> {
    look(ctx, f, target, &mut Wish::default())
}

/// What a function lacks to be looked at in full.
#[derive(Default)]
struct Wish {
    /// Loops that would be worth it without their first iterations, maybe.
    peel: Vec<Block>,
    /// Some loop is entered from several places: [`crate::one_way_in`]. Nothing else was looked at.
    enter: bool,
}

/// The same as [`candidates`], and what is missing.
fn look(ctx: &Ctx, f: &Func, target: &Target, wish: &mut Wish) -> Vec<Block> {
    let feat = target.feat | ctx.sym(f.sym).feat;
    let mut out = Vec::new();
    if feat.has(Feat::AVX2)
        || f.attrs.any(FnAttr::COLD | FnAttr::OPTSIZE | FnAttr::MINSIZE | FnAttr::OPTNONE | FnAttr::NAKED | FnAttr::STRICTFP)
        || f.entry_count == Some(0)
        || f.layout.len() < 2
    {
        return out;
    }
    let cfg = Cfg::new(f);
    // No loop: nothing goes back.
    if !cfg.rpo.iter().any(|&b| cfg.succs(b).iter().any(|s| cfg.order[s.ix()] <= cfg.order[b.ix()])) {
        return out;
    }
    let dom = Dom::new(&cfg);
    let loops = Loops::new(&cfg, &dom);
    if loops.irreducible {
        return out;
    }
    let g = crate::Graph::new(cfg, dom, loops);
    let mut polys = Polys::default();
    if crate::several_ways_in(f, &g).next().is_some() {
        wish.enter = true;
        return out;
    }
    wish.peel = crate::peel::wanted(ctx, f, &g, &mut polys);
    let (cfg, dom, loops) = (&g.cfg, &g.dom, &g.loops);
    let mut mem = Mem::default();
    let n = loops.loops.len();
    // Innermost loops that gain.
    let mut gains = vec![false; n];
    // Half operations saved, and spent by the second version: at each turn (innermost loops), or each time it is entered (nests).
    let mut costs = vec![None; n];
    let mut long = vec![false; n];
    for l in (0..n).rev() {
        let lp = &loops.loops[l];
        if lift::hopeless(f, &lp.blocks) || !f.counts.is_empty() && f.counts[lp.header.ix()] == 0 {
            continue;
        }
        if loops.loops.iter().any(|x| x.parent == l as u32) {
            // Whole nests are worth it when more lanes change what they cost, as long as they run long enough.
            let mut plan = |feat| crate::plan_nest(ctx, f, &g, &mut polys, &mut mem, Cost::new(feat), l as u32).map(|p| p.3);
            if let Some(new) = plan(feat | EXTRA)
                && let Some((_, t)) = new.best
            {
                let old = plan(feat).map_or(new.alone, |c| c.best.map_or(c.alone, |b| b.1));
                gains[l] = t < 0.78 * old && old * 10.0 >= MIN_WORK as f64;
                costs[l] = Some(((old - t) * 10.0, t * 10.0));
            }
            continue;
        }
        let Some(mut nest) = lift::lift(ctx, f, cfg, dom, loops, g.leaving(f), &mut polys, l as u32) else { continue };
        let Some(mut again) = lift::lift(ctx, f, cfg, dom, loops, g.leaving(f), &mut polys, l as u32) else { continue };
        let turns = nest.loops[0].trip.exact.unwrap_or(UNKNOWN_TURNS as u64) as i64;
        let mut plan = |feat, nest: &mut lift::Nest| Leaf { ctx, f, polys: &polys, mem: &mut mem, cost: Cost::new(feat), graph: Some(&g) }.plan(nest, 0);
        let Some(new) = plan(feat | EXTRA, &mut nest) else { continue };
        let old = plan(feat, &mut again).map_or(new.scalar as f64, |p| p.each);
        let around = loops.loops[l].depth > 1;
        // The frequency of a loop of unknown length is that of a short one.
        costs[l] = Some((old - new.each, new.each));
        long[l] = nest.loops[0].trip.exact.is_none();
        gains[l] = new.each < 0.78 * old && (around || turns * new.scalar as i64 >= MIN_WORK);
    }
    for (l, gain) in gains.iter_mut().enumerate().filter(|g| *g.1) {
        *gain = !g.seldom(ctx, f, l as u32);
    }
    if !gains.contains(&true) {
        return out;
    }
    let weights = Weights::new(f, &g, g.freq(ctx, f), &gains, &costs, &long);
    // The largest nests without anything foreign that hold one of them.
    for l in 0..n {
        let holds = gains.iter().enumerate().any(|(i, &g)| g && inside(loops, i as u32, l as u32));
        let taken = out.iter().any(|&h: &Block| {
            let t = loops.loops.iter().position(|x| x.header == h).unwrap();
            inside(loops, l as u32, t as u32)
        });
        if holds && !taken && movable(f, cfg, loops, l as u32).is_some() {
            if !weights.worth(loops, l as u32) {
                continue;
            }
            out.push(loops.loops[l].header);
        }
    }
    out
}

/// In half micro-operations for each call of the function, as far as block frequencies tell.
struct Weights {
    /// By loop: what it costs once it is vectors, all that is inside included, and what an AVX2 version of itself saves.
    time: Vec<f64>,
    saves: Vec<f64>,
    entries: Vec<f64>,
    /// The loop holds others.
    nest: Vec<bool>,
    all: f64,
}

impl Weights {
    /// `costs`: saved and spent, at each turn for innermost loops, each time they are entered for nests.
    fn new(f: &Func, g: &crate::Graph, freq: &Freq, gains: &[bool], costs: &[Option<(f64, f64)>], long: &[bool]) -> Weights {
        let loops = &g.loops.loops;
        let mut nest = vec![false; loops.len()];
        loops.iter().filter(|x| x.parent != u32::MAX).for_each(|x| nest[x.parent as usize] = true);
        let (mut time, mut saves, mut all) = (vec![0f64; loops.len()], vec![0f64; loops.len()], 0f64);
        for &b in &g.cfg.rpo {
            let t = freq.of(b) as f64 * 2.0 * f.block_insts(b).count() as f64;
            match g.loops.of[b.ix()] {
                u32::MAX => all += t,
                l => time[l as usize] += t,
            }
        }
        let entries: Vec<f64> = (0..loops.len()).map(|l| entries(g, freq, l as u32, 0)).collect();
        // Inner loops come after the one that holds them.
        for l in (0..loops.len()).rev() {
            if let Some((save, spend)) = costs[l] {
                let runs = if nest[l] { entries[l] } else { freq.of(loops[l].header) as f64 };
                if nest[l] || gains[l] {
                    let into: f64 = if long[l] { entries[l] * UNKNOWN_TURNS } else { runs };
                    saves[l] = save * into.max(runs);
                }
                time[l] = time[l].min(spend * runs);
            }
            match loops[l].parent {
                u32::MAX => all += time[l],
                p => time[p as usize] += time[l],
            }
        }
        Weights { time, saves, entries, nest, all }
    }
    /// Does a second version of `l` save something that can be seen?
    fn worth(&self, loops: &Loops, l: u32) -> bool {
        let (mut leaves, mut nests) = (0.0, 0f64);
        for i in (0..self.nest.len()).filter(|&i| inside(loops, i as u32, l)) {
            if self.nest[i] {
                nests = nests.max(self.saves[i]);
            } else {
                leaves += self.saves[i];
            }
        }
        let (save, here) = (leaves.max(nests), self.time[l as usize]);
        if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
            eprintln!("  copy of a loop: saves {save:.1} of {here:.1}, entered {:.4} times, function {:.0}", self.entries[l as usize], self.all);
        }
let entries = self.entries[l as usize];
        save >= LEAST_SAVED * entries && (save >= LEAST_PART * self.all * entries.min(1.0) || here >= LARGE_PART * self.all)
    }
}

/// How many times loop `l` is entered.
fn entries(g: &crate::Graph, freq: &Freq, l: u32, depth: u32) -> f64 {
    let h = g.loops.loops[l as usize].header;
    let ways = g.cfg.preds(h).iter().filter(|&&p| !g.loops.contains(l, p)).map(|&p| {
        // Straight from the end of another loop: as many times as that one, whatever its number of turns.
        let (mut m, mut before) = (g.loops.of[p.ix()], None);
        while m != u32::MAX && !g.loops.contains(m, h) {
            before = Some(m);
            m = g.loops.loops[m as usize].parent;
        }
        match before {
            Some(m) if depth < 16 => entries(g, freq, m, depth + 1),
            Some(_) => 1.0,
            None => {
                let to = g.cfg.succs(p).iter().position(|&s| s == h).unwrap_or(0);
                freq.of(p) as f64 * freq.prob(&g.cfg, p, to) as f64
            }
        }
    });
    ways.sum()
}

fn inside(loops: &Loops, mut l: u32, of: u32) -> bool {
    while l != u32::MAX && l != of {
        l = loops.loops[l as usize].parent;
    }
    l == of
}

/// Edges that leave a loop, if it can live in another function.
fn movable(f: &Func, cfg: &Cfg, loops: &Loops, l: u32) -> Option<Vec<(Block, Block)>> {
    let lp = &loops.loops[l as usize];
    let mut exits: Vec<(Block, Block)> = Vec::new();
    let entries = cfg.preds(lp.header).iter().filter(|p| !lp.blocks.contains(p)).count();
    if entries != 1 || lp.blocks.len() > 300 {
        return None;
    }
    for &b in &lp.blocks {
        if f.addr_taken.contains(&b) || !matches!(f.op(f.term(b)), Op::Br | Op::CondBr | Op::Switch) {
            return None;
        }
        for &s in cfg.succs(b) {
            if !lp.blocks.contains(&s) && !exits.contains(&(b, s)) {
                exits.push((b, s));
            }
        }
        for v in f.block_insts(b) {
            let i = f.inst(v);
            let ok = match i.op {
                Op::Call | Op::Invoke | Op::Asm | Op::LandingPad | Op::VaArg | Op::Alloca | Op::CmpXchg | Op::AtomicRmw | Op::Fence => false,
                Op::Intrin => {
                    let n = Intrinsic::from(i.sub);
                    !n.is_bound() && (n.is_removable() || matches!(n, Intrinsic::Assume | Intrinsic::NoAliasScope | Intrinsic::Prefetch))
                }
                _ => true,
            };
            let mut plain = ok;
            f.each_operand(v, |o| plain &= f.op(o) != Op::BlockAddr);
            if !plain {
                return None;
            }
        }
    }
    (!exits.is_empty() && exits.len() <= 4).then_some(exits)
}

/// Finds the loops worth it in the whole module and gives each a second version. Sequential; see [`candidates`] and [`split_off`]
/// to do the first half in parallel.
pub fn multiversion(m: &mut Module, target: &Target) -> Changed {
    let mut polys = Polys::default();
    let (mut found, mut peeled) = (Vec::new(), Vec::new());
    for (i, f) in m.funcs.iter_mut().enumerate() {
        let mut wish = Wish::default();
        let mut headers = look(&m.ctx, f, target, &mut wish);
        if wish.enter {
            peeled.push(i);
            crate::one_way_in(f);
            wish = Wish::default();
            headers = look(&m.ctx, f, target, &mut wish);
        }
        let peel = wish.peel;
        if !peel.is_empty() && crate::peel::run(&m.ctx, f, target.feat | m.ctx.sym(f.sym).feat | EXTRA, &peel, &mut polys) {
            peeled.push(i);
            headers = candidates(&m.ctx, f, target);
        }
        if !headers.is_empty() {
            found.push((i, headers));
        }
    }
    let mut out = split_off(m, &found, target);
    out.touched.extend(peeled);
    out.touched.sort_unstable();
    out.touched.dedup();
    out
}

/// Gives a second version to these loops.
pub fn split_off(m: &mut Module, found: &[(usize, Vec<Block>)], target: &Target) -> Changed {
    let start = m.funcs.len();
    let mut out = Changed { new: start..start, touched: Vec::new() };
    if found.iter().all(|c| c.1.is_empty()) {
        return out;
    }
    let flag = flag(m);
    for (i, headers) in found {
        let mut any = false;
        // Each one makes the graph of the function be found again, twice.
        let mut left = (crate::MAX_REBUILT + crate::MAX_CHANGES * m.funcs[*i].insts.len()) / 2;
        let widest = if (target.feat | m.ctx.sym(m.funcs[*i].sym).feat).has(Feat::AVX) { 256 } else { 128 };
        for (k, &h) in headers.iter().enumerate() {
            let size = m.funcs[*i].insts.len();
            if left < size {
                break;
            }
            left -= size;
            any |= outline(m, *i, h, flag, k, widest).is_some();
        }
        if any {
            out.touched.push(*i);
            m.funcs[*i].counts.clear();
        }
    }
    out.new.end = m.funcs.len();
    out
}

/// Values made outside of a loop and used in there, constants left out; values it makes that are used after it; and those of the outside that
/// are better made again: a widened number says how small it is, a 64-bit parameter does not.
///
/// `widest`: bits of a vector that both versions pass the same way. One of 256 bits goes by halves without AVX, in one register with it.
fn crossing(f: &Func, cfg: &Cfg, blocks: &[Block], exits: &[(Block, Block)], widest: u32) -> Option<(Vec<Val>, Vec<Val>, Vec<Val>)> {
    let inner = |v: Val| !f.block_of(v).is_none() && blocks.contains(&f.block_of(v));
    let (mut ins, mut outs, mut again) = (Vec::new(), Vec::new(), Vec::new());
    let mut seen = vec![false; f.insts.len()];
    let mut set = vec![false; f.blocks.len()];
    blocks.iter().for_each(|b| set[b.ix()] = true);
    for &b in &cfg.rpo {
        for v in f.block_insts(b) {
            if set[b.ix()] {
                f.each_operand(v, |o| {
                    if !f.op(o).is_const() && !inner(o) && !std::mem::replace(&mut seen[o.ix()], true) {
                        let x = f.inst(o).va();
                        if matches!(f.op(o), Op::ZExt | Op::SExt) && !f.op(x).is_const() && !f.ty(x).is_vec() && f.ty(x) != Ty::I1 {
                            again.push(o);
                            if !std::mem::replace(&mut seen[x.ix()], true) {
                                ins.push(x);
                            }
                        } else {
                            ins.push(o);
                        }
                    }
                });
            } else if f.op(v) == Op::Phi {
                for (o, from) in f.phi_pairs(v) {
                    if inner(o) {
                        // Through an edge that leaves the loop; otherwise the value goes further, and `one` below matters.
                        if !set[from.ix()] && !one(exits) {
                            return None;
                        }
                        if !std::mem::replace(&mut seen[o.ix()], true) {
                            outs.push(o);
                        }
                    }
                }
            } else {
                let mut bad = false;
                f.each_operand(v, |o| {
                    if inner(o) {
                        bad |= !one(exits);
                        if !std::mem::replace(&mut seen[o.ix()], true) {
                            outs.push(o);
                        }
                    }
                });
                if bad {
                    return None;
                }
            }
        }
    }
    fn one(exits: &[(Block, Block)]) -> bool {
        exits.iter().all(|e| e.1 == exits[0].1)
    }
    let ok = ins.iter().chain(&outs).all(|&v| {
        let t = f.ty(v);
        !t.is_agg() && !t.is_void() && t.bits() <= widest && t.scalar() != Ty::I1 || t == Ty::I1
    });
    (ok && ins.len() <= 24 && outs.len() <= 12).then_some((ins, outs, again))
}

fn outline(m: &mut Module, at: usize, header: Block, flag: Sym, number: usize, widest: u32) -> Option<()> {
    let f = &mut m.funcs[at];
    let mut cfg = Cfg::new(f);
    let mut dom = Dom::new(&cfg);
    let mut loops = Loops::new(&cfg, &dom);
    let mut l = loops.loops.iter().position(|x| x.header == header)? as u32;
    let mut exits = movable(f, &cfg, &loops, l)?;
    // What follows may be reached from elsewhere too, or be a loop itself: the results of this one need a place of their own.
    let shared = cfg.preds(exits[0].1).iter().any(|p| !loops.loops[l as usize].blocks.contains(p));
    if shared && exits.iter().all(|e| e.1 == exits[0].1) {
        let [(b, to)] = exits[..] else { return None };
        let own = crate::leaf::split_edge(f, b, to);
        f.push(own, Inst::br(to));
        cfg = Cfg::new(f);
        dom = Dom::new(&cfg);
        loops = Loops::new(&cfg, &dom);
        l = loops.loops.iter().position(|x| x.header == header)? as u32;
        exits = movable(f, &cfg, &loops, l)?;
    }
    let f = &m.funcs[at];
    let blocks = {
        let mut b = loops.loops[l as usize].blocks.clone();
        b.sort_unstable_by_key(|b| cfg.order[b.ix()]);
        b
    };
    let (ins, outs, again) = crossing(f, &cfg, &blocks, &exits, widest)?;
    // Values also live in the first version after the loop: one place where both meet, or phis there already.
    let from = *cfg.preds(header).iter().find(|p| !blocks.contains(p))?;

    // What is known of pointers.
    let mut mem = Mem::default();
    let sig = m.ctx.get_sig(f.sig).clone();
    let attrs: Vec<Param> = ins
        .iter()
        .map(|&v| {
            let mut p = Param::default();
            if !f.ty(v).is_ptr() {
                return p;
            }
            if f.op(v) == Op::Param {
                let own = sig.attr(f.inst(v).a as usize);
                p.align = own.align;
                p.attrs = ParamAttr(own.attrs.0 & (ParamAttr::NONNULL | ParamAttr::NOUNDEF).0);
            }
            let r = root(f, v);
            let alone = match f.op(r) {
                Op::Param => sig.attr(f.inst(r).a as usize).attrs.has(ParamAttr::NOALIAS),
                _ => mem.is_private(f, r),
            };
            if alone && ins.iter().all(|&o| o == v || !f.ty(o).is_ptr() || mem.distinct(&m.ctx, f, v, o)) {
                p.attrs.set(ParamAttr::NOALIAS);
            }
            p
        })
        .collect();

    // The function: live-ins, then where to put each result; it returns the number of the exit taken.
    let ptrs = if outs.len() == 1 && exits.len() == 1 { 0 } else { outs.len() };
    let ret = if exits.len() > 1 { Ty::I32 } else if outs.len() == 1 { f.ty(outs[0]) } else { Ty::VOID };
    let mut params: Vec<Ty> = ins.iter().map(|&v| f.ty(v)).collect();
    params.extend(std::iter::repeat_n(Ty::PTR, ptrs));
    let mut param_attrs = attrs;
    param_attrs.extend(std::iter::repeat_n(
        Param { attrs: ParamAttr::NOALIAS | ParamAttr::NOCAPTURE | ParamAttr::NONNULL, ..Param::default() },
        ptrs,
    ));
    let new_sig = Sig { ret, params: params.into(), param_attrs: param_attrs.into(), ..Sig::default() };
    let old_attrs = f.attrs;
    let old_sym = m.ctx.sym(f.sym).clone();
    let sig = m.ctx.sig(new_sig);
    let mut name = m.ctx.bytes(old_sym.name).to_vec();
    name.extend_from_slice(format!(".v3.{number}").as_bytes());
    let name = m.ctx.str(&name);
    let ssp = FnAttr::SSP | FnAttr::SSPSTRONG | FnAttr::SSPREQ;
    let keep = FnAttr::UWTABLE | FnAttr::FRAMEPOINTER | FnAttr::MUSTPROGRESS | FnAttr::PROBESTACK | FnAttr::NOREDZONE | FnAttr::HOT | FnAttr::NOBUILTIN | ssp;
    let fattrs = FnAttr(old_attrs.0 & keep.0) | FnAttr::NOUNWIND | FnAttr::NOINLINE | FnAttr::NORECURSE;
    let body = m.funcs.len() as u32;
    let mut s = Symbol::new(name, SymKind::Func { sig, body: Some(body), attrs: fattrs });
    s.linkage = Linkage::Internal;
    s.dso_local = true;
    s.unnamed_addr = true;
    s.feat = old_sym.feat | EXTRA;
    s.section = old_sym.section;
    let sym = m.ctx.add_sym(s);

    let f = &m.funcs[at];
    let mut g = Func::new(&m.ctx, sym, sig);
    g.attrs = fattrs;
    g.alias = f.alias.clone();
    g.nscopes = f.nscopes;
    copy_loop(f, &mut g, &cfg, &dom, &blocks, from, header, &ins, &again, &outs, &exits, ptrs);
    m.funcs.push(g);

    // The call.
    let f = &mut m.funcs[at];
    let test = f.add_block();
    f.map_succs(f.term(from), |s| if s == header { test } else { s });
    f.rename_phi_pred(header, from, test);
    let call = f.add_block();
    let p = f.sym_addr(flag, 0);
    let v = f.push(test, Inst::load(Ty::I8, p, Access::plain(0)));
    let one = f.iconst(Ty::I8, 1);
    let new = f.push(test, Inst::icmp(IPred::Ugt, v, one));
    // Few processors go the other way: the first version is not unrolled any more.
    f.push(test, Inst { sub: 65519, ..Inst::cond_br(new, call, header) });
    let mut args = vec![f.sym_addr(sym, 0)];
    args.extend(&ins);
    ins.iter().for_each(|&v| m.ctx.lend(f, v));
    let entry = f.first(f.entry());
    let slots: Vec<Val> = outs
        .iter()
        .take(ptrs)
        .map(|&v| {
            let ty = f.ty(v);
            let size = ty.store_bytes().next_power_of_two();
            f.insert_before(entry, Inst { sub: size.ilog2() as u16, ..Inst::new(Op::Alloca, Ty::PTR, size, 0, ty.0) })
        })
        .collect();
    args.extend(&slots);
    let n = args.len() as u32 - 1;
    let a = f.add_extra_vals(&args);
    let known = FnAttr::NOUNWIND | FnAttr::NOINLINE;
    let r = f.push(call, Inst { sub: known.0 as u16, ..Inst::new(Op::Call, ret, a, n, sig.0) });
    let values: Vec<Val> = if ptrs == 0 {
        outs.iter().map(|_| r).collect()
    } else {
        (0..outs.len())
            .map(|k| {
                let ty = f.ty(outs[k]);
                f.push(call, Inst::load(ty, slots[k], Access::plain(ty.store_bytes().next_power_of_two().ilog2() as u8)))
            })
            .collect()
    };
    // One block per exit, joining what the first version does there.
    let ways: Vec<Block> = exits.iter().map(|_| f.add_block()).collect();
    if exits.len() == 1 {
        f.push(call, Inst::br(ways[0]));
    } else {
        let cases: Vec<(u64, Block)> = (1..exits.len()).map(|k| (k as u64, ways[k])).collect();
        let s = f.switch(r, ways[0], &cases);
        f.push(call, s);
    }
    let value = |v: Val| outs.iter().position(|&o| o == v).map_or(v, |k| values[k]);
    let all_same = exits.iter().all(|e| e.1 == exits[0].1);
    for (k, &(b, to)) in exits.iter().enumerate() {
        f.push(ways[k], Inst::br(to));
        let mut p = f.first(to);
        while p.is_some() && f.op(p) == Op::Phi {
            let mut pairs: Vec<(Val, Block)> = f.phi_pairs(p).collect();
            // One entry per edge or per block: the new one is a block of its own.
            if let Some(x) = pairs.iter().find(|x| x.1 == b).copied() {
                pairs.push((value(x.0), ways[k]));
            }
            let i = f.phi(f.ty(p), &pairs);
            *f.inst_mut(p) = i;
            p = f.next(p);
        }
    }
    // Values used after the loop without a phi.
    if all_same {
        let to = exits[0].1;
        for (k, &v) in outs.iter().enumerate() {
            let direct: Vec<Val> = f
                .layout
                .iter()
                .filter(|b| !blocks.contains(b))
                .flat_map(|&b| f.block_insts(b).collect::<Vec<_>>())
                .filter(|&u| {
                    let mut uses = false;
                    if f.op(u) == Op::Phi {
                        uses = f.block_of(u) != to && f.phi_pairs(u).any(|x| x.0 == v) || f.block_of(u) == to && f.phi_pairs(u).any(|x| x.0 == v && !blocks.contains(&x.1));
                    } else {
                        f.each_operand(u, |o| uses |= o == v);
                    }
                    uses
                })
                .collect();
            if direct.is_empty() {
                continue;
            }
            let mut pairs: Vec<(Val, Block)> = exits.iter().map(|e| (v, e.0)).collect();
            pairs.extend(ways.iter().map(|&w| (values[k], w)));
            let i = f.phi(f.ty(v), &pairs);
            let first = f.first(to);
            let phi = f.insert_before(first, i);
            for u in direct {
                if f.op(u) == Op::Phi && f.block_of(u) == to {
                    let (a, n) = (f.inst(u).a as usize, f.inst(u).b as usize);
                    for e in f.extra[a..a + 2 * n].chunks_exact_mut(2) {
                        if e[0] == v.0 && !blocks.contains(&Block(e[1])) {
                            e[0] = phi.0;
                        }
                    }
                } else {
                    f.map_operands(u, |o| if o == v { phi } else { o });
                }
            }
        }
    }
    Some(())
}

/// Copies the loop into `g`: an entry block that goes to it, the loop, and a return per exit.
#[allow(clippy::too_many_arguments)]
fn copy_loop(
    f: &Func,
    g: &mut Func,
    cfg: &Cfg,
    dom: &Dom,
    blocks: &[Block],
    from: Block,
    header: Block,
    ins: &[Val],
    again: &[Val],
    outs: &[Val],
    exits: &[(Block, Block)],
    ptrs: usize,
) {
    let mut vals: Map<Val, Val> = Map::default();
    for (i, &v) in ins.iter().enumerate() {
        vals.insert(v, Val(i as u32));
    }
    let entry = g.add_block();
    for &v in again {
        let i = *f.inst(v);
        let x = vals[&i.va()];
        let n = g.push(entry, Inst { a: x.0, ..i });
        vals.insert(v, n);
    }
    let mut place: Map<Block, Block> = Map::default();
    place.insert(from, entry);
    for &b in blocks {
        let n = g.add_block();
        place.insert(b, n);
    }
    let ends: Vec<Block> = exits.iter().map(|_| g.add_block()).collect();
    // Conditions that brought us there, on values we have.
    let mut x = header;
    for _ in 0..12 {
        let d = dom.idom[x.ix()];
        if d == x {
            break;
        }
        let t = *f.inst(f.term(d));
        if t.op == Op::CondBr && t.b != t.c && cfg.preds(x).len() == 1 {
            let c = *f.inst(t.va());
            let known = |v: Val| f.op(v) == Op::IConst || vals.contains_key(&v);
            if c.op == Op::ICmp && known(c.va()) && known(c.vb()) {
                let (a, b) = (copy_const(f, g, &mut vals, c.va()), copy_const(f, g, &mut vals, c.vb()));
                let p = if t.b == x.0 { c.ipred() } else { c.ipred().inverse() };
                let i = g.push(entry, Inst::icmp(p, a, b));
                let args = g.add_extra_vals(&[i]);
                g.push(entry, Inst { sub: Intrinsic::Assume as u16, ..Inst::new(Op::Intrin, Ty::VOID, args, 1, 0) });
            }
        }
        x = d;
    }
    g.push(entry, Inst::br(place[&header]));
    // Instructions, with their old operands first.
    let mut copies: Vec<Val> = Vec::new();
    for &b in blocks {
        for v in f.block_insts(b) {
            let mut i = *f.inst(v);
            let words = |g: &mut Func, a: u32, n: u32| g.add_extra(&f.extra[a as usize..(a + n) as usize]);
            match i.op {
                Op::Shuffle => i.c = words(g, i.c, i.ty.lanes()),
                Op::Phi => i.a = words(g, i.a, 2 * i.b),
                Op::Intrin => i.a = words(g, i.a, i.b),
                Op::Switch => i.c = words(g, i.c, 1 + 3 * i.b),
                _ => {}
            }
            let n = g.push(place[&b], i);
            vals.insert(v, n);
            copies.push(n);
        }
    }
    for n in copies {
        let mut ops = Vec::new();
        g.each_operand(n, |o| ops.push(o));
        let mut new: Vec<Val> = ops.iter().map(|&o| copy_const(f, g, &mut vals, o)).collect();
        new.reverse();
        g.map_operands(n, |_| new.pop().unwrap());
        if g.op(n) == Op::Phi {
            let (a, k) = (g.inst(n).a as usize, g.inst(n).b as usize);
            for e in g.extra[a..a + 2 * k].chunks_exact_mut(2) {
                e[1] = place[&Block(e[1])].0;
            }
        }
        if g.op(n).is_term() {
            let b = *blocks.iter().find(|&&b| place[&b] == g.block_of(n)).unwrap();
            g.map_succs(n, |s| match place.get(&s) {
                Some(&p) if s != from => p,
                _ => ends[exits.iter().position(|&e| e == (b, s)).unwrap()],
            });
        }
    }
    // An exit reached before a result is made cannot give it: its value does not matter there.
    let new_cfg = Cfg::new(g);
    let new_dom = Dom::new(&new_cfg);
    for (k, &e) in ends.iter().enumerate() {
        let there = |g: &Func, v: Val| new_dom.dominates(g.block_of(v), e);
        let mut ret = Val::NONE;
        if ptrs == 0 {
            if let Some(o) = outs.first() {
                ret = vals[o];
            }
        } else {
            for (j, o) in outs.iter().enumerate() {
                let v = vals[o];
                if there(g, v) {
                    let align = g.ty(v).store_bytes().next_power_of_two().ilog2() as u8;
                    g.push(e, Inst::store(v, Val((ins.len() + j) as u32), Access::plain(align)));
                }
            }
        }
        if exits.len() > 1 {
            ret = g.iconst(Ty::I32, k as u64);
        }
        g.push(e, Inst::ret(ret));
    }
}

/// `v` in the new function: already copied, or a constant.
fn copy_const(f: &Func, g: &mut Func, vals: &mut Map<Val, Val>, v: Val) -> Val {
    if let Some(&n) = vals.get(&v) {
        return n;
    }
    let i = *f.inst(v);
    let n = match i.op {
        Op::IConst => g.iconst(i.ty, i.imm()),
        Op::FConst => g.fconst(i.ty, i.imm()),
        Op::Zero => g.zero(i.ty),
        Op::Undef => g.undef(i.ty),
        Op::Poison => g.poison(i.ty),
        Op::SymAddr => g.sym_addr(Sym(i.a), i.sym_off()),
        Op::WConst => {
            let a = g.add_extra(&f.extra[i.a as usize..(i.a + i.b) as usize]);
            g.detached(Inst { a, ..i })
        }
        Op::AggConst => {
            let fields: Vec<Val> = f.extra_vals(i.a, i.b).to_vec();
            let fields: Vec<Val> = fields.into_iter().map(|x| copy_const(f, g, vals, x)).collect();
            g.agg_const(i.ty, &fields)
        }
        op => unreachable!("{op:?} is not a constant"),
    };
    vals.insert(v, n);
    n
}

/// The flag and what sets it, made once per module.
fn flag(m: &mut Module) -> Sym {
    if let Some(i) = m.ctx.syms.iter().position(|s| m.ctx.bytes(s.name) == FLAG) {
        return Sym(i as u32);
    }
    let name = m.ctx.str(FLAG);
    let shared = |m: &mut Module, mut s: Symbol| {
        s.linkage = Linkage::LinkOnceOdr;
        s.visibility = Visibility::Hidden;
        s.dso_local = true;
        m.ctx.comdats.push((s.name, ComdatKind::Any));
        s.comdat = m.ctx.comdats.len() as u32;
        m.ctx.add_sym(s)
    };
    let mut data = Symbol::new(name, SymKind::Data { size: 1, init: Init::Zero, constant: false });
    // Not in .bss: behind arrays of more than 2 GB, the code could not reach it.
    data.section = m.ctx.str(b".data");
    let flag = shared(m, data);
    let sig = m.ctx.sig(Sig { ret: Ty::VOID, ..Sig::default() });
    let name = m.ctx.str(INIT);
    let attrs = FnAttr::NOUNWIND | FnAttr::NOINLINE | FnAttr::COLD | FnAttr::OPTSIZE;
    let body = m.funcs.len() as u32;
    let sym = shared(m, Symbol::new(name, SymKind::Func { sig, body: Some(body), attrs }));
    m.ctx.ctors.push((0, sym, None));

    let mut f = Func::new(&m.ctx, sym, sig);
    f.attrs = attrs;
    let quad = m.ctx.types.strukt(&[Ty::I32; 4], false);
    let cpuid = InlineAsm {
        template: (*b"cpuid").into(),
        constraints: (*b"={ax},={bx},={cx},={dx},{ax},{cx},~{dirflag},~{fpsr},~{flags}").into(),
        side_effect: true,
        align_stack: false,
        intel: false,
        can_unwind: false,
        sig: m.ctx.sig(Sig { ret: quad, params: [Ty::I32; 2].into(), ..Sig::default() }),
        elem_types: [Ty::VOID; 2].into(),
    };
    let xgetbv = InlineAsm {
        template: (*b"xgetbv").into(),
        constraints: (*b"={ax},{cx},~{edx},~{dirflag},~{fpsr},~{flags}").into(),
        sig: m.ctx.sig(Sig { ret: Ty::I32, params: [Ty::I32].into(), ..Sig::default() }),
        elem_types: [Ty::VOID].into(),
        ..cpuid.clone()
    };
    f.asms = vec![cpuid, xgetbv];
    let b: Vec<Block> = (0..5).map(|_| f.add_block()).collect();
    let (old, done) = (b[3], b[4]);
    let p = f.sym_addr(flag, 0);
    let ask = |f: &mut Func, at: Block, leaf: u32, which: &[u32]| -> Vec<Val> {
        let (l, z) = (f.iconst(Ty::I32, leaf as u64), f.iconst(Ty::I32, 0));
        let a = f.add_extra_vals(&[l, z]);
        let r = f.push(at, Inst { sub: FnAttr::NOUNWIND.0 as u16, ..Inst::new(Op::Asm, quad, a, 2, 0) });
        which.iter().map(|&w| f.push(at, Inst::new(Op::ExtractValue, Ty::I32, r.0, w, 0))).collect()
    };
    let has = |f: &mut Func, at: Block, v: Val, bits: u32| {
        let k = f.iconst(Ty::I32, bits as u64);
        let x = f.push(at, Inst::bin(Op::And, Ty::I32, v, k));
        f.push(at, Inst::icmp(IPred::Eq, x, k))
    };
    // Set already by another part of the program?
    let v = f.push(b[0], Inst::load(Ty::I8, p, Access::plain(0)));
    let zero = f.iconst(Ty::I8, 0);
    let first = f.push(b[0], Inst::icmp(IPred::Eq, v, zero));
    f.push(b[0], Inst::cond_br(first, b[1], done));
    // Enough leaves, and registers saved by the system.
    let max = ask(&mut f, b[1], 0, &[0])[0];
    let six = f.iconst(Ty::I32, 6);
    let enough = f.push(b[1], Inst::icmp(IPred::Ugt, max, six));
    let c1 = ask(&mut f, b[1], 1, &[2])[0];
    // SSE3 SSSE3 FMA CX16 SSE4.1 SSE4.2 MOVBE POPCNT OSXSAVE AVX F16C
    let bits = 1 | 1 << 9 | 1 << 12 | 1 << 13 | 1 << 19 | 1 << 20 | 1 << 22 | 1 << 23 | 1 << 27 | 1 << 28 | 1 << 29;
    let ok = has(&mut f, b[1], c1, bits);
    let ok = f.push(b[1], Inst::bin(Op::And, Ty::I1, enough, ok));
    f.push(b[1], Inst::cond_br(ok, b[2], old));
    let z = f.iconst(Ty::I32, 0);
    let a = f.add_extra_vals(&[z]);
    let x = f.push(b[2], Inst { sub: FnAttr::NOUNWIND.0 as u16, ..Inst::new(Op::Asm, Ty::I32, a, 1, 1) });
    let ymm = has(&mut f, b[2], x, 6);
    let b7 = ask(&mut f, b[2], 7, &[1])[0];
    let ok7 = has(&mut f, b[2], b7, 1 << 3 | 1 << 5 | 1 << 8);
    let c81 = ask(&mut f, b[2], 0x8000_0001, &[2])[0];
    let lz = has(&mut f, b[2], c81, 1 << 5);
    let ok = f.push(b[2], Inst::bin(Op::And, Ty::I1, ymm, ok7));
    let ok = f.push(b[2], Inst::bin(Op::And, Ty::I1, ok, lz));
    let (one, two) = (f.iconst(Ty::I8, 1), f.iconst(Ty::I8, 2));
    let r = f.push(b[2], Inst::select(Ty::I8, ok, two, one));
    f.push(b[2], Inst::store(r, p, Access::plain(0)));
    f.push(b[2], Inst::br(done));
    f.push(old, Inst::store(one, p, Access::plain(0)));
    f.push(old, Inst::br(done));
    f.push(done, Inst::ret(Val::NONE));
    m.funcs.push(f);
    flag
}
