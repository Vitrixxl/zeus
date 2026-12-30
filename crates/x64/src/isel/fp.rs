//! Scalar floats, and conversions of scalars and vectors.
use super::*;

/// (scalar float, scalar double, packed float, packed double)
fn pick(ty: Ty, v: [V; 4]) -> V {
    match (ty.is_vec(), ty.scalar()) {
        (false, Ty::F32) => v[0],
        (false, _) => v[1],
        (true, Ty::F32) => v[2],
        (true, _) => v[3],
    }
}

impl Isel<'_> {
    pub(super) fn with_y(&self, i: MInst, ty: Ty) -> MInst {
        if ty.bits() > 128 { i.fl(MFl::Y) } else { i }
    }
    /// A vector instruction on a type: 256-bit form when it is one.
    pub(super) fn vop(&mut self, s: Shape, v: V, ty: Ty, d: R, a: R, b: impl Into<Src>) {
        let i = MInst::new(O::v(s, v), Size::Q).d(d).a(a).src(b);
        let i = self.with_y(i, ty);
        self.emit(i);
    }
    pub(super) fn vop_imm(&mut self, s: Shape, v: V, ty: Ty, d: R, a: R, b: impl Into<Src>, imm: i32) {
        let mut i = MInst::new(O::v(s, v), Size::Q).d(d).a(a).src(b);
        i.imm = imm;
        let i = self.with_y(i, ty);
        self.emit(i);
    }

    /// Second operand of a float or vector operation: a register, a load that only it needs, or a constant in memory.
    pub(super) fn float_src(&mut self, v: Val, once: bool) -> Res<Src> {
        let ty = self.f.ty(v);
        let bytes = ty.store_bytes();
        if once && let Some(l) = self.vec_loaded(v) {
            return Ok(Src::M(l));
        }
        let o = self.origin(v);
        let i = *self.f.inst(o);
        // Out of loops, constants stay in memory.
        if self.home().is_none() {
            match i.op {
                Op::FConst if i.imm() != 0 => {
                    let a = self.pool(&i.imm().to_le_bytes()[..bytes as usize]);
                    return Ok(Src::M(a));
                }
                Op::WConst | Op::AggConst if ty.is_vec() && !self.easy_const(o) => {
                    let b = self.const_bytes(o).unwrap();
                    let a = self.pool(&b);
                    return Ok(Src::M(a));
                }
                _ => {}
            }
        }
        Ok(Src::R(self.reg(v)?))
    }
    /// The address of a load that an instruction can read by itself: alignment included.
    pub(super) fn vec_loaded(&mut self, v: Val) -> Option<Addr> {
        let bytes = self.f.ty(v).store_bytes();
        let a = self.foldable_load(v, bytes)?;
        if bytes >= 16 && !self.m.vex {
            // The legacy forms want aligned memory.
            let mut l = v;
            while let Some(s) = self.same(l) {
                l = s;
            }
            if 1u32 << self.f.inst(l).mem().align.min(6) < bytes {
                return None;
            }
        }
        Some(a)
    }

    pub(super) fn float_bin(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if !matches!(i.ty.scalar(), Ty::F32 | Ty::F64) {
            return Err(format!("x64: {:?} on {:?}", i.op, i.ty));
        }
        let (mut x, mut y) = (i.va(), i.vb());
        let d = self.vreg_of(v);
        if self.fused(v, d)? {
            return Ok(());
        }
        // x + -y is x - y, x - -y is x + y.
        let mut kind = i.op;
        if matches!(kind, Op::FAdd | Op::FSub) {
            let neg = |this: &Self, v: Val| (this.f.op(v) == Op::FNeg && this.single(v) && this.s.vmap[v.ix()].is_none()).then(|| this.f.inst(v).va());
            if let Some(z) = neg(self, y) {
                y = z;
                kind = if kind == Op::FAdd { Op::FSub } else { Op::FAdd };
            } else if kind == Op::FAdd
                && let Some(z) = neg(self, x)
            {
                (x, y, kind) = (y, z, Op::FSub);
            }
        }
        if kind == Op::FMul && (self.is_two(x) || self.is_two(y)) {
            // x * 2 is x + x, for every x: a cycle less, and no constant.
            let a = self.reg(if self.is_two(y) { x } else { y })?;
            let op = pick(i.ty, [V::Addss, V::Addsd, V::Addps, V::Addpd]);
            let add = self.with_y(MInst::new(O::v(Shape::V3, op), Size::Q).d(d).a(a).b(a), i.ty);
            self.emit(add);
            return Ok(());
        }
        let op = match kind {
            Op::FAdd => pick(i.ty, [V::Addss, V::Addsd, V::Addps, V::Addpd]),
            Op::FSub => pick(i.ty, [V::Subss, V::Subsd, V::Subps, V::Subpd]),
            Op::FMul => pick(i.ty, [V::Mulss, V::Mulsd, V::Mulps, V::Mulpd]),
            Op::FDiv => pick(i.ty, [V::Divss, V::Divsd, V::Divps, V::Divpd]),
            _ => {
                if i.ty.is_vec() {
                    return Err("x64: vector frem".into());
                }
                let name: &[u8] = if i.ty == Ty::F32 { b"fmodf" } else { b"fmod" };
                let args = [self.reg(x)?, self.reg(y)?];
                self.runtime(name, &args, Some(d));
                return Ok(());
            }
        };
        if kind.is_commutative() && self.f.op(self.origin(x)).is_const() {
            std::mem::swap(&mut x, &mut y);
        } else if kind.is_commutative() && self.vec_loaded(y).is_none() && self.vec_loaded(x).is_some() {
            std::mem::swap(&mut x, &mut y);
        }
        let a = self.reg(x)?;
        let b = self.float_src(y, true)?;
        self.vop(Shape::V3, op, i.ty, d, a, b);
        Ok(())
    }

    /// 2.0, in every lane.
    fn is_two(&self, v: Val) -> bool {
        self.f.op(v).is_const()
            && self.f.const_bytes(v).is_some_and(|b| match self.f.ty(v).scalar() {
                Ty::F64 => b.chunks(8).all(|x| x == 2f64.to_le_bytes()),
                Ty::F32 => b.chunks(4).all(|x| x == 2f32.to_le_bytes()),
                _ => false,
            })
    }
    /// a * b + c in one instruction, when both operations allow it.
    fn fused(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        if !self.feat.has(Feat::FMA) || !matches!(i.op, Op::FAdd | Op::FSub) || !i.flags.has(Fl::CONTRACT) {
            return Ok(false);
        }
        let mul = |this: &Self, x: Val| {
            let m = this.f.inst(x);
            m.op == Op::FMul && m.flags.has(Fl::CONTRACT) && this.single(x) && this.s.vmap[x.ix()].is_none()
        };
        let (x, y) = (i.va(), i.vb());
        // a*b + c, c + a*b, a*b - c, c - a*b
        let (m, c, neg_mul, neg_add) = if mul(self, x) {
            (x, y, false, i.op == Op::FSub)
        } else if mul(self, y) {
            (y, x, i.op == Op::FSub, false)
        } else {
            return Ok(false);
        };
        let m = *self.f.inst(m);
        self.fma(i.ty, d, m.va(), m.vb(), c, neg_mul, neg_add)?;
        Ok(true)
    }
    /// d = (-)(a * b) + (-)c
    #[allow(clippy::too_many_arguments)]
    pub(super) fn fma(&mut self, ty: Ty, d: R, mut a: Val, mut b: Val, mut c: Val, mut neg_mul: bool, mut neg_add: bool) -> Res {
        // Negations cost nothing here.
        loop {
            let neg = |this: &Self, v: Val| (this.f.op(v) == Op::FNeg && this.single(v)).then(|| this.f.inst(v).va());
            if let Some(x) = neg(self, a) {
                (a, neg_mul) = (x, !neg_mul);
            } else if let Some(x) = neg(self, b) {
                (b, neg_mul) = (x, !neg_mul);
            } else if let Some(x) = neg(self, c) {
                (c, neg_add) = (x, !neg_add);
            } else {
                break;
            }
        }
        let op = match (neg_mul, neg_add) {
            (false, false) => pick(ty, [V::Vfmadd213ss, V::Vfmadd213sd, V::Vfmadd213ps, V::Vfmadd213pd]),
            (false, true) => pick(ty, [V::Vfmsub213ss, V::Vfmsub213sd, V::Vfmsub213ps, V::Vfmsub213pd]),
            (true, false) => pick(ty, [V::Vfnmadd213ss, V::Vfnmadd213sd, V::Vfnmadd213ps, V::Vfnmadd213pd]),
            (true, true) => pick(ty, [V::Vfnmsub213ss, V::Vfnmsub213sd, V::Vfnmsub213ps, V::Vfnmsub213pd]),
        };
        let mut i = MInst::new(O::v(Shape::Fma, op), Size::Q).d(d);
        if let Src::M(m) = self.float_src(c, true)? {
            i = i.a(self.reg(a)?).b(self.reg(b)?).mem(m);
        } else {
            if self.vec_loaded(b).is_none() && self.vec_loaded(a).is_some() {
                std::mem::swap(&mut a, &mut b);
            }
            if let Src::M(m) = self.float_src(b, true)? {
                // d = a * memory + c
                i = i.a(self.reg(a)?).b(self.reg(c)?).mem(m);
                i.imm = 1;
            } else {
                i = i.a(self.reg(a)?).b(self.reg(b)?);
                i.base = self.reg(c)?;
            }
        }
        let i = self.with_y(i, ty);
        self.emit(i);
        Ok(())
    }

    /// A mask of the whole register, from the bits of one lane.
    pub(super) fn mask_const(&mut self, ty: Ty, lane: u64) -> Res<Src> {
        let e = ty.scalar().store_bytes() as usize;
        let n = if ty.bits() > 128 { 32 } else { 16 };
        let bytes: Vec<u8> = lane.to_le_bytes()[..e].iter().copied().cycle().take(n).collect();
        let a = self.pool(&bytes);
        if self.home().is_none() {
            return Ok(Src::M(a));
        }
        let key = (a.idx.0, NONE - 1);
        let wide = Ty::vec(n as u32 / 8, Ty::F64).unwrap();
        Ok(Src::R(self.hoist(key, |this| Ok(this.load_xmm(wide, a)))?))
    }
    pub(super) fn fneg(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let a = self.reg(i.va())?;
        let m = self.mask_const(i.ty, 1 << (i.ty.scalar().bits() - 1))?;
        self.vop(Shape::V3, V::Xorps, i.ty, d, a, m);
        Ok(())
    }

    /// `select (fcmp x, y), x, y` and its variants, as the minimum or maximum of SSE.
    pub(super) fn min_max(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        let k = *self.f.inst(self.origin(i.va()));
        if k.op != Op::FCmp || self.f.ty(k.va()) != i.ty || !matches!(i.ty.scalar(), Ty::F32 | Ty::F64) {
            return Ok(false);
        }
        let (x, y, t, e) = (k.va(), k.vb(), i.vb(), i.vc());
        let p = k.fpred();
        // Minimum and maximum: the result is the second operand unless the comparison holds.
        // min(a, b) = a < b ? a : b
        let m = match p {
            FPred::Olt if (t, e) == (x, y) => Some((true, x, y)),
            FPred::Ogt if (t, e) == (y, x) => Some((true, y, x)),
            FPred::Ogt if (t, e) == (x, y) => Some((false, x, y)),
            FPred::Olt if (t, e) == (y, x) => Some((false, y, x)),
            // !(a < b) ? b : a
            FPred::Uge if (t, e) == (y, x) => Some((true, x, y)),
            FPred::Ule if (t, e) == (x, y) => Some((true, y, x)),
            FPred::Ule if (t, e) == (y, x) => Some((false, x, y)),
            FPred::Uge if (t, e) == (x, y) => Some((false, y, x)),
            _ => None,
        };
        // With equal operands, <= and < only differ by the sign of a zero.
        let loose = k.flags.has(Fl::NNAN | Fl::NSZ) || i.flags.has(Fl::NNAN | Fl::NSZ);
        let m = m.or_else(|| {
            if !loose {
                return None;
            }
            let less = matches!(p, FPred::Olt | FPred::Ole | FPred::Ult | FPred::Ule);
            let more = matches!(p, FPred::Ogt | FPred::Oge | FPred::Ugt | FPred::Uge);
            if !less && !more {
                return None;
            }
            if (t, e) == (x, y) {
                Some((less, x, y))
            } else if (t, e) == (y, x) {
                Some((more, x, y))
            } else {
                None
            }
        });
        if let Some((min, a, b)) = m {
            let op = pick(i.ty, if min { [V::Minss, V::Minsd, V::Minps, V::Minpd] } else { [V::Maxss, V::Maxsd, V::Maxps, V::Maxpd] });
            let (a, b) = (self.reg(a)?, self.float_src(b, false)?);
            self.vop(Shape::V3, op, i.ty, d, a, b);
            return Ok(true);
        }
        Ok(false)
    }

    /// Is the condition a test of a few bits of a number that changes at each turn of the loop? Such bits (a hash, a counter, a random
    /// number) are what no processor predicts.
    fn is_toss(&self, c: Val) -> bool {
        let turning = |v: Val| {
            let l = self.loops.of[self.blk.ix()];
            l != NONE && !self.f.op(v).is_const() && self.f.op(v) != Op::Param && {
                // (In this loop, or in one inside.)
                let mut k = self.loops.of[self.f.block_of(v).ix()];
                while k != NONE && k != l {
                    k = self.loops.loops[k as usize].parent;
                }
                k == l
            }
        };
        let k = self.f.inst(c);
        match k.op {
            Op::ICmp if self.f.op(k.vb()) == Op::IConst => {
                let x = self.f.inst(self.origin(k.va()));
                x.op == Op::And && self.rhs(x).is_some() && turning(self.origin(x.va()))
            }
            Op::Trunc => turning(self.origin(k.va())),
            _ => false,
        }
    }
    /// `c` says whether a bit of a number is set, or clear: the number, the bit, which of the two.
    fn bit_test(&self, c: Val) -> Option<(Val, u32, bool)> {
        let k = self.f.inst(c);
        if k.op == Op::Trunc {
            return Some((k.va(), 0, true));
        }
        let eq = match k.ipred() {
            IPred::Eq => true,
            IPred::Ne => false,
            _ => return None,
        };
        let x = self.f.inst(self.origin(k.va()));
        let (m, z) = (self.rhs(x)?, self.f.as_iconst(k.vb())?);
        (m.is_power_of_two() && (z == 0 || z == m)).then(|| (x.va(), m.trailing_zeros(), eq == (z == m)))
    }
    /// `c ? x : y` between floats when `c` is a toss: no jump, a jump would be wrong half of the time.
    fn toss_select(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        let c = self.origin(i.va());
        if self.s.off & 2048 != 0 || !self.is_toss(c) || !self.redo(c) && self.f.op(c) == Op::ICmp {
            return Ok(false);
        }
        let (t, e) = (i.vb(), i.vc());
        let q = i.ty == Ty::F64;
        let sz = if q { Size::Q } else { Size::D };
        let (n, m) = (self.gpr(sz), self.xmm());
        // c ? x : -x: the condition, moved to the place of the sign.
        let neg = |this: &Self, a: Val, b: Val| this.f.op(b) == Op::FNeg && this.f.inst(b).va() == a;
        let top = 8 * sz.bytes() as i32 - 1;
        let bit = self.bit_test(c);
        if neg(self, t, e) || neg(self, e, t) {
            let x = self.reg(if neg(self, t, e) { t } else { e })?;
            // The sign changes when c is this.
            let when = neg(self, e, t);
            let b = if let Some((h, k, set)) = bit {
                let mut h = self.reg(h)?;
                if set != when {
                    let r = self.gpr(sz);
                    self.emit(MInst::new(O::NOT, sz).d(r).a(h));
                    h = r;
                }
                if k != 0 {
                    let r = self.gpr(sz);
                    self.emit(MInst::new(O::SHR, sz).d(r).a(h).i(k as i32));
                    h = r;
                }
                h
            } else {
                let b = self.gpr(Size::D);
                self.cond_bool(c, b, !when)?;
                b
            };
            self.emit(MInst::new(O::SHL, sz).d(n).a(b).i(top));
            self.from_gpr(m, n, i.ty);
            self.v3(V::Xorps, d, x, m);
            return Ok(true);
        }
        // All ones when it holds.
        let (mut t, mut e) = (self.reg(t)?, self.reg(e)?);
        if let Some((h, k, set)) = bit {
            let (h, r) = (self.reg(h)?, self.gpr(sz));
            self.emit(MInst::new(O::SHL, sz).d(r).a(h).i(top - k as i32));
            self.emit(MInst::new(O::SAR, sz).d(n).a(r).i(top));
            if !set {
                std::mem::swap(&mut t, &mut e);
            }
        } else {
            let b = self.gpr(Size::D);
            self.cond_bool(c, b, false)?;
            self.emit(MInst::new(O::NEG, sz).d(n).a(b));
        }
        self.from_gpr(m, n, i.ty);
        let (x, y) = (self.xmm(), self.xmm());
        self.v3(V::Xorps, x, t, e);
        self.v3(V::Andps, y, x, m);
        self.v3(V::Xorps, d, y, e);
        Ok(true)
    }

    /// Select of floats or vectors on one bit, without a branch. False when there is no good way.
    pub(super) fn float_select(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        let c = self.origin(i.va());
        let k = *self.f.inst(c);
        if i.ty.is_vec() || !matches!(i.ty, Ty::F32 | Ty::F64) {
            return Ok(false);
        }
        if k.op != Op::FCmp || self.f.ty(k.va()) != i.ty || !self.redo(c) {
            return self.toss_select(v, d);
        }
        if self.min_max(v, d)? {
            return Ok(true);
        }
        let (x, y, t, e) = (k.va(), k.vb(), i.vb(), i.vc());
        let p = k.fpred();
        // A mask, then and/andn/or.
        let Some((imm, swap)) = cmp_imm(p, self.m.vex).filter(|_| !self.too_loud(c)) else { return Ok(false) };
        let (x, y) = if swap { (y, x) } else { (x, y) };
        let op = if i.ty == Ty::F32 { V::Cmpss } else { V::Cmpsd };
        let zero = |this: &Self, v: Val| this.f.op(v) == Op::FConst && this.f.inst(v).imm() == 0;
        let mask = self.new_reg(Ty::vec(2, Ty::F64).unwrap());
        let (a, b) = (self.reg(x)?, self.reg(y)?);
        self.vop_imm(Shape::V3I, op, i.ty, mask, a, b, imm);
        if zero(self, e) {
            let t = self.reg(t)?;
            self.v3(V::Andps, d, mask, t);
            return Ok(true);
        }
        if zero(self, t) {
            let e = self.reg(e)?;
            self.v3(V::Andnps, d, mask, e);
            return Ok(true);
        }
        let (t, e) = (self.reg(t)?, self.reg(e)?);
        if self.m.vex {
            let mut b = MInst::new(O::v(Shape::Blend, if i.ty == Ty::F32 { V::Blendvps } else { V::Blendvpd }), Size::Q).d(d).a(e).b(t);
            b.idx = mask;
            self.emit(b);
        } else {
            let (m, n) = (self.xmm(), self.xmm());
            self.v3(V::Andps, m, t, mask);
            self.v3(V::Andnps, n, mask, e);
            self.v3(V::Orps, d, m, n);
        }
        Ok(true)
    }

    // ---- moves between classes ----

    /// The bits of a float or 64-bit vector in an integer register.
    pub(super) fn to_gpr(&mut self, v: Val) -> Res<R> {
        let ty = self.f.ty(v);
        let q = ty.bits() > 32;
        let a = self.reg(v)?;
        let d = self.gpr(if q { Size::Q } else { Size::D });
        self.emit(MInst::new(O::v(Shape::Store, if q { V::MovqG } else { V::Movd }), Size::Q).d(d).a(a));
        Ok(d)
    }
    pub(super) fn from_gpr(&mut self, d: R, a: R, ty: Ty) {
        self.v2(if ty.bits() > 32 { V::MovqG } else { V::Movd }, d, a);
    }
    pub(super) fn bitcast(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.f.ty(i.va());
        let d = self.vreg_of(v);
        if from.is_vec() && from.scalar() == Ty::I1 {
            return self.movmsk(i.va(), d, i.ty);
        }
        let (x, _) = class_of(from);
        let (y, _) = class_of(i.ty);
        if x == y {
            return self.copy_of(v);
        }
        // Through memory it was loaded from: just load it in the right place.
        let bytes = i.ty.store_bytes();
        if let Some(a) = self.foldable_load(i.va(), bytes) {
            if y {
                let l = self.load_op(i.ty, true);
                self.emit(l.d(d).mem(a));
            } else {
                self.emit(match bytes {
                    1 | 2 => MInst::new(O::MOVZX, exact(i.ty)),
                    _ => MInst::new(O::LD, exact(i.ty)),
                }
                .d(d)
                .mem(a));
            }
            return Ok(());
        }
        let a = self.reg(i.va())?;
        if y {
            self.from_gpr(d, a, i.ty);
        } else {
            let q = i.ty.bits() > 32;
            self.emit(MInst::new(O::v(Shape::Store, if q { V::MovqG } else { V::Movd }), Size::Q).d(d).a(a));
        }
        Ok(())
    }

    // ---- conversions ----

    pub(super) fn convert(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.f.ty(i.va());
        if from == Ty::F80 {
            return self.x87_convert(v);
        }
        if i.ty.is_vec() || from.is_vec() {
            return self.vec_convert(v);
        }
        let d = self.vreg_of(v);
        match i.op {
            Op::SiToFp | Op::UiToFp => self.int_to_float(i.va(), i.ty, d, i.op == Op::SiToFp || i.flags.has(Fl::NNEG)),
            Op::FpToSi | Op::FpToUi => self.float_to_int(i.va(), i.ty, d, i.op == Op::FpToSi),
            Op::FpExt | Op::FpTrunc => {
                let op = match (from, i.ty) {
                    (Ty::F32, Ty::F64) => V::Cvtss2sd,
                    (Ty::F64, Ty::F32) => V::Cvtsd2ss,
                    (Ty::F16, Ty::F32) => {
                        let a = self.reg(i.va())?;
                        self.v2(V::Vcvtph2ps, d, a);
                        return Ok(());
                    }
                    (Ty::F32, Ty::F16) => {
                        let a = self.reg(i.va())?;
                        let mut s = MInst::new(O::v(Shape::StoreI, V::Vcvtps2ph), Size::Q).d(d).a(a);
                        s.imm = 4;
                        self.emit(s);
                        return Ok(());
                    }
                    _ => return Err(format!("x64: {:?} from {from:?} to {:?}", i.op, i.ty)),
                };
                // (Loading apart avoids depending on the old value of d.)
                let a = self.reg(i.va())?;
                self.emit(MInst::new(O::v(Shape::V3, op), Size::Q).d(d).b(a));
                Ok(())
            }
            _ => unreachable!(),
        }
    }

    fn int_to_float(&mut self, x: Val, ty: Ty, d: R, signed: bool) -> Res {
        let bits = self.f.ty(x).bits();
        let f32 = ty == Ty::F32;
        if !matches!(ty, Ty::F32 | Ty::F64) {
            return Err(format!("x64: integer to {ty:?}"));
        }
        let (op32, op64) = if f32 { (V::Cvtsi2ss, V::Cvtsi2ssQ) } else { (V::Cvtsi2sd, V::Cvtsi2sdQ) };
        let conv = |this: &mut Self, op: V, a: Src| this.emit(MInst::new(O::v(Shape::V3, op), Size::Q).d(d).src(a));
        if signed && bits >= 32 || !signed && bits == 64 && self.bits(x, 0) < 64 {
            let a = self.src_reg_or_mem(x, exact(self.f.ty(x)))?;
            conv(self, if bits == 64 { op64 } else { op32 }, a);
            return Ok(());
        }
        if bits < 32 {
            let a = if signed { self.sign_extended(x, Size::D)? } else { self.zero_extended(x)? };
            conv(self, op32, Src::R(a));
            return Ok(());
        }
        if bits == 32 {
            let a = self.zero_extended(x)?;
            conv(self, op64, Src::R(a));
            return Ok(());
        }
        // Unsigned 64 bits.
        let a = self.reg(x)?;
        if !f32 {
            // The two halves as the low bits of 2^52 and 2^84, minus those, added.
            let (t, u, w) = (self.xmm(), self.xmm(), self.xmm());
            let mut c = Vec::new();
            for v in [0x4330_0000u32, 0x4530_0000, 0, 0] {
                c.extend_from_slice(&v.to_le_bytes());
            }
            let m = self.pool(&c);
            self.v2(V::MovqG, t, a);
            self.v3(V::Punpckldq, u, t, m);
            let mut c = Vec::new();
            for v in [0x4330_0000_0000_0000u64, 0x4530_0000_0000_0000] {
                c.extend_from_slice(&v.to_le_bytes());
            }
            let m = self.pool(&c);
            self.v3(V::Subpd, w, u, m);
            let h = self.xmm();
            self.v3(V::Unpckhpd, h, w, w);
            self.v3(V::Addsd, d, h, w);
            return Ok(());
        }
        // To float: halved with its last bit kept when it does not fit in a signed one, then doubled.
        let (h, l, o, z, s) = (self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::Q));
        self.emit(MInst::new(O::SHR, Size::Q).d(h).a(a).i(1));
        self.emit(MInst::new(O::AND, Size::D).d(l).a(a).i(1));
        self.emit(MInst::new(O::OR, Size::Q).d(o).a(h).b(l));
        self.emit(MInst::new(O::TEST, Size::Q).a(a).b(a));
        self.emit(MInst::new(O::CMOV, Size::Q).d(z).a(a).b(o).cc(Cc::S));
        let _ = s;
        let c = self.new_reg(ty);
        self.emit(MInst::new(O::v(Shape::V3, op64), Size::Q).d(c).b(z));
        // Doubled, or not.
        let (one, m) = (self.new_reg(ty), self.new_reg(ty));
        self.v3(V::Addss, one, c, c);
        let g = self.gpr(Size::Q);
        self.emit(MInst::new(O::SAR, Size::Q).d(g).a(a).i(63));
        let mask = self.xmm();
        self.v2(V::MovqG, mask, g);
        let n = self.xmm();
        self.v3(V::Andps, m, one, mask);
        self.v3(V::Andnps, n, mask, c);
        self.v3(V::Orps, d, m, n);
        Ok(())
    }

    fn float_to_int(&mut self, x: Val, ty: Ty, d: R, signed: bool) -> Res {
        let from = self.f.ty(x);
        let f32 = from == Ty::F32;
        if !matches!(from, Ty::F32 | Ty::F64) {
            return Err(format!("x64: {from:?} to integer"));
        }
        let bits = ty.bits();
        let (op32, op64) = if f32 { (V::Cvttss2si, V::Cvttss2siQ) } else { (V::Cvttsd2si, V::Cvttsd2siQ) };
        if signed || bits < 64 {
            let op = if bits == 64 || !signed && bits == 32 { op64 } else { op32 };
            let a = self.float_src(x, true)?;
            self.v2(op, d, a);
            return Ok(());
        }
        // Unsigned 64 bits: again with 2^63 less, whose result counts when the first one overflowed.
        let a = self.reg(x)?;
        let (r1, r2, m, t) = (self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::Q));
        self.v2(op64, r1, a);
        let big = if f32 { self.pool(&0x5f00_0000u32.to_le_bytes()) } else { self.pool(&0x43e0_0000_0000_0000u64.to_le_bytes()) };
        let s = self.new_reg(from);
        self.v3(if f32 { V::Subss } else { V::Subsd }, s, a, big);
        self.v2(op64, r2, s);
        self.emit(MInst::new(O::SAR, Size::Q).d(m).a(r1).i(63));
        self.emit(MInst::new(O::AND, Size::Q).d(t).a(r2).b(m));
        self.emit(MInst::new(O::OR, Size::Q).d(d).a(t).b(r1));
        Ok(())
    }
}

/// The immediate of cmpps and its likes, and whether the operands must be exchanged. `None` for what takes two. AVX has comparisons that raise
/// nothing for a quiet NaN, which is what an `fcmp` means; for SSE, see [`Isel::too_loud`].
pub(super) fn cmp_imm(p: FPred, vex: bool) -> Option<(i32, bool)> {
    let quiet = |imm: i32| if vex { imm | 16 } else { imm };
    Some(match p {
        FPred::Oeq => (0, false),
        FPred::Olt => (quiet(1), false),
        FPred::Ole => (quiet(2), false),
        FPred::Uno => (3, false),
        FPred::Une => (4, false),
        FPred::Uge => (quiet(5), false),
        FPred::Ugt => (quiet(6), false),
        FPred::Ord => (7, false),
        FPred::Ogt => (quiet(1), true),
        FPred::Oge => (quiet(2), true),
        FPred::Ule => (quiet(5), true),
        FPred::Ult => (quiet(6), true),
        _ => return None,
    })
}

impl Isel<'_> {
    /// Whether somebody looks at the exceptions this comparison raises, and cmpps would raise "invalid" for a quiet NaN.
    pub(super) fn too_loud(&self, cmp: Val) -> bool {
        let i = self.f.inst(cmp);
        let watched = |v: Val| self.f.op(v) == Op::Intrin && self.f.inst(v).sub == Intrinsic::FpBarrier as u16;
        !self.m.vex && cmp_imm(i.fpred(), false).is_some_and(|c| matches!(c.0, 1 | 2 | 5 | 6)) && (watched(i.va()) || watched(i.vb()))
    }
}
