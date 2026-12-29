//! Wrapping intervals over integers of 64 bits or less.
use zeus_ir::{IPred, sext, trunc};

/// The values `lo, lo + 1, … hi` modulo 2^bits. Never empty; one form serves signed and unsigned reasoning alike.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Range {
    pub lo: u64,
    pub hi: u64,
    pub bits: u8,
}

#[inline]
pub(crate) const fn mask(bits: u8) -> u64 {
    if bits == 0 { 0 } else { u64::MAX >> (64 - bits) }
}

impl Range {
    pub const fn full(bits: u8) -> Range {
        Range { lo: 0, hi: mask(bits), bits }
    }
    pub const fn one(v: u64, bits: u8) -> Range {
        Range { lo: v & mask(bits), hi: v & mask(bits), bits }
    }
    /// `lo` and the `width` values after it.
    pub const fn span(lo: u64, width: u128, bits: u8) -> Range {
        let m = mask(bits);
        if width >= m as u128 { Range::full(bits) } else { Range { lo: lo & m, hi: lo.wrapping_add(width as u64) & m, bits } }
    }
    /// From exact unsigned bounds, clipped to what fits.
    pub fn unsigned(lo: u128, hi: u128, bits: u8) -> Range {
        let m = mask(bits) as u128;
        if lo > m || lo > hi { Range::full(bits) } else { Range::span(lo as u64, hi.min(m) - lo, bits) }
    }
    /// From exact signed bounds, clipped to what fits.
    pub fn signed(lo: i128, hi: i128, bits: u8) -> Range {
        let (min, max) = (smin_of(bits) as i128, smax_of(bits) as i128);
        if lo > max || hi < min || lo > hi {
            return Range::full(bits);
        }
        let (lo, hi) = (lo.max(min), hi.min(max));
        Range::span(lo as i64 as u64, (hi - lo) as u128, bits)
    }
    #[inline]
    pub const fn width(self) -> u64 {
        self.hi.wrapping_sub(self.lo) & mask(self.bits)
    }
    #[inline]
    pub const fn is_full(self) -> bool {
        self.width() == mask(self.bits)
    }
    #[inline]
    pub const fn single(self) -> Option<u64> {
        if self.lo == self.hi { Some(self.lo) } else { None }
    }
    #[inline]
    pub const fn has(self, v: u64) -> bool {
        (v.wrapping_sub(self.lo) & mask(self.bits)) <= self.width()
    }
    #[inline]
    pub const fn umin(self) -> u64 {
        if self.lo <= self.hi { self.lo } else { 0 }
    }
    #[inline]
    pub const fn umax(self) -> u64 {
        if self.lo <= self.hi { self.hi } else { mask(self.bits) }
    }
    #[inline]
    pub const fn smin(self) -> i64 {
        let (lo, hi) = (sext(self.lo, self.bits as u32), sext(self.hi, self.bits as u32));
        if lo <= hi { lo } else { smin_of(self.bits) }
    }
    #[inline]
    pub const fn smax(self) -> i64 {
        let (lo, hi) = (sext(self.lo, self.bits as u32), sext(self.hi, self.bits as u32));
        if lo <= hi { hi } else { smax_of(self.bits) }
    }
    pub const fn nonneg(self) -> bool {
        self.smin() >= 0
    }
    pub fn add(self, o: Range) -> Range {
        Range::span(self.lo.wrapping_add(o.lo), self.width() as u128 + o.width() as u128, self.bits)
    }
    /// Times a constant.
    pub fn scale(self, c: u64) -> Range {
        let c = sext(c, self.bits as u32);
        let from = if c >= 0 { self.lo } else { self.hi };
        Range::span(from.wrapping_mul(c as u64), self.width() as u128 * c.unsigned_abs() as u128, self.bits)
    }
    /// What is in both. When that is two pieces, or nothing (dead code), one of the two.
    pub fn and(self, o: Range) -> Range {
        if o.is_full() {
            return self;
        }
        if self.is_full() {
            return o;
        }
        let small = if o.width() < self.width() { o } else { self };
        match (self.has(o.lo), self.has(o.hi)) {
            (true, true) => {
                let m = mask(self.bits);
                if o.lo.wrapping_sub(self.lo) & m <= o.hi.wrapping_sub(self.lo) & m { o } else { small }
            }
            (true, false) => Range { lo: o.lo, hi: self.hi, bits: self.bits },
            (false, true) => Range { lo: self.lo, hi: o.hi, bits: self.bits },
            (false, false) => self,
        }
    }
    /// The smallest interval that holds both.
    pub fn or(self, o: Range) -> Range {
        let mut best = Range::full(self.bits);
        for (lo, hi) in [(self.lo, self.hi), (o.lo, o.hi), (self.lo, o.hi), (o.lo, self.hi)] {
            let r = Range { lo, hi, bits: self.bits };
            if r.covers(self) && r.covers(o) && r.width() < best.width() {
                best = r;
            }
        }
        best
    }
    fn covers(self, o: Range) -> bool {
        let m = mask(self.bits);
        self.is_full() || (o.lo.wrapping_sub(self.lo) & m) as u128 + o.width() as u128 <= self.width() as u128
    }
    pub fn trunc(self, bits: u8) -> Range {
        Range::span(self.lo, self.width() as u128, bits)
    }
    pub fn zext(self, bits: u8) -> Range {
        Range { lo: self.umin(), hi: self.umax(), bits }
    }
    pub fn sext(self, bits: u8) -> Range {
        Range { lo: trunc(self.smin() as u64, bits as u32), hi: trunc(self.smax() as u64, bits as u32), bits }
    }
    /// The values `x` with `x p y` for some `y` of `o`; `None` when there is none.
    pub fn when(p: IPred, o: Range) -> Option<Range> {
        let b = o.bits;
        let (m, sm, sx) = (mask(b), smin_of(b), smax_of(b));
        let s = |lo: i64, hi: i64| Range { lo: lo as u64 & m, hi: hi as u64 & m, bits: b };
        Some(match p {
            IPred::Eq => o,
            IPred::Ne => match o.single() {
                Some(_) if b == 0 => return None,
                Some(v) => Range { lo: v.wrapping_add(1) & m, hi: v.wrapping_sub(1) & m, bits: b },
                None => Range::full(b),
            },
            IPred::Ult if o.umax() == 0 => return None,
            IPred::Ult => Range { lo: 0, hi: o.umax() - 1, bits: b },
            IPred::Ule => Range { lo: 0, hi: o.umax(), bits: b },
            IPred::Ugt if o.umin() == m => return None,
            IPred::Ugt => Range { lo: o.umin() + 1, hi: m, bits: b },
            IPred::Uge => Range { lo: o.umin(), hi: m, bits: b },
            IPred::Slt if o.smax() == sm => return None,
            IPred::Slt => s(sm, o.smax() - 1),
            IPred::Sle => s(sm, o.smax()),
            IPred::Sgt if o.smin() == sx => return None,
            IPred::Sgt => s(o.smin() + 1, sx),
            IPred::Sge => s(o.smin(), sx),
        })
    }
    /// Is `a p b` the same for every pair of values?
    pub fn compare(p: IPred, a: Range, b: Range) -> Option<bool> {
        let lt = |al: i128, ah: i128, bl: i128, bh: i128| {
            if ah < bl {
                Some(true)
            } else if al >= bh {
                Some(false)
            } else {
                None
            }
        };
        let u = |r: Range| (r.umin() as i128, r.umax() as i128);
        let s = |r: Range| (r.smin() as i128, r.smax() as i128);
        match p {
            IPred::Eq => match (a.single(), b.single()) {
                (Some(x), Some(y)) => Some(x == y),
                _ => {
                    let apart = !a.has(b.lo) && !b.has(a.lo);
                    if apart { Some(false) } else { None }
                }
            },
            IPred::Ult => lt(u(a).0, u(a).1, u(b).0, u(b).1),
            IPred::Slt => lt(s(a).0, s(a).1, s(b).0, s(b).1),
            IPred::Ugt | IPred::Sgt => Range::compare(p.swapped(), b, a),
            _ => Range::compare(p.inverse(), a, b).map(|r| !r),
        }
    }
}

pub(crate) const fn smin_of(bits: u8) -> i64 {
    i64::MIN >> (64 - bits)
}
pub(crate) const fn smax_of(bits: u8) -> i64 {
    i64::MAX >> (64 - bits)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Every operation against brute force on 3-bit integers.
    #[test]
    fn exhaustive() {
        let all: Vec<Range> = (0..8).flat_map(|lo| (0..8).map(move |hi| Range { lo, hi, bits: 3 })).collect();
        let vals = |r: Range| (0..8u64).filter(move |&v| r.has(v));
        for &a in &all {
            assert_eq!(a.umin(), vals(a).min().unwrap());
            assert_eq!(a.umax(), vals(a).max().unwrap());
            assert_eq!(a.smin(), vals(a).map(|v| sext(v, 3)).min().unwrap());
            assert_eq!(a.smax(), vals(a).map(|v| sext(v, 3)).max().unwrap());
            for c in 0..8 {
                assert!(vals(a).all(|v| a.scale(c).has(v * c & 7)));
            }
            for v in vals(a) {
                assert!(a.zext(5).has(v) && a.trunc(2).has(v & 3) && a.sext(5).has(sext(v, 3) as u64 & 31));
            }
            for &b in &all {
                assert!((0..8).all(|v| !(a.has(v) && b.has(v)) || a.and(b).has(v)));
                assert!((0..8).all(|v| !(a.has(v) || b.has(v)) || a.or(b).has(v)));
                assert!(vals(a).all(|x| vals(b).all(|y| a.add(b).has(x + y & 7))));
                for &p in IPred::ALL {
                    let r = Range::compare(p, a, b);
                    if let Some(r) = r {
                        assert!(vals(a).all(|x| vals(b).all(|y| p.eval(x, y, 3) == r)), "{a:?} {p:?} {b:?}");
                    }
                    let w = Range::when(p, b);
                    assert!((0..8).all(|x| !vals(b).any(|y| p.eval(x, y, 3)) || w.unwrap().has(x)));
                }
            }
        }
    }
}
