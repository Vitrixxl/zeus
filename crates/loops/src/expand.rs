//! Turns expressions back into instructions.
use crate::an::{Analyses, Cx};
use crate::expr::{Ek, Ex, Scev};
use zeus_ir::{Block, Ctx, Fl, Func, Inst, Intrinsic, Op, Sym, Ty, Val, sext};
use zeus_opt::simplify::emit;

/// Is `v` computed before the instruction `at`, on every path?
pub fn available(cx: Cx, v: Val, at: Val) -> bool {
    let (b, t) = (cx.f.block_of(v), cx.f.block_of(at));
    if b.is_none() {
        return cx.f.op(v).is_global();
    }
    if b != t {
        return cx.an.dom.dominates(b, t);
    }
    if v == at {
        return false;
    }
    if cx.f.next(at).is_none() || cx.f.op(v) == Op::Phi && cx.f.op(at) != Op::Phi {
        return true;
    }
    let mut x = cx.f.next(v);
    for _ in 0..256 {
        if x == at {
            return true;
        }
        if x.is_none() {
            return false;
        }
        x = cx.f.next(x);
    }
    false
}

impl Scev {
    /// Can [`Scev::expand`] compute it right before `at`, without a trap?
    pub fn can_expand(&mut self, cx: Cx, e: Ex, at: Val) -> bool {
        let mut divisors = Vec::new();
        let mut ok = !self.node(e).ptr || self.one_pointer(e);
        self.walk(e, &mut |e, n| {
            match n.kind {
                Ek::Unknown => ok &= available(cx, Val(n.a), at),
                Ek::UDiv => divisors.push(Ex(n.b)),
                Ek::Rec => {
                    let l = cx.an.loop_at(n.head);
                    ok &= cx.an.loops.contains(l, cx.f.block_of(at))
                        && cx.an.preheader(l).is_some()
                        && cx.an.latch(l).is_some()
                        && self.as_affine(e).is_some();
                }
                _ => {}
            }
            ok
        });
        ok && divisors.into_iter().all(|d| {
            let b = cx.f.block_of(at);
            self.range_at(cx, d, b).umin() > 0
        })
    }
    /// Is it one pointer plus an offset, so that what is made still says which object it is in?
    fn one_pointer(&self, e: Ex) -> bool {
        let n = self.node(e);
        match n.kind {
            Ek::Unknown | Ek::Sym => true,
            Ek::Sum => {
                let mut it = self.terms(e).iter().filter(|t| self.node(t.1).ptr);
                it.next().is_some_and(|t| t.0 == 1 && self.one_pointer(t.1)) && it.next().is_none()
            }
            Ek::Rec => self.one_pointer(Ex(n.a)),
            _ => false,
        }
    }
    /// About how many instructions it takes, with nothing reused. A multiplication counts for 2, a division by a variable for 20.
    pub fn cost(&self, e: Ex) -> u32 {
        let n = self.node(e);
        let sum = |x: Ex, y: Ex| self.cost(x) + self.cost(y);
        match n.kind {
            Ek::Const | Ek::Unknown | Ek::Sym => 0,
            Ek::Sum => {
                let k = (n.k != 0) as u32;
                let of = |c: u64| match sext(c, n.bits as u32) {
                    1 | -1 => 0,
                    c if c.unsigned_abs().is_power_of_two() => 1,
                    _ => 2,
                };
                self.terms(e).iter().map(|t| of(t.0) + self.cost(t.1) + 1).sum::<u32>() + k - 1
            }
            Ek::Prod => self.terms(e).iter().map(|t| 2 * t.0.min(100) as u32 + self.cost(t.1)).sum::<u32>() - 2,
            Ek::UDiv => {
                let d = match self.as_const(Ex(n.b)) {
                    Some(c) if c.is_power_of_two() => 1,
                    Some(_) => 5,
                    None => 20,
                };
                d + sum(Ex(n.a), Ex(n.b))
            }
            Ek::UMin | Ek::UMax | Ek::SMin | Ek::SMax => 2 + sum(Ex(n.a), Ex(n.b)),
            Ek::Trunc => self.cost(Ex(n.a)),
            Ek::ZExt | Ek::SExt => 1 + self.cost(Ex(n.a)),
            Ek::Rec => 2 + sum(Ex(n.a), Ex(n.b)),
        }
    }
    /// The end of the farthest block, out of the loops around `at`, where `e` can be computed as well.
    pub fn outermost(&mut self, cx: Cx, e: Ex, mut at: Val) -> Val {
        loop {
            let b = cx.f.block_of(at);
            let l = cx.an.loops.of.get(b.ix()).copied().unwrap_or(crate::NO_LOOP);
            if l == crate::NO_LOOP || !self.invariant(cx, e, l) {
                return at;
            }
            let Some(p) = cx.an.preheader(l) else { return at };
            let up = cx.f.term(p);
            if !self.can_expand(cx, e, up) {
                return at;
            }
            at = up;
        }
    }
    /// Computes `e` before the instruction `at`, as a value of type `ty` (an integer of that width, or a pointer). Check
    /// [`Scev::can_expand`] first. `an` must describe `f` (new instructions are fine, not new blocks).
    pub fn expand(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, e: Ex, ty: Ty, at: Val) -> Val {
        let made = self.shared.take();
        let keep = made.is_some();
        let mut x = Expander { se: self, ctx, an, made: made.unwrap_or_default() };
        let v = x.typed(f, e, ty, at);
        let made = std::mem::take(&mut x.made);
        self.shared = keep.then_some(made);
        v
    }
    /// From now on and until it is called with `false`, what is computed at a place serves again for what comes later at this place. Nothing
    /// may be removed meanwhile.
    pub(crate) fn share(&mut self, on: bool) {
        self.shared = on.then(Vec::new);
    }
    /// A new counter in the header of the loop of an affine Rec: (its phi, its value after the step, computed in the latch).
    pub fn expand_rec(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, e: Ex) -> (Val, Val) {
        Expander { se: self, ctx, an, made: Vec::new() }.rec(f, e)
    }
}

struct Expander<'a> {
    se: &'a mut Scev,
    ctx: &'a Ctx,
    an: &'a Analyses,
    /// What this expansion already made at a place.
    made: Vec<(Ex, Val, Val)>,
}

impl Expander<'_> {
    fn typed(&mut self, f: &mut Func, e: Ex, ty: Ty, at: Val) -> Val {
        let v = self.value(f, e, at);
        self.convert(f, v, ty, at)
    }
    fn convert(&mut self, f: &mut Func, v: Val, ty: Ty, at: Val) -> Val {
        let from = f.ty(v);
        if from == ty {
            return v;
        }
        if let Some(k) = f.as_iconst(v) {
            return f.iconst(ty, k);
        }
        let op = if ty.is_ptr() { Op::IntToPtr } else { Op::PtrToInt };
        emit(self.ctx, f, at, Inst::un(op, ty, v))
    }
    fn int(&mut self, f: &mut Func, e: Ex, at: Val) -> Val {
        let ty = Ty::int(self.se.bits(e) as u32);
        self.typed(f, e, ty, at)
    }
    /// A pointer when the expression has one, else an integer.
    fn value(&mut self, f: &mut Func, e: Ex, at: Val) -> Val {
        let n = *self.se.node(e);
        let ty = Ty::int(n.bits as u32);
        match n.kind {
            Ek::Const => return f.iconst(ty, n.k),
            Ek::Unknown => return Val(n.a),
            Ek::Sym => return f.sym_addr(Sym(n.a), 0),
            _ => {}
        }
        if let Some(m) = self.made.iter().find(|m| m.0 == n.bare && m.1 == at) {
            return m.2;
        }
        if let Some(v) = self.reuse(f, e, at) {
            return v;
        }
        let v = match n.kind {
            Ek::Sum => self.sum(f, e, at),
            Ek::Prod => {
                let mut r = Val::NONE;
                for i in 0..n.b as usize {
                    let (p, t) = self.se.terms(e)[i];
                    let t = self.int(f, t, at);
                    // Square and multiply.
                    let (mut p, mut x) = (p, t);
                    loop {
                        if p & 1 != 0 {
                            r = if r.is_none() { x } else { emit(self.ctx, f, at, Inst::bin(Op::Mul, ty, r, x)) };
                        }
                        p >>= 1;
                        if p == 0 {
                            break;
                        }
                        x = emit(self.ctx, f, at, Inst::bin(Op::Mul, ty, x, x));
                    }
                }
                r
            }
            Ek::UDiv => {
                let (a, b) = (self.int(f, Ex(n.a), at), self.int(f, Ex(n.b), at));
                match f.as_iconst(b) {
                    Some(c) if c.is_power_of_two() => {
                        let s = f.iconst(ty, c.trailing_zeros() as u64);
                        emit(self.ctx, f, at, Inst::bin(Op::LShr, ty, a, s))
                    }
                    _ => emit(self.ctx, f, at, Inst::bin(Op::UDiv, ty, a, b)),
                }
            }
            Ek::UMin | Ek::UMax | Ek::SMin | Ek::SMax => {
                let (a, b) = (self.int(f, Ex(n.a), at), self.int(f, Ex(n.b), at));
                let g = match n.kind {
                    Ek::UMin => Intrinsic::UMin,
                    Ek::UMax => Intrinsic::UMax,
                    Ek::SMin => Intrinsic::SMin,
                    _ => Intrinsic::SMax,
                };
                let args = f.add_extra_vals(&[a, b]);
                let i = Inst { sub: g as u16, ..Inst::new(Op::Intrin, ty, args, 2, 0) };
                emit(self.ctx, f, at, i)
            }
            Ek::Trunc | Ek::ZExt | Ek::SExt => {
                let a = self.int(f, Ex(n.a), at);
                let op = match n.kind {
                    Ek::Trunc => Op::Trunc,
                    Ek::ZExt => Op::ZExt,
                    _ => Op::SExt,
                };
                emit(self.ctx, f, at, Inst::un(op, ty, a))
            }
            _ => {
                let made = self.made.iter().find(|m| m.0 == n.bare).map(|m| m.2);
                made.unwrap_or_else(|| self.rec(f, e).0)
            }
        };
        self.made.push((n.bare, at, v));
        v
    }
    fn sum(&mut self, f: &mut Func, e: Ex, at: Val) -> Val {
        let n = *self.se.node(e);
        let bits = n.bits as u32;
        let ty = Ty::int(bits);
        let mut terms: Vec<(i64, Ex)> = self.se.terms(e).iter().map(|t| (sext(t.0, bits), t.1)).collect();
        let k = sext(n.k, bits);
        let mut ptr = Val::NONE;
        if n.ptr
            && let Some(i) = terms.iter().position(|t| t.0 == 1 && self.se.node(t.1).ptr)
        {
            let p = terms.remove(i).1;
            // Symbol + constant is a constant.
            if self.se.kind(p) == Ek::Sym && terms.is_empty() {
                return f.sym_addr(Sym(self.se.node(p).a), k);
            }
            ptr = self.typed(f, p, Ty::PTR, at);
        }
        let near = ptr.is_some() && k as i32 as i64 == k;
        // A pointer takes what all factors have in common as the scale of its index.
        let gcd = |mut a: u64, mut b: u64| {
            while b != 0 {
                (a, b) = (b, a % b);
            }
            a
        };
        let mut scale = 1;
        if ptr.is_some() && !terms.is_empty() {
            let mut g = terms.iter().fold(0, |g, t| gcd(g, t.0.unsigned_abs()));
            if !near {
                g = gcd(g, k.unsigned_abs());
            }
            if g <= u16::MAX as u64 {
                scale = g as i64;
            }
        }
        // A term to start from that needs no negation, if there is one.
        if let Some(i) = terms.iter().position(|t| t.0 / scale == 1).or_else(|| terms.iter().position(|t| t.0 > 0)) {
            terms.swap(0, i);
        }
        let mut r = Val::NONE;
        for (c, t) in terms {
            let c = c / scale;
            let t = self.int(f, t, at);
            let (minus, a) = (c < 0 && r.is_some(), c.unsigned_abs());
            let t = if minus || c > 0 { self.times(f, ty, t, a, at) } else { self.times(f, ty, t, c as u64, at) };
            r = if r.is_none() {
                t
            } else {
                emit(self.ctx, f, at, Inst::bin(if minus { Op::Sub } else { Op::Add }, ty, r, t))
            };
        }
        let add_k = |s: &Self, f: &mut Func, r: Val, k: i64| {
            let k = f.iconst(ty, k as u64);
            if r.is_none() { k } else { emit(s.ctx, f, at, Inst::bin(Op::Add, ty, r, k)) }
        };
        if ptr.is_none() {
            return if k == 0 && r.is_some() { r } else { add_k(self, f, r, k) };
        }
        if near {
            let i = if r.is_some() { Inst::gep(ptr, r, scale as u16, k as i32) } else { Inst::offset(ptr, k as i32) };
            return emit(self.ctx, f, at, i);
        }
        let r = add_k(self, f, r, k / scale);
        emit(self.ctx, f, at, Inst::gep(ptr, r, scale as u16, 0))
    }
    fn times(&mut self, f: &mut Func, ty: Ty, v: Val, c: u64, at: Val) -> Val {
        if c == 1 {
            return v;
        }
        if sext(c, ty.bits()) == -1 {
            let zero = f.iconst(ty, 0);
            return emit(self.ctx, f, at, Inst::bin(Op::Sub, ty, zero, v));
        }
        let i = if c.is_power_of_two() {
            Inst::bin(Op::Shl, ty, v, f.iconst(ty, c.trailing_zeros() as u64))
        } else {
            Inst::bin(Op::Mul, ty, v, f.iconst(ty, c))
        };
        emit(self.ctx, f, at, i)
    }
    /// A value that already computes the same thing. Its flags go, as this use may not be one they were written for.
    fn reuse(&mut self, f: &mut Func, e: Ex, at: Val) -> Option<Val> {
        let v = *self.se.s.made_by.get(&self.se.node(e).bare)?;
        if v.ix() >= f.insts.len() || f.op(v) == Op::Nop || self.se.kind(e) == Ek::Rec {
            return None;
        }
        let cx = Cx { ctx: self.ctx, f, an: self.an };
        if !available(cx, v, at) || !Self::plain(self.se, f, v, 5) {
            return None;
        }
        Self::strip(self.se, f, v, 5);
        Some(v)
    }
    /// Are all instructions down to the leaves ones whose poison only comes from flags?
    fn plain(se: &Scev, f: &Func, v: Val, depth: u32) -> bool {
        if f.op(v).is_global() || se.value_is_leaf(v) {
            return true;
        }
        let ok = matches!(
            f.op(v),
            Op::Add | Op::Sub | Op::Mul | Op::And | Op::Xor | Op::Or | Op::Gep | Op::Trunc | Op::ZExt | Op::SExt | Op::PtrToInt
        ) || matches!(f.op(v), Op::Shl | Op::LShr) && f.as_iconst(f.inst(v).vb()).is_some();
        let mut all = ok && depth > 0;
        if all {
            f.each_operand(v, |o| all = all && Self::plain(se, f, o, depth - 1));
        }
        all
    }
    fn strip(se: &Scev, f: &mut Func, v: Val, depth: u32) {
        if f.op(v).is_global() || se.value_is_leaf(v) || depth == 0 {
            return;
        }
        // The disjointness of an Or is part of what it computes.
        if f.op(v) != Op::Or {
            f.inst_mut(v).flags = Fl::NONE;
        }
        let mut ops = [Val::NONE; 2];
        let mut n = 0;
        f.each_operand(v, |o| {
            if n < 2 {
                ops[n] = o;
                n += 1;
            }
        });
        for &o in &ops[..n] {
            Self::strip(se, f, o, depth - 1);
        }
    }
    fn rec(&mut self, f: &mut Func, e: Ex) -> (Val, Val) {
        let (start, step, head) = self.se.as_affine(e).expect("affine");
        let ptr = self.se.node(e).ptr;
        let ty = if ptr { Ty::PTR } else { Ty::int(self.se.bits(e) as u32) };
        let l = self.an.loop_at(head);
        let (pre, latch) = (self.an.preheader(l).expect("preheader"), self.an.latch(l).expect("latch"));
        let at = f.term(pre);
        let s = self.typed(f, start, ty, at);
        let by = self.int(f, step, at);
        let phi = f.phi(ty, &[(s, pre), (s, latch)]);
        let first = f.first(head);
        let phi = f.insert_before(first, phi);
        let next = if ptr {
            match f.as_sconst(by) {
                Some(k) if k as i32 as i64 == k => Inst::offset(phi, k as i32),
                _ => Inst::gep(phi, by, 1, 0),
            }
        } else {
            Inst::bin(Op::Add, ty, phi, by)
        };
        let next = f.insert_before(f.term(latch), next);
        set_phi_from(f, phi, latch, next);
        (phi, next)
    }
}

impl Scev {
    /// Was this value read as itself?
    fn value_is_leaf(&self, v: Val) -> bool {
        self.peek(v).is_none_or(|e| self.kind(e) == Ek::Unknown)
    }
}

/// Changes what a phi takes when coming from `pred`.
pub fn set_phi_from(f: &mut Func, phi: Val, pred: Block, v: Val) {
    let i = *f.inst(phi);
    for p in f.extra[i.a as usize..(i.a + 2 * i.b) as usize].as_chunks_mut::<2>().0 {
        if p[1] == pred.0 {
            p[0] = v.0;
        }
    }
}
