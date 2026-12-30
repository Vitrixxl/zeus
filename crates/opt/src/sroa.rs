//! Splits allocas into independent pieces and turns the pieces that fit in registers into SSA values.
//!
//! One scan collects every access to every alloca; each alloca is then cut along its accesses; one walk over the dominator
//! tree rewrites everything at once: loads, stores, and the memcpy/memset that cover several pieces.
use crate::{
    fwd::Fwd,
    simplify,
    ssa::{Event, Placer},
};
use zeus_ir::util::BitSet;
use zeus_ir::*;

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
enum Kind {
    Load,
    Store,
    /// Source of a memcpy.
    From,
    /// Destination of a memcpy, or memset.
    To,
    /// The content becomes undefined.
    Life,
}

#[derive(Copy, Clone)]
struct Access {
    alloca: u32,
    lo: u32,
    hi: u32,
    /// VOID for memcpy and memset.
    ty: Ty,
    block: Block,
    kind: Kind,
}

/// A piece of an alloca.
#[derive(Copy, Clone)]
struct Part {
    lo: u32,
    hi: u32,
    /// Type of the SSA values, VOID when it stays in memory.
    ty: Ty,
    /// The new alloca, when it stays in memory. NONE until needed.
    mem: Val,
    read: bool,
    written: bool,
}

#[derive(Default)]
pub struct Sroa {
    allocas: Vec<Val>,
    /// By value: 1 + index of its alloca, 0 for the other pointers. And the offset.
    of: Vec<(u32, i32)>,
    bad: BitSet,
    accs: Vec<Access>,
    /// Pieces of alloca `i`: `parts[part_at[i]..part_at[i + 1]]`.
    part_at: Vec<u32>,
    parts: Vec<Part>,
    events: Vec<Event>,
    fwd: Fwd,
    cur: Vec<Val>,
    undo: Vec<(u32, Val)>,
    /// New phis: (block, piece, phi), sorted by block.
    phis: Vec<(Block, u32, Val)>,
    phi_at: Vec<u32>,
    /// Entries written so far in each of them.
    filled: Vec<u32>,
    placer: Placer,
    places: Vec<(Block, u32)>,
}

impl Sroa {
    /// Returns true if something changed. No unreachable block must remain. The graph of blocks stays as it is.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg, dom: &Dom) -> bool {
        let mut changed = false;
        for round in 0..3 {
            self.allocas.clear();
            let entry = f.entry();
            let mut v = f.first(entry);
            while v.is_some() {
                let i = f.inst(v);
                if i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC) && i.a > 0 && i.a < 1 << 24 {
                    self.allocas.push(v);
                }
                v = f.next(v);
            }
            if self.allocas.is_empty() {
                return changed;
            }
            if self.scan(ctx, f, cfg) && round < 2 {
                changed = true;
                continue;
            }
            break;
        }
        if self.bad.iter().count() == self.allocas.len() {
            return changed;
        }
        self.cut(f);
        if self.parts.iter().all(|p| p.ty.is_void() && p.mem.is_some()) {
            return changed;
        }
        self.place_phis(f, cfg, dom);
        self.rewrite(ctx, f, cfg, dom);
        true
    }

    /// Collects the accesses. True when it had to rewrite accesses through a select or a phi of pointers: scan again.
    fn scan(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg) -> bool {
        self.of.clear();
        self.of.resize(f.insts.len(), (0, 0));
        self.bad.reset(self.allocas.len());
        self.accs.clear();
        for (k, a) in self.allocas.iter().enumerate() {
            self.of[a.ix()] = (k as u32 + 1, 0);
        }
        // Selects and phis that mix pointers: (value, all its uses so far are loads or stores through it).
        let mut mixed: Vec<(Val, bool)> = Vec::new();
        let mut through: Vec<(Val, Val)> = Vec::new();
        const MIXED: u32 = 1 << 31;
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                let i = *f.inst(v);
                use Op::*;
                let mut access = |s: &mut Sroa, mixed: &mut Vec<(Val, bool)>, p: Val, n: u64, ty: Ty, kind: Kind| {
                    let (a, o) = s.of[p.ix()];
                    if a == 0 {
                        return;
                    }
                    if a & MIXED != 0 {
                        if matches!(kind, Kind::Load | Kind::Store) && !ty.is_agg() && o == 0 {
                            through.push((p, v));
                        } else {
                            mixed[(a & !MIXED) as usize].1 = false;
                        }
                        return;
                    }
                    let a = a - 1;
                    let size = f.inst(s.allocas[a as usize]).a as u64;
                    if o < 0 || o as u64 + n > size || n == 0 {
                        // Out of bounds: undefined, but not ours to exploit.
                        s.bad.add(a as usize);
                        return;
                    }
                    s.accs.push(Access { alloca: a, lo: o as u32, hi: o as u32 + n as u32, ty, block: b, kind });
                };
                match i.op {
                    Load | Store => {
                        let (p, ty, kind) = if i.op == Load {
                            (i.va(), i.ty, Kind::Load)
                        } else {
                            (i.vb(), f.ty(i.va()), Kind::Store)
                        };
                        if i.op == Store {
                            self.escape(&mut mixed, i.va());
                        }
                        let simple = !i.flags.has(Fl::VOLATILE)
                            && i.mem().order == Order::NotAtomic
                            && (!ty.is_agg())
                            && ty.bits() > 0;
                        if simple { access(self, &mut mixed, p, ty.store_bytes() as u64, ty, kind) } else { self.escape(&mut mixed, p) }
                    }
                    MemCpy | MemMove | MemSet => {
                        let set = i.op == MemSet;
                        let n = f.as_iconst(i.vc());
                        let same = !set && self.of[i.a as usize].0 != 0 && self.of[i.a as usize].0 == self.of[i.b as usize].0;
                        match n {
                            Some(n) if !i.flags.has(Fl::VOLATILE) && n < 1 << 24 && !same && n > 0 => {
                                access(self, &mut mixed, i.va(), n, Ty::VOID, Kind::To);
                                if !set {
                                    access(self, &mut mixed, i.vb(), n, Ty::VOID, Kind::From);
                                }
                            }
                            _ => {
                                self.escape(&mut mixed, i.va());
                                if !set {
                                    self.escape(&mut mixed, i.vb());
                                }
                            }
                        }
                    }
                    Gep if self.of[i.a as usize].0 != 0 => {
                        let (a, o) = self.of[i.a as usize];
                        let k = if i.vb().is_none() { Some(0) } else { f.as_sconst(i.vb()) };
                        let to = k
                            .and_then(|k| k.checked_mul(i.sub as i64)?.checked_add(i.disp() as i64)?.checked_add(o as i64))
                            .and_then(|o| i32::try_from(o).ok());
                        match to {
                            Some(o) if a & MIXED == 0 => self.of[v.ix()] = (a, o),
                            _ => self.escape(&mut mixed, i.va()),
                        }
                    }
                    Freeze if i.ty.is_ptr() && self.of[i.a as usize].0 & MIXED == 0 => self.of[v.ix()] = self.of[i.a as usize],
                    Intrin
                        if matches!(
                            Intrinsic::from(i.sub),
                            Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::LaunderInvariant | Intrinsic::StripInvariant
                        ) =>
                    {
                        let p = *f.args(v).last().unwrap();
                        if i.ty.is_ptr() {
                            if self.of[p.ix()].0 & MIXED == 0 {
                                self.of[v.ix()] = self.of[p.ix()];
                            } else {
                                self.escape(&mut mixed, p);
                            }
                        } else if let (a, 0) = self.of[p.ix()]
                            && a != 0
                            && a & MIXED == 0
                        {
                            let n = f.inst(self.allocas[a as usize - 1]).a as u64;
                            access(self, &mut mixed, p, n, Ty::VOID, Kind::Life);
                        }
                    }
                    Select | Phi if i.ty.is_ptr() => {
                        let mut any = false;
                        let mut nested = false;
                        f.each_operand(v, |o| {
                            let a = self.of[o.ix()].0;
                            any |= a != 0;
                            nested |= a & MIXED != 0;
                        });
                        if any {
                            if nested || mixed.len() > 1000 {
                                f.each_operand(v, |o| self.escape(&mut mixed, o));
                            } else {
                                self.of[v.ix()] = (MIXED | mixed.len() as u32, 0);
                                mixed.push((v, true));
                            }
                        }
                    }
                    _ => f.each_operand(v, |o| self.escape(&mut mixed, o)),
                }
                v = f.next(v);
            }
        }
        // Phis read some pointers before the scan saw them: around loops. A mix that goes into another one has a use that is not
        // an access.
        if !mixed.is_empty() {
            for &b in &cfg.rpo {
                let mut v = f.first(b);
                while v.is_some() && f.op(v) == Op::Phi {
                    if f.ty(v).is_ptr() {
                        let own = self.of[v.ix()].0;
                        for (o, _) in f.phi_pairs(v) {
                            let a = self.of[o.ix()].0;
                            if a & MIXED != 0 {
                                mixed[(a & !MIXED) as usize].1 = false;
                                if own & MIXED != 0 {
                                    mixed[(own & !MIXED) as usize].1 = false;
                                }
                            }
                        }
                    }
                    v = f.next(v);
                }
            }
        }
        let mut again = false;
        for k in 0..mixed.len() {
            let (m, ok) = mixed[k];
            let done = ok && self.unmix(ctx, f, m, &through);
            again |= done;
            if !done {
                let mut ops = Vec::new();
                f.each_operand(m, |o| ops.push(o));
                for o in ops {
                    let a = self.of.get(o.ix()).map_or(0, |o| o.0);
                    if a != 0 && a & MIXED == 0 {
                        self.bad.add(a as usize - 1);
                    }
                }
            }
        }
        // Phis see pointers defined later around loops.
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() && f.op(v) == Op::Phi {
                if f.ty(v).is_ptr() && self.of.get(v.ix()).is_some_and(|o| o.0 == 0) {
                    for (o, _) in f.phi_pairs(v) {
                        if let Some(&(a, _)) = self.of.get(o.ix())
                            && a != 0
                            && a & MIXED == 0
                        {
                            self.bad.add(a as usize - 1);
                        }
                    }
                }
                v = f.next(v);
            }
        }
        again
    }

    /// The alloca behind `v` is used in a way that needs its address.
    fn escape(&mut self, mixed: &mut [(Val, bool)], v: Val) {
        let a = self.of[v.ix()].0;
        if a == 0 {
            return;
        }
        if a >> 31 != 0 { mixed[(a & !(1 << 31)) as usize].1 = false } else { _ = self.bad.add(a as usize - 1) }
    }

    /// Loads and stores through a select or a phi of pointers become accesses to each of them.
    fn unmix(&mut self, ctx: &Ctx, f: &mut Func, m: Val, through: &[(Val, Val)]) -> bool {
        let users: Vec<Val> = through.iter().filter(|t| t.0 == m).map(|t| t.1).collect();
        // Every pointer can be loaded wherever the merge is.
        let size = users
            .iter()
            .map(|&u| if f.op(u) == Op::Load { f.ty(u) } else { f.ty(f.inst(u).va()) }.store_bytes() as u64)
            .max()
            .unwrap_or(0);
        let mut safe = true;
        let mut local = true;
        f.each_operand(m, |o| {
            if f.ty(o) == Ty::I1 {
                return;
            }
            let here = match self.of[o.ix()] {
                (0, _) => {
                    local = false;
                    let i = f.inst(o);
                    i.op == Op::SymAddr
                        && match ctx.syms.get(i.a as usize).map(|s| (s.kind, s.linkage)) {
                            Some((SymKind::Data { size: n, .. }, l)) => {
                                l != Linkage::ExternWeak && i.sym_off() >= 0 && i.sym_off() as u64 + size <= n
                            }
                            _ => false,
                        }
                }
                (a, off) if a >> 31 == 0 => {
                    off >= 0 && off as u64 + size <= f.inst(self.allocas[a as usize - 1]).a as u64
                }
                _ => false,
            };
            safe &= here;
        });
        if !safe {
            return false;
        }
        let i = *f.inst(m);
        if i.op == Op::Select {
            if !local && users.iter().any(|&u| f.op(u) == Op::Store) {
                return false;
            }
            for u in users {
                let l = *f.inst(u);
                let mem = Mem::plain(l.mem().align);
                let part = |f: &mut Func, ty: Ty, p: Val| f.insert_before(u, Inst { c: l.c, ..Inst::load(ty, p, mem) });
                if l.op == Op::Load {
                    let (x, y) = (part(f, l.ty, i.vb()), part(f, l.ty, i.vc()));
                    *f.inst_mut(u) = Inst::select(l.ty, i.va(), x, y);
                } else {
                    let ty = f.ty(l.va());
                    let (x, y) = (part(f, ty, i.vb()), part(f, ty, i.vc()));
                    let x = f.insert_before(u, Inst::select(ty, i.va(), l.va(), x));
                    let y = f.insert_before(u, Inst::select(ty, i.va(), y, l.va()));
                    // In the arm that is taken, the value stored last must win if both are the same place.
                    let plain = |v: Val, p: Val| Inst { c: l.c, ..Inst::store(v, p, mem) };
                    let same = matches!((self.of[i.b as usize], self.of[i.c as usize]), ((a, _), (b, _)) if a == b);
                    if same {
                        return false;
                    }
                    f.insert_before(u, plain(x, i.vb()));
                    *f.inst_mut(u) = plain(y, i.vc());
                }
            }
            return true;
        }
        // A phi: loads that see the memory as it was at the end of the predecessors.
        let b = f.block_of(m);
        for &u in &users {
            if f.op(u) != Op::Load || f.block_of(u) != b {
                return false;
            }
            let mut v = f.next(m);
            while v != u {
                if !(f.op(v).is_pure() || matches!(f.op(v), Op::Phi | Op::Load | Op::Alloca)) {
                    return false;
                }
                v = f.next(v);
            }
        }
        let pairs: Vec<(Val, Block)> = f.phi_pairs(m).collect();
        if pairs.iter().any(|p| p.0 == m || f.op(f.term(p.1)) == Op::Invoke) {
            return false;
        }
        for u in users {
            let l = *f.inst(u);
            let mut seen: Vec<(Val, Block)> = Vec::with_capacity(pairs.len());
            for &(p, from) in &pairs {
                let v = match seen.iter().find(|s| s.1 == from) {
                    Some(s) => s.0,
                    None => {
                        let t = f.term(from);
                        f.insert_before(t, Inst { flags: Fl(0), a: p.0, ..l })
                    }
                };
                seen.push((v, from));
            }
            let phi = f.phi(l.ty, &seen);
            f.unlink(u);
            *f.inst_mut(u) = phi;
            f.place_before(m, u);
        }
        true
    }

    /// Decides the pieces of every alloca.
    fn cut(&mut self, f: &mut Func) {
        // By alloca, keeping the order of the code.
        let n = self.allocas.len();
        self.accs.sort_by_key(|a| a.alloca);
        self.part_at.clear();
        self.parts.clear();
        let mut at = 0;
        let mut spans: Vec<(u32, u32, Ty)> = Vec::new();
        let mut cuts: Vec<u32> = Vec::new();
        for a in 0..n {
            self.part_at.push(self.parts.len() as u32);
            let first = at;
            while at < self.accs.len() && self.accs[at].alloca == a as u32 {
                at += 1;
            }
            let keep = self.allocas[a];
            let (size, align) = (f.inst(keep).a, f.inst(keep).sub);
            let whole = Part { lo: 0, hi: size, ty: Ty::VOID, mem: keep, read: true, written: true };
            if self.bad.has(a) {
                self.parts.push(whole);
                continue;
            }
            let accs = &self.accs[first..at];
            spans.clear();
            spans.extend(accs.iter().filter(|x| !x.ty.is_void()).map(|x| (x.lo, x.hi, x.ty)));
            spans.sort_unstable();
            spans.dedup();
            let base = self.parts.len();
            // Bytes only memcpy and memset touch.
            let gap = |parts: &mut Vec<Part>, mut lo: u32, hi: u32| {
                // What is both written and read there?
                let hit = |lo: u32, hi: u32, k: Kind| accs.iter().any(|x| x.kind == k && x.lo < hi && x.hi > lo);
                if lo >= hi || !hit(lo, hi, Kind::To) || !hit(lo, hi, Kind::From) {
                    return;
                }
                if hi - lo > 32 {
                    parts.push(Part { lo, hi, ..whole });
                    parts.last_mut().unwrap().mem = Val::NONE;
                    return;
                }
                while lo < hi {
                    let n = 8u32.min(1 << (hi - lo).ilog2()).min(if lo == 0 { 8 } else { 1 << lo.trailing_zeros().min(3) });
                    parts.push(Part { lo, hi: lo + n, ty: Ty::int(8 * n), ..whole });
                    lo += n;
                }
            };
            let mut end = 0;
            let mut s = 0;
            while s < spans.len() {
                // A cluster of accesses that overlap.
                let (lo, mut hi) = (spans[s].0, spans[s].1);
                let mut e = s + 1;
                while e < spans.len() && spans[e].0 < hi {
                    hi = hi.max(spans[e].1);
                    e += 1;
                }
                gap(&mut self.parts, end, lo);
                Self::cut_cluster(&mut self.parts, &spans[s..e], lo, hi, &mut cuts);
                end = hi;
                s = e;
            }
            gap(&mut self.parts, end, size);
            if self.parts.len() == base {
                // Nothing needs to stay: no typed access, nothing copied through it.
                self.parts.push(Part { lo: 0, hi: 0, ty: Ty::I8, ..whole });
            }
            for p in &mut self.parts[base..] {
                (p.read, p.written) = (false, false);
            }
            for x in accs {
                let k = base + self.parts[base..].partition_point(|p| p.hi <= x.lo);
                for p in self.parts[k..].iter_mut().take_while(|p| p.lo < x.hi) {
                    p.read |= matches!(x.kind, Kind::Load | Kind::From);
                    p.written |= matches!(x.kind, Kind::Store | Kind::To);
                }
            }
            for p in &mut self.parts[base..] {
                if !p.read {
                    // Nobody looks at it: the writes go away.
                    p.ty = Ty::I8;
                }
                if p.ty.is_void() {
                    p.mem = Val::NONE;
                }
            }
            if let [p] = self.parts[base..] {
                if p.ty.is_void() && p.lo < 1 << align.min(30) && p.hi == size {
                    self.parts[base].mem = keep;
                }
            }
        }
        self.part_at.push(self.parts.len() as u32);
    }

    /// Cuts `lo..hi`, covered by overlapping loads and stores.
    fn cut_cluster(parts: &mut Vec<Part>, spans: &[(u32, u32, Ty)], lo: u32, hi: u32, cuts: &mut Vec<u32>) {
        cuts.clear();
        for &(a, b, _) in spans {
            cuts.push(a);
            cuts.push(b);
        }
        cuts.sort_unstable();
        cuts.dedup();
        // An integer can be cut in two; the rest cannot be cut.
        cuts.retain(|&c| {
            c == lo || c == hi || spans.iter().all(|s| s.2.is_int() && s.2.bits() % 8 == 0 || c <= s.0 || c >= s.1)
        });
        let ok = spans.iter().all(|s| {
            let inside = cuts.iter().filter(|&&c| c > s.0 && c < s.1).count();
            inside <= if s.1 - s.0 > 8 { 3 } else { 1 }
        });
        if !ok {
            cuts.clear();
            cuts.extend([lo, hi]);
        }
        let base = parts.len();
        Self::cut_types(parts, spans, cuts);
        // An access over several pieces needs them all in registers.
        if cuts.len() > 2 && parts[base..].iter().any(|p| p.ty.is_void()) {
            parts.truncate(base);
            Self::cut_types(parts, spans, &[lo, hi]);
        }
    }

    fn cut_types(parts: &mut Vec<Part>, spans: &[(u32, u32, Ty)], cuts: &[u32]) {
        for w in cuts.windows(2) {
            let (a, b) = (w[0], w[1]);
            // The type of the accesses that cover it all, if they agree; the most frequent float or vector otherwise.
            let mut ty = Ty::VOID;
            for s in spans.iter().filter(|s| s.0 == a && s.1 == b && s.2.bits() % 8 == 0) {
                if ty.is_void() {
                    ty = s.2;
                } else if ty != s.2 {
                    ty = if ty.is_vec() || ty.is_ptr() && s.2.is_float() {
                        ty
                    } else if s.2.is_vec() {
                        s.2
                    } else if b - a <= 16 {
                        Ty::int(8 * (b - a))
                    } else {
                        ty
                    };
                }
            }
            let n = b - a;
            // Too wide to go through an integer: only whole, or by pieces that are lanes.
            if n > 16
                && !ty.is_void()
                && !(ty.is_vec()
                    && spans.iter().filter(|s| s.0 < b && s.1 > a).all(|s| {
                        let m = s.1 - s.0;
                        m == n || m <= 16 && m.is_power_of_two() && (s.0 - a) % m == 0 && ty.scalar().bits() <= 64
                    }))
            {
                ty = Ty::VOID;
            }
            if ty.is_void() && n <= 16 && n.is_power_of_two() {
                ty = Ty::int(8 * n);
            }
            parts.push(Part { lo: a, hi: b, ty, mem: Val::NONE, read: true, written: true });
        }
    }

    fn parts_of(&self, alloca: u32) -> std::ops::Range<usize> {
        self.part_at[alloca as usize] as usize..self.part_at[alloca as usize + 1] as usize
    }
    /// The pieces that hold some of these bytes.
    fn parts_in(&self, alloca: u32, lo: u32, hi: u32) -> std::ops::Range<usize> {
        let r = self.parts_of(alloca);
        let a = r.start + self.parts[r.clone()].partition_point(|p| p.hi <= lo);
        let b = r.start + self.parts[r.clone()].partition_point(|p| p.lo < hi);
        a..b.max(a)
    }
    /// The alloca (and the offset in it) a pointer comes from, when that alloca is being split.
    fn own(&self, p: Val) -> Option<(u32, u32)> {
        let (a, o) = *self.of.get(p.ix())?;
        if a == 0 || a >> 31 != 0 || self.bad.has(a as usize - 1) {
            return None;
        }
        // Kept as it is.
        if self.parts[self.part_at[a as usize - 1] as usize].mem == self.allocas[a as usize - 1] {
            return None;
        }
        Some((a - 1, o as u32))
    }

    /// Finds where each piece needs phis.
    fn place_phis(&mut self, f: &mut Func, cfg: &Cfg, dom: &Dom) {
        // Events by piece, in the order of the code.
        let np = self.parts.len();
        let mut at = vec![0u32; np + 2];
        let mut events = std::mem::take(&mut self.events);
        let each = |go: &mut dyn FnMut(usize, Event)| {
            for x in &self.accs {
                for p in self.parts_in(x.alloca, x.lo, x.hi) {
                    let q = &self.parts[p];
                    if q.ty.is_void() || !q.read {
                        continue;
                    }
                    let writes = matches!(x.kind, Kind::Store | Kind::To | Kind::Life);
                    let reads = !writes || x.lo > q.lo || x.hi < q.hi;
                    go(p, Event { block: x.block, reads, writes });
                }
            }
        };
        each(&mut |p, _| at[p + 2] += 1);
        for i in 2..np + 2 {
            at[i] += at[i - 1];
        }
        events.clear();
        events.resize(at[np + 1] as usize, Event { block: Block(0), reads: false, writes: false });
        each(&mut |p, e| {
            events[at[p + 1] as usize] = e;
            at[p + 1] += 1;
        });
        let nb = f.blocks.len();
        self.places.clear();
        self.placer.place(f, cfg, dom, &events, &at[..np + 1], &mut self.places);
        self.events = events;
        self.phis.clear();
        self.phis.extend(self.places.iter().map(|&(b, p)| (b, p, Val::NONE)));
        self.phi_at.clear();
        self.phi_at.resize(nb + 1, 0);
        for p in &self.phis {
            self.phi_at[p.0.ix() + 1] += 1;
        }
        for b in 0..nb {
            self.phi_at[b + 1] += self.phi_at[b];
        }
        for k in 0..self.phis.len() {
            let (b, p, _) = self.phis[k];
            let n = cfg.preds(b).len() as u32;
            let a = f.extra.len() as u32;
            f.extra.resize(f.extra.len() + 2 * n as usize, Val::NONE.0);
            // Without entries until they are all there: nobody must draw conclusions from the first ones.
            let phi = f.detached(Inst::new(Op::Phi, self.parts[p as usize].ty, a, 0, 0));
            match f.first(b) {
                Val::NONE => f.place_last(b, phi),
                first => f.place_before(first, phi),
            }
            self.phis[k].2 = phi;
        }
    }

    fn set(&mut self, p: usize, v: Val) {
        self.undo.push((p as u32, std::mem::replace(&mut self.cur[p], v)));
    }

    /// The address of byte `off` of an alloca whose pieces there stay in memory.
    fn address(&mut self, f: &mut Func, a: u32, p: usize, off: u32, at: Val) -> Val {
        let q = self.parts[p];
        let old = self.allocas[a as usize];
        let i = *f.inst(old);
        // Its accesses count on the alignment they had: the piece starts at the same distance from an aligned address.
        let first = q.lo & !((1u32 << i.sub.min(30)) - 1);
        let mem = if q.mem.is_some() {
            q.mem
        } else {
            let new = f.insert_before(old, Inst { a: q.hi - first, ..i });
            self.parts[p].mem = new;
            new
        };
        let d = off - first;
        if d == 0 { mem } else { f.insert_before(at, Inst::offset(mem, d as i32).with(Fl::INBOUNDS)) }
    }

    fn rewrite(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg, dom: &Dom) {
        self.fwd.reset();
        self.cur.clear();
        for p in 0..self.parts.len() {
            let ty = self.parts[p].ty;
            self.cur.push(if ty.is_void() { Val::NONE } else { f.undef(ty) });
        }
        self.undo.clear();
        self.filled.clear();
        self.filled.resize(self.phis.len(), 0);
        let mut depth: Vec<(Block, usize)> = Vec::new();
        for &b in &dom.preorder {
            // Leave the subtrees that do not contain this block.
            while let Some(&(d, mark)) = depth.last() {
                if d == dom.idom[b.ix()] && d != b {
                    break;
                }
                for (p, v) in self.undo.drain(mark..).rev() {
                    self.cur[p as usize] = v;
                }
                depth.pop();
            }
            depth.push((b, self.undo.len()));
            for k in self.phi_at[b.ix()]..self.phi_at[b.ix() + 1] {
                let (_, p, v) = self.phis[k as usize];
                self.set(p as usize, v);
            }
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                if f.op(v) != Op::Phi {
                    if !self.fwd.is_empty() {
                        let fwd = &mut self.fwd;
                        f.map_operands(v, |o| fwd.get(o));
                    }
                    self.visit(ctx, f, v);
                }
                v = next;
            }
            for &s in cfg.succs(b) {
                for k in self.phi_at[s.ix()]..self.phi_at[s.ix() + 1] {
                    let (_, p, v) = self.phis[k as usize];
                    let n = &mut self.filled[k as usize];
                    let at = (f.inst(v).a + 2 * *n) as usize;
                    *n += 1;
                    f.extra[at] = self.cur[p as usize].0;
                    f.extra[at + 1] = b.0;
                }
            }
        }
        for (k, &n) in self.filled.iter().enumerate() {
            f.inst_mut(self.phis[k].2).b = n;
        }
        // Phis can use values forwarded after them.
        if !self.fwd.is_empty() {
            for &b in &cfg.rpo {
                let mut v = f.first(b);
                while v.is_some() && f.op(v) == Op::Phi {
                    let fwd = &mut self.fwd;
                    f.map_operands(v, |o| fwd.get(o));
                    v = f.next(v);
                }
            }
        }
    }

    fn visit(&mut self, ctx: &Ctx, f: &mut Func, v: Val) {
        let i = *f.inst(v);
        match i.op {
            Op::Load => {
                let Some((a, off)) = self.own(i.va()) else { return };
                let n = i.ty.store_bytes();
                let first = self.parts_in(a, off, off + 1).start;
                if self.parts[first].ty.is_void() {
                    f.insts[v.ix()].a = self.address(f, a, first, off, v).0;
                    return;
                }
                let r = self.read(ctx, f, a, off, n, i.ty, v);
                self.fwd.set(v, r);
                f.remove(v);
            }
            Op::Store => {
                let Some((a, off)) = self.own(i.vb()) else { return };
                let first = self.parts_in(a, off, off + 1).start;
                if self.parts[first].ty.is_void() {
                    f.insts[v.ix()].b = self.address(f, a, first, off, v).0;
                    return;
                }
                self.write(ctx, f, a, off, i.va(), v);
                f.remove(v);
            }
            Op::MemSet => {
                let Some((a, off)) = self.own(i.va()) else { return };
                let n = f.as_iconst(i.vc()).unwrap() as u32;
                for p in self.parts_in(a, off, off + n) {
                    let q = self.parts[p];
                    let (lo, hi) = (q.lo.max(off), q.hi.min(off + n));
                    if !q.read {
                        continue;
                    }
                    if q.ty.is_void() {
                        let to = self.address(f, a, p, lo, v);
                        let len = f.iconst(Ty::I64, (hi - lo) as u64);
                        let align = (i.sub as u32).min((lo - off).trailing_zeros()) as u16;
                        f.insert_before(v, Inst { a: to.0, c: len.0, sub: align, ..i });
                    } else {
                        let mut from = lo;
                        while from < hi {
                            let n = step(&[(from, q)], hi - from);
                            let x = splat_byte(ctx, f, i.vb(), n, v);
                            self.write(ctx, f, a, from, x, v);
                            from += n;
                        }
                    }
                }
                f.remove(v);
            }
            Op::MemCpy | Op::MemMove => {
                let (to, from) = (self.own(i.va()), self.own(i.vb()));
                if to.is_none() && from.is_none() {
                    return;
                }
                self.copy(ctx, f, v, to, from);
            }
            Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) => {
                let p = *f.args(v).last().unwrap();
                let Some((a, _)) = self.own(p) else { return };
                for p in self.parts_of(a) {
                    let q = self.parts[p];
                    if q.ty.is_void() {
                        let m = self.address(f, a, p, q.lo, v);
                        let args = f.add_extra_vals(&[m]);
                        f.insert_before(v, Inst { a: args, b: 1, ..i });
                    } else if q.read {
                        let u = f.undef(q.ty);
                        self.set(p, u);
                    }
                }
                f.remove(v);
            }
            _ => {}
        }
    }

    /// The `n` bytes at `off` as a value of type `ty`, out of pieces that are all SSA values.
    fn read(&mut self, ctx: &Ctx, f: &mut Func, a: u32, off: u32, n: u32, ty: Ty, at: Val) -> Val {
        let mut acc = Val::NONE;
        let whole = Ty::int(8 * n);
        for p in self.parts_in(a, off, off + n) {
            let q = self.parts[p];
            let (lo, hi) = (q.lo.max(off), q.hi.min(off + n));
            if hi - lo == n {
                return extract(ctx, f, self.cur[p], q.ty, lo - q.lo, ty, at);
            }
            let x = extract(ctx, f, self.cur[p], q.ty, lo - q.lo, Ty::int(8 * (hi - lo)), at);
            let x = simplify::emit(ctx, f, at, Inst::un(Op::ZExt, whole, x));
            let k = crate::fold::int(f, whole, 8 * (lo - off) as u128);
            let x = simplify::emit(ctx, f, at, Inst::bin(Op::Shl, whole, x, k));
            acc = if acc.is_none() { x } else { simplify::emit(ctx, f, at, Inst::bin(Op::Or, whole, acc, x).with(Fl::DISJOINT)) };
        }
        if acc.is_none() {
            return f.undef(ty);
        }
        convert(ctx, f, acc, ty, at)
    }

    /// Stores `x` at `off`, in pieces that are all SSA values.
    fn write(&mut self, ctx: &Ctx, f: &mut Func, a: u32, off: u32, x: Val, at: Val) {
        let ty = f.ty(x);
        let n = ty.store_bytes();
        for p in self.parts_in(a, off, off + n) {
            let q = self.parts[p];
            let (lo, hi) = (q.lo.max(off), q.hi.min(off + n));
            if !q.read {
                continue;
            }
            let piece = if hi - lo == n {
                x
            } else {
                extract(ctx, f, x, ty, lo - off, if hi - lo == q.hi - q.lo { q.ty } else { Ty::int(8 * (hi - lo)) }, at)
            };
            let new = insert(ctx, f, self.cur[p], q.ty, lo - q.lo, piece, at);
            self.set(p, new);
        }
    }

    /// Rewrites a memcpy one side of which at least is an alloca being split.
    fn copy(&mut self, ctx: &Ctx, f: &mut Func, v: Val, to: Option<(u32, u32)>, from: Option<(u32, u32)>) {
        let i = *f.inst(v);
        let n = f.as_iconst(i.vc()).unwrap() as u32;
        // Where the pieces of both sides start and end.
        let mut cuts = vec![0, n];
        for (a, off) in [to, from].into_iter().flatten() {
            for q in &self.parts[self.parts_of(a)] {
                for c in [q.lo, q.hi] {
                    if c > off && c < off + n {
                        cuts.push(c - off);
                    }
                }
            }
        }
        cuts.sort_unstable();
        cuts.dedup();
        // Part of a wide vector: 16 bytes at a time at most.
        for w in 1..cuts.len() {
            let (mut lo, hi) = (cuts[w - 1], cuts[w]);
            loop {
                let sides: Vec<(u32, Part)> = ([to, from].into_iter().flatten())
                    .filter_map(|(a, off)| Some((off + lo, self.parts[self.parts_in(a, off + lo, off + lo + 1).next()?])))
                    .filter(|x| !x.1.ty.is_void())
                    .collect();
                lo += step(&sides, hi - lo);
                if lo >= hi {
                    break;
                }
                cuts.push(lo);
            }
        }
        cuts.sort_unstable();
        let find = |s: &Sroa, side: Option<(u32, u32)>, lo: u32| {
            side.map(|(a, off)| {
                let p = s.parts_in(a, off + lo, off + lo + 1).next();
                (a, off + lo, p)
            })
        };
        let (dst_align, src_align) = (i.sub & 255, i.sub >> 8);
        let align = |a: u16, lo: u32| if lo == 0 { a } else { a.min(lo.trailing_zeros() as u16) };
        let mut values: Vec<(u32, Val)> = Vec::new();
        let mut blocks: Vec<(u32, u32)> = Vec::new();
        for w in cuts.windows(2) {
            let (lo, hi) = (w[0], w[1]);
            let (d, s) = (find(self, to, lo), find(self, from, lo));
            // Bytes nobody reads, or that were never written.
            if d.is_some_and(|d| d.2.is_none_or(|p| !self.parts[p].read)) || s.is_some_and(|s| s.2.is_none_or(|p| !self.parts[p].written)) {
                continue;
            }
            let dreg = d.and_then(|d| d.2).map(|p| self.parts[p]).filter(|q| !q.ty.is_void());
            let sreg = s.and_then(|s| s.2).map(|p| self.parts[p]).filter(|q| !q.ty.is_void());
            if dreg.is_none() && sreg.is_none() {
                blocks.push((lo, hi));
                continue;
            }
            let want = [dreg, sreg].into_iter().flatten().find(|q| q.hi - q.lo == hi - lo).map(|q| q.ty);
            let ty = want.unwrap_or(Ty::int(8 * (hi - lo)));
            let x = if sreg.is_some() {
                let (a, off, _) = s.unwrap();
                self.read(ctx, f, a, off, hi - lo, ty, v)
            } else {
                let p = match s {
                    Some((a, off, p)) => self.address(f, a, p.unwrap(), off, v),
                    None if lo == 0 => i.vb(),
                    None => f.insert_before(v, Inst::offset(i.vb(), lo as i32).with(Fl::INBOUNDS)),
                };
                f.insert_before(v, Inst::load(ty, p, Mem::plain(align(src_align, lo) as u8)))
            };
            values.push((lo, x));
        }
        for (lo, x) in values {
            let d = find(self, to, lo);
            if let Some((a, off, Some(p))) = d
                && !self.parts[p].ty.is_void()
            {
                self.write(ctx, f, a, off, x, v);
                continue;
            }
            let p = match d {
                Some((a, off, p)) => self.address(f, a, p.unwrap(), off, v),
                None if lo == 0 => i.va(),
                None => f.insert_before(v, Inst::offset(i.va(), lo as i32).with(Fl::INBOUNDS)),
            };
            f.insert_before(v, Inst::store(x, p, Mem::plain(align(dst_align, lo) as u8)));
        }
        for (lo, hi) in blocks {
            let side = |s: &mut Sroa, f: &mut Func, side: Option<(u32, u32)>, p: Val| match find(s, side, lo) {
                Some((a, off, q)) => s.address(f, a, q.unwrap(), off, v),
                None if lo == 0 => p,
                None => f.insert_before(v, Inst::offset(p, lo as i32).with(Fl::INBOUNDS)),
            };
            let d = side(self, f, to, i.va());
            let s = side(self, f, from, i.vb());
            let len = f.iconst(Ty::I64, (hi - lo) as u64);
            let sub = align(dst_align, lo) | align(src_align, lo) << 8;
            f.insert_before(v, Inst { a: d.0, b: s.0, c: len.0, sub, ..i });
        }
        f.remove(v);
    }
}

/// `n` bytes all equal to the i8 value `b`.
fn splat_byte(ctx: &Ctx, f: &mut Func, b: Val, n: u32, at: Val) -> Val {
    let ty = Ty::int(8 * n);
    if n > 16 {
        // Only pieces of vector type are that large.
        let v = Ty::vec(n, Ty::I8).unwrap();
        let mut acc = f.poison(v);
        for k in 0..n {
            let k = f.iconst(Ty::I64, k as u64);
            acc = simplify::emit(ctx, f, at, Inst::new(Op::InsertElt, v, acc.0, b.0, k.0));
        }
        return acc;
    }
    if n == 1 {
        return b;
    }
    let x = simplify::emit(ctx, f, at, Inst::un(Op::ZExt, ty, b));
    let ones = crate::fold::int(f, ty, 0x0101_0101_0101_0101_0101_0101_0101_0101);
    simplify::emit(ctx, f, at, Inst::bin(Op::Mul, ty, x, ones))
}

/// The same bytes as another type. Integers that do not fill their bytes are zero-extended in memory.
pub fn convert(ctx: &Ctx, f: &mut Func, v: Val, to: Ty, at: Val) -> Val {
    let from = f.ty(v);
    if from == to {
        return v;
    }
    let bytes = |t: Ty| Ty::int(8 * t.store_bytes());
    // Through an integer of the same size, unless a bitcast is enough.
    let mut x = v;
    let mut t = from;
    if t.scalar().is_ptr() {
        t = t.with_scalar(Ty::I64);
        x = simplify::emit(ctx, f, at, Inst::un(Op::PtrToInt, t, x));
    } else if t.bits() % 8 != 0 {
        if t.is_vec() {
            t = Ty::int(t.bits());
            x = simplify::emit(ctx, f, at, Inst::un(Op::BitCast, t, x));
        }
        t = bytes(t);
        x = simplify::emit(ctx, f, at, Inst::un(Op::ZExt, t, x));
    }
    if t == to {
        return x;
    }
    let goal = if to.scalar().is_ptr() {
        to.with_scalar(Ty::I64)
    } else if to.bits() % 8 != 0 {
        bytes(to)
    } else {
        to
    };
    if t != goal {
        x = simplify::emit(ctx, f, at, Inst::un(Op::BitCast, goal, x));
    }
    if goal == to {
        return x;
    }
    if to.scalar().is_ptr() {
        return simplify::emit(ctx, f, at, Inst::un(Op::IntToPtr, to, x));
    }
    let n = Ty::int(to.bits());
    x = simplify::emit(ctx, f, at, Inst::un(Op::Trunc, n, x));
    if to.is_vec() { simplify::emit(ctx, f, at, Inst::un(Op::BitCast, to, x)) } else { x }
}

/// Bytes `off..` of `v` (of type `have`) as a `want`.
pub fn extract(ctx: &Ctx, f: &mut Func, v: Val, have: Ty, off: u32, want: Ty, at: Val) -> Val {
    let (n, m) = (have.store_bytes(), want.store_bytes());
    if off == 0 && n == m {
        return convert(ctx, f, v, want, at);
    }
    if matches!(f.op(v), Op::Undef | Op::Poison) {
        return f.undef(want);
    }
    if have.is_vec() {
        let e = have.scalar();
        let eb = e.store_bytes();
        if e.bits() % 8 == 0 && off % eb == 0 && m % eb == 0 {
            let k = off / eb;
            if m == eb {
                let k = f.iconst(Ty::I64, k as u64);
                let x = simplify::emit(ctx, f, at, Inst::new(Op::ExtractElt, e, v.0, k.0, 0));
                return convert(ctx, f, x, want, at);
            }
            let part = Ty::vec(m / eb, e).unwrap();
            let p = f.poison(have);
            let c = f.add_extra(&(k..k + m / eb).collect::<Vec<_>>());
            let x = simplify::emit(ctx, f, at, Inst::new(Op::Shuffle, part, v.0, p.0, c));
            return convert(ctx, f, x, want, at);
        }
        if e.bits() % 8 == 0 && off / eb == (off + m - 1) / eb {
            let k = f.iconst(Ty::I64, (off / eb) as u64);
            let y = simplify::emit(ctx, f, at, Inst::new(Op::ExtractElt, e, v.0, k.0, 0));
            return extract(ctx, f, y, e, off % eb, want, at);
        }
        if n > 16 && off % m == 0 && n % m == 0 && m <= 8 {
            // Another cut of the same register.
            let t = Ty::vec(n / m, Ty::int(8 * m)).unwrap();
            let x = convert(ctx, f, v, t, at);
            return extract(ctx, f, x, t, off, want, at);
        }
    }
    let whole = Ty::int(8 * n);
    let x = convert(ctx, f, v, whole, at);
    let k = crate::fold::int(f, whole, 8 * off as u128);
    let x = simplify::emit(ctx, f, at, Inst::bin(Op::LShr, whole, x, k));
    let x = simplify::emit(ctx, f, at, Inst::un(Op::Trunc, Ty::int(8 * m), x));
    convert(ctx, f, x, want, at)
}

/// How many of the `n` bytes to write next, at these places of these pieces: all of them, unless they are a part of one that is too wide for an integer. Then
/// what falls on its lanes.
fn step(at: &[(u32, Part)], n: u32) -> u32 {
    let mut m = n;
    for &(from, q) in at {
        if q.hi - q.lo > 16 && (from, m) != (q.lo, q.hi - q.lo) {
            m = m.min(16);
            m = (1 << m.ilog2()).min(1 << (from - q.lo).trailing_zeros().min(4));
        }
    }
    m
}

/// `old` (of type `have`) with the bytes of `x` put at `off`.
pub fn insert(ctx: &Ctx, f: &mut Func, old: Val, have: Ty, off: u32, x: Val, at: Val) -> Val {
    let ty = f.ty(x);
    let (n, m) = (have.store_bytes(), ty.store_bytes());
    if n == m {
        return convert(ctx, f, x, have, at);
    }
    if have.is_vec() {
        let e = have.scalar();
        let eb = e.store_bytes();
        if e.bits() % 8 == 0 && off % eb == 0 && m % eb == 0 {
            let k = off / eb;
            if m == eb {
                let x = convert(ctx, f, x, e, at);
                let k = f.iconst(Ty::I64, k as u64);
                return simplify::emit(ctx, f, at, Inst::new(Op::InsertElt, have, old.0, x.0, k.0));
            }
            let mut acc = old;
            let part = Ty::vec(m / eb, e).unwrap();
            let x = convert(ctx, f, x, part, at);
            for j in 0..m / eb {
                let (i, o) = (f.iconst(Ty::I64, j as u64), f.iconst(Ty::I64, (k + j) as u64));
                let y = simplify::emit(ctx, f, at, Inst::new(Op::ExtractElt, e, x.0, i.0, 0));
                acc = simplify::emit(ctx, f, at, Inst::new(Op::InsertElt, have, acc.0, y.0, o.0));
            }
            return acc;
        }
        // Part of one lane.
        if e.bits() % 8 == 0 && off / eb == (off + m - 1) / eb {
            let k = f.iconst(Ty::I64, (off / eb) as u64);
            let y = simplify::emit(ctx, f, at, Inst::new(Op::ExtractElt, e, old.0, k.0, 0));
            let y = insert(ctx, f, y, e, off % eb, x, at);
            return simplify::emit(ctx, f, at, Inst::new(Op::InsertElt, have, old.0, y.0, k.0));
        }
    }
    if n > 16 {
        // (Masks are 128 bits long at most.)
        let bytes = Ty::vec(n, Ty::I8).unwrap();
        let old = convert(ctx, f, old, bytes, at);
        let r = insert(ctx, f, old, bytes, off, x, at);
        return convert(ctx, f, r, have, at);
    }
    let whole = Ty::int(8 * n);
    let piece = convert(ctx, f, x, Ty::int(8 * m), at);
    let old = convert(ctx, f, old, whole, at);
    let hole = !(crate::fold::mask(8 * m) << (8 * off));
    let hole = crate::fold::int(f, whole, hole);
    let old = simplify::emit(ctx, f, at, Inst::bin(Op::And, whole, old, hole));
    let k = crate::fold::int(f, whole, 8 * off as u128);
    let y = simplify::emit(ctx, f, at, Inst::un(Op::ZExt, whole, piece));
    let y = simplify::emit(ctx, f, at, Inst::bin(Op::Shl, whole, y, k));
    let r = simplify::emit(ctx, f, at, Inst::bin(Op::Or, whole, old, y).with(Fl::DISJOINT));
    convert(ctx, f, r, have, at)
}
