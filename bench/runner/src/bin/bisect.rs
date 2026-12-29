//! zeus-bisect: which file, which pass and which function make a program wrong.
use runner::build::{self, Config, Kind};
use runner::manifest::{self, Program};
use runner::proc::{Outcome, Run};
use std::ffi::OsString;
use std::path::{Path, PathBuf};

const HELP: &str = "\
usage: zeus-bisect PROGRAM|FILE... [--config C] [-- arguments of the program]
  PROGRAM   a name of zeus-bench --list, or files (.ll, .bc, .c, .cpp) that make one program
  --config  the failing configuration: zeus (default), zeus-O1, zeus:OPTIONS…
Compares with clang -O0. Finds the file, then with --passes=<n> the first pass that breaks it, and leaves the IR before
and after that pass in target/bench/bisect/<program>-<process>/.";

struct Case {
    p: Program,
    units: Vec<PathBuf>,
    link: Vec<String>,
    want: Vec<u8>,
    dir: PathBuf,
    /// The Zeus command, with {in} and {out}.
    command: Vec<String>,
    config: Config,
    /// Outputs of clang with FMA, when the configuration has it.
    fused: Vec<Vec<u8>>,
}

fn main() {
    runner::use_llvm();
    let (mut names, mut config, mut extra) = (Vec::new(), "zeus".to_string(), Vec::new());
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--config" => config = args.next().unwrap_or_default(),
            "--" => extra = args.by_ref().collect(),
            "-h" | "--help" => return println!("{HELP}"),
            _ => names.push(a),
        }
    }
    if names.is_empty() {
        runner::die(HELP);
    }
    let parsed = build::config(&config).unwrap_or_else(|e| runner::die(&e));
    let Kind::Command(command) = parsed.kind.clone() else { runner::die("--config: a Zeus configuration") };
    let label: String = names[0].rsplit('/').next().unwrap_or("").chars().map(|c| if c.is_alphanumeric() || "-_.".contains(c) { c } else { '_' }).collect();
    let dir = runner::work().join("bisect").join(format!("{label}-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let (p, units, link) = match manifest::load().into_iter().find(|p| names.len() == 1 && p.name == names[0]) {
        Some(mut p) => {
            let bc = build::bitcode(&p).unwrap_or_else(|e| runner::die(&e));
            if !extra.is_empty() {
                p.args = extra;
            }
            (p, bc.units, bc.link)
        }
        None => {
            let here = std::env::current_dir().unwrap();
            let p = Program { name: "files".into(), src: names.iter().map(|n| here.join(n)).collect(), args: extra, ..Default::default() };
            let units = p.src.iter().enumerate().map(|(i, f)| to_ir(f, &dir.join(format!("{i}.bc")))).collect();
            (p, units, vec!["-lm".into()])
        }
    };
    let mut c = Case { p, units, link, want: Vec::new(), dir, command, config: parsed, fused: Vec::new() };
    let all: Vec<usize> = (0..c.units.len()).collect();
    match c.output(&[], None) {
        Ok(w) => c.want = w,
        Err(e) => runner::die(&format!("clang -O0: {e}")),
    }
    if build::may_fuse(&c.config) {
        let command = std::mem::take(&mut c.command);
        let any: Vec<PathBuf> = c.units.iter().map(|u| build::unpinned(u).unwrap_or_else(|_| u.clone())).collect();
        let units = std::mem::replace(&mut c.units, any);
        for level in ["-O0", "-O1", "-O3"] {
            c.command = ["clang", level, "-w", "-march=native", "-c", "{in}", "-o", "{out}"].map(String::from).to_vec();
            c.fused.extend(c.output(&all, None));
        }
        c.command = command;
        c.units = units;
    }
    let Some(why) = c.fails(&all, None) else { return println!("nothing wrong with {config}") };
    println!("fails: {why}");

    // The file: halve the set compiled by Zeus, the others by clang.
    let mut set = all;
    while set.len() > 1 {
        let (a, b) = set.split_at(set.len() / 2);
        if c.fails(a, None).is_some() {
            set = a.to_vec();
        } else if c.fails(b, None).is_some() {
            set = b.to_vec();
        } else {
            break;
        }
    }
    println!("in: {}", set.iter().map(|&i| c.units[i].display().to_string()).collect::<Vec<_>>().join("\n    "));
    if set.len() > 1 {
        println!("these files are only wrong together; the pass is searched in the first one");
    }

    // The pass. `lo` is right, `hi` is wrong.
    if c.fails(&set, Some(0)).is_some() {
        println!("already wrong with --passes=0: the reader, a module pass, legalization or the code generator.\nshrink it: bench/zeus-fuzz reduce {} --config '{config}'", c.units[set[0]].display());
        return;
    }
    let mut hi = 1u64;
    while c.fails(&set, Some(hi)).is_none() {
        hi *= 4;
        if hi > 1 << 34 {
            println!("right with every counted pass: what --passes turns off is at fault (multi-versioning, threads)");
            return;
        }
    }
    let mut lo = hi / 4;
    while hi - lo > 1 {
        let mid = lo + (hi - lo) / 2;
        if c.fails(&set, Some(mid)).is_some() { hi = mid } else { lo = mid }
    }
    let why = c.fails(&set, Some(hi)).unwrap_or_default();
    let u = c.units[set[0]].clone();
    let note = c.compile(&u, &c.dir.join("last.o"), Some(hi)).text();
    println!("pass {hi}: {}", note.lines().find(|l| l.contains("last pass")).unwrap_or("(Zeus did not say which)"));
    println!("then: {why}");
    let mut files = Vec::new();
    for (n, name) in [(lo, "before.ll"), (hi, "after.ll")] {
        let f = c.dir.join(name);
        let mut a = c.line(&u, &f, Some(n));
        a.push("--emit-ll".into()); // after -c, which would undo it
        if Run::new(a).go().code == 0 {
            files.push(f);
        }
    }
    if let [a, b] = &files[..] {
        let d = Run::new(["diff".into(), "-U3".into(), a.clone().into_os_string(), b.clone().into_os_string()]).go();
        let d = String::from_utf8_lossy(&d.out).into_owned();
        println!("{} lines changed, diff {} {}", d.lines().filter(|l| l.starts_with(['+', '-'])).count(), a.display(), b.display());
        d.lines().skip(2).take(60).for_each(|l| println!("  {l}"));
    }
}

fn to_ir(f: &Path, out: &Path) -> PathBuf {
    match f.extension().and_then(|e| e.to_str()) {
        Some("ll" | "bc") => f.to_path_buf(),
        e => {
            let cc = if e == Some("c") { "clang" } else { "clang++" };
            let o = Run::new([cc.into(), "-O2".into(), "-Xclang".into(), "-disable-llvm-passes".into(), "-w".into(), "-emit-llvm".into(), "-c".into(), f.as_os_str().to_owned(), "-o".into(), out.as_os_str().to_owned()]).go();
            if o.code != 0 {
                runner::die(&o.text());
            }
            out.to_path_buf()
        }
    }
}

impl Case {
    fn line(&self, unit: &Path, out: &Path, passes: Option<u64>) -> Vec<OsString> {
        let mut a: Vec<OsString> = Vec::new();
        for x in &self.command {
            match x.as_str() {
                "{in}" | "{ins}" => a.push(unit.into()),
                "{out}" => a.push(out.into()),
                x => a.push(x.into()),
            }
        }
        if let Some(n) = passes {
            a.insert(1, format!("--passes={n}").into());
        }
        a
    }
    fn compile(&self, unit: &Path, out: &Path, passes: Option<u64>) -> Outcome {
        Run::new(self.line(unit, out, passes)).limit(300).go()
    }

    /// Output of the program with these files compiled by Zeus and the others by clang -O0.
    fn output(&self, by_zeus: &[usize], passes: Option<u64>) -> Result<Vec<u8>, String> {
        let mut a: Vec<OsString> = vec![if self.p.cpp() { "clang++" } else { "clang" }.into(), "-w".into(), "-fuse-ld=lld".into()];
        for (i, u) in self.units.iter().enumerate() {
            let (obj, o);
            if by_zeus.contains(&i) {
                obj = self.dir.join(format!("{i}.zeus.o"));
                o = self.compile(u, &obj, passes);
            } else {
                obj = self.dir.join(format!("{i}.ref.o"));
                o = if obj.exists() { Outcome::default() } else { Run::new(["clang".into(), "-O0".into(), "-w".into(), "-c".into(), u.as_os_str().to_owned(), "-o".into(), obj.as_os_str().to_owned()]).limit(300).go() };
            }
            if o.code != 0 {
                return Err(format!("the compiler fails: {}", o.text().lines().take(3).collect::<Vec<_>>().join(" ")));
            }
            a.push(obj.into());
        }
        let exe = self.dir.join("exe");
        a.extend(self.link.iter().map(OsString::from));
        a.extend(["-o".into(), exe.clone().into_os_string()]);
        let l = Run::new(a).go();
        if l.code != 0 {
            return Err(format!("link: {}", l.text().lines().next().unwrap_or("")));
        }
        let mut r = build::command(&self.p, &exe, &build::scratch(&self.p, &self.dir));
        r.limit = 60;
        Ok(build::output(&self.p, &r.go()))
    }

    /// What goes wrong, or None.
    fn fails(&self, by_zeus: &[usize], passes: Option<u64>) -> Option<String> {
        match self.output(by_zeus, passes) {
            Err(e) => Some(e),
            Ok(o) if build::accept(&self.config, &self.want, &o, self.p.tol, || self.fused.clone()).is_some() => None,
            Ok(o) => {
                let (w, g) = (String::from_utf8_lossy(&self.want).into_owned(), String::from_utf8_lossy(&o).into_owned());
                let d = w.lines().zip(g.lines()).find(|(a, b)| a != b);
                Some(d.map_or("output of another length".into(), |(a, b)| format!("`{b:.100}` instead of `{a:.100}`")))
            }
        }
    }
}
