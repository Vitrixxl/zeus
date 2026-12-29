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
    let (bench, early, dump, flag_r, idle) = (flag("-b"), flag("-e"), flag("-d"), flag("-r"), flag("-z"));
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
    if flag_r {
        // For `perf`: the passes only, a few times over the cost of reading. `-z` too: without them, to subtract.
        let base = read();
        for _ in 0..3 {
            let mut o = Opt::default();
            for f in &base.funcs {
                let mut f = f.clone();
                if !idle {
                    o.run(&base.ctx, &mut f, Phase::Main);
                }
            }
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
