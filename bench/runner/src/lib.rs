//! Shared parts of the measuring and testing tools.
pub mod build;
pub mod cores;
pub mod irgen;
pub mod json;
pub mod manifest;
pub mod proc;
pub mod stats;

use std::path::{Path, PathBuf};
use std::sync::OnceLock;
use std::sync::atomic::{AtomicUsize, Ordering};

static ROOT: OnceLock<PathBuf> = OnceLock::new();

/// Root of the project: $ZEUS_ROOT, or the closest parent of the binary or current directory with `outils/` and `bench/`.
pub fn root() -> &'static Path {
    ROOT.get_or_init(|| {
        if let Some(r) = std::env::var_os("ZEUS_ROOT") {
            return PathBuf::from(r);
        }
        let starts = [std::env::current_exe().ok(), std::env::current_dir().ok()];
        for s in starts.into_iter().flatten() {
            for p in s.ancestors() {
                if p.join("outils/env.sh").exists() && p.join("bench").exists() {
                    return p.to_path_buf();
                }
            }
        }
        die("project root not found: set ZEUS_ROOT")
    })
}

pub fn work() -> PathBuf {
    root().join("target/bench")
}

/// Puts the reference LLVM tools first on the PATH of this process and its children.
pub fn use_llvm() {
    let usr = root().join("outils/llvm/usr");
    let join = |var: &str, dir: PathBuf| {
        let old = std::env::var(var).unwrap_or_default();
        let sep = if old.is_empty() { "" } else { ":" };
        // SAFETY: called first thing in main, before any thread.
        unsafe { std::env::set_var(var, format!("{}{sep}{old}", dir.display())) };
    };
    join("PATH", usr.join("bin"));
    join("LD_LIBRARY_PATH", usr.join("lib"));
}

pub fn die(msg: &str) -> ! {
    eprintln!("error: {msg}");
    std::process::exit(2)
}

/// FNV-1a over 8-byte words, twice with different seeds: a cache key and an output comparison, not cryptography.
pub fn hash(data: &[u8]) -> u128 {
    let mut a = 0xcbf29ce484222325u64;
    let mut b = 0x9e3779b97f4a7c15u64;
    let mut it = data.chunks_exact(8);
    for c in &mut it {
        let w = u64::from_le_bytes(c.try_into().unwrap());
        a = (a ^ w).wrapping_mul(0x100000001b3).rotate_left(23);
        b = (b.rotate_left(29) ^ w).wrapping_mul(0xff51afd7ed558ccd);
    }
    for &x in it.remainder() {
        a = (a ^ x as u64).wrapping_mul(0x100000001b3);
        b = (b.rotate_left(9) ^ x as u64).wrapping_mul(0xff51afd7ed558ccd);
    }
    a ^= data.len() as u64;
    ((a as u128) << 64) | (b ^ (b >> 31)) as u128
}

pub fn hash_file(p: &Path) -> u128 {
    std::fs::read(p).map(|d| hash(&d)).unwrap_or(0)
}

/// Runs `f` over the items on `jobs` threads and returns the results in order.
pub fn par_map<T: Sync, R: Send>(items: &[T], jobs: usize, f: impl Fn(usize, &T) -> R + Sync) -> Vec<R> {
    let next = AtomicUsize::new(0);
    let mut out: Vec<Option<R>> = Vec::new();
    out.resize_with(items.len(), || None);
    let slots: Vec<_> = out.iter_mut().map(|s| std::sync::Mutex::new(s)).collect();
    std::thread::scope(|s| {
        for _ in 0..jobs.max(1).min(items.len().max(1)) {
            s.spawn(|| {
                loop {
                    let i = next.fetch_add(1, Ordering::Relaxed);
                    if i >= items.len() {
                        break;
                    }
                    let r = f(i, &items[i]);
                    **slots[i].lock().unwrap() = Some(r);
                }
            });
        }
    });
    drop(slots);
    out.into_iter().map(|r| r.unwrap()).collect()
}

/// Whether two outputs agree: token by token, numbers within `tol` (relative, or absolute near zero) when it is not 0.
pub fn same_output(a: &[u8], b: &[u8], tol: f64) -> bool {
    if a == b {
        return true;
    }
    if tol == 0.0 {
        return false;
    }
    let (a, b) = (String::from_utf8_lossy(a), String::from_utf8_lossy(b));
    let split = |c: char| c.is_whitespace() || matches!(c, ',' | '=' | ':' | '(' | ')' | '[' | ']' | ';' | '%');
    let (mut x, mut y) = (a.split(split).filter(|t| !t.is_empty()), b.split(split).filter(|t| !t.is_empty()));
    loop {
        match (x.next(), y.next()) {
            (None, None) => return true,
            (Some(p), Some(q)) => {
                if p == q {
                    continue;
                }
                let (Ok(u), Ok(v)) = (p.parse::<f64>(), q.parse::<f64>()) else { return false };
                let d = (u - v).abs();
                if !(d <= tol * u.abs().max(v.abs()) || d <= tol) {
                    return false;
                }
            }
            _ => return false,
        }
    }
}
