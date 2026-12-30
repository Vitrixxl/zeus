//! Alias analysis: what every pointer is made of, which local objects escape and where, what an instruction can touch.
//!
//! One linear pass fills a table; every query is then constant-time.
use zeus_ir::*;

const NONE: u32 = u32::MAX;
/// In `root` and `base`: a global symbol instead of a value.
const GLOBAL: u32 = 1 << 31;

/// A pointer: `base + idx * scale + off`, inside the object `root`.
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
pub struct Addr {
    /// The object it points into: an alloca, a parameter, a call, a global (with a tag), or any value of unknown origin.
    pub root: u32,
    pub base: u32,
    /// `u32::MAX` when there is none.
    pub idx: u32,
    pub scale: u32,
    pub off: i64,
}

/// The bytes an access may touch, counted from its base: first and end. None when the index may be anything.
fn reach(ctx: &Ctx, f: &Func, l: &Loc) -> Option<(i128, i128)> {
    let a = &l.addr;
    let (mut lo, mut hi) = (a.off as i128, a.off as i128 + l.size as i128);
    if a.idx != NONE {
        let i = Val(a.idx);
        if f.ty(i) != Ty::I64 {
            return None;
        }
        let k = crate::bits::known_to(ctx, f, i, 3);
        lo += k.slo as i128 * a.scale as i128;
        hi += k.shi as i128 * a.scale as i128;
    }
    // (Far from where addresses wrap.)
    const FAR: i128 = 1 << 62;
    (lo > -FAR && hi < FAR).then_some((lo, hi))
}

impl Addr {
    const UNSET: Addr = Addr { root: NONE, base: NONE, idx: NONE, scale: 0, off: 0 };
    fn own(v: Val) -> Addr {
        Addr { root: v.0, base: v.0, ..Addr::UNSET }
    }
    /// The global symbol it points into.
    pub fn global(&self) -> Option<Sym> {
        (self.root != NONE && self.root & GLOBAL != 0).then_some(Sym(self.root & !GLOBAL))
    }
}

pub const UNKNOWN: u64 = u64::MAX;

/// Some bytes of memory an instruction accesses.
#[derive(Copy, Clone, Debug)]
pub struct Loc {
    pub addr: Addr,
    /// `UNKNOWN` when it is not known.
    pub size: u64,
    /// 0 or 1 + an index in [`Func::alias`].
    pub tag: u32,
    /// The instruction that accesses it.
    pub at: Val,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Rel {
    No,
    May,
    /// They overlap, the second one starting that many bytes after the first one.
    At(i64),
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct ModRef {
    pub reads: bool,
    pub writes: bool,
}

impl ModRef {
    pub const NONE: ModRef = ModRef { reads: false, writes: false };
    pub const READ: ModRef = ModRef { reads: true, writes: false };
    pub const WRITE: ModRef = ModRef { reads: false, writes: true };
    pub const BOTH: ModRef = ModRef { reads: true, writes: true };
    pub fn any(self) -> bool {
        self.reads || self.writes
    }
    fn with(self, o: ModRef) -> ModRef {
        ModRef { reads: self.reads || o.reads, writes: self.writes || o.writes }
    }
}

/// What is known of a call: its own attributes and those of the function it names.
#[inline]
pub fn call_attrs(ctx: &Ctx, f: &Func, v: Val) -> FnAttr {
    let own = f.inst(v).call_attrs();
    match f.callee_sym(v).and_then(|s| ctx.syms.get(s.0 as usize)) {
        Some(Symbol { kind: SymKind::Func { attrs, .. }, .. }) => FnAttr(own.0 | attrs.0),
        _ => own,
    }
}
/// What is known of argument `i` of a call.
#[inline]
pub fn arg_attrs(ctx: &Ctx, f: &Func, v: Val, i: usize) -> ParamAttr {
    let own = ctx.get_sig(SigId(f.inst(v).c)).attr(i).attrs;
    match f.callee_sym(v).and_then(|s| ctx.syms.get(s.0 as usize)) {
        Some(Symbol { kind: SymKind::Func { sig, .. }, .. }) => own | ctx.get_sig(*sig).attr(i).attrs,
        _ => own,
    }
}
pub fn ret_attrs(ctx: &Ctx, f: &Func, v: Val) -> ParamAttr {
    ret_attrs_of(ctx, f, f.inst(v)).attrs
}
/// What is known of the result of a Call or Invoke.
pub fn ret_attrs_of(ctx: &Ctx, f: &Func, i: &Inst) -> Param {
    let own = ctx.get_sig(SigId(i.c)).ret_attr;
    let callee = f.inst(Val(f.extra[i.a as usize]));
    if callee.op == Op::SymAddr
        && let Some(Symbol { kind: SymKind::Func { sig, .. }, .. }) = ctx.syms.get(callee.a as usize)
    {
        let o = ctx.get_sig(*sig).ret_attr;
        return Param { attrs: own.attrs | o.attrs, align: own.align.max(o.align), size: own.size.max(o.size) };
    }
    own
}

#[derive(Default)]
pub struct Alias {
    addr: Vec<Addr>,
    /// Position of each instruction in reverse postorder.
    ord: Vec<u32>,
    /// By root value: position of the first instruction after which something else may point to it.
    captured: Vec<u32>,
    /// By block: last position that can run before this block, when it is in a cycle. 0 otherwise.
    back: Vec<u32>,
    phis: Vec<Val>,
    /// By symbol: a library function that never calls back into this module. Empty when nobody told.
    pub quiet: Vec<bool>,
}

impl Alias {
    pub fn new(ctx: &Ctx, f: &Func, cfg: &Cfg) -> Alias {
        let mut a = Alias::default();
        a.compute(ctx, f, cfg);
        a
    }

    pub fn compute(&mut self, ctx: &Ctx, f: &Func, cfg: &Cfg) {
        let n = f.insts.len();
        self.addr.clear();
        self.addr.resize(n, Addr::UNSET);
        self.ord.clear();
        self.ord.resize(n, 0);
        self.captured.clear();
        self.captured.resize(n, NONE);
        self.back.clear();
        self.back.resize(f.blocks.len(), 0);
        self.phis.clear();
        // Addresses, phis of loops being assumed to stay in the object they start in.
        let mut at = 2;
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                self.ord[v.ix()] = at;
                // Room for what gets inserted in between.
                at += 2;
                if f.ty(v).is_ptr() {
                    self.addr[v.ix()] = self.describe(ctx, f, v, true);
                    if f.op(v) == Op::Phi {
                        self.phis.push(v);
                    }
                }
                v = f.next(v);
            }
        }
        // Check the assumption; when it fails somewhere, start again without it there.
        let phis = std::mem::take(&mut self.phis);
        for round in 0.. {
            let mut bad = false;
            for &p in &phis {
                let root = self.addr[p.ix()].root;
                if root != p.0 && (round > 3 || f.phi_pairs(p).any(|(o, _)| !self.compatible(f, o, root, p))) {
                    self.addr[p.ix()] = Addr::own(p);
                    bad = true;
                }
            }
            if !bad || phis.is_empty() {
                break;
            }
            for &b in &cfg.rpo {
                let mut v = f.first(b);
                while v.is_some() {
                    if f.ty(v).is_ptr() && !(f.op(v) == Op::Phi && self.addr[v.ix()].root == v.0) {
                        self.addr[v.ix()] = self.describe(ctx, f, v, true);
                    }
                    v = f.next(v);
                }
            }
        }
        self.phis = phis;
        self.cycles(f, cfg);
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                self.captures(ctx, f, v, self.ord[v.ix()]);
                v = f.next(v);
            }
        }
    }

    /// For each block, the last position from which it can be reached again.
    fn cycles(&mut self, f: &Func, cfg: &Cfg) {
        let (mut start, mut end) = (0, None::<usize>);
        for (i, &b) in cfg.rpo.iter().enumerate() {
            let last = cfg.preds(b).iter().map(|p| cfg.order[p.ix()] as usize).filter(|&p| p >= i).max();
            if end.is_none_or(|e| i > e) {
                start = i;
                end = None;
            }
            let Some(e) = end.max(last) else { continue };
            end = Some(e);
            if i == e {
                let p = self.ord[f.term(b).ix()];
                for b in &cfg.rpo[start..=i] {
                    self.back[b.ix()] = p;
                }
            }
        }
    }

    fn compatible(&self, f: &Func, o: Val, root: u32, phi: Val) -> bool {
        o == phi || matches!(f.op(o), Op::Undef | Op::Poison) || self.of(f, o).root == root
    }

    /// The parts of a pointer. Usable for values made after [`Alias::compute`] too.
    #[inline]
    pub fn of(&self, f: &Func, v: Val) -> Addr {
        match self.addr.get(v.ix()) {
            Some(a) if a.root != NONE => *a,
            _ => {
                let i = f.inst(v);
                match i.op {
                    Op::SymAddr => {
                        let s = i.a | GLOBAL;
                        Addr { root: s, base: s, off: i.sym_off(), ..Addr::UNSET }
                    }
                    Op::Gep => self.gep(f, v),
                    _ => Addr::own(v),
                }
            }
        }
    }

    fn gep(&self, f: &Func, v: Val) -> Addr {
        let i = f.inst(v);
        let b = self.of(f, i.va());
        let d = i.disp() as i64;
        if i.vb().is_none() {
            return Addr { off: b.off.wrapping_add(d), ..b };
        }
        if let Some(k) = f.as_sconst(i.vb()) {
            return Addr { off: b.off.wrapping_add(d).wrapping_add(k.wrapping_mul(i.sub as i64)), ..b };
        }
        if b.idx == NONE {
            Addr { idx: i.b, scale: i.sub as u32, off: b.off.wrapping_add(d), ..b }
        } else {
            Addr { root: b.root, base: i.a, idx: i.b, scale: i.sub as u32, off: d }
        }
    }

    fn describe(&self, ctx: &Ctx, f: &Func, v: Val, optimist: bool) -> Addr {
        let i = f.inst(v);
        let inside = |o: Val| Addr { root: self.of(f, o).root, ..Addr::own(v) };
        match i.op {
            Op::Gep => self.gep(f, v),
            Op::Freeze => self.of(f, i.va()),
            Op::Select => {
                let (a, b) = (self.of(f, i.vb()), self.of(f, i.vc()));
                if a.root == b.root { inside(i.vb()) } else { Addr::own(v) }
            }
            Op::Phi => {
                let mut root = NONE;
                for (o, _) in f.phi_pairs(v) {
                    // Not reached yet: around a loop.
                    let known = !matches!(f.op(o), Op::Undef | Op::Poison) && o != v;
                    if !known || self.addr.get(o.ix()).is_none_or(|a| a.root == NONE) && !f.op(o).is_global() {
                        continue;
                    }
                    let r = self.of(f, o).root;
                    if root == NONE {
                        root = r;
                    } else if root != r {
                        return Addr::own(v);
                    }
                }
                if root == NONE || !optimist { Addr::own(v) } else { Addr { root, ..Addr::own(v) } }
            }
            Op::Call | Op::Invoke => {
                let n = f.args(v).len();
                match (0..n).find(|&k| arg_attrs(ctx, f, v, k).has(ParamAttr::RETURNED)) {
                    Some(k) if f.ty(f.args(v)[k]).is_ptr() => self.of(f, f.args(v)[k]),
                    _ => Addr::own(v),
                }
            }
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::LaunderInvariant | Intrinsic::StripInvariant | Intrinsic::PtrMask => inside(f.args(v)[0]),
                Intrinsic::ThreadLocalAddress => self.of(f, f.args(v)[0]),
                _ => Addr::own(v),
            },
            _ => Addr::own(v),
        }
    }

    /// Records a value made after [`Alias::compute`], put right before (or in place of) `at`.
    pub fn add(&mut self, ctx: &Ctx, f: &Func, v: Val, at: Val) {
        if self.addr.len() <= v.ix() {
            let n = f.insts.len();
            self.addr.resize(n, Addr::UNSET);
            self.ord.resize(n, 0);
            self.captured.resize(n, NONE);
        }
        let ord = self.ord.get(at.ix()).copied().unwrap_or(0);
        self.ord[v.ix()] = if v == at { ord } else { ord.saturating_sub(1) };
        if f.ty(v).is_ptr() && !f.op(v).is_global() {
            self.addr[v.ix()] = self.describe(ctx, f, v, false);
        }
        // Several new instructions share a position: escape a bit before.
        self.captures(ctx, f, v, ord.saturating_sub(2));
    }

    /// Describes a pointer again, after its operands changed.
    #[inline]
    pub fn refresh(&mut self, ctx: &Ctx, f: &Func, v: Val) {
        self.addr[v.ix()] = self.describe(ctx, f, v, false);
    }
    /// `old` is `new` from now on: accesses through it that are not rewritten yet are accesses through `new`.
    pub fn renamed(&mut self, f: &Func, old: Val, new: Val) {
        let a = self.of(f, new);
        if let Some(x) = self.addr.get_mut(old.ix()) {
            *x = a;
        }
    }
    /// The object a phi points into is now known by another name.
    pub fn set_root(&mut self, v: Val, root: u32) {
        self.addr[v.ix()].root = root;
    }

    /// Marks what instruction `v` lets escape.
    fn captures(&mut self, ctx: &Ctx, f: &Func, v: Val, at: u32) {
        let i = *f.inst(v);
        use Op::*;
        match i.op {
            // Comparing addresses gives no access to what they point to.
            Load | ICmp | Gep | MemCpy | MemMove | MemSet | Freeze | Ret | Fence | Alloca | VaArg => {}
            Store => self.capture(f, i.va(), at),
            CmpXchg => {
                self.capture(f, i.vb(), at);
                self.capture(f, i.vc(), at);
            }
            AtomicRmw => self.capture(f, i.vb(), at),
            Phi | Select => {
                if i.ty.is_ptr() {
                    let root = self.addr[v.ix()].root;
                    if root == v.0 {
                        f.each_operand(v, |o| self.capture(f, o, at));
                    }
                } else if i.ty.is_vec() || i.ty.is_agg() {
                    f.each_operand(v, |o| self.capture(f, o, at));
                }
            }
            Call | Invoke => {
                for k in 0..i.b as usize {
                    let o = f.args(v)[k];
                    if f.ty(o).is_ptr() && !arg_attrs(ctx, f, v, k).any(ParamAttr::NOCAPTURE | ParamAttr::BYVAL) {
                        self.capture(f, o, at);
                    }
                }
            }
            Intrin => match Intrinsic::from(i.sub) {
                n if n.is_pure() && !matches!(n, Intrinsic::Expect) => {}
                Intrinsic::MaskedLoad
                | Intrinsic::LifetimeStart
                | Intrinsic::LifetimeEnd
                | Intrinsic::Prefetch
                | Intrinsic::VaStart
                | Intrinsic::VaEnd
                | Intrinsic::VaCopy
                | Intrinsic::Assume => {}
                Intrinsic::MaskedStore => self.capture(f, f.args(v)[0], at),
                _ => f.each_operand(v, |o| self.capture(f, o, at)),
            },
            _ => f.each_operand(v, |o| self.capture(f, o, at)),
        }
    }

    fn capture(&mut self, f: &Func, o: Val, at: u32) {
        let t = f.ty(o);
        if t.is_ptr() {
            let r = self.of(f, o).root;
            // Constants made since have no entry, and need none.
            if r & GLOBAL == 0
                && let Some(c) = self.captured.get_mut(r as usize)
            {
                *c = at.min(*c);
            }
        } else if f.op(o) == Op::AggConst {
            f.each_operand(o, |p| self.capture(f, p, at));
        }
    }

    /// Could something not based on it point to the object `root` when `at` runs?
    #[inline]
    pub fn captured_before(&self, f: &Func, root: u32, at: Val) -> bool {
        let Some(&c) = self.captured.get(root as usize) else { return true };
        // An instruction made since has no place in that order: maybe.
        let (Some(&ord), Some(&back)) = (self.ord.get(at.ix()), self.back.get(f.block_of(at).ix())) else { return c != NONE };
        c != NONE && (c < ord || c <= back)
    }
    /// Does it ever escape, other than by being returned?
    pub fn is_captured(&self, root: u32) -> bool {
        self.captured.get(root as usize).is_none_or(|&c| c != NONE)
    }

    /// Made in this function (or given to it alone): nothing else points there unless it was captured.
    pub fn is_local(&self, ctx: &Ctx, f: &Func, root: u32) -> bool {
        root & GLOBAL == 0 && self.is_object(ctx, f, root)
    }
    /// An object of its own: distinct from any other object.
    pub fn is_object(&self, ctx: &Ctx, f: &Func, root: u32) -> bool {
        if root & GLOBAL != 0 {
            return !matches!(ctx.syms.get((root & !GLOBAL) as usize).map(|s| s.kind), Some(SymKind::Alias { .. }));
        }
        let v = Val(root);
        match f.op(v) {
            Op::Alloca => true,
            Op::Param => ctx.get_sig(f.sig).attr(root as usize).attrs.any(ParamAttr::NOALIAS | ParamAttr::BYVAL),
            Op::Call | Op::Invoke => is_alloc(ctx, f, v),
            _ => false,
        }
    }

    /// Size of an object, when it is known.
    pub fn object_size(&self, ctx: &Ctx, f: &Func, root: u32) -> Option<u64> {
        if root & GLOBAL != 0 {
            let s = ctx.syms.get((root & !GLOBAL) as usize)?;
            return match s.kind {
                SymKind::Data { size, init, .. } if init != Init::Extern && !s.linkage.is_interposable() => Some(size),
                _ => None,
            };
        }
        let i = f.inst(Val(root));
        match i.op {
            Op::Alloca if !i.flags.has(Fl::DYNAMIC) => Some(i.a as u64),
            Op::Param => {
                let a = ctx.get_sig(f.sig).attr(root as usize);
                a.attrs.has(ParamAttr::BYVAL).then_some(a.size as u64)
            }
            _ => None,
        }
    }

    /// What a load or a store accesses.
    #[inline]
    pub fn loc(&self, f: &Func, v: Val) -> Loc {
        let i = f.inst(v);
        let (p, t) = if i.op == Op::Store { (i.vb(), f.ty(i.va())) } else { (i.va(), i.ty) };
        // Without a type: a value removed since, whose uses were not rewritten yet.
        let size = if t.is_void() { UNKNOWN } else { t.store_bytes() as u64 };
        Loc { addr: self.of(f, p), size, tag: i.c, at: v }
    }
    /// `size` bytes at `p`, accessed by instruction `at`.
    pub fn at(&self, f: &Func, p: Val, size: u64, at: Val) -> Loc {
        Loc { addr: self.of(f, p), size, tag: 0, at }
    }

    /// Do two accesses overlap? `exact`: the same value names the same address in both (false when they may belong to
    /// different iterations of a loop).
    pub fn relate(&self, ctx: &Ctx, f: &Func, x: &Loc, y: &Loc, exact: bool) -> Rel {
        let (a, b) = (&x.addr, &y.addr);
        if a.root != b.root {
            if self.apart(ctx, f, (a.root, x.at), (b.root, y.at)) {
                return Rel::No;
            }
            // An access that does not fit in an object is not in it, nor is a field with more bytes before it.
            let small = |o: u32, l: &Loc| l.size != UNKNOWN && self.object_size(ctx, f, o).is_some_and(|s| s < l.size || s < l.size + self.before(f, l));
            if small(a.root, y) || small(b.root, x) {
                return Rel::No;
            }
        } else if a.base == b.base
            && a.idx == b.idx
            && a.scale == b.scale
            && (exact || a.idx == NONE && (a.root == a.base) && self.is_fixed(f, a.root))
        {
            let d = b.off.wrapping_sub(a.off);
            if d >= 0 && x.size != UNKNOWN && d as u64 >= x.size || d < 0 && y.size != UNKNOWN && d.unsigned_abs() >= y.size {
                return Rel::No;
            }
            return Rel::At(d);
        } else if a.base == b.base && x.size != UNKNOWN && y.size != UNKNOWN && (exact || self.is_fixed(f, a.base)) {
            // Fields of elements of the same array: the distance is known modulo the element size.
            let g = |s: u32, i: u32| if i == NONE { 0 } else { s };
            let m = gcd(g(a.scale, a.idx), g(b.scale, b.idx)) as i64;
            // A power of two divides 2^64: wrapping changes nothing.
            let m = if m > 0 { m & -m } else { 0 };
            if m > 0 {
                let d = b.off.wrapping_sub(a.off).rem_euclid(m) as u64;
                if d >= x.size && m as u64 - d >= y.size {
                    return Rel::No;
                }
            }
            // `s.n` and `s.items[i]`, i an unsigned number of 32 bits: the items are past n, whatever i is.
            if a.idx != b.idx
                && let (Some(p), Some(q)) = (reach(ctx, f, x), reach(ctx, f, y))
                && (p.1 <= q.0 || q.1 <= p.0)
            {
                return Rel::No;
            }
        }
        if !tags_overlap(ctx, f, x.tag, y.tag) {
            return Rel::No;
        }
        Rel::May
    }

    /// How many bytes of its object come before what a load or a store accesses, at least: from a pointer that is inside of it too.
    fn before(&self, f: &Func, l: &Loc) -> u64 {
        let i = f.inst(l.at);
        let mut p = match i.op {
            Op::Load => i.va(),
            Op::Store => i.vb(),
            _ => return 0,
        };
        let (mut from, mut most) = (0i64, 0i64);
        for _ in 0..8 {
            let g = f.inst(p);
            if g.op != Op::Gep || !g.flags.has(Fl::INBOUNDS) {
                break;
            }
            let index = if g.vb().is_none() { Some(0) } else { f.as_sconst(g.vb()).and_then(|k| k.checked_mul(g.sub as i64)) };
            from = from.saturating_add(g.disp() as i64).saturating_add(index.unwrap_or(0));
            most = most.max(from);
            // Past the index, still in the object.
            if index.is_none() {
                break;
            }
            p = g.va();
        }
        most as u64
    }

    /// Named by the same value during the whole run of the function.
    fn is_fixed(&self, f: &Func, base: u32) -> bool {
        base & GLOBAL != 0 || {
            let i = f.inst(Val(base));
            i.op == Op::Param || i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC)
        }
    }

    /// Two different roots, each with the instruction that uses it, that cannot be in the same object.
    fn apart(&self, ctx: &Ctx, f: &Func, (a, at_a): (u32, Val), (b, at_b): (u32, Val)) -> bool {
        // A pointer replaced since, whose uses were not rewritten yet: it is another name for something.
        let gone = |r: u32| r & GLOBAL == 0 && f.op(Val(r)) == Op::Nop;
        if gone(a) || gone(b) {
            return false;
        }
        let (oa, ob) = (self.is_object(ctx, f, a), self.is_object(ctx, f, b));
        if oa && ob {
            return true;
        }
        if closed(ctx, a) && from_outside(f, b) || closed(ctx, b) && from_outside(f, a) {
            return true;
        }
        let null = |r: u32| r & GLOBAL == 0 && {
            let i = f.inst(Val(r));
            matches!(i.op, Op::Undef | Op::Poison) || i.op == Op::IConst && i.imm() == 0
        };
        if null(a) || null(b) {
            return true;
        }
        // A local object and something else.
        let hidden = |o: u32, other: u32, at: Val| {
            if o & GLOBAL != 0 {
                return false;
            }
            let made_here = f.op(Val(o)) != Op::Param;
            // What the caller gave existed before.
            if made_here && (other & GLOBAL != 0 || f.op(Val(other)) == Op::Param) {
                return true;
            }
            // Any other pointer comes from a capture: a phi or a select that mixes objects counts as one.
            !self.captured_before(f, o, at)
        };
        oa && hidden(a, b, at_b) || ob && hidden(b, a, at_a)
    }

    /// Can `v` read or write the bytes of `l`? `l` is accessed after `v`.
    pub fn mod_ref(&self, ctx: &Ctx, f: &Func, v: Val, l: &Loc, exact: bool) -> ModRef {
        let i = f.inst(v);
        use Op::*;
        match i.op {
            Load | Store => {
                let own = if self.relate(ctx, f, &self.loc(f, v), l, exact) == Rel::No {
                    ModRef::NONE
                } else if i.op == Load {
                    ModRef::READ
                } else {
                    ModRef::WRITE
                };
                self.ordered(ctx, f, v, l, own)
            }
            MemCpy | MemMove | MemSet => {
                let n = f.as_iconst(i.vc()).unwrap_or(UNKNOWN);
                let to = self.at(f, i.va(), n, v);
                let writes = self.relate(ctx, f, &to, l, exact) != Rel::No;
                let reads =
                    i.op != MemSet && self.relate(ctx, f, &self.at(f, i.vb(), n, v), l, exact) != Rel::No;
                ModRef { reads, writes }
            }
            Fence => self.if_visible(ctx, f, l, v),
            CmpXchg | AtomicRmw => {
                let n = f.ty(i.vb()).store_bytes() as u64;
                let hit = self.relate(ctx, f, &self.at(f, i.va(), n, v), l, exact) != Rel::No;
                self.ordered(ctx, f, v, l, if hit { ModRef::BOTH } else { ModRef::NONE })
            }
            Call | Invoke => self.call(ctx, f, v, l, exact),
            Asm => {
                if i.call_attrs().has(FnAttr::READNONE) { ModRef::NONE } else { self.args_or_visible(ctx, f, v, l) }
            }
            Intrin => match Intrinsic::from(i.sub) {
                n if n.is_pure() => ModRef::NONE,
                Intrinsic::MaskedLoad => {
                    if self.relate(ctx, f, &self.at(f, f.args(v)[0], i.ty.store_bytes() as u64, v), l, exact) == Rel::No {
                        ModRef::NONE
                    } else {
                        ModRef::READ
                    }
                }
                Intrinsic::MaskedStore => {
                    let n = f.ty(f.args(v)[0]).store_bytes() as u64;
                    if self.relate(ctx, f, &self.at(f, f.args(v)[1], n, v), l, exact) == Rel::No {
                        ModRef::NONE
                    } else {
                        ModRef::WRITE
                    }
                }
                Intrinsic::MaskedGather => ModRef::READ,
                Intrinsic::Assume
                | Intrinsic::Prefetch
                | Intrinsic::NoAliasScope
                | Intrinsic::StackSave
                | Intrinsic::ReadCycleCounter
                | Intrinsic::X86Rdtsc
                | Intrinsic::X86Pause
                | Intrinsic::X86Vzeroupper
                | Intrinsic::GetRounding
                | Intrinsic::FrameAddress
                | Intrinsic::ReturnAddress
                | Intrinsic::AddressOfReturnAddress => ModRef::NONE,
                // The content becomes undefined.
                Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd => {
                    let p = *f.args(v).last().unwrap();
                    // Also for a pointer of unknown origin: it may lead to that variable.
                    if self.relate(ctx, f, &self.at(f, p, UNKNOWN, v), l, false) == Rel::No { ModRef::NONE } else { ModRef::WRITE }
                }
                Intrinsic::VaStart | Intrinsic::VaEnd | Intrinsic::VaCopy => self.args_only(ctx, f, v, l),
                _ => self.args_or_visible(ctx, f, v, l),
            },
            VaArg => {
                // Reads and moves the va_list, reads the caller's arguments.
                if self.relate(ctx, f, &self.at(f, i.va(), 24, v), l, exact) == Rel::No { ModRef::READ } else { ModRef::BOTH }
            }
            _ => ModRef::NONE,
        }
    }

    /// What an access does to `l`: `own` through its own bytes, and, when it orders other threads' accesses, anything they
    /// can see.
    fn ordered(&self, ctx: &Ctx, f: &Func, v: Val, l: &Loc, own: ModRef) -> ModRef {
        let m = f.inst(v).mem();
        if m.order > Order::Monotonic || m.fail > Order::Monotonic { own.with(self.if_visible(ctx, f, l, v)) } else { own }
    }

    /// Everything, unless only this function knows the object.
    fn if_visible(&self, ctx: &Ctx, f: &Func, l: &Loc, at: Val) -> ModRef {
        let hidden = self.is_local(ctx, f, l.addr.root) && !self.captured_before(f, l.addr.root, at);
        if hidden { ModRef::NONE } else { ModRef::BOTH }
    }
    fn args_only(&self, ctx: &Ctx, f: &Func, v: Val, l: &Loc) -> ModRef {
        let hit = f.args(v).iter().any(|&o| {
            f.ty(o).is_ptr() && self.relate(ctx, f, &self.at(f, o, UNKNOWN, v), &Loc { tag: 0, ..*l }, false) != Rel::No
        });
        if hit { ModRef::BOTH } else { ModRef::NONE }
    }
    fn args_or_visible(&self, ctx: &Ctx, f: &Func, v: Val, l: &Loc) -> ModRef {
        self.if_visible(ctx, f, l, v).with(self.args_only(ctx, f, v, l))
    }

    fn call(&self, ctx: &Ctx, f: &Func, v: Val, l: &Loc, _exact: bool) -> ModRef {
        let at = call_attrs(ctx, f, v);
        if at.has(FnAttr::READNONE) {
            return ModRef::NONE;
        }
        // Only this module can name it, and that function does not come back here. (`NORECURSE` would not do: LLVM's attribute
        // allows a function to call others of this module, as qsort does.)
        if closed(ctx, l.addr.root)
            && f.callee_sym(v).is_some_and(|s| self.quiet.get(s.0 as usize) == Some(&true))
        {
            return ModRef::NONE;
        }
        // Memory that never changes.
        let can = ModRef {
            reads: !at.has(FnAttr::WRITEONLY),
            writes: !at.has(FnAttr::READONLY) && !l.addr.global().is_some_and(|s| crate::fold::constant_data(ctx, s).is_some()),
        };
        let root = l.addr.root;
        let hidden = self.is_local(ctx, f, root) && !self.captured_before(f, root, v);
        if !hidden && !at.has(FnAttr::ARGMEMONLY) {
            return can;
        }
        // Through its arguments only.
        let mut r = ModRef::NONE;
        for (k, &o) in f.args(v).iter().enumerate() {
            if !f.ty(o).is_ptr() {
                // A pointer inside an aggregate or a vector was captured by it.
                continue;
            }
            let a = arg_attrs(ctx, f, v, k);
            if a.has(ParamAttr::READNONE) {
                continue;
            }
            let p = self.of(f, o).root;
            let same = p == root || !hidden && !self.apart(ctx, f, (p, v), (root, l.at));
            if !same {
                continue;
            }
            let byval = a.has(ParamAttr::BYVAL);
            r = r.with(ModRef {
                reads: !a.has(ParamAttr::WRITEONLY) || byval,
                writes: !a.has(ParamAttr::READONLY) && !byval,
            });
        }
        ModRef { reads: r.reads && can.reads, writes: r.writes && can.writes }
    }
}

/// A variable whose address is never stored, passed on nor returned: see [`Symbol::unescaped`].
fn closed(ctx: &Ctx, root: u32) -> bool {
    root & GLOBAL != 0 && ctx.syms.get((root & !GLOBAL) as usize).is_some_and(|s| s.unescaped)
}
/// A pointer received, returned by a call, or loaded. Not one computed here from several others (phi, select): those can be
/// addresses the function names itself. Nor one read from a table made out of such a choice.
fn from_outside(f: &Func, root: u32) -> bool {
    if root & GLOBAL != 0 {
        return false;
    }
    let i = f.inst(Val(root));
    match i.op {
        Op::Param | Op::Call | Op::Invoke => true,
        Op::Load => {
            let mut p = i.va();
            for _ in 0..8 {
                let j = f.inst(p);
                match j.op {
                    Op::Gep => p = j.va(),
                    Op::SymAddr => return j.a >> 30 == 0,
                    Op::Phi | Op::Select => return false,
                    _ => return true,
                }
            }
            false
        }
        _ => false,
    }
}

/// A call that returns memory nobody else points to.
pub fn is_alloc(ctx: &Ctx, f: &Func, v: Val) -> bool {
    ret_attrs(ctx, f, v).has(ParamAttr::NOALIAS) || call_attrs(ctx, f, v).has(FnAttr::ALLOC)
}

/// As [`Func::alias_info_may_overlap`], from the alias information itself.
#[inline]
pub fn tags_overlap(ctx: &Ctx, f: &Func, x: u32, y: u32) -> bool {
    if x == 0 || y == 0 || x == y && f.alias[x as usize - 1].noalias == 0 {
        return true;
    }
    let (x, y) = (&f.alias[x as usize - 1], &f.alias[y as usize - 1]);
    let apart = |s: u64, n: u64| s != 0 && s & !n == 0;
    !apart(x.scopes, y.noalias) && !apart(y.scopes, x.noalias) && ctx.tbaa_may_alias(x.tbaa, y.tbaa)
}

fn gcd(a: u32, b: u32) -> u32 {
    if b == 0 { a } else { gcd(b, a % b) }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// f(p): stores to an unescaped global `g`, through `p`, through a loaded pointer, through a select that names `g`; calls to
    /// a quiet function and to an unknown one.
    #[test]
    fn unescaped_globals() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::PTR, Ty::I1].into(), ..Default::default() });
        let none = ctx.sig(Sig::default());
        let name = ctx.str(b"x");
        let data = SymKind::Data { size: 8, init: Init::Zero, constant: false };
        let g = ctx.add_sym(Symbol { linkage: Linkage::Internal, unescaped: true, ..Symbol::new(name, data) });
        let h = ctx.add_sym(Symbol { linkage: Linkage::Internal, ..Symbol::new(name, data) });
        let func = SymKind::Func { sig: none, body: None, attrs: FnAttr::NORECURSE };
        let (quiet, other) = (ctx.add_sym(Symbol::new(name, func)), ctx.add_sym(Symbol::new(name, func)));
        let mut f = Func::new(&ctx, other, sig);
        let b = f.add_block();
        let (p, c) = (Val(0), Val(1));
        let (ga, ha) = (f.sym_addr(g, 0), f.sym_addr(h, 0));
        let one = f.iconst(Ty::I64, 1);
        let q = f.push(b, Inst::load(Ty::PTR, p, Mem::plain(3)));
        let s = f.push(b, Inst::select(Ty::PTR, c, ga, ha));
        let stores: Vec<Val> = [p, q, s].iter().map(|&x| f.push(b, Inst::store(one, x, Mem::plain(3)))).collect();
        let mut calls = Vec::new();
        for y in [quiet, other] {
            let to = f.sym_addr(y, 0);
            let a = f.add_extra_vals(&[to]);
            calls.push(f.push(b, Inst::new(Op::Call, Ty::VOID, a, 0, none.0)));
        }
        let x = f.push(b, Inst::load(Ty::I64, ga, Mem::plain(3)));
        let y = f.push(b, Inst::load(Ty::I64, ha, Mem::plain(3)));
        f.push(b, Inst::ret(Val::NONE));
        let mut a = Alias::new(&ctx, &f, &Cfg::new(&f));
        a.quiet = vec![false, false, true, false];
        let hit = |by: Val, of: Val| a.mod_ref(&ctx, &f, by, &a.loc(&f, of), true).writes;
        // g: only the select can reach it, and only the unknown call.
        assert_eq!(stores.iter().map(|&s| hit(s, x)).collect::<Vec<_>>(), [false, false, true]);
        assert_eq!([hit(calls[0], x), hit(calls[1], x)], [false, true]);
        // h: anything can.
        assert_eq!(stores.iter().map(|&s| hit(s, y)).collect::<Vec<_>>(), [true, true, true]);
        assert_eq!([hit(calls[0], y), hit(calls[1], y)], [true, true]);
    }
}
