//! Scalar evolution: reads values as expressions of [`crate::expr`], counts how often loops run, and proves comparisons.
use crate::an::{Cx, NO_LOOP};
use crate::range::{Range, mask, smax_of, smin_of};
pub use crate::expr::{Ek, Ex, Node, Nw, Scev};
use zeus_ir::{Block, Fl, Func, IPred, Intrinsic, Op, Sym, Val, util::Map};

const UNSEEN: u32 = u32::MAX;
const BUSY: u32 = u32::MAX - 1;
/// Bigger expressions are left as the value they come from.
const MAX_SIZE: u8 = 60;
/// Conditions looked at on the way up the dominator tree.
const MAX_FACTS: u32 = 32;

/// A comparison that holds wherever its block is reached.
#[derive(Copy, Clone, Debug)]
struct Fact {
    p: IPred,
    a: Ex,
    b: Ex,
    next: u32,
}

/// One way out of a loop.
#[derive(Clone, Debug)]
pub struct Exit {
    pub from: Block,
    pub to: Block,
    /// Tested at every iteration (its block dominates the latch).
    pub always: bool,
    /// How many times the back edge is taken before leaving here, if no other exit is taken first.
    pub count: Option<Ex>,
}

/// How often a loop runs, as long as it is left by one of its exits (a call that never returns can end it sooner).
#[derive(Clone, Debug, Default)]
pub struct Trip {
    /// How many times the back edge is taken; iterations are one more. An unsigned number.
    pub exact: Option<Ex>,
    /// Upper bound of the same.
    pub max: Option<u64>,
    pub exits: Vec<Exit>,
}

#[derive(Default)]
pub struct State {
    memo: Vec<u32>,
    stack: Vec<Val>,
    /// Values read while a trip count was being computed: to read again after.
    log: Vec<Val>,
    /// Blocks whose facts were read then, for the same reason.
    fact_log: Vec<Block>,
    /// Loops counted then.
    trip_log: Vec<Block>,
    counting: u32,
    trips: Map<Block, Option<Trip>>,
    facts: Vec<Fact>,
    /// Per block: first fact, or UNSEEN, or EMPTY_LIST.
    fact_at: Vec<u32>,
    ranges: Vec<Option<Range>>,
    /// Which value computes an expression (without flags).
    pub(crate) made_by: Map<Ex, Val>,
}

const EMPTY_LIST: u32 = u32::MAX - 1;

impl State {
    pub(crate) fn reset(&mut self, f: &Func) {
        self.memo.clear();
        self.memo.resize(f.insts.len(), UNSEEN);
        self.stack.clear();
        self.log.clear();
        self.fact_log.clear();
        self.trip_log.clear();
        self.counting = 0;
        self.trips.clear();
        self.facts.clear();
        self.fact_at.clear();
        self.fact_at.resize(f.blocks.len(), UNSEEN);
        self.ranges.clear();
        self.made_by.clear();
    }
}

/// Where a memory access goes: `base` plus, for each loop around it, its stride times the iteration number.
#[derive(Clone, Debug)]
pub struct Access {
    /// Address at the first iteration of every loop of `strides`.
    pub base: Ex,
    /// (header, bytes per iteration), innermost loop first. A stride may be symbolic.
    pub strides: Vec<(Block, Ex)>,
}

/// An address cut in three.
#[derive(Copy, Clone, Debug)]
pub struct Base {
    /// The `Unknown` or `Sym` pointer it starts from; NONE when not clear.
    pub object: Ex,
    pub disp: i64,
    /// What else is added.
    pub rest: Ex,
}

impl Scev {
    /// Is it a value [`Scev::of`] can say something about?
    pub fn handles(f: &Func, v: Val) -> bool {
        let t = f.ty(v);
        t.is_int_or_ptr() && t.bits() <= 64
    }
    /// What [`Scev::of`] already said of a value.
    pub fn peek(&self, v: Val) -> Option<Ex> {
        self.seen(v)
    }
    #[inline]
    fn seen(&self, v: Val) -> Option<Ex> {
        match self.s.memo.get(v.ix()) {
            Some(&e) if e < BUSY => Some(Ex(e)),
            _ => None,
        }
    }
    /// The expression of a value. It describes the value where it is computed.
    pub fn of(&mut self, cx: Cx, v: Val) -> Ex {
        if let Some(e) = self.seen(v) {
            return e;
        }
        if self.s.memo.len() < cx.f.insts.len() {
            self.s.memo.resize(cx.f.insts.len(), UNSEEN);
        }
        let base = self.s.stack.len();
        self.s.stack.push(v);
        while self.s.stack.len() > base {
            let v = *self.s.stack.last().unwrap();
            if self.seen(v).is_some() {
                self.s.stack.pop();
                continue;
            }
            self.s.memo[v.ix()] = BUSY;
            let from = self.s.stack.len();
            self.need(cx, v);
            if self.s.stack.len() > from {
                continue;
            }
            let mut e = self.read(cx, v);
            if self.node(e).size > MAX_SIZE {
                e = self.unknown(cx, v);
            }
            self.s.memo[v.ix()] = e.0;
            if self.s.counting > 0 {
                self.s.log.push(v);
            }
            if !cx.f.op(v).is_const() {
                let bare = self.node(e).bare;
                self.s.made_by.entry(bare).or_insert(v);
            }
            self.s.stack.truncate(from - 1);
        }
        self.seen(v).unwrap()
    }
    /// `a - b` without overflow, `a` being a counter that starts at `b` or at a known distance from it: `i - n` in `for (i = n; ...)`. It counts from
    /// that distance, exactly, whatever `b` is.
    fn less_start(&mut self, cx: Cx, a: Ex, b: Ex) -> Option<Ex> {
        let (start, step, head) = self.as_affine(a)?;
        if !self.node(a).flags.has(Nw::NSW) || self.node(a).ptr {
            return None;
        }
        let far = self.const_distance(start, b)?;
        if far != 0 && !(self.node(start).flags.has(Nw::NSW) && self.kind(b) == Ek::Unknown) {
            return None;
        }
        let k = self.konst(cx, far, self.bits(a));
        Some(self.rec(cx, k, step, head, Nw::NSW))
    }
    /// Pushes the operands that must be read first. One being read is a cycle: it will be taken as unknown.
    fn need(&mut self, cx: Cx, v: Val) {
        let i = *cx.f.inst(v);
        let s = &mut self.s;
        let mut push = |o: Val| {
            if o.is_some() && s.memo[o.ix()] == UNSEEN && Scev::handles(cx.f, o) {
                s.stack.push(o);
            }
        };
        if !Scev::handles(cx.f, v) {
            return;
        }
        match i.op {
            Op::Phi => {
                if let Some(r) = recurrence(cx, v) {
                    push(r.start);
                    r.steps.iter().for_each(|&(_, o, _)| push(o));
                } else if let Some(o) = same_input(cx, v) {
                    push(o);
                }
            }
            Op::ExtractValue => {
                if let Some((_, a, b)) = checked_arith(cx.f, v) {
                    push(a);
                    push(b);
                }
            }
            Op::Select => cx.f.each_operand(v, |o| {
                if o != i.va() {
                    push(o)
                }
            }),
            Op::Add | Op::Sub | Op::Mul | Op::UDiv | Op::SDiv | Op::URem | Op::SRem | Op::Shl | Op::LShr | Op::AShr | Op::And
            | Op::Or | Op::Xor | Op::Trunc | Op::ZExt | Op::SExt | Op::PtrToInt | Op::Gep => cx.f.each_operand(v, push),
            Op::Intrin if crate::expr::minmax_of(Intrinsic::from(i.sub)).is_some() || i.sub == Intrinsic::USubSat as u16 => {
                cx.f.each_operand(v, push)
            }
            _ => {}
        }
    }
    /// The expression of `o` as seen from block `at`: past the loops that contain it, its last value is opaque.
    fn operand(&mut self, cx: Cx, o: Val, at: Block) -> Ex {
        let Some(e) = self.seen(o) else { return self.unknown(cx, o) };
        let b = cx.f.block_of(o);
        if b.is_none() || at.is_none() {
            return e;
        }
        let mut l = cx.an.loops.of[b.ix()];
        if l == NO_LOOP || cx.an.loops.contains(l, at) {
            return e;
        }
        while let p = cx.an.loops.loops[l as usize].parent
            && p != NO_LOOP
            && !cx.an.loops.contains(p, at)
        {
            l = p;
        }
        if self.invariant(cx, e, l) { e } else { self.unknown(cx, o) }
    }
    /// Reads one instruction whose operands were read.
    fn read(&mut self, cx: Cx, v: Val) -> Ex {
        let f = cx.f;
        let i = *f.inst(v);
        // A cast from a wider integer or a vector says nothing either.
        if !Scev::handles(f, v) || i.op.is_cast() && !Scev::handles(f, i.va()) {
            return self.unknown(cx, v);
        }
        let bits = i.ty.bits() as u8;
        let at = f.block_of(v);
        let fl = i.flags;
        let wrap = Nw((fl.0 & Fl::NUW.0) | (fl.0 & Fl::NSW.0));
        match i.op {
            Op::IConst => self.konst(cx, i.imm(), bits),
            Op::SymAddr => {
                let s = self.sym(cx, Sym(i.a));
                let k = self.konst(cx, i.sym_off() as u64, 64);
                self.add(cx, s, k, Nw::NONE)
            }
            Op::Add | Op::Sub | Op::Mul => {
                let (a, b) = (self.operand(cx, i.va(), at), self.operand(cx, i.vb(), at));
                match i.op {
                    Op::Add => self.add(cx, a, b, wrap),
                    Op::Mul => self.mul(cx, a, b, wrap),
                    _ => {
                        // a - b = a + -b; that is exact unless b is the smallest number.
                        let ok = self.node(b).range.smin() > smin_of(bits);
                        if !ok && wrap.has(Nw::NSW)
                            && let Some(e) = self.less_start(cx, a, b)
                        {
                            return e;
                        }
                        let n = self.scale(cx, b, u64::MAX, if ok { Nw::NSW } else { Nw::NONE });
                        self.add(cx, a, n, if ok { Nw(wrap.0 & Nw::NSW.0) } else { Nw::NONE })
                    }
                }
            }
            Op::Shl => {
                let a = self.operand(cx, i.va(), at);
                match f.as_iconst(i.vb()) {
                    Some(s) if s < bits as u64 => {
                        // Shifting into the sign bit is not a signed product.
                        let w = if s as u8 == bits - 1 { Nw(wrap.0 & Nw::NUW.0) } else { wrap };
                        self.scale(cx, a, 1 << s, w)
                    }
                    _ => self.unknown(cx, v),
                }
            }
            Op::Or => {
                let (a, b) = (self.operand(cx, i.va(), at), self.operand(cx, i.vb(), at));
                let low = |s: &Scev, x: Ex, y: Ex| {
                    let (x, y) = (s.node(x), s.node(y));
                    x.tz > 0 && y.range.umax() <= mask(x.tz.min(64))
                };
                if fl.has(Fl::DISJOINT) || low(self, a, b) || low(self, b, a) {
                    self.add(cx, a, b, Nw::NUW | Nw::NSW)
                } else {
                    self.unknown(cx, v)
                }
            }
            Op::Xor => match f.as_iconst(i.vb()) {
                Some(k) if k == mask(bits) => {
                    let a = self.operand(cx, i.va(), at);
                    self.not(cx, a)
                }
                Some(k) if k == 1 << (bits - 1) => {
                    let (a, k) = (self.operand(cx, i.va(), at), self.konst(cx, k, bits));
                    self.add(cx, a, k, Nw::NONE)
                }
                _ => self.unknown(cx, v),
            },
            Op::And => {
                let Some(m) = f.as_iconst(i.vb()) else { return self.unknown(cx, v) };
                if m == 0 {
                    return self.konst(cx, 0, bits);
                }
                // A run of ones: a field of the value, put back in place.
                let (low, len) = (m.trailing_zeros() as u8, (m >> m.trailing_zeros()).trailing_ones() as u8);
                if m >> low != mask(len) {
                    return self.unknown(cx, v);
                }
                let a = self.operand(cx, i.va(), at);
                let p = self.konst(cx, 1 << low, bits);
                let x = self.udiv(cx, a, p);
                let x = self.low_bits(cx, x, len);
                self.scale(cx, x, 1 << low, Nw::NUW)
            }
            Op::LShr => match f.as_iconst(i.vb()) {
                Some(s) if s < bits as u64 => {
                    let (a, p) = (self.operand(cx, i.va(), at), self.konst(cx, 1 << s, bits));
                    self.udiv(cx, a, p)
                }
                _ => self.unknown(cx, v),
            },
            Op::AShr => match f.as_iconst(i.vb()) {
                Some(s) if s < bits as u64 => {
                    let a = self.operand(cx, i.va(), at);
                    if self.node(a).range.nonneg() {
                        let p = self.konst(cx, 1 << s, bits);
                        return self.udiv(cx, a, p);
                    }
                    // A sign extension written as two shifts.
                    let l = f.inst(i.va());
                    if l.op == Op::Shl && f.as_iconst(l.vb()) == Some(s) {
                        let x = self.operand(cx, l.va(), f.block_of(i.va()));
                        let x = self.trunc(cx, x, bits - s as u8);
                        return self.sext(cx, x, bits);
                    }
                    self.unknown(cx, v)
                }
                _ => self.unknown(cx, v),
            },
            Op::UDiv | Op::URem | Op::SDiv | Op::SRem => {
                let (a, b) = (self.operand(cx, i.va(), at), self.operand(cx, i.vb(), at));
                let signed = matches!(i.op, Op::SDiv | Op::SRem);
                if signed && !(self.node(a).range.nonneg() && self.node(b).range.nonneg()) {
                    return self.unknown(cx, v);
                }
                if matches!(i.op, Op::UDiv | Op::SDiv) { self.udiv(cx, a, b) } else { self.urem(cx, a, b) }
            }
            Op::Trunc => {
                let a = self.operand(cx, i.va(), at);
                let r = self.narrow(cx, v, i.va(), a, |s, a| s.trunc(cx, a, bits));
                // Nothing is lost: what holds of the wide counter holds of the narrow one.
                let keep = Nw(wrap.0 & self.node(a).flags.0);
                match self.as_affine(r) {
                    Some((s, t, h)) if keep != Nw::NONE && self.kind(a) == Ek::Rec => {
                        let had = self.node(r).flags;
                        self.rec(cx, s, t, h, had | keep)
                    }
                    _ => r,
                }
            }
            Op::ZExt | Op::SExt => {
                let a = self.operand(cx, i.va(), at);
                if i.op == Op::SExt || fl.has(Fl::NNEG) && self.node(a).flags.has(Nw::NSW) {
                    self.narrow(cx, v, i.va(), a, |s, a| s.sext(cx, a, bits))
                } else {
                    self.narrow(cx, v, i.va(), a, |s, a| s.zext(cx, a, bits))
                }
            }
            Op::PtrToInt => {
                let a = self.operand(cx, i.va(), at);
                self.narrow(cx, v, i.va(), a, |s, a| s.resize(cx, a, bits, false))
            }
            Op::Gep => {
                let base = self.operand(cx, i.va(), at);
                let inb = fl.has(Fl::INBOUNDS);
                let mut off = self.konst(cx, i.disp() as i64 as u64, 64);
                if i.vb().is_some() {
                    let w = Nw((inb as u8 * Nw::NSW.0) | (fl.0 & Fl::NUW.0));
                    let x = self.operand(cx, i.vb(), at);
                    let x = self.scale(cx, x, i.sub as u64, w);
                    off = self.add(cx, x, off, w);
                }
                let mut w = Nw(fl.0 & Fl::NUW.0);
                if inb {
                    w |= Nw::NW;
                    if self.node(off).range.nonneg() {
                        w |= Nw::NUW;
                    }
                }
                // The offset must be exact for the address to be.
                let on = *self.node(off);
                if matches!(on.kind, Ek::Sum | Ek::Rec) && !on.flags.has(Nw::NSW) {
                    w = w.without(Nw::NW);
                    if !on.flags.has(Nw::NUW) {
                        w = Nw::NONE;
                    }
                }
                self.add(cx, base, off, w)
            }
            Op::Select => {
                if let Some((kind, a, b)) = select_minmax(f, v) {
                    let (a, b) = (self.operand(cx, a, at), self.operand(cx, b, at));
                    return self.minmax(cx, kind, a, b);
                }
                let (a, b) = (self.operand(cx, i.vb(), at), self.operand(cx, i.vc(), at));
                if self.same(a, b) { self.node(a).bare } else { self.unknown(cx, v) }
            }
            Op::Intrin => {
                let args = f.args(v);
                let g = Intrinsic::from(i.sub);
                if g == Intrinsic::USubSat {
                    // max(a, b) - b
                    let (a, b) = (self.operand(cx, args[0], at), self.operand(cx, args[1], at));
                    let m = self.minmax(cx, Ek::UMax, a, b);
                    return self.sub(cx, m, b);
                }
                match crate::expr::minmax_of(g) {
                    Some(k) => {
                        let (a, b) = (self.operand(cx, args[0], at), self.operand(cx, args[1], at));
                        self.minmax(cx, k, a, b)
                    }
                    None => self.unknown(cx, v),
                }
            }
            Op::ExtractValue => match checked_arith(f, v) {
                Some((op, a, b)) => {
                    let (a, b) = (self.operand(cx, a, at), self.operand(cx, b, at));
                    match op {
                        Op::Add => self.add(cx, a, b, Nw::NONE),
                        Op::Sub => self.sub(cx, a, b),
                        _ => self.mul(cx, a, b, Nw::NONE),
                    }
                }
                None => self.unknown(cx, v),
            },
            Op::Phi => self.read_phi(cx, v),
            _ => self.unknown(cx, v),
        }
    }
    /// A cast; when it cannot go inside a big expression, it applies to the value itself.
    fn narrow(&mut self, cx: Cx, _v: Val, from: Val, a: Ex, f: impl Fn(&mut Scev, Ex) -> Ex) -> Ex {
        let e = f(self, a);
        if self.node(e).size as u32 > 3 * self.node(a).size as u32 + 4 {
            let u = self.unknown(cx, from);
            return f(self, u);
        }
        e
    }
    fn read_phi(&mut self, cx: Cx, v: Val) -> Ex {
        let at = cx.f.block_of(v);
        let Some(r) = recurrence(cx, v) else {
            if let Some(o) = same_input(cx, v) {
                return self.operand(cx, o, at);
            }
            return self.unknown(cx, v);
        };
        let l = cx.an.loop_at(at);
        let latch = cx.an.latch(l).unwrap();
        let bits = cx.f.ty(v).bits() as u8;
        let start = self.operand(cx, r.start, r.from);
        // Adds the steps, keeping "exact" while every one is.
        let mut step = self.konst(cx, 0, bits);
        let mut fl = if r.steps.len() == 1 { Nw::NUW | Nw::NSW | Nw::NW } else { Nw::NUW | Nw::NSW };
        for &(scale, o, w) in &r.steps {
            let mut e = if o.is_none() { self.konst(cx, 1, bits) } else { self.operand(cx, o, latch) };
            if self.bits(e) != bits {
                e = self.resize(cx, e, bits, true);
            }
            let from = *self.node(e);
            let mut e2 = self.scale(cx, e, scale as u64, Nw::NSW);
            if scale != 1 && from.kind != Ek::Const && !self.node(e2).flags.has(Nw::NSW) {
                fl = fl.without(Nw::NSW | Nw::NW);
            }
            if scale < 0 {
                fl = fl.without(Nw::NUW);
                if from.range.smin() == smin_of(bits) {
                    fl = fl.without(Nw::NSW | Nw::NW);
                }
            }
            if from.kind == Ek::Const {
                // The product was made on the constants: is it exact?
                let exact = zeus_ir::sext(from.k, bits as u32) as i128 * scale as i128;
                if exact != self.as_sconst(e2).unwrap_or(0) as i128 {
                    fl = fl.without(Nw::NSW | Nw::NW | Nw::NUW);
                }
            }
            fl = Nw(fl.0 & w.0);
            if !self.invariant(cx, e2, l) && !(self.kind(e2) == Ek::Rec && self.node(e2).head == at) {
                return self.unknown(cx, v);
            }
            if r.steps.len() > 1 {
                // Several steps: exact as a whole only when they go the same way and their sum fits.
                if !self.same_dir(step, e2) {
                    fl = Nw::NONE;
                }
                let fits = {
                    let (x, y) = (self.node(step).range, self.node(e2).range);
                    let (lo, hi) = (x.smin() as i128 + y.smin() as i128, x.smax() as i128 + y.smax() as i128);
                    lo >= smin_of(bits) as i128 && hi <= smax_of(bits) as i128
                };
                if !fits {
                    fl = Nw::NONE;
                }
                e2 = self.add(cx, step, e2, Nw::NONE);
            }
            step = e2;
        }
        if self.kind(step) == Ek::Rec && self.node(step).head == at {
            // Only when the whole step is one: its own steps must not change (no cubes).
            if self.as_affine(step).is_none() {
                return self.unknown(cx, v);
            }
            fl = Nw::NONE;
        }
        self.rec(cx, start, step, at, fl)
    }

    // ---- ranges ----

    /// What an expression can be, knowing how many times loops run.
    pub fn range(&mut self, cx: Cx, e: Ex) -> Range {
        self.range_deep(cx, e, 8)
    }
    fn range_deep(&mut self, cx: Cx, e: Ex, depth: u32) -> Range {
        let n = *self.node(e);
        if depth == 0 || matches!(n.kind, Ek::Const | Ek::Unknown | Ek::Sym) {
            return n.range;
        }
        if let Some(Some(r)) = self.s.ranges.get(e.0 as usize) {
            return *r;
        }
        let runs = if n.kind == Ek::Rec { self.trip(cx, cx.an.loop_at(n.head)).max } else { None };
        let r = self.range_of(&n, &mut |s, e| s.range_deep(cx, e, depth - 1), runs).and(n.range);
        if self.s.counting == 0 && depth == 8 {
            if self.s.ranges.len() <= e.0 as usize {
                self.s.ranges.resize(self.nodes.len(), None);
            }
            self.s.ranges[e.0 as usize] = Some(r);
        }
        r
    }
    /// The same, with the conditions that hold in block `at`.
    pub fn range_at(&mut self, cx: Cx, e: Ex, at: Block) -> Range {
        self.range_facts(cx, e, at, 4)
    }
    fn range_facts(&mut self, cx: Cx, e: Ex, at: Block, depth: u32) -> Range {
        let mut r = self.range(cx, e);
        if depth == 0 || r.single().is_some() {
            return r;
        }
        let n = *self.node(e);
        if !matches!(n.kind, Ek::Const | Ek::Unknown | Ek::Sym | Ek::Rec) {
            r = r.and(self.range_of(&n, &mut |s, e| s.range_facts(cx, e, at, depth - 1), None));
        }
        let mut x = self.facts(cx, at);
        let mut left = MAX_FACTS;
        while x < EMPTY_LIST && left > 0 {
            let f = self.s.facts[x as usize];
            for (p, a, b) in [(f.p, f.a, f.b), (f.p.swapped(), f.b, f.a)] {
                if self.bits(a) != n.bits {
                    continue;
                }
                if let Some(d) = self.const_distance(e, a) {
                    // e = a + d
                    if let Some(w) = Range::when(p, self.node(b).range) {
                        r = r.and(w.add(Range::one(d, n.bits)));
                    }
                }
            }
            x = f.next;
            left -= 1;
        }
        r
    }
    /// a - b when it is a constant, without building anything.
    pub fn const_distance(&self, a: Ex, b: Ex) -> Option<u64> {
        if self.same(a, b) {
            return Some(0);
        }
        let (na, nb) = (self.node(a), self.node(b));
        if na.bits != nb.bits {
            return None;
        }
        let m = mask(na.bits);
        match (na.kind, nb.kind) {
            (Ek::Const, Ek::Const) => return Some(na.k.wrapping_sub(nb.k) & m),
            (Ek::Rec, Ek::Rec) if na.head == nb.head && self.same(Ex(na.b), Ex(nb.b)) => {
                return self.const_distance(Ex(na.a), Ex(nb.a));
            }
            _ => {}
        }
        let one = |e: Ex, n: &Node| if n.kind == Ek::Sum { (n.k, None) } else { (0, Some([(1u64, e)])) };
        let ((ka, oa), (kb, ob)) = (one(a, na), one(b, nb));
        let ta = oa.as_ref().map_or_else(|| self.terms(a), |o| &o[..]);
        let tb = ob.as_ref().map_or_else(|| self.terms(b), |o| &o[..]);
        let same = ta.len() == tb.len() && ta.iter().zip(tb).all(|(x, y)| x.0 == y.0 && self.same(x.1, y.1));
        same.then_some(ka.wrapping_sub(kb) & m)
    }

    // ---- conditions that dominate a block ----

    /// First fact of the list for `b`.
    fn facts(&mut self, cx: Cx, b: Block) -> u32 {
        let known = self.s.fact_at.get(b.ix()).copied().unwrap_or(EMPTY_LIST);
        if known != UNSEEN {
            return known;
        }
        // Up to the closest block already done, then down again.
        let mut path = vec![b];
        let mut b = b;
        let mut head = EMPTY_LIST;
        while b != cx.f.entry() && path.len() < 4 * MAX_FACTS as usize {
            b = cx.an.dom.idom[b.ix()];
            match self.s.fact_at[b.ix()] {
                UNSEEN => path.push(b),
                h => {
                    head = h;
                    break;
                }
            }
        }
        for &b in path.iter().rev() {
            // Marked first: reading its condition may ask for facts here.
            self.s.fact_at[b.ix()] = head;
            if b != cx.f.entry() {
                let d = cx.an.dom.idom[b.ix()];
                if cx.an.cfg.preds(b) == [d] {
                    let t = cx.f.term(d);
                    let i = *cx.f.inst(t);
                    match i.op {
                        Op::CondBr if i.b != i.c => self.learn(cx, i.va(), i.b == b.0, d, &mut head),
                        Op::Switch if cx.f.switch_default(t) != b && Scev::handles(cx.f, i.va()) => {
                            let mut it = cx.f.switch_cases(t).filter(|c| c.1 == b);
                            if let (Some(c), None) = (it.next(), it.next()) {
                                let a = self.at(cx, i.va(), d);
                                let k = self.konst(cx, c.0, self.bits(a));
                                self.add_fact(IPred::Eq, a, k, &mut head);
                            }
                        }
                        _ => {}
                    }
                }
            }
            self.s.fact_at[b.ix()] = head;
            if self.s.counting > 0 {
                self.s.fact_log.push(b);
            }
        }
        head
    }
    fn add_fact(&mut self, p: IPred, a: Ex, b: Ex, head: &mut u32) {
        self.s.facts.push(Fact { p, a, b, next: *head });
        *head = self.s.facts.len() as u32 - 1;
    }
    /// Adds what the condition `c` being `truth` in block `at` says.
    fn learn(&mut self, cx: Cx, c: Val, truth: bool, at: Block, head: &mut u32) {
        let mut todo = vec![(c, truth)];
        let mut left = 12;
        while let Some((c, truth)) = todo.pop() {
            left -= 1;
            if left == 0 {
                break;
            }
            if let Some((x, y)) = both_of(cx.f, c, truth) {
                todo.extend([(x, truth), (y, truth)]);
                continue;
            }
            let i = *cx.f.inst(c);
            match i.op {
                Op::Xor if cx.f.as_iconst(i.vb()) == Some(1) => todo.push((i.va(), !truth)),
                Op::ICmp if Scev::handles(cx.f, i.va()) => {
                    let p = if truth { i.ipred() } else { i.ipred().inverse() };
                    let (a, b) = (self.at(cx, i.va(), at), self.at(cx, i.vb(), at));
                    // Below a minimum: below both. Above a maximum: above both.
                    use IPred::*;
                    let split = |s: &Scev, e: Ex, p: IPred| {
                        let k = s.kind(e);
                        let small = matches!(p, Ult | Ule) && k == Ek::UMin || matches!(p, Slt | Sle) && k == Ek::SMin;
                        let big = matches!(p, Ugt | Uge) && k == Ek::UMax || matches!(p, Sgt | Sge) && k == Ek::SMax;
                        (small || big).then(|| (Ex(s.node(e).a), Ex(s.node(e).b)))
                    };
                    if let Some((x, y)) = split(self, b, p) {
                        self.add_fact(p, a, x, head);
                        self.add_fact(p, a, y, head);
                    } else if let Some((x, y)) = split(self, a, p.swapped()) {
                        self.add_fact(p, x, b, head);
                        self.add_fact(p, y, b, head);
                    } else {
                        self.add_fact(p, a, b, head);
                    }
                }
                _ => {}
            }
        }
    }
    /// The expression of `v` as seen from block `at`.
    pub fn at(&mut self, cx: Cx, v: Val, at: Block) -> Ex {
        self.of(cx, v);
        self.operand(cx, v, at)
    }

    /// Is `a p b` always true (or always false) when block `at` runs? Both must be available there.
    pub fn known(&mut self, cx: Cx, p: IPred, a: Ex, b: Ex, at: Block) -> Option<bool> {
        if let Some(r) = self.known_plain(cx, p, a, b) {
            return Some(r);
        }
        if self.implied(cx, p, a, b, at, 2) {
            return Some(true);
        }
        if self.implied(cx, p.inverse(), a, b, at, 2) {
            return Some(false);
        }
        // A Rec that never turns back is between its first and its last value.
        for (p, r, x) in [(p, a, b), (p.swapped(), b, a)] {
            if let Some((start, _, head)) = self.as_affine(r) {
                let l = cx.an.loop_at(head);
                if cx.an.loops.contains(l, at)
                    && !matches!(p, IPred::Eq | IPred::Ne)
                    && self.node(r).flags.has(if p.is_signed() { Nw::NSW } else { Nw::NUW })
                    && self.invariant(cx, x, l)
                    && let Some(first) = self.known(cx, p, start, x, head)
                    && self.every_last(cx, p, r, x, l, first) {
                        return Some(first);
                    }
            }
        }
        None
    }
    /// Does `last p x` equal `want` for the last value of `r`, whichever exit bounds it?
    fn every_last(&mut self, cx: Cx, p: IPred, r: Ex, x: Ex, l: u32, want: bool) -> bool {
        let head = cx.an.header(l);
        // Already moving the right way?
        let step = self.node(Ex(self.node(r).b)).range;
        let up = !p.is_signed() || step.smin() >= 0;
        let down = p.is_signed() && step.smax() <= 0;
        use IPred::*;
        let wants_small = matches!(p, Ult | Ule | Slt | Sle) == want;
        if up && !wants_small || down && wants_small {
            return true;
        }
        let counts: Vec<Ex> = self.trip(cx, l).exits.iter().filter(|e| e.always).filter_map(|e| e.count).collect();
        for c in counts {
            if let Some(last) = self.eval_at(cx, r, c)
                && self.known(cx, p, last, x, head) == Some(want)
            {
                return true;
            }
        }
        false
    }
    /// Without looking at conditions.
    fn known_plain(&mut self, cx: Cx, p: IPred, a: Ex, b: Ex) -> Option<bool> {
        if self.same(a, b) {
            return Some(matches!(p, IPred::Eq | IPred::Uge | IPred::Ule | IPred::Sge | IPred::Sle));
        }
        if matches!(p, IPred::Eq | IPred::Ne)
            && let Some(d) = self.const_distance(a, b)
        {
            return Some((d == 0) == (p == IPred::Eq));
        }
        if let Some(r) = self.compare_flagged(p, a, b) {
            return Some(r);
        }
        let (ra, rb) = (self.range(cx, a), self.range(cx, b));
        Range::compare(p, ra, rb).or_else(|| self.compare_near(p, a, b, ra, rb)).or_else(|| self.known_minmax(p, a, b))
    }
    /// Compares `x + d` with `x` when the ranges tell that it does not wrap.
    fn compare_near(&self, p: IPred, a: Ex, b: Ex, ra: Range, rb: Range) -> Option<bool> {
        let bits = ra.bits;
        let d = zeus_ir::sext(self.const_distance(a, b)?, bits as u32) as i128;
        let (lo, hi) = if p.is_signed() { (smin_of(bits) as i128, smax_of(bits) as i128) } else { (0, mask(bits) as i128) };
        let bound =
            |r: Range| if p.is_signed() { (r.smin() as i128, r.smax() as i128) } else { (r.umin() as i128, r.umax() as i128) };
        let ((al, ah), (bl, bh)) = (bound(ra), bound(rb));
        // Either a = b + d or b = a - d is exact.
        let exact = bl + d >= lo && bh + d <= hi || al - d >= lo && ah - d <= hi;
        use IPred::*;
        exact.then_some(match p {
            Eq => d == 0,
            Ne => d != 0,
            Ult | Slt => d < 0,
            Ule | Sle => d <= 0,
            Ugt | Sgt => d > 0,
            Uge | Sge => d >= 0,
        })
    }
    /// umin(x, y) ≤ x, x ≤ umax(x, y), x / y ≤ x.
    fn known_minmax(&self, p: IPred, a: Ex, b: Ex) -> Option<bool> {
        let below = |a: Ex, b: Ex, signed: bool| {
            let (na, nb) = (self.node(a), self.node(b));
            let (min, max) = if signed { (Ek::SMin, Ek::SMax) } else { (Ek::UMin, Ek::UMax) };
            na.kind == min && (self.same(Ex(na.a), b) || self.same(Ex(na.b), b))
                || nb.kind == max && (self.same(Ex(nb.a), a) || self.same(Ex(nb.b), a))
                || !signed && na.kind == Ek::UDiv && self.same(Ex(na.a), b)
        };
        use IPred::*;
        match p {
            Ule | Sle if below(a, b, p == Sle) => Some(true),
            Uge | Sge if below(b, a, p == Sge) => Some(true),
            Ugt | Sgt if below(a, b, p == Sgt) => Some(false),
            Ult | Slt if below(b, a, p == Slt) => Some(false),
            _ => None,
        }
    }
    /// Do the conditions that dominate `at` imply `a p b`?
    fn implied(&mut self, cx: Cx, p: IPred, a: Ex, b: Ex, at: Block, depth: u32) -> bool {
        use IPred::*;
        if self.s.fact_at.len() <= at.ix() {
            return false;
        }
        // Constant bounds first.
        let mut x = self.facts(cx, at);
        if x >= EMPTY_LIST {
            return false;
        }
        let (ra, rb) = (self.range_facts(cx, a, at, 2), self.range_facts(cx, b, at, 2));
        if Range::compare(p, ra, rb).or_else(|| self.compare_near(p, a, b, ra, rb)) == Some(true) {
            return true;
        }
        let bits = self.bits(a);
        // Everything as "less than", so that one direction is enough.
        let (p, a, b, ra, rb) =
            if matches!(p, Ugt | Uge | Sgt | Sge) { (p.swapped(), b, a, rb, ra) } else { (p, a, b, ra, rb) };
        let sd = |d: u64| zeus_ir::sext(d, bits as u32) as i128;
        let (lo, hi) = if p.is_signed() {
            (smin_of(bits) as i128, smax_of(bits) as i128)
        } else {
            (0, mask(bits) as i128)
        };
        let bound = |r: Range| if p.is_signed() { (r.smin() as i128, r.smax() as i128) } else { (r.umin() as i128, r.umax() as i128) };
        let mut left = MAX_FACTS;
        while x < EMPTY_LIST && left > 0 {
            let f = self.s.facts[x as usize];
            x = f.next;
            left -= 1;
            if self.bits(f.a) != bits {
                continue;
            }
            for (q, y, z) in [(f.p, f.a, f.b), (f.p.swapped(), f.b, f.a)] {
                // y q z is true. Does it give a p b?
                match p {
                    Eq | Ne => {
                        if self.same(y, a) && self.same(z, b) {
                            if q == p || p == Ne && matches!(q, Ult | Ugt | Slt | Sgt) {
                                return true;
                            }
                        } else if q == Eq && p == Eq && self.const_distance(a, y).is_some()
                            && self.const_distance(a, y) == self.const_distance(b, z) {
                                return true;
                            }
                    }
                    _ => {
                        let strict = matches!(p, Ult | Slt);
                        let gap = match q {
                            Ult if !p.is_signed() => 1,
                            Slt if p.is_signed() => 1,
                            Ule if !p.is_signed() => 0,
                            Sle if p.is_signed() => 0,
                            Eq => 0,
                            _ => continue,
                        };
                        // a = y + d1, b = z + d2, without wrapping: then b - a ≥ gap + d2 - d1.
                        let Some(d1) = self.const_distance(a, y) else { continue };
                        let d1 = sd(d1);
                        let (ylo, yhi) = bound(self.range(cx, y));
                        let yhi = if gap == 1 { yhi.min(hi - 1) } else { yhi };
                        // a = y + d1 is exact when y's range allows it, or when a's own range does (y = a - d1).
                        let exact = |d: i128, (ylo, yhi): (i128, i128), (alo, ahi): (i128, i128)| {
                            ylo + d >= lo && yhi + d <= hi || alo - d >= lo && ahi - d <= hi
                        };
                        if !exact(d1, (ylo, yhi), bound(ra)) {
                            continue;
                        }
                        if let Some(d2) = self.const_distance(b, z) {
                            let d2 = sd(d2);
                            let (zlo, zhi) = bound(self.range(cx, z));
                            let zlo = if gap == 1 { zlo.max(lo + 1) } else { zlo };
                            if exact(d2, (zlo, zhi), bound(rb)) && gap + d2 - d1 >= strict as i128 {
                                return true;
                            }
                        } else if depth > 0 {
                            // a = y + d1 < z ≤ b
                            let need_strict = strict && gap - d1 < 1;
                            if gap - d1 >= 0 {
                                let r = match (p.is_signed(), need_strict) {
                                    (false, false) => Ule,
                                    (false, true) => Ult,
                                    (true, false) => Sle,
                                    (true, true) => Slt,
                                };
                                if self.known_plain(cx, r, z, b) == Some(true)
                                    || depth > 1 && self.implied(cx, r, z, b, at, depth - 1)
                                {
                                    return true;
                                }
                            }
                        }
                    }
                }
            }
        }
        false
    }
    /// [`Scev::known`] at every iteration of a loop, exit tests included.
    pub fn known_in_loop(&mut self, cx: Cx, p: IPred, a: Ex, b: Ex, l: u32) -> Option<bool> {
        self.known(cx, p, a, b, cx.an.header(l))
    }

    /// The flags of a Rec that follow from how its loop ends. The second result is false when a better answer may come later.
    pub(crate) fn prove_flags(&mut self, cx: Cx, e: Ex) -> (Nw, bool) {
        let Some((start, step, head)) = self.as_affine(e) else { return (Nw::NONE, true) };
        let l = cx.an.loop_at(head);
        let (counts, max): (Vec<Ex>, _) = {
            let t = self.trip(cx, l);
            (t.exits.iter().filter(|e| e.always).filter_map(|e| e.count).collect(), t.max)
        };
        let sure = self.s.counting == 0;
        let bits = self.bits(e);
        let mut fl = self.node(e).flags;
        if let Some(m) = max {
            let (s, t) = (self.range_at(cx, start, head), self.range(cx, step));
            let m = m as i128;
            if (t.umax() as i128).checked_mul(m).is_some_and(|d| d + s.umax() as i128 <= mask(bits) as i128) {
                fl |= Nw::NUW;
            }
            let (lo, hi) = ((t.smin().min(0) as i128).checked_mul(m), (t.smax().max(0) as i128).checked_mul(m));
            if lo.is_some_and(|d| d + s.smin() as i128 >= smin_of(bits) as i128)
                && hi.is_some_and(|d| d + s.smax() as i128 <= smax_of(bits) as i128)
            {
                fl |= Nw::NSW;
            }
        }
        // Steps of one: it goes around only if it comes back past its start.
        if let Some(t @ (1 | -1)) = self.as_sconst(step) {
            for c in counts {
                if fl.has(Nw::NUW | Nw::NSW) || self.bits(c) > bits {
                    break;
                }
                let c = self.zext(cx, c, bits);
                let c = self.scale(cx, c, t as u64, Nw::NONE);
                let last = self.add(cx, start, c, Nw::NONE);
                if t == 1 && !fl.has(Nw::NUW) && self.known(cx, IPred::Ule, start, last, head) == Some(true) {
                    fl |= Nw::NUW;
                }
                let p = if t == 1 { IPred::Sle } else { IPred::Sge };
                if !fl.has(Nw::NSW) && self.known(cx, p, start, last, head) == Some(true) {
                    fl |= Nw::NSW;
                }
            }
        }
        (fl, sure)
    }

    // ---- how many times loops run ----

    /// Memoized until [`Scev::reset`].
    pub fn trip(&mut self, cx: Cx, l: u32) -> &Trip {
        let head = cx.an.header(l);
        static NOTHING: Trip = Trip { exact: None, max: None, exits: Vec::new() };
        if !self.s.trips.contains_key(&head) {
            if self.s.counting > 6 {
                return &NOTHING;
            }
            self.s.trips.insert(head, None);
            self.s.counting += 1;
            let t = self.count_trips(cx, l);
            self.s.counting -= 1;
            self.s.trips.insert(head, Some(t));
            if self.s.counting > 0 {
                self.s.trip_log.push(head);
            } else {
                // Read again what was read without knowing this loop.
                for v in self.s.log.drain(..) {
                    if self.s.memo[v.ix()] != BUSY {
                        self.s.memo[v.ix()] = UNSEEN;
                    }
                }
                for b in self.s.fact_log.drain(..) {
                    self.s.fact_at[b.ix()] = UNSEEN;
                }
                for h in self.s.trip_log.drain(..) {
                    self.s.trips.remove(&h);
                }
            }
        }
        match &self.s.trips[&head] {
            Some(t) => t,
            None => &NOTHING,
        }
    }
    fn count_trips(&mut self, cx: Cx, l: u32) -> Trip {
        let mut t = Trip::default();
        let edges: Vec<(Block, Block)> = cx.an.exits(l).collect();
        let latches = &cx.an.loops.loops[l as usize].latches;
        let sole = edges.len() == 1;
        for (from, to) in edges {
            let always = latches.iter().all(|&b| cx.an.dom.dominates(from, b));
            let i = *cx.f.inst(cx.f.term(from));
            // A test of an inner loop is not this one's.
            let mine = cx.an.loops.of[from.ix()] == l;
            let count = if i.op == Op::CondBr && always && mine {
                let exit_if = i.b == to.0;
                self.count(cx, l, i.va(), exit_if, sole, 4)
            } else {
                None
            };
            t.exits.push(Exit { from, to, always, count });
        }
        let head = cx.an.header(l);
        let mut max: Option<u64> = None;
        for e in t.exits.iter().filter(|e| e.always) {
            if let Some(c) = e.count {
                let m = self.range_at(cx, c, head).umax();
                max = Some(max.map_or(m, |x| x.min(m)));
            }
        }
        if !t.exits.is_empty() && t.exits.iter().all(|e| e.count.is_some()) {
            let bits = t.exits.iter().map(|e| self.bits(e.count.unwrap())).max().unwrap();
            let mut all: Option<Ex> = None;
            for e in &t.exits {
                let c = self.zext(cx, e.count.unwrap(), bits);
                all = Some(all.map_or(c, |a| self.minmax(cx, Ek::UMin, a, c)));
            }
            t.exact = all.filter(|&a| self.node(a).size <= MAX_SIZE);
        }
        if (max.is_none() || t.exact.is_none())
            && let Some(n) = crate::brute::count(cx, l) {
                max = Some(n);
                if sole {
                    let c = self.konst(cx, n, 64);
                    t.exact = Some(c);
                    t.exits[0].count = Some(c);
                }
            }
        t.max = max;
        t
    }
    /// How many iterations end without leaving, when the loop leaves as soon as `c` is `exit_if`.
    fn count(&mut self, cx: Cx, l: u32, c: Val, exit_if: bool, sole: bool, depth: u32) -> Option<Ex> {
        if depth == 0 {
            return None;
        }
        let i = *cx.f.inst(c);
        // Leaves when either says so: the first one. (`both_of` of the opposite: it stays only if both agree.)
        if let Some((x, y)) = both_of(cx.f, c, !exit_if) {
            let a = self.count(cx, l, x, exit_if, false, depth - 1);
            let b = self.count(cx, l, y, exit_if, false, depth - 1);
            let (a, b) = (a?, b?);
            let bits = self.bits(a).max(self.bits(b));
            let (a, b) = (self.zext(cx, a, bits), self.zext(cx, b, bits));
            return Some(self.minmax(cx, Ek::UMin, a, b));
        }
        match i.op {
            Op::Xor if cx.f.as_iconst(i.vb()) == Some(1) => return self.count(cx, l, i.va(), !exit_if, sole, depth - 1),
            Op::ICmp if Scev::handles(cx.f, i.va()) => {}
            _ => return None,
        }
        let p = if exit_if { i.ipred().inverse() } else { i.ipred() };
        let at = cx.f.block_of(c);
        if at.is_none() || !cx.an.loops.contains(l, at) {
            return None;
        }
        let (a, b) = (self.at(cx, i.va(), at), self.at(cx, i.vb(), at));
        self.count_while(cx, l, p, a, b, sole)
    }
    /// The first iteration, from 0, at which `a p b` is false.
    pub fn count_while(&mut self, cx: Cx, l: u32, mut p: IPred, mut a: Ex, mut b: Ex, sole: bool) -> Option<Ex> {
        use IPred::*;
        let head = cx.an.header(l);
        if self.invariant(cx, a, l) {
            (a, b, p) = (b, a, p.swapped());
        }
        if !self.invariant(cx, b, l) {
            // Two that move: their distance does.
            let ((_, _), (_, _)) = (self.affine_in(a, head)?, self.affine_in(b, head)?);
            if !matches!(p, Eq | Ne) {
                // i < j as i - j < 0, exact when both are small numbers of the same sign.
                let (ra, rb) = (self.range(cx, a), self.range(cx, b));
                let ok = self.node(a).flags.has(Nw::NSW) && self.node(b).flags.has(Nw::NSW) && ra.nonneg() && rb.nonneg();
                if !ok {
                    return None;
                }
                p = match p {
                    Ult => Slt,
                    Ule => Sle,
                    Ugt => Sgt,
                    Uge => Sge,
                    p => p,
                };
                let bits = self.bits(a);
                let (na, nb) = (*self.node(a), *self.node(b));
                let s = self.sub(cx, Ex(na.a), Ex(nb.a));
                let t = self.sub(cx, Ex(na.b), Ex(nb.b));
                a = self.rec(cx, s, t, head, Nw::NSW);
                b = self.konst(cx, 0, bits);
            } else {
                a = self.sub(cx, a, b);
                b = self.konst(cx, 0, self.bits(a));
            }
        }
        let bits = self.bits(a);
        let Some((mut start, mut step)) = self.affine_in(a, head) else {
            // Nothing moves: it leaves at once, or never.
            return (self.invariant(cx, a, l) && self.known(cx, p, a, b, head) == Some(false)).then(|| self.konst(cx, 0, 32));
        };
        let mut fl = self.node(a).flags;
        if p == Eq {
            // It moves, so it is equal once at most.
            let away = self.known(cx, Ne, start, b, head) == Some(true);
            return away.then(|| self.konst(cx, 0, 32));
        }
        if p == Ne {
            let k = self.as_sconst(step)?;
            let up = k > 0;
            let dist = if up { self.sub(cx, b, start) } else { self.sub(cx, start, b) };
            let n = k.unsigned_abs();
            if n == 1 {
                return Some(dist);
            }
            let z = n.trailing_zeros() as u8;
            if self.node(dist).tz >= z {
                if n.is_power_of_two() {
                    let d = self.konst(cx, n, bits);
                    return Some(self.udiv(cx, dist, d));
                }
                if let Some(d) = self.as_const(dist) {
                    // Solves n × count = d modulo 2^bits.
                    let (odd, m) = (n >> z, mask(bits - z));
                    let mut inv = odd;
                    for _ in 0..5 {
                        inv = inv.wrapping_mul(2u64.wrapping_sub(odd.wrapping_mul(inv)));
                    }
                    return Some(self.konst(cx, (d >> z).wrapping_mul(inv) & m, bits));
                }
            }
            // Going past the bound would end in poison, so it is met exactly, if nothing else can stop the loop.
            let exact = if up { Nw::NUW | Nw::NSW | Nw::NW } else { Nw::NSW | Nw::NW };
            if sole && fl.any(exact) && no_way_out(cx, l) {
                let d = self.konst(cx, n, bits);
                return Some(self.udiv(cx, dist, d));
            }
            return None;
        }
        // Everything as "goes up while less than"; -1 - x turns both orders around.
        let down = matches!(p, Ugt | Uge | Sgt | Sge);
        if down {
            (start, step, b) = (self.not(cx, start), self.neg(cx, step), self.not(cx, b));
            p = p.swapped();
            fl = fl.without(Nw::NUW);
            if fl.has(Nw::NSW) && self.node(start).range.nonneg() && self.node(step).range.nonneg() {
                fl |= Nw::NUW;
            }
        }
        let signed = p.is_signed();
        let (lt, le) = if signed { (Slt, Sle) } else { (Ult, Ule) };
        let st = self.range(cx, step);
        let least = if signed { st.smin().max(0) as u64 } else { st.umin() };
        if least == 0 {
            return None;
        }
        let top = if signed { smax_of(bits) as u64 } else { mask(bits) };
        let most = if signed { st.smax() as u64 } else { st.umax() };
        let rb = self.range_at(cx, b, head);
        let bmax = if signed { rb.smax().max(0) as u64 } else { rb.umax() };
        let exact = fl.has(if signed { Nw::NSW } else { Nw::NUW });
        // Can it step over the bound and come back around?
        let limit = top - (most - 1).min(top);
        if p == le {
            if !exact && bmax >= limit {
                return None;
            }
            let prev = self.sub(cx, start, step);
            // First k with prev + (k + 1) × step > b.
            if self.known(cx, le, prev, start, head) == Some(true) {
                let hi = if self.known(cx, le, prev, b, head) == Some(true) {
                    b
                } else {
                    self.minmax(cx, if signed { Ek::SMax } else { Ek::UMax }, b, prev)
                };
                let d = self.sub(cx, hi, prev);
                return Some(self.udiv(cx, d, step));
            }
            if self.known(cx, le, start, b, head) == Some(true) {
                let d = self.sub(cx, b, start);
                let d = self.udiv(cx, d, step);
                return Some(self.add_const(cx, d, 1));
            }
            return None;
        }
        if !exact && most > 1 && bmax > limit {
            return None;
        }
        // The value before the first one is below the bound (a guard before a rotated loop):
        // first k with prev + (k + 1) × step ≥ b.
        let prev = self.sub(cx, start, step);
        if self.known(cx, lt, prev, b, head) == Some(true) && self.known(cx, le, prev, start, head) == Some(true) {
            let d = self.sub(cx, b, prev);
            if most == 1 {
                return Some(self.add_const(cx, d, -1));
            }
            let d = self.add_const(cx, d, -1);
            return Some(self.udiv(cx, d, step));
        }
        let hi = if self.known(cx, le, start, b, head) == Some(true) {
            b
        } else if down {
            // -1 - min(x, y), to keep the original bounds readable.
            let (x, y) = (self.not(cx, b), self.not(cx, start));
            let m = self.minmax(cx, if signed { Ek::SMin } else { Ek::UMin }, x, y);
            self.not(cx, m)
        } else {
            self.minmax(cx, if signed { Ek::SMax } else { Ek::UMax }, b, start)
        };
        let d = self.sub(cx, hi, start);
        if most == 1 {
            return Some(d);
        }
        // ceil(d / step)
        if self.range(cx, d).umax() <= mask(bits) - (most - 1) {
            let m1 = self.add_const(cx, step, -1);
            let d = self.add(cx, d, m1, Nw::NUW);
            return Some(self.udiv(cx, d, step));
        }
        let one = self.konst(cx, 1, bits);
        let any = self.minmax(cx, Ek::UMin, d, one);
        let less = self.sub(cx, d, any);
        let q = self.udiv(cx, less, step);
        Some(self.add(cx, q, any, Nw::NONE))
    }

    // ---- values at a given iteration ----

    /// The value of a Rec at iteration `n` (from 0; an unsigned number of any width).
    pub fn eval_at(&mut self, cx: Cx, r: Ex, n: Ex) -> Option<Ex> {
        let node = *self.node(r);
        if node.kind != Ek::Rec {
            return None;
        }
        let bits = node.bits;
        let (start, step) = (Ex(node.a), Ex(node.b));
        if let Some((s, t, _)) = self.as_affine(r) {
            let n = self.resize(cx, n, bits, false);
            let d = self.mul(cx, t, n, Nw::NONE);
            return Some(self.add(cx, s, d, Nw::NONE));
        }
        // start + n × t + n (n - 1) / 2 × u, where the half is exact: (n / 2) × (2 × ((n - 1) / 2) + 1)
        let (t, u, _) = self.as_affine(step)?;
        let nb = self.bits(n);
        let two = self.konst(cx, 2, nb);
        let half = self.udiv(cx, n, two);
        let n1 = self.add_const(cx, n, -1);
        let h1 = self.udiv(cx, n1, two);
        let odd = self.scale(cx, h1, 2, Nw::NONE);
        let odd = self.add_const(cx, odd, 1);
        let (half, odd, n) =
            (self.resize(cx, half, bits, false), self.resize(cx, odd, bits, false), self.resize(cx, n, bits, false));
        let pairs = self.mul(cx, half, odd, Nw::NONE);
        let x = self.mul(cx, pairs, u, Nw::NONE);
        let y = self.mul(cx, n, t, Nw::NONE);
        let r = self.add(cx, x, y, Nw::NONE);
        Some(self.add(cx, start, r, Nw::NONE))
    }
    /// The value an expression of loop `l` has once the loop is over, or `None` when it depends on more than counters.
    pub fn at_exit(&mut self, cx: Cx, e: Ex, l: u32) -> Option<Ex> {
        let n = self.trip(cx, l).exact?;
        self.replace_recs(cx, e, l, n)
    }
    /// The value of an expression at iteration `n` of loop `l`.
    pub fn replace_recs(&mut self, cx: Cx, e: Ex, l: u32, n: Ex) -> Option<Ex> {
        if self.invariant(cx, e, l) {
            return Some(e);
        }
        let node = *self.node(e);
        match node.kind {
            Ek::Rec if node.head == cx.an.header(l) => self.eval_at(cx, e, n),
            Ek::Sum => {
                let mut r = self.konst(cx, node.k, node.bits);
                for i in 0..node.b as usize {
                    let (c, t) = self.terms(e)[i];
                    let t = self.replace_recs(cx, t, l, n)?;
                    let t = self.scale(cx, t, c, Nw::NONE);
                    r = self.add(cx, r, t, Nw::NONE);
                }
                Some(r)
            }
            Ek::Trunc | Ek::ZExt | Ek::SExt => {
                let x = self.replace_recs(cx, Ex(node.a), l, n)?;
                Some(match node.kind {
                    Ek::Trunc => self.trunc(cx, x, node.bits),
                    Ek::ZExt => self.zext(cx, x, node.bits),
                    _ => self.sext(cx, x, node.bits),
                })
            }
            Ek::UMin | Ek::UMax | Ek::SMin | Ek::SMax | Ek::UDiv => {
                let x = self.replace_recs(cx, Ex(node.a), l, n)?;
                let y = self.replace_recs(cx, Ex(node.b), l, n)?;
                Some(if node.kind == Ek::UDiv { self.udiv(cx, x, y) } else { self.minmax(cx, node.kind, x, y) })
            }
            _ => None,
        }
    }

    // ---- memory ----

    /// The address `ptr` as a function of the iterations of the loops around it. Always answers: what is not linear in a loop
    /// stays in `base` (test it with [`Scev::invariant`]).
    pub fn access(&mut self, cx: Cx, ptr: Val) -> Access {
        let mut e = self.of(cx, ptr);
        let mut strides = Vec::new();
        while let Some((start, step, head)) = self.as_affine(e) {
            strides.push((head, step));
            e = start;
        }
        Access { base: e, strides }
    }
    /// Cuts an address in object + constant + rest.
    pub fn split_base(&mut self, cx: Cx, e: Ex) -> Base {
        let n = *self.node(e);
        let zero = |s: &mut Scev| s.konst(cx, 0, 64);
        match n.kind {
            Ek::Unknown | Ek::Sym if n.ptr => Base { object: e, disp: 0, rest: zero(self) },
            Ek::Sum if n.ptr => {
                let mut object = Ex::NONE;
                let mut several = false;
                for &(c, t) in self.terms(e) {
                    if self.node(t).ptr {
                        several |= object != Ex::NONE || c != 1 || !matches!(self.kind(t), Ek::Unknown | Ek::Sym);
                        object = t;
                    }
                }
                if several {
                    return Base { object: Ex::NONE, disp: 0, rest: e };
                }
                let rest = self.sub(cx, e, object);
                let k = if self.kind(rest) == Ek::Sum { self.node(rest).k } else { self.as_const(rest).unwrap_or(0) };
                let rest = self.add_const(cx, rest, (k as i64).wrapping_neg());
                Base { object, disp: k as i64, rest }
            }
            _ => Base { object: Ex::NONE, disp: 0, rest: e },
        }
    }
}

/// `c` being `truth` means both of these are: an And that is true, an Or that is false, or their Select forms.
pub(crate) fn both_of(f: &Func, c: Val, truth: bool) -> Option<(Val, Val)> {
    let i = f.inst(c);
    if i.ty != zeus_ir::Ty::I1 {
        return None;
    }
    match i.op {
        Op::And if truth => Some((i.va(), i.vb())),
        Op::Or if !truth => Some((i.va(), i.vb())),
        Op::Select if truth && f.as_iconst(i.vc()) == Some(0) => Some((i.va(), i.vb())),
        Op::Select if !truth && f.as_iconst(i.vb()) == Some(1) => Some((i.va(), i.vc())),
        _ => None,
    }
}

/// Can nothing but its branches end this loop? (Calls that may not come back, throw or exit.)
pub(crate) fn no_way_out(cx: Cx, l: u32) -> bool {
    let mut left = 400;
    cx.an.loops.loops[l as usize].blocks.iter().all(|&b| {
        cx.f.block_insts(b).all(|v| {
            left -= 1;
            left > 0 && always_goes_on(cx.ctx, cx.f, v)
        })
    })
}

/// Does what follows this instruction always run once it did? (Branches do go on.)
pub fn always_goes_on(ctx: &zeus_ir::Ctx, f: &Func, v: Val) -> bool {
    use zeus_ir::FnAttr;
    let i = f.inst(v);
    match i.op {
        Op::Call => {
            let a = zeus_opt::alias::call_attrs(ctx, f, v);
            a.has(FnAttr::NOUNWIND | FnAttr::WILLRETURN) && !a.has(FnAttr::NORETURN)
        }
        Op::Asm => i.call_attrs().has(FnAttr::NOUNWIND | FnAttr::WILLRETURN) && !i.call_attrs().any(FnAttr::NORETURN),
        Op::Invoke | Op::Resume | Op::Unreachable | Op::Ret => false,
        Op::Load | Op::Store => !i.flags.has(Fl::VOLATILE),
        Op::Intrin => !matches!(
            Intrinsic::from(i.sub),
            Intrinsic::Trap | Intrinsic::UbsanTrap | Intrinsic::DebugTrap | Intrinsic::LongJmp | Intrinsic::SetJmp
        ),
        _ => true,
    }
}

/// A header phi whose value at the next iteration is itself plus steps.
struct Recurrence {
    start: Val,
    /// Where the start comes from.
    from: Block,
    /// (factor, value or NONE for 1, flags of the addition)
    steps: Vec<(i64, Val, Nw)>,
}

fn recurrence(cx: Cx, phi: Val) -> Option<Recurrence> {
    let f = cx.f;
    let h = f.block_of(phi);
    let l = cx.an.loops.of.get(h.ix()).copied().unwrap_or(NO_LOOP);
    if l == NO_LOOP || cx.an.header(l) != h {
        return None;
    }
    let latch = cx.an.latch(l)?;
    let from = cx.an.entering(l)?;
    if f.inst(phi).b != 2 {
        return None;
    }
    let (start, back) = (f.phi_from(phi, from)?, f.phi_from(phi, latch)?);
    let bits = f.ty(phi).bits();
    let mut r = Recurrence { start, from, steps: Vec::new() };
    let mut x = back;
    // Everything here is computed modulo 2^bits, so wider detours are fine.
    let mut wide = false;
    for _ in 0..24 {
        if x == phi {
            return (!r.steps.is_empty()).then_some(r);
        }
        let i = *f.inst(x);
        if !cx.an.defined_in(f, x, l) {
            return None;
        }
        let nw = if wide { Nw::NONE } else { Nw(i.flags.0 & 3) };
        match i.op {
            Op::Add | Op::Or if i.op == Op::Add || i.flags.has(Fl::DISJOINT) => {
                let nw = if i.op == Op::Or { Nw::NONE } else { nw };
                let left = leads_to(cx, i.va(), phi, l);
                if left == leads_to(cx, i.vb(), phi, l) {
                    return None;
                }
                let (next, step) = if left { (i.va(), i.vb()) } else { (i.vb(), i.va()) };
                r.steps.push((1, step, nw));
                x = next;
            }
            Op::Sub => {
                r.steps.push((-1, i.vb(), nw));
                x = i.va();
            }
            Op::Gep => {
                let inb = i.flags.has(Fl::INBOUNDS);
                let w = Nw((inb as u8 * Nw::NW.0) | (i.flags.0 & Fl::NUW.0));
                if i.vb().is_some() {
                    r.steps.push((i.sub as i64, i.vb(), w));
                }
                if i.disp() != 0 || i.vb().is_none() {
                    r.steps.push((i.disp() as i64, Val::NONE, w));
                }
                x = i.va();
            }
            Op::Trunc if f.ty(i.va()).bits() <= 64 => {
                wide = true;
                x = i.va();
            }
            Op::ZExt | Op::SExt if f.ty(i.va()).bits() >= bits => x = i.va(),
            // A copy.
            Op::Phi if f.block_of(x) != h => x = same_input(cx, x)?,
            _ => return None,
        }
        if f.ty(x).bits() < bits {
            return None;
        }
    }
    None
}

/// Does `v` come from `phi` through additions?
fn leads_to(cx: Cx, v: Val, phi: Val, l: u32) -> bool {
    let mut x = v;
    for _ in 0..12 {
        if x == phi {
            return true;
        }
        if !cx.an.defined_in(cx.f, x, l) {
            return false;
        }
        let i = cx.f.inst(x);
        x = match i.op {
            Op::Add | Op::Or => {
                // The side that is not a constant; both could: look at the direct ones only.
                if i.vb() == phi || i.va() == phi {
                    return true;
                }
                if cx.an.defined_in(cx.f, i.va(), l) { i.va() } else { i.vb() }
            }
            Op::Sub | Op::Gep | Op::Trunc | Op::ZExt | Op::SExt => i.va(),
            Op::Phi if cx.f.block_of(x) != cx.f.block_of(phi) => match same_input(cx, x) {
                Some(v) => v,
                None => return false,
            },
            _ => return false,
        };
    }
    false
}

/// The value all the inputs of a phi share, when it is available there.
fn same_input(cx: Cx, phi: Val) -> Option<Val> {
    let mut it = cx.f.phi_pairs(phi).map(|p| p.0).filter(|&v| v != phi);
    let v = it.next()?;
    let b = cx.f.block_of(v);
    (it.all(|o| o == v) && (b.is_none() || cx.an.dom.dominates(b, cx.f.block_of(phi)))).then_some(v)
}

/// The result of an arithmetic operation that also reports overflow.
fn checked_arith(f: &Func, v: Val) -> Option<(Op, Val, Val)> {
    let i = f.inst(v);
    if i.op != Op::ExtractValue || i.b != 0 || f.op(i.va()) != Op::Intrin {
        return None;
    }
    let op = match Intrinsic::from(f.inst(i.va()).sub) {
        Intrinsic::SAddO | Intrinsic::UAddO => Op::Add,
        Intrinsic::SSubO | Intrinsic::USubO => Op::Sub,
        Intrinsic::SMulO | Intrinsic::UMulO => Op::Mul,
        _ => return None,
    };
    let a = f.args(i.va());
    Some((op, a[0], a[1]))
}

/// `a < b ? a : b` and its seven sisters.
fn select_minmax(f: &Func, v: Val) -> Option<(Ek, Val, Val)> {
    let i = f.inst(v);
    let c = f.inst(i.va());
    if c.op != Op::ICmp {
        return None;
    }
    let p = if c.va() == i.vb() && c.vb() == i.vc() {
        c.ipred()
    } else if c.va() == i.vc() && c.vb() == i.vb() {
        c.ipred().swapped()
    } else {
        return None;
    };
    use IPred::*;
    let k = match p {
        Ult | Ule => Ek::UMin,
        Ugt | Uge => Ek::UMax,
        Slt | Sle => Ek::SMin,
        Sgt | Sge => Ek::SMax,
        _ => return None,
    };
    Some((k, i.vb(), i.vc()))
}

/// Range and trailing zeros of a value taken as a leaf.
pub(crate) fn leaf_facts(cx: Cx, v: Val, bits: u8) -> (Range, u8) {
    let f = cx.f;
    let i = f.inst(v);
    let full = Range::full(bits);
    let r = match i.op {
        Op::And => match (f.as_iconst(i.vb()), f.as_iconst(i.va())) {
            (Some(m), _) | (_, Some(m)) => return (Range { lo: 0, hi: m, bits }, m.trailing_zeros().min(bits as u32) as u8),
            _ => full,
        },
        Op::URem => f.as_iconst(i.vb()).filter(|&d| d > 0).map_or(full, |d| Range { lo: 0, hi: d - 1, bits }),
        Op::SRem => match f.as_sconst(i.vb()) {
            Some(d) if d != 0 => {
                let m = d.unsigned_abs() as i128 - 1;
                Range::signed(-m, m, bits)
            }
            _ => full,
        },
        Op::UDiv => f.as_iconst(i.vb()).filter(|&d| d > 0).map_or(full, |d| Range { lo: 0, hi: mask(bits) / d, bits }),
        Op::LShr => {
            f.as_iconst(i.vb()).filter(|&s| s < bits as u64).map_or(full, |s| Range { lo: 0, hi: mask(bits) >> s, bits })
        }
        Op::Select => match (f.as_iconst(i.vb()), f.as_iconst(i.vc())) {
            (Some(a), Some(b)) => Range::one(a, bits).or(Range::one(b, bits)),
            _ => full,
        },
        Op::Phi if i.b <= 8 && f.phi_pairs(v).all(|p| f.as_iconst(p.0).is_some()) => {
            let mut it = f.phi_pairs(v).map(|p| Range::one(f.as_iconst(p.0).unwrap(), bits));
            let first = it.next().unwrap_or(full);
            it.fold(first, Range::or)
        }
        Op::Intrin => match Intrinsic::from(i.sub) {
            Intrinsic::Ctpop | Intrinsic::Ctlz | Intrinsic::Cttz => Range { lo: 0, hi: (bits as u64).min(mask(bits)), bits },
            Intrinsic::UCmp | Intrinsic::SCmp if bits > 1 => Range::signed(-1, 1, bits),
            _ => full,
        },
        Op::Alloca => return (Range { lo: 1, hi: mask(64), bits }, i.sub.min(16) as u8),
        Op::Param => {
            let p = cx.ctx.get_sig(f.sig).attr(i.a as usize);
            if f.ty(v).is_ptr() {
                use zeus_ir::ParamAttr;
                let r = if p.attrs.has(ParamAttr::NONNULL) || p.size > 0 { Range { lo: 1, hi: mask(64), bits } } else { full };
                return (r, p.align.min(16));
            }
            full
        }
        _ => full,
    };
    (r, 0)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::an::Analyses;
    use zeus_ir::{Ctx, Inst, Sig, Ty};

    /// `if (n > 0) do { p[i * 8 + 16] ... } while (++i < n)` with a 32-bit counter, and the expressions a pass wants.
    #[test]
    fn rotated_loop() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I32, Ty::PTR].into(), ..Default::default() });
        let mut f = Func::new(&ctx, Sym(0), sig);
        let (n, p) = (Val(0), Val(1));
        let (e, ph, h, x) = (f.add_block(), f.add_block(), f.add_block(), f.add_block());
        let (zero, one) = (f.iconst(Ty::I32, 0), f.iconst(Ty::I32, 1));
        let g = f.push(e, Inst::icmp(IPred::Sgt, n, zero));
        f.push(e, Inst::cond_br(g, ph, x));
        f.push(ph, Inst::br(h));
        let i = f.phi(Ty::I32, &[(zero, ph), (zero, h)]);
        let i = f.push(h, i);
        let w = f.push(h, Inst::un(Op::SExt, Ty::I64, i));
        let a = f.push(h, Inst::gep(p, w, 8, 16).with(Fl::INBOUNDS));
        let i1 = f.push(h, Inst::bin(Op::Add, Ty::I32, i, one).with(Fl::NSW));
        let at = f.inst(i).a as usize;
        f.extra[at + 2] = i1.0;
        let c = f.push(h, Inst::icmp(IPred::Slt, i1, n));
        f.push(h, Inst::cond_br(c, h, x));
        f.push(x, Inst::ret(Val::NONE));
        let an = Analyses::new(&f);
        let cx = Cx { ctx: &ctx, f: &f, an: &an };
        let mut se = Scev::default();
        se.reset(&f);
        assert_eq!(an.preheader(0), Some(ph));
        let e = se.of(cx, a);
        assert_eq!(se.show(e), "{(16 + v1)<nuw><nw>,+,8}<b2><nuw><nw>");
        let t = se.trip(cx, 0).clone();
        assert_eq!(se.show(t.exact.unwrap()), "(-1 + v0)");
        assert_eq!(t.max, Some(0x7fff_fffe));
        let (iv, n) = (se.of(cx, i), se.of(cx, n));
        assert_eq!(se.known_in_loop(cx, IPred::Slt, iv, n, 0), Some(true));
        assert_eq!(se.known_in_loop(cx, IPred::Ult, iv, n, 0), Some(true));
        let last = se.at_exit(cx, iv, 0).unwrap();
        assert_eq!(se.show(last), "(-1 + v0)");
        let acc = se.access(cx, a);
        assert_eq!(se.split_base(cx, acc.base).disp, 16);
    }

    /// `for (i = 0; i != 100; i += 3)` wraps around, `x = 1; do x *= 3 while (x < 1000)` is run.
    #[test]
    fn odd_counts() {
        for (step, mul, p, bound, want) in [(3, false, IPred::Ne, 99, 33), (3, false, IPred::Ne, 100, 0xaaaa_aacc), (3, true, IPred::Ult, 1000, 7)] {
            let mut ctx = Ctx::default();
            let sig = ctx.sig(Sig::default());
            let mut f = Func::new(&ctx, Sym(0), sig);
            let (e, h, l, x) = (f.add_block(), f.add_block(), f.add_block(), f.add_block());
            let (s, k, b) = (f.iconst(Ty::I32, mul as u64), f.iconst(Ty::I32, step), f.iconst(Ty::I32, bound));
            f.push(e, Inst::br(h));
            let i = f.phi(Ty::I32, &[(s, e), (s, l)]);
            let i = f.push(h, i);
            let c = f.push(h, Inst::icmp(p, i, b));
            f.push(h, Inst::cond_br(c, l, x));
            let j = f.push(l, Inst::bin(if mul { Op::Mul } else { Op::Add }, Ty::I32, i, k));
            f.push(l, Inst::br(h));
            f.push(x, Inst::ret(Val::NONE));
            let at = f.inst(i).a as usize;
            f.extra[at + 2] = j.0;
            let an = Analyses::new(&f);
            let cx = Cx { ctx: &ctx, f: &f, an: &an };
            let mut se = Scev::default();
            se.reset(&f);
            assert_eq!(se.trip(cx, 0).max, Some(want));
        }
    }
}
