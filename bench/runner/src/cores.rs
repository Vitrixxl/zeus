//! Fast cores that share no L2, each lent to one timing at a time, also between processes.
use std::fs::File;
use std::sync::{Mutex, OnceLock};

unsafe extern "C" {
    fn flock(fd: i32, op: i32) -> i32;
}

fn list(s: &str) -> Vec<usize> {
    let mut v = Vec::new();
    for p in s.trim().split(',').filter(|p| !p.is_empty()) {
        let (a, b) = p.split_once('-').unwrap_or((p, p));
        if let (Ok(a), Ok(b)) = (a.parse::<usize>(), b.parse()) {
            v.extend(a..=b);
        }
    }
    v
}

/// One fast core per L2, the ones that can run at the highest frequency among neighbours.
pub fn fast() -> &'static [usize] {
    static F: OnceLock<Vec<usize>> = OnceLock::new();
    F.get_or_init(|| {
        let read = |p: String| std::fs::read_to_string(p).unwrap_or_default();
        let mut all = list(&read("/sys/devices/cpu_core/cpus".into()));
        if all.is_empty() {
            all = list(&read("/sys/devices/system/cpu/online".into()));
        }
        let mut seen = Vec::new();
        let mut out = Vec::new();
        for c in all {
            let l2 = read(format!("/sys/devices/system/cpu/cpu{c}/cache/index2/shared_cpu_list"));
            let khz: u64 = read(format!("/sys/devices/system/cpu/cpu{c}/cpufreq/cpuinfo_max_freq")).trim().parse().unwrap_or(0);
            if khz != 0 && khz < 4_800_000 && std::path::Path::new("/sys/devices/cpu_core/cpus").exists() {
                continue; // listed with the fast cores but slower
            }
            if !seen.contains(&l2) {
                seen.push(l2);
                out.push(c);
            }
        }
        out
    })
}

pub struct Core {
    pub id: usize,
    _lock: File,
}

/// Waits for a free fast core. The lock file makes other runs of these tools, by anyone, keep off it.
pub fn borrow() -> Core {
    static TURN: Mutex<usize> = Mutex::new(0);
    use std::os::fd::AsRawFd;
    loop {
        let start = {
            let mut t = TURN.lock().unwrap();
            *t += 1;
            *t
        };
        for i in 0..fast().len() {
            let id = fast()[(start + i) % fast().len()];
            let f = File::options().create(true).append(true).open(format!("/tmp/zeus-core-{id}")).expect("lock file");
            if unsafe { flock(f.as_raw_fd(), 2 | 4) } == 0 {
                return Core { id, _lock: f };
            }
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
}
