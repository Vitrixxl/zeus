//! Floats without instructions (half, bfloat, fp128, some of x86_fp80) and conversions.
//!
//! half and bfloat are kept as 16-bit integers and computed in float, as LLVM does.
use crate::rt::{self, M, Rt};
use crate::{Lg, Res, shape};
use shape::Lanes;
use zeus_ir::*;

fn is_half(ty: Ty) -> bool {
    matches!(ty.kind(), Kind::F16 | Kind::BF16)
}

impl Lg<'_> {
    pub fn float(&mut self, v: Val) -> Res<Vec<Val>> {
        let i = *self.f.inst(v);
        use Op::*;
        Ok(match i.op {
            FAdd | FSub | FMul | FDiv | FRem => {
                let (a, b) = (self.get(i.va()), self.get(i.vb()));
                self.fop(i.op, i.ty, &a, &b, i.flags)?
            }
            FNeg => {
                let a = self.get(i.va());
                self.fneg(i.ty, &a)?
            }
            FCmp => {
                let (a, b) = (self.get(i.va()), self.get(i.vb()));
                vec![self.fcmp_scalar(i.fpred(), self.f.ty(i.va()), &a, &b)?]
            }
            FpExt | FpTrunc | FpToSi | FpToUi | SiToFp | UiToFp => {
                let a = self.get(i.va());
                self.convert(i.op, self.f.ty(i.va()), i.ty, &a)?
            }
            _ => return self.unsupported(v, "operation"),
        })
    }

    /// One operation on scalars.
    pub fn fop(&mut self, op: Op, ty: Ty, a: &[Val], b: &[Val], fl: Fl) -> Res<Vec<Val>> {
        if is_half(ty) {
            let (x, y) = (self.convert(Op::FpExt, ty, Ty::F32, a)?, self.convert(Op::FpExt, ty, Ty::F32, b)?);
            let r = self.fop(op, Ty::F32, &x, &y, fl)?;
            return self.convert(Op::FpTrunc, Ty::F32, ty, &r);
        }
        if op == Op::FRem {
            return self.runtime(rt::math(M::Fmod, ty), &[a[0], b[0]]);
        }
        if ty == Ty::F128 {
            let f = match op {
                Op::FAdd => Rt::AddTf,
                Op::FSub => Rt::SubTf,
                Op::FMul => Rt::MulTf,
                _ => Rt::DivTf,
            };
            return self.rt(f, &[a[0], b[0]]);
        }
        Ok(vec![self.fbin(op, a[0], b[0], fl)])
    }
    fn f128_bits(&mut self, a: Val, op: Op, lo: u64, hi: u64) -> Val {
        let t = Ty::vec(2, Ty::I64).unwrap();
        let m = self.vconst(t, &[lo, hi]);
        let x = self.bitcast(a, t);
        let x = self.bin(op, x, m);
        self.bitcast(x, Ty::F128)
    }
    pub fn fneg(&mut self, ty: Ty, a: &[Val]) -> Res<Vec<Val>> {
        Ok(vec![match ty.kind() {
            Kind::F16 | Kind::BF16 => self.xor_imm(a[0], 0x8000),
            Kind::F128 => self.f128_bits(a[0], Op::Xor, 0, 1 << 63),
            _ => self.emit(Inst::un(Op::FNeg, ty, a[0])),
        }])
    }
    pub fn fabs(&mut self, ty: Ty, a: Val) -> Val {
        match ty.kind() {
            Kind::F16 | Kind::BF16 => self.and_imm(a, 0x7fff),
            Kind::F128 => self.f128_bits(a, Op::And, u64::MAX, u64::MAX >> 1),
            _ => self.intrin(Intrinsic::Fabs, ty, &[a]),
        }
    }
    pub fn fcmp_scalar(&mut self, p: FPred, ty: Ty, a: &[Val], b: &[Val]) -> Res<Val> {
        if is_half(ty) {
            let (x, y) = (self.convert(Op::FpExt, ty, Ty::F32, a)?, self.convert(Op::FpExt, ty, Ty::F32, b)?);
            return Ok(self.fcmp(p, x[0], y[0]));
        }
        if ty != Ty::F128 {
            return Ok(self.fcmp(p, a[0], b[0]));
        }
        // libgcc's functions answer so that these tests are false on NaN, and their contraries true.
        use FPred::*;
        let (f, q) = match p {
            False => return Ok(self.int(Ty::I1, 0)),
            True => return Ok(self.int(Ty::I1, 1)),
            Oeq => (Rt::EqTf, IPred::Eq),
            Une => (Rt::EqTf, IPred::Ne),
            Olt => (Rt::LtTf, IPred::Slt),
            Uge => (Rt::LtTf, IPred::Sge),
            Ole => (Rt::LeTf, IPred::Sle),
            Ugt => (Rt::LeTf, IPred::Sgt),
            Ogt => (Rt::GtTf, IPred::Sgt),
            Ule => (Rt::GtTf, IPred::Sle),
            Oge => (Rt::GeTf, IPred::Sge),
            Ult => (Rt::GeTf, IPred::Slt),
            Uno => (Rt::UnoTf, IPred::Ne),
            Ord => (Rt::UnoTf, IPred::Eq),
            One | Ueq => {
                let u = self.fcmp_scalar(Uno, ty, a, b)?;
                let e = self.fcmp_scalar(Oeq, ty, a, b)?;
                let r = self.bin(Op::Or, u, e);
                return Ok(if p == Ueq { r } else { self.not(r) });
            }
        };
        let r = self.rt(f, &[a[0], b[0]])?[0];
        Ok(self.icmp0(q, r))
    }

    // ---- half ----

    /// The bits of halves in the low 16 bits of `h` (i32, or a vector of them, zeros above) as floats.
    fn half_to_f32(&mut self, bf: bool, h: Val) -> Val {
        let it = self.ty(h);
        let ft = it.with_scalar(Ty::F32);
        if bf {
            let x = self.shift(Op::Shl, h, 16);
            return self.bitcast(x, ft);
        }
        // Read with the wrong exponent, then scale by 2^112: exact, denormals too.
        let em = self.and_imm(h, 0x7fff);
        let em = self.shift(Op::Shl, em, 13);
        let x = self.bitcast(em, ft);
        let k = self.splat(ft, 0x7780_0000);
        let x = self.fbin(Op::FMul, x, k, Fl::NONE);
        // What was infinite or NaN is 2^16 or more now.
        let y = self.bitcast(x, it);
        let big = self.splat(ft, 0x4780_0000);
        let c = self.fcmp(FPred::Oge, x, big);
        let special = self.splat(it, 0x7f80_0000);
        let special = self.bin(Op::Or, y, special);
        let y = self.pick(c, special, y);
        let s = self.and_imm(h, 0x8000);
        let s = self.shift(Op::Shl, s, 16);
        let y = self.bin(Op::Or, y, s);
        self.bitcast(y, ft)
    }
    fn pick(&mut self, c: Val, a: Val, b: Val) -> Val {
        self.emit(Inst::select(self.f.ty(a), c, a, b))
    }
    /// The contrary, rounding to nearest even. Zeros above the 16 bits.
    fn f32_to_half(&mut self, bf: bool, x: Val) -> Val {
        let ft = self.ty(x);
        let it = ft.with_scalar(Ty::I32);
        let u = self.bitcast(x, it);
        if bf {
            let odd = self.shift(Op::LShr, u, 16);
            let odd = self.and_imm(odd, 1);
            let r = self.splat(it, 0x7fff);
            let r = self.bin(Op::Add, r, odd);
            let r = self.bin(Op::Add, u, r);
            let nan = self.splat(it, 0x40_0000);
            let nan = self.bin(Op::Or, u, nan);
            let c = self.fcmp(FPred::Uno, x, x);
            let r = self.pick(c, nan, r);
            return self.shift(Op::LShr, r, 16);
        }
        let em = self.and_imm(u, 0x7fff_ffff);
        let a = self.bitcast(em, ft);
        // Normal: change the exponent, round on the bits that go.
        let odd = self.shift(Op::LShr, em, 13);
        let odd = self.and_imm(odd, 1);
        let k = self.splat(it, 0xc800_0fff);
        let n = self.bin(Op::Add, em, k);
        let n = self.bin(Op::Add, n, odd);
        let n = self.shift(Op::LShr, n, 13);
        // Denormal: the addition of 0.5 rounds.
        let magic = self.splat(ft, 0x3f00_0000);
        let d = self.fbin(Op::FAdd, a, magic, Fl::NONE);
        let d = self.bitcast(d, it);
        let m = self.splat(it, 0x3f00_0000);
        let d = self.bin(Op::Sub, d, m);
        let least = self.splat(ft, 0x3880_0000);
        let c = self.fcmp(FPred::Olt, a, least);
        let r = self.pick(c, d, n);
        // Too large, then NaN.
        let most = self.splat(ft, 0x4780_0000);
        let c = self.fcmp(FPred::Ult, a, most);
        let inf = self.splat(it, 0x7c00);
        let r = self.pick(c, r, inf);
        let c = self.fcmp(FPred::Uno, x, x);
        let quiet = self.shift(Op::LShr, em, 13);
        let quiet = self.and_imm(quiet, 0x3ff);
        let q = self.splat(it, 0x7e00);
        let quiet = self.bin(Op::Or, quiet, q);
        let r = self.pick(c, quiet, r);
        let s = self.shift(Op::LShr, u, 16);
        let s = self.and_imm(s, 0x8000);
        self.bin(Op::Or, r, s)
    }
    /// A vector of floats in pieces of float or double: half ones become float.
    pub fn floats(&mut self, v: Val) -> Res<Vec<Val>> {
        let ty = self.ty(v);
        let e = ty.scalar();
        let p = self.get(v);
        if !is_half(e) {
            return Ok(p);
        }
        let n = ty.lanes();
        if e == Ty::F16 && self.c.f16c {
            let p = self.halves(&p);
            let mut out = Vec::new();
            let mut at = 0;
            for t in self.int_layout(n, Ty::F32) {
                let x = p[(at / 8) as usize];
                let k = t.lanes();
                let h = if k == 8 {
                    self.bitcast(x, Ty::vec(8, Ty::F16).unwrap())
                } else {
                    let x = if at % 8 == 0 { x } else { self.shuffle1(x, &[4, 5, 6, 7, u32::MAX, u32::MAX, u32::MAX, u32::MAX]) };
                    let x = self.narrow(x, 4);
                    self.bitcast(x, Ty::vec(4, Ty::F16).unwrap())
                };
                at += k;
                out.push(self.emit(Inst::un(Op::FpExt, t, h)));
            }
            return Ok(out);
        }
        let w = self.extend(&p, n, Ty::I32, false);
        let w: Vec<Val> = w.into_iter().map(|x| self.half_to_f32(e == Ty::BF16, x)).collect();
        Ok(if self.c.avx && !self.c.avx2 { self.regroup(w, Ty::F32, n) } else { w })
    }
    /// The result of `v` from pieces of float (for half) or of its own type.
    pub fn set_floats(&mut self, v: Val, p: Vec<Val>) -> Res {
        let ty = self.ty(v);
        let e = ty.scalar();
        let n = ty.lanes();
        if !is_half(e) {
            self.done(v, &p);
            return Ok(());
        }
        let p = if e == Ty::F16 && self.c.f16c {
            let mut out = Vec::new();
            let words = Ty::vec(8, Ty::I16).unwrap();
            for x in p {
                let k = self.ty(x).lanes();
                let h = self.emit(Inst::un(Op::FpTrunc, Ty::vec(k, Ty::F16).unwrap(), x));
                let h = self.bitcast(h, Ty::vec(k, Ty::I16).unwrap());
                out.push(if k == 8 { h } else { self.widen(h, words) });
            }
            self.regroup(out, Ty::I16, n)
        } else {
            let p = if self.c.avx2 { p } else { self.halves(&p) };
            let w: Vec<Val> = p.into_iter().map(|x| self.f32_to_half(e == Ty::BF16, x)).collect();
            self.truncate(&w, n, Ty::I16)
        };
        self.done(v, &p);
        Ok(())
    }

    // ---- scalar conversions ----

    pub fn convert(&mut self, op: Op, from: Ty, to: Ty, x: &[Val]) -> Res<Vec<Val>> {
        if from == to {
            return Ok(x.to_vec());
        }
        match op {
            Op::FpExt | Op::FpTrunc => self.convert_float(from, to, x),
            Op::FpToSi | Op::FpToUi => self.float_to_int(op == Op::FpToSi, from, to, x),
            _ => self.int_to_float(op == Op::SiToFp, from, to, x),
        }
    }
    fn convert_float(&mut self, from: Ty, to: Ty, x: &[Val]) -> Res<Vec<Val>> {
        if is_half(from) {
            let f = if from == Ty::F16 && self.c.f16c {
                let h = self.bitcast(x[0], from);
                self.emit(Inst::un(Op::FpExt, Ty::F32, h))
            } else {
                let w = self.cast(Op::ZExt, x[0], Ty::I32);
                self.half_to_f32(from == Ty::BF16, w)
            };
            return self.convert_float(Ty::F32, to, &[f]).or_else(|_| self.convert(Op::FpExt, Ty::F32, to, &[f]));
        }
        if from == to {
            return Ok(x.to_vec());
        }
        if is_half(to) {
            let bf = to == Ty::BF16;
            let f = match (from.kind(), bf) {
                (Kind::F32, _) => {
                    if !bf && self.c.f16c {
                        let h = self.emit(Inst::un(Op::FpTrunc, to, x[0]));
                        return Ok(vec![self.bitcast(h, Ty::I16)]);
                    }
                    let w = self.f32_to_half(bf, x[0]);
                    return Ok(vec![self.cast(Op::Trunc, w, Ty::I16)]);
                }
                (Kind::F64, false) => Rt::F64ToHalf,
                (Kind::F64, true) => Rt::F64ToBf,
                (Kind::F80, false) => Rt::F80ToHalf,
                (Kind::F80, true) => Rt::F80ToBf,
                (_, false) => Rt::F128ToHalf,
                (_, true) => Rt::F128ToBf,
            };
            return self.rt(f, x);
        }
        let f = match (from.kind(), to.kind()) {
            (Kind::F32, Kind::F128) => Rt::F32ToF128,
            (Kind::F64, Kind::F128) => Rt::F64ToF128,
            (Kind::F80, Kind::F128) => Rt::F80ToF128,
            (Kind::F128, Kind::F32) => Rt::F128ToF32,
            (Kind::F128, Kind::F64) => Rt::F128ToF64,
            (Kind::F128, Kind::F80) => Rt::F128ToF80,
            _ => return Ok(vec![self.emit(Inst::un(if from.bits() < to.bits() { Op::FpExt } else { Op::FpTrunc }, to, x[0]))]),
        };
        self.rt(f, x)
    }
    fn float_to_int(&mut self, signed: bool, from: Ty, to: Ty, x: &[Val]) -> Res<Vec<Val>> {
        if is_half(from) {
            let x = self.convert_float(from, Ty::F32, x)?;
            return self.float_to_int(signed, Ty::F32, to, &x);
        }
        let b = to.bits();
        let op = if signed { Op::FpToSi } else { Op::FpToUi };
        if b > 128 {
            return Err(format!("conversion from {from:?} to {to:?}"));
        }
        if b > 64 {
            let f = match (from.kind(), signed) {
                (Kind::F32, true) => Rt::F32ToTi,
                (Kind::F64, true) => Rt::F64ToTi,
                (Kind::F80, true) => Rt::F80ToTi,
                (_, true) => Rt::F128ToTi,
                (Kind::F32, false) => Rt::F32ToUTi,
                (Kind::F64, false) => Rt::F64ToUTi,
                (Kind::F80, false) => Rt::F80ToUTi,
                (_, false) => Rt::F128ToUTi,
            };
            return self.rt(f, x);
        }
        // The smallest register that holds every result.
        let (r, bits) = if from == Ty::F128 {
            let f = match (b <= 32, signed) {
                (true, true) => Rt::F128ToI32,
                (true, false) => Rt::F128ToU32,
                (false, true) => Rt::F128ToI64,
                (false, false) => Rt::F128ToU64,
            };
            (self.rt(f, x)?[0], if b <= 32 { 32 } else { 64 })
        } else if b < 32 || b == 32 && signed {
            (self.emit(Inst::un(Op::FpToSi, Ty::I32, x[0])), 32)
        } else if b < 64 || signed {
            (self.emit(Inst::un(Op::FpToSi, Ty::I64, x[0])), 64)
        } else if from == Ty::F80 {
            // Above 2^63, subtract it first and add it back in the integer.
            let k = self.f80(1.0, 63);
            let c = self.fcmp(FPred::Oge, x[0], k);
            let y = self.fbin(Op::FSub, x[0], k, Fl::NONE);
            let y = self.select(c, y, x[0]);
            let r = self.emit(Inst::un(Op::FpToSi, Ty::I64, y));
            let top = self.cast(Op::ZExt, c, Ty::I64);
            let top = self.shift(Op::Shl, top, 63);
            (self.bin(Op::Xor, r, top), 64)
        } else {
            (self.emit(Inst::un(op, Ty::I64, x[0])), 64)
        };
        Ok(self.int_cast(&[r], bits, to, None))
    }
    /// `sign * 2^exp` in x86_fp80 (`sign`: 1 or -1).
    fn f80(&mut self, sign: f64, exp: u16) -> Val {
        let mut b = [0u8; 10];
        b[7] = 0x80;
        let e = 16383 + exp | if sign < 0.0 { 0x8000 } else { 0 };
        b[8..].copy_from_slice(&e.to_le_bytes());
        self.f.wconst(Ty::F80, &b)
    }
    fn int_to_float(&mut self, signed: bool, from: Ty, to: Ty, x: &[Val]) -> Res<Vec<Val>> {
        let b = from.bits();
        if b > 128 {
            return Err(format!("conversion from {from:?} to {to:?}"));
        }
        if is_half(to) {
            if to == Ty::BF16 && b > 24 {
                // Exact in between, so that it is only rounded once.
                let mid = if b <= 32 { Ty::F64 } else { Ty::F80 };
                if b <= 64 {
                    let f = self.int_to_float(signed, from, mid, x)?;
                    return self.convert_float(mid, to, &f);
                }
            }
            // Whatever float rounds is infinite in half.
            let f = self.int_to_float(signed, from, Ty::F32, x)?;
            return self.convert_float(Ty::F32, to, &f);
        }
        let x = self.normalize(x, b, signed);
        if b > 64 {
            let f = match (to.kind(), signed) {
                (Kind::F32, true) => Rt::TiToF32,
                (Kind::F64, true) => Rt::TiToF64,
                (Kind::F80, true) => Rt::TiToF80,
                (_, true) => Rt::TiToF128,
                (Kind::F32, false) => Rt::UTiToF32,
                (Kind::F64, false) => Rt::UTiToF64,
                (Kind::F80, false) => Rt::UTiToF80,
                (_, false) => Rt::UTiToF128,
            };
            return self.rt(f, &x);
        }
        let small = b < 32 || b == 32 && signed;
        let ext = if signed { Op::SExt } else { Op::ZExt };
        if to == Ty::F128 {
            let (t, f) = match (b <= 32, signed) {
                (true, true) => (Ty::I32, Rt::I32ToF128),
                (true, false) => (Ty::I32, Rt::U32ToF128),
                (false, true) => (Ty::I64, Rt::I64ToF128),
                (false, false) => (Ty::I64, Rt::U64ToF128),
            };
            let x = self.cast(ext, x[0], t);
            return self.rt(f, &[x]);
        }
        let x = self.cast(ext, x[0], if small { Ty::I32 } else { Ty::I64 });
        if signed || b < 64 {
            return Ok(vec![self.emit(Inst::un(Op::SiToFp, to, x))]);
        }
        if to == Ty::F80 {
            let f = self.emit(Inst::un(Op::SiToFp, to, x));
            let k = self.f80(1.0, 64);
            let k = self.fbin(Op::FAdd, f, k, Fl::NONE);
            let c = self.icmp0(IPred::Slt, x);
            return Ok(vec![self.select(c, k, f)]);
        }
        Ok(vec![self.emit(Inst::un(Op::UiToFp, to, x))])
    }

    // ---- vector conversions ----

    /// `op` from lanes of 32 bits to lanes of 64.
    fn up(&mut self, op: Op, p: &[Val], n: u32, to: Ty) -> Vec<Val> {
        let p = self.halves(p);
        let mut at = 0;
        self.int_layout(n, to)
            .into_iter()
            .map(|t| {
                let k = t.lanes();
                let x = p[(at / 4) as usize];
                let off = at % 4;
                at += k;
                let x = if k == 4 {
                    x
                } else {
                    let x = if off == 0 { x } else { self.shuffle1(x, &[2, 3, u32::MAX, u32::MAX]) };
                    self.narrow(x, 2)
                };
                self.emit(Inst::un(op, t, x))
            })
            .collect()
    }
    /// `op` from lanes of 64 bits to lanes of 32.
    fn down(&mut self, op: Op, p: &[Val], n: u32, to: Ty) -> Vec<Val> {
        let t = Ty::vec(4, to).unwrap();
        let mut parts = Vec::new();
        for &x in p {
            let k = self.ty(x).lanes();
            let r = self.emit(Inst::un(op, Ty::vec(k, to).unwrap(), x));
            parts.push(if k == 4 { (r, 4) } else { (self.widen(r, t), 2) });
        }
        // Put them together, four lanes at a time.
        let mut lanes = Vec::new();
        for (r, k) in parts {
            lanes.extend((0..k).map(|i| Some((r, i))));
        }
        lanes.truncate(n as usize);
        lanes.resize(n.next_multiple_of(4) as usize, None);
        let quads = lanes.chunks(4).map(|c| self.gather(t, c)).collect();
        self.regroup(quads, to, n)
    }
    /// `op` between lanes of the same size.
    fn across(&mut self, op: Op, p: &[Val], n: u32, to: Ty) -> Vec<Val> {
        let wide = self.c.width(to) == 256;
        let from = self.ty(p[0]).scalar();
        let small = if !wide || self.c.width(from) < 256 { self.halves(p) } else { p.to_vec() };
        let r: Vec<Val> = small.into_iter().map(|x| self.emit(Inst::un(op, self.f.ty(x).with_scalar(to), x))).collect();
        if self.c.width(from) < 256 && wide { self.regroup(r, to, n) } else { r }
    }
    /// Lanes seen as another type of the same size, in its layout.
    fn recast(&mut self, p: &[Val], n: u32, to: Ty) -> Vec<Val> {
        let from = self.ty(p[0]).scalar();
        if self.c.width(from) == self.c.width(to) {
            return p.iter().map(|&x| self.bitcast(x, self.f.ty(x).with_scalar(to))).collect();
        }
        let h = self.halves(p);
        let h = h.into_iter().map(|x| self.bitcast(x, self.f.ty(x).with_scalar(to))).collect();
        self.regroup(h, to, n)
    }
    pub fn i32_to_f64(&mut self, p: &[Val], n: u32, signed: bool) -> Vec<Val> {
        if signed {
            return self.up(Op::SiToFp, p, n, Ty::F64);
        }
        // As the low bits of 2^52 + x.
        let w = self.extend(p, n, Ty::I64, false);
        let w: Vec<Val> = w
            .into_iter()
            .map(|x| {
                let k = self.splat(self.f.ty(x), 0x4330_0000_0000_0000);
                self.bin(Op::Or, x, k)
            })
            .collect();
        let w = self.recast(&w, n, Ty::F64);
        w.into_iter()
            .map(|x| {
                let k = self.splat(self.f.ty(x), 0x4330_0000_0000_0000);
                self.fbin(Op::FSub, x, k, Fl::NONE)
            })
            .collect()
    }
    pub fn f64_to_i32(&mut self, p: &[Val], n: u32, signed: bool) -> Vec<Val> {
        let low = self.down(Op::FpToSi, p, n, Ty::I32);
        if signed {
            return low;
        }
        let q: Vec<Val> = p
            .iter()
            .map(|&x| {
                let k = self.splat(self.f.ty(x), 0x41e0_0000_0000_0000);
                self.fbin(Op::FSub, x, k, Fl::NONE)
            })
            .collect();
        let high = self.down(Op::FpToSi, &q, n, Ty::I32);
        self.join_unsigned(&low, &high)
    }
    /// `low`: conversion of x, 0x80000000 from 2^31 on. `high`: that of x - 2^31.
    fn join_unsigned(&mut self, low: &[Val], high: &[Val]) -> Vec<Val> {
        low.iter()
            .zip(high)
            .map(|(&l, &h)| {
                let s = self.shift(Op::AShr, l, 31);
                let h = self.bin(Op::And, h, s);
                self.bin(Op::Or, l, h)
            })
            .collect()
    }

    /// Lanes of float (half included) or double to 32-bit integers.
    pub fn floats_to_i32(&mut self, from: Ty, p: &[Val], n: u32, signed: bool) -> Vec<Val> {
        if from == Ty::F64 {
            return self.f64_to_i32(p, n, signed);
        }
        let low = self.across(Op::FpToSi, p, n, Ty::I32);
        if signed {
            return low;
        }
        let q: Vec<Val> = p
            .iter()
            .map(|&x| {
                let k = self.splat(self.f.ty(x), 0x4f00_0000);
                self.fbin(Op::FSub, x, k, Fl::NONE)
            })
            .collect();
        let high = self.across(Op::FpToSi, &q, n, Ty::I32);
        self.join_unsigned(&low, &high)
    }
    /// Comparisons of floats as lanes of 0 or -1 in the layout of i32.
    pub fn float_mask_lanes(&mut self, m: &[Val]) -> Vec<Val> {
        let mut out = Vec::new();
        for &m in m {
            let k = self.ty(m).lanes();
            let int = Ty::vec(k, Ty::I32).unwrap();
            if shape::legal(self.c, int) {
                out.push(self.emit(Inst::un(Op::SExt, int, m)));
                continue;
            }
            let ft = Ty::vec(k, Ty::F32).unwrap();
            let (o, z) = (self.splat(ft, u64::MAX), self.f.zero(ft));
            let x = self.select(m, o, z);
            for h in self.halves(&[x]) {
                out.push(self.bitcast(h, Ty::vec(4, Ty::I32).unwrap()));
            }
        }
        out
    }

    pub fn vector_convert(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.ty(i.va());
        let (a, b, n) = (from.scalar(), i.ty.scalar(), i.ty.lanes());
        let split = shape::lanes(from) == Lanes::Split || shape::lanes(i.ty) == Lanes::Split;
        use Op::*;
        let to_float = matches!(i.op, SiToFp | UiToFp);
        if !split && is_half(b) && (a == Ty::F32 || to_float && (a.bits() <= 16 || a.bits() <= 32 && b == Ty::F16)) {
            // Through float.
            let f = if to_float {
                let w = if a == Ty::I1 { self.mask_lanes(i.va(), Ty::I32)? } else { self.small_ints(i.va(), i.op == SiToFp) };
                let w = if a == Ty::I1 && i.op == UiToFp { w.into_iter().map(|x| self.shift(LShr, x, 31)).collect() } else { w };
                if i.op == UiToFp && a.bits() == 32 { self.u32_to_f32(&w, n) } else { self.across(SiToFp, &w, n, Ty::F32) }
            } else {
                self.get(i.va())
            };
            return self.set_floats(v, f);
        }
        let fits = !split
            && !is_half(b)
            && match i.op {
                FpToSi | FpToUi => b.bits() <= 32 && b != Ty::I1 && a.bits() <= 64,
                SiToFp | UiToFp => a.bits() <= 32 || b == Ty::F64,
                _ => true,
            };
        if !fits {
            return self.each_lane(v, &[i.va()], |l, x| l.convert(i.op, a, b, &x[0]));
        }
        let p = match i.op {
            FpExt => {
                let f = self.floats(i.va())?;
                if b == Ty::F32 { f } else { self.up(FpExt, &f, n, b) }
            }
            FpTrunc => {
                let p = self.get(i.va());
                self.down(FpTrunc, &p, n, b)
            }
            FpToSi | FpToUi => {
                let p = self.floats(i.va())?;
                let w = self.floats_to_i32(a, &p, n, i.op == FpToSi || b.bits() < 32);
                let t = self.std(b.bits());
                self.truncate(&w, n, t)
            }
            _ if a == Ty::I1 => {
                let int = Ty::int(b.bits());
                let one = if i.op == SiToFp { -1.0f64 } else { 1.0 };
                let one = if b == Ty::F32 { (one as f32).to_bits() as u64 } else { one.to_bits() };
                let m = self.mask_lanes(i.va(), int)?;
                let m: Vec<Val> = m.into_iter().map(|x| self.and_imm(x, one)).collect();
                self.recast(&m, n, b)
            }
            _ if a.bits() > 32 => {
                let p = self.ints64(i.va(), i.op == SiToFp);
                self.i64_to_f64(&p, n, i.op == SiToFp)
            }
            _ => {
                let signed = i.op == SiToFp || a.bits() < 32;
                let w = self.small_ints(i.va(), i.op == SiToFp);
                match (b == Ty::F64, signed) {
                    (true, _) => self.i32_to_f64(&w, n, signed),
                    (false, true) => self.across(SiToFp, &w, n, b),
                    _ => self.u32_to_f32(&w, n),
                }
            }
        };
        self.done(v, &p);
        Ok(())
    }
    /// Lanes of 32 bits or less, extended to that.
    fn small_ints(&mut self, v: Val, signed: bool) -> Vec<Val> {
        let n = self.ty(v).lanes();
        let p = self.normal_lanes(v, Some(signed));
        self.extend(&p, n, Ty::I32, signed)
    }
    fn ints64(&mut self, v: Val, signed: bool) -> Vec<Val> {
        self.normal_lanes(v, Some(signed))
    }
    fn u32_to_f32(&mut self, p: &[Val], n: u32) -> Vec<Val> {
        // Two halves of 16 bits, each exact with its own exponent; only their sum rounds.
        let mut parts = [Vec::new(), Vec::new()];
        for &x in p {
            let l = self.and_imm(x, 0xffff);
            let k = self.splat(self.f.ty(x), 0x4b00_0000);
            parts[0].push(self.bin(Op::Or, l, k));
            let h = self.shift(Op::LShr, x, 16);
            let k = self.splat(self.f.ty(x), 0x5300_0000);
            parts[1].push(self.bin(Op::Or, h, k));
        }
        let [l, h] = parts.map(|p| self.recast(&p, n, Ty::F32));
        l.iter()
            .zip(&h)
            .map(|(&l, &h)| {
                let k = self.splat(self.f.ty(h), 0x5300_0080);
                let h = self.fbin(Op::FSub, h, k, Fl::NONE);
                self.fbin(Op::FAdd, h, l, Fl::NONE)
            })
            .collect()
    }
    fn i64_to_f64(&mut self, p: &[Val], n: u32, signed: bool) -> Vec<Val> {
        // The same with halves of 32 bits.
        let mut parts = [Vec::new(), Vec::new()];
        for &x in p {
            let t = self.ty(x);
            let l = self.and_imm(x, 0xffff_ffff);
            let k = self.splat(t, 0x4330_0000_0000_0000);
            parts[0].push(self.bin(Op::Or, l, k));
            let h = self.shift(Op::LShr, x, 32);
            let k = self.splat(t, if signed { 0x4530_0000_8000_0000 } else { 0x4530_0000_0000_0000 });
            parts[1].push(self.bin(Op::Xor, h, k));
        }
        let [l, h] = parts.map(|p| self.recast(&p, n, Ty::F64));
        // 2^84 + 2^52, and 2^63 more if signed.
        let k = if signed { 0x4530_0000_8010_0000 } else { 0x4530_0000_0010_0000 };
        l.iter()
            .zip(&h)
            .map(|(&l, &h)| {
                let k = self.splat(self.f.ty(h), k);
                let h = self.fbin(Op::FSub, h, k, Fl::NONE);
                self.fbin(Op::FAdd, h, l, Fl::NONE)
            })
            .collect()
    }
}
