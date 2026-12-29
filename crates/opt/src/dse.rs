//! Stores nobody reads: written again before any read, or into something that ends.
//!
//! One backward walk. At each point, two things are known: places that will surely be written before being read, and local
//! objects that may still be read.
use crate::{
    alias::{Alias, Loc, ModRef, UNKNOWN},
    combine::goes_on,
    libc::{Lib, Libs},
};
use zeus_ir::*;

const NONE: u32 = u32::MAX;
const MOST: usize = 24;

#[derive(Default, Clone)]
struct State {
    /// Written before being read, whatever happens next.
    over: Vec<Loc>,
    /// Local objects that may be read later: a bit per tracked one.
    read: u64,
}

#[derive(Default)]
pub struct Dse {
    states: Vec<State>,
    seen: Vec<bool>,
    /// Local objects followed to their end: the root value of each.
    locals: Vec<u32>,
    /// Those that something reads or writes, apart from the markers of their life.
    touched: u64,
    markers: bool,
}

impl Dse {
    /// `alias` must describe the function as it is. The graph of blocks stays as it is.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg, alias: &Alias, libs: &Libs) -> bool {
        // Objects that end with the function, and that nothing else can point to.
        self.locals.clear();
        let mut stores = false;
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                let i = f.inst(v);
                match i.op {
                    Op::Alloca => {
                        if self.locals.len() < 64 && !alias.is_captured(v.0) {
                            self.locals.push(v.0);
                        }
                    }
                    Op::Call if self.locals.len() < 64 && i.ty.is_ptr() => {
                        if matches!(libs.of_call(ctx, f, v), Some(Lib::Malloc | Lib::Calloc | Lib::New | Lib::NewArray | Lib::RustAlloc))
                            && !alias.is_captured(v.0)
                            && !returned(f, cfg, alias, v.0)
                        {
                            self.locals.push(v.0);
                        }
                    }
                    Op::Store | Op::MemSet | Op::MemCpy | Op::MemMove => stores = true,
                    _ => {}
                }
                v = f.next(v);
            }
        }
        if !stores && self.locals.is_empty() {
            return false;
        }
        self.touched = 0;
        self.markers = false;
        let n = f.blocks.len();
        self.states.resize_with(n.max(self.states.len()), State::default);
        self.seen.clear();
        self.seen.resize(n, false);
        let mut changed = false;
        let all = if self.locals.len() == 64 { u64::MAX } else { (1 << self.locals.len()) - 1 };
        let mut cur = State::default();
        for &b in cfg.rpo.iter().rev() {
            if f.first(b).is_none() {
                continue;
            }
            // What holds at the end: what holds at the start of every successor.
            let t = f.term(b);
            cur.over.clear();
            cur.read = 0;
            let mut first = true;
            let (states, seen) = (&self.states, &self.seen);
            f.each_succ(t, |s| {
                if !seen[s.ix()] {
                    // Around a loop: nothing known.
                    cur.over.clear();
                    cur.read = all;
                    first = false;
                    return;
                }
                let o = &states[s.ix()];
                cur.read |= o.read;
                if first {
                    cur.over.extend_from_slice(&o.over);
                    first = false;
                } else {
                    cur.over.retain(|l| o.over.iter().any(|k| k.addr == l.addr && k.size >= l.size));
                }
            });
            if f.op(t) == Op::Resume {
                // The caller goes on.
                cur.over.clear();
            }
            let mut v = t;
            while v.is_some() {
                let prev = f.prev(v);
                changed |= self.visit(ctx, f, alias, libs, v, &mut cur, all);
                v = prev;
            }
            let s = &mut self.states[b.ix()];
            s.over.clear();
            s.over.extend_from_slice(&cur.over);
            s.read = cur.read;
            self.seen[b.ix()] = true;
        }
        changed | self.useless(ctx, f, cfg, alias, libs, all)
    }

    /// Objects that nothing touches any more: their life, or their allocation, goes away.
    fn useless(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg, alias: &Alias, libs: &Libs, all: u64) -> bool {
        let dead = all & !self.touched;
        if dead == 0 || !self.markers {
            return false;
        }
        let mut frees: Vec<(u32, Val)> = Vec::new();
        let mut changed = false;
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                let i = *f.inst(v);
                let life = i.op == Op::Intrin && matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd);
                let free = i.op == Op::Call && matches!(libs.of_call(ctx, f, v), Some(Lib::Free | Lib::Delete | Lib::DeleteSized | Lib::RustDealloc));
                if life || free {
                    let p = if life { *f.args(v).last().unwrap() } else { f.args(v)[0] };
                    if let Some(k) = self.local(alias.of(f, p).root)
                        && dead >> k & 1 != 0
                    {
                        if life {
                            f.remove(v);
                            changed = true;
                        } else if p.0 == self.locals[k as usize] {
                            frees.push((k, v));
                        }
                    }
                }
                v = next;
            }
        }
        if !frees.is_empty() {
            let uses = f.use_counts();
            for k in 0..self.locals.len() as u32 {
                let m = Val(self.locals[k as usize]);
                let n = frees.iter().filter(|x| x.0 == k).count();
                if n > 0 && uses[m.ix()] == n as u32 && f.op(m) == Op::Call {
                    for &(_, v) in frees.iter().filter(|x| x.0 == k) {
                        f.remove(v);
                    }
                    f.remove(m);
                    changed = true;
                }
            }
        }
        changed
    }

    fn local(&self, root: u32) -> Option<u32> {
        self.locals.iter().position(|&l| l == root).map(|k| k as u32)
    }

    fn visit(&mut self, ctx: &Ctx, f: &mut Func, alias: &Alias, libs: &Libs, v: Val, cur: &mut State, all: u64) -> bool {
        let i = *f.inst(v);
        // Above its definition, a value names something else.
        if !i.ty.is_void() && !cur.over.is_empty() {
            cur.over.retain(|l| l.addr.base != v.0 && l.addr.idx != v.0);
        }
        match i.op {
            op if op.is_pure() || matches!(op, Op::Phi | Op::Alloca) => return false,
            Op::Store | Op::MemSet | Op::MemCpy | Op::MemMove => {
                let plain = !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL)
                    && (i.op != Op::Store || i.mem().order <= Order::Unordered);
                let l = if i.op == Op::Store {
                    alias.loc(f, v)
                } else {
                    alias.at(f, i.va(), f.as_iconst(i.vc()).unwrap_or(UNKNOWN), v)
                };
                if plain {
                    let k = self.local(l.addr.root);
                    let gone = k.is_some_and(|k| cur.read >> k & 1 == 0);
                    if gone || self.covered(&cur.over, &l) {
                        f.remove(v);
                        return true;
                    }
                    if self.trim(f, v, &i, &l, &cur.over) {
                        // Shorter: what it does to the state is computed from the new one.
                        self.visit(ctx, f, alias, libs, v, cur, all);
                        return true;
                    }
                }
                if let Some(k) = self.local(l.addr.root) {
                    self.touched |= 1 << k;
                }
                if plain && l.size != UNKNOWN && i.op != Op::MemMove {
                    // The larger one of two at the same place is enough.
                    match cur.over.iter_mut().find(|k| k.addr == l.addr) {
                        Some(k) => k.size = k.size.max(l.size),
                        None => {
                            if cur.over.len() >= MOST {
                                cur.over.remove(0);
                            }
                            cur.over.push(l);
                        }
                    }
                } else if !plain {
                    self.barrier(ctx, f, alias, v, cur);
                }
                // It reads before it writes. Its source can be its destination.
                if matches!(i.op, Op::MemCpy | Op::MemMove) {
                    let from = alias.at(f, i.vb(), l.size, v);
                    self.reads(ctx, f, alias, cur, &from);
                }
                return false;
            }
            Op::Load if i.mem().order <= Order::Monotonic => {
                let l = alias.loc(f, v);
                self.reads(ctx, f, alias, cur, &l);
                return false;
            }
            Op::Ret => {
                // The locals end here; what the caller can see is read.
                cur.over.clear();
                cur.read = 0;
                if i.va().is_some() && f.ty(i.va()).is_ptr() {
                    let r = alias.of(f, i.va()).root;
                    if let Some(k) = self.local(r) {
                        cur.read |= 1 << k;
                    }
                }
                return false;
            }
            Op::Unreachable => {
                cur.over.clear();
                cur.read = 0;
                return false;
            }
            Op::Br | Op::CondBr | Op::Switch | Op::IndirectBr => return false,
            Op::Intrin => {
                let n = Intrinsic::from(i.sub);
                if n.is_pure() || matches!(n, Intrinsic::Assume | Intrinsic::NoAliasScope | Intrinsic::Prefetch) {
                    return false;
                }
                if matches!(n, Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) {
                    self.markers = true;
                    let r = alias.of(f, *f.args(v).last().unwrap()).root;
                    if let Some(k) = self.local(r) {
                        cur.read &= !(1 << k);
                    }
                    cur.over.retain(|l| l.addr.root != r);
                    return false;
                }
            }
            Op::Call if matches!(libs.of_call(ctx, f, v), Some(Lib::Free | Lib::Delete | Lib::DeleteSized | Lib::RustDealloc)) => {
                // Nobody reads it after that, and freeing does not read it either.
                self.markers = true;
                let r = alias.of(f, f.args(v)[0]).root;
                if let Some(k) = self.local(r) {
                    cur.read &= !(1 << k);
                }
                cur.over.retain(|l| alias.is_local(ctx, f, l.addr.root) && l.addr.root != r);
                return false;
            }
            _ => {}
        }
        self.barrier(ctx, f, alias, v, cur);
        false
    }

    /// `l` is read.
    fn reads(&mut self, ctx: &Ctx, f: &Func, alias: &Alias, cur: &mut State, l: &Loc) {
        cur.over.retain(|k| alias.relate(ctx, f, l, k, true) == crate::alias::Rel::No);
        if let Some(k) = self.local(l.addr.root) {
            cur.read |= 1 << k;
            self.touched |= 1 << k;
        }
        // A pointer of unknown origin cannot point to the locals followed here: they never escape. Phis of them count as
        // escapes.
    }

    /// Anything else: calls, atomics.
    fn barrier(&mut self, ctx: &Ctx, f: &Func, alias: &Alias, v: Val, cur: &mut State) {
        // It may not come back, and then what others can see stays as it is.
        let on = goes_on(ctx, f, v);
        cur.over.retain(|k| (on || alias.is_local(ctx, f, k.addr.root) && !alias.captured_before(f, k.addr.root, v)) && !alias.mod_ref(ctx, f, v, k, true).reads);
        f.each_operand(v, |o| {
            if f.ty(o).is_ptr()
                && let Some(k) = self.local(alias.of(f, o).root)
            {
                self.touched |= 1 << k;
                let l = alias.at(f, o, UNKNOWN, v);
                if alias.mod_ref(ctx, f, v, &l, true) != ModRef::WRITE {
                    cur.read |= 1 << k;
                }
            }
        });
    }

    /// Are all the bytes of `l` written later?
    fn covered(&self, over: &[Loc], l: &Loc) -> bool {
        if l.size == UNKNOWN {
            return false;
        }
        let (mut at, end) = (l.addr.off, l.addr.off + l.size as i64);
        // Pieces, one after the other.
        loop {
            let mut next = at;
            for k in over.iter().filter(|k| same_place(k, l)) {
                if k.addr.off <= at {
                    next = next.max(k.addr.off + k.size as i64);
                }
            }
            if next >= end {
                return true;
            }
            if next == at {
                return false;
            }
            at = next;
        }
    }

    /// A fill or a copy whose start or end is written later: makes it shorter.
    fn trim(&self, f: &mut Func, v: Val, i: &Inst, l: &Loc, over: &[Loc]) -> bool {
        if !matches!(i.op, Op::MemSet | Op::MemCpy) || l.size == UNKNOWN || l.size < 16 {
            return false;
        }
        let (mut lo, mut hi) = (l.addr.off, l.addr.off + l.size as i64);
        for _ in 0..4 {
            for k in over.iter().filter(|k| same_place(k, l)) {
                let (a, b) = (k.addr.off, k.addr.off + k.size as i64);
                if a <= lo && b > lo && b < hi {
                    lo = b;
                }
                if b >= hi && a < hi && a > lo {
                    hi = a;
                }
            }
        }
        // Whole words only: a fill of 13 bytes is no cheaper than one of 16.
        lo = l.addr.off + (lo - l.addr.off) / 8 * 8;
        hi = l.addr.off + (hi - l.addr.off + 7) / 8 * 8;
        hi = hi.min(l.addr.off + l.size as i64);
        let (skip, n) = (lo - l.addr.off, hi - lo);
        if n <= 0 || n as u64 == l.size {
            return false;
        }
        let len = f.iconst(Ty::I64, n as u64);
        let mut j = Inst { c: len.0, ..*i };
        if skip > 0 {
            let d = f.insert_before(v, Inst::offset(i.va(), skip as i32).with(Fl::INBOUNDS));
            j.a = d.0;
            let a = skip.trailing_zeros() as u16;
            if i.op == Op::MemCpy {
                let s = f.insert_before(v, Inst::offset(i.vb(), skip as i32).with(Fl::INBOUNDS));
                j.b = s.0;
                j.sub = (i.sub & 255).min(a) | (i.sub >> 8).min(a) << 8;
            } else {
                j.sub = (i.sub & 255).min(a);
            }
        }
        *f.inst_mut(v) = j;
        true
    }
}

fn same_place(a: &Loc, b: &Loc) -> bool {
    a.addr.base == b.addr.base && a.addr.idx == b.addr.idx && (a.addr.idx == NONE || a.addr.scale == b.addr.scale)
}

/// Is a pointer into `root` returned?
fn returned(f: &Func, cfg: &Cfg, alias: &Alias, root: u32) -> bool {
    cfg.rpo.iter().any(|&b| {
        let t = f.term(b);
        if t.is_none() || f.op(t) != Op::Ret {
            return false;
        }
        let v = f.inst(t).va();
        v.is_some() && (!f.ty(v).is_ptr() || alias.of(f, v).root == root)
    })
}
