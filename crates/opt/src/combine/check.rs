//! Every rule against the meaning of the instructions: random expressions, computed before and after on many inputs. The new
//! value must be the old one wherever that one is not poison.
use super::*;
use crate::clean::Clean;

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    fn below(&mut self, n: usize) -> usize {
        (self.next() >> 20) as usize % n
    }
    fn pick<T: Copy>(&mut self, l: &[T]) -> T {
        l[self.below(l.len())]
    }
}

fn constant(r: &mut Rng, w: u32) -> u64 {
    let m = u64::MAX >> (64 - w);
    let min = 1u64 << (w - 1);
    let k = match r.below(12) {
        0 => 0,
        1 => 1,
        2 => m,
        3 => min,
        4 => min - 1,
        5 => 1 << r.below(w as usize),
        6 => (1u64 << r.below(w as usize)).wrapping_sub(1),
        7 => !(1u64 << r.below(w as usize)).wrapping_sub(1),
        8 => w as u64 - 1,
        9 => r.below(w as usize + 1) as u64,
        _ => r.next(),
    };
    k & m
}

/// A tree of operations over very few leaves: rules look for the same value in several places.
struct Tree<'a> {
    f: Func,
    b: Block,
    r: &'a mut Rng,
    types: &'a [Ty],
    /// Constants used again and again.
    consts: Vec<u64>,
    /// Values already computed, sometimes used again.
    old: Vec<Val>,
}

impl Tree<'_> {
    fn konst(&mut self, t: Ty) -> Val {
        let k = if self.r.below(3) > 0 { self.r.pick(&self.consts) } else { constant(self.r, t.bits()) };
        self.f.iconst(t, k)
    }
    fn leaf(&mut self, t: Ty) -> Val {
        let l: Vec<Val> = self.f.params().filter(|&v| self.f.ty(v) == t).collect();
        if l.is_empty() || self.r.below(4) == 0 { self.konst(t) } else { self.r.pick(&l) }
    }
    fn make(&mut self, t: Ty, depth: usize) -> Val {
        if depth == 0 || self.r.below(8) == 0 {
            return self.leaf(t);
        }
        if self.r.below(7) == 0 {
            let l: Vec<Val> = self.old.iter().copied().filter(|&v| self.f.ty(v) == t).collect();
            if !l.is_empty() {
                return self.r.pick(&l);
            }
        }
        let w = t.bits();
        let d = depth - 1;
        let i = match self.r.below(if t == Ty::I1 { 24 } else { 20 }) {
            0..=11 => {
                let op = self.r.pick(&[
                    Op::Add, Op::Add, Op::Sub, Op::Sub, Op::Mul, Op::And, Op::And, Op::And, Op::Or, Op::Or, Op::Or, Op::Xor, Op::Xor, Op::Xor,
                    Op::Shl, Op::LShr, Op::AShr, Op::UDiv, Op::SDiv, Op::URem, Op::SRem,
                ]);
                let a = self.make(t, d);
                let c = if matches!(op, Op::Shl | Op::LShr | Op::AShr) && self.r.below(8) != 0 {
                    let k = self.r.below(w as usize) as u64;
                    self.f.iconst(t, k)
                } else if op.is_div() && self.r.below(3) != 0 {
                    let k = constant(self.r, w).max(1);
                    self.f.iconst(t, k)
                } else if self.r.below(3) == 0 {
                    self.leaf(t)
                } else {
                    self.make(t, d)
                };
                let some = self.r.below(3) == 0;
                let fl = match op {
                    Op::Add | Op::Sub | Op::Mul | Op::Shl if some => self.r.pick(&[Fl::NUW, Fl::NSW, Fl::NUW | Fl::NSW]),
                    Op::UDiv | Op::SDiv | Op::LShr | Op::AShr if some => Fl::EXACT,
                    Op::Or if some => Fl::DISJOINT,
                    _ => Fl(0),
                };
                Inst::bin(op, t, a, c).with(fl)
            }
            12 | 13 => {
                let c = self.make(Ty::I1, d);
                let (x, y) = (self.make(t, d), self.make(t, d));
                Inst::select(t, c, x, y)
            }
            14 | 15 => {
                let from = self.r.pick(self.types);
                let a = self.make(from, d);
                if w > from.bits() {
                    let op = self.r.pick(&[Op::ZExt, Op::SExt]);
                    let fl = if op == Op::ZExt && self.r.below(5) == 0 { Fl::NNEG } else { Fl(0) };
                    Inst::un(op, t, a).with(fl)
                } else if w < from.bits() {
                    Inst::un(Op::Trunc, t, a).with(self.r.pick(&[Fl(0), Fl(0), Fl(0), Fl::NUW, Fl::NSW]))
                } else {
                    return a;
                }
            }
            16 | 17 if t != Ty::I1 => {
                use Intrinsic::*;
                let n = self.r.pick(&[SMin, SMax, UMin, UMax, Abs, Ctpop, Ctlz, Cttz, USubSat, UAddSat, SAddSat, SSubSat, Fshl, Fshr, Bswap, UCmp, SCmp]);
                if n == Bswap && w % 16 != 0 {
                    return self.leaf(t);
                }
                let a = self.make(t, d);
                let c = self.make(t, d);
                let args = match n {
                    Ctpop | Bswap => vec![a],
                    Abs | Ctlz | Cttz => vec![a, self.f.iconst(Ty::I1, self.r.next() >> 40 & 1)],
                    Fshl | Fshr => {
                        let k = self.konst(t);
                        vec![a, if self.r.below(2) == 0 { a } else { c }, k]
                    }
                    _ => vec![a, c],
                };
                let at = self.f.add_extra_vals(&args);
                Inst { sub: n as u16, ..Inst::new(Op::Intrin, t, at, args.len() as u32, 0) }
            }
            18 => {
                let a = self.make(t, d);
                Inst::un(Op::Freeze, t, a)
            }
            20.. => {
                let s = self.r.pick(self.types);
                let a = self.make(s, d);
                let c = if self.r.below(2) == 0 { self.konst(s) } else { self.make(s, d) };
                Inst::icmp(self.r.pick(IPred::ALL), a, c)
            }
            _ => return self.leaf(t),
        };
        let v = self.f.push(self.b, i);
        self.old.push(v);
        v
    }
}

fn random(ctx: &Ctx, sig: SigId, r: &mut Rng, types: &[Ty], depth: usize) -> Func {
    let mut f = Func::new(ctx, Sym(0), sig);
    let b = f.add_block();
    let w = r.pick(types).bits();
    let consts = (0..3).map(|_| constant(r, w)).collect();
    let t = r.pick(types);
    let mut tree = Tree { f, b, r, types, consts, old: Vec::new() };
    let v = tree.make(t, depth);
    let mut f = tree.f;
    let v = if t == Ty::I64 { v } else { f.push(b, Inst::un(Op::ZExt, Ty::I64, v)) };
    f.push(b, Inst::ret(v));
    f
}

/// Runs a function without branches. `None`: poison.
fn compute(ctx: &Ctx, f: &Func, args: &[u64]) -> Option<u64> {
    let mut f = f.clone();
    let mut now: Vec<Val> = (0..f.insts.len() as u32).map(Val).collect();
    for (k, &a) in args.iter().enumerate() {
        now[k] = f.iconst(f.ty(Val(k as u32)), a);
    }
    let mut v = f.first(f.entry());
    loop {
        let next = f.next(v);
        f.map_operands(v, |o| if o.ix() < now.len() { now[o.ix()] } else { o });
        let i = *f.inst(v);
        if i.op == Op::Ret {
            return f.as_iconst(i.va());
        }
        // A frozen poison is any value: 0 here, on both sides... which is only one of the choices.
        let x = fold::strict(ctx, &mut f, &i).unwrap_or_else(|| panic!("cannot compute {}", print_inst(ctx, &f, v)));
        now[v.ix()] = x;
        v = next;
    }
}

/// Does it freeze something that may be poison? Then several results are right, and one run does not tell.
fn vague(ctx: &Ctx, f: &Func, args: &[u64]) -> bool {
    let mut g = f.clone();
    let mut now: Vec<Val> = (0..g.insts.len() as u32).map(Val).collect();
    for (k, &a) in args.iter().enumerate() {
        now[k] = g.iconst(g.ty(Val(k as u32)), a);
    }
    let mut v = g.first(g.entry());
    while v.is_some() && g.op(v) != Op::Ret {
        let next = g.next(v);
        g.map_operands(v, |o| if o.ix() < now.len() { now[o.ix()] } else { o });
        let i = *g.inst(v);
        if i.op == Op::Freeze && g.op(i.va()) == Op::Poison {
            return true;
        }
        now[v.ix()] = fold::strict(ctx, &mut g, &i).unwrap();
        v = next;
    }
    false
}

fn check(seed: u64, count: usize, types: &[Ty], size: usize) {
    let (mut runs, mut told) = (0u64, 0u64);
    let mut ctx = Ctx::default();
    let mut r = Rng(seed);
    for n in 0..count {
        let one = r.pick(types);
        // Often of the same type, to meet each other.
        let params: Vec<Ty> = (0..3).map(|_| if r.below(4) > 0 { one } else { r.pick(types) }).collect();
        let sig = ctx.sig(Sig { ret: Ty::I64, params: params.clone().into(), ..Default::default() });
        let name = ctx.str(b"f");
        if ctx.syms.is_empty() {
            ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE }));
        }
        let depth = 2 + r.below(size);
        let f = random(&ctx, sig, &mut r, types, depth);
        let mut g = f.clone();
        Combine::default().run_many(&ctx, &mut g, Options::default(), 3, &mut Clean::default());
        for _ in 0..40 {
            let args: Vec<u64> = params.iter().map(|t| constant(&mut r, t.bits())).collect();
            // A division by zero, or of the smallest number by -1, is poison here: undefined in fact, so anything goes.
            runs += 1;
            let Some(want) = compute(&ctx, &f, &args) else { continue };
            if undefined(&ctx, &f, &args) || vague(&ctx, &f, &args) {
                continue;
            }
            told += 1;
            let got = compute(&ctx, &g, &args);
            assert!(
                got == Some(want),
                "function {n} of seed {seed:#x}, {args:x?}: {want:#x} became {got:x?}\n{}\n{}",
                print_func(&ctx, &f),
                print_func(&ctx, &g)
            );
        }
    }
    // Most inputs must say something, or these tests prove nothing.
    assert!(told * 2 > runs, "only {told} runs of {runs} had a defined result");
}

/// Does it divide by zero, or something by poison, on the way?
fn undefined(ctx: &Ctx, f: &Func, args: &[u64]) -> bool {
    let mut g = f.clone();
    let mut now: Vec<Val> = (0..g.insts.len() as u32).map(Val).collect();
    for (k, &a) in args.iter().enumerate() {
        now[k] = g.iconst(g.ty(Val(k as u32)), a);
    }
    let mut v = g.first(g.entry());
    while v.is_some() && g.op(v) != Op::Ret {
        let next = g.next(v);
        g.map_operands(v, |o| if o.ix() < now.len() { now[o.ix()] } else { o });
        let i = *g.inst(v);
        let x = fold::strict(ctx, &mut g, &i).unwrap();
        if i.op.is_div() {
            let zero = g.op(i.vb()) == Op::Poison || g.as_iconst(i.vb()) == Some(0);
            let wraps = matches!(i.op, Op::SDiv | Op::SRem) && g.as_sconst(i.vb()) == Some(-1);
            if zero || wraps && g.op(x) == Op::Poison {
                return true;
            }
        }
        now[v.ix()] = x;
        v = next;
    }
    false
}

/// How many functions: more with ZEUS_CHECK=n.
fn times(n: usize) -> usize {
    std::env::var("ZEUS_CHECK").ok().and_then(|v| v.parse::<usize>().ok()).unwrap_or(1) * n
}
fn seed(n: u64) -> u64 {
    std::env::var("ZEUS_SEED").ok().and_then(|v| v.parse::<u64>().ok()).unwrap_or(0) * 7919 + n
}

#[test]
fn tiny() {
    check(seed(0x1234_5678_9abc), times(4000), &[Ty::I1, Ty::int(4)], 3);
}
#[test]
fn bytes() {
    check(seed(0x2234_5678_9abc), times(4000), &[Ty::I1, Ty::I8, Ty::I16], 3);
}
#[test]
fn words() {
    check(seed(0x3234_5678_9abc), times(4000), &[Ty::I1, Ty::I8, Ty::I32, Ty::I64], 3);
}
#[test]
fn same_width() {
    check(seed(0x4234_5678_9abc), times(4000), &[Ty::I1, Ty::I32], 3);
}

/// Clamps written in every way, right or nearly right: `x pred k ? c : minmax(x, l)`, on all the values of x.
#[test]
fn clamps() {
    use Intrinsic::*;
    let t = Ty::int(4);
    let mut ctx = Ctx::default();
    let sig = ctx.sig(Sig { ret: Ty::I64, params: [t].into(), ..Default::default() });
    let name = ctx.str(b"f");
    ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE }));
    let mut r = Rng(seed(0x5234_5678_9abc));
    let (mut c1, mut merged) = (Combine::default(), 0);
    for _ in 0..times(30_000) {
        let mut f = Func::new(&ctx, Sym(0), sig);
        let b = f.add_block();
        let c = r.next() & 15;
        // Limits that touch the constant, often.
        let k = if r.below(2) == 0 { c.wrapping_add(r.below(3) as u64).wrapping_sub(1) & 15 } else { r.next() & 15 };
        let (kc, cc, lc) = (f.iconst(t, k), f.iconst(t, c), f.iconst(t, r.next() & 15));
        let test = f.push(b, Inst::icmp(r.pick(IPred::ALL), Val(0), kc));
        let at = f.add_extra_vals(&[Val(0), lc]);
        let n = r.pick(&[SMin, SMax, UMin, UMax]);
        let m = f.push(b, Inst { sub: n as u16, ..Inst::new(Op::Intrin, t, at, 2, 0) });
        let s = f.push(b, if r.below(2) == 0 { Inst::select(t, test, cc, m) } else { Inst::select(t, test, m, cc) });
        let z = f.push(b, Inst::un(Op::ZExt, Ty::I64, s));
        f.push(b, Inst::ret(z));
        let mut g = f.clone();
        c1.run_many(&ctx, &mut g, Options::default(), 2, &mut Clean::default());
        merged += !g.block_insts(b).any(|v| g.op(v) == Op::Select) as u32;
        for x in 0..16 {
            assert_eq!(compute(&ctx, &f, &[x]), compute(&ctx, &g, &[x]), "x = {x}\n{}\n{}", print_func(&ctx, &f), print_func(&ctx, &g));
        }
    }
    assert!(merged > 2000, "only {merged} became a clamp or simpler");
}
