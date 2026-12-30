//! What operations cost on x86-64, scalar and vector, by feature set. In half micro-operations: a plain add is 2.
//! Reciprocal throughput is what counts (loops) except for divisions, which are not pipelined.
use zeus_ir::{Feat, FPred, IPred, Intrinsic, Op, Ty};

/// What is known of a second operand (shift amounts, multipliers, divisors).
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Arg {
    Any,
    /// The same value on every lane.
    Uniform,
    /// Constants.
    Const,
    /// The same constant on every lane.
    Splat(u64),
}

#[derive(Copy, Clone, Debug)]
pub struct Cost {
    pub feat: Feat,
}

/// More than any gain: "there is no vector form".
pub const NEVER: i32 = 1 << 20;

/// An operation: result type `ty`, operand type `from` (both scalar), `n` lanes, 1 for the scalar form.
#[derive(Copy, Clone, Debug)]
pub struct Shape {
    pub op: Op,
    pub sub: u16,
    pub ty: Ty,
    pub from: Ty,
    pub n: u32,
    pub arg: Arg,
}

impl Cost {
    pub fn new(feat: Feat) -> Cost {
        Cost { feat }
    }
    pub fn sse41(&self) -> bool {
        self.feat.has(Feat::SSE41)
    }
    pub fn ssse3(&self) -> bool {
        self.feat.has(Feat::SSSE3)
    }
    pub fn avx2(&self) -> bool {
        self.feat.has(Feat::AVX2)
    }
    /// Bits of the widest register we use.
    pub fn width(&self) -> u32 {
        if self.avx2() { 256 } else { 128 }
    }
    /// Registers a vector of that many lanes takes.
    pub fn regs(&self, elt: Ty, n: u32) -> i32 {
        (elt.bits().max(8) * n).div_ceil(self.width()).max(1) as i32
    }
    /// Can `ty` be a lane?
    pub fn lane_ok(ty: Ty) -> bool {
        matches!(ty, Ty::I8 | Ty::I16 | Ty::I32 | Ty::I64 | Ty::F32 | Ty::F64 | Ty::PTR)
    }

    pub fn op(&self, s: Shape) -> i32 {
        if s.n == 1 { self.scalar(s) } else { self.vector(s) }
    }

    /// Cycles from the operands to the result. For computations where each turn of a loop waits for the one before.
    pub fn latency(&self, s: Shape) -> i32 {
        let vec = s.n > 1;
        let bits = s.ty.bits();
        match s.op {
            Op::Mul if !vec => 3,
            Op::Mul if s.arg == Arg::Const || !matches!(s.arg, Arg::Splat(c) if c.count_ones() <= 2) => match bits {
                16 => 5,
                32 if self.sse41() => 10,
                _ => 8,
            },
            Op::Mul => 3,
            Op::FAdd | Op::FSub | Op::FMul => 4,
            Op::FDiv => 13,
            Op::UDiv | Op::URem | Op::SDiv | Op::SRem => 12,
            Op::ZExt | Op::Trunc | Op::BitCast | Op::Freeze if !vec => 0,
            Op::SiToFp | Op::UiToFp | Op::FpToSi | Op::FpToUi | Op::FpExt | Op::FpTrunc => 4,
            Op::Shl | Op::LShr | Op::AShr if vec && !matches!(s.arg, Arg::Uniform | Arg::Splat(_)) && !self.avx2() => 4,
            Op::Select if vec && !self.sse41() => 2,
            Op::Load => 5,
            Op::Intrin => match Intrinsic::from(s.sub) {
                Intrinsic::Fshl | Intrinsic::Fshr if vec => 2,
                Intrinsic::Fma | Intrinsic::FMulAdd => if self.feat.has(Feat::FMA) { 4 } else { 8 },
                Intrinsic::Sqrt => 14,
                // Counted in half operations.
                i => (self.intrinsic(i, s.ty, s.n) / self.regs(s.ty, s.n) / 2).clamp(1, 12),
            },
            _ => 1,
        }
    }

    fn scalar(&self, s: Shape) -> i32 {
        let wide = s.ty.bits() > 64;
        match s.op {
            Op::Mul if s.ty.is_int() => 2,
            Op::UDiv | Op::URem => match s.arg {
                Arg::Splat(c) if c.is_power_of_two() => 2,
                Arg::Splat(_) => 8,
                _ => 24,
            },
            Op::SDiv | Op::SRem => match s.arg {
                Arg::Splat(c) if c.is_power_of_two() => 6,
                Arg::Splat(_) => 9,
                _ => 24,
            },
            Op::FDiv => 8,
            Op::FRem => 80,
            Op::ZExt | Op::Trunc | Op::BitCast | Op::Freeze | Op::PtrToInt | Op::IntToPtr | Op::Gep => 0,
            Op::SExt => 1,
            Op::Select if s.ty.is_float() => 5,
            Op::UiToFp if s.from.bits() == 64 => 8,
            Op::FpToUi if s.ty.bits() == 64 => 8,
            Op::Intrin => self.intrinsic(Intrinsic::from(s.sub), s.ty, 1),
            _ if wide => 8,
            _ => 2,
        }
    }

    fn vector(&self, s: Shape) -> i32 {
        let Shape { op, ty, from, n, arg, .. } = s;
        let bits = ty.bits();
        let regs = self.regs(ty, n);
        let (sse41, avx2) = (self.sse41(), self.avx2());
        match op {
            Op::Add | Op::Sub => 2 * regs,
            Op::And | Op::Or | Op::Xor => 2 * regs,
            // Two shifts and an addition at most.
            Op::Mul if bits >= 32 && matches!(arg, Arg::Splat(c) if c.count_ones() <= 2 || c.wrapping_add(1).is_power_of_two()) => {
                regs * if matches!(arg, Arg::Splat(c) if c.is_power_of_two()) { 2 } else { 4 }
            }
            Op::Mul => {
                regs * match bits {
                    8 => 10,
                    16 => 2,
                    32 if sse41 => 4,
                    32 => 11,
                    _ => 15,
                }
            }
            Op::Shl | Op::LShr | Op::AShr => {
                let uniform = matches!(arg, Arg::Uniform | Arg::Splat(_));
                let left = op == Op::Shl;
                regs * match bits {
                    8 if uniform => if op == Op::AShr { 8 } else { 4 },
                    8 => 24,
                    16 | 32 if uniform => 2,
                    64 if uniform => if op == Op::AShr { if avx2 { 8 } else { 10 } } else { 2 },
                    // A constant multiplier does a left shift; the high half of a product, a right one.
                    16 if arg == Arg::Const => if left { 2 } else { 6 },
                    32 if avx2 => 2,
                    64 if avx2 => if op == Op::AShr { 8 } else { 2 },
                    32 if arg == Arg::Const && left => if sse41 { 4 } else { 11 },
                    16 => if avx2 { 10 } else { 24 },
                    32 => if left { 12 } else { 16 },
                    _ => if op == Op::AShr { 14 } else { 8 },
                }
            }
            Op::UDiv | Op::SDiv | Op::URem | Op::SRem => match arg {
                Arg::Splat(c) if c != 0 && matches!(bits, 16 | 32) => {
                    let pow = c.is_power_of_two();
                    let div = match (op, pow) {
                        (Op::UDiv | Op::URem, true) => 2,
                        (_, true) => 6,
                        _ if bits == 16 => 6,
                        _ => 14,
                    };
                    let back = match op {
                        Op::URem if pow => 0,
                        Op::URem | Op::SRem => 2 + if bits == 32 && !sse41 { 11 } else { 4 },
                        _ => 0,
                    };
                    regs * (div + back)
                }
                _ => NEVER,
            },
            Op::FAdd | Op::FSub | Op::FMul => 2 * regs,
            Op::FDiv => regs * if self.width() == 256 && n * bits > 128 { 14 } else { 8 },
            Op::FRem => NEVER,
            Op::FNeg => 2 * regs,
            Op::ICmp => {
                let p = IPred::from(s.sub);
                let r = self.regs(from, n);
                let base = match (p, from.bits()) {
                    (IPred::Eq | IPred::Ne, 64) if !sse41 => 6,
                    (IPred::Eq, _) => 2,
                    (IPred::Ne, _) => 3,
                    (_, 64) if !self.feat.has(Feat::SSE42) => 16,
                    (IPred::Sgt | IPred::Slt, _) => 2,
                    (IPred::Sge | IPred::Sle, _) => 3,
                    // By a minimum, or by flipping the sign bits.
                    (IPred::Uge | IPred::Ule, b) if b == 8 || sse41 && b < 64 => 4,
                    (_, 8) => 5,
                    _ => 6,
                };
                r * base
            }
            Op::FCmp => self.regs(from, n) * if matches!(FPred::from(s.sub), FPred::Ueq | FPred::One) && !avx2 { 6 } else { 2 },
            Op::Select => regs * if sse41 { 4 } else { 6 },
            Op::Freeze | Op::BitCast | Op::PtrToInt | Op::IntToPtr => 0,
            Op::Trunc | Op::ZExt | Op::SExt | Op::FpToUi | Op::FpToSi | Op::UiToFp | Op::SiToFp | Op::FpTrunc | Op::FpExt => {
                self.cast(op, from, ty, n)
            }
            Op::Intrin => self.intrinsic(Intrinsic::from(s.sub), ty, n),
            Op::Load | Op::Store => 2 * regs,
            _ => NEVER,
        }
    }

    fn cast(&self, op: Op, from: Ty, to: Ty, n: u32) -> i32 {
        let (fb, tb) = (from.bits(), to.bits());
        let wide = self.regs(if fb > tb { from } else { to }, n);
        match op {
            // Masks are full lanes already.
            Op::ZExt if fb == 1 => 2 * wide,
            Op::SExt if fb == 1 => if tb == 32 { 0 } else { 2 * wide },
            Op::Trunc if tb == 1 => 4 * wide,
            Op::ZExt | Op::SExt => {
                let steps = (tb / fb).ilog2() as i32;
                if self.sse41() {
                    2 * wide
                } else {
                    // Unpacking against zeros, or against a shifted copy.
                    2 * wide + 2 * (steps - 1) + if op == Op::SExt { 2 * wide } else { 0 }
                }
            }
            Op::Trunc => {
                let steps = (fb / tb).ilog2() as i32;
                match (fb, tb) {
                    // One shuffle takes the low halves of two registers.
                    (64, 32) => 2 * (wide + 1) / 2 + if self.avx2() && wide * 256 > 128 { 1 } else { 0 },
                    _ if self.avx2() => 2 * wide + 2 * steps,
                    // Masking, then packing.
                    _ => 4 * wide + 2 * (steps - 1),
                }
            }
            Op::SiToFp | Op::UiToFp => {
                let unsigned = op == Op::UiToFp;
                match (fb, tb) {
                    (32, 32) => wide * if unsigned { 12 } else { 2 },
                    (32, 64) => wide * if unsigned { 8 } else { 3 },
                    (8 | 16, _) => {
                        let widen = Ty::I32;
                        self.cast(if unsigned { Op::ZExt } else { Op::SExt }, from, widen, n) + self.cast(Op::SiToFp, widen, to, n)
                    }
                    (1, _) => 4 * wide,
                    (64, 64) => wide * if unsigned { 14 } else { 12 },
                    _ => NEVER,
                }
            }
            Op::FpToSi => match (fb, tb) {
                (32, 32) => 2 * wide,
                (64, 32) => 4 * wide,
                (_, 8 | 16) => self.cast(Op::FpToSi, from, Ty::I32, n) + self.cast(Op::Trunc, Ty::I32, to, n),
                _ => NEVER,
            },
            Op::FpToUi => match (fb, tb) {
                (_, 8 | 16) => self.cast(Op::FpToSi, from, Ty::I32, n) + self.cast(Op::Trunc, Ty::I32, to, n),
                (32, 32) => 12 * wide,
                (64, 32) => 14 * wide,
                _ => NEVER,
            },
            Op::FpTrunc | Op::FpExt if fb.min(tb) == 32 => 4 * wide,
            _ => NEVER,
        }
    }

    fn intrinsic(&self, i: Intrinsic, ty: Ty, n: u32) -> i32 {
        use Intrinsic::*;
        let bits = ty.bits();
        let regs = self.regs(ty, n);
        let vec = n > 1;
        let sse41 = self.sse41();
        match i {
            Fabs => 2 * regs,
            Copysign => 6 * regs,
            Sqrt => regs * if n * bits > 128 { 18 } else { 10 },
            Fma if self.feat.has(Feat::FMA) => 2 * regs,
            FMulAdd => if self.feat.has(Feat::FMA) { 2 * regs } else { 4 * regs },
            Floor | Ceil | TruncF | Rint | NearbyInt | RoundEven => if sse41 { 4 * regs } else if vec { NEVER } else { 30 },
            MinNum | MaxNum | MinimumNum | MaximumNum => 8 * regs,
            Minimum | Maximum => 12 * regs,
            X86Minps | X86Maxps | X86Minpd | X86Maxpd => 2 * regs,
            SMin | SMax | UMin | UMax if !vec => 4,
            SMin | SMax => {
                regs * match bits {
                    16 => 2,
                    8 | 32 if sse41 => 2,
                    64 => if self.feat.has(Feat::SSE42) { 6 } else { 22 },
                    _ => 8,
                }
            }
            UMin | UMax => {
                regs * match bits {
                    8 => 2,
                    16 | 32 if sse41 => 2,
                    16 => 4,
                    64 => if self.feat.has(Feat::SSE42) { 10 } else { 26 },
                    _ => 12,
                }
            }
            Abs if !vec => 4,
            Abs => regs * if bits == 64 { if self.feat.has(Feat::SSE42) { 8 } else { 10 } } else if self.ssse3() { 2 } else { 6 },
            SAddSat | UAddSat | SSubSat | USubSat => match bits {
                _ if !vec => 6,
                8 | 16 => 2 * regs,
                _ => 10 * regs,
            },
            Ctpop if !vec => if self.feat.has(Feat::POPCNT) { 2 } else { 20 },
            Ctpop if self.ssse3() => regs * if bits == 8 { 12 } else { 16 },
            Bswap if !vec => 2,
            Bswap => regs * if self.ssse3() { 2 } else { 10 },
            Fshl | Fshr if !vec => 2,
            Fshl | Fshr if bits >= 16 => 6 * regs,
            Ctlz | Cttz | BitReverse if !vec => 4,
            _ => if vec { NEVER } else { 40 },
        }
    }

    /// One scalar on every lane.
    pub fn splat(&self, elt: Ty, n: u32) -> i32 {
        let _ = n;
        match elt.bits() {
            _ if elt.is_float() => 2,
            1 => 6,
            _ if self.avx2() => 4,
            8 if !self.ssse3() => 8,
            8 | 16 => 6,
            _ => 4,
        }
    }
    /// A scalar into a lane of a register that has others.
    pub fn insert(&self, elt: Ty, lane: u32) -> i32 {
        match elt.bits() {
            _ if elt.is_float() => if lane == 0 { 0 } else { 2 },
            64 => if lane == 0 { 2 } else { 4 },
            1 => 6,
            _ => if lane == 0 { 2 } else { 4 },
        }
    }
    pub fn extract(&self, elt: Ty, lane: u32, n: u32) -> i32 {
        let far = lane * elt.bits() >= 128 && n * elt.bits() > 128;
        let base = match elt.bits() {
            _ if elt.is_float() => if lane == 0 { 0 } else { 2 },
            1 => 6,
            _ if lane == 0 => 2,
            8 | 32 if !self.sse41() => 4,
            _ => 4,
        };
        base + if far { 2 } else { 0 }
    }
    /// Lanes of one vector in another order.
    pub fn permute(&self, elt: Ty, n: u32) -> i32 {
        let regs = self.regs(elt, n);
        let one = match elt.bits() {
            32 | 64 => 2,
            16 if self.ssse3() && !self.avx2() => 2,
            8 if self.ssse3() && !self.avx2() => 2,
            _ if self.ssse3() => 4,
            16 => 4,
            _ => 10,
        };
        if regs == 1 { one } else { regs * (2 * one + 2) }
    }
    /// Lanes chosen in two vectors.
    pub fn shuffle2(&self, elt: Ty, n: u32) -> i32 {
        let regs = self.regs(elt, n);
        regs * match elt.bits() {
            64 => 2,
            32 => 4,
            _ => 2 * self.permute(elt, 1) + 2,
        }
    }
    /// Lane i from one of two vectors, without moving it.
    pub fn blend(&self, elt: Ty, n: u32) -> i32 {
        self.regs(elt, n)
            * match elt.bits() {
                64 => 2,
                32 | 16 if self.sse41() => 2,
                32 => 4,
                _ if self.sse41() => 4,
                _ => 6,
            }
    }
    /// All lanes into one scalar.
    pub fn reduce(&self, op: i32, elt: Ty, n: u32) -> i32 {
        // Halving: a shuffle and the operation each time.
        n.ilog2() as i32 * (2 + op) + self.extract(elt, 0, n)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sane() {
        let (base, v3) = (Cost::new(Feat::NONE), Cost::new(Feat::V3));
        let add = |c: &Cost, ty, n| c.op(Shape { op: Op::Add, sub: 0, ty, from: ty, n, arg: Arg::Any });
        assert_eq!(add(&base, Ty::I32, 4), 2);
        assert_eq!(add(&base, Ty::I32, 8), 4);
        assert_eq!(add(&v3, Ty::I32, 8), 2);
        let mul = |c: &Cost| c.op(Shape { op: Op::Mul, sub: 0, ty: Ty::I32, from: Ty::I32, n: 4, arg: Arg::Any });
        assert!(mul(&base) > mul(&v3));
        assert!(base.op(Shape { op: Op::UDiv, sub: 0, ty: Ty::I64, from: Ty::I64, n: 2, arg: Arg::Any }) >= NEVER);
    }
}
