//! `loopopt in.ll [-canon] [-unroll] [-final] [-opt] [-time] [-fuel=N] [-only=name] [-trips]`: runs passes on a module, checks it,
//! prints it. Without a pass: only reads and prints.
use zeus_ir::{Target, print, verify_func};
use zeus_loops::{Analyses, Cx, LoopOpt, Phase, Scev};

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
    let mut l = LoopOpt::default();
    l.fuel = val("-fuel=").map(|n| n.parse().unwrap());
    l.times = has("-time").then(Vec::new);
    let mut spent = [std::time::Duration::ZERO; 4];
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
            }
        }
        for (i, (flag, p)) in [("-canon", Phase::Canon), ("-unroll", Phase::Unroll), ("-final", Phase::Final)].into_iter().enumerate() {
            if has(flag) {
                let t = std::time::Instant::now();
                l.run(&m.ctx, f, &target, p);
                spent[i] += t.elapsed();
                if let Err(e) = verify_func(&m.ctx, f) {
                    eprintln!("{name}: after {flag}: {e}\n{}", zeus_ir::print_func(&m.ctx, f));
                    std::process::exit(1);
                }
            }
        }
    }
    if has("-time") {
        eprintln!("canon {:?}, unroll {:?}, final {:?}", spent[0], spent[1], spent[2]);
        for (n, d) in l.times.iter().flatten() {
            eprintln!("  {n:10} {d:?}");
        }
    }
    if !has("-quiet") {
        print!("{}", print(&m));
    }
}
