//! What has to be rewritten: one look at each instruction.
use crate::shape::{self, Caps};
use crate::{UNSET, mask, math, vops};
use zeus_ir::*;

/// Is there anything to do in this function? Constants of illegal types only matter through what uses them.
pub fn any(ctx: &Ctx, f: &Func, c: Caps) -> bool {
    for (i, n) in f.insts.iter().zip(0u32..) {
        // Without a jump per operation: they follow each other in no order a processor could guess.
        let look = LOOK[i.op as usize];
        let a = f.insts[if look & A != 0 { i.a as usize } else { n as usize }].ty;
        let unusual = look & MORE != 0 || look & OWN != 0 && !common(i.ty) || look & A != 0 && !common(a);
        if unusual && inst(ctx, f, c, Val(n), None) && !f.block_of(Val(n)).is_none() {
            return true;
        }
    }
    false
}

/// Scalars that every target has.
#[inline(always)]
fn common(t: Ty) -> bool {
    const SMALL: u64 = 1 << Ty::PTR.0 | 1 << Ty::I1.0 | 1 << Ty::F32.0 | 1 << Ty::F64.0;
    (t.0 < 64) & (SMALL >> (t.0 & 63) & 1 != 0) | (t.0 == Ty::I8.0) | (t.0 == Ty::I16.0) | (t.0 == Ty::I32.0) | (t.0 == Ty::I64.0)
}

/// An operation is fine when its result (`OWN`), its first operand (`A`), or both are common scalars. `MORE`: look closer.
const OWN: u8 = 1;
const A: u8 = 2;
const MORE: u8 = 4;
const LOOK: [u8; 256] = {
    use Op::*;
    let mut t = [MORE; 256];
    macro_rules! set { ($v:expr; $($op:ident)*) => { $(t[$op as usize] = $v;)* }; }
    set!(0; Nop Param IConst FConst WConst Zero Undef Poison SymAddr BlockAddr AggConst Alloca Gep Br CondBr IndirectBr Unreachable Fence
        MemCpy MemMove MemSet LandingPad Asm VaArg);
    set!(OWN; Load Phi Add Sub Mul UDiv SDiv URem SRem Shl LShr AShr And Or Xor FAdd FSub FMul FDiv FNeg Select Freeze AtomicRmw);
    set!(OWN | A; Trunc ZExt SExt PtrToInt IntToPtr);
    set!(A; ICmp FCmp Store Switch);
    t
};

/// Lanes of a mask that is what a comparison made: their width.
fn native_mask(f: &Func, c: Caps, m: Val, parts: Option<&[(u32, u32)]>) -> Option<u32> {
    if parts.is_some_and(|p| p.get(m.ix()).is_some_and(|p| *p != UNSET)) {
        return None;
    }
    let mut x = m;
    for _ in 0..16 {
        let i = f.inst(x);
        match i.op {
            Op::ICmp | Op::FCmp if !shape::legal(c, f.ty(i.va())) => return None,
            Op::ICmp | Op::FCmp => return mask::width(f, m),
            Op::And | Op::Or | Op::Xor | Op::Freeze => x = i.va(),
            _ => return None,
        }
    }
    None
}

/// A call of the C library's square root that an instruction can do, but for the numbers that make it set `errno`.
pub fn root(ctx: &Ctx, f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    let name: &[u8] = match i.ty {
        Ty::F64 => b"sqrt",
        Ty::F32 => b"sqrtf",
        _ => return false,
    };
    i.op == Op::Call
        && i.b == 1
        && !i.call_attrs().any(FnAttr::NOBUILTIN)
        && !i.flags.has(Fl::MUSTTAIL)
        && !f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE | FnAttr::STRICTFP)
        && f.ty(f.args(v)[0]) == i.ty
        && f.callee_sym(v).is_some_and(|s| ctx.sym(s).is_decl() && ctx.name(s) == name)
}

/// `parts`: pieces already given to values, when rewriting.
pub fn inst(ctx: &Ctx, f: &Func, c: Caps, v: Val, parts: Option<&[(u32, u32)]>) -> bool {
    let i = f.inst(v);
    let ty = i.ty;
    let legal = |t: Ty| shape::legal(c, t);
    let arg = |v: Val| f.ty(v);
    use Op::*;
    match i.op {
        Nop | Param | Alloca | Gep | Fence | MemCpy | MemMove | MemSet | Br | CondBr | IndirectBr | Unreachable | LandingPad => false,
        op if op.is_int_bin() => {
            if !ty.is_vec() {
                return !legal(ty);
            }
            if ty.scalar() == Ty::I1 {
                let w = native_mask(f, c, i.va(), parts);
                return !matches!(op, And | Or | Xor) || w.is_none() || w != native_mask(f, c, i.vb(), parts);
            }
            !legal(ty) || !vops::has(c, f, op, ty, i.vb()) || symbols(f, i.va()) || symbols(f, i.vb())
        }
        FAdd | FSub | FMul | FDiv | FNeg => !legal(ty) || ty == Ty::F128,
        FRem => true,
        Load => !legal(ty) || i.mem().order > Order::NotAtomic && ty.is_vec(),
        Store => !legal(arg(i.va())) || symbols(f, i.va()),
        Phi => {
            !legal(ty) || ty.is_vec() && f.phi_pairs(v).any(|p| symbols(f, p.0))
        }
        Freeze if symbols(f, i.va()) => true,
        Freeze => !legal(ty) && !(ty.is_vec() && ty.scalar() == Ty::I1 && native_mask(f, c, i.va(), parts).is_some()),
        ICmp => {
            let t = arg(i.va());
            !legal(t) || t.is_vec() && (!vops::has_icmp(c, t, i.ipred()) || symbols(f, i.va()) || symbols(f, i.vb()))
        }
        FCmp => !legal(arg(i.va())) || arg(i.va()) == Ty::F128,
        Select => {
            if !legal(ty) {
                return true;
            }
            let m = arg(i.va());
            m.is_vec() && native_mask(f, c, i.va(), parts) != Some(ty.scalar().bits()) || symbols(f, i.vb()) || symbols(f, i.vc())
        }
        Trunc | ZExt | SExt => {
            let from = arg(i.va());
            if !ty.is_vec() {
                return !legal(ty) || !legal(from);
            }
            if from.scalar() == Ty::I1 {
                return i.op != SExt || !legal(ty) || native_mask(f, c, i.va(), parts) != Some(ty.scalar().bits());
            }
            i.op == Trunc || !c.sse41 || !legal(ty) || !legal(from)
        }
        FpToUi | FpToSi | UiToFp | SiToFp | FpTrunc | FpExt => {
            let from = arg(i.va());
            if !legal(ty) || !legal(from) || ty == Ty::F128 || from == Ty::F128 {
                return true;
            }
            if ty.is_vec() {
                return match i.op {
                    FpToSi => ty.scalar() != Ty::I32,
                    SiToFp => from.scalar() != Ty::I32,
                    FpTrunc | FpExt => false,
                    _ => true,
                };
            }
            let int = |t: Ty| t == Ty::I32 || t == Ty::I64;
            match i.op {
                FpToSi => !int(ty),
                SiToFp => !int(from),
                FpToUi => ty != Ty::I64 || from == Ty::F80,
                UiToFp => from != Ty::I64 || ty == Ty::F80,
                _ => false,
            }
        }
        PtrToInt | IntToPtr => {
            let from = arg(i.va());
            !legal(ty) || !legal(from) || ty.is_vec() && ty.bits() != from.bits() || symbols(f, i.va())
        }
        BitCast => {
            let from = arg(i.va());
            let blob = |t: Ty| t == Ty::F128 || t == Ty::F80;
            !legal(ty) || !legal(from) || ty.is_vec() != from.is_vec() || blob(ty) || blob(from) || symbols(f, i.va())
        }
        CmpXchg => !legal(arg(i.vb())),
        AtomicRmw => !legal(ty),
        ExtractValue => {
            if !legal(ty) {
                return true;
            }
            let p = f.op(i.va());
            parts.is_some_and(|p| p.get(i.a as usize).is_some_and(|p| *p != UNSET))
                || !matches!(p, Call | Invoke | Asm | Intrin | CmpXchg | LandingPad)
        }
        InsertValue => !returned(ctx, f, c, v),
        ExtractElt | InsertElt => {
            let t = arg(i.va());
            let k = if i.op == ExtractElt { i.vb() } else { i.vc() };
            !legal(t) || f.op(k) != IConst || t.scalar() == Ty::I8 && !c.sse41 || symbols(f, i.va()) || f.as_iconst(k).is_some_and(|k| k >= t.lanes() as u64)
        }
        Shuffle => ty != arg(i.va()) || !legal(ty) || symbols(f, i.va()) || symbols(f, i.vb()),
        Call | Invoke => {
            let same = ctx.legal_sigs.get(i.c as usize).is_some_and(|l| l[c.abi()] == SigId(i.c));
            root(ctx, f, v) || !same || ctx.get_sig(SigId(i.c)).vararg && f.args(v).iter().any(|&a| !legal(arg(a))) || f.args(v).iter().any(|&a| symbols(f, a))
        }
        Asm => false,
        VaArg => false,
        Switch => !legal(arg(i.va())),
        Resume => f.op(i.va()) != LandingPad,
        Ret => {
            if i.va().is_none() {
                return false;
            }
            let t = arg(i.va());
            if !t.is_agg() {
                return !legal(t) || symbols(f, i.va());
            }
            t != ctx.get_sig(f.sig).ret || !returned(ctx, f, c, i.va()) && !f.op(i.va()).is_const() || parts.is_some_and(|p| p.get(i.a as usize).is_some_and(|p| *p != UNSET))
        }
        Intrin => intrinsic(f, c, v),
        _ => false,
    }
}

/// Vector constants that hold symbols are built by instructions.
fn symbols(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    i.op == Op::AggConst && i.ty.is_vec()
}

/// Is this InsertValue part of a chain that only builds the result of the function, flat and legal?
fn returned(ctx: &Ctx, f: &Func, c: Caps, v: Val) -> bool {
    let i = f.inst(v);
    if i.op != Op::InsertValue || !legal_flat(ctx, c, i.ty) || !shape::legal(c, f.ty(i.vb())) {
        return false;
    }
    let base = f.inst(i.va());
    if !(matches!(base.op, Op::Poison | Op::Undef | Op::Zero | Op::AggConst) || base.op == Op::InsertValue && f.block_of(i.va()) == f.block_of(v)) {
        return false;
    }
    // Its only use must be right behind, or the chain is looked at as any other value.
    let mut n = f.next(v);
    let mut from = v;
    while n.is_some() {
        let j = f.inst(n);
        match j.op {
            Op::InsertValue if j.va() == from => from = n,
            Op::Ret if j.va() == from => return base.op != Op::InsertValue || returned_base(f, i.va()),
            _ => {}
        }
        let mut used = false;
        if j.op != Op::InsertValue && j.op != Op::Ret {
            f.each_operand(n, |o| used |= o == from);
        }
        if used {
            return false;
        }
        n = f.next(n);
    }
    false
}
fn returned_base(f: &Func, mut v: Val) -> bool {
    while f.op(v) == Op::InsertValue {
        v = f.inst(v).va();
    }
    f.op(v).is_const()
}
fn legal_flat(ctx: &Ctx, c: Caps, ty: Ty) -> bool {
    ty.is_agg() && matches!(ctx.types.def(ty), TypeDef::Struct { fields, .. } if fields.len() > 1 && fields.iter().all(|&t| shape::legal(c, t)))
}

fn intrinsic(f: &Func, c: Caps, v: Val) -> bool {
    use Intrinsic::*;
    let i = f.inst(v);
    let which = Intrinsic::from(i.sub);
    let args = f.args(v);
    let t = args.first().map_or(Ty::VOID, |&a| f.ty(a));
    let legal = shape::legal(c, t);
    let float = matches!(t.scalar().kind(), Kind::F32 | Kind::F64);
    match which {
        Ctpop | Ctlz | Cttz | Bswap | Fshl | Fshr if !t.is_vec() => !legal || t == Ty::I1,
        Abs | SMin | SMax | UMin | UMax | SAddSat | UAddSat | SSubSat | USubSat => {
            !legal || t == Ty::I1 || t.is_vec() && !vops::has_intrin(c, which, t) || args.iter().any(|&a| symbols(f, a))
        }
        FpBarrier => !legal,
        _ if math::is_overflow(which) => !legal || t.is_vec() || t == Ty::I1,
        Fabs | Sqrt | Copysign => !legal || t == Ty::F128 || which == Copysign && t == Ty::F80,
        LRint => !float || t.is_vec(),
        Fma | FMulAdd => !(legal && float && c.fma),
        _ if math::is_rounding(which) => !(legal && float && (c.sse41 || i.flags.has(Fl::EXACT))),
        Ctpop | Ctlz | Cttz | Bswap | Fshl | Fshr | BitReverse | UCmp | SCmp | SShlSat | UShlSat | Round | LLRint | LRound | LLRound | MinNum
        | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum | Sin | Cos | Tan | Asin | Acos | Atan | Atan2 | Sinh | Cosh | Tanh | Pow | Powi
        | Exp | Exp2 | Exp10 | Log | Log2 | Log10 | Ldexp | Frexp | SinCos | IsFpClass | FpToSiSat | FpToUiSat | Canonicalize | ReduceAdd
        | ReduceMul | ReduceAnd | ReduceOr | ReduceXor | ReduceSMin | ReduceSMax | ReduceUMin | ReduceUMax | ReduceFAdd | ReduceFMul
        | ReduceFMin | ReduceFMax | ReduceFMinimum | ReduceFMaximum | MaskedLoad | MaskedStore | MaskedGather | MaskedScatter | Assume
        | GetRounding | Expect | IsConstant | ObjectSize | LaunderInvariant | StripInvariant | PtrMask | ThreadLocalAddress | TypeTest | NoAliasScope
        | X86Sha256rnds2 => true,
        _ if crate::strings::kind(which).is_some() => true,
        _ => false,
    }
}

/// Checks what `docs/notes/legal.md` promises. For tests.
pub fn check(ctx: &Ctx, f: &Func, target: &Target) -> Result<(), String> {
    let c = Caps::new(target.feat | ctx.sym(f.sym).feat);
    let narrow = |t: Ty| t.is_vec() && matches!(t.bits(), 16 | 32 | 64) && shape::lanes(t) != shape::Lanes::Split && t.scalar() != Ty::I1;
    let half = |t: Ty| c.f16c && t.scalar() == Ty::F16 && matches!(t.bits(), 16 | 64 | 128);
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            let bad = |why: &str| Err(format!("not legal ({why}): {}", print_inst(ctx, f, v)));
            let widens = |v: Val| {
                let j = f.inst(v);
                j.op == Op::Shuffle && j.ty.bits() == 128 && narrow(f.ty(j.va()))
            };
            let ok = |t: Ty| t.is_void() || shape::legal(c, t) || t.is_vec() && t.scalar() == Ty::I1;
            if i.ty.is_agg() {
                let made = matches!(i.op, Op::Call | Op::Invoke | Op::Asm | Op::Intrin | Op::CmpXchg | Op::LandingPad | Op::InsertValue);
                if !made || !(0..ctx.types.fields(i.ty)).all(|k| ok(ctx.types.field(i.ty, k).0)) {
                    return bad("aggregate");
                }
                continue;
            }
            let from = |f: &Func| f.ty(i.va());
            let fine = match i.op {
                Op::Load => ok(i.ty) || narrow(i.ty),
                Op::Store => ok(from(f)) || narrow(from(f)),
                Op::Shuffle if widens(v) => true,
                Op::Shuffle => {
                    let (a, t) = (from(f), i.ty);
                    a == t && ok(t) || a.bits() == 128 && narrow(t) || a.bits() == 256 && t.bits() == 128 || a.bits() == 128 && t.bits() == 256
                }
                Op::BitCast => [from(f), i.ty].iter().all(|&t| ok(t) || half(t) || narrow(t)),
                Op::SExt | Op::ZExt | Op::SiToFp | Op::FpExt => ok(i.ty) && (ok(from(f)) || narrow(from(f)) || half(from(f))),
                Op::FpToSi | Op::FpTrunc => ok(from(f)) && (ok(i.ty) || narrow(i.ty) || half(i.ty)),
                Op::FpToUi | Op::UiToFp => ok(i.ty) && ok(from(f)) && !i.ty.is_vec(),
                Op::Phi => ok(i.ty) && !(i.ty.is_vec() && i.ty.scalar() == Ty::I1),
                Op::ExtractElt | Op::InsertElt => {
                    ok(from(f)) && f.op(if i.op == Op::ExtractElt { i.vb() } else { i.vc() }) == Op::IConst
                }
                Op::Trunc => !i.ty.is_vec() && ok(i.ty) && ok(from(f)),
                Op::FRem => false,
                Op::ICmp => {
                    let t = from(f);
                    ok(t) && (!t.is_vec() || i.flags.has(Fl::EXACT) || vops::has_icmp(c, t, i.ipred()))
                }
                Op::Select if from(f).is_vec() => ok(i.ty) && native_mask(f, c, i.va(), None) == Some(i.ty.scalar().bits()),
                op if op.is_int_bin() && i.ty.is_vec() && i.ty.scalar() != Ty::I1 => ok(i.ty) && vops::has(c, f, op, i.ty, i.vb()),
                Op::Intrin => ok(i.ty) && !intrinsic(f, c, v) || matches!(Intrinsic::from(i.sub), Intrinsic::MaskedLoad | Intrinsic::MaskedStore),
                _ => ok(i.ty),
            };
            let mut blob = false;
            if matches!(i.op, Op::FAdd | Op::FSub | Op::FMul | Op::FDiv | Op::FCmp | Op::FNeg) {
                blob = from(f) == Ty::F128;
            }
            if !fine || blob {
                return bad("type or operation");
            }
        }
    }
    Ok(())
}
