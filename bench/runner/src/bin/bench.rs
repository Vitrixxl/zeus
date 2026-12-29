//! zeus-bench: compile time, code size and speed of every configuration, from the same bitcode.
use runner::build::{self, Bitcode, Built, Config};
use runner::json::{Json, obj};
use runner::manifest::{self, Program};
use runner::{cores, par_map, stats, work};
use std::collections::BTreeMap;
use std::io::Write;
use std::time::{Instant, SystemTime};

const HELP: &str = "\
usage: zeus-bench [options]
  --all               every program (default: the short subset)
  --only A,B*,float   these programs, patterns or families (int float vec cpp rust)
  --config C,C        configurations, the first one is the base (default: O3,zeus)
  --list              programs and configurations
  --jobs N            timings at once, each on its own fast core with its own L2 (default 5)
  --precise           up to 60 rounds, one timing at a time
  --details           compile time and code size of each program too
  --fresh             compile again even if the result is known
  --bitcode           only build the bitcode, print where it is
  --build             only compile, print the command that runs each program
  --compare A.json B.json   speed of B relative to A, no run
  -o FILE             JSON result (default bench/results/<date>.json, and last.json)
Speeds are ratios of user cycles to the base: 1.10 = 10 % faster. `~` = uncertain by more than 1 %.";

/// Uncertainty of a median above which a result is flagged.
const NOISY: f64 = 0.01;
/// Rounds stop once every configuration is below.
const GOOD: f64 = 0.004;

#[derive(Default, Clone)]
struct Cell {
    built: Built,
    error: String,
    /// Accepted though not equal to clang -O0's output: why.
    note: &'static str,
    seen: Vec<u128>,
    cycles: Vec<f64>,
    instrs: Vec<f64>,
    wall: Vec<f64>,
}

struct Row<'a> {
    p: &'a Program,
    cells: Vec<Cell>,
    error: String,
}

fn main() {
    runner::use_llvm();
    let mut o = Opts { jobs: 5, ..Default::default() };
    let mut configs = "O3,zeus".to_string();
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        let mut val = || args.next().unwrap_or_else(|| runner::die(&format!("{a} needs a value")));
        match a.as_str() {
            "--all" => o.all = true,
            "--only" => o.only = val(),
            "--config" => configs = val(),
            "--jobs" => o.jobs = val().parse().unwrap_or(1),
            "--precise" => (o.precise, o.jobs) = (true, 1),
            "--details" => o.details = true,
            "--fresh" => o.fresh = true,
            "--bitcode" => o.bitcode = true,
            "--build" => o.build = true,
            "--list" => o.list = true,
            "-o" => o.out = val(),
            "--compare" => {
                let (a, b) = (val(), val());
                return compare(&a, &b);
            }
            _ => {
                println!("{HELP}");
                std::process::exit(if a == "--help" || a == "-h" { 0 } else { 2 });
            }
        }
    }
    let programs = manifest::load();
    if o.list {
        for p in &programs {
            println!("{:<26} {:<6} {}", p.name, p.family, if p.default { "default" } else { "" });
        }
        println!("\nconfigurations: {}", build::KNOWN);
        println!("                zeus:OPTIONS   label=command {{in}} {{out}}   (or {{ins}} for all files at once)");
        return;
    }
    let chosen: Vec<&Program> = programs.iter().filter(|p| if o.only.is_empty() { o.all || p.default } else { manifest::matches(p, &o.only) }).collect();
    if chosen.is_empty() {
        runner::die("no program matches");
    }
    let start = Instant::now();
    let threads = std::thread::available_parallelism().map_or(8, |n| n.get());
    let bcs: Vec<Result<Bitcode, String>> = par_map(&chosen, threads, |_, p| build::bitcode(p));
    if o.bitcode {
        for (p, b) in chosen.iter().zip(&bcs) {
            match b {
                Ok(b) => b.units.iter().for_each(|u| println!("{} {}", p.name, u.display())),
                Err(e) => println!("{} FAILED {e}", p.name),
            }
        }
        return;
    }
    let configs: Vec<Config> = split_configs(&configs).iter().map(|c| build::config(c).unwrap_or_else(|e| runner::die(&e))).collect();

    // Compile everything first, so that no compiler runs next to a timing.
    let tasks: Vec<(usize, usize)> = (0..configs.len()).flat_map(|c| (0..chosen.len()).map(move |p| (p, c))).collect();
    let built = par_map(&tasks, cores::fast().len(), |_, &(p, c)| match &bcs[p] {
        Ok(b) => build::build(chosen[p], b, &configs[c], o.fresh),
        Err(e) => Err(format!("bitcode: {e}")),
    });
    if o.build {
        for (&(p, c), b) in tasks.iter().zip(&built) {
            let p = chosen[p];
            match b {
                Ok(b) => {
                    let quote = |s: &str| format!("'{}'", s.replace('\'', "'\\''"));
                    let args: Vec<String> = p.args.iter().map(|a| quote(a)).collect();
                    let input = p.stdin.as_ref().map_or(String::new(), |f| format!(" < {}", f.display()));
                    println!("{}\t{}\tcd {} && {} {}{input}", p.name, configs[c].name, build::scratch(p, b.exe.parent().unwrap()).display(), b.exe.display(), args.join(" "));
                }
                Err(e) => println!("{}\t{}\tfalse # {}", p.name, configs[c].name, e.lines().next().unwrap_or("")),
            }
        }
        return;
    }
    let mut rows: Vec<Row> = chosen.iter().map(|p| Row { p, cells: vec![Cell::default(); configs.len()], error: String::new() }).collect();
    for (&(p, c), b) in tasks.iter().zip(built) {
        match b {
            Ok(b) => rows[p].cells[c].built = b,
            Err(e) => rows[p].cells[c].error = e,
        }
    }
    let refs = par_map(&chosen, threads / 2, |i, p| match &bcs[i] {
        Ok(b) => build::reference(p, b),
        Err(e) => Err(e.clone()),
    });
    eprintln!("compiled in {:.0} s, timing {} programs on {} cores", start.elapsed().as_secs_f64(), rows.len(), o.jobs.min(cores::fast().len()));

    let slots: Vec<std::sync::Mutex<&mut Row>> = rows.iter_mut().map(std::sync::Mutex::new).collect();
    par_map(&slots, o.jobs.min(cores::fast().len()), |i, slot| {
        let mut row = slot.lock().unwrap();
        match &refs[i] {
            Ok(r) => time(&mut row, bcs[i].as_ref().ok(), &configs, r, &o),
            Err(e) => row.error = e.clone(),
        }
    });
    drop(slots);
    report(&rows, &configs, &o);
    let j = to_json(&rows, &configs);
    let dir = runner::root().join("bench/results");
    let _ = std::fs::create_dir_all(&dir);
    let secs = SystemTime::now().duration_since(SystemTime::UNIX_EPOCH).unwrap().as_secs();
    let path = if o.out.is_empty() { dir.join(format!("{secs}.json")) } else { o.out.clone().into() };
    for p in [path.clone(), dir.join("last.json")] {
        if let Ok(mut f) = std::fs::File::create(p) {
            let _ = writeln!(f, "{j}");
        }
    }
    println!("\n{:.0} s, {}", start.elapsed().as_secs_f64(), path.display());
}

#[derive(Default)]
struct Opts {
    all: bool,
    only: String,
    jobs: usize,
    precise: bool,
    details: bool,
    fresh: bool,
    bitcode: bool,
    build: bool,
    list: bool,
    out: String,
}

/// Commas separate configurations, except inside `zeus:…` options, where a new name must be a known one.
fn split_configs(s: &str) -> Vec<String> {
    let mut v: Vec<String> = Vec::new();
    for part in s.split(',') {
        let new = build::KNOWN.split(' ').any(|k| k == part) || part.starts_with("zeus:") || part.contains('=') && !part.starts_with('-');
        match v.last_mut() {
            Some(l) if !new && l.contains(':') => {
                l.push(',');
                l.push_str(part);
            }
            _ => v.push(part.to_string()),
        }
    }
    v
}

/// Runs every configuration in turn on one core until the medians are steady.
fn time(row: &mut Row, bc: Option<&Bitcode>, configs: &[Config], reference: &[u8], o: &Opts) {
    let core = cores::borrow();
    let dir = work().join("run").join(format!("{}-{}", std::process::id(), row.p.name));
    let cwd = build::scratch(row.p, &dir);
    let n = row.cells.len();
    // The default run must stay under a minute; a choice of programs may take its time.
    let (max, budget) = if o.precise { (60, 40.0) } else if o.only.is_empty() && !o.all { (15, 1.0) } else { (25, 2.2) };
    let mut spent = 0.0;
    for round in 0..max {
        for k in 0..n {
            let c = (k + round) % n;
            let cell = &mut row.cells[c];
            if !cell.error.is_empty() {
                continue;
            }
            let mut r = build::command(row.p, &cell.built.exe, &cwd);
            r.count = true;
            r.core = Some(core.id);
            let out = r.go();
            spent += out.wall;
            let got = build::output(row.p, &out);
            // An output already accepted is not examined again.
            let fresh = !cell.seen.contains(&runner::hash(&got));
            if out.timed_out() {
                cell.error = "too slow (time limit)".into();
            } else if !fresh {
            } else if let Some(note) = build::accept(&configs[c], reference, &got, row.p.tol, || bc.map_or(Vec::new(), |b| build::fused_references(row.p, b))) {
                cell.seen.push(runner::hash(&got));
                cell.note = note;
            } else {
                cell.error = if out.code < 0 { format!("WRONG: killed by signal {}", -out.code) } else { "WRONG output".into() };
                let _ = std::fs::write(cell.built.exe.with_file_name("wrong.out"), got);
            }
            // The first round only warms the caches up.
            if round > 0 {
                cell.cycles.push(out.cycles as f64);
                cell.instrs.push(out.instrs as f64);
                cell.wall.push(out.wall);
            }
        }
        let worst = row.cells.iter().filter(|c| c.error.is_empty()).map(|c| stats::spread(&c.cycles)).fold(0.0, f64::max);
        if round >= 4 && (worst < GOOD || spent > budget * n as f64) {
            break;
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
}

fn speed(base: &Cell, c: &Cell) -> Option<f64> {
    if !base.error.is_empty() || !c.error.is_empty() || base.cycles.is_empty() {
        return None;
    }
    let r = stats::median(&base.cycles) / stats::median(&c.cycles);
    r.is_finite().then_some(r)
}

fn noise(base: &Cell, c: &Cell) -> f64 {
    stats::spread(&base.cycles).hypot(stats::spread(&c.cycles))
}

fn families(rows: &[Row]) -> Vec<String> {
    let mut v: Vec<String> = Vec::new();
    for r in rows {
        if !v.contains(&r.p.family) {
            v.push(r.p.family.clone());
        }
    }
    v
}

fn report(rows: &[Row], configs: &[Config], o: &Opts) {
    let w = configs.iter().map(|c| c.name.len()).max().unwrap_or(0).max(9) + 2;
    let head = |t: &str, first: &str| {
        print!("\n{t:<28}{first:>10}");
        for c in &configs[1..] {
            print!("{:>w$}", c.name);
        }
        println!();
    };
    let mut failures = Vec::new();
    for fam in families(rows) {
        head(&format!("{fam}: speed"), &format!("{} ms", configs[0].name));
        let mut noisy = 0;
        for r in rows.iter().filter(|r| r.p.family == fam) {
            let b = &r.cells[0];
            print!("  {:<26}", r.p.name);
            if !r.error.is_empty() {
                println!("  {}", r.error.lines().next().unwrap_or(""));
                failures.push(format!("{}: {}", r.p.name, r.error));
                continue;
            }
            for (c, k) in configs.iter().zip(&r.cells) {
                if !k.error.is_empty() {
                    failures.push(format!("{} with {}: {}", r.p.name, c.name, k.error));
                }
            }
            if b.error.is_empty() { print!("{:>10.0}", stats::median(&b.wall) * 1e3) } else { print!("{:>10}", "failed") }
            for c in &r.cells[1..] {
                match speed(b, c) {
                    Some(s) => {
                        let bad = noise(b, c) > NOISY;
                        noisy += bad as usize;
                        print!("{:>w$}", format!("{}{s:.3}", if bad { "~" } else { "" }));
                    }
                    None if c.error.starts_with("WRONG") => print!("{:>w$}", "WRONG"),
                    None => print!("{:>w$}", if c.error.is_empty() { "-" } else { "no" }),
                }
            }
            println!();
        }
        line("geometric mean", rows, &fam, w, speed);
        line("instructions", rows, &fam, w, |b, c| (!b.instrs.is_empty() && !c.instrs.is_empty()).then(|| stats::median(&b.instrs) / stats::median(&c.instrs)));
        line("compile speed", rows, &fam, w, |b, c| ratio(b.built.compile, c.built.compile));
        line("code size (smaller = >1)", rows, &fam, w, |b, c| ratio(b.built.text, c.built.text));
        if noisy > 0 {
            println!("  {noisy} results marked ~ are uncertain by more than {:.0} %: run them again with --precise", NOISY * 100.0);
        }
    }
    if families(rows).len() > 1 {
        head("all", "");
        line("geometric mean", rows, "", w, speed);
        line("compile speed", rows, "", w, |b, c| ratio(b.built.compile, c.built.compile));
    }
    if o.details {
        head("compile ms / code KB", "");
        for r in rows {
            print!("  {:<26}{:>10}", r.p.name, "");
            for c in &r.cells {
                print!("{:>w$}", format!("{:.0}/{:.0}", c.built.compile * 1e3, c.built.text / 1024.0));
            }
            println!();
        }
    }
    let notes: Vec<String> = rows.iter().flat_map(|r| configs.iter().zip(&r.cells).filter(|(_, k)| !k.note.is_empty()).map(|(c, k)| format!("{} with {}: {}", r.p.name, c.name, k.note))).collect();
    if !notes.is_empty() {
        println!("\naccepted, though not equal to clang -O0:");
        notes.iter().for_each(|n| println!("  {n}"));
    }
    if !failures.is_empty() {
        println!("\n{} failures:", failures.len());
        for f in failures.iter().take(30) {
            println!("  {}", f.lines().take(3).collect::<Vec<_>>().join(" | "));
        }
    }
}

fn ratio(a: f64, b: f64) -> Option<f64> {
    (a > 0.0 && b > 0.0).then_some(a / b)
}

/// Geometric means over the programs that work in the base and in that configuration.
fn line(title: &str, rows: &[Row], fam: &str, w: usize, f: impl Fn(&Cell, &Cell) -> Option<f64>) {
    let mine: Vec<&Row> = rows.iter().filter(|r| fam.is_empty() || r.p.family == fam).collect();
    print!("  {title:<26}{:>10}", "");
    for c in 1..mine[0].cells.len() {
        let v: Vec<f64> = mine.iter().filter(|r| r.cells[0].error.is_empty() && r.cells[c].error.is_empty()).filter_map(|r| f(&r.cells[0], &r.cells[c])).collect();
        let s = if v.is_empty() {
            "-".into()
        } else if v.len() < mine.len() {
            format!("{:.3}/{}", stats::geomean(&v), v.len())
        } else {
            format!("{:.3}", stats::geomean(&v))
        };
        print!("{s:>w$}");
    }
    println!();
}

fn to_json(rows: &[Row], configs: &[Config]) -> Json {
    let mut v = Vec::new();
    for r in rows {
        for (c, k) in configs.iter().zip(&r.cells) {
            v.push(obj([
                ("program", r.p.name.as_str().into()),
                ("family", r.p.family.as_str().into()),
                ("config", c.name.as_str().into()),
                ("error", if r.error.is_empty() { k.error.as_str() } else { &r.error }.into()),
                ("note", k.note.into()),
                ("cycles", stats::median(&k.cycles).into()),
                ("spread", stats::spread(&k.cycles).into()),
                ("instructions", stats::median(&k.instrs).into()),
                ("wall_s", stats::median(&k.wall).into()),
                ("runs", (k.cycles.len() as f64).into()),
                ("compile_s", k.built.compile.into()),
                ("code_bytes", k.built.text.into()),
            ]));
        }
    }
    Json::Arr(v)
}

fn compare(a: &str, b: &str) {
    let load = |f: &str| -> BTreeMap<(String, String), Json> {
        let t = std::fs::read_to_string(f).unwrap_or_else(|e| runner::die(&format!("{f}: {e}")));
        let j = Json::parse(&t).unwrap_or_else(|| runner::die(&format!("{f}: not a result file")));
        j.arr().iter().map(|r| ((r.get("config").str().into(), r.get("program").str().into()), r.clone())).collect()
    };
    let (x, y) = (load(a), load(b));
    let mut by: BTreeMap<String, Vec<f64>> = BTreeMap::new();
    for (k, p) in &x {
        let Some(q) = y.get(k) else { continue };
        let r = p.get("cycles").num() / q.get("cycles").num();
        if !r.is_finite() {
            continue;
        }
        let doubt = p.get("spread").num().hypot(q.get("spread").num());
        by.entry(k.0.clone()).or_default().push(r);
        if (r - 1.0).abs() > doubt.max(NOISY) {
            println!("{:<18} {:<26} {r:>7.3}  +-{:.1} %", k.0, k.1, doubt * 100.0);
        }
    }
    for (c, v) in by {
        println!("{c:<18} geometric mean of {:<8} {:>7.3}", v.len(), stats::geomean(&v));
    }
}
