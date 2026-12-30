//! `zeus-ld`: takes the arguments of `ld`, compiles all the bitcode of the program as one, and lets a real linker finish.
//!
//! That is how a language uses Zeus without knowing it: whatever emits bitcode objects (`clang -flto`, `rustc
//! -Clinker-plugin-lto`, `ldc2 -flto=full`...) only needs its linker replaced.
use crate::{ar, cc, elf, jobs, note, pipeline, words};
use zeus_ir::util::{Map, Set};
use std::borrow::Cow;
use std::path::{Path, PathBuf};
use std::process::Command;

/// Options of `ld` followed by a separate value.
const WITH_VALUE: &[&str] = &[
    "-o", "-m", "-z", "-e", "-u", "-T", "-L", "-l", "-h", "-I", "-R", "-F", "-f", "-y", "-Y", "-A", "-b", "-c", "-G", "-a", "-P",
    "--output", "--entry", "--undefined", "--script", "--library-path", "--library", "--soname", "-soname", "--dynamic-linker",
    "-dynamic-linker", "--rpath", "-rpath", "--rpath-link", "-rpath-link", "--version-script", "-version-script", "--dynamic-list",
    "-plugin", "--plugin", "-plugin-opt", "--plugin-opt", "--defsym", "-defsym", "--wrap", "-wrap", "-Map", "--Map", "-Ttext",
    "-Tdata", "-Tbss", "-Ttext-segment", "--sysroot", "--retain-symbols-file", "--export-dynamic-symbol", "-assert", "--hash-size",
    "--init", "-init", "--fini", "-fini", "--default-symver", "--oformat", "--architecture", "--require-defined", "--auxiliary",
    "--filter", "--section-start", "--exclude-libs",
];

enum Arg {
    /// Passed on as is.
    Other(Vec<String>),
    /// An object, archive or library to look into. `text` is what to pass on when there is nothing to compile in it.
    File { path: PathBuf, text: Vec<String>, whole: bool },
}

struct Line {
    args: Vec<Arg>,
    output: PathBuf,
    shared: bool,
    relocatable: bool,
    export_all: bool,
    /// Names that must stay visible, whatever uses them.
    keep: Set<Vec<u8>>,
    /// Patterns given by a version script or a dynamic list, if there is one with `local: *`.
    globals: Option<Vec<Vec<u8>>>,
    wrap: Vec<String>,
    level: u8,
    cpu: Option<String>,
    pie: bool,
    is_static: bool,
    own: Vec<String>,
    /// Directories of `-L`.
    dirs: Vec<PathBuf>,
    /// The linker asked for, by its name (`-fuse-ld=`) or path.
    linker: Option<String>,
    /// A linker script rules the output: mold reads none.
    script: bool,
    /// The output has no debug information: none is made.
    strip: bool,
}

pub fn expand(args: Vec<String>, depth: u32) -> Result<Vec<String>, String> {
    let mut out = Vec::with_capacity(args.len());
    for a in args {
        match a.strip_prefix('@') {
            Some(file) if depth < 8 && Path::new(file).is_file() => {
                let text = std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?;
                out.extend(expand(split_quoted(&text), depth + 1)?);
            }
            _ => out.push(a),
        }
    }
    Ok(out)
}

/// Words of a response file: blanks separate, quotes group, a backslash protects the next character.
fn split_quoted(text: &str) -> Vec<String> {
    let (mut out, mut word, mut quote, mut open) = (Vec::new(), String::new(), None, false);
    let mut chars = text.chars();
    while let Some(c) = chars.next() {
        match c {
            '\\' => {
                word.extend(chars.next());
                open = true;
            }
            '"' | '\'' if quote.is_none() => (quote, open) = (Some(c), true),
            c if quote == Some(c) => quote = None,
            c if c.is_whitespace() && quote.is_none() => {
                if std::mem::take(&mut open) {
                    out.push(std::mem::take(&mut word));
                }
            }
            c => {
                word.push(c);
                open = true;
            }
        }
    }
    if open {
        out.push(word);
    }
    out
}

/// The global patterns of a version script or dynamic list. `hides` says if it makes everything else local.
fn exported_patterns(text: &str, dynamic_list: bool) -> (Vec<Vec<u8>>, bool) {
    let mut clean = String::new();
    let mut rest = text;
    while let Some(at) = rest.find("/*") {
        clean += &rest[..at];
        rest = rest[at..].find("*/").map_or("", |end| &rest[at + end + 2..]);
    }
    clean += rest;
    let clean: String = clean.lines().map(|l| l.split('#').next().unwrap_or_default().to_string() + "\n").collect();
    let (mut out, mut hides, mut global) = (Vec::new(), dynamic_list, true);
    for item in clean.replace(['{', '}'], ";").replace("global:", ";global:;").replace("local:", ";local:;").split(';') {
        match item.trim() {
            "global:" => global = true,
            "local:" => global = false,
            "*" if !global => hides = true,
            "" => {}
            p if global => out.push(p.trim_matches('"').as_bytes().to_vec()),
            _ => {}
        }
    }
    (out, hides)
}

/// Shell-style match with `*` and `?`.
fn matches(pattern: &[u8], name: &[u8]) -> bool {
    match (pattern.first(), name.first()) {
        (None, None) => true,
        (Some(b'*'), _) => matches(&pattern[1..], name) || (!name.is_empty() && matches(pattern, &name[1..])),
        (Some(b'?'), Some(_)) => matches(&pattern[1..], &name[1..]),
        (Some(p), Some(n)) if p == n => matches(&pattern[1..], &name[1..]),
        _ => false,
    }
}

fn parse(args: Vec<String>) -> Result<Line, String> {
    let mut line = Line {
        args: Vec::new(),
        output: "a.out".into(),
        shared: false,
        relocatable: false,
        export_all: false,
        keep: Set::default(),
        globals: None,
        wrap: Vec::new(),
        level: 3,
        cpu: None,
        pie: false,
        is_static: false,
        own: Vec::new(),
        dirs: Vec::new(),
        linker: None,
        strip: false,
        script: false,
    };
    let args = expand(args, 0)?;
    // Library directories count for every -l, even earlier ones.
    let mut dirs: Vec<PathBuf> = Vec::new();
    let mut it = args.iter();
    while let Some(a) = it.next() {
        if a == "-L" || a == "--library-path" {
            dirs.extend(it.next().map(PathBuf::from));
        } else if let Some(d) = a.strip_prefix("-L").or(a.strip_prefix("--library-path=")) {
            dirs.push(d.into());
        } else if WITH_VALUE.contains(&a.as_str()) {
            it.next();
        }
    }
    let (mut whole, mut is_static) = (false, false);
    let mut stack = Vec::new();
    let mut it = args.into_iter();
    while let Some(a) = it.next() {
        // (option, value, words)
        let (name, value, words) = if a.starts_with("-l") && a.len() > 2 && !a.starts_with("--") {
            ("-l".to_string(), Some(a[2..].to_string()), vec![a])
        } else if WITH_VALUE.contains(&a.as_str()) {
            let v = it.next().ok_or_else(|| format!("{a}: missing value"))?;
            (a.clone(), Some(v.clone()), vec![a, v])
        } else if let Some((n, v)) = a.split_once('=').filter(|_| a.starts_with('-')) {
            (n.to_string(), Some(v.to_string()), vec![a])
        } else if a.starts_with("-u") && a.len() > 2 && !a.starts_with("-un") {
            ("-u".into(), Some(a[2..].to_string()), vec![a])
        } else if a.starts_with("-o") && a.len() > 2 && !a.starts_with("-om") {
            ("-o".into(), Some(a[2..].to_string()), vec![a])
        } else {
            (a.clone(), None, vec![a])
        };
        let v = value.clone().unwrap_or_default();
        let bare = if name.starts_with("--") { &name[1..] } else { &name[..] };
        match bare {
            "-plugin" => continue,
            "-plugin-opt" => {
                if let Some(o) = v.strip_prefix('O') {
                    line.level = o.parse().unwrap_or(3);
                } else if let Some(c) = v.strip_prefix("mcpu=") {
                    line.cpu = Some(c.to_string());
                } else if let Some(l) = v.strip_prefix("zeus=--linker=") {
                    line.linker = Some(l.to_string());
                } else if let Some(o) = v.strip_prefix("zeus=") {
                    line.own.push(o.to_string());
                }
                continue;
            }
            "-lto-O0" | "-lto-O1" | "-lto-O2" | "-lto-O3" => {
                line.level = name.as_bytes()[name.len() - 1] - b'0';
                continue;
            }
            "-zeus" => {
                line.own.push(v);
                continue;
            }
            "-o" | "-output" => line.output = v.into(),
            "-shared" | "-Bshareable" => line.shared = true,
            "-pie" | "-pic-executable" => line.pie = true,
            "-no-pie" => line.pie = false,
            "-r" | "-relocatable" => line.relocatable = true,
            "-E" | "-export-dynamic" => line.export_all = true,
            "-no-export-dynamic" => line.export_all = false,
            "-u" | "-undefined" | "-e" | "-entry" | "-init" | "-fini" | "-require-defined" => {
                line.keep.insert(v.into_bytes());
            }
            "-export-dynamic-symbol" => {
                line.keep.insert(v.into_bytes());
            }
            "-defsym" => {
                // The right-hand side can be an expression: keep every name in it.
                let expr = v.split_once('=').map_or(&v[..], |p| p.1);
                for n in expr.split(|c: char| !(c.is_alphanumeric() || "_.$@".contains(c))) {
                    line.keep.insert(n.as_bytes().to_vec());
                }
            }
            "-T" | "-script" => {
                line.script = true;
                // ENTRY(start), PROVIDE(a = b)...: any word may be one of our names.
                let file = std::iter::once(PathBuf::from(&v)).chain(dirs.iter().map(|d| d.join(&v))).find(|p| p.is_file());
                let text = file.and_then(|f| std::fs::read(f).ok()).unwrap_or_default();
                let words = text.split(|c| !(c.is_ascii_alphanumeric() || b"_$.".contains(c)));
                line.keep.extend(words.filter(|w| !w.is_empty()).map(<[u8]>::to_vec));
            }
            "-wrap" => line.wrap.push(v),
            "-s" | "-strip-all" | "-S" | "-strip-debug" => line.strip = true,
            "-version-script" | "-dynamic-list" => {
                let text = std::fs::read_to_string(&v).map_err(|e| format!("{v}: {e}"))?;
                let (patterns, hides) = exported_patterns(&text, bare == "-dynamic-list");
                if bare == "-dynamic-list" && !line.shared {
                    // On an executable, a dynamic list only adds exports.
                    line.globals.get_or_insert_default().extend(patterns);
                } else if hides {
                    line.globals.get_or_insert_default().extend(patterns);
                }
            }
            "-whole-archive" => whole = true,
            "-no-whole-archive" => whole = false,
            "-static" => {
                line.is_static = true;
                is_static = true;
            }
            "-Bstatic" | "-dn" | "-non_shared" => is_static = true,
            "-Bdynamic" | "-dy" | "-call_shared" => is_static = false,
            "-push-state" => stack.push((whole, is_static)),
            "-pop-state" => (whole, is_static) = stack.pop().unwrap_or((whole, is_static)),
            "-l" | "-library" => {
                let names = match v.strip_prefix(':') {
                    Some(exact) => vec![exact.to_string()],
                    None if is_static => vec![format!("lib{v}.a")],
                    None => vec![format!("lib{v}.so"), format!("lib{v}.a")],
                };
                let found = dirs.iter().flat_map(|d| names.iter().map(move |n| d.join(n))).find(|p| p.is_file());
                match found {
                    Some(path) => {
                        line.args.push(Arg::File { path, text: words, whole });
                        continue;
                    }
                    None => line.args.push(Arg::Other(words)),
                }
                continue;
            }
            _ if !name.starts_with('-') => {
                line.args.push(Arg::File { path: name.into(), text: words, whole });
                continue;
            }
            _ => {}
        }
        line.args.push(Arg::Other(words));
    }
    line.dirs = dirs;
    Ok(line)
}

/// The files a linker script names, like `libc.so` with `GROUP ( /usr/lib/libc.so.6 ... )`. Those not found are left to the linker.
fn script_files(text: &[u8], script: &Path, dirs: &[PathBuf], depth: u32, out: &mut Vec<(PathBuf, Vec<u8>)>) {
    let Some(text) = std::str::from_utf8(text).ok().filter(|t| depth < 8 && !t.contains('\0')) else { return };
    let mut clean = String::new();
    let mut rest = text;
    while let Some((before, comment)) = rest.split_once("/*") {
        clean += before;
        clean.push(' ');
        rest = comment.split_once("*/").map_or("", |x| x.1);
    }
    clean += rest;
    // Words in the parentheses of INPUT and GROUP; AS_NEEDED nests in them.
    let (mut level, mut inside, mut previous) = (0u32, 0u32, "");
    let spaced = clean.replace('(', " ( ").replace(')', " ) ").replace([',', ';'], " ");
    for w in spaced.split_whitespace() {
        match w {
            "(" => {
                level += 1;
                if inside == 0 && matches!(previous, "INPUT" | "GROUP") {
                    inside = level;
                }
            }
            ")" => {
                if inside == level {
                    inside = 0;
                }
                level = level.saturating_sub(1);
            }
            "AS_NEEDED" => {}
            _ if inside > 0 => {
                let w = w.trim_matches('"');
                let here = script.parent().unwrap_or(Path::new(""));
                let found = match w.strip_prefix("-l") {
                    Some(l) => dirs.iter().flat_map(|d| [d.join(format!("lib{l}.so")), d.join(format!("lib{l}.a"))]).find(|p| p.is_file()),
                    None => std::iter::once(PathBuf::from(w)).chain([here.join(w)]).chain(dirs.iter().map(|d| d.join(w))).find(|p| p.is_file()),
                };
                if let Some(path) = found.filter(|p| p != script && !out.iter().any(|o| o.0 == *p))
                    && let Ok(data) = std::fs::read(&path)
                {
                    if elf::is_elf(&data) || ar::is_archive(&data) || pipeline::is_bitcode(&data) {
                        out.push((path, data));
                    } else {
                        script_files(&data, &path, dirs, depth + 1, out);
                    }
                }
            }
            _ => {}
        }
        previous = w;
    }
}

/// One object, alone or in an archive.
struct Object<'a> {
    /// Index of its argument.
    arg: usize,
    name: String,
    data: &'a [u8],
    /// The bitcode in it, if we compile it.
    bitcode: Option<&'a [u8]>,
    defined: Vec<(Cow<'a, [u8]>, bool)>,
    undefined: Vec<Cow<'a, [u8]>>,
    /// Linked in whatever it defines.
    live: bool,
    in_archive: bool,
}

fn open<'a>(arg: usize, name: String, data: &'a [u8], live: bool, in_archive: bool, embedded: bool) -> Result<Option<Object<'a>>, String> {
    let mut o = Object { arg, name, data, bitcode: None, defined: vec![], undefined: vec![], live, in_archive };
    if pipeline::is_bitcode(data) {
        o.bitcode = Some(data);
    } else if let Some(info) = elf::read(data) {
        // Compiler-rt routines are called by generated code after everything is decided: they stay as they are.
        if embedded && !o.name.contains("compiler_builtins") {
            o.bitcode = info.bitcode.filter(|b| pipeline::is_bitcode(b));
        }
        o.defined = info.defined.iter().map(|d| (d.name.into(), d.weak || d.common)).collect();
        o.undefined = info.undefined.into_iter().map(Cow::from).collect();
    } else {
        // A linker script, or something the real linker will complain about.
        return Ok(None);
    }
    if let Some(b) = o.bitcode {
        o.defined.clear();
        o.undefined.clear();
        for s in pipeline::symbols(b).map_err(|e| format!("{}: {e}", o.name))? {
            if s.defined { o.defined.push((s.name.into(), s.weak)) } else { o.undefined.push(s.name.into()) }
        }
    }
    Ok(Some(o))
}

fn real_linker(asked: Option<&str>, script: bool) -> Command {
    if let Some(l) = std::env::var_os("ZEUS_LINKER") {
        return Command::new(l);
    }
    let me = std::env::current_exe().and_then(std::fs::canonicalize).ok();
    let path = std::env::var_os("PATH").unwrap_or_default();
    let dirs: Vec<PathBuf> = std::env::split_paths(&path).chain(["/usr/bin".into()]).collect();
    let asked = asked.filter(|a| !a.contains("zeus"));
    if let Some(a) = asked.filter(|a| a.contains('/')) {
        return Command::new(a);
    }
    let asked = asked.map(|a| format!("ld.{a}"));
    let usual: &[&str] = if script { &["ld.bfd", "ld", "ld.lld"] } else { &["ld.mold", "mold", "ld.lld", "ld.bfd", "ld"] };
    for name in asked.iter().map(String::as_str).chain(usual.iter().copied()) {
        for d in &dirs {
            let p = d.join(name);
            if p.is_file() && std::fs::canonicalize(&p).ok() != me {
                return Command::new(p);
            }
        }
    }
    Command::new("/usr/bin/ld")
}

/// Whether a shared library replaces the C library's allocator.
fn brings_malloc(path: &Path, info: &elf::Info) -> bool {
    let libc = path.file_name().is_some_and(|n| n.to_string_lossy().starts_with("libc.so"));
    !libc && info.defined.iter().any(|d| d.name == b"malloc")
}

pub fn run(args: Vec<String>) -> Result<i32, String> {
    let line = parse(args)?;
    let mut linker = real_linker(line.linker.as_deref(), line.script);
    // Objects that hold both machine code and bitcode, like Rust's standard library: which one to take.
    let embedded = !line.own.iter().any(|o| o == "--no-embedded");
    // Read every file once, then index what they define.
    let mut files: Vec<Option<Vec<u8>>> = line
        .args
        .iter()
        .map(|a| match a {
            Arg::File { path, .. } => std::fs::read(path).ok(),
            Arg::Other(_) => None,
        })
        .collect();
    for f in files.iter_mut().flatten() {
        if let Some(without) = cc::without_coroutines(f)? {
            *f = without;
        }
    }
    let mut named = Vec::new();
    for (i, (a, f)) in line.args.iter().zip(&files).enumerate() {
        if let (Arg::File { path, .. }, Some(f)) = (a, f)
            && !elf::is_elf(f)
            && !ar::is_archive(f)
            && !pipeline::is_bitcode(f)
        {
            let mut out = Vec::new();
            script_files(f, path, &line.dirs, 0, &mut out);
            named.extend(out.into_iter().map(|(path, data)| (i, path, data)));
        }
    }
    let mut archives = Vec::new();
    for (i, (a, f)) in line.args.iter().zip(&files).enumerate() {
        if let (Arg::File { path, whole, .. }, Some(f)) = (a, f)
            && ar::is_archive(f)
        {
            let mut members = ar::read(f, path)?;
            for m in &mut members {
                if let Some(without) = cc::without_coroutines(&m.data)? {
                    m.data = without.into();
                }
            }
            archives.push((i, *whole, path.file_name().unwrap_or_default().to_string_lossy(), members));
        }
    }
    let mut in_scripts = Vec::new();
    for (i, path, data) in named.iter().filter(|n| ar::is_archive(&n.2)) {
        in_scripts.push((*i, path.file_name().unwrap_or_default().to_string_lossy(), ar::read(data, path)?));
    }
    let mut objects: Vec<Object> = Vec::new();
    // What the shared libraries need, and what they define: a definition of ours wins over theirs, in their own calls too.
    let (mut from_shared, mut in_shared): (Set<&[u8]>, Set<&[u8]>) = Default::default();
    let mut own_malloc = false;
    let mut next_archive = archives.iter().peekable();
    for (i, (a, f)) in line.args.iter().zip(&files).enumerate() {
        let (Arg::File { path, .. }, Some(f)) = (a, f) else { continue };
        if let Some((_, whole, lib, members)) = next_archive.next_if(|x| x.0 == i) {
            for m in members {
                objects.extend(open(i, format!("{lib}({})", m.name), &m.data, *whole, true, embedded)?);
            }
        } else if let Some(info) = elf::read(f).filter(|e| e.shared) {
            own_malloc |= brings_malloc(path, &info);
            in_shared.extend(info.defined.iter().map(|d| d.name));
            from_shared.extend(info.undefined);
        } else {
            objects.extend(open(i, path.display().to_string(), f, true, false, embedded)?);
        }
    }
    for (i, path, data) in &named {
        if let Some(info) = elf::read(data).filter(|e| e.shared) {
            own_malloc |= brings_malloc(path, &info);
            in_shared.extend(info.defined.iter().map(|d| d.name));
            from_shared.extend(info.undefined);
        } else if !ar::is_archive(data) {
            objects.extend(open(*i, path.display().to_string(), data, true, false, false)?);
        }
    }
    for (i, lib, members) in &in_scripts {
        for m in members {
            objects.extend(open(*i, format!("{lib}({})", m.name), &m.data, false, true, false)?);
        }
    }
    let scripts: Set<usize> = named.iter().map(|n| n.0).collect();
    if let Some(o) = objects.iter().find(|o| o.bitcode.is_some() && scripts.contains(&o.arg)) {
        return Err(format!("{}: bitcode named by a linker script is not supported, name it on the command line", o.name));
    }
    let pass_all = |linker: &mut Command| {
        for a in &line.args {
            match a {
                Arg::Other(w) | Arg::File { text: w, .. } => linker.args(w),
            };
        }
    };
    let status = |mut linker: Command| -> Result<i32, String> {
        let name = linker.get_program().to_string_lossy().into_owned();
        let s = linker.status().map_err(|e| format!("{name}: {e}"))?;
        Ok(s.code().unwrap_or(1))
    };
    if objects.iter().all(|o| o.bitcode.is_none()) {
        pass_all(&mut linker);
        return status(linker);
    }

    // Which archive members are linked in: like lld and mold, any archive can satisfy any undefined symbol.
    let mut provider: Map<&[u8], usize> = Map::default();
    let mut defined: Set<&[u8]> = Set::default();
    for (i, o) in objects.iter().enumerate() {
        for (d, _) in &o.defined {
            if o.live {
                defined.insert(d);
            } else {
                provider.entry(d).or_insert(i);
            }
        }
    }
    let mut live: Vec<bool> = objects.iter().map(|o| o.live).collect();
    let mut work: Vec<usize> = (0..objects.len()).filter(|&i| live[i]).collect();
    let mut wanted: Vec<&[u8]> = line.keep.iter().map(Vec::as_slice).collect();
    wanted.sort_unstable();
    let extra: Vec<String> = line.own.iter().filter(|o| *o != "--no-embedded").cloned().collect();
    let reading = pipeline::Options { extra: extra.clone(), strip: line.strip, ..Default::default() };
    let start = std::time::Instant::now();
    let _loan = jobs::Loan;
    // The modules of each object, read as soon as it is known to be linked: the text of their assembly may want others.
    let mut read: Vec<Option<Vec<zeus_ir::Module>>> = objects.iter().map(|_| None).collect();
    loop {
        loop {
            for w in wanted.drain(..) {
                if !defined.contains(w)
                    && let Some(&p) = provider.get(w)
                    && !live[p]
                {
                    live[p] = true;
                    defined.extend(objects[p].defined.iter().map(|d| &*d.0));
                    work.push(p);
                }
            }
            let Some(i) = work.pop() else { break };
            wanted.extend(objects[i].undefined.iter().map(|u| &**u));
        }
        let new: Vec<(usize, &[u8])> = (0..objects.len()).filter(|&i| live[i] && read[i].is_none()).filter_map(|i| Some((i, objects[i].bitcode?))).collect();
        if new.is_empty() {
            break;
        }
        let files: Vec<_> = new.iter().map(|&(i, b)| (objects[i].name.as_str(), b)).collect();
        let mut spoken = Set::default();
        for (&(i, _), modules) in new.iter().zip(pipeline::read(&files, &reading)?) {
            modules.iter().for_each(|m| words::of(m, &mut spoken));
            read[i] = Some(modules);
        }
        // Names of the archives themselves, in a fixed order.
        let mut more: Vec<&[u8]> = spoken.iter().filter_map(|w| Some(*provider.get_key_value(&w[..])?.0)).collect();
        more.sort_unstable();
        wanted.extend(more);
    }

    // Names something outside of the bitcode can use, and those a native object defines for good.
    let mut keep: Set<Vec<u8>> = line.keep.clone();
    let mut native: Set<Vec<u8>> = Set::default();
    keep.extend(from_shared.iter().map(|s| s.to_vec()));
    for w in &line.wrap {
        keep.extend(["", "__wrap_", "__real_"].map(|p| format!("{p}{w}").into_bytes()));
    }
    for (o, _) in objects.iter().zip(&live).filter(|x| *x.1) {
        match o.bitcode {
            Some(_) => {}
            None => {
                keep.extend(o.undefined.iter().map(|u| u.to_vec()));
                native.extend(o.defined.iter().filter(|d| !d.1).map(|d| d.0.to_vec()));
                // Native definitions that a shared library or an export could prefer stay comparable: keep their name visible.
                keep.extend(o.defined.iter().map(|d| d.0.to_vec()));
            }
        }
    }
    // Our allocator, for programs that allocate and do not bring their own. A static C library has its own way to be replaced.
    let allocates = |n: &[u8]| pipeline::ALLOCATOR.contains(&n) || matches!(n, b"_Znwm" | b"_Znam" | b"_ZdlPv" | b"_ZdlPvm");
    let live_objects = || objects.iter().zip(&live).filter(|x| *x.1).map(|x| x.0);
    let alloc = line.level > 1
        && !line.shared
        && !line.relocatable
        && !line.is_static
        && !own_malloc
        && !line.wrap.iter().any(|w| pipeline::ALLOCATOR.contains(&w.as_bytes()))
        && !live_objects().any(|o| o.defined.iter().any(|d| *d.0 == *b"malloc"))
        // Compiled already: nothing tells how it opens libraries (see `pipeline::may_open_deep`).
        && !live_objects().any(|o| o.bitcode.is_none() && o.undefined.iter().any(|u| **u == *b"dlopen"))
        && live_objects().any(|o| o.undefined.iter().any(|u| allocates(u)));
    // What the compilation of each file was told for the link.
    let mut extra = extra;
    for note in live_objects().filter(|o| o.bitcode.is_some()).flat_map(|o| note::read(o.data)) {
        if !extra.contains(&note) {
            extra.push(note);
        }
    }
    let options = pipeline::Options {
        alloc,
        level: line.level,
        cpu: line.cpu.clone(),
        pic: line.shared || line.pie || line.relocatable,
        exe: !line.shared && !line.relocatable,
        // The start-up files of the C library and the compiler only know of main and the constructors.
        whole: !line.shared
            && !line.relocatable
            && !line.is_static
            && live_objects().all(|o| {
                let file = o.name.rsplit('/').next().unwrap_or_default();
                o.bitcode.is_some() || !o.in_archive && file.starts_with("crt") || file.starts_with("libgcc")
            }),
        wrap: line.wrap.clone(),
        extra,
        ..Default::default()
    };
    let exported = |name: &[u8]| match &line.globals {
        Some(g) => g.iter().any(|p| matches(p, name)),
        None => line.shared || line.export_all,
    };
    let visible = |name: &[u8]| line.relocatable || keep.contains(name) || exported(name);
    let seen = pipeline::Seen { visible: &visible, native: &|name| native.contains(name), shared: &|name| in_shared.contains(name) };
    let modules = read.into_iter().flatten().flatten().collect();
    let object = pipeline::compile(modules, start, &options, &seen)?;

    // Same command line, with our object in place of the first bitcode and archives rid of theirs.
    let dir = Temp::new(&line.output)?;
    let ours = dir.0.join("zeus.o");
    std::fs::write(&ours, object).map_err(|e| format!("{}: {e}", ours.display()))?;
    let mut placed = false;
    for (i, a) in line.args.iter().enumerate() {
        let (path, text, whole) = match a {
            Arg::Other(w) => {
                linker.args(w);
                continue;
            }
            Arg::File { path, text, whole, .. } => (path, text, whole),
        };
        let mine: Vec<&Object> = objects.iter().filter(|o| o.arg == i).collect();
        if mine.iter().all(|o| o.bitcode.is_none()) {
            linker.args(text);
            continue;
        }
        if !std::mem::replace(&mut placed, true) {
            // Out of any --whole-archive: harmless for an object.
            linker.arg(&ours);
        }
        let rest: Vec<_> = mine
            .iter()
            .filter(|o| o.in_archive && o.bitcode.is_none())
            .map(|o| (o.name.as_str(), o.data, o.defined.iter().map(|d| &*d.0).collect::<Vec<_>>()))
            .collect();
        if !rest.is_empty() {
            let file = dir.0.join(format!("{i}-{}", path.file_name().unwrap_or_default().to_string_lossy()));
            std::fs::write(&file, ar::write(&rest)).map_err(|e| format!("{}: {e}", file.display()))?;
            if *whole {
                // The state is already set by the options passed on.
            }
            linker.arg(file);
        }
    }
    status(linker)
}

/// A directory next to the output, or where temporary files go, removed at the end.
struct Temp(PathBuf);

impl Temp {
    fn new(output: &Path) -> Result<Temp, String> {
        let mut name = output.file_name().unwrap_or_default().to_os_string();
        name.push(format!(".zeus-{}", std::process::id()));
        let dir = output.with_file_name(&name);
        if std::fs::create_dir_all(&dir).is_ok() {
            return Ok(Temp(dir));
        }
        // `-o /dev/null`, as configure scripts do.
        let dir = std::env::temp_dir().join(name);
        std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
        Ok(Temp(dir))
    }
}

impl Drop for Temp {
    fn drop(&mut self) {
        if std::env::var_os("ZEUS_KEEP").is_none() {
            let _ = std::fs::remove_dir_all(&self.0);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn patterns() {
        assert!(matches(b"foo*", b"foobar") && matches(b"*", b"") && matches(b"a?c", b"abc") && !matches(b"a?c", b"ac"));
        let (p, hides) = exported_patterns("{ /* x */ global: foo; bar*; local: *; };", false);
        assert_eq!((p, hides), (vec![b"foo".to_vec(), b"bar*".to_vec()], true));
        let (p, hides) = exported_patterns("{ baz; };", true);
        assert_eq!((p, hides), (vec![b"baz".to_vec()], true));
    }

    #[test]
    fn scripts() {
        let dir = Temp::new(&std::env::temp_dir().join("scripts")).unwrap();
        for f in ["liba.so.1", "libb.a", "c.o"] {
            std::fs::write(dir.0.join(f), b"!<arch>\n").unwrap();
        }
        let text = format!("/* c.o */ OUTPUT_FORMAT(elf64-x86-64)\nGROUP ( {}/liba.so.1 AS_NEEDED ( -lb ) ) INPUT(c.o, gone.o)", dir.0.display());
        let mut out = Vec::new();
        script_files(text.as_bytes(), &dir.0.join("x.so"), &[dir.0.clone()], 0, &mut out);
        let names: Vec<_> = out.iter().map(|o| o.0.file_name().unwrap().to_str().unwrap()).collect();
        assert_eq!(names, ["liba.so.1", "libb.a", "c.o"]);
    }

    #[test]
    fn words() {
        assert_eq!(split_quoted("a 'b c'\n\"d\\\"e\" f\\ g ''"), ["a", "b c", "d\"e", "f g", ""]);
    }

    #[test]
    fn command_line() {
        let l = parse(
            "-plugin /x/lto.so -plugin-opt=O2 -plugin-opt=mcpu=x86-64-v3 -pie -o out a.o -L/nowhere -lnothing --gc-sections -u keep"
                .split(' ')
                .map(String::from)
                .collect(),
        )
        .unwrap();
        assert_eq!((l.output.to_str(), l.level, l.cpu.as_deref(), l.pie), (Some("out"), 2, Some("x86-64-v3"), true));
        assert!(l.keep.contains(&b"keep"[..]));
        assert_eq!(l.args.iter().filter(|a| matches!(a, Arg::File { .. })).count(), 1);
    }
}
