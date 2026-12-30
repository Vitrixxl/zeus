//! zeus-check: compiles the correctness suites with Zeus, runs them and compares with clang -O0.
use runner::build::{self, Config};
use runner::proc::{Outcome, Run};
use runner::{hash_file, manifest, par_map, root, work};
use std::collections::BTreeMap;
use std::ffi::OsString;
use std::path::{Path, PathBuf};
use std::time::Instant;

const HELP: &str = "\
usage: zeus-check [options]
  --suite S,S       c-testsuite torture unit programs ll (default: all but programs)
  --only TEXT       tests whose name contains TEXT
  --config C,C      default: zeus-O0,zeus-O1,zeus-O2,zeus (same names as zeus-bench)
  --jobs N          default: 6
  --list            failing tests in full, with the first line of the reason
  --keep            leave the object and executable of failing tests in target/bench/check/fail
A test counts only when clang -O0 and clang -O3 agree on it from the same bitcode.
Exit code: 0 = nothing wrong (refusals are allowed), 1 = wrong output or a crash.";

struct Test {
    name: String,
    /// Sources, or one .ll.
    src: PathBuf,
    cpp: bool,
}

struct Ready {
    name: String,
    bc: Vec<PathBuf>,
    link: Vec<OsString>,
    run: Run,
    want: Vec<u8>,
    tol: f64,
    program: Option<manifest::Program>,
    /// Without main: the test is that it compiles.
    compile_only: bool,
}

#[derive(Clone, PartialEq, Debug)]
enum Verdict {
    Pass,
    /// The compiler said it cannot do it: honest, but to be done.
    Refused(String),
    Crash(String),
    Link(String),
    Wrong(String),
}

fn main() {
    runner::use_llvm();
    let (mut suites, mut only, mut configs) = ("c-testsuite,torture,unit,ll".to_string(), String::new(), "zeus-O0,zeus-O1,zeus-O2,zeus".to_string());
    // Few on purpose: several people run this at once on one machine.
    let mut jobs = 6;
    let (mut list, mut keep) = (false, false);
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        let mut val = || args.next().unwrap_or_else(|| runner::die(&format!("{a} needs a value")));
        match a.as_str() {
            "--suite" => suites = val(),
            "--only" => only = val(),
            "--config" => configs = val(),
            "--jobs" => jobs = val().parse().unwrap_or(jobs),
            "--list" => list = true,
            "--keep" => keep = true,
            _ => {
                println!("{HELP}");
                std::process::exit(if a == "--help" || a == "-h" { 0 } else { 2 });
            }
        }
    }
    let configs: Vec<Config> = configs.split(',').map(|c| build::config(c).unwrap_or_else(|e| runner::die(&e))).collect();
    let mut bad = false;
    for s in suites.split(',') {
        let t = Instant::now();
        let ready = prepare(s, &only, jobs);
        println!("\n{s}: {} tests ({:.0} s to prepare)", ready.len(), t.elapsed().as_secs_f64());
        // Our own tests must all count: one that clang refuses compares nothing, and nobody would know.
        if s == "ll" {
            for t in collect(s).iter().filter(|t| t.name.contains(&only) && !ready.iter().any(|r| r.name == t.name)) {
                let why = std::fs::read_to_string(work().join("check").join(s).join(format!("{}.no", t.name.replace('/', "~")))).unwrap_or_default();
                println!("  NOT USED {:<50} {}", t.name, why.lines().nth(1).unwrap_or("?").chars().take(200).collect::<String>());
                bad = true;
            }
        }
        for c in &configs {
            let t = Instant::now();
            let v = par_map(&ready, jobs, |_, r| judge(c, r, s, keep));
            bad |= summary(s, c, &ready, &v, t.elapsed().as_secs_f64(), list);
        }
    }
    std::process::exit(bad as i32)
}

fn collect(suite: &str) -> Vec<Test> {
    let src = root().join("corpus/src");
    let llvm = src.join("llvm-test-suite-23.1.7/SingleSource");
    let dirs: Vec<(PathBuf, bool)> = match suite {
        "c-testsuite" => vec![(src.join("c-testsuite/tests/single-exec"), false)],
        "torture" => vec![(src.join("gcc-torture-16.2.0/gcc/testsuite/gcc.c-torture/execute"), true)],
        "unit" => vec![(llvm.join("UnitTests"), true), (llvm.join("Regression"), true)],
        "ll" => vec![(root().join("tests/ll"), true), (root().join("tests/fuzz"), true)],
        _ => runner::die(&format!("unknown suite {suite}")),
    };
    let mut out = Vec::new();
    for (d, deep) in dirs {
        walk(&d, &d, deep, &mut out);
    }
    out.sort_by(|a, b| a.name.cmp(&b.name));
    out
}

fn walk(base: &Path, d: &Path, deep: bool, out: &mut Vec<Test>) {
    let Ok(it) = std::fs::read_dir(d) else { return };
    for e in it.flatten() {
        let p = e.path();
        if p.is_dir() {
            // Other processors and languages.
            let skip = ["AArch64", "ARM", "Altivec", "Objective", "ObjC", "HIP", "SystemZ", "RISCV", "PowerPC", "WebAssembly", "Fortran"];
            if deep && !skip.iter().any(|s| e.file_name().to_string_lossy().contains(s)) {
                walk(base, &p, deep, out);
            }
            continue;
        }
        let ext = p.extension().and_then(|e| e.to_str()).unwrap_or("");
        // The fuzzer's extracts have no main and undefined callees; the whole program is next to them.
        if matches!(ext, "c" | "cpp" | "cc" | "ll") && !p.to_string_lossy().ends_with(".func.ll") {
            let name = p.strip_prefix(base).unwrap().to_string_lossy().into_owned();
            out.push(Test { name, cpp: matches!(ext, "cpp" | "cc"), src: p });
        }
    }
}

/// Bitcode and expected result of every usable test. Kept in target/bench/check.
fn prepare(suite: &str, only: &str, jobs: usize) -> Vec<Ready> {
    if suite == "programs" {
        let ps: Vec<_> = manifest::load().into_iter().filter(|p| p.name.contains(only)).collect();
        let r = par_map(&ps, jobs, |_, p| {
            let bc = build::bitcode(p).ok()?;
            let want = build::reference(p, &bc).ok()?;
            let link = bc.link.iter().map(OsString::from).collect();
            let run = build::command(p, Path::new(""), Path::new("."));
            Some(Ready { name: p.name.clone(), bc: bc.units, link, run, want, tol: p.tol, program: Some(p.clone()), compile_only: false })
        });
        return r.into_iter().flatten().collect();
    }
    let dir = work().join("check").join(suite);
    std::fs::create_dir_all(&dir).unwrap();
    let tests: Vec<Test> = collect(suite).into_iter().filter(|t| t.name.contains(only)).collect();
    let r = par_map(&tests, jobs, |_, t| {
        let id = t.name.replace('/', "~");
        let ll = t.src.extension().is_some_and(|e| e == "ll");
        let bc = if ll { t.src.clone() } else { dir.join(format!("{id}.bc")) };
        let (want, no) = (dir.join(format!("{id}.want")), dir.join(format!("{id}.no")));
        let stamp = format!("{:x}\n", hash_file(&t.src));
        let compile_only = ll && !std::fs::read_to_string(&t.src).is_ok_and(|s| s.lines().any(|l| l.starts_with("define") && l.contains("@main(")));
        if std::fs::read_to_string(&no).is_ok_and(|s| s.starts_with(&stamp)) {
            return None;
        }
        let reject = |why: String| {
            let _ = std::fs::write(&no, format!("{stamp}{why}\n"));
            None
        };
        let cc = if t.cpp { "clang++" } else { "clang" };
        let link: Vec<OsString> = vec!["-lm".into()];
        let ready = |want: Vec<u8>| Some(Ready { name: t.name.clone(), bc: vec![bc.clone()], link: if t.cpp || ll { vec!["-lm".into(), "-lstdc++".into()] } else { link.clone() }, run: Run::default(), want, tol: 0.0, program: None, compile_only });
        if let Ok(w) = std::fs::read(&want)
            && let Some(w) = w.strip_prefix(stamp.as_bytes())
        {
            return ready(w.to_vec());
        }
        if !ll {
            let mut a: Vec<OsString> = [cc, "-O2", "-Xclang", "-disable-llvm-passes", "-w", "-emit-llvm", "-c"].map(OsString::from).to_vec();
            a.extend(["implicit-int", "implicit-function-declaration", "incompatible-pointer-types", "int-conversion", "return-mismatch", "narrowing"].map(|w| OsString::from(format!("-Wno-{w}"))));
            if !t.cpp {
                a.push("-std=gnu17".into());
            }
            a.extend([t.src.clone().into(), "-o".into(), bc.clone().into()]);
            let o = Run::new(a).cwd(t.src.parent().unwrap()).limit(60).go();
            if o.code != 0 {
                return reject(format!("clang: {}", o.text().lines().next().unwrap_or("")));
            }
        }
        let r = ready(Vec::new()).unwrap();
        if compile_only {
            return Some(r);
        }
        // `; wanted: 40` (what it prints) and `; wanted: exit 42`: when clang cannot say, for lack of stack at -O0 or because it is wrong itself.
        if ll {
            let text = std::fs::read_to_string(&t.src).unwrap_or_default();
            let told: Vec<&str> = text.lines().filter_map(|l| l.strip_prefix("; wanted: ")).collect();
            if !told.is_empty() {
                let code = told.iter().find_map(|l| l.strip_prefix("exit ")).unwrap_or("0");
                let out: String = told.iter().filter(|l| !l.starts_with("exit ")).map(|l| format!("{l}\n")).collect();
                let w = format!("exit {code}\n{out}").into_bytes();
                let _ = std::fs::write(&want, [stamp.as_bytes(), &w].concat());
                return ready(w);
            }
        }
        let mut outs = Vec::new();
        for level in ["O0", "O3"] {
            match execute(&build::config(level).unwrap(), &r, &dir.join(format!("{id}.{level}.{}", std::process::id()))) {
                Ok(o) => outs.push(result(&o)),
                Err(v) => return reject(format!("{level}: {v:?}")),
            }
        }
        let expected = t.src.with_extension("c.expected");
        if outs[0] != outs[1] {
            return reject("clang -O0 and -O3 differ".into());
        }
        if outs[0].starts_with(b"exit -") && !ll {
            return reject("dies with clang".into());
        }
        if let Ok(e) = std::fs::read(expected)
            && !outs[0].ends_with(&e)
        {
            return reject("clang differs from the expected output".into());
        }
        let w = outs.pop().unwrap();
        let _ = std::fs::write(&want, [stamp.as_bytes(), &w].concat());
        ready(w)
    });
    r.into_iter().flatten().collect()
}

fn result(o: &Outcome) -> Vec<u8> {
    [format!("exit {}\n", o.code).as_bytes(), &o.out, &o.err].concat()
}

/// Compiles, links and runs; `base` names the temporary files.
fn execute(c: &Config, r: &Ready, base: &Path) -> Result<Outcome, Verdict> {
    // (Added, not `with_extension`: that would take the number of this process off the name, and two checks at once would run each other's files.)
    let exe = PathBuf::from(format!("{}.exe", base.display()));
    let mut objs = Vec::new();
    let first = |t: String| t.lines().find(|l| !l.trim().is_empty()).unwrap_or("").chars().take(300).collect::<String>();
    let whole = matches!(&c.kind, build::Kind::Command(v) if v.iter().any(|x| x == "{ins}"));
    let groups: Vec<&[PathBuf]> = if whole { vec![&r.bc[..]] } else { r.bc.chunks(1).collect() };
    let clean = |objs: &[PathBuf]| objs.iter().for_each(|o| drop(std::fs::remove_file(o)));
    for (i, g) in groups.iter().enumerate() {
        let obj = PathBuf::from(format!("{}.{i}.o", base.display()));
        let o = build::object(c, g, &obj, 60);
        if o.code != 0 {
            clean(&objs);
            let t = o.text();
            // A Rust panic exits with 101; an honest refusal with 1.
            return Err(if o.timed_out() {
                Verdict::Crash("compiler: time limit".into())
            } else if o.code < 0 || o.code == 101 || t.contains("panicked at") {
                let at = t.lines().find(|l| l.contains("panicked at")).map(|l| l.to_string());
                let msg = t.lines().skip_while(|l| !l.contains("panicked at")).nth(1).unwrap_or("");
                Verdict::Crash(at.map_or(format!("exit {}: {}", o.code, first(t.clone())), |a| format!("{} {msg}", a.split("panicked at").nth(1).unwrap_or("").trim())))
            } else {
                Verdict::Refused(first(t))
            });
        }
        objs.push(obj);
    }
    if r.compile_only {
        clean(&objs);
        return Ok(Outcome::default());
    }
    let mut a: Vec<OsString> = ["clang", "-w", "-fuse-ld=lld"].map(OsString::from).to_vec();
    a.extend(objs.iter().map(|o| o.into()));
    a.extend(r.link.iter().cloned());
    if r.program.as_ref().is_some_and(|p| p.cpp()) {
        // clang++ would add both.
        a.extend(["-lstdc++".into(), "-lm".into()]);
    }
    a.extend([OsString::from("-o"), exe.clone().into()]);
    let o = Run::new(a).go();
    clean(&objs);
    if o.code != 0 {
        return Err(Verdict::Link(first(o.text())));
    }
    let mut run = r.run.clone();
    let scratch = PathBuf::from(format!("{}.dir", base.display()));
    if let Some(p) = &r.program {
        run = build::command(p, &exe, &build::scratch(p, &scratch));
    } else {
        std::fs::create_dir_all(&scratch).unwrap();
        run.argv = vec![exe.clone().into()];
        run.cwd = Some(scratch.clone());
        run.limit = 10;
    }
    let o = run.go();
    let _ = std::fs::remove_dir_all(&scratch);
    let _ = std::fs::remove_file(&exe);
    Ok(o)
}

fn judge(c: &Config, r: &Ready, suite: &str, keep: bool) -> Verdict {
    let dir = work().join("check/run");
    let _ = std::fs::create_dir_all(&dir);
    let base = dir.join(format!("{}-{suite}-{}-{}", std::process::id(), r.name.replace('/', "~"), c.name.replace(['/', ' '], "_")));
    let v = match execute(c, r, &base) {
        Err(v) => v,
        Ok(o) => {
            let got = match &r.program {
                Some(p) => build::output(p, &o),
                None => result(&o),
            };
            let fused = || {
                let by = |l: &&str| execute(&build::config(l).unwrap(), r, &base.with_extension(l)).ok().map(|o| r.program.as_ref().map_or_else(|| result(&o), |p| build::output(p, &o)));
                ["O0-native", "O1-native", "native"].iter().filter_map(by).collect()
            };
            if r.compile_only || build::accept(c, &r.want, &got, r.tol, fused).is_some() {
                Verdict::Pass
            } else if o.timed_out() {
                Verdict::Wrong("never ends".into())
            } else if o.code < 0 {
                Verdict::Wrong(format!("killed by signal {}", -o.code))
            } else {
                let (w, g) = (String::from_utf8_lossy(&r.want).into_owned(), String::from_utf8_lossy(&got).into_owned());
                let d = w.lines().zip(g.lines()).find(|(a, b)| a != b).map_or(("(end)".into(), "(end)".into()), |(a, b)| (a.to_string(), b.to_string()));
                Verdict::Wrong(format!("expected `{:.80}`, got `{:.80}`", d.0, d.1))
            }
        }
    };
    if keep && matches!(v, Verdict::Wrong(_) | Verdict::Crash(_)) {
        let f = work().join("check/fail");
        let _ = std::fs::create_dir_all(&f);
        for b in &r.bc {
            let _ = std::fs::copy(b, f.join(b.file_name().unwrap()));
        }
    }
    v
}

/// Refusals that differ only by a number or a name are the same work.
fn shape(s: &str) -> String {
    let mut out = String::new();
    for w in s.split(' ') {
        let w = if w.starts_with('/') || w.contains(".bc") { "FILE" } else { w };
        let w: String = w.chars().map(|c| if c.is_ascii_digit() { '#' } else { c }).collect();
        out.push_str(&w);
        out.push(' ');
    }
    while out.contains("##") {
        out = out.replace("##", "#");
    }
    out.chars().take(140).collect()
}

fn summary(suite: &str, c: &Config, tests: &[Ready], v: &[Verdict], secs: f64, list: bool) -> bool {
    let count = |f: fn(&Verdict) -> bool| v.iter().filter(|x| f(x)).count();
    let (pass, refused) = (count(|v| *v == Verdict::Pass), count(|v| matches!(v, Verdict::Refused(_))));
    let (crash, link, wrong) = (count(|v| matches!(v, Verdict::Crash(_))), count(|v| matches!(v, Verdict::Link(_))), count(|v| matches!(v, Verdict::Wrong(_))));
    println!("  {:<12} {pass:>5} pass  {refused:>5} refused  {crash:>4} crash  {link:>4} no link  {wrong:>4} WRONG   {secs:.0} s", c.name);
    let mut log = String::new();
    let mut why: BTreeMap<(u8, String), (usize, &str)> = BTreeMap::new();
    for (t, x) in tests.iter().zip(v) {
        let (k, tag, m) = match x {
            Verdict::Pass => continue,
            Verdict::Wrong(m) => (0, "WRONG", m),
            Verdict::Crash(m) => (1, "crash", m),
            Verdict::Link(m) => (2, "link", m),
            Verdict::Refused(m) => (3, "refused", m),
        };
        log.push_str(&format!("{tag:<8} {:<50} {m}\n", t.name));
        let e = why.entry((k, if k == 0 { t.name.clone() } else { shape(m) })).or_insert((0, if k == 0 { m } else { &t.name }));
        e.0 += 1;
    }
    let f = work().join("check").join(format!("{suite}-{}.txt", c.name.replace(['/', ' '], "_")));
    let _ = std::fs::write(&f, &log);
    if list {
        print!("{log}");
    } else {
        let mut w: Vec<_> = why.iter().collect();
        w.sort_by_key(|(k, n)| (k.0, std::cmp::Reverse(n.0)));
        for ((k, m), (n, ex)) in w.iter().take(14) {
            println!("      {} {n:>4} x {m}  [{ex}]", ["WRONG", "crash", "link", "no"][*k as usize]);
        }
        if w.len() > 14 {
            println!("      … all in {}", f.display());
        }
    }
    crash + wrong + link > 0
}
