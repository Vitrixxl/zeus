//! Sources to bitcode, and bitcode to executables, once per configuration. Results are kept in target/bench.
use crate::json::{Json, obj};
use crate::manifest::Program;
use crate::proc::{Outcome, Run};
use crate::{cores, hash, hash_file, root, work};
use std::ffi::OsString;
use std::path::{Path, PathBuf};
use std::sync::OnceLock;

/// Change it when the meaning of what is cached changes.
const FORMAT: &str = "5";

pub struct Bitcode {
    pub units: Vec<PathBuf>,
    /// What the linker needs besides the objects.
    pub link: Vec<String>,
    pub key: u128,
}

fn mkdir(p: &Path) {
    std::fs::create_dir_all(p).unwrap_or_else(|e| crate::die(&format!("{}: {e}", p.display())));
}

fn fail(what: &str, o: &Outcome) -> String {
    let t = o.text();
    let t: Vec<&str> = t.lines().filter(|l| !l.trim().is_empty()).take(12).collect();
    format!("{what}: exit {}: {}", o.code, t.join("\n    "))
}

/// The bitcode every configuration starts from: `clang -O2 -Xclang -disable-llvm-passes`, or what rustc hands to LLVM.
pub fn bitcode(p: &Program) -> Result<Bitcode, String> {
    let mut id = format!("{FORMAT}{:?}{:?}{:?}{}", p.src, p.cflags, p.ldflags, p.krate).into_bytes();
    for s in &p.src {
        id.extend(hash_file(s).to_le_bytes());
    }
    if !p.krate.is_empty() {
        let rust = root().join("corpus/rust");
        for f in [format!("src/bin/{}.rs", p.krate), "Cargo.lock".into(), "Cargo.toml".into(), "to-bitcode.sh".into()] {
            id.extend(hash_file(&rust.join(f)).to_le_bytes());
        }
    }
    let key = hash(&id);
    let dir = work().join("bc").join(&p.name).join(format!("{:016x}", key as u64));
    let list = dir.join("units");
    if !list.exists() {
        let tmp = work().join("bc").join(&p.name).join(format!("tmp-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&tmp);
        mkdir(&tmp);
        if p.krate.is_empty() {
            let mut names = Vec::new();
            for (i, s) in p.src.iter().enumerate() {
                let name = format!("{i:03}-{}.bc", s.file_stem().unwrap().to_string_lossy());
                let cxx = !matches!(s.extension().and_then(|e| e.to_str()), Some("c"));
                let mut a: Vec<OsString> = vec![if cxx { "clang++" } else { "clang" }.into()];
                a.extend(["-O2", "-Xclang", "-disable-llvm-passes", "-w", "-emit-llvm", "-c"].map(OsString::from));
                // Old programs: what used to be warnings.
                a.extend(["implicit-int", "implicit-function-declaration", "incompatible-pointer-types", "int-conversion", "return-mismatch", "narrowing"].map(|w| OsString::from(format!("-Wno-{w}"))));
                a.extend(p.cflags.iter().map(OsString::from));
                a.extend([s.into(), "-o".into(), tmp.join(&name).into()]);
                let o = Run::new(a).cwd(&p.dir).limit(300).go();
                if o.code != 0 {
                    return Err(fail(&format!("{}", s.display()), &o));
                }
                names.push(name);
            }
            std::fs::write(tmp.join("units"), names.join("\n")).unwrap();
            std::fs::write(tmp.join("link"), p.ldflags.join("\n")).unwrap();
        } else {
            let o = Run::new([root().join("corpus/rust/to-bitcode.sh").into_os_string(), (&p.krate).into(), (&tmp).into()]).limit(900).go();
            if o.code != 0 {
                return Err(fail("to-bitcode.sh", &o));
            }
        }
        if std::fs::rename(&tmp, &dir).is_err() {
            let _ = std::fs::remove_dir_all(&tmp); // another process was faster
        }
    }
    let read = |f: &str| std::fs::read_to_string(dir.join(f)).unwrap_or_default();
    Ok(Bitcode {
        units: read("units").lines().map(|l| dir.join(l)).collect(),
        link: read("link").lines().map(String::from).collect(),
        key,
    })
}

#[derive(Clone, Debug)]
pub struct Config {
    pub name: String,
    pub kind: Kind,
}

#[derive(Clone, Debug)]
pub enum Kind {
    Clang { level: String, native: bool, lto: bool, pgo: bool },
    /// Any command; `{in}` = one bitcode file, `{ins}` = all of them, `{out}` = the object file.
    Command(Vec<String>),
    /// Zeus in place of the linker, as people use it: it gets the bitcode in files called `.o`, and compiles the whole program. The binary, its options.
    Linker(PathBuf, Vec<String>),
}

/// The newest `zeus` binary, or $ZEUS.
pub fn zeus() -> Option<PathBuf> {
    static F: OnceLock<Option<PathBuf>> = OnceLock::new();
    F.get_or_init(|| {
        if let Some(f) = std::env::var_os("ZEUS") {
            return Some(PathBuf::from(f));
        }
        // `coord` is where the coordinator builds.
        ["release", "fast", "coord/release", "coord/fast"]
            .iter()
            .map(|d| root().join("target").join(d).join("zeus"))
            .filter(|p| p.exists())
            .max_by_key(|p| p.metadata().and_then(|m| m.modified()).ok())
    })
    .clone()
}

pub const KNOWN: &str = "O0 O1 O2 O3 Os native lto lto-native pgo max llc zeus zeus-O0 zeus-O1 zeus-O2 zeus-native zeus-wp zeus-wp-native zeus-ld zeus-ld-plain zeus-ld-native";

/// `O3`, `zeus-O2`…, `zeus:OPTIONS`, or `label=command {in} {out}`.
pub fn config(s: &str) -> Result<Config, String> {
    let clang = |level: &str, native, lto, pgo| Kind::Clang { level: level.into(), native, lto, pgo };
    let fd = |opts: &str, whole: bool| {
        let f = zeus().ok_or("no zeus binary: build it, or set ZEUS=path")?;
        let mut v = vec![f.to_string_lossy().into_owned()];
        v.extend(crate::proc::words(opts));
        v.extend(["-c", if whole { "{ins}" } else { "{in}" }, "-o", "{out}"].map(String::from));
        Ok::<_, String>(Kind::Command(v))
    };
    let kind = match s {
        "O0" | "O1" | "O2" | "O3" | "Os" => clang(&format!("-{s}"), false, false, false),
        "O0-native" | "O1-native" => clang(&format!("-{}", &s[..2]), true, false, false),
        "native" => clang("-O3", true, false, false),
        "lto" => clang("-O3", false, true, false),
        "lto-native" => clang("-O3", true, true, false),
        "pgo" => clang("-O3", false, false, true),
        "max" => clang("-O3", true, true, true),
        "llc" => Kind::Command(crate::proc::words("llc -O2 -relocation-model=pic -filetype=obj {in} -o {out}")),
        "zeus" => fd("-O3", false)?,
        "zeus-O0" | "zeus-O1" | "zeus-O2" => fd(&s[4..], false)?,
        "zeus-native" => fd("-O3 -march=native", false)?,
        "zeus-wp" => fd("-O3 --exe", true)?,
        "zeus-wp-native" => fd("-O3 --exe -march=native", true)?,
        // `plain`: without Zeus's memory allocator, to know what comes from the compiler.
        "zeus-ld" | "zeus-ld-plain" | "zeus-ld-native" => {
            let mut o = vec!["-plugin-opt=O3"];
            match &s[7..] {
                "-plain" => o.push("-plugin-opt=zeus=--no-alloc"),
                "-native" => o.push("-plugin-opt=mcpu=native"),
                _ => {}
            }
            Kind::Linker(zeus().ok_or("no zeus binary: build it, or set ZEUS=path")?, o.into_iter().map(String::from).collect())
        }
        _ => {
            if let Some(o) = s.strip_prefix("zeus:") {
                fd(o, false)?
            } else if let Some((l, c)) = s.split_once('=') {
                return Ok(Config { name: l.into(), kind: Kind::Command(crate::proc::words(c)) });
            } else {
                return Err(format!("unknown configuration {s} (known: {KNOWN}, zeus:OPTIONS, label=command {{in}} {{out}})"));
            }
        }
    };
    Ok(Config { name: s.into(), kind })
}

#[derive(Clone, Debug, Default)]
pub struct Built {
    pub exe: PathBuf,
    /// Seconds to compile on one core at 5 GHz: user cycles, which the load of the machine changes little, plus time in the kernel.
    /// Linking is left out, except with LTO.
    pub compile: f64,
    /// Bytes of code in the executable.
    pub text: f64,
}

const HZ: f64 = 5e9;

fn effort(o: &Outcome) -> f64 {
    if o.cycles > 0 { o.cycles as f64 / HZ + o.sys } else { o.cpu }
}

/// Bitcode without the processor written in its attributes, so that -march=native applies.
pub fn unpinned(bc: &Path) -> Result<PathBuf, String> {
    let out = bc.with_extension("any.bc");
    if out.exists() {
        return Ok(out);
    }
    let o = Run::new(["llvm-dis".into(), bc.as_os_str().to_owned(), "-o".into(), "-".into()]).go();
    if o.code != 0 {
        return Err(fail("llvm-dis", &o));
    }
    let mut t = String::with_capacity(o.out.len());
    for l in String::from_utf8_lossy(&o.out).lines() {
        if l.starts_with("attributes #") {
            for w in l.split(' ') {
                if !["\"target-cpu\"=", "\"target-features\"=", "\"tune-cpu\"="].iter().any(|k| w.starts_with(k)) {
                    t.push_str(w);
                    t.push(' ');
                }
            }
        } else {
            t.push_str(l);
        }
        t.push('\n');
    }
    let ll = bc.with_extension(format!("any.{}.ll", std::process::id()));
    std::fs::write(&ll, t).map_err(|e| e.to_string())?;
    let tmp = ll.with_extension("bc");
    let o = Run::new(["llvm-as".into(), ll.as_os_str().to_owned(), "-o".into(), tmp.clone().into_os_string()]).go();
    let _ = std::fs::remove_file(&ll);
    if o.code != 0 {
        return Err(fail("llvm-as", &o));
    }
    std::fs::rename(&tmp, &out).map_err(|e| e.to_string())?;
    Ok(out)
}

/// Sum of the executable sections of an ELF file.
fn text_size(p: &Path) -> f64 {
    let Ok(d) = std::fs::read(p) else { return f64::NAN };
    let u = |o: usize, n: usize| d.get(o..o + n).map_or(0, |b| b.iter().rev().fold(0u64, |a, &x| a << 8 | x as u64)) as usize;
    let (off, size, n) = (u(0x28, 8), u(0x3a, 2), u(0x3c, 2));
    (0..n).map(|i| off + i * size).filter(|&s| u(s + 8, 8) & 4 != 0).map(|s| u(s + 32, 8) as f64).sum()
}

fn arg(s: impl Into<OsString>) -> OsString {
    s.into()
}

/// Builds the program, or finds it in the cache.
pub fn build(p: &Program, bc: &Bitcode, c: &Config, fresh: bool) -> Result<Built, String> {
    let tool = match &c.kind {
        Kind::Clang { .. } => 0x23_1_7,
        Kind::Command(v) => {
            let f = Path::new(&v[0]);
            if f.is_absolute() { hash_file(f) } else { 0 }
        }
        Kind::Linker(f, _) => hash_file(f),
    };
    let trained = if let Kind::Clang { pgo: true, .. } = c.kind { format!("{:?}{:?}", train_args(p), p.stdin) } else { String::new() };
    let key = hash(format!("{FORMAT}{:x}{:?}{tool:x}{trained}", bc.key, c.kind).as_bytes()) as u64;
    let base = work().join("exe").join(&p.name);
    let dir = base.join(format!("{key:016x}"));
    let meta = dir.join("meta.json");
    if fresh {
        let _ = std::fs::remove_dir_all(&dir);
    }
    if let Some(j) = std::fs::read_to_string(&meta).ok().and_then(|s| Json::parse(&s)) {
        if !j.get("error").str().is_empty() {
            return Err(j.get("error").str().to_string());
        }
        // Results of before 15:00 on 2026-12-29 were processor time, not comparable: compiled again.
        if j.get("effort").num() > 0.0 {
            return Ok(Built { exe: dir.join("exe"), compile: j.get("effort").num(), text: j.get("text").num() });
        }
        let _ = std::fs::remove_dir_all(&dir);
    }
    prune(&base);
    let tmp = base.join(format!("tmp-{key:016x}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    mkdir(&tmp);
    let r = make(p, bc, c, &tmp);
    let j = match &r {
        Ok((compile, text)) => obj([("config", c.name.as_str().into()), ("effort", (*compile).into()), ("text", (*text).into())]),
        Err(e) => obj([("config", c.name.as_str().into()), ("error", e.as_str().into())]),
    };
    let _ = std::fs::write(tmp.join("meta.json"), j.to_string());
    if std::fs::rename(&tmp, &dir).is_err() {
        let _ = std::fs::remove_dir_all(&tmp);
    }
    r.map(|(compile, text)| Built { exe: dir.join("exe"), compile, text })
}

/// Old builds of Zeus pile up: forget what was not used for two days beyond the 24 newest.
fn prune(base: &Path) {
    let Ok(it) = std::fs::read_dir(base) else { return };
    let mut v: Vec<_> = it.flatten().filter_map(|e| Some((e.metadata().ok()?.modified().ok()?, e.path()))).collect();
    v.sort();
    let n = v.len().saturating_sub(24);
    for (t, p) in &v[..n] {
        if t.elapsed().is_ok_and(|d| d.as_secs() > 2 * 86400) {
            let _ = std::fs::remove_dir_all(p);
        }
    }
}

fn train_args(p: &Program) -> &[String] {
    if p.train.is_empty() { &p.args } else { &p.train }
}

fn make(p: &Program, bc: &Bitcode, c: &Config, dir: &Path) -> Result<(f64, f64), String> {
    let core = cores::borrow();
    let timed = |argv: Vec<OsString>, what: &str| -> Result<f64, String> {
        // Short compiles are repeated, the best one counts.
        let mut best = f64::INFINITY;
        let mut total = 0.0;
        for _ in 0..5 {
            let mut r = Run::new(argv.clone()).limit(300);
            r.core = Some(core.id);
            r.count = true;
            let o = r.go();
            if o.code != 0 {
                return Err(fail(what, &o));
            }
            best = best.min(effort(&o));
            total += o.wall;
            if total > 0.4 {
                break;
            }
        }
        Ok(best)
    };
    let obj_of = |i: usize| dir.join(format!("{i}.o"));
    let mut objs: Vec<PathBuf> = Vec::new();
    let mut compile = 0.0;
    let mut extra: Vec<OsString> = Vec::new();
    match &c.kind {
        Kind::Clang { level, native, lto, pgo } => {
            let units: Vec<PathBuf> = if *native { bc.units.iter().map(|u| unpinned(u)).collect::<Result<_, _>>()? } else { bc.units.clone() };
            let mut flags = vec![arg(level.as_str())];
            if *native {
                flags.push(arg("-march=native"));
            }
            if *pgo {
                // Instrument, train, merge.
                let gdir = dir.join("gen");
                mkdir(&gdir);
                let mut gen_objs = Vec::new();
                for (i, u) in units.iter().enumerate() {
                    let o = gdir.join(format!("{i}.o"));
                    let mut a = vec![arg("clang")];
                    a.extend(flags.iter().cloned());
                    a.extend([arg("-w"), arg("-fprofile-generate"), arg("-c"), u.into(), arg("-o"), o.clone().into()]);
                    let r = Run::new(a).limit(300).go();
                    if r.code != 0 {
                        return Err(fail("clang -fprofile-generate", &r));
                    }
                    gen_objs.push(o);
                }
                let exe = gdir.join("exe");
                link(p, bc, &gen_objs, &exe, &[arg("-fprofile-generate")])?;
                let raw = gdir.join("%m.profraw");
                let mut t = p.clone();
                t.args = train_args(p).to_vec();
                let mut r = command(&t, &exe, &scratch(p, &gdir));
                r.env.push(("LLVM_PROFILE_FILE".into(), raw.to_string_lossy().into_owned()));
                let o = r.go();
                if o.code < 0 {
                    return Err(fail("training run", &o));
                }
                let prof = dir.join("prof");
                let mut a = vec![arg("llvm-profdata"), arg("merge"), arg("-o"), prof.clone().into()];
                a.extend(std::fs::read_dir(&gdir).unwrap().flatten().map(|e| e.path()).filter(|p| p.extension().is_some_and(|e| e == "profraw")).map(|p| p.into_os_string()));
                let o = Run::new(a).go();
                if o.code != 0 {
                    return Err(fail("llvm-profdata", &o));
                }
                let _ = std::fs::remove_dir_all(&gdir);
                let mut f = arg("-fprofile-use=");
                f.push(&prof);
                flags.push(f);
            }
            for (i, u) in units.iter().enumerate() {
                let mut a = vec![arg("clang")];
                a.extend(flags.iter().cloned());
                if *lto {
                    a.push(arg("-flto"));
                }
                a.extend([arg("-w"), arg("-c"), u.into(), arg("-o"), obj_of(i).into()]);
                compile += timed(a, "clang")?;
                objs.push(obj_of(i));
            }
            if *lto {
                extra = flags;
                extra.push(arg("-flto"));
            }
        }
        Kind::Command(v) => {
            let whole = v.iter().any(|x| x == "{ins}");
            for i in 0..if whole { 1 } else { bc.units.len() } {
                let mut a = Vec::new();
                for x in v {
                    match x.as_str() {
                        "{ins}" => a.extend(bc.units.iter().map(|u| u.clone().into_os_string())),
                        "{in}" => a.push(bc.units[i].clone().into()),
                        "{out}" => a.push(obj_of(i).into()),
                        x => a.push(arg(x)),
                    }
                }
                compile += timed(a, &c.name)?;
                objs.push(obj_of(i));
            }
        }
        Kind::Linker(..) => {}
    }
    if let Kind::Linker(zeus, opts) = &c.kind {
        let ld = dir.join("zeus-ld");
        let mut links = vec![(zeus.clone(), ld.clone())];
        links.extend(bc.units.iter().enumerate().map(|(i, u)| (u.clone(), obj_of(i))));
        for (from, to) in links {
            std::os::unix::fs::symlink(&from, &to).map_err(|e| format!("{}: {e}", to.display()))?;
        }
        objs.extend((0..bc.units.len()).map(obj_of));
        let mut path = arg("--ld-path=");
        path.push(&ld);
        extra.push(path);
        extra.extend(opts.iter().map(|o| arg(format!("-Wl,{o}"))));
    }
    let exe = dir.join("exe");
    let at_link = link(p, bc, &objs, &exe, &extra)?;
    if !extra.is_empty() {
        compile += at_link;
    }
    for o in objs {
        let _ = std::fs::remove_file(o);
    }
    Ok((compile, text_size(&exe)))
}

fn link(p: &Program, bc: &Bitcode, objs: &[PathBuf], exe: &Path, extra: &[OsString]) -> Result<f64, String> {
    let mut a = vec![arg(if p.cpp() { "clang++" } else { "clang" }), arg("-w")];
    // (The last word belongs to Zeus when it is the linker; it calls the same one for the end of the work.)
    if !extra.iter().any(|x| x.to_string_lossy().starts_with("--ld-path=")) {
        a.push(arg("-fuse-ld=lld"));
    }
    a.extend(extra.iter().cloned());
    a.extend(objs.iter().map(|o| o.into()));
    a.extend(bc.link.iter().map(arg));
    a.extend([arg("-o"), exe.into()]);
    let mut r = Run::new(a).limit(600);
    r.count = true;
    r.env.push(("ZEUS_LINKER".into(), "/usr/bin/ld.lld".into()));
    let o = r.go();
    if o.code != 0 { Err(fail("link", &o)) } else { Ok(effort(&o)) }
}

/// Whether this configuration may fuse multiplications and additions, which changes the last digits legitimately.
pub fn may_fuse(c: &Config) -> bool {
    match &c.kind {
        Kind::Clang { native, .. } => *native,
        Kind::Linker(..) => true,
        // Above -O1, Zeus also writes versions of loops for processors with FMA, chosen when the program runs.
        Kind::Command(v) => {
            let has = |k: &str| v.iter().any(|x| x.starts_with(k));
            has("-march=") || has("-mcpu=") || has("-mattr=") || v[0].ends_with("zeus") && !has("-O0") && !has("-O1")
        }
    }
}

/// How an output of this configuration can be accepted: `Some("")` = as clang -O0's, `Some(why)` = only as FMA allows.
/// `fused` gives clang's own outputs with FMA, computed when needed.
pub fn accept(c: &Config, want: &[u8], got: &[u8], tol: f64, fused: impl Fn() -> Vec<Vec<u8>>) -> Option<&'static str> {
    if crate::same_output(want, got, tol) {
        return Some("");
    }
    if !may_fuse(c) {
        return None;
    }
    if crate::same_but_rounding(want, got, tol) {
        return Some("last digits differ, as FMA allows");
    }
    let near = |f: &Vec<u8>| crate::same_output(f, got, tol) || crate::same_but_rounding(f, got, tol);
    fused().iter().any(near).then_some("equal to clang -O0, -O1 or -O3 with -march=native, not to -O0 without FMA")
}

/// A directory to run in, with the program's data files.
pub fn scratch(p: &Program, under: &Path) -> PathBuf {
    let d = under.join("run");
    mkdir(&d);
    for f in &p.files {
        let _ = std::os::unix::fs::symlink(f, d.join(f.file_name().unwrap()));
    }
    d
}

pub fn command(p: &Program, exe: &Path, cwd: &Path) -> Run {
    let mut r = Run::new(std::iter::once(exe.as_os_str().to_owned()).chain(p.args.iter().map(OsString::from))).cwd(cwd).limit(60);
    r.stdin = p.stdin.clone();
    r.merge = false;
    r
}

/// What is compared: exit code, standard output and error, minus the lines that may change.
pub fn output(p: &Program, o: &Outcome) -> Vec<u8> {
    let mut v = format!("exit {}\n", o.code).into_bytes();
    for part in [&o.out, &o.err] {
        if p.drop.is_empty() {
            v.extend(part.iter());
        } else {
            for l in part.split_inclusive(|&c| c == b'\n') {
                let s = String::from_utf8_lossy(l);
                if !p.drop.iter().any(|d| s.contains(d.as_str())) {
                    v.extend(l);
                }
            }
        }
    }
    v
}

/// Output of the program compiled by `clang -O0` from the same bitcode, kept once known.
pub fn reference(p: &Program, bc: &Bitcode) -> Result<Vec<u8>, String> {
    reference_by(p, bc, "O0")
}

/// Outputs of clang with FMA: what a configuration that fuses may give too.
pub fn fused_references(p: &Program, bc: &Bitcode) -> Vec<Vec<u8>> {
    ["O0-native", "O1-native", "native"].iter().filter_map(|c| reference_by(p, bc, c).ok()).collect()
}

fn reference_by(p: &Program, bc: &Bitcode, by: &str) -> Result<Vec<u8>, String> {
    let salt = if by == "O0" { "" } else { by };
    let key = hash(format!("{salt}{FORMAT}{:x}{:?}{:?}{:?}{:?}", bc.key, p.args, p.stdin, p.files, p.drop).as_bytes()) as u64;
    let f = work().join("ref").join(format!("{}-{key:016x}", p.name));
    if let Ok(d) = std::fs::read(&f) {
        return Ok(d);
    }
    let b = build(p, bc, &config(by)?, false)?;
    let mut r = command(p, &b.exe, &scratch(p, b.exe.parent().unwrap()));
    r.limit = 120;
    let o = r.go();
    if o.code < 0 {
        return Err(fail(&format!("reference run (clang -{by})"), &o));
    }
    let v = output(p, &o);
    mkdir(&work().join("ref"));
    let _ = std::fs::write(&f, &v);
    Ok(v)
}

/// Compiles bitcode files to one object, untimed. For the tools that look for wrong code.
pub fn object(c: &Config, inputs: &[PathBuf], out: &Path, limit: u32) -> Outcome {
    let mut a: Vec<OsString> = Vec::new();
    match &c.kind {
        Kind::Clang { level, native, .. } => {
            a.extend([arg("clang"), arg(level.as_str()), arg("-w"), arg("-c")]);
            if *native {
                a.push(arg("-march=native"));
            }
            a.extend(inputs.iter().map(|i| i.into()));
            a.extend([arg("-o"), out.into()]);
        }
        Kind::Command(v) => {
            for x in v {
                match x.as_str() {
                    "{in}" | "{ins}" => a.extend(inputs.iter().map(|i| i.into())),
                    "{out}" => a.push(out.into()),
                    x => a.push(arg(x)),
                }
            }
        }
        // One object is not a program: only the programs of `zeus-bench` and `zeus-check programs` go through the linker.
        Kind::Linker(zeus, _) => {
            a.extend([zeus.into(), arg("-c")]);
            a.extend(inputs.iter().map(|i| i.into()));
            a.extend([arg("-o"), out.into()]);
        }
    }
    Run::new(a).limit(limit).go()
}
