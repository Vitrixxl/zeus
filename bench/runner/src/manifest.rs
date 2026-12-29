//! The list of programs: corpus/programs.txt.
use crate::{die, root};
use std::path::PathBuf;

#[derive(Clone, Debug, Default)]
pub struct Program {
    pub name: String,
    pub family: String,
    /// Part of the short default run.
    pub default: bool,
    /// Sources live here.
    pub dir: PathBuf,
    pub src: Vec<PathBuf>,
    /// A binary of the Rust package corpus/rust, instead of `src`.
    pub krate: String,
    pub cflags: Vec<String>,
    pub ldflags: Vec<String>,
    pub args: Vec<String>,
    /// Arguments of the profile training run, `args` when empty.
    pub train: Vec<String>,
    pub stdin: Option<PathBuf>,
    /// Linked into the directory where the program runs.
    pub files: Vec<PathBuf>,
    /// Lines of output holding one of these are not compared (dates, timings).
    pub drop: Vec<String>,
    pub tol: f64,
}

impl Program {
    pub fn cpp(&self) -> bool {
        self.src.iter().any(|s| matches!(s.extension().and_then(|e| e.to_str()), Some("cpp" | "cc" | "cxx" | "C")))
    }
}

/// `*` matches anything but `/`.
fn glob(pat: &str, s: &str) -> bool {
    match pat.split_once('*') {
        None => pat == s,
        Some((a, b)) => s.strip_prefix(a).is_some_and(|r| (0..=r.len()).any(|i| r.is_char_boundary(i) && glob(b, &r[i..]))),
    }
}

pub fn expand(dir: &std::path::Path, pat: &str) -> Vec<PathBuf> {
    if !pat.contains('*') {
        return vec![dir.join(pat)];
    }
    let (sub, file) = pat.rsplit_once('/').unwrap_or((".", pat));
    let d = if sub == "." { dir.to_path_buf() } else { dir.join(sub) };
    let mut v: Vec<PathBuf> = std::fs::read_dir(&d)
        .map(|it| it.flatten().filter(|e| glob(file, &e.file_name().to_string_lossy())).map(|e| e.path()).collect())
        .unwrap_or_default();
    v.sort();
    v
}

/// Reads the list. An entry is `[name] family default?` followed by `key value` lines; `{dir}` and `{corpus}` are replaced.
/// Lines under `[*prefix]` are added to every entry whose name starts with the prefix, before its own lines.
pub fn load() -> Vec<Program> {
    let corpus = root().join("corpus");
    let path = corpus.join("programs.txt");
    let text = std::fs::read_to_string(&path).unwrap_or_else(|e| die(&format!("{}: {e}", path.display())));
    let mut heads: Vec<(String, Vec<String>, Vec<(String, String)>)> = Vec::new();
    for l in text.lines() {
        let l = l.trim();
        if l.is_empty() || l.starts_with('#') {
            continue;
        }
        if let Some((name, rest)) = l.strip_prefix('[').and_then(|r| r.split_once(']')) {
            heads.push((name.to_string(), rest.split_whitespace().map(String::from).collect(), Vec::new()));
        } else {
            let (k, v) = l.split_once(char::is_whitespace).unwrap_or((l, ""));
            heads.last_mut().unwrap_or_else(|| die("programs.txt: line before the first entry")).2.push((k.into(), v.trim().into()));
        }
    }
    let shared: Vec<_> = heads.iter().filter(|h| h.0.starts_with('*')).cloned().collect();
    let mut out = Vec::new();
    for (name, tags, own) in heads.iter().filter(|h| !h.0.starts_with('*')) {
        let mut p = Program { name: name.clone(), family: tags.first().cloned().unwrap_or_default(), dir: corpus.clone(), ..Default::default() };
        p.default = tags.iter().any(|t| t == "default");
        let mut lines: Vec<(String, String)> = Vec::new();
        for s in &shared {
            if name.starts_with(&s.0[1..]) {
                lines.extend(s.2.iter().cloned());
            }
        }
        lines.extend(own.iter().cloned());
        if let Some((_, v)) = lines.iter().rev().find(|l| l.0 == "dir") {
            p.dir = corpus.join(v);
        }
        let sub = |s: &str| s.replace("{dir}", &p.dir.to_string_lossy()).replace("{corpus}", &corpus.to_string_lossy()).replace("{name}", name);
        let (mut src, mut not) = (Vec::new(), Vec::new());
        for (k, v) in &lines {
            let v = sub(v);
            match k.as_str() {
                "dir" => {}
                "src" => v.split_whitespace().for_each(|x| src.extend(expand(&p.dir, x))),
                "not" => v.split_whitespace().for_each(|x| not.extend(expand(&p.dir, x))),
                "crate" => p.krate = v,
                "cflags" => p.cflags.extend(crate::proc::words(&v)),
                "ldflags" => p.ldflags.extend(crate::proc::words(&v)),
                "run" => p.args = crate::proc::words(&v),
                "train" => p.train = crate::proc::words(&v),
                "stdin" => p.stdin = Some(p.dir.join(v)),
                "files" => v.split_whitespace().for_each(|x| p.files.extend(expand(&p.dir, x))),
                "drop" => p.drop.push(v),
                "tol" => p.tol = v.parse().unwrap_or_else(|_| die(&format!("{name}: bad tol"))),
                k => die(&format!("programs.txt, {name}: unknown key {k}")),
            }
        }
        src.retain(|s| !not.contains(s));
        p.src = src;
        if p.src.is_empty() && p.krate.is_empty() {
            die(&format!("programs.txt, {name}: no source (run corpus/fetch.sh?)"));
        }
        out.push(p);
    }
    out
}

/// Names separated by commas; `*` allowed, and a family name selects the family.
pub fn matches(p: &Program, only: &str) -> bool {
    only.split(',').any(|o| o == p.family || glob(o, &p.name) || p.name == o)
}
