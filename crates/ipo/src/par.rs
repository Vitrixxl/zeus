//! Runs work over all functions on several threads. What comes out never depends on their number.
use zeus_ir::{Ctx, Func, Module};
use std::collections::BinaryHeap;
use std::sync::atomic::{AtomicU32, AtomicUsize, Ordering};
use std::sync::{Condvar, Mutex};

/// Instructions that make it worth waking one more thread, and that a thread takes at once.
const PER_THREAD: usize = 8000;
const BATCH: usize = 1500;

/// Threads to use when the user says nothing.
pub fn threads() -> usize {
    std::thread::available_parallelism().map_or(1, |n| n.get())
}

/// Shares a slice between threads that each touch different elements.
pub(crate) struct Slots<T>(*mut T, usize);
// SAFETY: every user hands an element to one thread at a time (see the callers).
unsafe impl<T: Send> Sync for Slots<T> {}
unsafe impl<T: Send> Send for Slots<T> {}

impl<T> Slots<T> {
    pub fn new(s: &mut [T]) -> Slots<T> {
        Slots(s.as_mut_ptr(), s.len())
    }
    /// # Safety
    /// No other reference to element `i` may be alive.
    #[allow(clippy::mut_from_ref)]
    pub unsafe fn get_mut(&self, i: usize) -> &mut T {
        assert!(i < self.1);
        unsafe { &mut *self.0.add(i) }
    }
    /// # Safety
    /// Nobody may be writing to element `i`.
    pub unsafe fn get(&self, i: usize) -> &T {
        assert!(i < self.1);
        unsafe { &*self.0.add(i) }
    }
}

/// Calls `f(index, item, scratch)` for every item, the largest first, and returns the results in the order of the items.
pub fn map<T: Send, S: Default, R: Send>(
    items: &mut [T],
    threads: usize,
    size: impl Fn(&T) -> usize,
    f: impl Fn(usize, &mut T, &mut S) -> R + Sync,
) -> Vec<R> {
    let n = items.len();
    let mut sizes = Vec::new();
    let mut threads = threads.min(n);
    if threads > 1 {
        sizes.extend(items.iter().enumerate().map(|(i, t)| (size(t), i as u32)));
        threads = threads.min(sizes.iter().map(|s| s.0).sum::<usize>() / PER_THREAD + 1);
    }
    if threads <= 1 {
        let mut s = S::default();
        return items.iter_mut().enumerate().map(|(i, t)| f(i, t, &mut s)).collect();
    }
    sizes.sort_unstable_by_key(|&(s, i)| (std::cmp::Reverse(s), i));
    let mut out: Vec<Option<R>> = std::iter::repeat_with(|| None).take(n).collect();
    let (slots, results) = (Slots::new(items), Slots::new(&mut out));
    let next = AtomicUsize::new(0);
    let work = || {
        let mut s = S::default();
        loop {
            let at = next.load(Ordering::Relaxed);
            if at >= n {
                break;
            }
            let end = (at + 1 + BATCH / (sizes[at].0 + 1)).min(n);
            if next.compare_exchange(at, end, Ordering::Relaxed, Ordering::Relaxed).is_err() {
                continue;
            }
            for &(_, i) in &sizes[at..end] {
                // SAFETY: `at..end` belongs to this thread alone, and `sizes` names each item once.
                unsafe { *results.get_mut(i as usize) = Some(f(i as usize, slots.get_mut(i as usize), &mut s)) };
            }
        }
    };
    std::thread::scope(|sc| {
        for _ in 1..threads {
            sc.spawn(work);
        }
        work();
    });
    out.into_iter().map(|r| r.expect("every item was visited")).collect()
}

/// Runs `f` on every function. `S` is a scratch each thread keeps from one function to the next.
pub fn for_each_func<S: Default>(m: &mut Module, threads: usize, f: impl Fn(&Ctx, &mut Func, &mut S) + Sync) {
    map_funcs(m, threads, f);
}

/// Like [`for_each_func`], with a result for each function, in the order of `m.funcs`.
pub fn map_funcs<S: Default, R: Send>(
    m: &mut Module,
    threads: usize,
    f: impl Fn(&Ctx, &mut Func, &mut S) -> R + Sync,
) -> Vec<R> {
    let ctx = &m.ctx;
    map(&mut m.funcs, threads, |f| f.insts.len(), |_, func, s| f(ctx, func, s))
}

/// Tasks `0..n` where some must wait for others. `waits[i]` is how many tasks must end before `i`; `after(i)` lists those that
/// wait for `i`. The tasks with the most work hanging on them go first. With one thread, tasks run in increasing order, which
/// must respect the dependencies.
pub(crate) fn graph<'a, S: Default>(
    waits: &[u32],
    after: impl Fn(u32) -> &'a [u32] + Sync,
    weight: &[u32],
    threads: usize,
    f: impl Fn(u32, &mut S) + Sync,
) {
    let n = waits.len();
    let total: usize = weight.iter().map(|&w| w as usize).sum();
    let threads = threads.min(n).min(total / PER_THREAD + 1);
    if threads <= 1 {
        let mut s = S::default();
        (0..n as u32).for_each(|i| f(i, &mut s));
        return;
    }
    // Longest chain of work from the start of each task to the end.
    let mut rank = vec![0u64; n];
    for i in (0..n).rev() {
        rank[i] = weight[i] as u64 + 1 + after(i as u32).iter().map(|&j| rank[j as usize]).max().unwrap_or(0);
    }
    let waits: Vec<AtomicU32> = waits.iter().map(|&w| AtomicU32::new(w)).collect();
    struct Queue {
        ready: BinaryHeap<(u64, std::cmp::Reverse<u32>)>,
        left: usize,
    }
    let ready = (0..n as u32).filter(|&i| waits[i as usize].load(Ordering::Relaxed) == 0);
    let ready = ready.map(|i| (rank[i as usize], std::cmp::Reverse(i))).collect();
    let queue = Mutex::new(Queue { ready, left: n });
    let wake = Condvar::new();
    /// Lets the other threads go if this one panics.
    struct Bomb<'a>(&'a Mutex<Queue>, &'a Condvar);
    impl Drop for Bomb<'_> {
        fn drop(&mut self) {
            if std::thread::panicking() {
                if let Ok(mut q) = self.0.lock() {
                    q.left = 0;
                }
                self.1.notify_all();
            }
        }
    }
    let work = || {
        let _bomb = Bomb(&queue, &wake);
        let mut s = S::default();
        let mut mine: Option<u32> = None;
        loop {
            let i = match mine.take() {
                Some(i) => i,
                None => {
                    let mut q = queue.lock().unwrap();
                    loop {
                        if q.left == 0 {
                            return;
                        }
                        if let Some(t) = q.ready.pop() {
                            break t.1.0;
                        }
                        q = wake.wait(q).unwrap();
                    }
                }
            };
            f(i, &mut s);
            // The heaviest task this one frees runs here at once; the others go to the queue.
            let mut freed: Vec<u32> = Vec::new();
            for &j in after(i) {
                if waits[j as usize].fetch_sub(1, Ordering::AcqRel) == 1 {
                    freed.push(j);
                }
            }
            freed.sort_unstable_by_key(|&j| (rank[j as usize], std::cmp::Reverse(j)));
            mine = freed.pop();
            let mut q = queue.lock().unwrap();
            q.left = q.left.saturating_sub(1);
            for &j in &freed {
                q.ready.push((rank[j as usize], std::cmp::Reverse(j)));
            }
            if q.left == 0 {
                drop(q);
                wake.notify_all();
            } else {
                drop(q);
                freed.iter().for_each(|_| wake.notify_one());
            }
        }
    };
    std::thread::scope(|sc| {
        for _ in 1..threads {
            sc.spawn(work);
        }
        work();
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn results_keep_their_order() {
        let mut items: Vec<usize> = (0..500).map(|i| i * 7919 % 501).collect();
        let want: Vec<usize> = items.iter().map(|i| i + 1).collect();
        for t in [1, 8] {
            let mut items = items.clone();
            let got = map(&mut items, t, |i| i * 100, |_, x, seen: &mut usize| {
                *seen += 1;
                *x += 1;
                *x
            });
            assert_eq!((&got, &items), (&want, &want));
        }
        items.clear();
        assert!(map(&mut items, 4, |_| 1, |_, _, _: &mut ()| 0).is_empty());
    }

    #[test]
    fn graph_waits_for_dependencies() {
        // i waits for i / 2 and i - 1 (when i is a multiple of 3).
        let n = 2000u32;
        let deps = |i: u32| if i == 0 { vec![] } else if i % 3 == 0 && i - 1 != i / 2 { vec![i / 2, i - 1] } else { vec![i / 2] };
        let mut after = vec![Vec::new(); n as usize];
        let mut waits = vec![0; n as usize];
        for i in 0..n {
            for d in deps(i) {
                after[d as usize].push(i);
                waits[i as usize] += 1;
            }
        }
        for t in [1, 8] {
            let done: Vec<AtomicU32> = (0..n).map(|_| AtomicU32::new(0)).collect();
            graph(&waits, |i| &after[i as usize], &vec![100; n as usize], t, |i, _: &mut ()| {
                assert!(deps(i).iter().all(|&d| done[d as usize].load(Ordering::Acquire) == 1));
                done[i as usize].store(1, Ordering::Release);
            });
            assert!(done.iter().all(|d| d.load(Ordering::Relaxed) == 1));
        }
    }
}
