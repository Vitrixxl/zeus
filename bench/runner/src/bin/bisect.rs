//! zeus-bisect: which file, which pass and which function make a program wrong.
use runner::build::{self, Config, Kind};
use runner::manifest::{self, Program};
use runner::proc::{Outcome, Run};
use std::ffi::OsString;
use std::path::{Path, PathBuf};

const HELP: &str = "\
usage: zeus-bisect PROGRAM|FILE... [--config C] [--brief] [-- arguments of the program]
  PROGRAM   a name of zeus-bench --list, or files (.ll, .bc, .c, .cpp) that make one program
  --config  the failing configuration, zeus-O1, zeus:OPTIONS… (default: the first level that fails)
  --brief   one line of a table: file | configuration | what is wrong | crate at fault | pass
Compares with clang -O0. Finds the file, then with --passes=<n> the first pass that breaks it, and leaves the IR before
and after that pass in target/bench/bisect/<program>-<process>/. The crate at fault: the IR after the pass goes through clang -O0;
right there means that x64 or legal is wrong, wrong there means the pass.";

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
    /// No main: the test is that it compiles.
    library: bool,
}

fn main() {
    runner::use_llvm();
    let (mut names, mut config, mut extra, mut brief) = (Vec::new(), String::new(), Vec::new(), false);
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--config" => config = args.next().unwrap_or_default(),
            "--brief" => brief = true,
            "--" => extra = args.by_ref().collect(),
            "-h" | "--help" => return println!("{HELP}"),
            _ => names.push(a),
        }
    }
    if names.is_empty() {
        runner::die(HELP);
    }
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
    let levels: Vec<String> = if config.is_empty() { ["zeus-O0", "zeus-O1", "zeus-O2", "zeus", "zeus-native"].map(String::from).to_vec() } else { vec![config] };
    let has_main = |u: &PathBuf| u.extension().is_none_or(|e| e != "ll") || std::fs::read_to_string(u).is_ok_and(|t| t.lines().any(|l| l.starts_with("define") && l.contains("@main(")));
    let library = !units.iter().any(has_main);
    let mut c = Case { p, units, link, want: Vec::new(), dir, command: Vec::new(), config: build::config("O0").unwrap(), fused: Vec::new(), library };
    match c.output(&[], None) {
        Ok(w) => c.want = w,
        Err(e) => runner::die(&format!("clang -O0: {e}")),
    }
    let all: Vec<usize> = (0..c.units.len()).collect();
    for level in &levels {
        c.set(level);
        if let Some(why) = c.fails(&all, None) {
            let f = c.search(all, &why, brief);
            if brief {
                println!("| {} | {level} | {} | {} | {} |", names[0].rsplit('/').next().unwrap_or(""), why.replace('|', "/"), f.owner, f.pass);
            } else {
                println!("AT FAULT: {}", f.owner);
            }
            std::process::exit(1);
        }
    }
    if brief {
        println!("| {} | {} | right | - | - |", names[0].rsplit('/').next().unwrap_or(""), levels.join(" "));
    } else {
        println!("nothing wrong with {}", levels.join(", "));
    }
}

struct Found {
    owner: String,
    pass: String,
}

/// The crate a panic message points into.
fn panicked(why: &str) -> Option<String> {
    let at = why.split("crates/").nth(1)?;
    Some(format!("{} ({})", at.split('/').next()?, at.split([' ', '\n']).next()?.trim_end_matches(':')))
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
    fn set(&mut self, level: &str) {
        self.config = build::config(level).unwrap_or_else(|e| runner::die(&e));
        self.fused.clear();
        if build::may_fuse(&self.config) {
            let any: Vec<PathBuf> = self.units.iter().map(|u| build::unpinned(u).unwrap_or_else(|_| u.clone())).collect();
            let units = std::mem::replace(&mut self.units, any);
            let all: Vec<usize> = (0..units.len()).collect();
            for level in ["-O0", "-O1", "-O3"] {
                self.command = ["clang", level, "-w", "-march=native", "-c", "{in}", "-o", "{out}"].map(String::from).to_vec();
                self.fused.extend(self.output(&all, None));
            }
            self.units = units;
        }
        let Kind::Command(command) = self.config.kind.clone() else { runner::die("--config: a Zeus configuration") };
        self.command = command;
    }

    /// Finds the file, the pass and the crate. Says what it finds as it goes, unless `brief`.
    fn search(&self, all: Vec<usize>, why: &str, brief: bool) -> Found {
        macro_rules! say { ($($t:tt)*) => { if !brief { println!($($t)*) } } }
        say!("fails with {}: {why}", self.config.name);
        // The file: halve the set compiled by Zeus, the others by clang.
        let mut set = all;
        while set.len() > 1 {
            let (a, b) = set.split_at(set.len() / 2);
            if self.fails(a, None).is_some() {
                set = a.to_vec();
            } else if self.fails(b, None).is_some() {
                set = b.to_vec();
            } else {
                break;
            }
        }
        let unit = set[0];
        say!("in: {}", set.iter().map(|&i| self.units[i].display().to_string()).collect::<Vec<_>>().join("\n    "));
        if set.len() > 1 {
            say!("these files are only wrong together; the pass is searched in the first one");
        }
        if let Some(o) = panicked(why) {
            return Found { owner: o, pass: "crash".into() };
        }
        // Zeus's own verifier knows best: a pass that leaves invalid IR is at fault whatever comes out in the end.
        let mut a = self.line(&self.units[unit], &self.dir.join("verify.o"), None);
        a.push("--verify".into());
        let t = Run::new(a).limit(120).go().text();
        if let Some((_, r)) = t.split_once("invalid IR after ") {
            let r = r.lines().next().unwrap_or("");
            say!("invalid IR after {r}");
            return Found { owner: r.split([' ', ':']).next().unwrap_or("?").into(), pass: format!("invalid IR after {}", r.split(':').next().unwrap_or("")) };
        }
        let none = |owner: &str, pass: &str| Found { owner: owner.into(), pass: pass.into() };

        // The pass. `lo` is right, `hi` is wrong.
        if self.fails(&set, Some(0)).is_some() {
            say!("already wrong with --passes=0");
            let ir = self.dir.join("after.ll");
            return match self.emit(unit, 0, &ir).map(|_| self.by_clang(unit, &ir)) {
                Some(None) => Found { owner: self.back_end(unit, &ir), pass: "none".into() },
                Some(Some(w)) => {
                    say!("the IR is already wrong for clang: {w}");
                    none("ll, bc or ipo", "none")
                }
                None => none("? (no IR written)", "none"),
            };
        }
        let mut hi = 1u64;
        while self.fails(&set, Some(hi)).is_none() {
            hi *= 4;
            if hi > 1 << 34 {
                say!("right with every counted pass: what --passes turns off is at fault (multi-versioning, threads)");
                return none("nest (multiversion) or driver", "uncounted");
            }
        }
        let mut lo = hi / 4;
        while hi - lo > 1 {
            let mid = lo + (hi - lo) / 2;
            if self.fails(&set, Some(mid)).is_some() { hi = mid } else { lo = mid }
        }
        let then = self.fails(&set, Some(hi)).unwrap_or_default();
        let note = self.compile(&self.units[unit], &self.dir.join("last.o"), Some(hi)).text();
        let pass = note.lines().find_map(|l| l.strip_prefix("last pass: ")).unwrap_or("?").to_string();
        say!("pass {hi}: {pass}\nthen: {then}");
        let (before, after) = (self.dir.join("before.ll"), self.dir.join("after.ll"));
        if let Some(o) = panicked(&then) {
            return Found { owner: o, pass };
        }
        if self.emit(unit, lo, &before).is_none() || self.emit(unit, hi, &after).is_none() {
            return Found { owner: "? (no IR written)".into(), pass };
        }
        if !brief {
            let d = Run::new(["diff".into(), "-U3".into(), before.clone().into_os_string(), after.clone().into_os_string()]).go();
            let d = String::from_utf8_lossy(&d.out).into_owned();
            println!("{} lines changed, diff {} {}", d.lines().filter(|l| l.starts_with(['+', '-'])).count(), before.display(), after.display());
            d.lines().skip(2).take(60).for_each(|l| println!("  {l}"));
        }
        // The control: LLVM must agree with the IR of just before, or its verdict means nothing.
        if let Some(w) = self.by_clang(unit, &before) {
            say!("clang -O0 is already wrong on the IR before that pass: {w}");
            return Found { owner: "? (an earlier pass, the printer, or undefined behaviour)".into(), pass };
        }
        let owner = match self.by_clang(unit, &after) {
            Some(w) => {
                say!("clang -O0 is wrong on the IR after that pass too: {w}");
                pass.split(' ').next().unwrap_or("?").to_string()
            }
            None => self.back_end(unit, &after),
        };
        Found { owner, pass }
    }

    /// The IR of one file after n passes.
    fn emit(&self, unit: usize, passes: u64, to: &Path) -> Option<()> {
        let mut a = self.line(&self.units[unit], to, Some(passes));
        a.push("--emit-ll".into()); // after -c, which would undo it
        (Run::new(a).limit(120).go().code == 0).then_some(())
    }

    /// What goes wrong when clang -O0 compiles this IR in place of the file.
    fn by_clang(&self, unit: usize, ir: &Path) -> Option<String> {
        let mut other = Case { p: self.p.clone(), units: self.units.clone(), link: self.link.clone(), want: self.want.clone(), dir: self.dir.join("clang"), command: Vec::new(), config: self.config.clone(), fused: self.fused.clone(), library: self.library };
        let _ = std::fs::create_dir_all(&other.dir);
        other.units[unit] = ir.to_path_buf();
        other.command = ["clang", "-O0", "-w", "-c", "{in}", "-o", "{out}"].map(String::from).to_vec();
        other.fails(&[unit], None)
    }

    /// The IR is right: legal or x64. The example of crates/legal writes what legal makes of it.
    fn back_end(&self, unit: usize, ir: &Path) -> String {
        let root = runner::root();
        let target = root.join("target/bench/zeus");
        let o = Run::new(["cargo".into(), "build".into(), "-q".into(), "--example".into(), "legal".into(), "--manifest-path".into(), root.join("crates/legal/Cargo.toml").into_os_string(), "--target-dir".into(), target.clone().into_os_string()]).limit(300).go();
        let tool = target.join("debug/examples/legal");
        if o.code != 0 && !tool.exists() {
            return "x64 or legal".into();
        }
        let out = self.dir.join("legal.ll");
        if Run::new([tool.into_os_string(), ir.as_os_str().to_owned(), out.clone().into_os_string()]).go().code != 0 {
            return "x64 or legal".into();
        }
        if self.by_clang(unit, &out).is_some() { "legal".into() } else { "x64".into() }
    }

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
        if self.library {
            return Ok(Vec::new());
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
