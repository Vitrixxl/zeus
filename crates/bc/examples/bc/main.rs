//! Tool for tests and measures: `bc print F [threads]`, `bc check F` (reads and verifies), `bc same F.bc F.ll` (this reader and
//! that of the text form give the same), `bc time F [threads] [runs]`, `bc symbols F`, `bc fuzz F SECONDS SEED`.
mod dump;

use std::alloc::{GlobalAlloc, Layout, System};
use std::sync::atomic::{AtomicUsize, Ordering::Relaxed};
use std::time::Instant;

/// Counts what is allocated, for `fuzz`: a small file must not make the reader take a lot of memory.
struct Counter;
static NOW: AtomicUsize = AtomicUsize::new(0);
static PEAK: AtomicUsize = AtomicUsize::new(0);
unsafe impl GlobalAlloc for Counter {
    unsafe fn alloc(&self, l: Layout) -> *mut u8 {
        if cfg!(debug_assertions) {
            PEAK.fetch_max(NOW.fetch_add(l.size(), Relaxed) + l.size(), Relaxed);
        }
        unsafe { System.alloc(l) }
    }
    unsafe fn dealloc(&self, p: *mut u8, l: Layout) {
        if cfg!(debug_assertions) {
            NOW.fetch_sub(l.size(), Relaxed);
        }
        unsafe { System.dealloc(p, l) }
    }
    unsafe fn realloc(&self, p: *mut u8, l: Layout, n: usize) -> *mut u8 {
        if cfg!(debug_assertions) {
            PEAK.fetch_max(NOW.fetch_add(n, Relaxed) + n - l.size(), Relaxed);
            NOW.fetch_sub(l.size(), Relaxed);
        }
        unsafe { System.realloc(p, l, n) }
    }
}
#[global_allocator]
static COUNTER: Counter = Counter;

/// Reads damaged versions of a file. Any answer is fine but a panic, a long time or a lot of memory.
fn fuzz(path: &str, data: &[u8], seconds: f64, mut x: u64) {
    let mut random = move |n: usize| {
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        (x >> 11) as usize % n.max(1)
    };
    std::panic::set_hook(Box::new(|_| {}));
    let start = Instant::now();
    let (mut runs, mut read, mut problems) = (0u64, 0u64, 0);
    while start.elapsed().as_secs_f64() < seconds && problems < 5 {
        let mut d = data.to_vec();
        for _ in 0..1 + random(4) {
            let at = random(d.len());
            match random(8) {
                0..=3 => d[at] ^= 1 << random(8),
                4 => d[at] = [0, 0xff, 0x80, 0x7f][random(4)],
                5 => {
                    let v = random(usize::MAX) as u32;
                    d[at / 4 * 4..].iter_mut().zip(v.to_le_bytes()).for_each(|(o, b)| *o = b);
                }
                6 => {
                    let (from, n) = (random(d.len()), random(64));
                    for i in 0..n.min(d.len() - at.max(from)) {
                        d[at + i] = d[from + i];
                    }
                }
                _ if random(4) == 0 => d.truncate(at),
                _ => d[at] = d[at].wrapping_add(1),
            }
            if d.is_empty() {
                break;
            }
        }
        runs += 1;
        PEAK.store(NOW.load(Relaxed), Relaxed);
        let (before, t) = (NOW.load(Relaxed), Instant::now());
        let r = std::panic::catch_unwind(|| {
            let ok = zeus_bc::read_with(&d, 1 + (runs % 3) as usize).is_ok();
            let _ = zeus_bc::File::open(&d).map(|f| (0..f.len()).map(|i| f.symbols(i).is_ok()).count());
            ok
        });
        let (memory, time) = (PEAK.load(Relaxed).saturating_sub(before), t.elapsed().as_secs_f64());
        let what = match r {
            Err(e) => {
                let text = e.downcast_ref::<String>().cloned().or(e.downcast_ref::<&str>().map(|s| s.to_string()));
                format!("panic: {}", text.unwrap_or_default())
            }
            Ok(_) if time > 3.0 => format!("{time:.1} s"),
            Ok(_) if memory > (64 << 20) + 200 * data.len() => format!("{} MB", memory >> 20),
            Ok(ok) => {
                read += ok as u64;
                continue;
            }
        };
        problems += 1;
        let out = format!("{path}.bad{problems}");
        std::fs::write(&out, &d).unwrap();
        println!("{out}: {what}");
    }
    println!("{runs} runs, {read} read, {problems} problems");
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(|s| &s[..]).collect();
    let (&[what, path], rest) = args.split_first_chunk().expect("bc print|time|symbols FILE");
    let data = std::fs::read(path).unwrap();
    let fail = |e: String| -> ! {
        eprintln!("{path}: {e}");
        std::process::exit(1)
    };
    match what {
        "print" => {
            let m = zeus_bc::read_with(&data, rest.first().map_or(1, |n| n.parse().unwrap())).unwrap_or_else(|e| fail(e));
            print!("{}", zeus_ir::print(&m));
        }
        "time" => {
            let threads = rest.first().map_or(1, |n| n.parse().unwrap());
            let mut drops = 0.0;
            let ms = |t: Instant| t.elapsed().as_secs_f64() * 1e3;
            let n = rest.get(1).map_or(60, |n| n.parse().unwrap());
            let mut times: Vec<f64> = (0..n)
                .map(|_| {
                    let t = Instant::now();
                    let m = zeus_bc::read_with(&data, threads).unwrap_or_else(|e| fail(e));
                    let time = ms(t);
                    let t = Instant::now();
                    drop(m);
                    drops += ms(t);
                    time
                })
                .collect();
            let first = times[0];
            times.sort_by(f64::total_cmp);
            let mb = data.len() as f64 / 1e6;
            let (best, mid) = (times[0], times[times.len() / 2]);
            print!("{threads} threads: best {best:.2} ms ({:.0} MB/s), median {mid:.2} ms, ", mb / best * 1e3);
            println!("first {first:.2} ms, dropping the module {:.2} ms", drops / n as f64);
        }
        "check" => {
            let m = zeus_bc::read(&data).unwrap_or_else(|e| fail(e));
            zeus_ir::verify(&m).unwrap_or_else(|e| fail(format!("verifier: {e}")));
        }
        "same" => {
            let m = zeus_bc::read(&data).unwrap_or_else(|e| fail(e));
            zeus_ir::verify(&m).unwrap_or_else(|e| fail(format!("verifier: {e}")));
            let text = std::fs::read(rest[0]).unwrap();
            let t = zeus_ll::read(&text).unwrap_or_else(|e| fail(format!("text reader: {e}")));
            let crowded = [dump::crowded(&m), dump::crowded(&t)].concat();
            let (a, b) = (dump::dump(&m, &crowded), dump::dump(&t, &crowded));
            if a != b {
                let place = a.lines().zip(b.lines()).take_while(|(a, b)| a == b).count();
                let (x, y) = (a.lines().nth(place).unwrap_or(""), b.lines().nth(place).unwrap_or(""));
                let at = a.lines().take(place).filter(|l| l.starts_with('@')).last().unwrap_or("");
                std::fs::write(format!("{}.bc.dump", rest[0]), &a).unwrap();
                std::fs::write(format!("{}.ll.dump", rest[0]), &b).unwrap();
                fail(format!("differs in {}\n bc: {x}\n ll: {y}", at.split(' ').next().unwrap()));
            }
        }
        "fuzz" => fuzz(path, &data, rest[0].parse().unwrap(), rest[1].parse().unwrap()),
        "symbols" => {
            let f = zeus_bc::File::open(&data).unwrap_or_else(|e| fail(e));
            for i in 0..f.len() {
                let t = Instant::now();
                let list = f.symbols(i).unwrap_or_else(|e| fail(e));
                eprintln!("module {i}: {} symbols in {:?}", list.len(), t.elapsed());
                for s in list {
                    println!("{} {}", if s.defined { "D" } else { "U" }, String::from_utf8_lossy(&s.name));
                }
            }
        }
        _ => panic!("unknown command {what}"),
    }
}
