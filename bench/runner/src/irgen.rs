//! Random LLVM IR without undefined behaviour: shapes clang rarely writes (odd integer widths, vectors, i128, loops
//! with many phis, intrinsics). Every program prints checksums, so any wrong value shows.
use std::fmt::Write;

pub struct Rng(u64);

impl Rng {
    pub fn new(seed: u64) -> Rng {
        Rng(seed.wrapping_mul(0x9e3779b97f4a7c15) ^ 0x2545f4914f6cdd1d | 1)
    }
    pub fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0.wrapping_mul(0x9e3779b97f4a7c15)
    }
    pub fn below(&mut self, n: usize) -> usize {
        ((self.next() >> 32) as usize) % n
    }
    pub fn chance(&mut self, percent: usize) -> bool {
        self.below(100) < percent
    }
    pub fn pick<'a, T>(&mut self, v: &'a [T]) -> &'a T {
        &v[self.below(v.len())]
    }
}

#[derive(Clone, Copy, PartialEq, Debug)]
enum Ty {
    I(u32),
    F32,
    F64,
    /// Lanes, bits of the integer lanes.
    V(u32, u32),
    VF32(u32),
    VF64(u32),
}
use Ty::*;

impl Ty {
    fn name(self) -> String {
        match self {
            I(w) => format!("i{w}"),
            F32 => "float".into(),
            F64 => "double".into(),
            V(n, w) => format!("<{n} x i{w}>"),
            VF32(n) => format!("<{n} x float>"),
            VF64(n) => format!("<{n} x double>"),
        }
    }
    /// As in intrinsic names.
    fn mangled(self) -> String {
        match self {
            I(w) => format!("i{w}"),
            F32 => "f32".into(),
            F64 => "f64".into(),
            V(n, w) => format!("v{n}i{w}"),
            VF32(n) => format!("v{n}f32"),
            VF64(n) => format!("v{n}f64"),
        }
    }
    fn is_float(self) -> bool {
        matches!(self, F32 | F64 | VF32(_) | VF64(_))
    }
    fn lane(self) -> Ty {
        match self {
            V(_, w) => I(w),
            VF32(_) => F32,
            VF64(_) => F64,
            t => t,
        }
    }
    fn lanes(self) -> u32 {
        match self {
            V(n, _) | VF32(n) | VF64(n) => n,
            _ => 0,
        }
    }
    fn bits(self) -> u32 {
        match self.lane() {
            I(w) => w,
            F32 => 32,
            _ => 64,
        }
    }
    fn bools(self) -> Ty {
        if self.lanes() > 0 { V(self.lanes(), 1) } else { I(1) }
    }
}

/// An array: a variable, a slot of the current function (`%a…`), or one received by address (`%q…`), which may be the same as any other.
#[derive(Clone)]
struct Global {
    name: String,
    elem: Ty,
    len: usize,
}

impl Global {
    /// Elements whose bytes are all value bits: they can be read and written as something else.
    fn plain(&self) -> bool {
        matches!(self.elem.bits(), 8 | 16 | 32 | 64 | 128) && self.elem.lanes() != 3 && !self.elem.is_float()
    }
    fn bytes(&self) -> usize {
        self.len * (self.elem.bits() / 8 * self.elem.lanes().max(1)) as usize
    }
}

struct Sig {
    name: String,
    params: Vec<Ty>,
    /// Arrays received by address, after the others: element, and how many there are at least.
    arrays: Vec<(Ty, usize)>,
    ret: Ty,
    /// An exception can come out of it.
    throws: bool,
    /// Rough number of instructions one call runs.
    cost: u64,
}

pub struct Options {
    pub vectors: bool,
    pub floats: bool,
    pub odd: bool,
    /// C++ exceptions: an int or a long thrown, caught by type or by anything, or let through.
    pub throws: bool,
    /// Objects of some bytes, copied from variable to variable, read through pointers that come out of calls, with lives that end.
    pub objects: bool,
}

struct Gen {
    r: Rng,
    o: Options,
    out: String,
    decls: std::collections::BTreeSet<String>,
    globals: Vec<Global>,
    /// All the arrays the current function can name: the globals first.
    arrays: Vec<Global>,
    sigs: Vec<Sig>,
    /// Tables of functions that have the same type.
    tables: Vec<Vec<usize>>,
    // The current function.
    vals: Vec<(Ty, String)>,
    n: usize,
    label: String,
    depth: usize,
    loops: usize,
    budget: i32,
    /// How often the current block runs per call.
    weight: u64,
    cost: u64,
    /// The current function lets an exception out.
    leaks: bool,
    /// Variables for objects in the current function, `%z0`, `%z1`...: do they have marked lives?
    slots: Vec<bool>,
}

/// Bytes of such a variable.
const SLOT: usize = 48;

/// A whole module for this seed.
pub fn generate(seed: u64) -> String {
    let mut r = Rng::new(seed);
    let o = Options { vectors: r.chance(55), floats: r.chance(60), odd: r.chance(30), throws: r.chance(35), objects: r.chance(50) };
    let mut g = Gen { r, o, out: String::new(), decls: Default::default(), globals: Vec::new(), arrays: Vec::new(), sigs: Vec::new(), tables: Vec::new(), vals: Vec::new(), n: 0, label: String::new(), depth: 0, loops: 0, budget: 0, weight: 1, cost: 0, leaks: false, slots: Vec::new() };
    g.module()
}

impl Gen {
    fn ty(&mut self) -> Ty {
        let k = self.r.below(100);
        if self.o.vectors && k < 25 {
            return *self.r.pick(&[V(4, 32), V(2, 64), V(8, 16), V(16, 8), V(8, 32), V(4, 64), V(2, 32), V(3, 32), V(4, 16), V(8, 8), V(16, 16), V(32, 8)]);
        }
        if self.o.floats && k < 45 {
            if self.o.vectors && self.r.chance(35) {
                return *self.r.pick(&[VF32(4), VF64(2), VF32(8), VF64(4), VF32(2), VF32(3)]);
            }
            return if self.r.chance(65) { F64 } else { F32 };
        }
        self.int()
    }
    fn int(&mut self) -> Ty {
        if self.o.odd && self.r.chance(15) {
            return I(*self.r.pick(&[7, 24, 33, 48, 5, 17, 63]));
        }
        I(*self.r.pick(&[32, 32, 32, 64, 64, 64, 8, 16, 1, 128, 32, 64]))
    }
    fn scalar(&mut self) -> Ty {
        let t = self.ty();
        t.lane()
    }

    fn constant(&mut self, t: Ty) -> String {
        match t {
            I(1) => ["true", "false"][self.r.below(2)].into(),
            I(w) => {
                let x = match self.r.below(6) {
                    0 => self.r.below(4) as u64,
                    1 => u64::MAX,
                    2 => 1 << (w.min(64) - 1),
                    3 => (1u64 << (w.min(64) - 1)) - 1,
                    4 => 1 << self.r.below(w.min(64) as usize),
                    _ => self.r.next(),
                };
                if w >= 64 {
                    return format!("{}", x as i64);
                }
                // Printed as a signed number of that width.
                format!("{}", ((x << (64 - w)) as i64) >> (64 - w))
            }
            F32 | F64 => {
                let x = [0.0, -0.0, 1.0, -1.5, 0.5, 3.0, 1e6, -7.25, 1024.0][self.r.below(9)] as f64;
                format!("0x{:016X}", x.to_bits())
            }
            t => {
                if self.r.chance(25) {
                    return "zeroinitializer".into();
                }
                let l = t.lane();
                let v: Vec<String> = (0..t.lanes()).map(|_| format!("{} {}", l.name(), self.constant(l))).collect();
                format!("<{}>", v.join(", "))
            }
        }
    }

    fn line(&mut self, s: &str) {
        self.out.push_str("  ");
        self.out.push_str(s);
        self.out.push('\n');
        self.budget -= 1;
        self.cost += self.weight;
    }
    /// An instruction that gives a value nobody else sees yet.
    fn tmp(&mut self, s: &str) -> String {
        self.n += 1;
        let v = format!("%v{}", self.n);
        self.line(&format!("{v} = {s}"));
        v
    }
    fn def(&mut self, t: Ty, s: &str) -> String {
        let v = self.tmp(s);
        self.vals.push((t, v.clone()));
        v
    }
    fn call(&mut self, ret: Ty, name: &str, args: &[(Ty, &str)]) -> String {
        let t: Vec<String> = args.iter().map(|a| a.0.name()).collect();
        self.decls.insert(format!("declare {} @{name}({})", ret.name(), t.join(", ")));
        let a: Vec<String> = args.iter().map(|a| format!("{} {}", a.0.name(), a.1)).collect();
        format!("call {} @{name}({})", ret.name(), a.join(", "))
    }
    fn fresh(&mut self) -> String {
        self.n += 1;
        format!("b{}", self.n)
    }
    fn open(&mut self, l: &str) {
        let _ = writeln!(self.out, "{l}:");
        self.label = l.to_string();
    }

    /// Some value of that type: recent ones more often, a constant, or a conversion.
    fn val(&mut self, t: Ty) -> String {
        let fit: Vec<usize> = (0..self.vals.len()).filter(|&i| self.vals[i].0 == t).collect();
        if !fit.is_empty() && self.r.chance(88) {
            let k = if self.r.chance(60) { fit.len() - 1 - self.r.below(fit.len().min(4)) } else { self.r.below(fit.len()) };
            return self.vals[fit[k]].1.clone();
        }
        if fit.is_empty() && self.r.chance(75) {
            // Make one out of an integer at hand.
            let ints: Vec<(Ty, String)> = self.vals.iter().filter(|v| matches!(v.0, I(_))).cloned().collect();
            if !ints.is_empty() {
                let (from, v) = self.r.pick(&ints).clone();
                return self.convert(from, &v, t);
            }
        }
        self.constant(t)
    }

    fn convert(&mut self, from: Ty, v: &str, to: Ty) -> String {
        let I(a) = from else { return self.constant(to) };
        match to {
            I(b) if a == b => v.to_string(),
            I(b) if b < a => self.def(to, &format!("trunc i{a} {v} to i{b}")),
            I(b) => {
                let op = if self.r.chance(50) { "zext" } else { "sext" };
                self.def(to, &format!("{op} i{a} {v} to i{b}"))
            }
            F32 | F64 => {
                // Small integers convert exactly.
                let s = self.convert(from, v, I(16));
                let op = if self.r.chance(50) { "sitofp" } else { "uitofp" };
                self.def(to, &format!("{op} i16 {s} to {}", to.name()))
            }
            _ => {
                let l = to.lane();
                let s = self.convert(from, v, l);
                let a = self.tmp(&format!("insertelement {} poison, {} {s}, i32 0", to.name(), l.name()));
                let splat = self.tmp(&format!("shufflevector {0} {a}, {0} poison, <{1} x i32> zeroinitializer", to.name(), to.lanes()));
                let c = self.constant(to);
                self.def(to, &format!("{} {} {splat}, {c}", if to.is_float() { "fadd" } else { "add" }, to.name()))
            }
        }
    }

    fn splat(&mut self, t: Ty, x: u64) -> String {
        let one = |l: Ty| if let I(w) = l { if w < 64 { x & ((1 << w) - 1) } else { x } } else { x };
        if t.lanes() == 0 {
            return if t == I(1) { (x & 1 == 1).to_string() } else { one(t).to_string() };
        }
        let l = t.lane();
        let e = if l == I(1) { (x & 1 == 1).to_string() } else { one(l).to_string() };
        format!("<{}>", vec![format!("{} {e}", l.name()); t.lanes() as usize].join(", "))
    }

    /// A pointer inside a global array or a local one, in bounds, for `n` elements of `t`; the type of its elements.
    fn place(&mut self, want: Option<Ty>) -> (String, Ty) {
        let fit: Vec<usize> = (0..self.arrays.len()).filter(|&i| want.is_none_or(|t| self.arrays[i].elem == t)).collect();
        let k = if fit.is_empty() { self.r.below(self.arrays.len()) } else { *self.r.pick(&fit) };
        let Global { name, elem, len } = self.arrays[k].clone();
        if self.r.chance(25) {
            let i = self.r.below(len);
            if name.starts_with('%') {
                return (self.tmp(&format!("getelementptr inbounds {}, ptr {name}, i64 {i}", elem.name())), elem);
            }
            return (format!("getelementptr inbounds ([{len} x {0}], ptr {name}, i64 0, i64 {i})", elem.name()), elem);
        }
        let i = self.val(I(64));
        let m = self.tmp(&format!("and i64 {i}, {}", len - 1));
        (self.tmp(&format!("getelementptr inbounds {}, ptr {name}, i64 {m}", elem.name())), elem)
    }

    fn statement(&mut self) {
        let t = self.ty();
        match self.r.below(100) {
            0..=34 => self.arith(t),
            43..=44 | 71..=72 if self.slots.len() >= 3 => self.relay(),
            35..=44 => self.compare(t),
            45..=48 if self.pun() => {}
            45..=54 => {
                let (p, e) = self.place(Some(t));
                self.def(e, &format!("load {}, ptr {p}", e.name()));
            }
            55..=63 => {
                let (p, e) = self.place(Some(t));
                let v = self.val(e);
                self.line(&format!("store {} {v}, ptr {p}", e.name()));
            }
            64..=72 => self.intrinsic(t),
            73..=78 => self.vector(),
            79..=80 if self.slots.len() >= 3 && self.r.chance(70) => self.relay(),
            79..=80 => self.block_copy(),
            81..=82 if self.o.throws => self.throw_sometimes(),
            83..=86 if self.o.throws => self.call_other(),
            81..=86 => self.convert_some(),
            87..=89 => self.call_other(),
            90..=95 if self.depth < 4 => self.branch(),
            96..=97 if self.depth < 4 => self.switch(),
            98 if self.depth < 4 && self.loops < 3 => self.sweep(),
            _ if self.depth < 4 && self.loops < 3 => self.repeat(),
            _ => self.arith(t),
        }
    }

    /// Reads or writes some bytes of an array as another type, anywhere in it.
    fn pun(&mut self) -> bool {
        let fit: Vec<usize> = (0..self.arrays.len()).filter(|&i| self.arrays[i].plain()).collect();
        if fit.is_empty() {
            return false;
        }
        let a = self.arrays[*self.r.pick(&fit)].clone();
        let u = if self.o.vectors { *self.r.pick(&[I(8), I(16), I(32), I(64), V(4, 32), V(2, 64), V(16, 8), V(8, 16), V(8, 32), I(128)]) } else { *self.r.pick(&[I(8), I(16), I(32), I(64), I(128)]) };
        let size = (u.bits() / 8 * u.lanes().max(1)) as usize;
        if size > a.bytes() {
            return false;
        }
        // Any byte, the last one that fits included.
        let last = a.bytes() - size;
        let at = if last == 0 || self.r.chance(40) {
            self.r.below(last + 1).to_string()
        } else {
            let i = self.val(I(64));
            let mask = (1usize << (usize::BITS - 1 - (last + 1).leading_zeros())) - 1;
            self.tmp(&format!("and i64 {i}, {mask}"))
        };
        let p = self.tmp(&format!("getelementptr inbounds i8, ptr {}, i64 {at}", a.name));
        if self.r.chance(50) {
            self.def(u, &format!("load {}, ptr {p}, align 1", u.name()));
        } else {
            let v = self.val(u);
            let v = self.sure(u, &v);
            self.line(&format!("store {} {v}, ptr {p}, align 1", u.name()));
        }
        true
    }

    /// Bytes `0..n`, cut in pieces: type and place of each.
    fn pieces(&mut self, n: usize) -> Vec<(Ty, usize)> {
        let mut out = Vec::new();
        let mut at = 0;
        while at < n {
            let fit: Vec<Ty> = [I(64), I(64), I(32), I(32), F64, F32, V(4, 32), V(2, 64), I(16), I(8)]
                .into_iter()
                .filter(|t| (t.bits() * t.lanes().max(1) / 8) as usize <= n - at && (self.o.vectors || t.lanes() == 0) && (self.o.floats || !t.is_float()))
                .collect();
            let t = *self.r.pick(&fit);
            out.push((t, at));
            at += (t.bits() * t.lanes().max(1) / 8) as usize;
        }
        out
    }
    fn inside(&mut self, p: &str, at: usize) -> String {
        if at == 0 { p.to_string() } else { self.tmp(&format!("getelementptr inbounds i8, ptr {p}, i64 {at}")) }
    }
    fn fill(&mut self, p: &str, n: usize) {
        for (t, at) in self.pieces(n) {
            let (v, q) = (self.val(t), self.inside(p, at));
            let v = self.sure(t, &v);
            self.line(&format!("store {} {v}, ptr {q}, align 1", t.name()));
        }
    }
    fn copy(&mut self, to: &str, from: &str, n: usize) {
        if self.r.chance(70) {
            let f = if self.r.chance(80) { "memcpy" } else { "memmove" };
            self.decls.insert(format!("declare void @llvm.{f}.p0.p0.i64(ptr, ptr, i64, i1)"));
            self.line(&format!("call void @llvm.{f}.p0.p0.i64(ptr {to}, ptr {from}, i64 {n}, i1 false)"));
            return;
        }
        // Integers only: a float may lose bits on the way.
        for (t, at) in self.pieces(n) {
            let t = if t.is_float() { I(t.bits()) } else { t };
            let (q, r) = (self.inside(from, at), self.inside(to, at));
            let v = self.tmp(&format!("load {}, ptr {q}, align 1", t.name()));
            let v = self.sure(t, &v);
            self.line(&format!("store {} {v}, ptr {r}, align 1", t.name()));
        }
    }
    fn life(&mut self, k: usize, what: &str) {
        if self.slots[k] {
            self.decls.insert(format!("declare void @llvm.lifetime.{what}.p0(ptr)"));
            self.line(&format!("call void @llvm.lifetime.{what}.p0(ptr %z{k})"));
        }
    }
    /// `p`, as something that nobody can tell where it leads, or could once a call is in line.
    fn hide(&mut self, p: &str) -> String {
        match self.r.below(5) {
            0 => p.to_string(),
            1 => {
                self.line(&format!("store ptr {p}, ptr %y"));
                self.tmp("load ptr, ptr %y")
            }
            2 => {
                self.line(&format!("store ptr {p}, ptr @hold"));
                self.tmp("load ptr, ptr @hold")
            }
            k => self.tmp(&format!("call ptr @relay{}(ptr {p})", k - 3)),
        }
    }
    /// `T x = f(y); T z = x;`: an object goes from variable to variable, some of which die on the way.
    fn relay(&mut self) {
        let mut order: Vec<usize> = (0..self.slots.len()).collect();
        for i in (1..order.len()).rev() {
            let j = self.r.below(i + 1);
            order.swap(i, j);
        }
        let n = *self.r.pick(&[4, 8, 12, 16, 16, 20, 24, 24, 32, 40, 48]);
        let mut alive: Vec<usize> = Vec::new();
        let mut at = order[0];
        self.life(at, "start");
        alive.push(at);
        self.fill(&format!("%z{at}"), n);
        for &next in &order[1..] {
            let from = format!("%z{at}");
            let mut p = self.hide(&from);
            if self.r.chance(20) && alive.len() > 1 {
                // One of two.
                let other = format!("%z{}", alive[alive.len() - 2]);
                let c = self.val(I(64));
                let c = self.tmp(&format!("trunc i64 {c} to i1"));
                p = self.tmp(&format!("call ptr @relay2(ptr {p}, ptr {other}, i1 {c})"));
            }
            self.life(next, "start");
            alive.push(next);
            let to = format!("%z{next}");
            let to = if self.r.chance(25) { self.hide(&to) } else { to };
            self.copy(&to, &p, n);
            // The first one changes, or dies.
            if self.r.chance(35) {
                let q = if self.r.chance(50) { p } else { from };
                let cut = self.pieces(n);
                let (t, off) = *self.r.pick(&cut);
                let (v, q) = (self.val(t), self.inside(&q, off));
                let v = self.sure(t, &v);
                self.line(&format!("store {} {v}, ptr {q}, align 1", t.name()));
            }
            if self.r.chance(60) {
                self.life(at, "end");
                alive.retain(|&k| k != at);
            }
            if self.r.chance(15) {
                // Not with the same variables.
                let slots = std::mem::take(&mut self.slots);
                self.body(3);
                self.slots = slots;
            }
            at = next;
        }
        for _ in 0..1 + self.r.below(3) {
            let k = *self.r.pick(&alive);
            let t = *self.r.pick(&[I(8), I(16), I(32), I(32)]);
            let t = if n >= 8 && self.r.chance(50) { I(64) } else { t };
            let off = self.r.below(n - (t.bits() / 8) as usize + 1);
            let q = self.inside(&format!("%z{k}"), off);
            let q = if self.r.chance(20) { self.hide(&q) } else { q };
            self.def(t, &format!("load {}, ptr {q}, align 1", t.name()));
        }
        for k in alive {
            self.life(k, "end");
        }
    }

    /// An array to give to a function that wants `len` elements of `elem`: all of one, or a part.
    fn lend(&mut self, elem: Ty, len: usize, arrays: &[Global]) -> String {
        let fit: Vec<&Global> = arrays.iter().filter(|g| g.elem == elem && g.len >= len).collect();
        let g = (*self.r.pick(&fit)).clone();
        if g.len < 2 * len || self.r.chance(40) {
            return g.name;
        }
        let i = self.val(I(64));
        let m = self.tmp(&format!("and i64 {i}, {}", g.len / len - 1));
        let m = self.tmp(&format!("mul i64 {m}, {len}"));
        self.tmp(&format!("getelementptr inbounds {}, ptr {}, i64 {m}", elem.name(), g.name))
    }

    /// A pointer that walks through an array.
    fn sweep(&mut self) {
        let a = self.r.pick(&self.arrays.iter().cloned().collect::<Vec<_>>()).clone();
        let e = a.elem;
        let len = a.len as u64;
        if self.weight * len > 4000 {
            return;
        }
        let (head, end, from) = (self.fresh(), self.fresh(), self.label.clone());
        let back = self.r.chance(25);
        let (first, step) = if back { (len as i64, -1) } else { (0, 1) };
        let start = self.tmp(&format!("getelementptr inbounds {}, ptr {}, i64 {first}", e.name(), a.name));
        let stop = self.tmp(&format!("getelementptr inbounds {}, ptr {}, i64 {}", e.name(), a.name, len as i64 - first));
        let sum = self.val(e);
        self.line(&format!("br label %{head}"));
        let outer = std::mem::take(&mut self.out);
        let (weight, budget, base) = (self.weight, self.budget, self.vals.len());
        self.label = head.clone();
        self.n += 1;
        let (p, s) = (format!("%w{}", self.n), format!("%s{}", self.n));
        self.vals.push((e, s.clone()));
        self.weight *= len;
        self.loops += 1;
        let next = self.tmp(&format!("getelementptr inbounds {}, ptr {p}, i64 {step}", e.name()));
        let at = if back { next.clone() } else { p.clone() };
        self.def(e, &format!("load {}, ptr {at}", e.name()));
        self.body(5);
        if self.r.chance(50) {
            let v = self.val(e);
            self.line(&format!("store {} {v}, ptr {at}", e.name()));
        }
        let v = self.val(e);
        let c = self.tmp(&format!("icmp ne ptr {next}, {stop}"));
        let latch = self.label.clone();
        self.line(&format!("br i1 {c}, label %{head}, label %{end}"));
        self.loops -= 1;
        self.weight = weight;
        self.budget = self.budget.max(budget - 40);
        let inner = std::mem::replace(&mut self.out, outer);
        self.open(&head);
        let _ = writeln!(self.out, "  {p} = phi ptr [ {start}, %{from} ], [ {next}, %{latch} ]");
        let _ = writeln!(self.out, "  {s} = phi {} [ {sum}, %{from} ], [ {v}, %{latch} ]", e.name());
        self.out.push_str(&inner);
        let done = (latch, self.vals.clone());
        self.vals.truncate(base);
        self.open(&end);
        self.join(&[done], base);
    }

    fn arith(&mut self, t: Ty) {
        let (n, a, b) = (t.name(), self.val(t), self.val(t));
        if t.is_float() {
            let op = *self.r.pick(&["fadd", "fsub", "fmul", "fadd", "fmul", "fdiv", "fneg"]);
            if op == "fneg" {
                self.def(t, &format!("fneg {n} {a}"));
            } else {
                self.def(t, &format!("{op} {n} {a}, {b}"));
            }
            return;
        }
        let w = t.bits();
        match self.r.below(14) {
            0..=2 => drop(self.def(t, &format!("add {n} {a}, {b}"))),
            3 | 4 => drop(self.def(t, &format!("sub {n} {a}, {b}"))),
            5 | 6 => drop(self.def(t, &format!("mul {n} {a}, {b}"))),
            7 => drop(self.def(t, &format!("and {n} {a}, {b}"))),
            8 => drop(self.def(t, &format!("or {n} {a}, {b}"))),
            9 => drop(self.def(t, &format!("xor {n} {a}, {b}"))),
            10 | 11 => {
                // The amount is below the width: masked by the largest power of two that fits.
                let m = self.splat(t, (1u64 << (31 - w.leading_zeros())) - 1);
                let s = self.tmp(&format!("and {n} {b}, {m}"));
                let op = *self.r.pick(&["shl", "lshr", "ashr"]);
                self.def(t, &format!("{op} {n} {a}, {s}"));
            }
            12 if w > 1 => {
                // Not zero; and for signed ones, the dividend is not negative, so nothing overflows.
                let one = self.splat(t, 1);
                let d = if self.r.chance(40) { self.nonzero(t) } else { self.tmp(&format!("or {n} {b}, {one}")) };
                if self.r.chance(50) {
                    let op = *self.r.pick(&["udiv", "urem"]);
                    self.def(t, &format!("{op} {n} {a}, {d}"));
                } else {
                    let a = self.tmp(&format!("lshr {n} {a}, {one}"));
                    let op = *self.r.pick(&["sdiv", "srem"]);
                    self.def(t, &format!("{op} {n} {a}, {d}"));
                }
            }
            _ if w > 3 => {
                // Flags that are true: both operands use two bits less.
                let two = self.splat(t, 2);
                let (a, b) = (self.tmp(&format!("lshr {n} {a}, {two}")), self.tmp(&format!("lshr {n} {b}, {two}")));
                let f = *self.r.pick(&["nsw", "nuw nsw", "nuw"]);
                self.def(t, &format!("add {f} {n} {a}, {b}"));
                self.def(t, &format!("sub nsw {n} {a}, {b}"));
            }
            _ => drop(self.def(t, &format!("xor {n} {a}, {b}"))),
        }
    }

    fn nonzero(&mut self, t: Ty) -> String {
        let w = t.bits();
        let mut one = || loop {
            let x = match self.r.below(4) {
                0 => 1u64 << self.r.below((w.min(64) - 1) as usize),
                1 => 1 + self.r.below(20) as u64,
                2 => 10u64.pow(self.r.below(6) as u32),
                _ => self.r.next() >> 5,
            };
            let x = if w < 64 { x & ((1 << (w - 1)) - 1) } else { x };
            if x != 0 {
                return x;
            }
        };
        if t.lanes() == 0 {
            return one().to_string();
        }
        let v: Vec<String> = (0..t.lanes()).map(|_| format!("i{w} {}", one())).collect();
        format!("<{}>", v.join(", "))
    }

    fn compare(&mut self, t: Ty) {
        let (a, b, c) = (self.val(t), self.val(t), t.bools());
        let v = if t.is_float() {
            let p = *self.r.pick(&["oeq", "ogt", "oge", "olt", "ole", "one", "ord", "ueq", "ugt", "uge", "ult", "ule", "une", "uno"]);
            self.def(c, &format!("fcmp {p} {} {a}, {b}", t.name()))
        } else {
            let p = *self.r.pick(&["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"]);
            self.def(c, &format!("icmp {p} {} {a}, {b}", t.name()))
        };
        if self.r.chance(60) {
            let u = if self.r.chance(60) { t } else if t.lanes() == 0 { self.ty() } else { t };
            let (x, y) = (self.val(u), self.val(u));
            self.def(u, &format!("select {} {v}, {} {x}, {} {y}", c.name(), u.name(), u.name()));
        }
    }

    fn intrinsic(&mut self, t: Ty) {
        let (m, a, b) = (t.mangled(), self.val(t), self.val(t));
        if t.is_float() {
            let s = match self.r.below(7) {
                0 => {
                    let abs = self.call(t, &format!("llvm.fabs.{m}"), &[(t, &a)]);
                    let abs = self.tmp(&abs);
                    self.call(t, &format!("llvm.sqrt.{m}"), &[(t, &abs)])
                }
                1 => self.call(t, &format!("llvm.fabs.{m}"), &[(t, &a)]),
                2 => {
                    // The sign of a NaN is not specified: never copy it.
                    let (n, c) = (t.name(), t.bools().name());
                    let nan = self.tmp(&format!("fcmp uno {n} {b}, {b}"));
                    let z = self.constant(t);
                    let b = self.tmp(&format!("select {c} {nan}, {n} {z}, {n} {b}"));
                    self.call(t, &format!("llvm.copysign.{m}"), &[(t, &a), (t, &b)])
                }
                3 => {
                    let c = self.val(t);
                    self.call(t, &format!("llvm.fma.{m}"), &[(t, &a), (t, &b), (t, &c)])
                }
                _ => {
                    let f = *self.r.pick(&["floor", "ceil", "trunc", "rint", "round", "roundeven"]);
                    self.call(t, &format!("llvm.{f}.{m}"), &[(t, &a)])
                }
            };
            self.def(t, &s);
            return;
        }
        let w = t.bits();
        let s = match self.r.below(9) {
            0 => self.call(t, &format!("llvm.ctpop.{m}"), &[(t, &a)]),
            1 => {
                let f = *self.r.pick(&["ctlz", "cttz"]);
                self.call(t, &format!("llvm.{f}.{m}"), &[(t, &a), (I(1), "false")])
            }
            2 if w % 16 == 0 => self.call(t, &format!("llvm.bswap.{m}"), &[(t, &a)]),
            3 => {
                let c = self.val(t);
                let f = *self.r.pick(&["fshl", "fshr"]);
                // A rotation half of the time.
                let b = if self.r.chance(50) { a.clone() } else { b };
                self.call(t, &format!("llvm.{f}.{m}"), &[(t, &a), (t, &b), (t, &c)])
            }
            4 => self.call(t, &format!("llvm.abs.{m}"), &[(t, &a), (I(1), "false")]),
            5 => {
                let f = *self.r.pick(&["uadd", "sadd", "usub", "ssub"]);
                self.call(t, &format!("llvm.{f}.sat.{m}"), &[(t, &a), (t, &b)])
            }
            6 if t.lanes() == 0 => {
                let f = *self.r.pick(&["uadd", "sadd", "usub", "ssub", "umul", "smul"]);
                let name = format!("llvm.{f}.with.overflow.{m}");
                let n = t.name();
                self.decls.insert(format!("declare {{ {n}, i1 }} @{name}({n}, {n})"));
                let p = self.tmp(&format!("call {{ {n}, i1 }} @{name}({n} {a}, {n} {b})"));
                self.def(t, &format!("extractvalue {{ {n}, i1 }} {p}, 0"));
                self.def(I(1), &format!("extractvalue {{ {n}, i1 }} {p}, 1"));
                return;
            }
            7 if w % 8 == 0 => self.call(t, &format!("llvm.bitreverse.{m}"), &[(t, &a)]),
            _ => {
                let f = *self.r.pick(&["smin", "smax", "umin", "umax"]);
                self.call(t, &format!("llvm.{f}.{m}"), &[(t, &a), (t, &b)])
            }
        };
        self.def(t, &s);
    }

    fn vector(&mut self) {
        if !self.o.vectors {
            let t = self.int();
            return self.arith(t);
        }
        let t = loop {
            let t = self.ty();
            if t.lanes() > 0 {
                break t;
            }
        };
        let (n, l, k) = (t.name(), t.lane(), t.lanes());
        let a = self.val(t);
        match self.r.below(5) {
            0 => {
                let e = self.val(l);
                let i = self.index(k);
                self.def(t, &format!("insertelement {n} {a}, {} {e}, i32 {i}", l.name()));
            }
            1 => {
                let i = self.index(k);
                self.def(l, &format!("extractelement {n} {a}, i32 {i}"));
            }
            2 | 3 => {
                let b = self.val(t);
                let m: Vec<String> = match self.r.below(5) {
                    0 => (0..k).map(|i| k - 1 - i).map(|i| format!("i32 {i}")).collect(),
                    1 => (0..k).map(|i| i / 2 + (i % 2) * k).map(|i| format!("i32 {i}")).collect(),
                    2 => (0..k).map(|i| i + if i % 2 == 0 { 0 } else { k }).map(|i| format!("i32 {i}")).collect(),
                    _ => (0..k).map(|_| format!("i32 {}", self.r.below(2 * k as usize))).collect(),
                };
                self.def(t, &format!("shufflevector {n} {a}, {n} {b}, <{k} x i32> <{}>", m.join(", ")));
            }
            _ if !t.is_float() => {
                let f = *self.r.pick(&["add", "xor", "or", "and", "smax", "umin", "umax", "smin", "mul"]);
                let s = self.call(l, &format!("llvm.vector.reduce.{f}.{}", t.mangled()), &[(t, &a)]);
                self.def(l, &s);
            }
            _ => {
                // Element by element: the order of the additions is part of the result.
                let z = self.constant(l);
                let s = self.call(l, &format!("llvm.vector.reduce.fadd.{}", t.mangled()), &[(l, &z), (t, &a)]);
                self.def(l, &s);
            }
        }
    }

    fn index(&mut self, k: u32) -> String {
        if self.r.chance(60) || !k.is_power_of_two() {
            return self.r.below(k as usize).to_string();
        }
        let i = self.val(I(32));
        self.tmp(&format!("and i32 {i}, {}", k - 1))
    }

    fn convert_some(&mut self) {
        let t = self.ty();
        let v = self.val(t);
        let n = t.name();
        match t {
            I(_) => {
                let u = self.scalar();
                self.convert(t, &v, u);
            }
            F64 if self.r.chance(30) => drop(self.def(F32, &format!("fptrunc double {v} to float"))),
            F32 if self.r.chance(30) => drop(self.def(F64, &format!("fpext float {v} to double"))),
            F32 | F64 => {
                let I(w) = *self.r.pick(&[I(32), I(64), I(16), I(8)]) else { return };
                let f = *self.r.pick(&["fptosi", "fptoui"]);
                let name = format!("llvm.{f}.sat.i{w}.{}", t.mangled());
                let s = self.call(I(w), &name, &[(t, &v)]);
                self.def(I(w), &s);
            }
            V(k, w) => {
                // Same number of lanes, other width; or the same bits seen otherwise.
                let u = *self.r.pick(&[8, 16, 32, 64]);
                if u > w {
                    let op = *self.r.pick(&["zext", "sext"]);
                    self.def(V(k, u), &format!("{op} {n} {v} to <{k} x i{u}>"));
                } else if u < w {
                    self.def(V(k, u), &format!("trunc {n} {v} to <{k} x i{u}>"));
                } else if k * w == 128 && w != 1 {
                    self.def(I(128), &format!("bitcast {n} {v} to i128"));
                }
            }
            VF32(k) if self.r.chance(50) => drop(self.def(VF64(k), &format!("fpext {n} {v} to <{k} x double>"))),
            VF32(k) | VF64(k) => {
                let s = self.call(V(k, 32), &format!("llvm.fptosi.sat.v{k}i32.{}", t.mangled()), &[(t, &v)]);
                let s = self.def(V(k, 32), &s);
                self.def(t, &format!("sitofp <{k} x i32> {s} to {n}"));
            }
        }
    }

    fn block_copy(&mut self) {
        // Only between arrays whose bytes are all value bits.
        let (a, b) = (self.r.pick(&self.arrays.clone()).clone(), self.r.pick(&self.arrays.clone()).clone());
        if !a.plain() || !b.plain() {
            return;
        }
        let n = a.bytes().min(b.bytes());
        let n = if self.r.chance(50) { n } else { 1 + self.r.below(n) };
        let (x, y) = (&a.name, &b.name);
        if x == y || self.r.chance(30) {
            self.decls.insert("declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)".into());
            let v = self.val(I(8));
            self.line(&format!("call void @llvm.memset.p0.i64(ptr {x}, i8 {v}, i64 {n}, i1 false)"));
        } else {
            // What was received by address may be the other one.
            let f = if x.starts_with("%q") || y.starts_with("%q") || self.r.chance(20) { "memmove" } else { "memcpy" };
            self.decls.insert(format!("declare void @llvm.{f}.p0.p0.i64(ptr, ptr, i64, i1)"));
            self.line(&format!("call void @llvm.{f}.p0.p0.i64(ptr {x}, ptr {y}, i64 {n}, i1 false)"));
        }
    }

    fn call_other(&mut self) {
        let fit: Vec<usize> = (0..self.sigs.len()).filter(|&i| self.sigs[i].cost * self.weight < 60_000).collect();
        if fit.is_empty() {
            return;
        }
        let k = *self.r.pick(&fit);
        // Through a table, when others have the same type.
        let like: Vec<usize> = fit.iter().copied().filter(|&i| (&self.sigs[i].params, &self.sigs[i].arrays, self.sigs[i].ret) == (&self.sigs[k].params, &self.sigs[k].arrays, self.sigs[k].ret)).collect();
        let (cost, target) = if like.len() > 1 && self.r.chance(70) {
            let n = like.len().next_power_of_two();
            let funcs: Vec<usize> = (0..n).map(|i| like[i % like.len()]).collect();
            let cost = funcs.iter().map(|&i| self.sigs[i].cost).max().unwrap();
            let t = self.tables.len();
            self.tables.push(funcs);
            let i = self.val(I(64));
            let i = self.tmp(&format!("and i64 {i}, {}", n - 1));
            let p = self.tmp(&format!("getelementptr inbounds ptr, ptr @t{t}, i64 {i}"));
            (cost, self.tmp(&format!("load ptr, ptr {p}")))
        } else {
            (self.sigs[k].cost, format!("@{}", self.sigs[k].name))
        };
        let arrays = self.arrays.clone();
        let (args, ret) = (self.arguments(k, &arrays), self.sigs[k].ret);
        self.cost += cost * self.weight;
        if !like.iter().any(|&i| self.sigs[i].throws) && !self.sigs[k].throws {
            self.def(ret, &format!("call {} {target}({args})", ret.name()));
        } else if self.r.chance(35) {
            self.leaks = true;
            self.def(ret, &format!("call {} {target}({args})", ret.name()));
        } else {
            let all = self.r.chance(50);
            self.try_call(ret, &format!("{} {target}({args})", ret.name()), all);
        }
    }

    /// `if (c) throw x;`
    fn throw_sometimes(&mut self) {
        let (a, b) = (self.val(I(32)), self.r.below(16));
        let a = self.tmp(&format!("and i32 {a}, 15"));
        let c = self.tmp(&format!("icmp eq i32 {a}, {b}"));
        let (yes, on) = (self.fresh(), self.fresh());
        self.line(&format!("br i1 {c}, label %{yes}, label %{on}"));
        let base = self.vals.len();
        self.open(&yes);
        let (t, info) = if self.r.chance(60) { (I(32), "@_ZTIi") } else { (I(64), "@_ZTIl") };
        let x = self.val(t);
        self.decls.insert("declare ptr @__cxa_allocate_exception(i64)".into());
        self.decls.insert("declare void @__cxa_throw(ptr, ptr, ptr)".into());
        let e = self.tmp("call ptr @__cxa_allocate_exception(i64 8)");
        self.line(&format!("store {} {x}, ptr {e}", t.name()));
        self.line(&format!("call void @__cxa_throw(ptr {e}, ptr {info}, ptr null)"));
        self.line("unreachable");
        self.vals.truncate(base);
        self.leaks = true;
        self.open(&on);
    }

    /// A call whose exceptions are caught here: one type, both, or anything (`all`); the others go on up. Gives its value, or one made of what was thrown.
    fn try_call(&mut self, ret: Ty, call: &str, all: bool) -> String {
        for d in ["declare ptr @__cxa_begin_catch(ptr)", "declare void @__cxa_end_catch()", "declare i32 @llvm.eh.typeid.for.p0(ptr)"] {
            self.decls.insert(d.into());
        }
        let (ok, pad, end) = (self.fresh(), self.fresh(), self.fresh());
        let base = self.vals.len();
        let v = self.tmp(&format!("invoke {call} to label %{ok} unwind label %{pad}"));
        self.open(&ok);
        self.vals.push((ret, v));
        self.body(2);
        self.line(&format!("br label %{end}"));
        let mut paths = vec![(self.label.clone(), self.vals.clone())];
        self.vals.truncate(base);
        self.open(&pad);
        let mut types = vec![(I(32), "@_ZTIi"), (I(64), "@_ZTIl")];
        if self.r.chance(50) {
            types.swap(0, 1);
        }
        types.truncate(1 + self.r.below(2));
        let mut clauses: Vec<String> = types.iter().map(|t| format!("catch ptr {}", t.1)).collect();
        if all {
            clauses.push("catch ptr null".into());
        } else if self.r.chance(40) {
            clauses.insert(0, "cleanup".into());
        }
        let l = self.tmp(&format!("landingpad {{ ptr, i32 }} {}", clauses.join(" ")));
        let o = self.tmp(&format!("extractvalue {{ ptr, i32 }} {l}, 0"));
        let which = self.tmp(&format!("extractvalue {{ ptr, i32 }} {l}, 1"));
        if clauses.iter().any(|c| c == "cleanup" || c == "catch ptr null") && self.r.chance(40) {
            // What a destructor does on the way. (Only if this pad stops every exception: otherwise it depends on what is inlined, with clang too.)
            let (p, e) = self.place(None);
            let x = self.val(e);
            self.line(&format!("store {} {x}, ptr {p}", e.name()));
        }
        for (t, info) in types {
            let n = self.tmp(&format!("call i32 @llvm.eh.typeid.for.p0(ptr {info})"));
            let c = self.tmp(&format!("icmp eq i32 {which}, {n}"));
            let (mine, other) = (self.fresh(), self.fresh());
            self.line(&format!("br i1 {c}, label %{mine}, label %{other}"));
            self.open(&mine);
            let p = self.tmp(&format!("call ptr @__cxa_begin_catch(ptr {o})"));
            self.def(t, &format!("load {}, ptr {p}", t.name()));
            if self.r.chance(50) {
                self.line("call void @__cxa_end_catch()");
                self.body(3);
            } else {
                self.body_without_throw(2);
                self.line("call void @__cxa_end_catch()");
            }
            let x = self.val(ret);
            self.vals.push((ret, x));
            self.line(&format!("br label %{end}"));
            paths.push((self.label.clone(), self.vals.clone()));
            self.vals.truncate(base);
            self.open(&other);
        }
        if all {
            self.tmp(&format!("call ptr @__cxa_begin_catch(ptr {o})"));
            self.line("call void @__cxa_end_catch()");
            let x = self.constant(ret);
            self.vals.push((ret, x));
            self.line(&format!("br label %{end}"));
            paths.push((self.label.clone(), self.vals.clone()));
            self.vals.truncate(base);
        } else {
            self.leaks = true;
            self.line(&format!("resume {{ ptr, i32 }} {l}"));
        }
        self.open(&end);
        // The value of the call first: whoever wants one finds it.
        let mut inc = Vec::new();
        for (l, vals) in &paths {
            let x = vals[base..].iter().rev().find(|v| v.0 == ret).unwrap().1.clone();
            inc.push(format!("[ {x}, %{l} ]"));
        }
        let v = self.def(ret, &format!("phi {} {}", ret.name(), inc.join(", ")));
        self.join(&paths, base);
        v
    }

    /// Statements inside of a catch: nothing leaves it by an exception, which would skip `__cxa_end_catch`.
    fn body_without_throw(&mut self, most: usize) {
        let (throws, sigs) = (self.o.throws, std::mem::take(&mut self.sigs));
        self.o.throws = false;
        self.body(most);
        (self.o.throws, self.sigs) = (throws, sigs);
    }

    /// What to call function `k` with.
    fn arguments(&mut self, k: usize, arrays: &[Global]) -> String {
        let (params, lent) = (self.sigs[k].params.clone(), self.sigs[k].arrays.clone());
        let mut args: Vec<String> = params.iter().map(|&t| format!("{} {}", t.name(), self.val(t))).collect();
        for (elem, len) in lent {
            let p = self.lend(elem, len, arrays);
            args.push(format!("ptr {p}"));
        }
        args.join(", ")
    }

    fn body(&mut self, most: usize) {
        self.depth += 1;
        for _ in 0..1 + self.r.below(most) {
            if self.budget <= 0 {
                break;
            }
            self.statement();
        }
        self.depth -= 1;
    }

    /// Phis for values that differ by path. Each path gives its label and what it can offer.
    fn join(&mut self, paths: &[(String, Vec<(Ty, String)>)], base: usize) {
        for _ in 0..1 + self.r.below(3) {
            let t = paths.iter().find_map(|p| p.1.get(base..).filter(|n| !n.is_empty()).map(|n| n[self.r.below(n.len())].0)).unwrap_or(I(32));
            let mut inc = Vec::new();
            for (l, vals) in paths {
                let fit: Vec<&(Ty, String)> = vals.iter().filter(|v| v.0 == t).collect();
                let v = if fit.is_empty() || self.r.chance(10) { self.constant(t) } else { fit[fit.len() - 1 - self.r.below(fit.len().min(3))].1.clone() };
                inc.push(format!("[ {v}, %{l} ]"));
            }
            self.def(t, &format!("phi {} {}", t.name(), inc.join(", ")));
        }
    }

    fn branch(&mut self) {
        let c = self.val(I(1));
        let (yes, no, end) = (self.fresh(), self.fresh(), self.fresh());
        let both = self.r.chance(60);
        let base = self.vals.len();
        let from = (self.label.clone(), self.vals.clone());
        self.line(&format!("br i1 {c}, label %{yes}, label %{}", if both { &no } else { &end }));
        let mut paths = Vec::new();
        if !both {
            paths.push(from);
        }
        for l in if both { vec![yes, no] } else { vec![yes] } {
            self.open(&l);
            self.body(5);
            self.line(&format!("br label %{end}"));
            paths.push((self.label.clone(), self.vals.clone()));
            self.vals.truncate(base);
        }
        self.open(&end);
        self.join(&paths, base);
    }

    fn switch(&mut self) {
        let t = *self.r.pick(&[I(32), I(64), I(8), I(16)]);
        let v = self.val(t);
        let k = 2 + self.r.below(9);
        let mask = self.splat(t, 15);
        let v = if self.r.chance(80) { self.tmp(&format!("and {} {v}, {mask}", t.name())) } else { v };
        let (end, other) = (self.fresh(), self.fresh());
        let targets: Vec<String> = (0..1 + self.r.below(4)).map(|_| self.fresh()).collect();
        let mut seen = Vec::new();
        for _ in 0..k {
            let c = self.r.below(16);
            if !seen.contains(&c) {
                seen.push(c);
            }
        }
        // Every target is used by some case.
        let cases: Vec<String> = seen.iter().enumerate().map(|(i, c)| format!("{} {c}, label %{}", t.name(), targets[i % targets.len()])).collect();
        let used = targets.len().min(seen.len());
        self.line(&format!("switch {} {v}, label %{other} [ {} ]", t.name(), cases.join(" ")));
        let base = self.vals.len();
        let mut paths = Vec::new();
        for l in targets[..used].iter().chain([&other]) {
            self.open(l);
            self.body(3);
            self.line(&format!("br label %{end}"));
            paths.push((self.label.clone(), self.vals.clone()));
            self.vals.truncate(base);
        }
        self.open(&end);
        self.join(&paths, base);
    }

    /// A counted loop with values carried around, sometimes left early.
    fn repeat(&mut self) {
        let trips = 1 + self.r.below(if self.loops == 0 { 40 } else { 9 }) as u64;
        if self.weight * trips > 4000 {
            return;
        }
        let (head, end) = (self.fresh(), self.fresh());
        let it = *self.r.pick(&[I(64), I(32), I(64), I(32), I(16), I(8)]);
        let step = 1 + self.r.below(3) as u64;
        let base = self.vals.len();
        let mut carried: Vec<(Ty, String, String)> = Vec::new();
        for _ in 0..1 + self.r.below(4) {
            let t = self.ty();
            carried.push((t, self.val(t), String::new()));
        }
        let from = self.label.clone();
        // A bound the optimizer cannot always see.
        let bound = if self.r.chance(50) {
            (trips * step).to_string()
        } else {
            let v = self.val(it);
            let m = self.tmp(&format!("and {} {v}, 7", it.name()));
            let b = self.tmp(&format!("or {} {m}, 1", it.name()));
            let s = self.splat(it, step);
            self.tmp(&format!("mul {} {b}, {s}", it.name()))
        };
        self.line(&format!("br label %{head}"));
        // The phis name values of the latch, known only after the body: a hole is left for them.
        let outer = std::mem::take(&mut self.out);
        let (weight, budget) = (self.weight, self.budget);
        self.label = head.clone();
        self.n += 1;
        let i = format!("%i{}", self.n);
        self.vals.push((it, i.clone()));
        let mut phis = carried;
        for p in &mut phis {
            self.n += 1;
            p.2 = format!("%c{}", self.n);
            self.vals.push((p.0, p.2.clone()));
        }
        self.weight *= trips.max(8);
        self.loops += 1;
        self.body(8);
        let mut early = None;
        if self.r.chance(20) {
            let c = self.val(I(1));
            let on = self.fresh();
            self.line(&format!("br i1 {c}, label %{end}, label %{on}"));
            early = Some((self.label.clone(), self.vals.clone()));
            self.open(&on);
            self.body(3);
        }
        let back: Vec<String> = phis.iter().map(|p| self.val(p.0)).collect();
        let next = self.tmp(&format!("add {} {i}, {step}", it.name()));
        let test = *self.r.pick(&["ult", "ne"]);
        let c = self.tmp(&format!("icmp {test} {} {next}, {bound}", it.name()));
        let latch = self.label.clone();
        self.line(&format!("br i1 {c}, label %{head}, label %{end}"));
        self.loops -= 1;
        self.weight = weight;
        self.budget = self.budget.max(budget - 40);
        let inner = std::mem::replace(&mut self.out, outer);
        self.open(&head);
        let _ = writeln!(self.out, "  {i} = phi {} [ 0, %{from} ], [ {next}, %{latch} ]", it.name());
        for (p, b) in phis.iter().zip(&back) {
            let _ = writeln!(self.out, "  {} = phi {} [ {}, %{from} ], [ {b}, %{latch} ]", p.2, p.0.name(), p.1);
        }
        self.out.push_str(&inner);
        let done = (latch, self.vals.clone());
        self.vals.truncate(base);
        self.open(&end);
        let paths: Vec<_> = early.into_iter().chain([done]).collect();
        self.join(&paths, base);
    }

    /// The value with NaNs all alike: which bits they have is not specified, and memory may be read as another type.
    fn sure(&mut self, t: Ty, v: &str) -> String {
        if !t.is_float() {
            return v.to_string();
        }
        let (n, k) = (t.name(), t.lanes());
        let c = if k > 0 { format!("<{k} x i1>") } else { "i1".into() };
        let nan = self.tmp(&format!("fcmp uno {n} {v}, {v}"));
        self.tmp(&format!("select {c} {nan}, {n} {}, {n} {v}", if k > 0 { "zeroinitializer" } else { "0.0" }))
    }

    /// Folds a value into the checksum, NaNs all alike.
    fn mix(&mut self, sum: String, t: Ty, v: &str) -> String {
        let (n, k) = (t.name(), t.lanes());
        if k > 0 {
            let mut s = sum;
            for i in 0..k {
                let e = self.tmp(&format!("extractelement {n} {v}, i32 {i}"));
                s = self.mix(s, t.lane(), &e);
            }
            return s;
        }
        let x = match t {
            F32 | F64 => {
                let nan = self.tmp(&format!("fcmp uno {n} {v}, {v}"));
                let c = self.tmp(&format!("select i1 {nan}, {n} 1.0, {n} {v}"));
                let w = t.bits();
                let b = self.tmp(&format!("bitcast {n} {c} to i{w}"));
                if w == 32 { self.tmp(&format!("zext i32 {b} to i64")) } else { b }
            }
            I(64) => v.to_string(),
            I(128) => {
                let h = self.tmp(&format!("lshr i128 {v}, 64"));
                let (h, l) = (self.tmp(&format!("trunc i128 {h} to i64")), self.tmp(&format!("trunc i128 {v} to i64")));
                self.tmp(&format!("xor i64 {h}, {l}"))
            }
            I(w) => self.tmp(&format!("{} i{w} {v} to i64", if w % 2 == 0 { "zext" } else { "sext" })),
            _ => unreachable!(),
        };
        let r = self.tmp(&format!("call i64 @llvm.fshl.i64(i64 {sum}, i64 {sum}, i64 7)"));
        let m = self.tmp(&format!("mul i64 {r}, 6364136223846793005"));
        self.tmp(&format!("xor i64 {m}, {x}"))
    }

    fn function(&mut self, k: usize) {
        let mut params: Vec<Ty> = (0..self.r.below(8)).map(|_| self.ty()).collect();
        let mut ret = self.ty();
        // Parts of existing arrays: there is always one to give.
        let mut lent: Vec<(Ty, usize)> = Vec::new();
        for _ in 0..self.r.below(4) {
            let g = self.r.below(self.globals.len());
            let len = self.globals[g].len;
            lent.push((self.globals[g].elem, if self.r.chance(50) { len } else { len / 2 }));
        }
        if k > 0 && self.r.chance(35) {
            let s = &self.sigs[self.r.below(k)];
            (params, lent, ret) = (s.params.clone(), s.arrays.clone(), s.ret);
        }
        self.vals = params.iter().enumerate().map(|(i, &t)| (t, format!("%p{i}"))).collect();
        self.arrays = self.globals.clone();
        self.arrays.extend(lent.iter().enumerate().map(|(i, &(elem, len))| Global { name: format!("%q{i}"), elem, len }));
        self.budget = 30 + self.r.below(170) as i32;
        (self.cost, self.weight, self.depth, self.loops) = (5, 1, 0, 0);
        self.leaks = false;
        let mut p: Vec<String> = params.iter().enumerate().map(|(i, t)| format!("{} %p{i}", t.name())).collect();
        p.extend((0..lent.len()).map(|i| format!("ptr %q{i}")));
        let attr = *self.r.pick(&["", "", " noinline", " alwaysinline"]);
        let link = *self.r.pick(&["internal ", "internal ", ""]);
        let pad = self.personality();
        let _ = writeln!(self.out, "\ndefine {link}{} @f{k}({}){attr}{pad} {{", ret.name(), p.join(", "));
        self.open("entry");
        self.slots.clear();
        if self.o.objects {
            self.slots = (0..3 + self.r.below(3)).map(|_| self.r.chance(75)).collect();
            self.line("%y = alloca ptr");
            for i in 0..self.slots.len() {
                self.line(&format!("%z{i} = alloca [{SLOT} x i8], align 8"));
            }
        }
        for i in 0..self.r.below(3) {
            let elem = if self.r.chance(60) { self.r.pick(&self.globals).elem } else { self.ty() };
            let a = Global { name: format!("%a{i}"), elem, len: 1 << (1 + self.r.below(4)) };
            self.line(&format!("{} = alloca [{} x {}]", a.name, a.len, elem.name()));
            if a.plain() && self.r.chance(50) {
                self.decls.insert("declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)".into());
                let v = self.val(I(8));
                self.line(&format!("call void @llvm.memset.p0.i64(ptr {}, i8 {v}, i64 {}, i1 false)", a.name, a.bytes()));
            } else {
                for j in 0..a.len {
                    let v = self.val(elem);
                    let p = self.tmp(&format!("getelementptr inbounds {}, ptr {}, i64 {j}", elem.name(), a.name));
                    self.line(&format!("store {} {v}, ptr {p}", elem.name()));
                }
            }
            self.arrays.push(a);
        }
        while self.budget > 0 {
            self.statement();
        }
        let v = self.val(ret);
        self.line(&format!("ret {} {v}", ret.name()));
        self.slots.clear();
        self.out.push_str("}\n");
        self.sigs.push(Sig { name: format!("f{k}"), params, arrays: lent, ret, throws: self.leaks, cost: self.cost });
    }

    fn personality(&mut self) -> &'static str {
        if !self.o.throws {
            return "";
        }
        self.decls.insert("declare i32 @__gxx_personality_v0(...)".into());
        " personality ptr @__gxx_personality_v0"
    }

    fn module(&mut self) -> String {
        for k in 0..2 + self.r.below(5) {
            let elem = self.ty();
            let len = 1usize << (2 + self.r.below(5));
            self.globals.push(Global { name: format!("@g{k}"), elem, len });
        }
        let mut head = String::from("target datalayout = \"e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128\"\ntarget triple = \"x86_64-pc-linux-gnu\"\n\n");
        for k in 0..self.globals.len() {
            let (name, t, len) = (self.globals[k].name.clone(), self.globals[k].elem, self.globals[k].len);
            let v: Vec<String> = (0..len).map(|_| format!("{} {}", t.name(), self.constant(t))).collect();
            let _ = writeln!(head, "{name} = internal global [{len} x {}] [{}]", t.name(), v.join(", "));
        }
        head.push_str("@fmt = private constant [6 x i8] c\"%llx\\0A\\00\"\n");
        self.decls.insert("declare i64 @llvm.fshl.i64(i64, i64, i64)".into());
        if self.o.throws {
            head.push_str("@_ZTIi = external constant ptr\n@_ZTIl = external constant ptr\n");
        }
        if self.o.objects {
            head.push_str("@hold = internal global ptr null\n");
            for (k, body) in [
                "relay0(ptr %p) ATTR {\n  ret ptr %p\n}",
                "relay1(ptr %p) ATTR {\n  %s = alloca ptr\n  store ptr %p, ptr %s\n  %q = call ptr @relay0(ptr %p)\n  %r = load ptr, ptr %s\n  %c = icmp eq ptr %q, %r\n  %t = select i1 %c, ptr %q, ptr %r\n  ret ptr %t\n}",
                "relay2(ptr %p, ptr %q, i1 %c) ATTR {\n  br i1 %c, label %a, label %b\na:\n  ret ptr %p\nb:\n  ret ptr %q\n}",
            ]
            .into_iter()
            .enumerate()
            {
                let attr = *self.r.pick(&["", "", "noinline", "alwaysinline"]);
                let _ = writeln!(self.out, "{}define internal ptr @{}\n", if k == 0 { "\n" } else { "" }, body.replace("ATTR", attr));
            }
        }
        self.slots.clear();
        let n = 1 + self.r.below(6);
        for k in 0..n {
            self.function(k);
        }
        let p = self.personality();
        let _ = writeln!(self.out, "\ndefine i32 @main(){p} {{");
        self.open("entry");
        self.vals.clear();
        self.weight = 1;
        self.arrays = self.globals.clone();
        let mut sum = "1".to_string();
        for k in 0..n {
            for _ in 0..1 + self.r.below(2) {
                let (globals, ret) = (self.globals.clone(), self.sigs[k].ret);
                self.vals.clear();
                let args = self.arguments(k, &globals);
                let v = if self.sigs[k].throws {
                    self.try_call(ret, &format!("{} @f{k}({args})", ret.name()), true)
                } else {
                    self.tmp(&format!("call {} @f{k}({args})", ret.name()))
                };
                sum = self.mix(sum, ret, &v);
                self.line(&format!("call i32 (ptr, ...) @printf(ptr @fmt, i64 {sum})"));
            }
        }
        for k in 0..self.globals.len() {
            let (name, t, len) = (self.globals[k].name.clone(), self.globals[k].elem, self.globals[k].len);
            for i in 0..len {
                let v = self.tmp(&format!("load {0}, ptr getelementptr inbounds ([{len} x {0}], ptr {name}, i64 0, i64 {i})", t.name()));
                sum = self.mix(sum, t, &v);
            }
            self.line(&format!("call i32 (ptr, ...) @printf(ptr @fmt, i64 {sum})"));
        }
        self.out.push_str("  ret i32 0\n}\n\ndeclare i32 @printf(ptr, ...)\n");
        for (k, t) in self.tables.iter().enumerate() {
            let v: Vec<String> = t.iter().map(|f| format!("ptr @f{f}")).collect();
            let _ = writeln!(head, "@t{k} = internal constant [{} x ptr] [{}]", t.len(), v.join(", "));
        }
        let d: Vec<String> = self.decls.iter().cloned().collect();
        format!("{head}{}{}\n", self.out, d.join("\n"))
    }
}
