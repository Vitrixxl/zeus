//! Test tool: `ipo [-pass]... a.ll b.ll... > out.ll`. Passes run in the order given, after linking.
use std::time::Instant;
use zeus_ipo::*;
use zeus_ir::*;

fn main() {
    let mut files = Vec::new();
    let mut passes = Vec::new();
    let mut opts = Options { threads: 1, ..Default::default() };
    let mut quiet = false;
    for a in std::env::args().skip(1) {
        match a.strip_prefix('-') {
            None => files.push(a),
            Some("whole") => opts.whole = true,
            Some("q") => quiet = true,
            Some(p) if p.starts_with("j") => opts.threads = p[1..].parse().unwrap(),
            Some(p) if p.starts_with("limit=") => opts.inline_limit = p[6..].parse().unwrap(),
            Some(p) => passes.push(p.to_string()),
        }
    }
    let time = std::env::var_os("TIME").is_some();
    let mut last = Instant::now();
    let mut lap = |what: &str| {
        if time {
            eprintln!("{what:12} {:8.2} ms", last.elapsed().as_secs_f64() * 1e3);
        }
        last = Instant::now();
    };
    let mods: Vec<Module> = (files.iter())
        .map(|f| {
            let text = std::fs::read(f).unwrap();
            zeus_ll::read(&text).unwrap_or_else(|e| {
                eprintln!("{f}: {e}");
                std::process::exit(3)
            })
        })
        .collect();
    lap("read");
    let mut m = link(mods, opts.threads, &|_| false).unwrap_or_else(|e| {
        eprintln!("link: {e}");
        std::process::exit(4)
    });
    lap("link");
    let count = |m: &Module| m.funcs.iter().map(|f| f.layout.iter().map(|&b| f.block_insts(b).count()).sum::<usize>()).sum::<usize>();
    for p in &passes {
        if time {
            eprintln!("{:12} {} functions, {} instructions", "", m.funcs.len(), count(&m));
            lap("");
        }
        match &p[..] {
            "internalize" => internalize(&mut m, |n| n == b"main" || n.windows(6).any(|w| w == b"__rust")),
            "dead" => _ = remove_dead(&mut m),
            "libc" => _ = libc::annotate(&mut m, opts.whole, opts.threads),
            "attrs" => _ = attrs::infer(&mut m, &opts),
            "globals" => _ = globals::run(&mut m, &opts),
            "constmerge" => _ = globals::merge_constants(&mut m, &opts),
            "args" => _ = args::run(&mut m, &opts),
            "compact" => for_each_func(&mut m, opts.threads, |ctx, f, _: &mut ()| compact(ctx, f)),
            "merge" => _ = merge::run(&mut m, &opts, true),
            "spec" => _ = spec::run(&mut m, &opts),
            "split" => _ = split::run(&mut m, &opts),
            "order" => order::run(&mut m, &opts),
            "heap" => for_each_func(&mut m, opts.threads, |ctx, f, _: &mut ()| _ = heap::run(ctx, f)),
            "instrument" => profile::instrument(&mut m, "zeus.prof"),
            "profile" => {
                let p = profile::Profile::read(&std::fs::read("zeus.prof").unwrap()).unwrap();
                let a = profile::apply(&mut m, &p);
                eprintln!("{a:?}");
            }
            "inline" => {
                let s = bottom_up(&mut m, &opts, |_, _, _: &mut ()| {});
                eprintln!("{s:?}");
            }
            "run" => {
                use zeus_opt::{Opt, Phase};
                let pass = |ctx: &Ctx, f: &mut Func, o: &mut Opt, phase| {
                    let check = |f: &Func, when: &str| {
                        if !time && let Err(e) = verify_func(ctx, f) {
                            eprintln!("{when} opt {phase:?}: {}: {e}", String::from_utf8_lossy(ctx.name(f.sym)));
                            if when == "before" {
                                std::process::exit(6);
                            }
                            eprintln!("{}", print_func(ctx, f));
                            std::process::exit(7);
                        }
                    };
                    check(f, "before");
                    // To hand a crash of a function pass over: the last file written is its input.
                    if let Ok(path) = std::env::var("DUMP") {
                        std::fs::write(path, print_func(ctx, f)).unwrap();
                    }
                    // To judge the module passes alone, with another optimizer after them.
                    if std::env::var_os("NOOPT").is_none() {
                        // `WATCH=prefix`: how these functions grow and shrink.
                        let watch = std::env::var("WATCH").is_ok_and(|w| ctx.name(f.sym).starts_with(w.as_bytes()));
                        let size = |f: &Func| f.layout.iter().map(|&b| f.block_insts(b).count()).sum::<usize>();
                        let before = if watch { (size(f), f.layout.len()) } else { (0, 0) };
                        o.run(ctx, f, phase);
                        if watch {
                            eprintln!("{phase:?}: {before:?} -> {:?} {}", (size(f), f.layout.len()), String::from_utf8_lossy(ctx.name(f.sym)));
                        }
                    }
                    check(f, "after");
                };
                let early = |ctx: &Ctx, f: &mut Func, o: &mut Opt| pass(ctx, f, o, Phase::Early);
                let main = |ctx: &Ctx, f: &mut Func, o: &mut Opt| pass(ctx, f, o, Phase::Main);
                let s = run(&mut m, &opts, &Pipelines { early: &early, simplify: &main, late: &main }).unwrap();
                eprintln!("{:?}", s.inline);
                if time {
                    let (all, inside) = s.times.iter().fold((0.0, 0.0), |(a, i), t| (a + t.1, i + t.2));
                    eprintln!("  all {all:.1} ms, of which function passes {inside:.1} ms (all threads)");
                    s.times.iter().for_each(|t| eprintln!("  {:32} {:8.2} ms, function passes {:8.2} ms", t.0, t.1, t.2));
                }
            }
            p => panic!("no pass {p}"),
        }
        lap(p);
        if !time && let Err(e) = verify(&m) {
            eprintln!("after {p}: {e}");
            std::process::exit(5);
        }
    }
    if !quiet {
        print!("{}", print(&m));
        lap("print");
    }
}
