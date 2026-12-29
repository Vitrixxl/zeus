//! Neighbouring stores made into one: fields set to constants, bytes of one number written one by one, small copies.
//!
//! One walk per block. Stores wait in a list; whatever could see them, or be seen by them, first ends the groups it touches.
use crate::{
    alias::{Alias, Loc, Rel},
    simplify,
};
use zeus_ir::*;

/// What one store writes.
#[derive(Copy, Clone, Debug)]
enum What {
    Const(u64),
    /// Bytes `at..` of an integer.
    Part { of: Val, at: u32 },
    /// Bytes loaded by `load`, from an address `off` bytes after the start of `base`.
    Copy { load: Val },
}

#[derive(Copy, Clone)]
struct Piece {
    store: Val,
    loc: Loc,
    size: u32,
    what: What,
}

#[derive(Default)]
pub struct Merge {
    open: Vec<Piece>,
}

const MOST: usize = 16;

impl Merge {
    /// `alias` must describe the function as it is. The graph of blocks stays as it is.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, alias: &Alias) -> bool {
        let mut changed = false;
        for k in 0..f.layout.len() {
            let b = f.layout[k];
            self.open.clear();
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                changed |= self.visit(ctx, f, alias, v);
                v = next;
            }
            self.open.clear();
        }
        changed
    }

    fn visit(&mut self, ctx: &Ctx, f: &mut Func, alias: &Alias, v: Val) -> bool {
        let i = *f.inst(v);
        if i.op.is_pure() || matches!(i.op, Op::Phi | Op::Alloca) {
            return false;
        }
        if self.open.is_empty() && i.op != Op::Store {
            return false;
        }
        let mut changed = false;
        let piece = piece(f, alias, v);
        if let Some(p) = piece {
            // Another store to some of the same bytes, or that might be: the older ones cannot wait any longer.
            let hit = |q: &Piece| match alias.relate(ctx, f, &q.loc, &p.loc, true) {
                Rel::No => false,
                Rel::At(_) | Rel::May => true,
            };
            let mut bad = self.mark(hit);
            if self.open.len() == MOST {
                bad = u32::MAX;
            }
            changed |= self.close(ctx, f, bad);
            self.open.push(p);
            return changed;
        }
        if self.open.is_empty() {
            return false;
        }
        // A load only matters if it reads one of them.
        let hit = |q: &Piece| {
            let r = alias.mod_ref(ctx, f, v, &q.loc, true);
            r.reads || r.writes || !crate::combine::goes_on(ctx, f, v)
        };
        let bad = if i.op.is_term() { u32::MAX } else { self.mark(hit) };
        changed |= self.close(ctx, f, bad);
        changed
    }

    /// A bit for each waiting store `hit` says yes to.
    fn mark(&self, hit: impl Fn(&Piece) -> bool) -> u32 {
        self.open.iter().enumerate().filter(|(_, p)| hit(p)).fold(0, |m, (k, _)| m | 1 << k)
    }

    /// Ends the groups of the stores marked in `bad`: merges what can be, forgets the rest.
    fn close(&mut self, ctx: &Ctx, f: &mut Func, bad: u32) -> bool {
        if bad == 0 {
            return false;
        }
        // Groups: stores to the same base. All of a group goes when one must.
        let mut gone: Vec<Piece> = Vec::new();
        let same = |a: &Piece, b: &Piece| {
            let (x, y) = (&a.loc.addr, &b.loc.addr);
            x.base == y.base && x.idx == y.idx && x.scale == y.scale
        };
        let bad: Vec<Piece> = self.open.iter().zip(0..).filter(|(_, k)| bad >> k & 1 != 0).map(|(p, _)| *p).collect();
        self.open.retain(|p| {
            let out = bad.iter().any(|b| same(b, p));
            if out {
                gone.push(*p);
            }
            !out
        });
        let mut changed = false;
        while !gone.is_empty() {
            let first = gone[0];
            let mut group: Vec<Piece> = Vec::new();
            gone.retain(|p| {
                let s = same(&first, p);
                if s {
                    group.push(*p);
                }
                !s
            });
            changed |= join(ctx, f, group);
        }
        changed
    }
}

/// A plain store of an integer, a pointer or a float that could be part of a larger one.
fn piece(f: &Func, alias: &Alias, v: Val) -> Option<Piece> {
    let i = f.inst(v);
    if i.op != Op::Store || i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) || i.mem().order != Order::NotAtomic {
        return None;
    }
    let x = i.va();
    let t = f.ty(x);
    if t.is_vec() || t.is_agg() || !matches!(t.bits(), 8 | 16 | 32 | 64) {
        return None;
    }
    let size = t.bits() / 8;
    let d = f.inst(x);
    let what = match d.op {
        Op::IConst | Op::FConst => What::Const(d.imm()),
        Op::Trunc => {
            // Which bytes of which number?
            let s = d.va();
            let j = f.inst(s);
            match (j.op, if j.op == Op::LShr { f.as_iconst(j.vb()) } else { None }) {
                (Op::LShr, Some(k)) if k % 8 == 0 => What::Part { of: j.va(), at: k as u32 / 8 },
                _ => What::Part { of: s, at: 0 },
            }
        }
        // The top bytes, or all of them.
        Op::LShr if f.as_iconst(d.vb()).is_some_and(|k| k % 8 == 0) => What::Part { of: d.va(), at: f.as_iconst(d.vb())? as u32 / 8 },
        Op::Load if f.block_of(x) == f.block_of(v) && !d.flags.has(Fl::VOLATILE) && d.mem().order == Order::NotAtomic => What::Copy { load: x },
        _ if t.is_int() => What::Part { of: x, at: 0 },
        _ => return None,
    };
    if size == 8 && !matches!(what, What::Const(_)) {
        return None;
    }
    Some(Piece { store: v, loc: alias.loc(f, v), size, what })
}

/// Makes larger stores out of stores to one place, none of which overlap. They go where the last one was: nothing in between
/// reads or writes them.
fn join(ctx: &Ctx, f: &mut Func, mut group: Vec<Piece>) -> bool {
    if group.len() < 2 {
        return false;
    }
    // In the order of the code: the last one gives the place.
    let order: Vec<Val> = group.iter().map(|p| p.store).collect();
    group.sort_by_key(|p| p.loc.addr.off);
    let mut changed = false;
    let mut k = 0;
    while k < group.len() {
        // The widest run that starts here.
        let mut best = 0;
        let mut back = false;
        for want in [8u32, 4, 2] {
            // The bytes of a number from the top down.
            let run = group[k..].iter().take(want as usize);
            if run.len() == want as usize
                && run.enumerate().all(|(n, p)| match (group[k].what, p.what) {
                    (What::Part { of: a, at: i }, What::Part { of: b, at: j }) => {
                        p.size == 1 && a == b && j + n as u32 == i && p.loc.addr.off == group[k].loc.addr.off + n as i64 && f.ty(a).bits() % 8 == 0
                    }
                    _ => false,
                })
            {
                (best, back) = (want as usize, true);
                break;
            }
            let (mut n, mut size) = (0, 0);
            while k + n < group.len()
                && size < want
                && group[k + n].loc.addr.off == group[k].loc.addr.off + size as i64
                && (n == 0 || fits(f, &group[k], &group[k + n], size))
            {
                size += group[k + n].size;
                n += 1;
            }
            if n >= 2 && size == want {
                best = n;
                break;
            }
        }
        if best == 0 {
            k += 1;
            continue;
        }
        let run = &group[k..k + best];
        let last = *order.iter().rev().find(|s| run.iter().any(|p| p.store == **s)).unwrap();
        changed |= write(ctx, f, run, last, back);
        k += best;
    }
    changed
}

/// Does `p`, `size` bytes after `first`, continue it?
fn fits(f: &Func, first: &Piece, p: &Piece, size: u32) -> bool {
    match (first.what, p.what) {
        (What::Const(_), What::Const(_)) => true,
        (What::Part { of: a, at: i }, What::Part { of: b, at: j }) => a == b && j == i + size && f.ty(a).is_int() && (j + p.size) * 8 <= f.ty(a).bits(),
        (What::Copy { load: a }, What::Copy { load: b }) => {
            let (x, y) = (f.inst(a).va(), f.inst(b).va());
            let split = |v: Val| {
                let i = f.inst(v);
                if i.op == Op::Gep && i.vb().is_none() { (i.va(), i.disp() as i64) } else { (v, 0) }
            };
            let ((p, i), (q, j)) = (split(x), split(y));
            // Nothing written between the first of the loads and the last of the stores but these stores, which do not touch
            // what is loaded: checked by the caller through `quiet`.
            p == q && j == i + size as i64 && quiet(f, a, b)
        }
        _ => false,
    }
}

/// No memory written between two loads of the same block.
fn quiet(f: &Func, a: Val, b: Val) -> bool {
    let reach = |from: Val, to: Val| {
        let mut v = from;
        for _ in 0..24 {
            if v == to {
                return true;
            }
            v = f.next(v);
            if v.is_none() || !(f.op(v).is_pure() || matches!(f.op(v), Op::Load)) {
                return v == to && v.is_some();
            }
        }
        false
    };
    f.block_of(a) == f.block_of(b) && (reach(a, b) || reach(b, a))
}

/// `back`: single bytes, the highest one first.
fn write(ctx: &Ctx, f: &mut Func, run: &[Piece], last: Val, back: bool) -> bool {
    let size: u32 = run.iter().map(|p| p.size).sum();
    let ty = Ty::int(8 * size);
    let x = match run[0].what {
        What::Const(_) => {
            let (mut k, mut at) = (0u64, 0);
            for p in run {
                let What::Const(c) = p.what else { return false };
                k |= c << (8 * at);
                at += p.size;
            }
            // A 64-bit number that is no sign-extended 32-bit one takes a register and a long instruction: two stores are as good.
            if size == 8 && k as i64 != k as i32 as i64 && run.len() == 2 {
                return false;
            }
            f.iconst(ty, k)
        }
        What::Part { of, at } => {
            let from = f.ty(of);
            let mut x = of;
            let at = if back { at + 1 - size } else { at };
            if at > 0 {
                let k = crate::fold::int(f, from, 8 * at as u128);
                x = simplify::emit(ctx, f, last, Inst::bin(Op::LShr, from, x, k));
            }
            if from != ty {
                x = simplify::emit(ctx, f, last, Inst::un(Op::Trunc, ty, x));
            }
            if back {
                let args = f.add_extra_vals(&[x]);
                let i = Inst { sub: Intrinsic::Bswap as u16, ..Inst::new(Op::Intrin, ty, args, 1, 0) };
                x = simplify::emit(ctx, f, last, i);
            }
            x
        }
        What::Copy { load } => {
            // Where the last of the loads is: the address is known there, and nothing was written since the first.
            let l = *f.inst(load);
            let mut at = load;
            for p in run {
                let What::Copy { load } = p.what else { return false };
                let mut v = at;
                while v.is_some() && v != load {
                    v = f.next(v);
                }
                if v == load {
                    at = load;
                }
            }
            let i = Inst { ty, sub: Mem::plain(l.mem().align).pack(), c: 0, flags: Fl(0), ..l };
            f.insert_before(at, i)
        }
    };
    let s = *f.inst(run[0].store);
    // The address of the first bytes may be computed after the place of another one; at the last store all are known.
    f.insert_before(last, Inst::store(x, s.vb(), Mem::plain(s.mem().align)));
    for p in run {
        f.remove(p.store);
    }
    true
}
