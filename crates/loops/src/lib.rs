//! Loop analysis and optimizations. API: `docs/notes/loops.md`.
mod ahead;
mod an;
mod brute;
mod carry;
mod copy;
mod expand;
mod expr;
mod fork;
pub mod form;
mod guards;
mod idiom;
mod indvars;
mod licm;
mod lsr;
mod range;
mod rotate;
pub mod scev;
mod ssa;
mod still;
mod unroll;
mod unswitch;
mod web;

pub use an::{Analyses, Cx, NO_LOOP};
pub use expand::{available, set_phi_from};
pub use range::Range;
pub use scev::{Access, Base, Ek, Ex, Exit, Nw, Scev, Trip};

use zeus_ir::{Ctx, Func, Target};
use zeus_opt::fwd::Fwd;

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Phase {
    /// Before a function goes into its callers: only loops of a few turns, unrolled.
    Tiny,
    /// Before the loop nests and the vectorizers.
    Canon,
    /// After them.
    Unroll,
    /// Last, before instruction selection.
    Final,
}

/// The loop passes, with the memory they reuse from one function to the next.
#[derive(Default)]
pub struct LoopOpt {
    an: Analyses,
    se: Scev,
    fwd: Fwd,
    copier: copy::Copier,
    licm: licm::Licm,
    idiom: idiom::Idiom,
    alias: zeus_opt::alias::Alias,
    /// A loop that read a table of pointers was unrolled whole.
    tables: bool,
    uses: Vec<u32>,
    stack: Vec<zeus_ir::Val>,
    /// Passes left to run, to find the one that breaks something. `None`: all.
    pub fuel: Option<u32>,
    /// Time spent in each pass, when asked for.
    pub times: Option<Vec<(&'static str, std::time::Duration)>>,
}

impl LoopOpt {
    fn go(&mut self) -> bool {
        match &mut self.fuel {
            None => true,
            Some(0) => false,
            Some(n) => {
                *n -= 1;
                true
            }
        }
    }
    /// Runs a pass, which must tell if it changed anything.
    fn timed(&mut self, name: &'static str, run: impl FnOnce(&mut LoopOpt) -> bool) -> bool {
        if self.times.is_none() {
            let r = run(self);
            if r {
                self.se.invalidate();
            }
            return r;
        }
        let t = std::time::Instant::now();
        let r = run(self);
        if r {
            self.se.invalidate();
        }
        let d = t.elapsed();
        let list = self.times.get_or_insert_default();
        match list.iter_mut().find(|x| x.0 == name) {
            Some(x) => x.1 += d,
            None => list.push((name, d)),
        }
        r
    }
    /// True if the function changed.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, target: &Target, phase: Phase) -> bool {
        if f.layout.len() < 2 {
            return false;
        }
        self.se.invalidate();
        let mut an = std::mem::take(&mut self.an);
        let c = an.find_loops(f)
            && match phase {
                Phase::Tiny => self.tiny(ctx, f, &mut an),
                Phase::Canon => self.canon(ctx, f, &mut an, target),
                Phase::Unroll => self.unroll(ctx, f, &mut an),
                Phase::Final => self.last(ctx, f, &mut an),
            };
        self.an = an;
        c
    }
    fn canon(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses, target: &Target) -> bool {
        let mut c = self.timed("form", |_| form::run(f, an));
        if self.go() && self.timed("rotate", |s| rotate::run(ctx, f, an, &mut s.copier, &mut s.fwd)) {
            c = true;
            self.timed("guards", |_| fold_guards(f, an));
            self.timed("form", |_| form::run(f, an));
        }
        c |= self.go() && self.timed("still", |s| still::run(ctx, f, an, &mut s.fwd));
        c |= self.go() && self.timed("positive", |_| still::positive(f, an));
        c |= self.go() && self.timed("licm", |s| s.licm.run(ctx, f, an, &mut s.fwd));
        let mut split = false;
        for _ in 0..3 {
            if !self.go() || !self.timed("unswitch", |s| unswitch::run(ctx, f, an, &mut s.copier, &mut s.fwd)) {
                break;
            }
            split = true;
            self.timed("form", |_| form::run(f, an));
        }
        // What a test in the loop kept there now runs at each turn: it can go out too.
        if split {
            c = true;
            self.timed("licm", |s| s.licm.run(ctx, f, an, &mut s.fwd));
        }
        c |= self.go() && self.timed("indvars", |s| indvars::run(ctx, f, an, &mut s.se, &mut s.fwd));
        c |= self.go() && self.timed("web", |s| web::run(ctx, f, an, &mut s.se, &mut s.fwd));
        if self.go() && self.timed("idiom", |s| s.idiom.run(ctx, f, an, &mut s.se, target)) {
            c = true;
            // The loops it emptied go.
            self.timed("indvars", |s| indvars::run(ctx, f, an, &mut s.se, &mut s.fwd));
        }
        self.tables = false;
        c |= self.small_loops(ctx, f, an, unroll::Limits::EARLY);
        if self.tables {
            self.hoist(ctx, f, an);
        }
        // The loops around may have become short in turn.
        if self.go() && self.timed("nested", |s| s.nested(ctx, f, an)) {
            self.small_loops(ctx, f, an, unroll::Limits::EARLY);
            c = true;
        }
        if self.go() && self.timed("split", |s| fork::split_checks(ctx, f, an, &mut s.se, &mut s.copier, &mut s.fwd)) {
            c = true;
            self.timed("form", |_| form::run(f, an));
        }
        c
    }
    /// After loops were unrolled whole: what each turn read at a place of its own no longer moves in the loops around, as `m[0]`, `m[1]`...
    /// of `m[k][j]`.
    fn hoist(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses) {
        if !an.loops.loops.is_empty() && self.go() {
            self.timed("licm", |s| s.licm.run(ctx, f, an, &mut s.fwd));
        }
    }
    /// Loops of a few turns known in advance: gone before anybody weighs the function.
    fn tiny(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses) -> bool {
        let short = |l| zeus_ir::constant_trips(f, &an.loops, l).is_some_and(|t| t.0 <= unroll::CALLER_TURNS);
        if !(0..an.loops.loops.len() as u32).any(short) {
            return false;
        }
        let c = self.timed("form", |_| form::run(f, an));
        let mut c = self.small_loops(ctx, f, an, unroll::Limits::TINY) | c;
        if self.go() && self.timed("callers", |s| unroll::callers(ctx, f, an, &mut s.se, &mut s.copier, &mut s.fwd)) {
            c = true;
            self.timed("form", |_| form::run(f, an));
        }
        c
    }
    /// Short loops around loops whose count depends on them: both go.
    fn nested(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses) -> bool {
        let chosen = unroll::nested(ctx, f, an, &mut self.se, &mut self.copier, &mut self.fwd);
        if chosen.is_empty() {
            return false;
        }
        form::run(f, an);
        self.se.invalidate();
        unroll::small(ctx, f, an, &mut self.se, &mut self.copier, &mut self.fwd, unroll::Limits::EARLY, &chosen, &mut false);
        form::run(f, an);
        true
    }
    /// Full unrolling and peeling, from the inside out.
    fn small_loops(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses, lim: unroll::Limits) -> bool {
        let mut c = false;
        for _ in 0..3 {
            if !self.go() || !self.timed("small", |s| unroll::small(ctx, f, an, &mut s.se, &mut s.copier, &mut s.fwd, lim, &[], &mut s.tables)) {
                break;
            }
            c = true;
            self.timed("form", |_| form::run(f, an));
        }
        c
    }
    fn last(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses) -> bool {
        let mut c = self.timed("form", |_| form::run(f, an));
        if self.go() && self.timed("lsr", |s| lsr::run(ctx, f, an, &mut s.se, &mut s.fwd)) {
            c = true;
            self.timed("dce", |s| zeus_opt::dce::dce(ctx, f, &mut s.uses, &mut s.stack));
            self.timed("offsets", |s| lsr::fold_offsets(f, an, &s.uses, &mut s.fwd));
        }
        c |= self.go() && self.timed("steps", |_| lsr::after_step(ctx, f, an));
        c | (self.go() && self.timed("ahead", |s| ahead::run(f, an, &mut s.fwd)))
    }
    fn unroll(&mut self, ctx: &Ctx, f: &mut Func, an: &mut Analyses) -> bool {
        let mut c = self.timed("form", |_| form::run(f, an));
        if self.go() && self.timed("rotate", |s| rotate::run(ctx, f, an, &mut s.copier, &mut s.fwd)) {
            c = true;
            self.timed("form", |_| form::run(f, an));
        }
        if self.small_loops(ctx, f, an, unroll::Limits::LATE) {
            c = true;
            self.hoist(ctx, f, an);
        }
        c |= self.go() && self.timed("carry", |s| carry::run(ctx, f, an, &mut s.se, &mut s.alias, &mut s.fwd));
        if self.go() && self.timed("runtime", |s| unroll::runtime(ctx, f, an, &mut s.se, &mut s.copier, &mut s.fwd)) {
            c = true;
            self.timed("form", |_| form::run(f, an));
        }
        c |= self.go() && self.timed("ahead", |s| ahead::run(f, an, &mut s.fwd));
        c
    }
}

/// Branches a dominating one decides, and the blocks they led to.
fn fold_guards(f: &mut Func, an: &mut Analyses) -> bool {
    let c = guards::run(f, an) && unswitch::fold_branches(f);
    if c {
        an.update(f);
        if form::drop_unreachable(f, an) {
            an.update(f);
        }
    }
    c
}
