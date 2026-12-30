//! x86_fp80 values: each one lives in memory, the x87 stack is empty between instructions.
use super::*;
use zeus_obj::{X87, X87m, X87z};

/// Field number of the place where the predecessors leave a phi.
const PHI_IN: u32 = NONE - 1;
const WHOLE: u32 = NONE;

impl Isel<'_> {
    fn x87_place(&mut self, v: Val, field: u32) -> Addr {
        let next = self.m.alloca_size.next_multiple_of(16);
        let at = *self.s.x87.entry((v.0, field)).or_insert(next as i32);
        if at == next as i32 {
            self.m.alloca_size = next + 16;
        }
        Addr::base(R::FRAME, at)
    }
    fn x87_slot(&mut self, v: Val) -> Addr {
        let i = self.f.inst(v);
        if i.op == Op::ExtractValue {
            let from = self.origin_agg(i.va());
            return self.x87_place(from, i.b);
        }
        self.x87_place(v, WHOLE)
    }
    fn x87_temp(&mut self) -> Addr {
        // One for all: nothing stays in it from one instruction to the next.
        self.x87_place(Val::NONE, 0)
    }
    fn x87_mem(&mut self, op: X87m, a: Addr) {
        let store = matches!(
            op,
            X87m::Fstp80 | X87m::Fstp64 | X87m::Fstp32 | X87m::Fistp16 | X87m::Fistp32 | X87m::Fistp64 | X87m::Fnstcw
        );
        let mut i = MInst::new(if store { O::X87ST } else { O::X87LD }, Size::Q).mem(a);
        i.imm = op as i32;
        self.emit(i);
    }
    fn x87_op(&mut self, op: X87, st: i32) {
        let mut i = MInst::new(O::X87OP, Size::Q);
        (i.imm, i.disp) = (op as i32, st);
        self.emit(i);
    }
    fn x87_zero_op(&mut self, op: X87z) {
        let mut i = MInst::new(O::X87OP, Size::Q);
        i.imm = 1000 + op as i32;
        self.emit(i);
    }
    /// Pushes a value on the stack.
    pub(super) fn x87_push(&mut self, v: Val) -> Res {
        let mut v = v;
        while self.f.op(v) == Op::Freeze {
            v = self.f.inst(v).va();
        }
        let i = *self.f.inst(v);
        match i.op {
            Op::Zero | Op::Undef | Op::Poison => self.x87_zero_op(X87z::Fldz),
            Op::WConst => {
                let mut b = self.f.const_bytes(v).unwrap();
                if b[..] == [0, 0, 0, 0, 0, 0, 0, 0x80, 0xff, 0x3f] {
                    self.x87_zero_op(X87z::Fld1);
                    return Ok(());
                }
                b.resize(16, 0);
                let a = self.pool(&b);
                self.x87_mem(X87m::Fld80, a);
            }
            _ => {
                let a = self.x87_slot(v);
                self.x87_mem(X87m::Fld80, a);
            }
        }
        Ok(())
    }
    pub(super) fn x87_pop(&mut self, a: Addr) {
        self.x87_mem(X87m::Fstp80, a);
    }
    /// Operand of inline assembly: any float type.
    pub(super) fn x87_push_any(&mut self, v: Val) -> Res {
        let ty = self.f.ty(v);
        if ty == Ty::F80 {
            return self.x87_push(v);
        }
        let t = self.x87_temp();
        let a = self.reg(v)?;
        let l = self.load_op(ty, true);
        self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(a).mem(t));
        self.x87_mem(if ty == Ty::F32 { X87m::Fld32 } else { X87m::Fld64 }, t);
        Ok(())
    }
    pub(super) fn x87_asm_result(&mut self, v: Val, field: u32, ty: Ty) -> Res {
        if ty == Ty::F80 {
            return self.x87_result(v, field, field != NONE);
        }
        let d = if field != NONE { self.field(v, field) } else { Some(self.s.vmap[v.ix()]).filter(|r| r.is_some()) };
        let Some(d) = d else {
            self.x87_drop();
            return Ok(());
        };
        let t = self.x87_temp();
        self.x87_mem(if ty == Ty::F32 { X87m::Fstp32 } else { X87m::Fstp64 }, t);
        let l = self.load_op(ty, true);
        self.emit(l.d(d).mem(t));
        Ok(())
    }
    pub(super) fn x87_drop(&mut self) {
        self.x87_op(X87::Fstp, 0);
    }
    pub(super) fn x87_param(&mut self, v: Val, at: i32) {
        self.x87_mem(X87m::Fld80, Addr::base(R::INARG, at));
        let a = self.x87_slot(v);
        self.x87_pop(a);
    }
    /// Takes a result of a call off the stack.
    pub(super) fn x87_result(&mut self, v: Val, field: u32, agg: bool) -> Res {
        let a = self.x87_place(v, if agg { field } else { WHOLE });
        self.x87_pop(a);
        Ok(())
    }
    pub(super) fn x87_store(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let a = self.addr(i.vb())?;
        self.x87_push(i.va())?;
        self.x87_pop(a);
        Ok(())
    }

    fn x87_phis(&self, b: Block) -> Vec<Val> {
        let mut out = Vec::new();
        let mut v = self.f.first(b);
        while v.is_some() && self.f.op(v) == Op::Phi {
            if self.f.ty(v) == Ty::F80 && self.s.uses[v.ix()] > 0 {
                out.push(v);
            }
            v = self.f.next(v);
        }
        out
    }
    pub(super) fn has_x87_phi(&self, b: Block) -> bool {
        !self.x87_phis(b).is_empty()
    }
    /// Leaves the inputs of the phis of `to` where their block picks them up.
    pub(super) fn x87_phi_args(&mut self, from: Block, to: Block) -> Res {
        for p in self.x87_phis(to) {
            let v = self.f.phi_from(p, from).ok_or("x64: phi without an entry for a predecessor")?;
            self.x87_push(v)?;
            let a = self.x87_place(p, PHI_IN);
            self.x87_pop(a);
        }
        Ok(())
    }
    pub(super) fn x87_phi(&mut self, v: Val) -> Res {
        if self.s.uses[v.ix()] > 0 {
            let a = self.x87_place(v, PHI_IN);
            self.x87_mem(X87m::Fld80, a);
            let a = self.x87_slot(v);
            self.x87_pop(a);
        }
        Ok(())
    }

    /// An instruction whose result is an x86_fp80.
    pub(super) fn x87_inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let to = |this: &mut Self| {
            let a = this.x87_slot(v);
            this.x87_pop(a);
        };
        match i.op {
            Op::FAdd | Op::FSub | Op::FMul | Op::FDiv => {
                self.x87_push(i.va())?;
                self.x87_push(i.vb())?;
                self.x87_op(
                    match i.op {
                        Op::FAdd => X87::Faddp,
                        Op::FSub => X87::Fsubp,
                        Op::FMul => X87::Fmulp,
                        _ => X87::Fdivp,
                    },
                    1,
                );
                to(self);
            }
            Op::FRem => self.x87_call(b"fmodl", &[i.va(), i.vb()], v)?,
            Op::FNeg => {
                self.x87_push(i.va())?;
                self.x87_zero_op(X87z::Fchs);
                to(self);
            }
            Op::Freeze => {
                self.x87_push(i.va())?;
                to(self);
            }
            Op::Load => {
                let a = self.addr(i.va())?;
                self.x87_mem(X87m::Fld80, a);
                to(self);
            }
            // Its place is already that of the field.
            Op::ExtractValue => {}
            Op::Call => self.call(v)?,
            Op::Asm => self.inline_asm(v)?,
            Op::Select => {
                // Chooses between two addresses.
                let (a, b) = (self.x87_address(i.vb())?, self.x87_address(i.vc())?);
                let p = self.gpr(Size::Q);
                match self.flags_of(i.va())? {
                    Cond::Cc(cc) => self.emit(MInst::new(O::CMOV, Size::Q).d(p).a(b).b(a).cc(cc)),
                    Cond::Const(c) => self.emit(MInst::copy(p, if c { a } else { b })),
                    k => {
                        // Oeq: a unless NE or P. Une: a if NE or P.
                        let (x, y) = if k == Cond::Oeq { (a, b) } else { (b, a) };
                        let t = self.gpr(Size::Q);
                        self.emit(MInst::new(O::CMOV, Size::Q).d(t).a(x).b(y).cc(Cc::Ne));
                        self.emit(MInst::new(O::CMOV, Size::Q).d(p).a(t).b(y).cc(Cc::P));
                    }
                }
                self.x87_mem(X87m::Fld80, Addr::base(p, 0));
                to(self);
            }
            Op::FpExt => {
                let ty = self.f.ty(i.va());
                let t = self.x87_temp();
                let a = self.reg(i.va())?;
                let l = self.load_op(ty, true);
                self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(a).mem(t));
                self.x87_mem(if ty == Ty::F32 { X87m::Fld32 } else { X87m::Fld64 }, t);
                to(self);
            }
            Op::SiToFp | Op::UiToFp => {
                let bits = self.f.ty(i.va()).bits();
                let t = self.x87_temp();
                let signed = i.op == Op::SiToFp;
                if signed {
                    let a = self.sign_extended(i.va(), Size::D)?;
                    self.emit(MInst::new(O::ST, wide(self.f.ty(i.va()))).a(a).mem(t));
                    self.x87_mem(if bits == 64 { X87m::Fild64 } else { X87m::Fild32 }, t);
                } else {
                    let a = self.zero_extended(i.va())?;
                    self.emit(MInst::new(O::ST, Size::Q).a(a).mem(t));
                    self.x87_mem(X87m::Fild64, t);
                    if bits == 64 {
                        // Read as negative: 2^64 is missing.
                        let mut c = 0f32.to_le_bytes().to_vec();
                        c.extend_from_slice(&18446744073709551616f32.to_le_bytes());
                        let p = self.pool(&c);
                        let (b, s) = (self.gpr(Size::Q), self.gpr(Size::Q));
                        self.emit(MInst::new(O::LEA, Size::Q).d(b).mem(p));
                        self.emit(MInst::new(O::SHR, Size::Q).d(s).a(a).i(63));
                        self.x87_mem(X87m::Fadd32, Addr { base: b, idx: s, scale: 2, disp: 0 });
                    }
                }
                to(self);
            }
            Op::Intrin => {
                let args = self.f.args(v);
                match Intrinsic::from(i.sub) {
                    Intrinsic::Fabs | Intrinsic::Sqrt | Intrinsic::Rint | Intrinsic::NearbyInt => {
                        self.x87_push(args[0])?;
                        self.x87_zero_op(match Intrinsic::from(i.sub) {
                            Intrinsic::Fabs => X87z::Fabs,
                            Intrinsic::Sqrt => X87z::Fsqrt,
                            _ => X87z::Frndint,
                        });
                        to(self);
                    }
                    Intrinsic::FpBarrier => {
                        self.x87_push(args[0])?;
                        to(self);
                    }
                    Intrinsic::FMulAdd => {
                        self.x87_push(args[0])?;
                        self.x87_push(args[1])?;
                        self.x87_op(X87::Fmulp, 1);
                        self.x87_push(args[2])?;
                        self.x87_op(X87::Faddp, 1);
                        to(self);
                    }
                    k => {
                        let name = match k {
                            Intrinsic::Copysign => "copysignl",
                            Intrinsic::Floor => "floorl",
                            Intrinsic::Ceil => "ceill",
                            Intrinsic::TruncF => "truncl",
                            Intrinsic::Round => "roundl",
                            Intrinsic::RoundEven => "roundevenl",
                            Intrinsic::Fma => "fmal",
                            Intrinsic::Sin => "sinl",
                            Intrinsic::Cos => "cosl",
                            Intrinsic::Tan => "tanl",
                            Intrinsic::Pow => "powl",
                            Intrinsic::Exp => "expl",
                            Intrinsic::Exp2 => "exp2l",
                            Intrinsic::Log => "logl",
                            Intrinsic::Log2 => "log2l",
                            Intrinsic::Log10 => "log10l",
                            Intrinsic::MinNum => "fminl",
                            Intrinsic::MaxNum => "fmaxl",
                            k => return Err(format!("x64: {} on x86_fp80", k.name())),
                        };
                        if args.iter().any(|&a| self.f.ty(a) != Ty::F80) {
                            return Err(format!("x64: {} on x86_fp80", k.name()));
                        }
                        self.x87_call(name.as_bytes(), args, v)?;
                    }
                }
            }
            op => return Err(format!("x64: {op:?} on x86_fp80")),
        }
        Ok(())
    }
    /// The address of the memory that holds a value.
    fn x87_address(&mut self, v: Val) -> Res<R> {
        let d = self.gpr(Size::Q);
        let a = if self.f.op(v).is_const() {
            let mut b = self.f.const_bytes(v).unwrap_or_else(|| vec![0; 10]);
            b.resize(16, 0);
            self.pool(&b)
        } else {
            let mut v = v;
            while self.f.op(v) == Op::Freeze {
                v = self.f.inst(v).va();
            }
            self.x87_slot(v)
        };
        self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(a));
        Ok(d)
    }
    fn x87_call(&mut self, name: &[u8], args: &[Val], v: Val) -> Res {
        for (k, &a) in args.iter().enumerate() {
            self.x87_push(a)?;
            self.x87_pop(Addr::base(R::ARGS, 16 * k as i32));
        }
        self.m.args_size = self.m.args_size.max(16 * args.len() as u32);
        self.runtime(name, &[], None);
        let a = self.x87_slot(v);
        self.x87_pop(a);
        Ok(())
    }

    /// Flags of a comparison, as ucomisd would set them.
    pub(super) fn x87_cmp(&mut self, v: Val) -> Res<Cond> {
        let i = *self.f.inst(v);
        let p = i.fpred();
        let swap = matches!(p, FPred::Olt | FPred::Ole | FPred::Ugt | FPred::Uge);
        let (x, y) = if swap { (i.vb(), i.va()) } else { (i.va(), i.vb()) };
        let c = match p {
            FPred::False => return Ok(Cond::Const(false)),
            FPred::True => return Ok(Cond::Const(true)),
            FPred::Oeq => Cond::Oeq,
            FPred::Une => Cond::Une,
            FPred::Ueq => Cond::Cc(Cc::E),
            FPred::One => Cond::Cc(Cc::Ne),
            FPred::Ord => Cond::Cc(Cc::Np),
            FPred::Uno => Cond::Cc(Cc::P),
            FPred::Ogt | FPred::Olt => Cond::Cc(Cc::A),
            FPred::Oge | FPred::Ole => Cond::Cc(Cc::Ae),
            FPred::Ult | FPred::Ugt => Cond::Cc(Cc::B),
            FPred::Ule | FPred::Uge => Cond::Cc(Cc::Be),
        };
        self.x87_push(y)?;
        self.x87_push(x)?;
        self.x87_op(X87::Fucomip, 1);
        // Pops the other one; flags stay.
        self.x87_op(X87::Fstp, 0);
        Ok(c)
    }

    /// Conversions from x86_fp80.
    pub(super) fn x87_convert(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let d = self.vreg_of(v);
        let t = self.x87_temp();
        match i.op {
            Op::FpTrunc => {
                self.x87_push(i.va())?;
                self.x87_mem(if i.ty == Ty::F32 { X87m::Fstp32 } else { X87m::Fstp64 }, t);
                let l = self.load_op(i.ty, true);
                self.emit(l.d(d).mem(t));
                Ok(())
            }
            Op::FpToSi | Op::FpToUi => {
                let bits = i.ty.bits();
                let big = i.op == Op::FpToUi && bits == 64;
                let mut high = R::NONE;
                if big {
                    // 2^63 less when it does not fit in a signed integer.
                    let mut c = 0f32.to_le_bytes().to_vec();
                    c.extend_from_slice(&9223372036854775808f32.to_le_bytes());
                    let p = self.pool(&c);
                    let zero = self.gpr(Size::D);
                    high = self.gpr(Size::D);
                    let b = self.gpr(Size::Q);
                    self.emit(MInst::movi(zero, 0));
                    self.emit(MInst::new(O::LEA, Size::Q).d(b).mem(p));
                    self.x87_mem(X87m::Fld32, p.offset(4));
                    self.x87_push(i.va())?;
                    self.x87_op(X87::Fucomip, 1);
                    self.x87_op(X87::Fstp, 0);
                    self.emit(MInst::new(O::SETCC, Size::B).d(high).a(zero).cc(Cc::Ae));
                    self.x87_push(i.va())?;
                    self.x87_mem(X87m::Fsub32, Addr { base: b, idx: high, scale: 2, disp: 0 });
                } else {
                    self.x87_push(i.va())?;
                }
                // Rounding towards zero takes another control word.
                let (w, n) = (self.gpr(Size::D), self.gpr(Size::D));
                self.x87_mem(X87m::Fnstcw, t.offset(8));
                self.emit(MInst::new(O::MOVZX, Size::W).d(w).mem(t.offset(8)));
                self.emit(MInst::new(O::OR, Size::D).d(n).a(w).i(0x0c00));
                self.emit(MInst::new(O::ST, Size::W).a(n).mem(t.offset(10)));
                self.x87_mem(X87m::Fldcw, t.offset(10));
                self.x87_mem(X87m::Fistp64, t);
                self.x87_mem(X87m::Fldcw, t.offset(8));
                if big {
                    let (r, s) = (self.gpr(Size::Q), self.gpr(Size::Q));
                    self.emit(MInst::new(O::LD, Size::Q).d(r).mem(t));
                    self.emit(MInst::new(O::SHL, Size::Q).d(s).a(high).i(63));
                    self.emit(MInst::new(O::XOR, Size::Q).d(d).a(r).b(s));
                } else {
                    self.emit(MInst::new(O::LD, wide(i.ty)).d(d).mem(t));
                }
                Ok(())
            }
            _ => Err(format!("x64: {:?} from x86_fp80", i.op)),
        }
    }
}
