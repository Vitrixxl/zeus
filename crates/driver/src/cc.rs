//! `zeus-cc` and `zeus-c++`: clang reads the sources, Zeus optimizes and links. Given only objects, as rustc does when
//! this is its linker, any `cc` will do.
use std::os::unix::fs::symlink;
use std::path::PathBuf;
use std::process::Command;

const SOURCES: &[&str] = &["c", "cc", "cpp", "cxx", "c++", "C", "CPP", "m", "mm", "i", "ii", "S", "s", "cppm"];

fn find(names: &[&str]) -> Option<PathBuf> {
    let path = std::env::var_os("PATH")?;
    names.iter().find_map(|n| std::env::split_paths(&path).map(|d| d.join(n)).find(|p| p.is_file()))
}

pub fn run(args: Vec<String>, cpp: bool) -> Result<i32, String> {
    let mut previous = "";
    let mut has_source = false;
    for a in &args {
        let file = !a.starts_with('-') && !matches!(previous, "-o" | "-MF" | "-MT" | "-MQ" | "-include" | "-I" | "-L");
        has_source |= file && a.rsplit_once('.').is_some_and(|(_, e)| SOURCES.contains(&e));
        has_source |= a == "-x" || a == "-E";
        previous = a;
    }
    let has = |o: &str| args.iter().any(|a| a == o);
    let compile_only = ["-c", "-S", "-E", "-M", "-MM", "-fsyntax-only"].iter().any(|o| has(o));
    let clang = std::env::var_os(if cpp { "ZEUS_CLANGXX" } else { "ZEUS_CLANG" })
        .map(PathBuf::from)
        .or_else(|| find(&[if cpp { "clang++" } else { "clang" }]));
    // The linker found as `ld` in a directory of ours, the one way every compiler driver knows.
    let dir = std::env::temp_dir().join(format!("zeus-cc-{}", std::process::id()));
    let ld = dir.join("ld");
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let me = std::env::current_exe().map_err(|e| e.to_string())?;
    symlink(&me, &ld).map_err(|e| format!("{}: {e}", ld.display()))?;

    let level = args.iter().rev().find_map(|a| a.strip_prefix("-O"));
    let optimizes = level.is_some_and(|l| l != "0");
    // Clang's own profile options, understood by build systems, done by Zeus on the whole program.
    let ours = |a: &str| ["-fuse-ld=", "-flto", "-fprofile-generate", "-fprofile-use", "-fprofile-instr-"].iter().any(|o| a.starts_with(o));
    let mut linker_options = Vec::new();
    for a in &args {
        let (name, value) = a.split_once('=').unwrap_or((a, "zeus.prof"));
        match name {
            "-fprofile-generate" | "-fprofile-instr-generate" => linker_options.push("--instrument".to_string()),
            "-fprofile-use" | "-fprofile-instr-use" => linker_options.push(format!("--profile={value}")),
            _ => {}
        }
    }
    let mut command;
    if has_source || (clang.is_some() && compile_only) {
        let clang = clang.ok_or("clang is needed to read C and C++ sources: put it on the PATH, or name it in ZEUS_CLANG")?;
        command = Command::new(clang);
        command.args(args.iter().filter(|a| !ours(a)));
        if !has("-E") && !has("-S") {
            command.arg("-flto");
            if optimizes {
                command.args(["-Xclang", "-disable-llvm-passes"]);
            }
        }
        if !compile_only {
            command.arg(format!("--ld-path={}", ld.display()));
        }
        command.arg("-Wno-unused-command-line-argument");
    } else {
        let names: &[&str] = if cpp { &["c++", "g++", "clang++"] } else { &["cc", "gcc", "clang"] };
        command = Command::new(find(names).ok_or("no C compiler driver found to run the linker")?);
        command.arg("-B").arg(&dir);
        command.args(args.iter().filter(|a| !ours(a)));
    }
    if let Some(l) = level.filter(|l| matches!(*l, "0" | "1" | "2" | "3"))
        && !compile_only
    {
        command.arg(format!("-Wl,-plugin-opt=O{l}"));
    }
    if let Some(cpu) = args.iter().rev().find_map(|a| a.strip_prefix("-march="))
        && !compile_only
    {
        command.arg(format!("-Wl,-plugin-opt=mcpu={cpu}"));
    }
    if !compile_only {
        command.args(linker_options.iter().map(|o| format!("-Wl,-plugin-opt=zeus={o}")));
    }
    let status = command.status().map_err(|e| format!("{}: {e}", command.get_program().to_string_lossy()));
    let _ = std::fs::remove_dir_all(&dir);
    Ok(status?.code().unwrap_or(1))
}
