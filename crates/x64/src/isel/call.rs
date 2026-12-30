//! Calling conventions: arguments, calls, returns, tail calls, variadic functions. System V, and what differs from it: Windows' (`ms_abi`), `preserve_none`, `preserve_most`,
//! `regcall`.
use super::*;

const GP: [u8; 6] = [7, 6, 2, 1, 8, 9];
/// Windows: the n-th argument is in the n-th of these, or in xmm n.
const WIN: [u8; 4] = [1, 2, 8, 9];
/// Bytes that a caller leaves there for the callee to put its register arguments in.
const HOME: i32 = 32;
/// `preserve_none`: first those that ordinary functions give back, so that calling them destroys no argument. Not rbx (nobody's), r10 (`nest`) nor rbp.
const NONE_GP: [u8; 12] = [12, 13, 14, 15, 7, 6, 2, 1, 8, 9, 11, 0];
/// `regcall`, for arguments and for results.
const REG_GP: [u8; 11] = [0, 1, 2, 7, 6, 8, 9, 12, 13, 14, 15];

/// Where an argument goes.
#[derive(Copy, Clone, PartialEq, Debug)]
enum Loc {
    Reg(u8),
    /// Offset in the argument area.
    Stack(i32),
    /// Copied there, that many bytes.
    ByVal(i32, u32),
}

/// Hands out argument registers in order.
struct Assign {
    cc: CallConv,
    /// Integer registers given.
    taken: Mask,
    gp: usize,
    fp: u8,
    /// Arguments so far, on Windows.
    n: usize,
    stack: i32,
    /// Largest alignment asked for.
    align: i32,
}

impl Assign {
    fn new(cc: CallConv) -> Assign {
        Assign { cc, taken: 0, gp: 0, fp: 0, n: 0, stack: if cc == CallConv::Win64 { HOME } else { 0 }, align: 16 }
    }
    fn stack(&mut self, size: i32, align: i32) -> i32 {
        self.align = self.align.max(align);
        let at = (self.stack + align - 1) & -align;
        self.stack = at + ((size + 7) & !7);
        at
    }
    fn first_of(&mut self, regs: &[u8]) -> Option<Loc> {
        let &r = regs.iter().find(|&&r| self.taken >> r & 1 == 0)?;
        self.taken |= 1 << r;
        Some(Loc::Reg(r))
    }
    fn next(&mut self, ty: Ty, p: Param) -> Loc {
        if p.attrs.has(ParamAttr::NEST) {
            return Loc::Reg(10);
        }
        let (xmm, size) = class_of(ty);
        if self.cc == CallConv::Win64 {
            let n = self.n;
            self.n += 1;
            if n >= 4 {
                return Loc::Stack(self.stack(8, 8));
            }
            return Loc::Reg(if xmm { 16 + n as u8 } else { WIN[n] });
        }
        if p.attrs.has(ParamAttr::BYVAL) {
            let align = (1i32 << p.align).max(8);
            return Loc::ByVal(self.stack(p.size as i32, align), p.size);
        }
        if ty == Ty::F80 {
            return Loc::Stack(self.stack(16, 16));
        }
        if xmm {
            if self.fp < if self.cc == CallConv::RegCall { 16 } else { 8 } {
                self.fp += 1;
                return Loc::Reg(15 + self.fp);
            }
            let n = (1i32 << size).max(8);
            return Loc::Stack(self.stack(n, n));
        }
        // The first half of an i128.
        let align = if ty == Ty::I64 && p.align == 4 { 16 } else { 8 };
        match self.cc {
            // (Narrower ones are extended first, and then go by the rules of C among the registers left.)
            CallConv::PreserveNone => {
                let list = if ty.is_ptr() || ty.bits() >= 32 { &NONE_GP[..] } else { &GP[..] };
                return self.first_of(list).unwrap_or_else(|| Loc::Stack(self.stack(8, align)));
            }
            CallConv::RegCall => return self.first_of(&REG_GP).unwrap_or_else(|| Loc::Stack(self.stack(8, align))),
            _ => {}
        }
        // An i128 in two halves: both in registers, or both on the stack at a multiple of 16.
        if ty == Ty::I64 && p.align == 4 && self.gp >= 5 {
            self.gp = 6;
            return Loc::Stack(self.stack(8, 16));
        }
        if self.gp < 6 {
            self.gp += 1;
            return Loc::Reg(GP[self.gp - 1]);
        }
        Loc::Stack(self.stack(8, 8))
    }
}

/// Registers for the fields of a result, in order.
fn result_regs(types: &Types, cc: CallConv, ty: Ty) -> Res<Vec<(Ty, u8)>> {
    let mut out = Vec::new();
    if ty.is_void() {
        return Ok(out);
    }
    let mut leaves = Vec::new();
    types.leaves(ty, 0, &mut leaves);
    let (mut gp, mut fp, mut st) = (0, 0u8, 0u8);
    for (t, _) in leaves {
        let r = if t == Ty::F80 {
            st += 1;
            // Not registers of the allocator: st0, st1.
            32 + st - 1
        } else if class_of(t).0 {
            fp += 1;
            15 + fp
        } else {
            gp += 1;
            (if cc == CallConv::RegCall { &REG_GP[..] } else { &[0, 2, 1] }).get(gp - 1).copied().ok_or("x64: result of more than 3 integer registers")?
        };
        if fp > if cc == CallConv::RegCall { 16 } else { 4 } || st > 2 {
            return Err("x64: result too big for registers".into());
        }
        out.push((t, r));
    }
    Ok(out)
}

/// The conventions that hand out arguments as C does.
fn like_c(cc: CallConv) -> bool {
    matches!(cc, CallConv::C | CallConv::Fast | CallConv::Cold | CallConv::Tail | CallConv::PreserveMost)
}
fn check_cc(sig: &Sig, args: impl Iterator<Item = Ty>) -> Res {
    if like_c(sig.cc) {
        return Ok(());
    }
    match sig.cc {
        CallConv::Win64 => {
            for (k, ty) in args.enumerate() {
                if ty == Ty::F80 || ty.is_vec() || ty == Ty::F128 || sig.attr(k).attrs.has(ParamAttr::BYVAL) {
                    return Err(format!("x64: ms_abi with an argument of type {ty:?}"));
                }
            }
        }
        CallConv::PreserveNone | CallConv::RegCall if !sig.vararg => {}
        cc => return Err(format!("x64: calling convention {cc:?}")),
    }
    Ok(())
}
/// The registers that a function gives back as they were.
fn kept(types: &Types, sig: &Sig) -> Res<Mask> {
    const WIN_XMMS: Mask = 0xffc0_0000;
    let mut own = match sig.cc {
        CallConv::PreserveNone => return Ok(1 << 5),
        CallConv::Win64 => CALLEE_SAVED | 1 << 7 | 1 << 6 | WIN_XMMS,
        // All but r11, and the result.
        CallConv::PreserveMost => GPRS & !(1 << 4 | 1 << 11),
        // Its arguments are its own.
        CallConv::RegCall => {
            let mut a = Assign::new(sig.cc);
            let mine = (sig.params.iter().enumerate()).fold(0, |m, (k, &ty)| if let Loc::Reg(r) = a.next(ty, sig.attr(k)) { m | 1 << r } else { m });
            (CALLEE_SAVED | 0xff00_0000) & !mine
        }
        _ => return Ok(CALLEE_SAVED),
    };
    for (_, r) in result_regs(types, sig.cc, sig.ret)? {
        own &= !(1u32.checked_shl(r as u32).unwrap_or(0));
    }
    Ok(own)
}

impl Isel<'_> {
    // ---- callee side ----

    /// Does parameter `k` come zero-extended? (Windows and `regcall` pass a small number in a small register: nothing is said of what is above.)
    pub(super) fn comes_extended(&self, k: usize) -> bool {
        self.sig.attr(k).attrs.has(ParamAttr::ZEXT) && !matches!(self.sig.cc, CallConv::Win64 | CallConv::RegCall)
    }

    /// Places the parameters: which registers come in, what is on the stack.
    pub(super) fn arguments(&mut self) -> Res {
        check_cc(self.sig, self.sig.params.iter().copied())?;
        self.m.kept = kept(&self.ctx.types, self.sig)?;
        self.m.special = !like_c(self.sig.cc) && self.sig.cc != CallConv::PreserveNone || self.sig.cc == CallConv::PreserveMost;
        let mut live = 0;
        let mut a = Assign::new(self.sig.cc);
        for (k, &ty) in self.sig.params.iter().enumerate() {
            if let Loc::Reg(r) = a.next(ty, self.sig.attr(k)) {
                live |= 1 << r;
            }
        }
        // (A naked function saves nothing: what it does with its arguments is up to its assembly.)
        let vararg = self.sig.vararg && !self.f.attrs.has(FnAttr::NAKED);
        let win = self.sig.cc == CallConv::Win64;
        if vararg && win {
            live |= WIN.iter().fold(0, |m, r| m | 1 << r);
        } else if vararg {
            live |= 1 | ARG_GPRS | ARG_XMMS;
        }
        let entry = self.s.mb[self.f.entry().ix()] as usize;
        self.s.blocks[entry].live_in = live;
        if vararg && win {
            self.va = Some(VaInfo { save: NONE as i32, gp: 0, fp: 0, stack: 8 * a.n as i32 });
        } else if vararg {
            let save = self.m.alloca_size as i32;
            self.m.alloca_size += 176;
            self.va = Some(VaInfo { save, gp: 8 * a.gp as u32, fp: 48 + 16 * a.fp as u32, stack: a.stack });
        }
        Ok(())
    }
    /// The code that receives them, at the top of the entry block.
    pub(super) fn entry(&mut self) -> Res {
        if self.va.is_some() && self.sig.cc == CallConv::Win64 {
            // Register arguments next to those on the stack: a va_list is a pointer that walks. (A float came in both kinds of registers.)
            for (k, r) in WIN.into_iter().enumerate() {
                self.emit(MInst::new(O::ST, Size::Q).a(R::phys(r)).mem(Addr::base(R::INARG, 8 * k as i32)));
            }
        } else if let Some(va) = self.va {
            let mut i = MInst::new(O::VASAVE, Size::Q);
            (i.disp, i.imm) = (va.save, 1);
            self.emit(i);
        }
        let mut a = Assign::new(self.sig.cc);
        let mut pairs = Vec::new();
        let mut fix = Vec::new();
        let mut loads = Vec::new();
        for (k, &ty) in self.sig.params.iter().enumerate() {
            let p = self.sig.attr(k);
            let loc = a.next(ty, p);
            let r = self.s.vmap[k];
            if ty == Ty::F80 {
                if self.s.uses[k] > 0 {
                    let Loc::Stack(at) = loc else { unreachable!() };
                    self.x87_param(Val(k as u32), at);
                }
                continue;
            }
            if r.is_none() {
                continue;
            }
            match loc {
                Loc::Reg(p0) => {
                    if ty == Ty::I1 && !self.comes_extended(k) {
                        let t = self.gpr(Size::D);
                        pairs.push((t, R::phys(p0)));
                        fix.push(MInst::new(O::AND, Size::D).d(r).a(t).i(1));
                    } else {
                        pairs.push((r, R::phys(p0)));
                    }
                }
                Loc::Stack(at) => loads.push((r, ty, at, k)),
                Loc::ByVal(at, _) => loads.push((r, Ty::VOID, at, k)),
            }
        }
        // (The pointer to the result comes back in rax: kept in its own register until each return.)
        self.pcopy(&pairs);
        for i in fix {
            self.emit(i);
        }
        for (r, ty, at, k) in loads {
            let m = Addr::base(R::INARG, at);
            if ty.is_void() {
                let i = MInst::new(O::LEA, Size::Q).d(r).mem(m);
                self.remat(r, i);
                self.emit(i);
            } else if class_of(ty).0 {
                let i = self.load_op(ty, true).d(r).mem(m);
                self.remat(r, i);
                self.emit(i);
            } else if ty == Ty::I1 && self.comes_extended(k) {
                self.emit(MInst::new(O::MOVZX, Size::B).d(r).mem(m));
            } else if ty == Ty::I1 {
                let t = self.gpr(Size::D);
                self.emit(MInst::new(O::MOVZX, Size::B).d(t).mem(m));
                self.emit(MInst::new(O::AND, Size::D).d(r).a(t).i(1));
            } else {
                let i = MInst::new(O::LD, if ty.bits() <= 32 { Size::D } else { Size::Q }).d(r).mem(m);
                self.remat(r, i);
                self.emit(i);
            }
        }
        Ok(())
    }

    pub(super) fn va_start(&mut self, list: Val) -> Res {
        let va = self.va.ok_or("x64: va_start in a function without variable arguments")?;
        let a = self.addr(list)?;
        if self.sig.cc == CallConv::Win64 {
            let t = self.gpr(Size::Q);
            self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(Addr::base(R::INARG, va.stack)));
            self.emit(MInst::new(O::ST, Size::Q).a(t).mem(a));
            return Ok(());
        }
        self.emit(MInst::new(O::ST, Size::D).mem(a).i(va.gp as i32));
        self.emit(MInst::new(O::ST, Size::D).mem(a.offset(4)).i(va.fp as i32));
        let (t, u) = (self.gpr(Size::Q), self.gpr(Size::Q));
        self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(Addr::base(R::INARG, va.stack)));
        self.emit(MInst::new(O::ST, Size::Q).a(t).mem(a.offset(8)));
        self.emit(MInst::new(O::LEA, Size::Q).d(u).mem(Addr::base(R::FRAME, va.save)));
        self.emit(MInst::new(O::ST, Size::Q).a(u).mem(a.offset(16)));
        Ok(())
    }

    pub(super) fn ret(&mut self, i: &Inst) -> Res {
        let mut mask = 0;
        let mut ymm = false;
        if i.va().is_some() {
            let mut fields = Vec::new();
            let regs = result_regs(&self.ctx.types, self.sig.cc, self.f.ty(i.va()))?;
            self.fields_of(i.va(), regs.len(), &mut fields)?;
            let mut pairs = Vec::new();
            let mut consts = Vec::new();
            let mut st = Vec::new();
            for (&(ty, r), &v) in regs.iter().zip(&fields) {
                if r >= 32 {
                    st.push(v);
                    continue;
                }
                // (Extensions go by the type of the value itself, not of what it is another name for.)
                let whole = v;
                let v = self.origin(v);
                mask |= 1 << r;
                ymm |= class_of(ty).1 == 5;
                if matches!(self.f.op(v), Op::Undef | Op::Poison) {
                    self.emit(MInst::new(O::UNDEF, Size::D).d(R::phys(r)));
                    continue;
                }
                if self.f.op(v) == Op::Zero && self.f.ty(v).is_agg() {
                    consts.push(if r >= 16 { MInst::new(O::VZERO, Size::D).d(R::phys(r)) } else { MInst::movi(R::phys(r), 0) });
                    continue;
                }
                let attrs = self.sig.ret_attr.attrs;
                if ty.is_int() && ty.bits() < 32 && (attrs.has(ParamAttr::SEXT) || ty != Ty::I1 && attrs.has(ParamAttr::ZEXT)) && regs.len() == 1 {
                    let x = if attrs.has(ParamAttr::ZEXT) { self.zero_extended(whole)? } else { self.sign_extended(whole, Size::D)? };
                    pairs.push((R::phys(r), x));
                    continue;
                }
                self.pass(v, R::phys(r), &mut pairs, &mut consts)?;
            }
            // Deepest first.
            for v in st.into_iter().rev() {
                self.x87_push(v)?;
            }
            self.pcopy(&pairs);
            for c in consts {
                self.emit(c);
            }
        } else if let Some(k) = (0..self.f.nparams as usize).find(|&k| self.sig.attr(k).attrs.has(ParamAttr::SRET))
            && !self.f.attrs.has(FnAttr::NAKED)
        {
            let r = self.reg(Val(k as u32))?;
            self.pcopy(&[(R::phys(0), r)]);
            mask = 1;
        }
        let mut r = MInst::new(O::RET, Size::Q);
        r.disp = mask as i32;
        if ymm {
            r = r.fl(MFl::Y);
        }
        self.emit(r);
        Ok(())
    }
    /// The values of the fields of an aggregate made by InsertValue, or the value itself.
    fn fields_of(&mut self, v: Val, n: usize, out: &mut Vec<Val>) -> Res {
        if !self.f.ty(v).is_agg() {
            out.push(v);
            return Ok(());
        }
        out.resize(n, Val::NONE);
        let mut v = v;
        loop {
            let i = self.f.inst(v);
            match i.op {
                Op::InsertValue => {
                    if out[i.c as usize].is_none() {
                        out[i.c as usize] = i.vb();
                    }
                    v = i.va();
                }
                Op::Freeze => v = i.va(),
                Op::AggConst => {
                    for (k, o) in out.iter_mut().enumerate() {
                        if o.is_none() {
                            *o = self.f.extra_vals(i.a, i.b)[k];
                        }
                    }
                    return Ok(());
                }
                Op::Undef | Op::Poison | Op::Zero => {
                    if out.iter().any(|o| o.is_none()) {
                        out.iter_mut().filter(|o| o.is_none()).for_each(|o| *o = v);
                    }
                    return Ok(());
                }
                op => return Err(format!("x64: aggregate made by {op:?} returned")),
            }
        }
    }
    /// Puts a value in an argument register: as a copy with the others, or by itself right after if it is a constant.
    fn pass(&mut self, v: Val, to: R, pairs: &mut Vec<(R, R)>, consts: &mut Vec<MInst>) -> Res {
        let v = self.origin(v);
        let i = *self.f.inst(v);
        if i.op == Op::Undef || i.op == Op::Poison {
            consts.push(MInst::new(O::UNDEF, Size::D).d(to));
            return Ok(());
        }
        let stack = i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC) && i.sub <= 4;
        if i.op.is_const() || stack {
            let n = self.s.seq.len();
            let nv = self.m.vregs.len();
            let r = if stack { self.reg(v)? } else { self.materialize(v)? };
            if self.s.seq.len() == n + 1 && self.s.seq[n].d == r {
                let i = self.s.seq.pop().unwrap().d(to);
                // Its register is not needed after all.
                if self.m.vregs.len() == nv + 1 {
                    let x = self.m.vregs.pop().unwrap();
                    if x.remat as usize == self.m.remat.len() && x.remat != 0 {
                        self.m.remat.pop();
                    }
                }
                consts.push(i);
                return Ok(());
            }
            pairs.push((to, r));
            return Ok(());
        }
        let r = self.reg(v)?;
        pairs.push((to, r));
        Ok(())
    }

    // ---- caller side ----

    /// An argument in a register, extended to 32 bits as its attributes promise to the callee.
    fn pass_extended(&mut self, x: Val, p: Param, to: R, pairs: &mut Vec<(R, R)>, consts: &mut Vec<MInst>) -> Res {
        if let (Some(c), true) = (self.f.as_sconst(x), self.f.ty(x).bits() < 32 && p.attrs.has(ParamAttr::SEXT)) {
            consts.push(MInst::movi(to, c as u32 as u64));
            return Ok(());
        }
        if self.f.op(x).is_const() || !self.extends(x, p) {
            return self.pass(x, to, pairs, consts);
        }
        let y = self.extended(x, p)?;
        pairs.push((to, y));
        Ok(())
    }
    /// Does passing `x` this way ask for more than its register holds? (An i1 is 0 or 1 there: already zero-extended.)
    fn extends(&self, x: Val, p: Param) -> bool {
        let ty = self.f.ty(x);
        ty.is_int() && ty.bits() < 32 && (p.attrs.has(ParamAttr::SEXT) || ty != Ty::I1 && p.attrs.has(ParamAttr::ZEXT))
    }
    fn extended(&mut self, x: Val, p: Param) -> Res<R> {
        if !self.extends(x, p) {
            self.reg(x)
        } else if p.attrs.has(ParamAttr::SEXT) {
            self.sign_extended(x, Size::D)
        } else {
            self.zero_extended(x)
        }
    }

    pub(super) fn call(&mut self, v: Val) -> Res {
        self.call_with(v, NONE, 0)
    }
    /// Emits a call; the results are only read here when `unwind` is NONE (an invoke reads them in its normal successor).
    pub(super) fn call_with(&mut self, v: Val, unwind: u32, action: u32) -> Res {
        let i = *self.f.inst(v);
        let sig = self.ctx.get_sig(SigId(i.c));
        let args = self.f.args(v);
        check_cc(sig, args.iter().map(|&x| self.f.ty(x)))?;
        let mut a = Assign::new(sig.cc);
        let mut pairs = Vec::new();
        let mut consts = Vec::new();
        let mut stack: Vec<(Val, i32, Param)> = Vec::new();
        let mut uses = 0;
        let mut ymm = false;
        for (k, &x) in args.iter().enumerate() {
            let ty = self.f.ty(x);
            let p = sig.attr(k);
            match a.next(ty, p) {
                Loc::Reg(r) => {
                    uses |= 1 << r;
                    ymm |= class_of(ty).1 == 5;
                    self.pass_extended(x, p, R::phys(r), &mut pairs, &mut consts)?;
                    if sig.vararg && sig.cc == CallConv::Win64 && r >= 16 {
                        // The callee does not know that it is a float: in both.
                        let (from, t) = (self.reg(x)?, self.gpr(Size::Q));
                        self.emit(MInst::new(O::v(Shape::Store, V::MovqG), Size::Q).d(t).a(from));
                        let g = WIN[r as usize - 16];
                        uses |= 1 << g;
                        pairs.push((R::phys(g), t));
                    }
                }
                Loc::Stack(at) | Loc::ByVal(at, _) => stack.push((x, at, p)),
            }
        }
        self.m.args_size = self.m.args_size.max(a.stack as u32);
        if a.align > 16 {
            self.m.args_align = self.m.args_align.max(a.align as u32);
            self.m.frame_pointer = true;
        }
        self.m.calls_any = true;
        self.stack_args(v, &stack)?;
        if sig.vararg && sig.cc != CallConv::Win64 {
            // al: at least the number of vector registers used.
            consts.push(MInst::movi(R::phys(0), a.fp as u64));
            uses |= 1;
        }
        let results = result_regs(&self.ctx.types, sig.cc, i.ty)?;
        let mut defs = 0;
        for &(ty, r) in &results {
            if r < 32 {
                defs |= 1 << r;
            }
            ymm |= class_of(ty).1 == 5;
        }
        let mut c = MInst::new(O::CALL, Size::Q);
        let callee = self.origin(self.f.callee(v));
        self.target(&mut c, callee, &mut uses)?;
        self.pcopy(&pairs);
        for x in consts {
            self.emit(x);
        }
        let mut attrs = i.call_attrs();
        if let Some(s) = self.f.callee_sym(v)
            && let SymKind::Func { attrs: fa, .. } = self.ctx.sym(s).kind
        {
            attrs |= FnAttr(fa.0 & (FnAttr::NOUNWIND.0 | FnAttr::RETURNS_TWICE.0));
        }
        let mut clobbers = (GPRS & !CALLEE_SAVED & !(1 << 4)) | XMMS;
        if sig.cc != CallConv::C {
            // (rax is free for whoever wants it, `__zeus_copy` for one.)
            clobbers = !kept(&self.ctx.types, sig)? & !(1 << 4) | defs | if sig.cc == CallConv::PreserveMost { 1 } else { 0 };
        }
        self.m.calls.push(CallInfo { uses, defs, clobbers, stack: a.stack as u32, attrs, unwind, action, popped: 0, ymm });
        c.imm = self.m.calls.len() as i32 - 1;
        self.emit(c);
        self.m.setjmp |= attrs.has(FnAttr::RETURNS_TWICE);
        if unwind == NONE {
            self.results(v)?;
        }
        Ok(())
    }
    fn stack_args(&mut self, v: Val, stack: &[(Val, i32, Param)]) -> Res {
        for &(x, at, p) in stack {
            let to = Addr::base(R::ARGS, at);
            if p.attrs.has(ParamAttr::BYVAL) {
                let bytes = p.size;
                let from = self.addr(x)?;
                let max = self.vec_bytes();
                if bytes <= 8 * max {
                    let within = self.just_written(v, x, bytes as u64);
                    for (o, n) in within.map_or_else(|| self.pieces(bytes, max), |w| self.halves(bytes, w)) {
                        let r = self.chunk_load_as(from.offset(o), n, within.is_some());
                        self.chunk_store(to.offset(o), r, n);
                    }
                } else {
                    let (d, s, n) = (self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::D));
                    self.emit(MInst::new(O::LEA, Size::Q).d(d).mem(to));
                    self.emit(MInst::new(O::LEA, Size::Q).d(s).mem(from));
                    self.emit(MInst::movi(n, bytes as u64));
                    self.pcopy(&[(R::phys(7), d), (R::phys(6), s), (R::phys(1), n)]);
                    self.emit(MInst::new(O::REPMOVS, Size::B));
                }
                continue;
            }
            let ty = self.f.ty(x);
            if ty == Ty::F80 {
                self.x87_push(x)?;
                self.x87_pop(to);
            } else if class_of(ty).0 {
                let r = self.reg(x)?;
                let l = self.load_op(ty, true);
                self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(r).mem(to));
            } else if let Some(c) = (if p.attrs.has(ParamAttr::ZEXT) { self.f.as_iconst(x).map(|c| c as i64) } else { self.stored_const(x) })
                && c as i32 as i64 == c
            {
                self.emit(MInst::new(O::ST, Size::Q).mem(to).i(c as i32));
            } else {
                let r = self.extended(x, p)?;
                self.emit(MInst::new(O::ST, wide(ty)).a(r).mem(to));
            }
        }
        Ok(())
    }
    /// Fills in what is called: a symbol, memory or a register.
    fn target(&mut self, c: &mut MInst, callee: Val, uses: &mut Mask) -> Res {
        let i = *self.f.inst(callee);
        if i.op == Op::SymAddr && i.sym_off() == 0 {
            let s = Sym(i.a);
            // The linker makes a PLT entry when it needs one; weak symbols go through their address.
            let n = self.symref(MemKind::Sym, s.0);
            c.idx = R::sym(n);
            return Ok(());
        }
        if let Some(m) = self.foldable_load(callee, 8) {
            *c = c.mem(m);
            return Ok(());
        }
        let _ = uses;
        c.a = self.reg(callee)?;
        Ok(())
    }

    /// Reads the results of a call that something wants.
    pub(super) fn results(&mut self, v: Val) -> Res {
        let ty = self.f.ty(v);
        let sig = self.ctx.get_sig(SigId(self.f.inst(v).c));
        let regs = result_regs(&self.ctx.types, sig.cc, ty)?;
        let mut pairs = Vec::new();
        let mut fix = Vec::new();
        for (k, &(t, r)) in regs.iter().enumerate() {
            if r >= 32 {
                // Must leave the x87 stack, wanted or not.
                self.x87_result(v, k as u32, ty.is_agg())?;
                continue;
            }
            let d = if ty.is_agg() { self.field(v, k as u32) } else { Some(self.s.vmap[v.ix()]).filter(|r| r.is_some()) };
            let Some(d) = d else { continue };
            if t == Ty::I1 {
                let u = self.gpr(Size::D);
                pairs.push((u, R::phys(r)));
                // Without zeroext, the callee only promises bit 0; with it, the whole byte.
                let zext = !ty.is_agg() && sig.ret_attr.attrs.has(ParamAttr::ZEXT);
                fix.push(if zext { MInst::new(O::MOVZX, Size::B).d(d).b(u) } else { MInst::new(O::AND, Size::D).d(d).a(u).i(1) });
            } else {
                pairs.push((d, R::phys(r)));
            }
        }
        self.pcopy(&pairs);
        for i in fix {
            self.emit(i);
        }
        Ok(())
    }

    /// A call to a function of the C library.
    pub(super) fn runtime(&mut self, name: &[u8], args: &[R], ret: Option<R>) {
        self.m.calls_any = true;
        let mut pairs = Vec::new();
        let (mut gp, mut fp, mut uses) = (0, 0u8, 0);
        for &r in args {
            let p = if self.m.vregs[r.v()].xmm {
                fp += 1;
                15 + fp
            } else {
                gp += 1;
                GP[gp - 1]
            };
            uses |= 1 << p;
            pairs.push((R::phys(p), r));
        }
        self.pcopy(&pairs);
        let id = {
            let off = self.m.const_bytes.len() as u32;
            self.m.const_bytes.extend_from_slice(name);
            self.m.consts.push((off, name.len() as u32));
            self.m.consts.len() as u32 - 1
        };
        let n = self.symref(MemKind::Name, id);
        let xmm = ret.is_some_and(|r| self.m.vregs[r.v()].xmm);
        let defs = if ret.is_none() { 0 } else if xmm { 1 << 16 } else { 1 };
        self.m.calls.push(CallInfo {
            uses,
            defs,
            clobbers: (GPRS & !CALLEE_SAVED & !(1 << 4)) | XMMS,
            stack: 0,
            attrs: FnAttr::NOUNWIND,
            unwind: NONE,
            action: 0,
            popped: 0,
            ymm: false,
        });
        let mut c = MInst::new(O::CALL, Size::Q);
        c.idx = R::sym(n);
        c.imm = self.m.calls.len() as i32 - 1;
        self.emit(c);
        if let Some(r) = ret {
            self.pcopy(&[(r, R::phys(if xmm { 16 } else { 0 }))]);
        }
    }

    /// If the block ends by returning what a call right before returns: jumps to the callee instead. True if done.
    pub(super) fn tail_call(&mut self, ret: Val) -> Res<bool> {
        let r = *self.f.inst(ret);
        let mut v = self.f.prev(ret);
        // Only things without effect may sit in between.
        for _ in 0..8 {
            if v.is_none() {
                return Ok(false);
            }
            let i = self.f.inst(v);
            match i.op {
                Op::Call => break,
                Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeEnd | Intrinsic::Assume) => {}
                Op::InsertValue | Op::ExtractValue | Op::BitCast | Op::Trunc | Op::Freeze => {}
                _ => return Ok(false),
            }
            v = self.f.prev(v);
        }
        if v.is_none() || self.f.op(v) != Op::Call {
            return Ok(false);
        }
        let c = *self.f.inst(v);
        let must = c.flags.has(Fl::MUSTTAIL);
        let sig = self.ctx.get_sig(SigId(c.c));
        let no = |why: &str| if must { Err(format!("x64: musttail call {why}")) } else { Ok(false) };
        if !must && (self.s.off & 128 != 0 || !c.flags.has(Fl::TAIL) || c.flags.has(Fl::NOTAIL)) {
            return Ok(false);
        }
        // The caller's frame must be gone: nothing that lives in it can be needed.
        if self.m.dynamic && !must || self.sig.vararg && !must || sig.vararg && !must {
            return no("in a function with variable arguments");
        }
        // (What one gives back would be put back over the arguments of the other.)
        let same = sig.cc == self.sig.cc && matches!(sig.cc, CallConv::PreserveNone | CallConv::Win64) || like_c(sig.cc) && like_c(self.sig.cc);
        if !same || sig.cc == CallConv::PreserveMost || self.sig.cc == CallConv::PreserveMost {
            return no("with another convention");
        }
        // It returns exactly what we return.
        let whole = |this: &Self, x: Val| this.origin(x) == v;
        let same = r.va().is_none() || whole(self, r.va()) && self.f.ty(r.va()) == c.ty || self.rebuilds(r.va(), v);
        let sret = |s: &Sig| (0..s.params.len()).any(|k| s.attr(k).attrs.has(ParamAttr::SRET));
        if !same || r.va().is_none() && !must && sret(self.sig) != sret(sig) {
            return no("whose result is not the one returned");
        }
        if r.va().is_none() && !must && sret(self.sig) {
            return Ok(false);
        }
        let ty = self.f.ty(if r.va().is_none() { v } else { r.va() });
        // A narrow result must have been extended the way our caller expects.
        let ext = |a: ParamAttr| a.0 & (ParamAttr::ZEXT.0 | ParamAttr::SEXT.0);
        if !must && ty.is_int() && ty.bits() < 32 && ext(self.sig.ret_attr.attrs) != 0 && ext(self.sig.ret_attr.attrs) != ext(sig.ret_attr.attrs) {
            return Ok(false);
        }
        // Results of the call used elsewhere make no sense here, but check: it must die with the return.
        if r.va().is_none() && self.s.uses[v.ix()] > 0 && !must {
            return Ok(false);
        }
        let args = self.f.args(v);
        check_cc(sig, args.iter().map(|&x| self.f.ty(x)))?;
        let mut a = Assign::new(sig.cc);
        let locs: Vec<Loc> = args.iter().enumerate().map(|(k, &x)| a.next(self.f.ty(x), sig.attr(k))).collect();
        let mut mine = Assign::new(self.sig.cc);
        for (k, &ty) in self.sig.params.iter().enumerate() {
            mine.next(ty, self.sig.attr(k));
        }
        if a.stack > 0 && (!must || a.stack > (mine.stack + 15) & !15) {
            return no("with more stack arguments than the caller");
        }
        self.s.done[v.ix()] = true;
        self.at = v;
        let mut pairs = Vec::new();
        let mut consts = Vec::new();
        let mut uses = 0;
        let mut stores = Vec::new();
        for (k, (&x, &l)) in args.iter().zip(&locs).enumerate() {
            let p = sig.attr(k);
            let ty = self.f.ty(x);
            match l {
                Loc::Reg(r) => {
                    uses |= 1 << r;
                    self.pass_extended(x, p, R::phys(r), &mut pairs, &mut consts)?;
                }
                Loc::Stack(at) => {
                    // Over our own arguments: all read before the first is written.
                    if ty == Ty::F80 || class_of(ty).1 == 5 {
                        return no("with such an argument on the stack");
                    }
                    let r = self.extended(x, p)?;
                    let t = self.new_reg(ty);
                    self.emit(MInst::copy(t, r));
                    stores.push((t, ty, at));
                }
                // The very same bytes forwarded in place.
                Loc::ByVal(at, _) => {
                    let o = self.origin(x);
                    let same_place = self.f.op(o) == Op::Param && self.own_byval(o.0 as usize) == Some(at);
                    if !same_place {
                        return no("with an argument passed by copy");
                    }
                }
            }
        }
        for (t, ty, at) in stores {
            let to = Addr::base(R::INARG, at);
            if class_of(ty).0 {
                let l = self.load_op(ty, true);
                self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(t).mem(to));
            } else {
                self.emit(MInst::new(O::ST, wide(ty)).a(t).mem(to));
            }
        }
        let mut j = MInst::new(O::TAILCALL, Size::Q);
        let callee = self.origin(self.f.callee(v));
        let k = *self.f.inst(callee);
        if k.op == Op::SymAddr && k.sym_off() == 0 {
            let n = self.symref(MemKind::Sym, k.a);
            j.idx = R::sym(n);
        } else {
            // Out of the registers that the epilogue restores.
            let r = self.reg(callee)?;
            let to = if uses & 1 << 11 == 0 { 11 } else { 3 };
            pairs.push((R::phys(to), r));
            uses |= 1 << to;
            j.a = R::phys(to);
        }
        if sig.vararg {
            if self.sig.vararg && must {
                // The variable arguments go through untouched: the registers must still hold them.
                return Err("x64: musttail call with variable arguments".into());
            }
            consts.push(MInst::movi(R::phys(0), a.fp as u64));
            uses |= 1;
        }
        self.pcopy(&pairs);
        for x in consts {
            self.emit(x);
        }
        let ymm = args.iter().any(|&x| class_of(self.f.ty(x)).1 == 5 && !self.f.ty(x).is_agg());
        self.m.calls.push(CallInfo { uses, defs: 0, clobbers: 0, stack: 0, attrs: FnAttr::NOUNWIND, unwind: NONE, action: 0, popped: 0, ymm });
        j.imm = self.m.calls.len() as i32 - 1;
        self.emit(j);
        Ok(true)
    }
    fn own_byval(&self, k: usize) -> Option<i32> {
        let mut a = Assign::new(self.sig.cc);
        for (n, &ty) in self.sig.params.iter().enumerate() {
            if let (Loc::ByVal(at, _), true) = (a.next(ty, self.sig.attr(n)), n == k) {
                return Some(at);
            }
        }
        None
    }
    /// Is `v` the aggregate `call`, taken apart and put together again?
    fn rebuilds(&self, v: Val, call: Val) -> bool {
        let ty = self.f.ty(v);
        if !ty.is_agg() || ty != self.f.ty(call) {
            return false;
        }
        let mut seen = 0u64;
        let mut x = v;
        while self.f.op(x) == Op::InsertValue {
            let i = self.f.inst(x);
            let e = self.f.inst(i.vb());
            if e.op != Op::ExtractValue || e.va() != call || e.b != i.c {
                return false;
            }
            seen |= 1 << i.c;
            x = i.va();
        }
        x == call || seen.count_ones() as u64 == self.ctx.types.fields(ty)
    }

    pub(super) fn landing_pad(&mut self, v: Val) -> Res {
        let b = self.cur as usize;
        // rax: exception, rdx: selector.
        self.s.blocks[b].live_in = 1 | 1 << 2;
        self.s.blocks[b].pad = Some(self.a.eh.landing_pad(self.f, v)?);
        let mut pairs = Vec::new();
        for (k, r) in [(0, 0), (1, 2)] {
            if let Some(d) = self.field(v, k) {
                pairs.push((d, R::phys(r)));
            }
        }
        self.pcopy(&pairs);
        Ok(())
    }
}
