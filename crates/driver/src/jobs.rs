//! `make -j8` starts eight links at once: with a thread per core each, the computer would be asked for eight times too much. Make lends tokens (its
//! "jobserver"): a process may do one thing at a time for free, and one more for each token it takes, to be given back.
use std::fs::{File, OpenOptions};
use std::io::{Read, Write};
use std::os::unix::fs::{FileTypeExt, OpenOptionsExt};
use std::sync::{Mutex, OnceLock};

const O_NONBLOCK: i32 = 0o4000;

enum Server {
    /// Nobody shares the computer with us that we know of.
    None,
    /// Where tokens are read, where they go back.
    Tokens(File, File),
    /// Make is there, but its pipe was not left open for us: the number of its jobs, if it says it.
    Closed(Option<usize>),
}

/// Tokens we hold: each must go back as it came.
static HELD: Mutex<Vec<u8>> = Mutex::new(Vec::new());
static SERVER: OnceLock<Server> = OnceLock::new();

fn find(flags: &str) -> Server {
    let mut place = None;
    let mut jobs = None;
    for w in flags.split_whitespace() {
        if let Some(p) = w.strip_prefix("--jobserver-auth=").or(w.strip_prefix("--jobserver-fds=")) {
            place = Some(p);
        } else if let Some(n) = w.strip_prefix("-j") {
            jobs = n.parse().ok();
        }
    }
    let Some(place) = place else { return Server::None };
    // A named pipe, or the numbers of two open files. Opened again, to read without waiting and without changing it for the others.
    let (from, to) = match place.strip_prefix("fifo:") {
        Some(path) => (path.to_string(), path.to_string()),
        None => match place.split_once(',') {
            Some((r, w)) => (format!("/proc/self/fd/{r}"), format!("/proc/self/fd/{w}")),
            None => return Server::Closed(jobs),
        },
    };
    let pipe = |p: &str| std::fs::metadata(p).is_ok_and(|m| m.file_type().is_fifo());
    if !pipe(&from) || !pipe(&to) {
        return Server::Closed(jobs);
    }
    let read = OpenOptions::new().read(true).custom_flags(O_NONBLOCK).open(from);
    let write = OpenOptions::new().write(true).custom_flags(O_NONBLOCK).open(to);
    match (read, write) {
        (Ok(r), Ok(w)) => Server::Tokens(r, w),
        _ => Server::Closed(jobs),
    }
}

/// How many threads to run now, `max` at most. To be asked again at each step: others may have finished.
pub fn threads(max: usize) -> usize {
    let server = SERVER.get_or_init(|| {
        // Cargo has its own name for it.
        let flags = ["MAKEFLAGS", "CARGO_MAKEFLAGS"].iter().filter_map(|n| std::env::var(n).ok()).find(|f| f.contains("--jobserver"));
        find(&flags.unwrap_or_default())
    });
    match server {
        Server::None => max,
        Server::Closed(jobs) => (max / jobs.unwrap_or(max).max(1)).max(1),
        Server::Tokens(read, _) => {
            let mut held = HELD.lock().unwrap_or_else(|e| e.into_inner());
            let mut byte = [0];
            while held.len() + 1 < max && matches!((&*read).read(&mut byte), Ok(1)) {
                held.push(byte[0]);
            }
            held.len() + 1
        }
    }
}

/// Gives every token back. Make waits for them.
pub fn give_back() {
    if let Some(Server::Tokens(_, write)) = SERVER.get() {
        let mut held = HELD.lock().unwrap_or_else(|e| e.into_inner());
        let _ = (&*write).write_all(&held);
        held.clear();
    }
}

/// Gives them back at the end of a compilation, whatever its result.
pub struct Loan;

impl Drop for Loan {
    fn drop(&mut self) {
        give_back();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn flags() {
        assert!(matches!(find(""), Server::None));
        assert!(matches!(find("s -j4"), Server::None));
        assert!(matches!(find(" -j6 --jobserver-auth=987,988 -- X=1"), Server::Closed(Some(6))));
        assert!(matches!(find("w --jobserver-auth=fifo:/nowhere/x"), Server::Closed(None)));
    }
}
