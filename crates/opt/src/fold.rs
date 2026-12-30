//! Constant folding, one lane at a time on raw bits held in a `u128`.
use crate::soft;
use zeus_ir::*;

/// One scalar constant.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Lane {
    Bits(u128),
    Undef,
    Poison,
}
use Lane::{Bits, Poison, Undef};

#[inline]
pub const fn mask(bits: u32) -> u128 {
    if bits >= 128 { u128::MAX } else { (1 << bits) - 1 }
}
/// Sign-extends the low `bits` bits (1 to 128).
#[inline]
pub const fn sx(v: u128, bits: u32) -> i128 {
    ((v << (128 - bits)) as i128) >> (128 - bits)
}

/// Lane `i` of a constant (0 for a scalar). `None` when it is not a constant, or holds an address.
pub fn lane(f: &Func, v: Val, i: u32) -> Option<Lane> {
    let c = f.inst(v);
    Some(match c.op {
        Op::IConst | Op::FConst => Bits(c.imm() as u128),
        Op::Zero if !c.ty.is_agg() => Bits(0),
        Op::Undef => Undef,
        Op::Poison => Poison,
        // (A lane is 128 bits at most.)
        Op::WConst if c.ty.scalar().bits() <= 128 => {
            let w = &f.extra[c.a as usize..][..c.b as usize];
            let bits = c.ty.scalar().bits();
            let at = i * bits;
            let mut r = 0u128;
            let mut got = 0;
            let mut p = at;
            while got < bits {
                let word = (w[(p / 32) as usize] >> (p % 32)) as u128;
                r |= word << got;
                got += 32 - p % 32;
                p = (p / 32 + 1) * 32;
            }
            Bits(r & mask(bits))
        }
        Op::AggConst if c.ty.is_vec() => return lane(f, f.extra_vals(c.a, c.b)[i as usize], 0),
        _ => return None,
    })
}

/// The bits of a scalar constant, or of a vector whose lanes are all the same.
pub fn splat(f: &Func, v: Val) -> Option<u128> {
    let c = f.inst(v);
    if c.ty.is_int() && c.ty.bits() > 128 {
        return None;
    }
    match c.op {
        Op::IConst | Op::FConst => Some(c.imm() as u128),
        Op::Zero if !c.ty.is_agg() => Some(0),
        Op::WConst | Op::AggConst if !c.ty.is_agg() => {
            let Some(Bits(x)) = lane(f, v, 0) else { return None };
            (1..c.ty.lanes()).all(|i| lane(f, v, i) == Some(Bits(x))).then_some(x)
        }
        _ => None,
    }
}

/// A constant of type `ty` (scalar, or vector with that many lanes).
pub fn build(f: &mut Func, ty: Ty, lanes: &[Lane]) -> Val {
    debug_assert!(ty.is_vec() || ty.bits() <= 128, "constant of type {ty:?}");
    if lanes.iter().all(|&l| l == Poison) {
        return f.poison(ty);
    }
    if lanes.iter().all(|&l| matches!(l, Undef | Poison)) {
        return f.undef(ty);
    }
    // An undefined lane takes the value of the first defined one: that helps finding splats.
    let fill = lanes.iter().find_map(|l| if let Bits(b) = l { Some(*b) } else { None }).unwrap();
    let bits = ty.scalar().bits();
    if !ty.is_vec() && bits <= 64 {
        return if ty.is_float() { f.fconst(ty, fill as u64) } else { f.iconst(ty, fill as u64) };
    }
    let mut out = vec![0u8; ty.store_bytes() as usize];
    for (i, l) in lanes.iter().enumerate() {
        let v = if let Bits(b) = l { *b } else { fill };
        let at = i as u32 * bits;
        if bits % 8 == 0 {
            let n = (bits / 8) as usize;
            out[(at / 8) as usize..][..n].copy_from_slice(&v.to_le_bytes()[..n]);
        } else {
            for k in 0..bits {
                out[((at + k) / 8) as usize] |= ((v >> k & 1) as u8) << ((at + k) % 8);
            }
        }
    }
    f.wconst(ty, &out)
}

/// A scalar integer constant of any width, or a vector filled with it. Past 128 bits, `v` is sign-extended.
pub fn int(f: &mut Func, ty: Ty, v: u128) -> Val {
    let v = v & mask(ty.scalar().bits());
    if !ty.is_vec() && ty.bits() <= 64 {
        return f.iconst(ty, v as u64);
    }
    if v == 0 {
        return f.zero(ty);
    }
    let n = ty.store_bytes() as usize;
    if !ty.is_vec() && n > 16 {
        let mut bytes = vec![if v >> 127 == 1 { 0xff } else { 0u8 }; n];
        bytes[..16].copy_from_slice(&v.to_le_bytes());
        if ty.bits() % 8 != 0 {
            bytes[n - 1] &= (1 << (ty.bits() % 8)) - 1;
        }
        return f.wconst(ty, &bytes);
    }
    build(f, ty, &vec![Bits(v); ty.lanes() as usize])
}

pub fn all_ones(f: &mut Func, ty: Ty) -> Val {
    int(f, ty, u128::MAX)
}

/// A float constant (or a vector filled with it) nearest to `x`.
pub fn float(f: &mut Func, ty: Ty, x: f64) -> Val {
    let b = from_f64(ty.scalar(), x);
    if !ty.is_vec() && ty.bits() <= 64 {
        return f.fconst(ty, b as u64);
    }
    build(f, ty, &vec![Bits(b); ty.lanes() as usize])
}

/// The value of a float constant or splat, when `f64` holds it exactly.
pub fn as_f64(f: &Func, v: Val) -> Option<f64> {
    let t = f.ty(v).scalar();
    if !t.is_float() {
        return None;
    }
    let b = splat(f, v)?;
    if t.bits() <= 64 {
        return Some(to_f64(t, b));
    }
    let x = soft::convert(b, t, Ty::F64);
    (soft::convert(x, Ty::F64, t) == b).then(|| f64::from_bits(x as u64))
}

/// Exact for all the types up to 64 bits.
pub fn to_f64(ty: Ty, b: u128) -> f64 {
    match ty {
        Ty::F64 => f64::from_bits(b as u64),
        Ty::F32 => f32::from_bits(b as u32) as f64,
        _ => f64::from_bits(soft::convert(b, ty, Ty::F64) as u64),
    }
}
/// Rounds to nearest.
pub fn from_f64(ty: Ty, x: f64) -> u128 {
    match ty {
        Ty::F64 => x.to_bits() as u128,
        Ty::F32 => (x as f32).to_bits() as u128,
        _ => soft::convert(x.to_bits() as u128, Ty::F64, ty),
    }
}

/// (result, unsigned overflow, signed overflow)
pub fn add_ov(a: u128, b: u128, bits: u32) -> (u128, bool, bool) {
    let r = a.wrapping_add(b) & mask(bits);
    let (sa, sb, sr) = (sx(a, bits) < 0, sx(b, bits) < 0, sx(r, bits) < 0);
    (r, r < a, sa == sb && sr != sa)
}
pub fn sub_ov(a: u128, b: u128, bits: u32) -> (u128, bool, bool) {
    let r = a.wrapping_sub(b) & mask(bits);
    let (sa, sb, sr) = (sx(a, bits) < 0, sx(b, bits) < 0, sx(r, bits) < 0);
    (r, a < b, sa != sb && sr != sa)
}
pub fn mul_ov(a: u128, b: u128, bits: u32) -> (u128, bool, bool) {
    let r = a.wrapping_mul(b) & mask(bits);
    let u = a.checked_mul(b).is_none_or(|x| x > mask(bits));
    let s = sx(a, bits).checked_mul(sx(b, bits)).is_none_or(|x| x != sx(r, bits));
    (r, u, s)
}

/// An integer operation (Add to Xor) on `bits`-bit operands. A division by zero gives poison, as it is undefined.
pub fn bin(op: Op, fl: Fl, bits: u32, a: Lane, b: Lane) -> Lane {
    if a == Poison || b == Poison {
        return Poison;
    }
    if a == Undef && b == Undef && !op.is_div() {
        return Undef;
    }
    // Undef may be anything at each use: zero is as good as another value.
    let x = if let Bits(x) = a { x } else { 0 };
    let y = if let Bits(y) = b { y } else { 0 };
    let checked = |(r, u, s): (u128, bool, bool)| {
        if fl.has(Fl::NUW) && u || fl.has(Fl::NSW) && s { Poison } else { Bits(r) }
    };
    let exact = |lost: bool, r: u128| if lost && fl.has(Fl::EXACT) { Poison } else { Bits(r & mask(bits)) };
    let min = 1u128 << (bits - 1);
    match op {
        Op::Add => checked(add_ov(x, y, bits)),
        Op::Sub => checked(sub_ov(x, y, bits)),
        Op::Mul => checked(mul_ov(x, y, bits)),
        Op::UDiv | Op::URem | Op::SDiv | Op::SRem if y == 0 => Poison,
        Op::UDiv => exact(x % y != 0, x / y),
        Op::URem => Bits(x % y),
        Op::SDiv | Op::SRem if x == min && y == mask(bits) => Poison,
        Op::SDiv => {
            let (p, q) = (sx(x, bits), sx(y, bits));
            exact(p % q != 0, (p / q) as u128)
        }
        Op::SRem => Bits((sx(x, bits) % sx(y, bits)) as u128 & mask(bits)),
        Op::Shl | Op::LShr | Op::AShr if y >= bits as u128 => Poison,
        Op::Shl => {
            let r = x << y & mask(bits);
            checked((r, r >> y != x, sx(r, bits) >> y != sx(x, bits)))
        }
        Op::LShr => exact(x >> y << y != x, x >> y),
        Op::AShr => exact(x >> y << y != x, (sx(x, bits) >> y) as u128),
        Op::And => Bits(x & y),
        Op::Or if fl.has(Fl::DISJOINT) && x & y != 0 => Poison,
        Op::Or => Bits(x | y),
        Op::Xor => Bits(x ^ y),
        _ => unreachable!("not an integer operation"),
    }
}

/// A float operation (FAdd to FRem) on two lanes; `None` when it cannot be computed here (fp128).
pub fn fbin(op: Op, ty: Ty, a: Lane, b: Lane) -> Option<Lane> {
    if a == Poison || b == Poison {
        return Some(Poison);
    }
    // An undefined float operand: a NaN is one of the possible results, whatever the other one is.
    let (Bits(x), Bits(y)) = (a, b) else { return Some(Bits(soft::nan(ty))) };
    macro_rules! calc {
        ($t:ident, $x:expr, $y:expr) => {{
            let (x, y): ($t, $t) = ($x, $y);
            match op {
                Op::FAdd => x + y,
                Op::FSub => x - y,
                Op::FMul => x * y,
                Op::FDiv => x / y,
                _ => x % y,
            }
        }};
    }
    Some(Bits(match ty {
        Ty::F64 => canon(calc!(f64, f64::from_bits(x as u64), f64::from_bits(y as u64)).to_bits() as u128, ty),
        Ty::F32 => canon(calc!(f32, f32::from_bits(x as u32), f32::from_bits(y as u32)).to_bits() as u128, ty),
        // Twice the precision plus two bits: rounding twice changes nothing.
        Ty::F16 | Ty::BF16 if op != Op::FRem => canon(from_f64(ty, calc!(f64, to_f64(ty, x), to_f64(ty, y))), ty),
        Ty::F80 if op != Op::FRem => soft::f80_bin(op, x, y)?,
        _ => return None,
    }))
}

/// The host's NaNs may have the sign set: always make the same one.
fn canon(b: u128, ty: Ty) -> u128 {
    if soft::is_nan(b, ty) { soft::nan(ty) } else { b }
}

pub fn icmp(p: IPred, bits: u32, a: Lane, b: Lane) -> Lane {
    if a == Poison || b == Poison {
        return Poison;
    }
    let (Bits(x), Bits(y)) = (a, b) else { return if a == b { Undef } else { Bits(0).or_undef(p, bits, a, b) } };
    Bits(icmp_bits(p, bits, x, y) as u128)
}

impl Lane {
    /// Comparing an undefined value with a constant: false when some value of it gives false.
    fn or_undef(self, p: IPred, bits: u32, a: Lane, b: Lane) -> Lane {
        let test = |u: u128| {
            let x = if let Bits(x) = a { x } else { u };
            let y = if let Bits(y) = b { y } else { u };
            icmp_bits(p, bits, x, y)
        };
        let min = 1u128 << (bits - 1);
        let any = [0, 1 & mask(bits), min, min - 1, mask(bits)];
        if any.iter().all(|&u| test(u)) { Bits(1) } else { self }
    }
}

pub fn icmp_bits(p: IPred, bits: u32, x: u128, y: u128) -> bool {
    let (s, t) = (sx(x, bits), sx(y, bits));
    match p {
        IPred::Eq => x == y,
        IPred::Ne => x != y,
        IPred::Ugt => x > y,
        IPred::Uge => x >= y,
        IPred::Ult => x < y,
        IPred::Ule => x <= y,
        IPred::Sgt => s > t,
        IPred::Sge => s >= t,
        IPred::Slt => s < t,
        IPred::Sle => s <= t,
    }
}

pub fn fcmp(p: FPred, ty: Ty, a: Lane, b: Lane) -> Lane {
    if a == Poison || b == Poison {
        return Poison;
    }
    // Undef can be a NaN.
    let (Bits(x), Bits(y)) = (a, b) else { return Bits((p as u16 & 8 != 0) as u128) };
    let bit = match soft::compare(x, y, ty) {
        Some(std::cmp::Ordering::Equal) => 1,
        Some(std::cmp::Ordering::Greater) => 2,
        Some(std::cmp::Ordering::Less) => 4,
        None => 8,
    };
    Bits((p as u16 & bit != 0) as u128)
}

/// A conversion between scalar types; bitcasts only between types of the same size.
pub fn cast(op: Op, fl: Fl, from: Ty, to: Ty, a: Lane) -> Option<Lane> {
    let x = match a {
        Bits(x) => x,
        Poison => return Some(Poison),
        // An extension has known high bits.
        Undef if matches!(op, Op::Trunc | Op::BitCast | Op::PtrToInt | Op::IntToPtr) && from.bits() >= to.bits() => {
            return Some(Undef);
        }
        Undef => 0,
    };
    let (fb, tb) = (from.bits(), to.bits());
    let m = mask(tb);
    Some(Bits(match op {
        Op::Trunc => {
            let r = x & m;
            if fl.has(Fl::NUW) && r != x || fl.has(Fl::NSW) && sx(r, tb) != sx(x, fb) {
                return Some(Poison);
            }
            r
        }
        Op::ZExt | Op::UiToFp if fl.has(Fl::NNEG) && sx(x, fb) < 0 => return Some(Poison),
        Op::ZExt => x,
        Op::PtrToInt | Op::IntToPtr | Op::BitCast => x & m,
        Op::SExt => sx(x, fb) as u128 & m,
        Op::UiToFp => soft::from_int(false, x, to),
        Op::SiToFp => {
            let s = sx(x, fb);
            soft::from_int(s < 0, s.unsigned_abs(), to)
        }
        Op::FpTrunc | Op::FpExt => soft::convert(x, from, to),
        Op::FpToUi | Op::FpToSi => match soft::to_int(x, from, tb, op == Op::FpToSi) {
            Ok(r) => r,
            Err(_) => return Some(Poison),
        },
        _ => return None,
    }))
}

const SIGN_OF: fn(Ty) -> u128 = |t| 1 << (t.bits() - 1);

/// A float function of one operand.
fn float1(n: Intrinsic, ty: Ty, x: u128) -> Option<u128> {
    use Intrinsic::*;
    let sign = SIGN_OF(ty);
    match n {
        Fabs => return Some(x & !sign),
        Canonicalize if ty.bits() <= 64 => return Some(canon(x, ty)),
        _ => {}
    }
    if ty.bits() > 64 {
        return None;
    }
    if ty == Ty::F32 && n == Sqrt {
        return Some(canon(f32::from_bits(x as u32).sqrt().to_bits() as u128, ty));
    }
    let v = to_f64(ty, x);
    let r = match n {
        Sqrt => v.sqrt(),
        Floor => v.floor(),
        Ceil => v.ceil(),
        TruncF => v.trunc(),
        Rint | NearbyInt | RoundEven => v.round_ties_even(),
        Round => v.round(),
        _ => math1(n, v, ty)?,
    };
    Some(canon(from_f64(ty, r), ty))
}

/// The host's math library, for types it computes in.
fn math1(n: Intrinsic, v: f64, ty: Ty) -> Option<f64> {
    use Intrinsic::*;
    macro_rules! pick {
        ($m:ident) => {
            match ty {
                Ty::F64 => v.$m(),
                Ty::F32 => (v as f32).$m() as f64,
                _ => return None,
            }
        };
    }
    let r = match n {
        Sin => pick!(sin),
        Cos => pick!(cos),
        Tan => pick!(tan),
        Asin => pick!(asin),
        Acos => pick!(acos),
        Atan => pick!(atan),
        Sinh => pick!(sinh),
        Cosh => pick!(cosh),
        Tanh => pick!(tanh),
        Exp => pick!(exp),
        Exp2 => pick!(exp2),
        Log => pick!(ln),
        Log2 => pick!(log2),
        Log10 => pick!(log10),
        _ => return None,
    };
    Some(r)
}

fn float2(n: Intrinsic, ty: Ty, x: u128, y: u128) -> Option<u128> {
    use Intrinsic::*;
    let sign = SIGN_OF(ty);
    let (nx, ny) = (soft::is_nan(x, ty), soft::is_nan(y, ty));
    let less = || match soft::compare(x, y, ty) {
        Some(std::cmp::Ordering::Less) => true,
        Some(std::cmp::Ordering::Equal) => x & sign != 0 && y & sign == 0,
        _ => false,
    };
    Some(match n {
        Copysign => x & !sign | y & sign,
        MinNum | MaxNum | MinimumNum | MaximumNum if nx || ny => {
            if nx && ny {
                soft::nan(ty)
            } else if nx {
                y
            } else {
                x
            }
        }
        Minimum | Maximum if nx || ny => soft::nan(ty),
        MinNum | Minimum | MinimumNum => {
            if less() { x } else { y }
        }
        MaxNum | Maximum | MaximumNum => {
            if less() { y } else { x }
        }
        Pow | Atan2 if ty == Ty::F64 || ty == Ty::F32 => {
            let (a, b) = (to_f64(ty, x), to_f64(ty, y));
            let r = match (n, ty) {
                (Pow, Ty::F64) => a.powf(b),
                (Pow, _) => (a as f32).powf(b as f32) as f64,
                (_, Ty::F64) => a.atan2(b),
                _ => (a as f32).atan2(b as f32) as f64,
            };
            canon(from_f64(ty, r), ty)
        }
        _ => return None,
    })
}

/// As compiler-rt's `__powidf2`.
pub fn powi(mut a: f64, n: i32) -> f64 {
    let mut b = n;
    let mut r = 1.0;
    loop {
        if b & 1 != 0 {
            r *= a;
        }
        b /= 2;
        if b == 0 {
            break;
        }
        a *= a;
    }
    if n < 0 { 1.0 / r } else { r }
}

/// llvm.is.fpclass
fn fp_class(x: u128, ty: Ty) -> u32 {
    let neg = x & SIGN_OF(ty) != 0;
    if soft::is_nan(x, ty) {
        return if soft::is_quiet(x, ty) { 2 } else { 1 };
    }
    let k = match soft::kind(x, ty) {
        soft::Class::Zero => 0,
        soft::Class::Subnormal => 1,
        soft::Class::Normal => 2,
        _ => 3,
    };
    if neg { 0x20 >> k } else { 0x40 << k }
}

fn reverse(x: u128, bits: u32) -> u128 {
    x.reverse_bits() >> (128 - bits)
}

/// An integer intrinsic of one result, on one lane of `bits` bits.
fn int_intrin(n: Intrinsic, bits: u32, a: &[u128]) -> Option<Lane> {
    use Intrinsic::*;
    let m = mask(bits);
    let x = a[0];
    let y = a.get(1).copied().unwrap_or(0);
    let (s, t) = (sx(x, bits), sx(y, bits));
    let (smin, smax) = (1u128 << (bits - 1), m >> 1);
    let clamp = |r: (u128, bool, bool), signed: bool, high: u128| {
        if signed && r.2 || !signed && r.1 { high } else { r.0 }
    };
    Some(Bits(match n {
        Ctpop => x.count_ones() as u128,
        Ctlz if x == 0 && y & 1 != 0 => return Some(Poison),
        Cttz if x == 0 && y & 1 != 0 => return Some(Poison),
        Ctlz => (x.leading_zeros() - (128 - bits)) as u128,
        Cttz => x.trailing_zeros().min(bits) as u128,
        Bswap => x.swap_bytes() >> (128 - bits),
        BitReverse => reverse(x, bits),
        Fshl | Fshr => {
            let k = (a[2] % bits as u128) as u32;
            let k = if n == Fshl { k } else { bits - k };
            // a[0]:a[1] shifted left by k, the high half.
            if k == 0 {
                x
            } else if k == bits {
                y
            } else {
                (x << k | y >> (bits - k)) & m
            }
        }
        Abs if x == smin && y & 1 != 0 => return Some(Poison),
        Abs => s.unsigned_abs() & m,
        SMin => if s < t { x } else { y },
        SMax => if s > t { x } else { y },
        UMin => x.min(y),
        UMax => x.max(y),
        SAddSat => clamp(add_ov(x, y, bits), true, if s < 0 { smin } else { smax }),
        SSubSat => clamp(sub_ov(x, y, bits), true, if s < 0 { smin } else { smax }),
        UAddSat => clamp(add_ov(x, y, bits), false, m),
        USubSat => clamp(sub_ov(x, y, bits), false, 0),
        SShlSat | UShlSat if y >= bits as u128 => return Some(Poison),
        UShlSat => {
            let r = x << y & m;
            if r >> y != x { m } else { r }
        }
        SShlSat => {
            let r = x << y & m;
            if sx(r, bits) >> y != s { if s < 0 { smin } else { smax } } else { r }
        }
        Pdep => {
            let (mut r, mut src) = (0, x);
            for i in 0..bits {
                if y >> i & 1 != 0 {
                    r |= (src & 1) << i;
                    src >>= 1;
                }
            }
            r
        }
        Pext => {
            let (mut r, mut k) = (0, 0);
            for i in 0..bits {
                if y >> i & 1 != 0 {
                    r |= (x >> i & 1) << k;
                    k += 1;
                }
            }
            r
        }
        _ => return None,
    }))
}

fn crc32(mut crc: u32, data: u64, bytes: u32) -> u64 {
    for i in 0..bytes {
        crc ^= (data >> (8 * i)) as u8 as u32;
        for _ in 0..8 {
            crc = crc >> 1 ^ (if crc & 1 != 0 { 0x82f6_3b78 } else { 0 });
        }
    }
    crc as u64
}

/// A pure intrinsic with constant arguments. The arguments must all be constants.
fn intrin(ctx: &Ctx, f: &mut Func, i: &Inst) -> Option<Val> {
    use Intrinsic::*;
    let n = Intrinsic::from(i.sub);
    let args: [Val; 4] = std::array::from_fn(|k| if (k as u32) < i.b { Val(f.extra[i.a as usize + k]) } else { Val::NONE });
    let nargs = i.b as usize;
    if nargs == 0 || nargs > 4 {
        return None;
    }
    let a0 = args[0];
    let t0 = f.ty(a0);
    if t0.is_agg() || t0.scalar().is_ptr() && !matches!(n, PtrMask) {
        return None;
    }
    // Reductions.
    if n as u16 >= ReduceAdd as u16 && n as u16 <= ReduceFMaximum as u16 {
        let v = args[nargs - 1];
        let e = f.ty(v).scalar();
        let mut acc = if nargs == 2 { Some(lane(f, a0, 0)?) } else { None };
        for k in 0..f.ty(v).lanes() {
            let l = lane(f, v, k)?;
            let Some(p) = acc else {
                acc = Some(l);
                continue;
            };
            let two = |n: Intrinsic| match (p, l) {
                (Bits(x), Bits(y)) => {
                    if e.is_float() { float2(n, e, x, y).map(Bits) } else { int_intrin(n, e.bits(), &[x, y]) }
                }
                _ => Some(Poison),
            };
            let ib = |op| Some(bin(op, Fl(0), e.bits(), p, l));
            acc = Some(match n {
                ReduceAdd => ib(Op::Add),
                ReduceMul => ib(Op::Mul),
                ReduceAnd => ib(Op::And),
                ReduceOr => ib(Op::Or),
                ReduceXor => ib(Op::Xor),
                ReduceSMin => two(SMin),
                ReduceSMax => two(SMax),
                ReduceUMin => two(UMin),
                ReduceUMax => two(UMax),
                ReduceFAdd => fbin(Op::FAdd, e, p, l),
                ReduceFMul => fbin(Op::FMul, e, p, l),
                ReduceFMin => two(MinNum),
                ReduceFMax => two(MaxNum),
                ReduceFMinimum => two(Minimum),
                _ => two(Maximum),
            }?);
        }
        return Some(build(f, i.ty, &[acc?]));
    }
    // Results made of two fields.
    if matches!(n, SAddO | UAddO | SSubO | USubO | SMulO | UMulO) {
        let bits = t0.scalar().bits();
        let (mut r, mut o) = (Vec::new(), Vec::new());
        for k in 0..t0.lanes() {
            let (Bits(x), Bits(y)) = (lane(f, a0, k)?, lane(f, args[1], k)?) else { return None };
            let (v, u, s) = match n {
                SAddO | UAddO => add_ov(x, y, bits),
                SSubO | USubO => sub_ov(x, y, bits),
                _ => mul_ov(x, y, bits),
            };
            r.push(Bits(v));
            o.push(Bits(if matches!(n, SAddO | SSubO | SMulO) { s } else { u } as u128));
        }
        let (r, o) = (build(f, t0, &r), build(f, t0.with_scalar(Ty::I1), &o));
        return Some(f.agg_const(i.ty, &[r, o]));
    }
    if i.ty.is_agg() {
        let _ = ctx;
        return None;
    }
    // x86 masks.
    if matches!(n, X86Pmovmskb128 | X86Pmovmskb256 | X86Movmskps | X86Movmskpd | X86Movmskps256 | X86Movmskpd256) {
        let bits = t0.scalar().bits();
        let mut r = 0u64;
        for k in 0..t0.lanes() {
            if let Bits(x) = lane(f, a0, k)? {
                r |= ((x >> (bits - 1)) as u64 & 1) << k;
            }
        }
        return Some(f.iconst(i.ty, r));
    }
    let lanes = i.ty.lanes();
    let e = i.ty.scalar();
    let mut out = [Poison; 64];
    if lanes > 64 || t0.lanes() != lanes {
        return None;
    }
    for k in 0..lanes {
        let mut v = [0u128; 4];
        let mut undef = false;
        let mut poison = false;
        for j in 0..nargs {
            // Scalar second operands (powi, ldexp, "zero is poison") apply to every lane.
            let l = lane(f, args[j], if f.ty(args[j]).is_vec() { k } else { 0 })?;
            match l {
                Bits(x) => v[j] = x,
                Undef => undef = true,
                Poison => poison = true,
            }
        }
        if poison {
            continue;
        }
        if undef && !matches!(n, Expect | IsConstant) {
            return None;
        }
        let t = t0.scalar();
        out[k as usize] = match n {
            Expect => Bits(v[0]),
            IsConstant => Bits(1),
            PtrMask => Bits(v[0] & v[1]),
            UCmp | SCmp => {
                let bits = t.bits();
                let o = if n == UCmp { v[0].cmp(&v[1]) } else { sx(v[0], bits).cmp(&sx(v[1], bits)) };
                Bits(o as i8 as i128 as u128 & mask(e.bits()))
            }
            Fma | FMulAdd => match t {
                Ty::F64 => {
                    let [a, b, c] = std::array::from_fn(|k| f64::from_bits(v[k] as u64));
                    Bits(canon(a.mul_add(b, c).to_bits() as u128, t))
                }
                Ty::F32 => {
                    let [a, b, c] = std::array::from_fn(|k| f32::from_bits(v[k] as u32));
                    Bits(canon(a.mul_add(b, c).to_bits() as u128, t))
                }
                _ => return None,
            },
            LRint | LLRint | LRound | LLRound => {
                let r = float1(if matches!(n, LRint | LLRint) { RoundEven } else { Round }, t, v[0])?;
                match soft::to_int(r, t, e.bits(), true) {
                    Ok(x) => Bits(x),
                    Err(_) => return None,
                }
            }
            FpToSiSat | FpToUiSat => Bits(match soft::to_int(v[0], t, e.bits(), n == FpToSiSat) {
                Ok(x) => x,
                Err(sat) => sat,
            }),
            IsFpClass => Bits((fp_class(v[0], t) as u128 & v[1] != 0) as u128),
            Powi if matches!(t, Ty::F64 | Ty::F32) => {
                let p = v[1] as u32 as i32;
                if t == Ty::F64 {
                    Bits(canon(powi(to_f64(t, v[0]), p).to_bits() as u128, t))
                } else {
                    let mut r = 1f32;
                    let (mut a, mut b) = (to_f64(t, v[0]) as f32, p);
                    while b != 0 {
                        if b & 1 != 0 {
                            r *= a;
                        }
                        b /= 2;
                        a *= a;
                    }
                    Bits(canon((if p < 0 { 1.0 / r } else { r }).to_bits() as u128, t))
                }
            }
            Ldexp if t.bits() <= 64 => {
                let k = sx(v[1], f.ty(args[1]).scalar().bits()).clamp(-5000, 5000) as i32;
                Bits(soft::scale(v[0], t, k))
            }
            X86Crc32_8 | X86Crc32_16 | X86Crc32_32 | X86Crc32_64 => {
                let bytes = 1 << (n as u16 - X86Crc32_8 as u16);
                Bits(crc32(v[0] as u32, v[1] as u64, bytes) as u128)
            }
            _ if t.is_float() && e == t => {
                Bits(if nargs == 1 { float1(n, t, v[0])? } else { float2(n, t, v[0], v[1])? })
            }
            _ if t.is_int() && e == t => int_intrin(n, t.bits(), &v[..nargs.max(2)])?,
            _ => return None,
        };
    }
    Some(build(f, i.ty, &out[..lanes as usize]))
}

/// Field `i` of a constant aggregate or vector, as a constant.
pub fn field(ctx: &Ctx, f: &mut Func, v: Val, i: u32) -> Option<Val> {
    let c = *f.inst(v);
    let ty = ctx.types.field(c.ty, i as u64).0;
    match c.op {
        Op::AggConst => Some(f.extra_vals(c.a, c.b)[i as usize]),
        Op::Zero => Some(f.zero(ty)),
        Op::Undef => Some(f.undef(ty)),
        Op::Poison => Some(f.poison(ty)),
        Op::WConst if c.ty.is_vec() => {
            let l = lane(f, v, i)?;
            Some(build(f, ty, &[l]))
        }
        _ => None,
    }
}

/// `base + off`, `base` being a constant pointer.
pub fn offset(f: &mut Func, base: Val, off: i64) -> Option<Val> {
    let b = *f.inst(base);
    match b.op {
        Op::SymAddr => Some(f.sym_addr(Sym(b.a), b.sym_off().wrapping_add(off))),
        Op::IConst => Some(f.iconst(Ty::PTR, b.imm().wrapping_add(off as u64))),
        Op::Undef | Op::Poison => Some(base),
        _ if off == 0 => Some(base),
        _ => None,
    }
}

/// Works on integers of more than 128 bits: left alone everywhere.
#[inline]
pub fn too_wide(f: &Func, i: &Inst) -> bool {
    let big = |t: Ty| t.is_int() && t.0 >> 3 > 128;
    big(i.ty) || (i.op.is_int_bin() || i.op.is_cast() || matches!(i.op, Op::ICmp | Op::Store)) && big(f.ty(i.va())) || i.op == Op::Intrin && i.b > 0 && big(f.ty(Val(f.extra[i.a as usize])))
}

/// The result of an instruction whose operands are all constants.
pub fn inst(ctx: &Ctx, f: &mut Func, i: &Inst) -> Option<Val> {
    // Past what `nsw` and `nuw` promise, poison would do. But C programs that overflow by mistake work with LLVM, which keeps the result.
    match i.op {
        Op::Add | Op::Sub | Op::Mul | Op::Shl => strict(ctx, f, &i.with(i.flags.without(Fl::NSW | Fl::NUW))),
        _ => strict(ctx, f, i),
    }
}

/// The same by the letter of LLVM's rules: what an overflow gives is poison. The model the tests compare with.
pub fn strict(ctx: &Ctx, f: &mut Func, i: &Inst) -> Option<Val> {
    if too_wide(f, i) {
        return None;
    }
    let konst = |f: &Func, v: Val| f.op(v).is_const();
    use Op::*;
    match i.op {
        op if op.is_int_bin() || op.is_float_bin() || matches!(op, ICmp | FCmp) => {
            let (a, b) = (i.va(), i.vb());
            if !konst(f, a) || !konst(f, b) {
                return None;
            }
            let t = f.ty(a).scalar();
            let one = |x, y| {
                Some(match op {
                    ICmp => icmp(i.ipred(), t.bits(), x, y),
                    FCmp => fcmp(i.fpred(), t, x, y),
                    _ if t.is_float() => fbin(op, t, x, y)?,
                    _ => bin(op, i.flags, t.bits(), x, y),
                })
            };
            if !i.ty.is_vec() {
                let r = one(lane(f, a, 0)?, lane(f, b, 0)?)?;
                return Some(build(f, i.ty, &[r]));
            }
            let out: Option<Vec<Lane>> = (0..i.ty.lanes()).map(|k| one(lane(f, a, k)?, lane(f, b, k)?)).collect();
            Some(build(f, i.ty, &out?))
        }
        FNeg => {
            let a = i.va();
            if !konst(f, a) {
                return None;
            }
            let s = SIGN_OF(i.ty.scalar());
            let flip = |l| if let Bits(x) = l { Bits(x ^ s) } else { l };
            let out: Option<Vec<Lane>> = (0..i.ty.lanes()).map(|k| lane(f, a, k).map(flip)).collect();
            Some(build(f, i.ty, &out?))
        }
        BitCast => {
            let a = i.va();
            let from = f.ty(a);
            if !konst(f, a) || from.is_agg() || i.ty.is_agg() {
                return None;
            }
            if from == i.ty {
                return Some(a);
            }
            match f.op(a) {
                Undef => return Some(f.undef(i.ty)),
                Poison => return Some(f.poison(i.ty)),
                _ => {}
            }
            let (n, m) = (from.scalar().bits(), i.ty.scalar().bits());
            // Bit by bit through a flat buffer.
            let mut buf = vec![0u8; from.bits().div_ceil(8) as usize + 16];
            for k in 0..from.lanes() {
                if let Bits(x) = lane(f, a, k)? {
                    put_bits(&mut buf, k * n, n, x);
                }
            }
            let out: Vec<Lane> = (0..i.ty.lanes()).map(|k| Bits(get_bits(&buf, k * m, m))).collect();
            Some(build(f, i.ty, &out))
        }
        op if op.is_cast() => {
            let a = i.va();
            if !konst(f, a) {
                return None;
            }
            let from = f.ty(a).scalar();
            if !i.ty.is_vec() {
                let r = cast(op, i.flags, from, i.ty, lane(f, a, 0)?)?;
                return Some(build(f, i.ty, &[r]));
            }
            let out: Option<Vec<Lane>> =
                (0..i.ty.lanes()).map(|k| cast(op, i.flags, from, i.ty.scalar(), lane(f, a, k)?)).collect();
            Some(build(f, i.ty, &out?))
        }
        Freeze => {
            let a = i.va();
            match f.op(a) {
                Undef | Poison if !i.ty.is_agg() => Some(f.zero(i.ty)),
                IConst | FConst | WConst | Zero | SymAddr | BlockAddr => Some(a),
                _ => None,
            }
        }
        Select => {
            let c = i.va();
            if !konst(f, c) {
                return None;
            }
            if !f.ty(c).is_vec() {
                return match lane(f, c, 0)? {
                    Bits(x) => Some(if x != 0 { i.vb() } else { i.vc() }),
                    Lane::Poison => Some(f.poison(i.ty)),
                    Lane::Undef => Some(if konst(f, i.vb()) { i.vb() } else { i.vc() }),
                };
            }
            if let Some(x) = splat(f, c) {
                return Some(if x != 0 { i.vb() } else { i.vc() });
            }
            if !konst(f, i.vb()) || !konst(f, i.vc()) {
                return None;
            }
            let out: Option<Vec<Lane>> = (0..i.ty.lanes())
                .map(|k| match lane(f, c, k)? {
                    Bits(1) => lane(f, i.vb(), k),
                    Lane::Poison => Some(Lane::Poison),
                    _ => lane(f, i.vc(), k),
                })
                .collect();
            Some(build(f, i.ty, &out?))
        }
        Gep => {
            let idx = i.vb();
            let k = if idx.is_none() { 0 } else { f.as_sconst(idx)? };
            offset(f, i.va(), k.wrapping_mul(i.sub as i64).wrapping_add(i.disp() as i64))
        }
        ExtractValue => {
            if !konst(f, i.va()) {
                return None;
            }
            field(ctx, f, i.va(), i.b)
        }
        InsertValue => {
            let n = ctx.types.fields(i.ty);
            if n > 64 || !konst(f, i.va()) || !konst(f, i.vb()) {
                return None;
            }
            let fields: Option<Vec<Val>> =
                (0..n as u32).map(|k| if k == i.c { Some(i.vb()) } else { field(ctx, f, i.va(), k) }).collect();
            Some(f.agg_const(i.ty, &fields?))
        }
        ExtractElt => {
            let (v, k) = (i.va(), i.vb());
            if !konst(f, v) {
                return None;
            }
            let Some(k) = f.as_iconst(k) else {
                let s = splat(f, v)?;
                return Some(build(f, i.ty, &[Bits(s)]));
            };
            if k >= f.ty(v).lanes() as u64 {
                return Some(f.poison(i.ty));
            }
            field(ctx, f, v, k as u32)
        }
        InsertElt => {
            let k = f.as_iconst(i.vc())?;
            if !konst(f, i.va()) || !konst(f, i.vb()) {
                return None;
            }
            let n = i.ty.lanes();
            if k >= n as u64 {
                return Some(f.poison(i.ty));
            }
            let lanes: Option<Vec<Lane>> =
                (0..n).map(|j| if j as u64 == k { lane(f, i.vb(), 0) } else { lane(f, i.va(), j) }).collect();
            if let Some(l) = lanes {
                // Keep "poison but this lane" as it is: a splat being built.
                if l.iter().filter(|l| matches!(l, Bits(_))).count() == n as usize || n == 1 {
                    return Some(build(f, i.ty, &l));
                }
            }
            let mut fields = Vec::with_capacity(n as usize);
            for j in 0..n {
                fields.push(if j as u64 == k { i.vb() } else { field(ctx, f, i.va(), j)? });
            }
            Some(f.agg_const(i.ty, &fields))
        }
        Shuffle => {
            let (a, b) = (i.va(), i.vb());
            if !konst(f, a) || !konst(f, b) {
                return None;
            }
            let n = f.ty(a).lanes();
            let mut out = Vec::with_capacity(i.ty.lanes() as usize);
            for k in 0..i.ty.lanes() {
                let m = f.extra[(i.c + k) as usize];
                out.push(if m == u32::MAX {
                    Lane::Poison
                } else if m < n {
                    lane(f, a, m)?
                } else {
                    lane(f, b, m - n)?
                });
            }
            Some(build(f, i.ty, &out))
        }
        Intrin => {
            let n = Intrinsic::from(i.sub);
            if !n.is_pure() || !f.extra_vals(i.a, i.b).iter().all(|&v| f.op(v).is_const()) {
                return None;
            }
            intrin(ctx, f, i)
        }
        _ => None,
    }
}

pub(crate) fn put_bits(buf: &mut [u8], at: u32, n: u32, v: u128) {
    if at % 8 == 0 && n % 8 == 0 {
        buf[(at / 8) as usize..][..(n / 8) as usize].copy_from_slice(&v.to_le_bytes()[..(n / 8) as usize]);
        return;
    }
    for k in 0..n {
        buf[((at + k) / 8) as usize] |= ((v >> k & 1) as u8) << ((at + k) % 8);
    }
}
pub(crate) fn get_bits(buf: &[u8], at: u32, n: u32) -> u128 {
    if at % 8 == 0 && n % 8 == 0 {
        let mut w = [0; 16];
        w[..(n / 8) as usize].copy_from_slice(&buf[(at / 8) as usize..][..(n / 8) as usize]);
        return u128::from_le_bytes(w);
    }
    (0..n).map(|k| ((buf[((at + k) / 8) as usize] >> ((at + k) % 8) & 1) as u128) << k).fold(0, |a, b| a | b)
}

/// A variable that never changes and whose bytes are the ones the program will see.
pub fn constant_data(ctx: &Ctx, s: Sym) -> Option<(u64, Init)> {
    let y = ctx.syms.get(s.0 as usize)?;
    match y.kind {
        SymKind::Data { size, init, constant: true } if init != Init::Extern && !y.linkage.is_interposable() => {
            Some((size, init))
        }
        _ => None,
    }
}

/// Bytes `off..off + n` of a constant variable, when they hold no address.
pub fn constant_bytes(ctx: &Ctx, s: Sym, off: i64, n: u64) -> Option<std::borrow::Cow<'_, [u8]>> {
    let (size, init) = constant_data(ctx, s)?;
    if off < 0 || (off as u64).checked_add(n)? > size {
        return None;
    }
    match init {
        Init::Bytes { off: at, .. } => {
            let o = off as u64;
            let r = ctx.init_relocs(s);
            let k = r.partition_point(|r| r.at + 8 <= o);
            if r.get(k).is_some_and(|r| r.at < o + n) {
                return None;
            }
            Some(ctx.data[at + off as usize..][..n as usize].into())
        }
        _ => Some(vec![0; n as usize].into()),
    }
}

/// A load of a scalar or a vector from a constant variable.
pub fn load(ctx: &Ctx, f: &mut Func, ty: Ty, ptr: Val) -> Option<Val> {
    let p = *f.inst(ptr);
    if p.op != Op::SymAddr || ty.is_agg() || ty.is_void() {
        return None;
    }
    let (s, off) = (Sym(p.a), p.sym_off());
    let n = ty.store_bytes() as u64;
    if n > 64 {
        return None;
    }
    let Some(b) = constant_bytes(ctx, s, off, n) else {
        constant_data(ctx, s)?;
        // The address of something.
        if ty != Ty::PTR || off < 0 {
            return None;
        }
        let r = ctx.init_relocs(s);
        let r = r[r.binary_search_by_key(&(off as u64), |r| r.at).ok()?];
        return (r.kind == DataRelocKind::Abs64).then(|| f.sym_addr(r.sym, r.addend));
    };
    let (from, to) = ctx.defined_part(s, off as u64, off as u64 + n);
    if from == to {
        return Some(f.undef(ty));
    }
    let bits = ty.scalar().bits();
    if ty.is_vec() && bits % 8 != 0 || bits > 128 {
        return None;
    }
    let lanes: Vec<Lane> = (0..ty.lanes()).map(|k| Bits(get_bits(&b, k * bits, bits.next_multiple_of(8)) & mask(bits))).collect();
    Some(build(f, ty, &lanes))
}
