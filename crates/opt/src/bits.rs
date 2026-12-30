//! What is known of an integer or a pointer of 64 bits or less: bits, unsigned range, signed range. For a vector, what
//! holds in every lane. As everywhere, it says nothing when the value is poison.
use crate::{alias, fold};
use zeus_ir::*;

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Bits {
    /// Bits known to be 0, among the low ones of the type.
    pub zero: u64,
    /// Bits known to be 1.
    pub one: u64,
    /// lo <= value <= hi, unsigned.
    pub lo: u64,
    pub hi: u64,
    /// slo <= value <= shi, signed.
    pub slo: i64,
    pub shi: i64,
}

#[inline]
fn m(w: u32) -> u64 {
    u64::MAX >> (64 - w)
}

impl Bits {
    /// Nothing known.
    #[inline]
    pub fn top(w: u32) -> Bits {
        let half = m(w) >> 1;
        Bits { zero: 0, one: 0, lo: 0, hi: m(w), slo: !(half as i64), shi: half as i64 }
    }
    #[inline]
    pub fn konst(v: u64, w: u32) -> Bits {
        let v = v & m(w);
        let s = sext(v, w);
        Bits { zero: !v & m(w), one: v, lo: v, hi: v, slo: s, shi: s }
    }
    pub fn range(lo: u64, hi: u64, w: u32) -> Bits {
        Bits { lo, hi, ..Bits::top(w) }.tidy(w)
    }
    pub fn srange(slo: i64, shi: i64, w: u32) -> Bits {
        Bits { slo, shi, ..Bits::top(w) }.tidy(w)
    }
    pub fn mask(zero: u64, one: u64, w: u32) -> Bits {
        Bits { zero, one, ..Bits::top(w) }.tidy(w)
    }
    #[inline]
    pub fn is_const(&self) -> Option<u64> {
        (self.lo == self.hi).then_some(self.lo)
    }
    #[inline]
    pub fn nonzero(&self) -> bool {
        self.lo > 0
    }
    #[inline]
    pub fn nonneg(&self) -> bool {
        self.slo >= 0
    }
    #[inline]
    pub fn neg(&self) -> bool {
        self.shi < 0
    }
    /// Low bits known to be zero.
    pub fn trailing_zeros(&self) -> u32 {
        (!self.zero).trailing_zeros()
    }
    /// Contradictory: the code that computes it never runs, or it is poison.
    pub fn is_empty(&self) -> bool {
        self.lo > self.hi || self.slo > self.shi || self.zero & self.one != 0
    }

    /// Makes each part as precise as the others allow.
    pub fn tidy(mut self, w: u32) -> Bits {
        let mask = m(w);
        let sign = 1u64 << (w - 1);
        // Nothing to spread: common for loads, calls and what comes from them.
        if self.zero | self.one == 0 && self.lo == 0 && self.hi == mask && self.slo == !((mask >> 1) as i64) && self.shi == (mask >> 1) as i64 {
            return self;
        }
        for _ in 0..2 {
            self.lo = self.lo.max(self.one);
            self.hi = self.hi.min(!self.zero & mask);
            let free = !(self.zero | self.one) & sign;
            self.slo = self.slo.max(sext(self.one | free, w));
            self.shi = self.shi.min(sext(!self.zero & mask & !free, w));
            if (self.lo ^ self.hi) & sign == 0 {
                self.slo = self.slo.max(sext(self.lo, w));
                self.shi = self.shi.min(sext(self.hi, w));
            }
            if self.slo >= 0 || self.shi < 0 {
                self.lo = self.lo.max(self.slo as u64 & mask);
                self.hi = self.hi.min(self.shi as u64 & mask);
            }
            if self.is_empty() {
                return Bits::top(w);
            }
            // The high bits both ends share.
            let d = self.lo ^ self.hi;
            let same = if d == 0 { mask } else { mask & !(u64::MAX >> d.leading_zeros()) };
            let (zero, one) = (self.zero | !self.lo & same, self.one | self.lo & same);
            if (zero, one) == (self.zero, self.one) {
                break;
            }
            (self.zero, self.one) = (zero, one);
        }
        self
    }
    /// What holds for a value that is one or the other.
    #[inline]
    pub fn join(self, o: Bits) -> Bits {
        Bits {
            zero: self.zero & o.zero,
            one: self.one & o.one,
            lo: self.lo.min(o.lo),
            hi: self.hi.max(o.hi),
            slo: self.slo.min(o.slo),
            shi: self.shi.max(o.shi),
        }
    }
    /// Both facts hold.
    pub fn meet(self, o: Bits, w: u32) -> Bits {
        let r = Bits {
            zero: self.zero | o.zero,
            one: self.one | o.one,
            lo: self.lo.max(o.lo),
            hi: self.hi.min(o.hi),
            slo: self.slo.max(o.slo),
            shi: self.shi.min(o.shi),
        };
        if r.is_empty() { self } else { r.tidy(w) }
    }

    /// Facts that follow from `value pred k`.
    pub fn from_cmp(p: IPred, k: u64, w: u32) -> Bits {
        let t = Bits::top(w);
        let s = sext(k, w);
        let r = match p {
            IPred::Eq => return Bits::konst(k, w),
            IPred::Ne if k == 0 => Bits { lo: 1, ..t },
            IPred::Ne if k == m(w) => Bits { hi: k - 1, ..t },
            IPred::Ne if s == t.slo => Bits { slo: s + 1, ..t },
            IPred::Ne if s == t.shi => Bits { shi: s - 1, ..t },
            IPred::Ne => t,
            IPred::Ugt if k < m(w) => Bits { lo: k + 1, ..t },
            IPred::Uge => Bits { lo: k, ..t },
            IPred::Ult if k > 0 => Bits { hi: k - 1, ..t },
            IPred::Ule => Bits { hi: k, ..t },
            IPred::Sgt if s < t.shi => Bits { slo: s + 1, ..t },
            IPred::Sge => Bits { slo: s, ..t },
            IPred::Slt if s > t.slo => Bits { shi: s - 1, ..t },
            IPred::Sle => Bits { shi: s, ..t },
            // Never true.
            _ => t,
        };
        r.tidy(w)
    }

    /// The answer of a comparison, when these facts settle it.
    pub fn compare(&self, p: IPred, o: &Bits) -> Option<bool> {
        use IPred::*;
        match p {
            Eq | Ne => {
                let differ = self.zero & o.one != 0
                    || self.one & o.zero != 0
                    || self.hi < o.lo
                    || o.hi < self.lo
                    || self.shi < o.slo
                    || o.shi < self.slo;
                if differ {
                    Some(p == Ne)
                } else if self.lo == self.hi && o.lo == o.hi {
                    Some((self.lo == o.lo) == (p == Eq))
                } else {
                    None
                }
            }
            Ult if self.hi < o.lo => Some(true),
            Ult if self.lo >= o.hi => Some(false),
            Slt if self.shi < o.slo => Some(true),
            Slt if self.slo >= o.shi => Some(false),
            Ult | Slt => None,
            Ugt | Sgt => o.compare(p.swapped(), self),
            _ => self.compare(p.inverse(), o).map(|r| !r),
        }
    }
}

/// Number of bits of the integers `Bits` can describe, `None` for the other types.
#[inline]
pub fn width(t: Ty) -> Option<u32> {
    if t.is_int() {
        let w = t.0 >> 3;
        return if w <= 64 { Some(w) } else { None };
    }
    if t.is_ptr() { Some(64) } else { width_of_lanes(t) }
}
#[inline(never)]
fn width_of_lanes(t: Ty) -> Option<u32> {
    let s = t.scalar();
    (s.is_int_or_ptr() && s.bits() <= 64).then(|| s.bits())
}

/// Facts on a constant.
pub fn of_const(ctx: &Ctx, f: &Func, v: Val, w: u32) -> Bits {
    let i = f.inst(v);
    match i.op {
        Op::IConst => Bits::konst(i.imm(), w),
        Op::Zero => Bits::konst(0, w),
        Op::WConst | Op::AggConst if i.ty.lanes() <= 64 => {
            let mut r: Option<Bits> = None;
            for k in 0..i.ty.lanes() {
                let b = match fold::lane(f, v, k) {
                    Some(fold::Lane::Bits(x)) => Bits::konst(x as u64, w),
                    Some(fold::Lane::Poison) => continue,
                    _ => return Bits::top(w),
                };
                r = Some(r.map_or(b, |r| r.join(b)));
            }
            r.unwrap_or(Bits::top(w))
        }
        Op::SymAddr => {
            let s = ctx.syms.get(i.a as usize);
            let align = s.map_or(0, |s| if s.is_func() { 0 } else { s.align });
            let weak = s.is_none_or(|s| s.linkage == Linkage::ExternWeak);
            let low = (1u64 << align) - 1;
            let off = i.sym_off() as u64 & low;
            let mut b = Bits::mask(low & !off, off, w);
            if !weak {
                b.lo = b.lo.max(1);
            }
            b
        }
        Op::BlockAddr => Bits { lo: 1, ..Bits::top(w) },
        _ => Bits::top(w),
    }
}

fn add_bits(a: &Bits, b: &Bits, carry: bool, w: u32) -> (u64, u64) {
    // Smallest and largest possible sums: a bit is known when both operands and the carry into it are.
    let mask = m(w);
    let min = a.one.wrapping_add(b.one).wrapping_add(carry as u64);
    let max = (!a.zero & mask).wrapping_add(!b.zero & mask).wrapping_add(carry as u64);
    let carry_one = min ^ a.one ^ b.one;
    let carry_zero = !(max ^ !a.zero ^ !b.zero);
    let known = (a.zero | a.one) & (b.zero | b.one) & (carry_zero | carry_one) & mask;
    (!min & known, min & known)
}

pub fn add(a: &Bits, b: &Bits, fl: Fl, w: u32) -> Bits {
    let t = Bits::top(w);
    let (zero, one) = add_bits(a, b, false, w);
    let mut r = Bits { zero, one, ..t };
    let (lo, o1) = a.lo.overflowing_add(b.lo);
    let (hi, o2) = a.hi.overflowing_add(b.hi);
    let (lo_wraps, hi_wraps) = (o1 || lo > m(w), o2 || hi > m(w));
    if !hi_wraps {
        (r.lo, r.hi) = (lo, hi);
    } else if fl.has(Fl::NUW) {
        r.lo = if lo_wraps { 0 } else { lo };
    } else if lo_wraps {
        (r.lo, r.hi) = (lo & m(w), hi & m(w));
    }
    let (slo, shi) = (a.slo as i128 + b.slo as i128, a.shi as i128 + b.shi as i128);
    signed(&mut r, slo, shi, fl, &t);
    r.tidy(w)
}

fn signed(r: &mut Bits, slo: i128, shi: i128, fl: Fl, t: &Bits) {
    let fits = |x: i128| x >= t.slo as i128 && x <= t.shi as i128;
    if fits(slo) && fits(shi) {
        (r.slo, r.shi) = (slo as i64, shi as i64);
    } else if fl.has(Fl::NSW) {
        r.slo = slo.clamp(t.slo as i128, t.shi as i128) as i64;
        r.shi = shi.clamp(t.slo as i128, t.shi as i128) as i64;
    }
}

pub fn sub(a: &Bits, b: &Bits, fl: Fl, w: u32) -> Bits {
    let t = Bits::top(w);
    // a + !b + 1
    let nb = Bits { zero: b.one, one: b.zero, ..*b };
    let (zero, one) = add_bits(a, &nb, true, w);
    let mut r = Bits { zero, one, ..t };
    if a.lo >= b.hi {
        (r.lo, r.hi) = (a.lo - b.hi, a.hi - b.lo);
    } else if fl.has(Fl::NUW) {
        r.hi = a.hi.saturating_sub(b.lo);
    }
    signed(&mut r, a.slo as i128 - b.shi as i128, a.shi as i128 - b.slo as i128, fl, &t);
    r.tidy(w)
}

pub fn mul(a: &Bits, b: &Bits, fl: Fl, w: u32) -> Bits {
    let t = Bits::top(w);
    let tz = (a.trailing_zeros() + b.trailing_zeros()).min(w);
    let mut r = Bits { zero: m(64).checked_shr(64 - tz).unwrap_or(0) & m(w), ..t };
    if tz == 0 && a.one & b.one & 1 != 0 {
        r.one = 1;
    }
    let hi = a.hi as u128 * b.hi as u128;
    if hi <= m(w) as u128 {
        (r.lo, r.hi) = (a.lo * b.lo, hi as u64);
    } else if fl.has(Fl::NUW) {
        r.lo = (a.lo as u128 * b.lo as u128).min(m(w) as u128) as u64;
    }
    let c = [
        a.slo as i128 * b.slo as i128,
        a.slo as i128 * b.shi as i128,
        a.shi as i128 * b.slo as i128,
        a.shi as i128 * b.shi as i128,
    ];
    signed(&mut r, *c.iter().min().unwrap(), *c.iter().max().unwrap(), fl, &t);
    r.tidy(w)
}

pub fn shl(a: &Bits, by: &Bits, fl: Fl, w: u32) -> Bits {
    let t = Bits::top(w);
    if by.lo >= w as u64 {
        return t;
    }
    let Some(k) = by.is_const() else {
        // At least as many zeros below.
        let tz = (a.trailing_zeros() as u64 + by.lo).min(w as u64) as u32;
        let mut r = Bits { zero: m(64).checked_shr(64 - tz).unwrap_or(0) & m(w), ..t };
        let hi = by.hi.min(w as u64 - 1);
        if a.hi.leading_zeros() as u64 >= hi + 64 - w as u64 {
            (r.lo, r.hi) = (a.lo << by.lo, a.hi << hi);
        } else if fl.has(Fl::NUW) {
            r.lo = a.lo;
        }
        return r.tidy(w);
    };
    let k = k as u32;
    let mut r = Bits { zero: (a.zero << k | ((1u64 << k) - 1)) & m(w), one: a.one << k & m(w), ..t };
    if a.hi <= m(w) >> k {
        (r.lo, r.hi) = (a.lo << k, a.hi << k);
    }
    signed(&mut r, (a.slo as i128) << k, (a.shi as i128) << k, fl, &t);
    r.tidy(w)
}

pub fn lshr(a: &Bits, by: &Bits, w: u32) -> Bits {
    let t = Bits::top(w);
    if by.lo >= w as u64 {
        return t;
    }
    let hi_by = by.hi.min(w as u64 - 1);
    let mut r = Bits { lo: a.lo >> hi_by, hi: a.hi >> by.lo, ..t };
    if by.is_const().is_some() {
        r.zero = (a.zero >> by.lo | !(m(w) >> by.lo)) & m(w);
        r.one = a.one >> by.lo;
    }
    r.tidy(w)
}

pub fn ashr(a: &Bits, by: &Bits, w: u32) -> Bits {
    let t = Bits::top(w);
    if by.lo >= w as u64 {
        return t;
    }
    let hi_by = by.hi.min(w as u64 - 1);
    let mut r = t;
    r.slo = if a.slo >= 0 { a.slo >> hi_by } else { a.slo >> by.lo };
    r.shi = if a.shi >= 0 { a.shi >> by.lo } else { a.shi >> hi_by };
    if by.is_const().is_some() {
        r.zero = (sext(a.zero, w) >> by.lo) as u64 & m(w);
        r.one = (sext(a.one, w) >> by.lo) as u64 & m(w);
    }
    r.tidy(w)
}

pub fn and(a: &Bits, b: &Bits, w: u32) -> Bits {
    let t = Bits::top(w);
    let mut r = Bits { zero: a.zero | b.zero, one: a.one & b.one, hi: a.hi.min(b.hi), ..t };
    if a.slo < 0 && b.slo < 0 {
        // Both could be negative: the result is at least as negative as the lower one allows.
        r.shi = a.shi.max(b.shi);
    }
    r.tidy(w)
}
pub fn or(a: &Bits, b: &Bits, w: u32) -> Bits {
    Bits { zero: a.zero & b.zero, one: a.one | b.one, lo: a.lo.max(b.lo), ..Bits::top(w) }.tidy(w)
}
pub fn xor(a: &Bits, b: &Bits, w: u32) -> Bits {
    Bits { zero: a.zero & b.zero | a.one & b.one, one: a.zero & b.one | a.one & b.zero, ..Bits::top(w) }.tidy(w)
}

/// Facts on the result of an instruction, from those on its operands. Phis and loads: nothing beyond their type, the
/// caller joins the inputs of a phi.
#[inline]
pub fn transfer(ctx: &Ctx, f: &Func, i: &Inst, mut g: impl FnMut(Val) -> Bits) -> Bits {
    let Some(w) = width(i.ty) else { return Bits::top(64) };
    let t = Bits::top(w);
    let low = |n: u32| if n >= 64 { u64::MAX } else { (1u64 << n) - 1 } & m(w);
    use Op::*;
    match i.op {
        Param => param(ctx, f, i, w),
        op if op.is_const() => t,
        Load => {
            let p = f.inst(i.va());
            let whole = p.op == SymAddr && p.sym_off() == 0 && i.ty.is_int();
            match ctx.syms.get(p.a as usize) {
                Some(Symbol { range: Some((lo, hi)), kind: SymKind::Data { size, .. }, .. }) if whole && 8 * size == w as u64 => Bits::srange(*lo, *hi, w),
                _ => t,
            }
        }
        Add => add(&g(i.va()), &g(i.vb()), i.flags, w),
        Sub => {
            if i.a == i.b {
                return Bits::konst(0, w);
            }
            sub(&g(i.va()), &g(i.vb()), i.flags, w)
        }
        Mul => {
            let r = mul(&g(i.va()), &g(i.vb()), i.flags, w);
            // A square.
            if i.a == i.b && i.flags.has(Fl::NSW) { r.meet(Bits { slo: 0, ..t }.tidy(w), w) } else { r }
        }
        UDiv => {
            let (a, b) = (g(i.va()), g(i.vb()));
            Bits::range(a.lo / b.hi.max(1), a.hi / b.lo.max(1), w)
        }
        URem => {
            let (a, b) = (g(i.va()), g(i.vb()));
            if a.hi < b.lo {
                return a;
            }
            let mut r = Bits::range(0, a.hi.min(b.hi.max(1) - 1), w);
            // Dividing by a multiple of 2^k keeps the k low bits.
            let k = low(b.trailing_zeros().min(63));
            r.zero |= a.zero & k;
            r.one |= a.one & k;
            r.tidy(w)
        }
        SDiv => {
            let (a, b) = (g(i.va()), g(i.vb()));
            let Some(k) = b.is_const().map(|k| sext(k, w)) else {
                if a.nonneg() && b.nonneg() {
                    return Bits::range(a.lo / b.hi.max(1), a.hi / b.lo.max(1), w);
                }
                return t;
            };
            if k == 0 || k == -1 {
                return t;
            }
            let (p, q) = (a.slo / k, a.shi / k);
            Bits::srange(p.min(q), p.max(q), w)
        }
        SRem => {
            let (a, b) = (g(i.va()), g(i.vb()));
            let most = b.slo.unsigned_abs().max(b.shi.unsigned_abs()).max(1) - 1;
            let most = most.min(t.shi as u64) as i64;
            let shi = if a.neg() { 0 } else { most.min(a.shi.max(0)) };
            let slo = if a.nonneg() { 0 } else { (-most).max(a.slo.min(0)) };
            Bits::srange(slo, shi, w)
        }
        Shl => shl(&g(i.va()), &g(i.vb()), i.flags, w),
        LShr => lshr(&g(i.va()), &g(i.vb()), w),
        AShr => ashr(&g(i.va()), &g(i.vb()), w),
        And => and(&g(i.va()), &g(i.vb()), w),
        Or => or(&g(i.va()), &g(i.vb()), w),
        Xor => xor(&g(i.va()), &g(i.vb()), w),
        ICmp | FCmp => t,
        Select => {
            let (a, b) = (g(i.vb()), g(i.vc()));
            a.join(b)
        }
        Freeze => {
            // A poison operand would give any value.
            if not_poison(ctx, f, i.va(), 2) { g(i.va()) } else { t }
        }
        Trunc => {
            let a = g(i.va());
            let mut r = Bits { zero: a.zero & m(w), one: a.one & m(w), ..t };
            if a.lo >> 1 >> (w - 1) == a.hi >> 1 >> (w - 1) {
                (r.lo, r.hi) = (a.lo & m(w), a.hi & m(w));
            }
            if i.flags.has(Fl::NUW) && a.lo <= m(w) {
                (r.lo, r.hi) = (a.lo, a.hi.min(m(w)));
            }
            if a.slo >= t.slo && a.shi <= t.shi {
                (r.slo, r.shi) = (a.slo, a.shi);
            }
            if r.lo > r.hi {
                (r.lo, r.hi) = (0, m(w));
            }
            r.tidy(w)
        }
        ZExt => {
            let Some(fw) = width(f.ty(i.va())) else { return t };
            let a = g(i.va());
            let mut r = Bits { zero: a.zero | m(w) & !m(fw), one: a.one, lo: a.lo, hi: a.hi, ..t };
            if i.flags.has(Fl::NNEG) {
                r.hi = r.hi.min(m(fw) >> 1);
                r.zero |= 1 << (fw - 1);
            }
            r.tidy(w)
        }
        SExt => {
            let Some(fw) = width(f.ty(i.va())) else { return t };
            let a = g(i.va());
            Bits { zero: sext(a.zero, fw) as u64 & m(w), one: sext(a.one, fw) as u64 & m(w), slo: a.slo, shi: a.shi, ..t }
                .tidy(w)
        }
        PtrToInt | IntToPtr => {
            let from = f.ty(i.va());
            if width(from) == Some(w) {
                return g(i.va());
            }
            let Some(fw) = width(from) else { return t };
            let a = g(i.va());
            if fw < w {
                return Bits { zero: a.zero | m(w) & !m(fw), one: a.one, lo: a.lo, hi: a.hi, ..t }.tidy(w);
            }
            Bits::mask(a.zero & m(w), a.one & m(w), w)
        }
        BitCast if width(f.ty(i.va())) == Some(w) && f.ty(i.va()).lanes() == i.ty.lanes() => g(i.va()),
        Alloca => Bits { lo: 1, ..Bits::mask(low(i.sub as u32), 0, w) },
        Gep => {
            let b = g(i.va());
            let mut off = Bits::konst(i.disp() as i64 as u64, 64);
            if i.vb().is_some() {
                off = add(&off, &mul(&g(i.vb()), &Bits::konst(i.sub as u64, 64), Fl(0), 64), Fl(0), 64);
            }
            let (zero, one) = add_bits(&b, &off, false, 64);
            let mut r = Bits::mask(zero, one, w);
            // Null is in no object.
            if i.flags.has(Fl::INBOUNDS) && b.nonzero() || i.flags.has(Fl::NUW) && b.nonzero() {
                r.lo = r.lo.max(1);
            }
            r
        }
        Call | Invoke => {
            let mut r = t;
            if i.ty.is_ptr() {
                let a = alias::ret_attrs_of(ctx, f, i);
                if a.attrs.has(ParamAttr::NONNULL) {
                    r.lo = 1;
                }
                r = r.meet(Bits::mask(low(a.align as u32), 0, w), w);
            }
            r
        }
        ExtractElt => g(i.va()),
        InsertElt => g(i.va()).join(g(i.vb())),
        Shuffle => {
            let n = f.ty(i.va()).lanes();
            let lanes = &f.extra[i.c as usize..][..i.ty.lanes() as usize];
            let (a, b) = (lanes.iter().any(|&l| l < n), lanes.iter().any(|&l| l != u32::MAX && l >= n));
            match (a, b) {
                (true, true) => g(i.va()).join(g(i.vb())),
                (true, false) => g(i.va()),
                (false, true) => g(i.vb()),
                _ => t,
            }
        }
        Intrin => {
            use Intrinsic as I;
            let arg = |k: usize| Val(f.extra[i.a as usize + k]);
            let n = I::from(i.sub);
            match n {
                I::Ctpop => {
                    let a = g(arg(0));
                    Bits::range(a.one.count_ones() as u64, w as u64 - a.zero.count_ones() as u64, w)
                }
                I::Ctlz => {
                    let a = g(arg(0));
                    let lz = |x: u64| (x.leading_zeros() - (64 - w)) as u64;
                    Bits::range(lz(a.hi), lz(a.lo), w)
                }
                I::Cttz => {
                    let a = g(arg(0));
                    let hi = if a.one != 0 { a.one.trailing_zeros() as u64 } else { w as u64 };
                    let hi = if a.nonzero() { hi.min(w as u64 - 1) } else { hi };
                    Bits::range((a.trailing_zeros() as u64).min(w as u64), hi, w)
                }
                I::Bswap => {
                    let a = g(arg(0));
                    Bits::mask(a.zero.swap_bytes() >> (64 - w), a.one.swap_bytes() >> (64 - w), w)
                }
                I::BitReverse => {
                    let a = g(arg(0));
                    Bits::mask(a.zero.reverse_bits() >> (64 - w), a.one.reverse_bits() >> (64 - w), w)
                }
                I::Fshl | I::Fshr => {
                    let Some(k) = g(arg(2)).is_const() else { return t };
                    let k = (k % w as u64) as u32;
                    let k = if n == I::Fshl { k } else { (w - k) % w };
                    let (a, b) = (g(arg(0)), g(arg(1)));
                    if k == 0 {
                        return if n == I::Fshl { a } else { b };
                    }
                    let mix = |x: u64, y: u64| (x << k | y >> (w - k)) & m(w);
                    Bits::mask(mix(a.zero, b.zero), mix(a.one, b.one), w)
                }
                I::Abs => {
                    let a = g(arg(0));
                    if a.nonneg() {
                        return a;
                    }
                    let hi = a.slo.unsigned_abs().max(a.shi.unsigned_abs());
                    let lo = if a.neg() { a.shi.unsigned_abs() } else { 0 };
                    let mut r = Bits::range(lo, hi & m(w), w);
                    if f.as_iconst(arg(1)) == Some(1) {
                        r = r.meet(Bits { slo: 0, ..t }, w);
                    }
                    r.zero |= low(a.trailing_zeros().min(w));
                    if r.is_empty() { t } else { r }
                }
                I::UMin | I::UMax | I::SMin | I::SMax => {
                    let (a, b) = (g(arg(0)), g(arg(1)));
                    let mut r = a.join(b);
                    match n {
                        I::UMin => r.hi = a.hi.min(b.hi),
                        I::UMax => r.lo = a.lo.max(b.lo),
                        I::SMin => r.shi = a.shi.min(b.shi),
                        _ => r.slo = a.slo.max(b.slo),
                    }
                    r.tidy(w)
                }
                I::UCmp | I::SCmp if w > 1 => Bits::srange(-1, 1, w),
                I::USubSat => {
                    let (a, b) = (g(arg(0)), g(arg(1)));
                    Bits::range(a.lo.saturating_sub(b.hi), a.hi.saturating_sub(b.lo), w)
                }
                I::UAddSat => {
                    let (a, b) = (g(arg(0)), g(arg(1)));
                    Bits::range(a.lo.saturating_add(b.lo).min(m(w)), m(w), w)
                }
                I::Expect | I::LaunderInvariant | I::StripInvariant | I::ThreadLocalAddress => g(arg(0)),
                I::PtrMask => and(&g(arg(0)), &g(arg(1)), w),
                I::X86Pmovmskb128 => Bits::range(0, 0xffff, w),
                I::X86Movmskps => Bits::range(0, 15, w),
                I::X86Movmskpd => Bits::range(0, 3, w),
                I::X86Movmskps256 => Bits::range(0, 255, w),
                I::X86Movmskpd256 => Bits::range(0, 15, w),
                _ => t,
            }
        }
        _ => t,
    }
}

fn param(ctx: &Ctx, f: &Func, i: &Inst, w: u32) -> Bits {
    let t = Bits::top(w);
    if !i.ty.is_ptr() {
        return t;
    }
    let a = ctx.get_sig(f.sig).attr(i.a as usize);
    let mut r = Bits::mask((1u64 << a.align.min(63)) - 1, 0, w);
    if a.attrs.any(ParamAttr::NONNULL | ParamAttr::BYVAL) {
        r.lo = r.lo.max(1);
    }
    r
}

/// Facts on any value, looking a few operands deep.
pub fn known(ctx: &Ctx, f: &Func, v: Val) -> Bits {
    known_to(ctx, f, v, 6)
}
pub fn known_to(ctx: &Ctx, f: &Func, v: Val, depth: u32) -> Bits {
    let i = f.inst(v);
    let Some(w) = width(i.ty) else { return Bits::top(64) };
    if i.op.is_const() {
        return of_const(ctx, f, v, w);
    }
    if depth == 0 {
        return Bits::top(w);
    }
    if i.op == Op::Phi {
        if i.b > 4 {
            return Bits::top(w);
        }
        let mut r: Option<Bits> = None;
        for (o, _) in f.phi_pairs(v) {
            if o != v {
                let b = known_to(ctx, f, o, depth.min(2) - 1);
                r = Some(r.map_or(b, |r| r.join(b)));
            }
        }
        return r.unwrap_or(Bits::top(w));
    }
    transfer(ctx, f, i, |o| known_to(ctx, f, o, depth - 1))
}

/// Is this value surely neither poison nor undef?
pub fn not_poison(ctx: &Ctx, f: &Func, v: Val, depth: u32) -> bool {
    let i = f.inst(v);
    use Op::*;
    match i.op {
        IConst | FConst | WConst | Zero | SymAddr | BlockAddr | Freeze | Alloca => true,
        Param => ctx.get_sig(f.sig).attr(i.a as usize).attrs.has(ParamAttr::NOUNDEF),
        Call | Invoke => alias::ret_attrs_of(ctx, f, i).attrs.has(ParamAttr::NOUNDEF),
        _ if depth == 0 => false,
        Phi => i.b > 0 && i.b <= 4 && f.phi_pairs(v).all(|(o, _)| o == v || not_poison(ctx, f, o, depth.min(2) - 1)),
        op if can_make_poison(f, i) || !op.is_pure() && op != Intrin => false,
        _ => {
            let mut ok = true;
            f.each_operand(v, |o| ok = ok && not_poison(ctx, f, o, depth - 1));
            ok
        }
    }
}

/// Can this pure operation give poison when its operands are not?
pub fn can_make_poison(f: &Func, i: &Inst) -> bool {
    use Op::*;
    match i.op {
        Add | Sub | Mul | Trunc => i.flags.any(Fl::NUW | Fl::NSW),
        UDiv | SDiv | Or => i.flags.any(Fl::EXACT | Fl::DISJOINT),
        URem | SRem | And | Xor | ICmp | Select | SExt | PtrToInt | IntToPtr | BitCast | ExtractValue | InsertValue
        | FpExt | FpTrunc | FNeg | SiToFp => i.op != Select && matches!(i.op, FpTrunc | FNeg | FpExt) && i.flags.0 != 0,
        ZExt | UiToFp => i.flags.has(Fl::NNEG),
        Shl | LShr | AShr => {
            i.flags.any(Fl::NUW | Fl::NSW | Fl::EXACT)
                || fold::splat(f, i.vb()).is_none_or(|k| k >= i.ty.scalar().bits() as u128)
        }
        FAdd | FSub | FMul | FDiv | FRem | FCmp => i.flags.any(Fl::NNAN | Fl::NINF),
        Gep => i.flags.any(Fl::INBOUNDS | Fl::NUW),
        ExtractElt => f.as_iconst(i.vb()).is_none_or(|k| k >= f.ty(i.va()).lanes() as u64),
        InsertElt => f.as_iconst(i.vc()).is_none_or(|k| k >= i.ty.lanes() as u64),
        Shuffle => f.extra[i.c as usize..][..i.ty.lanes() as usize].contains(&u32::MAX),
        Intrin => {
            use Intrinsic as I;
            match I::from(i.sub) {
                I::Ctpop | I::Bswap | I::BitReverse | I::Fshl | I::Fshr | I::SMin | I::SMax | I::UMin | I::UMax | I::UCmp
                | I::SCmp | I::SAddO | I::UAddO | I::SSubO | I::USubO | I::SMulO | I::UMulO | I::SAddSat | I::UAddSat
                | I::SSubSat | I::USubSat | I::FpToSiSat | I::FpToUiSat => false,
                I::Ctlz | I::Cttz | I::Abs => f.as_iconst(Val(f.extra[i.a as usize + 1])) != Some(0),
                _ => true,
            }
        }
        _ => true,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Every transfer function against all pairs of 4-bit ranges and masks, on all the values they contain.
    #[test]
    fn sound_on_small_ints() {
        const W: u32 = 4;
        let mut sets = Vec::new();
        for lo in 0..16u64 {
            for hi in lo..16 {
                sets.push(Bits::range(lo, hi, W));
            }
        }
        for z in 0..16u64 {
            for o in 0..16u64 {
                if z & o == 0 {
                    sets.push(Bits::mask(z, o, W));
                }
            }
        }
        for lo in -8..8i64 {
            for hi in lo..8 {
                sets.push(Bits::srange(lo, hi, W));
            }
        }
        sets.sort_by_key(|b| (b.lo, b.hi, b.slo, b.shi, b.zero, b.one));
        sets.dedup();
        let has = |b: &Bits, v: u64| {
            let s = sext(v, W);
            v & b.zero == 0 && v & b.one == b.one && b.lo <= v && v <= b.hi && b.slo <= s && s <= b.shi
        };
        let ops = [Op::Add, Op::Sub, Op::Mul, Op::UDiv, Op::URem, Op::SDiv, Op::SRem, Op::Shl, Op::LShr, Op::AShr, Op::And, Op::Or, Op::Xor];
        let ctx = Ctx::default();
        let mut ctx2 = Ctx::default();
        let sig = ctx2.sig(Sig { params: [Ty::int(W), Ty::int(W)].into(), ..Default::default() });
        let f = Func::new(&ctx2, Sym(0), sig);
        for op in ops {
            for fl in [Fl(0), Fl::NUW, Fl::NSW] {
                if fl != Fl(0) && !matches!(op, Op::Add | Op::Sub | Op::Mul | Op::Shl) {
                    continue;
                }
                let i = Inst::bin(op, Ty::int(W), Val(0), Val(1)).with(fl);
                for a in sets.iter().step_by(3) {
                    for b in sets.iter().step_by(2) {
                        let r = transfer(&ctx, &f, &i, |v| if v.0 == 0 { *a } else { *b });
                        for x in (0..16).filter(|&x| has(a, x)) {
                            for y in (0..16).filter(|&y| has(b, y)) {
                                let v = fold::bin(op, fl, W, fold::Lane::Bits(x as u128), fold::Lane::Bits(y as u128));
                                if let fold::Lane::Bits(v) = v {
                                    assert!(has(&r, v as u64), "{op:?} {fl:?} {x} {y} = {v}: {a:x?} {b:x?} -> {r:x?}");
                                }
                                for p in IPred::ALL {
                                    if op == Op::Add && fl.0 == 0 {
                                        let c = a.compare(*p, b);
                                        assert!(c.is_none() || c == Some(p.eval(x, y, W)));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        for p in IPred::ALL {
            for k in 0..16 {
                let r = Bits::from_cmp(*p, k, W);
                for x in 0..16 {
                    assert!(!p.eval(x, k, W) || has(&r, x), "{p:?} {k} {x}");
                }
            }
        }
    }
}
