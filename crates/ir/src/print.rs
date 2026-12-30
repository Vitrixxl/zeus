//! Prints a module as LLVM 23 text that llvm-as, clang, opt, llc and lli accept: a module can be handed to LLVM at any
//! point to test a pass. Value `n` is `%vn`, block `n` is `%bn`. Constants are written where they are used.
use crate::{util::Map, *};
use std::fmt::Write;

/// The whole module.
pub fn print(m: &Module) -> String {
    let mut p = Printer::new(&m.ctx);
    p.header();
    for (i, s) in m.ctx.syms.iter().enumerate() {
        let sym = Sym(i as u32);
        match s.kind {
            SymKind::Func { body: Some(b), .. } => p.func(&m.funcs[b as usize]),
            SymKind::Func { sig, attrs, .. } => p.declare(sym, sig, attrs),
            _ => p.global(sym),
        }
    }
    p.footer();
    p.out
}

/// One function, followed by the metadata it names. Accepted by LLVM once what it calls is declared.
pub fn print_func(ctx: &Ctx, f: &Func) -> String {
    let mut p = Printer::new(ctx);
    p.func(f);
    p.metadata();
    p.out
}

/// One instruction, for messages.
pub fn print_inst(ctx: &Ctx, f: &Func, v: Val) -> String {
    let mut p = Printer::new(ctx);
    if f.op(v).is_global() {
        p.typed(f, v);
    } else {
        p.inst(f, v);
    }
    p.out.trim().to_string()
}

/// LLVM's full name of an intrinsic called with these types: "llvm.ctpop.i32".
pub fn intrinsic_name(types: &Types, i: Intrinsic, ret: Ty, args: &[Ty]) -> String {
    use Intrinsic::*;
    let mut s = i.name().to_string();
    let arg = |n: usize| args.get(n).copied().unwrap_or_default();
    let over: [Ty; 2] = match i {
        Ctpop | Ctlz | Cttz | Bswap | BitReverse | Fshl | Fshr | Abs | SMin | SMax | UMin | UMax | SAddSat | UAddSat
        | SSubSat | USubSat | SShlSat | UShlSat | Fabs | Sqrt | Copysign | Floor | Ceil | TruncF | Rint | NearbyInt
        | Round | RoundEven | Fma | FMulAdd | MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum | Sin | Cos
        | Tan | Asin | Acos | Atan | Atan2 | Sinh | Cosh | Tanh | Pow | Exp | Exp2 | Exp10 | Log | Log2 | Log10
        | Canonicalize | Pdep | Pext | Expect | StackSave | FrameAddress | ReturnAddress | AddressOfReturnAddress => [ret, Ty::VOID],
        SAddO | UAddO | SSubO | USubO | SMulO | UMulO | SinCos | IsFpClass | ReduceAdd | ReduceMul | ReduceAnd
        | ReduceOr | ReduceXor | ReduceSMin | ReduceSMax | ReduceUMin | ReduceUMax | ReduceFMin | ReduceFMax
        | ReduceFMinimum | ReduceFMaximum | LifetimeStart | LifetimeEnd | Prefetch | IsConstant | LaunderInvariant
        | StripInvariant | ThreadLocalAddress | StackRestore | VaStart | VaEnd | VaCopy | EhTypeid => [arg(0), Ty::VOID],
        ReduceFAdd | ReduceFMul => [arg(1), Ty::VOID],
        UCmp | SCmp | LRint | LLRint | LRound | LLRound | FpToSiSat | FpToUiSat | MaskedLoad | MaskedGather
        | ObjectSize => [ret, arg(0)],
        Powi | Ldexp => [ret, arg(1)],
        Frexp => [arg(0), if ret.is_agg() { types.field(ret, 1).0 } else { Ty::I32 }],
        MaskedStore | MaskedScatter | PtrMask => [arg(0), arg(1)],
        _ => [Ty::VOID; 2],
    };
    for t in over.into_iter().filter(|t| !t.is_void()) {
        s.push('.');
        if t.is_vec() {
            _ = write!(s, "v{}", t.lanes());
        }
        match t.scalar().kind() {
            Kind::Int(n) => _ = write!(s, "i{n}"),
            Kind::Ptr => s.push_str("p0"),
            Kind::BF16 => s.push_str("bf16"),
            _ => _ = write!(s, "f{}", t.scalar().bits()),
        }
    }
    s
}

const DATA_LAYOUT: &str = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128";

/// Order of [`Rmw`].
const RMW: [&str; 19] = [
    "xchg", "add", "sub", "and", "nand", "or", "xor", "max", "min", "umax", "umin", "fadd", "fsub", "fmax", "fmin",
    "uinc_wrap", "udec_wrap", "usub_cond", "usub_sat",
];
const FPRED: [&str; 16] = [
    "false", "oeq", "ogt", "oge", "olt", "ole", "one", "ord", "uno", "ueq", "ugt", "uge", "ult", "ule", "une", "true",
];
const IPRED: [&str; 10] = ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"];
const ORDER: [&str; 7] = ["", "unordered", "monotonic", "acquire", "release", "acq_rel", "seq_cst"];

struct Printer<'a> {
    ctx: &'a Ctx,
    out: String,
    /// Body of each metadata node.
    md: Vec<String>,
    /// TBAA nodes already numbered: (is a tag, index) to node.
    tbaa: Map<(bool, u32), u32>,
    /// Of the current function: scope nodes, and lists by mask.
    scopes: Vec<u32>,
    lists: Map<u64, u32>,
}

macro_rules! w { ($p:expr, $($t:tt)*) => { _ = write!($p.out, $($t)*) }; }

impl<'a> Printer<'a> {
    fn new(ctx: &'a Ctx) -> Self {
        Printer { ctx, out: String::new(), md: Vec::new(), tbaa: Map::default(), scopes: Vec::new(), lists: Map::default() }
    }
    fn s(&mut self, s: &str) {
        self.out.push_str(s);
    }
    fn quoted(&mut self, s: &[u8]) {
        self.out.push('"');
        for &b in s {
            if (32..127).contains(&b) && b != b'"' && b != b'\\' {
                self.out.push(b as char);
            } else {
                w!(self, "\\{b:02X}");
            }
        }
        self.out.push('"');
    }
    fn ident(&mut self, s: &[u8]) {
        let plain = |b: &u8| b.is_ascii_alphanumeric() || b"-$._".contains(b);
        if s.iter().all(plain) && s.first().is_some_and(|b| !b.is_ascii_digit()) {
            self.out.extend(s.iter().map(|&b| b as char));
        } else {
            self.quoted(s);
        }
    }
    fn sym(&mut self, s: Sym) {
        self.out.push('@');
        let ctx = self.ctx;
        // A table the module does not have yet (zeus_opt::PENDING).
        if s.0 as usize >= ctx.syms.len() {
            return w!(self, "pending.{}", s.0 & 0x3fff_ffff);
        }
        match ctx.name(s) {
            [] => w!(self, "__unnamed.{}", s.0),
            n => self.ident(n),
        }
    }
    fn ty(&mut self, t: Ty) {
        let ctx = self.ctx;
        if !t.is_agg() {
            return w!(self, "{t:?}");
        }
        match ctx.types.def(t) {
            TypeDef::Array { elem, len } => {
                w!(self, "[{len} x ");
                self.ty(*elem);
                self.s("]");
            }
            TypeDef::Struct { fields, packed } => {
                self.s(if *packed { "<{" } else { "{" });
                for (i, &f) in fields.iter().enumerate() {
                    self.s(if i > 0 { ", " } else { " " });
                    self.ty(f);
                }
                self.s(if *packed { " }>" } else { " }" });
            }
            TypeDef::Func { ret, params, vararg } => self.fn_ty(*ret, params, *vararg),
            TypeDef::Opaque => self.s("{}"),
        }
    }
    fn fn_ty(&mut self, ret: Ty, params: &[Ty], vararg: bool) {
        self.ty(ret);
        self.s(" (");
        for (i, &p) in params.iter().enumerate() {
            self.s(if i > 0 { ", " } else { "" });
            self.ty(p);
        }
        self.s(match (vararg, params.is_empty()) {
            (true, true) => "...)",
            (true, false) => ", ...)",
            _ => ")",
        });
    }

    // ---- module ----

    fn header(&mut self) {
        let c = self.ctx;
        if c.source_name.len > 0 {
            self.s("source_filename = ");
            self.quoted(c.bytes(c.source_name));
            self.s("\n");
        }
        let triple = c.bytes(c.triple);
        if triple.is_empty() || triple.starts_with(b"x86_64") {
            w!(self, "target datalayout = \"{DATA_LAYOUT}\"\n");
        }
        self.s("target triple = ");
        self.quoted(if triple.is_empty() { b"x86_64-unknown-linux-gnu" } else { triple });
        self.s("\n\n");
        for l in c.module_asm.split(|&b| b == b'\n') {
            if !l.is_empty() {
                self.s("module asm ");
                self.quoted(l);
                self.s("\n");
            }
        }
        for &(name, kind) in &c.comdats {
            self.s("$");
            self.ident(c.bytes(name));
            w!(
                self,
                " = comdat {}\n",
                match kind {
                    ComdatKind::Any => "any",
                    ComdatKind::ExactMatch => "exactmatch",
                    ComdatKind::Largest => "largest",
                    ComdatKind::NoDeduplicate => "nodeduplicate",
                    ComdatKind::SameSize => "samesize",
                }
            );
        }
    }
    fn footer(&mut self) {
        let c = self.ctx;
        for (name, list) in [("ctors", &c.ctors), ("dtors", &c.dtors)] {
            if list.is_empty() {
                continue;
            }
            w!(self, "@llvm.global_{name} = appending global [{} x {{ i32, ptr, ptr }}] [", list.len());
            for (i, &(prio, f, data)) in list.iter().enumerate() {
                w!(self, "{}{{ i32, ptr, ptr }} {{ i32 {prio}, ptr ", if i > 0 { ", " } else { "" });
                self.sym(f);
                self.s(", ptr ");
                match data {
                    Some(d) => self.sym(d),
                    None => self.s("null"),
                }
                self.s(" }");
            }
            self.s("]\n");
        }
        let used: Vec<u32> = (0..c.syms.len() as u32).filter(|&i| c.syms[i as usize].used).collect();
        if !used.is_empty() {
            w!(self, "@llvm.compiler.used = appending global [{} x ptr] [", used.len());
            for (i, &u) in used.iter().enumerate() {
                self.s(if i > 0 { ", ptr " } else { "ptr " });
                self.sym(Sym(u));
            }
            self.s("], section \"llvm.metadata\"\n");
        }
        let mut flags = Vec::new();
        for (name, level, merge) in [("PIC Level", c.pic, 8), ("PIE Level", c.pie, 7)] {
            if level > 0 {
                flags.push(format!("!{}", self.node(format!("!{{i32 {merge}, !\"{name}\", i32 {level}}}"))));
            }
        }
        if !flags.is_empty() {
            w!(self, "!llvm.module.flags = !{{{}}}\n", flags.join(", "));
        }
        self.metadata();
    }
    fn node(&mut self, s: String) -> u32 {
        self.md.push(s);
        self.md.len() as u32 - 1
    }
    fn metadata(&mut self) {
        for (i, n) in self.md.iter().enumerate() {
            _ = writeln!(self.out, "!{i} = {n}");
        }
    }
    fn linkage(&mut self, s: &Symbol, decl: bool) {
        self.s(match s.linkage {
            // On a declaration, only a weak one matters.
            Linkage::ExternWeak => "extern_weak ",
            _ if decl => "",
            Linkage::External => "",
            Linkage::AvailableExternally => "available_externally ",
            Linkage::LinkOnce => "linkonce ",
            Linkage::LinkOnceOdr => "linkonce_odr ",
            Linkage::Weak => "weak ",
            Linkage::WeakOdr => "weak_odr ",
            Linkage::Common => "common ",
            Linkage::Appending => "appending ",
            Linkage::Internal => "internal ",
            Linkage::Private => "private ",
        });
        if s.dso_local && (decl || !s.linkage.is_local()) {
            self.s("dso_local ");
        }
        if !s.linkage.is_local() || decl {
            self.s(match s.visibility {
                Visibility::Default => "",
                Visibility::Hidden => "hidden ",
                Visibility::Protected => "protected ",
            });
        }
    }
    fn section_comdat(&mut self, s: &Symbol, sep: &str) {
        let c = self.ctx;
        if s.section.len > 0 {
            w!(self, "{sep} section ");
            self.quoted(c.bytes(s.section));
        }
        if s.comdat > 0 && !s.is_decl() {
            w!(self, "{sep} comdat($");
            self.ident(c.bytes(c.comdats[s.comdat as usize - 1].0));
            self.s(")");
        }
    }
    fn global(&mut self, sym: Sym) {
        let c = self.ctx;
        let s = c.sym(sym);
        if s.linkage == Linkage::Appending {
            return;
        }
        self.sym(sym);
        self.s(" = ");
        if matches!(s.kind, SymKind::Data { init: Init::Extern, .. }) && s.linkage != Linkage::ExternWeak {
            self.s("external ");
        }
        self.linkage(s, s.is_decl());
        self.s(match s.tls {
            Tls::No => "",
            Tls::GeneralDynamic => "thread_local ",
            Tls::LocalDynamic => "thread_local(localdynamic) ",
            Tls::InitialExec => "thread_local(initialexec) ",
            Tls::LocalExec => "thread_local(localexec) ",
        });
        if s.unnamed_addr {
            self.s("unnamed_addr ");
        }
        match s.kind {
            SymKind::Data { size, init, constant } => {
                self.s(if constant { "constant " } else { "global " });
                match init {
                    Init::Extern => w!(self, "[{size} x i8]"),
                    Init::Zero => w!(self, "[{size} x i8] zeroinitializer"),
                    Init::Bytes { .. } => self.init(sym),
                }
                self.section_comdat(s, ",");
                w!(self, ", align {}", 1u64 << s.align);
            }
            SymKind::Alias { target, offset } => {
                self.s("alias i8, ptr ");
                self.addr(target, offset);
            }
            SymKind::IFunc { resolver } => {
                self.s("ifunc void (), ptr ");
                self.sym(resolver);
            }
            SymKind::Func { .. } => {}
        }
        self.s("\n");
    }
    fn addr(&mut self, s: Sym, off: i64) {
        if off == 0 {
            return self.sym(s);
        }
        self.s("getelementptr (i8, ptr ");
        self.sym(s);
        w!(self, ", i64 {off})");
    }
    /// A packed struct of byte strings and relocated words.
    fn init(&mut self, sym: Sym) {
        let c = self.ctx;
        let bytes = c.init_bytes(sym).unwrap();
        // (start, end, relocation or bytes)
        let mut parts: Vec<(usize, usize, Option<&DataReloc>)> = Vec::new();
        let raw = |mut at: usize, end: usize, parts: &mut Vec<_>| {
            // Long runs of zeros get their own part.
            let mut i = at;
            while i < end {
                let run = bytes[i..end].iter().take_while(|&&b| b == 0).count();
                if run >= 32 {
                    if at < i {
                        parts.push((at, i, None));
                    }
                    parts.push((i, i + run, None));
                    at = i + run;
                }
                i += run.max(1);
            }
            if at < end {
                parts.push((at, end, None));
            }
        };
        let mut at = 0;
        for r in c.init_relocs(sym) {
            raw(at, r.at as usize, &mut parts);
            let n = if matches!(r.kind, DataRelocKind::Abs32 | DataRelocKind::Rel32) { 4 } else { 8 };
            at = r.at as usize + n;
            parts.push((r.at as usize, at, Some(r)));
        }
        raw(at, bytes.len(), &mut parts);
        if let [(_, end, None)] = parts[..] {
            w!(self, "[{end} x i8] ");
            return self.byte_string(bytes);
        }
        self.s("<{");
        for (i, p) in parts.iter().enumerate() {
            self.s(if i > 0 { ", " } else { " " });
            match p.2.map(|r| r.kind) {
                None => w!(self, "[{} x i8]", p.1 - p.0),
                Some(DataRelocKind::Abs64 | DataRelocKind::Block64) => self.s("ptr"),
                Some(DataRelocKind::Rel64) => self.s("i64"),
                Some(_) => self.s("i32"),
            }
        }
        self.s(" }> <{");
        for (i, p) in parts.iter().enumerate() {
            self.s(if i > 0 { ", " } else { " " });
            let Some(r) = p.2 else {
                w!(self, "[{} x i8] ", p.1 - p.0);
                self.byte_string(&bytes[p.0..p.1]);
                continue;
            };
            match r.kind {
                DataRelocKind::Abs64 => {
                    self.s("ptr ");
                    self.addr(r.sym, r.addend);
                }
                DataRelocKind::Block64 => {
                    self.s("ptr blockaddress(");
                    self.sym(r.sym);
                    w!(self, ", %b{})", r.addend);
                }
                DataRelocKind::Abs32 => {
                    self.s("i32 ptrtoint (ptr ");
                    self.addr(r.sym, r.addend);
                    self.s(" to i32)");
                }
                DataRelocKind::Rel32 | DataRelocKind::Rel64 => {
                    let short = r.kind == DataRelocKind::Rel32;
                    self.s(if short { "i32 trunc (i64 sub (i64 ptrtoint (ptr " } else { "i64 sub (i64 ptrtoint (ptr " });
                    self.addr(r.sym, r.addend);
                    self.s(" to i64), i64 ptrtoint (ptr ");
                    self.addr(sym, r.at as i64);
                    self.s(if short { " to i64)) to i32)" } else { " to i64))" });
                }
            }
        }
        self.s(" }>");
    }
    fn byte_string(&mut self, b: &[u8]) {
        if b.iter().all(|&b| b == 0) {
            return self.s("zeroinitializer");
        }
        self.s("c");
        self.quoted(b);
    }

    // ---- functions ----

    fn cc(&mut self, cc: CallConv) {
        self.s(match cc {
            CallConv::C => "",
            CallConv::Fast => "fastcc ",
            CallConv::Cold => "coldcc ",
            CallConv::PreserveMost => "preserve_mostcc ",
            CallConv::PreserveAll => "preserve_allcc ",
            CallConv::Win64 => "win64cc ",
            CallConv::Tail => "tailcc ",
            CallConv::PreserveNone => "preserve_nonecc ",
            CallConv::RegCall => "x86_regcallcc ",
            // LLVM refuses to generate code for it on x86-64, as anyone should.
            CallConv::Other => "cc 1023 ",
        });
    }
    fn param_attrs(&mut self, t: Ty, p: Param) {
        const A: [(ParamAttr, &str); 11] = [
            (ParamAttr::ZEXT, "zeroext "),
            (ParamAttr::SEXT, "signext "),
            (ParamAttr::INREG, "inreg "),
            (ParamAttr::NEST, "nest "),
            (ParamAttr::NOALIAS, "noalias "),
            (ParamAttr::NONNULL, "nonnull "),
            (ParamAttr::NOCAPTURE, "captures(none) "),
            (ParamAttr::RETURNED, "returned "),
            (ParamAttr::NOUNDEF, "noundef "),
            (ParamAttr::SWIFTSELF, "swiftself "),
            (ParamAttr::SWIFTERROR, "swifterror "),
        ];
        for (a, s) in A {
            if p.attrs.has(a) {
                self.s(s);
            }
        }
        if !t.scalar().is_ptr() {
            return;
        }
        if p.attrs.has(ParamAttr::NOFREE) {
            self.s("nofree ");
        }
        let (r, w) = (p.attrs.has(ParamAttr::READONLY), p.attrs.has(ParamAttr::WRITEONLY));
        if p.attrs.has(ParamAttr::READNONE) || r && w {
            self.s("readnone ");
        } else if r || w {
            self.s(if r { "readonly " } else { "writeonly " });
        }
        if p.attrs.has(ParamAttr::BYVAL) {
            w!(self, "byval([{} x i8]) ", p.size);
        } else if p.attrs.has(ParamAttr::SRET) {
            w!(self, "sret([{} x i8]) ", p.size);
        }
        if p.size > 0 && !p.attrs.has(ParamAttr::BYVAL) {
            w!(self, "dereferenceable({}) ", p.size);
        }
        if p.align > 0 {
            w!(self, "align {} ", 1u64 << p.align);
        }
    }
    fn fn_attrs(&mut self, a: FnAttr) {
        const A: [(FnAttr, &str); 24] = [
            (FnAttr::NOUNWIND, " nounwind"),
            (FnAttr::NORETURN, " noreturn"),
            (FnAttr::WILLRETURN, " willreturn"),
            (FnAttr::RETURNS_TWICE, " returns_twice"),
            (FnAttr::COLD, " cold"),
            (FnAttr::NOBUILTIN, " nobuiltin"),
            (FnAttr::INLINEHINT, " inlinehint"),
            (FnAttr::OPTSIZE, " optsize"),
            (FnAttr::MINSIZE, " minsize"),
            (FnAttr::OPTNONE, " optnone"),
            (FnAttr::NAKED, " naked"),
            (FnAttr::UWTABLE, " uwtable"),
            (FnAttr::NOREDZONE, " noredzone"),
            (FnAttr::SSP, " ssp"),
            (FnAttr::SSPSTRONG, " sspstrong"),
            (FnAttr::SSPREQ, " sspreq"),
            (FnAttr::REALIGN, " \"stackrealign\""),
            (FnAttr::FRAMEPOINTER, " \"frame-pointer\"=\"all\""),
            (FnAttr::NORECURSE, " norecurse"),
            (FnAttr::STRICTFP, " strictfp"),
            (FnAttr::PROBESTACK, " \"probe-stack\"=\"inline-asm\""),
            (FnAttr::HOT, " hot"),
            (FnAttr::MUSTPROGRESS, " mustprogress"),
            (FnAttr::NONE, ""),
        ];
        for (f, s) in A {
            if a.has(f) {
                self.s(s);
            }
        }
        // LLVM refuses both at once, and wants noinline with optnone.
        if a.any(FnAttr::NOINLINE | FnAttr::OPTNONE) {
            self.s(" noinline");
        } else if a.has(FnAttr::ALWAYSINLINE) {
            self.s(" alwaysinline");
        }
        let access = match (a.has(FnAttr::READONLY), a.has(FnAttr::WRITEONLY)) {
            _ if a.has(FnAttr::READNONE) => "none",
            (true, true) => "none",
            (true, false) => "read",
            (false, true) => "write",
            _ => "readwrite",
        };
        if a.has(FnAttr::ARGMEMONLY) && access != "none" {
            w!(self, " memory(argmem: {access}, inaccessiblemem: {access})");
        } else if access != "readwrite" {
            w!(self, " memory({access})");
        }
    }
    fn declare(&mut self, sym: Sym, sig: SigId, attrs: FnAttr) {
        self.s("declare ");
        self.head(sym, sig, attrs, false);
        self.s("\n");
    }
    fn head(&mut self, sym: Sym, sig: SigId, attrs: FnAttr, body: bool) {
        let c = self.ctx;
        let (s, sig) = (c.sym(sym), c.get_sig(sig));
        self.linkage(s, !body);
        self.cc(sig.cc);
        self.ret_attrs(sig, attrs);
        self.ty(sig.ret);
        self.s(" ");
        self.sym(sym);
        self.s("(");
        for (i, &p) in sig.params.iter().enumerate() {
            self.s(if i > 0 { ", " } else { "" });
            self.ty(p);
            self.s(" ");
            self.param_attrs(p, sig.attr(i));
            if body {
                w!(self, "%v{i}");
            }
        }
        self.s(match (sig.vararg, sig.params.is_empty()) {
            (true, true) => "...)",
            (true, false) => ", ...)",
            _ => ")",
        });
        if s.unnamed_addr {
            self.s(" unnamed_addr");
        }
        self.fn_attrs(attrs);
        if s.feat != Feat::NONE {
            self.s(" \"target-features\"=\"");
            for (i, n) in s.feat.names().enumerate() {
                w!(self, "{}+{n}", if i > 0 { "," } else { "" });
            }
            self.s("\"");
        }
        self.section_comdat(s, "");
        if s.align > 0 {
            w!(self, " align {}", 1u64 << s.align);
        }
        if s.prefix.len > 0 && body {
            w!(self, " prefix [{} x i8] ", s.prefix.len);
            self.byte_string(c.bytes(s.prefix));
        }
    }
    fn ret_attrs(&mut self, sig: &Sig, attrs: FnAttr) {
        let mut r = sig.ret_attr;
        if attrs.has(FnAttr::ALLOC) && sig.ret.is_ptr() {
            r.attrs.set(ParamAttr::NOALIAS);
        }
        self.param_attrs(sig.ret, r);
    }
    fn func(&mut self, f: &Func) {
        self.scopes.clear();
        self.lists.clear();
        self.s("\ndefine ");
        self.head(f.sym, f.sig, f.attrs, true);
        if let Some(p) = f.personality {
            self.s(" personality ptr ");
            self.sym(p);
        }
        if let Some(n) = f.entry_count {
            let n = self.node(format!("!{{!\"function_entry_count\", i64 {n}}}"));
            w!(self, " !prof !{n}");
        }
        self.s(" {\n");
        for &b in &f.layout {
            w!(self, "b{}:\n", b.0);
            for v in f.block_insts(b) {
                self.inst(f, v);
            }
        }
        self.s("}\n");
    }

    // ---- values ----

    fn typed(&mut self, f: &Func, v: Val) {
        if v.is_none() {
            return self.s("<none>");
        }
        self.ty(f.ty(v));
        self.s(" ");
        self.val(f, v);
    }
    fn val(&mut self, f: &Func, v: Val) {
        if v.is_none() || v.ix() >= f.insts.len() {
            return self.s("<bad value>");
        }
        let i = *f.inst(v);
        match i.op {
            Op::IConst if i.ty.is_ptr() => match i.imm() {
                0 => self.s("null"),
                n => w!(self, "inttoptr (i64 {} to ptr)", n as i64),
            },
            Op::IConst | Op::FConst => self.bits(i.ty, i.imm() as u128),
            Op::Zero => self.s("zeroinitializer"),
            Op::Undef => self.s("undef"),
            Op::Poison => self.s("poison"),
            Op::SymAddr => self.addr(Sym(i.a), i.sym_off()),
            Op::BlockAddr => {
                self.s("blockaddress(");
                self.sym(Sym(i.a));
                w!(self, ", %b{})", i.b);
            }
            Op::WConst => {
                let bytes = f.const_bytes(v).unwrap();
                let t = i.ty.scalar();
                if t.bits() > 128 {
                    self.s("u0x");
                    return bytes.iter().rev().for_each(|b| w!(self, "{b:02X}"));
                }
                let mask = u128::MAX >> (128 - t.bits());
                let lane = |n: u32| {
                    let at = (n * t.bits()) as usize;
                    let mut w = [0; 17];
                    let b = &bytes[at / 8..bytes.len().min(at / 8 + 17)];
                    w[..b.len()].copy_from_slice(b);
                    let low = u128::from_le_bytes(w[..16].try_into().unwrap()) >> (at % 8);
                    let high = if at % 8 > 0 { (w[16] as u128) << (128 - at % 8) } else { 0 };
                    (low | high) & mask
                };
                if !i.ty.is_vec() {
                    return self.bits(t, lane(0));
                }
                self.s("<");
                for n in 0..i.ty.lanes() {
                    self.s(if n > 0 { ", " } else { "" });
                    self.ty(t);
                    self.s(" ");
                    self.bits(t, lane(n));
                }
                self.s(">");
            }
            Op::AggConst => {
                let packed = i.ty.is_agg() && matches!(self.ctx.types.def(i.ty), TypeDef::Struct { packed: true, .. });
                let (open, close) = match i.ty.is_vec() {
                    true => ("<", ">"),
                    _ if matches!(self.ctx.types.def(i.ty), TypeDef::Array { .. }) => ("[", "]"),
                    _ if packed => ("<{ ", " }>"),
                    _ => ("{ ", " }"),
                };
                self.s(open);
                for (n, &e) in f.extra_vals(i.a, i.b).iter().enumerate() {
                    self.s(if n > 0 { ", " } else { "" });
                    self.typed(f, e);
                }
                self.s(close);
            }
            _ => w!(self, "%v{}", v.0),
        }
    }
    /// A scalar constant from its bits.
    fn bits(&mut self, t: Ty, b: u128) {
        match t.kind() {
            Kind::Int(1) => self.s(if b != 0 { "true" } else { "false" }),
            Kind::Int(n) => w!(self, "{}", (b << (128 - n)) as i128 >> (128 - n)),
            Kind::Ptr if b == 0 => self.s("null"),
            Kind::Ptr => w!(self, "inttoptr (i64 {b} to ptr)"),
            // Exact for every value, NaN payloads included.
            _ => w!(self, "f0x{b:0n$X}", n = t.bits() as usize / 4),
        }
    }
    fn args(&mut self, f: &Func, args: &[Val], attr: impl Fn(usize) -> Param) {
        self.s("(");
        for (i, &a) in args.iter().enumerate() {
            self.s(if i > 0 { ", " } else { "" });
            self.ty(f.ty(a));
            self.s(" ");
            self.param_attrs(f.ty(a), attr(i));
            self.val(f, a);
        }
        self.s(")");
    }
    fn fast(&mut self, fl: Fl) {
        const ALL: [(Fl, &str); 7] = [
            (Fl::REASSOC, "reassoc "),
            (Fl::NNAN, "nnan "),
            (Fl::NINF, "ninf "),
            (Fl::NSZ, "nsz "),
            (Fl::ARCP, "arcp "),
            (Fl::CONTRACT, "contract "),
            (Fl::AFN, "afn "),
        ];
        if fl.0 & 127 == 127 {
            return self.s("fast ");
        }
        for (b, s) in ALL {
            if fl.has(b) {
                self.s(s);
            }
        }
    }
    fn flag(&mut self, fl: Fl, bit: Fl, s: &str) {
        if fl.has(bit) {
            self.s(s);
        }
    }
    /// Ordering and alignment.
    fn mem(&mut self, m: Mem) {
        if m.single {
            self.s(" syncscope(\"singlethread\")");
        }
        if m.order != Order::NotAtomic {
            w!(self, " {}", ORDER[m.order as usize]);
        }
        if m.fail != Order::NotAtomic {
            w!(self, " {}", ORDER[m.fail as usize]);
        }
    }
    fn tbaa_type(&mut self, t: u32) -> u32 {
        if let Some(&n) = self.tbaa.get(&(false, t)) {
            return n;
        }
        let n = self.node(String::new());
        self.tbaa.insert((false, t), n);
        let mut s = format!("!{{!\"t{t}\"");
        let ctx = self.ctx;
        for &(off, m) in &ctx.tbaa_types[t as usize].members {
            _ = write!(s, ", !{}, i64 {off}", self.tbaa_type(m));
        }
        s.push('}');
        self.md[n as usize] = s;
        n
    }
    fn tbaa_tag(&mut self, t: u32) -> u32 {
        if let Some(&n) = self.tbaa.get(&(true, t)) {
            return n;
        }
        let tag = self.ctx.tbaa_tags[t as usize];
        let (b, a) = (self.tbaa_type(tag.base), self.tbaa_type(tag.access));
        let n = self.node(format!("!{{!{b}, !{a}, i64 {}{}}}", tag.offset, if tag.constant { ", i64 1" } else { "" }));
        self.tbaa.insert((true, t), n);
        n
    }
    fn scope_list(&mut self, f: &Func, mask: u64) -> u32 {
        if self.scopes.is_empty() {
            let d = self.md.len();
            self.node(format!("distinct !{{!{d}}}"));
            for i in 0..f.nscopes.max(1) as usize {
                let n = self.node(format!("distinct !{{!{}, !{d}}}", d + 1 + i));
                self.scopes.push(n);
            }
        }
        if let Some(&n) = self.lists.get(&mask) {
            return n;
        }
        let all: Vec<String> =
            (0..64).filter(|b| mask >> b & 1 != 0).filter_map(|b| Some(format!("!{}", self.scopes.get(b)?))).collect();
        let n = self.node(format!("!{{{}}}", all.join(", ")));
        self.lists.insert(mask, n);
        n
    }
    fn mem_metadata(&mut self, f: &Func, i: &Inst) {
        if i.flags.has(Fl::INVARIANT) {
            let n = self.node("!{}".into());
            w!(self, ", !invariant.load !{n}");
        }
        if i.flags.has(Fl::NONTEMPORAL) {
            let n = self.node("!{i32 1}".into());
            w!(self, ", !nontemporal !{n}");
        }
        let Some(&a) = (i.c as usize).checked_sub(1).and_then(|c| f.alias.get(c)) else { return };
        if a.tbaa > 0 {
            let n = self.tbaa_tag(a.tbaa - 1);
            w!(self, ", !tbaa !{n}");
        }
        for (name, mask) in [("alias.scope", a.scopes), ("noalias", a.noalias)] {
            if mask != 0 {
                let n = self.scope_list(f, mask);
                w!(self, ", !{name} !{n}");
            }
        }
    }

    // ---- instructions ----

    fn inst(&mut self, f: &Func, v: Val) {
        let i = *f.inst(v);
        let start = self.out.len();
        self.s("  ");
        if !i.ty.is_void() {
            w!(self, "%v{} = ", v.0);
        }
        match i.op {
            Op::Nop | Op::Param => return self.out.truncate(start),
            op if op.is_const() => return self.out.truncate(start),
            op if op.is_int_bin() || op.is_float_bin() => {
                self.s(match op {
                    Op::Add => "add ",
                    Op::Sub => "sub ",
                    Op::Mul => "mul ",
                    Op::UDiv => "udiv ",
                    Op::SDiv => "sdiv ",
                    Op::URem => "urem ",
                    Op::SRem => "srem ",
                    Op::Shl => "shl ",
                    Op::LShr => "lshr ",
                    Op::AShr => "ashr ",
                    Op::And => "and ",
                    Op::Or => "or ",
                    Op::Xor => "xor ",
                    Op::FAdd => "fadd ",
                    Op::FSub => "fsub ",
                    Op::FMul => "fmul ",
                    Op::FDiv => "fdiv ",
                    _ => "frem ",
                });
                match op {
                    Op::Add | Op::Sub | Op::Mul | Op::Shl => {
                        self.flag(i.flags, Fl::NUW, "nuw ");
                        self.flag(i.flags, Fl::NSW, "nsw ");
                    }
                    Op::UDiv | Op::SDiv | Op::LShr | Op::AShr => self.flag(i.flags, Fl::EXACT, "exact "),
                    Op::Or => self.flag(i.flags, Fl::DISJOINT, "disjoint "),
                    _ if op.is_float_bin() => self.fast(i.flags),
                    _ => {}
                }
                self.typed(f, i.va());
                self.s(", ");
                self.val(f, i.vb());
            }
            Op::FNeg => {
                self.s("fneg ");
                self.fast(i.flags);
                self.typed(f, i.va());
            }
            Op::ICmp | Op::FCmp => {
                if i.op == Op::ICmp {
                    w!(self, "icmp {} ", IPRED[i.sub as usize]);
                } else {
                    self.s("fcmp ");
                    self.fast(i.flags);
                    w!(self, "{} ", FPRED[i.sub as usize]);
                }
                self.typed(f, i.va());
                self.s(", ");
                self.val(f, i.vb());
            }
            Op::Select => {
                self.s("select ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                self.s(", ");
                self.typed(f, i.vc());
            }
            Op::Freeze => {
                self.s("freeze ");
                self.typed(f, i.va());
            }
            op if op.is_cast() => {
                self.s(match op {
                    Op::Trunc => "trunc ",
                    Op::ZExt => "zext ",
                    Op::SExt => "sext ",
                    Op::FpToUi => "fptoui ",
                    Op::FpToSi => "fptosi ",
                    Op::UiToFp => "uitofp ",
                    Op::SiToFp => "sitofp ",
                    Op::FpTrunc => "fptrunc ",
                    Op::FpExt => "fpext ",
                    Op::PtrToInt => "ptrtoint ",
                    Op::IntToPtr => "inttoptr ",
                    _ => "bitcast ",
                });
                match op {
                    Op::Trunc => {
                        self.flag(i.flags, Fl::NUW, "nuw ");
                        self.flag(i.flags, Fl::NSW, "nsw ");
                    }
                    Op::ZExt | Op::UiToFp => self.flag(i.flags, Fl::NNEG, "nneg "),
                    _ => {}
                }
                self.typed(f, i.va());
                self.s(" to ");
                self.ty(i.ty);
            }
            Op::Alloca => {
                let hint = Ty(i.c);
                if i.flags.has(Fl::DYNAMIC) {
                    self.s("alloca i8, ");
                    self.typed(f, i.vb());
                } else if hint.is_void() || hint.is_agg() && self.ctx.types.size(hint) != i.a as u64 {
                    w!(self, "alloca [{} x i8]", i.a);
                } else {
                    self.s("alloca ");
                    if self.ctx.types.size(hint) == i.a as u64 {
                        self.ty(hint);
                    } else {
                        w!(self, "[{} x i8]", i.a);
                    }
                }
                w!(self, ", align {}", 1u64 << i.sub);
            }
            Op::Load | Op::Store => {
                let m = i.mem();
                self.s(if i.op == Op::Load { "load " } else { "store " });
                self.s(if m.order != Order::NotAtomic { "atomic " } else { "" });
                self.flag(i.flags, Fl::VOLATILE, "volatile ");
                if i.op == Op::Load {
                    self.ty(i.ty);
                } else {
                    self.typed(f, i.va());
                }
                self.s(", ");
                self.typed(f, if i.op == Op::Load { i.va() } else { i.vb() });
                self.mem(m);
                w!(self, ", align {}", 1u64 << m.align);
                self.mem_metadata(f, &i);
            }
            Op::Gep => {
                let two = i.vb().is_some() && i.disp() != 0;
                // The step in the middle of `base + index * scale + disp` may be out of bounds even when the end is not.
                let nuw = i.flags.has(Fl::NUW) && !(two && i.disp() < 0);
                let flags = match (i.flags.has(Fl::INBOUNDS) && !two, nuw) {
                    (true, true) => "inbounds nuw ",
                    (true, false) => "inbounds ",
                    (false, true) => "nuw ",
                    _ => "",
                };
                if two {
                    // `%vN = ` was written for the last step: name this one apart.
                    self.out.truncate(start);
                    w!(self, "  %v{}.i = getelementptr {flags}[{} x i8], ", v.0, i.sub);
                    self.typed(f, i.va());
                    self.s(", ");
                    self.typed(f, i.vb());
                    w!(self, "\n  %v{} = getelementptr {flags}i8, ptr %v{}.i, i64 {}", v.0, v.0, i.disp());
                } else {
                    w!(self, "getelementptr {flags}");
                    if i.vb().is_some() && i.sub != 1 {
                        w!(self, "[{} x i8], ", i.sub);
                    } else {
                        self.s("i8, ");
                    }
                    self.typed(f, i.va());
                    self.s(", ");
                    if i.vb().is_some() {
                        self.typed(f, i.vb());
                    } else {
                        w!(self, "i64 {}", i.disp());
                    }
                }
            }
            Op::Fence => {
                self.s("fence");
                self.mem(i.mem());
            }
            Op::CmpXchg => {
                self.s("cmpxchg ");
                self.flag(i.flags, Fl::WEAK, "weak ");
                self.flag(i.flags, Fl::VOLATILE, "volatile ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                self.s(", ");
                self.typed(f, i.vc());
                self.mem(i.mem());
                w!(self, ", align {}", 1u64 << i.mem().align);
            }
            Op::AtomicRmw => {
                self.s("atomicrmw ");
                self.flag(i.flags, Fl::VOLATILE, "volatile ");
                w!(self, "{} ", RMW[i.c as usize]);
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                self.mem(i.mem());
                w!(self, ", align {}", 1u64 << i.mem().align);
            }
            Op::MemCpy | Op::MemMove | Op::MemSet => {
                let set = i.op == Op::MemSet;
                let inline = if i.flags.has(Fl::INLINE) { ".inline" } else { "" };
                match i.op {
                    Op::MemCpy => w!(self, "call void @llvm.memcpy{inline}.p0.p0.i64("),
                    Op::MemMove => self.s("call void @llvm.memmove.p0.p0.i64("),
                    _ => w!(self, "call void @llvm.memset{inline}.p0.i64("),
                }
                w!(self, "ptr align {} ", 1u64 << (i.sub & 255));
                self.val(f, i.va());
                if set {
                    self.s(", ");
                    self.typed(f, i.vb());
                } else {
                    w!(self, ", ptr align {} ", 1u64 << (i.sub >> 8));
                    self.val(f, i.vb());
                }
                self.s(", ");
                self.typed(f, i.vc());
                self.s(if i.flags.has(Fl::VOLATILE) { ", i1 true)" } else { ", i1 false)" });
            }
            Op::ExtractValue => {
                self.s("extractvalue ");
                self.typed(f, i.va());
                w!(self, ", {}", i.b);
            }
            Op::InsertValue => {
                self.s("insertvalue ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                w!(self, ", {}", i.c);
            }
            Op::ExtractElt => {
                self.s("extractelement ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
            }
            Op::InsertElt => {
                self.s("insertelement ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                self.s(", ");
                self.typed(f, i.vc());
            }
            Op::Shuffle => {
                self.s("shufflevector ");
                self.typed(f, i.va());
                self.s(", ");
                self.typed(f, i.vb());
                w!(self, ", <{} x i32> <", i.ty.lanes());
                for (n, &l) in f.extra[i.c as usize..][..i.ty.lanes() as usize].iter().enumerate() {
                    self.s(if n > 0 { ", i32 " } else { "i32 " });
                    match l {
                        u32::MAX => self.s("poison"),
                        l => w!(self, "{l}"),
                    }
                }
                self.s(">");
            }
            Op::Phi => {
                self.s("phi ");
                self.ty(i.ty);
                let (home, mut n) = (f.block_of(v), 0);
                for (k, (x, b)) in f.phi_pairs(v).enumerate() {
                    // LLVM wants one entry per edge, where one per block is enough for us.
                    let mut edges = 1;
                    if !home.is_none() && f.term(b).is_some() && !matches!(f.op(f.term(b)), Op::Br) {
                        edges = 0;
                        f.each_succ(f.term(b), |s| edges += (s == home) as usize);
                        let (mut seen, mut before) = (0, 0);
                        for (j, p) in f.phi_pairs(v).enumerate() {
                            seen += (p.1 == b) as usize;
                            before += (p.1 == b && j < k) as usize;
                        }
                        // The first of the entries for this block stands for the missing ones.
                        edges = if before == 0 { (edges + 1).saturating_sub(seen).max(1) } else { 1 };
                    }
                    for _ in 0..edges {
                        self.s(if n > 0 { ", [ " } else { " [ " });
                        n += 1;
                        self.val(f, x);
                        w!(self, ", %b{} ]", b.0);
                    }
                }
            }
            Op::Call | Op::Invoke => {
                let ctx = self.ctx;
                let sig = ctx.get_sig(SigId(i.c));
                if i.op == Op::Call {
                    self.flag(i.flags, Fl::TAIL, "tail ");
                    self.flag(i.flags, Fl::MUSTTAIL, "musttail ");
                    self.flag(i.flags, Fl::NOTAIL, "notail ");
                    self.s("call ");
                } else {
                    self.s("invoke ");
                }
                self.cc(sig.cc);
                self.ret_attrs(sig, i.call_attrs());
                if sig.vararg {
                    self.fn_ty(sig.ret, &sig.params, true);
                } else {
                    self.ty(sig.ret);
                }
                self.s(" ");
                self.val(f, f.callee(v));
                self.args(f, f.args(v), |n| sig.attr(n));
                self.fn_attrs(i.call_attrs());
                if i.op == Op::Invoke {
                    let [n, u] = f.invoke_targets(v);
                    w!(self, " to label %b{} unwind label %b{}", n.0, u.0);
                }
            }
            Op::Asm => {
                let a = &f.asms[i.c as usize];
                self.s("call ");
                self.ty(i.ty);
                self.s(" asm ");
                self.s(if a.side_effect { "sideeffect " } else { "" });
                self.s(if a.align_stack { "alignstack " } else { "" });
                self.s(if a.intel { "inteldialect " } else { "" });
                self.s(if a.can_unwind { "unwind " } else { "" });
                self.quoted(&a.template);
                self.s(", ");
                self.quoted(&a.constraints);
                self.s("(");
                for (n, &x) in f.args(v).iter().enumerate() {
                    self.s(if n > 0 { ", " } else { "" });
                    self.ty(f.ty(x));
                    if let Some(&t) = a.elem_types.get(n).filter(|t| !t.is_void()) {
                        self.s(" elementtype(");
                        self.ty(t);
                        self.s(")");
                    }
                    self.s(" ");
                    self.val(f, x);
                }
                self.s(")");
                self.fn_attrs(i.call_attrs());
            }
            Op::Intrin => {
                let n = Intrinsic::from(i.sub);
                let args = f.args(v);
                match n {
                    // Its metadata is gone, and so is what it could tell.
                    Intrinsic::TypeTest => self.s("freeze i1 true"),
                    // LLVM only wants them on an alloca. They are hints: nothing is lost.
                    Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd
                        if !matches!(f.op(args[0]), Op::Alloca | Op::Poison) =>
                    {
                        return self.out.truncate(start);
                    }
                    Intrinsic::NoAliasScope => {
                        let mask = args.first().and_then(|&a| f.as_iconst(a)).unwrap_or(0);
                        if mask == 0 {
                            return self.out.truncate(start);
                        }
                        let n = self.scope_list(f, mask);
                        w!(self, "call void @llvm.experimental.noalias.scope.decl(metadata !{n})");
                    }
                    _ => {
                        self.s("call ");
                        if i.ty.scalar().is_float() {
                            self.fast(i.flags);
                        }
                        self.ty(i.ty);
                        let tys: Vec<Ty> = args.iter().map(|&a| f.ty(a)).collect();
                        w!(self, " @{}", intrinsic_name(&self.ctx.types, n, i.ty, &tys));
                        self.args(f, args, |_| Param::default());
                    }
                }
            }
            Op::VaArg => {
                self.s("va_arg ");
                self.typed(f, i.va());
                self.s(", ");
                self.ty(i.ty);
            }
            Op::LandingPad => {
                self.s("landingpad ");
                self.ty(i.ty);
                self.flag(i.flags, Fl::CLEANUP, " cleanup");
                for p in f.extra[i.a as usize..(i.a + 2 * i.b) as usize].chunks_exact(2) {
                    self.s(if p[0] == 0 { " catch " } else { " filter " });
                    self.typed(f, Val(p[1]));
                }
            }
            Op::Br => w!(self, "br label %b{}", i.a),
            Op::CondBr => {
                self.s("br ");
                self.typed(f, i.va());
                w!(self, ", label %b{}, label %b{}", i.b, i.c);
                if i.sub > 0 {
                    let n = self.node(format!("!{{!\"branch_weights\", i32 {}, i32 {}}}", i.sub, 65536 - i.sub as u32));
                    w!(self, ", !prof !{n}");
                }
            }
            Op::Switch => {
                self.s("switch ");
                self.typed(f, i.va());
                w!(self, ", label %b{} [", f.switch_default(v).0);
                for (x, b) in f.switch_cases(v) {
                    self.s("\n    ");
                    self.ty(f.ty(i.va()));
                    self.s(" ");
                    self.bits(f.ty(i.va()), x as u128);
                    w!(self, ", label %b{}", b.0);
                }
                self.s(" ]");
            }
            Op::IndirectBr => {
                self.s("indirectbr ");
                self.typed(f, i.va());
                self.s(", [");
                for (n, b) in f.extra[i.c as usize..(i.c + i.b) as usize].iter().enumerate() {
                    w!(self, "{}label %b{b}", if n > 0 { ", " } else { "" });
                }
                self.s("]");
            }
            Op::Ret => {
                self.s("ret ");
                match i.va() {
                    Val::NONE => self.s("void"),
                    x => self.typed(f, x),
                }
            }
            Op::Unreachable => self.s("unreachable"),
            Op::Resume => {
                self.s("resume ");
                self.typed(f, i.va());
            }
            _ => w!(self, "{:?}", i.op),
        }
        self.s("\n");
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn small_function() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { ret: Ty::I32, params: [Ty::PTR, Ty::I64].into(), ..Default::default() });
        let name = ctx.str(b"f");
        let s = ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE }));
        let mut f = Func::new(&ctx, s, sig);
        let b = f.add_block();
        let p = f.push(b, Inst::gep(Val(0), Val(1), 4, -8).with(Fl::INBOUNDS));
        let x = f.push(b, Inst::load(Ty::I32, p, Mem::plain(2)));
        let k = f.iconst(Ty::I32, u64::MAX);
        let y = f.push(b, Inst::bin(Op::Add, Ty::I32, x, k).with(Fl::NSW));
        f.push(b, Inst::ret(y));
        let v = f.wconst(Ty::vec(3, Ty::I1).unwrap(), &[5]);
        assert_eq!(print_inst(&ctx, &f, v), "<3 x i1> <i1 true, i1 false, i1 true>");
        let text = print(&Module { ctx, funcs: vec![f] });
        let body = "define i32 @f(ptr %v0, i64 %v1) {\nb0:\n  %v2.i = getelementptr [4 x i8], ptr %v0, i64 %v1\n  \
                    %v2 = getelementptr i8, ptr %v2.i, i64 -8\n  %v3 = load i32, ptr %v2, align 4\n  \
                    %v5 = add nsw i32 %v3, -1\n  ret i32 %v5\n}\n";
        assert!(text.contains(body), "{text}");
    }

    #[test]
    fn data() {
        let mut ctx = Ctx::default();
        ctx.data.extend(b"ab\0\0\0\0\0\0\0\0\"");
        ctx.relocs.push(DataReloc { at: 2, sym: Sym(0), addend: 3, kind: DataRelocKind::Abs64 });
        let name = ctx.str(b"a b");
        let init = Init::Bytes { off: 0, relocs: (0, 1) };
        ctx.add_sym(Symbol::new(name, SymKind::Data { size: 11, init, constant: true }));
        let text = print(&Module { ctx, funcs: vec![] });
        let want = "@\"a b\" = constant <{ [2 x i8], ptr, [1 x i8] }> <{ [2 x i8] c\"ab\", ptr getelementptr (i8, \
                    ptr @\"a b\", i64 3), [1 x i8] c\"\\22\" }>, align 1\n";
        assert!(text.contains(want), "{text}");
    }
}
