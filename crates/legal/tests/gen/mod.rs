//! Writes small LLVM functions: `void F_n(ptr out, ptr in)` reads operands at in, in + 256..., does one thing, stores the result.
use std::collections::BTreeSet;
use std::fmt::Write;

#[derive(Copy, Clone, PartialEq, Debug)]
pub enum E {
    I(u32),
    Half,
    Bf,
    F32,
    F64,
    F80,
    F128,
}
use E::*;

/// `n` lanes, 0 for a scalar.
#[derive(Copy, Clone, PartialEq, Debug)]
pub struct T {
    pub n: u32,
    pub e: E,
}

pub fn t(n: u32, e: E) -> T {
    T { n, e }
}

impl E {
    fn name(self) -> String {
        match self {
            I(b) => format!("i{b}"),
            Half => "half".into(),
            Bf => "bfloat".into(),
            F32 => "float".into(),
            F64 => "double".into(),
            F80 => "x86_fp80".into(),
            F128 => "fp128".into(),
        }
    }
    fn suffix(self) -> String {
        match self {
            I(b) => format!("i{b}"),
            Bf => "bf16".into(),
            _ => format!("f{}", self.bits()),
        }
    }
    fn bits(self) -> u32 {
        match self {
            I(b) => b,
            Half | Bf => 16,
            F32 => 32,
            F64 => 64,
            F80 => 80,
            F128 => 128,
        }
    }
    fn int(self) -> bool {
        matches!(self, I(_))
    }
    /// A quarter, 12345 (stands for NaN: LLVM does not keep the bits of those), zero.
    fn constants(self) -> [&'static str; 3] {
        match self {
            Half => ["0xH3400", "0xH6207", "0xH0000"],
            Bf => ["0xR3E80", "0xR4641", "0xR0000"],
            F80 => ["0xK3FFD8000000000000000", "0xK400CC0E4000000000000", "0xK00000000000000000000"],
            F128 => ["0xL00000000000000003FFD000000000000", "0xL0000000000000000400C81C800000000", "0xL00000000000000000000000000000000"],
            _ => ["0.25", "12345.0", "0.0"],
        }
    }
}
impl T {
    pub fn name(self) -> String {
        if self.n == 0 { self.e.name() } else { format!("<{} x {}>", self.n, self.e.name()) }
    }
    fn suffix(self) -> String {
        if self.n == 0 { self.e.suffix() } else { format!("v{}{}", self.n, self.e.suffix()) }
    }
    fn with(self, e: E) -> T {
        T { e, ..self }
    }
    fn splat(self, x: impl std::fmt::Display) -> String {
        if self.n == 0 { x.to_string() } else { format!("splat ({} {x})", self.e.name()) }
    }
    /// What is really in memory.
    fn container(self) -> T {
        match self.e {
            I(b @ 0..=64) => self.with(I(b.next_power_of_two().max(8))),
            I(b) => self.with(I(b.next_multiple_of(64))),
            _ => self,
        }
    }
}

pub struct Rng(pub u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_mul(0x5851_f42d_4c95_7f2d).wrapping_add(0x1405_7b7e_f767_814f);
        self.0 ^ self.0 >> 31
    }
    fn below(&mut self, n: u64) -> u64 {
        self.next() % n
    }
}

pub struct Gen {
    pub out: String,
    pub names: Vec<String>,
    pub decls: BTreeSet<String>,
    tmp: u32,
    rng: Rng,
}

const I1: T = T { n: 0, e: I(1) };
const I32: T = T { n: 0, e: I(32) };

impl Gen {
    pub fn new(seed: u64) -> Gen {
        Gen { out: String::new(), names: vec![], decls: BTreeSet::new(), tmp: 0, rng: Rng(seed) }
    }
    pub fn text(&self) -> String {
        self.out.clone() + &self.decls.iter().cloned().collect::<Vec<_>>().join("\n") + "\n"
    }
    /// One function: `f` makes its result, stored at out.
    fn case(&mut self, what: String, f: impl FnOnce(&mut Gen)) {
        writeln!(self.out, "define void @F_{}(ptr %o, ptr %i) {{", self.names.len()).unwrap();
        self.names.push(what);
        self.tmp = 0;
        f(self);
        self.out += " ret void\n}\n";
    }
    fn result(&mut self, what: String, to: T, f: impl FnOnce(&mut Gen) -> String) {
        self.case(what, |g| {
            let r = f(g);
            g.store(to, &r, 0);
        });
    }
    fn line(&mut self, text: String) {
        self.out += " ";
        self.out += &text;
        self.out.push('\n');
    }
    /// Adds an instruction; returns its name.
    fn i(&mut self, text: String) -> String {
        self.tmp += 1;
        let n = self.tmp;
        self.line(format!("%t{n} = {text}"));
        format!("%t{n}")
    }
    fn load(&mut self, t: T, at: u32) -> String {
        let p = self.i(format!("getelementptr i8, ptr %i, i64 {at}"));
        // Any double is a valid x86_fp80, any 10 bytes are not.
        let c = if t.e == F80 { t.with(F64) } else { t.container() };
        let x = self.i(format!("load {}, ptr {p}, align 1", c.name()));
        if c == t {
            return x;
        }
        let op = if t.e == F80 { "fpext" } else { "trunc" };
        self.i(format!("{op} {} {x} to {}", c.name(), t.name()))
    }
    fn store(&mut self, t: T, x: &str, at: u32) {
        let p = self.i(format!("getelementptr i8, ptr %o, i64 {at}"));
        let c = t.container();
        let mut x = x.to_string();
        if t.e.int() {
            if c != t {
                x = self.i(format!("zext {} {x} to {}", t.name(), c.name()));
            }
        } else {
            // NaNs are all the same.
            let c = self.i(format!("fcmp uno {} {x}, {x}", t.name()));
            x = self.i(format!("select {} {c}, {} {}, {} {x}", t.with(I(1)).name(), t.name(), t.splat(t.e.constants()[1]), t.name()));
            if t.n > 0 && t.e == F80 {
                for k in 0..t.n {
                    let y = self.i(format!("extractelement {} {x}, i32 {k}", t.name()));
                    let q = self.i(format!("getelementptr i8, ptr {p}, i64 {}", 16 * k));
                    self.line(format!("store x86_fp80 {y}, ptr {q}"));
                }
                return;
            }
        }
        self.line(format!("store {} {x}, ptr {p}, align 1", c.name()));
    }
    fn call(&mut self, ret: &str, name: &str, args: &[(String, String)]) -> String {
        let types: Vec<&str> = args.iter().map(|a| a.0.as_str()).collect();
        self.decls.insert(format!("declare {ret} @{name}({})", types.join(", ")));
        let a: Vec<String> = args.iter().map(|a| format!("{} {}", a.0, a.1)).collect();
        self.i(format!("call {ret} @{name}({})", a.join(", ")))
    }
    /// An intrinsic of one overloaded type.
    fn same(&mut self, t: T, name: &str, args: &[String]) -> String {
        let a: Vec<_> = args.iter().map(|a| (t.name(), a.clone())).collect();
        self.call(&t.name(), &format!("llvm.{name}.{}", t.suffix()), &a)
    }
    fn loads<const N: usize>(&mut self, t: T) -> [String; N] {
        std::array::from_fn(|k| self.load(t, 256 * k as u32))
    }

    // ---- integers ----

    pub fn ints(&mut self, t: T) {
        let ty = t.name();
        let b = t.e.bits();
        let b1 = t.with(I(1));
        for op in ["add", "sub", "mul", "and", "or", "xor"] {
            self.result(format!("{op} {ty}"), t, |g| {
                let [x, y] = g.loads(t);
                g.i(format!("{op} {ty} {x}, {y}"))
            });
        }
        if b > 1 {
            for op in ["udiv", "sdiv", "urem", "srem"] {
                self.result(format!("{op} {ty}"), t, |g| {
                    let [x, y] = g.loads(t);
                    // Neither 0 nor -1.
                    let y = g.i(format!("or {ty} {y}, {}", t.splat(1)));
                    let c = g.i(format!("icmp eq {ty} {y}, {}", t.splat(-1)));
                    let y = g.i(format!("select {} {c}, {ty} {}, {ty} {y}", b1.name(), t.splat(1)));
                    g.i(format!("{op} {ty} {x}, {y}"))
                });
                for k in 0..3 {
                    self.result(format!("{op} {ty} const {k}"), t, |g| {
                        let x = g.load(t, 0);
                        let k = g.divisors(t);
                        g.i(format!("{op} {ty} {x}, {k}"))
                    });
                }
            }
            for op in ["shl", "lshr", "ashr"] {
                self.result(format!("{op} {ty}"), t, |g| {
                    let [x, y] = g.loads(t);
                    let y = g.i(format!("urem {ty} {y}, {}", t.splat(b)));
                    g.i(format!("{op} {ty} {x}, {y}"))
                });
                for k in [1, b / 2, b - 1, self.rng.below(b as u64) as u32] {
                    self.result(format!("{op} {ty} by {k}"), t, |g| {
                        let x = g.load(t, 0);
                        g.i(format!("{op} {ty} {x}, {}", t.splat(k)))
                    });
                }
                if t.n > 0 {
                    self.result(format!("{op} {ty} by constants"), t, |g| {
                        let x = g.load(t, 0);
                        let k: Vec<String> = (0..t.n).map(|_| format!("{} {}", t.e.name(), g.rng.below(b as u64))).collect();
                        g.i(format!("{op} {ty} {x}, <{}>", k.join(", ")))
                    });
                    self.result(format!("{op} {ty} by one scalar"), t, |g| {
                        let (x, y) = (g.load(t, 0), g.load(T { n: 0, ..t }, 256));
                        let e = t.e.name();
                        let y = g.i(format!("urem {e} {y}, {b}"));
                        let y = g.i(format!("insertelement {ty} poison, {e} {y}, i64 0"));
                        let y = g.i(format!("shufflevector {ty} {y}, {ty} poison, <{} x i32> zeroinitializer", t.n));
                        g.i(format!("{op} {ty} {x}, {y}"))
                    });
                }
            }
            for op in ["fshl", "fshr"] {
                for by in ["any", "const", "rotate"] {
                    if by == "any" && b > 64 && !b.is_power_of_two() {
                        continue;
                    }
                    self.result(format!("{op} {ty} {by}"), t, |g| {
                        let [x, mut y] = g.loads(t);
                        let k = if g.rng.below(2) == 0 { b / 2 } else { g.rng.below(b as u64) as u32 };
                        let n = if by == "any" { g.load(t, 512) } else { t.splat(k) };
                        if by == "rotate" {
                            y = x.clone();
                        }
                        g.same(t, op, &[x, y, n])
                    });
                }
            }
        }
        for p in ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"] {
            for k in 0..3 {
                let to = if k == 2 { t } else { b1 };
                self.result(format!("icmp {p} {ty} {k}"), to, |g| {
                    let [x, mut y] = g.loads(t);
                    if k == 0 {
                        // Equal operands now and then.
                        let c = g.load(I1, 768);
                        y = g.i(format!("select i1 {c}, {ty} {x}, {ty} {y}"));
                    } else if k == 1 {
                        y = t.splat(0);
                    }
                    let c = g.i(format!("icmp {p} {ty} {x}, {y}"));
                    if k == 2 { g.i(format!("select {} {c}, {ty} {x}, {ty} {y}", b1.name())) } else { c }
                });
            }
        }
        {
            for f in ["smin", "smax", "umin", "umax", "sadd.sat", "uadd.sat", "ssub.sat", "usub.sat", "sshl.sat", "ushl.sat"] {
                self.result(format!("{f} {ty}"), t, |g| {
                    let [x, mut y] = g.loads(t);
                    if f.contains("shl") {
                        y = g.i(format!("urem {ty} {y}, {}", t.splat(b)));
                    }
                    g.same(t, f, &[x, y])
                });
            }
            for f in ["ctpop", "bitreverse", "bswap"] {
                if f == "bswap" && b % 16 != 0 {
                    continue;
                }
                self.result(format!("{f} {ty}"), t, |g| {
                    let x = g.load(t, 0);
                    g.same(t, f, &[x])
                });
            }
            for f in ["ctlz", "cttz", "abs"] {
                self.result(format!("{f} {ty}"), t, |g| {
                    let x = g.load(t, 0);
                    g.call(&ty, &format!("llvm.{f}.{}", t.suffix()), &[(ty.clone(), x), ("i1".into(), "false".into())])
                });
            }
            for f in ["ucmp", "scmp"] {
                let to = t.with(I(8));
                self.result(format!("{f} {ty}"), to, |g| {
                    let [x, y] = g.loads(t);
                    g.call(&to.name(), &format!("llvm.{f}.{}.{}", to.suffix(), t.suffix()), &[(ty.clone(), x), (ty.clone(), y)])
                });
            }
            for f in ["sadd", "uadd", "ssub", "usub", "smul", "umul"] {
                self.case(format!("{f}.with.overflow {ty}"), |g| {
                    let [x, y] = g.loads(t);
                    let pair = format!("{{ {ty}, {} }}", b1.name());
                    let r = g.call(&pair, &format!("llvm.{f}.with.overflow.{}", t.suffix()), &[(ty.clone(), x), (ty.clone(), y)]);
                    let v = g.i(format!("extractvalue {pair} {r}, 0"));
                    let o = g.i(format!("extractvalue {pair} {r}, 1"));
                    g.store(t, &v, 0);
                    g.store(b1, &o, 256);
                });
            }
        }
        for w in [1, 8, 13, 16, 32, 33, 64, 128, 192] {
            if w == b || t.n > 8 && w > 64 || t.n > 0 && w > 128 {
                continue;
            }
            let to = t.with(I(w));
            for op in if w < b { &["trunc"][..] } else { &["zext", "sext"] } {
                self.result(format!("{op} {ty} to {}", to.name()), to, |g| {
                    let x = g.load(t, 0);
                    g.i(format!("{op} {ty} {x} to {}", to.name()))
                });
            }
        }
        for f in [Half, Bf, F32, F64, F80, F128] {
            for op in ["sitofp", "uitofp"] {
                // LLVM rounds large ones twice on the way to bfloat.
                if b > 128 || t.n > 8 || f == Bf && b > 24 {
                    continue;
                }
                let to = t.with(f);
                self.result(format!("{op} {ty} to {}", to.name()), to, |g| {
                    let x = g.load(t, 0);
                    g.i(format!("{op} {ty} {x} to {}", to.name()))
                });
            }
        }
        // Memory exactly as this type has it.
        self.case(format!("load, store {ty}"), |g| {
            let x = g.load(t, 0);
            g.line(format!("store {ty} {x}, ptr %o, align 1"));
            let y = g.i(format!("load {ty}, ptr %o, align 1"));
            g.store(t, &y, 256);
        });
    }
    /// Constant lanes, all the same or not, neither 0 nor -1.
    fn divisors(&mut self, t: T) -> String {
        let bits = t.e.bits().min(63) as u64;
        let mut one = |g: &mut Gen| {
            let w = 1 + g.rng.below(bits - 1);
            let v = if g.rng.below(3) == 0 { 1 << g.rng.below(bits - 1) } else { (g.rng.next() >> (64 - w)).max(1) as i64 };
            if g.rng.below(4) == 0 && bits > 2 { -(v >> 1).max(2).min((1 << (bits - 1)) - 1) } else { v }
        };
        if t.n == 0 || self.rng.below(2) == 0 {
            let k = one(self);
            return t.splat(k);
        }
        let k: Vec<String> = (0..t.n).map(|_| format!("{} {}", t.e.name(), one(self))).collect();
        format!("<{}>", k.join(", "))
    }

    // ---- floats ----

    /// Quarters of small integers.
    fn tame(&mut self, t: T, at: u32) -> String {
        let w = t.with(I(16));
        let x = self.load(w, at);
        let x = self.i(format!("sitofp {} {x} to {}", w.name(), t.name()));
        self.i(format!("fmul {} {x}, {}", t.name(), t.splat(t.e.constants()[0])))
    }
    pub fn floats(&mut self, t: T) {
        let ty = t.name();
        let b1 = t.with(I(1));
        let s = T { n: 0, ..t };
        for op in ["fadd", "fsub", "fmul", "fdiv", "frem"] {
            self.result(format!("{op} {ty}"), t, |g| {
                let [x, y] = if op == "frem" { [g.tame(t, 0), g.tame(t, 256)] } else { g.loads(t) };
                g.i(format!("{op} {ty} {x}, {y}"))
            });
        }
        self.result(format!("fneg {ty}"), t, |g| {
            let x = g.load(t, 0);
            g.i(format!("fneg {ty} {x}"))
        });
        for p in ["oeq", "ogt", "oge", "olt", "ole", "one", "ord", "uno", "ueq", "ugt", "uge", "ult", "ule", "une"] {
            self.case(format!("fcmp {p} {ty}"), |g| {
                let [x, y] = g.loads(t);
                let c = g.i(format!("fcmp {p} {ty} {x}, {y}"));
                let r = g.i(format!("select {} {c}, {ty} {x}, {ty} {y}", b1.name()));
                g.store(t, &r, 0);
                g.store(b1, &c, 512);
            });
        }
        let wide = matches!(t.e, F80 | F128);
        for f in ["fabs", "floor", "ceil", "trunc", "rint", "nearbyint", "round", "roundeven", "sqrt", "sin", "exp", "log2"] {
            if wide && matches!(f, "sin" | "exp" | "log2") {
                continue;
            }
            self.result(format!("{f} {ty}"), t, |g| {
                let x = g.load(t, 0);
                g.same(t, f, &[x])
            });
        }
        for f in ["copysign", "minnum", "maxnum", "minimum", "maximum", "minimumnum", "maximumnum"] {
            self.result(format!("{f} {ty}"), t, |g| {
                // A signaling NaN may give either answer: fp128 is where random bits make some.
                let [x, y] = if t.e == F128 { [g.tame(t, 0), g.tame(t, 256)] } else { g.loads(t) };
                let r = g.same(t, f, &[x, y]);
                // Either zero is right for these two.
                if matches!(f, "minnum" | "maxnum") { g.i(format!("fadd {ty} {r}, {}", t.splat(t.e.constants()[2]))) } else { r }
            });
        }
        for f in ["fma", "fmuladd"] {
            if wide || f == "fmuladd" && !matches!(t.e, F32 | F64) {
                continue;
            }
            self.result(format!("{f} {ty}"), t, |g| {
                let a: [String; 3] = std::array::from_fn(|k| if f == "fma" { g.load(t, 256 * k as u32) } else { g.tame(t, 256 * k as u32) });
                g.same(t, f, &a)
            });
        }
        for mask in [3u32, 0x3fc, 0x204, 0x1f8, 0x207, 0x200, 0x60, 1, 2, 0x90, 0x108, 0x3c, 0x2a5] {
            self.result(format!("is.fpclass {ty} {mask:#x}"), b1, |g| {
                let x = g.load(t, 0);
                g.call(&b1.name(), &format!("llvm.is.fpclass.{}", t.suffix()), &[(ty.clone(), x), ("i32".into(), mask.to_string())])
            });
        }
        for w in [1, 8, 13, 16, 24, 32, 48, 64, 128] {
            let to = t.with(I(w));
            for s in ["s", "u"] {
                if w >= 16 {
                    self.result(format!("fpto{s}i {ty} to {}", to.name()), to, |g| {
                        let mut x = g.tame(t, 0);
                        if s == "u" {
                            x = g.same(t, "fabs", &[x]);
                        }
                        g.i(format!("fpto{s}i {ty} {x} to {}", to.name()))
                    });
                }
                if t.n > 4 && w > 64 || w == 1 && s == "s" {
                    continue;
                }
                self.result(format!("fpto{s}i.sat {ty} to {}", to.name()), to, |g| {
                    let x = g.load(t, 0);
                    g.call(&to.name(), &format!("llvm.fpto{s}i.sat.{}.{}", to.suffix(), t.suffix()), &[(ty.clone(), x)])
                });
            }
        }
        // Large numbers that fit.
        for w in [32, 64] {
            if matches!(t.e, Half | Bf | F128) || w == 32 && t.e == F80 {
                continue;
            }
            let from = t.with(I(w));
            self.result(format!("fptoui {ty} to large i{w}"), from, |g| {
                let x = g.load(from, 0);
                let x = g.i(format!("and {} {x}, {}", from.name(), from.splat(-1i64 << (w - 24))));
                let f = g.i(format!("uitofp {} {x} to {ty}", from.name()));
                g.i(format!("fptoui {ty} {f} to {}", from.name()))
            });
        }
        for e in [Half, Bf, F32, F64, F80, F128] {
            // LLVM gets vectors of bfloat wrong on the way to the long ones.
            if e.bits() == t.e.bits() || t.e == Bf && t.n > 0 && e.bits() > 64 {
                continue;
            }
            let to = t.with(e);
            let op = if e.bits() < t.e.bits() { "fptrunc" } else { "fpext" };
            self.result(format!("{op} {ty} to {}", to.name()), to, |g| {
                let x = g.load(t, 0);
                g.i(format!("{op} {ty} {x} to {}", to.name()))
            });
        }
        if t.n > 0 {
            for f in ["fmin", "fmax", "fminimum", "fmaximum"] {
                self.result(format!("reduce.{f} {ty}"), s, |g| {
                    let x = if f.len() == 4 { g.tame(t, 0) } else { g.load(t, 0) };
                    let r = g.call(&t.e.name(), &format!("llvm.vector.reduce.{f}.{}", t.suffix()), &[(ty.clone(), x)]);
                    if f.len() == 4 { g.same(s, "fabs", &[r]) } else { r }
                });
            }
            for (f, fast) in [("fadd", ""), ("fmul", ""), ("fadd", "reassoc ")] {
                // Its sums are not exact, even of small integers.
                if t.e == Bf && !fast.is_empty() {
                    continue;
                }
                self.result(format!("reduce.{f} {fast}{ty}"), s, |g| {
                    // Small integers: any order gives the same sum.
                    let e = t.e.name();
                    let x = g.load(t.with(I(8)), 0);
                    let x = g.i(format!("sitofp {} {x} to {ty}", t.with(I(8)).name()));
                    let y = g.load(s.with(I(8)), 256);
                    let y = g.i(format!("sitofp i8 {y} to {e}"));
                    g.decls.insert(format!("declare {e} @llvm.vector.reduce.{f}.{}({e}, {ty})", t.suffix()));
                    g.i(format!("call {fast}{e} @llvm.vector.reduce.{f}.{}({e} {y}, {ty} {x})", t.suffix()))
                });
            }
        }
        if !(t.e == F80 && t.n > 0) {
            self.case(format!("load, store {ty}"), |g| {
                let x = g.load(t, 0);
                g.line(format!("store {ty} {x}, ptr %o, align 1"));
                let x = g.i(format!("load {ty}, ptr %o, align 1"));
                g.store(t, &x, 256);
            });
        }
    }

    // ---- vectors ----

    pub fn vectors(&mut self, t: T) {
        let ty = t.name();
        let s = T { n: 0, ..t };
        let e = t.e.name();
        let n = t.n;
        for k in 0..n.min(9) {
            let k = if n > 9 { k * n / 9 } else { k };
            self.result(format!("extractelement {ty} {k}"), s, |g| {
                let x = g.load(t, 0);
                g.i(format!("extractelement {ty} {x}, i32 {k}"))
            });
            self.result(format!("insertelement {ty} {k}"), t, |g| {
                let (x, y) = (g.load(t, 0), g.load(s, 256));
                g.i(format!("insertelement {ty} {x}, {e} {y}, i32 {k}"))
            });
        }
        self.result(format!("extractelement {ty} variable"), s, |g| {
            let (x, k) = (g.load(t, 0), g.load(I32, 256));
            let k = g.i(format!("urem i32 {k}, {n}"));
            g.i(format!("extractelement {ty} {x}, i32 {k}"))
        });
        self.result(format!("insertelement {ty} variable"), t, |g| {
            let (x, y, k) = (g.load(t, 0), g.load(s, 256), g.load(I32, 512));
            let k = g.i(format!("urem i32 {k}, {n}"));
            g.i(format!("insertelement {ty} {x}, {e} {y}, i32 {k}"))
        });
        // Shuffles: random, then the usual ones.
        for kind in 0..14 {
            let m = match kind {
                1 | 4 | 5 => n.div_ceil(2),
                2 | 6..=9 => 2 * n,
                _ => n,
            }
            .min(64);
            let mask: Vec<Option<u32>> = (0..m)
                .map(|i| match kind {
                    0..=3 => (self.rng.below(8) != 0).then(|| self.rng.below(2 * n as u64) as u32),
                    4 => Some(2 * i % (2 * n)),
                    5 => Some((2 * i + 1) % (2 * n)),
                    6 => Some(i),
                    7 => Some(if i % 2 == 0 { i / 2 } else { n + i / 2 }),
                    8 => Some(if i < n { i } else { 0 }),
                    9 => Some((i / 2) % n),
                    10 => Some(n - 1 - i),
                    11 => Some(0),
                    12 => Some((i + 1) % (2 * n)),
                    _ => Some(if i % 2 == 0 { i } else { n + i }),
                })
                .collect();
            let to = T { n: m, ..t };
            self.result(format!("shufflevector {ty} {mask:?}"), to, |g| {
                let [x, y] = g.loads(t);
                let text: Vec<String> = mask.iter().map(|k| k.map_or("i32 poison".into(), |k| format!("i32 {k}"))).collect();
                let mut r = g.i(format!("shufflevector {ty} {x}, {ty} {y}, <{m} x i32> <{}>", text.join(", ")));
                // Undefined lanes: make them something.
                let zero = if t.e.int() { "0" } else { "zeroinitializer" };
                for (i, _) in mask.iter().enumerate().filter(|k| k.1.is_none()) {
                    r = g.i(format!("insertelement {} {r}, {e} {zero}, i32 {i}", to.name()));
                }
                r
            });
        }
        if t.e.int() {
            for f in ["add", "mul", "and", "or", "xor", "smin", "smax", "umin", "umax"] {
                self.result(format!("reduce.{f} {ty}"), s, |g| {
                    let mut x = g.load(t, 0);
                    if f == "mul" && t.e.bits() > 1 {
                        x = g.i(format!("or {ty} {x}, {}", t.splat(1)));
                    }
                    g.call(&e, &format!("llvm.vector.reduce.{f}.{}", t.suffix()), &[(ty.clone(), x)])
                });
            }
        }
        // A phi, and a select on a scalar.
        self.result(format!("phi {ty}"), t, |g| {
            let [x, y] = g.loads(t);
            let c = g.load(I1, 512);
            g.line(format!("br i1 {c}, label %a, label %b\na:"));
            let back: Vec<String> = (0..n).map(|i| format!("i32 {}", n - 1 - i)).collect();
            let z = g.i(format!("shufflevector {ty} {x}, {ty} {y}, <{n} x i32> <{}>", back.join(", ")));
            g.line("br label %b\nb:".into());
            let r = g.i(format!("phi {ty} [ {y}, %0 ], [ {z}, %a ]"));
            g.i(format!("select i1 {c}, {ty} {r}, {ty} {x}"))
        });
        if t.e == F80 || t.e.int() && !matches!(t.e.bits(), 8 | 16 | 32 | 64) {
            return;
        }
        let m = t.with(I(1));
        self.result(format!("masked.load {ty}"), t, |g| {
            let (y, k) = (g.load(t, 256), g.load(m, 512));
            g.call(&ty, &format!("llvm.masked.load.{}.p0", t.suffix()), &[("ptr align 1".into(), "%i".into()), (m.name(), k), (ty.clone(), y)])
        });
        self.case(format!("masked.store {ty}"), |g| {
            // LLVM may change the bits of a NaN that is only copied.
            let x = if t.e.int() { g.load(t, 0) } else { g.tame(t, 0) };
            let k = g.load(m, 512);
            g.decls.insert(format!("declare void @llvm.masked.store.{}.p0({ty}, ptr, {})", t.suffix(), m.name()));
            g.line(format!("call void @llvm.masked.store.{}.p0({ty} {x}, ptr align 1 %o, {} {k})", t.suffix(), m.name()));
        });
        self.result(format!("masked.gather {ty}"), t, |g| {
            let (y, k) = (g.load(t, 256), g.load(m, 512));
            let (small, wide) = (t.with(I(8)), t.with(I(64)));
            let ix = g.load(small, 768);
            let ix = g.i(format!("and {} {ix}, {}", small.name(), small.splat(15)));
            let ix = g.i(format!("zext {} {ix} to {}", small.name(), wide.name()));
            let p = g.i(format!("getelementptr {e}, ptr %i, {} {ix}", wide.name()));
            g.call(&ty, &format!("llvm.masked.gather.{}.v{n}p0", t.suffix()), &[(format!("<{n} x ptr> align 1"), p), (m.name(), k), (ty.clone(), y)])
        });
    }

    pub fn bitcasts(&mut self) {
        let of = |bits: u32| -> Vec<T> {
            let mut v = vec![t(0, I(bits))];
            for e in [I(1), I(4), I(8), I(16), I(24), I(32), I(64), I(128), Half, F32, F64, F128, F80] {
                if bits % e.bits() == 0 {
                    v.push(t(bits / e.bits(), e));
                    if bits == e.bits() && !e.int() {
                        v.push(t(0, e));
                    }
                }
            }
            v
        };
        for bits in [8, 16, 24, 32, 48, 64, 80, 96, 128, 256] {
            for a in of(bits) {
                for b in of(bits) {
                    // LLVM repeats the low byte of these.
                    if a.n == 0 && b.e == I(1) && matches!(bits, 24 | 48) {
                        continue;
                    }
                    if a == b || a.n > 64 || b.n > 64 || a.e == F80 && a.n > 0 || b.e == F80 {
                        continue;
                    }
                    self.result(format!("bitcast {} to {}", a.name(), b.name()), b, |g| {
                        let x = g.load(a, 0);
                        g.i(format!("bitcast {} {x} to {}", a.name(), b.name()))
                    });
                }
            }
        }
    }

    pub fn others(&mut self) {
        for t in [Half, F32, F64, F80, F128].into_iter().flat_map(|e| [t(0, e), t(3, e)]) {
            let ty = t.name();
            let it = t.with(I(32));
            for f in ["ldexp", "powi"] {
                self.result(format!("{f} {ty}"), t, |g| {
                    let x = g.tame(t, 0);
                    let s = if f == "powi" { I32 } else { it };
                    let k = g.load(s, 256);
                    let k = g.i(format!("ashr {} {k}, {}", s.name(), s.splat(if f == "powi" { 31 } else { 28 })));
                    g.call(&ty, &format!("llvm.{f}.{}.{}", t.suffix(), s.suffix()), &[(ty.clone(), x), (s.name(), k)])
                });
            }
            self.result(format!("powi {ty} const"), t, |g| {
                let x = g.load(t.with(I(4)), 0);
                let x = g.i(format!("sitofp {} {x} to {ty}", t.with(I(4)).name()));
                g.call(&ty, &format!("llvm.powi.{}.i32", t.suffix()), &[(ty.clone(), x), ("i32".into(), "3".into())])
            });
            self.case(format!("frexp {ty}"), |g| {
                let x = g.tame(t, 0);
                let pair = format!("{{ {ty}, {} }}", it.name());
                let r = g.call(&pair, &format!("llvm.frexp.{}.{}", t.suffix(), it.suffix()), &[(ty.clone(), x)]);
                let (a, b) = (g.i(format!("extractvalue {pair} {r}, 0")), g.i(format!("extractvalue {pair} {r}, 1")));
                g.store(t, &a, 0);
                g.store(it, &b, 256);
            });
            if t.e != F128 {
                self.case(format!("sincos {ty}"), |g| {
                    let x = g.tame(t, 0);
                    let pair = format!("{{ {ty}, {ty} }}");
                    let r = g.call(&pair, &format!("llvm.sincos.{}", t.suffix()), &[(ty.clone(), x)]);
                    let (a, b) = (g.i(format!("extractvalue {pair} {r}, 0")), g.i(format!("extractvalue {pair} {r}, 1")));
                    g.store(t, &a, 0);
                    g.store(t, &b, 256);
                });
            }
            for f in ["lrint", "llrint", "lround", "llround"] {
                if t.n == 0 {
                    self.result(format!("{f} {ty}"), T { n: 0, e: I(64) }, |g| {
                        let x = g.tame(t, 0);
                        g.call("i64", &format!("llvm.{f}.i64.{}", t.suffix()), &[(ty.clone(), x)])
                    });
                }
            }
        }
        // Aggregates that are only values.
        let shapes: [(&str, &[(&str, T)]); 3] = [
            ("{ i32, i64 }", &[("0", t(0, I(32))), ("1", t(0, I(64)))]),
            ("{ i8, { i128, <3 x float> }, [2 x half] }", &[("0", t(0, I(8))), ("1, 0", t(0, I(128))), ("1, 1", t(3, F32)), ("2, 0", t(0, Half)), ("2, 1", t(0, Half))]),
            ("{ <2 x i1>, i24, double }", &[("0", t(2, I(1))), ("1", t(0, I(24))), ("2", t(0, F64))]),
        ];
        for (a, fields) in shapes {
            self.case(format!("aggregate {a}"), |g| {
                let both: [String; 2] = std::array::from_fn(|side| {
                    let mut x = "undef".to_string();
                    for (j, (path, t)) in fields.iter().enumerate() {
                        let f = g.load(*t, side as u32 * 256 + 32 * j as u32);
                        x = g.i(format!("insertvalue {a} {x}, {} {f}, {path}", t.name()));
                    }
                    x
                });
                let c = g.load(I1, 512);
                let r = g.i(format!("select i1 {c}, {a} {}, {a} {}", both[0], both[1]));
                g.line(format!("br i1 {c}, label %a, label %b\na:\n br label %b\nb:"));
                let r = g.i(format!("phi {a} [ {}, %0 ], [ {r}, %a ]", both[0]));
                let r = g.i(format!("freeze {a} {r}"));
                for (j, (path, t)) in fields.iter().enumerate() {
                    let f = g.i(format!("extractvalue {a} {r}, {path}"));
                    g.store(*t, &f, 32 * j as u32);
                }
            });
        }
        // 16 bytes at once.
        let q = t(0, I(128));
        for op in ["xchg", "add", "sub", "and", "nand", "or", "xor", "max", "min", "umax", "umin"] {
            self.result(format!("atomicrmw {op} i128"), q, |g| {
                let [x, y] = g.loads(q);
                g.line(format!("store i128 {x}, ptr %o, align 16"));
                let r = g.i(format!("atomicrmw {op} ptr %o, i128 {y} seq_cst, align 16"));
                g.store(q, &r, 16);
                g.i("load i128, ptr %o, align 16".into())
            });
        }
        self.case("cmpxchg i128".into(), |g| {
            let [x, y] = g.loads(q);
            let c = g.load(I1, 512);
            g.line(format!("store atomic i128 {x}, ptr %o seq_cst, align 16"));
            let e = g.i(format!("select i1 {c}, i128 {x}, i128 {y}"));
            let r = g.i(format!("cmpxchg ptr %o, i128 {e}, i128 {y} seq_cst seq_cst, align 16"));
            let (a, b) = (g.i(format!("extractvalue {{ i128, i1 }} {r}, 0")), g.i(format!("extractvalue {{ i128, i1 }} {r}, 1")));
            g.store(q, &a, 16);
            g.store(I1, &b, 32);
            let l = g.i("load atomic i128, ptr %o seq_cst, align 16".into());
            g.store(q, &l, 48);
        });
    }
}

/// Functions to compile, in groups: (text, what each one does).
pub fn all() -> Vec<(String, Vec<String>)> {
    let mut groups: Vec<(String, Vec<String>)> = Vec::new();
    let mut group = |f: &mut dyn FnMut(&mut Gen)| {
        let mut g = Gen::new(groups.len() as u64 + 1);
        f(&mut g);
        groups.push((g.text(), g.names));
    };
    for list in [&[1, 3, 8][..], &[13, 16, 24], &[32, 33, 48], &[64, 65, 96], &[128], &[129, 192], &[256]] {
        group(&mut |g| list.iter().for_each(|&b| g.ints(t(0, I(b)))));
    }
    let odd = [(1, 32), (4, 3), (3, 13), (8, 24), (4, 33), (2, 128), (2, 1), (3, 1), (4, 1), (8, 1), (16, 1), (32, 1), (64, 1), (17, 1)];
    let usual = [(2, 8), (4, 8), (8, 8), (16, 8), (32, 8), (64, 8), (2, 16), (3, 16), (4, 16), (8, 16), (16, 16), (32, 16)];
    let wide = [(2, 32), (3, 32), (4, 32), (5, 32), (8, 32), (16, 32), (2, 64), (3, 64), (4, 64), (8, 64)];
    for (n, b) in usual.into_iter().chain(wide).chain(odd) {
        group(&mut |g| {
            g.ints(t(n, I(b)));
            g.vectors(t(n, I(b)));
        });
    }
    for e in [Half, Bf, F32, F64, F80, F128] {
        group(&mut |g| g.floats(t(0, e)));
    }
    let single = [2, 3, 4, 8, 16].map(|n| t(n, F32));
    let double = [2, 3, 4, 8].map(|n| t(n, F64));
    let rest = [t(2, Half), t(4, Half), t(8, Half), t(16, Half), t(4, Bf), t(2, F80), t(2, F128)];
    for x in single.into_iter().chain(double).chain(rest) {
        group(&mut |g| {
            g.floats(x);
            g.vectors(x);
        });
    }
    group(&mut |g| g.bitcasts());
    group(&mut |g| g.others());
    groups
}

/// A call and the function it calls: argument types, result, C type letters for variable arguments.
pub struct Call {
    /// `define void @F_n(ptr %o, ptr %i)` around the call, and the declaration of what it calls.
    pub caller: String,
    /// `define R @C_n(...)`: stores its arguments, returns something from memory.
    pub callee: String,
}

/// Types that need care when passed: (text, pieces that can be stored one by one).
const PASSED: [(&str, &[(&str, T)]); 34] = {
    const fn s(e: E) -> T {
        T { n: 0, e }
    }
    const fn v(n: u32, e: E) -> T {
        T { n, e }
    }
    [
        ("i32", &[("", s(I(32)))]),
        ("i64", &[("", s(I(64)))]),
        ("ptr", &[("ptr", s(I(64)))]),
        ("i8", &[("", s(I(8)))]),
        ("i1", &[("", s(I(1)))]),
        ("i24", &[("", s(I(24)))]),
        ("i33", &[("", s(I(33)))]),
        ("i128", &[("", s(I(128)))]),
        ("i128", &[("", s(I(128)))]),
        ("i96", &[("", s(I(96)))]),
        ("half", &[("", s(Half))]),
        ("bfloat", &[("", s(Bf))]),
        ("float", &[("", s(F32))]),
        ("double", &[("", s(F64))]),
        ("x86_fp80", &[("", s(F80))]),
        ("fp128", &[("", s(F128))]),
        ("<2 x float>", &[("", v(2, F32))]),
        ("<3 x float>", &[("", v(3, F32))]),
        ("<4 x i1>", &[("", v(4, I(1)))]),
        ("<2 x i1>", &[("", v(2, I(1)))]),
        ("<16 x i1>", &[("", v(16, I(1)))]),
        ("<8 x i8>", &[("", v(8, I(8)))]),
        ("<2 x i32>", &[("", v(2, I(32)))]),
        ("<4 x i32>", &[("", v(4, I(32)))]),
        ("<8 x i32>", &[("", v(8, I(32)))]),
        ("<8 x float>", &[("", v(8, F32))]),
        ("<8 x i64>", &[("", v(8, I(64)))]),
        ("<1 x i64>", &[("", v(1, I(64)))]),
        ("<4 x half>", &[("", v(4, Half))]),
        ("<2 x i128>", &[("", v(2, I(128)))]),
        ("{ i64, i32 }", &[("0", s(I(64))), ("1", s(I(32)))]),
        ("[2 x double]", &[("0", s(F64)), ("1", s(F64))]),
        ("{ i128, i8 }", &[("0", s(I(128))), ("1", s(I(8)))]),
        ("{ { float, i64 }, <2 x float> }", &[("0, 0", s(F32)), ("0, 1", s(I(64))), ("1", v(2, F32))]),
    ]
};
/// Results that do not fit in registers.
const LARGE: [(&str, &[(&str, T)]); 3] = [
    ("{ i64, i64, i64, i64 }", &[("0", T { n: 0, e: I(64) }), ("1", T { n: 0, e: I(64) }), ("2", T { n: 0, e: I(64) }), ("3", T { n: 0, e: I(64) })]),
    ("<16 x i64>", &[("", T { n: 16, e: I(64) })]),
    ("{ fp128, fp128, fp128 }", &[("0", T { n: 0, e: F128 }), ("1", T { n: 0, e: F128 }), ("2", T { n: 0, e: F128 })]),
];

type Passed = (&'static str, &'static [(&'static str, T)]);

impl Gen {
    fn read(&mut self, (ty, parts): Passed, at: u32) -> String {
        if parts[0].0.is_empty() {
            return self.load(parts[0].1, at);
        }
        if ty == "ptr" {
            let x = self.load(parts[0].1, at);
            return self.i(format!("inttoptr i64 {x} to ptr"));
        }
        let mut x = "poison".to_string();
        for (k, (path, t)) in parts.iter().enumerate() {
            let f = self.load(*t, at + 32 * k as u32);
            x = self.i(format!("insertvalue {ty} {x}, {} {f}, {path}", t.name()));
        }
        x
    }
    fn write(&mut self, (ty, parts): Passed, x: &str, at: u32) {
        if ty == "ptr" {
            let y = self.i(format!("ptrtoint ptr {x} to i64"));
            return self.store(parts[0].1, &y, at);
        }
        for (k, (path, t)) in parts.iter().enumerate() {
            let f = if path.is_empty() { x.to_string() } else { self.i(format!("extractvalue {ty} {x}, {path}")) };
            self.store(*t, &f, at + 32 * k as u32);
        }
    }
}

/// Calls with random signatures. Arguments are written from out + 256, 128 bytes each.
pub fn calls(count: usize, seed: u64) -> (Vec<Call>, Vec<String>) {
    let mut rng = Rng(seed);
    let (mut out, mut names) = (Vec::new(), Vec::new());
    for n in 0..count {
        let args: Vec<Passed> = (0..1 + rng.below(9)).map(|_| PASSED[rng.below(34) as usize]).collect();
        let ret = if rng.below(8) == 0 { LARGE[rng.below(3) as usize] } else { PASSED[rng.below(34) as usize] };
        let attr = |a: &Passed| match a.0 {
            "i1" | "i8" => format!("{} zeroext", a.0),
            "i24" => "i24 signext".into(),
            t => t.to_string(),
        };
        let types: Vec<String> = args.iter().map(attr).collect();
        names.push(format!("{} ({})", ret.0, types.join(", ")));
        let decl = format!("{} @C_{n}(ptr, ptr{})", ret.0, types.iter().map(|t| format!(", {t}")).collect::<String>());
        // The function called.
        let mut g = Gen::new(1);
        let params: String = types.iter().enumerate().map(|(k, t)| format!(", {t} %a{k}")).collect();
        g.out = format!("define {} @C_{n}(ptr %o, ptr %i{params}) {{\n", ret.0);
        for (k, a) in args.iter().enumerate() {
            g.write(*a, &format!("%a{k}"), 256 + 128 * k as u32);
        }
        let r = g.read(ret, 0);
        g.line(format!("ret {} {r}\n}}", ret.0));
        let callee = g.text();
        // The caller, through an invoke half of the time.
        let invoke = n % 2 == 1;
        let mut g = Gen::new(1);
        g.out = format!("define void @F_{n}(ptr %o, ptr %i) {}{{\n", if invoke { "personality ptr @__gxx_personality_v0 " } else { "" });
        let vals: Vec<String> = args.iter().enumerate().map(|(k, a)| g.read(*a, 128 + 128 * k as u32)).collect();
        let list: String = types.iter().zip(&vals).map(|(t, v)| format!(", {t} {v}")).collect();
        let call = format!("{} @C_{n}(ptr %o, ptr %i{list})", ret.0);
        let r = if invoke {
            let c = g.load(I1, 1900);
            g.line(format!("br i1 {c}, label %go, label %other\ngo:"));
            let r = g.i(format!("invoke {call} to label %ok unwind label %bad"));
            g.line("br label %ok\nbad:\n %l = landingpad { ptr, i32 } cleanup\n resume { ptr, i32 } %l\nok:".replace("br label %ok\n", ""));
            // Another way into the block after the call.
            let p = g.i(format!("phi {} [ {r}, %go ], [ zeroinitializer, %other ]", ret.0));
            g.write(ret, &p, 0);
            g.line("ret void\nother:\n br label %ok".into());
            String::new()
        } else {
            g.i(format!("call {call}"))
        };
        if !invoke {
            g.write(ret, &r, 0);
            g.line("ret void".into());
        }
        g.out += "}\n";
        out.push(Call { caller: format!("{}declare {decl}\n", g.text()), callee });
    }
    (out, names)
}

/// Calls of the C function `va_take(ptr out, ptr format, ...)`.
pub fn variadic(count: usize) -> (String, Vec<String>) {
    let mut g = Gen::new(5);
    let list = [('i', t(0, I(32))), ('l', t(0, I(64))), ('q', t(0, I(128))), ('d', t(0, F64)), ('v', t(4, F32)), ('x', t(0, F80)), ('q', t(0, I(128)))];
    let mut formats = String::new();
    for n in 0..count {
        let args: Vec<(char, T)> = (0..1 + g.rng.below(12)).map(|_| list[g.rng.below(7) as usize]).collect();
        let text: String = args.iter().map(|a| a.0).collect();
        formats += &format!("@fmt{n} = private constant [{} x i8] c\"{text}\\00\"\n", text.len() + 1);
        g.case(format!("va_take {text}"), |g| {
            let vals: Vec<String> = args.iter().enumerate().map(|(k, a)| format!(", {} {}", a.1.name(), g.load(a.1, 64 * k as u32))).map(|s| s).collect();
            g.line(format!("call void (ptr, ptr, ...) @va_take(ptr %o, ptr @fmt{n}{})", vals.concat()));
        });
    }
    (g.text() + &formats + "declare void @va_take(ptr, ptr, ...)\n", g.names)
}

/// A shuffle: bytes per lane, lanes of each operand, for each lane of the result where it comes from (-1: anywhere).
pub struct Shuffle {
    pub size: u32,
    pub lanes: u32,
    pub mask: Vec<i32>,
}

/// Every shape: operands and results of 16 to 512 bits, each kind of lane, usual and random masks, with undefined lanes and with the
/// second operand missing or the same as the first. `F_n(out, in)` reads its operands at in and in + 64.
pub fn shuffles(seed: u64) -> (String, Vec<String>, Vec<Shuffle>) {
    let mut g = Gen::new(seed);
    let mut list = Vec::new();
    for e in [I(8), I(16), I(32), F32, I(64), F64] {
        let b = e.bits();
        for from in [64, 96, 128, 256, 512] {
            for to in [32, 64, 96, 128, 256, 512] {
                if from % b != 0 || to % b != 0 {
                    continue;
                }
                let (n, m) = (from / b, to / b);
                for kind in 0..12 {
                    let one = matches!(kind, 1 | 3 | 5);
                    let holes = [0, 0, 4, 4, 2, 3][kind as usize % 6];
                    let all = if one { n } else { 2 * n } as u64;
                    let start = g.rng.below(all) as u32;
                    let step = [1, 2, 3, 4, n / 2, n][g.rng.below(6) as usize].max(1);
                    let mask: Vec<i32> = (0..m)
                        .map(|i| {
                            let lane = match kind {
                                0..=5 => g.rng.below(all) as u32,
                                // Runs, strides, reversals, blends, repeated pieces.
                                6 => (start + i) % all as u32,
                                7 => (start + i * step) % all as u32,
                                8 => (start + 2 * n - i % (2 * n)) % all as u32,
                                9 => i % n + if g.rng.below(2) == 0 { n } else { 0 },
                                10 => i / 2 % n + if i % 2 == 1 { n } else { 0 },
                                _ => (i % 4) * step % all as u32,
                            };
                            if holes != 0 && g.rng.below(holes) == 0 { -1 } else { lane as i32 }
                        })
                        .collect();
                    let (t, to) = (T { n, e }, T { n: m, e });
                    let ty = t.name();
                    let text: Vec<String> = mask.iter().map(|&k| if k < 0 { "i32 poison".into() } else { format!("i32 {k}") }).collect();
                    g.case(format!("{ty} {mask:?}"), |g| {
                        // As plain bytes: nothing may change them.
                        let x = g.i(format!("load {ty}, ptr %i, align 1"));
                        let y = if kind == 1 {
                            "poison".into()
                        } else if kind == 5 {
                            x.clone()
                        } else {
                            let p = g.i("getelementptr i8, ptr %i, i64 64".into());
                            g.i(format!("load {ty}, ptr {p}, align 1"))
                        };
                        let r = g.i(format!("shufflevector {ty} {x}, {ty} {y}, <{m} x i32> <{}>", text.join(", ")));
                        g.line(format!("store {} {r}, ptr %o, align 1", to.name()));
                    });
                    list.push(Shuffle { size: b / 8, lanes: n, mask });
                }
            }
        }
    }
    (g.text(), g.names, list)
}
