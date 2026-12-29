//! Zeus's memory allocator: `malloc` and its family, for whole programs.
//!
//! Each thread owns 4 MiB segments, cut in pages that hold blocks of one size. A page keeps its own free list, so blocks
//! allocated together stay together. Taking and giving back a block on its thread is a handful of instructions without any
//! atomic operation; a block freed by another thread goes on an atomic list of its page, which the owner collects.
#![no_std]
#![feature(thread_local)]
#![allow(clippy::missing_safety_doc)]

use core::ffi::{c_int, c_void};
use core::mem::offset_of;
use core::num::NonZeroUsize;
use core::ptr::{addr_of_mut, null_mut};
use core::sync::atomic::{AtomicPtr, AtomicU32, AtomicU64, AtomicUsize, Ordering::*};

const SEGMENT: usize = 4 << 20;
const SLICE: usize = 64 << 10;
const SLICES: usize = SEGMENT / SLICE;
/// Sizes with an entry in `Heap::direct`, by 16 bytes.
const DIRECT: usize = 1024;
/// Biggest block in a one-slice page.
const SMALL: usize = 8 << 10;
/// Biggest block that shares its page (of 8 slices) with others.
const MEDIUM: usize = 128 << 10;
/// Biggest block in a segment shared with others: beyond, a block has its own mapping.
const LARGE: usize = 2 << 20;
const CLASSES: usize = 48;
/// Empty segments and big mappings a thread keeps for later.
const SPARE_SEGMENTS: usize = 4;
const SPARE_MAPPINGS: usize = 8;
const SPARE_BYTES: usize = 64 << 20;

unsafe extern "C" {
    fn mmap(at: *mut c_void, len: usize, prot: c_int, flags: c_int, fd: c_int, off: i64) -> *mut c_void;
    fn munmap(at: *mut c_void, len: usize) -> c_int;
    fn mremap(at: *mut c_void, old: usize, new: usize, flags: c_int, ...) -> *mut c_void;
    fn __errno_location() -> *mut c_int;
    fn pthread_key_create(key: *mut u32, destructor: unsafe extern "C" fn(*mut c_void)) -> c_int;
    fn pthread_setspecific(key: u32, value: *const c_void) -> c_int;
    fn abort() -> !;
}

#[panic_handler]
fn panic(_: &core::panic::PanicInfo) -> ! {
    unsafe { abort() }
}

struct Block {
    next: *mut Block,
}

#[repr(C, align(64))]
struct Page {
    /// Blocks ready to be given.
    free: *mut Block,
    /// Blocks given back by the owner since the last look: kept apart so that `free` empties at a regular pace.
    returned: *mut Block,
    /// Blocks given back by other threads.
    remote: AtomicPtr<Block>,
    used: u32,
    /// SPECIAL when freeing needs more than a push: a full page, or one with over-aligned blocks.
    flags: u32,
    block: usize,
    prev: *mut Page,
    next: *mut Page,
    /// Blocks made so far, and how many fit.
    made: u16,
    room: u16,
    /// In the entry of any slice: its page's first slice.
    first: u8,
    slices: u8,
    class: u8,
}

const FULL: u32 = 1;
const ALIGNED: u32 = 2;

#[repr(C)]
struct Segment {
    /// The heap it belongs to, null when its thread has ended.
    owner: AtomicPtr<Heap>,
    /// Used slices, one bit each.
    map: u64,
    /// Large blocks freed by other threads, as the bit of their first slice.
    remote: AtomicU64,
    /// Bytes mapped, when it holds a single big block.
    mapped: usize,
    prev: *mut Segment,
    next: *mut Segment,
    pages: [Page; SLICES],
}

const HEADER: usize = size_of::<Segment>().next_multiple_of(64);
/// Where a big block starts in its mapping.
const BIG_START: usize = 4096;
const _: () = assert!(size_of::<Page>() == 64 && HEADER < SLICE && offset_of!(Segment, pages) <= BIG_START);

struct List {
    /// Pages with blocks to give, or that may have some.
    open: *mut Page,
    last: *mut Page,
    /// Ring of pages found full; points to the next one to look at again.
    full: *mut Page,
}

struct Heap {
    /// The page to take from, by size.
    direct: [*mut Page; DIRECT / 16 + 1],
    lists: [List; CLASSES],
    /// Ring of segments, from the next one to look at for room.
    segments: *mut Segment,
    spare: *mut Segment,
    spares: usize,
    /// Freed big mappings: (address, bytes).
    big: [(usize, usize); SPARE_MAPPINGS],
    big_bytes: usize,
    registered: bool,
}

/// The page of the sizes that have none: always empty.
#[repr(transparent)]
struct Shared(Page);
unsafe impl Sync for Shared {}
static EMPTY: Shared = Shared(Page {
    free: null_mut(),
    returned: null_mut(),
    remote: AtomicPtr::new(null_mut()),
    used: 0,
    flags: 0,
    block: 0,
    prev: null_mut(),
    next: null_mut(),
    made: 0,
    room: 0,
    first: 0,
    slices: 0,
    class: 0,
});
const NO_PAGE: *mut Page = &raw const EMPTY as *mut Page;

#[thread_local]
static mut HEAP: Heap = Heap {
    direct: [NO_PAGE; DIRECT / 16 + 1],
    lists: [const { List { open: null_mut(), last: null_mut(), full: null_mut() } }; CLASSES],
    segments: null_mut(),
    spare: null_mut(),
    spares: 0,
    big: [(0, 0); SPARE_MAPPINGS],
    big_bytes: 0,
    registered: false,
};

/// Segments left by ended threads that still hold live blocks.
static ORPHANS: AtomicPtr<Segment> = AtomicPtr::new(null_mut());
/// 0: not made, 1: being made, 2 + key.
static KEY: AtomicU32 = AtomicU32::new(0);
/// Where the next segment is asked for: usually free, so usually aligned at once.
static HINT: AtomicUsize = AtomicUsize::new(0);

/// 16-byte steps up to 128, then four sizes per doubling.
#[inline]
const fn class_of(size: usize) -> usize {
    if size <= 128 {
        return if size == 0 { 0 } else { (size - 1) >> 4 };
    }
    let s = size - 1;
    let top = 63 - s.leading_zeros() as usize;
    8 + (top - 7) * 4 + ((s >> (top - 2)) & 3)
}
#[inline]
const fn class_size(class: usize) -> usize {
    if class < 8 {
        return (class + 1) << 4;
    }
    let (top, step) = (7 + (class - 8) / 4, (class - 8) % 4 + 1);
    (1 << top) + (step << (top - 2))
}
const _: () = {
    let mut s = 1;
    while s <= MEDIUM {
        let c = class_of(s);
        assert!(c < CLASSES && class_size(c) >= s && (c == 0 || class_size(c - 1) < s) && class_size(c) % 16 == 0);
        s += if s < 2048 { 1 } else { 509 };
    }
};

#[inline]
unsafe fn segment_of(p: *mut u8) -> *mut Segment {
    p.wrapping_sub(p as usize & (SEGMENT - 1)).cast()
}
/// Start of a page's blocks.
#[inline]
unsafe fn page_start(seg: *mut Segment, page: *mut Page) -> *mut u8 {
    unsafe {
        let first = (*page).first as usize;
        seg.cast::<u8>().add(if first == 0 { HEADER } else { first * SLICE })
    }
}

// ---- mappings ----

unsafe fn map(len: usize) -> *mut u8 {
    unsafe {
        // PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS
        let get = |at: usize, len: usize| mmap(at as *mut c_void, len, 3, 0x22, -1, 0) as usize;
        const FAILED: usize = usize::MAX;
        let hint = HINT.load(Relaxed);
        if hint != 0 {
            let p = get(hint, len);
            if p == FAILED {
                return null_mut();
            }
            if p % SEGMENT == 0 {
                HINT.store(p.wrapping_sub(len.next_multiple_of(SEGMENT)), Relaxed);
                return p as *mut u8;
            }
            munmap(p as *mut c_void, len);
        }
        let p = get(0, len + SEGMENT);
        if p == FAILED {
            return null_mut();
        }
        let start = p.next_multiple_of(SEGMENT);
        if start != p {
            munmap(p as *mut c_void, start - p);
        }
        let (end, all) = (start + len.next_multiple_of(4096), p + (len + SEGMENT).next_multiple_of(4096));
        if end != all {
            munmap(end as *mut c_void, all - end);
        }
        HINT.store(start.wrapping_sub(SEGMENT), Relaxed);
        start as *mut u8
    }
}

unsafe extern "C" fn thread_end(_: *mut c_void) {
    unsafe {
        let heap = &mut *addr_of_mut!(HEAP);
        heap.registered = false;
        for b in &mut heap.big {
            if b.0 != 0 {
                munmap(b.0 as *mut c_void, b.1);
                *b = (0, 0);
            }
        }
        heap.big_bytes = 0;
        while !heap.spare.is_null() {
            let s = heap.spare;
            heap.spare = (*s).next;
            munmap(s.cast(), SEGMENT);
        }
        heap.spares = 0;
        heap.direct = [NO_PAGE; DIRECT / 16 + 1];
        heap.lists = [const { List { open: null_mut(), last: null_mut(), full: null_mut() } }; CLASSES];
        let mut s = core::mem::replace(&mut heap.segments, null_mut());
        if !s.is_null() {
            // Opens the ring.
            (*(*s).prev).next = null_mut();
        }
        while !s.is_null() {
            let next = (*s).next;
            (*s).owner.store(null_mut(), Release);
            let mut head = ORPHANS.load(Relaxed);
            loop {
                (*s).next = head;
                match ORPHANS.compare_exchange_weak(head, s, Release, Relaxed) {
                    Ok(_) => break,
                    Err(h) => head = h,
                }
            }
            s = next;
        }
    }
}

/// Asks to be told when this thread ends.
#[cold]
unsafe fn register(heap: *mut Heap) {
    unsafe {
        (*heap).registered = true;
        let mut key = KEY.load(Acquire);
        if key == 0 && KEY.compare_exchange(0, 1, Acquire, Relaxed).is_ok() {
            let mut k = 0;
            pthread_key_create(&mut k, thread_end);
            KEY.store(k + 2, Release);
            key = k + 2;
        }
        while key == 1 {
            core::hint::spin_loop();
            key = KEY.load(Acquire);
        }
        pthread_setspecific(key - 2, heap.cast());
    }
}

// No bounds check in here: there is no panic to report to, and every class, slice and slot is bounded by the constants above.
#[inline]
unsafe fn slice_entry(s: *mut Segment, i: usize) -> *mut Page {
    unsafe { (&raw mut (*s).pages as *mut Page).add(i) }
}
#[inline]
unsafe fn size_of_block(page: *mut Page) -> NonZeroUsize {
    unsafe { NonZeroUsize::new_unchecked((*page).block) }
}

impl Heap {
    #[inline]
    unsafe fn list(&mut self, class: usize) -> *mut List {
        unsafe { (&raw mut self.lists as *mut List).add(class) }
    }
    /// Puts a segment first in the ring.
    unsafe fn link_segment(&mut self, s: *mut Segment) {
        unsafe {
            let at = self.segments;
            if at.is_null() {
                (*s).prev = s;
                (*s).next = s;
            } else {
                let before = (*at).prev;
                (*s).prev = before;
                (*s).next = at;
                (*before).next = s;
                (*at).prev = s;
            }
            self.segments = s;
        }
    }
    unsafe fn unlink_segment(&mut self, s: *mut Segment) {
        unsafe {
            let (p, n) = ((*s).prev, (*s).next);
            if n == s {
                self.segments = null_mut();
                return;
            }
            (*p).next = n;
            (*n).prev = p;
            if self.segments == s {
                self.segments = n;
            }
        }
    }

    /// Takes over the segments of ended threads. True if there were some.
    unsafe fn adopt(&mut self) -> bool {
        unsafe {
            if ORPHANS.load(Relaxed).is_null() {
                return false;
            }
            let mut s = ORPHANS.swap(null_mut(), Acquire);
            let found = !s.is_null();
            while !s.is_null() {
                let next = (*s).next;
                (*s).owner.store(self, Release);
                self.link_segment(s);
                let mut freed = (*s).remote.swap(0, Acquire);
                while freed != 0 {
                    let page = &(*slice_entry(s, freed.trailing_zeros() as usize));
                    freed &= freed - 1;
                    (*s).map &= !slice_mask(page.first, page.slices);
                }
                let mut left = (*s).map;
                let mut last = null_mut();
                while left != 0 {
                    let page = &raw mut (*slice_entry(s, left.trailing_zeros() as usize));
                    left &= !slice_mask((*page).first, (*page).slices);
                    if (*page).class == LARGE_CLASS {
                        continue;
                    }
                    (*page).flags &= !FULL;
                    collect(page);
                    self.open_page(page);
                    if (*page).used == 0 {
                        last = page;
                    }
                }
                // Freeing the last page may free the segment: do it once done with it.
                if !last.is_null() {
                    self.retire(last);
                }
                s = next;
            }
            found
        }
    }

    /// `n` slices in a row, as a page without blocks yet.
    unsafe fn new_page(&mut self, n: usize) -> *mut Page {
        unsafe {
            for round in 0..2 {
                // Not all of them each time: the ring turns, so that each gets its turn.
                let mut looks = 8;
                let start = self.segments;
                while !self.segments.is_null() && looks > 0 {
                    let s = self.segments;
                    if (*s).remote.load(Relaxed) != 0 {
                        let mut freed = (*s).remote.swap(0, Acquire);
                        while freed != 0 {
                            let page = &(*slice_entry(s, freed.trailing_zeros() as usize));
                            freed &= freed - 1;
                            (*s).map &= !slice_mask(page.first, page.slices);
                        }
                    }
                    let mut runs = !(*s).map;
                    let mut have = 1;
                    while have < n {
                        let step = have.min(n - have);
                        runs &= runs >> step;
                        have += step;
                    }
                    if runs != 0 {
                        let first = runs.trailing_zeros() as u8;
                        (*s).map |= slice_mask(first, n as u8);
                        for i in 0..n {
                            (*slice_entry(s, first as usize + i)).first = first;
                        }
                        let page = &raw mut (*slice_entry(s, first as usize));
                        (*page).slices = n as u8;
                        return page;
                    }
                    self.segments = (*s).next;
                    looks -= 1;
                    if self.segments == start {
                        break;
                    }
                }
                if round == 0 && self.adopt() {
                    continue;
                }
                break;
            }
            let mut s = self.spare;
            if s.is_null() {
                s = map(SEGMENT).cast();
                if s.is_null() {
                    return s.cast();
                }
                if !self.registered {
                    register(self);
                }
            } else {
                self.spare = (*s).next;
                self.spares -= 1;
            }
            (*s).owner.store(self, Relaxed);
            (*s).map = 0;
            (*s).remote.store(0, Relaxed);
            (*s).mapped = 0;
            self.link_segment(s);
            // A new segment always has room for up to 32 slices.
            self.new_page(n)
        }
    }

    unsafe fn open_page(&mut self, page: *mut Page) {
        unsafe {
            let class = (*page).class as usize;
            let list = &mut (*self.list(class));
            (*page).prev = null_mut();
            (*page).next = list.open;
            if list.open.is_null() { list.last = page } else { (*list.open).prev = page }
            list.open = page;
            self.point_to(class, page);
        }
    }
    /// Puts a page behind the others of its class: it gathers more free blocks before its turn comes.
    unsafe fn queue_page(&mut self, page: *mut Page) {
        unsafe {
            let list = &mut (*self.list((*page).class as usize));
            if list.open.is_null() {
                return self.open_page(page);
            }
            (*page).prev = list.last;
            (*page).next = null_mut();
            (*list.last).next = page;
            list.last = page;
        }
    }
    /// Sizes of this class are now taken from that page.
    unsafe fn point_to(&mut self, class: usize, page: *mut Page) {
        let hi = class_size(class) / 16;
        let lo = if class == 0 { 0 } else { class_size(class - 1) / 16 + 1 };
        if hi < self.direct.len() {
            for d in unsafe { self.direct.get_unchecked_mut(lo..=hi) } {
                *d = page;
            }
        }
    }
    unsafe fn close_page(&mut self, page: *mut Page) {
        unsafe {
            let (p, n, class) = ((*page).prev, (*page).next, (*page).class as usize);
            if n.is_null() { (*self.list(class)).last = p } else { (*n).prev = p }
            if p.is_null() {
                (*self.list(class)).open = n;
                self.point_to(class, if n.is_null() { NO_PAGE } else { n });
            } else {
                (*p).next = n;
            }
        }
    }
    unsafe fn enter_full(&mut self, page: *mut Page) {
        unsafe {
            (*page).flags |= FULL;
            let ring = &mut (*self.list((*page).class as usize)).full;
            if ring.is_null() {
                (*page).prev = page;
                (*page).next = page;
                *ring = page;
            } else {
                let (at, before) = (*ring, (**ring).prev);
                (*page).prev = before;
                (*page).next = at;
                (*before).next = page;
                (*at).prev = page;
            }
        }
    }
    unsafe fn leave_full(&mut self, page: *mut Page) {
        unsafe {
            (*page).flags &= !FULL;
            let ring = &mut (*self.list((*page).class as usize)).full;
            let (p, n) = ((*page).prev, (*page).next);
            if n == page {
                *ring = null_mut();
                return;
            }
            (*p).next = n;
            (*n).prev = p;
            if *ring == page {
                *ring = n;
            }
        }
    }

    /// Gives back a page without a live block, unless it is the only one of its size.
    #[inline(never)]
    unsafe fn retire(&mut self, page: *mut Page) {
        unsafe {
            if (*page).class != LARGE_CLASS {
                if (*page).prev.is_null() && (*page).next.is_null() {
                    return;
                }
                self.close_page(page);
            }
            let s = segment_of(page.cast());
            (*s).map &= !slice_mask((*page).first, (*page).slices);
            if (*s).map == 0 {
                self.unlink_segment(s);
                if self.spares < SPARE_SEGMENTS {
                    (*s).next = self.spare;
                    self.spare = s;
                    self.spares += 1;
                } else {
                    munmap(s.cast(), SEGMENT);
                }
            }
        }
    }

    /// A page of this class with at least one block in `free`.
    unsafe fn page_with_room(&mut self, class: usize) -> *mut Page {
        unsafe {
            loop {
                let page = (*self.list(class)).open;
                if page.is_null() {
                    break;
                }
                if (*page).free.is_null() {
                    collect(page);
                    if (*page).free.is_null() && !extend(page) {
                        self.close_page(page);
                        self.enter_full(page);
                        continue;
                    }
                }
                self.point_to(class, page);
                return page;
            }
            // Other threads may have freed blocks of full pages: look at a few each time, so that all get their turn.
            for _ in 0..16 {
                let page = (*self.list(class)).full;
                if page.is_null() {
                    break;
                }
                (*self.list(class)).full = (*page).next;
                if !(*page).remote.load(Relaxed).is_null() {
                    collect(page);
                    self.leave_full(page);
                    self.open_page(page);
                    return page;
                }
                if (*page).next == page {
                    break;
                }
            }
            let block = class_size(class);
            let page = self.new_page(if block <= SMALL { 1 } else { 8 });
            if page.is_null() {
                return page;
            }
            let seg = segment_of(page.cast());
            let bytes = (*page).slices as usize * SLICE - if (*page).first == 0 { HEADER } else { 0 };
            (*page).free = null_mut();
            (*page).returned = null_mut();
            (*page).remote.store(null_mut(), Relaxed);
            (*page).used = 0;
            (*page).flags = 0;
            (*page).block = block;
            (*page).made = 0;
            (*page).room = (bytes / size_of_block(page)) as u16;
            (*page).class = class as u8;
            debug_assert!(!seg.is_null());
            extend(page);
            self.open_page(page);
            page
        }
    }

    #[cold]
    #[inline(never)]
    unsafe fn slow(&mut self, size: usize) -> *mut u8 {
        unsafe {
            if size <= MEDIUM {
                let page = self.page_with_room(class_of(size));
                if page.is_null() {
                    return no_memory();
                }
                let b = (*page).free;
                (*page).free = (*b).next;
                (*page).used += 1;
                return b.cast();
            }
            if size <= LARGE {
                let page = self.new_page(size.div_ceil(SLICE));
                if page.is_null() {
                    return no_memory();
                }
                let page = if (*page).first == 0 && (*page).slices as usize * SLICE - HEADER < size {
                    // The header eats the first slice of a segment: take one more slice.
                    let s = segment_of(page.cast());
                    let n = (*page).slices as usize;
                    if n + 1 < SLICES && (*s).map & slice_mask(n as u8, 1) == 0 {
                        (*s).map |= slice_mask(n as u8, 1);
                        (*slice_entry(s, n)).first = 0;
                        (*page).slices += 1;
                        page
                    } else {
                        (*page).class = LARGE_CLASS;
                        (*page).used = 0;
                        self.retire(page);
                        return self.big(size);
                    }
                } else {
                    page
                };
                (*page).free = null_mut();
                (*page).returned = null_mut();
                (*page).remote.store(null_mut(), Relaxed);
                (*page).used = 1;
                (*page).flags = FULL;
                (*page).class = LARGE_CLASS;
                (*page).made = 1;
                (*page).room = 1;
                (*page).block = (*page).slices as usize * SLICE - if (*page).first == 0 { HEADER } else { 0 };
                return page_start(segment_of(page.cast()), page);
            }
            self.big(size)
        }
    }

    /// A block with its own mapping.
    unsafe fn big(&mut self, size: usize) -> *mut u8 {
        unsafe {
            if size > isize::MAX as usize - SEGMENT {
                return no_memory();
            }
            let len = (size + BIG_START).next_multiple_of(4096);
            let mut best = SPARE_MAPPINGS;
            for (i, b) in self.big.iter().enumerate() {
                if b.1 >= len && b.1 / 4 * 3 <= len && (best == SPARE_MAPPINGS || b.1 < self.big.get_unchecked(best).1) {
                    best = i;
                }
            }
            let (s, mapped): (*mut Segment, usize) = if best < SPARE_MAPPINGS {
                let (at, n) = core::mem::replace(self.big.get_unchecked_mut(best), (0, 0));
                self.big_bytes -= n;
                (at as *mut Segment, n)
            } else {
                if !self.registered {
                    register(self);
                }
                (map(len).cast(), len)
            };
            if s.is_null() {
                return no_memory();
            }
            // No heap owns it: any thread frees it the same way.
            (*s).owner.store(BIG, Relaxed);
            (*s).mapped = mapped;
            s.cast::<u8>().add(BIG_START)
        }
    }
    unsafe fn free_big(&mut self, s: *mut Segment) {
        unsafe {
            let n = (*s).mapped;
            if n <= SPARE_BYTES / 2 && self.big_bytes + n <= SPARE_BYTES {
                if let Some(b) = self.big.iter_mut().find(|b| b.0 == 0) {
                    *b = (s as usize, n);
                    self.big_bytes += n;
                    if !self.registered {
                        register(self);
                    }
                    return;
                }
            }
            munmap(s.cast(), n);
        }
    }

    /// Frees a block of ours that needs care.
    #[cold]
    #[inline(never)]
    unsafe fn free_slow(&mut self, seg: *mut Segment, page: *mut Page, p: *mut u8) {
        unsafe {
            if (*page).class == LARGE_CLASS {
                (*page).used = 0;
                return self.retire(page);
            }
            let start = page_start(seg, page);
            let b: *mut Block = start.add((p as usize - start as usize) / size_of_block(page) * (*page).block).cast();
            (*b).next = (*page).returned;
            (*page).returned = b;
            (*page).used -= 1;
            if (*page).flags & FULL != 0 {
                self.leave_full(page);
                self.queue_page(page);
            }
            if (*page).used == 0 {
                self.retire(page);
            }
        }
    }
}

const LARGE_CLASS: u8 = 255;
/// Marks a mapping of its own in `Segment::owner`.
const BIG: *mut Heap = 1 as *mut Heap;

#[inline]
const fn slice_mask(first: u8, n: u8) -> u64 {
    (u64::MAX >> (64 - n as u32)) << first
}

/// Moves what was given back to `free`, when it is empty.
unsafe fn collect(page: *mut Page) {
    unsafe {
        if !(*page).remote.load(Relaxed).is_null() {
            let mut b = (*page).remote.swap(null_mut(), Acquire);
            while !b.is_null() {
                let next = (*b).next;
                (*b).next = (*page).returned;
                (*page).returned = b;
                (*page).used -= 1;
                b = next;
            }
        }
        if (*page).free.is_null() {
            (*page).free = core::mem::replace(&mut (*page).returned, null_mut());
        }
    }
}

/// Makes more blocks, a few at a time so as not to touch memory for nothing. False when the page has them all.
unsafe fn extend(page: *mut Page) -> bool {
    unsafe {
        let left = ((*page).room - (*page).made) as usize;
        if left == 0 {
            return false;
        }
        let n = left.min((4096 / size_of_block(page)).max(1));
        let first = page_start(segment_of(page.cast()), page).add((*page).made as usize * (*page).block);
        for i in 0..n - 1 {
            let b: *mut Block = first.add(i * (*page).block).cast();
            (*b).next = first.add((i + 1) * (*page).block).cast();
        }
        (*first.add((n - 1) * (*page).block).cast::<Block>()).next = null_mut();
        (*page).free = first.cast();
        (*page).made += n as u16;
        true
    }
}

#[cold]
unsafe fn no_memory() -> *mut u8 {
    unsafe {
        *__errno_location() = 12;
        null_mut()
    }
}

/// Bytes usable at `p`.
#[inline]
unsafe fn usable(p: *mut u8) -> usize {
    unsafe {
        let seg = segment_of(p);
        if (*seg).owner.load(Relaxed) == BIG {
            return (*seg).mapped - (p as usize - seg as usize);
        }
        let page = page_of(seg, p);
        let start = page_start(seg, page);
        (*page).block - (p as usize - start as usize) % size_of_block(page)
    }
}
#[inline]
unsafe fn page_of(seg: *mut Segment, p: *mut u8) -> *mut Page {
    unsafe {
        let slice = (p as usize - seg as usize) / SLICE;
        let pages = &raw mut (*seg).pages as *mut Page;
        pages.add((*pages.add(slice)).first as usize)
    }
}

// The two fast paths, which Zeus inlines in the program. Their accesses are volatile: the optimizer knows that `malloc`
// touches nothing the program can see, so it would otherwise move them across a call that uses the same heap.
#[inline]
unsafe fn take(size: usize) -> *mut u8 {
    unsafe {
        let heap = addr_of_mut!(HEAP);
        if size <= DIRECT {
            let page = (&raw const (*heap).direct as *const *mut Page).add(size.wrapping_add(15) / 16).read_volatile();
            let b = (&raw const (*page).free).read_volatile();
            if !b.is_null() {
                (&raw mut (*page).free).write_volatile((&raw const (*b).next).read_volatile());
                let used = &raw mut (*page).used;
                used.write_volatile(used.read_volatile().wrapping_add(1));
                return b.cast();
            }
        }
        (*heap).slow(size)
    }
}

#[inline]
unsafe fn give(p: *mut u8) {
    unsafe {
        if p.is_null() {
            return;
        }
        let seg = segment_of(p);
        let heap = addr_of_mut!(HEAP);
        if (*seg).owner.load(Relaxed) != heap {
            return give_away(seg, p);
        }
        let slice = (p as usize - seg as usize) / SLICE;
        let pages = &raw mut (*seg).pages as *mut Page;
        let page = pages.add((&raw const (*pages.add(slice)).first).read_volatile() as usize);
        if (&raw const (*page).flags).read_volatile() != 0 {
            return (*heap).free_slow(seg, page, p);
        }
        let b: *mut Block = p.cast();
        (&raw mut (*b).next).write_volatile((&raw const (*page).returned).read_volatile());
        (&raw mut (*page).returned).write_volatile(b);
        let used = &raw mut (*page).used;
        let left = used.read_volatile().wrapping_sub(1);
        used.write_volatile(left);
        if left == 0 {
            (*heap).retire(page);
        }
    }
}

/// Frees a block of another thread, or one with its own mapping.
#[cold]
#[inline(never)]
unsafe fn give_away(seg: *mut Segment, p: *mut u8) {
    unsafe {
        if (*seg).owner.load(Relaxed) == BIG {
            return (*addr_of_mut!(HEAP)).free_big(seg);
        }
        let page = page_of(seg, p);
        if (*page).class == LARGE_CLASS {
            (*seg).remote.fetch_or(1 << (*page).first, Release);
            return;
        }
        let start = page_start(seg, page);
        let b: *mut Block = start.add((p as usize - start as usize) / size_of_block(page) * (*page).block).cast();
        let mut head = (*page).remote.load(Relaxed);
        loop {
            (*b).next = head;
            match (*page).remote.compare_exchange_weak(head, b, Release, Relaxed) {
                Ok(_) => return,
                Err(h) => head = h,
            }
        }
    }
}

unsafe fn take_aligned(align: usize, size: usize) -> *mut u8 {
    unsafe {
        if align <= 16 {
            return take(size);
        }
        if align > SEGMENT / 2 || size > isize::MAX as usize - SEGMENT {
            return no_memory();
        }
        if size + align > LARGE {
            // Aligned blocks of their own mapping start further in it.
            let start = BIG_START.next_multiple_of(align);
            let p = (*addr_of_mut!(HEAP)).big(size + start - BIG_START);
            return if p.is_null() { p } else { p.add(start - BIG_START) };
        }
        let p = take(size + align - 1);
        if p.is_null() || p as usize & (align - 1) == 0 {
            return p;
        }
        let page = page_of(segment_of(p), p);
        (*page).flags |= ALIGNED;
        p.add(align - (p as usize & (align - 1)))
    }
}

// ---- the C interface ----

#[unsafe(no_mangle)]
pub unsafe extern "C" fn malloc(size: usize) -> *mut u8 {
    unsafe { take(size) }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn free(p: *mut u8) {
    unsafe { give(p) }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn calloc(n: usize, size: usize) -> *mut u8 {
    unsafe {
        let Some(bytes) = n.checked_mul(size) else { return no_memory() };
        if bytes > LARGE {
            // Fresh mappings are already zero; reused ones are not.
            let heap = &mut *addr_of_mut!(HEAP);
            let had = heap.big_bytes;
            let p = heap.big(bytes);
            if !p.is_null() && heap.big_bytes != had {
                core::ptr::write_bytes(p, 0, bytes);
            }
            return p;
        }
        let p = take(bytes);
        if !p.is_null() {
            core::ptr::write_bytes(p, 0, bytes);
        }
        p
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn realloc(p: *mut u8, size: usize) -> *mut u8 {
    unsafe {
        if p.is_null() {
            return take(size);
        }
        if size == 0 {
            give(p);
            return null_mut();
        }
        let have = usable(p);
        if size <= have && size >= have / 2 {
            return p;
        }
        let seg = segment_of(p);
        if (*seg).owner.load(Relaxed) == addr_of_mut!(HEAP) && size <= LARGE && size > have {
            // A large block can take the free slices behind it.
            let page = page_of(seg, p);
            let (first, n) = ((*page).first, (*page).slices);
            let more = (size - have).div_ceil(SLICE) as u8;
            if (*page).class == LARGE_CLASS && (first + n + more) as usize <= SLICES {
                let mask = slice_mask(first + n, more);
                if (*seg).map & mask == 0 {
                    (*seg).map |= mask;
                    for i in n..n + more {
                        (*slice_entry(seg, (first + i) as usize)).first = first;
                    }
                    (*page).slices += more;
                    (*page).block += more as usize * SLICE;
                    return p;
                }
            }
        }
        if (*seg).owner.load(Relaxed) == BIG && size > LARGE && size < isize::MAX as usize - SEGMENT {
            return resize_big(seg, p, size);
        }
        let new = take(size);
        if !new.is_null() {
            core::ptr::copy_nonoverlapping(p, new, have.min(size));
            give(p);
        }
        new
    }
}

/// Grows or shrinks a mapping by moving its pages, not its bytes.
#[cold]
unsafe fn resize_big(seg: *mut Segment, p: *mut u8, size: usize) -> *mut u8 {
    unsafe {
        let at = p as usize - seg as usize;
        // Room for later growth: a buffer that grew once usually grows again.
        let (old, len) = ((*seg).mapped, (at + size + size / 8).next_multiple_of(4096));
        let there = mremap(seg.cast(), old, len, 0);
        if there as usize != usize::MAX {
            (*seg).mapped = len;
            return p;
        }
        let new = map(len);
        if new.is_null() {
            return no_memory();
        }
        // MREMAP_MAYMOVE | MREMAP_FIXED: replaces the pages just reserved.
        if mremap(seg.cast(), old, len, 3, new.cast::<c_void>()) as usize == usize::MAX {
            core::ptr::copy_nonoverlapping(seg.cast::<u8>(), new, old.min(len));
            munmap(seg.cast(), old);
        }
        (*new.cast::<Segment>()).mapped = len;
        new.add(at)
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn reallocarray(p: *mut u8, n: usize, size: usize) -> *mut u8 {
    match n.checked_mul(size) {
        Some(bytes) => unsafe { realloc(p, bytes) },
        None => unsafe { no_memory() },
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn aligned_alloc(align: usize, size: usize) -> *mut u8 {
    unsafe {
        if !align.is_power_of_two() {
            *__errno_location() = 22;
            return null_mut();
        }
        take_aligned(align, size)
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn memalign(align: usize, size: usize) -> *mut u8 {
    unsafe { aligned_alloc(align.next_power_of_two(), size) }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn posix_memalign(out: *mut *mut u8, align: usize, size: usize) -> c_int {
    unsafe {
        if !align.is_power_of_two() || align < 8 {
            return 22;
        }
        let p = take_aligned(align, size);
        if p.is_null() {
            return 12;
        }
        *out = p;
        0
    }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn valloc(size: usize) -> *mut u8 {
    unsafe { take_aligned(4096, size) }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn pvalloc(size: usize) -> *mut u8 {
    unsafe { take_aligned(4096, size.next_multiple_of(4096)) }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn malloc_usable_size(p: *mut u8) -> usize {
    if p.is_null() { 0 } else { unsafe { usable(p) } }
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn cfree(p: *mut u8) {
    unsafe { give(p) }
}
