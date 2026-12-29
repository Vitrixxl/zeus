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
    let mut table = String::new();
    for (p, a) in [("o", "orig"), ("z", "zeus")] {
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
    if !errors.is_empty() {
        return Ok(errors);
    }
    compile(dir, &format!("{g}o"), &text.replace("@F_", "@o_"), march)?;
    compile(dir, &format!("{g}z"), &z.replace("@F_", "@z_"), march)?;
    let files = [format!("{g}t.c"), format!("{g}o.o"), format!("{g}z.o")];
    let l = Command::new("clang").current_dir(dir).arg("driver.o").args(files).args(["-lm", "-o", g]).output().unwrap();
    if !l.status.success() {
        return Err(String::from_utf8_lossy(&l.stderr).to_string());
    }
    let r = Command::new(dir.join(g)).output().unwrap();
    let out = String::from_utf8_lossy(&r.stdout).to_string();
    if r.status.success() { Ok(errors) } else { Err(format!("{:?}\n{out}", r.status)) }
}

fn run_level(level: usize) {
    let (name, march, feat) = LEVELS[level];
    if Command::new("clang").arg("--version").output().is_err() {
        return eprintln!("clang not found: skipped");
    }
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("legal-{name}"));
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("driver.c"), include_str!("driver.c")).unwrap();
    assert!(Command::new("clang").current_dir(&dir).args(["-c", "-O1", "driver.c"]).status().unwrap().success());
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
