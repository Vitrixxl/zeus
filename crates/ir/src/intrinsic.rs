//! The LLVM intrinsics Zeus knows. The rest is refused by the readers, with its name.

/// How an intrinsic behaves.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Effect {
    /// Only depends on its arguments: can be merged, moved, dropped.
    Pure,
    /// Can be dropped when unused, but not moved freely.
    Read,
    /// Must stay where it is.
    Effect,
}

macro_rules! intrinsics {
    ($($(#[$m:meta])* $v:ident $name:literal $e:ident),* $(,)?) => {
        /// An intrinsic. The type is that of its result (and arguments): no type suffix here.
        #[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
        #[repr(u16)]
        pub enum Intrinsic { $($(#[$m])* $v),* }
        const TABLE: &[(Intrinsic, &str, Effect)] = &[$((Intrinsic::$v, $name, Effect::$e)),*];
    };
}

intrinsics! {
    // Integers. Vectors allowed.
    Ctpop "llvm.ctpop" Pure,
    /// (x, i1 zero is poison)
    Ctlz "llvm.ctlz" Pure,
    Cttz "llvm.cttz" Pure,
    Bswap "llvm.bswap" Pure,
    BitReverse "llvm.bitreverse" Pure,
    Fshl "llvm.fshl" Pure,
    Fshr "llvm.fshr" Pure,
    Abs "llvm.abs" Pure,
    SMin "llvm.smin" Pure,
    SMax "llvm.smax" Pure,
    UMin "llvm.umin" Pure,
    UMax "llvm.umax" Pure,
    /// -1, 0 or 1
    UCmp "llvm.ucmp" Pure,
    SCmp "llvm.scmp" Pure,
    SAddO "llvm.sadd.with.overflow" Pure,
    UAddO "llvm.uadd.with.overflow" Pure,
    SSubO "llvm.ssub.with.overflow" Pure,
    USubO "llvm.usub.with.overflow" Pure,
    SMulO "llvm.smul.with.overflow" Pure,
    UMulO "llvm.umul.with.overflow" Pure,
    SAddSat "llvm.sadd.sat" Pure,
    UAddSat "llvm.uadd.sat" Pure,
    SSubSat "llvm.ssub.sat" Pure,
    USubSat "llvm.usub.sat" Pure,
    SShlSat "llvm.sshl.sat" Pure,
    UShlSat "llvm.ushl.sat" Pure,
    /// Any integer up to LLVM 23, but readers only take i32 and i64.
    Pdep "llvm.pdep" Pure,
    Pext "llvm.pext" Pure,

    // Floats. Vectors allowed. Those without an instruction become libm calls.
    Fabs "llvm.fabs" Pure,
    Sqrt "llvm.sqrt" Pure,
    Copysign "llvm.copysign" Pure,
    Floor "llvm.floor" Pure,
    Ceil "llvm.ceil" Pure,
    TruncF "llvm.trunc" Pure,
    Rint "llvm.rint" Pure,
    NearbyInt "llvm.nearbyint" Pure,
    Round "llvm.round" Pure,
    RoundEven "llvm.roundeven" Pure,
    LRint "llvm.lrint" Pure,
    LLRint "llvm.llrint" Pure,
    LRound "llvm.lround" Pure,
    LLRound "llvm.llround" Pure,
    Fma "llvm.fma" Pure,
    FMulAdd "llvm.fmuladd" Pure,
    MinNum "llvm.minnum" Pure,
    MaxNum "llvm.maxnum" Pure,
    Minimum "llvm.minimum" Pure,
    Maximum "llvm.maximum" Pure,
    MinimumNum "llvm.minimumnum" Pure,
    MaximumNum "llvm.maximumnum" Pure,
    Sin "llvm.sin" Pure,
    Cos "llvm.cos" Pure,
    Tan "llvm.tan" Pure,
    Asin "llvm.asin" Pure,
    Acos "llvm.acos" Pure,
    Atan "llvm.atan" Pure,
    Atan2 "llvm.atan2" Pure,
    Sinh "llvm.sinh" Pure,
    Cosh "llvm.cosh" Pure,
    Tanh "llvm.tanh" Pure,
    Pow "llvm.pow" Pure,
    /// (float, i32)
    Powi "llvm.powi" Pure,
    Exp "llvm.exp" Pure,
    Exp2 "llvm.exp2" Pure,
    Exp10 "llvm.exp10" Pure,
    Log "llvm.log" Pure,
    Log2 "llvm.log2" Pure,
    Log10 "llvm.log10" Pure,
    /// (float, int)
    Ldexp "llvm.ldexp" Pure,
    /// {float, i32}
    Frexp "llvm.frexp" Pure,
    /// {sin, cos}
    SinCos "llvm.sincos" Pure,
    /// (float, i32 constant mask) -> i1
    IsFpClass "llvm.is.fpclass" Pure,
    FpToSiSat "llvm.fptosi.sat" Pure,
    FpToUiSat "llvm.fptoui.sat" Pure,
    Canonicalize "llvm.canonicalize" Pure,

    // Vectors.
    ReduceAdd "llvm.vector.reduce.add" Pure,
    ReduceMul "llvm.vector.reduce.mul" Pure,
    ReduceAnd "llvm.vector.reduce.and" Pure,
    ReduceOr "llvm.vector.reduce.or" Pure,
    ReduceXor "llvm.vector.reduce.xor" Pure,
    ReduceSMin "llvm.vector.reduce.smin" Pure,
    ReduceSMax "llvm.vector.reduce.smax" Pure,
    ReduceUMin "llvm.vector.reduce.umin" Pure,
    ReduceUMax "llvm.vector.reduce.umax" Pure,
    /// (start, vector). In order unless REASSOC.
    ReduceFAdd "llvm.vector.reduce.fadd" Pure,
    ReduceFMul "llvm.vector.reduce.fmul" Pure,
    ReduceFMin "llvm.vector.reduce.fmin" Pure,
    ReduceFMax "llvm.vector.reduce.fmax" Pure,
    ReduceFMinimum "llvm.vector.reduce.fminimum" Pure,
    ReduceFMaximum "llvm.vector.reduce.fmaximum" Pure,
    /// (pointer, mask, value if off). Current form: alignment is an attribute of the pointer argument; older bitcode has an i32
    /// second, which readers drop.
    MaskedLoad "llvm.masked.load" Read,
    /// (value, pointer, mask)
    MaskedStore "llvm.masked.store" Effect,
    /// (vector of pointers, mask, value if off)
    MaskedGather "llvm.masked.gather" Read,
    /// (value, vector of pointers, mask)
    MaskedScatter "llvm.masked.scatter" Effect,

    // Hints: they can always be dropped, and the readers drop most of them.
    /// (i1). Followed by nothing: a fact for the optimizer.
    Assume "llvm.assume" Effect,
    /// (value, likely value): readers turn it into a CondBr probability when they can, and into its value.
    Expect "llvm.expect" Pure,
    LifetimeStart "llvm.lifetime.start" Effect,
    LifetimeEnd "llvm.lifetime.end" Effect,
    Prefetch "llvm.prefetch" Effect,
    /// Folded to false/-1 when nothing better is known by the end of the optimizations.
    IsConstant "llvm.is.constant" Pure,
    /// (ptr, i1 min, i1 null is unknown, i1 dynamic)
    ObjectSize "llvm.objectsize" Pure,
    LaunderInvariant "llvm.launder.invariant.group" Pure,
    StripInvariant "llvm.strip.invariant.group" Pure,
    PtrMask "llvm.ptrmask" Pure,
    ThreadLocalAddress "llvm.threadlocal.address" Pure,
    /// (ptr, metadata dropped) -> i1: vtable type tests. True when not lowered.
    TypeTest "llvm.type.test" Pure,
    NoAliasScope "llvm.experimental.noalias.scope.decl" Effect,

    // Machine and stack.
    Trap "llvm.trap" Effect,
    /// (i8 code)
    UbsanTrap "llvm.ubsantrap" Effect,
    DebugTrap "llvm.debugtrap" Effect,
    StackSave "llvm.stacksave" Effect,
    StackRestore "llvm.stackrestore" Effect,
    /// (i32 depth)
    FrameAddress "llvm.frameaddress" Read,
    ReturnAddress "llvm.returnaddress" Read,
    AddressOfReturnAddress "llvm.addressofreturnaddress" Read,
    ReadCycleCounter "llvm.readcyclecounter" Effect,
    VaStart "llvm.va_start" Effect,
    VaEnd "llvm.va_end" Effect,
    /// (destination, source)
    VaCopy "llvm.va_copy" Effect,
    GetRounding "llvm.get.rounding" Read,
    /// (x) -> x, ours. Arithmetic between two of them stays between them: it reads the rounding mode, and raises flags that the program looks at.
    FpBarrier "llvm.zeus.fp.barrier" Effect,
    SetJmp "llvm.eh.sjlj.setjmp" Effect,
    LongJmp "llvm.eh.sjlj.longjmp" Effect,

    // Exceptions.
    /// (type info) -> i32 selector value
    EhTypeid "llvm.eh.typeid.for" Pure,

    // x86 vector instructions, as called by immintrin.h.
    X86Pmovmskb128 "llvm.x86.sse2.pmovmskb.128" Pure,
    X86Pmovmskb256 "llvm.x86.avx2.pmovmskb" Pure,
    X86Movmskps "llvm.x86.sse.movmsk.ps" Pure,
    X86Movmskpd "llvm.x86.sse2.movmsk.pd" Pure,
    X86Movmskps256 "llvm.x86.avx.movmsk.ps.256" Pure,
    X86Movmskpd256 "llvm.x86.avx.movmsk.pd.256" Pure,
    X86Pshufb128 "llvm.x86.ssse3.pshuf.b.128" Pure,
    X86Pshufb256 "llvm.x86.avx2.pshuf.b" Pure,
    X86Psadbw128 "llvm.x86.sse2.psad.bw" Pure,
    X86Psadbw256 "llvm.x86.avx2.psad.bw" Pure,
    X86Pmaddwd128 "llvm.x86.sse2.pmadd.wd" Pure,
    X86Pmaddwd256 "llvm.x86.avx2.pmadd.wd" Pure,
    X86Pmaddubsw128 "llvm.x86.ssse3.pmadd.ub.sw.128" Pure,
    X86Pmaddubsw256 "llvm.x86.avx2.pmadd.ub.sw" Pure,
    X86Pmulhw128 "llvm.x86.sse2.pmulh.w" Pure,
    X86Pmulhuw128 "llvm.x86.sse2.pmulhu.w" Pure,
    X86Pmulhw256 "llvm.x86.avx2.pmulh.w" Pure,
    X86Pmulhuw256 "llvm.x86.avx2.pmulhu.w" Pure,
    X86Packsswb128 "llvm.x86.sse2.packsswb.128" Pure,
    X86Packssdw128 "llvm.x86.sse2.packssdw.128" Pure,
    X86Packuswb128 "llvm.x86.sse2.packuswb.128" Pure,
    X86Packusdw128 "llvm.x86.sse41.packusdw" Pure,
    X86Packsswb256 "llvm.x86.avx2.packsswb" Pure,
    X86Packssdw256 "llvm.x86.avx2.packssdw" Pure,
    X86Packuswb256 "llvm.x86.avx2.packuswb" Pure,
    X86Packusdw256 "llvm.x86.avx2.packusdw" Pure,
    /// (vector, i32 count)
    X86Pslliw "llvm.x86.sse2.pslli.w" Pure,
    X86Psllid "llvm.x86.sse2.pslli.d" Pure,
    X86Pslliq "llvm.x86.sse2.pslli.q" Pure,
    X86Psrliw "llvm.x86.sse2.psrli.w" Pure,
    X86Psrlid "llvm.x86.sse2.psrli.d" Pure,
    X86Psrliq "llvm.x86.sse2.psrli.q" Pure,
    X86Psraiw "llvm.x86.sse2.psrai.w" Pure,
    X86Psraid "llvm.x86.sse2.psrai.d" Pure,
    X86Cvtps2dq "llvm.x86.sse2.cvtps2dq" Pure,
    X86Cvttps2dq "llvm.x86.sse2.cvttps2dq" Pure,
    X86Cvtsd2si "llvm.x86.sse2.cvtsd2si" Pure,
    X86Cvtsd2si64 "llvm.x86.sse2.cvtsd2si64" Pure,
    X86Cvtss2si "llvm.x86.sse.cvtss2si" Pure,
    X86Cvtss2si64 "llvm.x86.sse.cvtss2si64" Pure,
    X86Cvttsd2si "llvm.x86.sse2.cvttsd2si" Pure,
    X86Cvttsd2si64 "llvm.x86.sse2.cvttsd2si64" Pure,
    X86Cvttss2si "llvm.x86.sse.cvttss2si" Pure,
    X86Cvttss2si64 "llvm.x86.sse.cvttss2si64" Pure,
    /// The SSE minimum: `a < b ? a : b`.
    X86Minss "llvm.x86.sse.min.ss" Pure,
    X86Maxss "llvm.x86.sse.max.ss" Pure,
    X86Minps "llvm.x86.sse.min.ps" Pure,
    X86Maxps "llvm.x86.sse.max.ps" Pure,
    X86Minsd "llvm.x86.sse2.min.sd" Pure,
    X86Maxsd "llvm.x86.sse2.max.sd" Pure,
    X86Minpd "llvm.x86.sse2.min.pd" Pure,
    X86Maxpd "llvm.x86.sse2.max.pd" Pure,
    /// (a, b, i8 predicate)
    X86Cmpss "llvm.x86.sse.cmp.ss" Pure,
    X86Cmpps "llvm.x86.sse.cmp.ps" Pure,
    X86Cmpsd "llvm.x86.sse2.cmp.sd" Pure,
    X86Cmppd "llvm.x86.sse2.cmp.pd" Pure,
    X86Crc32_8 "llvm.x86.sse42.crc32.32.8" Pure,
    X86Crc32_16 "llvm.x86.sse42.crc32.32.16" Pure,
    X86Crc32_32 "llvm.x86.sse42.crc32.32.32" Pure,
    X86Crc32_64 "llvm.x86.sse42.crc32.64.64" Pure,
    X86Pclmulqdq "llvm.x86.pclmulqdq" Pure,
    X86Aesenc "llvm.x86.aesni.aesenc" Pure,
    X86Aesenclast "llvm.x86.aesni.aesenclast" Pure,
    X86Aesdec "llvm.x86.aesni.aesdec" Pure,
    X86Aesdeclast "llvm.x86.aesni.aesdeclast" Pure,
    X86Aesimc "llvm.x86.aesni.aesimc" Pure,
    X86Aeskeygen "llvm.x86.aesni.aeskeygenassist" Pure,
    X86Pause "llvm.x86.sse2.pause" Effect,
    X86Lfence "llvm.x86.sse2.lfence" Effect,
    X86Sfence "llvm.x86.sse.sfence" Effect,
    X86Mfence "llvm.x86.sse2.mfence" Effect,
    X86Clflush "llvm.x86.sse2.clflush" Effect,
    /// (pointer to 4 bytes): the SSE control register, from memory and to memory.
    X86Ldmxcsr "llvm.x86.sse.ldmxcsr" Effect,
    X86Stmxcsr "llvm.x86.sse.stmxcsr" Effect,
    /// {time, processor}
    X86Rdtscp "llvm.x86.rdtscp" Effect,
    /// Estimates. (<4 x float>); the ss forms keep lanes 1 to 3.
    X86Rcpps "llvm.x86.sse.rcp.ps" Pure,
    X86Rcpss "llvm.x86.sse.rcp.ss" Pure,
    X86Rsqrtps "llvm.x86.sse.rsqrt.ps" Pure,
    X86Rsqrtss "llvm.x86.sse.rsqrt.ss" Pure,
    X86Rdtsc "llvm.x86.rdtsc" Effect,
    X86Xgetbv "llvm.x86.xgetbv" Effect,
    /// (i8 carry, a, b) -> {i8, sum}
    X86Addcarry32 "llvm.x86.addcarry.32" Pure,
    X86Addcarry64 "llvm.x86.addcarry.64" Pure,
    X86Subborrow32 "llvm.x86.subborrow.32" Pure,
    X86Subborrow64 "llvm.x86.subborrow.64" Pure,
    X86Bzhi32 "llvm.x86.bmi.bzhi.32" Pure,
    X86Bzhi64 "llvm.x86.bmi.bzhi.64" Pure,
    X86Bextr32 "llvm.x86.bmi.bextr.32" Pure,
    X86Bextr64 "llvm.x86.bmi.bextr.64" Pure,
    X86Vzeroupper "llvm.x86.avx.vzeroupper" Effect,
    X86Vpermd "llvm.x86.avx2.permd" Pure,
    X86Vpermps "llvm.x86.avx2.permps" Pure,
    X86Mpsadbw128 "llvm.x86.sse41.mpsadbw" Pure,
    X86Mpsadbw256 "llvm.x86.avx2.mpsadbw" Pure,
    X86Phminposuw "llvm.x86.sse41.phminposuw" Pure,
    X86Cvtps2ph128 "llvm.x86.vcvtps2ph.128" Pure,
    X86Cvtps2ph256 "llvm.x86.vcvtps2ph.256" Pure,
    X86Sha1nexte "llvm.x86.sha1nexte" Pure,
    X86Sha1msg1 "llvm.x86.sha1msg1" Pure,
    X86Sha1msg2 "llvm.x86.sha1msg2" Pure,
    X86Sha1rnds4 "llvm.x86.sha1rnds4" Pure,
    X86Sha256msg1 "llvm.x86.sha256msg1" Pure,
    X86Sha256msg2 "llvm.x86.sha256msg2" Pure,
    X86Sha256rnds2 "llvm.x86.sha256rnds2" Pure,
    X86Pcmpistrm "llvm.x86.sse42.pcmpistrm128" Pure,
    X86Pcmpistri "llvm.x86.sse42.pcmpistri128" Pure,
    X86Pcmpistria "llvm.x86.sse42.pcmpistria128" Pure,
    X86Pcmpistric "llvm.x86.sse42.pcmpistric128" Pure,
    X86Pcmpistrio "llvm.x86.sse42.pcmpistrio128" Pure,
    X86Pcmpistris "llvm.x86.sse42.pcmpistris128" Pure,
    X86Pcmpistriz "llvm.x86.sse42.pcmpistriz128" Pure,
    X86Pcmpestrm "llvm.x86.sse42.pcmpestrm128" Pure,
    X86Pcmpestri "llvm.x86.sse42.pcmpestri128" Pure,
    X86Pcmpestria "llvm.x86.sse42.pcmpestria128" Pure,
    X86Pcmpestric "llvm.x86.sse42.pcmpestric128" Pure,
    X86Pcmpestrio "llvm.x86.sse42.pcmpestrio128" Pure,
    X86Pcmpestris "llvm.x86.sse42.pcmpestris128" Pure,
    X86Pcmpestriz "llvm.x86.sse42.pcmpestriz128" Pure,

    // Made by `zeus_legal` only.
    /// (i64, i64) -> {i64 low, i64 high} of the 128-bit product.
    UMulWide "zeus.umul.wide" Pure,
    SMulWide "zeus.smul.wide" Pure,
    /// 64-bit products of the even 32-bit lanes (operands and result have i64 lanes here).
    X86Pmuludq128 "zeus.pmuludq.128" Pure,
    X86Pmuludq256 "zeus.pmuludq.256" Pure,
    X86Pmuldq128 "zeus.pmuldq.128" Pure,
    X86Pmuldq256 "zeus.pmuldq.256" Pure,
}

impl Intrinsic {
    /// Speaks of the function it is in: its numbers of exception types, its frame. Code that has one stays there.
    pub fn is_bound(self) -> bool {
        use Intrinsic::*;
        matches!(self, EhTypeid | FrameAddress | ReturnAddress | AddressOfReturnAddress | StackSave | StackRestore | VaStart | SetJmp)
    }
    #[inline]
    pub const fn from(n: u16) -> Intrinsic {
        TABLE[n as usize].0
    }
    /// Without the type suffix.
    pub const fn name(self) -> &'static str {
        TABLE[self as usize].1
    }
    #[inline]
    pub const fn effect(self) -> Effect {
        TABLE[self as usize].2
    }
    #[inline]
    pub const fn is_pure(self) -> bool {
        matches!(self.effect(), Effect::Pure)
    }
    #[inline]
    pub const fn is_removable(self) -> bool {
        !matches!(self.effect(), Effect::Effect)
    }
    pub fn all() -> impl Iterator<Item = Intrinsic> {
        TABLE.iter().map(|t| t.0)
    }
    /// Finds an intrinsic from a full name, type suffixes included. Slow: call it once per declaration.
    pub fn find(name: &[u8]) -> Option<Intrinsic> {
        let name = std::str::from_utf8(name).ok()?;
        // Their names before LLVM 23.
        match name {
            "llvm.x86.bmi.pdep.32" | "llvm.x86.bmi.pdep.64" => return Some(Intrinsic::Pdep),
            "llvm.x86.bmi.pext.32" | "llvm.x86.bmi.pext.64" => return Some(Intrinsic::Pext),
            _ => {}
        }
        TABLE
            .iter()
            // Those of x86 have no type suffix: `llvm.x86.pclmulqdq.512` is another one.
            .filter(|t| {
                name.strip_prefix(t.1)
                    .is_some_and(|rest| rest.is_empty() || rest.starts_with('.') && !t.1.starts_with("llvm.x86."))
            })
            .max_by_key(|t| t.1.len())
            .map(|t| t.0)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lookup() {
        assert_eq!(Intrinsic::find(b"llvm.fptosi.sat.i32.f64"), Some(Intrinsic::FpToSiSat));
        assert_eq!(Intrinsic::find(b"llvm.exp2.f32"), Some(Intrinsic::Exp2));
        assert_eq!(Intrinsic::find(b"llvm.exp.f32"), Some(Intrinsic::Exp));
        assert_eq!(Intrinsic::find(b"llvm.unknown"), None);
        assert_eq!(Intrinsic::find(b"llvm.x86.pclmulqdq.512"), None);
        assert_eq!(Intrinsic::find(b"llvm.x86.bmi.pdep.32"), Some(Intrinsic::Pdep));
        for (i, t) in TABLE.iter().enumerate() {
            assert_eq!(t.0 as usize, i);
        }
    }
}
