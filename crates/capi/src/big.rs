//! Integers of any width and the binary float formats: what LLVM's APInt and APFloat do for constants.

/// Little-endian words, no leading zero word.
pub type Big = Vec<u64>;

pub fn words(bits: u32) -> usize {
    bits.div_ceil(64) as usize
}
fn trim(mut a: Big) -> Big {
    while a.last() == Some(&0) {
        a.pop();
    }
    a
}
/// Cuts to `bits` bits, with exactly as many words as they need.
pub fn fit(mut a: Big, bits: u32) -> Big {
    a.resize(words(bits), 0);
    if bits % 64 != 0
        && let Some(l) = a.last_mut()
    {
        *l &= u64::MAX >> (64 - bits % 64);
    }
    a
}
pub fn is_neg(a: &[u64], bits: u32) -> bool {
    bits > 0 && a[(bits as usize - 1) / 64] >> ((bits - 1) % 64) & 1 != 0
}
/// Extends from `from` bits to `to` bits.
pub fn extend(a: &[u64], from: u32, to: u32, signed: bool) -> Big {
    let neg = signed && is_neg(a, from);
    let mut r = fit(a.to_vec(), from);
    if neg {
        if from % 64 != 0 {
            *r.last_mut().unwrap() |= u64::MAX << (from % 64);
        }
        r.resize(words(to).max(r.len()), u64::MAX);
    }
    fit(r, to)
}
pub fn add(a: &[u64], b: &[u64], bits: u32) -> Big {
    let mut carry = 0u128;
    let r = a.iter().zip(b).map(|(&x, &y)| {
        carry += x as u128 + y as u128;
        let w = carry as u64;
        carry >>= 64;
        w
    });
    fit(r.collect(), bits)
}
pub fn not(a: &[u64], bits: u32) -> Big {
    fit(a.iter().map(|x| !x).collect(), bits)
}
pub fn neg(a: &[u64], bits: u32) -> Big {
    add(&not(a, bits), &fit(vec![1], bits), bits)
}
pub fn sub(a: &[u64], b: &[u64], bits: u32) -> Big {
    add(a, &neg(b, bits), bits)
}
/// Full product.
pub fn mul_full(a: &[u64], b: &[u64]) -> Big {
    let mut r = vec![0u64; a.len() + b.len()];
    for (i, &x) in a.iter().enumerate() {
        let mut carry = 0u128;
        for (j, &y) in b.iter().enumerate() {
            carry += x as u128 * y as u128 + r[i + j] as u128;
            r[i + j] = carry as u64;
            carry >>= 64;
        }
        r[i + b.len()] = carry as u64;
    }
    r
}
pub fn mul(a: &[u64], b: &[u64], bits: u32) -> Big {
    fit(mul_full(a, b), bits)
}
/// Number of bits up to the highest one set.
pub fn active(a: &[u64]) -> u32 {
    a.iter().rposition(|&w| w != 0).map_or(0, |i| i as u32 * 64 + 64 - a[i].leading_zeros())
}
pub fn shl(a: &[u64], n: u32) -> Big {
    let (w, b) = ((n / 64) as usize, n % 64);
    let mut r = vec![0; a.len() + w + 1];
    for (i, &x) in a.iter().enumerate() {
        r[i + w] |= x << b;
        if b != 0 {
            r[i + w + 1] |= x >> (64 - b);
        }
    }
    r
}
pub fn shr(a: &[u64], n: u32) -> Big {
    let (w, b) = ((n / 64) as usize, n % 64);
    let at = |i: usize| a.get(i).copied().unwrap_or(0);
    (0..a.len()).map(|i| at(i + w) >> b | if b != 0 { at(i + w + 1) << (64 - b) } else { 0 }).collect()
}
pub fn cmp(a: &[u64], b: &[u64]) -> std::cmp::Ordering {
    let n = a.len().max(b.len());
    let at = |v: &[u64], i: usize| v.get(i).copied().unwrap_or(0);
    (0..n).rev().map(|i| at(a, i).cmp(&at(b, i))).find(|o| o.is_ne()).unwrap_or(std::cmp::Ordering::Equal)
}
/// Quotient and remainder; the divisor is not zero.
pub fn divrem(a: &[u64], b: &[u64]) -> (Big, Big) {
    let b = trim(b.to_vec());
    if b.len() == 1 {
        let (q, r) = divrem_small(a, b[0]);
        return (q, vec![r]);
    }
    let n = active(a);
    let mut q = vec![0u64; a.len()];
    let mut r: Big = vec![0; b.len() + 1];
    for i in (0..n).rev() {
        // r = r * 2 + bit i of a
        let mut carry = a[i as usize / 64] >> (i % 64) & 1;
        for w in &mut r {
            let c = *w >> 63;
            *w = *w << 1 | carry;
            carry = c;
        }
        if cmp(&r, &b).is_ge() {
            let mut borrow = 0i128;
            for (j, w) in r.iter_mut().enumerate() {
                let d = *w as i128 - b.get(j).copied().unwrap_or(0) as i128 + borrow;
                *w = d as u64;
                borrow = d >> 64;
            }
            q[i as usize / 64] |= 1 << (i % 64);
        }
    }
    (q, r)
}
fn divrem_small(a: &[u64], b: u64) -> (Big, u64) {
    let mut r = 0u128;
    let mut q = vec![0; a.len()];
    for i in (0..a.len()).rev() {
        r = r << 64 | a[i] as u128;
        q[i] = (r / b as u128) as u64;
        r %= b as u128;
    }
    (q, r as u64)
}
pub fn to_string(a: &[u64]) -> String {
    if active(a) <= 64 {
        return a.first().copied().unwrap_or(0).to_string();
    }
    let mut parts = Vec::new();
    let mut a = trim(a.to_vec());
    while !a.is_empty() {
        let (q, r) = divrem_small(&a, 10u64.pow(19));
        parts.push(r);
        a = trim(q);
    }
    let mut s = parts.pop().unwrap().to_string();
    parts.iter().rev().for_each(|p| s.push_str(&format!("{p:019}")));
    s
}
pub fn to_signed_string(a: &[u64], bits: u32) -> String {
    if is_neg(a, bits) { format!("-{}", to_string(&neg(a, bits))) } else { to_string(a) }
}
/// Digits in a radix from 2 to 36, with an optional sign, cut to `bits`.
pub fn parse(s: &[u8], radix: u32, bits: u32) -> Option<Big> {
    let (minus, s) = match s.first()? {
        b'-' => (true, &s[1..]),
        b'+' => (false, &s[1..]),
        _ => (false, s),
    };
    let mut r: Big = vec![0; words(bits).max(1)];
    for &c in s {
        let mut carry = (c as char).to_digit(radix)? as u128;
        for w in &mut r {
            carry += *w as u128 * radix as u128;
            *w = carry as u64;
            carry >>= 64;
        }
    }
    let r = fit(r, bits);
    Some(if minus { neg(&r, bits) } else { r })
}

/// A binary float format.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Sem {
    pub bits: u32,
    /// Significant bits, the implicit one included.
    prec: u32,
    emax: i32,
    /// The top bit of the significand is stored.
    explicit: bool,
}

pub const HALF: Sem = Sem { bits: 16, prec: 11, emax: 15, explicit: false };
pub const BFLOAT: Sem = Sem { bits: 16, prec: 8, emax: 127, explicit: false };
pub const SINGLE: Sem = Sem { bits: 32, prec: 24, emax: 127, explicit: false };
pub const DOUBLE: Sem = Sem { bits: 64, prec: 53, emax: 1023, explicit: false };
pub const X87: Sem = Sem { bits: 80, prec: 64, emax: 16383, explicit: true };
pub const QUAD: Sem = Sem { bits: 128, prec: 113, emax: 16383, explicit: false };

#[derive(Copy, Clone, PartialEq, Debug)]
pub enum Num {
    Inf,
    /// Payload below the quiet bit, quiet.
    Nan(u128, bool),
    /// `.0 * 2^.1`
    Finite(u128, i32),
}

impl Sem {
    fn frac_bits(self) -> u32 {
        self.prec - 1 + self.explicit as u32
    }
    /// Sign and value of an encoding.
    pub fn unpack(self, bits: u128) -> (bool, Num) {
        let f = self.frac_bits();
        let ebits = self.bits - 1 - f;
        let e = (bits >> f) as i32 & ((1 << ebits) - 1);
        let sign = bits >> (self.bits - 1) & 1 != 0;
        let frac = bits & ((1 << f) - 1);
        let stored = self.prec - 1;
        let low = bits & ((1 << stored) - 1);
        let n = if e == (1 << ebits) - 1 {
            if low == 0 {
                Num::Inf
            } else {
                Num::Nan(low & !(1 << (stored - 1)), low >> (stored - 1) & 1 != 0)
            }
        } else if e == 0 {
            Num::Finite(frac, 1 - self.emax - stored as i32)
        } else {
            let m = if self.explicit { frac } else { frac | 1 << stored };
            Num::Finite(m, e - self.emax - stored as i32)
        };
        (sign, n)
    }
    fn assemble(self, sign: bool, e: u32, frac: u128) -> u128 {
        (sign as u128) << (self.bits - 1) | (e as u128) << self.frac_bits() | frac
    }
    pub fn inf(self, sign: bool) -> u128 {
        self.nan_with(sign, 0)
    }
    fn nan_with(self, sign: bool, low: u128) -> u128 {
        let top = if self.explicit { 1u128 << 63 } else { 0 };
        self.assemble(sign, 2 * self.emax as u32 + 1, low | top)
    }
    pub fn nan(self, sign: bool, payload: u128) -> u128 {
        self.nan_with(sign, 1 << (self.prec - 2) | payload & ((1 << (self.prec - 2)) - 1))
    }
    /// Nearest encoding of `m * 2^exp`, ties to even; `sticky` says something was cut below.
    fn round(self, sign: bool, m: &[u64], exp: i32, sticky: bool) -> u128 {
        let n = active(m) as i32;
        if n == 0 {
            return self.assemble(sign, 0, 0);
        }
        let emin = 1 - self.emax;
        // Exponent of the last bit kept.
        let mut last = (exp + n - self.prec as i32).max(emin - (self.prec as i32 - 1));
        let cut = last - exp;
        let mut v = if cut <= 0 {
            shl(m, (-cut) as u32)
        } else {
            let mut v = shr(m, cut as u32);
            let half = (cut as u32 - 1) as usize;
            let bit = m.get(half / 64).is_some_and(|w| w >> (half % 64) & 1 != 0);
            let below = sticky || m.iter().enumerate().any(|(i, &w)| {
                let lo = i * 64;
                if lo + 64 <= half { w != 0 } else if lo < half { w & ((1 << (half - lo)) - 1) != 0 } else { false }
            });
            if bit && (below || v[0] & 1 != 0) {
                v.push(0);
                for w in &mut v {
                    *w = w.wrapping_add(1);
                    if *w != 0 {
                        break;
                    }
                }
            }
            v
        };
        v.resize(v.len().max(2), 0);
        let mut v = v[0] as u128 | (v[1] as u128) << 64;
        if v >> self.prec & 1 != 0 {
            v >>= 1;
            last += 1;
        }
        let stored = self.prec - 1;
        if v >> stored == 0 {
            // Subnormal.
            return self.assemble(sign, 0, v);
        }
        let e = last + stored as i32 + self.emax;
        if e > 2 * self.emax {
            return self.inf(sign);
        }
        let frac = if self.explicit { v } else { v & ((1 << stored) - 1) };
        self.assemble(sign, e as u32, frac)
    }
    /// Converts an encoding to another format.
    pub fn convert(self, bits: u128, to: Sem) -> u128 {
        let (s, n) = self.unpack(bits);
        match n {
            Num::Inf => to.inf(s),
            Num::Nan(p, _) => {
                let (a, b) = (self.prec, to.prec);
                to.nan(s, if b >= a { p << (b - a) } else { p >> (a - b) })
            }
            Num::Finite(m, e) => to.round(s, &[m as u64, (m >> 64) as u64], e, false),
        }
    }
    pub fn from_f64(self, d: f64) -> u128 {
        if self == DOUBLE { d.to_bits() as u128 } else { DOUBLE.convert(d.to_bits() as u128, self) }
    }
    pub fn to_f64(self, bits: u128) -> f64 {
        f64::from_bits(self.convert(bits, DOUBLE) as u64)
    }
    /// From an integer.
    pub fn from_int(self, a: &[u64], bits: u32, signed: bool) -> u128 {
        if signed && is_neg(a, bits) { self.round(true, &neg(a, bits), 0, false) } else { self.round(false, a, 0, false) }
    }
    /// Truncated to an integer of `bits` bits; `None` when it does not fit.
    pub fn to_int(self, v: u128, bits: u32, signed: bool) -> Option<Big> {
        let (s, Num::Finite(m, e)) = self.unpack(v) else { return None };
        let m = [m as u64, (m >> 64) as u64];
        let i = if e >= 0 { shl(&m, e as u32) } else { shr(&m, (-e) as u32) };
        let n = active(&i);
        let limit = if signed { bits - 1 } else { bits };
        let min = signed && s && n == bits && i.iter().map(|w| w.count_ones()).sum::<u32>() == 1;
        if n > limit && !min || s && !signed && n > 0 {
            return None;
        }
        let i = fit(i, bits);
        Some(if s { neg(&i, bits) } else { i })
    }
    /// Reads a decimal or C hexadecimal number, "inf" or "nan".
    pub fn parse(self, s: &str) -> Option<u128> {
        let (sign, t) = match s.as_bytes().first()? {
            b'-' => (true, &s[1..]),
            b'+' => (false, &s[1..]),
            _ => (false, s),
        };
        match t.to_ascii_lowercase().as_str() {
            "inf" | "infinity" => return Some(self.inf(sign)),
            "nan" => return Some(self.nan(sign, 0)),
            _ => {}
        }
        if let Some(h) = t.strip_prefix("0x").or(t.strip_prefix("0X")) {
            let (digits, exp) = h.split_once(['p', 'P']).unwrap_or((h, "0"));
            let mut e: i32 = exp.parse().ok()?;
            let (int, frac) = digits.split_once('.').unwrap_or((digits, ""));
            e -= 4 * frac.len() as i32;
            let all = format!("{int}{frac}");
            return Some(self.round(sign, &parse(all.as_bytes(), 16, 4 * all.len() as u32 + 1)?, e, false));
        }
        let (digits, exp) = t.split_once(['e', 'E']).unwrap_or((t, "0"));
        let mut e: i64 = exp.parse().ok()?;
        let (int, frac) = digits.split_once('.').unwrap_or((digits, ""));
        e -= frac.len() as i64;
        let all = format!("{int}{frac}");
        if all.is_empty() || !all.bytes().all(|c| c.is_ascii_digit()) {
            return None;
        }
        if self == DOUBLE {
            return s.parse::<f64>().ok().map(|d| d.to_bits() as u128);
        }
        if self == SINGLE {
            return s.parse::<f32>().ok().map(|d| d.to_bits() as u128);
        }
        let m = parse(all.as_bytes(), 10, 4 * all.len() as u32 + 1)?;
        if active(&m) == 0 {
            return Some(self.assemble(sign, 0, 0));
        }
        let size = e + all.trim_start_matches('0').len() as i64;
        if size > 5000 {
            return Some(self.inf(sign));
        }
        if size < -5000 {
            return Some(self.assemble(sign, 0, 0));
        }
        if e >= 0 {
            return Some(self.round(sign, &mul_full(&m, &pow(10, e as u32)), 0, false));
        }
        let d = pow(10, (-e) as u32);
        // Enough extra bits for the quotient to have more than the precision.
        let k = (active(&d) + self.prec + 2).saturating_sub(active(&m));
        let (q, r) = divrem(&shl(&m, k), &d);
        Some(self.round(sign, &q, -(k as i32), active(&r) != 0))
    }
    /// Six digits in scientific notation, exactly as APFloat::toString(6, 0, false) makes them.
    fn six_digits(self, m: u128, exp: i32) -> String {
        const P: u32 = 6;
        let tz = m.trailing_zeros();
        let (m, mut exp) = (m >> tz, exp + tz as i32);
        let mut sig = vec![m as u64, (m >> 64) as u64];
        if exp > 0 {
            sig = shl(&sig, exp as u32);
            exp = 0;
        } else if exp < 0 {
            sig = mul_full(&sig, &pow(5, (-exp) as u32));
        }
        // It cuts before it rounds.
        let (bits, need) = (active(&sig), (P * 196 + 58) / 59);
        if bits > need {
            let tens = (bits - need) * 59 / 196;
            if tens > 0 {
                exp += tens as i32;
                sig = divrem(&sig, &pow(10, tens)).0;
            }
        }
        // Digits, least significant first, without trailing zeros.
        let mut d: Vec<u8> = to_string(&sig).bytes().rev().collect();
        let z = d.iter().take_while(|&&c| c == b'0').count();
        d.drain(..z);
        exp += z as i32;
        if d.len() > P as usize {
            let n = d.len();
            let mut first = n - P as usize;
            if d[first - 1] < b'5' {
                while first < n && d[first] == b'0' {
                    first += 1;
                }
                exp += first as i32;
                d.drain(..first);
            } else {
                let mut i = first;
                while i < n && d[i] == b'9' {
                    first += 1;
                    i += 1;
                }
                if i < n {
                    d[i] += 1;
                }
                exp += first as i32;
                if first == n {
                    d = vec![b'1'];
                } else {
                    d.drain(..first);
                }
            }
        }
        d.reverse();
        exp += d.len() as i32 - 1;
        let mut s = format!("{}.", d[0] as char);
        s.push_str(std::str::from_utf8(&d[1..]).unwrap());
        (d.len()..P as usize + 1).for_each(|_| s.push('0'));
        s.push_str(&format!("e{}{:02}", if exp < 0 { '-' } else { '+' }, exp.abs()));
        s
    }
    /// LLVM's text of a constant of this format.
    pub fn text(self, bits: u128) -> String {
        let (s, n) = self.unpack(bits);
        let sign = if s { "-" } else { "" };
        match n {
            Num::Inf => return if s { "-inf".into() } else { "+inf".into() },
            Num::Nan(0, true) => return if s { "-qnan".into() } else { "+qnan".into() },
            Num::Nan(p, quiet) => {
                let q = if quiet { "nan" } else { "snan" };
                return format!("{}{q}(0x{p:X})", if s { "-" } else { "+" });
            }
            Num::Finite(0, _) => return format!("{sign}0.000000e+00"),
            Num::Finite(m, e) => {
                let t = format!("{sign}{}", self.six_digits(m, e));
                if self.parse(&t) == Some(bits) {
                    return t;
                }
            }
        }
        let w = self.bits as usize / 4;
        format!("f0x{bits:0w$X}")
    }
}

fn pow(base: u64, mut n: u32) -> Big {
    let (mut r, mut b) = (vec![1u64], vec![base]);
    while n > 0 {
        if n & 1 != 0 {
            r = trim(mul_full(&r, &b));
        }
        n >>= 1;
        if n > 0 {
            b = trim(mul_full(&b, &b));
        }
    }
    r
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn integers() {
        let a = parse(b"123456789012345678901234567890", 10, 128).unwrap();
        assert_eq!(to_string(&a), "123456789012345678901234567890");
        let (q, r) = divrem(&a, &fit(vec![0, 1], 128));
        assert_eq!((to_string(&q), to_string(&r)), ("6692605942".into(), "14083847773837265618".into()));
        assert_eq!(to_signed_string(&parse(b"-5", 10, 100).unwrap(), 100), "-5");
        assert_eq!(shr(&shl(&a, 70), 70)[..2], a[..2]);
        assert_eq!(extend(&[0x80], 8, 128, true), vec![(-128i64) as u64, u64::MAX]);
    }

    #[test]
    fn floats() {
        assert_eq!(DOUBLE.text(0.1f64.to_bits() as u128), "1.000000e-01");
        assert_eq!(DOUBLE.text(123456789.0f64.to_bits() as u128), "f0x419D6F3454000000");
        assert_eq!(HALF.text(HALF.from_f64(0.1)), "9.997550e-02");
        assert_eq!(X87.text(X87.from_f64(0.1)), "f0x3FFBCCCCCCCCCCCCD000");
        assert_eq!(QUAD.text(QUAD.from_f64(0.1)), "f0x3FFB999999999999A000000000000000");
        assert_eq!(X87.parse("0.1").unwrap(), 0x3FFB_CCCC_CCCC_CCCC_CCCD);
        assert_eq!(QUAD.parse("0.1").unwrap(), 0x3FFB_9999_9999_9999_9999_9999_9999_999A);
        assert_eq!(QUAD.parse("1e4000").unwrap() >> 112, 0x73E6 + 0);
        assert_eq!(HALF.parse("65504").unwrap(), 0x7bff);
        assert_eq!(HALF.parse("6e-8").unwrap(), 1);
        assert_eq!(SINGLE.convert(1.5f32.to_bits() as u128, DOUBLE), 1.5f64.to_bits() as u128);
        assert_eq!(DOUBLE.to_int((-3.7f64).to_bits() as u128, 32, true), Some(vec![(-3i32) as u32 as u64]));
        assert_eq!(DOUBLE.to_int(256f64.to_bits() as u128, 8, false), None);
        assert_eq!(DOUBLE.from_int(&[u64::MAX], 64, true), (-1f64).to_bits() as u128);
    }
}
