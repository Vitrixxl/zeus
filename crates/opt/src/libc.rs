//! The C library functions the optimizer knows: how to find them and what they do to memory.
use zeus_ir::*;

macro_rules! lib {
    ($($v:ident $n:literal $s:literal),* $(,)?) => {
        #[derive(Copy, Clone, PartialEq, Eq, Debug)]
        #[repr(u8)]
        pub enum Lib { $($v),* }
        /// (function, name, signature). Signature: return type then parameters. p pointer, i i32, l i64, d double,
        /// f float, v void, `.` variadic, L x86_fp80.
        const TABLE: &[(Lib, &str, &str)] = &[$((Lib::$v, $n, $s)),*];
    };
}

lib! {
    Strlen "strlen" "lp", Strnlen "strnlen" "lpl", Strcmp "strcmp" "ipp", Strncmp "strncmp" "ippl",
    Strchr "strchr" "ppi", Strrchr "strrchr" "ppi", Strstr "strstr" "ppp", Strspn "strspn" "lpp", Strcspn "strcspn" "lpp",
    Strpbrk "strpbrk" "ppp", Strcpy "strcpy" "ppp", Stpcpy "stpcpy" "ppp", Strncpy "strncpy" "pppl", Strcat "strcat" "ppp",
    Strncat "strncat" "pppl", Strdup "strdup" "pp",
    Memcmp "memcmp" "ippl", Bcmp "bcmp" "ippl", Memchr "memchr" "ppil", Memrchr "memrchr" "ppil",
    Memcpy "memcpy" "pppl", Mempcpy "mempcpy" "pppl", Memmove "memmove" "pppl", Memset "memset" "ppil", Bzero "bzero" "vpl",
    MemcpyChk "__memcpy_chk" "pppll", MemmoveChk "__memmove_chk" "pppll", MemsetChk "__memset_chk" "ppill",
    StrcpyChk "__strcpy_chk" "pppl", StrcatChk "__strcat_chk" "pppl",
    Malloc "malloc" "pl", Calloc "calloc" "pll", Realloc "realloc" "ppl", Free "free" "vp", AlignedAlloc "aligned_alloc" "pll",
    PosixMemalign "posix_memalign" "ipll",
    // Operator new and delete.
    New "_Znwm" "pl", NewArray "_Znam" "pl", Delete "_ZdlPv" "vp", DeleteSized "_ZdlPvm" "vpl",
    DeleteArray "_ZdaPv" "vp", DeleteArraySized "_ZdaPvm" "vpl",
    // Rust's allocator (align and size of a layout).
    RustAlloc "__rust_alloc" "pll", RustAllocZeroed "__rust_alloc_zeroed" "pll", RustDealloc "__rust_dealloc" "vpll",
    Printf "printf" "ip.", Fprintf "fprintf" "ipp.", Sprintf "sprintf" "ipp.", Snprintf "snprintf" "iplp.",
    Puts "puts" "ip", Putchar "putchar" "ii", Fputs "fputs" "ipp", Fputc "fputc" "iip", Putc "putc" "iip",
    Fwrite "fwrite" "lpllp", Fread "fread" "lpllp", Fopen "fopen" "ppp", Fclose "fclose" "ip", Fflush "fflush" "ip",
    Fseek "fseek" "ipli", Ftell "ftell" "lp", Fgets "fgets" "ppip", Fgetc "fgetc" "ip", Getc "getc" "ip", Getenv "getenv" "pp",
    Atoi "atoi" "ip", Atol "atol" "lp", Strtol "strtol" "lppi", Strtoul "strtoul" "lppi", Strtod "strtod" "dpp",
    Atof "atof" "dp",
    Abs "abs" "ii", Labs "labs" "ll", Llabs "llabs" "ll", Ffs "ffs" "ii", Ffsl "ffsl" "il", Ffsll "ffsll" "il",
    Isdigit "isdigit" "ii", Isascii "isascii" "ii", Toascii "toascii" "ii", Exit "exit" "vi", Abort "abort" "v",
    Floor "floor" "dd", Floorf "floorf" "ff", Ceil "ceil" "dd", Ceilf "ceilf" "ff", Trunc "trunc" "dd", Truncf "truncf" "ff",
    Rint "rint" "dd", Rintf "rintf" "ff", Nearbyint "nearbyint" "dd", Nearbyintf "nearbyintf" "ff",
    Round "round" "dd", Roundf "roundf" "ff", Fabs "fabs" "dd", Fabsf "fabsf" "ff",
    Copysign "copysign" "ddd", Copysignf "copysignf" "fff", Fmin "fmin" "ddd", Fminf "fminf" "fff", Fmax "fmax" "ddd",
    Fmaxf "fmaxf" "fff",
    Sqrt "sqrt" "dd", Sqrtf "sqrtf" "ff", Pow "pow" "ddd", Powf "powf" "fff", Exp "exp" "dd", Expf "expf" "ff",
    Exp2 "exp2" "dd", Exp2f "exp2f" "ff", Log "log" "dd", Logf "logf" "ff", Log2 "log2" "dd", Log2f "log2f" "ff",
    Log10 "log10" "dd", Log10f "log10f" "ff", Sin "sin" "dd", Sinf "sinf" "ff", Cos "cos" "dd", Cosf "cosf" "ff",
    Tan "tan" "dd", Tanf "tanf" "ff", Asin "asin" "dd", Asinf "asinf" "ff", Acos "acos" "dd", Acosf "acosf" "ff",
    Atan "atan" "dd", Atanf "atanf" "ff", Atan2 "atan2" "ddd", Atan2f "atan2f" "fff", Sinh "sinh" "dd", Cosh "cosh" "dd",
    Tanh "tanh" "dd", Fmod "fmod" "ddd", Fmodf "fmodf" "fff", Ldexp "ldexp" "ddi", Ldexpf "ldexpf" "ffi", Cbrt "cbrt" "dd",
}

fn letter(t: Ty) -> u8 {
    match t {
        Ty::VOID => b'v',
        Ty::PTR => b'p',
        Ty::I32 => b'i',
        Ty::I64 => b'l',
        Ty::F64 => b'd',
        Ty::F32 => b'f',
        Ty::F80 => b'L',
        _ => b'?',
    }
}

fn sig_is(s: &Sig, want: &str) -> bool {
    let w = want.as_bytes();
    let vararg = w.last() == Some(&b'.');
    let w = if vararg { &w[..w.len() - 1] } else { w };
    s.vararg == vararg
        && s.cc == CallConv::C
        && letter(s.ret) == w[0]
        && s.params.len() == w.len() - 1
        && s.params.iter().zip(&w[1..]).all(|(&t, &c)| letter(t) == c)
}

impl Lib {
    /// The library function a symbol names, if its signature is the right one. A search: remember the answer.
    pub fn find(ctx: &Ctx, s: Sym) -> Option<Lib> {
        let y = ctx.syms.get(s.0 as usize)?;
        let SymKind::Func { sig, .. } = y.kind else { return None };
        if y.linkage.is_local() || y.linkage.is_interposable() {
            return None;
        }
        let name = ctx.bytes(y.name);
        TABLE.iter().find(|t| t.1.as_bytes() == name && sig_is(ctx.get_sig(sig), t.2)).map(|t| t.0)
    }
}

/// Which library function each symbol of a module is.
#[derive(Default)]
pub struct Libs {
    of: Vec<Option<Lib>>,
}

impl Libs {
    pub fn update(&mut self, ctx: &Ctx) {
        if self.of.len() == ctx.syms.len() {
            return;
        }
        let index: util::Map<&[u8], &(Lib, &str, &str)> = TABLE.iter().map(|t| (t.1.as_bytes(), t)).collect();
        self.of.clear();
        self.of.extend(ctx.syms.iter().map(|y| {
            let SymKind::Func { sig, .. } = y.kind else { return None };
            if y.linkage.is_local() || y.linkage.is_interposable() {
                return None;
            }
            let t = index.get(ctx.bytes(y.name))?;
            sig_is(ctx.get_sig(sig), t.2).then_some(t.0)
        }));
    }
    /// The library function a call names, unless it must not be treated as such.
    pub fn of_call(&self, ctx: &Ctx, f: &Func, call: Val) -> Option<Lib> {
        let s = f.callee_sym(call)?;
        let l = (*self.of.get(s.0 as usize)?)?;
        if f.inst(call).call_attrs().has(FnAttr::NOBUILTIN) || f.attrs.has(FnAttr::NOBUILTIN) {
            return None;
        }
        // Called through another prototype.
        let SymKind::Func { sig, .. } = ctx.sym(s).kind else { return None };
        let (a, b) = (ctx.get_sig(sig), ctx.get_sig(SigId(f.inst(call).c)));
        (sig == SigId(f.inst(call).c) || a.params == b.params && a.ret == b.ret && a.vararg == b.vararg).then_some(l)
    }
    /// Does this function never call one of the program? `exit` runs what `atexit` was given, `new` a handler.
    pub fn never_calls_back(&self, s: Sym) -> bool {
        self.of_sym(s).is_some_and(|l| !matches!(l, Lib::Exit | Lib::New | Lib::NewArray))
    }
    /// The symbol of a function, when the module names it.
    pub fn sym(&self, l: Lib) -> Option<Sym> {
        self.of.iter().position(|&o| o == Some(l)).map(|n| Sym(n as u32))
    }
    pub fn of_sym(&self, s: Sym) -> Option<Lib> {
        *self.of.get(s.0 as usize)?
    }
}

/// What a library function does: its attributes, then those of its return value and of each parameter.
fn effects(l: Lib) -> (FnAttr, ParamAttr, &'static [ParamAttr]) {
    use Lib::*;
    const N: FnAttr = FnAttr::NOUNWIND;
    const NC: ParamAttr = ParamAttr::NOCAPTURE;
    const RO: ParamAttr = ParamAttr(ParamAttr::NOCAPTURE.0 | ParamAttr::READONLY.0);
    const WO: ParamAttr = ParamAttr(ParamAttr::NOCAPTURE.0 | ParamAttr::WRITEONLY.0);
    /// Returned as it is.
    const DST: ParamAttr = ParamAttr(WO.0 | ParamAttr::RETURNED.0);
    const NO: ParamAttr = ParamAttr(0);
    let args = N | FnAttr::WILLRETURN | FnAttr::ARGMEMONLY;
    let read = args | FnAttr::READONLY;
    let pure = N | FnAttr::WILLRETURN | FnAttr::READNONE;
    match l {
        Strlen | Strnlen | Atoi | Atol | Atof => {
            // The numeric ones read the locale and may set errno.
            let a = if matches!(l, Strlen | Strnlen) { read } else { N | FnAttr::WILLRETURN | FnAttr::READONLY };
            (a, NO, &[RO])
        }
        Strcmp | Strncmp | Strspn | Strcspn | Memcmp | Bcmp => (read, NO, &[RO, RO]),
        // The result points into the first argument.
        Strchr | Strrchr | Memchr | Memrchr => (read, NO, &[ParamAttr::READONLY]),
        Strstr | Strpbrk => (read, NO, &[ParamAttr::READONLY, RO]),
        Strcpy | Strncpy | Memcpy | Memmove | MemcpyChk | MemmoveChk | StrcpyChk => (args, NO, &[DST, RO]),
        Strcat | Strncat | StrcatChk => (args, NO, &[ParamAttr(NC.0 | ParamAttr::RETURNED.0), RO]),
        Stpcpy | Mempcpy => (args, NO, &[ParamAttr::WRITEONLY, RO]),
        Memset | MemsetChk => (args, NO, &[DST]),
        Bzero => (args, NO, &[WO]),
        PosixMemalign => (N | FnAttr::WILLRETURN, NO, &[WO]),
        Malloc | Calloc | AlignedAlloc => (args | FnAttr::ALLOC, ParamAttr::NOALIAS, &[]),
        Realloc => (args | FnAttr::ALLOC, ParamAttr::NOALIAS, &[NC]),
        Strdup => (args | FnAttr::ALLOC, ParamAttr::NOALIAS, &[RO]),
        New | NewArray => (FnAttr::ALLOC, ParamAttr(ParamAttr::NOALIAS.0 | ParamAttr::NONNULL.0), &[]),
        RustAlloc | RustAllocZeroed => (N | FnAttr::ALLOC, ParamAttr::NOALIAS, &[]),
        Free => (args, NO, &[NC]),
        Delete | DeleteSized | DeleteArray | DeleteArraySized => (N, NO, &[NC]),
        RustDealloc => (N, NO, &[NC]),
        Printf | Puts | Getenv => (N, NO, &[RO]),
        Fprintf | Fputc | Putc => {
            let p: &[ParamAttr] = if l == Fprintf { &[NC, RO] } else { &[NO, NC] };
            (N, NO, p)
        }
        Sprintf => (N, NO, &[WO, RO]),
        Snprintf => (N, NO, &[WO, NO, RO]),
        Putchar => (N, NO, &[]),
        Fputs => (N, NO, &[RO, NC]),
        Fwrite => (N, NO, &[RO, NO, NO, NC]),
        Fread => (N, NO, &[NC, NO, NO, NC]),
        Fopen => (N, ParamAttr::NOALIAS, &[RO, RO]),
        Fclose | Fflush | Fseek | Ftell | Fgetc | Getc => (N, NO, &[NC]),
        Fgets => (N, NO, &[NO, NO, NC]),
        Strtol | Strtoul | Strtod => (N | FnAttr::WILLRETURN, NO, &[ParamAttr::READONLY, NC]),
        Abs | Labs | Llabs | Ffs | Ffsl | Ffsll | Isdigit | Isascii | Toascii | Floor | Floorf | Ceil | Ceilf | Trunc
        | Truncf | Rint | Rintf | Nearbyint | Nearbyintf | Round | Roundf | Fabs | Fabsf | Copysign | Copysignf | Fmin
        | Fminf | Fmax | Fmaxf | Cbrt => (pure, NO, &[]),
        Exit => (FnAttr::NORETURN, NO, &[]),
        Abort => (N | FnAttr::NORETURN, NO, &[]),
        // They may set errno.
        _ => (N | FnAttr::WILLRETURN | FnAttr::WRITEONLY, NO, &[]),
    }
}

/// Writes what is known of the library functions in their symbols. To run once per module, before anything else.
pub fn infer(ctx: &mut Ctx) {
    let mut libs = Libs::default();
    libs.update(ctx);
    for n in 0..ctx.syms.len() {
        let Some(l) = libs.of[n] else { continue };
        let SymKind::Func { sig, body: None, attrs } = ctx.syms[n].kind else { continue };
        if attrs.has(FnAttr::NOBUILTIN) {
            continue;
        }
        let (a, ret, params) = effects(l);
        let mut s = ctx.get_sig(sig).clone();
        s.ret_attr.attrs |= ret;
        let mut p = s.param_attrs.to_vec();
        if p.len() < params.len() {
            p.resize(params.len(), Param::default());
        }
        for (p, a) in p.iter_mut().zip(params) {
            p.attrs |= *a;
        }
        s.param_attrs = p.into();
        let sig = ctx.sig(s);
        ctx.syms[n].kind = SymKind::Func { sig, body: None, attrs: attrs | a };
    }
}
