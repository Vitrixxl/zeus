//! zeus-fuzz: random programs, compiled by clang -O0 and by Zeus at each level, must print the same thing.
use runner::build::{self, Config, Kind};
use runner::proc::{Outcome, Run};
use runner::{hash_file, irgen};
use std::collections::BTreeMap;
use std::ffi::OsString;
use std::path::{Path, PathBuf};
use std::sync::Mutex;
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

const HELP: &str = "\
usage: zeus-fuzz [run] [options]      look for failures
  --time SECONDS     default 60
  --jobs N           default: half of the cores
  --gen G,G          csmith yarpgen ir stress (default: all; stress only looks for crashes of the compiler)
  --config C,C       default: every level, two with --verify (names of zeus-bench, or label=command {in} {out})
  --seed N           first seed (default: from the clock)
  --out DIR          default tests/fuzz
  --no-reduce        keep failures whole
  --max N            stop after N different failures (default 40)
zeus-fuzz one GEN SEED [--config C]   replay one program
zeus-fuzz gen ir SEED                 print one generated module
zeus-fuzz reduce FILE [--config C] [--time SECONDS]   shrink a failing .ll or .bc, result next to it (.min.ll; .func.ll = only the function at fault)
zeus-fuzz test FILE                   exit 0 if FILE still fails as $FUZZ_KIND says (used by llvm-reduce)";

#[derive(Clone, Debug, PartialEq)]
enum Bad {
    Refused(String),
    Crash(String),
    Link(String),
    Wrong(String),
}

struct Tools {
    /// Where csmith, yarpgen and csmith's headers are.
    bin: PathBuf,
    include: PathBuf,
    lld: bool,
}

fn tools() -> Tools {
    let t = runner::root().join("outils/fuzz");
    let lld = Run::new(["ld.lld", "--version"]).go().code == 0;
    Tools { bin: t.join("bin"), include: t.join("include"), lld }
}

fn first(s: &str) -> String {
    s.lines().find(|l| !l.trim().is_empty()).unwrap_or("").chars().take(300).collect()
}

fn shape(s: &str) -> String {
    let mut out = String::new();
    for w in s.split(' ') {
        let w = if w.starts_with('/') { "FILE" } else { w };
        for c in w.chars() {
            let c = if c.is_ascii_digit() { '#' } else { c };
            if c != '#' || !out.ends_with('#') {
                out.push(c);
            }
        }
        out.push(' ');
    }
    out.trim_end().chars().take(160).collect()
}

/// Links the object, with the rest of the program when only one function is under test, and runs it.
fn run(t: &Tools, obj: &Path, limit: u32) -> Result<Outcome, Bad> {
    let rest = std::env::var_os("FUZZ_REST");
    link_and_run(t, obj, rest.as_deref().map(Path::new), limit)
}

fn link_and_run(t: &Tools, obj: &Path, rest: Option<&Path>, limit: u32) -> Result<Outcome, Bad> {
    let exe = obj.with_extension("exe");
    let mut a: Vec<OsString> = vec!["clang".into(), "-w".into()];
    if t.lld {
        a.push("-fuse-ld=lld".into());
    }
    a.push(obj.into());
    a.extend(rest.map(|r| r.into()));
    a.extend(["-lm".into(), "-lstdc++".into(), "-o".into(), exe.clone().into()]);
    let l = Run::new(a).go();
    if l.code != 0 {
        return Err(Bad::Link(first(&l.text())));
    }
    let o = Run::new([&exe]).cwd(obj.parent().unwrap()).limit(limit).go();
    let _ = std::fs::remove_file(&exe);
    Ok(o)
}

fn compile(c: &Config, file: &Path, out: &Path) -> Result<(), Bad> {
    let o = build::object(c, &[file.to_path_buf()], out, 40);
    if o.code == 0 {
        return Ok(());
    }
    let t = o.text();
    // With --verify: `invalid IR after PASS (pass n) in f: …`. The pass is the failure, the rest varies.
    let broken = t.split_once("invalid IR after ").map(|(_, r)| {
        // The names of values change while a program shrinks, the kind of mistake must not.
        let kind = ["not computed on every path", "is removed, in no block"].iter().find(|k| r.contains(**k)).unwrap_or(&"");
        format!("{}: {kind}", r.split(" (pass").next().unwrap_or(""))
    });
    Err(if let Some(pass) = broken {
        Bad::Crash(format!("invalid IR after {pass}"))
    } else if o.timed_out() {
        Bad::Crash("compiler: time limit".into())
    } else if o.code < 0 || o.code == 101 || t.contains("panicked at") {
        let l: Vec<&str> = t.lines().skip_while(|l| !l.contains("panicked at")).take(2).collect();
        Bad::Crash(if l.is_empty() { format!("exit {}: {}", o.code, first(&t)) } else { l.join(" ").split("panicked at ").nth(1).unwrap_or("").to_string() })
    } else {
        Bad::Refused(first(&t))
    })
}

fn same(a: &Outcome, b: &Outcome) -> bool {
    a.code == b.code && a.out == b.out
}

fn describe(a: &Outcome, b: &Outcome) -> String {
    if b.timed_out() {
        return "never ends".into();
    }
    if a.code != b.code {
        return format!("exit {} instead of {}", b.code, a.code);
    }
    let (x, y) = (String::from_utf8_lossy(&a.out).into_owned(), String::from_utf8_lossy(&b.out).into_owned());
    match x.lines().zip(y.lines()).enumerate().find(|(_, (p, q))| p != q) {
        Some((i, (p, q))) => format!("line {}: `{q}` instead of `{p}`", i + 1),
        None => "output of another length".into(),
    }
}

/// Output of clang -O0, if the program is usable: compiles, ends quickly, does not die. All generated programs print something: one that does
/// not was cut short by clang itself, which found undefined behaviour in it.
fn reference(t: &Tools, file: &Path, dir: &Path) -> Option<Outcome> {
    let obj = dir.join("ref.o");
    compile(&build::config("O0").unwrap(), file, &obj).ok()?;
    let o = run(t, &obj, 4).ok()?;
    (o.code >= 0 && !o.timed_out() && !o.out.is_empty()).then_some(o)
}

/// Two more opinions from clang: when they differ from -O0, the program is at fault.
fn sound(t: &Tools, file: &Path, dir: &Path, want: &Outcome) -> bool {
    ["O1", "O3"].iter().all(|l| {
        let obj = dir.join(format!("{l}.o"));
        compile(&build::config(l).unwrap(), file, &obj).is_ok() && run(t, &obj, 10).is_ok_and(|o| same(want, &o))
    })
}

fn check(t: &Tools, c: &Config, file: &Path, dir: &Path, want: &Outcome) -> Result<(), Bad> {
    let obj = dir.join("test.o");
    compile(c, file, &obj)?;
    let o = run(t, &obj, 20)?;
    if same(want, &o) { Ok(()) } else { Err(Bad::Wrong(describe(want, &o))) }
}

/// Writes the program of that seed as an IR file.
fn generate(t: &Tools, which: &str, seed: u64, dir: &Path) -> Option<PathBuf> {
    let mut r = irgen::Rng::new(seed ^ 0xabcdef);
    let bc = dir.join("case.bc");
    match which {
        "ir" => {
            let ll = dir.join("case.ll");
            std::fs::write(&ll, irgen::generate(seed)).ok()?;
            Some(ll)
        }
        "stress" => {
            let ll = dir.join("case.ll");
            let size = 20 + r.below(400);
            let o = Run::new([format!("-seed={}", seed as u32), format!("-size={size}"), "-o".into(), ll.to_string_lossy().into_owned()].into_iter().fold(vec!["llvm-stress".to_string()], |mut v, a| {
                v.push(a);
                v
            }))
            .go();
            (o.code == 0).then_some(ll)
        }
        _ => {
            let src = dir.join("case.c");
            let std = "-std=gnu17";
            let mut files = vec![src.clone()];
            // Not --builtins: it writes __builtin_clz(0), which is undefined.
            if which == "csmith" {
                let mut a: Vec<OsString> = vec![t.bin.join("csmith").into(), "-s".into(), (seed as u32).to_string().into(), "-o".into(), src.clone().into()];
                let sizes = [["--max-funcs", "3"], ["--max-funcs", "6"], ["--max-block-size", "7"], ["--max-expr-complexity", "4"]];
                a.extend(r.pick(&sizes).map(OsString::from));
                for f in ["--no-packed-struct", "--no-volatiles", "--float", "--inline-function", "--no-bitfields", "--no-unions", "--strict-float"] {
                    if r.chance(if f == "--float" { 25 } else { 30 }) {
                        a.push(f.into());
                    }
                }
                if Run::new(a).cwd(dir).limit(2).go().code != 0 {
                    return None;
                }
            } else {
                let mut a: Vec<OsString> = vec![t.bin.join("yarpgen").into(), format!("--seed={}", seed as u32 | 1).into(), "--std=c".into(), "-o".into(), dir.into()];
                if r.chance(40) {
                    a.push("--simple-loops=all".into());
                }
                if Run::new(a).cwd(dir).limit(2).go().code != 0 {
                    return None;
                }
                files = vec![dir.join("driver.c"), dir.join("func.c")];
            }
            let mut parts = Vec::new();
            for (i, f) in files.iter().enumerate() {
                let out = if files.len() == 1 { bc.clone() } else { dir.join(format!("part{i}.bc")) };
                let mut a: Vec<OsString> = ["clang", "-O2", "-Xclang", "-disable-llvm-passes", "-w", std, "-ffp-contract=off", "-emit-llvm", "-c", "-I"].map(OsString::from).to_vec();
                a.extend([t.include.clone().into(), f.into(), "-o".into(), out.clone().into()]);
                if Run::new(a).cwd(dir).limit(60).go().code != 0 {
                    return None;
                }
                parts.push(out);
            }
            if parts.len() > 1 {
                let mut a: Vec<OsString> = vec!["llvm-link".into(), "-o".into(), bc.clone().into()];
                a.extend(parts.iter().map(|p| p.into()));
                if Run::new(a).go().code != 0 {
                    return None;
                }
            }
            // Other compilers hand over IR that was already worked on: vectors, wide loads, intrinsics.
            let passes = match r.below(4) {
                0 => "default<O1>",
                1 => "default<O3>",
                _ => return Some(bc),
            };
            let out = dir.join("opt.bc");
            let a: Vec<OsString> = vec!["opt".into(), format!("-passes={passes}").into(), bc.into(), "-o".into(), out.clone().into()];
            (Run::new(a).limit(60).go().code == 0).then_some(out)
        }
    }
}

struct Opts {
    time: u64,
    jobs: usize,
    gens: Vec<String>,
    configs: Vec<Config>,
    seed: u64,
    out: PathBuf,
    reduce: bool,
    max: usize,
}

fn main() {
    if std::env::var_os("FUZZ_KIND").is_none() {
        runner::use_llvm();
    }
    let cpus = std::thread::available_parallelism().map_or(4, |n| n.get());
    let clock = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).unwrap().as_nanos() as u64;
    let (mut time, mut configs, mut gens) = (0, "zeus-O0,zeus:-O1 --verify,zeus-O2,zeus:-O3 --verify,zeus-native,zeus-wp".to_string(), "csmith,yarpgen,ir,ir,stress".to_string());
    // Machines started together must not test the same programs: until 2026-12-30 they did.
    let machine = std::fs::read("/etc/machine-id").unwrap_or_default();
    let seed = runner::hash(format!("{clock} {} {machine:?}", std::process::id()).as_bytes()) as u64 & 0xffff_ffff;
    let mut o = Opts { time: 60, jobs: cpus / 2, gens: vec![], configs: vec![], seed, out: runner::root().join("tests/fuzz"), reduce: true, max: 40 };
    let mut rest = Vec::new();
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        let mut val = || args.next().unwrap_or_else(|| runner::die(&format!("{a} needs a value")));
        match a.as_str() {
            "--time" => time = val().parse().unwrap_or(60),
            "--jobs" => o.jobs = val().parse().unwrap_or(1),
            "--gen" => gens = val(),
            "--config" => configs = val(),
            "--seed" => o.seed = val().parse().unwrap_or(1),
            "--out" => o.out = val().into(),
            "--no-reduce" => o.reduce = false,
            "--max" => o.max = val().parse().unwrap_or(40),
            "--help" | "-h" => return println!("{HELP}"),
            _ => rest.push(a),
        }
    }
    o.gens = gens.split(',').map(String::from).collect();
    o.time = if time > 0 { time } else { 60 };
    let what: Vec<&str> = rest.iter().map(|s| s.as_str()).collect();
    if let ["gen", "ir", s] = what[..] {
        return print!("{}", irgen::generate(s.parse().unwrap_or(1)));
    }
    if let ["test", f] = what[..] {
        std::process::exit(!still_fails(Path::new(f)) as i32);
    }
    o.configs = configs.split(',').map(|c| build::config(c).unwrap_or_else(|e| runner::die(&e))).collect();
    let t = tools();
    match what[..] {
        [] | ["run"] => fuzz(&t, &o),
        ["one", g, s] => {
            let dir = temp("one");
            let s: u64 = s.parse().unwrap_or(1);
            let Some(f) = generate(&t, g, s, &dir) else { runner::die("no program for this seed") };
            println!("{}", f.display());
            let want = reference(&t, &f, &dir);
            for c in &o.configs {
                match &want {
                    Some(w) => println!("{:<10} {:?}", c.name, check(&t, c, &f, &dir, w)),
                    None => println!("{:<10} {:?} (not run)", c.name, compile(c, &f, &dir.join("test.o"))),
                }
            }
            if let Some(w) = want {
                println!("clang agrees with itself: {}", sound(&t, &f, &dir, &w));
            }
        }
        ["reduce", f] => {
            let f = PathBuf::from(f);
            let dir = temp("reduce");
            let want = reference(&t, &f, &dir);
            for c in &o.configs {
                let r = match &want {
                    Some(w) => check(&t, c, &f, &dir, w),
                    None => compile(c, &f, &dir.join("test.o")),
                };
                if let Err(b) = r {
                    println!("{}: {b:?}", c.name);
                    let limit = if time > 0 { time } else { 600 };
                    match reduce(&f, c, &b, limit) {
                        Some(m) => println!("{}", m.display()),
                        None => println!("could not be reduced"),
                    }
                    let _ = std::fs::remove_dir_all(&dir);
                    return;
                }
            }
            println!("does not fail");
        }
        _ => runner::die(HELP),
    }
}

fn temp(name: &str) -> PathBuf {
    static N: AtomicU64 = AtomicU64::new(0);
    let d = runner::work().join("fuzz").join(format!("{name}-{}-{}", std::process::id(), N.fetch_add(1, Ordering::Relaxed)));
    std::fs::create_dir_all(&d).unwrap_or_else(|e| runner::die(&format!("{}: {e}", d.display())));
    d
}

#[derive(Default)]
struct Tally {
    done: BTreeMap<String, usize>,
    unusable: usize,
    refused: BTreeMap<String, usize>,
    /// Failures already kept, by message.
    kept: BTreeMap<String, usize>,
    failed: usize,
}

fn fuzz(t: &Tools, o: &Opts) {
    let (start, next, tally) = (Instant::now(), AtomicU64::new(o.seed), Mutex::new(Tally::default()));
    let host = std::fs::read_to_string("/proc/sys/kernel/hostname").unwrap_or_default().trim().to_string();
    let end = start + Duration::from_secs(o.time);
    std::thread::scope(|s| {
        for _ in 0..o.jobs.max(1) {
            s.spawn(|| {
                let dir = temp("run");
                while Instant::now() < end && tally.lock().unwrap().kept.len() < o.max {
                    let seed = next.fetch_add(1, Ordering::Relaxed);
                    let which = &o.gens[seed as usize % o.gens.len()];
                    one(t, o, which, seed, &dir, &tally, end);
                }
                let _ = std::fs::remove_dir_all(&dir);
            });
        }
        s.spawn(|| {
            let mut last = Instant::now();
            while Instant::now() < end && tally.lock().unwrap().kept.len() < o.max {
                std::thread::sleep(Duration::from_millis(300));
                if last.elapsed().as_secs() >= 30 {
                    last = Instant::now();
                    let g = tally.lock().unwrap();
                    eprintln!("{host}: {:>5.0} s, {} programs, {} failures of {} kinds", start.elapsed().as_secs_f64(), g.done.values().sum::<usize>(), g.failed, g.kept.len());
                }
            }
        });
    });
    let g = tally.into_inner().unwrap();
    let n: usize = g.done.values().sum();
    println!("{host}: {n} programs in {:.0} s {:?}, {} unusable, {} failures of {} kinds", start.elapsed().as_secs_f64(), g.done, g.unusable, g.failed, g.kept.len());
    for (m, n) in &g.kept {
        println!("  {n:>5} x {m}");
    }
    let mut r: Vec<_> = g.refused.iter().collect();
    r.sort_by_key(|x| std::cmp::Reverse(x.1));
    for (m, n) in r.iter().take(15) {
        println!("  {n:>5} x refused: {m}");
    }
    std::process::exit((g.failed > 0) as i32);
}

fn one(t: &Tools, o: &Opts, which: &str, seed: u64, dir: &Path, tally: &Mutex<Tally>, end: Instant) {
    let Some(file) = generate(t, which, seed, dir) else {
        tally.lock().unwrap().unusable += 1;
        return;
    };
    let want = if which == "stress" { None } else { reference(t, &file, dir) };
    if want.is_none() && which != "stress" {
        tally.lock().unwrap().unusable += 1;
        return;
    }
    *tally.lock().unwrap().done.entry(which.into()).or_default() += 1;
    for c in &o.configs {
        let r = match &want {
            Some(w) => check(t, c, &file, dir, w),
            None => compile(c, &file, &dir.join("test.o")),
        };
        let Err(bad) = r else { continue };
        let (kind, msg) = match &bad {
            Bad::Refused(m) => {
                *tally.lock().unwrap().refused.entry(shape(m)).or_default() += 1;
                continue;
            }
            Bad::Crash(m) => ("crash", shape(m)),
            // More than 2 GB of variables: the order they are in decides, with clang too.
            Bad::Link(m) if m.contains("out of range") => {
                *tally.lock().unwrap().done.entry(format!("too large {which}")).or_default() += 1;
                return;
            }
            Bad::Link(m) => ("link", shape(m)),
            // Wrong results rarely say why: a few of each generator are kept.
            Bad::Wrong(_) => ("wrong", format!("{which} {}", c.name)),
        };
        if kind == "wrong" && !sound(t, &file, dir, want.as_ref().unwrap()) {
            *tally.lock().unwrap().done.entry(format!("unsound {which}")).or_default() += 1;
            return;
        }
        let n = {
            let mut g = tally.lock().unwrap();
            g.failed += 1;
            let e = g.kept.entry(format!("{kind}: {msg}")).or_default();
            *e += 1;
            *e
        };
        if n <= if kind == "wrong" { 5 } else { 1 } {
            keep(o, which, seed, c, kind, &bad, &file, end);
        }
        // Higher levels mostly fail for the same reason.
        break;
    }
}

fn keep(o: &Opts, which: &str, seed: u64, c: &Config, kind: &str, bad: &Bad, file: &Path, end: Instant) {
    let _ = std::fs::create_dir_all(&o.out);
    let base = o.out.join(format!("{kind}-{which}-{seed}"));
    let ll = base.with_extension("ll");
    let a: Vec<OsString> = if file.extension().is_some_and(|e| e == "ll") {
        vec!["cp".into(), file.into(), ll.clone().into()]
    } else {
        vec!["llvm-dis".into(), file.into(), "-o".into(), ll.clone().into()]
    };
    Run::new(a).go();
    let mut note = format!("{bad:?}\nfound with: {}\nreplay: bench/zeus-fuzz one {which} {seed} --config '{}'\n", c.name, c.name);
    if o.reduce {
        // Some room after the end, so that late failures are reduced too.
        let limit = (end.saturating_duration_since(Instant::now()).as_secs() / 2).clamp(90, 300);
        if let Some(m) = reduce(&ll, c, bad, limit) {
            let _ = std::fs::remove_file(&ll);
            note.push_str(&format!("reduced: {}\n", m.file_name().unwrap().to_string_lossy()));
        }
    }
    let _ = std::fs::write(base.with_extension("txt"), note);
}

/// The command llvm-reduce runs on each candidate, through a script: this program with `test`.
fn still_fails(f: &Path) -> bool {
    let kind = std::env::var("FUZZ_KIND").unwrap_or_default();
    let message = std::env::var("FUZZ_MESSAGE").unwrap_or_default();
    let c = Config { name: "test".into(), kind: Kind::Command(std::env::var("FUZZ_COMMAND").unwrap_or_default().split('\u{1f}').map(String::from).collect()) };
    let dir = temp("test");
    let t = tools();
    let ok = (|| {
        if kind != "wrong" {
            return match compile(&c, f, &dir.join("test.o")) {
                Err(Bad::Crash(m)) => kind == "crash" && shape(&m) == message,
                Err(_) => false,
                Ok(()) => kind == "link" && matches!(run(&t, &dir.join("test.o"), 5), Err(Bad::Link(_))) && reference(&t, f, &dir).is_some(),
            };
        }
        // Cheapest first; a reduction that brings undefined behaviour in makes clang's levels differ.
        let Some(w) = reference(&t, f, &dir) else { return false };
        matches!(check(&t, &c, f, &dir, &w), Err(Bad::Wrong(_))) && sound(&t, f, &dir, &w)
    })();
    let _ = std::fs::remove_dir_all(&dir);
    ok
}

/// The one function that is wrong when Zeus compiles it alone and clang the rest: its module, and the rest as an object and as IR.
fn guilty(t: &Tools, c: &Config, file: &Path, dir: &Path, limit: u64) -> Option<(String, PathBuf, PathBuf, PathBuf)> {
    let start = Instant::now();
    // Both parts must see each other's functions and variables.
    let text = std::fs::read_to_string(file).ok()?;
    let mut open = String::with_capacity(text.len());
    let mut names = Vec::new();
    for l in text.lines() {
        let mut l = l.to_string();
        if l.starts_with("define ") || l.starts_with('@') {
            l = l.replacen(" internal ", " ", 1).replacen(" private ", " ", 1).replacen(" local_unnamed_addr ", " ", 1);
        }
        if l.starts_with("define ")
            && let Some(n) = l.split_once('@').and_then(|(_, r)| r.split_once('('))
            && !n.0.starts_with('"')
        {
            names.push(n.0.to_string());
        }
        open.push_str(&l);
        open.push('\n');
    }
    let whole = dir.join("open.ll");
    std::fs::write(&whole, open).ok()?;
    let want = reference(t, &whole, dir)?;
    // Longest functions last to be tried would waste time: they are the likeliest.
    for (i, n) in names.iter().enumerate() {
        if start.elapsed().as_secs() > limit {
            return None;
        }
        let (one, rest, robj, obj) = (dir.join(format!("f{i}.ll")), dir.join(format!("r{i}.ll")), dir.join(format!("r{i}.o")), dir.join(format!("f{i}.o")));
        let extract = |extra: &[&str], out: &Path| {
            let mut a: Vec<OsString> = vec!["llvm-extract".into(), "-S".into(), format!("--func={n}").into()];
            a.extend(extra.iter().map(OsString::from));
            a.extend([whole.clone().into(), "-o".into(), out.into()]);
            Run::new(a).go().code == 0
        };
        if !extract(&[], &one) || !extract(&["--delete"], &rest) || compile(c, &one, &obj).is_err() || compile(&build::config("O0").unwrap(), &rest, &robj).is_err() {
            continue;
        }
        if link_and_run(t, &obj, Some(&robj), 10).is_ok_and(|o| !same(&want, &o)) {
            return Some((n.clone(), one, robj, rest));
        }
    }
    None
}

/// Drops functions, then blocks and instructions, then details, while the failure stays. Gives FILE.min.ll.
fn reduce(file: &Path, c: &Config, bad: &Bad, limit: u64) -> Option<PathBuf> {
    let start = Instant::now();
    let dir = temp("reduce");
    let (kind, message) = match bad {
        Bad::Crash(m) => ("crash", shape(m)),
        Bad::Link(m) => ("link", shape(m)),
        _ => ("wrong", String::new()),
    };
    let command = match &c.kind {
        Kind::Command(v) => v.join("\u{1f}"),
        Kind::Clang { level, .. } => ["clang", level, "-w", "-c", "{in}", "-o", "{out}"].join("\u{1f}"),
        Kind::Linker(..) => return None,
    };
    let me = std::env::current_exe().ok()?;
    let mut env = vec![("FUZZ_KIND".to_string(), kind.to_string()), ("FUZZ_MESSAGE".into(), message), ("FUZZ_COMMAND".into(), command), ("ZEUS_ROOT".into(), runner::root().to_string_lossy().into_owned())];
    let best = dir.join("best.ll");
    let mut a: Vec<OsString> = vec!["llvm-dis".into(), file.into(), "-o".into(), best.clone().into()];
    if file.extension().is_some_and(|e| e == "ll") {
        a = vec!["cp".into(), file.into(), best.clone().into()];
    }
    Run::new(a).go();
    // A wrong program: first the function, then only that function shrinks, which is much faster.
    let mut alone = if kind == "wrong" { guilty(&tools(), c, &best, &dir, limit / 3) } else { None };
    if let Some((name, one, robj, _)) = &alone {
        env.push(("FUZZ_REST".into(), robj.to_string_lossy().into_owned()));
        let mut r = Run::new([me.clone().into_os_string(), "test".into(), one.clone().into_os_string()]);
        r.env = env.clone();
        if r.go().code == 0 {
            eprintln!("in function {name}");
            let _ = std::fs::copy(one, &best);
        } else {
            // Taken apart, clang's levels disagree: shrink the whole program instead.
            env.pop();
            alone = None;
        }
    }
    let stages = [
        "function-bodies,functions,global-values,aliases",
        "basic-blocks,unreachable-basic-blocks,simplify-conditionals-true,simplify-conditionals-false,simplify-cfg,instructions",
        "function-bodies,functions,global-variables,global-initializers,metadata,named-metadata,attributes",
        "basic-blocks,simplify-cfg,instructions,simplify-instructions,arguments,operands-zero,operands-one,operands-to-args",
        "instructions,operands-skip,operands-zero,attributes,module-data,instruction-flags,functions,global-variables,simplify-cfg",
    ];
    // One pass at a time: what a pass has not finished when the time is up is lost.
    let stages: Vec<&str> = stages.iter().flat_map(|s| s.split(',')).collect();
    let mut size = u64::MAX;
    'again: for round in 0..3 {
        for (i, s) in stages.iter().enumerate() {
            if round > 0 && i == 0 {
                continue;
            }
            let left = limit.saturating_sub(start.elapsed().as_secs());
            if left < 3 {
                break 'again;
            }
            let out = dir.join("next.ll");
            let mut r = Run::new([
                "llvm-reduce".into(),
                "--test".into(),
                me.clone().into_os_string(),
                "--test-arg=test".into(),
                format!("--delta-passes={s}").into(),
                "--max-pass-iterations=1".into(),
                "-j".into(),
                "2".into(),
                "-o".into(),
                out.clone().into_os_string(),
                best.clone().into_os_string(),
            ])
            .cwd(&dir)
            .limit(left as u32);
            r.env = env.clone();
            // `limit` counts processor time and allows more wall time: `timeout` ends it on the clock.
            r.argv.splice(0..0, ["timeout".into(), left.to_string().into()]);
            let o = r.go();
            if o.code == 0 && out.exists() {
                let _ = std::fs::rename(&out, &best);
            } else if round == 0 && i == 0 && o.code != 124 {
                eprintln!("llvm-reduce: {}", first(&o.text()));
                let _ = std::fs::remove_dir_all(&dir);
                return None;
            }
        }
        let now = best.metadata().map_or(0, |m| m.len());
        if now >= size {
            break;
        }
        size = now;
    }
    let min = file.with_extension("min.ll");
    let mut ok = hash_file(&best) != hash_file(file);
    if let Some((_, _, _, rest)) = &alone {
        // The function to read, and the whole program to run.
        let _ = std::fs::copy(&best, file.with_extension("func.ll"));
        ok = Run::new(["llvm-link".into(), "-S".into(), rest.clone().into_os_string(), best.clone().into_os_string(), "-o".into(), min.clone().into_os_string()]).go().code == 0;
    } else {
        ok = ok && std::fs::copy(&best, &min).is_ok();
    }
    let _ = std::fs::remove_dir_all(&dir);
    ok.then_some(min)
}
