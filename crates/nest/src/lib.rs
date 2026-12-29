//! Loop nests and vectorization. See `docs/notes/nest.md` for the public API.
pub mod cost;
pub mod dep;
pub mod emit;
pub mod facts;
pub mod leaf;
pub mod lift;
pub mod mem;
pub mod mesh;
pub mod narrow;
pub mod order;
pub mod peel;
pub mod poly;
pub mod sched;
pub mod search;
pub mod slp;
pub mod system;
pub mod version;
pub mod weave;

pub use version::{Changed, multiversion};

use cost::Cost;
use mem::Mem;
use poly::Polys;
use std::cell::OnceCell;
use zeus_ir::{Block, Cfg, Ctx, Dom, FPred, Feat, Fl, Freq, Func, Inst, Intrinsic, Loops, Op, Target, Val};

/// Prints what is done and why not, on the standard error. For work on this crate.
#[doc(hidden)]
pub static VERBOSE: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// Loops with an early exit are searched by vectors (`search.rs`) when they may go on for at least this many iterations, a number known
/// here. Real searches are short: done everywhere, that cost 4 % and a third more code in md4c, 2 % in lua-json and rs-markdown.
const LONG_SEARCH: u64 = 512;

/// Runs for each call of the function under which a loop gets no second version, nor is its nest turned around: cold and dead paths. Five
/// conditions are not enough, that is where the hot loop of lodepng is (13 % slower at 1/32).
const SELDOM: f32 = 1.0 / 2000.0;

/// Each loop that changes makes the graph of the function be found again. Instructions read for that in one function: this many, plus this
/// many times the function. The loops left over stay as they are. (Some 700 loops vectorized in one function.)
const MAX_REBUILT: usize = 30_000_000;
const MAX_CHANGES: usize = 200;

/// Scratch memory, reused from one function to the next.
#[derive(Default)]
pub struct Nest {
    polys: Polys,
}

pub fn features(ctx: &Ctx, f: &Func, target: &Target) -> Feat {
    target.feat | ctx.sym(f.sym).feat
}

impl Nest {
    /// Loop nests, loop vectorizer, then straight-line code. True if something changed.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, target: &Target) -> bool {
        self.loops(ctx, f, target) | self.slp(ctx, f, target)
    }
    pub fn slp(&mut self, ctx: &Ctx, f: &mut Func, target: &Target) -> bool {
        slp::run(ctx, f, features(ctx, f, target))
    }
    pub fn loops(&mut self, ctx: &Ctx, f: &mut Func, target: &Target) -> bool {
        let cost = Cost::new(features(ctx, f, target));
        let mut changed = false;
        // By header.
        let mut done: Vec<bool> = Vec::new();
        let mut left = MAX_REBUILT + MAX_CHANGES * f.insts.len();
        let mut first = true;
        // One nest at a time: the graph changes under our feet.
        loop {
            let cfg = Cfg::new(f);
            let dom = Dom::new(&cfg);
            let loops = Loops::new(&cfg, &dom);
            if loops.loops.is_empty() || loops.irreducible {
                return changed;
            }
            let g = Graph::new(cfg, dom, loops);
            if first {
                first = false;
                changed |= extremes(f, &g);
                if several_ways_in(f, &g).next().is_some() && one_way_in(f) {
                    changed = true;
                    first = true;
                    continue;
                }
                let headers = peel::wanted(ctx, f, &g, &mut self.polys);
                if !headers.is_empty() && peel::run(ctx, f, cost.feat, &headers, &mut self.polys) {
                    changed = true;
                    continue;
                }
            }
            let mut mem = Mem::default();
            let mut again = false;
            // Whole nests from the outside in, then what is left: innermost loops alone.
            let n = g.loops.loops.len() as u32;
            let mut holds = vec![false; n as usize];
            g.loops.loops.iter().filter(|x| x.parent != u32::MAX).for_each(|x| holds[x.parent as usize] = true);
            let holds = |l: u32| holds[l as usize];
            for l in (0..n).filter(|&l| holds(l)).chain((0..n).rev().filter(|&l| !holds(l))) {
                let lp = &g.loops.loops[l as usize];
                done.resize(f.blocks.len(), false);
                if std::mem::replace(&mut done[lp.header.ix()], true) {
                    continue;
                }
                if lift::hopeless(f, &lp.blocks) {
                    continue;
                }
                let blocks = f.blocks.len();
                let ok = if holds(l) { self.nest(ctx, f, &g, &mut mem, cost, l) } else { self.leaf(ctx, f, &g, &mut mem, cost, l) };
                if ok {
                    f.counts.clear();
                    // The loops it made are done.
                    done.truncate(blocks);
                    done.resize(f.blocks.len(), true);
                    changed = true;
                    again = true;
                    break;
                }
            }
            if !again || left < f.insts.len() {
                return changed;
            }
            left -= f.insts.len();
        }
    }

    fn leaf(&mut self, ctx: &Ctx, f: &mut Func, g: &Graph, mem: &mut Mem, cost: Cost, l: u32) -> bool {
        let exits = g.loops.loops[l as usize].blocks.iter().flat_map(|&b| g.cfg.succs(b)).filter(|&&s| !g.loops.contains(l, s)).count();
        let lifted = if exits > 1 { None } else { lift::lift(ctx, f, &g.cfg, &g.dom, &g.loops, g.leaving(f), &mut self.polys, l) };
        let Some(mut nest) = lifted else { return self.search(ctx, f, g, cost, l) };
        let Some(plan) = leaf::Leaf { ctx, f, polys: &self.polys, mem, cost, graph: Some(g) }.plan(&mut nest, 0) else { return false };
        let before = f.clone();
        match leaf::emit(ctx, f, &nest, &self.polys, cost.feat, &plan) {
            Ok(()) => true,
            Err(what) => undo(f, before, what),
        }
    }

    fn search(&mut self, ctx: &Ctx, f: &mut Func, g: &Graph, cost: Cost, l: u32) -> bool {
        let Some(nest) = lift::lift_search(ctx, f, &g.cfg, &g.dom, &g.loops, &mut self.polys, l) else {
            leaf::why("not lifted");
            return false;
        };
        if nest.loops[0].trip.exact.is_none_or(|n| n < LONG_SEARCH) {
            leaf::why("a search of unknown length");
            return false;
        }
        let Some(plan) = search::plan(ctx, f, &nest, &self.polys, cost) else {
            leaf::why("not a search that vectors can do");
            return false;
        };
        leaf::why(&format!("search by {} lanes: {:.2} instead of {}", plan.vf, plan.each, plan.scalar));
        let before = f.clone();
        match search::emit(ctx, f, &nest, &self.polys, cost, &plan) {
            Ok(()) => true,
            Err(what) => undo(f, before, what),
        }
    }

    fn nest(&mut self, ctx: &Ctx, f: &mut Func, g: &Graph, mem: &mut Mem, cost: Cost, l: u32) -> bool {
        let Some((nest, deps, moves, choice)) = plan_nest(ctx, f, g, &mut self.polys, mem, cost, l) else { return false };
        let Some((s, _)) = choice.best else { return false };
        if g.seldom(ctx, f, l) {
            leaf::why("nest: seldom runs");
            return false;
        }
        let before = f.clone();
        match weave::emit(ctx, f, &nest, &self.polys, &moves, &deps, cost, &s) {
            Ok(()) => true,
            Err(what) => undo(f, before, what),
        }
    }
}

type NestPlan = (lift::Nest, order::Deps, sched::Moves, sched::Choice);

/// What would be done of the nest under loop `l`.
fn plan_nest(ctx: &Ctx, f: &Func, g: &Graph, polys: &mut Polys, mem: &mut Mem, cost: Cost, l: u32) -> Option<NestPlan> {
    let Some(mut nest) = lift::lift(ctx, f, &g.cfg, &g.dom, &g.loops, g.leaving(f), polys, l) else {
        leaf::why("nest: not lifted");
        return None;
    };
    if !weave::ends_well(&nest) {
        leaf::why("nest: a value of the last iteration is used after it");
        return None;
    }
    let facts = facts::Facts::at(f, &g.cfg, &g.dom, polys, g.loops.loops[l as usize].header);
    let Some(deps) = order::Deps::new(ctx, f, &nest, polys, mem, &facts) else {
        leaf::why("nest: too many accesses");
        return None;
    };
    let calm = sched::calm(f, &nest, polys, cost, &deps);
    nest.settle(polys, &calm);
    let e = sched::Estimator::new(f, &nest, polys, cost, &deps);
    if std::env::var_os("ZEUS_NEST_DUMP").is_some() {
        eprintln!("{nest:?}");
    }
    let choice = sched::choose(&e, &deps, 0)?;
    let work = (nest.loops.len(), deps.refs.len(), e.spent.get(), deps.solved.get());
    leaf::why(&format!("nest: {} loops, {} accesses: {} nodes looked at, {} systems solved", work.0, work.1, work.2, work.3));
    let moves = e.moves;
    Some((nest, deps, moves, choice))
}

struct Graph {
    cfg: Cfg,
    dom: Dom,
    loops: Loops,
    leaving: OnceCell<Vec<(Val, Block)>>,
    freq: OnceCell<Freq>,
}

/// `if (x > most) most = x;` around a loop, when no NaN and no sign of a zero matter: the maximum it is. Only the comparison says so, as in LLVM: the
/// choice was a branch.
fn extremes(f: &mut Func, g: &Graph) -> bool {
    let mut changed = false;
    for lp in &g.loops.loops {
        let &[latch] = &lp.latches[..] else { continue };
        let phis: Vec<Val> = f.block_insts(lp.header).take_while(|&v| f.op(v) == Op::Phi).filter(|&v| f.ty(v).is_float()).collect();
        for p in phis {
            let Some(v) = f.phi_from(p, latch) else { continue };
            let s = *f.inst(v);
            if s.op != Op::Select || s.ty.is_vec() || s.vb() != p && s.vc() != p {
                continue;
            }
            let c = *f.inst(s.va());
            if c.op != Op::FCmp || !c.flags.has(Fl::NNAN | Fl::NSZ) {
                continue;
            }
            // Is the first one of the comparison taken when it is the smaller one?
            let less = match c.fpred() {
                FPred::Olt | FPred::Ole | FPred::Ult | FPred::Ule => true,
                FPred::Ogt | FPred::Oge | FPred::Ugt | FPred::Uge => false,
                _ => continue,
            };
            let first = match (s.vb(), s.vc()) {
                (a, b) if (a, b) == (c.va(), c.vb()) => true,
                (a, b) if (b, a) == (c.va(), c.vb()) => false,
                _ => continue,
            };
            let what = if less == first { Intrinsic::MinNum } else { Intrinsic::MaxNum };
            let args = f.add_extra_vals(&[c.va(), c.vb()]);
            *f.inst_mut(v) = Inst { sub: what as u16, flags: c.flags, ..Inst::new(Op::Intrin, s.ty, args, 2, 0) };
            let mut wanted = false;
            for &b in &f.layout {
                f.block_insts(b).for_each(|u| f.each_operand(u, |o| wanted |= o == s.va()));
            }
            if !wanted {
                f.remove(s.va());
            }
            changed = true;
        }
    }
    changed
}

impl Graph {
    fn new(cfg: Cfg, dom: Dom, loops: Loops) -> Graph {
        Graph { cfg, dom, loops, leaving: OnceCell::new(), freq: OnceCell::new() }
    }
    /// How often blocks run, if anybody asks.
    fn freq(&self, ctx: &Ctx, f: &Func) -> &Freq {
        self.freq.get_or_init(|| Freq::new(ctx, f, &self.cfg, &self.loops))
    }
    /// Is loop `l` on a path that is seldom taken? Then the plain version is enough: no code for what does not run.
    fn seldom(&self, ctx: &Ctx, f: &Func, l: u32) -> bool {
        let h = self.loops.loops[l as usize].header;
        let q = self.freq(ctx, f);
        let once: f32 = self.cfg.preds(h).iter().filter(|&&p| !self.loops.contains(l, p)).map(|&p| q.of(p)).sum();
        once < SELDOM * q.of(f.entry())
    }
    /// [`lift::leaving`], if a loop is ever looked at.
    fn leaving(&self, f: &Func) -> &[(Val, Block)] {
        self.leaving.get_or_init(|| lift::leaving(f, &self.cfg, &self.loops))
    }
}

/// Loops with one latch entered from several places, by header, and these places. (Folded guards leave such loops.)
fn several_ways_in<'a>(f: &'a Func, g: &'a Graph) -> impl Iterator<Item = (Block, Vec<Block>)> + 'a {
    g.loops.loops.iter().enumerate().filter(|(_, x)| g.cfg.preds(x.header).len() > 2 && x.latches.len() == 1).filter_map(|(l, x)| {
        let from: Vec<Block> = g.cfg.preds(x.header).iter().copied().filter(|&p| !g.loops.contains(l as u32, p)).collect();
        let plain = from.iter().enumerate().all(|(i, p)| !from[..i].contains(p) && matches!(f.op(f.term(*p)), Op::Br | Op::CondBr));
        (from.len() > 1 && plain).then_some((x.header, from))
    })
}

/// Gives those loops a block of their own before them, where all the ways in meet. True if there was one.
fn one_way_in(f: &mut Func) -> bool {
    let cfg = Cfg::new(f);
    let dom = Dom::new(&cfg);
    let loops = Loops::new(&cfg, &dom);
    let g = Graph::new(cfg, dom, loops);
    let found: Vec<(Block, Vec<Block>)> = several_ways_in(f, &g).collect();
    for (h, from) in &found {
        let b = f.add_block();
        let phis: Vec<Val> = f.block_insts(*h).take_while(|&v| f.op(v) == Op::Phi).collect();
        for v in phis {
            let (come, mut stay): (Vec<_>, Vec<_>) = f.phi_pairs(v).partition(|p| from.contains(&p.1));
            let one = if come.iter().all(|p| p.0 == come[0].0) {
                come[0].0
            } else {
                let i = f.phi(f.ty(v), &come);
                f.push(b, i)
            };
            stay.push((one, b));
            *f.inst_mut(v) = f.phi(f.ty(v), &stay);
        }
        f.push(b, Inst::br(*h));
        for &p in from {
            f.map_succs(f.term(p), |s| if s == *h { b } else { s });
        }
    }
    if !found.is_empty() {
        f.counts.clear();
    }
    !found.is_empty()
}

/// Something could not be written after all.
fn undo(f: &mut Func, before: Func, what: &str) -> bool {
    leaf::why(what);
    debug_assert!(false, "{what}");
    *f = before;
    false
}
