//! Checks everything the passes rely on. Linear, to run after each pass in debug builds and tests.
use crate::*;

/// Checks a module: its tables, then every function.
pub fn verify(m: &Module) -> Result<(), String> {
    let c = &m.ctx;
    let mut seen = vec![false; m.funcs.len()];
    let known = |s: Sym| (s.0 as usize) < c.syms.len();
    for (i, s) in c.syms.iter().enumerate() {
        let name = || String::from_utf8_lossy(c.bytes(s.name)).into_owned();
        let ok = match s.kind {
            SymKind::Func { sig, body, .. } => {
                (sig.0 as usize) < c.sigs.len()
                    && body.is_none_or(|b| match m.funcs.get(b as usize) {
                        Some(f) => f.sym == Sym(i as u32) && f.sig == sig && !std::mem::replace(&mut seen[b as usize], true),
                        None => false,
                    })
            }
            SymKind::Data { size, init: Init::Bytes { off, relocs: (a, b) }, .. } => {
                let relocs = c.relocs.get(a as usize..b as usize);
                off + size as usize <= c.data.len()
                    && relocs.is_some_and(|r| {
                        r.iter().all(|r| {
                            let n = if matches!(r.kind, DataRelocKind::Abs32 | DataRelocKind::Rel32) { 4 } else { 8 };
                            known(r.sym) && r.at + n <= size
                        }) && r.is_sorted_by_key(|r| r.at)
                    })
            }
            SymKind::Data { .. } => true,
            SymKind::Alias { target, .. } => known(target),
            SymKind::IFunc { resolver } => known(resolver),
        };
        if !ok || s.comdat as usize > c.comdats.len() {
            return Err(format!("symbol {} ({i}): bad description {:?}", name(), s.kind));
        }
    }
    if let Some(i) = seen.iter().position(|s| !s) {
        return Err(format!("function body {i} belongs to no symbol"));
    }
    m.funcs.iter().try_for_each(|f| verify_func(c, f))
}

/// Checks one function.
pub fn verify_func(ctx: &Ctx, f: &Func) -> Result<(), String> {
    let mut v = Verifier { ctx, f, at: Val::NONE, place: Vec::new() };
    v.run().map_err(|e| {
        let at = if v.at.is_some() && v.at.ix() < f.insts.len() {
            // Printing follows the operands: only when they are in range.
            let mut fine = true;
            let i = f.inst(v.at);
            if v.ranges(i).is_ok() {
                f.each_operand(v.at, |o| fine &= o.ix() < f.insts.len());
            } else {
                fine = false;
            }
            let text = if fine { print_inst(ctx, f, v.at) } else { format!("{i:?}") };
            format!(" at %v{} in %b{}: {text}", v.at.0, f.block_of(v.at).0 as i32)
        } else {
            String::new()
        };
        let name = if (f.sym.0 as usize) < ctx.syms.len() { ctx.name(f.sym) } else { b"?" };
        format!("function {}: {e}{at}", String::from_utf8_lossy(name))
    })
}

struct Verifier<'a> {
    ctx: &'a Ctx,
    f: &'a Func,
    /// What an error is about.
    at: Val,
    /// Rank of each placed instruction in its block, `u32::MAX` for the others.
    place: Vec<u32>,
}

type Check = Result<(), String>;

macro_rules! ensure {
    ($c:expr, $($m:tt)*) => { if !$c { return Err(format!($($m)*)); } };
}

impl Verifier<'_> {
    fn run(&mut self) -> Check {
        let (f, ctx) = (self.f, self.ctx);
        ensure!((f.sig.0 as usize) < ctx.sigs.len(), "unknown signature");
        let sig = ctx.get_sig(f.sig);
        ensure!(f.links.len() == f.insts.len(), "links and insts have different lengths");
        ensure!(f.nparams as usize == sig.params.len() && f.insts.len() >= sig.params.len(), "wrong number of parameters");
        for (i, &t) in sig.params.iter().enumerate() {
            let p = f.insts[i];
            self.at = Val(i as u32);
            ensure!(p.op == Op::Param && p.a == i as u32 && p.ty == t, "parameter {i} is not in its place");
        }
        self.at = Val::NONE;
        ensure!(!f.layout.is_empty(), "no block");
        ensure!(f.counts.len() <= f.blocks.len(), "more counts than blocks");

        // Blocks: lists and terminators.
        let mut live = util::BitSet::new(f.blocks.len());
        self.place = vec![u32::MAX; f.insts.len()];
        for &b in &f.layout {
            ensure!(b.ix() < f.blocks.len(), "b{} is in the layout and does not exist", b.0);
            ensure!(live.add(b.ix()), "b{} is twice in the layout", b.0);
        }
        for &b in &f.layout {
            let (mut v, mut prev, mut n, mut head) = (f.first(b), Val::NONE, 0, true);
            ensure!(v.is_some(), "b{} is empty", b.0);
            while v.is_some() {
                ensure!(v.ix() < f.insts.len(), "b{}: link to nowhere", b.0);
                self.at = v;
                let l = f.links[v.ix()];
                ensure!(self.place[v.ix()] == u32::MAX, "placed twice, or in a loop of links");
                self.place[v.ix()] = n;
                ensure!(l.block == b, "is in the list of b{}, but its link says b{}", b.0, l.block.0 as i32);
                ensure!(l.prev == prev, "its link to the previous one is wrong");
                let op = f.op(v);
                ensure!(!op.is_global() && op != Op::Nop, "{op:?} in a block");
                ensure!(op.is_term() == l.next.is_none(), "terminator in the middle, or missing at the end");
                ensure!(op != Op::Phi || head, "phi after something else");
                head &= op == Op::Phi;
                (prev, v, n) = (v, l.next, n + 1);
            }
            ensure!(f.term(b) == prev, "b{} does not end with its last instruction", b.0);
        }
        // What is in no block: constants, and what was removed.
        for (n, i) in f.insts.iter().enumerate() {
            if self.place[n] != u32::MAX {
                continue;
            }
            self.at = Val(n as u32);
            let b = f.links[n].block;
            if i.op.is_global() {
                ensure!(b.is_none(), "constant or parameter in a block");
                ensure!(n < f.nparams as usize || i.op != Op::Param, "parameter out of its place");
                self.constant(i)?;
            } else {
                ensure!(b.is_none() || !live.has(b.ix()), "not in the list of its block b{}", b.0);
            }
        }

        // Types, then ranges of edges.
        for &b in &f.layout {
            let mut v = f.first(b);
            while v.is_some() {
                self.at = v;
                self.inst(v)?;
                v = f.next(v);
            }
            let mut bad = None;
            f.each_succ(f.term(b), |s| {
                if s.ix() >= f.blocks.len() || !live.has(s.ix()) {
                    bad = Some(s);
                }
            });
            ensure!(bad.is_none(), "jumps to b{}, which is not in the layout", bad.unwrap().0);
        }
        self.at = Val::NONE;
        for &b in &f.addr_taken {
            ensure!(b.ix() < f.blocks.len() && live.has(b.ix()), "b{} has its address taken and is gone", b.0);
        }

        self.phis()?;
        self.dominance()
    }

    /// Phis against the predecessors, unreachable ones included.
    fn phis(&mut self) -> Check {
        let f = self.f;
        let n = f.blocks.len();
        let mut at = vec![0u32; n + 2];
        for &b in &f.layout {
            f.each_succ(f.term(b), |s| at[s.ix() + 2] += 1);
        }
        for i in 2..n + 2 {
            at[i] += at[i - 1];
        }
        let mut preds = vec![Block::NONE; at[n + 1] as usize];
        for &b in &f.layout {
            f.each_succ(f.term(b), |s| {
                preds[at[s.ix() + 1] as usize] = b;
                at[s.ix() + 1] += 1;
            });
        }
        let entry = f.entry().ix();
        ensure!(at[entry] == at[entry + 1], "the entry block has a predecessor");
        // Phi that last saw each block, and the value it had for it.
        let mut seen: Vec<(Val, Val)> = vec![(Val::NONE, Val::NONE); n];
        for &b in &f.layout {
            let preds = &preds[at[b.ix()] as usize..at[b.ix() + 1] as usize];
            let mut v = f.first(b);
            while f.op(v) == Op::Phi {
                self.at = v;
                for (x, p) in f.phi_pairs(v) {
                    ensure!(p.ix() < n, "phi from a block that does not exist");
                    if seen[p.ix()].0 == v {
                        ensure!(seen[p.ix()].1 == x, "two values for the same predecessor b{}", p.0);
                    }
                    seen[p.ix()] = (v, x);
                }
                for p in preds {
                    let s = &mut seen[p.ix()];
                    ensure!(s.0 == v || s.0.is_none() && s.1 == v, "no value for predecessor b{}", p.0);
                    if s.0 == v {
                        // Marks it as matched.
                        *s = (Val::NONE, v);
                    }
                }
                for (_, p) in f.phi_pairs(v) {
                    ensure!(seen[p.ix()] == (Val::NONE, v), "value for b{}, which is not a predecessor", p.0);
                }
                v = f.next(v);
            }
        }
        Ok(())
    }

    /// Every use comes after its definition. Unreachable code may do what it wants.
    fn dominance(&mut self) -> Check {
        let f = self.f;
        let cfg = Cfg::new(f);
        let dom = Dom::new(&cfg);
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                self.at = v;
                let mut bad = None;
                if f.op(v) == Op::Phi {
                    for (x, p) in f.phi_pairs(v) {
                        if cfg.reachable(p) && !self.available(&cfg, &dom, x, p, u32::MAX, b) {
                            bad = Some(x);
                        }
                    }
                } else {
                    f.each_operand(v, |x| {
                        if !self.available(&cfg, &dom, x, b, self.place[v.ix()], Block::NONE) {
                            bad = Some(x);
                        }
                    });
                }
                ensure!(bad.is_none(), "uses %v{}, which is not computed on every path to here", bad.unwrap().0);
                v = f.next(v);
            }
        }
        Ok(())
    }
    /// Is `x` known in `b` at `rank`? At its end when `rank` is MAX, on the edge to `to`.
    #[inline]
    fn available(&self, cfg: &Cfg, dom: &Dom, x: Val, b: Block, rank: u32, to: Block) -> bool {
        let f = self.f;
        let d = f.block_of(x);
        if d.is_none() {
            return true;
        }
        if f.op(x) == Op::Invoke {
            // Only known past the normal edge: the other ways into its target can only be back edges.
            let [normal, unwind] = f.invoke_targets(x);
            return d == b && to == normal && normal != unwind
                || dom.dominates(normal, b) && cfg.preds(normal).iter().all(|&p| p == d || dom.dominates(normal, p));
        }
        if d == b { self.place[x.ix()] < rank } else { dom.dominates(d, b) }
    }

    /// The parts of `extra` an instruction names exist.
    fn ranges(&self, i: &Inst) -> Check {
        let f = self.f;
        let (at, n) = match i.op {
            Op::WConst | Op::AggConst | Op::Asm | Op::Intrin => (i.a, i.b as u64),
            Op::Phi | Op::LandingPad => (i.a, 2 * i.b as u64),
            Op::Call => (i.a, i.b as u64 + 1),
            Op::Invoke => (i.a, i.b as u64 + 3),
            Op::Shuffle => (i.c, i.ty.lanes() as u64),
            Op::Switch => (i.c, 3 * i.b as u64 + 1),
            Op::IndirectBr => (i.c, i.b as u64),
            _ => return Ok(()),
        };
        ensure!(at as u64 + n <= f.extra.len() as u64, "operands past the end of extra");
        Ok(())
    }

    fn constant(&self, i: &Inst) -> Check {
        let (f, ctx) = (self.f, self.ctx);
        self.ranges(i)?;
        let t = i.ty;
        let ok = match i.op {
            Op::IConst => t.is_int_or_ptr() && t.bits() <= 64 && t.bits() > 0 && trunc(i.imm(), t.bits()) == i.imm(),
            Op::FConst => t.is_float() && t.bits() <= 64 && trunc(i.imm(), t.bits()) == i.imm(),
            Op::WConst => {
                (t.is_vec() || (t.is_int() || t.is_float()) && t.bits() > 64) && i.b == t.store_bytes().div_ceil(4)
            }
            Op::Zero => t.is_agg() || t.is_vec() || t.bits() > 64,
            Op::Undef | Op::Poison => !t.is_void(),
            // Or a table the module does not have yet (zeus_opt::PENDING).
            Op::SymAddr => t.is_ptr() && ((i.a as usize) < ctx.syms.len() || i.a >> 30 == 1),
            Op::BlockAddr => {
                t.is_ptr()
                    && (i.a as usize) < ctx.syms.len()
                    && (Sym(i.a) != f.sym || f.layout.contains(&Block(i.b)))
            }
            Op::AggConst => {
                let n = if t.is_vec() { t.lanes() as u64 } else if t.is_agg() { ctx.types.fields(t) } else { 0 };
                n == i.b as u64
                    && f.extra_vals(i.a, i.b).iter().enumerate().all(|(k, &v)| {
                        v.ix() < f.insts.len() && f.op(v).is_const() && f.ty(v) == ctx.types.field(t, k as u64).0
                    })
            }
            _ => true,
        };
        ensure!(ok, "malformed constant");
        Ok(())
    }

    fn inst(&self, v: Val) -> Check {
        let (f, ctx) = (self.f, self.ctx);
        let i = f.inst(v);
        self.ranges(i)?;
        let mut bad = None;
        f.each_operand(v, |o| {
            let fine = o.ix() < f.insts.len() && (f.op(o).is_global() || self.place[o.ix()] != u32::MAX) && !f.ty(o).is_void();
            if !fine {
                bad = Some(o);
            }
        });
        ensure!(bad.is_none(), "operand %v{} is removed, in no block, or has no value", bad.unwrap().0 as i32);
        let ty = |v: Val| f.ty(v);
        let t = i.ty;
        let same_shape = |x: Ty| x.lanes() == t.lanes() && x.is_vec() == t.is_vec();
        let value = !t.is_void() && t != Ty::LABEL && t != Ty::METADATA;
        // Types of the operands and of the result.
        let ok = match i.op {
            op if op.is_int_bin() => t.scalar().is_int() && ty(i.va()) == t && ty(i.vb()) == t,
            op if op.is_float_bin() => t.scalar().is_float() && ty(i.va()) == t && ty(i.vb()) == t,
            Op::FNeg => t.scalar().is_float() && ty(i.va()) == t,
            Op::ICmp | Op::FCmp => {
                let a = ty(i.va());
                let e = a.scalar();
                let good = if i.op == Op::ICmp { e.is_int_or_ptr() && i.sub < 10 } else { e.is_float() && i.sub < 16 };
                good && ty(i.vb()) == a && t.scalar() == Ty::I1 && same_shape(a)
            }
            Op::Select => {
                let c = ty(i.va());
                value && ty(i.vb()) == t && ty(i.vc()) == t && (c == Ty::I1 || c.scalar() == Ty::I1 && same_shape(c))
            }
            Op::Freeze => value && ty(i.va()) == t,
            op if op.is_cast() => {
                let a = ty(i.va());
                let (x, y) = (a.scalar(), t.scalar());
                let wider = y.bits() > x.bits();
                (same_shape(a) || op == Op::BitCast)
                    && match op {
                        Op::Trunc => x.is_int() && y.is_int() && y.bits() < x.bits(),
                        Op::ZExt | Op::SExt => x.is_int() && y.is_int() && wider,
                        Op::FpToUi | Op::FpToSi => x.is_float() && y.is_int(),
                        Op::UiToFp | Op::SiToFp => x.is_int() && y.is_float(),
                        Op::FpTrunc => x.is_float() && y.is_float() && y.bits() < x.bits(),
                        Op::FpExt => x.is_float() && y.is_float() && wider,
                        Op::PtrToInt => x.is_ptr() && y == Ty::I64,
                        Op::IntToPtr => x == Ty::I64 && y.is_ptr(),
                        _ => !a.is_agg() && !t.is_agg() && a.bits() == t.bits() && a.bits() > 0 && x.is_ptr() == y.is_ptr(),
                    }
            }
            Op::Alloca => {
                let dynamic = i.flags.has(Fl::DYNAMIC);
                t.is_ptr()
                    && i.sub <= 32
                    && if dynamic { ty(i.vb()) == Ty::I64 } else { f.block_of(v) == f.entry() }
            }
            Op::Load => value && !t.is_agg() && ty(i.va()).is_ptr() && i.c as usize <= f.alias.len(),
            Op::Store => {
                let a = ty(i.va());
                t.is_void() && !a.is_agg() && ty(i.vb()).is_ptr() && i.c as usize <= f.alias.len()
            }
            Op::Gep => t.is_ptr() && ty(i.va()).is_ptr() && if i.vb().is_none() { i.sub == 0 } else { ty(i.vb()) == Ty::I64 },
            Op::Fence => t.is_void() && i.mem().order >= Order::Acquire,
            Op::CmpXchg => {
                let a = ty(i.vb());
                let pair = t.is_agg() && ctx.types.fields(t) == 2 && ctx.types.field(t, 0).0 == a;
                pair && ty(i.vc()) == a && ty(i.va()).is_ptr() && i.mem().order >= Order::Monotonic
            }
            Op::AtomicRmw => {
                t == ty(i.vb()) && ty(i.va()).is_ptr() && (i.c as usize) < Rmw::ALL.len() && i.mem().order >= Order::Monotonic
            }
            Op::MemCpy | Op::MemMove => {
                t.is_void() && ty(i.va()).is_ptr() && ty(i.vb()).is_ptr() && ty(i.vc()) == Ty::I64
            }
            Op::MemSet => t.is_void() && ty(i.va()).is_ptr() && ty(i.vb()) == Ty::I8 && ty(i.vc()) == Ty::I64,
            Op::ExtractValue => {
                let a = ty(i.va());
                a.is_agg() && (i.b as u64) < ctx.types.fields(a) && ctx.types.field(a, i.b as u64).0 == t
            }
            Op::InsertValue => {
                let n = i.c as u64;
                t.is_agg() && ty(i.va()) == t && n < ctx.types.fields(t) && ctx.types.field(t, n).0 == ty(i.vb())
            }
            Op::ExtractElt => ty(i.va()).is_vec() && ty(i.va()).scalar() == t && ty(i.vb()).is_int(),
            Op::InsertElt => t.is_vec() && ty(i.va()) == t && ty(i.vb()) == t.scalar() && ty(i.vc()).is_int(),
            Op::Shuffle => {
                let a = ty(i.va());
                let mask = &f.extra[i.c as usize..][..t.lanes() as usize];
                a.is_vec()
                    && t.is_vec()
                    && ty(i.vb()) == a
                    && a.scalar() == t.scalar()
                    && mask.iter().all(|&m| m == u32::MAX || m < 2 * a.lanes())
            }
            Op::Phi => value && i.b > 0 && f.phi_pairs(v).all(|(x, _)| ty(x) == t),
            Op::Call | Op::Invoke => {
                ensure!((i.c as usize) < ctx.sigs.len(), "unknown signature");
                let s = ctx.get_sig(SigId(i.c));
                self.args(s, f.args(v))?;
                if i.op == Op::Invoke {
                    let [normal, unwind] = f.invoke_targets(v);
                    ensure!(normal.ix() < f.blocks.len() && unwind.ix() < f.blocks.len(), "unknown target");
                    let mut p = f.first(unwind);
                    while p.is_some() && f.op(p) == Op::Phi {
                        p = f.next(p);
                    }
                    ensure!(p.is_some() && f.op(p) == Op::LandingPad, "unwinds to b{}, which has no landing pad", unwind.0);
                    ensure!(f.personality.is_some(), "invoke in a function without a personality");
                }
                ty(f.callee(v)).is_ptr() && t == s.ret
            }
            Op::Asm => {
                ensure!((i.c as usize) < f.asms.len(), "unknown inline assembly");
                let s = ctx.get_sig(f.asms[i.c as usize].sig);
                self.args(s, f.args(v))?;
                t == s.ret
            }
            Op::Intrin => {
                ensure!((i.sub as usize) < Intrinsic::all().count(), "unknown intrinsic");
                self.intrinsic(Intrinsic::from(i.sub), t, f.args(v))
            }
            Op::VaArg => value && ty(i.va()).is_ptr(),
            Op::LandingPad => {
                let first = f.block_insts(f.block_of(v)).find(|&x| f.op(x) != Op::Phi);
                t.is_agg() && first == Some(v)
            }
            Op::Br | Op::Unreachable => t.is_void(),
            Op::CondBr => t.is_void() && ty(i.va()) == Ty::I1,
            Op::Switch => {
                let a = ty(i.va());
                ensure!(a.is_int() && a.bits() <= 64, "switch on {a:?}");
                let mut cases: Vec<u64> = f.switch_cases(v).map(|c| c.0).collect();
                cases.sort_unstable();
                ensure!(cases.windows(2).all(|w| w[0] != w[1]), "the same case twice");
                t.is_void() && cases.last().is_none_or(|&c| trunc(c, a.bits()) == c)
            }
            Op::IndirectBr => t.is_void() && ty(i.va()).is_ptr(),
            Op::Ret => {
                let r = ctx.get_sig(f.sig).ret;
                if i.va().is_none() { r.is_void() } else { ty(i.va()) == r }
            }
            Op::Resume => ty(i.va()).is_agg(),
            _ => false,
        };
        ensure!(ok, "wrong types or fields");
        Ok(())
    }
    fn args(&self, s: &Sig, args: &[Val]) -> Check {
        let n = s.params.len();
        ensure!(args.len() == n || s.vararg && args.len() > n, "{} arguments for {n} parameters", args.len());
        for (k, (&a, &p)) in args.iter().zip(&s.params).enumerate() {
            ensure!(self.f.ty(a) == p, "argument {k} is not of type {p:?}");
        }
        Ok(())
    }
    /// Number of arguments, and types where they follow a simple rule.
    fn intrinsic(&self, n: Intrinsic, t: Ty, args: &[Val]) -> bool {
        use Intrinsic::*;
        let ty = |k: usize| args.get(k).map_or(Ty::VOID, |&a| self.f.ty(a));
        let all = |n: usize| args.len() == n && (0..n).all(|k| ty(k) == t);
        match n {
            Ctpop | Bswap | BitReverse => all(1) && t.scalar().is_int(),
            Ctlz | Cttz | Abs => args.len() == 2 && ty(0) == t && ty(1) == Ty::I1,
            Fshl | Fshr => all(3) && t.scalar().is_int(),
            SMin | SMax | UMin | UMax | SAddSat | UAddSat | SSubSat | USubSat | SShlSat | UShlSat | Pdep | Pext => {
                all(2) && t.scalar().is_int()
            }
            UCmp | SCmp => args.len() == 2 && ty(0) == ty(1) && ty(0).lanes() == t.lanes(),
            SAddO | UAddO | SSubO | USubO | SMulO | UMulO => args.len() == 2 && ty(0) == ty(1) && t.is_agg(),
            Fabs | Sqrt | Floor | Ceil | TruncF | Rint | NearbyInt | Round | RoundEven | Sin | Cos | Tan | Asin | Acos
            | Atan | Sinh | Cosh | Tanh | Exp | Exp2 | Exp10 | Log | Log2 | Log10 | Canonicalize => {
                all(1) && t.scalar().is_float()
            }
            Copysign | Atan2 | Pow | MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum => {
                all(2) && t.scalar().is_float()
            }
            Fma | FMulAdd => all(3) && t.scalar().is_float(),
            ReduceAdd | ReduceMul | ReduceAnd | ReduceOr | ReduceXor | ReduceSMin | ReduceSMax | ReduceUMin | ReduceUMax
            | ReduceFMin | ReduceFMax | ReduceFMinimum | ReduceFMaximum => {
                args.len() == 1 && ty(0).is_vec() && ty(0).scalar() == t
            }
            ReduceFAdd | ReduceFMul => args.len() == 2 && ty(0) == t && ty(1).is_vec() && ty(1).scalar() == t,
            MaskedLoad | MaskedGather => {
                args.len() == 3
                    && ty(0).scalar().is_ptr()
                    && ty(0).is_vec() == (n == MaskedGather)
                    && ty(1).scalar() == Ty::I1
                    && ty(1).lanes() == t.lanes()
                    && ty(2) == t
            }
            MaskedStore | MaskedScatter => {
                args.len() == 3
                    && t.is_void()
                    && ty(1).scalar().is_ptr()
                    && ty(1).is_vec() == (n == MaskedScatter)
                    && ty(2).scalar() == Ty::I1
                    && ty(2).lanes() == ty(0).lanes()
            }
            Assume => args.len() == 1 && ty(0) == Ty::I1,
            LifetimeStart | LifetimeEnd | VaStart | VaEnd | StackRestore => args.len() == 1 && ty(0).is_ptr() && t.is_void(),
            NoAliasScope => args.len() == 1 && ty(0) == Ty::I64 && t.is_void(),
            VaCopy => args.len() == 2 && ty(0).is_ptr() && ty(1).is_ptr() && t.is_void(),
            Trap | DebugTrap | StackSave | ReadCycleCounter => args.is_empty(),
            _ => true,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// b0 -> {b1, b2} -> b3 with a phi. Values: 0 the parameter, then one per line.
    fn diamond() -> (Ctx, Func) {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { ret: Ty::I32, params: [Ty::I32].into(), ..Default::default() });
        let name = ctx.str(b"f");
        let s = ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE }));
        let mut f = Func::new(&ctx, s, sig);
        let b: Vec<Block> = (0..4).map(|_| f.add_block()).collect();
        let k = f.iconst(Ty::I32, 7);
        let c = f.push(b[0], Inst::icmp(IPred::Eq, Val(0), k));
        f.push(b[0], Inst::cond_br(c, b[1], b[2]));
        let x = f.push(b[1], Inst::bin(Op::Add, Ty::I32, Val(0), k));
        f.push(b[1], Inst::br(b[3]));
        f.push(b[2], Inst::br(b[3]));
        let p = f.phi(Ty::I32, &[(x, b[1]), (k, b[2])]);
        let p = f.push(b[3], p);
        f.push(b[3], Inst::ret(p));
        (ctx, f)
    }

    #[test]
    fn accepts_and_refuses() {
        let (ctx, f) = diamond();
        verify_func(&ctx, &f).unwrap();
        let (c, x, p) = (Val(2), Val(4), Val(7));
        let fails = |what: &str, change: &dyn Fn(&mut Func)| {
            let mut g = f.clone();
            change(&mut g);
            let e = verify_func(&ctx, &g).expect_err(what);
            assert!(e.contains(what), "{e}");
        };
        fails("every path", &|g| g.map_operands(g.term(Block(3)), |_| x));
        fails("every path", &|g| {
            g.insert_before(x, Inst::un(Op::Freeze, Ty::I32, x));
        });
        fails("wrong types", &|g| g.inst_mut(x).ty = Ty::I64);
        fails("removed", &|g| g.remove(x));
        fails("terminator", &|g| g.remove(g.term(Block(1))));
        fails("b2 is empty", &|g| g.remove(g.term(Block(2))));
        fails("no value for predecessor b2", &|g| g.remove_phi_pred(Block(3), Block(2), true));
        fails("not a predecessor", &|g| {
            let mut i = g.phi(Ty::I32, &[(x, Block(1)), (Val(1), Block(2)), (Val(1), Block(0))]);
            std::mem::swap(g.inst_mut(p), &mut i);
        });
        fails("previous", &|g| g.links[p.ix()].prev = c);
        fails("layout", &|g| g.layout.truncate(3));
        fails("extra", &|g| g.extra.truncate(2));
        fails("phi after", &|g| {
            g.insert_before(p, Inst::bin(Op::Add, Ty::I32, Val(0), Val(0)));
        });
        let m = Module { ctx, funcs: vec![f] };
        verify(&m).unwrap();
    }
}
