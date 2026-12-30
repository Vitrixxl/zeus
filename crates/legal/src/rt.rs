//! Runtime functions (libm, libgcc) and legal signatures: everything that needs a `&mut Ctx`, done once before the
//! functions compile in parallel.
use crate::shape::{Caps, abi_pieces};
use zeus_ir::{util::Map, *};

/// Functions with one version per float type.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
#[repr(u32)]
pub enum M {
    Sin,
    Cos,
    Tan,
    Asin,
    Acos,
    Atan,
    Sinh,
    Cosh,
    Tanh,
    Exp,
    Exp2,
    Exp10,
    Log,
    Log2,
    Log10,
    Floor,
    Ceil,
    Trunc,
    Rint,
    NearbyInt,
    Round,
    RoundEven,
    Sqrt,
    Pow,
    Atan2,
    Fmod,
    Fma,
    Ldexp,
    Frexp,
    SinCos,
    LRint,
    LLRint,
    LRound,
    LLRound,
    Powi,
}

/// Name, then signature: f is the float type, i an i32, l an i64, p a pointer; the result comes first.
const MATH: [(&str, &str); 35] = [
    ("sin", "ff"),
    ("cos", "ff"),
    ("tan", "ff"),
    ("asin", "ff"),
    ("acos", "ff"),
    ("atan", "ff"),
    ("sinh", "ff"),
    ("cosh", "ff"),
    ("tanh", "ff"),
    ("exp", "ff"),
    ("exp2", "ff"),
    ("exp10", "ff"),
    ("log", "ff"),
    ("log2", "ff"),
    ("log10", "ff"),
    ("floor", "ff"),
    ("ceil", "ff"),
    ("trunc", "ff"),
    ("rint", "ff"),
    ("nearbyint", "ff"),
    ("round", "ff"),
    ("roundeven", "ff"),
    ("sqrt", "ff"),
    ("pow", "fff"),
    ("atan2", "fff"),
    ("fmod", "fff"),
    ("fma", "ffff"),
    ("ldexp", "ffi"),
    ("frexp", "ffp"),
    ("sincos", "vfpp"),
    ("lrint", "lf"),
    ("llrint", "lf"),
    ("lround", "lf"),
    ("llround", "lf"),
    ("__powi?f2", "ffi"),
];

macro_rules! rt {
    ($($v:ident $name:literal $sig:literal),* $(,)?) => {
        /// The others, named after what they do. Types: h half, f float, d double, x x86_fp80, t fp128, i i32, l i64, q i128, p pointer.
        #[derive(Copy, Clone, PartialEq, Eq, Debug)]
        #[repr(u32)]
        pub enum Rt { $($v),* }
        const RT: &[(&str, &str)] = &[$(($name, $sig)),*];
    };
}

rt! {
    UDivTi "__udivti3" "qqq", SDivTi "__divti3" "qqq", URemTi "__umodti3" "qqq", SRemTi "__modti3" "qqq",
    F64ToHalf "__truncdfhf2" "hd", F80ToHalf "__truncxfhf2" "hx",
    F128ToHalf "__trunctfhf2" "ht",
    F64ToBf "__truncdfbf2" "hd", F80ToBf "__truncxfbf2" "hx", F128ToBf "__trunctfbf2" "ht",
    F32ToTi "__fixsfti" "qf", F64ToTi "__fixdfti" "qd", F80ToTi "__fixxfti" "qx", F128ToTi "__fixtfti" "qt",
    F32ToUTi "__fixunssfti" "qf", F64ToUTi "__fixunsdfti" "qd", F80ToUTi "__fixunsxfti" "qx", F128ToUTi "__fixunstfti" "qt",
    TiToF32 "__floattisf" "fq", TiToF64 "__floattidf" "dq", TiToF80 "__floattixf" "xq", TiToF128 "__floattitf" "tq",
    UTiToF32 "__floatuntisf" "fq", UTiToF64 "__floatuntidf" "dq", UTiToF80 "__floatuntixf" "xq", UTiToF128 "__floatuntitf" "tq",
    AddTf "__addtf3" "ttt", SubTf "__subtf3" "ttt", MulTf "__multf3" "ttt", DivTf "__divtf3" "ttt",
    EqTf "__eqtf2" "itt", LtTf "__lttf2" "itt", LeTf "__letf2" "itt", GtTf "__gttf2" "itt", GeTf "__getf2" "itt", UnoTf "__unordtf2" "itt",
    F32ToF128 "__extendsftf2" "tf", F64ToF128 "__extenddftf2" "td", F80ToF128 "__extendxftf2" "tx",
    F128ToF32 "__trunctfsf2" "ft", F128ToF64 "__trunctfdf2" "dt", F128ToF80 "__trunctfxf2" "xt",
    F128ToI32 "__fixtfsi" "it", F128ToI64 "__fixtfdi" "lt", F128ToU32 "__fixunstfsi" "it", F128ToU64 "__fixunstfdi" "lt",
    I32ToF128 "__floatsitf" "ti", I64ToF128 "__floatditf" "tl", U32ToF128 "__floatunsitf" "ti", U64ToF128 "__floatunditf" "tl",
}

/// Number in [`Ctx::runtime`].
pub fn math(m: M, ty: Ty) -> usize {
    let k = match ty.kind() {
        Kind::F32 => 0,
        Kind::F64 => 1,
        Kind::F80 => 2,
        _ => 3,
    };
    m as usize * 4 + k
}
pub fn other(r: Rt) -> usize {
    MATH.len() * 4 + r as usize
}

/// Signatures that carry no function: inline assembly made here.
pub const ASM_CMPXCHG16B: usize = MATH.len() * 4 + RT.len();
/// `strings.rs`: results and arguments in the order of its `SIGS`.
pub const ASM_STRINGS: usize = ASM_CMPXCHG16B + 1;
/// The flag of `newer.rs`, when the program has one.
pub const V2_FLAG: usize = ASM_STRINGS + crate::strings::SIGS;

fn sig_of(ctx: &mut Ctx, desc: &str, float: Ty) -> SigId {
    let ty = |c: u8| match c {
        b'f' => float,
        b'd' => Ty::F64,
        b'x' => Ty::F80,
        b't' => Ty::F128,
        b'i' => Ty::I32,
        b'l' => Ty::I64,
        b'q' => Ty::I128,
        b'h' => Ty::F16,
        b'p' => Ty::PTR,
        _ => Ty::VOID,
    };
    let b = desc.as_bytes();
    let params = b[1..].iter().map(|&c| ty(c)).collect();
    ctx.sig(Sig { ret: ty(b[0]), params, ..Default::default() })
}

pub fn libcalls(ctx: &mut Ctx) {
    if ctx.runtime.is_empty() {
        runtime(ctx);
    }
    legal_sigs(ctx);
}

fn runtime(ctx: &mut Ctx) {
    const FLOATS: [(Ty, &str, &str); 4] =
        [(Ty::F32, "f", "s"), (Ty::F64, "", "d"), (Ty::F80, "l", "x"), (Ty::F128, "f128", "t")];
    let mut list: Vec<(String, &str, Ty)> = Vec::with_capacity(ASM_CMPXCHG16B);
    for (name, sig) in MATH {
        for (ty, suffix, letter) in FLOATS {
            let name = if name.contains('?') { name.replace('?', letter) } else { format!("{name}{suffix}") };
            list.push((name, sig, ty));
        }
    }
    list.extend(RT.iter().map(|&(name, sig)| (name.to_string(), sig, Ty::F32)));
    // The module may declare or even define some of them.
    let mut known: Map<&[u8], Sym> = list.iter().map(|x| (x.0.as_bytes(), Sym(u32::MAX))).collect();
    for (i, s) in ctx.syms.iter().enumerate() {
        if s.is_func()
            && let Some(k) = known.get_mut(ctx.bytes(s.name))
        {
            *k = Sym(i as u32);
        }
    }
    let known: Vec<Sym> = list.iter().map(|x| known[x.0.as_bytes()]).collect();
    ctx.syms.reserve(list.len());
    for ((name, desc, float), sym) in list.iter().zip(known) {
        let sig = sig_of(ctx, desc, *float);
        let sym = if sym.0 != u32::MAX {
            sym
        } else {
            let name = ctx.str(name.as_bytes());
            let attrs = FnAttr::NOUNWIND | FnAttr::WILLRETURN;
            ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: None, attrs }))
        };
        ctx.runtime.push((sym, sig));
    }
    // cmpxchg16b: (ptr, new low, new high, old low, old high) -> {low, high, equal}
    let ret = ctx.types.strukt(&[Ty::I64, Ty::I64, Ty::I8], false);
    let params = [Ty::PTR, Ty::I64, Ty::I64, Ty::I64, Ty::I64].into();
    let sig = ctx.sig(Sig { ret, params, ..Default::default() });
    ctx.runtime.push((Sym(u32::MAX), sig));
    for (ret, params) in crate::strings::sigs() {
        let sig = ctx.sig(Sig { ret, params: params.into(), ..Default::default() });
        ctx.runtime.push((Sym(u32::MAX), sig));
    }
    // Result types of the intrinsics that legal makes.
    ctx.types.strukt(&[Ty::I64, Ty::I64], false);
    ctx.types.strukt(&[Ty::I8, Ty::I64], false);
    ctx.types.strukt(&[Ty::I8, Ty::I32], false);
}

fn legal_sigs(ctx: &mut Ctx) {
    let n = ctx.sigs.len();
    for i in ctx.legal_sigs.len()..n {
        let mut out = [SigId(i as u32); 3];
        for (level, out) in out.iter_mut().enumerate() {
            let caps = Caps::level(level);
            if let Some(s) = legal_sig(ctx, i, caps) {
                *out = ctx.sig(s);
            }
        }
        ctx.legal_sigs.push(out);
    }
    // The ones just made are legal, at least for the level they were made for.
    for i in ctx.legal_sigs.len()..ctx.sigs.len() {
        ctx.legal_sigs.push([SigId(i as u32); 3]);
    }
}

/// Does a result of these pieces fit in registers?
pub fn fits(pieces: &[Ty]) -> bool {
    let (mut int, mut sse, mut x87) = (0, 0, 0);
    pieces.iter().all(|t| {
        let (n, max) = match t.kind() {
            Kind::F80 => (&mut x87, 2),
            Kind::Vec { .. } => (&mut sse, 4),
            Kind::F32 | Kind::F64 | Kind::F128 => (&mut sse, 2),
            _ => (&mut int, 3),
        };
        *n += 1;
        *n <= max
    })
}

/// `None` when it is legal already.
fn legal_sig(ctx: &mut Ctx, i: usize, caps: Caps) -> Option<Sig> {
    let s = &ctx.sigs[i];
    let same = |t: Ty, p: &[Ty]| p.len() == 1 && p[0] == t;
    let mut ret = Vec::new();
    abi_pieces(&ctx.types, caps, s.ret, &mut ret);
    let demoted = !fits(&ret);
    let flat = match s.ret.kind() {
        Kind::Agg(_) => matches!(ctx.types.def(s.ret), TypeDef::Struct { fields, .. } if fields.len() > 1 && **fields == ret[..]),
        Kind::Void => true,
        _ => same(s.ret, &ret),
    };
    let mut params = Vec::with_capacity(s.params.len() + 1);
    let mut changed = demoted || !flat;
    for &t in &s.params {
        let at = params.len();
        abi_pieces(&ctx.types, caps, t, &mut params);
        changed |= !same(t, &params[at..]);
    }
    if !changed {
        return None;
    }
    let s = s.clone();
    let mut list = Vec::with_capacity(params.len() + 1);
    if demoted {
        let align = ctx.types.align(s.ret).trailing_zeros() as u8;
        list.push(Piece { ty: Ty::PTR, attr: Param { attrs: ParamAttr::SRET | ParamAttr::NOALIAS, align, size: 0 }, pair: false });
    }
    for (k, &t) in s.params.iter().enumerate() {
        add_pieces(&ctx.types, caps, t, s.attr(k), &mut list);
    }
    let list: Vec<Piece> = match arrange(&list, s.cc) {
        Some(order) => order.into_iter().map(|k| k.map_or(FILLER, |k| list[k])).collect(),
        None => list,
    };
    let params: Vec<Ty> = list.iter().map(|p| p.ty).collect();
    // (Without fillers, the code generator must know the first half of an i128: its place on the stack is a multiple of 16.)
    let half = Param { align: 4, ..Param::default() };
    let own = matches!(s.cc, CallConv::PreserveNone | CallConv::RegCall);
    let mut attrs: Vec<Param> = list.iter().map(|p| if own && p.pair { half } else { p.attr }).collect();
    // Attributes of variable arguments keep their distance from the fixed ones.
    attrs.extend(s.param_attrs.iter().skip(s.params.len()));
    let (ret, ret_attr) = match &ret[..] {
        _ if demoted => (Ty::VOID, Param::default()),
        [] => (Ty::VOID, Param::default()),
        [t] if *t == s.ret => (*t, s.ret_attr),
        [t] => (*t, Param::default()),
        _ if flat => (s.ret, s.ret_attr),
        many => (ctx.types.strukt(many, false), Param::default()),
    };
    Some(Sig { ret, params: params.into(), vararg: s.vararg, cc: s.cc, ret_attr, param_attrs: attrs.into() })
}

/// An argument, once legal: what one register holds.
#[derive(Copy, Clone, Debug)]
pub struct Piece {
    pub ty: Ty,
    pub attr: Param,
    /// This one and the next are the halves of an i128.
    pub pair: bool,
}
/// Only there to take a place.
const FILLER: Piece = Piece { ty: Ty::I64, attr: Param { attrs: ParamAttr::NONE, align: 0, size: 0 }, pair: false };

/// Appends the pieces of an argument.
pub fn add_pieces(types: &Types, caps: Caps, t: Ty, attr: Param, out: &mut Vec<Piece>) {
    let mut p = Vec::new();
    abi_pieces(types, caps, t, &mut p);
    // Only an argument of exactly this type: LLVM treats i96, and those in aggregates or vectors, as separate i64.
    let halves = t == Ty::I128;
    // Extended by who made the pieces.
    let changed = Param { attrs: attr.attrs.without(ParamAttr::ZEXT | ParamAttr::SEXT), ..attr };
    out.extend(p.iter().enumerate().map(|(j, &ty)| Piece {
        ty,
        attr: if p[..] == [t] { attr } else if p.len() == 1 { changed } else { Param::default() },
        pair: halves && j == 0,
    }));
}

/// An i128 is either in two registers or on the stack at a multiple of 16, and then leaves the last register to who comes next.
/// Nothing says so to the code generator: put the arguments in an order, with fillers (`None`), that ends there by the
/// usual rules. `None` when they are fine as they are. (Conventions with their own registers have no such rule.)
pub fn arrange(list: &[Piece], cc: CallConv) -> Option<Vec<Option<usize>>> {
    if !list.iter().any(|p| p.pair) || matches!(cc, CallConv::PreserveNone | CallConv::RegCall | CallConv::Win64) {
        return None;
    }
    let (mut gpr, mut sse, mut stack) = (0u32, 0u32, 0u64);
    // In registers, on the stack: each in order.
    let (mut regs, mut later): (Vec<Option<usize>>, Vec<usize>) = (Vec::new(), Vec::new());
    let mut k = 0;
    while k < list.len() {
        let p = &list[k];
        if p.pair {
            if gpr + 2 <= 6 {
                gpr += 2;
                regs.extend([Some(k), Some(k + 1)]);
            } else {
                later.extend([k, k + 1]);
            }
            k += 2;
            continue;
        }
        let class = match p.ty.kind() {
            _ if p.attr.attrs.has(ParamAttr::BYVAL) => None,
            Kind::F80 => None,
            Kind::Int(_) | Kind::Ptr => Some((&mut gpr, 6)),
            _ => Some((&mut sse, 8)),
        };
        match class {
            Some((n, max)) if *n < max => {
                *n += 1;
                regs.push(Some(k));
            }
            _ => later.push(k),
        }
        k += 1;
    }
    // A pair on the stack while registers are left would go there.
    if later.iter().any(|&k| list[k].pair) {
        regs.extend((gpr..6).map(|_| None));
    }
    let mut out = regs;
    for k in later {
        let p = &list[k];
        let (size, align) = match p.ty.kind() {
            _ if p.attr.attrs.has(ParamAttr::BYVAL) => ((p.attr.size as u64).next_multiple_of(8), 1u64 << p.attr.align),
            Kind::F80 => (16, 16),
            _ if p.pair => (8, 16),
            _ => ((p.ty.store_bytes() as u64).next_multiple_of(8), (p.ty.store_bytes() as u64).next_power_of_two()),
        };
        let align = align.max(8);
        if p.pair && stack % 16 != 0 {
            out.push(None);
            stack += 8;
        }
        stack = stack.next_multiple_of(align) + size;
        out.push(Some(k));
    }
    let same = out.len() == list.len() && out.iter().enumerate().all(|(i, k)| *k == Some(i));
    (!same).then_some(out)
}
