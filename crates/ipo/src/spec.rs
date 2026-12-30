//! Copies of a function for a constant or a function some callers always give it.
use crate::calls::CallGraph;
use crate::cost::{self, Known, Sim};
use crate::summary::{NOINLINE, Summary};
use crate::{Options, par};
use zeus_ir::util::Map;
use zeus_ir::*;
use zeus_opt::fwd::Fwd;

/// Most copies of one function, and largest function copied.
const COPIES: usize = 4;
const LARGEST: u32 = 3000;
/// What all copies may add, as a part of the program; small programs get a fixed allowance.
const GROWTH: usize = 12;
const ALLOWANCE: usize = 20_000;

/// The arguments of a call that are constants the callee cares about: (parameter, value).
type Key = Vec<(u32, KnownKey)>;
#[derive(Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord, Debug)]
enum KnownKey {
    Int(u64),
    Addr(u32, i64),
}

struct Wanted {
    key: Key,
    /// Calls that would use it: (function, call), and how often they run.
    sites: Vec<(u32, Val)>,
    heat: f32,
    first: usize,
}

/// True if copies were made. They are local functions; what they became useless for goes away with the next `args::run`.
pub fn run(m: &mut Module, opts: &Options) -> bool {
    let cg = CallGraph::new(m, opts.threads);
    run_with(m, opts, &cg)
}

pub(crate) fn run_with(m: &mut Module, opts: &Options, cg: &CallGraph) -> bool {
    let nfuncs = m.funcs.len();
    let ctx = &m.ctx;
    // Only functions that get a constant somewhere are worth a look, and neither the tiny ones nor the huge ones.
    let constant = |f: &Func, a: Val| matches!(f.op(a), Op::IConst | Op::SymAddr);
    let mut target = vec![false; nfuncs];
    for (f, sites) in m.funcs.iter().zip(&cg.sites) {
        for s in sites {
            target[s.callee as usize] |= f.args(s.call).iter().any(|&a| constant(f, a));
        }
    }
    // What each candidate gains by knowing each parameter, in turn and together.
    let summaries: Vec<Option<Summary>> = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, _: &mut ()| {
        if !target[k] || f.attrs.any(FnAttr::COLD | FnAttr::MINSIZE | FnAttr::OPTSIZE | FnAttr::RETURNS_TWICE) {
            return None;
        }
        let noinline = f.attrs.has(FnAttr::NOINLINE);
        let quick: u32 = f.layout.iter().flat_map(|&b| f.block_insts(b)).map(|v| cost::unit(ctx, f, v)).sum();
        if quick >= LARGEST || quick <= opts.inline_limit && !noinline {
            return None;
        }
        let s = Summary::new(ctx, f);
        // Small ones get inlined; of the rest, whatever cannot be copied is refused for the same reasons.
        let small = s.size <= opts.inline_limit && !noinline;
        (!small && s.size < LARGEST && (s.never.is_none() || s.never == Some(NOINLINE)) && s.useful.constant != 0).then_some(s)
    });
    let sigs: Vec<SigId> = m.funcs.iter().map(|f| f.sig).collect();
    let sites: Vec<Vec<(u32, Val, Key, f32)>> = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, _: &mut ()| {
        let mut out = Vec::new();
        let mut freq: Option<Freq> = None;
        for s in cg.sites[k].iter().filter(|s| summaries[s.callee as usize].is_some()) {
            let mut key: Key = Vec::new();
            let callee = ctx.get_sig(sigs[s.callee as usize]);
            for (n, &a) in f.args(s.call).iter().enumerate().take(64) {
                let i = f.inst(a);
                match i.op {
                    Op::IConst => key.push((n as u32, KnownKey::Int(i.imm()))),
                    // (A structure given by value is a copy: the parameter is not that address.)
                    Op::SymAddr if ![ctx.get_sig(SigId(f.inst(s.call).c)), callee].iter().any(|g| g.attr(n).attrs.has(ParamAttr::BYVAL)) => {
                        key.push((n as u32, KnownKey::Addr(i.a, i.sym_off())))
                    }
                    _ => {}
                }
            }
            if key.is_empty() {
                continue;
            }
            let q = freq.get_or_insert_with(|| {
                let cfg = Cfg::new(f);
                Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)))
            });
            out.push((s.callee, s.call, key, q.of(f.block_of(s.call))));
        }
        out
    });
    let mut wanted: Vec<Vec<Wanted>> = (0..nfuncs).map(|_| Vec::new()).collect();
    let mut index: Map<(u32, Key), usize> = Map::default();
    for (caller, l) in sites.iter().enumerate() {
        for (callee, call, key, heat) in l {
            let Some(s) = &summaries[*callee as usize] else { continue };
            let key: Key = key.iter().filter(|k| s.useful.constant >> k.0 & 1 != 0).copied().collect();
            if key.is_empty() || *heat < 0.05 {
                continue;
            }
            let list = &mut wanted[*callee as usize];
            let at = *index.entry((*callee, key.clone())).or_insert_with(|| {
                list.push(Wanted { key, sites: Vec::new(), heat: 0.0, first: list.len() });
                list.len() - 1
            });
            list[at].sites.push((caller as u32, *call));
            list[at].heat += heat;
        }
    }
    let total: usize = summaries.iter().flatten().map(|s| s.size as usize).sum::<usize>().max(ALLOWANCE * GROWTH);
    let mut budget = total / GROWTH;
    let mut chosen: Vec<(u32, Wanted)> = Vec::new();
    let mut sim = Sim::default();
    for (callee, mut list) in wanted.into_iter().enumerate() {
        let Some(s) = &summaries[callee] else { continue };
        let g = &m.funcs[callee];
        let everybody = !cg.escapes[callee];
        if list.len() == 1 && everybody && list[0].sites.len() as u32 == cg.ncalls[callee] {
            // Always the same: `args::run` does it without a copy.
            continue;
        }
        let loops = calls_through(ctx, g, s);
        let mut scored: Vec<(f32, Wanted)> = Vec::new();
        for w in list.drain(..).take(64) {
            let mut args = vec![Known::Nothing; g.nparams as usize];
            for &(p, k) in &w.key {
                args[p as usize] = match k {
                    KnownKey::Int(x) => Known::Int(x),
                    KnownKey::Addr(s, o) => Known::Addr(Sym(s), o),
                };
            }
            let r = sim.run(ctx, g, &s.rpo, &args, cost::HUGE);
            let saved = s.size.saturating_sub(r.cost) as f32;
            // A call through a pointer that becomes direct counts for each time it runs.
            let direct: f32 = (w.key.iter())
                .filter(|k| matches!(k.1, KnownKey::Addr(s, 0) if ctx.sym(Sym(s)).is_func()))
                .map(|k| loops.iter().find(|l| l.0 == k.0).map_or(0.0, |l| l.1 * 60.0))
                .sum();
            let worth = saved + direct;
            // A fifth of the function at least, or a hot indirect call.
            if saved >= s.size as f32 / 5.0 && saved >= 50.0 || direct >= 60.0 {
                scored.push((worth * w.heat / r.cost.max(1) as f32, w));
            }
        }
        scored.sort_by(|a, b| b.0.total_cmp(&a.0).then(a.1.first.cmp(&b.1.first)));
        for (_, w) in scored.into_iter().take(COPIES) {
            if s.size as usize > budget {
                break;
            }
            budget -= s.size as usize;
            chosen.push((callee as u32, w));
        }
    }
    if chosen.is_empty() {
        return false;
    }
    let mut names: Map<(u32, Key), Sym> = Map::default();
    let mut numbers: Map<u32, u32> = Map::default();
    let mut copies: Vec<(u32, Key)> = Vec::new();
    for (callee, w) in chosen {
        let old = m.ctx.sym(m.funcs[callee as usize].sym).clone();
        let n = numbers.entry(callee).or_insert(0);
        let mut name = m.ctx.bytes(old.name).to_vec();
        name.extend_from_slice(format!(".spec{n}").as_bytes());
        *n += 1;
        let name = m.ctx.str(&name);
        let SymKind::Func { sig, mut attrs, .. } = old.kind else { unreachable!() };
        // An address in the body is not an argument any more.
        let addresses = w.key.iter().any(|k| matches!(k.1, KnownKey::Addr(..)));
        if addresses {
            attrs = attrs.without(FnAttr::ARGMEMONLY);
        }
        let body = (m.funcs.len() + copies.len()) as u32;
        let sym = m.ctx.add_sym(Symbol {
            name,
            kind: SymKind::Func { sig, body: Some(body), attrs },
            linkage: Linkage::Internal,
            visibility: Visibility::Default,
            dso_local: true,
            unnamed_addr: true,
            used: false,
            comdat: 0,
            ..old
        });
        for &(f, call) in &w.sites {
            let f = &mut m.funcs[f as usize];
            if addresses {
                f.inst_mut(call).sub &= !(FnAttr::ARGMEMONLY.0 as u16);
            }
            let to = f.sym_addr(sym, 0);
            let at = f.inst(call).a as usize;
            f.extra[at] = to.0;
        }
        names.insert((callee, w.key.clone()), sym);
        copies.push((callee, w.key));
    }
    let mut fwd = Fwd::default();
    for (callee, key) in &copies {
        let g = &m.funcs[*callee as usize];
        let mut f = g.clone();
        let (old, new) = (g.sym, names[&(*callee, key.clone())]);
        f.sym = new;
        if let SymKind::Func { attrs, .. } = m.ctx.sym(new).kind {
            f.attrs = attrs;
        }
        let addresses = f.attrs != g.attrs;
        fwd.reset();
        for &(p, k) in key {
            let c = match k {
                KnownKey::Int(x) => f.iconst(f.ty(Val(p)), x),
                KnownKey::Addr(s, o) => f.sym_addr(Sym(s), o),
            };
            fwd.set(Val(p), c);
        }
        // A recursive call that passes the same things on stays in the copy.
        for n in 0..f.insts.len() as u32 {
            let v = Val(n);
            if !matches!(f.op(v), Op::Call | Op::Invoke) || f.block_of(v).is_none() || f.callee_sym(v) != Some(old) || f.inst(v).b < f.nparams {
                continue;
            }
            let same = key.iter().all(|&(p, k)| {
                let a = f.args(v)[p as usize];
                let i = f.inst(a);
                a == Val(p)
                    || match k {
                        KnownKey::Int(x) => i.op == Op::IConst && i.imm() == x,
                        KnownKey::Addr(s, o) => i.op == Op::SymAddr && i.a == s && i.sym_off() == o,
                    }
            });
            if same {
                if addresses {
                    f.inst_mut(v).sub &= !(FnAttr::ARGMEMONLY.0 as u16);
                }
                let to = f.sym_addr(new, 0);
                let at = f.inst(v).a as usize;
                f.extra[at] = to.0;
            }
        }
        fwd.apply(&mut f);
        m.funcs.push(f);
    }
    true
}

/// Parameters called as functions, and how many times per call.
fn calls_through(ctx: &Ctx, g: &Func, s: &Summary) -> Vec<(u32, f32)> {
    let mut out: Vec<(u32, f32)> = Vec::new();
    let cfg = Cfg::new(g);
    let q = Freq::new(ctx, g, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)));
    for &b in if s.rpo.is_empty() { &cfg.rpo } else { &s.rpo } {
        for v in g.block_insts(b) {
            if matches!(g.op(v), Op::Call | Op::Invoke) && g.op(g.callee(v)) == Op::Param {
                let p = g.inst(g.callee(v)).a;
                match out.iter_mut().find(|o| o.0 == p) {
                    Some(o) => o.1 += q.of(b),
                    None => out.push((p, q.of(b))),
                }
            }
        }
    }
    out
}
