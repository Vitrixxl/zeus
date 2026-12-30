//! Intrinsics without an instruction.
use crate::rt::{self, M};
use crate::{Lg, Res, shape};
use shape::Lanes;
use zeus_ir::*;

/// The libm function of an intrinsic whose arguments and result are of one float type.
fn libm(i: Intrinsic) -> Option<M> {
    use Intrinsic as I;
    Some(match i {
        I::Sin => M::Sin,
        I::Cos => M::Cos,
        I::Tan => M::Tan,
        I::Asin => M::Asin,
        I::Acos => M::Acos,
        I::Atan => M::Atan,
        I::Sinh => M::Sinh,
        I::Cosh => M::Cosh,
        I::Tanh => M::Tanh,
        I::Exp => M::Exp,
        I::Exp2 => M::Exp2,
        I::Exp10 => M::Exp10,
        I::Log => M::Log,
        I::Log2 => M::Log2,
        I::Log10 => M::Log10,
        I::Floor => M::Floor,
        I::Ceil => M::Ceil,
        I::TruncF => M::Trunc,
        I::Rint => M::Rint,
        I::NearbyInt => M::NearbyInt,
        I::Round => M::Round,
        I::RoundEven => M::RoundEven,
        I::Sqrt => M::Sqrt,
        I::Pow => M::Pow,
        I::Atan2 => M::Atan2,
        I::Fma => M::Fma,
        _ => return None,
    })
}
pub fn is_rounding(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(i, Floor | Ceil | TruncF | Rint | NearbyInt | RoundEven)
}
fn is_minmax(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(i, MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum)
}
/// Integer intrinsics that work lane by lane, with the type of their first argument.
fn is_int(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(
        i,
        Ctpop | Ctlz | Cttz | Bswap | BitReverse | Fshl | Fshr | Abs | SMin | SMax | UMin | UMax | UCmp | SCmp | SAddSat | UAddSat | SSubSat
            | USubSat | SShlSat | UShlSat
    )
}
pub fn is_overflow(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(i, SAddO | UAddO | SSubO | USubO | SMulO | UMulO)
}

impl Lg<'_> {
    pub fn intrinsic(&mut self, v: Val) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let which = Intrinsic::from(i.sub);
        let args = self.f.args(v).to_vec();
        match which {
            Assume | NoAliasScope => {
                self.drop_inst(v);
                return Ok(());
            }
            Expect | LaunderInvariant | StripInvariant | ThreadLocalAddress => {
                let p = self.canon(args[0])?;
                self.done(v, &p);
                return Ok(());
            }
            IsConstant | TypeTest => {
                let r = self.int(Ty::I1, (which == TypeTest) as u64);
                self.replace(v, r);
                return Ok(());
            }
            ObjectSize => {
                let min = self.f.as_iconst(self.res(args[1])) == Some(1);
                let r = self.int(i.ty, if min { 0 } else { u64::MAX });
                self.replace(v, r);
                return Ok(());
            }
            // C's FLT_ROUNDS: 1 nearest, 3 down, 2 up, 0 towards zero, for 0 to 3 in bits 13 and 14 of the control word.
            GetRounding => {
                let p = self.stack(4, 2);
                let a = self.f.add_extra_vals(&[p]);
                self.emit(Inst { sub: X86Stmxcsr as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) });
                let w = self.emit(Inst::load(Ty::I32, p, Mem::plain(2)));
                let w = self.shift(Op::LShr, w, 12);
                let w = self.and_imm(w, 6);
                let all = self.int(Ty::I32, 0x2d);
                let r = self.bin(Op::LShr, all, w);
                let r = self.and_imm(r, 3);
                self.replace(v, r);
                return Ok(());
            }
            PtrMask => {
                let x = self.bitcast(args[0], Ty::I64);
                let bits = self.ty(args[1]).bits();
                let m = self.get(args[1]);
                let m = self.int_cast(&m, bits, Ty::I64, Some(false))[0];
                let r = self.bin(Op::And, x, m);
                let r = self.emit(Inst::un(Op::IntToPtr, Ty::PTR, r));
                self.replace(v, r);
                return Ok(());
            }
            ReduceAnd | ReduceOr | ReduceXor | ReduceAdd | ReduceMul | ReduceSMin | ReduceSMax | ReduceUMin | ReduceUMax | ReduceFAdd
            | ReduceFMul | ReduceFMin | ReduceFMax | ReduceFMinimum | ReduceFMaximum => return self.reduce(v, which, &args),
            MaskedLoad | MaskedStore | MaskedGather | MaskedScatter => return self.masked(v, which, &args),
            X86Sha256rnds2 => return self.strings(v, which, &args),
            _ if crate::strings::kind(which).is_some() => return self.strings(v, which, &args),
            _ => {}
        }
        if is_overflow(which) {
            return self.overflow(v, which, &args);
        }
        let vector = args.first().is_some_and(|&a| self.ty(a).is_vec());
        if !vector {
            let a: Vec<Vec<Val>> = args.iter().map(|&a| self.get(a)).collect();
            let from = args.first().map_or(Ty::VOID, |&a| self.ty(a));
            let p = self.scalar_intrinsic(v, which, i.ty, from, &a, i.flags)?;
            if !i.ty.is_void() {
                self.done(v, &p);
            }
            return Ok(());
        }
        self.vector_intrinsic(v, which, &args)
    }

    fn vector_intrinsic(&mut self, v: Val, which: Intrinsic, args: &[Val]) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let t = self.ty(args[0]);
        let (e, n) = (t.scalar(), t.lanes());
        let split = shape::lanes(t) == Lanes::Split;
        let std = !split && matches!(shape::lanes(t), Lanes::Packed(p) if p.bits() == e.bits());
        if is_int(which) && self.is_mask_ty(t) && i.ty == t {
            let mut p = Vec::new();
            for &a in args {
                if self.ty(a).is_vec() {
                    p.push(self.canon(a)?);
                }
            }
            let r: Vec<Val> = (0..p[0].len())
                .map(|k| {
                    let a: Vec<Val> = p.iter().map(|x| x[k]).collect();
                    self.one_bit(which, &a).unwrap()
                })
                .collect();
            self.set(v, &r);
            return Ok(());
        }
        if is_int(which) && std && (i.ty == t || matches!(which, UCmp | SCmp) && matches!(shape::lanes(i.ty), Lanes::Packed(_))) {
            let count = args.iter().filter(|&&a| self.ty(a).is_vec()).count();
            let p: Vec<Vec<Val>> = args[..count].iter().map(|&a| self.get(a)).collect();
            let r: Vec<Val> = (0..p[0].len())
                .map(|k| {
                    let a: Vec<Val> = p.iter().map(|x| x[k]).collect();
                    self.vintrin(which, &a).unwrap()
                })
                .collect();
            let r = if i.ty == t {
                r
            } else {
                let Lanes::Packed(to) = shape::lanes(i.ty) else { unreachable!() };
                if to.bits() < e.bits() { self.truncate(&r, n, to) } else { self.extend(&r, n, to, true) }
            };
            self.done(v, &r);
            return Ok(());
        }
        let float = std && (e == Ty::F32 || e == Ty::F64);
        if (float || std && e == Ty::F16) && i.ty == t {
            let whole = is_rounding(which) || is_minmax(which) || matches!(which, Fabs | Sqrt | Copysign | Round | FMulAdd | Canonicalize | FpBarrier) || which == Fma && self.c.fma;
            if whole {
                if !float && matches!(which, Fabs | Copysign) {
                    return self.each_lane(v, args, |l, a| l.scalar_intrinsic(v, which, e, e, a, i.flags));
                }
                let p: Vec<Vec<Val>> = args.iter().map(|&a| self.floats(a)).collect::<Res<_>>()?;
                let r = (0..p[0].len())
                    .map(|k| {
                        let a: Vec<Val> = p.iter().map(|x| x[k]).collect();
                        self.float_op(which, &a, i.flags)
                    })
                    .collect::<Res<Vec<Val>>>()?;
                return self.set_floats(v, r);
            }
        }
        if which == IsFpClass && float {
            let mask = self.f.as_iconst(args[1]).ok_or("is.fpclass with a variable test")? as u32;
            let p = self.get(args[0]);
            let r: Vec<Val> = p.into_iter().map(|x| self.fp_class(e, x, mask)).collect();
            self.set(v, &r);
            return Ok(());
        }
        if let FpToSiSat | FpToUiSat = which
            && float
            && let Lanes::Packed(to) = shape::lanes(i.ty)
            && to.bits() <= 32
        {
            let p = self.get(args[0]);
            let r = self.to_int_sat_vector(e, &p, n, i.ty.scalar().bits(), which == FpToSiSat);
            let r = self.truncate(&r, n, to);
            self.done(v, &r);
            return Ok(());
        }
        let results = i.ty.is_agg();
        if results {
            // {vector, vector}: one call per lane, then two vectors.
            let (a, b) = (self.ctx.types.field(i.ty, 0).0, self.ctx.types.field(i.ty, 1).0);
            let split = self.piece_types(a.scalar()).len();
            let (mut x, mut y) = (Vec::new(), Vec::new());
            for k in 0..n {
                let l = vec![self.lane(args[0], k)?];
                let mut r = self.scalar_intrinsic(v, which, i.ty, e, &l, i.flags)?;
                y.push(r.split_off(split));
                x.push(r);
            }
            let mut p = self.from_lanes(a, x);
            p.extend(self.from_lanes(b, y));
            self.set(v, &p);
            return Ok(());
        }
        if !i.ty.is_vec() {
            return self.unsupported(v, "intrinsic");
        }
        let to = i.ty.scalar();
        self.each_lane(v, args, |l, a| l.scalar_intrinsic(v, which, to, e, a, i.flags))
    }

    /// `ty`: type of the result, `from`: of the first argument; both scalars (or the pair of a two-result function).
    fn scalar_intrinsic(&mut self, v: Val, i: Intrinsic, ty: Ty, from: Ty, a: &[Vec<Val>], fl: Fl) -> Res<Vec<Val>> {
        use Intrinsic::*;
        if is_int(i) {
            return self.int_intrinsic(i, ty, from.bits(), a);
        }
        let half = matches!(from.kind(), Kind::F16 | Kind::BF16);
        match i {
            Fabs => return Ok(vec![self.fabs(ty, a[0][0])]),
            Copysign => return Ok(vec![self.copysign(ty, a[0][0], a[1][0])]),
            FpToSiSat | FpToUiSat => return self.to_int_sat(i == FpToSiSat, from, ty, &a[0]),
            IsFpClass => {
                let mask = self.f.as_iconst(a[1][0]).ok_or("is.fpclass with a variable test")? as u32;
                return Ok(vec![if matches!(from.kind(), Kind::F32 | Kind::F64) { self.fp_class(from, a[0][0], mask) } else { self.fp_class_bits(from, a[0][0], mask)? }]);
            }
            _ => {}
        }
        if half {
            // In float, then back.
            let mut b = Vec::new();
            for (k, x) in a.iter().enumerate() {
                let is_float = k == 0 || !matches!(i, Powi | Ldexp);
                b.push(if is_float { self.convert(Op::FpExt, from, Ty::F32, x)? } else { x.clone() });
            }
            let to = if ty == from { Ty::F32 } else { ty };
            let mut r = self.scalar_intrinsic(v, i, to, Ty::F32, &b, fl)?;
            if ty == from {
                return self.convert(Op::FpTrunc, Ty::F32, ty, &r);
            }
            if ty.is_agg() {
                r[0] = self.convert(Op::FpTrunc, Ty::F32, from, &[r[0]])?[0];
                if i == SinCos {
                    r[1] = self.convert(Op::FpTrunc, Ty::F32, from, &[r[1]])?[0];
                }
            }
            return Ok(r);
        }
        let native = matches!(from.kind(), Kind::F32 | Kind::F64);
        let x: Vec<Val> = a.iter().map(|a| a[0]).collect();
        match i {
            Sqrt if from != Ty::F128 => return Ok(vec![self.intrin(Sqrt, ty, &x)]),
            FMulAdd | Canonicalize => return Ok(vec![self.float_op(i, &x, fl)?]),
            FpBarrier => return Ok(vec![self.intrin(FpBarrier, ty, &x)]),
            Fma if native && self.c.fma => return Ok(vec![self.intrin(Fma, ty, &x)]),
            Round if native => return Ok(vec![self.float_op(i, &x, fl)?]),
            _ if native && is_rounding(i) || is_minmax(i) => return Ok(vec![self.float_op(i, &x, fl)?]),
            LRint | LLRint | LRound | LLRound => {
                if native {
                    let x = if matches!(i, LRound | LLRound) { self.float_op(Round, &x, fl)? } else { x[0] };
                    return Ok(if matches!(i, LRound | LLRound) { self.convert(Op::FpToSi, from, ty, &[x])? } else { vec![self.intrin(LRint, ty, &[x])] });
                }
                let m = match i {
                    LRint => M::LRint,
                    LLRint => M::LLRint,
                    LRound => M::LRound,
                    _ => M::LLRound,
                };
                let r = self.runtime(rt::math(m, from), &x)?;
                return Ok(self.int_cast(&r, 64, ty, None));
            }
            Powi => {
                if let Some(n) = self.f.as_sconst(x[1])
                    && n.unsigned_abs() <= 64
                {
                    return self.powi(ty, x[0], n, fl);
                }
                return self.runtime(rt::math(M::Powi, from), &x);
            }
            Ldexp => {
                let mut e = a[1].clone();
                let bits = self.ty(e[0]).bits();
                if bits > 32 {
                    let (lo, hi) = (self.int(Ty::I64, -100_000i64 as u64), self.int(Ty::I64, 100_000));
                    e[0] = self.intrin(SMax, Ty::I64, &[e[0], lo]);
                    e[0] = self.intrin(SMin, Ty::I64, &[e[0], hi]);
                }
                let e = self.int_cast(&e, bits, Ty::I32, Some(true));
                return self.runtime(rt::math(M::Ldexp, from), &[x[0], e[0]]);
            }
            Frexp => {
                let s = self.stack(4, 2);
                let r = self.runtime(rt::math(M::Frexp, from), &[x[0], s])?;
                let e = self.emit(Inst::load(Ty::I32, s, Mem::plain(2)));
                let to = self.ctx.types.field(ty, 1).0.scalar();
                return Ok(vec![r[0], self.int_cast(&[e], 32, to, Some(true))[0]]);
            }
            SinCos => {
                let size = self.ctx.types.size(from) as u32;
                let al = size.trailing_zeros() as u8;
                let (s, c) = (self.stack(size, al), self.stack(size, al));
                self.runtime(rt::math(M::SinCos, from), &[x[0], s, c])?;
                return Ok([s, c].map(|p| self.emit(Inst::load(from, p, Mem::plain(al)))).to_vec());
            }
            _ => {}
        }
        match libm(i) {
            Some(m) if from.is_float() => self.runtime(rt::math(m, from), &x),
            _ => self.unsupported(v, "intrinsic"),
        }
    }

    // ---- floats ----

    fn powi(&mut self, ty: Ty, x: Val, n: i64, fl: Fl) -> Res<Vec<Val>> {
        let mut acc: Option<Val> = None;
        let (mut p, mut k) = (x, n.unsigned_abs());
        while k > 0 {
            if k & 1 != 0 {
                acc = Some(match acc {
                    Some(a) => self.fop(Op::FMul, ty, &[a], &[p], fl)?[0],
                    None => p,
                });
            }
            k >>= 1;
            if k > 0 {
                p = self.fop(Op::FMul, ty, &[p], &[p], fl)?[0];
            }
        }
        let one = self.number(ty, 1.0);
        let r = acc.unwrap_or(one);
        Ok(vec![if n < 0 { self.fop(Op::FDiv, ty, &[one], &[r], fl)?[0] } else { r }])
    }
    /// A small number exact in any float type, in every lane.
    fn number(&mut self, ty: Ty, x: f64) -> Val {
        let b = x.to_bits();
        match ty.scalar().kind() {
            Kind::F32 => self.splat(ty, (x as f32).to_bits() as u64),
            Kind::F64 => self.splat(ty, b),
            _ => {
                let (sign, exp, man) = ((b >> 63) as u16, (b >> 52 & 0x7ff) as u16, b & ((1 << 52) - 1));
                let exp = if x == 0.0 { 0 } else { exp + 16383 - 1023 } | sign << 15;
                let mut m = Vec::new();
                if ty == Ty::F80 {
                    m.extend_from_slice(&(if x == 0.0 { 0 } else { 1 << 63 | man << 11 }).to_le_bytes());
                } else {
                    let man = (man as u128) << 60;
                    m.extend_from_slice(&man.to_le_bytes()[..14]);
                }
                m.extend_from_slice(&exp.to_le_bytes());
                self.f.wconst(ty, &m)
            }
        }
    }
    fn copysign(&mut self, ty: Ty, x: Val, y: Val) -> Val {
        match ty.kind() {
            Kind::F16 | Kind::BF16 => {
                let (x, s) = (self.and_imm(x, 0x7fff), self.and_imm(y, 0x8000));
                self.bin(Op::Or, x, s)
            }
            Kind::F128 => {
                let t = Ty::vec(2, Ty::I64).unwrap();
                let (a, b) = (self.bitcast(x, t), self.bitcast(y, t));
                let (m, s) = (self.vconst(t, &[u64::MAX, u64::MAX >> 1]), self.vconst(t, &[0, 1 << 63]));
                let (a, b) = (self.bin(Op::And, a, m), self.bin(Op::And, b, s));
                let r = self.bin(Op::Or, a, b);
                self.bitcast(r, ty)
            }
            Kind::F80 => {
                // The sign is only seen in memory.
                let s = self.stack(16, 4);
                self.emit(Inst::store(y, s, Mem::plain(4)));
                let p = self.offset(s, 9);
                let b = self.emit(Inst::load(Ty::I8, p, Mem::plain(0)));
                let c = self.icmp0(IPred::Slt, b);
                let a = self.intrin(Intrinsic::Fabs, ty, &[x]);
                let n = self.emit(Inst::un(Op::FNeg, ty, a));
                self.select(c, n, a)
            }
            _ => self.intrin(Intrinsic::Copysign, ty, &[x, y]),
        }
    }
    /// An intrinsic on float, double, legal vectors of them, and for min and max any scalar.
    fn float_op(&mut self, i: Intrinsic, a: &[Val], fl: Fl) -> Res<Val> {
        use Intrinsic::*;
        let ty = self.ty(a[0]);
        let e = ty.scalar();
        let native = e == Ty::F32 || e == Ty::F64;
        Ok(match i {
            Fabs | Sqrt | Copysign | Fma | FpBarrier => self.intrin(i, ty, a),
            Canonicalize => {
                let one = self.number(ty, 1.0);
                self.fop_any(Op::FMul, a[0], one, fl)?
            }
            FMulAdd if self.c.fma && native => self.intrin(i, ty, a),
            FMulAdd => {
                let p = self.fop_any(Op::FMul, a[0], a[1], fl)?;
                self.fop_any(Op::FAdd, p, a[2], fl)?
            }
            Round => {
                // Just under one half, so that 0.49999997 stays below 1.
                let h = if e == Ty::F32 { self.splat(ty, 0x3eff_ffff) } else { self.splat(ty, 0x3fdf_ffff_ffff_ffff) };
                let h = self.intrin(Copysign, ty, &[h, a[0]]);
                let x = self.fbin(Op::FAdd, a[0], h, Fl::NONE);
                self.float_op(TruncF, &[x], fl)?
            }
            _ if is_rounding(i) => {
                if self.c.sse41 {
                    self.intrin(i, ty, a)
                } else if self.can_choose() {
                    let x = a[0];
                    self.either(
                        |l| {
                            let r = l.intrin(i, ty, &[x]);
                            l.f.inst_mut(r).flags.set(Fl::EXACT);
                            r
                        },
                        |l| l.rounding(i, x),
                    )
                } else {
                    self.rounding(i, a[0])
                }
            }
            _ => self.minmax(i, a[0], a[1], fl)?,
        })
    }
    fn fop_any(&mut self, op: Op, a: Val, b: Val, fl: Fl) -> Res<Val> {
        let ty = self.ty(a);
        if ty.is_vec() { Ok(self.fbin(op, a, b, fl)) } else { Ok(self.fop(op, ty, &[a], &[b], fl)?[0]) }
    }
    /// Rounding to an integer with SSE2: adding 2^52 leaves no room for a fraction.
    fn rounding(&mut self, i: Intrinsic, x: Val) -> Val {
        use Intrinsic::*;
        let ty = self.ty(x);
        let single = ty.scalar() == Ty::F32;
        let k = self.splat(ty, if single { 0x4b00_0000 } else { 0x4330_0000_0000_0000 });
        let a = self.intrin(Fabs, ty, &[x]);
        let r = self.fbin(Op::FAdd, a, k, Fl::NONE);
        let mut r = self.fbin(Op::FSub, r, k, Fl::NONE);
        let one = self.number(ty, 1.0);
        let zero = self.f.zero(ty);
        let adjust = match i {
            TruncF => Some((FPred::Ogt, a, Op::FSub)),
            Floor => Some((FPred::Ogt, x, Op::FSub)),
            Ceil => Some((FPred::Olt, x, Op::FAdd)),
            _ => None,
        };
        if let Some((p, with, op)) = adjust {
            if i != TruncF {
                r = self.intrin(Copysign, ty, &[r, x]);
            }
            let c = self.fcmp(p, r, with);
            let d = self.emit(Inst::select(ty, c, one, zero));
            r = self.fbin(op, r, d, Fl::NONE);
        }
        r = self.intrin(Copysign, ty, &[r, x]);
        // Large numbers are integers already, and NaN is itself.
        let c = self.fcmp(FPred::Olt, a, k);
        self.emit(Inst::select(ty, c, r, x))
    }
    fn fcmp_any(&mut self, p: FPred, a: Val, b: Val) -> Res<Val> {
        let ty = self.ty(a);
        if ty == Ty::F128 { self.fcmp_scalar(p, ty, &[a], &[b]) } else { Ok(self.fcmp(p, a, b)) }
    }
    fn minmax(&mut self, i: Intrinsic, x: Val, y: Val, fl: Fl) -> Res<Val> {
        use Intrinsic::*;
        let ty = self.ty(x);
        let p = if matches!(i, MinNum | Minimum | MinimumNum) { FPred::Olt } else { FPred::Ogt };
        let nnan = fl.has(Fl::NNAN);
        // `p(a, b) ? a : b` is what minss and maxss do.
        if matches!(i, MinNum | MaxNum) {
            let c = self.fcmp_any(p, y, x)?;
            let r = self.emit(Inst::select(ty, c, y, x));
            if nnan {
                return Ok(r);
            }
            let c = self.fcmp_any(FPred::Uno, x, x)?;
            return Ok(self.emit(Inst::select(ty, c, y, r)));
        }
        // When equal the second one is taken: let it be the one with the right zero.
        let (mut a, mut b) = (x, y);
        if !fl.has(Fl::NSZ) && matches!(ty.scalar().kind(), Kind::F32 | Kind::F64) {
            let int = ty.with_scalar(Ty::int(ty.scalar().bits()));
            let neg = if ty.is_vec() && int.bits() == 256 && !self.c.avx2 {
                // No integers that wide: the sign through a copy on one.
                let one = self.number(ty, 1.0);
                let s = self.intrin(Copysign, ty, &[one, x]);
                let z = self.f.zero(ty);
                self.fcmp(FPred::Olt, s, z)
            } else {
                let b = self.bitcast(x, int);
                let z = self.f.zero(int);
                if ty.is_vec() { self.vicmp(IPred::Slt, b, z) } else { self.icmp(IPred::Slt, b, z) }
            };
            let first = if p == FPred::Olt { (x, y) } else { (y, x) };
            b = self.emit(Inst::select(ty, neg, first.0, first.1));
            a = self.emit(Inst::select(ty, neg, first.1, first.0));
        } else if !fl.has(Fl::NSZ) && ty == Ty::F80 || ty == Ty::F128 {
            // -0 + x is x; the sum of two zeros is -0 only if both are, and their difference tells the rest.
            let z = self.f.zero(ty);
            let zero = self.fcmp_any(FPred::Oeq, x, z)?;
            let one = self.number(ty, 1.0);
            let s = self.copysign(ty, one, x);
            let neg = self.fcmp_any(FPred::Olt, s, z)?;
            let swap = if p == FPred::Olt { neg } else { self.not(neg) };
            let swap = self.bin(Op::And, zero, swap);
            b = self.emit(Inst::select(ty, swap, x, y));
            a = self.emit(Inst::select(ty, swap, y, x));
        }
        let c = self.fcmp_any(p, a, b)?;
        let r = self.emit(Inst::select(ty, c, a, b));
        if nnan {
            return Ok(r);
        }
        // With a NaN, `r` is `b`.
        if matches!(i, Minimum | Maximum) {
            let c = self.fcmp_any(FPred::Uno, a, a)?;
            Ok(self.emit(Inst::select(ty, c, a, r)))
        } else {
            let c = self.fcmp_any(FPred::Uno, b, b)?;
            Ok(self.emit(Inst::select(ty, c, a, r)))
        }
    }
    /// llvm.is.fpclass by its integer image. `x`: float or double, or a vector of them.
    fn fp_class(&mut self, e: Ty, x: Val, mask: u32) -> Val {
        let ty = self.ty(x);
        let w = e.bits();
        // Common ones have a comparison.
        let simple = match mask & 0x3ff {
            0x003 => Some((FPred::Uno, false)),
            0x3fc => Some((FPred::Ord, false)),
            0x204 => Some((FPred::Oeq, true)),
            0x1f8 => Some((FPred::One, true)),
            0x207 => Some((FPred::Ueq, true)),
            0x1fb => Some((FPred::Une, true)),
            _ => None,
        };
        let inf = if w == 32 { 0x7f80_0000 } else { 0x7ff0_0000_0000_0000 };
        if let Some((p, abs)) = simple {
            if !abs {
                return self.fcmp(p, x, x);
            }
            let a = self.intrin(Intrinsic::Fabs, ty, &[x]);
            let i = self.splat(ty, inf);
            return self.fcmp(p, a, i);
        }
        if ty.is_vec() && ty.bits() == 256 && !self.c.avx2 {
            let h = [self.half(x, 0), self.half(x, 1)].map(|h| self.fp_class(e, h, mask));
            let ft = Ty::vec(ty.lanes() / 2, e).unwrap();
            let h = h.map(|m| {
                let (o, z) = (self.splat(ft, u64::MAX), self.f.zero(ft));
                self.emit(Inst::select(ft, m, o, z))
            });
            let r = self.concat(h[0], h[1]);
            return self.as_mask(r);
        }
        let it = ty.with_scalar(Ty::int(w));
        let b = self.bitcast(x, it);
        self.class_bits(b, inf, if w == 32 { 0x0080_0000 } else { 1 << 52 }, 1 << (w - 1), mask)
    }
    /// `b`: the bits; `inf`: those of infinity, `least`: of the smallest normal number.
    fn class_bits(&mut self, b: Val, inf: u64, least: u64, sign: u64, mask: u32) -> Val {
        let t = self.ty(b);
        let vector = t.is_vec();
        let abs = self.and_imm(b, sign - 1);
        let cmp = |l: &mut Self, p: IPred, x: Val, k: u64| {
            let k = l.splat(t, k);
            if vector { l.vicmp(p, x, k) } else { l.icmp(p, x, k) }
        };
        let quiet = inf | least >> 1;
        let mut out = Val::NONE;
        let mut or = |l: &mut Self, c: Val| out = if out.is_none() { c } else { l.emit(Inst::bin(Op::Or, l.f.ty(c), out, c)) };
        if mask & 3 == 3 {
            let c = cmp(self, IPred::Ugt, abs, inf);
            or(self, c);
        } else if mask & 2 != 0 {
            let c = cmp(self, IPred::Uge, abs, quiet);
            or(self, c);
        } else if mask & 1 != 0 {
            // inf < abs < quiet
            let k = self.splat(t, trunc((inf + 1).wrapping_neg(), t.scalar().bits()));
            let d = self.bin(Op::Add, abs, k);
            let c = cmp(self, IPred::Ult, d, quiet - inf - 1);
            or(self, c);
        }
        // Each other class is a range of bit patterns: (negative bit, positive bit, first, last).
        for (neg, pos, first, last) in [(2, 9, inf, inf), (3, 8, least, inf - 1), (4, 7, 1, least - 1), (5, 6, 0, 0)] {
            let (n, p) = (mask >> neg & 1 != 0, mask >> pos & 1 != 0);
            if !n && !p {
                continue;
            }
            let x = if n && p { abs } else { b };
            let from = if n && !p { sign | first } else { first };
            let c = if first == last {
                cmp(self, IPred::Eq, x, from)
            } else {
                let k = self.splat(t, trunc(from.wrapping_neg(), t.scalar().bits()));
                let d = self.bin(Op::Add, x, k);
                cmp(self, IPred::Ule, d, last - first)
            };
            or(self, c);
        }
        if out.is_none() {
            let z = self.f.zero(t);
            return if vector { self.as_mask(z) } else { self.int(Ty::I1, 0) };
        }
        out
    }
    /// The same for half (as an i16), x86_fp80 and fp128.
    fn fp_class_bits(&mut self, ty: Ty, x: Val, mask: u32) -> Res<Val> {
        match ty.kind() {
            Kind::F16 => return Ok(self.class_bits(x, 0x7c00, 0x0400, 0x8000, mask)),
            Kind::BF16 => return Ok(self.class_bits(x, 0x7f80, 0x0080, 0x8000, mask)),
            _ => {}
        }
        let x = self.to_bits(x)?;
        // The top bit of the mantissa of x86_fp80 is always 1 but for denormal numbers. As glibc and LLVM do, encodings that no
        // processor makes any more (that bit set without an exponent, or the contrary) are NaNs when any NaN is asked for.
        let x87 = ty == Ty::F80;
        let (inf, least, quiet, sign) =
            if ty == Ty::F80 { (0x7fff << 64 | 1 << 63, 1 << 64 | 1 << 63, 1 << 62, 1u128 << 79) } else { (0x7fff << 112, 1 << 112, 1 << 111, 1 << 127) };
        let limbs = |l: &mut Self, v: u128| [l.int(Ty::I64, v as u64), l.int(Ty::I64, (v >> 64) as u64)];
        // Is the number between two others?
        let within = |l: &mut Self, x: &[Val], first: u128, last: u128| {
            let (a, b) = (limbs(l, first), limbs(l, last - first));
            if first == last {
                return l.wide_icmp(IPred::Eq, x, &a);
            }
            let d = l.add_limbs(true, x, &a).0;
            l.wide_icmp(IPred::Ule, &d, &b)
        };
        let m = limbs(self, sign - 1);
        let abs = [self.bin(Op::And, x[0], m[0]), self.bin(Op::And, x[1], m[1])];
        let mut out = self.int(Ty::I1, 0);
        // (negative, positive, first, last); NaNs have no sign here.
        let classes = [(0, 0, inf + 1, inf + quiet - 1), (1, 1, inf + quiet, sign - 1), (2, 9, inf, inf), (3, 8, least, inf - 1), (4, 7, 1, least - 1), (5, 6, 0, 0)];
        for (neg, pos, first, last) in classes {
            let last = if x87 && neg == 4 { (1 << 63) - 1 } else { last };
            let (n, p) = (mask >> neg & 1 != 0, mask >> pos & 1 != 0);
            let c = match (n, p) {
                (false, false) => continue,
                (true, true) => within(self, &abs, first, last),
                (true, false) => within(self, &x, sign | first, sign | last),
                (false, true) => within(self, &x, first, last),
            };
            let c = if x87 && neg == 3 {
                let one = self.icmp0(IPred::Slt, x[0]);
                self.bin(Op::And, c, one)
            } else {
                c
            };
            out = self.bin(Op::Or, out, c);
        }
        if x87 && mask & 3 == 3 {
            let one = self.icmp0(IPred::Slt, x[0]);
            let none = self.icmp0(IPred::Eq, abs[1]);
            let odd = self.icmp(IPred::Eq, one, none);
            out = self.bin(Op::Or, out, odd);
        }
        Ok(out)
    }
    fn to_int_sat(&mut self, signed: bool, from: Ty, to: Ty, x: &[Val]) -> Res<Vec<Val>> {
        if matches!(from.kind(), Kind::F16 | Kind::BF16) {
            let x = self.convert(Op::FpExt, from, Ty::F32, x)?;
            return self.to_int_sat(signed, Ty::F32, to, &x);
        }
        let b = to.bits();
        if b > 128 {
            return Err(format!("saturating conversion to {to:?}"));
        }
        let x = x[0];
        // 2^top is the first number too large.
        let top = if signed { b - 1 } else { b };
        let high = self.power(from, top);
        let low = if signed {
            let l = self.power(from, top);
            self.fneg(from, &[l])?[0]
        } else {
            self.f.zero(from)
        };
        // Convert something that is always in range; comparisons decide the rest.
        let above = self.fcmp_any(FPred::Oge, x, high)?;
        let inside = if signed { self.fcmp_any(FPred::Oge, x, low)? } else { self.fcmp_any(FPred::Ogt, x, low)? };
        let zero = self.f.zero(from);
        let y = self.select(inside, x, zero);
        let y = self.select(above, zero, y);
        let r = self.convert(if signed { Op::FpToSi } else { Op::FpToUi }, from, to, &[y])?;
        let types = self.piece_types(to);
        let bits = |k: usize, v: u128| (v >> (64 * k)) as u64;
        let max = if top == 128 { u128::MAX } else { (1 << top) - 1 };
        let min = if signed { !max } else { 0 };
        let mut out = Vec::new();
        let nan = self.fcmp_any(FPred::Uno, x, x)?;
        for (k, &t) in types.iter().enumerate() {
            let (hi, lo, z) = (self.int(t, bits(k, max)), self.int(t, bits(k, min)), self.int(t, 0));
            let r = self.select(above, hi, r[k]);
            if !signed {
                // Below zero and NaN: converted from zero.
                out.push(r);
                continue;
            }
            let bad = self.fcmp_any(FPred::Olt, x, low)?;
            let r = self.select(bad, lo, r);
            out.push(self.select(nan, z, r));
        }
        Ok(out)
    }
    /// To lanes of 32 bits that hold numbers of `b` bits.
    fn to_int_sat_vector(&mut self, e: Ty, p: &[Val], n: u32, b: u32, signed: bool) -> Vec<Val> {
        let top = b - signed as u32;
        let digits = if e == Ty::F32 { 24 } else { 53 };
        let exact = top <= digits;
        let max = 2f64.powi(top as i32) - 1.0;
        let x: Vec<Val> = p
            .iter()
            .map(|&x| {
                let t = self.f.ty(x);
                let zero = self.f.zero(t);
                let mut x = x;
                if signed {
                    let c = self.fcmp(FPred::Ord, x, x);
                    x = self.emit(Inst::select(t, c, x, zero));
                }
                if signed && !exact {
                    // Out of range gives the minimum: only wrong above.
                    return x;
                }
                // `x > low ? x : low` is maxps, and takes NaN to 0 when unsigned.
                let low = if signed { self.number(t, -max - 1.0) } else { zero };
                let c = self.fcmp(FPred::Ogt, x, low);
                x = self.emit(Inst::select(t, c, x, low));
                if exact {
                    let high = self.number(t, max);
                    let c = self.fcmp(FPred::Olt, x, high);
                    x = self.emit(Inst::select(t, c, x, high));
                }
                x
            })
            .collect();
        let r = self.floats_to_i32(e, &x, n, signed || b < 32);
        if exact {
            return r;
        }
        // Only float to 32 bits comes here: lanes match.
        let limit = 2f64.powi(top as i32);
        let above: Vec<Val> = x
            .iter()
            .map(|&x| {
                let k = self.number(self.f.ty(x), limit);
                self.fcmp(FPred::Oge, x, k)
            })
            .collect();
        let above = self.float_mask_lanes(&above);
        r.iter()
            .zip(&above)
            .map(|(&r, &a)| {
                // The maximum: the minimum (or what is there) with all its bits turned, or all ones.
                if signed { self.bin(Op::Xor, r, a) } else { self.bin(Op::Or, r, a) }
            })
            .collect()
    }
    /// 2^n
    fn power(&mut self, ty: Ty, n: u32) -> Val {
        if ty == Ty::F32 && n > 127 {
            return self.splat(ty, 0x7f80_0000);
        }
        self.number(ty, 2f64.powi(n as i32))
    }

    // ---- integers ----

    /// The same operations on numbers of one bit: scalars, or lanes of 0 or -1. `None` for comparisons.
    fn one_bit(&mut self, i: Intrinsic, a: &[Val]) -> Option<Val> {
        use Intrinsic::*;
        Some(match i {
            Ctpop | BitReverse | Abs | Fshl | SShlSat | UShlSat => a[0],
            Fshr => a[1],
            Ctlz | Cttz => self.not(a[0]),
            // Signed, true is -1.
            UMin | SMax => self.bin(Op::And, a[0], a[1]),
            UMax | SMin | UAddSat | SAddSat => self.bin(Op::Or, a[0], a[1]),
            USubSat | SSubSat => {
                let n = self.not(a[1]);
                self.bin(Op::And, a[0], n)
            }
            _ => return None,
        })
    }

    /// `a`: pieces of each argument. `b`: width of the first one.
    fn int_intrinsic(&mut self, i: Intrinsic, ty: Ty, b: u32, a: &[Vec<Val>]) -> Res<Vec<Val>> {
        use Intrinsic::*;
        if b == 1 {
            let x: Vec<Val> = a.iter().map(|a| a[0]).collect();
            if let Some(r) = self.one_bit(i, &x) {
                return Ok(vec![r]);
            }
        }
        let x = &a[0];
        let n = x.len();
        let t = self.ty(x[0]);
        let w = t.bits();
        let total = w * n as u32;
        let std = n == 1 && w == b;
        Ok(match i {
            Ctpop => {
                let x = self.normalize(x, b, false);
                let mut sum = self.int(t, 0);
                for x in x {
                    let c = self.intrin(Ctpop, t, &[x]);
                    sum = self.bin(Op::Add, sum, c);
                }
                self.count_result(sum, n)
            }
            Ctlz => {
                let x = self.normalize(x, b, false);
                let no = self.int(Ty::I1, 0);
                let mut acc = Val::NONE;
                for &x in &x {
                    let c = self.intrin(Ctlz, t, &[x, no]);
                    acc = if acc.is_none() {
                        c
                    } else {
                        let k = self.int(t, 64);
                        let far = self.bin(Op::Add, acc, k);
                        let z = self.icmp0(IPred::Eq, x);
                        self.select(z, far, c)
                    };
                }
                let k = self.int(t, (total - b) as u64);
                let r = self.bin(Op::Sub, acc, k);
                self.count_result(r, n)
            }
            Cttz => {
                let mut x = x.clone();
                if total != b {
                    let k = self.int(t, 1 << (b % w));
                    x[n - 1] = self.bin(Op::Or, x[n - 1], k);
                }
                let no = self.int(Ty::I1, 0);
                let mut acc = Val::NONE;
                for &x in x.iter().rev() {
                    let c = self.intrin(Cttz, t, &[x, no]);
                    acc = if acc.is_none() {
                        c
                    } else {
                        let k = self.int(t, 64);
                        let far = self.bin(Op::Add, acc, k);
                        let z = self.icmp0(IPred::Eq, x);
                        self.select(z, far, c)
                    };
                }
                self.count_result(acc, n)
            }
            Bswap | BitReverse => {
                let r: Vec<Val> = x.iter().rev().map(|&x| self.reverse(x, i == BitReverse)).collect();
                if total == b {
                    r
                } else if n == 1 {
                    vec![self.shift(Op::LShr, r[0], w - b)]
                } else {
                    let k = self.int(Ty::I64, (total - b) as u64);
                    self.wide_bin(Op::LShr, total, &r, &[k])?
                }
            }
            Fshl | Fshr => {
                let k = self.normalize(&a[2], b, false);
                let k = if let (Some(k), true) = (self.f.as_iconst(k[0]), k[1..].iter().all(|&k| self.f.as_iconst(k) == Some(0))) {
                    self.int(t, k % b as u64)
                } else if b.is_power_of_two() {
                    self.and_imm(k[0], b as u64 - 1)
                } else if n == 1 {
                    let m = self.int(t, b as u64);
                    self.emit(Inst::bin(Op::URem, t, k[0], m))
                } else {
                    return Err(format!("funnel shift of i{b} by a variable count"));
                };
                let top = self.int(t, b as u64 - 1);
                let rest = self.bin(Op::Sub, top, k);
                let one = self.int(t, 1);
                let pad = |l: &mut Self, k: Val| {
                    let mut v = vec![k];
                    v.resize_with(n, || l.f.iconst(t, 0));
                    v
                };
                let (k, rest, one) = (pad(self, k), pad(self, rest), pad(self, one));
                let v = Val::NONE;
                let (h, l) = if i == Fshl {
                    let l = self.int_bin(v, Op::LShr, b, &a[1], &one)?;
                    (self.int_bin(v, Op::Shl, b, x, &k)?, self.int_bin(v, Op::LShr, b, &l, &rest)?)
                } else {
                    let h = self.int_bin(v, Op::Shl, b, x, &one)?;
                    (self.int_bin(v, Op::Shl, b, &h, &rest)?, self.int_bin(v, Op::LShr, b, &a[1], &k)?)
                };
                h.iter().zip(&l).map(|(&h, &l)| self.bin(Op::Or, h, l)).collect()
            }
            Abs => {
                let x = self.normalize(x, b, true);
                if n == 1 {
                    return Ok(vec![self.intrin(Abs, t, &[x[0], a[1][0]])]);
                }
                let s = self.shift(Op::AShr, x[n - 1], 63);
                let y: Vec<Val> = x.iter().map(|&x| self.bin(Op::Xor, x, s)).collect();
                self.add_limbs(true, &y, &vec![s; n]).0
            }
            SMin | SMax | UMin | UMax => {
                let (p, signed) = match i {
                    SMin => (IPred::Slt, true),
                    SMax => (IPred::Sgt, true),
                    UMin => (IPred::Ult, false),
                    _ => (IPred::Ugt, false),
                };
                let (x, y) = (self.normalize(x, b, signed), self.normalize(&a[1], b, signed));
                if n == 1 {
                    return Ok(vec![self.intrin(i, t, &[x[0], y[0]])]);
                }
                let c = self.wide_icmp(p, &x, &y);
                x.iter().zip(&y).map(|(&x, &y)| self.select(c, x, y)).collect()
            }
            UCmp | SCmp => {
                let s = i == SCmp;
                let (x, y) = (self.normalize(x, b, s), self.normalize(&a[1], b, s));
                let cmp = |l: &mut Self, p: IPred| {
                    let c = if n == 1 { l.icmp(p, x[0], y[0]) } else { l.wide_icmp(p, &x, &y) };
                    l.cast(Op::ZExt, c, Ty::I8)
                };
                let gt = cmp(self, if s { IPred::Sgt } else { IPred::Ugt });
                let lt = cmp(self, if s { IPred::Slt } else { IPred::Ult });
                let r = self.bin(Op::Sub, gt, lt);
                self.int_cast(&[r], 8, ty, Some(true))
            }
            SAddSat | UAddSat | SSubSat | USubSat if std => vec![self.intrin(i, t, &[x[0], a[1][0]])],
            SAddSat | UAddSat | SSubSat | USubSat => {
                let signed = matches!(i, SAddSat | SSubSat);
                let o = match i {
                    SAddSat => SAddO,
                    UAddSat => UAddO,
                    SSubSat => SSubO,
                    _ => USubO,
                };
                let (r, c) = self.with_overflow(o, b, x, &a[1])?;
                let bound = if signed {
                    let s = self.normalize(x, b, true);
                    self.bound(s[n - 1], b, n)
                } else {
                    let k = if i == UAddSat { u64::MAX } else { 0 };
                    vec![self.int(t, k); n]
                };
                r.iter().zip(&bound).map(|(&r, &m)| self.select(c, m, r)).collect()
            }
            SShlSat | UShlSat => {
                let signed = i == SShlSat;
                let x = self.normalize(x, b, signed);
                let k = self.normalize(&a[1], b, false);
                let v = Val::NONE;
                let r = self.int_bin(v, Op::Shl, b, &x, &k)?;
                let back = self.int_bin(v, if signed { Op::AShr } else { Op::LShr }, b, &r, &k)?;
                let same = if n == 1 { self.icmp(IPred::Eq, back[0], x[0]) } else { self.wide_icmp(IPred::Eq, &back, &x) };
                let bound = if signed { self.bound(x[n - 1], b, n) } else { vec![self.int(t, u64::MAX); n] };
                r.iter().zip(&bound).map(|(&r, &m)| self.select(same, r, m)).collect()
            }
            _ => unreachable!(),
        })
    }
    /// The largest number of `b` bits, or the smallest if `s` (sign-extended) is negative.
    fn bound(&mut self, s: Val, b: u32, n: usize) -> Vec<Val> {
        let t = self.ty(s);
        let w = t.bits();
        let s = self.shift(Op::AShr, s, w - 1);
        (0..n)
            .map(|k| {
                let left = b - 64 * k as u32;
                let m = if left > 64 { u64::MAX } else { u64::MAX.checked_shr(65 - left.min(w)).unwrap_or(0) };
                self.xor_imm(s, m)
            })
            .collect()
    }
    fn count_result(&mut self, r: Val, n: usize) -> Vec<Val> {
        let mut v = vec![r];
        v.resize_with(n, || self.f.iconst(Ty::I64, 0));
        v
    }
    fn reverse(&mut self, x: Val, bits: bool) -> Val {
        let t = self.ty(x);
        let mut x = if t == Ty::I8 { x } else { self.intrin(Intrinsic::Bswap, t, &[x]) };
        if bits {
            for (n, m) in [(4, 0x0f0f_0f0f_0f0f_0f0f), (2, 0x3333_3333_3333_3333), (1, 0x5555_5555_5555_5555)] {
                let h = self.shift(Op::LShr, x, n);
                let h = self.and_imm(h, m);
                let l = self.and_imm(x, m);
                let l = self.shift(Op::Shl, l, n);
                x = self.bin(Op::Or, h, l);
                // (For x64: `h + 4 * l` in one instruction.)
                self.f.inst_mut(x).flags.set(Fl::DISJOINT);
            }
        }
        x
    }

    /// Result and overflow of an operation on `b` bits.
    fn with_overflow(&mut self, i: Intrinsic, b: u32, x: &[Val], y: &[Val]) -> Res<(Vec<Val>, Val)> {
        use Intrinsic::*;
        let (op, signed) = match i {
            SAddO => (Op::Add, true),
            UAddO => (Op::Add, false),
            SSubO => (Op::Sub, true),
            USubO => (Op::Sub, false),
            SMulO => (Op::Mul, true),
            _ => (Op::Mul, false),
        };
        let n = x.len();
        let w = self.ty(x[0]).bits();
        let (x, y) = (self.normalize(x, b, signed), self.normalize(y, b, signed));
        if n > 1 && w * n as u32 == b && op != Op::Mul {
            let (r, c) = self.add_limbs(op == Op::Sub, &x, &y);
            if !signed {
                let c = if c.is_none() { self.int(Ty::I1, 0) } else { self.icmp0(IPred::Ne, c) };
                return Ok((r, c));
            }
            let (a, b, c) = (x[n - 1], y[n - 1], r[n - 1]);
            let p = self.bin(Op::Xor, a, c);
            let q = if op == Op::Sub { self.bin(Op::Xor, a, b) } else { self.bin(Op::Xor, b, c) };
            let o = self.bin(Op::And, p, q);
            return Ok((r, self.icmp0(IPred::Slt, o)));
        }
        if n == 2 && b == 128 {
            return Ok(self.mul_overflow(&x, &y, signed));
        }
        // With room for the exact result.
        let room = if op == Op::Mul { 2 * b } else { b + 1 };
        let big = if room <= w && n == 1 { w } else { room.next_multiple_of(64) };
        let t = Ty::int(big);
        let (p, q) = (self.int_cast(&x, b, t, Some(signed)), self.int_cast(&y, b, t, Some(signed)));
        let r = self.int_bin(Val::NONE, op, big, &p, &q)?;
        let back = self.int_cast(&r, big, Ty::int(b), None);
        let again = self.int_cast(&back, b, t, Some(signed));
        let c = if r.len() == 1 { self.icmp(IPred::Ne, again[0], r[0]) } else { self.wide_icmp(IPred::Ne, &again, &r) };
        Ok((back, c))
    }
    fn mul_overflow(&mut self, x: &[Val], y: &[Val], signed: bool) -> (Vec<Val>, Val) {
        let (mut x, mut y) = (x.to_vec(), y.to_vec());
        let mut sign = Val::NONE;
        if signed {
            let abs = |l: &mut Self, v: &mut Vec<Val>| {
                let s = l.shift(Op::AShr, v[1], 63);
                let u: Vec<Val> = v.iter().map(|&v| l.bin(Op::Xor, v, s)).collect();
                *v = l.add_limbs(true, &u, &[s, s]).0;
                s
            };
            let (a, b) = (abs(self, &mut x), abs(self, &mut y));
            sign = self.bin(Op::Xor, a, b);
        }
        // Unsigned: too large if both high halves count, or if a cross product does not fit in the high half.
        let (a, b) = (self.icmp0(IPred::Ne, x[1]), self.icmp0(IPred::Ne, y[1]));
        let mut over = self.bin(Op::And, a, b);
        let (lo, hi) = self.mul_wide(x[0], y[0], false);
        let mut cross = Vec::new();
        for (p, q) in [(x[1], y[0]), (x[0], y[1])] {
            let (l, h) = self.mul_wide(p, q, false);
            let c = self.icmp0(IPred::Ne, h);
            over = self.bin(Op::Or, over, c);
            cross.push(l);
        }
        let zero = self.int(Ty::I64, 0);
        let mut hi = hi;
        for c in cross {
            let (r, c) = self.add_limbs(false, &[hi, zero], &[c, zero]);
            _ = c;
            hi = r[0];
            let c = self.icmp0(IPred::Ne, r[1]);
            over = self.bin(Op::Or, over, c);
        }
        if !signed {
            return (vec![lo, hi], over);
        }
        let u = [self.bin(Op::Xor, lo, sign), self.bin(Op::Xor, hi, sign)];
        let r = self.add_limbs(true, &u, &[sign, sign]).0;
        // The sign must be the one expected, but for zero.
        let s = self.bin(Op::Xor, r[1], sign);
        let bad = self.icmp0(IPred::Slt, s);
        let any = self.bin(Op::Or, r[0], r[1]);
        let some = self.icmp0(IPred::Ne, any);
        let bad = self.bin(Op::And, bad, some);
        let over = self.bin(Op::Or, over, bad);
        (r, over)
    }
    fn overflow(&mut self, v: Val, which: Intrinsic, args: &[Val]) -> Res {
        let i = *self.f.inst(v);
        let t = self.ty(args[0]);
        if !t.is_vec() {
            let (x, y) = (self.get(args[0]), self.get(args[1]));
            let (mut r, c) = self.with_overflow(which, t.bits(), &x, &y)?;
            r.push(c);
            self.set(v, &r);
            return Ok(());
        }
        let bt = self.ctx.types.field(i.ty, 1).0;
        let n = t.lanes();
        let std = matches!(shape::lanes(t), Lanes::Packed(p) if p == t.scalar());
        if std && !(t.scalar() == Ty::I64 && matches!(which, Intrinsic::SMulO | Intrinsic::UMulO)) {
            let (a, b) = (self.get(args[0]), self.get(args[1]));
            let (mut r, mut o) = (Vec::new(), Vec::new());
            for (&a, &b) in a.iter().zip(&b) {
                let (x, y) = self.voverflow(which, a, b).unwrap();
                r.push(x);
                o.push(y);
            }
            r.extend(self.resize(&o, n, shape::mask_lane(n)));
            self.set(v, &r);
            return Ok(());
        }
        let (mut r, mut o) = (Vec::new(), Vec::new());
        for k in 0..t.lanes() {
            let (x, y) = (self.lane(args[0], k)?, self.lane(args[1], k)?);
            let (p, c) = self.with_overflow(which, t.scalar().bits(), &x, &y)?;
            r.push(p);
            o.push(vec![c]);
        }
        let mut p = self.from_lanes(t, r);
        p.extend(self.from_lanes(bt, o));
        self.set(v, &p);
        Ok(())
    }

    // ---- reductions ----

    fn reduce(&mut self, v: Val, which: Intrinsic, args: &[Val]) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let start = matches!(which, ReduceFAdd | ReduceFMul);
        let x = args[start as usize];
        let ty = self.ty(x);
        let (e, n) = (ty.scalar(), ty.lanes());
        if e == Ty::I1 && n > 1 {
            let r = match which {
                ReduceAnd | ReduceMul | ReduceUMin | ReduceSMax => self.reduce_mask(x, true)?,
                ReduceOr | ReduceUMax | ReduceSMin => self.reduce_mask(x, false)?,
                _ => {
                    let bits = self.movmsk(x)?;
                    let bits = self.normalize_mask(&bits, n);
                    let t = self.ty(bits[0]);
                    let mut acc = bits[0];
                    for &b in &bits[1..] {
                        acc = self.bin(Op::Xor, acc, b);
                    }
                    let c = self.intrin(Ctpop, t, &[acc]);
                    self.cast(Op::Trunc, c, Ty::I1)
                }
            };
            self.replace(v, r);
            return Ok(());
        }
        let ordered = start && !i.flags.has(Fl::REASSOC);
        let packed = matches!(shape::lanes(ty), Lanes::Packed(t) if t.bits() == e.bits()) && e != Ty::F16 && e != Ty::BF16;
        if ordered || !packed {
            // One lane after the other.
            let mut acc = if start { self.get(args[0]) } else { self.lane(x, 0)? };
            for k in (!start) as u32..n {
                let l = self.lane(x, k)?;
                acc = self.reduce_scalar(v, which, e, &acc, &l, i.flags)?;
            }
            self.done(v, &acc);
            return Ok(());
        }
        let mut p = self.get(x);
        // The lanes that do not exist must not count: repeat one that does, or something neutral.
        let last = *p.last().unwrap();
        let k = self.ty(last).lanes();
        let used = n - (p.iter().map(|&p| self.ty(p).lanes()).sum::<u32>() - k);
        if used < k && !(used.is_power_of_two() && p.len() == 1) {
            let t = self.ty(last);
            let idem = !matches!(which, ReduceAdd | ReduceMul | ReduceXor | ReduceFAdd | ReduceFMul);
            let neutral = match which {
                ReduceMul => self.splat(t, 1),
                ReduceFAdd => self.number(t, -0.0),
                ReduceFMul => self.number(t, 1.0),
                _ => self.f.zero(t),
            };
            let lanes: Vec<_> = (0..k).map(|i| Some(if i < used { (last, i) } else if idem { (last, 0) } else { (neutral, i) })).collect();
            *p.last_mut().unwrap() = self.gather(t, &lanes);
        }
        let mut width = if p.len() == 1 { used.next_power_of_two() } else { k };
        // Bytes add up in one instruction.
        if which == ReduceAdd && e == Ty::I8 && (p.len() > 1 || width == 16) {
            let mut acc = Val::NONE;
            for x in self.halves(&p) {
                acc = if acc.is_none() { x } else { self.bin(Op::Add, acc, x) };
            }
            let z = self.f.zero(self.f.ty(acc));
            let t = Ty::vec(2, Ty::I64).unwrap();
            let s = self.intrin(X86Psadbw128, t, &[acc, z]);
            let h = self.shuffle1(s, &[1, u32::MAX]);
            let s = self.bin(Op::Add, s, h);
            let s = self.bitcast(s, Ty::vec(16, Ty::I8).unwrap());
            let r = self.extract(s, 0);
            self.replace(v, r);
            return Ok(());
        }
        // Whole vectors first, all of one size.
        if p.len() > 1 && self.ty(p[0]) != self.ty(*p.last().unwrap()) {
            p = self.halves(&p);
        }
        while p.len() > 1 {
            let q: Vec<Val> = p
                .chunks(2)
                .map(|c| if c.len() == 2 { self.reduce_vector(which, c[0], c[1], i.flags) } else { Ok(c[0]) })
                .collect::<Res<_>>()?;
            p = q;
            width = self.ty(p[0]).lanes();
        }
        let mut x = p[0];
        if self.ty(x).bits() == 256 {
            let (a, b) = (self.half(x, 0), self.half(x, 1));
            x = self.reduce_vector(which, a, b, i.flags)?;
            width = width.min(self.ty(x).lanes());
        }
        let l = self.ty(x).lanes();
        while width > 1 {
            width /= 2;
            let m: Vec<u32> = (0..l).map(|i| if i < width { i + width } else { u32::MAX }).collect();
            let y = self.shuffle1(x, &m);
            x = self.reduce_vector(which, x, y, i.flags)?;
        }
        let mut r = vec![self.extract(x, 0)];
        if start {
            let s = self.get(args[0]);
            let neutral = self.f.op(s[0]) == Op::FConst && {
                let k = self.f.inst(s[0]).imm();
                let z = self.number(e, if which == ReduceFAdd { -0.0 } else { 1.0 });
                k == self.f.inst(z).imm()
            };
            if !neutral {
                r = self.reduce_scalar(v, which, e, &s, &r, i.flags)?;
            }
        }
        self.done(v, &r);
        Ok(())
    }
    fn reduce_op(which: Intrinsic) -> (Option<Op>, Option<Intrinsic>) {
        use Intrinsic::*;
        match which {
            ReduceAdd => (Some(Op::Add), None),
            ReduceMul => (Some(Op::Mul), None),
            ReduceAnd => (Some(Op::And), None),
            ReduceOr => (Some(Op::Or), None),
            ReduceXor => (Some(Op::Xor), None),
            ReduceFAdd => (Some(Op::FAdd), None),
            ReduceFMul => (Some(Op::FMul), None),
            ReduceSMin => (None, Some(SMin)),
            ReduceSMax => (None, Some(SMax)),
            ReduceUMin => (None, Some(UMin)),
            ReduceUMax => (None, Some(UMax)),
            ReduceFMin => (None, Some(MinNum)),
            ReduceFMax => (None, Some(MaxNum)),
            ReduceFMinimum => (None, Some(Minimum)),
            _ => (None, Some(Maximum)),
        }
    }
    fn reduce_vector(&mut self, which: Intrinsic, a: Val, b: Val, fl: Fl) -> Res<Val> {
        Ok(match Self::reduce_op(which) {
            (Some(op), _) if op.is_float_bin() => self.fbin(op, a, b, fl),
            (Some(op), _) => self.vbin(op, a, b, Fl::NONE),
            (_, Some(i)) if self.ty(a).scalar().is_float() => self.minmax(i, a, b, fl)?,
            (_, i) => self.vintrin(i.unwrap(), &[a, b]).unwrap(),
        })
    }
    fn reduce_scalar(&mut self, v: Val, which: Intrinsic, e: Ty, a: &[Val], b: &[Val], fl: Fl) -> Res<Vec<Val>> {
        match Self::reduce_op(which) {
            (Some(op), _) if op.is_float_bin() => self.fop(op, e, a, b, fl),
            (Some(op), _) => self.int_bin(v, op, e.bits(), a, b),
            (_, i) => self.scalar_intrinsic(v, i.unwrap(), e, e, &[a.to_vec(), b.to_vec()], fl),
        }
    }

    // ---- masked memory ----

    fn masked(&mut self, v: Val, which: Intrinsic, args: &[Val]) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let store = matches!(which, MaskedStore | MaskedScatter);
        let (ptr, mask) = if store { (args[1], args[2]) } else { (args[0], args[1]) };
        let ty = if store { self.ty(args[0]) } else { i.ty };
        let (e, n) = (ty.scalar(), ty.lanes());
        let plain = matches!(which, MaskedLoad | MaskedStore);
        let bytes = self.ctx.types.size(e) as u32;
        let split = shape::lanes(ty) == Lanes::Split;
        // Known masks need no test.
        let known: Vec<Option<bool>> = (0..n)
            .map(|k| {
                let l = if self.f.op(self.res(mask)).is_const() { self.lane(mask, k).ok()?.first().copied() } else { None };
                l.and_then(|l| self.f.as_iconst(l)).map(|b| b != 0)
            })
            .collect();
        if known.iter().all(|k| *k == Some(false)) {
            if store {
                self.drop_inst(v);
            } else {
                let p = self.canon(args[2])?;
                self.done(v, &p);
            }
            return Ok(());
        }
        if plain && known.iter().all(|k| *k == Some(true)) {
            if store {
                let x = self.canon(args[0])?;
                self.store_value(ty, &x, ptr, 0, Inst::store(Val::NONE, ptr, Mem::plain(0)))?;
                self.drop_inst(v);
            } else {
                let p = self.load_value(ty, ptr, 0, Inst::load(Ty::VOID, ptr, Mem::plain(0)))?;
                self.done(v, &p);
            }
            return Ok(());
        }
        let types = self.piece_types(ty);
        // Lanes past the end must be off: that takes integer lanes.
        let whole = types.iter().map(|t| t.lanes()).sum::<u32>() == n || self.c.avx2;
        if plain && self.c.avx && whole && !split && e.bits() >= 32 && matches!(shape::lanes(ty), Lanes::Packed(t) if t.bits() == e.bits()) {
            // Piece by piece.
            let masks = self.mask_for(mask, &types)?;
            let other = if store { self.get(args[0]) } else { self.get(args[2]) };
            let (mut at, mut out) = (0, Vec::new());
            for ((&t, &m), &x) in types.iter().zip(&masks).zip(&other) {
                let k = t.lanes();
                let mut m = m;
                if at + k > n {
                    let it = t.with_scalar(Ty::int(e.bits()));
                    let l = self.emit(Inst::un(Op::SExt, it, m));
                    let on: Vec<u64> = (0..k).map(|i| if at + i < n { u64::MAX } else { 0 }).collect();
                    let on = self.vconst(it, &on);
                    let l = self.bin(Op::And, l, on);
                    m = self.as_mask(l);
                }
                let p = self.offset(ptr, (at * bytes) as i64);
                at += k;
                if store {
                    self.intrin(MaskedStore, Ty::VOID, &[x, p, m]);
                } else {
                    out.push(self.intrin(MaskedLoad, t, &[p, m, x]));
                }
            }
            if store {
                self.drop_inst(v);
            } else {
                self.done(v, &out);
            }
            return Ok(());
        }
        // One lane at a time, with a branch for each.
        let bits = if n == 1 {
            let b = self.lane(mask, 0)?[0];
            vec![self.cast(Op::ZExt, b, Ty::I32)]
        } else if known.iter().all(|k| k.is_some()) {
            Vec::new()
        } else {
            self.movmsk(mask)?
        };
        let mut lanes = Vec::new();
        for k in 0..n {
            let old = if store { self.lane(args[0], k)? } else { self.lane(args[2], k)? };
            let access = |l: &mut Self| -> Res<Vec<Val>> {
                let p = if plain { l.offset(ptr, (k * bytes) as i64) } else { l.lane(ptr, k)?[0] };
                if store {
                    l.store_value(e, &old, p, 0, Inst::store(Val::NONE, p, Mem::plain(0)))?;
                    return Ok(old.clone());
                }
                l.load_value(e, p, 0, Inst::load(Ty::VOID, p, Mem::plain(0)))
            };
            let new = match known[k as usize] {
                Some(true) => access(self)?,
                Some(false) => old.clone(),
                None => {
                    let limb = bits[(k / 64) as usize];
                    let b = self.and_imm(limb, 1 << (k % 64));
                    let c = self.icmp0(IPred::Ne, b);
                    // The addresses are read before, where they dominate everything.
                    let (before, after) = self.split(v);
                    let then = self.block_after(before);
                    self.f.push(before, Inst::cond_br(c, then, after));
                    self.at = self.f.push(then, Inst::br(after));
                    let x = access(self)?;
                    let from = self.f.block_of(self.at);
                    self.at = v;
                    if store {
                        old.clone()
                    } else {
                        x.iter()
                            .zip(&old)
                            .map(|(&x, &o)| {
                                let phi = self.f.phi(self.f.ty(x), &[(x, from), (o, before)]);
                                let first = self.f.first(after);
                                self.f.insert_before(first, phi)
                            })
                            .collect()
                    }
                }
            };
            lanes.push(new);
        }
        if store {
            self.drop_inst(v);
        } else {
            let p = self.from_lanes(ty, lanes);
            self.done(v, &p);
        }
        Ok(())
    }
}
