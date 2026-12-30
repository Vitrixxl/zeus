//! Small functions at random: see `runner::small`. Usage in `bench/zeus-small --help`.
use runner::irgen::Rng;
use runner::proc::{Run, words};
use runner::small::{ARENA, Func, INPUTS, Input, generate, inputs, module, program, simpler};
use runner::{die, root, use_llvm};
use std::collections::BTreeMap;
use std::path::PathBuf;
use std::sync::Mutex;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::time::Instant;

const HELP: &str = "Small functions at random, compiled 400 at a time and compared with the answers worked out here.
  bench/zeus-small [--time S] [--jobs N] [--seed K] [--batches N] [--out DIR] [CONFIG...]
CONFIG: options of Zeus (default: \"-O3\", \"-O1\", \"-O0\", \"-O3 -march=native\"), or `clang -O2`: does LLVM agree with the answers?
--seed K --show prints a batch of functions.
The wrong ones are made as small as possible and written in target/small (or DIR) as programs of their own, one for each kind.";

struct Config {
    name: String,
    argv: Vec<String>,
}
struct Work {
    dir: PathBuf,
    harness: PathBuf,
}

fn blob(fs: &[Func], is: &[Input]) -> Vec<u8> {
    let mut d = Vec::new();
    d.extend((fs.len() as u32).to_le_bytes());
    d.extend((is.len() as u32).to_le_bytes());
    for i in is {
        d.extend(i.x.to_le_bytes());
        d.extend(i.y.to_le_bytes());
        d.extend(i.mem);
    }
    for f in fs {
        d.extend((f.q as u32).to_le_bytes());
        d.extend(0u32.to_le_bytes());
        for i in is {
            match f.answer(i) {
                None => d.extend([0; 24 + ARENA / 8 + ARENA]),
                Some(a) => {
                    d.extend(1u64.to_le_bytes());
                    d.extend((a.ret.is_some() as u64).to_le_bytes());
                    d.extend(a.ret.unwrap_or(0).to_le_bytes());
                    d.extend(a.bad.chunks(8).map(|c| c.iter().enumerate().map(|(k, &b)| (!b as u8) << k).sum::<u8>()));
                    d.extend(a.mem);
                }
            }
        }
    }
    d
}

/// What goes wrong: function, input, what. `Err`: the compiler failed.
fn check(w: &Work, c: &Config, fs: &[Func], is: &[Input]) -> Result<Vec<(usize, usize, String)>, String> {
    let (ll, o, exe, data) = (w.dir.join("a.ll"), w.dir.join("a.o"), w.dir.join("a"), w.dir.join("a.bin"));
    std::fs::write(&ll, module(fs)).unwrap();
    std::fs::write(&data, blob(fs, is)).unwrap();
    let _ = std::fs::remove_file(&o);
    let mut argv = c.argv.clone();
    argv.extend(["-c".into(), ll.display().to_string(), "-o".into(), o.display().to_string()]);
    let r = Run::new(argv).limit(60).go();
    if !o.exists() || r.timed_out() {
        let t = r.text();
        let kind = t.lines().filter(|l| !l.starts_with("note:") && !l.is_empty()).take(2).collect::<Vec<_>>().join(" ");
        return Err(if r.timed_out() { "the compiler does not end".into() } else { kind });
    }
    let l = Run::new(["cc".to_string(), "-no-pie".into(), w.harness.display().to_string(), o.display().to_string(), "-o".into(), exe.display().to_string(), "-lm".into()]).limit(60).go();
    if !exe.exists() {
        return Err(format!("does not link: {}", l.text().lines().next().unwrap_or("")));
    }
    let mut out = Vec::new();
    let mut from = 0;
    while from < fs.len() {
        let r = Run::new([exe.display().to_string(), data.display().to_string(), from.to_string()]).limit(60).go();
        let mut next = fs.len();
        for l in r.text().lines() {
            let mut p = l.splitn(3, ' ');
            if let (Some(Ok(f)), Some(Ok(i)), Some(m)) = (p.next().map(str::parse), p.next().map(str::parse), p.next()) {
                if m.starts_with("signal") {
                    next = f + 1;
                }
                out.push((f, i, m.to_string()));
            }
        }
        if next == fs.len() && !r.text().contains("done") {
            return Err(format!("the program dies: {}", r.text().chars().take(200).collect::<String>()));
        }
        from = next;
    }
    let _ = std::fs::remove_file(&exe);
    Ok(out)
}

/// Without numbers: two failures that say the same are one kind.
fn kind(m: &str) -> String {
    let mut s = String::new();
    for c in m.chars() {
        if c.is_ascii_digit() {
            if !s.ends_with('#') {
                s.push('#');
            }
        } else {
            s.push(c);
        }
    }
    s.truncate(160);
    s
}

fn main() {
    use_llvm();
    let mut args = std::env::args().skip(1);
    let (mut time, mut jobs, mut seed, mut batches, mut out, mut configs) = (60u64, 8usize, None, u64::MAX, root().join("target/small"), Vec::new());
    let zeus = std::env::var("ZEUS").map(PathBuf::from).ok().or_else(runner::build::zeus).unwrap_or_else(|| die("no zeus binary"));
    while let Some(a) = args.next() {
        let mut value = || args.next().unwrap_or_else(|| die("a value is missing"));
        match a.as_str() {
            "--time" => time = value().parse().unwrap(),
            "--jobs" => jobs = value().parse().unwrap(),
            "--seed" => seed = Some(value().parse::<u64>().unwrap()),
            "--batches" => batches = value().parse().unwrap(),
            "--out" => out = PathBuf::from(value()),
            "--show" => {
                let mut r = Rng::new(seed.unwrap_or(1));
                let is = inputs(&mut r);
                let fs: Vec<Func> = (0..400).map(|_| generate(&mut r, &is)).collect();
                let (mut run, mut sure) = (0, 0);
                for a in fs.iter().flat_map(|f| is.iter().map(|i| f.answer(i))) {
                    run += a.is_some() as usize;
                    sure += a.is_some_and(|a| a.ret.is_some() && !a.bad.contains(&true)) as usize;
                }
                let n = fs.len() * is.len();
                return println!("{}; of {n} calls, {run} are defined, {sure} entirely", module(&fs));
            }
            "--help" => return println!("{HELP}"),
            _ => configs.push(a),
        }
    }
    if configs.is_empty() {
        configs = ["-O3", "-O1", "-O0", "-O3 -march=native"].map(String::from).to_vec();
    }
    let configs: Vec<Config> = configs
        .into_iter()
        .map(|name| {
            let mut argv = words(&name);
            if argv[0] == "clang" {
                argv.push("-w".into());
            } else {
                argv.insert(0, zeus.display().to_string());
                argv.push("--threads=1".into());
            }
            Config { name, argv }
        })
        .collect();
    std::fs::create_dir_all(&out).unwrap();
    let tmp = std::env::temp_dir().join(format!("zeus-small-{}", std::process::id()));
    std::fs::create_dir_all(&tmp).unwrap();
    let harness = tmp.join("small.o");
    std::fs::write(tmp.join("small.c"), include_str!("../small.c")).unwrap();
    let r = Run::new(["cc", "-O1", "-w", "-mavx", "-c", tmp.join("small.c").to_str().unwrap(), "-o", harness.to_str().unwrap()]).limit(60).go();
    if !harness.exists() {
        die(&format!("cc: {}", r.text()));
    }
    let first = seed.unwrap_or_else(|| std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).unwrap().as_nanos() as u64);
    let (next, done, wrong, stop) = (AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0), AtomicBool::new(false));
    let kinds: Mutex<BTreeMap<String, u32>> = Mutex::new(BTreeMap::new());
    let start = Instant::now();
    std::thread::scope(|s| {
        for j in 0..jobs {
            let w = Work { dir: tmp.join(j.to_string()), harness: harness.clone() };
            std::fs::create_dir_all(&w.dir).unwrap();
            let (next, done, wrong, stop, kinds, configs, out) = (&next, &done, &wrong, &stop, &kinds, &configs, &out);
            s.spawn(move || {
                while start.elapsed().as_secs() < time && !stop.load(Ordering::Relaxed) {
                    let k = next.fetch_add(1, Ordering::Relaxed);
                    if k >= batches {
                        break;
                    }
                    let mut r = Rng::new(first + k);
                    let is = inputs(&mut r);
                    let fs: Vec<Func> = (0..400).map(|_| generate(&mut r, &is)).collect();
                    done.fetch_add(400, Ordering::Relaxed);
                    for c in configs {
                        let bad = match check(&w, c, &fs, &is) {
                            Ok(b) => b,
                            Err(m) => culprits(&w, c, &fs, &is, &m),
                        };
                        for (f, i, m) in bad {
                            wrong.fetch_add(1, Ordering::Relaxed);
                            let compiler = i == INPUTS;
                            // Refusals and crashes are told apart by what they say; wrong answers once they are small.
                            if compiler && !news(kinds, &format!("{}: {}", c.name, kind(&m))) {
                                continue;
                            }
                            if !compiler && kinds.lock().unwrap().len() > 60 {
                                stop.store(true, Ordering::Relaxed);
                                continue;
                            }
                            let (g, i, m) = shrink(&w, c, &fs[f], &is, i, m);
                            let shape = g.shape();
                            if !compiler && !news(kinds, &format!("{}: {shape}", c.name)) {
                                continue;
                            }
                            let name = format!("small-{}-{f}{}.ll", first + k, c.name.replace(' ', ""));
                            let about = format!("{} {}: {m}", first + k, c.name);
                            let text = if compiler { format!("; {about}\n{}", module(&[g])) } else { program(&g, &is[i], &about) };
                            std::fs::write(out.join(&name), text).unwrap();
                            println!("{} {}: {}\n    {shape}", out.join(&name).display(), c.name, m.chars().take(200).collect::<String>());
                        }
                    }
                }
            });
        }
    });
    let _ = std::fs::remove_dir_all(&tmp);
    println!("{} functions, {} s, {} wrong or refused, {} kinds", done.load(Ordering::Relaxed), start.elapsed().as_secs(), wrong.load(Ordering::Relaxed), kinds.lock().unwrap().len());
    std::process::exit((wrong.load(Ordering::Relaxed) > 0) as i32)
}

fn news(kinds: &Mutex<BTreeMap<String, u32>>, k: &str) -> bool {
    let mut m = kinds.lock().unwrap();
    let n = m.entry(k.to_string()).or_default();
    *n += 1;
    *n == 1
}

/// The functions the compiler fails on, found by halves, and the wrong ones among the others.
fn culprits(w: &Work, c: &Config, fs: &[Func], is: &[Input], m: &str) -> Vec<(usize, usize, String)> {
    let mut out = Vec::new();
    let mut todo = vec![(0, fs.len(), m.to_string())];
    while let Some((a, b, m)) = todo.pop() {
        if b - a == 1 {
            out.push((a, INPUTS, m));
            continue;
        }
        let mid = (a + b) / 2;
        for (a, b) in [(a, mid), (mid, b)] {
            match check(w, c, &fs[a..b], is) {
                Ok(v) => out.extend(v.into_iter().map(|x| (x.0 + a, x.1, x.2))),
                Err(m) => todo.push((a, b, m)),
            }
        }
    }
    out
}

/// The smallest function that still goes wrong in the same way, and an input that shows it.
fn shrink(w: &Work, c: &Config, f: &Func, is: &[Input], i: usize, m: String) -> (Func, usize, String) {
    let (mut f, mut i, mut m) = (f.clone(), i, m);
    let compiler = i == INPUTS;
    'again: loop {
        // All the simpler ones in one go: the first that goes wrong is the next to be made simpler.
        let all = simpler(&f);
        for part in all.chunks(if compiler { 1 } else { 100 }) {
            match check(w, c, part, is) {
                Ok(v) if !compiler => {
                    if let Some(b) = v.into_iter().next() {
                        (f, i, m) = (part[b.0].clone(), b.1, b.2);
                        continue 'again;
                    }
                }
                Err(e) if compiler && kind(&e) == kind(&m) => {
                    f = part[0].clone();
                    continue 'again;
                }
                Err(_) if !compiler => {
                    // One of them stops the compiler: one by one.
                    for g in part {
                        if let Ok(v) = check(w, c, std::slice::from_ref(g), is)
                            && let Some(b) = v.into_iter().next()
                        {
                            (f, i, m) = (g.clone(), b.1, b.2);
                            continue 'again;
                        }
                    }
                }
                _ => {}
            }
        }
        return (f, i, m);
    }
}
