//! Intrinsics.
use super::*;
use zeus_obj::Fixed;

impl Isel<'_> {
    /// `v` = min(x, hi) where x = max(z, lo), or the reverse, constants with lo <= hi: z compares to the second bound as x does. Both comparisons are then
    /// made at once: one cycle less, for a copy more. Only for what the next turn of the loop starts from. Returns z, to be compared as a
    /// signed number: umin(smax(z, lo), hi) with 0 <= lo <= hi is a signed one written otherwise.
    fn unclamped(&self, v: Val, k: Intrinsic, x: Val, bound: Val) -> Option<Val> {
        use Intrinsic::*;
        let i = self.f.inst(x);
        if i.op != Op::Intrin || i.ty.is_vec() || i.ty.bits() < 32 {
            return None;
        }
        let args = self.f.args(x);
        let num = |v: Val| self.f.as_sconst(v);
        let ordered = match (k, Intrinsic::from(i.sub)) {
            (SMin, SMax) => num(args[1])? <= num(bound)?,
            (SMax, SMin) => num(bound)? <= num(args[1])?,
            (UMin, SMax) => 0 <= num(args[1])? && num(args[1])? <= num(bound)?,
            _ => return None,
        };
        let l = self.loops.of[self.blk.ix()];
        let turns = l != NONE
            && self.f.block_insts(self.loops.loops[l as usize].header).take_while(|&p| self.f.op(p) == Op::Phi).any(|p| {
                self.f.phi_pairs(p).any(|(a, _)| self.origin(a) == v)
            });
        (ordered && turns).then_some(args[0])
    }
    pub(super) fn intrinsic(&mut self, v: Val) -> Res {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let k = Intrinsic::from(i.sub);
        let args = self.f.args(v);
        if i.ty.is_vec() || args.first().is_some_and(|&a| self.f.ty(a).is_vec()) {
            return self.vec_intrinsic(v, k);
        }
        if args.first().is_some_and(|&a| self.f.ty(a) == Ty::I1) && self.one_bit(v, k, args)? {
            return Ok(());
        }
        let sz = wide(i.ty);
        let bits = i.ty.bits();
        match k {
            // Nothing to do here.
            Assume | LifetimeStart | LifetimeEnd | NoAliasScope | VaEnd => {}
            Expect | LaunderInvariant | StripInvariant => return self.renamed(v, args[0]),
            Trap | UbsanTrap => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Ud2 as i32)),
            DebugTrap => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Int3 as i32)),
            X86Pause => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Pause as i32)),
            X86Lfence => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Lfence as i32)),
            X86Sfence => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Sfence as i32)),
            X86Mfence => self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Mfence as i32)),
            X86Vzeroupper => self.emit(MInst::new(O::VZEROUPPER, Size::D)),
            X86Clflush => {
                let a = self.addr(args[0])?;
                self.emit(MInst::new(O::CLFLUSH, Size::B).mem(a));
            }
            X86Rdtsc | ReadCycleCounter => {
                self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Rdtsc as i32));
                self.high_low(v);
            }
            X86Xgetbv => {
                let a = self.reg(args[0])?;
                self.pcopy(&[(R::phys(1), a)]);
                self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Xgetbv as i32));
                self.high_low(v);
            }
            X86Stmxcsr | X86Ldmxcsr => {
                let a = self.addr(args[0])?;
                let mut x = MInst::new(O::MXCSR, Size::D).mem(a);
                x.imm = (k == X86Stmxcsr) as i32;
                self.emit(x);
            }
            X86Rdtscp => {
                // {i64 time, i32 processor}
                self.emit(MInst::new(O::FIXED, Size::D).i(Fixed::Rdtscp as i32));
                let (l, h) = (self.gpr(Size::D), self.gpr(Size::Q));
                let mut p = vec![(l, R::phys(0)), (h, R::phys(2))];
                if let Some(d) = self.field(v, 1) {
                    p.push((d, R::phys(1)));
                }
                self.pcopy(&p);
                if let Some(d) = self.field(v, 0) {
                    let t = self.gpr(Size::Q);
                    self.emit(MInst::new(O::SHL, Size::Q).d(t).a(h).i(32));
                    self.emit(MInst::new(O::OR, Size::Q).d(d).a(t).b(l));
                }
            }
            SetJmp => return self.set_jmp(v, args[0]),
            LongJmp => {
                // The three words are read before anything is replaced: the buffer may be in this very frame.
                let a = self.addr(args[0])?;
                let (fp, ip, sp) = (R::phys(1), R::phys(0), R::phys(2));
                let b = self.gpr(Size::Q);
                self.emit(MInst::new(O::LEA, Size::Q).d(b).mem(a));
                self.emit(MInst::new(O::LD, Size::Q).d(ip).mem(Addr::base(b, 8)));
                self.emit(MInst::new(O::LD, Size::Q).d(sp).mem(Addr::base(b, 16)));
                self.emit(MInst::new(O::LD, Size::Q).d(fp).mem(Addr::base(b, 0)));
                let mut j = MInst::new(O::SJJMP, Size::Q).a(ip).b(fp);
                j.base = sp;
                self.emit(j);
            }
            Prefetch => {
                let a = self.addr(args[0])?;
                let write = args.get(1).and_then(|&a| self.f.as_iconst(a)) == Some(1);
                let near = args.get(2).and_then(|&a| self.f.as_iconst(a)).unwrap_or(3);
                let p = match near {
                    _ if write && self.feat.has(Feat::BMI1) => zeus_obj::Prefetch::W,
                    0 => zeus_obj::Prefetch::Nta,
                    1 => zeus_obj::Prefetch::T2,
                    2 => zeus_obj::Prefetch::T1,
                    _ => zeus_obj::Prefetch::T0,
                };
                self.emit(MInst::new(O::PREFETCH, Size::B).mem(a).i(p as i32));
            }
            StackSave => {
                let d = self.vreg_of(v);
                self.m.dynamic = true;
                self.emit(MInst::new(O::GETSP, Size::Q).d(d));
            }
            StackRestore => {
                let a = self.reg(args[0])?;
                self.m.dynamic = true;
                self.emit(MInst::new(O::SETSP, Size::Q).a(a));
            }
            FrameAddress | ReturnAddress | AddressOfReturnAddress => {
                let d = self.vreg_of(v);
                if k != AddressOfReturnAddress && self.f.as_iconst(args[0]) != Some(0) {
                    // Callers may have no frame pointer: nothing to follow.
                    self.emit(MInst::movi(d, 0));
                    return Ok(());
                }
                self.m.frame_pointer |= k == FrameAddress;
                let n = match k {
                    AddressOfReturnAddress => 0,
                    FrameAddress => 1,
                    _ => 2,
                };
                self.emit(MInst::new(O::FRAMEADDR, Size::Q).d(d).i(n));
            }
            VaStart => self.va_start(args[0])?,
            VaCopy => {
                let (d, s) = (self.addr(args[0])?, self.addr(args[1])?);
                for (o, n) in self.pieces(24, 16) {
                    let r = self.chunk_load(s.offset(o), n);
                    self.chunk_store(d.offset(o), r, n);
                }
            }
            IsConstant => {
                let d = self.vreg_of(v);
                self.emit(MInst::movi(d, 0));
            }
            ObjectSize => {
                let d = self.vreg_of(v);
                let min = self.f.as_iconst(args[1]) == Some(1);
                self.emit(MInst::movi(d, if min { 0 } else { trunc(u64::MAX, bits) }));
            }
            TypeTest => {
                let d = self.vreg_of(v);
                self.emit(MInst::movi(d, 1));
            }
            EhTypeid => {
                let d = self.vreg_of(v);
                let t = self.f.inst(args[0]);
                let id = self.a.eh.type_id((t.op == Op::SymAddr).then_some(Sym(t.a)));
                self.emit(MInst::movi(d, id as u64));
            }
            ThreadLocalAddress => {
                let d = self.vreg_of(v);
                let a = self.reg(args[0])?;
                self.emit(MInst::copy(d, a));
            }
            PtrMask => {
                let d = self.vreg_of(v);
                let (a, b) = (self.reg(args[0])?, self.src(args[1], Size::Q)?);
                self.emit(MInst::new(O::AND, Size::Q).d(d).a(a).src(b));
            }

            // Integers.
            Ctpop => self.ctpop(v, args[0])?,
            Ctlz | Cttz => self.count_zeros(v, args, k == Ctlz)?,
            Bswap => {
                let d = self.vreg_of(v);
                if bits >= 32
                    && self.feat.has(Feat::MOVBE)
                    && let Some(m) = self.foldable_load(args[0], bits / 8)
                {
                    self.emit(MInst::new(O::LDBE, sz).d(d).mem(m));
                    return Ok(());
                }
                let a = self.reg(args[0])?;
                self.emit(if bits == 16 {
                    MInst::new(O::ROL, Size::W).d(d).a(a).i(8)
                } else {
                    MInst::new(O::BSWAP, sz).d(d).a(a)
                });
            }
            BitReverse => self.bit_reverse(v, args[0])?,
            Fshl | Fshr => {
                let d = self.vreg_of(v);
                let left = k == Fshl;
                if let Some(n) = self.f.as_iconst(args[2]) {
                    let n = (n % bits as u64) as u32;
                    if n == 0 {
                        let a = self.reg(args[if left { 0 } else { 1 }])?;
                        self.copy_low(d, a, sz);
                        return Ok(());
                    }
                    let n = if left { n } else { bits - n };
                    if bits < 32 && args[0] != args[1] {
                        // Side by side on 32 bits.
                        let (h, l) = (self.reg(args[0])?, self.zero_extended(args[1])?);
                        let (t, u) = (self.gpr(Size::D), self.gpr(Size::D));
                        self.emit(MInst::new(O::SHL, Size::D).d(t).a(h).i(bits as i32));
                        self.emit(MInst::new(O::OR, Size::D).d(u).a(t).b(l));
                        self.emit(MInst::new(O::SHR, Size::D).d(d).a(u).i((bits - n) as i32));
                        return Ok(());
                    }
                    return self.funnel_const(d, args[0], args[1], n, i.ty);
                }
                if args[0] == args[1] {
                    let a = self.reg(args[0])?;
                    // The processor reduces the count modulo 32 or 64, a multiple of the narrow sizes.
                    let n = self.shift_count(args[2], if bits >= 32 { i.ty } else { Ty::I8 })?;
                    self.shift_by(if left { O::ROL } else { O::ROR }, exact(i.ty), d, Src::R(a), n);
                    return Ok(());
                }
                if bits < 32 {
                    let (h, l) = (self.reg(args[0])?, self.zero_extended(args[1])?);
                    let c = self.reg(args[2])?;
                    let (t, u, n, w) = (self.gpr(Size::D), self.gpr(Size::D), self.gpr(Size::D), self.gpr(Size::D));
                    self.emit(MInst::new(O::SHL, Size::D).d(t).a(h).i(bits as i32));
                    self.emit(MInst::new(O::OR, Size::D).d(u).a(t).b(l));
                    self.emit(MInst::new(O::AND, Size::D).d(n).a(c).i(bits as i32 - 1));
                    if left {
                        self.shift_by(O::SHL, Size::D, w, Src::R(u), n);
                        self.emit(MInst::new(O::SHR, Size::D).d(d).a(w).i(bits as i32));
                    } else {
                        self.shift_by(O::SHR, Size::D, d, Src::R(u), n);
                    }
                    return Ok(());
                }
                let (a, b) = if left { (args[0], args[1]) } else { (args[1], args[0]) };
                let (a, b) = (self.reg(a)?, self.reg(b)?);
                let n = self.shift_count(args[2], i.ty)?;
                self.emit(MInst::new(O::COPY, Size::D).d(R::phys(1)).a(n));
                let mut x = MInst::new(if left { O::SHLD } else { O::SHRD }, sz).d(d).a(a).b(b);
                x.idx = R::phys(1);
                self.emit(x);
            }
            Abs => {
                let d = self.vreg_of(v);
                let a = self.sign_extended(args[0], Size::D)?;
                let n = self.gpr(sz);
                self.emit(MInst::new(O::NEG, sz).d(n).a(a).fl(MFl::FLAGS));
                self.emit(MInst::new(O::CMOV, sz).d(d).a(n).b(a).cc(Cc::S));
            }
            SMin | SMax | UMin | UMax => {
                let d = self.vreg_of(v);
                let signed = matches!(k, SMin | SMax);
                let (mut x, mut y) = (args[0], args[1]);
                if self.f.op(x).is_const() {
                    std::mem::swap(&mut x, &mut y);
                }
                let (a, b) = if signed {
                    (self.sign_extended(x, Size::D)?, self.sign_extended(y, Size::D)?)
                } else {
                    (self.zero_extended_wide(x)?, self.zero_extended_wide(y)?)
                };
                let imm = if signed { self.f.as_sconst(y) } else { self.f.as_iconst(y).map(|c| if sz == Size::D { c as i32 as i64 } else { c as i64 }) };
                let both = self.unclamped(v, k, x, y);
                let seen = both.map_or(Ok(a), |z| self.reg(z))?;
                let cmp = MInst::new(O::CMP, sz).a(seen);
                self.emit(match imm {
                    Some(c) if c as i32 as i64 == c => cmp.i(c as i32),
                    _ => cmp.b(b),
                });
                // Keeps a, unless b is better.
                let cc = match k {
                    SMin => Cc::G,
                    SMax => Cc::L,
                    UMin if both.is_some() => Cc::G,
                    UMin => Cc::A,
                    _ => Cc::B,
                };
                self.emit(MInst::new(O::CMOV, sz).d(d).a(a).b(b).cc(cc));
            }
            UCmp | SCmp => {
                let d = self.vreg_of(v);
                let ty = self.f.ty(args[0]);
                let (a, b) = (self.reg(args[0])?, self.src(args[1], exact(ty))?);
                let b = match b {
                    Src::I(_) => Src::R(self.reg(args[1])?),
                    b => b,
                };
                let (z1, z2) = (self.gpr(Size::D), self.gpr(Size::D));
                let (t, u) = (self.gpr(Size::D), self.gpr(Size::D));
                self.emit(MInst::movi(z1, 0));
                self.emit(MInst::movi(z2, 0));
                self.emit(MInst::new(O::CMP, exact(ty)).a(a).src(b));
                let (gt, lt) = if k == UCmp { (Cc::A, Cc::B) } else { (Cc::G, Cc::L) };
                self.emit(MInst::new(O::SETCC, Size::B).d(t).a(z1).cc(gt));
                self.emit(MInst::new(O::SETCC, Size::B).d(u).a(z2).cc(lt));
                self.emit(MInst::new(O::SUB, sz).d(d).a(t).b(u));
            }
            SAddO | UAddO | SSubO | USubO | SMulO | UMulO => {
                let cc = self.overflow_op(v)?;
                if let Some(d) = self.field(v, 1) {
                    // The zero goes before the operation.
                    let n = self.s.seq.len();
                    let zero = self.gpr(Size::D);
                    self.emit(MInst::new(O::SETCC, Size::B).d(d).a(zero).cc(cc));
                    let at = self.zero_place(n);
                    self.s.seq.insert(at, MInst::movi(zero, 0));
                }
            }
            SAddSat | UAddSat | SSubSat | USubSat => self.saturate(v, k, args)?,
            SShlSat | UShlSat => return Err(format!("x64: {}", k.name())),
            UMulWide | SMulWide => {
                let (mut x, mut y) = (args[0], args[1]);
                if self.loaded(x, 8).is_some() {
                    std::mem::swap(&mut x, &mut y);
                }
                let (a, b) = (self.reg(x)?, self.src_reg_or_mem(y, Size::Q)?);
                self.emit(MInst::copy(R::phys(0), a));
                self.emit(MInst::new(if k == UMulWide { O::MULW } else { O::IMULW }, Size::Q).src(b));
                let mut p = Vec::new();
                for (n, r) in [(0, 0), (1, 2)] {
                    if let Some(d) = self.field(v, n) {
                        p.push((d, R::phys(r)));
                    }
                }
                self.pcopy(&p);
            }
            X86Addcarry32 | X86Addcarry64 | X86Subborrow32 | X86Subborrow64 => self.add_carry(v, k, args)?,
            Pdep | Pext => {
                let d = self.vreg_of(v);
                let (a, b) = (self.reg(args[0])?, self.src_reg_or_mem(args[1], sz)?);
                self.emit(MInst::new(if k == Pdep { O::PDEP } else { O::PEXT }, sz).d(d).a(a).src(b));
            }
            X86Bzhi32 | X86Bzhi64 | X86Bextr32 | X86Bextr64 => {
                let d = self.vreg_of(v);
                let (a, b) = (self.reg(args[0])?, self.reg(args[1])?);
                self.emit(MInst::new(if matches!(k, X86Bzhi32 | X86Bzhi64) { O::BZHI } else { O::BEXTR }, sz).d(d).a(a).b(b));
            }
            X86Crc32_8 | X86Crc32_16 | X86Crc32_32 | X86Crc32_64 => {
                let d = self.vreg_of(v);
                let s = exact(self.f.ty(args[1]));
                let (a, b) = (self.reg(args[0])?, self.src_reg_or_mem(args[1], s)?);
                self.emit(MInst::new(O::CRC32, s).d(d).a(a).src(b));
            }

            // Floats.
            Fabs => {
                let d = self.vreg_of(v);
                let a = self.reg(args[0])?;
                let m = self.mask_const(i.ty, (1 << (bits - 1)) - 1)?;
                self.vop(Shape::V3, V::Andps, i.ty, d, a, m);
            }
            Copysign => {
                let d = self.vreg_of(v);
                let (t, u) = (self.xmm(), self.xmm());
                let b = self.reg(args[1])?;
                let m = self.mask_const(i.ty, 1 << (bits - 1))?;
                self.vop(Shape::V3, V::Andps, i.ty, u, b, m);
                if self.f.op(args[0]) == Op::FConst {
                    let c = self.f.inst(args[0]).imm() & ((1 << (bits - 1)) - 1);
                    if c == 0 {
                        self.emit(MInst::copy(d, u));
                        return Ok(());
                    }
                    let a = self.pool(&c.to_le_bytes()[..bits as usize / 8]);
                    let t = self.load_xmm(i.ty, a);
                    self.v3(V::Orps, d, t, u);
                    return Ok(());
                }
                let a = self.reg(args[0])?;
                let m = self.mask_const(i.ty, (1 << (bits - 1)) - 1)?;
                self.vop(Shape::V3, V::Andps, i.ty, t, a, m);
                self.v3(V::Orps, d, t, u);
            }
            Sqrt => {
                let d = self.vreg_of(v);
                let a = self.float_src(args[0], true)?;
                self.emit(MInst::new(O::v(Shape::V3, if i.ty == Ty::F32 { V::Sqrtss } else { V::Sqrtsd }), Size::Q).d(d).src(a));
            }
            Floor | Ceil | TruncF | Rint | NearbyInt | RoundEven if self.feat.has(Feat::SSE41) || i.flags.has(Fl::EXACT) => {
                let d = self.vreg_of(v);
                let mode = rounding(k);
                let a = self.float_src(args[0], true)?;
                let op = if i.ty == Ty::F32 { V::Roundss } else { V::Roundsd };
                let mut x = MInst::new(O::v(Shape::V3I, op), Size::Q).d(d).src(a);
                x.imm = mode;
                self.emit(x);
            }
            Fma | FMulAdd if self.feat.has(Feat::FMA) => {
                let d = self.vreg_of(v);
                self.fma(i.ty, d, args[0], args[1], args[2], false, false)?;
            }
            FMulAdd => {
                let d = self.vreg_of(v);
                let (a, b) = (self.reg(args[0])?, self.float_src(args[1], true)?);
                let t = self.new_reg(i.ty);
                let f32 = i.ty == Ty::F32;
                self.v3(if f32 { V::Mulss } else { V::Mulsd }, t, a, b);
                let c = self.float_src(args[2], true)?;
                self.v3(if f32 { V::Addss } else { V::Addsd }, d, t, c);
            }
            X86Cvtsd2si | X86Cvtsd2si64 | X86Cvtss2si | X86Cvtss2si64 | X86Cvttsd2si | X86Cvttsd2si64 | X86Cvttss2si | X86Cvttss2si64 => {
                return self.vec_intrinsic(v, k);
            }
            X86Rcpss | X86Rsqrtss => return self.vec_intrinsic(v, k),
            Canonicalize | FpBarrier => return self.renamed(v, args[0]),
            GetRounding => return Err("x64: llvm.get.rounding".into()),
            _ => return self.libcall(v, k),
        }
        Ok(())
    }
    /// Integer intrinsics on i1, where 1 is -1 for the signed ones.
    fn one_bit(&mut self, v: Val, k: Intrinsic, args: &[Val]) -> Res<bool> {
        use Intrinsic::*;
        // d = a op b, or !a & b (`flip`: the operands exchanged)
        let two = |this: &mut Self, d: R, op: Option<O>, x: Val, y: Val| -> Res {
            let (a, b) = (this.reg(x)?, this.reg(y)?);
            match op {
                Some(op) => this.emit(MInst::new(op, Size::D).d(d).a(a).b(b)),
                None => {
                    let n = this.gpr(Size::D);
                    this.emit(MInst::new(O::XOR, Size::D).d(n).a(a).i(1));
                    this.emit(MInst::new(O::AND, Size::D).d(d).a(n).b(b));
                }
            }
            Ok(())
        };
        match k {
            SAddO | UAddO | SSubO | USubO | SMulO | UMulO => {
                let mul = matches!(k, SMulO | UMulO);
                if let Some(d) = self.field(v, 1) {
                    match k {
                        SAddO | UAddO | SMulO => two(self, d, Some(O::AND), args[0], args[1])?,
                        SSubO | USubO => two(self, d, None, args[0], args[1])?,
                        _ => self.emit(MInst::movi(d, 0)),
                    }
                }
                if let Some(d) = self.field(v, 0) {
                    two(self, d, Some(if mul { O::AND } else { O::XOR }), args[0], args[1])?;
                }
            }
            UMin | SMax => two(self, self.s.vmap[v.ix()], Some(O::AND), args[0], args[1])?,
            UMax | SMin | UAddSat | SAddSat => two(self, self.s.vmap[v.ix()], Some(O::OR), args[0], args[1])?,
            USubSat | SSubSat => two(self, self.s.vmap[v.ix()], None, args[1], args[0])?,
            Abs | Ctpop | BitReverse | Fshl => self.renamed(v, args[0])?,
            Fshr => self.renamed(v, args[1])?,
            Ctlz | Cttz => {
                let d = self.vreg_of(v);
                let a = self.reg(args[0])?;
                self.emit(MInst::new(O::XOR, Size::D).d(d).a(a).i(1));
            }
            UCmp | SCmp => {
                let (x, y) = if k == UCmp { (args[0], args[1]) } else { (args[1], args[0]) };
                let d = self.vreg_of(v);
                let (a, b) = (self.reg(x)?, self.reg(y)?);
                self.emit(MInst::new(O::SUB, wide(self.f.ty(v))).d(d).a(a).b(b));
            }
            _ => return Ok(false),
        }
        Ok(true)
    }
    /// llvm.eh.sjlj.setjmp: 0 the first time, 1 when a longjmp comes back here with no register but rsp and rbp.
    fn set_jmp(&mut self, v: Val, buf: Val) -> Res {
        let d = self.vreg_of(v);
        let a = self.addr(buf)?;
        let b = self.gpr(Size::Q);
        let lea = MInst::new(O::LEA, Size::Q).d(b).mem(a);
        let before = std::mem::take(&mut self.s.seq);
        self.m.dynamic = true;
        self.m.setjmp = true;
        self.m.sjlj = true;
        self.m.calls_any = true;
        let tail = self.cut();
        let start = self.m.phis.len() as u32;
        self.m.phis.push(d);
        self.s.blocks[tail as usize].phis = (start, start + 1);
        let mut value = |n: u64| {
            self.m.remat.push(MInst::movi(R::NONE, n));
            self.m.args.push(R::remat(self.m.remat.len() as u32 - 1));
            self.m.args.len() as u32 - 1
        };
        let (zero, one) = (value(0), value(1));
        // The way back is a block of its own, whose address goes in the buffer. Its number is out of those of the function.
        let back = self.new_block(self.s.blocks[self.cur as usize].freq * 0.01);
        let id = self.f.blocks.len() as u32 + back;
        self.s.blocks[back as usize].ir = id;
        self.emit(MInst::new(O::UNDEF, Size::D).d(R::phys(0)));
        self.fill(back);
        self.end(back, Term::Jmp, &[(tail, 1.0, one)]);
        self.s.seq = before;
        self.emit(lea);
        let mut i = MInst::new(O::SJSET, Size::Q).mem(Addr::base(b, 8));
        i.imm = id as i32;
        self.emit(i);
        self.end(self.cur, Term::Invoke, &[(tail, 0.99, zero), (back, 0.01, 0)]);
        Ok(())
    }
    /// The result is another value.
    fn renamed(&mut self, v: Val, x: Val) -> Res {
        let d = self.vreg_of(v);
        let a = self.reg(x)?;
        self.emit(MInst::copy(d, a));
        Ok(())
    }
    /// result = rdx:rax, two halves of 32 bits.
    fn high_low(&mut self, v: Val) {
        if self.s.vmap[v.ix()].is_none() {
            return;
        }
        let d = self.vreg_of(v);
        let (l, h, t) = (self.gpr(Size::D), self.gpr(Size::Q), self.gpr(Size::Q));
        self.pcopy(&[(l, R::phys(0)), (h, R::phys(2))]);
        self.emit(MInst::new(O::SHL, Size::Q).d(t).a(h).i(32));
        self.emit(MInst::new(O::OR, Size::Q).d(d).a(t).b(l));
    }
    /// With nothing above its type for narrow ones, as it is for the others.
    fn zero_extended_wide(&mut self, v: Val) -> Res<R> {
        if self.f.ty(v).bits() < 32 { self.zero_extended(v) } else { self.reg(v) }
    }
    /// Right before the last instruction that sets the flags, among those before `n`.
    fn zero_place(&self, n: usize) -> usize {
        self.s.seq[..n].iter().rposition(|i| i.op.flags().has(OFl::SETS)).unwrap_or(n)
    }

    /// Emits the operation of an overflow intrinsic; its flag then says whether it overflowed.
    fn overflow_op(&mut self, v: Val) -> Res<Cc> {
        use Intrinsic::*;
        let i = *self.f.inst(v);
        let k = Intrinsic::from(i.sub);
        let args = self.f.args(v);
        let ty = self.f.ty(args[0]);
        let sz = exact(ty);
        let (mut x, mut y) = (args[0], args[1]);
        if !matches!(k, SSubO | USubO) && self.f.op(x).is_const() {
            std::mem::swap(&mut x, &mut y);
        }
        let d = match self.field(v, 0) {
            Some(d) => d,
            None => self.gpr(sz.max(Size::D)),
        };
        if k == UMulO {
            if ty.bits() < 32 {
                // On 32 bits: overflows if something is left above.
                let (a, b) = (self.zero_extended(x)?, self.zero_extended(y)?);
                let t = self.gpr(Size::D);
                self.emit(MInst::new(O::IMUL, Size::D).d(t).a(a).b(b));
                self.emit(MInst::copy(d, t));
                let m = !((1i64 << ty.bits()) - 1) as i32;
                self.emit(MInst::new(O::TEST, Size::D).a(t).i(m));
                return Ok(Cc::Ne);
            }
            let (a, b) = (self.reg(x)?, self.src_reg_or_mem(y, sz)?);
            self.emit(MInst::copy(R::phys(0), a));
            self.emit(MInst::new(O::MULW, sz).src(b));
            self.emit(MInst::new(O::COPY, sz).d(d).a(R::phys(0)));
            return Ok(Cc::O);
        }
        if k == SMulO {
            if ty.bits() == 8 {
                let (a, b) = (self.sign_extended(x, Size::D)?, self.sign_extended(y, Size::D)?);
                let (t, u) = (self.gpr(Size::D), self.gpr(Size::D));
                self.emit(MInst::new(O::IMUL, Size::D).d(t).a(a).b(b));
                self.emit(MInst::copy(d, t));
                self.emit(MInst::new(O::MOVSX, Size::B).d(u).b(t).sz2(Size::D));
                self.emit(MInst::new(O::CMP, Size::D).a(u).b(t));
                return Ok(Cc::Ne);
            }
            let c = self.f.as_sconst(y).filter(|&c| c as i32 as i64 == c && sz != Size::W);
            if let Some(c) = c {
                let a = self.reg(x)?;
                self.emit(MInst::new(O::IMULI, sz).d(d).a(a).i(c as i32));
                return Ok(Cc::O);
            }
            let (a, b) = (self.reg(x)?, self.reg(y)?);
            self.emit(MInst::new(O::IMUL, sz).d(d).a(a).b(b).fl(MFl::FLAGS));
            return Ok(Cc::O);
        }
        let op = if matches!(k, SAddO | UAddO) { O::ADD } else { O::SUB };
        let cc = if matches!(k, UAddO | USubO) { Cc::B } else { Cc::O };
        let a = self.reg(x)?;
        // (Narrow immediates are sign-extended from their own size.)
        let b = match self.f.as_sconst(y) {
            Some(c) if c as i32 as i64 == c && (sz != Size::W || c as i8 as i64 == c) => Src::I(c as i32),
            _ => self.src_reg_or_mem(y, sz)?,
        };
        self.emit(MInst::new(op, sz).d(d).a(a).src(b).fl(MFl::FLAGS));
        Ok(cc)
    }
    /// For a branch on the second field of an overflow intrinsic: does the operation right here.
    pub(super) fn overflow_flags(&mut self, v: Val) -> Res<Option<Cond>> {
        use Intrinsic::*;
        let i = self.f.inst(v);
        if i.op != Op::Intrin || !matches!(Intrinsic::from(i.sub), SAddO | UAddO | SSubO | USubO | SMulO | UMulO) || !self.sinks_here(v) {
            return Ok(None);
        }
        // The other uses of the flag read it in a register: then it is made in place.
        let mut x = self.f.next(v);
        while x.is_some() && x != self.at {
            let k = self.f.inst(x);
            if k.op == Op::ExtractValue && k.va() == v {
                if k.b == 1 && (self.s.uses[x.ix()] > 1 || self.s.vmap[x.ix()].is_some()) {
                    return Ok(None);
                }
                if k.b == 0 && self.s.vmap[x.ix()].is_some() && !self.s.done[x.ix()] {
                    let d = self.s.vmap[x.ix()];
                    if self.field(v, 0).is_some() {
                        return Ok(None);
                    }
                    self.s.fields.insert((v.0, 0), d);
                    self.s.done[x.ix()] = true;
                }
            }
            x = self.f.next(x);
        }
        // An extraction in another block has told its register already.
        let cc = self.overflow_op(v)?;
        self.s.done[v.ix()] = true;
        Ok(Some(Cond::Cc(cc)))
    }
    /// Other intrinsics whose i1 result can be read from the flags.
    pub(super) fn intrin_flags(&mut self, v: Val) -> Res<Option<Cond>> {
        if Intrinsic::from(self.f.inst(v).sub) == Intrinsic::IsConstant {
            return Ok(Some(Cond::Const(false)));
        }
        self.vec_flags(v)
    }

    fn saturate(&mut self, v: Val, k: Intrinsic, args: &[Val]) -> Res {
        use Intrinsic::*;
        let ty = self.f.ty(v);
        let (sz, bits) = (exact(ty), ty.bits());
        let d = self.vreg_of(v);
        let add = matches!(k, SAddSat | UAddSat);
        let (a, b) = (self.reg(args[0])?, self.reg(args[1])?);
        let w = wide(ty);
        let t = self.gpr(w);
        let op = MInst::new(if add { O::ADD } else { O::SUB }, sz).d(t).a(a).b(b).fl(MFl::FLAGS);
        if matches!(k, UAddSat | USubSat) {
            let m = self.gpr(w);
            self.emit(MInst::movi(m, if add { trunc(u64::MAX, 8 * w.bytes()) } else { 0 }));
            self.emit(op);
            self.emit(MInst::new(O::CMOV, w).d(d).a(t).b(m).cc(Cc::B));
            return Ok(());
        }
        // (sum < 0) ? max : min, that is sign ^ max... of the wrapped result.
        let (s, m) = (self.gpr(w), self.gpr(w));
        self.emit(op);
        // The flags must live until cmov: lea, movs and mov leave them alone, shifts do not. Computed first from a copy.
        let first = self.s.seq.pop().unwrap();
        let (t2, x) = (self.gpr(w), self.gpr(w));
        self.emit(MInst::new(first.op, w).d(t2).a(a).b(b));
        let x2 = if bits < 32 {
            let e = self.gpr(Size::D);
            self.emit(MInst::new(O::MOVSX, sz).d(e).b(t2).sz2(Size::D));
            e
        } else {
            t2
        };
        self.emit(MInst::new(O::SAR, w).d(s).a(x2).i(8 * w.bytes() as i32 - 1));
        self.emit(MInst::movi(x, 1 << (bits - 1)));
        self.emit(MInst::new(O::XOR, w).d(m).a(s).b(x));
        self.emit(first);
        self.emit(MInst::new(O::CMOV, w).d(d).a(t).b(m).cc(Cc::O));
        Ok(())
    }

    fn add_carry(&mut self, v: Val, k: Intrinsic, args: &[Val]) -> Res {
        use Intrinsic::*;
        let sz = if matches!(k, X86Addcarry64 | X86Subborrow64) { Size::Q } else { Size::D };
        let add = matches!(k, X86Addcarry32 | X86Addcarry64);
        let d = match self.field(v, 1) {
            Some(d) => d,
            None => self.gpr(sz),
        };
        let out = self.field(v, 0);
        let (mut x, mut y) = (args[1], args[2]);
        if add && (self.f.op(x).is_const() || self.loaded(y, sz.bytes()).is_none() && self.loaded(x, sz.bytes()).is_some() && !self.f.op(y).is_const()) {
            std::mem::swap(&mut x, &mut y);
        }
        let (a, b) = (self.reg(x)?, self.src(y, sz)?);
        let zero = self.gpr(Size::D);
        if self.f.as_iconst(args[0]) == Some(0) {
            if out.is_some() {
                self.emit(MInst::movi(zero, 0));
            }
            self.emit(MInst::new(if add { O::ADD } else { O::SUB }, sz).d(d).a(a).src(b).fl(MFl::FLAGS));
        } else {
            self.carry_in(args[0])?;
            self.emit(MInst::new(if add { O::ADC } else { O::SBB }, sz).d(d).a(a).src(b).fl(MFl::FLAGS));
            if out.is_some() {
                // (After: the register of the carry that came in is free again.)
                self.emit(MInst::movi(zero, 0));
            }
        }
        if let Some(o) = out {
            self.emit(MInst::new(O::SETCC, Size::B).d(o).a(zero).cc(Cc::B));
        }
        Ok(())
    }

    /// The carry says `c`, 0 or 1.
    pub(super) fn carry_in(&mut self, c: Val) -> Res {
        // From a comparison nobody else needs.
        let k = *self.f.inst(c);
        if matches!(k.op, Op::ZExt | Op::Trunc) && self.single(c) && self.s.vmap[c.ix()].is_none() {
            let o = self.origin(c);
            let o = if self.f.op(o) == Op::ZExt { self.origin(self.f.inst(o).va()) } else { o };
            if self.f.op(o) == Op::ICmp
                && self.single(o)
                && self.s.vmap[o.ix()].is_none()
                && self.redo(o)
                && let Some((how, true)) = self.carry_plan(o)
            {
                return self.carry_flags(how);
            }
        }
        // `carry.rs` sees to it that both ends of this meet, when they can.
        let c = self.reg(c)?;
        let t = self.gpr(Size::D);
        self.emit(MInst::new(O::ADD, Size::B).d(t).a(c).i(-1).fl(MFl::FLAGS));
        Ok(())
    }

    // ---- counting bits ----

    fn ctpop(&mut self, v: Val, x: Val) -> Res {
        let ty = self.f.ty(v);
        let bits = ty.bits();
        let sz = wide(ty);
        let d = self.vreg_of(v);
        if bits == 1 {
            return self.renamed(v, x);
        }
        if self.feat.has(Feat::POPCNT) || self.f.inst(v).flags.has(Fl::EXACT) {
            let a = if bits < 32 { Src::R(self.zero_extended(x)?) } else { self.src_reg_or_mem(x, sz)? };
            self.emit(MInst::new(O::POPCNT, sz).d(d).src(a));
            return Ok(());
        }
        let a = self.zero_extended_wide(x)?;
        let r = self.popcount(a, sz);
        self.emit(MInst::copy(d, r));
        Ok(())
    }
    /// Population count with additions.
    fn popcount(&mut self, a: R, sz: Size) -> R {
        let bytes = sz.bytes();
        let rep = |b: u8| if bytes == 8 { u64::from_ne_bytes([b; 8]) } else { u32::from_ne_bytes([b; 4]) as u64 };
        let and = |this: &mut Self, a: R, m: u64| {
            let d = this.gpr(sz);
            if sz == Size::D {
                this.emit(MInst::new(O::AND, sz).d(d).a(a).i(m as i32));
            } else {
                let t = this.gpr(sz);
                this.emit(MInst::movi(t, m));
                this.emit(MInst::new(O::AND, sz).d(d).a(a).b(t));
            }
            d
        };
        let bin = |this: &mut Self, op: O, a: R, b: Src| {
            let d = this.gpr(sz);
            this.emit(MInst::new(op, sz).d(d).a(a).src(b));
            d
        };
        // x - (x >> 1 & 55..), pairs, nibbles, then the sum of the bytes by a multiplication.
        let h = bin(self, O::SHR, a, Src::I(1));
        let h = and(self, h, rep(0x55));
        let x = bin(self, O::SUB, a, Src::R(h));
        let l = and(self, x, rep(0x33));
        let h = bin(self, O::SHR, x, Src::I(2));
        let h = and(self, h, rep(0x33));
        let x = bin(self, O::ADD, l, Src::R(h));
        let h = bin(self, O::SHR, x, Src::I(4));
        let x = bin(self, O::ADD, x, Src::R(h));
        let x = and(self, x, rep(0x0f));
        let p = if sz == Size::D {
            let p = self.gpr(sz);
            self.emit(MInst::new(O::IMULI, sz).d(p).a(x).i(0x0101_0101));
            p
        } else {
            let t = self.gpr(sz);
            self.emit(MInst::movi(t, rep(1)));
            bin(self, O::IMUL, x, Src::R(t))
        };
        bin(self, O::SHR, p, Src::I(8 * bytes as i32 - 8))
    }

    fn count_zeros(&mut self, v: Val, args: &[Val], leading: bool) -> Res {
        let ty = self.f.ty(v);
        let bits = ty.bits();
        let sz = wide(ty);
        let wbits = 8 * sz.bytes();
        let d = self.vreg_of(v);
        let poison = self.f.as_iconst(args[1]) == Some(1);
        if leading {
            if self.feat.has(Feat::LZCNT) {
                if bits == wbits {
                    let a = self.src_reg_or_mem(args[0], sz)?;
                    self.emit(MInst::new(O::LZCNT, sz).d(d).src(a));
                } else {
                    let a = self.zero_extended(args[0])?;
                    let t = self.gpr(Size::D);
                    self.emit(MInst::new(O::LZCNT, sz).d(t).b(a));
                    self.emit(MInst::new(O::SUB, Size::D).d(d).a(t).i((wbits - bits) as i32));
                }
                return Ok(());
            }
            let mut a = self.zero_extended_wide(args[0])?;
            if !poison && bits < 32 {
                // 2x + 1 is never zero, and has one bit more.
                let t = self.gpr(Size::D);
                self.emit(MInst::new(O::LEA, Size::D).d(t).mem(Addr { base: a, idx: a, scale: 0, disp: 1 }));
                a = t;
                let r = self.gpr(Size::D);
                self.emit(MInst::new(O::BSR, Size::D).d(r).b(a));
                let n = self.gpr(Size::D);
                self.emit(MInst::new(O::NEG, Size::D).d(n).a(r));
                self.emit(MInst::new(O::ADD, Size::D).d(d).a(n).i(bits as i32));
                return Ok(());
            }
            let r = self.gpr(sz);
            if !poison {
                let other = self.gpr(sz);
                self.emit(MInst::movi(other, 2 * bits as u64 - 1));
                let t = self.gpr(sz);
                self.emit(MInst::new(O::BSR, sz).d(t).b(a));
                self.emit(MInst::new(O::CMOV, sz).d(r).a(t).b(other).cc(Cc::E));
            } else {
                self.emit(MInst::new(O::BSR, sz).d(r).b(a));
            }
            self.emit(MInst::new(O::XOR, Size::D).d(d).a(r).i(bits as i32 - 1));
            return Ok(());
        }
        let mut a = if bits == wbits { self.src_reg_or_mem(args[0], sz)? } else { Src::R(self.reg(args[0])?) };
        if bits < 32 {
            // A bit right above stops the search.
            let Src::R(r) = a else { unreachable!() };
            if !poison || self.feat.has(Feat::BMI1) {
                let t = self.gpr(Size::D);
                self.emit(MInst::new(O::OR, Size::D).d(t).a(r).i(1 << bits));
                a = Src::R(t);
            }
            // tep bsf: the same bytes as tzcnt where it exists, faster there.
            self.emit(MInst::new(if self.feat.has(Feat::BMI1) { O::TZCNT } else { O::BSF }, Size::D).d(d).src(a));
            return Ok(());
        }
        if self.feat.has(Feat::BMI1) || poison {
            // Without BMI, `rep bsf` runs as tzcnt on processors that have it: the same result unless the input is zero.
            self.emit(MInst::new(O::TZCNT, sz).d(d).src(a));
            return Ok(());
        }
        let (t, z) = (self.gpr(sz), self.gpr(sz));
        self.emit(MInst::movi(z, bits as u64));
        self.emit(MInst::new(O::BSF, sz).d(t).src(a));
        self.emit(MInst::new(O::CMOV, sz).d(d).a(t).b(z).cc(Cc::E));
        Ok(())
    }

    fn bit_reverse(&mut self, v: Val, x: Val) -> Res {
        let ty = self.f.ty(v);
        let bits = ty.bits();
        let sz = wide(ty);
        let d = self.vreg_of(v);
        let mut a = self.reg(x)?;
        let bytes = sz.bytes();
        let rep = |b: u8| if bytes == 8 { u64::from_ne_bytes([b; 8]) } else { u32::from_ne_bytes([b; 4]) as u64 };
        if bits > 8 {
            let t = self.gpr(sz);
            self.emit(MInst::new(O::BSWAP, sz).d(t).a(a));
            a = t;
        }
        for (n, m) in [(4, 0x0f), (2, 0x33), (1, 0x55)] {
            // (x >> n & m) | (x & m) << n
            let (h, h2, l, s, r) = (self.gpr(sz), self.gpr(sz), self.gpr(sz), self.gpr(sz), self.gpr(sz));
            self.emit(MInst::new(O::SHR, sz).d(h).a(a).i(n));
            if sz == Size::D {
                self.emit(MInst::new(O::AND, sz).d(h2).a(h).i(rep(m) as i32));
                self.emit(MInst::new(O::AND, sz).d(l).a(a).i(rep(m) as i32));
            } else {
                let k = self.gpr(sz);
                self.emit(MInst::movi(k, rep(m)));
                self.emit(MInst::new(O::AND, sz).d(h2).a(h).b(k));
                self.emit(MInst::new(O::AND, sz).d(l).a(a).b(k));
            }
            self.emit(MInst::new(O::SHL, sz).d(s).a(l).i(n));
            self.emit(MInst::new(O::OR, sz).d(r).a(s).b(h2));
            a = r;
        }
        if bits == 16 {
            // The bytes ended up in the top half.
            self.emit(MInst::new(O::SHR, Size::D).d(d).a(a).i(16));
        } else {
            self.emit(MInst::copy(d, a));
        }
        Ok(())
    }

    // ---- the math library ----

    fn libcall(&mut self, v: Val, k: Intrinsic) -> Res {
        use Intrinsic::*;
        let ty = self.f.ty(v);
        let args = self.f.args(v);
        let fty = self.f.ty(args.first().copied().ok_or_else(|| format!("x64: {}", k.name()))?);
        let name = match k {
            Sin => "sin",
            Cos => "cos",
            Tan => "tan",
            Asin => "asin",
            Acos => "acos",
            Atan => "atan",
            Atan2 => "atan2",
            Sinh => "sinh",
            Cosh => "cosh",
            Tanh => "tanh",
            Pow => "pow",
            Exp => "exp",
            Exp2 => "exp2",
            Exp10 => "exp10",
            Log => "log",
            Log2 => "log2",
            Log10 => "log10",
            Floor => "floor",
            Ceil => "ceil",
            TruncF => "trunc",
            Rint => "rint",
            NearbyInt => "nearbyint",
            Round => "round",
            RoundEven => "roundeven",
            LRint => "lrint",
            LLRint => "llrint",
            LRound => "lround",
            LLRound => "llround",
            Fma => "fma",
            Ldexp => "ldexp",
            MinNum | MinimumNum => "fmin",
            MaxNum | MaximumNum => "fmax",
            Powi => if fty == Ty::F32 { "__powisf2" } else { "__powidf2" },
            _ => return Err(format!("x64: {} on {ty:?}", k.name())),
        };
        if !matches!(fty, Ty::F32 | Ty::F64) {
            return Err(format!("x64: {} on {fty:?}", k.name()));
        }
        let d = self.vreg_of(v);
        let mut regs = Vec::new();
        for &a in args {
            regs.push(self.reg(a)?);
        }
        let name = if fty == Ty::F32 && k != Powi { format!("{name}f") } else { name.to_string() };
        self.runtime(name.as_bytes(), &regs, Some(d));
        Ok(())
    }
}

/// The mode of the SSE4.1 rounding instructions.
pub(super) fn rounding(k: Intrinsic) -> i32 {
    match k {
        Intrinsic::Floor => 9,
        Intrinsic::Ceil => 10,
        Intrinsic::TruncF => 11,
        Intrinsic::RoundEven => 8,
        Intrinsic::Rint => 4,
        _ => 12,
    }
}
