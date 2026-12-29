//! Thousands of small functions over every kind of type, compiled by clang as they are and after `legal`, run on the same
//! inputs. Skipped without clang (`. outils/env.sh`). Files stay in `target/.../tmp/legal-<level>`: a second run only compiles
//! what changed.
mod r#gen;

use std::fmt::Write;
use std::path::Path;
use std::process::Command;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};
use zeus_ir::*;

/// The module after legal, with bodies for the operations that LLVM does not know.
fn legalize(name: &str, text: &str, names: &[String], target: &Target, errors: &mut Vec<String>) -> String {
    let mut m = zeus_ll::read(text.as_bytes()).unwrap_or_else(|e| panic!("{name}: {e}"));
    zeus_legal::libcalls(&mut m.ctx);
    for f in &mut m.funcs {
        let r = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            zeus_legal::run(&m.ctx, f, target)
                .and_then(|_| verify_func(&m.ctx, f).map_err(|e| format!("verifier: {e}")))
                .and_then(|_| zeus_legal::needs::check(&m.ctx, f, target))
        }));
        if let Err(e) = r.unwrap_or(Err("panic".into())) {
            let n = String::from_utf8_lossy(&m.ctx.name(f.sym)[2..]).parse::<usize>().unwrap();
            errors.push(format!("{n} {}: {e}", names[n]));
        }
    }
    let out = print(&m);
    if !out.contains("@zeus.") {
        return out;
    }
    let lines: Vec<&str> = out.lines().filter(|l| !(l.starts_with("declare") && l.contains("@zeus."))).collect();
    lines.join("\n") + "\n" + include_str!("made.ll")
}

fn compile(dir: &Path, name: &str, text: &str, march: &str) -> Result<(), String> {
    let (input, output) = (format!("{name}.ll"), format!("{name}.o"));
    // What did not change since the last run is still there.
    if dir.join(&output).exists() && std::fs::read_to_string(dir.join(&input)).is_ok_and(|old| old == text) {
        return Ok(());
    }
    _ = std::fs::remove_file(dir.join(&output));
    std::fs::write(dir.join(&input), text).unwrap();
    let args = ["-c", "-O1", "-w", "-ffp-contract=off", march, "-mcx16", &input, "-o", &output];
    let out = Command::new("clang").current_dir(dir).args(args).output().unwrap();
    if out.status.success() {
        return Ok(());
    }
    Err(format!("{name}: {}\n", String::from_utf8_lossy(&out.stderr).chars().take(1500).collect::<String>()))
}

const LEVELS: [(&str, &str, &str); 4] = [
    ("sse2", "-march=x86-64", "+cx16"),
    ("sse42", "-march=x86-64-v2", "+sse4.2,+popcnt,+cx16"),
    ("avx", "-march=sandybridge", "+avx,+popcnt,+cx16"),
    ("avx2", "-march=x86-64-v3", "+avx2,+fma,+f16c,+bmi,+bmi2,+lzcnt,+movbe,+popcnt,+cx16"),
];

fn group(dir: &Path, g: &str, text: &str, names: &[String], march: &str, target: &Target) -> Result<Vec<String>, String> {
    let mut errors = Vec::new();
    let z = legalize(g, text, names, target, &mut errors);
    if !errors.is_empty() {
        return Ok(errors);
    }
    compile(dir, &format!("{g}o"), &text.replace("@F_", "@o_"), march)?;
    compile(dir, &format!("{g}z"), &z.replace("@F_", "@z_"), march)?;
    let mut bad = compare(dir, g, names, ["o", "z"], &[format!("{g}o.o"), format!("{g}z.o")]).err().unwrap_or_default();
    if let Ok(zeus) = std::env::var("ZEUS") {
        // What only fails here is the code generator's.
        let mut text = text.replace("@F_", "@x_");
        let mut stubs = String::new();
        // A refusal names its function: go on without it.
        while let Err(e) = whole(&zeus, dir, &format!("{g}x"), &text, target) {
            bad += &e;
            let Some(n) = e.split("x_").nth(1).and_then(|r| r.split(':').next()).filter(|n| n.parse::<u32>().is_ok()) else { break };
            let from = text.find(&format!("define void @x_{n}(")).unwrap();
            let to = from + text[from..].find("\n}\n").unwrap() + 3;
            text.replace_range(from..to, "");
            stubs += &format!("void o_{n}(void*, const void*); void x_{n}(void* o, const void* i) {{ o_{n}(o, i); }}\n");
        }
        std::fs::write(dir.join(format!("{g}s.c")), stubs).unwrap();
        let objects = [format!("{g}o.o"), format!("{g}x.o"), format!("{g}s.c")];
        if let Err(e) = compare(dir, &format!("{g}-zeus"), names, ["o", "x"], &objects) {
            bad += &format!("through zeus: {e}");
        }
    }
    if bad.is_empty() { Ok(Vec::new()) } else { Err(bad) }
}

/// Compiles with the whole of Zeus, at -O0, for the features of the level and no more.
fn whole(zeus: &str, dir: &Path, name: &str, text: &str, target: &Target) -> Result<(), String> {
    std::fs::write(dir.join(format!("{name}.ll")), text).unwrap();
    let feat: Vec<String> = LEVELS.iter().filter(|l| Feat::NONE.parse(l.2) == target.feat).map(|l| l.2.to_string()).collect();
    let args = ["-O0".to_string(), format!("-mattr={}", feat[0]), "-c".into(), format!("{name}.ll"), "-o".into(), format!("{name}.o")];
    let out = Command::new(zeus).current_dir(dir).args(args).output().unwrap();
    if out.status.success() { Ok(()) } else { Err(format!("through zeus: refused: {}\n", String::from_utf8_lossy(&out.stderr).chars().take(600).collect::<String>())) }
}

/// Links the driver with two sets of functions, `<prefix>_<number>`, and runs it.
fn compare(dir: &Path, g: &str, names: &[String], sets: [&str; 2], objects: &[String]) -> Result<Vec<String>, String> {
    let mut table = String::new();
    for (p, a) in [(sets[0], "orig"), (sets[1], "zeus")] {
        for i in 0..names.len() {
            _ = writeln!(table, "void {p}_{i}(void*, const void*);");
        }
        _ = writeln!(table, "void (*const {a}[])(void*, const void*) = {{");
        for i in 0..names.len() {
            _ = write!(table, "{p}_{i},");
        }
        table += "};\n";
    }
    _ = writeln!(table, "const int count = {};\nconst char *const names[] = {{", names.len());
    for n in names {
        _ = writeln!(table, "{n:?},");
    }
    table += "};\n";
    std::fs::write(dir.join(format!("{g}t.c")), table).unwrap();
    let l = Command::new("clang").current_dir(dir).args(["driver.o", &format!("{g}t.c")]).args(objects).args(["-lm", "-lstdc++", "-o", g]).output().unwrap();
    if !l.status.success() {
        return Err(String::from_utf8_lossy(&l.stderr).to_string());
    }
    let r = Command::new(dir.join(g)).output().unwrap();
    let out = String::from_utf8_lossy(&r.stdout).to_string();
    if r.status.success() { Ok(Vec::new()) } else { Err(format!("{:?}\n{out}", r.status)) }
}

/// Calls between code compiled by LLVM and code that went through legal, both ways.
fn calls(level: usize) {
    let (name, march, feat) = LEVELS[level];
    let Some(dir) = prepare(name) else { return };
    let target = Target { feat: Feat::NONE.parse(feat), ..Default::default() };
    let (list, names) = r#gen::calls(700, 77);
    let join = |f: fn(&r#gen::Call) -> &str| {
        let mut lines: Vec<&str> = list.iter().flat_map(|c| f(c).lines()).collect();
        // One declaration of each intrinsic.
        let mut seen = std::collections::HashSet::new();
        lines.retain(|l| !l.starts_with("declare") || seen.insert(*l));
        lines.join("\n") + "\n"
    };
    let callers = join(|c| &c.caller) + "declare i32 @__gxx_personality_v0(...)\n";
    let callees = join(|c| &c.callee);
    let mut errors = Vec::new();
    let legal_callers = legalize("callers", &callers, &names, &target, &mut errors);
    let legal_callees = legalize("callees", &callees, &names, &target, &mut errors);
    assert!(errors.is_empty(), "{name}: {}", errors.join("\n"));
    let named = |t: &str, f: &str, c: &str| t.replace("@F_", &format!("@{f}_")).replace("@C_", &format!("@{c}_"));
    let files = [
        ("callers-o", named(&callers, "o", "co")),
        ("callees-o", named(&callees, "", "co")),
        ("callers-z", named(&legal_callers, "z", "co")),
        ("callers-y", named(&callers, "y", "cz")),
        ("callees-z", named(&legal_callees, "", "cz")),
    ];
    std::thread::scope(|s| {
        let all: Vec<_> = files.iter().map(|(n, t)| s.spawn(|| compile(&dir, n, t, march))).collect();
        all.into_iter().for_each(|t| t.join().unwrap().unwrap());
    });
    let objects = files.map(|f| format!("{}.o", f.0));
    let mut bad = String::new();
    for (g, sets) in [("calls-legal-to-llvm", ["o", "z"]), ("calls-llvm-to-legal", ["o", "y"])] {
        if let Err(e) = compare(&dir, g, &names, sets, &objects) {
            bad += &format!("{g}: {e}\n");
        }
    }
    std::fs::write(dir.join("va.c"), include_str!("va.c")).unwrap();
    let c = Command::new("clang").current_dir(&dir).args(["-c", "-O1", "va.c"]).status().unwrap();
    assert!(c.success());
    let (text, names) = r#gen::variadic(400);
    let z = legalize("variadic", &text, &names, &target, &mut errors);
    assert!(errors.is_empty(), "{name}: {}", errors.join("\n"));
    compile(&dir, "va-o", &text.replace("@F_", "@o_"), march).unwrap();
    compile(&dir, "va-z", &z.replace("@F_", "@z_"), march).unwrap();
    if let Err(e) = compare(&dir, "variadic", &names, ["o", "z"], &["va.o".into(), "va-o.o".into(), "va-z.o".into()]) {
        bad += &e;
    }
    assert!(bad.is_empty(), "{name}: {}", bad.chars().take(20000).collect::<String>());
}

/// Every shape of shuffle against its definition. With `ZEUS=<path of the compiler>`, also through the whole of it, at -O0: what fails
/// there alone is the code generator's.
fn shuffles(level: usize) {
    let (name, march, feat) = LEVELS[level];
    let Some(dir) = prepare(name) else { return };
    let target = Target { feat: Feat::NONE.parse(feat), ..Default::default() };
    let (text, names, list) = r#gen::shuffles(9);
    let mut errors = Vec::new();
    let z = legalize("shuffles", &text, &names, &target, &mut errors);
    assert!(errors.is_empty(), "{name}: {}", errors.join("\n"));
    std::fs::write(dir.join("shuffle.c"), include_str!("shuffle.c")).unwrap();
    let mut table = String::from("struct shuffle { void (*f)(void*, const void*); const char* name; int size, lanes, count; const signed short* mask; };\n");
    for (i, s) in list.iter().enumerate() {
        _ = writeln!(table, "void F_{i}(void*, const void*); static const signed short m{i}[] = {{{}}};", s.mask.iter().map(|m| m.to_string()).collect::<Vec<_>>().join(","));
    }
    table += "const struct shuffle all[] = {\n";
    for (i, s) in list.iter().enumerate() {
        _ = writeln!(table, "{{F_{i}, {:?}, {}, {}, {}, m{i}}},", names[i], s.size, s.lanes, s.mask.len());
    }
    _ = writeln!(table, "}};\nconst int count = {};", list.len());
    std::fs::write(dir.join("shuffle-table.c"), table).unwrap();
    compile(&dir, "shuffles-legal", &z, march).unwrap();
    let mut ways = vec!["shuffles-legal"];
    if let Ok(zeus) = std::env::var("ZEUS") {
        whole(&zeus, &dir, "shuffles-zeus", &text, &target).unwrap();
        ways.push("shuffles-zeus");
    }
    let mut bad = String::new();
    for way in ways {
        let l = Command::new("clang").current_dir(&dir).args(["-w", "-O1", "shuffle.c", "shuffle-table.c", &format!("{way}.o"), "-o", way]).output().unwrap();
        assert!(l.status.success(), "{}", String::from_utf8_lossy(&l.stderr));
        let r = Command::new(dir.join(way)).output().unwrap();
        if !r.status.success() {
            bad += &format!("{way}: {:?}\n{}", r.status, String::from_utf8_lossy(&r.stdout));
        }
    }
    eprintln!("{name}: {} shuffles", list.len());
    assert!(bad.is_empty(), "{name}: {bad}");
}

/// A place for the files of a level, with the driver compiled. `None` without clang.
fn prepare(name: &str) -> Option<std::path::PathBuf> {
    if Command::new("clang").arg("--version").output().is_err() {
        eprintln!("clang not found: skipped");
        return None;
    }
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("legal-{name}"));
    std::fs::create_dir_all(&dir).unwrap();
    // Two tests can come here at once.
    static ONE: Mutex<()> = Mutex::new(());
    let _guard = ONE.lock();
    std::fs::write(dir.join("driver.c"), include_str!("driver.c")).unwrap();
    assert!(Command::new("clang").current_dir(&dir).args(["-c", "-O1", "driver.c"]).status().unwrap().success());
    Some(dir)
}

fn run_level(level: usize) {
    let (name, march, feat) = LEVELS[level];
    let Some(dir) = prepare(name) else { return };
    let target = Target { feat: Feat::NONE.parse(feat), ..Default::default() };
    let groups = r#gen::all();
    let next = AtomicUsize::new(0);
    let report = Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(4, |n| n.get().min(8)) {
            s.spawn(|| {
                while let Some((text, names)) = groups.get(next.fetch_add(1, Ordering::Relaxed)) {
                    let g = format!("g{}", groups.iter().position(|x| std::ptr::eq(&x.1, names)).unwrap());
                    match group(&dir, &g, text, names, march, &target) {
                        Ok(errors) => report.lock().unwrap().extend(errors.into_iter().map(|e| format!("{g}: {e}"))),
                        Err(e) => report.lock().unwrap().push(format!("{g}: {e}")),
                    }
                }
            });
        }
    });
    let mut bad = report.into_inner().unwrap();
    bad.sort();
    eprintln!("{name}: {} functions", groups.iter().map(|g| g.1.len()).sum::<usize>());
    assert!(bad.is_empty(), "{} groups or functions:\n{}", bad.len(), bad.join("\n").chars().take(60000).collect::<String>());
}

#[test]
fn sse2() {
    run_level(0);
}
#[test]
fn sse42() {
    run_level(1);
}
#[test]
fn avx() {
    run_level(2);
}
#[test]
fn avx2() {
    run_level(3);
}
#[test]
fn calls_sse2() {
    calls(0);
}
#[test]
fn calls_sse42() {
    calls(1);
}
#[test]
fn calls_avx() {
    calls(2);
}
#[test]
fn calls_avx2() {
    calls(3);
}
#[test]
fn shuffles_sse2() {
    shuffles(0);
}
#[test]
fn shuffles_sse42() {
    shuffles(1);
}
#[test]
fn shuffles_avx() {
    shuffles(2);
}
#[test]
fn shuffles_avx2() {
    shuffles(3);
}
