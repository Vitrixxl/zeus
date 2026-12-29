//! `opt in.{ll,bc} [out.ll]`: runs the passes on each function, verifies, prints. `-b`: only measures.
//! `-n N`: stops after N functions. `-e`: only the early phase. `-f NAME`: only that function.
use std::time::Instant;
use zeus_opt::{Opt, Phase};

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    let mut flag = |n: &str| {
        let at = args.iter().position(|a| a == n);
        at.map(|i| args.remove(i)).is_some()
    };
    let (bench, early, dump, flag_r, idle, per_func) = (flag("-b"), flag("-e"), flag("-d"), flag("-r"), flag("-z"), flag("-t"));
    let mut value = |n: &str| {
        let i = args.iter().position(|a| a == n)?;
        args.remove(i);
        Some(args.remove(i))
    };
    let most = value("-n").map_or(usize::MAX, |n| n.parse().unwrap());
    let only = value("-f");
    let budget: Option<u64> = value("-p").map(|n| n.parse().unwrap());
    let data = std::fs::read(&args[0]).unwrap();
    let read = || {
        let r = if zeus_bc::is_bitcode(&data) { zeus_bc::read(&data) } else { zeus_ll::read(&data) };
        r.unwrap_or_else(|e| {
            eprintln!("{}: {e}", args[0]);
            std::process::exit(2);
        })
    };
    if per_func {
        // Where the time goes: the slowest functions, best of 5.
        let base = read();
        let mut o = Opt::default();
        let mut all: Vec<(f64, usize, String)> = Vec::new();
        for f in &base.funcs {
            let n: usize = f.layout.iter().map(|&b| f.block_insts(b).count()).sum();
            let mut best = f64::MAX;
            for _ in 0..5 {
                let mut f = f.clone();
                let t = Instant::now();
                o.run(&base.ctx, &mut f, Phase::Main);
                best = best.min(t.elapsed().as_secs_f64());
            }
            all.push((best, n, String::from_utf8_lossy(base.ctx.name(f.sym)).into_owned()));
        }
        let (t, n) = all.iter().fold((0.0, 0), |a, x| (a.0 + x.0, a.1 + x.1));
        println!("{:.1} ms, {n} instructions, {:.0} ns each", t * 1e3, t * 1e9 / n as f64);
        all.sort_by(|a, b| b.0.total_cmp(&a.0));
        for (t, n, name) in all.iter().take(25) {
            println!("{:8.0} us {n:7} instructions {:6.0} ns each  {name}", t * 1e6, t * 1e9 / *n as f64);
        }
        return;
    }
    if flag_r {
        // For `perf`: the passes only, a few times over the cost of reading. `-z` too: without them, to subtract.
        let base = read();
        let mut o = Opt::default();
        o.timing = only.is_some();
        for _ in 0..if only.is_some() { 60 } else { 3 } {
            for f in &base.funcs {
                if only.as_ref().is_some_and(|o| o.as_bytes() != base.ctx.name(f.sym)) {
                    continue;
                }
                let mut f = f.clone();
                if !idle {
                    // With `-p N`: only the first N steps, to know what each one costs.
                    o.budget = budget;
                    o.run(&base.ctx, &mut f, Phase::Main);
                }
            }
        }
        for (n, t) in &o.times {
            println!("{:8.2} ms  {n}", t * 1e3 / 60.0);
        }
        return;
    }
    if bench {
        let mut best = f64::MAX;
        for _ in 0..8 {
            let mut m = read();
            let mut o = Opt::default();
            let t = Instant::now();
            for f in &mut m.funcs {
                o.run(&m.ctx, f, if early { Phase::Early } else { Phase::Main });
            }
            best = best.min(t.elapsed().as_secs_f64());
        }
        println!("{:.1} ms", best * 1e3);
        let mut m = read();
        let mut o = Opt::default();
        o.timing = true;
        for f in &mut m.funcs {
            o.run(&m.ctx, f, if early { Phase::Early } else { Phase::Main });
        }
        for (n, t) in &o.times {
            println!("{:8.2} ms  {n}", t * 1e3);
        }
        let n: usize = m.funcs.iter().map(|f| f.layout.iter().map(|&b| f.block_insts(b).count()).sum::<usize>()).sum();
        println!("{n} instructions left");
        let mut m = read();
        let mut by: Vec<(u64, u64, u64)> = Vec::new();
        for f in &mut m.funcs {
            o.log();
            o.run(&m.ctx, f, if early { Phase::Early } else { Phase::Main });
            for (k, (c, n)) in o.log().into_iter().enumerate() {
                if by.len() <= k {
                    by.push((0, 0, 0));
                }
                by[k].0 += 1;
                by[k].1 += c as u64;
                by[k].2 += n as u64;
            }
        }
        for (k, (a, c, n)) in by.iter().enumerate() {
            println!("walk {k}: {a} functions, {n} instructions, {c} changes");
        }
        return;
    }
    let mut m = read();
    zeus_opt::libc::infer(&mut m.ctx);
    let mut o = Opt::default();
    for k in 0..m.funcs.len().min(most) {
        let name = String::from_utf8_lossy(m.ctx.name(m.funcs[k].sym)).into_owned();
        if only.as_ref().is_some_and(|o| *o != name) {
            continue;
        }
        if k + 1 == most {
            eprintln!("last function: {name}");
        }
        let phases: &[Phase] = if early { &[Phase::Early] } else { &[Phase::Early, Phase::Main, Phase::Late] };
        for &p in phases {
            let f = &mut m.funcs[k];
            o.trace = dump;
            if p == phases[0] {
                o.budget = budget;
                o.report = true;
            }
            if dump {
                eprintln!("before {p:?}\n{}", zeus_ir::print_func(&m.ctx, f));
            }
            let t = o.run(&m.ctx, f, p);
            if let Err(e) = zeus_ir::verify_func(&m.ctx, f) {
                eprintln!("{name} after {p:?}: {e}\n{}", zeus_ir::print_func(&m.ctx, f));
                std::process::exit(3);
            }
            zeus_opt::add_pending(&mut m, k, t);
        }
    }
    let s = zeus_ir::print(&m);
    if args.len() > 1 { std::fs::write(&args[1], s).unwrap() } else { print!("{s}") }
}
