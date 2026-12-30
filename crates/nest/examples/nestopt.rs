//! This crate inside of Zeus's own pipeline, up to text that `llc` can take over: errors of the code generator stay out of the way.
//!
//! `nestopt [options] in.{bc,ll} out.ll`
//! -before, -after: only what runs before this crate, or after it. -alone: the input is ready, run nothing else. -none: everything but this crate. -v: say why. -t: time spent here.
//! -v3, -mattr=+avx2,...: target. -mv: second versions for AVX2. -slp, -loops: only that part. -only=name: one function.
use std::time::Instant;
use zeus_ir::{Ctx, Feat, Func, Module, Target};
use zeus_loops::{LoopOpt, Phase as L};
use zeus_opt::{Opt, Phase as O};

#[derive(Default)]
struct S {
    opt: Opt,
    loops: LoopOpt,
}

fn main() {
    let (mut files, mut slp, mut loops, mut time, mut target, mut only) = (Vec::new(), true, true, false, Target::default(), None);
    let (mut versions, mut alone, mut none, mut only_before, mut only_after) = (false, false, false, false, false);
    for a in std::env::args().skip(1) {
        match a.as_str() {
            "-v" => zeus_nest::VERBOSE.store(true, std::sync::atomic::Ordering::Relaxed),
            "-slp" => loops = false,
            "-loops" => slp = false,
            "-t" => {
                time = true;
                QUICK.store(true, std::sync::atomic::Ordering::Relaxed);
            }
            "-mv" => versions = true,
            "-alone" => alone = true,
            "-none" => none = true,
            "-before" => only_before = true,
            "-after" => only_after = true,
            "-v1" => target.feat = Feat::NONE,
            "-v2" => target.feat = Feat::V2,
            "-v3" => target.feat = Feat::V3,
            _ if a.starts_with("-mattr=") => target.feat = Feat::NONE.parse(&a[7..]),
            _ if a.starts_with("-only=") => only = Some(a[6..].to_string()),
            _ => files.push(a),
        }
    }
    let data = std::fs::read(&files[0]).expect("input");
    let mut m = if zeus_bc::is_bitcode(&data) { zeus_bc::read(&data) } else { zeus_ll::read(&data) }.unwrap_or_else(|e| panic!("{}: {e}", files[0]));
    none |= only_after;
    if !alone && !only_after {
        before(&mut m, &target);
    }
    if only_before {
        std::fs::write(&files[1], zeus_ir::print(&m)).expect("output");
        return;
    }
    let start = Instant::now();
    if !none {
        if versions {
            let c = zeus_nest::multiversion(&mut m, &target);
            for i in c.touched.iter().copied().chain(c.new.clone()) {
                check(&m.ctx, &m.funcs[i], "versions");
            }
            eprintln!("{} new functions", c.new.len());
        }
        let mut n = zeus_nest::Nest::default();
        for f in &mut m.funcs {
            let name = String::from_utf8_lossy(m.ctx.name(f.sym)).into_owned();
            if only.as_ref().is_some_and(|o| *o != name) {
                continue;
            }
            if zeus_nest::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
                eprintln!("{name}");
            }
            if loops {
                n.loops(&m.ctx, f, &target);
                check(&m.ctx, f, "loops");
            }
            if slp {
                n.slp(&m.ctx, f, &target);
                check(&m.ctx, f, "slp");
            }
        }
    }
    if time {
        eprintln!("{:.1} ms", start.elapsed().as_secs_f64() * 1e3);
    }
    if !alone {
        after(&mut m, &target);
    }
    if let Some(out) = files.get(1) {
        std::fs::write(out, zeus_ir::print(&m)).expect("output");
    }
}

/// As the driver does.
fn before(m: &mut Module, target: &Target) {
    zeus_ipo::internalize(m, &|_: &[u8]| true);
    let o = zeus_ipo::Options { level: 3, threads: 1, ..Default::default() };
    let early = |ctx: &Ctx, f: &mut Func, s: &mut S| drop(s.opt.run(ctx, f, O::Early));
    let simplify = |ctx: &Ctx, f: &mut Func, s: &mut S| drop(s.opt.run(ctx, f, O::Main));
    let late = |ctx: &Ctx, f: &mut Func, s: &mut S| {
        s.loops.run(ctx, f, target, L::Canon);
        s.opt.run(ctx, f, O::Main);
    };
    zeus_ipo::run(m, &o, &zeus_ipo::Pipelines { early: &early, simplify: &simplify, late: &late }).expect("before nest");
}
fn after(m: &mut Module, target: &Target) {
    let mut s = S::default();
    for i in 0..m.funcs.len() {
        let f = &mut m.funcs[i];
        s.opt.run(&m.ctx, f, O::Main);
        s.loops.run(&m.ctx, f, target, L::Unroll);
        let tables = s.opt.run(&m.ctx, f, O::Late);
        zeus_opt::add_pending(m, i, tables);
        check(&m.ctx, &m.funcs[i], "what follows");
    }
}

/// Timing: no verification.
static QUICK: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

fn check(ctx: &Ctx, f: &Func, step: &str) {
    if QUICK.load(std::sync::atomic::Ordering::Relaxed) {
        return;
    }
    if let Err(e) = zeus_ir::verify_func(ctx, f) {
        eprintln!("{}", zeus_ir::print_func(ctx, f));
        panic!("after {step}, in {}: {e}", String::from_utf8_lossy(ctx.name(f.sym)));
    }
}
