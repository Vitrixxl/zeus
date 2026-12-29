//! Runs a command with limits, on a chosen core, and counts its cycles and instructions through perf_event_open.
use std::ffi::OsString;
use std::io::Read;
use std::os::unix::process::{CommandExt, ExitStatusExt};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::OnceLock;
use std::time::Instant;

unsafe extern "C" {
    fn syscall(n: i64, ...) -> i64;
    fn sched_setaffinity(pid: i32, len: usize, mask: *const u64) -> i32;
    fn setrlimit(res: i32, lim: *const [u64; 2]) -> i32;
    fn alarm(s: u32) -> u32;
    fn close(fd: i32) -> i32;
    fn read(fd: i32, buf: *mut std::ffi::c_void, n: usize) -> isize;
    fn wait4(pid: i32, status: *mut i32, options: i32, usage: *mut [i64; 18]) -> i32;
}

#[derive(Clone, Default)]
pub struct Run {
    pub argv: Vec<OsString>,
    pub cwd: Option<PathBuf>,
    pub stdin: Option<PathBuf>,
    pub core: Option<usize>,
    /// Seconds before the process is killed (CPU and wall time).
    pub limit: u32,
    pub env: Vec<(String, String)>,
    pub count: bool,
    /// stderr goes with stdout instead of being kept apart.
    pub merge: bool,
}

#[derive(Clone, Default, Debug)]
pub struct Outcome {
    /// Exit code, or -signal.
    pub code: i32,
    pub out: Vec<u8>,
    pub err: Vec<u8>,
    pub wall: f64,
    pub cpu: f64,
    /// Processor time in the kernel.
    pub sys: f64,
    pub cycles: u64,
    pub instrs: u64,
    pub rss_kb: i64,
    /// Times something else took the core during the run.
    pub preempted: i64,
}

impl Outcome {
    pub fn timed_out(&self) -> bool {
        self.code == -14 || self.code == -24 // SIGALRM, SIGXCPU
    }
    pub fn text(&self) -> String {
        let mut s = String::from_utf8_lossy(&self.err).into_owned();
        s.push_str(&String::from_utf8_lossy(&self.out));
        s
    }
}

/// On hybrid processors a counter belongs to one kind of core: the PMU type of the fast ones.
fn pmu() -> u64 {
    static P: OnceLock<u64> = OnceLock::new();
    *P.get_or_init(|| {
        std::fs::read_to_string("/sys/bus/event_source/devices/cpu_core/type")
            .ok()
            .and_then(|s| s.trim().parse().ok())
            .unwrap_or(0)
    })
}

/// A user-mode hardware counter that starts at the exec of the next child of this thread.
fn counter(config: u64) -> i32 {
    let mut attr = [0u64; 16];
    attr[0] = 128 << 32; // type = PERF_TYPE_HARDWARE, size
    attr[1] = config | pmu() << 32;
    // disabled, inherit, exclude_kernel, exclude_hv, enable_on_exec
    attr[5] = 1 | 1 << 1 | 1 << 5 | 1 << 6 | 1 << 12;
    unsafe { syscall(298, attr.as_ptr(), 0i32, -1i32, -1i32, 8u64) as i32 }
}

fn take(fd: i32) -> u64 {
    let mut b = [0u8; 8];
    unsafe {
        if fd < 0 || read(fd, b.as_mut_ptr().cast(), 8) != 8 {
            b = [0; 8];
        }
        if fd >= 0 {
            close(fd);
        }
    }
    u64::from_le_bytes(b)
}

impl Run {
    pub fn new<S: Into<OsString>>(argv: impl IntoIterator<Item = S>) -> Run {
        Run { argv: argv.into_iter().map(Into::into).collect(), limit: 60, ..Default::default() }
    }
    pub fn cwd(mut self, d: &Path) -> Run {
        self.cwd = Some(d.to_path_buf());
        self
    }
    pub fn limit(mut self, s: u32) -> Run {
        self.limit = s;
        self
    }

    pub fn go(&self) -> Outcome {
        let mut c = Command::new(&self.argv[0]);
        c.args(&self.argv[1..]);
        if let Some(d) = &self.cwd {
            c.current_dir(d);
        }
        for (k, v) in &self.env {
            c.env(k, v);
        }
        match &self.stdin {
            Some(f) => match std::fs::File::open(f) {
                Ok(f) => c.stdin(f),
                Err(e) => return failed(format!("{}: {e}", f.display())),
            },
            None => c.stdin(Stdio::null()),
        };
        // Files in memory rather than pipes: the reader never wakes up during the run.
        let (Ok(mut out), Ok(mut err)) = (memfile(), memfile()) else { return failed("memfd".into()) };
        c.stdout(out.try_clone().unwrap());
        c.stderr(if self.merge { out.try_clone().unwrap() } else { err.try_clone().unwrap() });
        let (core, limit) = (self.core, self.limit);
        unsafe {
            c.pre_exec(move || {
                if let Some(k) = core {
                    let mut mask = [0u64; 16];
                    mask[k / 64] = 1 << (k % 64);
                    sched_setaffinity(0, 128, mask.as_ptr());
                }
                setrlimit(0, &[limit as u64, limit as u64 + 1]);
                setrlimit(1, &[1 << 30, 1 << 30]); // 1 GB of output is a runaway program
                setrlimit(4, &[0, 0]); // no core dumps
                alarm(limit * 3 + 5);
                Ok(())
            });
        }
        let (cy, ins) = if self.count { (counter(0), counter(1)) } else { (-1, -1) };
        let t = Instant::now();
        let child = match c.spawn() {
            Ok(ch) => ch,
            Err(e) => {
                take(cy);
                take(ins);
                return failed(format!("{}: {e}", self.argv[0].to_string_lossy()));
            }
        };
        let (mut status, mut ru) = (0i32, [0i64; 18]);
        unsafe { wait4(child.id() as i32, &mut status, 0, &mut ru) };
        let wall = t.elapsed().as_secs_f64();
        let st = std::process::ExitStatus::from_raw(status);
        let mut o = Outcome {
            code: st.code().unwrap_or_else(|| -st.signal().unwrap_or(99)),
            wall,
            cpu: (ru[0] + ru[2]) as f64 + (ru[1] + ru[3]) as f64 * 1e-6,
            sys: ru[2] as f64 + ru[3] as f64 * 1e-6,
            cycles: take(cy),
            instrs: take(ins),
            rss_kb: ru[4],
            preempted: ru[17],
            ..Default::default()
        };
        rewind_read(&mut out, &mut o.out);
        rewind_read(&mut err, &mut o.err);
        o
    }
}

fn failed(msg: String) -> Outcome {
    Outcome { code: -127, err: msg.into_bytes(), ..Default::default() }
}

fn memfile() -> std::io::Result<std::fs::File> {
    use std::os::fd::FromRawFd;
    let fd = unsafe { syscall(319, c"out".as_ptr(), 1u32) } as i32; // memfd_create, CLOEXEC
    if fd < 0 { Err(std::io::Error::last_os_error()) } else { Ok(unsafe { std::fs::File::from_raw_fd(fd) }) }
}

fn rewind_read(f: &mut std::fs::File, to: &mut Vec<u8>) {
    use std::io::Seek;
    let _ = f.rewind();
    let _ = f.read_to_end(to);
}

/// Splits a command line on spaces, with 'single' and "double" quotes.
pub fn words(s: &str) -> Vec<String> {
    let (mut v, mut cur, mut open, mut some) = (Vec::new(), String::new(), None, false);
    for c in s.chars() {
        match open {
            Some(q) if c == q => open = None,
            Some(_) => cur.push(c),
            None if c == '\'' || c == '"' => (open, some) = (Some(c), true),
            None if c.is_whitespace() => {
                if some || !cur.is_empty() {
                    v.push(std::mem::take(&mut cur));
                }
                some = false;
            }
            None => cur.push(c),
        }
    }
    if some || !cur.is_empty() {
        v.push(cur);
    }
    v
}
