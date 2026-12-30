//! x86 intrinsics with an exact meaning in ordinary operations: passes then see through them, and code generation finds the
//! instruction again where there is one. The other ones are in [`Intrinsic`].
use super::*;

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum X86 {
    /// (a, b, mask): b where the sign bit of the mask is set.
    BlendV,
    /// Shl, LShr or AShr. By an i32, by the low 64 bits of a vector, lane by lane. Counts past the width give 0 or the sign.
    ShiftBy(Op),
    ShiftLow(Op),
    ShiftLanes(Op),
    /// (pointer, mask in the sign bits), and (pointer, mask, value).
    MaskLoad,
    MaskStore,
    /// Rounded up, unsigned.
    Avg,
    /// (a, b): a, 0 or -a after the sign of b.
    Sign,
    MulHighRound,
    /// Neighbours, by 128-bit half: with an operation, or a saturating intrinsic.
    Horizontal(Op),
    HorizontalSat(Intrinsic),
    /// Subtracts in even lanes, adds in odd ones. The second: on a product.
    AddSub,
    FmAddSub,
    /// Compares lane 0, to an i32.
    Compare(FPred),
    /// `a OP b ? a : b`
    Pick(FPred),
    /// All bits (or signs, for floats) of `a & b` null; of `!a & b`; neither.
    TestZ,
    TestC,
    TestNzc,
    /// Doubles to the low i32 lanes, with the scalar intrinsic given.
    ToInt(Intrinsic),
    PdToPs,
    SdToSs,
    /// A 128-bit intrinsic on each 128-bit piece.
    Pieces(Intrinsic),
    /// (a, indices): lanes of a, inside each 128-bit piece.
    PermuteLanes,
    LoadAny,
    /// (vector, how), and (a, b, how): lane 0 of b, the others of a.
    RoundBy,
    RoundLow,
    /// (a, b, how): a lane of b in a lane of a, then zeros where the low bits say so.
    InsertLane,
    /// (a, b, mask): products added in a 128-bit piece, where the high half of the mask says so, put where the low half says so.
    Dot,
}

/// What the immediate of `roundps` asks for. Bit 3 only keeps an exception flag from being raised.
fn rounding(how: u64) -> Intrinsic {
    match how & 7 {
        0 => Intrinsic::RoundEven,
        1 => Intrinsic::Floor,
        2 => Intrinsic::Ceil,
        3 => Intrinsic::TruncF,
        _ if how & 8 == 0 => Intrinsic::Rint,
        _ => Intrinsic::NearbyInt,
    }
}

/// `name`: what follows "llvm.x86.".
pub fn kind(name: &str) -> Option<X86> {
    use Intrinsic::*;
    use X86::*;
    let (set, rest) = name.split_once('.')?;
    let rest = rest.strip_suffix(".256").or(rest.strip_suffix(".128")).unwrap_or(rest);
    Some(match (set, rest) {
        ("sse41", "blendvps" | "blendvpd" | "pblendvb") | ("avx", "blendv.ps" | "blendv.pd") | ("avx2", "pblendvb") => BlendV,
        ("sse2" | "avx2", "pslli.w" | "pslli.d" | "pslli.q") => ShiftBy(Op::Shl),
        ("sse2" | "avx2", "psrli.w" | "psrli.d" | "psrli.q") => ShiftBy(Op::LShr),
        ("sse2" | "avx2", "psrai.w" | "psrai.d") => ShiftBy(Op::AShr),
        ("sse2" | "avx2", "psll.w" | "psll.d" | "psll.q") => ShiftLow(Op::Shl),
        ("sse2" | "avx2", "psrl.w" | "psrl.d" | "psrl.q") => ShiftLow(Op::LShr),
        ("sse2" | "avx2", "psra.w" | "psra.d") => ShiftLow(Op::AShr),
        ("avx2", "psllv.d" | "psllv.q") => ShiftLanes(Op::Shl),
        ("avx2", "psrlv.d" | "psrlv.q") => ShiftLanes(Op::LShr),
        ("avx2", "psrav.d") => ShiftLanes(Op::AShr),
        ("avx" | "avx2", "maskload.ps" | "maskload.pd" | "maskload.d" | "maskload.q") => MaskLoad,
        ("avx" | "avx2", "maskstore.ps" | "maskstore.pd" | "maskstore.d" | "maskstore.q") => MaskStore,
        ("sse2" | "avx2", "pavg.b" | "pavg.w") => Avg,
        ("ssse3" | "avx2", "psign.b" | "psign.w" | "psign.d") => Sign,
        ("ssse3" | "avx2", "pmul.hr.sw") => MulHighRound,
        ("ssse3" | "avx2", "phadd.w" | "phadd.d") => Horizontal(Op::Add),
        ("ssse3" | "avx2", "phsub.w" | "phsub.d") => Horizontal(Op::Sub),
        ("ssse3" | "avx2", "phadd.sw") => HorizontalSat(SAddSat),
        ("ssse3" | "avx2", "phsub.sw") => HorizontalSat(SSubSat),
        ("sse3" | "avx", "hadd.ps" | "hadd.pd") => Horizontal(Op::FAdd),
        ("sse3" | "avx", "hsub.ps" | "hsub.pd") => Horizontal(Op::FSub),
        ("sse3" | "avx", "addsub.ps" | "addsub.pd") => AddSub,
        ("fma", "vfmaddsub.ps" | "vfmaddsub.pd") => FmAddSub,
        ("sse" | "sse2", _) if rest.starts_with("comi") || rest.starts_with("ucomi") => {
            match rest.trim_start_matches('u').strip_prefix("comi")?.split_once('.')?.0 {
                "eq" => Compare(FPred::Oeq),
                "lt" => Compare(FPred::Olt),
                "le" => Compare(FPred::Ole),
                "gt" => Compare(FPred::Ogt),
                "ge" => Compare(FPred::Oge),
                "neq" => Compare(FPred::Une),
                _ => return None,
            }
        }
        ("avx", "min.ps" | "min.pd") => Pick(FPred::Olt),
        ("avx", "max.ps" | "max.pd") => Pick(FPred::Ogt),
        ("sse41" | "avx", "ptestz" | "vtestz.ps" | "vtestz.pd") => TestZ,
        ("sse41" | "avx", "ptestc" | "vtestc.ps" | "vtestc.pd") => TestC,
        ("sse41" | "avx", "ptestnzc" | "vtestnzc.ps" | "vtestnzc.pd") => TestNzc,
        ("sse2", "cvtpd2dq") | ("avx", "cvt.pd2dq") => ToInt(X86Cvtsd2si),
        ("sse2", "cvttpd2dq") | ("avx", "cvtt.pd2dq") => ToInt(X86Cvttsd2si),
        ("sse2", "cvtpd2ps") | ("avx", "cvt.pd2.ps") => PdToPs,
        ("sse2", "cvtsd2ss") => SdToSs,
        ("avx", "cvt.ps2dq") => Pieces(X86Cvtps2dq),
        ("avx", "cvtt.ps2dq") => Pieces(X86Cvttps2dq),
        ("avx", "rcp.ps") => Pieces(X86Rcpps),
        ("avx", "rsqrt.ps") => Pieces(X86Rsqrtps),
        ("pclmulqdq", "256" | "512") => Pieces(X86Pclmulqdq),
        ("aesni", "aesenc" | "aesenc.512") if name != "aesni.aesenc" => Pieces(X86Aesenc),
        ("aesni", "aesenclast" | "aesenclast.512") if name != "aesni.aesenclast" => Pieces(X86Aesenclast),
        ("aesni", "aesdec" | "aesdec.512") if name != "aesni.aesdec" => Pieces(X86Aesdec),
        ("aesni", "aesdeclast" | "aesdeclast.512") if name != "aesni.aesdeclast" => Pieces(X86Aesdeclast),
        ("avx", "vpermilvar.ps" | "vpermilvar.pd") => PermuteLanes,
        ("sse3" | "avx", "ldu.dq") => LoadAny,
        ("sse41", "round.ps" | "round.pd") | ("avx", "round.ps" | "round.pd") => RoundBy,
        ("sse41", "round.ss" | "round.sd") => RoundLow,
        ("sse41", "insertps") => InsertLane,
        ("sse41", "dpps" | "dppd") | ("avx", "dp.ps") => Dot,
        _ => return None,
    })
}

/// Instructions being added at one place.
struct B<'a> {
    f: &'a mut Func,
    at: At,
}

impl B<'_> {
    fn add(&mut self, i: Inst) -> Val {
        emit(self.f, self.at, i)
    }
    fn bin(&mut self, op: Op, a: Val, b: Val) -> Val {
        self.add(Inst::bin(op, self.f.ty(a), a, b))
    }
    fn icmp(&mut self, p: IPred, a: Val, b: Val) -> Val {
        self.add(Inst { ty: self.f.ty(a).with_scalar(Ty::I1), ..Inst::icmp(p, a, b) })
    }
    fn fcmp(&mut self, p: FPred, a: Val, b: Val) -> Val {
        let i = Inst::bin(Op::FCmp, self.f.ty(a).with_scalar(Ty::I1), a, b);
        self.add(Inst { sub: p as u16, ..i })
    }
    fn select(&mut self, c: Val, a: Val, b: Val) -> Val {
        self.add(Inst::select(self.f.ty(a), c, a, b))
    }
    fn call(&mut self, n: Intrinsic, ret: Ty, args: &[Val]) -> Val {
        let a = self.f.add_extra_vals(args);
        self.add(Inst { sub: n as u16, ..Inst::new(Op::Intrin, ret, a, args.len() as u32, 0) })
    }
    fn shuffle(&mut self, a: Val, b: Val, mask: &[u32]) -> Val {
        let ty = Ty::vec(mask.len() as u32, self.f.ty(a).scalar()).unwrap();
        let c = self.f.add_extra(mask);
        self.add(Inst::new(Op::Shuffle, ty, a.0, b.0, c))
    }
    fn cast(&mut self, op: Op, v: Val, ty: Ty) -> Val {
        if self.f.ty(v) == ty { v } else { self.add(Inst::un(op, ty, v)) }
    }
    fn lane(&mut self, v: Val, i: u32) -> Val {
        let i = self.f.iconst(Ty::I32, i as u64);
        self.add(Inst::new(Op::ExtractElt, self.f.ty(v).scalar(), v.0, i.0, 0))
    }
    fn set_lane(&mut self, v: Val, x: Val, i: u32) -> Val {
        let i = self.f.iconst(Ty::I32, i as u64);
        self.add(Inst::new(Op::InsertElt, self.f.ty(v), v.0, x.0, i.0))
    }
    /// The same number in every lane.
    fn all(&mut self, ty: Ty, k: u64) -> Val {
        let e = self.f.iconst(ty.scalar(), k);
        aggregate(self.f, self.at, ty, &vec![e; ty.lanes() as usize])
    }
    fn splat(&mut self, ty: Ty, x: Val) -> Val {
        if self.f.op(x).is_const() {
            return aggregate(self.f, self.at, ty, &vec![x; ty.lanes() as usize]);
        }
        let p = self.f.poison(ty);
        let v = self.set_lane(p, x, 0);
        self.shuffle(v, p, &vec![0; ty.lanes() as usize])
    }
    /// A vector of the same shape made of integers.
    fn ints(&mut self, v: Val) -> Val {
        let t = self.f.ty(v);
        self.cast(Op::BitCast, v, t.with_scalar(Ty::int(t.scalar().bits())))
    }
    fn negative(&mut self, v: Val) -> Val {
        let v = self.ints(v);
        let z = self.f.zero(self.f.ty(v));
        self.icmp(IPred::Slt, v, z)
    }
    /// Shifts by a scalar count of any size.
    fn shift(&mut self, op: Op, v: Val, n: Val) -> Val {
        let (ty, from) = (self.f.ty(v), self.f.ty(n));
        let width = ty.scalar().bits() as u64;
        let resize = if from.bits() < width as u32 { Op::ZExt } else { Op::Trunc };
        if op == Op::AShr {
            let last = self.f.iconst(from, width - 1);
            let n = match self.f.as_iconst(n) {
                Some(k) => self.f.iconst(from, k.min(width - 1)),
                None => {
                    let c = self.icmp(IPred::Ult, n, last);
                    self.select(c, n, last)
                }
            };
            return self.shift_by_lane(op, resize, v, n);
        }
        let zero = self.f.zero(ty);
        match self.f.as_iconst(n) {
            Some(k) if k >= width => zero,
            Some(_) => self.shift_by_lane(op, resize, v, n),
            None => {
                let (w, z) = (self.f.iconst(from, width), self.f.iconst(from, 0));
                let c = self.icmp(IPred::Ult, n, w);
                let n = self.select(c, n, z);
                let r = self.shift_by_lane(op, resize, v, n);
                self.select(c, r, zero)
            }
        }
    }
    fn shift_by_lane(&mut self, op: Op, resize: Op, v: Val, n: Val) -> Val {
        let ty = self.f.ty(v);
        let n = match self.f.as_iconst(n) {
            Some(k) => self.f.iconst(ty.scalar(), k),
            None => self.cast(resize, n, ty.scalar()),
        };
        let n = self.splat(ty, n);
        self.bin(op, v, n)
    }
    /// Is every bit (every sign, for floats) of `v` zero?
    fn is_null(&mut self, v: Val, signs: bool) -> Val {
        let ty = self.f.ty(v);
        let x = if signs {
            let s = self.negative(v);
            self.cast(Op::BitCast, s, Ty::int(ty.lanes()))
        } else {
            self.call(Intrinsic::ReduceOr, ty.scalar(), &[v])
        };
        let z = self.f.iconst(self.f.ty(x), 0);
        self.icmp(IPred::Eq, x, z)
    }
}

/// Adds the instructions; returns the result, `None` for a store.
pub(super) fn lower(f: &mut Func, at: At, kind: X86, ret: Ty, args: &[Val]) -> Result<Option<Val>, String> {
    use X86::*;
    let need = match kind {
        LoadAny | ToInt(_) | PdToPs => 1,
        BlendV | FmAddSub | MaskStore | RoundLow | InsertLane | Dot => 3,
        Pieces(_) => 1,
        _ => 2,
    };
    if args.len() < need {
        return Err("x86 intrinsic called with too few arguments".into());
    }
    let mut b = B { f, at };
    let n = ret.lanes();
    let a = args[0];
    let ty = b.f.ty(a);
    let second = args.get(1).copied().unwrap_or(a);
    Ok(Some(match kind {
        BlendV => {
            let c = b.negative(args[2]);
            b.select(c, second, a)
        }
        ShiftBy(op) => b.shift(op, a, second),
        ShiftLow(op) => {
            let q = b.cast(Op::BitCast, second, Ty::vec(2, Ty::I64).unwrap());
            let q = b.lane(q, 0);
            b.shift(op, a, q)
        }
        ShiftLanes(op) => {
            let w = ty.scalar().bits() as u64;
            let limit = b.all(ty, w);
            let c = b.icmp(IPred::Ult, second, limit);
            let past = b.all(ty, if op == Op::AShr { w - 1 } else { 0 });
            let k = b.select(c, second, past);
            let r = b.bin(op, a, k);
            if op == Op::AShr {
                r
            } else {
                let z = b.f.zero(ty);
                b.select(c, r, z)
            }
        }
        MaskLoad => {
            let (m, z) = (b.negative(second), b.f.zero(ret));
            b.call(Intrinsic::MaskedLoad, ret, &[a, m, z])
        }
        MaskStore => {
            let m = b.negative(second);
            b.call(Intrinsic::MaskedStore, Ty::VOID, &[args[2], a, m]);
            return Ok(None);
        }
        Avg => {
            // Exact: a + b = 2 (a | b) - (a ^ b).
            let (o, x, one) = (b.bin(Op::Or, a, second), b.bin(Op::Xor, a, second), b.all(ty, 1));
            let h = b.bin(Op::LShr, x, one);
            b.bin(Op::Sub, o, h)
        }
        Sign => {
            let z = b.f.zero(ty);
            let neg = b.bin(Op::Sub, z, a);
            let c = b.negative(second);
            let s = b.select(c, neg, a);
            let c = b.icmp(IPred::Eq, second, z);
            b.select(c, z, s)
        }
        MulHighRound => {
            let wide = ty.with_scalar(Ty::I32);
            let (x, y) = (b.cast(Op::SExt, a, wide), b.cast(Op::SExt, second, wide));
            let (p, k, one) = (b.bin(Op::Mul, x, y), b.all(wide, 14), b.all(wide, 1));
            let p = b.bin(Op::AShr, p, k);
            let p = b.bin(Op::Add, p, one);
            let p = b.bin(Op::AShr, p, one);
            b.cast(Op::Trunc, p, ty)
        }
        Horizontal(_) | HorizontalSat(_) => {
            let per = 128 / ty.scalar().bits();
            // Lane i of the result takes a pair of a, then of b, in its own 128 bits.
            let first = |i: u32| {
                let (piece, i) = (i / per, i % per);
                piece * per + 2 * i % per + if i >= per / 2 { n } else { 0 }
            };
            let x: Vec<u32> = (0..n).map(first).collect();
            let y: Vec<u32> = x.iter().map(|l| l + 1).collect();
            let (x, y) = (b.shuffle(a, second, &x), b.shuffle(a, second, &y));
            match kind {
                Horizontal(op) => b.bin(op, x, y),
                HorizontalSat(i) => b.call(i, ty, &[x, y]),
                _ => unreachable!(),
            }
        }
        AddSub | FmAddSub => {
            let (sub, add) = if kind == AddSub {
                (b.bin(Op::FSub, a, second), b.bin(Op::FAdd, a, second))
            } else {
                let neg = b.add(Inst::un(Op::FNeg, ty, args[2]));
                (b.call(Intrinsic::Fma, ty, &[a, second, neg]), b.call(Intrinsic::Fma, ty, &[a, second, args[2]]))
            };
            let mask: Vec<u32> = (0..n).map(|i| if i % 2 == 0 { i } else { n + i }).collect();
            b.shuffle(sub, add, &mask)
        }
        Compare(p) => {
            let (x, y) = (b.lane(a, 0), b.lane(second, 0));
            let c = b.fcmp(p, x, y);
            b.cast(Op::ZExt, c, ret)
        }
        Pick(p) => {
            let c = b.fcmp(p, a, second);
            b.select(c, a, second)
        }
        TestZ | TestC | TestNzc => {
            let signs = ty.scalar().is_float();
            let (x, y) = (b.ints(a), b.ints(second));
            let mut null = |not: bool| {
                let ones = b.all(b.f.ty(x), u64::MAX);
                let x = if not { b.bin(Op::Xor, x, ones) } else { x };
                let v = b.bin(Op::And, x, y);
                b.is_null(v, signs)
            };
            let c = match kind {
                TestZ => null(false),
                TestC => null(true),
                _ => {
                    let (z, c) = (null(false), null(true));
                    let (yes, any) = (b.f.iconst(Ty::I1, 1), b.bin(Op::Or, z, c));
                    b.bin(Op::Xor, any, yes)
                }
            };
            b.cast(Op::ZExt, c, ret)
        }
        ToInt(i) => {
            let (mut r, p) = (b.f.zero(ret), b.f.poison(ty));
            for l in 0..ty.lanes() {
                let x = b.shuffle(a, p, &[l, u32::MAX]);
                let x = b.call(i, Ty::I32, &[x]);
                r = b.set_lane(r, x, l);
            }
            r
        }
        PdToPs => {
            let half = ty.with_scalar(Ty::F32);
            let x = b.cast(Op::FpTrunc, a, half);
            if half == ret {
                x
            } else {
                let z = b.f.zero(half);
                b.shuffle(x, z, &[0, 1, 2, 3])
            }
        }
        SdToSs => {
            let x = b.lane(second, 0);
            let x = b.cast(Op::FpTrunc, x, Ty::F32);
            b.set_lane(a, x, 0)
        }
        Pieces(i) => {
            let count = ret.bits() / 128;
            let mut parts: Vec<Val> = Vec::new();
            for k in 0..count {
                let mut v = Vec::new();
                for &x in args {
                    let t = b.f.ty(x);
                    if !t.is_vec() {
                        v.push(x);
                        continue;
                    }
                    let (n, p) = (t.lanes() / count, b.f.poison(t));
                    v.push(b.shuffle(x, p, &(k * n..(k + 1) * n).collect::<Vec<_>>()));
                }
                parts.push(b.call(i, Ty::vec(n / count, ret.scalar()).unwrap(), &v));
            }
            while parts.len() > 1 {
                let two = 2 * b.f.ty(parts[0]).lanes();
                let mask: Vec<u32> = (0..two).collect();
                parts = parts.chunks(2).map(|p| b.shuffle(p[0], p[1], &mask)).collect();
            }
            parts[0]
        }
        PermuteLanes => {
            let per = 128 / ty.scalar().bits();
            // One bit for a double, the second one of the index.
            let (down, mask) = if per == 2 { (1, 1) } else { (0, 3) };
            if let Some(k) = b.f.const_bytes(second) {
                let w = k.len() / n as usize;
                let lanes: Vec<u32> = (0..n).map(|i| i / per * per + (k[i as usize * w] as u32 >> down & mask)).collect();
                let p = b.f.poison(ty);
                b.shuffle(a, p, &lanes)
            } else {
                let it = b.f.ty(second);
                let (d, m) = (b.all(it, down as u64), b.all(it, mask as u64));
                let x = b.bin(Op::LShr, second, d);
                let x = b.bin(Op::And, x, m);
                let mut r = b.f.poison(ty);
                for i in 0..n {
                    let (l, base) = (b.lane(x, i), b.f.iconst(it.scalar(), (i / per * per) as u64));
                    let l = b.bin(Op::Or, l, base);
                    let e = b.add(Inst::new(Op::ExtractElt, ty.scalar(), a.0, l.0, 0));
                    r = b.set_lane(r, e, i);
                }
                r
            }
        }
        LoadAny => b.add(Inst::load(ret, a, Mem::plain(0))),
        RoundBy => {
            let how = b.f.as_iconst(second).ok_or("the rounding of an x86 intrinsic must be a constant")?;
            b.call(rounding(how), ret, &[a])
        }
        RoundLow => {
            let how = b.f.as_iconst(args[2]).ok_or("the rounding of an x86 intrinsic must be a constant")?;
            let x = b.lane(second, 0);
            let x = b.call(rounding(how), ty.scalar(), &[x]);
            b.set_lane(a, x, 0)
        }
        InsertLane => {
            let how = b.f.as_iconst(args[2]).ok_or("the lanes of an x86 insertion must be constants")? as u32;
            let x = b.lane(second, how >> 6 & 3);
            let v = b.set_lane(a, x, how >> 4 & 3);
            let (z, lanes) = (b.f.zero(ty), [0, 1, 2, 3].map(|i| if how >> i & 1 != 0 { 4 + i } else { i }));
            if how & 15 == 0 { v } else { b.shuffle(v, z, &lanes) }
        }
        Dot => {
            let mask = b.f.as_iconst(args[2]).ok_or("the mask of an x86 dot product must be a constant")? as u32;
            let (per, z) = (128 / ty.scalar().bits(), b.f.zero(ty));
            let p = b.bin(Op::FMul, a, second);
            let pick = |bits: u32| -> Vec<u32> { (0..n).map(|i| if bits >> (i % per) & 1 != 0 { i } else { n + i }).collect() };
            let mut s = b.shuffle(p, z, &pick(mask >> 4));
            // Neighbours first, then the two sums.
            let mut step = 1;
            while step < per {
                let other: Vec<u32> = (0..n).map(|i| i ^ step).collect();
                let u = b.f.poison(ty);
                let t = b.shuffle(s, u, &other);
                s = b.bin(Op::FAdd, s, t);
                step *= 2;
            }
            b.shuffle(s, z, &pick(mask))
        }
    }))
}
