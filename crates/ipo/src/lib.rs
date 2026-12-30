//! Everything that looks at more than one function. See `docs/notes/ipo.md`.
mod always;
pub mod args;
pub mod attrs;
mod bottom;
mod calls;
mod copy;
mod cost;
mod dead;
pub mod globals;
pub mod heap;
mod inline;
pub mod libc;
mod link;
pub mod merge;
pub mod order;
mod par;
pub mod profile;
pub mod spec;
pub mod split;
mod summary;
#[cfg(test)]
mod tests;

pub use always::inline_always;
pub use bottom::{InlineStats, bottom_up, inline_only};
pub use calls::{CallGraph, Site, refresh};
pub use copy::compact;
pub use dead::{drop_copies, remove_dead};
pub use link::{internalize, link};
pub use par::{for_each_func, map_funcs, threads};
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use zeus_ir::{Ctx, Func, Module, Sym};

/// What the module passes may do.
#[derive(Clone, Debug)]
pub struct Options {
    /// As in -O1, -O2, -O3.
    pub level: u8,
    pub threads: usize,
    /// The module is the whole program: nothing outside but shared libraries, which see no more of it than an executable shows.
    pub whole: bool,
    /// Cost a call may add to its caller, in fifths of an instruction (LLVM's -O3: 250).
    pub inline_limit: u32,
}

impl Default for Options {
    fn default() -> Options {
        Options { level: 3, threads: par::threads(), whole: false, inline_limit: 250 }
    }
}

/// A pipeline of function passes. `S` is their scratch.
pub type Pass<'a, S> = &'a (dyn Fn(&Ctx, &mut Func, &mut S) + Sync);

/// The function passes [`run`] calls at each stage.
pub struct Pipelines<'a, S> {
    /// On raw code from a front end: slots to values, cleanup.
    pub early: Pass<'a, S>,
    /// After each round of inlining into the function: everything scalar.
    pub simplify: Pass<'a, S>,
    /// Once no function changes any more because of another: loops.
    pub late: Pass<'a, S>,
}

/// What [`run`] did, and the milliseconds of each step: (step, elapsed, spent in the function passes, all threads together).
#[derive(Default, Debug, Clone)]
pub struct Stats {
    pub inline: InlineStats,
    pub times: Vec<(&'static str, f64, f64)>,
}

/// The whole middle end over a module that is linked and internalized.
pub fn run<S: Default>(m: &mut Module, opts: &Options, p: &Pipelines<S>) -> Result<Stats, String> {
    let mut stats = Stats::default();
    let mut last = std::time::Instant::now();
    let inside = AtomicU64::new(0);
    let timed = |pass: Pass<S>, ctx: &Ctx, f: &mut Func, s: &mut S| {
        let start = std::time::Instant::now();
        pass(ctx, f, s);
        inside.fetch_add(start.elapsed().as_nanos() as u64, Relaxed);
    };
    let mut step = |what| {
        stats.times.push((what, last.elapsed().as_secs_f64() * 1e3, inside.swap(0, Relaxed) as f64 / 1e6));
        last = std::time::Instant::now();
    };
    remove_dead(m);
    libc::annotate(m, opts.whole, opts.threads);
    step("prepare");
    for_each_func(m, opts.threads, |ctx, f, s: &mut S| timed(p.early, ctx, f, s));
    step("early");
    globals::merge_constants(m, opts);
    if merge::run(m, opts, false) {
        remove_dead(m);
    }
    step("merge");
    // Gives the functions whose code changed, by symbol; the graph is up to date in any case.
    let between = |m: &mut Module, cg: &mut CallGraph| -> Vec<Sym> {
        attrs::infer_with(m, opts, cg);
        let mut touched = map_funcs(m, opts.threads, |_, f, _: &mut ()| attrs::cut_dead_ends(f));
        let a = globals::run_with(m, opts, &mut touched) | touched.contains(&true);
        if a {
            cg.update(m, opts.threads, &touched);
        }
        let b = args::run_with(m, opts, cg, &mut touched);
        let changed = m.funcs.iter().zip(touched).filter(|t| t.1).map(|t| t.0.sym).collect();
        if a | b {
            remove_dead(m);
            *cg = CallGraph::new(m, opts.threads);
        }
        changed
    };
    let mut cg = CallGraph::new(m, opts.threads);
    between(m, &mut cg);
    step("attributes, globals, arguments");
    if opts.level > 1 {
        if spec::run_with(m, opts, &cg) {
            cg = CallGraph::new(m, opts.threads);
        }
        if split::run_with(m, opts, &cg) {
            cg = CallGraph::new(m, opts.threads);
        }
        step("specialize, split");
    }
    let (inline, calls) = bottom::bottom_up_with(m, opts, &cg, |ctx, f, s: &mut S| {
        timed(p.simplify, ctx, f, s);
        // What was only copied into a block that goes away is not read any more: a second time.
        for _ in 0..2 {
            if !heap::run(ctx, f) {
                break;
            }
            timed(p.simplify, ctx, f, s);
        }
    });
    stats.inline = inline;
    remove_dead(m);
    step("inline and simplify");
    // Bodies are smaller now, and hide less from each other.
    cg = CallGraph::new(m, opts.threads);
    let changed: zeus_ir::util::Set<Sym> = between(m, &mut cg).into_iter().collect();
    for_each_func(m, opts.threads, |ctx, f, s: &mut S| {
        if changed.contains(&f.sym) {
            timed(p.simplify, ctx, f, s);
        }
    });
    step("second round");
    for_each_func(m, opts.threads, |ctx, f, s: &mut S| timed(p.late, ctx, f, s));
    step("late");
    if merge::run(m, opts, true) {
        remove_dead(m);
    }
    order::run_with(m, &calls);
    step("order");
    Ok(stats)
}
