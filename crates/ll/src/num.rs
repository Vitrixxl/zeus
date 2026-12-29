//! Numbers: integers in every notation, floats of every width, exactly as LLVM rounds them.
use std::cmp::Ordering;
use zeus_ir::{Kind, Ty};

fn hex(s: &[u8]) -> Option<u128> {
    if s.is_empty() || s.len() > 32 {
        return None;
    }
    s.iter().try_fold(0, |v, &c| Some(v << 4 | (c as char).to_digit(16)? as u128))
}

/// An integer of `bits` bits in two's complement, or `None` if it is not one or does not fit.
#[inline]
pub fn int(s: &[u8], bits: u32) -> Option<u128> {
    let (neg, digits) = match s {
        [b'-', d @ ..] => (true, d),
        [b'u' | b's', b'0', b'x', d @ ..] => {
            let v = hex(d)?;
            // `s0x` is signed on as many bits as it has digits.
            let n = 4 * d.len() as u32;
            let v = if s[0] == b's' && n < 128 && v >> (n - 1) & 1 != 0 { v | u128::MAX << n } else { v };
            return Some(v & u128::MAX >> (128 - bits));
        }
        d => (false, d),
    };
    if digits.is_empty() || digits.len() > 39 {
        return None;
    }
    let v = if digits.len() <= 19 {
        let mut v = 0u64;
        for &c in digits {
            let d = c.wrapping_sub(b'0');
            if d > 9 {
                return None;
            }
            v = v * 10 + d as u64;
        }
        v as u128
    } else {
        digits.iter().try_fold(0u128, |v, &c| v.checked_mul(10)?.checked_add((c as char).to_digit(10)? as u128))?
    };
    let max = u128::MAX >> (128 - bits);
    if neg {
        (v <= max / 2 + 1).then(|| v.wrapping_neg() & max)
    } else {
        (v <= max).then_some(v)
    }
}

/// An integer over 128 bits: its bytes in memory.
pub fn wide_int(s: &[u8], bits: u32) -> Option<Vec<u8>> {
    let mut v: Big = Vec::new();
    let (neg, digits, base) = match s {
        [b'u', b'0', b'x', d @ ..] => (false, d, 16),
        [b'-', d @ ..] => (true, d, 10),
        d => (false, d, 10),
    };
    if digits.is_empty() {
        return None;
    }
    for &c in digits {
        mul_add(&mut v, base, (c as char).to_digit(base)?);
    }
    if bit_len(&v) > bits as i64 {
        return None;
    }
    let mut b: Vec<u8> = v.iter().flat_map(|w| w.to_le_bytes()).collect();
    b.resize(bits.div_ceil(8) as usize, 0);
    if neg {
        let mut carry = true;
        for x in &mut b {
            (*x, carry) = (!*x).overflowing_add(carry as u8);
        }
        if bits % 8 != 0 {
            *b.last_mut()? &= (1 << (bits % 8)) - 1;
        }
    }
    Some(b)
}

/// Significant bits (the first one included), exponent bits, whether the first bit is stored.
fn format(ty: Ty) -> Option<(u32, u32, bool)> {
    Some(match ty.kind() {
        Kind::F16 => (11, 5, false),
        Kind::BF16 => (8, 8, false),
        Kind::F32 => (24, 8, false),
        Kind::F64 => (53, 11, false),
        Kind::F80 => (64, 15, true),
        Kind::F128 => (113, 15, false),
        _ => return None,
    })
}

/// The bits of a float literal. `nan` words come with their payload in `arg`: `+snan(0x1)`.
pub fn float(s: &[u8], arg: Option<&[u8]>, ty: Ty) -> Option<u128> {
    let (p, e, explicit) = format(ty)?;
    let digits = ty.bits() as usize / 4;
    match s {
        [b'f', b'0', b'x', h @ ..] if h.len() == digits => return hex(h),
        [b'0', b'x', k, h @ ..] => {
            return match (k, ty.kind()) {
                (b'H', Kind::F16) | (b'R', Kind::BF16) | (b'K', Kind::F80) if h.len() == digits => hex(h),
                // The low half comes first.
                (b'L', Kind::F128) if h.len() == 32 => hex(h).map(|v| v.rotate_left(64)),
                (b'H' | b'R' | b'K' | b'L' | b'M', _) => None,
                (_, Kind::F64) => hex(&s[2..]).filter(|v| *v <= u64::MAX as u128),
                (_, Kind::F32) => hex(&s[2..]).filter(|v| *v <= u64::MAX as u128).map(|v| narrow(v as u64) as u128),
                _ => None,
            };
        }
        _ => {}
    }
    let (neg, body) = match s {
        [b'-', b @ ..] => (true, b),
        [b'+', b @ ..] => (false, b),
        b => (false, b),
    };
    let (mant, top) = (p - 1 + explicit as u32, (1u128 << e) - 1);
    let sign = (neg as u128) << (ty.bits() - 1);
    let first = if explicit { 1u128 << 63 } else { 0 };
    let quiet = 1u128 << (p - 2);
    let special = |payload: u128| Some(sign | top << mant | first | payload);
    match body {
        b"inf" => return special(0),
        b"qnan" => return special(quiet),
        b"nan" | b"snan" => {
            let v = hex(arg?.strip_prefix(b"0x")?)?;
            return (v < quiet).then(|| special(v | if body == b"nan" { quiet } else { 0 }))?;
        }
        _ => {}
    }
    let text = std::str::from_utf8(body).ok()?;
    let bits = match ty.kind() {
        Kind::F32 => text.parse::<f32>().ok()?.to_bits() as u128,
        Kind::F64 => text.parse::<f64>().ok()?.to_bits() as u128,
        _ => decimal(body, p, e, explicit)?,
    };
    Some(sign | bits)
}

/// A float written as the bits of a double. NaN payloads are kept, which a conversion would not promise.
fn narrow(b: u64) -> u32 {
    let f = f64::from_bits(b);
    if f.is_nan() { ((b >> 32) as u32 & 1 << 31) | 0x7f80_0000 | ((b >> 29) as u32 & 0x7f_ffff) } else { (f as f32).to_bits() }
}

/// Big natural numbers, just enough of them: little-endian words without zeros on top.
type Big = Vec<u32>;

fn mul_add(a: &mut Big, m: u32, add: u32) {
    let mut c = add as u64;
    for w in a.iter_mut() {
        c += *w as u64 * m as u64;
        *w = c as u32;
        c >>= 32;
    }
    if c > 0 {
        a.push(c as u32);
    }
}
fn shl(a: &mut Big, n: usize) {
    if a.is_empty() {
        return;
    }
    mul_add(a, 1 << (n % 32), 0);
    a.splice(0..0, std::iter::repeat_n(0, n / 32));
}
fn bit_len(a: &Big) -> i64 {
    a.last().map_or(0, |w| 32 * a.len() as i64 - w.leading_zeros() as i64)
}
fn cmp(a: &Big, b: &Big) -> Ordering {
    a.len().cmp(&b.len()).then_with(|| a.iter().rev().cmp(b.iter().rev()))
}
/// `a -= b`, with `a >= b`.
fn sub(a: &mut Big, b: &Big) {
    let mut borrow = 0i64;
    for (i, w) in a.iter_mut().enumerate() {
        let d = *w as i64 - b.get(i).copied().unwrap_or(0) as i64 + borrow;
        *w = d as u32;
        borrow = d >> 32;
    }
    while a.last() == Some(&0) {
        a.pop();
    }
}

/// Correctly rounded value of `123.45e-6`, for the formats Rust cannot parse.
fn decimal(s: &[u8], p: u32, e: u32, explicit: bool) -> Option<u128> {
    let (mut num, mut exp10, mut seen_dot, mut i): (Big, i64, _, _) = (Vec::new(), 0, false, 0);
    while i < s.len() {
        match s[i] {
            c @ b'0'..=b'9' => {
                mul_add(&mut num, 10, (c - b'0') as u32);
                exp10 -= seen_dot as i64;
            }
            b'.' if !seen_dot => seen_dot = true,
            b'e' | b'E' if i > 0 => {
                exp10 += std::str::from_utf8(&s[i + 1..]).ok()?.parse::<i64>().ok()?;
                break;
            }
            _ => return None,
        }
        i += 1;
    }
    if bit_len(&num) == 0 {
        return Some(0);
    }
    if exp10.abs() > 6000 {
        return None;
    }
    let mut den: Big = vec![1];
    for _ in 0..exp10.abs() {
        mul_add(if exp10 > 0 { &mut num } else { &mut den }, 10, 0);
    }
    // num / den = 1.xxx * 2^exp
    let mut exp = bit_len(&num) - bit_len(&den);
    if exp >= 0 { shl(&mut den, exp as usize) } else { shl(&mut num, -exp as usize) }
    if cmp(&num, &den) == Ordering::Less {
        exp -= 1;
        shl(&mut num, 1);
    }
    let bias = (1i64 << (e - 1)) - 1;
    let mut biased = exp + bias;
    // A subnormal has fewer bits.
    let mut bits = p as i64;
    if biased < 1 {
        bits += biased - 1;
        biased = 0;
    }
    if bits < 0 {
        return Some(0);
    }
    let mut m = 0u128;
    for _ in 0..bits {
        m <<= 1;
        if cmp(&num, &den) != Ordering::Less {
            sub(&mut num, &den);
            m |= 1;
        }
        shl(&mut num, 1);
    }
    // What is left, doubled once more, against one half.
    let up = match cmp(&num, &den) {
        Ordering::Greater => true,
        Ordering::Equal => m & 1 != 0 || bits == 0,
        Ordering::Less => false,
    };
    m += up as u128;
    if m >> p != 0 {
        m >>= 1;
        biased += 1;
    }
    if biased == 0 && m >> (p - 1) != 0 {
        biased = 1;
    }
    let top = (1i64 << e) - 1;
    if biased >= top {
        (biased, m) = (top, 1 << (p - 1));
    }
    Some(if explicit { (biased as u128) << 64 | m } else { (biased as u128) << (p - 1) | m & ((1 << (p - 1)) - 1) })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn integers() {
        assert_eq!(int(b"-1", 8), Some(255));
        assert_eq!(int(b"255", 8), Some(255));
        assert_eq!((int(b"256", 8), int(b"-129", 8), int(b"12a", 8)), (None, None, None));
        assert_eq!(int(b"-9223372036854775808", 64), Some(1 << 63));
        assert_eq!(int(b"u0xff", 32), Some(255));
        assert_eq!(wide_int(b"-2", 136).unwrap()[..], [&[254u8][..], &[255; 16]].concat());
        assert_eq!(wide_int(b"340282366920938463463374607431768211456", 256).unwrap()[16], 1);
        assert_eq!(int(b"s0xff", 32), Some(0xffff_ffff));
        assert_eq!(int(b"340282366920938463463374607431768211455", 128), Some(u128::MAX));
    }

    #[test]
    fn floats() {
        let f = |s: &str, t| float(s.as_bytes(), None, t);
        assert_eq!(f("1.000000e-01", Ty::F32), Some(0.1f32.to_bits() as u128));
        assert_eq!(f("0x3FB999999999999A", Ty::F64), Some(0.1f64.to_bits() as u128));
        assert_eq!(f("0x7FF4000000000000", Ty::F32), Some(0x7fa0_0000));
        assert_eq!(f("-1.5", Ty::F16), Some(0xbe00));
        assert_eq!(f("9.997550e-02", Ty::F16), Some(0x2e66));
        assert_eq!(f("6.553600e+04", Ty::F16), Some(0x7c00));
        assert_eq!(f("5.960460e-08", Ty::F16), Some(1));
        assert_eq!(f("1.000000e-08", Ty::F16), Some(0));
        assert_eq!(f("1.000000e+00", Ty::F80), Some(0x3fff_8000_0000_0000_0000));
        assert_eq!(f("1.000000e-01", Ty::F80), Some(0x3ffb_cccc_cccc_cccc_cccd));
        assert_eq!(f("1.000000e-01", Ty::F128), Some(0x3ffb_9999_9999_9999_9999_9999_9999_999a));
        assert_eq!(f("0xL00000000000000003FFF000000000001", Ty::F128), Some(0x3fff_0000_0000_0001 << 64));
        assert_eq!(f("+inf", Ty::F80), Some(0x7fff_8000_0000_0000_0000));
        assert_eq!(f("-qnan", Ty::F64), Some(0xfff8 << 48));
        assert_eq!(float(b"+snan", Some(b"0x4000000000000"), Ty::F64), Some(0x7ff4 << 48));
        assert_eq!(float(b"+nan", Some(b"0x7B"), Ty::F64), Some(0x7ff8 << 48 | 0x7b));
        assert_eq!(f("f0x7F7FFFFF", Ty::F32), Some(0x7f7f_ffff));
        // Every half, through the shortest decimal form of its value.
        for b in 0..0x7c00u32 {
            let (e, m) = (b >> 10, b & 1023);
            let v = if e == 0 { m as f64 / 2f64.powi(24) } else { (1024 + m) as f64 * 2f64.powi(e as i32 - 25) };
            assert_eq!(decimal(format!("{v:e}").as_bytes(), 11, 5, false), Some(b as u128), "{v}");
        }
    }
}
