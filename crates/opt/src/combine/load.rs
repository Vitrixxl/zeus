//! Loads and stores: values already in registers, copies that can go around, writes that change nothing.
use super::*;
use crate::{
    alias::{Loc, Rel, UNKNOWN},
    memory::{self, Source},
    sroa,
};

/// How far a walk goes up.
const STEPS: u32 = 60;

impl Cx<'_> {
    fn clobber(&mut self, l: &Loc, from: Version, steps: &mut u32) -> Version {
        if l.addr.global().is_some_and(|s| fold::constant_data(self.ctx, s).is_some()) {
            return Version::ENTRY;
        }
        let (w, mem, _) = self.view();
        mem.clobber(w, l, from, steps)
    }

    fn hash_load(&self, l: &Loc, v: Version) -> u64 {
        let a = &l.addr;
        let h = mix(Op::Load as u64, a.base as u64 | (a.idx as u64) << 32);
        mix(mix(h, a.off as u64), a.scale as u64 | (v.0 as u64) << 32)
    }

    /// A load of at least the bytes of `l` in the same memory, visible from the end of `b`.
    fn find_load(&self, l: &Loc, v: Version, b: Block) -> Option<Val> {
        let h = self.hash_load(l, v);
        let slot = h >> (64 - self.s.heads.len().trailing_zeros());
        let mut n = self.s.heads[slot as usize];
        let mut limit = 32;
        while n != NONE && limit > 0 {
            let w = Val(n);
            let i = self.f.inst(w);
            if self.s.tag[w.ix()] == h as u32
                && i.op == Op::Load
                && w != l.at
                && i.ty.store_bytes() as u64 >= l.size
                && self.s.mem.resolve(self.s.mem.before[w.ix()]) == v
                && self.s.alias.of(self.f, i.va()) == l.addr
                && self.s.dom.dominates(self.f.block_of(w), b)
            {
                return Some(w);
            }
            n = self.s.chain[w.ix()];
            limit -= 1;
        }
        None
    }

    /// Runs `g` as if the instruction before which things go was the terminator of `b`.
    pub(super) fn at_end<T>(&mut self, b: Block, g: impl FnOnce(&mut Self) -> T) -> T {
        let old = (self.at, self.block);
        (self.at, self.block) = (self.f.term(b), b);
        let r = g(self);
        (self.at, self.block) = old;
        r
    }

    /// Some bytes of `v` as a `ty`, made of new instructions if needed.
    fn slice(&mut self, v: Val, off: u32, ty: Ty) -> Option<Val> {
        let have = self.f.ty(v);
        if have == ty && off == 0 {
            return Some(v);
        }
        if have.is_agg() || ty.is_agg() || have.bits() % 8 != 0 && (off != 0 || have.store_bytes() != ty.store_bytes() || have.is_vec()) {
            return None;
        }
        if ty.bits() % 8 != 0 && ty.is_vec() {
            return None;
        }
        // Cutting a wide float or a vector of pointers costs more than the load.
        if (off != 0 || have.store_bytes() != ty.store_bytes()) && (have.scalar().bits() > 64 && !have.is_int() || have.bits() > 128) {
            return None;
        }
        if have.scalar().is_ptr() && have.is_vec() || ty.scalar().is_ptr() && ty.is_vec() {
            return None;
        }
        Some(self.build(|ctx, f, at| sroa::extract(ctx, f, v, have, off, ty, at)))
    }

    /// Runs code that inserts instructions by itself, then takes them into account.
    pub(crate) fn build(&mut self, g: impl FnOnce(&Ctx, &mut Func, Val) -> Val) -> Val {
        let n = self.f.insts.len();
        let at = self.place();
        let r = g(self.ctx, self.f, at);
        self.grow();
        for k in n..self.f.insts.len() {
            let v = Val(k as u32);
            if self.f.block_of(v).is_none() {
                continue;
            }
            self.count_operands(v);
            self.s.done[k] = true;
            if self.f.ty(v).is_ptr() {
                self.s.alias.add(self.ctx, self.f, v, at);
            }
            self.set_bits(v);
            if self.f.op(v).is_pure() {
                self.remember(v);
            }
        }
        r
    }

    /// The content of `l` (as a `ty`) at version `from`, seen from the end of `b` or from the current instruction.
    /// `make`: new instructions are allowed.
    pub(super) fn content(&mut self, l: &Loc, ty: Ty, from: Version, b: Block, make: bool, depth: u32) -> Result<Val, Version> {
        let mut steps = STEPS >> depth.min(3);
        let v = self.clobber(l, from, &mut steps);
        if let Some(w) = self.find_load(l, v, b) {
            let same = self.f.ty(w) == ty;
            if same {
                return Ok(w);
            }
            if make && let Some(x) = self.slice(w, 0, ty) {
                return Ok(x);
            }
        }
        if v == Version::ENTRY {
            let i = l.addr;
            if i.global().is_none() && self.f.op(Val(i.root)) == Op::Alloca {
                return Ok(self.f.undef(ty));
            }
            return Err(v);
        }
        if let Some(d) = v.as_def() {
            let (w, _, libs) = self.view();
            let Some(s) = memory::source(w, libs, d, l) else { return Err(v) };
            match s {
                Source::Store(d, off) => {
                    let x = self.f.inst(d).va();
                    let x = self.s.fwd.get(x);
                    if off == 0 && self.f.ty(x) == ty {
                        return Ok(x);
                    }
                    if make && let Some(x) = self.slice(x, off, ty) {
                        return Ok(x);
                    }
                }
                Source::Byte(x) => {
                    let x = self.s.fwd.get(x);
                    if let Some(k) = self.f.as_iconst(x) {
                        if ty.bits() % 8 == 0 && ty.bits() <= 128 {
                            let whole = Ty::int(ty.bits());
                            let k = fold::int(self.f, whole, 0x0101_0101_0101_0101_0101_0101_0101_0101 * k as u128);
                            return self.slice(k, 0, ty).ok_or(v);
                        }
                    } else if make && ty == Ty::I8 {
                        return Ok(x);
                    }
                }
                Source::Copy { ptr, off } => {
                    if depth < 3 {
                        let ptr = self.s.fwd.get(ptr);
                        let mut a = self.s.alias.of(self.f, ptr);
                        a.off = a.off.wrapping_add(off);
                        if let Some(s) = a.global() {
                            let p = self.f.sym_addr(s, a.off);
                            if a.idx == NONE
                                && let Some(c) = fold::load(self.ctx, self.f, ty, p)
                            {
                                return Ok(c);
                            }
                        }
                        let l2 = Loc { addr: a, size: l.size, tag: 0, at: d };
                        let before = self.s.mem.before[d.ix()];
                        if let Ok(x) = self.content(&l2, ty, before, b, make, depth + 1) {
                            return Ok(x);
                        }
                    }
                }
                Source::Undef => return Ok(self.f.undef(ty)),
                Source::Zero => return Ok(self.f.zero(ty)),
            }
            return Err(v);
        }
        if make
            && depth < 4
            && let Some(m) = v.as_meet()
            && let Some(x) = self.meet_content(l, ty, m, depth)
        {
            return Ok(x);
        }
        Err(v)
    }

    /// The content where paths meet, when each path knows it: a phi.
    fn meet_content(&mut self, l: &Loc, ty: Ty, m: Block, depth: u32) -> Option<Val> {
        let order = |s: &Self, b: Block| s.s.cfg.order[b.ix()];
        let n = self.s.cfg.preds(m).len();
        if n > 16 || ty.is_agg() {
            return None;
        }
        // The address must mean the same in the predecessors, or be a phi of this block.
        let moved = |s: &Self, v: u32| {
            v >> 31 == 0 && !s.f.op(Val(v)).is_global() && {
                let b = s.f.block_of(Val(v));
                b == m || b.is_none() || !s.s.dom.dominates(b, m)
            }
        };
        let base_phi = moved(self, l.addr.base);
        if base_phi && !(self.f.op(Val(l.addr.base)) == Op::Phi && self.f.block_of(Val(l.addr.base)) == m) || moved(self, l.addr.idx) {
            return None;
        }
        let mut pairs: Vec<(Val, Block)> = Vec::with_capacity(n);
        for k in 0..n {
            let p = self.s.cfg.preds(m)[k];
            if order(self, p) >= order(self, m) {
                return None;
            }
            if !self.s.live.has(p.ix()) {
                continue;
            }
            // The branch may be gone since.
            let edges = self.edges(p, m);
            if edges == 0 || pairs.iter().any(|q| q.1 == p) {
                continue;
            }
            let mut l2 = *l;
            if base_phi {
                let q = self.f.phi_from(Val(l.addr.base), p)?;
                let q = self.s.fwd.get(q);
                let a = self.s.alias.of(self.f, q);
                if a.idx != NONE && l.addr.idx != NONE {
                    return None;
                }
                l2.addr = if l.addr.idx == NONE {
                    crate::alias::Addr { off: a.off.wrapping_add(l.addr.off), ..a }
                } else {
                    crate::alias::Addr { root: a.root, base: a.base, off: a.off.wrapping_add(l.addr.off), ..l.addr }
                };
            }
            let from = self.s.mem.block_out[p.ix()];
            let x = self.at_end(p, |s| s.content(&l2, ty, from, p, true, depth + 1)).ok()?;
            pairs.extend(std::iter::repeat_n((x, p), edges));
        }
        self.phi_of(ty, m, &pairs)
    }

    /// A phi at the start of `m`, unless one value or an existing phi will do.
    pub(super) fn phi_of(&mut self, ty: Ty, m: Block, pairs: &[(Val, Block)]) -> Option<Val> {
        let first = pairs.first()?.0;
        if pairs.iter().all(|p| p.0 == first) && self.reaches(first, m) {
            return Some(first);
        }
        let mut v = self.f.first(m);
        while v.is_some() && self.f.op(v) == Op::Phi {
            if self.f.ty(v) == ty && self.f.inst(v).b as usize == pairs.len() {
                let mut same = true;
                for &(x, p) in pairs {
                    let y = self.f.phi_from(v, p).unwrap_or(Val::NONE);
                    same &= y.is_some() && self.s.fwd.get(y) == x;
                }
                if same {
                    return Some(v);
                }
            }
            v = self.f.next(v);
        }
        let i = self.f.phi(ty, pairs);
        let v = self.f.detached(i);
        let first = self.f.first(m);
        self.f.place_before(first, v);
        self.grow();
        self.count_operands(v);
        self.s.done[v.ix()] = true;
        self.s.alias.add(self.ctx, self.f, v, first);
        self.phi_bits(v);
        Some(v)
    }

    pub(super) fn visit_load(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if i.flags.has(Fl::VOLATILE) || i.mem().order != Order::NotAtomic {
            return;
        }
        if let Some(c) = fold::load(self.ctx, self.f, i.ty, i.va()) {
            return self.replace(v, c);
        }
        if let Some(c) = self.uniform(i.va(), i.ty) {
            return self.replace(v, c);
        }
        let mut l = self.s.alias.loc(self.f, v);
        if i.flags.has(Fl::INVARIANT) {
            l.tag = i.c;
        }
        let from = if i.flags.has(Fl::INVARIANT) { Version::ENTRY } else { self.version };
        let ver = match self.content(&l, i.ty, from, self.block, true, 0) {
            Ok(x) => {
                // Two loads of the same place: the alias information that stays must hold for both.
                if self.f.op(x) == Op::Load && self.f.inst(x).c != i.c {
                    self.f.inst_mut(x).c = 0;
                }
                return self.replace(v, x);
            }
            Err(ver) => ver,
        };
        // One of two addresses, both valid: load both... only when one is known for free, which GVN would have seen.
        if let Some(x) = self.load_select(v, &i) {
            return self.replace(v, x);
        }
        self.s.mem.before[v.ix()] = ver;
        self.s.bits[v.ix()] = UNSET;
        // A private number: see `Symbol::range`.
        if self.f.op(i.va()) == Op::SymAddr {
            self.set_bits(v);
        }
        let h = self.hash_load(&l, ver);
        self.remember_as(v, h);
        if ver.as_meet().is_some() {
            self.s.loads.push(v);
        }
    }

    /// A load anywhere in a constant variable whose bytes are all the same.
    fn uniform(&mut self, p: Val, ty: Ty) -> Option<Val> {
        let a = self.s.alias.of(self.f, p);
        let s = a.global()?;
        if a.idx == NONE || ty.is_agg() || ty.bits() % 8 != 0 || ty.scalar().is_ptr() {
            return None;
        }
        let (size, init) = fold::constant_data(self.ctx, s)?;
        match init {
            Init::Zero => Some(self.f.zero(ty)),
            Init::Bytes { .. } if size <= 256 => {
                let b = fold::constant_bytes(self.ctx, s, 0, size)?;
                let k = *b.first()?;
                b.iter().all(|&x| x == k).then(|| {
                    let bytes = vec![k; ty.store_bytes() as usize];
                    self.f.wconst(ty, &bytes)
                })
            }
            _ => None,
        }
    }

    /// `load (select c, p, q)` when both are constants of the program.
    fn load_select(&mut self, _v: Val, i: &Inst) -> Option<Val> {
        let s = *self.f.inst(i.va());
        if s.op != Op::Select || !self.f.op(s.vb()).is_const() || !self.f.op(s.vc()).is_const() {
            return None;
        }
        let x = fold::load(self.ctx, self.f, i.ty, s.vb())?;
        let y = fold::load(self.ctx, self.f, i.ty, s.vc())?;
        Some(self.emit(Inst::select(i.ty, s.va(), x, y)))
    }

    pub(super) fn visit_store(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) || i.mem().order > Order::Unordered {
            return;
        }
        let x = i.va();
        if matches!(self.f.op(x), Op::Undef | Op::Poison) {
            self.s.changes += 1;
            return self.erase(v);
        }
        // The type of the value does not matter to the memory.
        let d = *self.f.inst(x);
        if d.op == Op::BitCast {
            let t = self.f.ty(d.va());
            if t.bits() == d.ty.bits() && t.bits() % 8 == 0 && t.scalar().bits() % 8 == 0 && !t.is_agg() {
                self.install(v, Inst { a: d.a, ..i });
                return self.visit_store(v);
            }
        }
        let l = self.s.alias.loc(self.f, v);
        let ty = self.f.ty(x);
        if !ty.is_agg()
            && let Ok(y) = self.content(&l, ty, self.version, self.block, false, 0)
            && y == x
        {
            self.s.changes += 1;
            self.erase(v);
        }
    }

    pub(super) fn visit_bulk(&mut self, v: Val) {
        let i = *self.f.inst(v);
        if i.flags.has(Fl::VOLATILE) {
            return;
        }
        let n = self.f.as_iconst(i.vc());
        let set = i.op == Op::MemSet;
        if n == Some(0) || !set && i.a == i.b || set && matches!(self.f.op(i.vb()), Op::Undef | Op::Poison) {
            self.s.changes += 1;
            return self.erase(v);
        }
        let dst_align = (i.sub & 255) as u8;
        if set {
            // One store.
            if let Some(n @ (1 | 2 | 4 | 8)) = n {
                let ty = Ty::int(8 * n as u32);
                let mut x = i.vb();
                if n > 1 {
                    if !self.f.op(x).is_const() {
                        return;
                    }
                    x = self.emit(Inst::un(Op::ZExt, ty, x));
                    let k = fold::int(self.f, ty, 0x0101_0101_0101_0101);
                    x = self.emit(Inst::bin(Op::Mul, ty, x, k));
                }
                self.install(v, Inst::store(x, i.va(), Mem::plain(dst_align)));
                return self.visit_store(v);
            }
            return;
        }
        let src_align = (i.sub >> 8) as u8;
        if let Some(n @ (1 | 2 | 4 | 8)) = n {
            let ty = Ty::int(8 * n as u32);
            let from = self.s.alias.at(self.f, i.vb(), n, v);
            let x = match self.content(&from, ty, self.version, self.block, true, 0) {
                Ok(x) => x,
                Err(ver) => {
                    let x = self.f.insert_before(v, Inst::load(ty, i.vb(), Mem::plain(src_align)));
                    self.grow();
                    self.count_operands(x);
                    self.s.done[x.ix()] = true;
                    self.s.alias.add(self.ctx, self.f, x, v);
                    self.s.mem.before[x.ix()] = ver;
                    let l = self.s.alias.loc(self.f, x);
                    let h = self.hash_load(&l, ver);
                    self.remember_as(x, h);
                    x
                }
            };
            self.install(v, Inst::store(x, i.va(), Mem::plain(dst_align)));
            return self.visit_store(v);
        }
        let size = n.unwrap_or(UNKNOWN);
        let to = self.s.alias.at(self.f, i.va(), size, v);
        let from = self.s.alias.at(self.f, i.vb(), size, v);
        if i.op == Op::MemMove && self.s.alias.relate(self.ctx, self.f, &to, &from, true) == Rel::No {
            self.install(v, Inst { op: Op::MemCpy, ..i });
            return self.visit_bulk(v);
        }
        let Some(n) = n else { return };
        // Where do the bytes come from?
        let mut steps = STEPS;
        let ver = self.clobber(&from, self.version, &mut steps);
        if ver == Version::ENTRY {
            let a = from.addr;
            if a.global().is_none() && self.f.op(Val(a.root)) == Op::Alloca {
                self.s.changes += 1;
                return self.erase(v);
            }
            // Only what has a value needs copying. Whole words: a copy of 9 bytes is no cheaper than one of 16.
            if let Some(s) = a.global()
                && a.idx == NONE
                && a.off >= 0
                && fold::constant_data(self.ctx, s).is_some_and(|d| a.off as u64 + n <= d.0)
            {
                let (x, y) = self.ctx.defined_part(s, a.off as u64, a.off as u64 + n);
                if x == y {
                    self.s.changes += 1;
                    return self.erase(v);
                }
                let len = (y - a.off as u64).next_multiple_of(8);
                if len < n {
                    let len = self.f.iconst(Ty::I64, len);
                    self.install(v, Inst { c: len.0, ..i });
                    return self.visit_bulk(v);
                }
            }
            if let Some(s) = a.global()
                && a.idx == NONE
                && n <= 4096
                && let Some(b) = fold::constant_bytes(self.ctx, s, a.off, n)
                && b.iter().all(|&x| x == b[0])
            {
                let k = b[0] as u64;
                let k = self.f.iconst(Ty::I8, k);
                self.install(v, Inst { op: Op::MemSet, b: k.0, sub: dst_align as u16, ..i });
            }
            return;
        }
        let Some(d) = ver.as_def() else { return };
        let (w, _, libs) = self.view();
        match memory::source(w, libs, d, &from) {
            Some(Source::Undef) => {
                self.s.changes += 1;
                self.erase(v);
            }
            Some(Source::Zero) => {
                let z = self.f.iconst(Ty::I8, 0);
                self.install(v, Inst { op: Op::MemSet, b: z.0, sub: dst_align as u16, ..i });
            }
            Some(Source::Byte(x)) => {
                self.install(v, Inst { op: Op::MemSet, b: x.0, sub: dst_align as u16, ..i });
            }
            Some(Source::Copy { ptr, off }) => {
                // The first source, if it still holds the same bytes.
                let mut a = self.s.alias.of(self.f, ptr);
                a.off = a.off.wrapping_add(off);
                let l = Loc { addr: a, size: n, tag: 0, at: v };
                let before = self.s.mem.before[d.ix()];
                let (mut s1, mut s2) = (STEPS, STEPS);
                if self.clobber(&l, self.version, &mut s1) != self.clobber(&l, before, &mut s2) || s1 == 0 || s2 == 0 {
                    return;
                }
                let sub = self.f.inst(d).sub >> 8;
                let align = if off == 0 { sub } else { sub.min(off.trailing_zeros() as u16) };
                let rel = self.s.alias.relate(self.ctx, self.f, &to, &l, true);
                let op = if rel == Rel::No { Op::MemCpy } else { Op::MemMove };
                let p = if off == 0 {
                    ptr
                } else {
                    let Ok(o) = i32::try_from(off) else { return };
                    self.emit(Inst::offset(ptr, o))
                };
                self.install(v, Inst { op, b: p.0, sub: dst_align as u16 | align << 8, ..i });
                // It may go further up.
                if op == Op::MemCpy {
                    self.visit_bulk(v);
                }
            }
            _ => {}
        }
    }

    pub(super) fn visit_masked(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let load = Intrinsic::from(i.sub) == Intrinsic::MaskedLoad;
        let args: Vec<Val> = self.f.args(v).to_vec();
        let mask = if load { args[1] } else { args[2] };
        match fold::splat(self.f, mask) {
            Some(0) if load => self.replace(v, args[2]),
            Some(0) => {
                self.s.changes += 1;
                self.erase(v);
            }
            Some(_) if load => {
                let x = self.f.insert_before(v, Inst::load(i.ty, args[0], Mem::plain(0)));
                self.grow();
                self.count_operands(x);
                self.s.alias.add(self.ctx, self.f, x, v);
                self.replace(v, x);
                self.s.done[x.ix()] = true;
                self.visit_load(x);
            }
            Some(_) => self.install(v, Inst::store(args[0], args[1], Mem::plain(0))),
            None => {}
        }
    }
}
