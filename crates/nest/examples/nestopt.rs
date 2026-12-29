//! Runs this crate alone on a .ll file: `nestopt [-v] [-t] [-slp] [-loops] [-mattr=+avx2,...] [-only=function] in.ll out.ll`
use std::time::Instant;
use zeus_ir::{Feat, Target};

fn main() {
    let (mut files, mut slp, mut loops, mut time, mut target, mut only) = (Vec::new(), true, true, false, Target::default(), None);
    let mut versions = false;
    for a in std::env::args().skip(1) {
        match a.as_str() {
            "-v" => zeus_nest::VERBOSE.store(true, std::sync::atomic::Ordering::Relaxed),
            "-slp" => loops = false,
            "-loops" => slp = false,
            "-t" => time = true,
            "-mv" => versions = true,
            "-v3" => target.feat = Feat::V3,
            _ if a.starts_with("-mattr=") => target.feat = Feat::NONE.parse(&a[7..]),
            _ if a.starts_with("-only=") => only = Some(a[6..].to_string()),
            _ => files.push(a),
        }
    }
    let text = std::fs::read(&files[0]).expect("input");
    let mut m = zeus_ll::read(&text).unwrap_or_else(|e| panic!("{}: {e}", files[0]));
    let mut n = zeus_nest::Nest::default();
    let start = Instant::now();
    if versions {
        let c = zeus_nest::multiversion(&mut m, &target);
        for &i in c.touched.iter() {
            check(&m.ctx, &m.funcs[i], "versions");
        }
        for i in c.new.clone() {
            check(&m.ctx, &m.funcs[i], "versions");
        }
        eprintln!("{} new functions", c.new.len());
    }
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
    if time {
        eprintln!("{:.1} ms", start.elapsed().as_secs_f64() * 1e3);
    }
    if let Some(out) = files.get(1) {
        std::fs::write(out, zeus_ir::print(&m)).expect("output");
    }
}

fn check(ctx: &zeus_ir::Ctx, f: &zeus_ir::Func, step: &str) {
    if let Err(e) = zeus_ir::verify_func(ctx, f) {
        eprintln!("{}", zeus_ir::print_func(ctx, f));
        panic!("after {step}, in {}: {e}", String::from_utf8_lossy(ctx.name(f.sym)));
    }
}
