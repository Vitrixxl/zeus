//! `loopopt in.ll [-opt | -canon | -unroll | -final]... [-real] [-time] [-fuel=N] [-only=name] [-trips] [-quiet] [-noverify]`: runs these steps on each
//! function in the order given, checks it after each one, prints the module. `-opt` is the scalar optimizer, `-real` the order of the
//! compiler. Without a step: only reads and prints.
use zeus_ir::{Target, print, print_func, verify_func};
use zeus_loops::{Analyses, Cx, LoopOpt, Phase, Scev};
use zeus_opt::{Opt, bind_pending};

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let file = args.iter().find(|a| !a.starts_with('-')).expect("a .ll file");
    let has = |n: &str| args.iter().any(|a| a == n);
    let val = |n: &str| args.iter().find_map(|a| a.strip_prefix(n));
    let mut m = zeus_ll::read(&std::fs::read(file).unwrap()).unwrap_or_else(|e| {
        eprintln!("{e}");
        std::process::exit(3)
    });
    let target = Target { feat: zeus_ir::Feat::native(), ..Default::default() };
    let steps: Vec<&str> = if has("-real") {
        vec!["-opt", "-canon", "-opt", "-unroll", "-opt", "-final"]
    } else {
        args.iter().map(|a| &a[..]).filter(|a| ["-opt", "-canon", "-unroll", "-final"].contains(a)).collect()
    };
    let mut l = LoopOpt::default();
    let mut o = Opt::default();
    l.fuel = val("-fuel=").map(|n| n.parse().unwrap());
    l.times = has("-time").then(Vec::new);
    let mut spent = vec![std::time::Duration::ZERO; steps.len()];
    for f in &mut m.funcs {
        let name = String::from_utf8_lossy(m.ctx.name(f.sym)).into_owned();
        if val("-only=").is_some_and(|o| o != name) {
            continue;
        }
        if has("-trips") {
            let an = Analyses::new(f);
            let cx = Cx { ctx: &m.ctx, f, an: &an };
            let mut se = Scev::default();
            se.reset(f);
            for l in 0..an.loops.loops.len() as u32 {
                let t = se.trip(cx, l).clone();
                eprintln!("{name}: loop b{}: {:?} max {:?}", an.header(l).0, t.exact.map(|e| se.show(e)), t.max);
                for x in &t.exits {
                    eprintln!("    b{} to b{}: always {}, {:?}", x.from.0, x.to.0, x.always, x.count.map(|e| se.show(e)));
                }
            }
        }
        for (n, &step) in steps.iter().enumerate() {
            let t = std::time::Instant::now();
            match step {
                "-canon" => drop(l.run(&m.ctx, f, &target, Phase::Canon)),
                "-unroll" => drop(l.run(&m.ctx, f, &target, Phase::Unroll)),
                "-final" => drop(l.run(&m.ctx, f, &target, Phase::Final)),
                // This phase makes no table: nothing is pending.
                _ => {
                    o.run(&m.ctx, f, zeus_opt::Phase::Main);
                    bind_pending(f, &[]);
                }
            }
            spent[n] += t.elapsed();
            if !has("-noverify")
                && let Err(e) = verify_func(&m.ctx, f)
            {
                eprintln!("{name}: after step {n} {step}: {e}\n{}", print_func(&m.ctx, f));
                std::process::exit(1);
            }
        }
    }
    if has("-time") {
        for (s, t) in steps.iter().zip(&spent) {
            eprintln!("{s} {t:?}");
        }
        for (n, d) in l.times.iter().flatten() {
            eprintln!("  {n:10} {d:?}");
        }
    }
    if !has("-quiet") {
        print!("{}", print(&m));
    }
}
