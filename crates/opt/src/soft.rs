//! Float formats taken apart by hand: conversions and comparisons for every type, arithmetic for x86_fp80.
use zeus_ir::{Op, Ty};
use std::cmp::Ordering;

struct Fmt {
    exp: u32,
    /// Bits of the fraction, without the leading one.
    frac: u32,
    /// The leading one is stored (x86_fp80).
    explicit: bool,
}

const fn fmt(ty: Ty) -> Fmt {
    let (exp, frac) = match ty.bits() {
        16 if ty.0 == Ty::F16.0 => (5, 10),
        16 => (8, 7),
        32 => (8, 23),
        64 => (11, 52),
        80 => (15, 63),
        _ => (15, 112),
    };
    Fmt { exp, frac, explicit: ty.bits() == 80 }
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Class {
    Zero,
    Subnormal,
    Normal,
    Inf,
    Nan,
}

/// (sign, class, mantissa with its leading one, exponent): the value is `mantissa * 2^exponent`.
fn unpack(x: u128, ty: Ty) -> (bool, Class, u128, i32) {
    let f = fmt(ty);
    let sign = x >> (ty.bits() - 1) & 1 != 0;
    let top = f.frac + f.explicit as u32;
    let e = (x >> top) as u32 & ((1 << f.exp) - 1);
    let frac = x & ((1u128 << f.frac) - 1);
    let bias = (1 << (f.exp - 1)) - 1;
    if e == (1 << f.exp) - 1 {
        return (sign, if frac != 0 { Class::Nan } else { Class::Inf }, frac, 0);
    }
    if e == 0 {
        let m = x & ((1u128 << top) - 1);
        return (sign, if m == 0 { Class::Zero } else { Class::Subnormal }, m, 1 - bias - f.frac as i32);
    }
    (sign, Class::Normal, frac | 1 << f.frac, e as i32 - bias - f.frac as i32)
}

/// Rounds `mant * 2^exp` (plus something below its last bit when `sticky`) to nearest, ties to even.
fn pack(sign: bool, mut mant: u128, mut exp: i32, mut sticky: bool, ty: Ty) -> u128 {
    let f = fmt(ty);
    let s = (sign as u128) << (ty.bits() - 1);
    if mant == 0 {
        return s;
    }
    let bias = (1 << (f.exp - 1)) - 1;
    // Bring the leading one two bits above the last kept one, to round.
    let want = f.frac as i32 + 2;
    let have = 127 - mant.leading_zeros() as i32;
    let mut shift = have - want;
    // Subnormal: fewer bits kept.
    let min = 1 - bias - f.frac as i32 - 2;
    if exp + shift < min {
        shift = min - exp;
    }
    if shift > 0 {
        if shift > 127 {
            sticky = true;
            mant = 0;
        } else {
            sticky |= mant & ((1u128 << shift) - 1) != 0;
            mant >>= shift;
        }
    } else {
        mant <<= -shift;
    }
    exp += shift;
    let low = mant & 3;
    mant >>= 2;
    exp += 2;
    if low == 3 || low == 2 && (sticky || mant & 1 != 0) {
        mant += 1;
        if mant >> (f.frac + 1) != 0 {
            mant >>= 1;
            exp += 1;
        }
    }
    let mut e = (exp + bias + f.frac as i32) as u32;
    if mant >> f.frac == 0 {
        // Still subnormal.
        e = 0;
    }
    if e >= (1 << f.exp) - 1 {
        return s | inf(ty);
    }
    let top = f.frac + f.explicit as u32;
    s | (e as u128) << top | mant & ((1u128 << top) - 1)
}

fn inf(ty: Ty) -> u128 {
    let f = fmt(ty);
    let top = f.frac + f.explicit as u32;
    ((1u128 << f.exp) - 1) << top | (f.explicit as u128) << f.frac
}
/// The usual quiet NaN.
pub fn nan(ty: Ty) -> u128 {
    inf(ty) | 1 << (fmt(ty).frac - 1)
}
pub fn is_nan(x: u128, ty: Ty) -> bool {
    kind(x, ty) == Class::Nan
}
pub fn is_quiet(x: u128, ty: Ty) -> bool {
    x >> (fmt(ty).frac - 1) & 1 != 0
}
pub fn kind(x: u128, ty: Ty) -> Class {
    unpack(x, ty).1
}

pub fn from_int(neg: bool, v: u128, to: Ty) -> u128 {
    pack(neg, v, 0, false, to)
}

/// `x * 2^k`, rounded once.
pub fn scale(x: u128, ty: Ty, k: i32) -> u128 {
    let (s, c, m, e) = unpack(x, ty);
    match c {
        Class::Zero | Class::Inf | Class::Nan => x,
        _ => pack(s, m, e + k, false, ty),
    }
}

pub fn convert(x: u128, from: Ty, to: Ty) -> u128 {
    if from == to {
        return x;
    }
    let (s, c, m, e) = unpack(x, from);
    let sign = (s as u128) << (to.bits() - 1);
    match c {
        Class::Zero => sign,
        Class::Inf => sign | inf(to),
        Class::Nan => {
            // Keep the top of the payload, make it quiet.
            let (a, b) = (fmt(from).frac, fmt(to).frac);
            sign | nan(to) | if a > b { m >> (a - b) } else { m << (b - a) }
        }
        _ => pack(s, m, e, false, to),
    }
}

/// Rounds toward zero. `Err`: the nearest value that fits (0 for a NaN).
pub fn to_int(x: u128, from: Ty, bits: u32, signed: bool) -> Result<u128, u128> {
    let (s, c, m, e) = unpack(x, from);
    let all = crate::fold::mask(bits);
    let limit = match (signed, s) {
        (true, true) => 1u128 << (bits - 1),
        (true, false) => all >> 1,
        (false, true) => 0,
        (false, false) => all,
    };
    match c {
        Class::Zero => return Ok(0),
        Class::Nan => return Err(0),
        Class::Inf => return Err(limit),
        _ => {}
    }
    let mag = if e >= 0 {
        if e as u32 > m.leading_zeros() {
            return Err(limit);
        }
        m << e
    } else if e <= -128 {
        0
    } else {
        m >> -e
    };
    if mag > limit {
        return Err(limit);
    }
    Ok(if s { mag.wrapping_neg() & all } else { mag })
}

pub fn compare(x: u128, y: u128, ty: Ty) -> Option<Ordering> {
    match ty {
        Ty::F64 => return f64::from_bits(x as u64).partial_cmp(&f64::from_bits(y as u64)),
        Ty::F32 => return f32::from_bits(x as u32).partial_cmp(&f32::from_bits(y as u32)),
        _ => {}
    }
    if is_nan(x, ty) || is_nan(y, ty) {
        return None;
    }
    // Same order as sign-magnitude integers.
    let m = (1u128 << (ty.bits() - 1)) - 1;
    let key = |v: u128| if v & !m != 0 { -((v & m) as i128) } else { (v & m) as i128 };
    Some(key(x).cmp(&key(y)))
}

/// Add, subtract, multiply or divide two x86_fp80.
pub fn f80_bin(op: Op, x: u128, y: u128) -> Option<u128> {
    let ty = Ty::F80;
    let (sa, ca, ma, ea) = unpack(x, ty);
    let (mut sb, cb, mb, eb) = unpack(y, ty);
    if ca == Class::Nan || cb == Class::Nan {
        return Some(nan(ty));
    }
    let sign = |s: bool| (s as u128) << 79;
    if op == Op::FSub {
        sb = !sb;
    }
    // Leading ones at bit 63.
    let norm = |m: u128, e: i32| {
        let k = m.leading_zeros() as i32 - 64;
        (m << k, e - k)
    };
    match op {
        Op::FAdd | Op::FSub => {
            match (ca, cb) {
                (Class::Inf, Class::Inf) => return Some(if sa == sb { sign(sa) | inf(ty) } else { nan(ty) }),
                (Class::Inf, _) => return Some(x),
                (_, Class::Inf) => return Some(sign(sb) | inf(ty)),
                (Class::Zero, Class::Zero) => return Some(sign(sa && sb)),
                (Class::Zero, _) => return Some(y & !sign(true) | sign(sb)),
                (_, Class::Zero) => return Some(x),
                _ => {}
            }
            let (mut a, mut b) = ((sa, norm(ma, ea)), (sb, norm(mb, eb)));
            if (b.1.1, b.1.0) > (a.1.1, a.1.0) {
                std::mem::swap(&mut a, &mut b);
            }
            // 60 bits of room under the larger one.
            let big = a.1.0 << 60;
            let exp = a.1.1 - 60;
            let d = a.1.1 - b.1.1;
            let small = b.1.0 << 60;
            let (small, lost) = if d > 126 { (0, true) } else { (small >> d, small & ((1u128 << d) - 1) != 0) };
            let m = if a.0 == b.0 {
                big + small
            } else {
                // What was lost makes the difference a little smaller.
                big - small - lost as u128
            };
            Some(pack(m != 0 && a.0, m, exp, lost, ty))
        }
        Op::FMul => match (ca, cb) {
            (Class::Inf, Class::Zero) | (Class::Zero, Class::Inf) => Some(nan(ty)),
            (Class::Inf, _) | (_, Class::Inf) => Some(sign(sa != sb) | inf(ty)),
            (Class::Zero, _) | (_, Class::Zero) => Some(sign(sa != sb)),
            _ => Some(pack(sa != sb, ma * mb, ea + eb, false, ty)),
        },
        Op::FDiv => match (ca, cb) {
            (Class::Inf, Class::Inf) | (Class::Zero, Class::Zero) => Some(nan(ty)),
            (Class::Inf, _) | (_, Class::Zero) => Some(sign(sa != sb) | inf(ty)),
            (Class::Zero, _) | (_, Class::Inf) => Some(sign(sa != sb)),
            _ => {
                let ((a, ea), (b, eb)) = (norm(ma, ea), norm(mb, eb));
                // 64 bits of quotient, then 3 more.
                let q = (a << 64) / b;
                let r = (a << 64) % b;
                let (q2, r2) = ((r << 3) / b, (r << 3) % b);
                Some(pack(sa != sb, q << 3 | q2, ea - eb - 67, r2 != 0, ty))
            }
        },
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn against_the_host() {
        let mut s = 0x1234_5678_9abc_def1u64;
        let mut next = || {
            s ^= s << 13;
            s ^= s >> 7;
            s ^= s << 17;
            s
        };
        for i in 0..200_000u32 {
            let a = next();
            // Close to the limits of f32 half of the time.
            let a = if i % 2 == 0 { a } else { a & !(0x7ff << 52) | (1023 - 160 + (a >> 52 & 0xff) + a % 64) << 52 };
            let x = f64::from_bits(a);
            if x.is_nan() {
                continue;
            }
            assert_eq!(convert(a as u128, Ty::F64, Ty::F32) as u32, (x as f32).to_bits(), "{x:e}");
            let y = f32::from_bits(a as u32);
            if !y.is_nan() {
                assert_eq!(convert(a as u32 as u128, Ty::F32, Ty::F64) as u64, (y as f64).to_bits());
            }
            let n = next() >> (a % 64);
            assert_eq!(from_int(false, n as u128, Ty::F32) as u32, (n as f32).to_bits());
            assert_eq!(from_int(false, n as u128, Ty::F64) as u64, (n as f64).to_bits());
            // Through x86_fp80 and back.
            assert_eq!(convert(convert(a as u128, Ty::F64, Ty::F80), Ty::F80, Ty::F64) as u64, a);
            let b = f64::from_bits(next());
            let small = f64::from_bits(a & !(0x7ff << 52) | (1023 + (a >> 52 & 63)) << 52);
            if let Ok(r) = to_int(small.to_bits() as u128, Ty::F64, 32, true) {
                assert_eq!(r as u32 as i32, small as i32);
            }
            let _ = b;
        }
    }

    /// Integers of 32 bits: sums, differences and products are exact in x86_fp80, and quotients rounded twice still agree
    /// with f64 when they are exact.
    #[test]
    fn f80() {
        let c = |x: f64| convert(x.to_bits() as u128, Ty::F64, Ty::F80);
        let back = |x: u128| f64::from_bits(convert(x, Ty::F80, Ty::F64) as u64);
        for (a, b) in [(3.0, 4.0), (-7.5, 0.125), (1e10, -1e10), (123456789.0, 987654321.0), (1.0, -3.0), (0.0, 5.0)] {
            assert_eq!(back(f80_bin(Op::FAdd, c(a), c(b)).unwrap()), a + b);
            assert_eq!(back(f80_bin(Op::FSub, c(a), c(b)).unwrap()), a - b);
            assert_eq!(back(f80_bin(Op::FMul, c(a), c(b)).unwrap()), a * b);
            assert_eq!(back(f80_bin(Op::FDiv, c(a), c(b)).unwrap()), a / b);
        }
        assert_eq!(c(1.0), 0x3fff_8000_0000_0000_0000);
        assert_eq!(f80_bin(Op::FDiv, c(1.0), c(3.0)).unwrap(), 0x3ffd_aaaa_aaaa_aaaa_aaab);
    }
}
