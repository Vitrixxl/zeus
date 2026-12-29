//! LLVM's assembly text, byte for byte what LLVM 23 writes: users compare it, parse it, and store it.
use crate::attrs::*;
use crate::consts;
use crate::graph::*;
use crate::meta::*;
use crate::types::*;
use std::io::Write;
use zeus_ir::util::{Map, Set};

macro_rules! w {
    ($o:expr, $($a:tt)*) => { { let _ = write!($o, $($a)*); } };
}

fn escaped(out: &mut Vec<u8>, s: &[u8]) {
    for &c in s {
        if c == b'\\' {
            out.extend_from_slice(b"\\\\");
        } else if (32..127).contains(&c) && c != b'"' {
            out.push(c);
        } else {
            w!(out, "\\{c:02X}");
        }
    }
}
pub fn quoted(out: &mut Vec<u8>, s: &[u8]) {
    out.push(b'"');
    escaped(out, s);
    out.push(b'"');
}
/// A name, quoted when it needs to be.
fn name(out: &mut Vec<u8>, n: &[u8]) {
    let plain = !n.first().is_some_and(u8::is_ascii_digit)
        && n.iter().all(|c| c.is_ascii_alphanumeric() || matches!(c, b'-' | b'.' | b'_'));
    if plain { out.extend_from_slice(n) } else { quoted(out, n) }
}
fn md_name(out: &mut Vec<u8>, n: &[u8]) {
    for (i, &c) in n.iter().enumerate() {
        let ok = c.is_ascii_alphabetic() || matches!(c, b'-' | b'$' | b'.' | b'_') || i > 0 && c.is_ascii_digit();
        if ok { out.push(c) } else { w!(out, "\\{c:02X}") }
    }
}

const LINKAGE: [&str; 17] = [
    "", "available_externally ", "linkonce ", "linkonce_odr ", "linkonce_odr ", "weak ", "weak_odr ", "appending ", "internal ",
    "private ", "", "", "extern_weak ", "", "common ", "private ", "private ",
];
const ORDER: [&str; 8] = ["", "unordered", "monotonic", "", "acquire", "release", "acq_rel", "seq_cst"];
const RMW: [&str; 23] = [
    "xchg", "add", "sub", "and", "nand", "or", "xor", "max", "min", "umax", "umin", "fadd", "fsub", "fmax", "fmin", "uinc_wrap",
    "udec_wrap", "usub_cond", "usub_sat", "fmaximum", "fminimum", "fmaximumnum", "fminimumnum",
];
pub fn rmw_number(n: &[u8]) -> Option<u8> {
    RMW.iter().position(|x| x.as_bytes() == n).map(|i| i as u8)
}
/// Our number of a comparison: LLVM-C's.
pub fn predicate(int: bool, n: &[u8]) -> Option<u8> {
    let find = |l: &[&str]| l.iter().position(|x| x.as_bytes() == n).map(|i| i as u8);
    if int { find(&ICMP).map(|i| i + 32) } else { find(&FCMP) }
}
pub fn cc_number(n: &[u8]) -> Option<u32> {
    (8..100).find(|&c| cc_name(c).is_some_and(|x| x.as_bytes() == n))
}
pub fn rmw_name(op: u8) -> &'static str {
    RMW[op as usize]
}
const FCMP: [&str; 16] =
    ["false", "oeq", "ogt", "oge", "olt", "ole", "one", "ord", "uno", "ueq", "ugt", "uge", "ult", "ule", "une", "true"];
const ICMP: [&str; 10] = ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"];

fn cc_name(cc: u32) -> Option<&'static str> {
    Some(match cc {
        8 => "fastcc",
        9 => "coldcc",
        10 => "ghccc",
        13 => "anyregcc",
        14 => "preserve_mostcc",
        15 => "preserve_allcc",
        16 => "swiftcc",
        17 => "cxx_fast_tlscc",
        18 => "tailcc",
        19 => "cfguard_checkcc",
        20 => "swifttailcc",
        21 => "preserve_nonecc",
        64 => "x86_stdcallcc",
        65 => "x86_fastcallcc",
        66 => "arm_apcscc",
        67 => "arm_aapcscc",
        68 => "arm_aapcs_vfpcc",
        69 => "msp430_intrcc",
        70 => "x86_thiscallcc",
        71 => "ptx_kernel",
        72 => "ptx_device",
        75 => "spir_func",
        76 => "spir_kernel",
        77 => "intel_ocl_bicc",
        78 => "x86_64_sysvcc",
        79 => "win64cc",
        80 => "x86_vectorcallcc",
        81 => "hhvmcc",
        82 => "hhvm_ccc",
        83 => "x86_intrcc",
        92 => "x86_regcallcc",
        _ => return None,
    })
}

/// Numbers of what has no name, for one module.
pub struct Printer {
    pub out: Vec<u8>,
    types: Map<T, u32>,
    named_types: Vec<T>,
    globals: Map<V, u32>,
    locals: Map<V, u32>,
    mds: Map<Md, u32>,
    md_list: Vec<Md>,
    groups: Map<Vec<A>, u32>,
    group_list: Vec<Vec<A>>,
    /// Dumps show the arguments of declarations.
    debug: bool,
    /// For our own reader: numbers instead of the names of local values, no comment, no debug information.
    short: bool,
    /// No definition may be dropped: those nobody else could see are printed as external.
    open: bool,
    /// The numbers of another function, for tables of its blocks.
    foreign: (V, Map<V, u32>),
    /// The only function whose body is printed, and what it uses.
    only: Option<(V, Set<V>)>,
    kinds: C,
}


/// Collects struct types in the order LLVM finds them.
struct TypeFinder {
    seen: Set<T>,
    values: Set<V>,
    mds: Set<Md>,
    found: Vec<T>,
}

impl TypeFinder {
    fn ty(&mut self, t: T) {
        if !self.seen.insert(t) {
            return;
        }
        let mut work = vec![t];
        while let Some(t) = work.pop() {
            if t.identified {
                self.found.push(t);
            }
            for &s in t.subs.iter().rev() {
                if self.seen.insert(s) {
                    work.push(s);
                }
            }
        }
    }
    fn value(&mut self, v: V) {
        if let X::Md(m) = v.x {
            return match m.x {
                MX::Val(v) => self.value(v),
                _ => self.md(m),
            };
        }
        if !v.is_const() || v.is_global() || !self.values.insert(v) {
            return;
        }
        self.ty(v.ty);
        if let Some(t) = v.elem_ty().some() {
            self.ty(t);
        }
        v.operands().for_each(|o| self.value(o));
    }
    fn md(&mut self, m: Md) {
        if !self.mds.insert(m) {
            return;
        }
        for &o in m.ops() {
            if o.is_null() {
                continue;
            }
            match o.x {
                MX::Val(v) => self.value(v),
                _ => self.md(o),
            }
        }
    }
    fn attrs(&mut self, l: &AttrList) {
        for a in l.func.iter().chain(&l.ret).chain(l.params.iter().flatten()) {
            if let AttrVal::Ty(t) = a.val
                && !t.is_null()
            {
                self.ty(t);
            }
        }
    }
    fn module(&mut self, m: M) {
        for g in m.globals.iter() {
            self.ty(g.glob().ty);
            g.operands().for_each(|o| self.value(o));
        }
        for g in m.aliases.iter().chain(m.ifuncs.iter()) {
            self.ty(g.glob().ty);
            g.operands().for_each(|o| self.value(o));
        }
        for f in m.funcs.iter() {
            self.ty(f.glob().ty);
            self.attrs(&f.glob().attrs);
            f.operands().filter(|o| !o.is_null()).for_each(|o| self.value(o));
            for i in f.blocks().flat_map(|b| b.insts()) {
                self.ty(i.ty);
                for o in i.operands() {
                    if !o.is_null() && !o.is_inst() {
                        self.value(o);
                    }
                }
                match &i.x {
                    X::Ty(t) => self.ty(*t),
                    X::Call(c) => self.attrs(&c.attrs),
                    _ => {}
                }
                if let Some(mds) = &i.mds {
                    mds.iter().for_each(|m| self.md(m.1));
                }
            }
        }
        m.named_md.iter().flat_map(|n| n.ops.iter()).for_each(|&m| self.md(m));
    }
}

impl Printer {
    pub fn new(c: C) -> Printer {
        Printer {
            out: Vec::new(),
            types: Map::default(),
            named_types: Vec::new(),
            globals: Map::default(),
            locals: Map::default(),
            mds: Map::default(),
            md_list: Vec::new(),
            groups: Map::default(),
            group_list: Vec::new(),
            debug: false,
            short: false,
            open: false,
            foreign: (V::NULL, Map::default()),
            only: None,
            kinds: c,
        }
    }
    pub fn for_module(m: M) -> Printer {
        Printer::of(m, false)
    }
    fn of(m: M, short: bool) -> Printer {
        let mut p = Printer::new(m.ctx);
        p.short = short;
        let mut t = TypeFinder { seen: Set::default(), values: Set::default(), mds: Set::default(), found: Vec::new() };
        t.module(m);
        for t in t.found {
            if t.name.is_empty() {
                p.types.insert(t, p.types.len() as u32);
            } else {
                p.named_types.push(t);
            }
        }
        for g in [m.globals, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()) {
            p.global_slot(g);
            p.attached(g);
        }
        for n in m.named_md.iter().filter(|n| Printer::shows(short, n)) {
            n.ops.iter().for_each(|&o| p.md_slot(o));
        }
        for f in m.funcs.iter() {
            p.global_slot(f);
            p.group(&f.glob().attrs.func);
        }
        p
    }
    /// Number of a value in its own function, when it is not the one being printed.
    fn foreign_slot(&mut self, v: V) -> Option<u32> {
        let f = v.function().some()?;
        if self.foreign.0 != f {
            let mut p = Printer::new(self.kinds);
            p.short = self.short;
            p.function(f);
            self.foreign = (f, p.locals);
        }
        self.foreign.1.get(&v).copied()
    }
    fn shows(short: bool, n: &NamedMd) -> bool {
        !short || !n.name.bytes().starts_with(b"llvm.dbg.")
    }
    fn global_slot(&mut self, g: V) {
        if g.name.is_empty() {
            self.globals.insert(g, self.globals.len() as u32);
        }
    }
    fn attached(&mut self, v: V) {
        if let Some(mds) = &v.mds {
            let mut l: Vec<_> = mds.to_vec();
            l.retain(|m| m.0 != 0 || !self.short);
            l.sort_by_key(|m| m.0);
            l.iter().for_each(|m| self.md_slot(m.1));
        }
    }
    fn md_slot(&mut self, m: Md) {
        if !m.is_node() || m.is_inline() || self.mds.contains_key(&m) {
            return;
        }
        self.mds.insert(m, self.md_list.len() as u32);
        self.md_list.push(m);
        match &m.x {
            MX::Node(ops) => ops.iter().filter(|o| !o.is_null()).for_each(|&o| self.md_slot(o)),
            MX::Di(d) => {
                for f in &d.fields {
                    if let F::Md(o) = f.1
                        && !o.is_null()
                    {
                        self.md_slot(o);
                    }
                }
            }
            _ => {}
        }
    }
    fn group(&mut self, a: &[A]) -> u32 {
        if a.is_empty() {
            return 0;
        }
        if let Some(&n) = self.groups.get(a) {
            return n;
        }
        let n = self.group_list.len() as u32;
        self.groups.insert(a.to_vec(), n);
        self.group_list.push(a.to_vec());
        n
    }
    /// Numbers the values of a function.
    pub fn function(&mut self, f: V) {
        self.locals.clear();
        self.attached(f);
        for i in f.blocks().flat_map(|b| b.insts()) {
            if !self.short {
                i.records().iter().for_each(|r| self.record_slots(r));
            }
            if i.op == op::CALL && i.called_function().is_some_and(|c| c.name.bytes().starts_with(b"llvm.")) {
                for o in i.operands() {
                    if let X::Md(m) = o.x {
                        self.md_slot(m);
                    }
                }
            }
            self.attached(i);
        }
        let short = self.short;
        let add = |l: &mut Map<V, u32>, v: V| {
            if (short || v.name.is_empty()) && !v.ty.is_void() {
                l.insert(v, l.len() as u32);
            }
        };
        for &a in &f.glob().args {
            add(&mut self.locals, a);
        }
        for b in f.blocks() {
            add(&mut self.locals, b);
            for i in b.insts() {
                add(&mut self.locals, i);
                if let X::Call(c) = &i.x {
                    self.group(&c.attrs.func);
                }
            }
        }
    }

    fn record_slots(&mut self, r: &Record) {
        // A node instead of a value: `!{}`, for one that is gone.
        for m in [r.val, r.var, r.assign.as_ref().map_or(Md::NULL, |a| a.0), r.loc] {
            if !m.is_null() {
                self.md_slot(m);
            }
        }
    }
    pub fn record(&mut self, r: &Record) {
        self.s(["#dbg_label(", "#dbg_declare(", "#dbg_value(", "#dbg_assign(", "#dbg_declare_value("][r.kind as usize]);
        if r.kind != 0 {
            self.md_ref(r.val);
            self.s(", ");
        }
        self.md_ref(r.var);
        self.s(", ");
        if r.kind != 0 {
            self.md_ref(r.expr);
            self.s(", ");
        }
        if let Some(a) = &r.assign {
            for m in [a.0, a.1, a.2] {
                self.md_ref(m);
                self.s(", ");
            }
        }
        self.md_ref(r.loc);
        self.s(")");
    }

    // ---- pieces ----

    fn s(&mut self, s: &str) {
        self.out.extend_from_slice(s.as_bytes());
    }
    pub fn ty(&mut self, t: T) {
        let simple = match t.kind {
            tk::VOID => "void",
            tk::HALF => "half",
            tk::BFLOAT => "bfloat",
            tk::FLOAT => "float",
            tk::DOUBLE => "double",
            tk::F80 => "x86_fp80",
            tk::F128 => "fp128",
            tk::PPC128 => "ppc_fp128",
            tk::LABEL => "label",
            tk::METADATA => "metadata",
            tk::TOKEN => "token",
            tk::AMX => "x86_amx",
            _ => "",
        };
        match t.kind {
            _ if !simple.is_empty() => self.s(simple),
            tk::INT => w!(self.out, "i{}", t.n),
            tk::BYTE => w!(self.out, "b{}", t.n),
            tk::PTR if t.n == 0 => self.s("ptr"),
            tk::PTR => w!(self.out, "ptr addrspace({})", t.n),
            tk::FUNC => {
                self.ty(t.ret());
                self.s(" (");
                for (i, &p) in t.params().iter().enumerate() {
                    if i > 0 {
                        self.s(", ");
                    }
                    self.ty(p);
                }
                if t.flag {
                    self.s(if t.params().is_empty() { "..." } else { ", ..." });
                }
                self.s(")");
            }
            tk::STRUCT if t.identified => {
                if !t.name.is_empty() {
                    self.s("%");
                    name(&mut self.out, t.name.bytes());
                } else if let Some(n) = self.types.get(&t) {
                    w!(self.out, "%{n}");
                } else {
                    w!(self.out, "%\"type {:p}\"", t.0);
                }
            }
            tk::STRUCT => self.struct_body(t),
            tk::ARRAY => {
                w!(self.out, "[{} x ", t.n);
                self.ty(t.subs[0]);
                self.s("]");
            }
            tk::VEC | tk::SVEC => {
                w!(self.out, "<{}{} x ", if t.kind == tk::SVEC { "vscale x " } else { "" }, t.n);
                self.ty(t.subs[0]);
                self.s(">");
            }
            tk::TARGET => {
                self.s("target(");
                quoted(&mut self.out, t.name.bytes());
                for &p in &t.subs {
                    self.s(", ");
                    self.ty(p);
                }
                for i in &t.ints {
                    w!(self.out, ", {i}");
                }
                self.s(")");
            }
            _ => self.s("<unrecognized-type>"),
        }
    }
    pub fn struct_body(&mut self, t: T) {
        if !t.has_body {
            return self.s("opaque");
        }
        self.s(if t.flag { "<{" } else { "{" });
        for (i, &f) in t.subs.iter().enumerate() {
            self.s(if i > 0 { ", " } else { " " });
            self.ty(f);
        }
        if !t.subs.is_empty() {
            self.s(" ");
        }
        self.s(if t.flag { "}>" } else { "}" });
    }
    fn attr_set(&mut self, l: &[A], group: bool) {
        let mut out = std::mem::take(&mut self.out);
        for (i, &a) in l.iter().enumerate() {
            if i > 0 {
                out.push(b' ');
            }
            write(&mut out, a, group, &mut |o, t| {
                std::mem::swap(&mut self.out, o);
                self.ty(t);
                std::mem::swap(&mut self.out, o);
            });
        }
        self.out = out;
    }
    /// An operand, with its type before it or not.
    pub fn operand(&mut self, v: V, typed: bool) {
        if v.is_null() {
            return self.s("<null operand!>");
        }
        if typed {
            self.ty(v.ty);
            self.s(" ");
        }
        match v.kind {
            _ if v.is_global() => {
                self.s("@");
                if !v.name.is_empty() {
                    name(&mut self.out, v.name.bytes());
                } else if let Some(n) = self.globals.get(&v) {
                    w!(self.out, "{n}");
                } else {
                    self.s("<badref>");
                }
            }
            vk::ARG | vk::BLOCK | vk::INST => {
                if !v.name.is_empty() && !self.short {
                    self.s("%");
                    name(&mut self.out, v.name.bytes());
                } else if let Some(n) = self.locals.get(&v).copied().or_else(|| self.foreign_slot(v)) {
                    w!(self.out, "%{n}");
                } else {
                    self.s("<badref>");
                }
            }
            vk::METADATA => {
                let X::Md(m) = v.x else { return };
                self.md_ref(m);
            }
            vk::ASM => {
                let X::Asm(a) = &v.x else { return };
                self.s("asm ");
                for (on, t) in
                    [(a.side_effects, "sideeffect "), (a.align_stack, "alignstack "), (a.intel, "inteldialect "), (a.can_throw, "unwind ")]
                {
                    if on {
                        self.s(t);
                    }
                }
                quoted(&mut self.out, a.text.bytes());
                self.s(", ");
                quoted(&mut self.out, a.constraints.bytes());
            }
            _ => self.constant(v),
        }
    }
    fn list(&mut self, vals: impl Iterator<Item = V>) {
        for (i, v) in vals.enumerate() {
            if i > 0 {
                self.s(", ");
            }
            self.operand(v, true);
        }
    }
    fn constant(&mut self, v: V) {
        match v.kind {
            vk::INT if v.ty.n == 1 => self.s(if v.bits() != 0 { "true" } else { "false" }),
            vk::INT | vk::BYTE => {
                if let X::Bits(b) = v.x {
                    w!(self.out, "{}", zeus_ir::sext(b, v.ty.n as u32));
                } else {
                    let s = crate::big::to_signed_string(&consts::wide(v), v.ty.n as u32);
                    self.s(&s);
                }
            }
            vk::FP => match consts::sem(v.ty) {
                Some(m) => {
                    let s = m.text(consts::fp_bits(v));
                    self.s(&s);
                }
                // ppc_fp128: two doubles, the high one last in the file and first here.
                None => {
                    let b = consts::fp_bits(v);
                    let t = crate::big::DOUBLE.text(b as u64 as u128);
                    // Decimal when six digits say it exactly.
                    if b >> 64 == 0 && !t.starts_with('f') && crate::big::QUAD.parse(&t) == Some(crate::big::DOUBLE.convert(b, crate::big::QUAD)) {
                        self.s(&t);
                    } else {
                        w!(self.out, "f0x{b:032X}");
                    }
                }
            },
            vk::NULL => self.s("null"),
            vk::ZERO if v.ty.kind == tk::VEC && v.ty.subs[0].is_ptr() => {
                self.s("splat (");
                self.ty(v.ty.subs[0]);
                self.s(" null)");
            }
            vk::ZERO | vk::TARGET_NONE => self.s("zeroinitializer"),
            vk::UNDEF => self.s("undef"),
            vk::POISON => self.s("poison"),
            vk::TOKEN_NONE => self.s("none"),
            vk::BLOCKADDR => {
                self.s("blockaddress(");
                self.operand(v.operand(0), false);
                self.s(", ");
                self.operand(v.operand(1), false);
                self.s(")");
            }
            vk::DATA_ARRAY if v.ty.subs[0].is_int() && v.ty.subs[0].n == 8 => {
                let X::Data(d) = &v.x else { return };
                self.s("c");
                quoted(&mut self.out, d);
            }
            vk::ARRAY | vk::DATA_ARRAY => {
                self.s("[");
                self.list((0..v.ty.n).filter_map(|i| consts::element(v, i)));
                self.s("]");
            }
            vk::STRUCT => {
                self.s(if v.ty.flag { "<{ " } else { "{ " });
                self.list(v.operands());
                self.s(if v.ty.flag { " }>" } else { " }" });
            }
            vk::VECTOR | vk::DATA_VECTOR => {
                if let Some(s) = consts::splat_value(v)
                    && matches!(s.kind, vk::INT | vk::FP)
                {
                    self.s("splat (");
                    self.operand(s, true);
                    self.s(")");
                    return;
                }
                self.s("<");
                self.list((0..v.ty.n).filter_map(|i| consts::element(v, i)));
                self.s(">");
            }
            vk::PTRAUTH => {
                self.s("ptrauth (");
                // Discriminators that are zero are left out.
                let n = (0..v.nops).rfind(|&i| i < 2 || !consts::is_null(v.operand(i))).map_or(0, |i| i + 1);
                self.list(v.operands().take(n as usize));
                self.s(")");
            }
            vk::EXPR => {
                self.s(op::name(v.op));
                self.flags(v);
                if let X::InRange(_, a, b) = v.x {
                    w!(self.out, " inrange({a}, {b})");
                }
                self.s(" (");
                if let Some(t) = v.elem_ty().some() {
                    self.ty(t);
                    self.s(", ");
                }
                self.list(v.operands());
                if op::is_cast(v.op) {
                    self.s(" to ");
                    self.ty(v.ty);
                }
                self.mask(v);
                self.s(")");
            }
            _ => self.s("<placeholder or erroneous Constant>"),
        }
    }
    fn mask(&mut self, v: V) {
        let X::Mask(m) = &v.x else { return };
        w!(self.out, ", <{}{} x i32> ", if v.ty.kind == tk::SVEC { "vscale x " } else { "" }, m.len());
        if m.iter().all(|&i| i == 0) {
            return self.s("zeroinitializer");
        }
        if m.iter().all(|&i| i < 0) {
            return self.s("poison");
        }
        self.s("<");
        for (i, &x) in m.iter().enumerate() {
            if i > 0 {
                self.s(", ");
            }
            if x < 0 { self.s("i32 poison") } else { w!(self.out, "i32 {x}") }
        }
        self.s(">");
    }
    fn flags(&mut self, v: V) {
        let f = v.flags;
        if f & fl::FMF == fl::FMF {
            self.s(" fast");
        } else if f & fl::FMF != 0 {
            for (i, n) in [" reassoc", " nnan", " ninf", " nsz", " arcp", " contract", " afn"].iter().enumerate() {
                if f >> i & 1 != 0 {
                    self.s(n);
                }
            }
        }
        if f & fl::INBOUNDS != 0 {
            self.s(" inbounds");
        } else if f & fl::NUSW != 0 {
            self.s(" nusw");
        }
        for (bit, n) in [
            (fl::NUW, " nuw"),
            (fl::NSW, " nsw"),
            (fl::EXACT, " exact"),
            (fl::DISJOINT, " disjoint"),
            (fl::NNEG, " nneg"),
            (fl::SAMESIGN, " samesign"),
        ] {
            if f & bit != 0 {
                self.s(n);
            }
        }
    }

    // ---- metadata ----

    /// A node by its number, anything else in full.
    fn md_ref(&mut self, m: Md) {
        if m.is_null() {
            return self.s("null");
        }
        match &m.x {
            MX::Str(s) => {
                self.s("!");
                quoted(&mut self.out, s.bytes());
            }
            MX::Val(v) => self.operand(*v, true),
            MX::Di(_) if m.is_inline() => self.md_body(m),
            _ => match self.mds.get(&m) {
                Some(n) => w!(self.out, "!{n}"),
                None => w!(self.out, "<{:p}>", m.0),
            },
        }
    }
    fn md_body(&mut self, m: Md) {
        if m.distinct && !m.temp {
            self.s("distinct ");
        } else if m.temp {
            self.s("<temporary!> ");
        }
        match &m.x {
            MX::Node(ops) => {
                self.s("!{");
                for (i, &o) in ops.iter().enumerate() {
                    if i > 0 {
                        self.s(", ");
                    }
                    self.md_ref(o);
                }
                self.s("}");
            }
            MX::Di(d) => {
                let n = crate::api::debuginfo::node_name(d.kind);
                w!(self.out, "!{n}(");
                for (i, (k, v)) in d.fields.iter().filter(|f| !f.0.starts_with('_')).enumerate() {
                    if i > 0 {
                        self.s(", ");
                    }
                    if !k.is_empty() {
                        w!(self.out, "{k}: ");
                    }
                    match v {
                        F::Md(m) => self.md_ref(*m),
                        F::Str(s) => quoted(&mut self.out, s),
                        F::UInt(n) => w!(self.out, "{n}"),
                        F::Raw(s) => self.s(s),
                    }
                }
                self.s(")");
            }
            _ => self.md_ref(m),
        }
    }
    fn attachments(&mut self, v: V, sep: &str) {
        let Some(mds) = &v.mds else { return };
        let mut l = mds.to_vec();
        l.retain(|m| m.0 != 0 || !self.short);
        l.sort_by_key(|m| m.0);
        for (k, m) in l {
            self.s(sep);
            self.s("!");
            let c = self.kinds;
            md_name(&mut self.out, &c.metas.kinds[k as usize]);
            self.s(" ");
            self.md_ref(m);
        }
    }

    // ---- instructions ----

    fn sync(&mut self, i: V) {
        if i.scope != 1 {
            let c = i.ctx();
            self.s(" syncscope(");
            quoted(&mut self.out, &c.scopes[i.scope as usize]);
            self.s(")");
        }
    }
    fn align(&mut self, i: V) {
        if i.align != 0 {
            w!(self.out, ", align {}", i.align_bytes());
        }
    }
    fn call(&mut self, i: V) {
        let c = i.call();
        if c.cc != 0 {
            match cc_name(c.cc) {
                Some(n) => w!(self.out, " {n}"),
                None => w!(self.out, " cc{}", c.cc),
            }
        }
        if !c.attrs.ret.is_empty() {
            self.s(" ");
            self.attr_set(&c.attrs.ret, false);
        }
        let callee = i.callee();
        if !callee.is_null() && callee.ty.is_ptr() && callee.ty.n != 0 {
            w!(self.out, " addrspace({})", callee.ty.n);
        }
        self.s(" ");
        let fty = c.fty.unwrap();
        self.ty(if fty.flag { fty } else { fty.ret() });
        self.s(" ");
        self.operand(callee, false);
        self.s("(");
        for k in 0..i.nargs() {
            if k > 0 {
                self.s(", ");
            }
            let a = i.operand(k);
            if a.is_null() {
                self.s("<null operand!>");
                continue;
            }
            self.ty(a.ty);
            let at = c.attrs.param(k as usize);
            if !at.is_empty() {
                self.s(" ");
                self.attr_set(at, false);
            }
            self.s(" ");
            self.operand(a, false);
        }
        if i.op == op::CALL && i.flags >> fl::TAIL_SHIFT & 3 == 2 && i.function().some().is_some_and(|f| f.glob().ty.flag) {
            self.s(if i.nargs() > 0 { ", ..." } else { "..." });
        }
        self.s(")");
        if !c.attrs.func.is_empty() {
            let n = self.group(&c.attrs.func);
            w!(self.out, " #{n}");
        }
        if !c.bundles.is_empty() {
            self.s(" [ ");
            for (k, (tag, a, b)) in c.bundles.iter().enumerate() {
                if k > 0 {
                    self.s(", ");
                }
                quoted(&mut self.out, tag);
                self.s("(");
                self.list((*a..*b).map(|n| i.operand(n)));
                self.s(")");
            }
            self.s(" ]");
        }
    }
    pub fn inst(&mut self, i: V) {
        self.s("  ");
        if !i.ty.is_void() {
            self.operand(i, false);
            self.s(" = ");
        }
        if i.op == op::CALL {
            self.s(["", "tail ", "musttail ", "notail "][(i.flags >> fl::TAIL_SHIFT & 3) as usize]);
        }
        self.s(op::name(i.op));
        if matches!(i.op, op::LOAD | op::STORE) && i.order != 0 {
            self.s(" atomic");
        }
        if i.has(fl::WEAK) {
            self.s(" weak");
        }
        if i.has(fl::VOLATILE) {
            self.s(" volatile");
        }
        self.flags(i);
        match i.op {
            op::ICMP => w!(self.out, " {}", ICMP[i.pred as usize - 32]),
            op::FCMP => w!(self.out, " {}", FCMP[i.pred as usize]),
            op::ATOMICRMW => {
                if i.has(fl::ELEMENTWISE) {
                    self.s(" elementwise");
                }
                w!(self.out, " {}", RMW[i.pred as usize]);
            }
            _ => {}
        }
        match i.op {
            op::CONDBR => {
                self.s(" ");
                self.list(i.operands());
            }
            op::SWITCH => {
                self.s(" ");
                self.operand(i.operand(0), true);
                self.s(", ");
                self.operand(i.operand(1), true);
                self.s(" [");
                if let X::Cases(c) = &i.x {
                    for (k, &v) in c.iter().enumerate() {
                        self.s("\n    ");
                        self.operand(v, true);
                        self.s(", ");
                        self.operand(i.operand(2 + k as u32), true);
                    }
                }
                self.s("\n  ]");
            }
            op::INDIRECTBR => {
                self.s(" ");
                self.operand(i.operand(0), true);
                self.s(", [");
                self.list(i.operands().skip(1));
                self.s("]");
            }
            op::PHI => {
                self.s(" ");
                self.ty(i.ty);
                self.s(" ");
                for (k, &b) in i.incoming().iter().enumerate() {
                    self.s(if k > 0 { ", [ " } else { "[ " });
                    self.operand(i.operand(k as u32), false);
                    self.s(", ");
                    self.operand(b, false);
                    self.s(" ]");
                }
            }
            op::EXTRACTVALUE | op::INSERTVALUE => {
                self.s(" ");
                self.list(i.operands());
                if let X::Idx(x) = &i.x {
                    x.iter().for_each(|n| w!(self.out, ", {n}"));
                }
            }
            op::LANDINGPAD => {
                self.s(" ");
                self.ty(i.ty);
                let cleanup = i.has(fl::CLEANUP);
                if cleanup || i.nops > 0 {
                    self.s("\n");
                }
                if cleanup {
                    self.s("          cleanup");
                }
                for (k, v) in i.operands().enumerate() {
                    if k > 0 || cleanup {
                        self.s("\n");
                    }
                    self.s(if v.ty.kind == tk::ARRAY { "          filter " } else { "          catch " });
                    self.operand(v, true);
                }
            }
            op::RET if i.nops == 0 => self.s(" void"),
            op::CALL => self.call(i),
            op::INVOKE => {
                self.call(i);
                self.s("\n          to ");
                self.operand(i.succ(0), true);
                self.s(" unwind ");
                self.operand(i.succ(1), true);
            }
            op::CALLBR => {
                self.call(i);
                self.s("\n          to ");
                self.operand(i.succ(0), true);
                self.s(" [");
                self.list((1..i.nsuccs()).map(|k| i.succ(k)));
                self.s("]");
            }
            op::CATCHSWITCH => {
                self.s(" within ");
                self.operand(i.operand(0), false);
                self.s(" [");
                let unwind = i.num != 0;
                self.list(i.operands().skip(1 + unwind as usize));
                self.s("] unwind ");
                if unwind { self.operand(i.operand(1), true) } else { self.s("to caller") }
            }
            op::CATCHPAD | op::CLEANUPPAD => {
                self.s(" within ");
                self.operand(i.operand(i.nops - 1), false);
                self.s(" [");
                self.list(i.operands().take(i.nops as usize - 1));
                self.s("]");
            }
            op::CATCHRET => {
                self.s(" from ");
                self.operand(i.operand(0), false);
                self.s(" to ");
                self.operand(i.operand(1), true);
            }
            op::CLEANUPRET => {
                self.s(" from ");
                self.operand(i.operand(0), false);
                self.s(" unwind ");
                if i.nops > 1 { self.operand(i.operand(1), true) } else { self.s("to caller") }
            }
            op::ALLOCA => {
                self.s(" ");
                if i.has(fl::INALLOCA) {
                    self.s("inalloca ");
                }
                if i.has(fl::SWIFTERROR) {
                    self.s("swifterror ");
                }
                self.ty(i.elem_ty());
                let n = i.operand(0);
                if n.is_null() || n.kind != vk::INT || n.bits() != 1 || n.ty.n != 32 {
                    self.s(", ");
                    self.operand(n, true);
                }
                self.align(i);
                if i.ty.n != 0 {
                    w!(self.out, ", addrspace({})", i.ty.n);
                }
            }
            o if op::is_cast(o) => {
                self.s(" ");
                self.operand(i.operand(0), true);
                self.s(" to ");
                self.ty(i.ty);
            }
            op::VAARG => {
                self.s(" ");
                self.operand(i.operand(0), true);
                self.s(", ");
                self.ty(i.ty);
            }
            _ if i.nops > 0 => {
                match i.op {
                    op::GEP => {
                        self.s(" ");
                        self.ty(i.elem_ty());
                        self.s(",");
                    }
                    op::LOAD => {
                        self.s(" ");
                        self.ty(i.ty);
                        self.s(",");
                    }
                    _ => {}
                }
                let first = i.operand(0);
                let all = matches!(i.op, op::SELECT | op::STORE | op::SHUFFLE | op::RET | op::CMPXCHG | op::ATOMICRMW)
                    || first.is_null()
                    || i.operands().any(|o| !o.is_null() && o.ty != first.ty);
                self.s(" ");
                if !all {
                    self.ty(first.ty);
                    self.s(" ");
                }
                for (k, o) in i.operands().enumerate() {
                    if k > 0 {
                        self.s(", ");
                    }
                    self.operand(o, all);
                }
            }
            _ => {}
        }
        match i.op {
            op::LOAD | op::STORE | op::ATOMICRMW | op::CMPXCHG | op::FENCE => {
                if i.order != 0 {
                    self.sync(i);
                    self.s(" ");
                    self.s(ORDER[i.order as usize]);
                    if i.op == op::CMPXCHG {
                        self.s(" ");
                        self.s(ORDER[i.order2 as usize]);
                    }
                }
                self.align(i);
            }
            op::SHUFFLE => self.mask(i),
            _ => {}
        }
        self.attachments(i, ", ");
    }
    pub fn block(&mut self, b: V) {
        let entry = b.parent.some().is_some_and(|f| f.glob().first == b);
        if self.short && !entry {
            w!(self.out, "\n{}:", self.locals[&b]);
        } else if !b.name.is_empty() && !self.short {
            self.s("\n");
            name(&mut self.out, b.name.bytes());
            self.s(":");
        } else if !entry {
            self.s("\n");
            match self.locals.get(&b) {
                Some(n) => w!(self.out, "{n}:"),
                None => self.s("<badref>:"),
            }
        }
        if !entry && !self.short {
            let line = self.out.iter().rposition(|&c| c == b'\n').map_or(0, |p| p + 1);
            let col = self.out.len() - line;
            // One space at least.
            (col..50.max(col + 1)).for_each(|_| self.out.push(b' '));
            self.s(";");
            let mut n = 0;
            for p in b.preds() {
                self.s(if n > 0 { ", " } else { " preds = " });
                self.operand(p, false);
                n += 1;
            }
            if n == 0 {
                self.s(" No predecessors!");
            }
        }
        self.s("\n");
        for i in b.insts() {
            for r in if self.short { &[][..] } else { i.records() } {
                self.s("    ");
                self.record(r);
                self.s("\n");
            }
            self.inst(i);
            self.s("\n");
        }
        for r in if self.short { &[][..] } else { b.records() } {
            self.s("    ");
            self.record(r);
            self.s("\n");
        }
    }

    // ---- globals ----

    /// Defined in the module, but declared in this text.
    fn elsewhere(&self, g: V) -> bool {
        self.only.as_ref().is_some_and(|(f, _)| {
            *f != g
                && match g.kind {
                    vk::FUNC => !g.glob().first.is_null(),
                    // Other functions may write a variable; a constant stays what it is.
                    vk::GLOBAL => g.nops > 0 && !g.glob().constant,
                    _ => true,
                }
        })
    }
    fn needs(&self, g: V) -> bool {
        self.only.as_ref().is_none_or(|(_, s)| s.contains(&g))
    }
    fn global_head(&mut self, g: V) {
        let x = g.glob();
        if !self.elsewhere(g) {
            self.s(LINKAGE[match x.linkage {
                2 if self.open => 5,
                3 | 4 if self.open => 6,
                8 | 9 if self.open => 0,
                n => n as usize,
            }]);
        }
        let implied = matches!(x.linkage, 8 | 9 | 15 | 16) || x.visibility != 0 && x.linkage != 12;
        if x.dso_local && !implied {
            self.s("dso_local ");
        }
        self.s(["", "hidden ", "protected "][x.visibility as usize]);
        self.s(["", "dllimport ", "dllexport "][x.dll as usize]);
    }
    fn tls_unnamed(&mut self, g: V) {
        let x = g.glob();
        self.s(
            ["", "thread_local ", "thread_local(localdynamic) ", "thread_local(initialexec) ", "thread_local(localexec) "]
                [x.tls as usize],
        );
        self.s(["", "local_unnamed_addr ", "unnamed_addr "][x.unnamed as usize]);
    }
    fn comdat(&mut self, g: V) {
        let Some(c) = g.glob().comdat.some() else { return };
        self.s(if g.kind == vk::GLOBAL { ", comdat" } else { " comdat" });
        if c.name.bytes() != g.name.bytes() {
            self.s("($");
            name(&mut self.out, c.name.bytes());
            self.s(")");
        }
    }
    pub fn global(&mut self, g: V) {
        let x = g.glob();
        self.operand(g, false);
        self.s(" = ");
        let elsewhere = self.elsewhere(g);
        if elsewhere || g.kind == vk::GLOBAL && g.nops == 0 && x.linkage == 0 {
            self.s("external ");
        }
        self.global_head(g);
        self.tls_unnamed(g);
        if elsewhere {
            if g.ty.n != 0 {
                w!(self.out, "addrspace({}) ", g.ty.n);
            }
            self.s("global ");
            // An alias can stand for a function, which no variable can hold.
            if x.ty.kind == tk::FUNC { self.s("i8") } else { self.ty(x.ty) }
            return self.align(g);
        }
        if g.kind != vk::GLOBAL {
            self.s(if g.kind == vk::ALIAS { "alias " } else { "ifunc " });
            self.ty(x.ty);
            self.s(", ");
            let t = g.operand(0);
            if t.is_null() { self.s("<<NULL ALIASEE>>") } else { self.operand(t, t.kind != vk::EXPR) }
            if !x.partition.is_empty() {
                self.s(", partition ");
                quoted(&mut self.out, x.partition.bytes());
            }
            return;
        }
        if g.ty.n != 0 {
            w!(self.out, "addrspace({}) ", g.ty.n);
        }
        if x.ext_init {
            self.s("externally_initialized ");
        }
        self.s(if x.constant { "constant " } else { "global " });
        self.ty(x.ty);
        if g.nops > 0 {
            self.s(" ");
            self.operand(g.operand(0), false);
        }
        if !x.section.is_empty() {
            self.s(", section ");
            quoted(&mut self.out, x.section.bytes());
        }
        if !x.partition.is_empty() {
            self.s(", partition ");
            quoted(&mut self.out, x.partition.bytes());
        }
        self.comdat(g);
        self.align(g);
        self.attachments(g, ", ");
        if !x.attrs.func.is_empty() {
            let n = self.group(&x.attrs.func);
            w!(self.out, " #{n}");
        }
    }
    pub fn func(&mut self, f: V) {
        let x = f.glob();
        let elsewhere = self.elsewhere(f);
        let decl = x.first.is_null() || elsewhere;
        let shown: Vec<A> = x.attrs.func.iter().copied().filter(|a| a.kind != STRING).collect();
        if !shown.is_empty() && !self.short {
            self.s("; Function Attrs: ");
            self.attr_set(&shown, false);
            self.s("\n");
        }
        if f.name.bytes().starts_with(b"llvm.") && x.intrinsic == 0 {
            self.s("; Unknown intrinsic\n");
        }
        if !elsewhere {
            self.function(f);
        }
        if decl {
            self.s("declare");
            if !elsewhere {
                self.attachments(f, " ");
            }
            self.s(" ");
        } else {
            self.s("define ");
        }
        self.global_head(f);
        if x.cc != 0 {
            match cc_name(x.cc) {
                Some(n) => w!(self.out, "{n} "),
                None => w!(self.out, "cc{} ", x.cc),
            }
        }
        if !x.attrs.ret.is_empty() {
            self.attr_set(&x.attrs.ret, false);
            self.s(" ");
        }
        self.ty(x.ty.ret());
        self.s(" ");
        self.operand(f, false);
        self.s("(");
        for (i, &a) in x.args.iter().enumerate() {
            if i > 0 {
                self.s(", ");
            }
            self.ty(a.ty);
            let at = x.attrs.param(i);
            if !at.is_empty() {
                self.s(" ");
                self.attr_set(at, false);
            }
            if !decl || self.debug {
                self.s(" ");
                self.operand(a, false);
            }
        }
        if x.ty.flag {
            self.s(if x.args.is_empty() { "..." } else { ", ..." });
        }
        self.s(")");
        self.s(["", " local_unnamed_addr", " unnamed_addr"][x.unnamed as usize]);
        if f.ty.n != 0 || x.module.layout().program_space != 0 {
            w!(self.out, " addrspace({})", f.ty.n);
        }
        if !x.attrs.func.is_empty() {
            let n = self.group(&x.attrs.func);
            w!(self.out, " #{n}");
        }
        if elsewhere {
            return self.s("\n");
        }
        if !x.section.is_empty() {
            self.s(" section ");
            quoted(&mut self.out, x.section.bytes());
        }
        if !x.partition.is_empty() {
            self.s(" partition ");
            quoted(&mut self.out, x.partition.bytes());
        }
        self.comdat(f);
        if f.align != 0 {
            w!(self.out, " align {}", f.align_bytes());
        }
        if !x.gc.is_empty() {
            self.s(" gc ");
            quoted(&mut self.out, x.gc.bytes());
        }
        for (i, what) in [(1, " prefix "), (2, " prologue "), (0, " personality ")] {
            if i < f.nops && !f.operand(i).is_null() {
                self.s(what);
                self.operand(f.operand(i), true);
            }
        }
        if decl {
            return self.s("\n");
        }
        self.attachments(f, " ");
        self.s(" {");
        for b in f.blocks() {
            self.block(b);
        }
        self.s("}\n");
    }
    fn whole(&mut self, m: M) {
        if !m.id.is_empty() && !m.id.bytes().contains(&b'\n') {
            self.s("; ModuleID = '");
            self.out.extend_from_slice(m.id.bytes());
            self.s("'\n");
        }
        if !m.source.is_empty() {
            self.s("source_filename = ");
            quoted(&mut self.out, m.source.bytes());
            self.s("\n");
        }
        for (what, v) in [("datalayout", &m.layout), ("triple", &m.triple)] {
            if !v.is_empty() {
                w!(self.out, "target {what} = \"");
                self.out.extend_from_slice(v.bytes());
                self.s("\"\n");
            }
        }
        if !m.asm.is_empty() && self.only.is_none() {
            self.s("\n");
            for (target, text) in &m.asm {
                self.s("module asm");
                if !target.is_empty() {
                    self.s("(");
                    self.out.extend_from_slice(target);
                    self.s(")");
                }
                self.s("\n");
                for l in text.strip_suffix(b"\n").unwrap_or(text).split(|&c| c == b'\n') {
                    self.s("    ");
                    quoted(&mut self.out, l);
                    self.s("\n");
                }
            }
        }
        let mut unnamed: Vec<(u32, T)> = self.types.iter().map(|(&t, &n)| (n, t)).collect();
        unnamed.sort_unstable();
        let named = std::mem::take(&mut self.named_types);
        if !unnamed.is_empty() || !named.is_empty() {
            self.s("\n");
        }
        for t in unnamed.into_iter().map(|t| t.1).chain(named) {
            self.ty(t);
            self.s(" = type ");
            self.struct_body(t);
            self.s("\n");
        }
        let mut comdats: Vec<Cd> = Vec::new();
        for g in m.funcs.iter().chain(m.globals.iter()) {
            if let Some(c) = g.glob().comdat.some()
                && !comdats.contains(&c)
            {
                comdats.push(c);
            }
        }
        for c in comdats {
            self.s("\n$");
            name(&mut self.out, c.name.bytes());
            let kind = ["any", "exactmatch", "largest", "nodeduplicate", "samesize"][c.kind as usize];
            w!(self.out, " = comdat {kind}\n");
        }
        for l in [m.globals, m.aliases, m.ifuncs] {
            if !l.first.is_null() {
                self.s("\n");
            }
            for g in l.iter().filter(|&g| self.needs(g)).collect::<Vec<_>>() {
                self.global(g);
                self.s("\n");
            }
        }
        for f in m.funcs.iter().filter(|&f| self.needs(f)).collect::<Vec<_>>() {
            self.s("\n");
            self.func(f);
        }
        if !self.group_list.is_empty() {
            self.s("\n");
            for (i, g) in std::mem::take(&mut self.group_list).iter().enumerate() {
                w!(self.out, "attributes #{i} = {{ ");
                self.attr_set(g, true);
                self.s(" }\n");
            }
        }
        if !m.named_md.is_empty() {
            self.s("\n");
        }
        for n in &m.named_md {
            if !Printer::shows(self.short, n) {
                continue;
            }
            self.s("!");
            md_name(&mut self.out, n.name.bytes());
            self.s(" = !{");
            for (i, &o) in n.ops.iter().enumerate() {
                if i > 0 {
                    self.s(", ");
                }
                self.md_ref(o);
            }
            self.s("}\n");
        }
        if !self.md_list.is_empty() {
            self.s("\n");
            for (i, m) in self.md_list.clone().into_iter().enumerate() {
                w!(self.out, "!{i} = ");
                self.md_body(m);
                self.s("\n");
            }
        }
    }
}

pub fn module(m: M, debug: bool) -> Vec<u8> {
    let mut p = Printer::for_module(m);
    p.debug = debug;
    p.whole(m);
    p.out
}

/// For our own reader. `open`: no definition may be dropped.
pub fn short(m: M, open: bool) -> Vec<u8> {
    let mut p = Printer::of(m, true);
    p.open = open;
    p.whole(m);
    p.out
}
/// For our own reader: one function, and declarations of what it uses.
pub fn short_one(f: V) -> Vec<u8> {
    let m = f.module();
    let mut p = Printer::of(m, true);
    let mut needed: Set<V> = Set::default();
    let mut work: Vec<V> = f.operands().collect();
    f.blocks().flat_map(|b| b.insts()).for_each(|i| work.extend(i.operands()));
    needed.insert(f);
    let mut seen: Set<V> = Set::default();
    while let Some(v) = work.pop() {
        if v.is_null() {
            continue;
        }
        if v.is_global() {
            if needed.insert(v) && v.kind == vk::GLOBAL && v.glob().constant {
                work.extend(v.operands());
            }
        } else if let X::Md(m) = v.x {
            if let MX::Val(v) = m.x {
                work.push(v);
            }
        } else if v.is_const() && seen.insert(v) {
            work.extend(v.operands());
        }
    }
    (p.open, p.only) = (true, Some((f, needed)));
    p.whole(m);
    p.out
}

/// LLVMPrintValueToString.
pub fn value(v: V) -> Vec<u8> {
    let m = v.module();
    let mut p = if m.is_null() { Printer::new(v.ctx()) } else { Printer::for_module(m) };
    if let Some(f) = v.function().some()
        && v.kind != vk::FUNC
    {
        p.function(f);
    } else if v.is_inst()
        && let Some(b) = v.parent.some()
    {
        // A block out of any function still gives numbers to what it holds.
        for i in b.insts().filter(|i| i.name.is_empty() && !i.ty.is_void()) {
            p.locals.insert(i, p.locals.len() as u32);
        }
    }
    match v.kind {
        vk::INST => p.inst(v),
        vk::BLOCK => p.block(v),
        vk::FUNC => p.func(v),
        vk::GLOBAL => p.global(v),
        vk::ALIAS | vk::IFUNC => {
            p.global(v);
            p.s("\n");
        }
        vk::METADATA => {
            let X::Md(m) = v.x else { return p.out };
            p.md(m);
        }
        _ => p.operand(v, true),
    }
    p.out
}

impl Printer {
    /// A node on its own: its number, then what is in it.
    fn md(&mut self, m: Md) {
        self.md_ref(m);
        if m.is_node() && !m.is_inline() {
            self.s(" = ");
            self.md_body(m);
        }
    }
}

/// LLVMPrintDbgRecordToString.
pub fn record(r: &Record) -> Vec<u8> {
    let m = r.owner.module();
    let mut p = if m.is_null() { Printer::new(r.owner.ctx()) } else { Printer::for_module(m) };
    if let Some(f) = r.owner.function().some() {
        p.function(f);
    }
    p.record(r);
    p.out
}


/// LLVMPrintTypeToString: a named struct comes with its content.
pub fn type_text(t: T) -> Vec<u8> {
    let mut p = Printer::new(t.ctx);
    p.ty(t);
    if t.kind == tk::STRUCT && t.identified {
        p.s(" = type ");
        p.struct_body(t);
    }
    p.out
}
