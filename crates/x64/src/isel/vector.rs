//! Vector instructions: arithmetic, comparisons and masks, lanes, conversions. Shuffles are in `shuffle.rs`.
use super::fp::cmp_imm;
use super::intrin::rounding;
use super::*;

fn vt(lanes: u32, e: Ty) -> Ty {
    Ty::vec(lanes, e).unwrap()
}
/// By lane size: 8, 16, 32, 64 bits.
fn by_lane(ty: Ty, v: [V; 4]) -> V {
    v[(ty.scalar().bits().trailing_zeros() - 3) as usize]
}

impl Isel<'_> {
    pub(super) fn is_mask(&self, ty: Ty) -> bool {
        ty.is_vec() && ty.scalar() == Ty::I1
    }
    /// The type compared to make a mask: its lanes are as wide.
    pub(super) fn mask_type(&self, v: Val) -> Option<Ty> {
        let mut v = v;
        for _ in 0..32 {
            let i = self.f.inst(v);
            match i.op {
                Op::ICmp | Op::FCmp => return Some(self.f.ty(i.va())),
                Op::And | Op::Or | Op::Xor => {
                    v = if self.f.op(i.va()).is_const() { i.vb() } else { i.va() };
                }
                Op::Freeze => v = i.va(),
                _ => return None,
            }
        }
        None
    }
    fn ones(&mut self, ty: Ty) -> R {
        let d = self.new_reg(if ty.bits() > 128 { vt(4, Ty::I64) } else { vt(2, Ty::I64) });
        let i = self.with_y(MInst::new(O::VONES, Size::D).d(d), ty);
        self.remat(d, i);
        self.emit(i);
        d
    }
    fn temp(&mut self, ty: Ty) -> R {
        self.new_reg(if ty.bits() > 128 { vt(4, Ty::I64) } else { vt(2, Ty::I64) })
    }

    // ---- constants ----

    /// Made without reading memory.
    pub(super) fn easy_const(&self, v: Val) -> bool {
        match self.const_bytes(v) {
            Some(b) => b.iter().all(|&x| x == 0) || b.iter().all(|&x| x == 0xff),
            None => false,
        }
    }
    pub(super) fn vector_const(&mut self, v: Val) -> Res<R> {
        let ty = self.f.ty(v);
        if self.is_mask(ty) {
            return Err("x64: constant mask without a width".into());
        }
        let Some(b) = self.const_bytes(v) else { return Err(format!("x64: vector constant of {:?}", self.f.op(v))) };
        self.bytes_const(ty, b)
    }
    pub(super) fn bytes_const(&mut self, ty: Ty, mut b: Vec<u8>) -> Res<R> {
        if b.iter().all(|&x| x == 0) {
            return Ok(self.vzero(ty));
        }
        if b.iter().all(|&x| x == 0xff) && (b.len() == 16 || b.len() == 32 && self.feat.has(Feat::AVX2)) {
            let d = self.new_reg(ty);
            let i = self.with_y(MInst::new(O::VONES, Size::D).d(d), ty);
            self.remat(d, i);
            self.emit(i);
            return Ok(d);
        }
        // The same thing everywhere: a broadcast from a few bytes.
        for (n, op) in [(4, V::Vbroadcastss), (8, V::Vbroadcastsd)] {
            if self.feat.has(Feat::AVX) && b.len() >= 16 && b.chunks(n).all(|c| c == &b[..n]) {
                let op = if n == 8 && b.len() == 16 { V::Movddup } else { op };
                let a = self.pool(&b[..n]);
                let d = self.new_reg(ty);
                let i = self.with_y(MInst::new(O::v(Shape::V2, op), Size::Q).d(d).mem(a), ty);
                self.remat(d, i);
                self.emit(i);
                return Ok(d);
            }
        }
        let n = if b.len() <= 4 { 4 } else if b.len() <= 8 { 8 } else { b.len() };
        b.resize(n, 0);
        let a = self.pool(&b);
        let d = self.new_reg(ty);
        let op = match n {
            4 => MInst::new(O::v(Shape::V2, V::Movss), Size::Q),
            8 => MInst::new(O::v(Shape::V2, V::Movsd), Size::Q),
            16 => MInst::new(O::v(Shape::V2, V::Movaps), Size::Q),
            _ => MInst::new(O::v(Shape::V2, V::Movaps), Size::Q).fl(MFl::Y),
        };
        let i = op.d(d).mem(a);
        self.remat(d, i);
        self.emit(i);
        Ok(d)
    }
    /// The value of every lane, when they are the same.
    fn splat_const(&self, v: Val) -> Option<u64> {
        let ty = self.f.ty(v);
        let b = self.const_bytes(v)?;
        let n = ty.scalar().store_bytes() as usize;
        if !b.chunks(n).all(|c| c == &b[..n]) {
            return None;
        }
        let mut w = [0; 8];
        w[..n].copy_from_slice(&b[..n]);
        Some(u64::from_le_bytes(w))
    }

    // ---- arithmetic ----

    pub(super) fn vec_bin(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if self.is_mask(i.ty) {
            return self.mask_bin(v);
        }
        let ty = i.ty;
        let e = ty.scalar();
        let d = self.vreg_of(v);
        let (mut x, mut y) = (i.va(), i.vb());
        let bits = e.bits();
        let op = match i.op {
            Op::Add => by_lane(ty, [V::Paddb, V::Paddw, V::Paddd, V::Paddq]),
            Op::Sub => by_lane(ty, [V::Psubb, V::Psubw, V::Psubd, V::Psubq]),
            Op::Mul if bits == 16 => V::Pmullw,
            Op::Mul if bits == 32 && self.feat.has(Feat::SSE41) => V::Pmulld,
            Op::And | Op::Or | Op::Xor => {
                if i.op == Op::And {
                    // !a & b
                    let not = |this: &Self, v: Val| {
                        let k = this.f.inst(v);
                        (k.op == Op::Xor && this.single(v) && this.s.vmap[v.ix()].is_none() && this.splat_const(k.vb()).is_some_and(|c| c == trunc(u64::MAX, bits)))
                            .then(|| k.va())
                    };
                    let pair = not(self, x).map(|a| (a, y)).or_else(|| not(self, y).map(|a| (a, x)));
                    if let Some((a, b)) = pair {
                        let (a, b) = (self.reg(a)?, self.float_src(b, true)?);
                        self.vop(Shape::V3, V::Pandn, ty, d, a, b);
                        return Ok(());
                    }
                }
                match i.op {
                    Op::And => V::Pand,
                    Op::Or => V::Por,
                    _ => V::Pxor,
                }
            }
            Op::Shl | Op::LShr | Op::AShr => return self.vec_shift(v),
            _ => return Err(format!("x64: {:?} on {ty:?}", i.op)),
        };
        if i.op.is_commutative() && (self.f.op(x).is_const() || self.vec_loaded(y).is_none() && self.vec_loaded(x).is_some()) {
            std::mem::swap(&mut x, &mut y);
        }
        // x + 1 = x - (-1): ones are cheaper to make.
        if matches!(i.op, Op::Add | Op::Sub) && self.splat_const(y) == Some(1) {
            let a = self.reg(x)?;
            let key = NONE - 2 - (ty.bits() > 128) as u32;
            let o = self.hoist((key, 1), |this| Ok(this.ones(ty)))?;
            let op = if i.op == Op::Add {
                by_lane(ty, [V::Psubb, V::Psubw, V::Psubd, V::Psubq])
            } else {
                by_lane(ty, [V::Paddb, V::Paddw, V::Paddd, V::Paddq])
            };
            self.vop(Shape::V3, op, ty, d, a, o);
            return Ok(());
        }
        let a = self.reg(x)?;
        let b = self.float_src(y, true)?;
        self.vop(Shape::V3, op, ty, d, a, b);
        Ok(())
    }

    fn vec_shift(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = i.ty;
        let bits = ty.scalar().bits();
        let d = self.vreg_of(v);
        let k = match i.op {
            Op::Shl => 0,
            Op::LShr => 1,
            _ => 2,
        };
        if bits == 8 || bits == 64 && k == 2 {
            return Err(format!("x64: {:?} on {ty:?}", i.op));
        }
        let l = (bits.trailing_zeros() - 4) as usize;
        let a = self.reg(i.va())?;
        if let Some(n) = self.splat_const(i.vb()) {
            let op = [[V::PsllwI, V::PslldI, V::PsllqI], [V::PsrlwI, V::PsrldI, V::PsrlqI], [V::PsrawI, V::PsradI, V::PsradI]][k][l];
            if n == 0 {
                self.emit(MInst::copy(d, a));
            } else {
                self.vop_imm(Shape::ShiftI, op, ty, d, a, R::NONE, n.min(255) as i32);
            }
            return Ok(());
        }
        // One count for all the lanes.
        if let Some(n) = self.splat_source(i.vb()) {
            let c = self.xmm();
            match n {
                Ok(x) => {
                    let r = self.zero_extended_count(x)?;
                    self.v2(if self.f.ty(x).bits() > 32 { V::MovqG } else { V::Movd }, c, r);
                }
                Err((vec, k)) => {
                    // That lane alone.
                    let mut r = self.reg(vec)?;
                    let mut k = k;
                    if k >= 128 / bits {
                        let (t, from) = (self.xmm(), self.f.ty(vec));
                        self.vop_imm(Shape::StoreI, if self.feat.has(Feat::AVX2) { V::Vextracti128 } else { V::Vextractf128 }, from, t, r, R::NONE, 1);
                        r = t;
                        k -= 128 / bits;
                    }
                    if k > 0 {
                        let t = self.xmm();
                        self.vop_imm(Shape::ShiftI, V::Psrldq, vt(2, Ty::I64), t, r, R::NONE, (k * bits / 8) as i32);
                        r = t;
                    }
                    if bits == 64 || (k + 1) * bits == 128 {
                        self.emit(MInst::copy(c, r));
                    } else {
                        let t = self.xmm();
                        self.vop_imm(Shape::ShiftI, V::PsllqI, vt(2, Ty::I64), t, r, R::NONE, 64 - bits as i32);
                        self.vop_imm(Shape::ShiftI, V::PsrlqI, vt(2, Ty::I64), c, t, R::NONE, 64 - bits as i32);
                    }
                }
            }
            let op = [[V::Psllw, V::Pslld, V::Psllq], [V::Psrlw, V::Psrld, V::Psrlq], [V::Psraw, V::Psrad, V::Psrad]][k][l];
            self.vop(Shape::V3, op, ty, d, a, c);
            return Ok(());
        }
        if self.feat.has(Feat::AVX2) && bits >= 32 {
            let op = [[V::Vpsllvd, V::Vpsllvq], [V::Vpsrlvd, V::Vpsrlvq], [V::Vpsravd, V::Vpsravd]][k][l - 1];
            let b = self.float_src(i.vb(), true)?;
            self.vop(Shape::V3, op, ty, d, a, b);
            return Ok(());
        }
        Err(format!("x64: {:?} of {ty:?} by lane", i.op))
    }
    fn zero_extended_count(&mut self, x: Val) -> Res<R> {
        if self.f.ty(x).bits() < 32 { self.zero_extended(x) } else { self.reg(x) }
    }
    /// The scalar repeated in every lane of `v`, or the vector one lane of which is.
    pub(super) fn splat_source(&self, v: Val) -> Option<Result<Val, (Val, u32)>> {
        let i = self.f.inst(v);
        if i.op != Op::Shuffle {
            return None;
        }
        let m = &self.f.extra[i.c as usize..(i.c + i.ty.lanes()) as usize];
        let lane = m.iter().copied().find(|&l| l != NONE)?;
        let n = self.f.ty(i.va()).lanes();
        if !m.iter().all(|&l| l == lane || l == NONE) {
            return None;
        }
        let (x, lane) = if lane < n { (i.va(), lane) } else { (i.vb(), lane - n) };
        let k = self.f.inst(x);
        if k.op == Op::InsertElt && self.f.as_iconst(k.vc()) == Some(lane as u64) { Some(Ok(k.vb())) } else { Some(Err((x, lane))) }
    }

    // ---- comparisons and masks ----

    /// A constant mask, with lanes as wide as those of `ty`.
    fn mask_const_of(&mut self, v: Val, ty: Ty) -> Res<R> {
        let bits = self.const_bytes(v).ok_or("x64: constant mask")?;
        let n = ty.scalar().store_bytes() as usize;
        let mut b = Vec::new();
        for l in 0..ty.lanes() as usize {
            let on = bits[l / 8] >> (l % 8) & 1 != 0;
            b.extend(std::iter::repeat_n(if on { 0xff } else { 0 }, n));
        }
        self.bytes_const(ty, b)
    }
    fn mask_reg(&mut self, v: Val, ty: Ty) -> Res<R> {
        let i = self.f.inst(v);
        if i.op.is_const() && !matches!(i.op, Op::Undef | Op::Poison) {
            return self.mask_const_of(v, ty);
        }
        if i.op.is_const() {
            return Ok(self.vzero(ty));
        }
        self.reg(v)
    }
    fn mask_bin(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = self.mask_type(v).ok_or("x64: mask of unknown width")?;
        let d = self.vreg_of(v);
        let (a, b) = (self.mask_reg(i.va(), ty)?, self.mask_reg(i.vb(), ty)?);
        let op = match i.op {
            Op::And => V::Pand,
            Op::Or => V::Por,
            Op::Xor => V::Pxor,
            op => return Err(format!("x64: {op:?} on a mask")),
        };
        let (op, ty) = self.logic(op, ty);
        self.vop(Shape::V3, op, ty, d, a, b);
        Ok(())
    }
    /// Without AVX2, 256-bit logic is that of floats.
    fn logic(&self, op: V, ty: Ty) -> (V, Ty) {
        if ty.bits() > 128 && !self.feat.has(Feat::AVX2) {
            let op = match op {
                V::Pand => V::Andps,
                V::Por => V::Orps,
                V::Pxor => V::Xorps,
                V::Pandn => V::Andnps,
                op => op,
            };
            return (op, ty);
        }
        (op, ty)
    }

    pub(super) fn vec_cmp(&mut self, v: Val) -> Res {
        let d = self.vreg_of(v);
        if self.compare_mask(v, d)? {
            let ty = self.f.ty(self.f.inst(v).va());
            // The other way round: exchange with ones.
            let last = self.s.seq.last_mut().unwrap();
            debug_assert!(last.d == d);
            let t = self.m.vreg(true, if ty.bits() > 128 { 5 } else { 4 });
            last.d = t;
            let o = self.ones_near(ty)?;
            let (op, ty) = self.logic(V::Pxor, ty);
            self.vop(Shape::V3, op, ty, d, t, o);
        }
        Ok(())
    }
    /// All ones, kept in a register around loops.
    fn ones_near(&mut self, ty: Ty) -> Res<R> {
        if ty.bits() > 128 && !self.feat.has(Feat::AVX2) {
            return self.bytes_const(ty, vec![0xff; 32]);
        }
        let key = NONE - 2 - (ty.bits() > 128) as u32;
        self.hoist((key, 1), |this| Ok(this.ones(ty)))
    }
    /// Emits the comparison `v` in `d`. True if the mask is the opposite of what was asked.
    fn compare_mask(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        let (mut x, mut y) = (i.va(), i.vb());
        let ty = self.f.ty(x);
        let bits = ty.scalar().bits();
        if i.op == Op::FCmp {
            let p = i.fpred();
            let ps = ty.scalar() == Ty::F32;
            let op = if ps { V::Cmpps } else { V::Cmppd };
            let (imm, swap) = match cmp_imm(p, self.m.vex) {
                Some(c) => c,
                None if matches!(p, FPred::False | FPred::True) => {
                    let r = self.mask_all(ty, p == FPred::True)?;
                    self.emit(MInst::copy(d, r));
                    return Ok(false);
                }
                None if self.m.vex => (if p == FPred::One { 12 } else { 8 }, false),
                None => {
                    let (a, b) = (self.reg(x)?, self.reg(y)?);
                    let (t, u) = (self.temp(ty), self.temp(ty));
                    let one = p == FPred::One;
                    self.vop_imm(Shape::V3I, op, ty, t, a, b, if one { 7 } else { 3 });
                    self.vop_imm(Shape::V3I, op, ty, u, a, b, if one { 4 } else { 0 });
                    self.vop(Shape::V3, if one { V::Andps } else { V::Orps }, ty, d, t, u);
                    return Ok(false);
                }
            };
            if swap {
                std::mem::swap(&mut x, &mut y);
            }
            if self.too_loud(v) {
                // Zeros in the place of the pairs with a NaN, whose answer is known.
                let (a, b) = (self.reg(x)?, self.reg(y)?);
                let (u, r) = (self.temp(ty), self.temp(ty));
                let (zero_a, zero_b) = (self.temp(ty), self.temp(ty));
                self.vop_imm(Shape::V3I, op, ty, u, a, b, 3);
                self.vop(Shape::V3, V::Andnps, ty, zero_a, u, a);
                self.vop(Shape::V3, V::Andnps, ty, zero_b, u, b);
                self.vop_imm(Shape::V3I, op, ty, r, zero_a, zero_b, imm);
                self.vop(Shape::V3, if imm < 3 { V::Andnps } else { V::Orps }, ty, d, u, r);
                return Ok(false);
            }
            let (a, b) = (self.reg(x)?, self.float_src(y, self.single(v))?);
            self.vop_imm(Shape::V3I, op, ty, d, a, b, imm);
            return Ok(false);
        }
        let mut p = i.ipred();
        // The lanes are 0 or -1 already.
        if i.flags.has(Fl::EXACT) && p == IPred::Slt {
            let r = self.reg(x)?;
            self.emit(MInst::copy(d, r));
            return Ok(false);
        }
        let eq = by_lane(ty, [V::Pcmpeqb, V::Pcmpeqw, V::Pcmpeqd, V::Pcmpeqq]);
        let gt = by_lane(ty, [V::Pcmpgtb, V::Pcmpgtw, V::Pcmpgtd, V::Pcmpgtq]);
        let y_ok = ty.bits() > 128;
        if self.f.op(x).is_const() && !self.f.op(y).is_const() {
            (x, y, p) = (y, x, p.swapped());
        }
        if matches!(p, IPred::Eq | IPred::Ne) {
            if !eq.exists(self.feat, y_ok) {
                // SSE2: both halves equal.
                let (a, b) = (self.reg(x)?, self.reg(y)?);
                let (t, u) = (self.temp(ty), self.temp(ty));
                self.vop(Shape::V3, V::Pcmpeqd, ty, t, a, b);
                self.vop_imm(Shape::V2I, V::Pshufd, ty, u, R::NONE, t, 0xb1);
                self.vop(Shape::V3, V::Pand, ty, d, t, u);
            } else {
                let (a, b) = (self.reg(x)?, self.float_src(y, self.single(v))?);
                self.vop(Shape::V3, eq, ty, d, a, b);
            }
            return Ok(p == IPred::Ne);
        }
        if p.is_signed() {
            // a > b directly, the others by exchanging operands or result.
            if self.f.as_sconst(y).is_none()
                && self.splat_const(y) == Some(0)
                && p == IPred::Slt
                && bits == 32
            {
                let a = self.reg(x)?;
                self.vop_imm(Shape::ShiftI, V::PsradI, ty, d, a, R::NONE, 31);
                return Ok(false);
            }
            let (swap, inv) = match p {
                IPred::Sgt => (false, false),
                IPred::Slt => (true, false),
                IPred::Sle => (false, true),
                _ => (true, true),
            };
            if swap {
                std::mem::swap(&mut x, &mut y);
            }
            if !gt.exists(self.feat, y_ok) {
                return self.greater_64(x, y, ty, d, 0x8000_0000).map(|_| inv);
            }
            let (a, b) = (self.reg(x)?, self.float_src(y, self.single(v))?);
            self.vop(Shape::V3, gt, ty, d, a, b);
            return Ok(inv);
        }
        // Unsigned: a <= b is min(a, b) == a.
        let min = match bits {
            8 => Some((V::Pminub, V::Pmaxub)),
            16 => Some((V::Pminuw, V::Pmaxuw)),
            32 => Some((V::Pminud, V::Pmaxud)),
            _ => None,
        }
        .filter(|m| m.0.exists(self.feat, y_ok));
        if let Some((min, max)) = min {
            let (op, inv) = match p {
                IPred::Ule => (min, false),
                IPred::Uge => (max, false),
                IPred::Ugt => (min, true),
                _ => (max, true),
            };
            let (a, b) = (self.reg(x)?, self.float_src(y, false)?);
            let t = self.temp(ty);
            self.vop(Shape::V3, op, ty, t, a, b);
            self.vop(Shape::V3, eq, ty, d, t, a);
            return Ok(inv);
        }
        let (swap, inv) = match p {
            IPred::Ugt => (false, false),
            IPred::Ult => (true, false),
            IPred::Ule => (false, true),
            _ => (true, true),
        };
        if swap {
            std::mem::swap(&mut x, &mut y);
        }
        if bits == 64 && !gt.exists(self.feat, y_ok) {
            return self.greater_64(x, y, ty, d, 0).map(|_| inv);
        }
        // As signed ones, with the sign bits flipped.
        let m = self.mask_const(ty, 1 << (bits - 1))?;
        let (a, b) = (self.reg(x)?, self.reg(y)?);
        let (t, u) = (self.temp(ty), self.temp(ty));
        self.vop(Shape::V3, V::Pxor, ty, t, a, m);
        self.vop(Shape::V3, V::Pxor, ty, u, b, m);
        self.vop(Shape::V3, gt, ty, d, t, u);
        Ok(inv)
    }
    /// 64-bit a > b with 32-bit comparisons: high parts greater, or equal and low parts greater (unsigned).
    fn greater_64(&mut self, x: Val, y: Val, ty: Ty, d: R, high_flip: u32) -> Res<()> {
        // Signed: only the low halves need their sign flipped; unsigned: both.
        let lane = 0x8000_0000u64 | if high_flip == 0 { 0x8000_0000 << 32 } else { 0 };
        let m = self.mask_const(ty, lane)?;
        let (a, b) = (self.reg(x)?, self.reg(y)?);
        let (a2, b2, g, e) = (self.temp(ty), self.temp(ty), self.temp(ty), self.temp(ty));
        self.vop(Shape::V3, V::Pxor, ty, a2, a, m);
        self.vop(Shape::V3, V::Pxor, ty, b2, b, m);
        self.vop(Shape::V3, V::Pcmpgtd, ty, g, a2, b2);
        self.vop(Shape::V3, V::Pcmpeqd, ty, e, a2, b2);
        let (gl, gh, eh, t) = (self.temp(ty), self.temp(ty), self.temp(ty), self.temp(ty));
        self.vop_imm(Shape::V2I, V::Pshufd, ty, gl, R::NONE, g, 0xa0);
        self.vop_imm(Shape::V2I, V::Pshufd, ty, gh, R::NONE, g, 0xf5);
        self.vop_imm(Shape::V2I, V::Pshufd, ty, eh, R::NONE, e, 0xf5);
        self.vop(Shape::V3, V::Pand, ty, t, gl, eh);
        self.vop(Shape::V3, V::Por, ty, d, t, gh);
        Ok(())
    }
    fn mask_all(&mut self, ty: Ty, on: bool) -> Res<R> {
        if on { self.ones_near(ty) } else { Ok(self.vzero(ty)) }
    }
    /// A mask in a register, and whether it says the opposite.
    fn mask_either(&mut self, v: Val, ty: Ty) -> Res<(R, bool)> {
        let i = *self.f.inst(v);
        if i.op == Op::Xor && self.single(v) && self.const_bytes(i.vb()).is_some_and(|b| {
            (0..self.f.ty(v).lanes() as usize).all(|l| b[l / 8] >> (l % 8) & 1 != 0)
        }) {
            let (r, inv) = self.mask_either(i.va(), ty)?;
            return Ok((r, !inv));
        }
        if i.op == Op::ICmp && self.single(v) && self.f.block_of(v) == self.blk && self.s.vmap[v.ix()].is_none() {
            let d = self.temp(ty);
            let inv = self.compare_mask(v, d)?;
            return Ok((d, inv));
        }
        Ok((self.mask_reg(v, ty)?, false))
    }

    pub(super) fn vec_select(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = i.ty;
        let d = self.vreg_of(v);
        let (mut t, mut e) = (i.vb(), i.vc());
        let c = i.va();
        if self.f.op(c).is_const() {
            // A shuffle that keeps lanes in place.
            let b = self.const_bytes(c).unwrap_or_else(|| vec![0; 8]);
            let n = ty.lanes();
            let mask: Vec<u32> = (0..n).map(|l| if b[l as usize / 8] >> (l % 8) & 1 != 0 { l } else { n + l }).collect();
            return self.shuffle_lanes(ty, d, t, e, &mask);
        }
        if self.f.inst(c).op == Op::FCmp && self.min_max(v, d)? {
            return Ok(());
        }
        let zero = |this: &Self, v: Val| this.const_bytes(v).is_some_and(|b| b.iter().all(|&x| x == 0));
        let (m, inv) = self.mask_either(c, ty)?;
        if inv {
            std::mem::swap(&mut t, &mut e);
        }
        if zero(self, e) {
            let x = self.float_src(t, true)?;
            let (op, ty) = self.logic(V::Pand, ty);
            self.vop(Shape::V3, op, ty, d, m, x);
            return Ok(());
        }
        if zero(self, t) {
            let x = self.float_src(e, true)?;
            let (op, ty) = self.logic(V::Pandn, ty);
            self.vop(Shape::V3, op, ty, d, m, x);
            return Ok(());
        }
        let (a, b) = (self.reg(e)?, self.reg(t)?);
        self.blend(ty, d, a, b, m);
        Ok(())
    }
    /// d = mask ? b : a
    fn blend(&mut self, ty: Ty, d: R, a: R, b: R, m: R) {
        if self.feat.has(Feat::SSE41) {
            let op = match ty.scalar() {
                Ty::F32 => V::Blendvps,
                Ty::F64 => V::Blendvpd,
                _ if ty.bits() > 128 && !self.feat.has(Feat::AVX2) => V::Blendvps,
                _ => V::Pblendvb,
            };
            let mut i = MInst::new(O::v(Shape::Blend, op), Size::Q).d(d).a(a).b(b);
            i.idx = m;
            if !self.m.vex {
                self.emit(MInst::copy(R::phys(16), m));
                i.idx = R::phys(16);
            }
            let i = self.with_y(i, ty);
            self.emit(i);
            return;
        }
        let (x, y) = (self.temp(ty), self.temp(ty));
        self.vop(Shape::V3, V::Pand, ty, x, b, m);
        self.vop(Shape::V3, V::Pandn, ty, y, m, a);
        self.vop(Shape::V3, V::Por, ty, d, x, y);
    }

    /// The bits of a mask in an integer register.
    pub(super) fn movmsk(&mut self, v: Val, d: R, to: Ty) -> Res {
        let ty = match self.mask_type(v) {
            Some(t) => t,
            None => {
                // A constant.
                let b = self.const_bytes(v).ok_or("x64: bits of a mask of unknown width")?;
                let mut w = [0; 8];
                w[..b.len()].copy_from_slice(&b);
                self.emit(MInst::movi(d, u64::from_le_bytes(w)));
                return Ok(());
            }
        };
        // Lanes compared with zero for their sign: the lanes themselves have it.
        let i = *self.f.inst(v);
        let mut inv = false;
        let r = if i.op == Op::ICmp && i.ipred() == IPred::Slt && self.splat_const(i.vb()) == Some(0) && ty.scalar().bits() != 16 {
            self.reg(i.va())?
        } else {
            let (r, n) = self.mask_either(v, ty)?;
            inv = n;
            r
        };
        let t = if inv { self.gpr(Size::D) } else { d };
        self.mask_bits(ty, r, t);
        if inv {
            let n = ty.lanes();
            if n == 32 {
                self.emit(MInst::new(O::NOT, Size::D).d(d).a(t));
            } else {
                self.emit(MInst::new(O::XOR, Size::D).d(d).a(t).i(((1u64 << n) - 1) as i32));
            }
        }
        let _ = to;
        Ok(())
    }
    fn mask_bits(&mut self, ty: Ty, r: R, d: R) {
        let y = ty.bits() > 128;
        match ty.scalar().bits() {
            32 | 64 => {
                let op = if ty.scalar().bits() == 32 { V::Movmskps } else { V::Movmskpd };
                self.vop(Shape::V2, op, ty, d, R::NONE, r);
            }
            8 => self.vop(Shape::V2, V::Pmovmskb, ty, d, R::NONE, r),
            _ => {
                let p = self.xmm();
                if y {
                    let h = self.xmm();
                    self.vop_imm(Shape::StoreI, V::Vextracti128, ty, h, r, R::NONE, 1);
                    self.v3(V::Packsswb, p, r, h);
                } else {
                    let z = self.vzero(vt(2, Ty::I64));
                    self.v3(V::Packsswb, p, r, z);
                }
                self.v2(V::Pmovmskb, d, p);
            }
        }
    }
    /// Reductions of a mask, as flags.
    pub(super) fn vec_flags(&mut self, v: Val) -> Res<Option<Cond>> {
        let i = *self.f.inst(v);
        let k = Intrinsic::from(i.sub);
        if !matches!(k, Intrinsic::ReduceOr | Intrinsic::ReduceAnd) || i.ty != Ty::I1 {
            return Ok(None);
        }
        let x = self.f.args(v)[0];
        let ty = self.mask_type(x).ok_or("x64: reduction of a mask of unknown width")?;
        let (r, inv) = self.mask_either(x, ty)?;
        let d = self.gpr(Size::D);
        // Every byte counts the same here: no packing for 16-bit lanes.
        let ty = if ty.scalar().bits() == 16 { vt(ty.lanes() * 2, Ty::I8) } else { ty };
        self.mask_bits(ty, r, d);
        let n = ty.lanes();
        let all = if n == 32 { -1 } else { ((1u64 << n) - 1) as i32 };
        // any(x), all(x), and with an inverted mask: any(!m) = !all(m), all(!m) = !any(m).
        let any = (k == Intrinsic::ReduceOr) != inv;
        if any {
            self.emit(MInst::new(O::TEST, Size::D).a(d).b(d));
        } else {
            self.emit(MInst::new(O::CMP, Size::D).a(d).i(all));
        }
        let c = if any { Cc::Ne } else { Cc::E };
        Ok(Some(Cond::Cc(if inv { c.inverse() } else { c })))
    }

    // ---- lanes ----

    pub(super) fn extract_elt(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let x = self.origin(i.va());
        let ty = self.f.ty(i.va());
        let mut n = self.f.as_iconst(i.vb()).ok_or("x64: extraction of a variable lane")? as u32;
        let d = self.vreg_of(v);
        let bits = ty.scalar().bits();
        if self.is_mask(ty) {
            return Err("x64: lane of a mask".into());
        }
        // Straight from the memory it was loaded from.
        if self.f.op(x) == Op::Load
            && self.s.uses[x.ix()] == 1
            && let Some(m) = self.foldable_load(i.va(), ty.store_bytes())
        {
            let m = m.offset((n * bits / 8) as i32);
            if class_of(i.ty).0 {
                let l = self.load_op(i.ty, true);
                self.emit(l.d(d).mem(m));
            } else {
                self.emit(if bits < 32 { MInst::new(O::MOVZX, exact(i.ty)) } else { MInst::new(O::LD, exact(i.ty)) }.d(d).mem(m));
            }
            return Ok(());
        }
        let mut a = self.reg(x)?;
        let half = 128 / bits;
        if n >= half {
            let t = self.xmm();
            self.vop_imm(Shape::StoreI, if self.feat.has(Feat::AVX2) && !ty.scalar().is_float() { V::Vextracti128 } else { V::Vextractf128 }, ty, t, a, R::NONE, 1);
            a = t;
            n -= half;
        }
        self.lane_out(d, a, n, i.ty);
        Ok(())
    }
    /// d = lane `n` of a 128-bit register.
    pub(super) fn lane_out(&mut self, d: R, a: R, n: u32, e: Ty) {
        let v4 = vt(4, Ty::I32);
        let sse41 = self.feat.has(Feat::SSE41);
        if class_of(e).0 {
            if n == 0 {
                self.emit(MInst::copy(d, a));
            } else if e == Ty::F64 {
                self.v3(V::Unpckhpd, d, a, a);
            } else if n == 1 && self.feat.has(Feat::SSE3) {
                self.v2(V::Movshdup, d, a);
            } else if n == 2 {
                self.v3(V::Unpckhpd, d, a, a);
            } else {
                self.vop_imm(Shape::V3I, V::Shufps, v4, d, a, a, (n * 0x55) as i32);
            }
            return;
        }
        match e.bits() {
            64 | 32 => {
                let q = e.bits() == 64;
                let (mov, ext) = if q { (V::MovqG, V::Pextrq) } else { (V::Movd, V::Pextrd) };
                if n == 0 {
                    self.vop(Shape::Store, mov, v4, d, a, R::NONE);
                } else if sse41 {
                    self.vop_imm(Shape::StoreI, ext, v4, d, a, R::NONE, n as i32);
                } else {
                    let t = self.xmm();
                    let imm = if q { 0xee } else { n * 0x55 };
                    self.vop_imm(Shape::V2I, V::Pshufd, v4, t, R::NONE, a, imm as i32);
                    self.vop(Shape::Store, mov, v4, d, t, R::NONE);
                }
            }
            16 => self.vop_imm(Shape::V2I, V::Pextrw2, v4, d, R::NONE, a, n as i32),
            _ if sse41 => self.vop_imm(Shape::StoreI, V::Pextrb, v4, d, a, R::NONE, n as i32),
            _ => {
                let t = self.gpr(Size::D);
                self.vop_imm(Shape::V2I, V::Pextrw2, v4, t, R::NONE, a, n as i32 / 2);
                if n % 2 == 0 {
                    self.emit(MInst::new(O::MOVZX, Size::B).d(d).b(t));
                } else {
                    self.emit(MInst::new(O::SHR, Size::D).d(d).a(t).i(8));
                }
            }
        }
    }
    /// Store of one lane.
    pub(super) fn store_lane(&mut self, x: Val, p: Val) -> Res<bool> {
        let o = self.origin(x);
        let i = *self.f.inst(o);
        if i.op != Op::ExtractElt || !self.single_chain(x) || self.f.ty(x) != Ty::F64 {
            return Ok(false);
        }
        if self.f.as_iconst(i.vb()) != Some(1) || self.f.ty(i.va()).bits() != 128 {
            return Ok(false);
        }
        let r = self.reg(i.va())?;
        let a = self.addr(p)?;
        self.emit(MInst::new(O::v(Shape::Store, V::Movhps), Size::Q).a(r).mem(a));
        Ok(true)
    }

    pub(super) fn insert_elt(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = i.ty;
        let e = ty.scalar();
        let d = self.vreg_of(v);
        if self.build_vector(v, d)? {
            return Ok(());
        }
        let n = self.f.as_iconst(i.vc()).ok_or("x64: insertion in a variable lane")? as u32;
        let half = 128 / e.bits();
        let undef = matches!(self.f.op(i.va()), Op::Undef | Op::Poison);
        if ty.bits() <= 128 {
            if undef && n == 0 {
                return self.scalar_to_vector(i.vb(), d);
            }
            let a = self.reg(i.va())?;
            return self.lane_in(d, a, i.vb(), n, e);
        }
        let v128 = vt(half, e);
        if undef && n == 0 {
            return self.scalar_to_vector(i.vb(), d);
        }
        let a = self.reg(i.va())?;
        let (ins, blend, ext) = if e.is_float() || !self.feat.has(Feat::AVX2) {
            (V::Vinsertf128, V::Blendps, V::Vextractf128)
        } else {
            (V::Vinserti128, V::Vpblendd, V::Vextracti128)
        };
        if n < half {
            // The low half changes, the high one comes back with a blend.
            let (l, t) = (self.new_reg(v128), self.temp(ty));
            self.emit(MInst::copy(l, a));
            let t128 = self.new_reg(v128);
            self.lane_in(t128, l, i.vb(), n, e)?;
            self.emit(MInst::copy(t, t128));
            self.vop_imm(Shape::V3I, blend, ty, d, a, t, 0x0f);
        } else {
            let (h, t) = (self.new_reg(v128), self.new_reg(v128));
            self.vop_imm(Shape::StoreI, ext, ty, h, a, R::NONE, 1);
            self.lane_in(t, h, i.vb(), n - half, e)?;
            self.vop_imm(Shape::V3I, ins, ty, d, a, t, 1);
        }
        Ok(())
    }
    /// d = x in lane 0, anything above.
    fn scalar_to_vector(&mut self, x: Val, d: R) -> Res {
        let e = self.f.ty(x);
        if class_of(e).0 {
            let r = self.reg(x)?;
            self.emit(MInst::copy(d, r));
            return Ok(());
        }
        let q = e.bits() == 64;
        let op = if q { V::MovqG } else { V::Movd };
        if e.bits() >= 32
            && let Some(m) = self.foldable_load(x, e.bits() / 8)
        {
            self.v2(if q { V::Movsd } else { V::Movss }, d, m);
            return Ok(());
        }
        let r = self.reg(x)?;
        self.v2(op, d, r);
        Ok(())
    }
    /// d = a with lane `n` replaced.
    fn lane_in(&mut self, d: R, a: R, x: Val, n: u32, e: Ty) -> Res {
        let v4 = vt(4, Ty::I32);
        let sse41 = self.feat.has(Feat::SSE41);
        match (e.is_float(), e.bits()) {
            (true, 64) => {
                if let Some(m) = self.foldable_load(x, 8) {
                    self.v3(if n == 0 { V::Movlpd } else { V::Movhpd }, d, a, m);
                    return Ok(());
                }
                let x = self.reg(x)?;
                self.v3(if n == 0 { V::Movsd } else { V::Unpcklpd }, d, a, x);
            }
            (true, 32) => {
                if sse41 {
                    if let Some(m) = self.foldable_load(x, 4) {
                        self.vop_imm(Shape::V3I, V::Insertps, v4, d, a, m, (n << 4) as i32);
                        return Ok(());
                    }
                    let x = self.reg(x)?;
                    if n == 0 {
                        self.vop_imm(Shape::V3I, V::Blendps, v4, d, a, x, 1);
                    } else {
                        self.vop_imm(Shape::V3I, V::Insertps, v4, d, a, x, (n << 4) as i32);
                    }
                    return Ok(());
                }
                let x = self.reg(x)?;
                if n == 0 {
                    self.v3(V::Movss, d, a, x);
                    return Ok(());
                }
                // x next to the lane that shares its half, then both halves.
                let t = self.xmm();
                if n == 1 {
                    // [x, x, a0, a0] then lanes 2, 0 | a2, a3
                    self.vop_imm(Shape::V3I, V::Shufps, v4, t, x, a, 0x00);
                    self.vop_imm(Shape::V3I, V::Shufps, v4, d, t, a, 0b11_10_00_10);
                } else {
                    // The other lane of the high half with x.
                    let other = if n == 2 { 3 } else { 2 };
                    self.vop_imm(Shape::V3I, V::Shufps, v4, t, x, a, (other * 0x50) as i32);
                    let hi = if n == 2 { 0b10_00_01_00 } else { 0b00_10_01_00 };
                    self.vop_imm(Shape::V3I, V::Shufps, v4, d, a, t, hi);
                }
            }
            (_, 64) => {
                if sse41 && self.feat.has(Feat::SSE41) {
                    let x = self.src_reg_or_mem(x, Size::Q)?;
                    self.vop_imm(Shape::V3I, V::Pinsrq, v4, d, a, x, n as i32);
                    return Ok(());
                }
                let r = self.reg(x)?;
                let t = self.xmm();
                self.v2(V::MovqG, t, r);
                self.v3(if n == 0 { V::Movsd } else { V::Punpcklqdq }, d, a, t);
            }
            (_, 32) => {
                if sse41 {
                    let x = self.src_reg_or_mem(x, Size::D)?;
                    self.vop_imm(Shape::V3I, V::Pinsrd, v4, d, a, x, n as i32);
                    return Ok(());
                }
                // Two halves of 16 bits.
                let r = self.reg(x)?;
                let (h, t) = (self.gpr(Size::D), self.xmm());
                self.vop_imm(Shape::V3I, V::Pinsrw, v4, t, a, r, 2 * n as i32);
                self.emit(MInst::new(O::SHR, Size::D).d(h).a(r).i(16));
                self.vop_imm(Shape::V3I, V::Pinsrw, v4, d, t, h, 2 * n as i32 + 1);
            }
            (_, 16) => {
                let x = self.src_reg_or_mem(x, Size::W)?;
                self.vop_imm(Shape::V3I, V::Pinsrw, v4, d, a, x, n as i32);
            }
            _ => {
                if sse41 {
                    let x = self.src_reg_or_mem(x, Size::B)?;
                    self.vop_imm(Shape::V3I, V::Pinsrb, v4, d, a, x, n as i32);
                    return Ok(());
                }
                // Merged in its 16-bit lane.
                let x = self.zero_extended(x)?;
                let (w, k, m) = (self.gpr(Size::D), self.gpr(Size::D), self.gpr(Size::D));
                self.vop_imm(Shape::V2I, V::Pextrw2, v4, w, R::NONE, a, n as i32 / 2);
                self.emit(MInst::new(O::AND, Size::D).d(k).a(w).i(if n % 2 == 0 { 0xff00 } else { 0xff }));
                let mut y = x;
                if n % 2 == 1 {
                    y = self.gpr(Size::D);
                    self.emit(MInst::new(O::SHL, Size::D).d(y).a(x).i(8));
                }
                self.emit(MInst::new(O::OR, Size::D).d(m).a(k).b(y));
                self.vop_imm(Shape::V3I, V::Pinsrw, v4, d, a, m, n as i32 / 2);
            }
        }
        Ok(())
    }
    /// A chain of insertions that fills a vector: pairs, then pairs of pairs, rather than one after the other.
    fn build_vector(&mut self, v: Val, d: R) -> Res<bool> {
        let ty = self.f.ty(v);
        let e = ty.scalar();
        let n = ty.lanes() as usize;
        if e.bits() < 8 || ty.bits() < 128 {
            return Ok(false);
        }
        let mut lanes = vec![Val::NONE; n];
        let mut x = v;
        loop {
            let i = self.f.inst(x);
            if i.op != Op::InsertElt || x != v && (!self.single(x) || self.s.vmap[x.ix()].is_some() || self.f.block_of(x) != self.blk) {
                break;
            }
            let Some(k) = self.f.as_iconst(i.vc()) else { return Ok(false) };
            if lanes[k as usize].is_none() {
                lanes[k as usize] = i.vb();
            }
            x = i.va();
        }
        let filled = lanes.iter().filter(|l| l.is_some()).count();
        // The same one everywhere (`_mm_set1_epi8`): put there once, then in all the lanes.
        if filled == n && n > 2 && lanes.iter().all(|&l| l == lanes[0]) && !self.f.op(lanes[0]).is_const() {
            let v128 = vt(128 / e.bits(), e);
            let t = self.new_reg(v128);
            self.scalar_to_vector(lanes[0], t)?;
            return self.splat_first(ty, d, t).map(|_| true);
        }
        if e.bits() < 32 {
            return Ok(false);
        }
        if filled < n.min(3) || filled < n && !matches!(self.f.op(x), Op::Undef | Op::Poison) || filled < n - 1 {
            return Ok(false);
        }
        let quarter = |this: &mut Self, l: &[Val]| -> Res<R> {
            let v128 = vt(128 / e.bits(), e);
            let r = this.new_reg(v128);
            let one = |this: &mut Self, x: Val| -> Res<R> {
                let t = this.new_reg(v128);
                if x.is_none() {
                    this.emit(MInst::new(O::UNDEF, Size::D).d(t));
                } else {
                    this.scalar_to_vector(x, t)?;
                }
                Ok(t)
            };
            let (lo32, lo64) = if e.is_float() { (V::Unpcklps, V::Movlhps) } else { (V::Punpckldq, V::Punpcklqdq) };
            if e.bits() == 64 {
                let (a, b) = (one(this, l[0])?, one(this, l[1])?);
                this.v3(if e.is_float() { V::Unpcklpd } else { lo64 }, r, a, b);
            } else {
                let (a, b) = (one(this, l[0])?, one(this, l[1])?);
                let t = this.new_reg(v128);
                this.v3(lo32, t, a, b);
                let (a, b) = (one(this, l[2])?, one(this, l[3])?);
                let u = this.new_reg(v128);
                this.v3(lo32, u, a, b);
                this.v3(lo64, r, t, u);
            }
            Ok(r)
        };
        if ty.bits() == 128 {
            let r = quarter(self, &lanes)?;
            self.emit(MInst::copy(d, r));
        } else {
            let (a, b) = (quarter(self, &lanes[..n / 2])?, quarter(self, &lanes[n / 2..])?);
            let t = self.temp(ty);
            self.emit(MInst::copy(t, a));
            self.vop_imm(Shape::V3I, if self.feat.has(Feat::AVX2) && !e.is_float() { V::Vinserti128 } else { V::Vinsertf128 }, ty, d, t, b, 1);
        }
        Ok(true)
    }

    // ---- conversions ----

    pub(super) fn vec_extend(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let from = self.f.ty(i.va());
        if self.is_mask(from) {
            let m = self.mask_reg(i.va(), i.ty)?;
            if i.op == Op::SExt {
                self.emit(MInst::copy(d, m));
            } else {
                // One per lane.
                match i.ty.scalar().bits() {
                    16 => self.vop_imm(Shape::ShiftI, V::PsrlwI, i.ty, d, m, R::NONE, 15),
                    32 => self.vop_imm(Shape::ShiftI, V::PsrldI, i.ty, d, m, R::NONE, 31),
                    64 => self.vop_imm(Shape::ShiftI, V::PsrlqI, i.ty, d, m, R::NONE, 63),
                    _ => {
                        let c = self.mask_const(i.ty, 1)?;
                        self.vop(Shape::V3, V::Pand, i.ty, d, m, c);
                    }
                }
            }
            return Ok(());
        }
        let (a, b) = (from.scalar().bits(), i.ty.scalar().bits());
        let k = match (a, b) {
            (8, 16) => 0,
            (8, 32) => 1,
            (8, 64) => 2,
            (16, 32) => 3,
            (16, 64) => 4,
            (32, 64) => 5,
            _ => return Err(format!("x64: extension from {from:?} to {:?}", i.ty)),
        };
        let op = if i.op == Op::SExt {
            [V::Pmovsxbw, V::Pmovsxbd, V::Pmovsxbq, V::Pmovsxwd, V::Pmovsxwq, V::Pmovsxdq][k]
        } else {
            [V::Pmovzxbw, V::Pmovzxbd, V::Pmovzxbq, V::Pmovzxwd, V::Pmovzxwq, V::Pmovzxdq][k]
        };
        // It reads exactly as many bytes as the lanes it extends.
        let s = match self.foldable_load(i.va(), op.mem_bytes(i.ty.bits() > 128)) {
            Some(m) => Src::M(m),
            None => Src::R(self.reg(i.va())?),
        };
        self.vop(Shape::V2, op, i.ty, d, R::NONE, s);
        Ok(())
    }

    pub(super) fn vec_convert(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.f.ty(i.va());
        let d = self.vreg_of(v);
        let n = i.ty.lanes();
        let err = || Err(format!("x64: {:?} from {from:?} to {:?}", i.op, i.ty));
        let (op, big) = match (i.op, from.scalar(), i.ty.scalar()) {
            (Op::SiToFp, Ty::I32, Ty::F32) => (V::Cvtdq2ps, n > 4),
            (Op::SiToFp, Ty::I32, Ty::F64) => (V::Cvtdq2pd, n > 2),
            (Op::FpToSi, Ty::F32, Ty::I32) => (V::Cvttps2dq, n > 4),
            (Op::FpToSi, Ty::F64, Ty::I32) => (V::Cvttpd2dq, n > 2),
            (Op::FpExt, Ty::F32, Ty::F64) => (V::Cvtps2pd, n > 2),
            (Op::FpTrunc, Ty::F64, Ty::F32) => (V::Cvtpd2ps, n > 2),
            (Op::FpExt, Ty::F16, Ty::F32) => (V::Vcvtph2ps, n > 4),
            (Op::FpTrunc, Ty::F32, Ty::F16) => {
                let a = self.reg(i.va())?;
                self.vop_imm(Shape::StoreI, V::Vcvtps2ph, from, d, a, R::NONE, 4);
                return Ok(());
            }
            (Op::UiToFp, Ty::I32, _) if i.flags.has(Fl::NNEG) => (if i.ty.scalar() == Ty::F32 { V::Cvtdq2ps } else { V::Cvtdq2pd }, n > if i.ty.scalar() == Ty::F32 { 4 } else { 2 }),
            _ => return err(),
        };
        let s = match self.foldable_load(i.va(), op.mem_bytes(big)) {
            Some(m) if op.unaligned_ok(self.m.vex) => Src::M(m),
            _ => Src::R(self.reg(i.va())?),
        };
        let mut x = MInst::new(O::v(Shape::V2, op), Size::Q).d(d).src(s);
        if big {
            x = x.fl(MFl::Y);
            self.m.ymm = true;
        }
        self.emit(x);
        Ok(())
    }

    /// Loads and stores of 1, 2 (or another odd number of) bytes from a vector register.
    pub(super) fn odd_vector_load(&mut self, d: R, a: Addr, bytes: u32) -> Res {
        if bytes > 2 {
            return Err(format!("x64: vector load of {bytes} bytes"));
        }
        let r = self.gpr(Size::D);
        self.emit(MInst::new(O::MOVZX, if bytes == 1 { Size::B } else { Size::W }).d(r).mem(a));
        self.v2(V::Movd, d, r);
        Ok(())
    }
    pub(super) fn odd_vector_store(&mut self, r: R, a: Addr, bytes: u32) -> Res {
        if bytes > 2 {
            return Err(format!("x64: vector store of {bytes} bytes"));
        }
        let g = self.gpr(Size::D);
        self.vop(Shape::Store, V::Movd, vt(4, Ty::I32), g, r, R::NONE);
        self.emit(MInst::new(O::ST, if bytes == 1 { Size::B } else { Size::W }).a(g).mem(a));
        Ok(())
    }

    // ---- intrinsics ----

    pub(super) fn vec_intrinsic(&mut self, v: Val, k: Intrinsic) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let args = self.f.args(v);
        let ty = i.ty;
        let has_result = !ty.is_void();
        // (What stands before a barrier is there for its exceptions.)
        if has_result && self.s.vmap[v.ix()].is_none() && k != FpBarrier {
            return Ok(());
        }
        let d = if has_result { self.vreg_of(v) } else { R::NONE };
        let ps = ty.scalar() == Ty::F32;
        let y = ty.bits() > 128;
        let at = self.f.ty(args[0]);
        // d = a op b
        let two = |this: &mut Self, op: V| -> Res {
            let (a, b) = (this.reg(args[0])?, this.float_src(args[1], true)?);
            this.vop(Shape::V3, op, at, d, a, b);
            Ok(())
        };
        let lane = |v: [V; 4]| by_lane(ty, v);
        match k {
            Assume | LifetimeStart | LifetimeEnd | NoAliasScope => {}
            Fabs => {
                let a = self.reg(args[0])?;
                let m = self.mask_const(ty, (1 << (ty.scalar().bits() - 1)) - 1)?;
                self.vop(Shape::V3, V::Andps, ty, d, a, m);
            }
            Copysign => {
                let (a, b) = (self.reg(args[0])?, self.reg(args[1])?);
                let (t, u) = (self.temp(ty), self.temp(ty));
                let bit = 1u64 << (ty.scalar().bits() - 1);
                let m = self.mask_const(ty, bit - 1)?;
                self.vop(Shape::V3, V::Andps, ty, t, a, m);
                let m = self.mask_const(ty, bit)?;
                self.vop(Shape::V3, V::Andps, ty, u, b, m);
                self.vop(Shape::V3, V::Orps, ty, d, t, u);
            }
            Sqrt => {
                let a = self.float_src(args[0], true)?;
                self.vop(Shape::V2, if ps { V::Sqrtps } else { V::Sqrtpd }, ty, d, R::NONE, a);
            }
            Fma | FMulAdd if self.feat.has(Feat::FMA) => self.fma(ty, d, args[0], args[1], args[2], false, false)?,
            Floor | Ceil | TruncF | Rint | NearbyInt | RoundEven if self.feat.has(Feat::SSE41) || i.flags.has(Fl::EXACT) => {
                let a = self.float_src(args[0], true)?;
                self.vop_imm(Shape::V2I, if ps { V::Roundps } else { V::Roundpd }, ty, d, R::NONE, a, rounding(k));
            }
            Abs => {
                let op = lane([V::Pabsb, V::Pabsw, V::Pabsd, V::Pabsd]);
                if ty.scalar().bits() == 64 || !op.exists(self.feat, y) {
                    return Err(format!("x64: abs of {ty:?}"));
                }
                let a = self.float_src(args[0], true)?;
                self.vop(Shape::V2, op, ty, d, R::NONE, a);
            }
            SMin | SMax | UMin | UMax => {
                let op = match k {
                    SMin => lane([V::Pminsb, V::Pminsw, V::Pminsd, V::Pminsd]),
                    SMax => lane([V::Pmaxsb, V::Pmaxsw, V::Pmaxsd, V::Pmaxsd]),
                    UMin => lane([V::Pminub, V::Pminuw, V::Pminud, V::Pminud]),
                    _ => lane([V::Pmaxub, V::Pmaxuw, V::Pmaxud, V::Pmaxud]),
                };
                if ty.scalar().bits() == 64 || !op.exists(self.feat, y) {
                    return Err(format!("x64: {} of {ty:?}", k.name()));
                }
                two(self, op)?;
            }
            SAddSat | UAddSat | SSubSat | USubSat if ty.scalar().bits() <= 16 => {
                let b = (ty.scalar().bits() == 8) as usize;
                two(self, match k {
                    SAddSat => [V::Paddsw, V::Paddsb][b],
                    UAddSat => [V::Paddusw, V::Paddusb][b],
                    SSubSat => [V::Psubsw, V::Psubsb][b],
                    _ => [V::Psubusw, V::Psubusb][b],
                })?;
            }
            ReduceAnd | ReduceOr if ty == Ty::I1 => {
                let zero = self.gpr(Size::D);
                let n = self.s.seq.len();
                let c = self.vec_flags(v)?.ok_or("x64: reduction")?;
                self.s.seq.insert(n, MInst::movi(zero, 0));
                self.set_from(c, d, zero);
            }
            MaskedLoad => {
                // (pointer, mask, value if off)
                let mt = ty;
                let m = self.mask_reg(args[1], mt)?;
                let a = self.addr(args[0])?;
                let op = self.masked_op(ty)?;
                let zero = self.const_bytes(args[2]).is_some_and(|b| b.iter().all(|&x| x == 0));
                let undef = matches!(self.f.op(args[2]), Op::Undef | Op::Poison);
                let r = if zero || undef { d } else { self.temp(ty) };
                let i = MInst::new(O::v(Shape::V3, op), Size::Q).d(r).a(m).mem(a);
                let i = self.with_y(i, ty);
                self.emit(i);
                if r != d {
                    let o = self.reg(args[2])?;
                    self.blend(ty, d, o, r, m);
                }
            }
            MaskedStore => {
                // (value, pointer, mask)
                let m = self.mask_reg(args[2], at)?;
                let x = self.reg(args[0])?;
                let a = self.addr(args[1])?;
                let op = self.masked_op(at)?;
                let i = MInst::new(O::v(Shape::MaskStore, op), Size::Q).a(x).b(m).mem(a);
                let i = self.with_y(i, at);
                self.emit(i);
            }
            MaskedGather => self.gather(v, d)?,
            X86Pmovmskb128 | X86Pmovmskb256 | X86Movmskps | X86Movmskps256 | X86Movmskpd | X86Movmskpd256 => {
                let a = self.reg(args[0])?;
                let op = match k {
                    X86Pmovmskb128 | X86Pmovmskb256 => V::Pmovmskb,
                    X86Movmskps | X86Movmskps256 => V::Movmskps,
                    _ => V::Movmskpd,
                };
                self.vop(Shape::V2, op, at, d, R::NONE, a);
            }
            X86Pshufb128 | X86Pshufb256 => two(self, V::Pshufb)?,
            X86Psadbw128 | X86Psadbw256 => two(self, V::Psadbw)?,
            X86Pmaddwd128 | X86Pmaddwd256 => two(self, V::Pmaddwd)?,
            X86Pmaddubsw128 | X86Pmaddubsw256 => two(self, V::Pmaddubsw)?,
            X86Pmulhw128 | X86Pmulhw256 => two(self, V::Pmulhw)?,
            X86Pmulhuw128 | X86Pmulhuw256 => two(self, V::Pmulhuw)?,
            X86Packsswb128 | X86Packsswb256 => two(self, V::Packsswb)?,
            X86Packssdw128 | X86Packssdw256 => two(self, V::Packssdw)?,
            X86Packuswb128 | X86Packuswb256 => two(self, V::Packuswb)?,
            X86Packusdw128 | X86Packusdw256 => two(self, V::Packusdw)?,
            X86Pmuludq128 | X86Pmuludq256 => two(self, V::Pmuludq)?,
            X86Pmuldq128 | X86Pmuldq256 => two(self, V::Pmuldq)?,
            X86Aesenc => two(self, V::Aesenc)?,
            X86Aesenclast => two(self, V::Aesenclast)?,
            X86Aesdec => two(self, V::Aesdec)?,
            X86Aesdeclast => two(self, V::Aesdeclast)?,
            X86Sha1nexte => two(self, V::Sha1nexte)?,
            X86Sha1msg1 => two(self, V::Sha1msg1)?,
            X86Sha1msg2 => two(self, V::Sha1msg2)?,
            X86Sha256msg1 => two(self, V::Sha256msg1)?,
            X86Sha256msg2 => two(self, V::Sha256msg2)?,
            X86Minss | X86Minsd | X86Maxss | X86Maxsd | X86Minps | X86Maxps | X86Minpd | X86Maxpd => {
                let (a, b) = (self.reg(args[0])?, self.reg(args[1])?);
                let op = match k {
                    X86Minss => V::Minss,
                    X86Minsd => V::Minsd,
                    X86Maxss => V::Maxss,
                    X86Maxsd => V::Maxsd,
                    X86Minps => V::Minps,
                    X86Maxps => V::Maxps,
                    X86Minpd => V::Minpd,
                    _ => V::Maxpd,
                };
                self.v3(op, d, a, b);
            }
            X86Pslliw | X86Psllid | X86Pslliq | X86Psrliw | X86Psrlid | X86Psrliq | X86Psraiw | X86Psraid => {
                let a = self.reg(args[0])?;
                let (imm, reg) = match k {
                    X86Pslliw => (V::PsllwI, V::Psllw),
                    X86Psllid => (V::PslldI, V::Pslld),
                    X86Pslliq => (V::PsllqI, V::Psllq),
                    X86Psrliw => (V::PsrlwI, V::Psrlw),
                    X86Psrlid => (V::PsrldI, V::Psrld),
                    X86Psrliq => (V::PsrlqI, V::Psrlq),
                    X86Psraiw => (V::PsrawI, V::Psraw),
                    _ => (V::PsradI, V::Psrad),
                };
                if let Some(n) = self.f.as_iconst(args[1]) {
                    self.vop_imm(Shape::ShiftI, imm, ty, d, a, R::NONE, n.min(255) as i32);
                } else {
                    let (n, c) = (self.zero_extended_count(args[1])?, self.xmm());
                    self.v2(V::Movd, c, n);
                    self.vop(Shape::V3, reg, ty, d, a, c);
                }
            }
            X86Cvtps2dq | X86Cvttps2dq => {
                let a = self.float_src(args[0], true)?;
                self.vop(Shape::V2, if k == X86Cvtps2dq { V::Cvtps2dq } else { V::Cvttps2dq }, ty, d, R::NONE, a);
            }
            X86Cvtsd2si | X86Cvtsd2si64 | X86Cvtss2si | X86Cvtss2si64 | X86Cvttsd2si | X86Cvttsd2si64 | X86Cvttss2si | X86Cvttss2si64 => {
                let a = self.reg(args[0])?;
                self.v2(
                    match k {
                        X86Cvtsd2si => V::Cvtsd2si,
                        X86Cvtsd2si64 => V::Cvtsd2siQ,
                        X86Cvtss2si => V::Cvtss2si,
                        X86Cvtss2si64 => V::Cvtss2siQ,
                        X86Cvttsd2si => V::Cvttsd2si,
                        X86Cvttsd2si64 => V::Cvttsd2siQ,
                        X86Cvttss2si => V::Cvttss2si,
                        _ => V::Cvttss2siQ,
                    },
                    d,
                    a,
                );
            }
            X86Phminposuw => {
                let a = self.float_src(args[0], true)?;
                self.vop(Shape::V2, V::Phminposuw, ty, d, R::NONE, a);
            }
            X86Cvtps2ph128 | X86Cvtps2ph256 => {
                let imm = self.f.as_iconst(args[1]).ok_or("x64: immediate operand that is not constant")? as i32;
                let a = self.reg(args[0])?;
                self.vop_imm(Shape::StoreI, V::Vcvtps2ph, at, d, a, R::NONE, imm);
            }
            X86Cmpss | X86Cmpsd | X86Cmpps | X86Cmppd | X86Pclmulqdq | X86Mpsadbw128 | X86Mpsadbw256 | X86Sha1rnds4 => {
                let imm = self.f.as_iconst(args[2]).ok_or("x64: immediate operand that is not constant")? as i32;
                let (a, b) = (self.reg(args[0])?, if matches!(k, X86Cmpss | X86Cmpsd) { Src::R(self.reg(args[1])?) } else { self.float_src(args[1], true)? });
                let op = match k {
                    X86Cmpss => V::Cmpss,
                    X86Cmpsd => V::Cmpsd,
                    X86Cmpps => V::Cmpps,
                    X86Cmppd => V::Cmppd,
                    X86Mpsadbw128 | X86Mpsadbw256 => V::Mpsadbw,
                    X86Sha1rnds4 => V::Sha1rnds4,
                    _ => V::Pclmulqdq,
                };
                self.vop_imm(Shape::V3I, op, ty, d, a, b, imm);
            }
            X86Rcpps | X86Rsqrtps => {
                let a = self.float_src(args[0], true)?;
                self.vop(Shape::V2, if k == X86Rcpps { V::Rcpps } else { V::Rsqrtps }, ty, d, R::NONE, a);
            }
            X86Rcpss | X86Rsqrtss => {
                let a = self.reg(args[0])?;
                self.v3(if k == X86Rcpss { V::Rcpss } else { V::Rsqrtss }, d, a, a);
            }
            X86Aesimc => {
                let a = self.reg(args[0])?;
                self.v2(V::Aesimc, d, a);
            }
            X86Aeskeygen => {
                let imm = self.f.as_iconst(args[1]).ok_or("x64: immediate operand that is not constant")? as i32;
                let a = self.reg(args[0])?;
                self.vop_imm(Shape::V2I, V::Aeskeygenassist, ty, d, R::NONE, a, imm);
            }
            X86Vpermd | X86Vpermps => {
                // (vector, indices): the indices are the first operand of the instruction.
                let (a, x) = (self.reg(args[1])?, self.float_src(args[0], true)?);
                self.vop(Shape::V3, if k == X86Vpermd { V::Vpermd } else { V::Vpermps }, ty, d, a, x);
            }
            Expect | Canonicalize | FpBarrier => {
                let a = self.reg(args[0])?;
                self.emit(MInst::copy(d, a));
            }
            _ => return Err(format!("x64: {} on {ty:?}", k.name())),
        }
        Ok(())
    }
    fn masked_op(&self, ty: Ty) -> Res<V> {
        if !self.feat.has(Feat::AVX) {
            return Err("x64: masked memory access without AVX".into());
        }
        let avx2 = self.feat.has(Feat::AVX2);
        Ok(match (ty.scalar(), ty.scalar().bits()) {
            (Ty::F32, _) => V::Vmaskmovps,
            (Ty::F64, _) => V::Vmaskmovpd,
            (_, 32) => if avx2 { V::Vpmaskmovd } else { V::Vmaskmovps },
            (_, 64) => if avx2 { V::Vpmaskmovq } else { V::Vmaskmovpd },
            _ => return Err(format!("x64: masked access of {ty:?}")),
        })
    }
    /// (vector of pointers, mask, value if off)
    fn gather(&mut self, v: Val, d: R) -> Res {
        let i = *self.f.inst(v);
        let args = self.f.args(v);
        let ty = i.ty;
        let ptrs = self.f.ty(args[0]);
        let (e, q) = (ty.scalar(), ty.scalar().bits() == 64);
        let op = match (e.is_float(), q) {
            (false, false) => V::Vpgatherqd,
            (false, true) => V::Vpgatherqq,
            (true, false) => V::Vgatherqps,
            (true, true) => V::Vgatherqpd,
        };
        let m = self.mask_reg(args[1], ty)?;
        let o = self.reg(args[2])?;
        let p = self.reg(args[0])?;
        // The mask is destroyed.
        let k = R::phys(31);
        self.emit(MInst::copy(k, m));
        let mut g = MInst::new(O::v(Shape::Gather, op), Size::Q).d(d).a(o).b(k);
        g = g.mem(Addr { base: R::NONE, idx: p, scale: 0, disp: 0 });
        self.emit(if ptrs.bits() > 128 || ty.bits() > 128 { g.fl(MFl::Y) } else { g });
        Ok(())
    }
}
