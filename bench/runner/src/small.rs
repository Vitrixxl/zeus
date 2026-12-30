//! Small functions at random, and what they must answer: a few operations, extensions, comparisons, loads and stores at random places of two buffers,
//! branches and short loops. The answers are computed here, with what is poison, so nothing else has to be compiled and flags like `nsw` can be told
//! where they are true.
use crate::irgen::Rng;
use std::fmt::Write;

pub type Id = usize;
/// Bytes of memory a function sees: `%p` is the first half, `%q` the second one, or somewhere in the first.
pub const ARENA: usize = 256;
pub const INPUTS: usize = 24;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum El {
    I(u32),
    F32,
    F64,
}
/// A number, or `n` of them.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Ty {
    pub el: El,
    pub n: usize,
}
const fn int(b: u32) -> Ty {
    Ty { el: El::I(b), n: 0 }
}
const fn vec(el: El, n: usize) -> Ty {
    Ty { el, n }
}
const I1: Ty = int(1);
const I64: Ty = int(64);

impl El {
    fn bits(self) -> u32 {
        match self {
            El::I(b) => b,
            El::F32 => 32,
            El::F64 => 64,
        }
    }
    fn text(self) -> String {
        match self {
            El::I(b) => format!("i{b}"),
            El::F32 => "float".into(),
            El::F64 => "double".into(),
        }
    }
}
impl Ty {
    fn lanes(self) -> usize {
        self.n.max(1)
    }
    fn bits(self) -> u32 {
        self.el.bits() * self.lanes() as u32
    }
    fn is_int(self) -> bool {
        matches!(self.el, El::I(_))
    }
    /// Can go through memory: whole bytes.
    fn stored(self) -> bool {
        self.el.bits() % 8 == 0
    }
    fn with(self, el: El) -> Ty {
        Ty { el, n: self.n }
    }
    fn text(self) -> String {
        if self.n == 0 { self.el.text() } else { format!("<{} x {}>", self.n, self.el.text()) }
    }
    /// As in the name of an intrinsic.
    fn mangled(self) -> String {
        let e = match self.el {
            El::I(b) => format!("i{b}"),
            El::F32 => "f32".into(),
            El::F64 => "f64".into(),
        };
        if self.n == 0 { e } else { format!("v{}{e}", self.n) }
    }
}

const BIN: [&str; 13] = ["add", "sub", "mul", "and", "or", "xor", "shl", "lshr", "ashr", "udiv", "sdiv", "urem", "srem"];
const FBIN: [&str; 4] = ["fadd", "fsub", "fmul", "fdiv"];
const PRED: [&str; 10] = ["eq", "ne", "ugt", "uge", "ult", "ule", "sgt", "sge", "slt", "sle"];
const FPRED: [&str; 14] = ["oeq", "ogt", "oge", "olt", "ole", "one", "ord", "ueq", "ugt", "uge", "ult", "ule", "une", "uno"];
const CAST: [&str; 12] = ["trunc", "zext", "sext", "bitcast", "sitofp", "uitofp", "fptosi", "fptoui", "fpext", "fptrunc", "satsi", "satui"];
const UN: [&str; 14] = ["ctpop", "ctlz", "cttz", "bswap", "bitreverse", "abs", "fneg", "fabs", "sqrt", "floor", "ceil", "trunc", "roundeven", "round"];
const TWO: [&str; 11] = ["smin", "smax", "umin", "umax", "sadd.sat", "uadd.sat", "ssub.sat", "usub.sat", "minnum", "maxnum", "copysign"];
const RED: [&str; 9] = ["add", "mul", "and", "or", "xor", "smin", "smax", "umin", "umax"];
const OVF: [&str; 6] = ["sadd", "uadd", "ssub", "usub", "smul", "umul"];

const NUW: u8 = 1;
const NSW: u8 = 2;
/// exact, disjoint, nneg, samesign, "not for zero" of ctlz and cttz, "not for the smallest" of abs.
const OTHER: u8 = 4;

#[derive(Clone, Copy, PartialEq, Debug)]
pub struct Place {
    /// What it starts from: p, q, or the function's own bytes; another one instead when the condition holds.
    from: usize,
    or: Option<(Id, usize)>,
    off: u32,
    /// Index: the value, what it is masked with (0: a counter, small enough), and by how much it is multiplied.
    idx: Option<(Id, u32, u32)>,
    align: u32,
}

#[derive(Clone, PartialEq, Debug)]
pub enum Op {
    Const(Vec<u128>),
    Bin(usize, u8, Id, Id),
    FBin(usize, Id, Id),
    Cmp(usize, u8, Id, Id),
    FCmp(usize, Id, Id),
    Sel(Id, Id, Id),
    Cast(usize, u8, Id),
    Un(usize, u8, Id),
    Two(usize, Id, Id),
    Fsh(bool, Id, Id, Id),
    Fma(Id, Id, Id),
    Ovf(usize, bool, Id, Id),
    Ext(Id, usize),
    ExtV(Id, Id),
    Ins(Id, Id, usize),
    Shuf(Id, Id, Vec<i32>),
    Red(usize, Id),
    Load(Place),
    Store(Place, Id),
    /// One of several constants, by a switch.
    Table(Id, Vec<(u128, Id)>, Id),
    /// Two ways, and the values that come out of each: (new, from the first, from the second).
    If(Id, Vec<Node>, Vec<Node>, Vec<(Id, Id, Id)>),
    /// Bytes copied, both places without an index: (to, from, how many, may overlap). Bytes filled.
    Copy(Place, Place, u32, bool),
    Fill(Place, Id, u32),
    /// Another function of this one's: which, its x and y, what its p and q are.
    Call(usize, Id, Id, usize, usize),
    /// `1 + (n & mask)` turns, or `1 + mask` without n; the node's own value counts them. (new, first, next)
    Loop(Option<Id>, u32, Vec<Node>, Vec<(Id, Id, Id)>),
}
#[derive(Clone, PartialEq, Debug)]
pub struct Node {
    pub op: Op,
    pub id: Id,
}

/// `define i64 @fN(i64 %x, i64 %y, ptr %p, ptr %q)`: values 0 and 1 are x and y.
#[derive(Clone, PartialEq, Debug)]
pub struct Func {
    pub tys: Vec<Ty>,
    pub body: Vec<Node>,
    pub ret: Id,
    /// Where q points in the arena; ARENA / 2: apart.
    pub q: usize,
    pub noalias: bool,
    /// Functions of its own, that it calls: they call those before them.
    pub subs: Vec<Func>,
    pub noinline: bool,
}

pub struct Input {
    pub x: u64,
    pub y: u64,
    pub mem: [u8; ARENA],
}
/// What a function must do with an input. None: undefined behaviour.
pub struct Answer {
    pub ret: Option<u64>,
    pub mem: [u8; ARENA],
    /// Bytes that may hold anything.
    pub bad: [bool; ARENA],
}

fn low(b: u32) -> u128 {
    if b >= 128 { u128::MAX } else { (1 << b) - 1 }
}
fn sx(v: u128, b: u32) -> i128 {
    ((v << (128 - b)) as i128) >> (128 - b)
}
fn fits(v: i128, b: u32) -> bool {
    sx(v as u128 & low(b), b) == v
}

/// A value: its lanes, those that are poison, those that are a NaN whose bits nobody promises.
#[derive(Clone, Default, Debug)]
struct V {
    x: Vec<u128>,
    bad: u64,
    nan: u64,
}
struct Undefined;

/// By function and by value: executions, those in which each flag was wrong, those with undefined behaviour.
type Seen = Vec<Vec<[u32; 5]>>;
struct Machine<'a> {
    root: &'a Func,
    f: &'a Func,
    /// 0: the function itself; k: its function k - 1.
    me: usize,
    env: Vec<V>,
    /// The arena, then the own bytes of each function running.
    mem: Vec<u8>,
    bad: Vec<bool>,
    /// Where p, q and its own bytes are.
    bases: [usize; 3],
    seen: &'a mut Seen,
    lenient: bool,
}

fn f64_of(el: El, x: u128) -> f64 {
    if el == El::F32 { f32::from_bits(x as u32) as f64 } else { f64::from_bits(x as u64) }
}
fn is_nan(el: El, x: u128) -> bool {
    f64_of(el, x).is_nan()
}
fn signaling(el: El, x: u128) -> bool {
    is_nan(el, x) && if el == El::F32 { x >> 22 & 1 == 0 } else { x >> 51 & 1 == 0 }
}

macro_rules! by_type {
    ($el:expr, $a:ident = $x:expr, $b:ident = $y:expr, $c:ident = $z:expr => $e:expr) => {
        if $el == El::F32 {
            let ($a, $b, $c) = (f32::from_bits($x as u32), f32::from_bits($y as u32), f32::from_bits($z as u32));
            let r: f32 = $e;
            (r.to_bits() as u128, r.is_nan())
        } else {
            let ($a, $b, $c) = (f64::from_bits($x as u64), f64::from_bits($y as u64), f64::from_bits($z as u64));
            let r: f64 = $e;
            (r.to_bits() as u128, r.is_nan())
        }
    };
}

/// The result, and the flags that do not hold. None: undefined behaviour. Err: poison whatever the flags.
fn bin(op: usize, b: u32, x: u128, y: u128) -> Result<(u128, u8), bool> {
    let (sa, sb) = (sx(x, b), sx(y, b));
    let flags = |u: bool, s: bool| if u { 0 } else { NUW } | if s { 0 } else { NSW };
    Ok(match op {
        0 => (x.wrapping_add(y) & low(b), flags(x.checked_add(y).is_some_and(|r| r <= low(b)), sa.checked_add(sb).is_some_and(|r| fits(r, b)))),
        1 => (x.wrapping_sub(y) & low(b), flags(x >= y, sa.checked_sub(sb).is_some_and(|r| fits(r, b)))),
        2 => (x.wrapping_mul(y) & low(b), flags(x.checked_mul(y).is_some_and(|r| r <= low(b)), sa.checked_mul(sb).is_some_and(|r| fits(r, b)))),
        3 => (x & y, 0),
        4 => (x | y, if x & y == 0 { 0 } else { OTHER }),
        5 => (x ^ y, 0),
        6..=8 if y >= b as u128 => return Err(true),
        6 => {
            let r = x << y & low(b);
            (r, flags(r >> y == x, sx(r, b) >> y == sa))
        }
        7 => (x >> y, if (x >> y) << y == x { 0 } else { OTHER }),
        8 => ((sa >> y) as u128 & low(b), if (x >> y) << y == x { 0 } else { OTHER }),
        _ if y == 0 => return Err(false),
        9 => (x / y, if x % y == 0 { 0 } else { OTHER }),
        11 => (x % y, 0),
        _ if sb == -1 && sa == sx(1 << (b - 1), b) => return Err(false),
        10 => ((sa / sb) as u128 & low(b), if sa % sb == 0 { 0 } else { OTHER }),
        _ => ((sa % sb) as u128 & low(b), 0),
    })
}
fn cmp(p: usize, b: u32, x: u128, y: u128) -> bool {
    let (sa, sb) = (sx(x, b), sx(y, b));
    match p {
        0 => x == y,
        1 => x != y,
        2 => x > y,
        3 => x >= y,
        4 => x < y,
        5 => x <= y,
        6 => sa > sb,
        7 => sa >= sb,
        8 => sa < sb,
        _ => sa <= sb,
    }
}
fn two(op: usize, b: u32, x: u128, y: u128) -> u128 {
    let (sa, sb) = (sx(x, b), sx(y, b));
    let (top, bottom) = ((low(b) >> 1) as i128, sx(1 << (b - 1), b));
    match op {
        0 => (if sa < sb { x } else { y }) & low(b),
        1 => (if sa > sb { x } else { y }) & low(b),
        2 => x.min(y),
        3 => x.max(y),
        4 => sa.saturating_add(sb).clamp(bottom, top) as u128 & low(b),
        5 => x.saturating_add(y).min(low(b)),
        6 => sa.saturating_sub(sb).clamp(bottom, top) as u128 & low(b),
        _ => x.saturating_sub(y),
    }
}

impl Machine<'_> {
    fn run(&mut self, nodes: &[Node]) -> Result<(), Undefined> {
        for n in nodes {
            self.node(n)?;
        }
        Ok(())
    }
    /// A flag that does not hold makes poison. Being lenient: only noted, to be taken away.
    fn flag(&mut self, id: Id, have: u8, wrong: u8) -> bool {
        for k in 0..3 {
            self.seen[self.me][id][k + 1] += (wrong >> k & 1) as u32;
        }
        have & wrong != 0 && !self.lenient
    }
    fn place(&mut self, p: &Place) -> Option<usize> {
        let mut from = p.from;
        if let Some((c, other)) = p.or {
            if self.env[c].bad != 0 {
                return None;
            }
            if self.env[c].x[0] != 0 {
                from = other;
            }
        }
        let base = self.bases[from] + p.off as usize;
        match p.idx {
            None => Some(base),
            Some((i, mask, scale)) => {
                let v = &self.env[i];
                let k = if mask == 0 { v.x[0] as usize } else { v.x[0] as usize & mask as usize };
                (v.bad == 0 && k < ARENA).then(|| base + k * scale as usize)
            }
        }
    }
    fn node(&mut self, n: &Node) -> Result<(), Undefined> {
        let ty = self.f.tys[n.id];
        let el = ty.el;
        let lanes = ty.lanes();
        let id = n.id;
        self.seen[self.me][id][0] += 1;
        let b = el.bits();
        let mut r = V { x: vec![0; lanes], bad: 0, nan: 0 };
        let all = low(lanes as u32) as u64;
        match &n.op {
            Op::Const(x) => r.x.clone_from(x),
            &Op::Bin(op, have, x, y) => {
                for k in 0..lanes {
                    let (p, q) = (self.env[x].x[k], self.env[y].x[k]);
                    let (bad, worse) = (self.env[x].bad >> k & 1 != 0, self.env[y].bad >> k & 1 != 0);
                    if op >= 9 && (worse || bad && sx(q, b) == -1) {
                        return Err(Undefined);
                    }
                    if bad || worse {
                        // (`and` with 0 is poison too.)
                        if op >= 9 && q == 0 {
                            return Err(Undefined);
                        }
                        r.bad |= 1 << k;
                        continue;
                    }
                    match bin(op, b, p, q) {
                        Ok((v, wrong)) => {
                            r.x[k] = v;
                            if self.flag(id, have, wrong) {
                                r.bad |= 1 << k;
                            }
                        }
                        Err(true) => {
                            self.seen[self.me][id][4] += 1;
                            r.bad |= 1 << k
                        }
                        Err(false) => {
                            self.seen[self.me][id][4] += 1;
                            return Err(Undefined);
                        }
                    }
                }
            }
            &Op::FBin(op, x, y) => {
                r.bad = self.env[x].bad | self.env[y].bad;
                for k in 0..lanes {
                    let (v, nan) = by_type!(el, a = self.env[x].x[k], b = self.env[y].x[k], _c = 0 => match op {
                        0 => a + b,
                        1 => a - b,
                        2 => a * b,
                        _ => a / b,
                    });
                    r.x[k] = v;
                    r.nan |= (nan as u64) << k;
                }
            }
            &Op::Fma(x, y, z) => {
                r.bad = self.env[x].bad | self.env[y].bad | self.env[z].bad;
                for k in 0..lanes {
                    let (v, nan) = by_type!(el, a = self.env[x].x[k], b = self.env[y].x[k], c = self.env[z].x[k] => a.mul_add(b, c));
                    r.x[k] = v;
                    r.nan |= (nan as u64) << k;
                }
            }
            &Op::Cmp(p, have, x, y) => {
                r.bad = self.env[x].bad | self.env[y].bad;
                let from = self.f.tys[x].el.bits();
                for k in 0..lanes {
                    if r.bad >> k & 1 != 0 {
                        continue;
                    }
                    let (a, c) = (self.env[x].x[k], self.env[y].x[k]);
                    r.x[k] = cmp(p, from, a, c) as u128;
                    if self.flag(id, have, if (a ^ c) >> (from - 1) & 1 != 0 { OTHER } else { 0 }) {
                        r.bad |= 1 << k;
                    }
                }
            }
            &Op::FCmp(p, x, y) => {
                r.bad = self.env[x].bad | self.env[y].bad;
                let from = self.f.tys[x].el;
                for k in 0..lanes {
                    let (a, c) = (f64_of(from, self.env[x].x[k]), f64_of(from, self.env[y].x[k]));
                    let unordered = a.is_nan() || c.is_nan();
                    let v = match p {
                        0 => a == c,
                        1 | 8 => a > c,
                        2 | 9 => a >= c,
                        3 | 10 => a < c,
                        4 | 11 => a <= c,
                        5 => a < c || a > c,
                        6 => !unordered,
                        7 => a == c,
                        12 => a != c,
                        _ => unordered,
                    };
                    r.x[k] = (v || p >= 7 && unordered) as u128;
                }
            }
            &Op::Sel(c, x, y) => {
                let c = self.env[c].clone();
                for k in 0..lanes {
                    let j = if c.x.len() == 1 { 0 } else { k };
                    let from = &self.env[if c.x[j] != 0 { x } else { y }];
                    r.x[k] = from.x[k];
                    r.bad |= (from.bad >> k & 1 | c.bad >> j & 1) << k;
                    r.nan |= (from.nan >> k & 1) << k;
                }
            }
            &Op::Cast(op, have, x) => {
                let from = self.f.tys[x];
                let fb = from.el.bits();
                let v = self.env[x].clone();
                if op == 3 {
                    // Bit by bit: 0, 1, or 2 for poison.
                    let mut bits = Vec::with_capacity(from.bits() as usize);
                    for k in 0..from.lanes() {
                        let bad = (v.bad | v.nan) >> k & 1 != 0;
                        bits.extend((0..fb).map(|j| if bad { 2 } else { (v.x[k] >> j & 1) as u8 }));
                    }
                    for (k, l) in bits.chunks(b as usize).enumerate() {
                        r.x[k] = l.iter().enumerate().map(|(j, &x)| ((x & 1) as u128) << j).sum();
                        r.bad |= (l.contains(&2) as u64) << k;
                    }
                } else {
                    r.bad = v.bad;
                    for k in 0..lanes {
                        if v.bad >> k & 1 != 0 {
                            continue;
                        }
                        let a = v.x[k];
                        let s = sx(a, fb);
                        let mut wrong = 0;
                        r.x[k] = match op {
                            0 => {
                                wrong = if a & low(b) == a { 0 } else { NUW } | if sx(a, b) == s { 0 } else { NSW };
                                a & low(b)
                            }
                            1 => {
                                wrong = if s < 0 { OTHER } else { 0 };
                                a
                            }
                            2 => s as u128 & low(b),
                            4 => if el == El::F32 { (s as f32).to_bits() as u128 } else { (s as f64).to_bits() as u128 },
                            5 => {
                                wrong = if s < 0 { OTHER } else { 0 };
                                if el == El::F32 { (a as f32).to_bits() as u128 } else { (a as f64).to_bits() as u128 }
                            }
                            6 | 7 => {
                                let t = f64_of(from.el, a).trunc();
                                let (lo, hi) = if op == 6 { (-(2f64.powi(b as i32 - 1)), 2f64.powi(b as i32 - 1)) } else { (0.0, 2f64.powi(b as i32)) };
                                if t >= lo && t < hi {
                                    if op == 6 { t as i128 as u128 & low(b) } else { t as u128 }
                                } else {
                                    self.seen[self.me][id][4] += 1;
                                    r.bad |= 1 << k;
                                    0
                                }
                            }
                            10 => (f64_of(from.el, a) as i128).clamp(sx(1 << (b - 1), b), (low(b) >> 1) as i128) as u128 & low(b),
                            11 => (f64_of(from.el, a) as u128).min(low(b)),
                            _ => {
                                let t = f64_of(from.el, a);
                                r.nan |= (t.is_nan() as u64) << k;
                                if el == El::F32 { (t as f32).to_bits() as u128 } else { t.to_bits() as u128 }
                            }
                        };
                        if self.flag(id, have, wrong) {
                            r.bad |= 1 << k;
                        }
                    }
                }
            }
            &Op::Un(op, have, x) => {
                let v = self.env[x].clone();
                r.bad = v.bad;
                for k in 0..lanes {
                    let a = v.x[k];
                    if op >= 6 {
                        if op < 8 {
                            let sign = 1u128 << (b - 1);
                            r.x[k] = if op == 6 { a ^ sign } else { a & !sign };
                            r.nan |= (v.nan >> k & 1) << k;
                            continue;
                        }
                        let (w, nan) = by_type!(el, a = a, _b = 0, _c = 0 => match op {
                            8 => a.sqrt(),
                            9 => a.floor(),
                            10 => a.ceil(),
                            11 => a.trunc(),
                            12 => a.round_ties_even(),
                            _ => a.round(),
                        });
                        r.x[k] = w;
                        r.nan |= (nan as u64) << k;
                        continue;
                    }
                    if r.bad >> k & 1 != 0 {
                        continue;
                    }
                    let mut wrong = 0;
                    r.x[k] = match op {
                        0 => a.count_ones() as u128,
                        1 => {
                            wrong = if a == 0 { OTHER } else { 0 };
                            (a.leading_zeros() - (128 - b)) as u128
                        }
                        2 => {
                            wrong = if a == 0 { OTHER } else { 0 };
                            a.trailing_zeros().min(b) as u128
                        }
                        3 => a.swap_bytes() >> (128 - b),
                        4 => a.reverse_bits() >> (128 - b),
                        _ => {
                            wrong = if a == 1 << (b - 1) { OTHER } else { 0 };
                            sx(a, b).unsigned_abs() & low(b)
                        }
                    };
                    if self.flag(id, have, wrong) {
                        r.bad |= 1 << k;
                    }
                }
            }
            &Op::Two(op, x, y) => {
                r.bad = self.env[x].bad | self.env[y].bad;
                for k in 0..lanes {
                    let (a, c) = (self.env[x].x[k], self.env[y].x[k]);
                    if op < 8 {
                        r.x[k] = two(op, b, a, c);
                    } else if op == 10 {
                        // The sign of a NaN is anything.
                        r.bad |= (self.env[y].nan >> k & 1) << k;
                        r.nan |= (self.env[x].nan >> k & 1) << k;
                        let sign = 1u128 << (b - 1);
                        r.x[k] = a & !sign | c & sign;
                    } else {
                        let (p, q) = (f64_of(el, a), f64_of(el, c));
                        // Which of two zeros, and what a signaling NaN gives, is not told.
                        if signaling(el, a) || signaling(el, c) || p == 0.0 && q == 0.0 && a != c {
                            r.bad |= 1 << k;
                        }
                        r.nan |= ((p.is_nan() && q.is_nan()) as u64) << k;
                        r.x[k] = if q.is_nan() || !p.is_nan() && (p == q || (p < q) == (op == 8)) { a } else { c };
                    }
                }
            }
            &Op::Fsh(left, x, y, z) => {
                r.bad = self.env[x].bad | self.env[y].bad | self.env[z].bad;
                for k in 0..lanes {
                    let (a, c, s) = (self.env[x].x[k], self.env[y].x[k], (self.env[z].x[k] % b as u128) as u32);
                    r.x[k] = match (left, s) {
                        (true, 0) => a,
                        (false, 0) => c,
                        (true, s) => (a << s | c >> (b - s)) & low(b),
                        (false, s) => (a << (b - s) | c >> s) & low(b),
                    };
                }
            }
            &Op::Ovf(op, which, x, y) => {
                r.bad = self.env[x].bad | self.env[y].bad;
                let from = self.f.tys[x].el.bits();
                for k in 0..lanes {
                    let (v, wrong) = bin(op / 2, from, self.env[x].x[k], self.env[y].x[k]).unwrap_or((0, 0));
                    r.x[k] = if which { (wrong & if op % 2 == 0 { NSW } else { NUW } != 0) as u128 } else { v };
                }
            }
            &Op::Ext(x, k) => {
                let v = &self.env[x];
                r = V { x: vec![v.x[k]], bad: v.bad >> k & 1, nan: v.nan >> k & 1 };
            }
            &Op::ExtV(x, i) => {
                let (v, i) = (&self.env[x], &self.env[i]);
                let k = i.x[0] as usize;
                if i.bad != 0 || i.x[0] >= v.x.len() as u128 {
                    self.seen[self.me][id][4] += 1;
                    r.bad = 1;
                } else {
                    r = V { x: vec![v.x[k]], bad: v.bad >> k & 1, nan: v.nan >> k & 1 };
                }
            }
            &Op::Ins(x, v, k) => {
                r = self.env[x].clone();
                let v = &self.env[v];
                r.x[k] = v.x[0];
                r.bad = r.bad & !(1 << k) | (v.bad & 1) << k;
                r.nan = r.nan & !(1 << k) | (v.nan & 1) << k;
            }
            Op::Shuf(x, y, m) => {
                let n = self.env[*x].x.len();
                for (k, &j) in m.iter().enumerate() {
                    if j < 0 {
                        r.bad |= 1 << k;
                        continue;
                    }
                    let (v, j) = if (j as usize) < n { (&self.env[*x], j as usize) } else { (&self.env[*y], j as usize - n) };
                    r.x[k] = v.x[j];
                    r.bad |= (v.bad >> j & 1) << k;
                    r.nan |= (v.nan >> j & 1) << k;
                }
            }
            &Op::Red(op, x) => {
                let v = &self.env[x];
                r.bad = (v.bad != 0) as u64;
                r.x[0] = v.x[1..].iter().fold(v.x[0], |a, &c| match op {
                    0 => a.wrapping_add(c) & low(b),
                    1 => a.wrapping_mul(c) & low(b),
                    2 => a & c,
                    3 => a | c,
                    4 => a ^ c,
                    op => two(op - 5, b, a, c),
                });
            }
            Op::Load(p) => {
                let size = b as usize / 8;
                let Some(at) = self.place(p).filter(|a| a + lanes * size <= self.mem.len()) else { return Err(Undefined) };
                for k in 0..lanes {
                    for j in 0..size {
                        r.x[k] |= (self.mem[at + k * size + j] as u128) << (8 * j);
                        r.bad |= (self.bad[at + k * size + j] as u64) << k;
                    }
                }
            }
            Op::Store(p, v) => {
                let ty = self.f.tys[*v];
                let size = ty.el.bits() as usize / 8;
                let Some(at) = self.place(p).filter(|a| a + ty.lanes() * size <= self.mem.len()) else { return Err(Undefined) };
                let v = &self.env[*v];
                for k in 0..ty.lanes() {
                    for j in 0..size {
                        let i = at + k * size + j;
                        self.mem[i] = (v.x[k] >> (8 * j)) as u8;
                        self.bad[i] = (v.bad | v.nan) >> k & 1 != 0;
                    }
                }
                return Ok(());
            }
            Op::Copy(to, from, n, over) => {
                let (Some(to), Some(from)) = (self.place(to), self.place(from)) else { return Err(Undefined) };
                let n = *n as usize;
                if to.max(from) + n > self.mem.len() || !over && to != from && to < from + n && from < to + n {
                    return Err(Undefined);
                }
                self.mem.copy_within(from..from + n, to);
                self.bad.copy_within(from..from + n, to);
                return Ok(());
            }
            Op::Fill(to, v, n) => {
                let Some(to) = self.place(to).filter(|to| to + *n as usize <= self.mem.len()) else { return Err(Undefined) };
                let v = &self.env[*v];
                self.mem[to..to + *n as usize].fill(v.x[0] as u8);
                self.bad[to..to + *n as usize].fill(v.bad != 0);
                return Ok(());
            }
            &Op::Call(k, x, y, p, q) => {
                let f = &self.root.subs[k];
                let top = self.mem.len();
                let mut mem = std::mem::take(&mut self.mem);
                let mut bad = std::mem::take(&mut self.bad);
                mem.resize(top + ARENA / 2, 0);
                bad.resize(top + ARENA / 2, true);
                let mut m = Machine { root: self.root, f, me: k + 1, env: vec![V::default(); f.tys.len()], mem, bad, bases: [self.bases[p], self.bases[q], top], seen: &mut *self.seen, lenient: self.lenient };
                m.env[0] = self.env[x].clone();
                m.env[1] = self.env[y].clone();
                let done = m.run(&f.body);
                r = m.env[f.ret].clone();
                (self.mem, self.bad) = (std::mem::take(&mut m.mem), std::mem::take(&mut m.bad));
                self.mem.truncate(top);
                self.bad.truncate(top);
                done?;
            }
            Op::Table(x, cases, other) => {
                let v = &self.env[*x];
                if v.bad != 0 {
                    return Err(Undefined);
                }
                let to = cases.iter().find(|c| c.0 == v.x[0]).map_or(*other, |c| c.1);
                r = self.env[to].clone();
            }
            Op::If(c, a, z, out) => {
                let c = &self.env[*c];
                if c.bad != 0 {
                    return Err(Undefined);
                }
                let c = c.x[0] != 0;
                self.run(if c { a } else { z })?;
                for o in out {
                    self.env[o.0] = self.env[if c { o.1 } else { o.2 }].clone();
                }
                return Ok(());
            }
            Op::Loop(n, mask, body, vars) => {
                let turns = 1 + match n {
                    None => *mask as u128,
                    Some(n) if self.env[*n].bad != 0 => return Err(Undefined),
                    Some(n) => self.env[*n].x[0] & *mask as u128,
                };
                for v in vars {
                    self.env[v.0] = self.env[v.1].clone();
                }
                for t in 0..turns {
                    self.env[id] = V { x: vec![t], bad: 0, nan: 0 };
                    self.run(body)?;
                    if t + 1 < turns {
                        let next: Vec<V> = vars.iter().map(|v| self.env[v.2].clone()).collect();
                        for (v, n) in vars.iter().zip(next) {
                            self.env[v.0] = n;
                        }
                    }
                }
                return Ok(());
            }
        }
        r.bad &= all;
        // Bits of poison lanes: something else than what one could hope.
        r.nan &= !r.bad;
        self.env[id] = r;
        Ok(())
    }
}

impl Func {
    fn unseen(&self) -> Seen {
        std::iter::once(self).chain(&self.subs).map(|f| vec![[0; 5]; f.tys.len()]).collect()
    }
    fn execute(&self, i: &Input, seen: &mut Seen, lenient: bool) -> Option<Answer> {
        let mut mem = i.mem.to_vec();
        mem.resize(ARENA + ARENA / 2, 0);
        let bad = (0..mem.len()).map(|k| k >= ARENA).collect();
        let mut m = Machine { root: self, f: self, me: 0, env: vec![V::default(); self.tys.len()], mem, bad, bases: [0, self.q, ARENA], seen, lenient };
        m.env[0].x = vec![i.x as u128];
        m.env[1].x = vec![i.y as u128];
        m.run(&self.body).ok()?;
        let r = &m.env[self.ret];
        Some(Answer { ret: (r.bad == 0).then(|| r.x[0] as u64), mem: m.mem[..ARENA].try_into().unwrap(), bad: m.bad[..ARENA].try_into().unwrap() })
    }
    pub fn answer(&self, i: &Input) -> Option<Answer> {
        self.execute(i, &mut self.unseen(), false)
    }
    /// Takes away flags that are wrong too often, and operations that are undefined too often: what is left can be compared.
    fn settle(&mut self, inputs: &[Input]) {
        for _ in 0..3 {
            let mut seen = self.unseen();
            for i in inputs {
                self.execute(i, &mut seen, true);
            }
            let mut changed = trim(&mut self.body, &seen[0]);
            for (f, s) in self.subs.iter_mut().zip(&seen[1..]) {
                changed |= trim(&mut f.body, s);
            }
            if !changed {
                break;
            }
        }
    }
    /// How many instructions.
    pub fn size(&self) -> usize {
        let mut n = 0;
        each(&self.body, &mut |x| n += !matches!(x.op, Op::Const(_)) as usize);
        n
    }
}

fn trim(body: &mut [Node], seen: &[[u32; 5]]) -> bool {
    let mut changed = false;
    each_mut(body, &mut |n| {
        let s = seen[n.id];
        let often = |k: usize| s[k] * 8 > s[0];
        if let Op::Bin(op, ..) = &mut n.op
            && *op >= 6
            && often(4)
        {
            *op = if *op < 9 { 0 } else { 5 };
            changed = true;
        }
        if let Op::Bin(_, have, ..) | Op::Cmp(_, have, ..) | Op::Cast(_, have, _) | Op::Un(_, have, _) = &mut n.op {
            for k in 0..3 {
                if often(k + 1) {
                    *have &= !(1 << k);
                }
            }
        }
    });
    changed
}
fn each(b: &[Node], f: &mut impl FnMut(&Node)) {
    for n in b {
        f(n);
        match &n.op {
            Op::If(_, x, y, _) => {
                each(x, f);
                each(y, f);
            }
            Op::Loop(_, _, x, _) => each(x, f),
            _ => {}
        }
    }
}
fn each_mut(b: &mut [Node], f: &mut impl FnMut(&mut Node)) {
    for n in b {
        f(n);
        match &mut n.op {
            Op::If(_, x, y, _) => {
                each_mut(x, f);
                each_mut(y, f);
            }
            Op::Loop(_, _, x, _) => each_mut(x, f),
            _ => {}
        }
    }
}
fn place_operands(p: &mut Place, f: &mut impl FnMut(&mut Id)) {
    if let Some(i) = &mut p.idx {
        f(&mut i.0);
    }
    if let Some(c) = &mut p.or {
        f(&mut c.0);
    }
}
/// The values an operation reads.
fn operands(op: &mut Op, f: &mut impl FnMut(&mut Id)) {
    match op {
        Op::Const(_) => {}
        Op::Bin(_, _, a, b) | Op::FBin(_, a, b) | Op::Cmp(_, _, a, b) | Op::FCmp(_, a, b) | Op::Two(_, a, b) | Op::Ovf(_, _, a, b) | Op::ExtV(a, b) | Op::Ins(a, b, _) | Op::Shuf(a, b, _) => {
            f(a);
            f(b);
        }
        Op::Sel(a, b, c) | Op::Fsh(_, a, b, c) | Op::Fma(a, b, c) => {
            f(a);
            f(b);
            f(c);
        }
        Op::Cast(_, _, a) | Op::Un(_, _, a) | Op::Ext(a, _) | Op::Red(_, a) => f(a),
        Op::Load(p) => place_operands(p, f),
        Op::Store(p, v) | Op::Fill(p, v, _) => {
            place_operands(p, f);
            f(v);
        }
        Op::Copy(p, q, ..) => {
            place_operands(p, f);
            place_operands(q, f);
        }
        Op::Call(_, a, b, ..) => {
            f(a);
            f(b);
        }
        Op::Table(a, c, d) => {
            f(a);
            c.iter_mut().for_each(|c| f(&mut c.1));
            f(d);
        }
        Op::If(c, _, _, out) => {
            f(c);
            out.iter_mut().for_each(|o| {
                f(&mut o.1);
                f(&mut o.2);
            });
        }
        Op::Loop(n, _, _, vars) => {
            if let Some(n) = n {
                f(n);
            }
            vars.iter_mut().for_each(|o| {
                f(&mut o.1);
                f(&mut o.2);
            });
        }
    }
}

// ---- making them ----

fn number(r: &mut Rng, b: u32) -> u128 {
    let v = match r.below(12) {
        0 => 0,
        1 => 1,
        2 => u128::MAX,
        3 => 1 << r.below(b as usize),
        4 => (1u128 << r.below(b as usize)).wrapping_sub(1),
        5 => (1u128 << r.below(b as usize)).wrapping_neg(),
        6 => low(b) >> 1,
        7 | 8 => r.below(20) as u128,
        9 => (r.below(130) as u128).wrapping_neg(),
        10 => r.next() as u128 >> r.below(64),
        _ => (r.next() as u128) << 64 | r.next() as u128,
    };
    v & low(b)
}
fn float(r: &mut Rng, el: El) -> u128 {
    let v = match r.below(10) {
        0 => 0.0,
        1 => -0.0,
        2 => 1.0,
        3 => r.below(9) as f64 - 4.0,
        4 => (r.below(400) as f64 - 200.0) / 8.0,
        5 => f64::INFINITY,
        6 => (r.next() as i32) as f64 * 0.75,
        7 => r.next() as f64,
        8 => 1.0 / (1.0 + r.below(50) as f64),
        _ => -1e-3 * r.below(5000) as f64,
    };
    if el == El::F32 { (v as f32).to_bits() as u128 } else { v.to_bits() as u128 }
}

pub fn inputs(r: &mut Rng) -> Vec<Input> {
    (0..INPUTS)
        .map(|k| {
            let mut mem = [0; ARENA];
            let mut at = 0;
            while at < ARENA {
                let (v, n) = match if k % 3 == 0 { 9 } else { r.below(9) } {
                    0 | 1 => (float(r, El::F64), 8),
                    2 | 3 => (float(r, El::F32) | float(r, El::F32) << 32, 8),
                    4 => (number(r, 64), 8),
                    5 => (number(r, 32) | number(r, 32) << 32, 8),
                    6 => ((0..4).map(|k| number(r, 16) << (16 * k)).sum(), 8),
                    7 => ((0..8).map(|k| number(r, 8) << (8 * k)).sum(), 8),
                    _ => (r.next() as u128, 8),
                };
                mem[at..at + n].copy_from_slice(&(v as u64).to_le_bytes());
                at += n;
            }
            let b = *r.pick(&[8, 16, 32, 64, 64]);
            let (x, y) = (number(r, b), number(r, 64));
            Input { x: if r.chance(30) { sx(x, b) as u64 } else { x as u64 }, y: y as u64, mem }
        })
        .collect()
}

struct Gen<'a> {
    r: &'a mut Rng,
    f: Func,
    /// Values that can be read here; those not read yet.
    seen: Vec<Id>,
    fresh: Vec<Id>,
    out: Vec<Node>,
    types: Vec<Ty>,
    /// The counters of loops, and their largest value.
    counters: Vec<(Id, u32)>,
    loops: bool,
    vectors: bool,
    depth: u32,
    /// Functions it can call; has it bytes of its own?
    subs: usize,
    own: bool,
}

impl Gen<'_> {
    fn add(&mut self, op: Op, ty: Ty) -> Id {
        let id = self.f.tys.len();
        self.f.tys.push(ty);
        if !matches!(op, Op::Const(_) | Op::Store(..) | Op::Copy(..) | Op::Fill(..)) {
            self.seen.push(id);
            self.fresh.push(id);
        }
        let mut op = op;
        let fresh = &mut self.fresh;
        operands(&mut op, &mut |v| fresh.retain(|x| x != v));
        self.out.push(Node { op, id });
        id
    }
    fn number(&mut self, ty: Ty) -> Id {
        let one = |r: &mut Rng| if let El::I(b) = ty.el { number(r, b) } else { float(r, ty.el) };
        let x = if self.r.chance(70) { vec![one(self.r); ty.lanes()] } else { (0..ty.lanes()).map(|_| one(self.r)).collect() };
        self.add(Op::Const(x), ty)
    }
    fn place(&mut self, ty: Ty) -> Place {
        self.spot(ty, ty.bits() / 8, true)
    }
    fn base(&mut self) -> usize {
        if self.own && self.r.chance(50) { 2 } else { self.r.below(2) }
    }
    /// `size` bytes, as if they were numbers of this type.
    fn spot(&mut self, ty: Ty, size: u32, free: bool) -> Place {
        let from = self.base();
        let bits: Vec<Id> = self.seen.iter().copied().filter(|&v| self.f.tys[v] == I1).collect();
        let or = if !bits.is_empty() && self.r.chance(25) { Some((*self.r.pick(&bits), self.base())) } else { None };
        let unit = (ty.el.bits() / 8).next_power_of_two();
        let (mut idx, mut span) = (None, 0);
        let ints: Vec<Id> = self.seen.iter().copied().filter(|&v| matches!(self.f.tys[v], Ty { el: El::I(32 | 64), n: 0 })).collect();
        let often = if self.counters.iter().any(|c| self.seen.contains(&c.0)) { 85 } else { 30 };
        if free && !ints.is_empty() && self.r.chance(often) {
            let scale = if self.r.chance(70) { unit.min(16) } else { *self.r.pick(&[1, 2, 3, 4, 8]) };
            let room = (ARENA as u32 / 2 - size) / scale;
            let mask = [63, 31, 15, 7, 3, 1].into_iter().skip(self.r.below(4)).find(|&m| m <= room);
            let turn: Vec<(Id, u32)> = self.counters.iter().copied().filter(|c| c.1 <= room && self.seen.contains(&c.0)).collect();
            if !turn.is_empty() && self.r.chance(80) {
                let (i, m) = *self.r.pick(&turn);
                idx = Some((i, 0, scale));
                span = m * scale;
                self.fresh.retain(|&x| x != i);
            } else if let Some(m) = mask {
                let i = if self.r.chance(60) { *ints.last().unwrap() } else { *self.r.pick(&ints) };
                idx = Some((i, m, scale));
                span = m * scale;
                self.fresh.retain(|&x| x != i);
            }
        }
        let room = ARENA as u32 / 2 - size - span;
        let step = if self.r.chance(80) { unit } else { 1 };
        // Often close to the start: places meet.
        let near = if self.r.chance(60) { 3 } else { 64 };
        let off = self.r.below((room / step + 1).min(near) as usize) as u32 * step;
        let mut align = 64u32;
        for x in [off, idx.map_or(0, |i| i.2), if from != 2 || or.is_some() { self.f.q as u32 } else { 0 }] {
            if x != 0 {
                align = align.min(1 << x.trailing_zeros());
            }
        }
        while align > 1 && self.r.chance(40) {
            align /= 2;
        }
        Place { from, or, off, idx, align }
    }
    fn load(&mut self, ty: Ty) -> Id {
        let p = self.place(ty);
        self.add(Op::Load(p), ty)
    }
    /// A value of this type: one there is, or one made for it.
    fn want(&mut self, ty: Ty) -> Id {
        let have: Vec<Id> = self.seen.iter().copied().filter(|&v| self.f.tys[v] == ty).collect();
        if !have.is_empty() && self.r.chance(65) {
            let fresh: Vec<Id> = have.iter().copied().filter(|v| self.fresh.contains(v)).collect();
            return if !fresh.is_empty() && self.r.chance(70) { *self.r.pick(&fresh) } else { *self.r.pick(&have) };
        }
        match self.r.below(10) {
            0..=3 => self.number(ty),
            4..=6 if ty.stored() => self.load(ty),
            _ => self.convert(ty),
        }
    }
    /// The same, not a constant: an operation on constants alone is not worth much.
    fn value(&mut self, ty: Ty) -> Id {
        for _ in 0..6 {
            let v = self.want(ty);
            if !self.out.last().is_some_and(|n| n.id == v && matches!(n.op, Op::Const(_))) {
                return v;
            }
        }
        if ty.stored() { self.load(ty) } else { self.convert(ty) }
    }
    /// A value of this type out of one of another type.
    fn convert(&mut self, ty: Ty) -> Id {
        let near: Vec<Id> = self.seen.iter().copied().filter(|&v| self.f.tys[v].n == ty.n && self.f.tys[v] != ty).collect();
        let same: Vec<Id> = self.seen.iter().copied().filter(|&v| self.f.tys[v].bits() == ty.bits() && self.f.tys[v] != ty).collect();
        if !same.is_empty() && self.r.chance(if ty.n > 0 { 50 } else { 25 }) {
            let v = *self.r.pick(&same);
            return self.add(Op::Cast(3, 0, v), ty);
        }
        if near.is_empty() {
            return if ty.n > 0 && self.r.chance(50) { self.splat(ty) } else if ty.stored() { self.load(ty) } else { self.number(ty) };
        }
        let v = if self.r.chance(60) { *near.last().unwrap() } else { *self.r.pick(&near) };
        let from = self.f.tys[v].el;
        let flags = if self.r.chance(30) { 7 } else { 0 };
        let op = match (from, ty.el) {
            (El::I(a), El::I(b)) if a > b => 0,
            (El::I(_), El::I(_)) => 1 + self.r.below(2),
            (El::I(_), _) => 4 + self.r.below(2),
            (_, El::I(1)) => {
                let z = self.number(self.f.tys[v]);
                let p = self.r.below(FPRED.len());
                return self.add(Op::FCmp(p, v, z), ty);
            }
            (_, El::I(b)) => 6 + self.r.below(2) + if self.r.chance(50) && matches!(b, 8 | 16 | 32 | 64) { 4 } else { 0 },
            (El::F32, _) => 8,
            _ => 9,
        };
        self.add(Op::Cast(op, flags, v), ty)
    }
    fn splat(&mut self, ty: Ty) -> Id {
        let v = self.want(Ty { el: ty.el, n: 0 });
        let c = self.number(ty);
        let i = self.add(Op::Ins(c, v, 0), ty);
        self.add(Op::Shuf(i, i, vec![0; ty.n]), ty)
    }
    fn ty(&mut self) -> Ty {
        *self.r.pick(&self.types)
    }
    fn int_ty(&mut self) -> Ty {
        for _ in 0..20 {
            let t = self.ty();
            if t.is_int() {
                return t;
            }
        }
        int(32)
    }
    fn condition(&mut self) -> Id {
        let b: Vec<Id> = self.seen.iter().copied().filter(|&v| self.f.tys[v] == I1).collect();
        if !b.is_empty() && self.r.chance(60) {
            return *self.r.pick(&b);
        }
        let mut t = self.ty();
        t.n = 0;
        self.compare(t)
    }
    fn compare(&mut self, t: Ty) -> Id {
        let a = self.value(t);
        let b = if self.r.chance(60) { self.number(t) } else { self.want(t) };
        let to = t.with(El::I(1));
        if t.is_int() {
            let p = self.r.below(PRED.len());
            let have = if self.r.chance(15) { OTHER } else { 0 };
            self.add(Op::Cmp(p, have, a, b), to)
        } else {
            let p = self.r.below(FPRED.len());
            self.add(Op::FCmp(p, a, b), to)
        }
    }

    fn step(&mut self) {
        let t = self.ty();
        let wide = t.el.bits() > 64;
        if self.loops && self.depth < 2 && self.r.chance(if self.depth == 0 { 40 } else { 8 }) {
            return self.repeat();
        }
        match self.r.below(100) {
            0..=34 if t.is_int() => {
                let mut op = *self.r.pick(&[0, 0, 0, 1, 1, 2, 3, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 10, 11, 12]);
                if op >= 9 && (t.n > 4 || wide) {
                    op -= 9;
                }
                let mut a = self.value(t);
                let mut b = if op >= 6 && self.r.chance(75) {
                    // Shifts and divisions by something that has a meaning.
                    let top = t.el.bits() as usize;
                    let c = if op < 9 { self.r.below(top) as u128 } else { (number(self.r, t.el.bits())).max(1) };
                    self.add(Op::Const(vec![c; t.lanes()]), t)
                } else if self.r.chance(45) {
                    self.number(t)
                } else {
                    self.want(t)
                };
                if op < 6 && self.r.chance(10) {
                    std::mem::swap(&mut a, &mut b);
                }
                let have = if self.r.chance(35) { 1 + self.r.below(7) as u8 } else { 0 };
                self.add(Op::Bin(op, have, a, b), t);
            }
            0..=34 => {
                let (a, b) = (self.value(t), self.want(t));
                if self.r.chance(10) {
                    let c = self.want(t);
                    self.add(Op::Fma(a, b, c), t);
                } else {
                    let op = self.r.below(4);
                    self.add(Op::FBin(op, a, b), t);
                }
            }
            35..=42 => {
                self.convert(t);
            }
            43..=50 => {
                self.compare(t);
            }
            51..=57 => {
                let c = if t.n > 0 && self.r.chance(60) { self.compare(t) } else { self.condition() };
                let (a, b) = (self.value(t), self.want(t));
                self.add(Op::Sel(c, a, b), t);
            }
            58..=62 => {
                let a = self.value(t);
                let have = if self.r.chance(30) { OTHER } else { 0 };
                let mut op = if t.is_int() { self.r.below(6) } else { 6 + self.r.below(8) };
                if op == 3 && (t.el.bits() % 16 != 0) {
                    op = 0;
                }
                self.add(Op::Un(op, have, a), t);
            }
            63..=67 => {
                let (a, b) = (self.value(t), if self.r.chance(50) { self.number(t) } else { self.want(t) });
                let op = if t.is_int() { self.r.below(8) } else { 8 + self.r.below(3) };
                self.add(Op::Two(op, a, b), t);
            }
            68..=69 => {
                let t = self.int_ty();
                let (a, b, c) = (self.value(t), self.want(t), if self.r.chance(60) { self.number(t) } else { self.want(t) });
                let (left, twice) = (self.r.chance(50), self.r.chance(50));
                self.add(Op::Fsh(left, a, if twice { a } else { b }, c), t);
            }
            70..=72 => {
                let mut t = self.int_ty();
                t.n = 0;
                let (a, b) = (self.value(t), if self.r.chance(50) { self.number(t) } else { self.want(t) });
                let op = self.r.below(6);
                self.add(Op::Ovf(op, true, a, b), I1);
                if self.r.chance(60) {
                    self.add(Op::Ovf(op, false, a, b), t);
                }
            }
            73..=80 => {
                let t = if t.stored() { t } else { int(32) };
                self.load(t);
            }
            81..=84 => self.store(),
            85..=87 if self.subs > 0 => {
                self.call();
            }
            85 => {
                let n = *self.r.pick(&[1, 2, 3, 4, 7, 8, 12, 16, 16, 24, 31, 32, 48, 64, 100]);
                let (to, from) = (self.spot(int(8), n, false), self.spot(int(8), n, false));
                let over = self.r.chance(40);
                self.add(Op::Copy(to, from, n, over), int(8));
            }
            86 => {
                let n = *self.r.pick(&[1, 2, 3, 4, 7, 8, 12, 16, 16, 24, 31, 32, 48, 64, 100]);
                let to = self.spot(int(8), n, false);
                let v = if self.r.chance(60) { self.number(int(8)) } else { self.want(int(8)) };
                self.add(Op::Fill(to, v, n), int(8));
            }
            87 => self.store(),
            88..=90 => self.table(),
            91..=94 if self.depth < 2 => self.branch(),
            95..=96 if self.depth < 2 => self.repeat(),
            _ if self.vectors => self.shuffle(),
            _ => {
                self.compare(t);
            }
        }
    }
    fn call(&mut self) {
        let k = self.r.below(self.subs);
        let (x, y) = (self.value(I64), self.want(I64));
        let (p, q) = (self.base(), self.base());
        self.add(Op::Call(k, x, y, p, q), I64);
    }
    fn shuffle(&mut self) {
        let vs: Vec<Ty> = self.types.iter().copied().filter(|t| t.n > 0).collect();
        let t = *self.r.pick(&vs);
        let one = Ty { el: t.el, n: 0 };
        let a = self.value(t);
        match self.r.below(5) {
            0 => {
                let v = self.want(one);
                let k = self.r.below(t.n);
                self.add(Op::Ins(a, v, k), t);
            }
            1 => {
                let k = self.r.below(t.n);
                self.add(Op::Ext(a, k), one);
            }
            2 if t.is_int() => {
                let op = self.r.below(RED.len());
                self.add(Op::Red(op, a), one);
            }
            2 if t.n.is_power_of_two() => {
                let i = self.value(I64);
                let m = self.add(Op::Const(vec![t.n as u128 - 1]), I64);
                let i = self.add(Op::Bin(3, 0, i, m), I64);
                self.add(Op::ExtV(a, i), one);
            }
            _ => {
                let b = if self.r.chance(50) { a } else { self.want(t) };
                let n = if self.r.chance(70) { t.n } else { self.types.iter().filter(|x| x.n > 0 && x.el == t.el).map(|x| x.n).next_back().unwrap_or(t.n) };
                let k = self.r.below(2 * t.n) as i32;
                let how = self.r.below(6);
                let m = (0..n as i32)
                    .map(|i| match how {
                        0 => k % (2 * t.n as i32),
                        1 => (i + k) % (2 * t.n as i32),
                        2 => (i / 2 + if i % 2 == 1 { t.n as i32 } else { 0 }) % (2 * t.n as i32),
                        3 => (t.n as i32 - 1 - i).rem_euclid(t.n as i32),
                        4 if self.r.chance(8) => -1,
                        4 => (i + if self.r.chance(50) { t.n as i32 } else { 0 }) % (2 * t.n as i32),
                        _ => self.r.below(2 * t.n) as i32,
                    })
                    .collect();
                self.add(Op::Shuf(a, b, m), Ty { el: t.el, n });
            }
        }
    }
    fn store(&mut self) {
        let have: Vec<Id> = self.fresh.iter().copied().filter(|&v| self.f.tys[v].stored()).collect();
        let v = if !have.is_empty() && self.r.chance(70) {
            *self.r.pick(&have)
        } else {
            let t = self.ty();
            if t.stored() { self.want(t) } else { 0 }
        };
        self.put(v);
    }
    fn put(&mut self, v: Id) {
        // Often where something was just loaded.
        let bits = self.f.tys[v].bits();
        let mut near = None;
        for n in self.out.iter().rev().take(12) {
            if let Op::Load(p) = n.op
                && self.f.tys[n.id].bits() == bits
            {
                near = Some(p);
                break;
            }
        }
        let p = match near {
            Some(p) if self.r.chance(50) => p,
            _ => self.place(self.f.tys[v]),
        };
        self.add(Op::Store(p, v), int(8));
    }
    fn table(&mut self) {
        let mut t = self.int_ty();
        t.n = 0;
        if t.el.bits() < 4 || t.el.bits() > 64 {
            t = int(32);
        }
        let v = self.value(t);
        let to = {
            let mut t = self.ty();
            t.n = 0;
            t
        };
        let first = if self.r.chance(60) { self.r.below(5) as u128 } else { number(self.r, t.el.bits()) };
        let n = 2 + self.r.below(8);
        let step = 1 + if self.r.chance(20) { self.r.below(4) as u128 } else { 0 };
        let line = self.r.chance(30).then(|| (self.r.below(9) as u128, self.r.below(9) as u128));
        let mut cases: Vec<(u128, Id)> = Vec::new();
        for k in 0..n {
            let at = first.wrapping_add(k as u128 * step) & low(t.el.bits());
            let c = match line {
                Some((a, b)) if to.is_int() => self.add(Op::Const(vec![(a * k as u128 + b) & low(to.el.bits())]), to),
                _ if self.r.chance(20) => self.want(to),
                _ => self.number(to),
            };
            if cases.iter().all(|x| x.0 != at) {
                cases.push((at, c));
            }
        }
        let other = if self.r.chance(50) { self.number(to) } else { self.want(to) };
        self.add(Op::Table(v, cases, other), to);
    }
    /// Some steps apart, whose values are only seen inside.
    fn inside(&mut self, n: usize) -> Vec<Node> {
        let out = std::mem::take(&mut self.out);
        self.depth += 1;
        for _ in 0..n {
            self.step();
        }
        self.depth -= 1;
        std::mem::replace(&mut self.out, out)
    }
    fn branch(&mut self) {
        let c = self.condition();
        let (seen, fresh) = (self.seen.clone(), self.fresh.clone());
        let arm = |g: &mut Self, n: usize, tys: Option<&[Ty]>| {
            g.seen.clone_from(&seen);
            g.fresh.clone_from(&fresh);
            let mut b = g.inside(n);
            let tys: Vec<Ty> = match tys {
                Some(t) => t.to_vec(),
                None => (0..1 + g.r.below(2)).map(|_| g.ty()).collect(),
            };
            let out = std::mem::take(&mut g.out);
            let vals: Vec<Id> = tys.iter().map(|&t| g.want(t)).collect();
            b.extend(std::mem::replace(&mut g.out, out));
            (b, tys, vals)
        };
        let n = 1 + self.r.below(3);
        let (a, tys, x) = arm(self, n, None);
        let n = self.r.below(3);
        let (b, _, y) = arm(self, n, Some(&tys));
        self.seen = seen;
        self.fresh = fresh;
        self.fresh.retain(|&v| v != c);
        let mut out = Vec::new();
        for ((t, x), y) in tys.into_iter().zip(x).zip(y) {
            let id = self.f.tys.len();
            self.f.tys.push(t);
            self.seen.push(id);
            self.fresh.push(id);
            out.push((id, x, y));
        }
        let id = self.f.tys.len();
        self.f.tys.push(I1);
        self.out.push(Node { op: Op::If(c, a, b, out), id });
    }
    fn repeat(&mut self) {
        let top = *self.r.pick(&[4, 12, 20, 40, 64]);
        let (n, mask) = if self.r.chance(50) { (None, self.r.below(top) as u32) } else { (Some(self.value(I64)), *self.r.pick(&[1, 3, 7, 15, 31, 63])) };
        let tys: Vec<Ty> = (0..1 + self.r.below(2)).map(|_| self.ty()).collect();
        let first: Vec<Id> = tys.iter().map(|&t| self.want(t)).collect();
        let (seen, fresh) = (self.seen.clone(), self.fresh.clone());
        let i = self.f.tys.len();
        self.f.tys.push(I64);
        self.seen.push(i);
        self.fresh.push(i);
        self.counters.push((i, mask));
        let mut vars = Vec::new();
        for (&t, &v) in tys.iter().zip(&first) {
            let id = self.f.tys.len();
            self.f.tys.push(t);
            self.seen.push(id);
            self.fresh.push(id);
            vars.push((id, v, v));
        }
        let steps = 1 + self.r.below(5);
        let mut body = self.inside(steps);
        let out = std::mem::take(&mut self.out);
        for v in &mut vars {
            let t = self.f.tys[v.0];
            v.2 = self.want(t);
            // (Not a constant: that would not be a loop.)
        }
        body.extend(std::mem::replace(&mut self.out, out));
        self.seen = seen;
        self.fresh = fresh;
        self.out.push(Node { op: Op::Loop(n, mask, body, vars.clone()), id: i });
        for v in vars {
            // What it was at the last turn.
            self.seen.push(v.0);
            self.fresh.push(v.0);
        }
    }
}

pub fn generate(r: &mut Rng, inputs: &[Input]) -> Func {
    let q = if r.chance(30) { *r.pick(&[0usize, 1, 2, 4, 8, 16, 32]) } else { ARENA / 2 };
    let mut subs = Vec::new();
    if r.chance(35) {
        for k in 0..1 + r.below(2) {
            let f = one(r, q, k, false);
            subs.push(f);
        }
    }
    let mut f = one(r, q, subs.len(), true);
    f.subs = subs;
    f.settle(inputs);
    f
}
fn one(r: &mut Rng, q: usize, subs: usize, first: bool) -> Func {
    let floats = r.chance(30);
    let vectors = r.chance(35);
    let loops = r.chance(25);
    let mut types = Vec::new();
    let some = 1 + r.below(3);
    for _ in 0..some {
        types.push(int(*r.pick(&[8, 8, 16, 16, 32, 32, 32, 64, 64, 64, 64, 1, 7, 24, 33, 48, 128])));
    }
    let v128 = [vec(El::I(8), 16), vec(El::I(16), 8), vec(El::I(32), 4), vec(El::I(64), 2), vec(El::I(8), 8), vec(El::I(16), 4), vec(El::I(32), 2), vec(El::I(8), 32), vec(El::I(16), 16), vec(El::I(32), 8), vec(El::I(64), 4), vec(El::I(8), 4), vec(El::I(32), 3)];
    let f128 = [vec(El::F32, 4), vec(El::F64, 2), vec(El::F32, 8), vec(El::F64, 4), vec(El::F32, 2)];
    if vectors {
        for _ in 0..1 + r.below(2) {
            types.push(*r.pick(&v128));
        }
    }
    if floats {
        types.push(*r.pick(&[Ty { el: El::F32, n: 0 }, Ty { el: El::F64, n: 0 }]));
        if vectors {
            types.push(*r.pick(&f128));
        }
    }
    let noalias = first && q == ARENA / 2 && r.chance(30);
    let own = r.chance(30);
    let f = Func { tys: vec![I64, I64], body: Vec::new(), ret: 0, q, noalias, subs: Vec::new(), noinline: !first && r.chance(40) };
    let mut g = Gen { r, f, seen: vec![0, 1], fresh: vec![0, 1], out: Vec::new(), types, counters: Vec::new(), loops, vectors, depth: 0, subs, own };
    let n = 1 + g.r.below(4) + if g.r.chance(40) { g.r.below(8) } else { 0 };
    if own && g.r.chance(65) {
        // Its own bytes hold something from the start.
        let whole = |from: usize| Place { from, or: None, off: 0, idx: None, align: 1 };
        let some = *g.r.pick(&[128, 128, 64, 24]);
        if g.r.chance(50) {
            let from = g.r.below(2);
            g.add(Op::Copy(whole(2), whole(from), some, false), int(8));
        } else {
            let v = g.number(int(8));
            g.add(Op::Fill(whole(2), v, some), int(8));
        }
    }
    for k in 0..n {
        if subs > 0 && k == n / 2 {
            g.call();
        }
        g.step();
    }
    // What nobody read goes to memory, but for one.
    let left: Vec<Id> = g.fresh.iter().copied().filter(|&v| v > 1).collect();
    let mut ret = 0;
    for v in left.into_iter().rev() {
        let t = g.f.tys[v];
        if ret == 0 && t.n == 0 && t.is_int() {
            ret = match t.el.bits() {
                64 => v,
                b if b > 64 => g.add(Op::Cast(0, 0, v), I64),
                _ => {
                    let k = 1 + g.r.below(2);
                    g.add(Op::Cast(k, 0, v), I64)
                }
            };
        } else if t.stored() {
            g.put(v);
        } else {
            let mut to = t;
            to.el = El::I(if t.el.bits() < 8 { 8 } else { 64 });
            if to.bits() <= 256 && t.el.bits() < 64 {
                let w = g.add(Op::Cast(1, 0, v), to);
                g.put(w);
            }
        }
    }
    g.f.ret = ret;
    let mut f = g.f;
    f.body = g.out;
    f
}

// ---- as text ----

struct Text<'a> {
    f: &'a Func,
    consts: Vec<Option<Vec<u128>>>,
    s: String,
    label: String,
    blocks: usize,
    name: &'a str,
    decls: &'a mut Vec<String>,
}

impl Text<'_> {
    fn t(&self, v: Id) -> String {
        self.f.tys[v].text()
    }
    fn v(&self, v: Id) -> String {
        if v < 2 {
            return ["%x", "%y"][v].into();
        }
        let Some(c) = &self.consts[v] else { return format!("%v{v}") };
        let el = self.f.tys[v].el;
        let one = |x: u128| match el {
            El::I(1) => if x != 0 { "true".into() } else { "false".into() },
            El::I(b) => sx(x, b).to_string(),
            _ => format!("0x{:016X}", f64_of(el, x).to_bits()),
        };
        if self.f.tys[v].n == 0 {
            return one(c[0]);
        }
        format!("<{}>", c.iter().map(|&x| format!("{} {}", el.text(), one(x))).collect::<Vec<_>>().join(", "))
    }
    /// With its type.
    fn a(&self, v: Id) -> String {
        format!("{} {}", self.t(v), self.v(v))
    }
    fn call(&mut self, name: String, to: String, args: &[String]) -> String {
        let tys: Vec<&str> = args.iter().map(|a| if a.starts_with('<') { &a[..a.find('>').unwrap() + 1] } else { a.split(' ').next().unwrap() }).collect();
        let d = format!("declare {to} @{name}({})", tys.join(", "));
        if !self.decls.contains(&d) {
            self.decls.push(d);
        }
        format!("call {to} @{name}({})", args.join(", "))
    }
    fn place(&mut self, p: &Place, id: Id) -> String {
        let name = |k: usize| ["%p", "%q", "%l"][k];
        // (Two places of one instruction: the second has a number of its own.)
        self.blocks += 1;
        let id = format!("{id}.{}", self.blocks);
        let mut at = name(p.from).to_string();
        if let Some((c, other)) = p.or {
            let _ = writeln!(self.s, "  %b{id} = select {}, ptr {}, ptr {at}", self.a(c), name(other));
            at = format!("%b{id}");
        }
        if let Some((i, mask, scale)) = p.idx {
            let t = self.t(i);
            let mut x = self.v(i);
            if mask != 0 {
                let _ = writeln!(self.s, "  %i{id} = and {t} {x}, {mask}");
                x = format!("%i{id}");
            }
            let _ = writeln!(self.s, "  %g{id} = getelementptr inbounds [{scale} x i8], ptr {at}, {t} {x}");
            at = format!("%g{id}");
        }
        if p.off != 0 {
            let _ = writeln!(self.s, "  %o{id} = getelementptr inbounds i8, ptr {at}, i64 {}", p.off);
            at = format!("%o{id}");
        }
        at
    }
    fn nodes(&mut self, b: &[Node]) {
        for n in b {
            self.node(n);
        }
    }
    fn node(&mut self, n: &Node) {
        let id = n.id;
        let ty = self.f.tys[id].text();
        let flags = |h: u8, names: [&str; 3]| (0..3).filter(|k| h >> k & 1 != 0 && !names[*k].is_empty()).map(|k| format!("{} ", names[k])).collect::<String>();
        let text = match &n.op {
            Op::Const(_) => return,
            &Op::Bin(op, h, a, b) => {
                let names = match op {
                    0..=2 | 6 => ["nuw", "nsw", ""],
                    4 => ["", "", "disjoint"],
                    7..=10 => ["", "", "exact"],
                    _ => ["", "", ""],
                };
                format!("{} {}{}, {}", BIN[op], flags(h, names), self.a(a), self.v(b))
            }
            &Op::FBin(op, a, b) => format!("{} {}, {}", FBIN[op], self.a(a), self.v(b)),
            &Op::Cmp(p, h, a, b) => format!("icmp {}{} {}, {}", flags(h, ["", "", "samesign"]), PRED[p], self.a(a), self.v(b)),
            &Op::FCmp(p, a, b) => format!("fcmp {} {}, {}", FPRED[p], self.a(a), self.v(b)),
            &Op::Sel(c, a, b) => format!("select {}, {}, {}", self.a(c), self.a(a), self.a(b)),
            &Op::Cast(op, _, a) if op >= 10 => {
                let name = format!("llvm.fpto{}.sat.{}.{}", &CAST[op][3..], self.f.tys[id].mangled(), self.f.tys[a].mangled());
                let arg = self.a(a);
                self.call(name, ty, &[arg])
            }
            &Op::Cast(op, h, a) => {
                let names = match op {
                    0 => ["nuw", "nsw", ""],
                    1 | 5 => ["", "", "nneg"],
                    _ => ["", "", ""],
                };
                format!("{} {}{} to {ty}", CAST[op], flags(h, names), self.a(a))
            }
            &Op::Un(6, _, a) => format!("fneg {}", self.a(a)),
            &Op::Un(op, h, a) => {
                let mut args = vec![self.a(a)];
                if matches!(op, 1 | 2 | 5) {
                    args.push(format!("i1 {}", h & OTHER != 0));
                }
                self.call(format!("llvm.{}.{}", UN[op], self.f.tys[id].mangled()), ty, &args)
            }
            &Op::Two(op, a, b) => {
                let args = [self.a(a), self.a(b)];
                self.call(format!("llvm.{}.{}", TWO[op], self.f.tys[id].mangled()), ty, &args)
            }
            &Op::Fsh(l, a, b, c) => {
                let args = [self.a(a), self.a(b), self.a(c)];
                self.call(format!("llvm.fsh{}.{}", if l { "l" } else { "r" }, self.f.tys[id].mangled()), ty, &args)
            }
            &Op::Fma(a, b, c) => {
                let args = [self.a(a), self.a(b), self.a(c)];
                self.call(format!("llvm.fma.{}", self.f.tys[id].mangled()), ty, &args)
            }
            &Op::Ovf(op, which, a, b) => {
                let args = [self.a(a), self.a(b)];
                let to = format!("{{ {}, i1 }}", self.t(a));
                let c = self.call(format!("llvm.{}.with.overflow.{}", OVF[op], self.f.tys[a].mangled()), to.clone(), &args);
                let _ = writeln!(self.s, "  %w{id} = {c}");
                format!("extractvalue {to} %w{id}, {}", which as u32)
            }
            &Op::Ext(a, k) => format!("extractelement {}, i32 {k}", self.a(a)),
            &Op::ExtV(a, i) => format!("extractelement {}, {}", self.a(a), self.a(i)),
            &Op::Ins(a, v, k) => format!("insertelement {}, {}, i32 {k}", self.a(a), self.a(v)),
            Op::Shuf(a, b, m) => {
                let m: Vec<String> = m.iter().map(|&k| if k < 0 { "i32 poison".into() } else { format!("i32 {k}") }).collect();
                format!("shufflevector {}, {}, <{} x i32> <{}>", self.a(*a), self.a(*b), m.len(), m.join(", "))
            }
            &Op::Red(op, a) => {
                let arg = self.a(a);
                self.call(format!("llvm.vector.reduce.{}.{}", RED[op], self.f.tys[a].mangled()), ty, &[arg])
            }
            Op::Load(p) => {
                let at = self.place(p, id);
                format!("load {ty}, ptr {at}, align {}", p.align)
            }
            Op::Store(p, v) => {
                let at = self.place(p, id);
                let _ = writeln!(self.s, "  store {}, ptr {at}, align {}", self.a(*v), p.align);
                return;
            }
            Op::Copy(p, q, n, over) => {
                let (to, from) = (self.place(p, id), self.place(q, id));
                let name = format!("llvm.mem{}.p0.p0.i64", if *over { "move" } else { "cpy" });
                self.s += "  ";
                let c = self.call(name, "void".into(), &[format!("ptr {to}"), format!("ptr {from}"), format!("i64 {n}"), "i1 false".into()]);
                let _ = writeln!(self.s, "{c}");
                return;
            }
            Op::Fill(p, v, n) => {
                let to = self.place(p, id);
                let c = self.call("llvm.memset.p0.i64".into(), "void".into(), &[format!("ptr {to}"), self.a(*v), format!("i64 {n}"), "i1 false".into()]);
                let _ = writeln!(self.s, "  {c}");
                return;
            }
            &Op::Call(k, x, y, p, q) => {
                let name = |k: usize| ["%p", "%q", "%l"][k];
                format!("call i64 @{}.{k}({}, {}, ptr {}, ptr {})", self.name, self.a(x), self.a(y), name(p), name(q))
            }
            Op::Table(x, cases, other) => {
                let _ = writeln!(self.s, "  switch {}, label %d{id} [{}]", self.a(*x), cases.iter().enumerate().map(|(k, c)| format!("{} {}, label %c{id}.{k}", self.t(*x), sx(c.0, self.f.tys[*x].el.bits()))).collect::<Vec<_>>().join(" "));
                for k in 0..cases.len() {
                    let _ = writeln!(self.s, "c{id}.{k}:\n  br label %j{id}");
                }
                let _ = writeln!(self.s, "d{id}:\n  br label %j{id}\nj{id}:");
                self.label = format!("j{id}");
                let from: Vec<String> = cases.iter().enumerate().map(|(k, c)| format!("[{}, %c{id}.{k}]", self.v(c.1))).collect();
                format!("phi {ty} {}, [{}, %d{id}]", from.join(", "), self.v(*other))
            }
            Op::If(c, a, b, out) => {
                self.blocks += 1;
                let _ = writeln!(self.s, "  br {}, label %a{id}, label %b{id}\na{id}:", self.a(*c));
                self.label = format!("a{id}");
                self.nodes(a);
                let first = std::mem::replace(&mut self.label, format!("b{id}"));
                let _ = writeln!(self.s, "  br label %j{id}\nb{id}:");
                self.nodes(b);
                let second = std::mem::replace(&mut self.label, format!("j{id}"));
                let _ = writeln!(self.s, "  br label %j{id}\nj{id}:");
                for o in out {
                    let _ = writeln!(self.s, "  %v{} = phi {} [{}, %{first}], [{}, %{second}]", o.0, self.t(o.0), self.v(o.1), self.v(o.2));
                }
                return;
            }
            Op::Loop(k, mask, body, vars) => {
                let turns = match k {
                    None => (mask + 1).to_string(),
                    Some(k) => {
                        let _ = writeln!(self.s, "  %m{id} = and i64 {}, {mask}\n  %n{id} = add nuw nsw i64 %m{id}, 1", self.v(*k));
                        format!("%n{id}")
                    }
                };
                let pre = std::mem::replace(&mut self.label, format!("h{id}"));
                // The phis need the name of the last block of the body: written after it.
                let start = std::mem::take(&mut self.s);
                self.nodes(body);
                let body = std::mem::replace(&mut self.s, start);
                let last = std::mem::replace(&mut self.label, format!("e{id}"));
                let _ = writeln!(self.s, "  br label %h{id}\nh{id}:\n  %v{id} = phi i64 [0, %{pre}], [%k{id}, %{last}]");
                for v in vars {
                    let _ = writeln!(self.s, "  %v{} = phi {} [{}, %{pre}], [{}, %{last}]", v.0, self.t(v.0), self.v(v.1), self.v(v.2));
                }
                let _ = write!(self.s, "{body}  %k{id} = add nuw nsw i64 %v{id}, 1\n  %l{id} = icmp ult i64 %k{id}, {turns}\n  br i1 %l{id}, label %h{id}, label %e{id}\ne{id}:\n");
                return;
            }
        };
        let _ = writeln!(self.s, "  %v{id} = {text}");
    }
}

impl Func {
    pub fn text(&self, name: &str, decls: &mut Vec<String>) -> String {
        let mut s = String::new();
        for (k, f) in self.subs.iter().enumerate() {
            s += &f.alone(&format!("internal i64 @{name}.{k}"), name, decls);
        }
        s + &self.alone(&format!("i64 @{name}"), name, decls)
    }
    fn alone(&self, head: &str, name: &str, decls: &mut Vec<String>) -> String {
        let mut consts = vec![None; self.tys.len()];
        let mut own = false;
        each(&self.body, &mut |n| {
            let l = |p: &Place| p.from == 2 || p.or.is_some_and(|o| o.1 == 2);
            match &n.op {
                Op::Const(c) => consts[n.id] = Some(c.clone()),
                Op::Load(p) | Op::Store(p, _) | Op::Fill(p, ..) => own |= l(p),
                Op::Copy(p, q, ..) => own |= l(p) || l(q),
                Op::Call(.., p, q) => own |= *p == 2 || *q == 2,
                _ => {}
            }
        });
        let mut t = Text { f: self, consts, s: String::new(), label: "s".into(), blocks: 0, name, decls };
        t.nodes(&self.body);
        let a = if self.noalias { "noalias " } else { "" };
        let ret = t.v(self.ret);
        let l = if own { format!("  %l = alloca [{} x i8], align 64\n", ARENA / 2) } else { String::new() };
        let how = if self.noinline { " noinline" } else { "" };
        format!("define {head}(i64 %x, i64 %y, ptr {a}%p, ptr {a}%q){how} {{\ns:\n{l}{}  ret i64 {ret}\n}}\n", t.s)
    }
}

impl Func {
    /// Its operations in a line, without numbers: what kind of function it is.
    pub fn shape(&self) -> String {
        let t = self.text("f", &mut Vec::new());
        let mut out = Vec::new();
        for l in t.lines().filter(|l| l.starts_with("  ")) {
            let l = l.trim();
            let l = l.split_once(" = ").map_or(l, |x| x.1);
            let words: Vec<&str> = l.split([' ', ',', '(']).filter(|w| !w.is_empty() && w.chars().next().unwrap().is_ascii_lowercase() && !matches!(*w, "align" | "ptr" | "label" | "to" | "x" | "inbounds")).collect();
            out.push(words.join(" "));
        }
        out.join("; ")
    }
}

pub fn module(fs: &[Func]) -> String {
    let mut decls = Vec::new();
    let mut s = String::from("target datalayout = \"e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128\"\ntarget triple = \"x86_64-pc-linux-gnu\"\n");
    let _ = writeln!(s, "@table = constant [{} x ptr] [{}]", fs.len(), (0..fs.len()).map(|k| format!("ptr @f{k}")).collect::<Vec<_>>().join(", "));
    for (k, f) in fs.iter().enumerate() {
        s += &f.text(&format!("f{k}"), &mut decls);
    }
    s + &decls.join("\n") + "\n"
}

/// A program of its own: the function on this input, what it returns and the memory it leaves, but for what may be anything.
pub fn program(f: &Func, i: &Input, about: &str) -> String {
    let Some(a) = f.answer(i) else { return String::new() };
    let bytes = |b: &[u8]| b.iter().map(|b| format!("\\{b:02X}")).collect::<String>();
    let mut decls = Vec::new();
    let mut s: String = about.lines().map(|l| format!("; {l}\n")).collect();
    s += "target datalayout = \"e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128\"\ntarget triple = \"x86_64-pc-linux-gnu\"\n";
    let _ = writeln!(s, "@m = global [{ARENA} x i8] c\"{}\", align 64", bytes(&i.mem));
    let sure: Vec<u8> = (0..ARENA).map(|k| if a.bad[k] { 0 } else { 0xff }).collect();
    let _ = writeln!(s, "@sure = constant [{ARENA} x i8] c\"{}\"", bytes(&sure));
    s += "@fl = constant [5 x i8] c\"%lx\\0A\\00\"\n@fb = constant [5 x i8] c\"%02x\\00\"\ndeclare i32 @printf(ptr, ...)\ndeclare i32 @puts(ptr)\n@no = constant [1 x i8] zeroinitializer\n";
    s += &Func { noinline: true, ..f.clone() }.text("f", &mut decls);
    let _ = write!(
        s,
        "define i32 @main() {{
  %r = call i64 @f(i64 {}, i64 {}, ptr @m, ptr getelementptr (i8, ptr @m, i64 {}))
  %r1 = select i1 {}, i64 %r, i64 0
  call i32 (ptr, ...) @printf(ptr @fl, i64 %r1)
  br label %h
h:
  %i = phi i64 [0, %0], [%j, %h]
  %a = getelementptr i8, ptr @m, i64 %i
  %b = getelementptr i8, ptr @sure, i64 %i
  %c = load i8, ptr %a
  %d = load i8, ptr %b
  %e = and i8 %c, %d
  %z = zext i8 %e to i32
  call i32 (ptr, ...) @printf(ptr @fb, i32 %z)
  %j = add i64 %i, 1
  %k = icmp ult i64 %j, {ARENA}
  br i1 %k, label %h, label %x
x:
  call i32 @puts(ptr @no)
  ret i32 0
}}
",
        i.x as i64,
        i.y as i64,
        f.q,
        a.ret.is_some()
    );
    s + &decls.join("\n") + "\n"
}

// ---- making them smaller ----

/// Simpler functions than this one, the boldest first. Some are not smaller, or say the same: whoever tries them looks.
pub fn simpler(f: &Func) -> Vec<Func> {
    let mut out = Vec::new();
    let mut ids = Vec::new();
    each(&f.body, &mut |n| ids.push(n.id));
    ids.reverse();
    let mut keep = |mut g: Func| {
        sweep(&mut g);
        if g != *f && !out.contains(&g) {
            out.push(g);
        }
    };
    for &id in &ids {
        // Without it: 0 instead, or one of what it reads that has the same type.
        let mut node = None;
        each(&f.body, &mut |n| {
            if n.id == id {
                node = Some(n.clone());
            }
        });
        let node = node.unwrap();
        match &node.op {
            Op::Const(c) => {
                for v in [0, 1] {
                    let el = f.tys[id].el;
                    let new = match el {
                        El::I(_) => v,
                        El::F32 => (v as f32).to_bits() as u128,
                        El::F64 => (v as f64).to_bits() as u128,
                    };
                    if c.iter().any(|&x| x != new) && !(v == 1 && c.iter().all(|&x| x == 0)) {
                        keep(with(f, id, |n| n.op = Op::Const(vec![new; c.len()])));
                    }
                }
                continue;
            }
            Op::Store(..) | Op::Copy(..) | Op::Fill(..) => {
                let mut g = f.clone();
                remove(&mut g.body, id);
                keep(g);
                continue;
            }
            Op::If(_, a, b, out) => {
                for (arm, first) in [(a, true), (b, false)] {
                    let mut g = f.clone();
                    splice(&mut g.body, id, arm);
                    for o in out {
                        rename(&mut g, o.0, if first { o.1 } else { o.2 });
                    }
                    keep(g);
                }
                continue;
            }
            Op::Loop(n, mask, body, vars) => {
                let mut g = f.clone();
                let mut once = vec![Node { op: Op::Const(vec![0]), id }];
                once.extend(body.iter().cloned());
                splice(&mut g.body, id, &once);
                for v in vars {
                    rename(&mut g, v.0, v.1);
                }
                keep(g);
                if n.is_some() || *mask > 0 {
                    let (n, mask) = (*n, *mask);
                    keep(with(f, id, |x| {
                        if let Op::Loop(k, m, ..) = &mut x.op {
                            if n.is_some() { *k = None } else { *m = mask / 2 }
                        }
                    }));
                }
                continue;
            }
            _ => {}
        }
        let ty = f.tys[id];
        let zero = with(f, id, |n| n.op = Op::Const(vec![0; ty.lanes()]));
        keep(zero);
        let mut reads = Vec::new();
        operands(&mut node.op.clone(), &mut |v| reads.push(*v));
        for v in reads {
            if f.tys[v] == ty {
                let mut g = f.clone();
                rename(&mut g, id, v);
                remove(&mut g.body, id);
                keep(g);
            }
        }
        match node.op {
            Op::Bin(_, h, ..) | Op::Cmp(_, h, ..) | Op::Cast(_, h, _) | Op::Un(_, h, _) if h != 0 => {
                for k in 0..4 {
                    let left = if k == 3 { 0 } else { h & !(1 << k) };
                    keep(with(f, id, |n| {
                        if let Op::Bin(_, h, ..) | Op::Cmp(_, h, ..) | Op::Cast(_, h, _) | Op::Un(_, h, _) = &mut n.op {
                            *h = left;
                        }
                    }));
                }
            }
            Op::Load(p) => {
                if p.idx.is_some() {
                    keep(with(f, id, |n| if let Op::Load(p) = &mut n.op { p.idx = None }));
                }
                if p.or.is_some() {
                    keep(with(f, id, |n| if let Op::Load(p) = &mut n.op { p.or = None }));
                }
            }
            Op::Table(_, c, _) if c.len() > 1 => {
                for k in 0..c.len() {
                    keep(with(f, id, |n| {
                        if let Op::Table(_, c, _) = &mut n.op {
                            c.remove(k);
                        }
                    }));
                }
            }
            _ => {}
        }
    }
    for k in 0..f.subs.len() {
        for h in simpler(&f.subs[k]) {
            let mut g = f.clone();
            g.subs[k] = h;
            keep(g);
        }
    }
    if f.ret != 0 {
        let mut g = f.clone();
        g.ret = 0;
        keep(g);
    }
    if f.noalias {
        let mut g = f.clone();
        g.noalias = false;
        keep(g);
    }
    out
}
fn with(f: &Func, id: Id, how: impl Fn(&mut Node)) -> Func {
    let mut g = f.clone();
    each_mut(&mut g.body, &mut |n| {
        if n.id == id {
            how(n);
        }
    });
    g
}
fn rename(f: &mut Func, old: Id, new: Id) {
    each_mut(&mut f.body, &mut |n| {
        operands(&mut n.op, &mut |v| {
            if *v == old {
                *v = new;
            }
        })
    });
    if f.ret == old {
        f.ret = new;
    }
}
fn remove(b: &mut Vec<Node>, id: Id) {
    splice(b, id, &[]);
}
fn splice(b: &mut Vec<Node>, id: Id, by: &[Node]) {
    if let Some(k) = b.iter().position(|n| n.id == id) {
        b.splice(k..k + 1, by.iter().cloned());
        return;
    }
    for n in b {
        match &mut n.op {
            Op::If(_, x, y, _) => {
                splice(x, id, by);
                splice(y, id, by);
            }
            Op::Loop(_, _, x, _) => splice(x, id, by),
            _ => {}
        }
    }
}
/// What nobody reads goes away.
fn sweep(f: &mut Func) {
    loop {
        let mut used = vec![false; f.tys.len()];
        used[f.ret] = true;
        let mut body = std::mem::take(&mut f.body);
        each_mut(&mut body, &mut |n| {
            if let Op::If(.., out) | Op::Loop(.., out) = &mut n.op {
                // Its own variables, for themselves.
                for o in out.iter() {
                    used[o.1] = true;
                    used[o.2] = true;
                }
            }
            operands(&mut n.op, &mut |v| used[*v] = true);
        });
        let mut changed = false;
        clean(&mut body, &used, &mut changed);
        f.body = body;
        if !changed {
            break;
        }
    }
}
fn clean(b: &mut Vec<Node>, used: &[bool], changed: &mut bool) {
    b.retain_mut(|n| {
        let gone = match &mut n.op {
            Op::Store(..) | Op::Copy(..) | Op::Fill(..) => false,
            Op::If(_, x, y, out) => {
                let k = out.len();
                out.retain(|o| used[o.0]);
                *changed |= out.len() != k;
                clean(x, used, changed);
                clean(y, used, changed);
                x.is_empty() && y.is_empty() && out.is_empty()
            }
            Op::Loop(_, _, x, vars) => {
                let k = vars.len();
                vars.retain(|o| used[o.0]);
                *changed |= vars.len() != k;
                clean(x, used, changed);
                x.is_empty() && vars.is_empty() && !used[n.id]
            }
            _ => !used[n.id],
        };
        *changed |= gone;
        !gone
    });
}
