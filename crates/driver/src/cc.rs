//! `zeus-cc` and `zeus-c++`: clang reads the sources, Zeus optimizes and links. Given only objects, as rustc does when
//! this is its linker, any `cc` will do if there is no clang.
//!
//! `-c` writes bitcode under the name of an object, for the whole program to be optimized at the link. `-fno-lto` writes a real object
//! instead, compiled by Zeus on its own: for `nm`, `objcopy`, `ld -r`, or a link by somebody else.
use crate::{link, note, pipeline};
use std::io::Write;
use std::os::unix::fs::symlink;
use std::path::PathBuf;
use std::process::{Command, Stdio};

const SOURCES: &[&str] = &["c", "cc", "cpp", "cxx", "c++", "C", "CPP", "m", "mm", "i", "ii", "S", "s", "cppm"];

fn find(names: &[&str]) -> Option<PathBuf> {
    let path = std::env::var_os("PATH")?;
    names.iter().find_map(|n| std::env::split_paths(&path).map(|d| d.join(n)).find(|p| p.is_file()))
}

/// What LLVM's own passes must do to the code, or nothing does it.
fn needs_llvm(a: &str) -> bool {
    let sanitizers = ["address", "thread", "memory", "hwaddress", "leak", "dataflow", "fuzzer", "type", "realtime", "numerical"];
    match a.split_once('=') {
        Some(("-fsanitize", l)) => l.split(',').any(|s| sanitizers.iter().any(|x| s.starts_with(x))),
        Some(("-fsanitize-coverage" | "-fxray-instrument", _)) => true,
        _ => matches!(a, "-pg" | "--coverage" | "-coverage" | "-fprofile-arcs" | "-ftest-coverage" | "-fcoverage-mapping")
            || a.starts_with("-finstrument-functions"),
    }
}

/// Whether clang is asked for objects of C or C++, or for the program itself: not for a precompiled header, a module, dependencies, or a mere
/// check, and not for assembly, whose preprocessing receives the same options.
fn only_compiles(args: &[String], sources: &[PathBuf]) -> bool {
    let others = ["-E", "-S", "-M", "-MM", "-fsyntax-only", "--precompile", "-emit-ast", "--analyze", "-emit-llvm"];
    let language = |l: &str| matches!(l, "c" | "c++" | "cpp-output" | "c++-cpp-output" | "none");
    let mut languages = args.iter().zip(args.iter().skip(1)).filter(|p| p.0 == "-x").map(|p| &p.1[..]);
    let mut joined = args.iter().filter(|a| *a != "-x" && !a.starts_with("-xc") || a.contains("header") || a.contains("module")).filter_map(|a| a.strip_prefix("-x"));
    let extension = |s: &PathBuf| s.extension().is_some_and(|e| matches!(e.to_str(), Some("c" | "cc" | "cpp" | "cxx" | "c++" | "C" | "CPP" | "i" | "ii")));
    !args.iter().any(|a| others.contains(&&a[..]) || a.starts_with("-save-temps") || a.starts_with("--save-temps")) && languages.all(language) && joined.all(language) && sources.iter().all(extension)
}

/// Clang, and the option that makes a C++ compiler of it when there is no `clang++`.
fn clang(cpp: bool) -> Option<(PathBuf, Option<&'static str>)> {
    let alone = |p: PathBuf| (p, None);
    if cpp {
        let own = std::env::var_os("ZEUS_CLANGXX").map(PathBuf::from).or_else(|| find(&["clang++"])).map(alone);
        return own.or_else(|| clang(false).map(|c| (c.0, Some("--driver-mode=g++"))));
    }
    std::env::var_os("ZEUS_CLANG").map(PathBuf::from).or_else(|| find(&["clang"])).map(alone)
}

/// Bitcode whose coroutines are cut in ordinary functions, by the passes LLVM has for it: Zeus has none. `None` when there are no coroutines.
pub fn without_coroutines(data: &[u8]) -> Result<Option<Vec<u8>>, String> {
    let name = b"llvm.coro.begin";
    // Names are whole bytes in the string table.
    if !pipeline::is_bitcode(data) || !data.windows(name.len()).any(|w| w == name) {
        return Ok(None);
    }
    let (clang, _) = clang(false).ok_or("clang is needed to compile coroutines: put it on the PATH, or name it in ZEUS_CLANG")?;
    let error = |e: std::io::Error| format!("{}: {e}", clang.display());
    let mut child = Command::new(&clang)
        .args(["-O0", "-w", "-c", "-Xclang", "-emit-llvm-bc", "-x", "ir", "-", "-o", "-"])
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .map_err(error)?;
    let mut input = child.stdin.take().unwrap();
    let out = std::thread::scope(|s| {
        s.spawn(move || input.write_all(data));
        child.wait_with_output()
    });
    let out = out.map_err(error)?;
    if out.status.success() { Ok(Some(out.stdout)) } else { Err("clang could not compile the coroutines".into()) }
}

/// Replaces the bitcode clang wrote as objects by what Zeus makes of it.
fn to_objects(outputs: &[PathBuf], options: &pipeline::Options) -> Result<(), String> {
    for path in outputs {
        let name = path.display().to_string();
        let data = std::fs::read(path).map_err(|e| format!("{name}: {e}"))?;
        if pipeline::is_bitcode(&data) {
            let seen = pipeline::Seen { visible: &|_| true, native: &|_| false, shared: &|_| false };
            let data = without_coroutines(&data)?.unwrap_or(data);
            let object = pipeline::whole_program(&[(&name, &data)], options, &seen).inspect_err(|_| {
                // Not what was asked for: the next `make` would take it for done.
                let _ = std::fs::remove_file(path);
            })?;
            std::fs::write(path, object).map_err(|e| format!("{name}: {e}"))?;
        }
    }
    Ok(())
}

/// An option that asks for AVX-512 (or for what came with it: AVX10, AMX), unless a later one takes it back.
fn avx512<'a>(option: &'a str, after: &[String]) -> Option<&'a str> {
    let name = option.strip_prefix("-m")?;
    let back = |a: &String| a.strip_prefix("-mno-").is_some_and(|n| n == name || n == "avx512f" && name.starts_with("avx512"));
    (["avx512", "avx10", "amx-"].iter().any(|n| name.starts_with(n)) && !after.iter().any(back)).then_some(option)
}

pub fn run(given: Vec<String>, cpp: bool) -> Result<i32, String> {
    // Response files are read to know what is asked, then passed on as they are.
    let args = link::expand(given.clone(), 0)?;
    let mut previous = "";
    let mut has_source = false;
    let mut output = None;
    let mut sources = Vec::new();
    for a in &args {
        if previous == "-o" {
            output = Some(PathBuf::from(a));
        } else if let Some(o) = a.strip_prefix("-o").filter(|o| !o.is_empty() && !o.starts_with("bjc")) {
            output = Some(PathBuf::from(o));
        }
        let file = !a.starts_with('-') && !matches!(previous, "-o" | "-MF" | "-MT" | "-MQ" | "-include" | "-I" | "-L");
        if file && a.rsplit_once('.').is_some_and(|(_, e)| SOURCES.contains(&e)) {
            has_source = true;
            sources.push(PathBuf::from(a));
        }
        has_source |= a == "-x" || a == "-E";
        previous = a;
    }
    let has = |o: &str| args.iter().any(|a| a == o);
    // Refused now, as by a compiler without AVX-512, projects do without it. Later, at its first intrinsic, their build would fail.
    let assembly = !sources.is_empty() && sources.iter().all(|s| s.extension().is_some_and(|e| e == "s" || e == "S"));
    if !assembly && let Some(o) = args.iter().enumerate().find_map(|(i, a)| avx512(a, &args[i + 1..])) {
        return Err(format!("{o}: AVX-512 is not supported"));
    }
    let mut compile_only = ["-c", "-S", "-E", "-M", "-MM", "-fsyntax-only", "--precompile", "-emit-ast", "--analyze"].iter().any(|o| has(o));
    // A header alone is precompiled: with options for the linker, clang would see two outputs.
    compile_only |= sources.is_empty() && args.iter().any(|a| !a.starts_with('-') && [".h", ".hh", ".hpp", ".hxx", ".h++", ".H"].iter().any(|e| a.ends_with(e)));
    let clang = clang(cpp);
    // The linker found as `ld` in a directory of ours, the one way every compiler driver knows.
    let dir = std::env::temp_dir().join(format!("zeus-cc-{}", std::process::id()));
    let ld = dir.join("ld");
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let me = std::env::current_exe().map_err(|e| e.to_string())?;
    symlink(&me, &ld).map_err(|e| format!("{}: {e}", ld.display()))?;

    // Something to link, or only a question (`--version`, `-print-prog-name=ld`...), or neither.
    let level = args.iter().rev().find_map(|a| a.strip_prefix("-O"));
    let optimizes = level.is_some_and(|l| l != "0");
    // Clang's own profile options, understood by build systems, done by Zeus on the whole program.
    let ours = |a: &str| ["-fuse-ld=", "-flto", "-fprofile-generate", "-fprofile-use", "-fprofile-instr-", "-fno-lto"].iter().any(|o| a.starts_with(o));
    let mut linker_options = Vec::new();
    for a in &args {
        let (name, value) = a.split_once('=').unwrap_or((a, "zeus.prof"));
        // `-fprofile-generate=folder` and `-fprofile-use=folder`, as clang and gcc have them, or a file.
        let folder = || PathBuf::from(value).join("zeus.prof").display().to_string();
        let value = &match name {
            "-fprofile-generate" if a.contains('=') => {
                let _ = std::fs::create_dir_all(value);
                folder()
            }
            "-fprofile-use" | "-fprofile-instr-use" => {
                let file = if std::path::Path::new(value).is_dir() { PathBuf::from(folder()) } else { value.into() };
                // Whole: the link may run elsewhere.
                std::path::absolute(&file).unwrap_or(file).display().to_string()
            }
            _ => value.to_string(),
        };
        match name {
            "-fprofile-generate" | "-fprofile-instr-generate" => linker_options.push(format!("--instrument={value}")),
            // The linker that finishes the work.
            "-fuse-ld" => linker_options.push(format!("--linker={value}")),
            "-fprofile-use" | "-fprofile-instr-use" => linker_options.push(format!("--profile={value}")),
            _ => {}
        }
    }
    let mut command;
    if has_source || clang.is_some() {
        let (clang, mode) = clang.ok_or("clang is needed to read C and C++ sources: put it on the PATH, or name it in ZEUS_CLANG")?;
        command = Command::new(clang);
        command.args(mode);
        command.args(given.iter().filter(|a| !ours(a)));
        // A processor that has it, `native` maybe: the headers must not choose it.
        if !assembly && args.iter().any(|a| a.starts_with("-march=")) {
            command.arg("-mno-avx512f");
        }
        if !has("-E") && !has("-S") {
            let ours = optimizes && !args.iter().any(|a| needs_llvm(a));
            if ours || !only_compiles(&args, &sources) {
                command.arg("-flto");
            } else {
                // The summary that `-flto` adds after LLVM's passes crashes clang 23 at -O0 on a module with an ifunc. But this option
                // replaces what clang is asked to do, whatever it is.
                command.args(["-Xclang", "-emit-llvm-bc"]);
            }
            if ours {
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
        command.args(given.iter().filter(|a| !ours(a)));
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
    let code = status?.code().unwrap_or(1);
    let alone = args.iter().rev().find(|a| a.starts_with("-flto") || *a == "-fno-lto").is_some_and(|a| a == "-fno-lto");
    let notes: Vec<String> = linker_options.iter().filter(|o| o.starts_with("--profile=")).cloned().collect();
    if code == 0 && has("-c") && !has("-emit-llvm") && (alone || !notes.is_empty()) {
        let outputs = match output {
            Some(o) => vec![o],
            None => sources.iter().map(|s| PathBuf::from(s.file_name().unwrap_or_default()).with_extension("o")).collect(),
        };
        let number = level.map(|l| if l == "0" { 0 } else { l.parse().unwrap_or(2).min(3) });
        let cpu = args.iter().rev().find_map(|a| a.strip_prefix("-march=")).map(String::from);
        if alone {
            to_objects(&outputs, &pipeline::Options { level: number.unwrap_or(0), cpu, extra: notes, ..Default::default() })?;
        } else {
            for path in outputs {
                let error = |e: std::io::Error| format!("{}: {e}", path.display());
                let data = std::fs::read(&path).map_err(error)?;
                if pipeline::is_bitcode(&data) {
                    std::fs::write(&path, note::add(&data, &notes)).map_err(error)?;
                }
            }
        }
    }
    Ok(code)
}
