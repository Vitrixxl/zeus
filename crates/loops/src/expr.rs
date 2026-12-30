//! Symbolic integer expressions: hash-consed nodes in a flat arena, always in canonical form.
use crate::an::Cx;
use crate::range::{Range, mask, smax_of, smin_of};
use zeus_ir::{Block, Sym, Val, flags, sext, util::Map, util::mix};

#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Debug)]
#[repr(transparent)]
pub struct Ex(pub u32);

impl Ex {
    pub const NONE: Ex = Ex(u32::MAX);
}

/// Fields each kind uses in [`Node`]. All values are integers modulo 2^bits; a pointer is one of 64 bits.
#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
#[repr(u8)]
pub enum Ek {
    /// k.
    Const,
    /// a: `Val`.
    Unknown,
    /// a: `Sym`: the address of its first byte.
    Sym,
    /// k + Σ coefficient × term: [`Scev::terms`]. Terms are neither constants nor sums.
    Sum,
    /// Π term ^ power: [`Scev::terms`]. No constant.
    Prod,
    /// a / b, unsigned.
    UDiv,
    UMin,
    UMax,
    SMin,
    SMax,
    /// a.
    Trunc,
    ZExt,
    SExt,
    /// `a` at the first iteration of the loop of header `head`, `b` more at each following one. `b` is invariant there, or
    /// a Rec of the same loop (polynomials). `a` is invariant.
    Rec,
}

flags! {
    /// What is known of an expression, as long as the value it was read from is not poison.
    ///
    /// The exact (unbounded) value of a Sum, a Prod, or a Rec at every iteration so far, computed from the values of its parts,
    /// fits in its width.
    Nw: u8 {
        /// Parts read as unsigned.
        NUW = 0,
        /// Parts read as signed.
        NSW = 1,
        /// Pointers: the pointer read as unsigned plus the rest read as signed stays an address.
        NW = 2,
    }
}

#[derive(Copy, Clone, Debug)]
pub struct Node {
    pub kind: Ek,
    pub bits: u8,
    pub flags: Nw,
    /// 2^tz divides it.
    pub tz: u8,
    /// Its value is a pointer (plus something).
    pub ptr: bool,
    /// Nodes in it, seen as a tree. Saturates.
    pub size: u8,
    pub a: u32,
    pub b: u32,
    pub head: Block,
    pub k: u64,
    /// What it can be, without knowing how many times loops run.
    pub range: Range,
    /// The block all its parts are available from; NONE when everywhere, MIXED when no single block says it.
    pub def: Block,
    /// The same expression without any flag.
    pub bare: Ex,
}

pub(crate) const MIXED: Block = Block(u32::MAX - 1);
const EMPTY: u32 = u32::MAX;

/// See `docs/notes/loops.md`. Reset it after any change of the function.
#[derive(Default)]
pub struct Scev {
    pub(crate) nodes: Vec<Node>,
    lists: Vec<(u64, Ex)>,
    /// Hash and node.
    table: Vec<(u32, u32)>,
    casts: Map<(Ek, u8, Ex), Ex>,
    /// Scratch stack for lists being built.
    pub(crate) tmp: Vec<(u64, Ex)>,
    pub(crate) s: crate::scev::State,
    /// What was computed, where, and the value: while [`Scev::share`] is on.
    pub(crate) shared: Option<Vec<(Ex, zeus_ir::Val, zeus_ir::Val)>>,
    valid: bool,
}

/// Sum under construction: a constant and the flags still true.
struct Acc {
    k: u64,
    fl: Nw,
    bits: u8,
}

impl Acc {
    /// a + b, dropping the flags whose reading of the constants overflows.
    fn add(&mut self, a: u64, b: u64) -> u64 {
        let (m, bits) = (mask(self.bits), self.bits as u32);
        if (a & m) as u128 + (b & m) as u128 > m as u128 {
            self.fl = self.fl.without(Nw::NUW);
        }
        let s = sext(a & m, bits) as i128 + sext(b & m, bits) as i128;
        if s < smin_of(self.bits) as i128 || s > smax_of(self.bits) as i128 {
            self.fl = self.fl.without(Nw::NSW | Nw::NW);
        }
        a.wrapping_add(b) & m
    }
    fn mul(&mut self, a: u64, b: u64) -> u64 {
        let (m, bits) = (mask(self.bits), self.bits as u32);
        if (a & m) as u128 * (b & m) as u128 > m as u128 {
            self.fl = self.fl.without(Nw::NUW);
        }
        let s = sext(a & m, bits) as i128 * sext(b & m, bits) as i128;
        if s < smin_of(self.bits) as i128 || s > smax_of(self.bits) as i128 {
            self.fl = self.fl.without(Nw::NSW | Nw::NW);
        }
        a.wrapping_mul(b) & m
    }
}

impl Scev {
    /// Gets ready for this function, unless it did not change since the last [`Scev::reset`].
    pub(crate) fn start(&mut self, f: &zeus_ir::Func) {
        if !self.valid {
            self.reset(f);
        }
    }
    /// The function is about to change, or another one comes.
    pub(crate) fn invalidate(&mut self) {
        self.valid = false;
    }
    /// Forgets everything and gets ready for this function.
    pub fn reset(&mut self, f: &zeus_ir::Func) {
        self.valid = true;
        self.nodes.clear();
        self.lists.clear();
        self.table.clear();
        // About as many nodes as instructions, twice that at most: most functions never see it grow.
        self.table.resize(f.insts.len().next_power_of_two().clamp(256, 1 << 14), (0, EMPTY));
        self.casts.clear();
        self.tmp.clear();
        self.s.reset(f);
    }
    #[inline]
    pub fn node(&self, e: Ex) -> &Node {
        &self.nodes[e.0 as usize]
    }
    #[inline]
    pub fn kind(&self, e: Ex) -> Ek {
        self.nodes[e.0 as usize].kind
    }
    #[inline]
    pub fn bits(&self, e: Ex) -> u8 {
        self.nodes[e.0 as usize].bits
    }
    /// (coefficient, term) of a Sum, (power, term) of a Prod.
    #[inline]
    pub fn terms(&self, e: Ex) -> &[(u64, Ex)] {
        let n = &self.nodes[e.0 as usize];
        &self.lists[n.a as usize..(n.a + n.b) as usize]
    }
    #[inline]
    pub fn as_const(&self, e: Ex) -> Option<u64> {
        let n = self.node(e);
        (n.kind == Ek::Const).then_some(n.k)
    }
    /// Sign-extended.
    #[inline]
    pub fn as_sconst(&self, e: Ex) -> Option<i64> {
        self.as_const(e).map(|k| sext(k, self.bits(e) as u32))
    }
    pub fn is_const(&self, e: Ex, v: i64) -> bool {
        self.as_sconst(e) == Some(v)
    }
    /// Do they always have the same value? (False may mean unknown.)
    #[inline]
    pub fn same(&self, a: Ex, b: Ex) -> bool {
        a == b || self.node(a).bare == self.node(b).bare
    }
    /// (start, step, header) of a Rec whose step does not change in its loop.
    pub fn as_affine(&self, e: Ex) -> Option<(Ex, Ex, Block)> {
        let n = self.node(e);
        let step = Ex(n.b);
        (n.kind == Ek::Rec && !(self.kind(step) == Ek::Rec && self.node(step).head == n.head)).then_some((Ex(n.a), step, n.head))
    }
    /// The same for the loop of that header only.
    pub fn affine_in(&self, e: Ex, head: Block) -> Option<(Ex, Ex)> {
        self.as_affine(e).filter(|r| r.2 == head).map(|r| (r.0, r.1))
    }

    // ---- interning ----

    fn hash(n: &Node, list: &[(u64, Ex)]) -> u64 {
        let mut h = mix(n.k, n.kind as u64 | (n.bits as u64) << 8 | (n.flags.0 as u64) << 16 | (n.head.0 as u64) << 32);
        if matches!(n.kind, Ek::Sum | Ek::Prod) {
            for &(c, t) in list {
                h = mix(mix(h, c), t.0 as u64);
            }
        } else {
            h = mix(h, n.a as u64 | (n.b as u64) << 32);
        }
        h.rotate_left(26)
    }
    /// Finds or adds a node; for lists, the parts are `self.tmp[base..]`, which it pops.
    fn put(&mut self, cx: Cx, mut n: Node, base: usize) -> Ex {
        if self.table.len() < 2 * self.nodes.len() + 8 {
            let old = std::mem::take(&mut self.table);
            self.table = vec![(0, EMPTY); (old.len() * 2).max(256)];
            let mask = self.table.len() - 1;
            for x in old.into_iter().filter(|x| x.1 != EMPTY) {
                let mut at = x.0 as usize & mask;
                while self.table[at].1 != EMPTY {
                    at = (at + 1) & mask;
                }
                self.table[at] = x;
            }
        }
        let is_list = matches!(n.kind, Ek::Sum | Ek::Prod);
        let hash = Self::hash(&n, &self.tmp[base..]) as u32;
        let mut at = hash as usize & (self.table.len() - 1);
        while self.table[at].1 != EMPTY {
            let (h, e) = self.table[at];
            let e = Ex(e);
            let o = self.node(e);
            if h == hash
                && (o.kind, o.bits, o.flags, o.head, o.k) == (n.kind, n.bits, n.flags, n.head, n.k)
                && if is_list { self.terms(e) == &self.tmp[base..] } else { (o.a, o.b) == (n.a, n.b) }
            {
                self.tmp.truncate(base);
                return e;
            }
            at = (at + 1) & (self.table.len() - 1);
        }
        if is_list {
            n.a = self.lists.len() as u32;
            n.b = (self.tmp.len() - base) as u32;
            self.lists.extend_from_slice(&self.tmp[base..]);
            self.tmp.truncate(base);
        }
        let e = Ex(self.nodes.len() as u32);
        n.bare = e;
        self.table[at] = (hash, e.0);
        self.fill(cx, &mut n);
        self.nodes.push(n);
        // The version without flags: made only when it differs.
        let bare = self.make_bare(cx, e);
        self.nodes[e.0 as usize].bare = bare;
        e
    }
    fn make_bare(&mut self, cx: Cx, e: Ex) -> Ex {
        let mut n = *self.node(e);
        let is_bare = |s: &Scev, e: Ex| s.node(e).bare == e;
        match n.kind {
            Ek::Const | Ek::Unknown | Ek::Sym => e,
            Ek::Sum | Ek::Prod => {
                if n.flags == Nw::NONE && self.terms(e).iter().all(|t| is_bare(self, t.1)) {
                    return e;
                }
                let base = self.tmp.len();
                for i in n.a..n.a + n.b {
                    let (c, t) = self.lists[i as usize];
                    let t = self.node(t).bare;
                    self.tmp.push((c, t));
                }
                n.flags = Nw::NONE;
                self.put(cx, n, base)
            }
            _ => {
                let two = !matches!(n.kind, Ek::Trunc | Ek::ZExt | Ek::SExt);
                if n.flags == Nw::NONE && is_bare(self, Ex(n.a)) && (!two || is_bare(self, Ex(n.b))) {
                    return e;
                }
                n.flags = Nw::NONE;
                n.a = self.node(Ex(n.a)).bare.0;
                if two {
                    n.b = self.node(Ex(n.b)).bare.0;
                }
                let base = self.tmp.len();
                self.put(cx, n, base)
            }
        }
    }
    /// Computes the facts kept in a node from its parts.
    fn fill(&mut self, cx: Cx, n: &mut Node) {
        let bits = n.bits;
        let mut size = 1u32;
        let mut def = if n.kind == Ek::Rec { n.head } else { Block::NONE };
        let mut part = |s: &Scev, e: Ex| {
            let p = s.node(e);
            size += p.size as u32;
            def = later(cx, def, p.def);
        };
        n.ptr = false;
        match n.kind {
            Ek::Const => n.tz = if n.k == 0 { bits } else { n.k.trailing_zeros() as u8 },
            Ek::Unknown => {
                n.def = cx.f.block_of(Val(n.a));
                n.ptr = cx.f.ty(Val(n.a)).is_ptr();
                return;
            }
            Ek::Sym => {
                n.ptr = true;
                if let zeus_ir::SymKind::Data { .. } = cx.ctx.sym(Sym(n.a)).kind {
                    n.tz = cx.ctx.sym(Sym(n.a)).align.min(16);
                }
            }
            Ek::Sum | Ek::Prod => {
                let list = &self.lists[n.a as usize..(n.a + n.b) as usize];
                list.iter().for_each(|t| part(self, t.1));
                n.tz = if n.kind == Ek::Sum {
                    let k = if n.k == 0 { bits } else { n.k.trailing_zeros() as u8 };
                    // One pointer in all: p - q is a number.
                    n.ptr = bits == 64 && list.iter().filter(|t| self.node(t.1).ptr).fold(0u64, |n, t| n.wrapping_add(t.0)) == 1;
                    list.iter().fold(k, |z, t| z.min((t.0.trailing_zeros() as u8 + self.node(t.1).tz).min(bits)))
                } else {
                    list.iter().fold(0u32, |z, t| z + (t.0 as u32).min(64) * self.node(t.1).tz as u32).min(bits as u32) as u8
                };
            }
            Ek::Trunc | Ek::ZExt | Ek::SExt => {
                part(self, Ex(n.a));
                n.tz = self.node(Ex(n.a)).tz.min(bits);
            }
            _ => {
                part(self, Ex(n.a));
                part(self, Ex(n.b));
                let (x, y) = (*self.node(Ex(n.a)), *self.node(Ex(n.b)));
                n.tz = match n.kind {
                    Ek::UDiv if y.kind == Ek::Const && y.k.is_power_of_two() => x.tz.saturating_sub(y.k.trailing_zeros() as u8),
                    Ek::UDiv => 0,
                    _ => x.tz.min(y.tz),
                };
                n.ptr = n.kind != Ek::UDiv && x.ptr;
            }
        }
        n.def = def;
        n.size = size.min(255) as u8;
        n.range = self.range_of(n, &mut |s, e| s.node(e).range, None);
    }
    /// The range of a node from those of its parts. `runs`: how many times at most its loop jumps back, for a Rec.
    pub(crate) fn range_of(&mut self, n: &Node, get: &mut dyn FnMut(&mut Scev, Ex) -> Range, runs: Option<u64>) -> Range {
        let bits = n.bits;
        let full = Range::full(bits);
        match n.kind {
            Ek::Const => Range::one(n.k, bits),
            Ek::Unknown => n.range,
            Ek::Sym => Range { lo: 1, hi: mask(bits), bits },
            Ek::Sum => {
                let mut r = Range::one(n.k, bits);
                let (mut ul, mut uh) = (n.k as u128, n.k as u128);
                let k = sext(n.k, bits as u32) as i128;
                let (mut sl, mut sh) = (k, k);
                for i in n.a..n.a + n.b {
                    let (c, t) = self.lists[i as usize];
                    let t = get(self, t);
                    r = r.add(t.scale(c));
                    ul = ul.saturating_add(c as u128 * t.umin() as u128);
                    uh = uh.saturating_add(c as u128 * t.umax() as u128);
                    let c = sext(c, bits as u32) as i128;
                    let (x, y) = (c * t.smin() as i128, c * t.smax() as i128);
                    sl = sl.saturating_add(x.min(y));
                    sh = sh.saturating_add(x.max(y));
                }
                // The exact bounds hold when a flag says so, or when they fit anyway.
                if n.flags.has(Nw::NUW) || uh <= mask(bits) as u128 {
                    r = r.and(Range::unsigned(ul, uh, bits));
                }
                if n.flags.has(Nw::NSW) || (sl >= smin_of(bits) as i128 && sh <= smax_of(bits) as i128) {
                    r = r.and(Range::signed(sl, sh, bits));
                }
                r
            }
            Ek::Prod => {
                let (mut lo, mut hi) = (1u128, 1u128);
                for i in n.a..n.a + n.b {
                    let (p, t) = self.lists[i as usize];
                    let t = get(self, t);
                    for _ in 0..p.min(8) {
                        lo = lo.saturating_mul(t.umin() as u128);
                        hi = hi.saturating_mul(t.umax() as u128);
                    }
                    if p > 8 {
                        hi = u128::MAX;
                    }
                }
                if n.flags.has(Nw::NUW) || hi <= mask(bits) as u128 { Range::unsigned(lo, hi, bits) } else { full }
            }
            Ek::UDiv => {
                let (x, y) = (get(self, Ex(n.a)), get(self, Ex(n.b)));
                Range::unsigned((x.umin() / y.umax().max(1)) as u128, (x.umax() / y.umin().max(1)) as u128, bits)
            }
            Ek::UMin | Ek::UMax | Ek::SMin | Ek::SMax => {
                let (x, y) = (get(self, Ex(n.a)), get(self, Ex(n.b)));
                let r = match n.kind {
                    Ek::UMin => Range::unsigned(x.umin().min(y.umin()) as u128, x.umax().min(y.umax()) as u128, bits),
                    Ek::UMax => Range::unsigned(x.umin().max(y.umin()) as u128, x.umax().max(y.umax()) as u128, bits),
                    Ek::SMin => Range::signed(x.smin().min(y.smin()) as i128, x.smax().min(y.smax()) as i128, bits),
                    _ => Range::signed(x.smin().max(y.smin()) as i128, x.smax().max(y.smax()) as i128, bits),
                };
                r.and(x.or(y))
            }
            Ek::Trunc => get(self, Ex(n.a)).trunc(bits),
            Ek::ZExt => get(self, Ex(n.a)).zext(bits),
            Ek::SExt => get(self, Ex(n.a)).sext(bits),
            Ek::Rec => {
                let (x, y) = (get(self, Ex(n.a)), get(self, Ex(n.b)));
                let mut r = full;
                let runs128 = runs.map_or(u64::MAX as u128, |m| m as u128);
                let uh = (y.umax() as u128).checked_mul(runs128).and_then(|d| d.checked_add(x.umax() as u128));
                if n.flags.has(Nw::NUW) || uh.is_some_and(|h| h <= mask(bits) as u128) {
                    r = r.and(Range::unsigned(x.umin() as u128, uh.unwrap_or(u128::MAX), bits));
                }
                let runs = runs128 as i128;
                let lo = (y.smin().min(0) as i128).saturating_mul(runs).saturating_add(x.smin() as i128);
                let hi = (y.smax().max(0) as i128).saturating_mul(runs).saturating_add(x.smax() as i128);
                if n.flags.has(Nw::NSW) || (lo >= smin_of(bits) as i128 && hi <= smax_of(bits) as i128) {
                    r = r.and(Range::signed(lo, hi, bits));
                }
                r
            }
        }
    }

    pub(crate) fn blank(kind: Ek, bits: u8) -> Node {
        Node {
            kind,
            bits,
            flags: Nw::NONE,
            tz: 0,
            ptr: false,
            size: 1,
            a: 0,
            b: 0,
            head: Block::NONE,
            k: 0,
            range: Range::full(bits),
            def: Block::NONE,
            bare: Ex(0),
        }
    }
    fn mk(&mut self, cx: Cx, kind: Ek, bits: u8, fl: Nw, a: u32, b: u32) -> Ex {
        let base = self.tmp.len();
        self.put(cx, Node { flags: fl, a, b, ..Self::blank(kind, bits) }, base)
    }

    // ---- leaves ----

    pub fn konst(&mut self, cx: Cx, v: u64, bits: u8) -> Ex {
        let base = self.tmp.len();
        self.put(cx, Node { k: v & mask(bits), ..Self::blank(Ek::Const, bits) }, base)
    }
    /// The value itself, whatever it is.
    pub fn unknown(&mut self, cx: Cx, v: Val) -> Ex {
        let ty = cx.f.ty(v);
        let bits = if ty.is_int_or_ptr() && ty.bits() <= 64 { ty.bits() as u8 } else { 0 };
        let mut n = Node { a: v.0, ..Self::blank(Ek::Unknown, bits) };
        if bits > 0 {
            (n.range, n.tz) = crate::scev::leaf_facts(cx, v, bits);
        }
        let base = self.tmp.len();
        self.put(cx, n, base)
    }
    pub fn sym(&mut self, cx: Cx, s: Sym) -> Ex {
        self.mk(cx, Ek::Sym, 64, Nw::NONE, s.0, 0)
    }

    // ---- sums ----

    fn push_terms(&mut self, acc: &mut Acc, c: u64, e: Ex) {
        let n = *self.node(e);
        match n.kind {
            Ek::Const => {
                let v = acc.mul(c, n.k);
                acc.k = acc.add(acc.k, v);
            }
            Ek::Sum => {
                acc.fl = Nw(acc.fl.0 & n.flags.0);
                let v = acc.mul(c, n.k);
                acc.k = acc.add(acc.k, v);
                for i in n.a..n.a + n.b {
                    let (ci, t) = self.lists[i as usize];
                    let ci = acc.mul(c, ci);
                    self.tmp.push((ci, t));
                }
            }
            _ => self.tmp.push((c, e)),
        }
    }
    pub fn add(&mut self, cx: Cx, a: Ex, b: Ex, fl: Nw) -> Ex {
        let (na, nb) = (*self.node(a), *self.node(b));
        debug_assert_eq!(na.bits, nb.bits);
        if na.kind == Ek::Const && na.k == 0 {
            return b;
        }
        if nb.kind == Ek::Const && nb.k == 0 {
            return a;
        }
        if (na.kind == Ek::Rec || nb.kind == Ek::Rec)
            && let Some(e) = self.add_rec(cx, a, b, fl)
        {
            return e;
        }
        let base = self.tmp.len();
        let mut acc = Acc { k: 0, fl, bits: na.bits };
        self.push_terms(&mut acc, 1, a);
        self.push_terms(&mut acc, 1, b);
        self.sum(cx, acc, base)
    }
    /// Adds two expressions into one Rec, keeping the flags that remain true, or `None` when that is not one.
    fn add_rec(&mut self, cx: Cx, a: Ex, b: Ex, fl: Nw) -> Option<Ex> {
        let depth = |s: &Scev, e: Ex| {
            let n = s.node(e);
            if n.kind == Ek::Rec { cx.an.loops.depth(n.head) } else { 0 }
        };
        let (r, x) = if depth(self, a) >= depth(self, b) { (a, b) } else { (b, a) };
        let (nr, nx) = (*self.node(r), *self.node(x));
        let (start, step) = (Ex(nr.a), Ex(nr.b));
        if nx.kind == Ek::Rec && nx.head == nr.head {
            // Each keeps going the same way, so that the last sum fitting means that all did.
            let dir = self.same_dir(step, Ex(nx.b));
            let mut keep = Nw(fl.0 & nr.flags.0 & nx.flags.0 & Nw::NUW.0);
            if dir && fl.has(Nw::NSW) && nr.flags.has(Nw::NSW) && nx.flags.has(Nw::NSW) {
                keep |= Nw::NSW;
            }
            let (p, i) = if nr.ptr { (nr, nx) } else { (nx, nr) };
            if dir && fl.has(Nw::NW) && p.flags.has(Nw::NW) && i.flags.has(Nw::NSW) {
                keep |= Nw::NW;
            }
            let s = self.add(cx, start, Ex(nx.a), keep);
            let t = self.add(cx, step, Ex(nx.b), Nw::NONE);
            return Some(self.rec(cx, s, t, nr.head, keep));
        }
        let l = cx.an.loop_at(nr.head);
        if !self.invariant(cx, x, l) {
            return None;
        }
        let mono = self.same_dir(x, step) || self.same(x, step) || self.grows(start, step);
        let mut keep = Nw(fl.0 & nr.flags.0 & Nw::NUW.0);
        if mono && fl.has(Nw::NSW) && nr.flags.has(Nw::NSW) {
            keep |= Nw::NSW;
        }
        if mono && fl.has(Nw::NW) && nr.flags.has(if nr.ptr { Nw::NW } else { Nw::NSW }) {
            keep |= Nw::NW;
        }
        let s = self.add(cx, start, x, keep);
        Some(self.rec(cx, s, step, nr.head, keep))
    }
    /// Both ≥ 0 or both ≤ 0, as signed numbers.
    pub(crate) fn same_dir(&self, a: Ex, b: Ex) -> bool {
        let (a, b) = (self.node(a).range, self.node(b).range);
        (a.smin() >= 0 && b.smin() >= 0) || (a.smax() <= 0 && b.smax() <= 0)
    }
    /// Its distance to zero only grows.
    fn grows(&self, start: Ex, step: Ex) -> bool {
        self.is_const(start, 0) || self.same_dir(start, step)
    }
    /// Makes the canonical sum of `acc.k` and of the (coefficient, term) of `tmp[base..]`.
    fn sum(&mut self, cx: Cx, mut acc: Acc, base: usize) -> Ex {
        let nodes = &self.nodes;
        self.tmp[base..].sort_unstable_by_key(|t| (nodes[t.1.0 as usize].bare, t.1));
        let mut out = base;
        let mut recs = 0;
        for i in base..self.tmp.len() {
            let (c, t) = self.tmp[i];
            if out > base && self.same(self.tmp[out - 1].1, t) {
                let old = self.tmp[out - 1];
                let c = acc.add(old.0, c);
                let t = if old.1 == t { t } else { self.node(t).bare };
                self.tmp[out - 1] = (c, t);
            } else {
                self.tmp[out] = (c, t);
                out += 1;
            }
            if self.tmp[out - 1].0 == 0 {
                out -= 1;
            }
        }
        self.tmp.truncate(out);
        for i in base..out {
            recs += (self.kind(self.tmp[i].1) == Ek::Rec) as u32;
        }
        if out == base {
            return self.konst(cx, acc.k, acc.bits);
        }
        if out == base + 1 && acc.k == 0 && self.tmp[base].0 == 1 {
            return self.tmp.pop().unwrap().1;
        }
        if recs > 0 {
            return self.sum_with_recs(cx, acc, base);
        }
        self.finish_sum(cx, acc, base)
    }
    fn finish_sum(&mut self, cx: Cx, acc: Acc, base: usize) -> Ex {
        // Flags the ranges alone prove.
        let bits = acc.bits;
        let (mut uh, k) = (acc.k as u128, sext(acc.k, bits as u32) as i128);
        let (mut sl, mut sh, mut fl) = (k, k, acc.fl);
        for i in base..self.tmp.len() {
            let (c, t) = self.tmp[i];
            let t = self.node(t).range;
            uh = uh.saturating_add(c as u128 * t.umax() as u128);
            let c = sext(c, bits as u32) as i128;
            let (x, y) = (c * t.smin() as i128, c * t.smax() as i128);
            sl = sl.saturating_add(x.min(y));
            sh = sh.saturating_add(x.max(y));
        }
        if uh <= mask(bits) as u128 {
            fl |= Nw::NUW;
        }
        if sl >= smin_of(bits) as i128 && sh <= smax_of(bits) as i128 {
            fl |= Nw::NSW;
        }
        self.put(cx, Node { flags: fl, k: acc.k, ..Self::blank(Ek::Sum, bits) }, base)
    }
    /// Folds what does not change in the innermost loop of the terms into the start of its Rec.
    fn sum_with_recs(&mut self, cx: Cx, acc: Acc, base: usize) -> Ex {
        let end = self.tmp.len();
        let mut head = Block::NONE;
        for i in base..end {
            let n = self.node(self.tmp[i].1);
            if n.kind == Ek::Rec && (head.is_none() || cx.an.loops.depth(n.head) > cx.an.loops.depth(head)) {
                head = n.head;
            }
        }
        let l = cx.an.loop_at(head);
        // Is there anything to fold?
        let mut mine = 0;
        let mut fold = acc.k != 0;
        for i in base..end {
            let (c, t) = self.tmp[i];
            if self.kind(t) == Ek::Rec && self.node(t).head == head {
                mine += 1;
                fold |= c != 1;
            } else {
                fold |= self.invariant(cx, t, l);
            }
        }
        if !fold && mine == 1 {
            return self.finish_sum(cx, acc, base);
        }
        let none = |k| Acc { k, fl: Nw::NONE, bits: acc.bits };
        // Steps, starts with the invariants, then the rest: three lists one after the other on the scratch stack.
        let steps = self.tmp.len();
        let mut st = none(0);
        for i in base..end {
            let (c, t) = self.tmp[i];
            let n = *self.node(t);
            if n.kind == Ek::Rec && n.head == head {
                self.push_terms(&mut st, c, Ex(n.b));
            }
        }
        let step = self.sum(cx, st, steps);
        self.tmp.truncate(steps);
        let mut st = none(acc.k);
        let mut rest = base;
        for i in base..end {
            let (c, t) = self.tmp[i];
            let n = *self.node(t);
            if n.kind == Ek::Rec && n.head == head {
                self.push_terms(&mut st, c, Ex(n.a));
            } else if self.invariant(cx, t, l) {
                self.push_terms(&mut st, c, t);
            } else {
                self.tmp[rest] = (c, t);
                rest += 1;
            }
        }
        let start = self.sum(cx, st, end);
        self.tmp.truncate(rest);
        let r = self.rec(cx, start, step, head, Nw::NONE);
        if rest == base {
            return r;
        }
        let mut st = none(0);
        self.push_terms(&mut st, 1, r);
        if self.kind(r) != Ek::Rec {
            return self.sum(cx, st, base);
        }
        let nodes = &self.nodes;
        self.tmp[base..].sort_unstable_by_key(|t| (nodes[t.1.0 as usize].bare, t.1));
        self.finish_sum(cx, st, base)
    }
    pub fn add_const(&mut self, cx: Cx, a: Ex, k: i64) -> Ex {
        let k = self.konst(cx, k as u64, self.bits(a));
        self.add(cx, a, k, Nw::NONE)
    }
    pub fn sub(&mut self, cx: Cx, a: Ex, b: Ex) -> Ex {
        let (na, nb) = (*self.node(a), *self.node(b));
        let base = self.tmp.len();
        // Two addresses in one object are less than 2^63 bytes apart.
        let exact = |n: &Node| n.ptr && (n.flags.has(Nw::NW) || !matches!(n.kind, Ek::Sum | Ek::Rec));
        let near = exact(&na) && exact(&nb) && na.kind != Ek::Rec && nb.kind != Ek::Rec;
        let mut acc = Acc { k: 0, fl: if near { Nw::NW } else { Nw::NONE }, bits: na.bits };
        self.push_terms(&mut acc, 1, a);
        self.push_terms(&mut acc, u64::MAX, b);
        if near && acc.fl.has(Nw::NW) {
            let p = self.tmp[base..].iter().find(|t| self.node(t.1).ptr && t.0 == 1).map(|t| t.1);
            let q = self.tmp[base..].iter().find(|t| self.node(t.1).ptr && t.0 == u64::MAX).map(|t| t.1);
            let ptrs = self.tmp[base..].iter().filter(|t| self.node(t.1).ptr).count();
            let same = ptrs == 2 && matches!((p, q), (Some(p), Some(q)) if self.same(p, q));
            acc.fl = if same { Nw::NSW } else { Nw::NONE };
        }
        self.sum(cx, acc, base)
    }
    pub fn neg(&mut self, cx: Cx, a: Ex) -> Ex {
        self.scale(cx, a, u64::MAX, Nw::NONE)
    }
    /// -1 - a: reverses both orders.
    pub fn not(&mut self, cx: Cx, a: Ex) -> Ex {
        let m = self.konst(cx, u64::MAX, self.bits(a));
        self.sub(cx, m, a)
    }

    // ---- products ----

    /// Times a constant.
    pub fn scale(&mut self, cx: Cx, a: Ex, c: u64, fl: Nw) -> Ex {
        let n = *self.node(a);
        let c = c & mask(n.bits);
        if c == 1 {
            return a;
        }
        if c == 0 {
            return self.konst(cx, 0, n.bits);
        }
        if n.kind == Ek::Rec {
            let (start, step) = (Ex(n.a), Ex(n.b));
            let mut keep = Nw(fl.0 & n.flags.0 & Nw::NUW.0);
            if fl.has(Nw::NSW) && n.flags.has(Nw::NSW) && self.grows(start, step) {
                keep |= Nw::NSW;
            }
            let s = self.scale(cx, start, c, keep);
            let t = self.scale(cx, step, c, Nw::NONE);
            return self.rec(cx, s, t, n.head, keep);
        }
        let base = self.tmp.len();
        let mut acc = Acc { k: 0, fl: fl.without(Nw::NW), bits: n.bits };
        self.push_terms(&mut acc, c, a);
        self.sum(cx, acc, base)
    }
    pub fn mul(&mut self, cx: Cx, a: Ex, b: Ex, fl: Nw) -> Ex {
        let (na, nb) = (*self.node(a), *self.node(b));
        debug_assert_eq!(na.bits, nb.bits);
        if nb.kind == Ek::Const {
            return self.scale(cx, a, nb.k, fl);
        }
        if na.kind == Ek::Const {
            return self.scale(cx, b, na.k, fl);
        }
        // A Rec times something: into its parts.
        if na.kind == Ek::Rec || nb.kind == Ek::Rec {
            let da = if na.kind == Ek::Rec { cx.an.loops.depth(na.head) } else { 0 };
            let db = if nb.kind == Ek::Rec { cx.an.loops.depth(nb.head) } else { 0 };
            let (r, x) = if da >= db { (a, b) } else { (b, a) };
            let (nr, nx) = (*self.node(r), *self.node(x));
            if self.invariant(cx, x, cx.an.loop_at(nr.head)) {
                let mut keep = Nw(fl.0 & nr.flags.0 & Nw::NUW.0);
                if fl.has(Nw::NSW)
                    && nr.flags.has(Nw::NSW)
                    && self.node(Ex(nr.a)).range.nonneg()
                    && self.node(Ex(nr.b)).range.nonneg()
                {
                    keep |= Nw::NSW;
                }
                let s = self.mul(cx, Ex(nr.a), x, keep);
                let t = self.mul(cx, Ex(nr.b), x, Nw::NONE);
                return self.rec(cx, s, t, nr.head, keep);
            }
            if nx.kind == Ek::Rec
                && nx.head == nr.head
                && let (Some((s1, t1, h)), Some((s2, t2, _))) = (self.as_affine(r), self.as_affine(x))
                && nr.size as u32 + (nx.size as u32) < 24
            {
                // {s1,+,t1} × {s2,+,t2} = {s1 s2, +, s1 t2 + s2 t1 + t1 t2, +, 2 t1 t2}
                let n = Nw::NONE;
                let (s, x, y, z) =
                    (self.mul(cx, s1, s2, n), self.mul(cx, s1, t2, n), self.mul(cx, s2, t1, n), self.mul(cx, t1, t2, n));
                let t = self.add(cx, x, y, n);
                let t = self.add(cx, t, z, n);
                let u = self.scale(cx, z, 2, n);
                let t = self.rec(cx, t, u, h, n);
                return self.rec(cx, s, t, h, n);
            }
        }
        // Distribute small sums: (i + 1) * n is then i*n + n, which is what addresses need.
        let len = |n: &Node| if n.kind == Ek::Sum { n.b + (n.k != 0) as u32 } else { 1 };
        let (la, lb) = (len(&na), len(&nb));
        if la * lb > 1 && la * lb <= 4 || (la == 1 && lb == 1 && (na.kind == Ek::Sum || nb.kind == Ek::Sum)) {
            let (sum, x) = if na.kind == Ek::Sum { (a, b) } else { (b, a) };
            let ns = *self.node(sum);
            let mut r = self.scale(cx, x, ns.k, Nw::NONE);
            for i in ns.a..ns.a + ns.b {
                let (c, t) = self.lists[i as usize];
                let p = self.mul(cx, t, x, Nw::NONE);
                let p = self.scale(cx, p, c, Nw::NONE);
                r = self.add(cx, r, p, Nw::NONE);
            }
            return r;
        }
        let base = self.tmp.len();
        let mut fl = fl.without(Nw::NW);
        for (e, n) in [(a, na), (b, nb)] {
            if n.kind == Ek::Prod {
                fl = Nw(fl.0 & n.flags.0);
                for i in n.a..n.a + n.b {
                    self.tmp.push(self.lists[i as usize]);
                }
            } else {
                self.tmp.push((1, e));
            }
        }
        let nodes = &self.nodes;
        self.tmp[base..].sort_unstable_by_key(|t| (nodes[t.1.0 as usize].bare, t.1));
        let mut out = base;
        for i in base..self.tmp.len() {
            let (p, t) = self.tmp[i];
            if out > base && self.same(self.tmp[out - 1].1, t) {
                self.tmp[out - 1].0 += p;
                if self.tmp[out - 1].1 != t {
                    self.tmp[out - 1].1 = self.node(t).bare;
                }
            } else {
                self.tmp[out] = (p, t);
                out += 1;
            }
        }
        self.tmp.truncate(out);
        self.put(cx, Node { flags: fl, ..Self::blank(Ek::Prod, na.bits) }, base)
    }
    /// Unsigned division. A zero divisor gives anything.
    pub fn udiv(&mut self, cx: Cx, a: Ex, b: Ex) -> Ex {
        let (na, nb) = (*self.node(a), *self.node(b));
        if nb.kind == Ek::Const && nb.k != 0 {
            let d = nb.k;
            if d == 1 {
                return a;
            }
            if na.kind == Ek::Const {
                return self.konst(cx, na.k / d, na.bits);
            }
            if na.range.umax() < d {
                return self.konst(cx, 0, na.bits);
            }
            if na.kind == Ek::UDiv
                && let Some(c) = self.as_const(Ex(na.b))
            {
                return match c.checked_mul(d) {
                    Some(m) if m <= mask(na.bits) => {
                        let m = self.konst(cx, m, na.bits);
                        self.udiv(cx, Ex(na.a), m)
                    }
                    _ => self.konst(cx, 0, na.bits),
                };
            }
            // Exact values that are not negative divide term by term: d × q + r gives q + r / d.
            let signed = na.flags.has(Nw::NSW) && na.range.nonneg();
            if na.kind == Ek::Sum && (na.flags.has(Nw::NUW) || signed && (d as i64) > 0) {
                let bits = na.bits as u32;
                let sd = sext(d, bits);
                let unsigned = na.flags.has(Nw::NUW) && self.terms(a).iter().all(|t| t.0 % d == 0);
                let signed = signed && sd > 0 && self.terms(a).iter().all(|t| sext(t.0, bits) % sd == 0);
                if unsigned || signed {
                    let base = self.tmp.len();
                    for i in na.a..na.a + na.b {
                        let (c, t) = self.lists[i as usize];
                        self.tmp.push((if unsigned { c / d } else { (sext(c, bits) / sd) as u64 & mask(na.bits) }, t));
                    }
                    let k = if unsigned { na.k / d } else { sext(na.k, bits).div_euclid(sd) as u64 & mask(na.bits) };
                    return self.sum(cx, Acc { k, fl: if unsigned { Nw::NUW } else { Nw::NSW }, bits: na.bits }, base);
                }
            }
            if na.kind == Ek::Rec && na.flags.has(Nw::NUW) {
                let (s, t) = (Ex(na.a), Ex(na.b));
                if self.as_const(t).is_some_and(|t| t % d == 0) {
                    let s = self.udiv(cx, s, b);
                    let t = self.udiv(cx, t, b);
                    return self.rec(cx, s, t, na.head, Nw::NUW);
                }
            }
        }
        if na.kind == Ek::Const && na.k == 0 {
            return a;
        }
        self.mk(cx, Ek::UDiv, na.bits, Nw::NONE, a.0, b.0)
    }
    /// a mod 2^n.
    pub fn low_bits(&mut self, cx: Cx, a: Ex, n: u8) -> Ex {
        let bits = self.bits(a);
        if n >= bits || self.node(a).range.umax() <= mask(n) {
            return a;
        }
        let t = self.trunc(cx, a, n);
        self.zext(cx, t, bits)
    }
    pub fn urem(&mut self, cx: Cx, a: Ex, b: Ex) -> Ex {
        if let Some(d) = self.as_const(b) {
            if d.is_power_of_two() {
                return if d == 1 { self.konst(cx, 0, self.bits(a)) } else { self.low_bits(cx, a, d.trailing_zeros() as u8) };
            }
            if self.node(a).range.umax() < d {
                return a;
            }
        }
        let q = self.udiv(cx, a, b);
        let q = self.mul(cx, q, b, Nw::NUW);
        self.sub(cx, a, q)
    }
    /// `kind`: one of the four min/max.
    pub fn minmax(&mut self, cx: Cx, mut kind: Ek, a: Ex, b: Ex) -> Ex {
        use zeus_ir::IPred::*;
        if self.same(a, b) {
            return self.node(a).bare;
        }
        let (ra, rb) = (self.node(a).range, self.node(b).range);
        // One name for the same thing: unsigned when no sign bit is in play.
        if ra.nonneg() && rb.nonneg() {
            kind = match kind {
                Ek::SMin => Ek::UMin,
                Ek::SMax => Ek::UMax,
                k => k,
            };
        }
        let le = if matches!(kind, Ek::UMin | Ek::UMax) { Ule } else { Sle };
        let small = matches!(kind, Ek::UMin | Ek::SMin);
        if let Some(r) = Range::compare(le, ra, rb).or_else(|| self.compare_flagged(le, a, b)) {
            return if r == small { a } else { b };
        }
        // Already in the other one.
        for (x, y) in [(a, b), (b, a)] {
            let n = *self.node(x);
            if n.kind == kind && (self.same(Ex(n.a), y) || self.same(Ex(n.b), y)) {
                return x;
            }
        }
        let (a, b) = if self.node(a).bare <= self.node(b).bare { (a, b) } else { (b, a) };
        self.mk(cx, kind, self.bits(a), Nw::NONE, a.0, b.0)
    }
    /// Compares `x + c1` and `x + c2` when flags say that neither wrapped.
    pub(crate) fn compare_flagged(&self, p: zeus_ir::IPred, a: Ex, b: Ex) -> Option<bool> {
        let (na, nb) = (self.node(a), self.node(b));
        let bits = na.bits as u32;
        let split = |n: &Node| if n.kind == Ek::Sum { (n.k, n.flags) } else { (0, Nw(7)) };
        let ((ka, fa), (kb, fb)) = (split(na), split(nb));
        let need = if p.is_signed() { Nw::NSW } else { Nw::NUW };
        if matches!(p, zeus_ir::IPred::Eq | zeus_ir::IPred::Ne) || !fa.has(need) || !fb.has(need) {
            return None;
        }
        let one_a = [(1u64, a)];
        let one_b = [(1u64, b)];
        let ta = if na.kind == Ek::Sum { self.terms(a) } else { &one_a };
        let tb = if nb.kind == Ek::Sum { self.terms(b) } else { &one_b };
        if ta.len() != tb.len() || !ta.iter().zip(tb).all(|(x, y)| x.0 == y.0 && self.same(x.1, y.1)) {
            return None;
        }
        Some(p.eval(ka, kb, bits))
    }

    // ---- casts ----

    /// To another width: truncates, or extends as told.
    pub fn resize(&mut self, cx: Cx, e: Ex, bits: u8, signed: bool) -> Ex {
        match self.bits(e).cmp(&bits) {
            std::cmp::Ordering::Equal => e,
            std::cmp::Ordering::Greater => self.trunc(cx, e, bits),
            std::cmp::Ordering::Less if signed => self.sext(cx, e, bits),
            std::cmp::Ordering::Less => self.zext(cx, e, bits),
        }
    }
    pub fn trunc(&mut self, cx: Cx, e: Ex, bits: u8) -> Ex {
        self.cast(cx, Ek::Trunc, e, bits)
    }
    pub fn zext(&mut self, cx: Cx, e: Ex, bits: u8) -> Ex {
        self.cast(cx, Ek::ZExt, e, bits)
    }
    pub fn sext(&mut self, cx: Cx, e: Ex, bits: u8) -> Ex {
        self.cast(cx, Ek::SExt, e, bits)
    }
    fn cast(&mut self, cx: Cx, op: Ek, e: Ex, bits: u8) -> Ex {
        if self.bits(e) == bits {
            return e;
        }
        if let Some(k) = self.as_const(e) {
            let from = self.bits(e) as u32;
            return self.konst(cx, if op == Ek::SExt { sext(k, from) as u64 } else { k }, bits);
        }
        if let Some(&r) = self.casts.get(&(op, bits, e)) {
            return r;
        }
        let (r, sure) = match op {
            Ek::Trunc => (self.do_trunc(cx, e, bits), true),
            _ => self.extend(cx, op, e, bits),
        };
        if sure {
            self.casts.insert((op, bits, e), r);
        }
        r
    }
    fn do_trunc(&mut self, cx: Cx, e: Ex, bits: u8) -> Ex {
        let n = *self.node(e);
        match n.kind {
            Ek::Trunc => self.trunc(cx, Ex(n.a), bits),
            Ek::ZExt | Ek::SExt => {
                if self.bits(Ex(n.a)) >= bits {
                    self.trunc(cx, Ex(n.a), bits)
                } else {
                    self.cast(cx, n.kind, Ex(n.a), bits)
                }
            }
            Ek::Sum => {
                let base = self.tmp.len();
                let mut acc = Acc { k: n.k & mask(bits), fl: Nw::NONE, bits };
                for i in n.a..n.a + n.b {
                    let (c, t) = self.lists[i as usize];
                    let t = self.trunc(cx, t, bits);
                    self.push_terms(&mut acc, c & mask(bits), t);
                }
                self.sum(cx, acc, base)
            }
            Ek::Rec => {
                let (s, t) = (self.trunc(cx, Ex(n.a), bits), self.trunc(cx, Ex(n.b), bits));
                self.rec(cx, s, t, n.head, Nw::NONE)
            }
            Ek::Prod => {
                let mut r = self.konst(cx, 1, bits);
                for i in n.a..n.a + n.b {
                    let (p, t) = self.lists[i as usize];
                    if p > 8 {
                        return self.mk(cx, Ek::Trunc, bits, Nw::NONE, e.0, 0);
                    }
                    let t = self.trunc(cx, t, bits);
                    for _ in 0..p {
                        r = self.mul(cx, r, t, Nw::NONE);
                    }
                }
                r
            }
            _ => self.mk(cx, Ek::Trunc, bits, Nw::NONE, e.0, 0),
        }
    }
    /// The second result tells whether this is the best that can be said (false while a trip count is being computed).
    fn extend(&mut self, cx: Cx, op: Ek, e: Ex, bits: u8) -> (Ex, bool) {
        let signed = op == Ek::SExt;
        let mut n = *self.node(e);
        let mut sure = true;
        if n.kind == Ek::Rec && !n.flags.has(if signed { Nw::NSW } else { Nw::NUW }) {
            let (fl, s) = self.prove_flags(cx, e);
            n.flags |= fl;
            sure = s;
        }
        // Not negative: both extensions are the same one, called ZExt.
        let nonneg = n.range.nonneg();
        let (nsw, nuw) = (n.flags.has(Nw::NSW), n.flags.has(Nw::NUW));
        let go_signed = nsw && (signed || nonneg);
        let go_unsigned = nuw && (!signed || nonneg);
        let both = Nw::NUW | Nw::NSW;
        let r = match n.kind {
            Ek::ZExt => self.zext(cx, Ex(n.a), bits),
            Ek::SExt if signed => self.sext(cx, Ex(n.a), bits),
            Ek::Sum if go_signed || go_unsigned => {
                // Prefer the reading that keeps small coefficients.
                let s = go_signed;
                let ext = if s { Ek::SExt } else { Ek::ZExt };
                let w = |c: u64| if s { sext(c, n.bits as u32) as u64 & mask(bits) } else { c };
                let base = self.tmp.len();
                let mut acc = Acc { k: w(n.k), fl: if s { Nw::NSW } else { both }, bits };
                for i in n.a..n.a + n.b {
                    let (c, t) = self.lists[i as usize];
                    let t = self.cast(cx, ext, t, bits);
                    self.push_terms(&mut acc, w(c), t);
                }
                self.sum(cx, acc, base)
            }
            Ek::Rec if go_signed || go_unsigned => {
                let ext = if go_signed { Ek::SExt } else { Ek::ZExt };
                let (s, t) = (self.cast(cx, ext, Ex(n.a), bits), self.cast(cx, ext, Ex(n.b), bits));
                self.rec(cx, s, t, n.head, if go_signed { Nw::NSW } else { both })
            }
            Ek::Prod if go_signed || go_unsigned => {
                let ext = if go_signed { Ek::SExt } else { Ek::ZExt };
                let mut r = self.konst(cx, 1, bits);
                for i in n.a..n.a + n.b {
                    let (p, t) = self.lists[i as usize];
                    let t = self.cast(cx, ext, t, bits);
                    for _ in 0..p {
                        r = self.mul(cx, r, t, if go_signed { Nw::NSW } else { both });
                    }
                }
                r
            }
            Ek::Trunc if (!signed || nonneg) && self.node(Ex(n.a)).range.umax() <= mask(n.bits) => {
                self.resize(cx, Ex(n.a), bits, false)
            }
            Ek::Trunc if signed && {
                let r = self.node(Ex(n.a)).range;
                r.smin() >= smin_of(n.bits) && r.smax() <= smax_of(n.bits)
            } =>
            {
                self.resize(cx, Ex(n.a), bits, true)
            }
            Ek::UDiv if !signed || nonneg => {
                let (x, y) = (self.zext(cx, Ex(n.a), bits), self.zext(cx, Ex(n.b), bits));
                self.udiv(cx, x, y)
            }
            Ek::UMin | Ek::UMax if !signed || nonneg => {
                let (x, y) = (self.zext(cx, Ex(n.a), bits), self.zext(cx, Ex(n.b), bits));
                self.minmax(cx, n.kind, x, y)
            }
            Ek::SMin | Ek::SMax if signed || nonneg => {
                let (x, y) = (self.sext(cx, Ex(n.a), bits), self.sext(cx, Ex(n.b), bits));
                self.minmax(cx, n.kind, x, y)
            }
            _ => self.mk(cx, if signed && !nonneg { Ek::SExt } else { Ek::ZExt }, bits, Nw::NONE, e.0, 0),
        };
        (r, sure)
    }

    // ---- recurrences ----

    /// `{start, +, step}<head>`. The start must be invariant in that loop.
    pub fn rec(&mut self, cx: Cx, start: Ex, step: Ex, head: Block, mut fl: Nw) -> Ex {
        if self.is_const(step, 0) {
            return start;
        }
        let (s, t) = (self.node(start), self.node(step));
        let ptr = s.ptr;
        let bits = s.bits;
        // The flags mean nothing for a step that changes: only its own Rec could tell.
        if fl.has(Nw::NSW) && !ptr && s.range.nonneg() && t.range.nonneg() || fl.has(Nw::NW) && t.range.nonneg() {
            fl |= Nw::NUW;
        }
        if ptr {
            fl = fl.without(Nw::NSW);
        }
        let base = self.tmp.len();
        self.put(cx, Node { flags: fl, a: start.0, b: step.0, head, ..Self::blank(Ek::Rec, bits) }, base)
    }

    // ---- where things are available ----

    /// Does it keep its value during loop `l`?
    pub fn invariant(&self, cx: Cx, e: Ex, l: u32) -> bool {
        let n = self.node(e);
        if n.def.is_none() {
            return true;
        }
        if n.def != MIXED {
            if cx.an.loops.contains(l, n.def) {
                return false;
            }
            if cx.an.dom.dominates(n.def, cx.an.header(l)) {
                return true;
            }
        }
        match n.kind {
            Ek::Const | Ek::Sym => true,
            Ek::Unknown => !cx.an.defined_in(cx.f, Val(n.a), l),
            Ek::Sum | Ek::Prod => self.terms(e).iter().all(|t| self.invariant(cx, t.1, l)),
            Ek::Trunc | Ek::ZExt | Ek::SExt => self.invariant(cx, Ex(n.a), l),
            Ek::Rec if cx.an.loops.contains(l, n.head) => false,
            _ => self.invariant(cx, Ex(n.a), l) && self.invariant(cx, Ex(n.b), l),
        }
    }
    /// Calls `f` with every node of an expression; it stops going down where `f` returns false.
    pub fn walk(&self, e: Ex, f: &mut dyn FnMut(Ex, &Node) -> bool) {
        let n = self.node(e);
        if !f(e, n) {
            return;
        }
        match n.kind {
            Ek::Const | Ek::Sym | Ek::Unknown => {}
            Ek::Sum | Ek::Prod => {
                for t in self.terms(e) {
                    self.walk(t.1, f);
                }
            }
            Ek::Trunc | Ek::ZExt | Ek::SExt => self.walk(Ex(n.a), f),
            _ => {
                self.walk(Ex(n.a), f);
                self.walk(Ex(n.b), f);
            }
        }
    }
    /// Readable form, for tests and debugging.
    pub fn show(&self, e: Ex) -> String {
        let n = self.node(e);
        let fl = |n: &Node| {
            let mut s = String::new();
            for (f, t) in [(Nw::NUW, "<nuw>"), (Nw::NSW, "<nsw>"), (Nw::NW, "<nw>")] {
                if n.flags.has(f) {
                    s += t;
                }
            }
            s
        };
        let two = |name: &str| format!("{name}({}, {})", self.show(Ex(n.a)), self.show(Ex(n.b)));
        match n.kind {
            Ek::Const => format!("{}", sext(n.k, n.bits as u32)),
            Ek::Unknown => format!("v{}", n.a),
            Ek::Sym => format!("@{}", n.a),
            Ek::Sum => {
                let mut p: Vec<String> = Vec::new();
                if n.k != 0 {
                    p.push(format!("{}", sext(n.k, n.bits as u32)));
                }
                for &(c, t) in self.terms(e) {
                    let c = sext(c, n.bits as u32);
                    p.push(if c == 1 { self.show(t) } else { format!("{c}*{}", self.show(t)) });
                }
                format!("({}){}", p.join(" + "), fl(n))
            }
            Ek::Prod => {
                let p: Vec<String> = self
                    .terms(e)
                    .iter()
                    .map(|&(p, t)| if p == 1 { self.show(t) } else { format!("{}^{p}", self.show(t)) })
                    .collect();
                format!("({}){}", p.join(" * "), fl(n))
            }
            Ek::UDiv => format!("({} /u {})", self.show(Ex(n.a)), self.show(Ex(n.b))),
            Ek::UMin => two("umin"),
            Ek::UMax => two("umax"),
            Ek::SMin => two("smin"),
            Ek::SMax => two("smax"),
            Ek::Trunc => format!("trunc({}, {})", self.show(Ex(n.a)), n.bits),
            Ek::ZExt => format!("zext({}, {})", self.show(Ex(n.a)), n.bits),
            Ek::SExt => format!("sext({}, {})", self.show(Ex(n.a)), n.bits),
            Ek::Rec => format!("{{{},+,{}}}<b{}>{}", self.show(Ex(n.a)), self.show(Ex(n.b)), n.head.0, fl(n)),
        }
    }
}

/// The later of two blocks on one path of the dominator tree.
fn later(cx: Cx, a: Block, b: Block) -> Block {
    if a.is_none() || a == b {
        return b;
    }
    if b.is_none() {
        return a;
    }
    if a == MIXED || b == MIXED {
        return MIXED;
    }
    if cx.an.dom.dominates(a, b) {
        b
    } else if cx.an.dom.dominates(b, a) {
        a
    } else {
        MIXED
    }
}

/// The min or max an intrinsic or a select computes.
pub(crate) fn minmax_of(i: zeus_ir::Intrinsic) -> Option<Ek> {
    use zeus_ir::Intrinsic as I;
    Some(match i {
        I::UMin => Ek::UMin,
        I::UMax => Ek::UMax,
        I::SMin => Ek::SMin,
        I::SMax => Ek::SMax,
        _ => return None,
    })
}
