//! The innermost-loop vectorizer. The original loop stays, for what is left at the end and for when a run-time check fails.
use crate::cost::{Arg, Cost, NEVER, Shape};
use crate::dep::{Acc, Pair, accesses, first_hit, pair};
use crate::emit::{Copy4, Gen, Group, LANES, VECTOR, Way};
use crate::lift::{Item, Kind, NOR, Nest, OUT, R};
use crate::mem::Mem;
use crate::poly::{Atom, Poly, Polys};
use crate::slp::const_vector;
use zeus_ir::util::{Map, Set};
use zeus_ir::{Block, Ctx, Feat, Fl, Func, IPred, Inst, Intrinsic, Mem as Access, Op, Ty, Val};

/// What a recurrence is, when its iterations can run side by side.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Sort {
    /// Terms put together in any order.
    Sum,
    /// What some value was at the iteration before.
    Before,
    /// A counter, noted when a condition held: its last note. Done as a maximum; no note is the smallest number.
    Last,
    /// Sum of products of 16-bit numbers: one instruction multiplies and adds two by two (pmaddwd).
    Dot(R, R),
    /// Sum of bytes, or of distances between bytes: eight by eight (psadbw).
    Bytes(R, R),
}

impl Sort {
    /// Type of the lanes it is added in, and how many iterations each one takes.
    pub fn lanes(&self, ty: Ty) -> (Ty, u32) {
        match self {
            Sort::Dot(..) => (Ty::I32, 2),
            Sort::Bytes(..) => (Ty::I64, 8),
            _ => (ty, 1),
        }
    }
    /// Its operands fill registers exactly with that many iterations.
    fn fits(&self, vf: u32, width: u32) -> bool {
        let bits = match self {
            Sort::Dot(..) => vf * 16,
            Sort::Bytes(..) => vf * 8,
            _ => return true,
        };
        bits == 128 || bits == 256 && width == 256
    }
}

/// How the partial results of a recurrence are put together.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Red {
    pub sort: Sort,
    pub op: Op,
    /// Intrinsic, when `op` is Intrin.
    pub sub: u16,
    pub flags: Fl,
}

impl Red {
    /// What leaves the other operand alone.
    pub fn neutral(&self, f: &mut Func, ty: Ty) -> Option<Val> {
        Some(match self.op {
            Op::Add | Op::Or | Op::Xor => f.iconst(ty, 0),
            Op::Mul => f.iconst(ty, 1),
            Op::And => f.iconst(ty, u64::MAX),
            Op::FAdd => f.fconst(ty, 1 << (ty.bits() - 1)),
            Op::FMul => f.fconst(ty, if ty == Ty::F32 { 1f32.to_bits() as u64 } else { 1f64.to_bits() }),
            _ if self.sort == Sort::Last => f.iconst(ty, 1 << (ty.bits() - 1)),
            _ => return None,
        })
    }
    pub fn across(&self) -> Intrinsic {
        use Intrinsic::*;
        match self.op {
            Op::Add => ReduceAdd,
            Op::Or => ReduceOr,
            Op::Xor => ReduceXor,
            Op::Mul => ReduceMul,
            Op::And => ReduceAnd,
            Op::FAdd => ReduceFAdd,
            Op::FMul => ReduceFMul,
            _ => match Intrinsic::from(self.sub) {
                SMin => ReduceSMin,
                SMax => ReduceSMax,
                UMin => ReduceUMin,
                UMax => ReduceUMax,
                MinNum | MinimumNum => ReduceFMin,
                MaxNum | MaximumNum => ReduceFMax,
                Minimum => ReduceFMinimum,
                _ => ReduceFMaximum,
            },
        }
    }
    pub fn latency(&self, ty: Ty) -> i32 {
        match self.op {
            _ if matches!(self.sort, Sort::Before | Sort::Last) => 1,
            Op::FAdd | Op::FMul => 4,
            Op::Mul => if ty.bits() == 32 { 8 } else { 4 },
            Op::Intrin if ty.is_float() => 4,
            _ => 1,
        }
    }
}

/// Nodes of a loop in program order (inner loops left out).
pub fn body(nest: &Nest, l: u32) -> Vec<u32> {
    nest.loops[l as usize].items.iter().filter_map(|i| if let Item::Node(n) = i { Some(*n) } else { None }).collect()
}

/// Is recurrence `k` of `l` one whose terms can come in any order?
pub fn reduction(nest: &Nest, l: u32, k: usize, nodes: &[u32]) -> Option<Red> {
    let lp = &nest.loops[l as usize];
    let rec = &lp.recs[k];
    if rec.next & OUT != 0 {
        return None;
    }
    let mut dep: Map<u32, u32> = Map::default();
    dep.insert(rec.node, 0);
    let mut uses: Map<u32, u32> = Map::default();
    for &id in nodes {
        let n = &nest.nodes[id as usize];
        let mut hit = false;
        for &a in &n.args {
            if a & OUT == 0 && !matches!(n.kind, Kind::Rec | Kind::Out) && dep.contains_key(&a) {
                hit = true;
                *uses.entry(a).or_default() += 1;
            }
        }
        if n.pred & OUT == 0 && dep.contains_key(&n.pred) {
            return None;
        }
        if hit {
            if matches!(n.kind, Kind::Load | Kind::Store | Kind::Affine) {
                return None;
            }
            dep.insert(id, 0);
        }
    }
    if !dep.contains_key(&rec.next) || rec.next == rec.node {
        return None;
    }
    let mut red: Option<Red> = None;
    let mut seen: Vec<u32> = Vec::new();
    // Walks from the value of the next iteration down to the recurrence.
    let mut at = rec.next;
    while at != rec.node {
        seen.push(at);
        let n = &nest.nodes[at as usize];
        let on = |i: usize| n.args[i] & OUT == 0 && dep.contains_key(&n.args[i]);
        let (op, sub, prev) = match n.op {
            Op::Add | Op::Mul | Op::And | Op::Or | Op::Xor | Op::FAdd | Op::FMul => {
                if on(0) == on(1) || n.src.is_none() {
                    return None;
                }
                (n.op, 0, n.args[on(1) as usize])
            }
            Op::Sub | Op::FSub if on(0) && !on(1) => (if n.op == Op::Sub { Op::Add } else { Op::FAdd }, 0, n.args[0]),
            Op::Intrin => match Intrinsic::from(n.sub) {
                i @ (Intrinsic::SMin
                | Intrinsic::SMax
                | Intrinsic::UMin
                | Intrinsic::UMax
                | Intrinsic::MinimumNum
                | Intrinsic::MaximumNum
                | Intrinsic::Minimum
                | Intrinsic::Maximum)
                    if on(0) != on(1) =>
                {
                    (Op::Intrin, i as u16, n.args[on(1) as usize])
                }
                i @ (Intrinsic::MinNum | Intrinsic::MaxNum) if on(0) != on(1) && n.flags.has(Fl::NNAN | Fl::NSZ) => {
                    (Op::Intrin, i as u16, n.args[on(1) as usize])
                }
                Intrinsic::FMulAdd if on(2) && !on(0) && !on(1) => (Op::FAdd, 0, n.args[2]),
                _ => return None,
            },
            Op::Select if !on(0) && on(1) && on(2) => {
                // One arm goes through an operation, the other one skips it.
                let (a, b) = (n.args[1], n.args[2]);
                let through = |x: u32, y: u32| nest.nodes[x as usize].kind == Kind::Op && nest.nodes[x as usize].args.contains(&y);
                let (x, prev) = if through(a, b) {
                    (a, b)
                } else if through(b, a) {
                    (b, a)
                } else {
                    return None;
                };
                *uses.get_mut(&prev)? -= 1;
                at = x;
                continue;
            }
            _ => return None,
        };
        let mut flags = n.flags;
        if n.ty.is_float() && op != Op::Intrin {
            if !flags.has(Fl::REASSOC) {
                return None;
            }
        } else if op != Op::Intrin {
            flags = Fl::NONE;
        }
        match &mut red {
            None => red = Some(Red { sort: Sort::Sum, op, sub, flags }),
            Some(r) if r.op == op && r.sub == sub => r.flags = Fl(r.flags.0 & flags.0),
            _ => return None,
        }
        at = prev;
    }
    seen.push(rec.node);
    // Nothing else looks at the partial results.
    if dep.keys().any(|d| !seen.contains(d)) {
        return None;
    }
    for &s in &seen {
        if s != rec.next && uses.get(&s).copied().unwrap_or(0) != 1 {
            return None;
        }
    }
    if uses.get(&rec.next).copied().unwrap_or(0) != 0
        || nest.lives.iter().any(|v| v.node & OUT == 0 && nest.nodes[v.node as usize].kind != Kind::Out && dep.contains_key(&v.node))
        || lp.recs.iter().enumerate().any(|(j, r)| j != k && r.next & OUT == 0 && dep.contains_key(&r.next))
    {
        return None;
    }
    // Addresses do not appear in `uses`.
    for &id in nodes {
        let n = &nest.nodes[id as usize];
        if n.poly != u32::MAX && poly_nodes(nest, n.poly).iter().any(|a| dep.contains_key(a)) {
            return None;
        }
    }
    red
}

/// Sums that have an instruction of their own. Adds the nodes it takes.
fn special_sum(f: &Func, nest: &mut Nest, l: u32, k: usize, red: Red) -> Red {
    let rec = &nest.loops[l as usize].recs[k];
    let (next, node) = (rec.next, rec.node);
    let Some(n) = nest.node(next).copied() else { return red };
    if red.op != Op::Add || red.sort != Sort::Sum || n.op != Op::Add || n.ty != Ty::I32 && n.ty != Ty::I64 {
        return red;
    }
    let term = if n.args[0] == node { n.args[1] } else if n.args[1] == node { n.args[0] } else { return red };
    let ty_of = |nest: &Nest, r: R| crate::lift::outer(r).map_or_else(|| nest.nodes[r as usize].ty, |v| f.ty(v));
    let varies = |nest: &Nest, r: R| nest.node(r).is_some_and(|n| n.vary >> l & 1 != 0);
    let Some(t) = nest.node(term).copied().filter(|t| t.kind == Kind::Op) else { return red };
    let bytes = |nest: &Nest, r: R| {
        let n = nest.node(r)?;
        (n.kind == Kind::Op && n.op == Op::ZExt && ty_of(nest, n.args[0]) == Ty::I8).then_some(n.args[0])
    };
    // Bytes, and distances between bytes.
    if let Some(a) = bytes(nest, term) {
        let zero = nest.constant(Ty::I8, 0);
        return Red { sort: Sort::Bytes(a, zero), ..red };
    }
    let inner = if t.op == Op::ZExt || t.op == Op::SExt { nest.node(t.args[0]).copied().unwrap_or(t) } else { t };
    if inner.op == Op::Intrin
        && Intrinsic::from(inner.sub) == Intrinsic::Abs
        && let Some(d) = nest.node(inner.args[0]).filter(|d| d.kind == Kind::Op && d.op == Op::Sub)
        && let (Some(a), Some(b)) = (bytes(nest, d.args[0]), bytes(nest, d.args[1]))
    {
        return Red { sort: Sort::Bytes(a, b), ..red };
    }
    if n.ty != Ty::I32 {
        return red;
    }
    // Products of numbers that fit in 16 bits with their sign.
    let short = |nest: &mut Nest, r: R| -> Option<R> {
        let c = match crate::lift::outer(r) {
            Some(v) => f.as_sconst(v),
            None => (nest.nodes[r as usize].kind == Kind::Affine).then(|| nest.poly(&nest.nodes[r as usize]).as_const()).flatten(),
        };
        if let Some(c) = c {
            return (i16::MIN as i64..=i16::MAX as i64).contains(&c).then(|| nest.constant(Ty::I16, c));
        }
        let n = nest.node(r).copied().filter(|n| n.kind == Kind::Op && matches!(n.op, Op::SExt | Op::ZExt))?;
        match (n.op, ty_of(nest, n.args[0])) {
            (Op::SExt, Ty::I16) => Some(n.args[0]),
            (_, Ty::I8) => {
                nest.nodes.push(crate::lift::Node { ty: Ty::I16, flags: Fl::NONE, ..n });
                Some(nest.nodes.len() as u32 - 1)
            }
            _ => None,
        }
    };
    if t.op == Op::Mul && (varies(nest, t.args[0]) || varies(nest, t.args[1])) {
        if let (Some(a), Some(b)) = (short(nest, t.args[0]), short(nest, t.args[1])) {
            return Red { sort: Sort::Dot(a, b), ..red };
        }
    } else if t.op == Op::SExt && ty_of(nest, t.args[0]) == Ty::I16 {
        let one = nest.constant(Ty::I16, 1);
        return Red { sort: Sort::Dot(t.args[0], one), ..red };
    }
    red
}

/// Recurrence `k` of `l`, not a reduction: the value something had one iteration before, or the last counter noted?
fn carried(nest: &Nest, l: u32, k: usize, nodes: &[u32]) -> Option<Red> {
    let lp = &nest.loops[l as usize];
    let rec = &lp.recs[k];
    if rec.last {
        return None;
    }
    // Does `r` depend on the recurrence, maybe through others?
    fn depends(nest: &Nest, lp: &crate::lift::LoopN, r: R, on: u32, seen: &mut Vec<u32>) -> bool {
        if r == on {
            return true;
        }
        let Some(n) = nest.node(r) else { return false };
        if seen.contains(&r) {
            return false;
        }
        seen.push(r);
        let atoms = if n.poly != u32::MAX { poly_nodes(nest, n.poly) } else { &[] };
        match n.kind {
            Kind::Rec => depends(nest, lp, lp.recs[n.args[0] as usize].next, on, seen),
            _ => {
                n.args.iter().any(|&a| a != NOR && depends(nest, lp, a, on, seen))
                    || n.pred != NOR && depends(nest, lp, n.pred, on, seen)
                    || atoms.iter().any(|&a| depends(nest, lp, a, on, seen))
            }
        }
    }
    let plain = Red { sort: Sort::Before, op: Op::Phi, sub: 0, flags: Fl::NONE };
    if !depends(nest, lp, rec.next, rec.node, &mut Vec::new()) {
        return Some(plain);
    }
    let n = *nest.node(rec.next)?;
    if n.op != Op::Select || n.kind != Kind::Op || !matches!(n.ty, Ty::I32 | Ty::I64) {
        return None;
    }
    let x = if n.args[2] == rec.node { n.args[1] } else if n.args[1] == rec.node { n.args[2] } else { return None };
    let v = nest.node(x).filter(|v| v.kind == Kind::Affine)?;
    let (step, start) = nest.poly(v).split(lp.atom)?;
    let (step, start) = (step.as_const()?, start.as_const()?);
    // Nobody else looks at it, and what is noted grows.
    let users = nodes.iter().filter(|&&m| {
        let m = &nest.nodes[m as usize];
        m.args.contains(&rec.node) && !matches!(m.kind, Kind::Rec | Kind::Out) || m.pred == rec.node || m.poly != u32::MAX && poly_nodes(nest, m.poly).contains(&rec.node)
    });
    let quiet = users.count() == 1
        && !lp.recs.iter().enumerate().any(|(j, r)| j != k && (r.next == rec.node || r.next == rec.next))
        && !nest.lives.iter().any(|v| v.node == rec.node || v.node == rec.next)
        && !nodes.iter().any(|&m| nest.nodes[m as usize].args.contains(&rec.next) && !matches!(nest.nodes[m as usize].kind, Kind::Rec | Kind::Out))
        && !depends(nest, lp, n.args[0], rec.node, &mut Vec::new());
    // It stays below the top: by its type when it cannot wrap, or because something is read at least as fast through memory.
    let walks = nodes.iter().any(|&m| {
        let m = &nest.nodes[m as usize];
        matches!(m.kind, Kind::Load | Kind::Store)
            && m.pred == NOR
            && nest.poly(m).split(lp.atom).and_then(|(c, _)| c.as_const()).is_some_and(|c| c.abs() >= step)
    });
    let grows = step > 0 && start.abs() < 1 << 30 && (v.flags.has(Fl::NSW) || n.ty == Ty::I64 && walks);
    (quiet && grows).then_some(Red { sort: Sort::Last, op: Op::Intrin, sub: Intrinsic::SMax as u16, flags: Fl::NONE })
}

/// Nodes named by the atoms of a polynomial. The map from atoms is filled when lifting ends.
pub fn poly_nodes(nest: &Nest, p: u32) -> &[u32] {
    &nest.poly_nodes[p as usize]
}

/// A table: is this address made from something that loop `l` reads?
fn at_loaded(nest: &Nest, l: u32, address: u32) -> bool {
    let (mut todo, mut seen) = (poly_nodes(nest, address).to_vec(), Set::default());
    while let Some(x) = todo.pop() {
        let Some(n) = nest.node(x).filter(|n| n.vary >> l & 1 != 0 && seen.insert(x)) else { continue };
        if n.kind == Kind::Load {
            return true;
        }
        todo.extend(n.args.iter().copied().filter(|&a| a != NOR));
        if n.poly != u32::MAX {
            todo.extend(poly_nodes(nest, n.poly));
        }
    }
    false
}

/// Of two accesses to one place, the one whose alias information is true of both. None: they say different things.
pub fn either_source(f: &Func, a: Val, b: Val) -> Option<Val> {
    let (x, y) = (f.inst(a).c, f.inst(b).c);
    if x == 0 {
        return Some(a);
    }
    (y == 0 || f.alias[x as usize - 1] == f.alias[y as usize - 1]).then_some(b)
}

/// Accesses of which the range is compared at run time.
#[derive(Clone, Debug)]
pub struct Span {
    pub base: Poly,
    pub coef: i64,
    pub lo: i64,
    pub hi: i64,
}

/// A test before the loop.
#[derive(Clone, Debug)]
pub enum Check {
    /// This difference must not fall strictly between the two bounds.
    Near(Poly, i64, i64),
    /// These ranges, over the whole loop, must not meet.
    Far(Span, Span),
}

pub struct Plan {
    pub l: u32,
    pub vf: u32,
    pub uf: u32,
    /// Second loop, for what the first one leaves: its lanes. 0: none.
    pub tail: u32,
    pub reds: Vec<Red>,
    pub ways: Map<u32, Way>,
    pub groups: Vec<Group>,
    pub checks: Vec<Check>,
    /// The last iteration must stay scalar.
    pub gap: bool,
    pub need: Vec<u8>,
    pub nodes: Vec<u32>,
    /// Cost of one iteration, in half micro-operations: vectorized, and as it was.
    pub each: f64,
    pub scalar: i32,
}

pub struct Leaf<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a Func,
    pub polys: &'a Polys,
    pub mem: &'a mut Mem,
    pub cost: Cost,
    /// Where the loop is, to tell how often its conditional parts run.
    pub(crate) graph: Option<&'a crate::Graph>,
}

/// Overlaps tested before a loop: always fine up to `FEW_CHECKS`. More, up to `MAX_CHECKS`, when a loop of `USUAL_TURNS` iterations gains
/// four times what they cost.
const FEW_CHECKS: usize = 12;
const MAX_CHECKS: usize = 80;
const USUAL_TURNS: f64 = 32.0;
const CHECK_COST: f64 = 10.0;
/// Tenths of the scalar cost that a loop may keep when it reads a table, lane by lane. susan's smoothing, 15 turns around a table: 0.68 on
/// paper, and 17 % slower than without vectors.
const SINGLE_GAIN: f64 = 6.0;

pub fn why(what: &str) {
    if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
        eprintln!("  nest: {what}");
    }
}

impl Leaf<'_> {
    pub fn plan(&mut self, nest: &mut Nest, l: u32) -> Option<Plan> {
        let mut nodes = body(nest, l);
        let lp = &nest.loops[l as usize];
        if lp.trip.exact.is_some_and(|n| n < 4) {
            return None;
        }
        let mut reds = Vec::new();
        for k in 0..lp.recs.len() {
            match reduction(nest, l, k, &nodes).or_else(|| carried(nest, l, k, &nodes)) {
                Some(r) => reds.push(r),
                None => {
                    why("a recurrence is not a reduction");
                    return None;
                }
            }
        }
        let most = nest.loops[l as usize].trip.exact.map(|n| n as i64);
        self.merge_arms(nest, l, &mut nodes, most);
        if reds.iter().any(|r| r.sort == Sort::Before) && !self.bring_forward(nest, l, &reds, &mut nodes, most) {
            why("a value carried to the next iteration is made too late");
            return None;
        }
        let accs = accesses(self.f, nest, self.polys, l, &nodes);
        if accs.is_empty() {
            return None;
        }
        // Dependences.
        let mut width = i64::MAX;
        let mut checks: Vec<(usize, usize)> = Vec::new();
        for (j, b) in accs.iter().enumerate() {
            for (i, a) in accs[..j].iter().enumerate() {
                if !a.write && !b.write {
                    continue;
                }
                match pair(self.ctx, self.f, self.mem, nest.scoped, most, a, b) {
                    Pair::Free => {}
                    Pair::Under(k) => {
                        width = width.min(k);
                    }
                    Pair::Check => checks.push((i, j)),
                    Pair::No => {
                        why("accesses may meet");
                        return None;
                    }
                }
            }
        }
        if width < 2 {
            why("iterations depend on each other");
            return None;
        }
        // Conditional loads that are known to be fine: the same place is read or written anyway.
        for a in accs.iter().filter(|a| a.pred != NOR && !a.write) {
            let sure = accs.iter().filter(|b| b.pred == NOR && b.size >= a.size && b.rest == a.rest && b.coef == a.coef);
            // Its own alignment was only promised under its condition.
            if let Some(align) = sure.map(|b| nest.nodes[b.node as usize].align()).max() {
                let n = &mut nest.nodes[a.node as usize];
                (n.pred, n.sub) = (NOR, Access::plain(align).pack());
            }
        }
        let bit = 1u32 << l;
        let mut fixed = false;
        for (i, a) in accs.iter().enumerate() {
            let still = a.coef.as_ref().and_then(|c| c.as_const()) == Some(0) && !a.write && nest.nodes[a.node as usize].pred == NOR;
            // Stores that would change it are either apart or checked to be.
            if still
                && accs.iter().enumerate().all(|(j, b)| {
                    !b.write
                        || checks.contains(&(i.min(j), i.max(j)))
                        || if i < j { pair(self.ctx, self.f, self.mem, nest.scoped, most, a, b) == Pair::Free } else { crate::dep::apart(self.ctx, self.f, self.mem, nest.scoped, most, a, b) }
                })
            {
                nest.nodes[a.node as usize].vary &= !bit;
                fixed = true;
            }
        }
        if fixed {
            nest.refresh(&nodes);
        }
        let accs = accesses(self.f, nest, self.polys, l, &nodes);
        let scalar = self.scalar_cost(nest, l, &nodes, &reds);
        crate::narrow::run(self.f, nest, l, &nodes);
        self.masked_sums(nest, l, &nodes, &reds);
        for k in 0..reds.len() {
            reds[k] = special_sum(self.f, nest, l, k, reds[k]);
        }

        for &(i, j) in &checks {
            if [i, j].iter().any(|&k| accs[k].coef.as_ref().and_then(|c| c.as_const()).is_none()) {
                why("a stride is not constant");
                return None;
            }
        }

        // The best number of lanes.
        let small = accs.iter().map(|a| a.size as u32 * 8).min().unwrap().max(8);
        let mut found: Vec<(i32, Plan)> = Vec::new();
        let mut vf = 2;
        while vf <= self.cost.width() / small && vf as i64 <= width && nest.loops[l as usize].trip.exact.is_none_or(|n| n >= vf as u64) {
            let mut p = Plan {
                l,
                vf,
                uf: 1,
                tail: 0,
                reds: reds
                    .iter()
                    .map(|r| if r.sort.fits(vf, self.cost.width()) { *r } else { Red { sort: Sort::Sum, ..*r } })
                    .collect(),
                ways: Map::default(),
                groups: Vec::new(),
                checks: Vec::new(),
                gap: false,
                need: Vec::new(),
                nodes: nodes.clone(),
                each: 0.0,
                scalar,
            };
            self.arrange(nest, &accs, &checks, &mut p, width);
            self.mark(nest, &accs, &mut p);
            let c = self.vector_cost(nest, &p);
            let wait = waits(nest, &accs, &p);
            p.uf = self.parts(nest, l, &reds, p.vf, width, c, wait > MASKED_WAIT);
            if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
                eprintln!("  nest: {vf} lanes x{} cost {c} + {wait}, scalar {scalar} (x{vf} = {})", p.uf, scalar * vf as i32);
            }
            if c < NEVER {
                // Per 64 iterations, to compare. All the parts of one turn wait together.
                let mut c = c as f64 + wait as f64 / p.uf as f64;
                if let Some(n) = nest.loops[l as usize].trip.exact.filter(|&n| n <= 64) {
                    c = self.whole(nest, &p, c, n) * vf as f64 / n as f64;
                }
                let per = (c * 64.0 / vf as f64).round() as i32;
                p.each = c / vf as f64;
                found.push((per, p));
            }
            vf *= 2;
        }
        // The cheapest. With a count that nobody knows, many lanes must bring something clear, or the fewest that come close are taken, from 4 on: a
        // loop of 15 turns never gets to the 16th.
        let least = found.iter().map(|x| x.0).min()?;
        let close = if nest.loops[l as usize].trip.exact.is_some() { least } else { least + least / 5 };
        let (best_cost, mut p) = found.into_iter().find(|x| x.0 <= if x.1.vf < 4 { least } else { close })?;
        // A short loop left alone is unrolled whole: nothing to count.
        let ops = nodes.iter().filter(|&&n| nest.nodes[n as usize].vary >> l & 1 != 0).count() as u64;
        let gone = nest.loops[l as usize].trip.exact.is_some_and(|n| n * ops <= 200);
        let scalar = if gone { (scalar - 3).max(1) } else { scalar };
        if best_cost * 10 > scalar * 64 * 9 {
            why("no gain");
            return None;
        }
        // Lanes put in one by one go through one or two ports, and a short loop pays for its way in: such a loop must gain more than on paper.
        let single = |x: (&u32, &Way)| {
            let n = &nest.nodes[*x.0 as usize];
            *x.1 == Way::Each && n.kind == Kind::Load && p.need[*x.0 as usize] & VECTOR != 0 && at_loaded(nest, l, n.poly)
        };
        if nest.loops[l as usize].trip.exact.is_none() && p.each * 10.0 > scalar as f64 * SINGLE_GAIN && p.ways.iter().any(single) {
            why("a table read lane by lane, for little");
            return None;
        }
        let uf = p.uf;
        p.tail = if uf > 1 {
            p.vf
        } else if p.vf >= 16 && p.reds.iter().all(|r| !matches!(r.sort, Sort::Dot(..) | Sort::Bytes(..))) {
            p.vf / 2
        } else {
            0
        };
        if let Some(n) = nest.loops[l as usize].trip.exact {
            let left = (n - p.gap as u64) % (uf * p.vf) as u64;
            if left < p.tail as u64 {
                p.tail = 0;
            }
        }
        p.checks = self.checks(nest, &accs, &checks, &p)?;
        Some(p)
    }

    /// Cost of `n` iterations, all of them: `one` for each vector, then the sums across, then what is left by the original loop.
    fn whole(&self, nest: &Nest, p: &Plan, one: f64, n: u64) -> f64 {
        let vectors = (n - p.gap as u64) / p.vf as u64;
        let left = n - vectors * p.vf as u64;
        let mut c = vectors as f64 * one + left as f64 * p.scalar as f64;
        for (r, x) in p.reds.iter().zip(&nest.loops[p.l as usize].recs) {
            let ty = nest.nodes[x.node as usize].ty;
            let (elt, by) = r.sort.lanes(ty);
            let add = Shape { op: if elt.is_float() { Op::FAdd } else { Op::Add }, sub: 0, ty: elt, from: elt, n: p.vf / by, arg: Arg::Any };
            c += match r.sort {
                Sort::Before => self.cost.extract(ty, p.vf - 1, p.vf),
                _ => self.cost.reduce(self.cost.op(add), elt, p.vf / by),
            } as f64;
        }
        c
    }

    /// Several vectors at a time: to fill the ports, to hide the latency of sums, and to wait once for all (`waits`). `one`: cost of
    /// one of them.
    #[allow(clippy::too_many_arguments)]
    fn parts(&self, nest: &Nest, l: u32, reds: &[Red], vf: u32, width: i64, one: i32, wait: bool) -> u32 {
        let lp = &nest.loops[l as usize];
        let slow = reds.iter().zip(&lp.recs).map(|(r, x)| r.latency(nest.nodes[x.node as usize].ty)).max().unwrap_or(0);
        let mut uf = if slow > 1 { 60 / one.max(1) } else { 56 / one.max(1) }.clamp(1, if slow > 1 { 8 } else { 4 }) as u32;
        if wait && one < 120 {
            uf = uf.max(4);
        }
        // A register per sum and per part.
        let recs = reds.len().max(1) as u32;
        uf = uf.min(12 / recs).max(1);
        uf = 1 << uf.ilog2();
        while uf > 1 && ((uf * vf) as i64 > width || lp.trip.exact.is_some_and(|n| (uf * vf) as u64 > n)) {
            uf /= 2;
        }
        uf
    }

    /// `c ? sum + x : sum` is `sum + (c ? x : 0)`, and a blend with zero is a mere `and`.
    fn masked_sums(&self, nest: &mut Nest, l: u32, nodes: &[u32], reds: &[Red]) {
        for &id in nodes {
            let n = nest.nodes[id as usize];
            if n.op != Op::Select || n.kind != Kind::Op || n.vary >> l & 1 == 0 {
                continue;
            }
            for flip in [false, true] {
                let (t, e) = if flip { (n.args[2], n.args[1]) } else { (n.args[1], n.args[2]) };
                let (Some(x), true) = (nest.node(t).copied(), e & OUT == 0) else { continue };
                // The sum so far on one side, one more term on the other one.
                let sum = matches!(x.op, Op::Add | Op::Or | Op::Xor | Op::Sub | Op::FAdd | Op::FSub) && x.kind == Kind::Op;
                let k = x.args.iter().position(|&a| a == e);
                let reduced = nest.loops[l as usize].recs.iter().any(|r| r.next == id) && !reds.is_empty();
                let Some(k) = k.filter(|&k| sum && reduced && (k == 0 || !matches!(x.op, Op::Sub | Op::FSub)) && x.args[1 - k] != e) else {
                    continue;
                };
                let term = x.args[1 - k];
                let zero = if x.ty.is_float() { if x.op == Op::FAdd { 1u64 << (x.ty.bits() - 1) } else { 0 } } else { 0 };
                // Only plain zero is cheap.
                if zero != 0 {
                    continue;
                }
                let zero = nest.constant(x.ty, 0);
                let args = if flip { [n.args[0], zero, term] } else { [n.args[0], term, zero] };
                nest.nodes.push(crate::lift::Node { op: Op::Select, args, src: n.src, flags: Fl::NONE, ..n });
                let pick = nest.nodes.len() as u32 - 1;
                let mut args = x.args;
                args[1 - k] = pick;
                nest.nodes[id as usize] = crate::lift::Node { args, vary: n.vary, flags: x.flags, src: x.src, ..x };
                nest.nodes[id as usize].flags = if x.ty.is_float() { x.flags } else { Fl::NONE };
                break;
            }
        }
    }

    /// What to compare at run time so that groups of `vf * uf` iterations are safe.
    fn checks(&self, nest: &Nest, accs: &[Acc], pairs: &[(usize, usize)], p: &Plan) -> Option<Vec<Check>> {
        let w = (p.vf * p.uf) as i64;
        let coef = |a: &Acc| a.coef.as_ref().and_then(|c| c.as_const()).unwrap();
        let base = |a: &Acc| Poly { k: 0, terms: a.rest.terms.clone() };
        let mut near: Vec<(Poly, i64, i64)> = Vec::new();
        let mut spans: Vec<Span> = Vec::new();
        let mut far: Vec<(usize, usize)> = Vec::new();
        for &(i, j) in pairs {
            let (a, b) = (&accs[i], &accs[j]);
            if coef(a) == coef(b) && coef(a) != 0 {
                let c = coef(a);
                let moved = [a, b].iter().any(|x| matches!(p.ways.get(&x.node), Some(Way::Group(..))));
                // `b` at some iteration, `a` from 1 to w - 1 later (either way if one of them moves in the body).
                let steps = if moved { [c * (1 - w), c * (w - 1)] } else { [c, c * (w - 1)] };
                let k = a.rest.k - b.rest.k;
                let (mut lo, mut hi) = (-a.size - steps[0].max(steps[1]) - k, b.size - steps[0].min(steps[1]) - k);
                let mut d = base(a).sub(&base(b));
                // The same two arrays the other way round.
                if let Some(o) = near.iter_mut().find(|n| n.0 == d.scale(-1)) {
                    d = o.0.clone();
                    (lo, hi) = (-hi, -lo);
                }
                match near.iter_mut().find(|n| n.0 == d) {
                    Some(n) => (n.1, n.2) = (n.1.min(lo), n.2.max(hi)),
                    None => near.push((d, lo, hi)),
                }
                continue;
            }
            let mut span = |a: &Acc| {
                let (b, c) = (base(a), coef(a));
                if let Some(i) = spans.iter().position(|s| s.coef == c && s.base == b) {
                    let s = &mut spans[i];
                    (s.lo, s.hi) = (s.lo.min(a.rest.k), s.hi.max(a.rest.k + a.size));
                    return i;
                }
                spans.push(Span { base: b, coef: c, lo: a.rest.k, hi: a.rest.k + a.size });
                spans.len() - 1
            };
            let (x, y) = (span(a), span(b));
            if x == y {
                return None;
            }
            if !far.contains(&(x.min(y), x.max(y))) {
                far.push((x.min(y), x.max(y)));
            }
        }
        let turns = nest.loops[p.l as usize].trip.exact.map_or(USUAL_TURNS, |n| n as f64);
        let worth = (p.scalar as f64 - p.each) * turns / (4.0 * CHECK_COST);
        if near.len() + far.len() > FEW_CHECKS.max((worth as usize).min(MAX_CHECKS)) {
            why("too many run-time checks");
            return None;
        }
        let near = near.into_iter().map(|(d, lo, hi)| Check::Near(d, lo, hi));
        Some(near.chain(far.into_iter().map(|(a, b)| Check::Far(spans[a].clone(), spans[b].clone()))).collect())
    }

    /// Stores to one place on both sides of a condition are one store of a chosen value.
    fn merge_arms(&mut self, nest: &mut Nest, l: u32, nodes: &mut Vec<u32>, most: Option<i64>) {
        // A predicate as (what was known already, the condition, negated).
        let split = |nest: &Nest, p: R| {
            let made = |r: R, op: Op| nest.node(r).filter(|n| n.kind == Kind::Op && n.op == op && n.src.is_none()).copied();
            let (around, mut c) = made(p, Op::And).map_or((NOR, p), |n| (n.args[0], n.args[1]));
            let mut not = false;
            for _ in 0..3 {
                if let Some(n) = made(c, Op::Freeze) {
                    c = n.args[0];
                } else if let Some(n) = made(c, Op::Xor) {
                    (c, not) = (n.args[0], !not);
                }
            }
            (around, c, not)
        };
        let mut j = 0;
        while j < nodes.len() {
            let b = nest.nodes[nodes[j] as usize];
            if b.kind == Kind::Store && b.pred != NOR {
                let (rb, cb, nb) = split(nest, b.pred);
                let twin = (0..j).rev().find(|&i| {
                    let a = &nest.nodes[nodes[i] as usize];
                    a.kind == Kind::Store && a.pred != NOR && a.ty == b.ty && nest.poly(a) == nest.poly(&b) && {
                        let (ra, ca, na) = split(nest, a.pred);
                        ra == rb && ca == cb && na != nb
                    }
                });
                if let Some(i) = twin {
                    // The first one moves down to the second one: nothing in between may touch that place.
                    let accs = accesses(self.f, nest, self.polys, l, &nodes[i..j]);
                    let clear = accs[1..].iter().all(|x| crate::dep::apart(self.ctx, self.f, self.mem, nest.scoped, most, &accs[0], x));
                    let a = nest.nodes[nodes[i] as usize];
                    if clear && let Some(src) = either_source(self.f, a.src, b.src) {
                        let args = if nb { [cb, a.args[0], b.args[0]] } else { [cb, b.args[0], a.args[0]] };
                        let vary = args.iter().fold(0, |m, &r| m | nest.node(r).map_or(0, |n| n.vary));
                        nest.nodes.push(crate::lift::Node {
                            kind: Kind::Op,
                            op: Op::Select,
                            flags: Fl::NONE,
                            sub: 0,
                            args,
                            vary,
                            pred: NOR,
                            poly: u32::MAX,
                            ..b
                        });
                        let pick = nest.nodes.len() as u32 - 1;
                        let at = nodes[j];
                        nest.nodes[at as usize].args[0] = pick;
                        // Only what both of them promise is true of the one that is left.
                        let n = &mut nest.nodes[at as usize];
                        (n.pred, n.src, n.sub) = (rb, src, Access::plain(a.align().min(b.align())).pack());
                        nodes.insert(j, pick);
                        // Gone: a value nobody asks for.
                        let first = nodes.remove(i);
                        let n = &mut nest.nodes[first as usize];
                        (n.kind, n.op, n.args, n.pred, n.poly) = (Kind::Op, Op::Nop, [NOR; 3], NOR, u32::MAX);
                    }
                }
            }
            j += 1;
        }
    }

    /// A value carried to the next iteration is wanted there as soon as the group of iterations begins: what it is loaded from comes
    /// first, if no store before it could change that.
    fn bring_forward(&mut self, nest: &Nest, l: u32, reds: &[Red], nodes: &mut Vec<u32>, most: Option<i64>) -> bool {
        let mut early = vec![false; nest.nodes.len()];
        let mut todo: Vec<R> = Vec::new();
        for (r, red) in nest.loops[l as usize].recs.iter().zip(reds) {
            if red.sort == Sort::Before {
                todo.push(r.next);
            }
        }
        while let Some(r) = todo.pop() {
            let Some(n) = nest.node(r) else { continue };
            if std::mem::replace(&mut early[r as usize], true) {
                continue;
            }
            if n.kind != Kind::Rec {
                todo.extend(n.args.iter().filter(|&&a| a != NOR));
            }
            if n.pred != NOR {
                todo.push(n.pred);
            }
            if n.poly != u32::MAX {
                todo.extend(poly_nodes(nest, n.poly));
            }
        }
        let accs = accesses(self.f, nest, self.polys, l, nodes);
        for (j, a) in accs.iter().enumerate() {
            if !a.write && early[a.node as usize] {
                for b in accs[..j].iter().filter(|b| b.write) {
                    if !crate::dep::apart(self.ctx, self.f, self.mem, nest.scoped, most, a, b) {
                        return false;
                    }
                }
            }
        }
        let (first, rest): (Vec<u32>, Vec<u32>) =
            nodes.iter().partition(|&&n| early[n as usize] && nest.nodes[n as usize].kind != Kind::Store);
        *nodes = first.into_iter().chain(rest).collect();
        true
    }

    /// Chooses how each access is made.
    fn arrange(&mut self, nest: &Nest, accs: &[Acc], checks: &[(usize, usize)], p: &mut Plan, width: i64) {
        let bit = 1u32 << p.l;
        let most = nest.loops[p.l as usize].trip.exact.map(|n| n as i64);
        let mut open: Vec<(Vec<usize>, i64)> = Vec::new();
        for (i, a) in accs.iter().enumerate() {
            let n = &nest.nodes[a.node as usize];
            if n.vary & bit == 0 {
                continue;
            }
            let way = match a.coef.as_ref().and_then(|c| c.as_const()) {
                Some(0) => Way::Same,
                Some(c) if c == a.size => Way::Row,
                Some(c) if c == -a.size => Way::Back,
                Some(c) if c > 0 && c % a.size == 0 && c / a.size <= 4 && n.pred == NOR => {
                    // Joins a group it fits in.
                    let k = c;
                    let fits = open.iter_mut().find(|(g, coef)| {
                        let h = &accs[g[0]];
                        *coef == k
                            && h.write == a.write
                            && h.size == a.size
                            && nest.nodes[h.node as usize].ty == n.ty
                            && a.rest.distance(&h.rest).is_some_and(|d| d % a.size == 0)
                            && g.iter().all(|&m| {
                                let d = a.rest.distance(&accs[m].rest).unwrap();
                                d != 0 && d.abs() < k
                            })
                    });
                    match fits {
                        Some(g) => g.0.push(i),
                        None => open.push((vec![i], k)),
                    }
                    Way::Each
                }
                _ => Way::Each,
            };
            p.ways.insert(a.node, way);
        }
        'group: for (mut g, coef) in open {
            let size = accs[g[0]].size;
            let k = (coef / size) as usize;
            let write = accs[g[0]].write;
            if write && g.len() < k {
                continue;
            }
            // Members move to the first load, or to the last store: nothing on the way may meet them.
            let (first, last) = (*g.iter().min().unwrap(), *g.iter().max().unwrap());
            for &m in &g {
                let (from, to) = if write { (m, last) } else { (first, m) };
                for (j, b) in accs.iter().enumerate().take(to + 1).skip(from) {
                    if j == m || g.contains(&j) || !b.write && !write || checks.contains(&(j.min(m), j.max(m))) {
                        continue;
                    }
                    let a = &accs[m];
                    let clear = match (a.rest.distance(&b.rest), &a.coef, &b.coef) {
                        (Some(d), Some(x), Some(y)) if x == y => {
                            // The mover at iteration i, the other one at i + t (for a store) or i - t, t from 0 up.
                            let (c, d) = if write { (-coef, d) } else { (coef, d) };
                            let mut none = !(d < b.size && -d < a.size);
                            none &= first_hit(c, d, a.size, b.size).is_none_or(|t| t >= width.min(1 << 20));
                            none
                        }
                        _ => crate::dep::apart(self.ctx, self.f, self.mem, nest.scoped, most, a, b),
                    };
                    if !clear {
                        continue 'group;
                    }
                }
            }
            g.sort_by_key(|&m| accs[m].rest.k);
            let low = &accs[g[0]];
            let mut members = vec![NOR; k];
            for &m in &g {
                members[((accs[m].rest.k - low.rest.k) / size) as usize] = accs[m].node;
            }
            let grouped = self.group_cost(nest.nodes[low.node as usize].ty, p.vf, &members, write);
            let ty = nest.nodes[low.node as usize].ty;
            if grouped >= g.len() as i32 * self.each_cost(ty, p.vf, write) {
                continue;
            }
            if !write && members[k - 1] == NOR {
                p.gap = true;
            }
            let id = p.groups.len() as u32;
            for (i, &m) in members.iter().enumerate() {
                if m != NOR {
                    p.ways.insert(m, Way::Group(id, i as u32));
                }
            }
            let at = accs[if write { last } else { first }].node;
            // The address of member 0 at iteration 0, plus the counter.
            let start = nest.poly(&nest.nodes[low.node as usize]).clone();
            p.groups.push(Group { members, write, at, start, rolled: false, raw: false });
        }
        for g in 0..p.groups.len() {
            if p.groups[g].write {
                let vals: Vec<R> = p.groups[g].members.iter().map(|&m| nest.nodes[m as usize].args[0]).collect();
                p.groups[g].rolled = self.rolled(nest, p, &vals, 0).is_some();
                if p.groups[g].rolled {
                    let mut used = Vec::new();
                    self.rolled_groups(nest, p, &vals, &mut used);
                    for u in used {
                        p.groups[u as usize].raw = true;
                    }
                }
            }
        }
    }
    /// Can the interleaved values be computed without taking them apart? Then the cost of one vector of them.
    fn rolled(&self, nest: &Nest, p: &Plan, vals: &[R], depth: u32) -> Option<i32> {
        let vary = |r: R| nest.node(r).is_some_and(|n| n.vary >> p.l & 1 != 0);
        if vals.iter().all(|&v| v == vals[0]) {
            let ty = crate::lift::outer(vals[0]).map_or_else(|| nest.nodes[vals[0] as usize].ty, |v| self.f.ty(v));
            return Some(if vary(vals[0]) { self.cost.permute(ty, p.vf) } else { 0 });
        }
        if !vals.iter().any(|&v| vary(v)) {
            return Some(0);
        }
        if depth > 8 || !vals.iter().all(|&v| vary(v)) {
            return None;
        }
        if let Some(&Way::Group(g, _)) = p.ways.get(&vals[0]) {
            let g = &p.groups[g as usize];
            return (!g.write && g.members == vals).then_some(0);
        }
        let first = &nest.nodes[vals[0] as usize];
        if first.kind != Kind::Op || Nest::flag_arg(first) || first.op == Op::Select {
            return None;
        }
        for &v in vals {
            let n = &nest.nodes[v as usize];
            if (n.kind, n.op, n.sub, n.flags, n.ty, n.pred) != (Kind::Op, first.op, first.sub, first.flags, first.ty, NOR) {
                return None;
            }
        }
        // The lanes must stay in step: no change of width.
        if first.op.is_cast() && self.shape(nest, first, 1).from.bits() != first.ty.bits() {
            return None;
        }
        let mut c = self.cost.op(self.shape(nest, first, p.vf));
        for i in 0..3 {
            if first.args[i] != NOR {
                let args: Vec<R> = vals.iter().map(|&v| nest.nodes[v as usize].args[i]).collect();
                c += self.rolled(nest, p, &args, depth + 1)?;
            }
        }
        Some(c)
    }
    fn rolled_groups(&self, nest: &Nest, p: &Plan, vals: &[R], used: &mut Vec<u32>) {
        if vals.iter().all(|&v| v == vals[0]) || !vals.iter().any(|&v| nest.node(v).is_some_and(|n| n.vary >> p.l & 1 != 0)) {
            return;
        }
        if let Some(&Way::Group(g, _)) = p.ways.get(&vals[0]) {
            used.push(g);
            return;
        }
        for i in 0..3 {
            if nest.nodes[vals[0] as usize].args[i] != NOR {
                let args: Vec<R> = vals.iter().map(|&v| nest.nodes[v as usize].args[i]).collect();
                self.rolled_groups(nest, p, &args, used);
            }
        }
    }
    /// What a rolled group needs besides the vectors of other groups.
    fn rolled_needs(&self, nest: &Nest, p: &Plan, vals: &[R], todo: &mut Vec<(R, u8)>) {
        let vary = |r: R| nest.node(r).is_some_and(|n| n.vary >> p.l & 1 != 0);
        if vals.iter().all(|&v| v == vals[0]) || !vals.iter().any(|&v| vary(v)) {
            todo.extend(vals.iter().map(|&v| (v, VECTOR)));
        } else if !p.ways.contains_key(&vals[0]) {
            for i in 0..3 {
                if nest.nodes[vals[0] as usize].args[i] != NOR {
                    let args: Vec<R> = vals.iter().map(|&v| nest.nodes[v as usize].args[i]).collect();
                    self.rolled_needs(nest, p, &args, todo);
                }
            }
        }
    }
    fn group_cost(&self, ty: Ty, vf: u32, members: &[u32], write: bool) -> i32 {
        let k = members.len();
        let piece = vf.min(128 / ty.bits());
        // Vectors, and halves to put together or to take apart.
        let (regs, halves) = (self.cost.regs(ty, vf), (vf / piece) as i32);
        let mesh = if write {
            crate::mesh::join(k, piece)
        } else {
            crate::mesh::split(k, piece, &members.iter().map(|&m| m != NOR).collect::<Vec<_>>())
        };
        let moves = if halves > regs { 2 * halves + 1 } else { 2 * regs };
        k as i32 * moves + regs * mesh.cost(&self.cost, ty.bits())
    }
    fn each_cost(&self, ty: Ty, vf: u32, write: bool) -> i32 {
        (0..vf).map(|i| 3 + if write { self.cost.extract(ty, i, vf) } else { self.cost.insert(ty, i) }).sum()
    }

    /// Which nodes are wanted, and how.
    fn mark(&self, nest: &Nest, accs: &[Acc], p: &mut Plan) {
        p.need = vec![0; nest.nodes.len()];
        let bit = 1u32 << p.l;
        let mut todo: Vec<(R, u8)> = Vec::new();
        for a in accs {
            let n = &nest.nodes[a.node as usize];
            if a.write {
                let way = p.ways.get(&a.node).copied().unwrap_or(Way::Each);
                self.address_needs(nest, n.poly, &mut todo);
                if let Way::Group(g, _) = way
                    && p.groups[g as usize].rolled
                {
                    if p.groups[g as usize].at == a.node {
                        let vals: Vec<R> = p.groups[g as usize].members.iter().map(|&m| nest.nodes[m as usize].args[0]).collect();
                        self.rolled_needs(nest, p, &vals, &mut todo);
                    }
                    continue;
                }
                todo.push((
                    n.args[0],
                    match way {
                        Way::Same => LANES,
                        Way::Each if nest.node(n.args[0]).is_some_and(|v| v.kind == Kind::Load) => LANES,
                        _ => VECTOR,
                    },
                ));
                if n.pred != NOR {
                    todo.push((n.pred, VECTOR));
                }
            }
        }
        for (r, red) in nest.loops[p.l as usize].recs.iter().zip(&p.reds) {
            match red.sort {
                Sort::Dot(a, b) | Sort::Bytes(a, b) => todo.extend([(a, VECTOR), (b, VECTOR)]),
                _ => todo.push((r.next, VECTOR)),
            }
        }
        for v in &nest.lives {
            if v.last && nest.node(v.node).is_some_and(|n| n.kind != Kind::Affine) {
                todo.push((v.node, VECTOR));
            }
        }
        while let Some((r, what)) = todo.pop() {
            let Some(n) = nest.node(r) else { continue };
            let what = if n.vary & bit == 0 { LANES } else { what };
            if p.need[r as usize] & what == what {
                continue;
            }
            p.need[r as usize] |= what;
            match n.kind {
                Kind::Op => {
                    let count = n.args.iter().filter(|&&a| a != NOR).count();
                    for i in 0..count {
                        let flag = Nest::flag_arg(n) && i == count - 1;
                        todo.push((n.args[i], if flag { LANES } else { what }));
                    }
                    if n.pred != NOR {
                        todo.push((n.pred, what));
                    }
                }
                Kind::Load => {
                    if n.pred != NOR {
                        todo.push((n.pred, VECTOR));
                    }
                    self.address_needs(nest, n.poly, &mut todo);
                }
                Kind::Affine => self.address_needs(nest, n.poly, &mut todo),
                _ => {}
            }
        }
        // What is only wanted lane by lane (pointers, indices) is read so, not in a vector to take apart.
        for (id, way) in &mut p.ways {
            if nest.nodes[*id as usize].kind == Kind::Load && p.need[*id as usize] == LANES && matches!(way, Way::Row | Way::Back) {
                *way = Way::Each;
            }
        }
    }
    fn address_needs(&self, nest: &Nest, poly: u32, todo: &mut Vec<(R, u8)>) {
        todo.extend(poly_nodes(nest, poly).iter().map(|&n| (n, LANES)));
    }

    /// One iteration of the original loop, in half micro-operations.
    pub fn scalar_cost(&self, nest: &Nest, l: u32, nodes: &[u32], reds: &[Red]) -> i32 {
        let mut c = 3.0;
        for &id in nodes {
            let n = &nest.nodes[id as usize];
            if n.vary >> l & 1 == 0 {
                continue;
            }
            let once = match n.kind {
                Kind::Load | Kind::Store => 2,
                Kind::Op if n.src.is_none() => 1,
                Kind::Op => self.cost.op(self.shape(nest, n, 1)),
                _ => 0,
            };
            // What is behind a branch does not run each time. (Stores of two branches made one: always.)
            c += once as f32 * if n.kind == Kind::Store && n.pred == NOR { 1.0 } else { self.share(n) };
        }
        let mut c = c.round() as i32;
        // A chain of slow operations sets the pace: ten halves go through each cycle.
        for (r, x) in reds.iter().zip(&nest.loops[l as usize].recs) {
            c = c.max(10 * r.latency(nest.nodes[x.node as usize].ty));
        }
        c
    }
    /// Part of the iterations that run the instruction `n` stands for.
    fn share(&self, n: &crate::lift::Node) -> f32 {
        let (Some(g), false) = (self.graph, n.src.is_none()) else { return 1.0 };
        let b = self.f.block_of(n.src);
        let header = g.loops.loops[g.loops.of[b.ix()] as usize].header;
        if b == header {
            return 1.0;
        }
        let q = g.freq(self.ctx, self.f);
        (q.of(b) / q.of(header)).clamp(0.0, 1.0)
    }
    fn shape(&self, nest: &Nest, n: &crate::lift::Node, lanes: u32) -> Shape {
        let ty_of = |r: R| crate::lift::outer(r).map_or_else(|| nest.nodes[r as usize].ty, |v| self.f.ty(v));
        let from = if n.op == Op::Intrin || n.args[0] == NOR { n.ty } else { ty_of(n.args[0]) };
        let arg = match n.args[1] {
            NOR => Arg::Any,
            a => match (crate::lift::outer(a), nest.node(a)) {
                (Some(v), _) => self.f.as_iconst(v).map_or(Arg::Uniform, Arg::Splat),
                (_, Some(x)) if x.kind == Kind::Affine => nest.poly(x).as_const().map_or(Arg::Any, |c| Arg::Splat(c as u64)),
                _ => Arg::Any,
            },
        };
        Shape { op: n.op, sub: n.sub, ty: n.ty, from, n: lanes, arg }
    }

    /// One turn of the vector loop with one part.
    fn vector_cost(&self, nest: &Nest, p: &Plan) -> i32 {
        let bit = 1u32 << p.l;
        let vf = p.vf;
        let mut c = 3;
        for g in &p.groups {
            let ty = nest.nodes[g.at as usize].ty;
            let k = g.members.len() as i32;
            if g.rolled {
                let vals: Vec<R> = g.members.iter().map(|&m| nest.nodes[m as usize].args[0]).collect();
                c += k * (2 * self.cost.regs(ty, vf) + self.rolled(nest, p, &vals, 0).unwrap_or(NEVER));
                continue;
            }
            let wanted: Vec<u32> =
                g.members.iter().map(|&m| if m != NOR && (g.write || p.need[m as usize] != 0) { m } else { NOR }).collect();
            if g.raw {
                c += 2 * k * self.cost.regs(ty, vf);
            }
            if wanted.iter().any(|&m| m != NOR) {
                c += self.group_cost(ty, vf, &wanted, g.write);
            }
        }
        for (r, x) in p.reds.iter().zip(&nest.loops[p.l as usize].recs) {
            if matches!(r.sort, Sort::Dot(..) | Sort::Bytes(..)) {
                c += 4;
            }
            if r.sort == Sort::Before {
                c += self.cost.shuffle2(nest.nodes[x.node as usize].ty, vf).min(4 * self.cost.regs(nest.nodes[x.node as usize].ty, vf));
            }
        }
        let narrow = self.mask_bits(nest, p);
        for (id, n) in nest.nodes.iter().enumerate() {
            let need = p.need[id];
            if n.vary & bit == 0 {
                continue;
            }
            let masked = n.pred != NOR && matches!(n.kind, Kind::Load | Kind::Store);
            if masked && !(self.cost.avx2() && matches!(n.ty.bits(), 32 | 64)) {
                if need != 0 || n.kind == Kind::Store {
                    return NEVER;
                }
            }
            c += match n.kind {
                Kind::Store | Kind::Load => {
                    if n.kind == Kind::Load && need == 0 {
                        continue;
                    }
                    let write = n.kind == Kind::Store;
                    let way = p.ways.get(&(id as u32)).copied().unwrap_or(Way::Each);
                    let regs = self.cost.regs(n.ty, vf);
                    // Wanted as a vector and lane by lane: taken apart.
                    let apart = if n.kind == Kind::Load && need & VECTOR != 0 && need & LANES != 0 && way != Way::Each {
                        (0..vf).map(|i| self.cost.extract(n.ty, i, vf)).sum()
                    } else {
                        0
                    };
                    apart + match way {
                        Way::Group(..) => 0,
                        _ if masked && !matches!(way, Way::Row | Way::Back) => return NEVER,
                        Way::Row => 2 * regs + if masked { 2 * regs } else { 0 },
                        Way::Back => (2 + if masked { 4 } else { 0 }) * regs + self.cost.permute(n.ty, vf),
                        Way::Same => 2 + if write { 0 } else { self.cost.splat(n.ty, vf) },
                        Way::Each if write => {
                            let made = n.args[0] & OUT != 0 || p.need[n.args[0] as usize] & VECTOR == 0;
                            if made { 2 * vf as i32 } else { self.each_cost(n.ty, vf, true) }
                        }
                        Way::Each if need & VECTOR == 0 => 2 * vf as i32,
                        _ => self.each_cost(n.ty, vf, false),
                    }
                }
                Kind::Affine if need & VECTOR != 0 && !poly_nodes(nest, n.poly).is_empty() => {
                    (0..vf).map(|i| 2 + self.cost.insert(n.ty, i)).sum()
                }
                Kind::Affine if need & VECTOR != 0 => 2 * self.cost.regs(n.ty, vf),
                Kind::Affine if need & LANES != 0 => vf as i32,
                Kind::Op => {
                    let mut x = 0;
                    if need & VECTOR != 0 {
                        if n.ty == Ty::I1 && matches!(n.op, Op::And | Op::Or | Op::Xor | Op::Freeze) {
                            // As wide as what was compared.
                            x += if n.op == Op::Freeze { 0 } else { 2 * (narrow * vf).div_ceil(self.cost.width()) as i32 };
                        } else {
                            x += self.op_cost(nest, n, vf);
                        }
                        if n.pred != NOR {
                            x += 4;
                        }
                        if need & LANES != 0 {
                            x += (0..vf).map(|i| self.cost.extract(n.ty, i, vf)).sum::<i32>();
                        }
                    } else if need & LANES != 0 {
                        x += vf as i32 * self.cost.op(self.shape(nest, n, 1));
                    }
                    x
                }
                _ => 0,
            };
            if c >= NEVER {
                return NEVER;
            }
        }
        c
    }
    fn op_cost(&self, nest: &Nest, n: &crate::lift::Node, vf: u32) -> i32 {
        let whole = self.cost.op(self.shape(nest, n, vf));
        let regs = self.cost.regs(n.ty, vf);
        let zero = |r: R| match nest.node(r) {
            Some(x) => x.kind == Kind::Affine && nest.poly(x).as_const() == Some(0),
            None => crate::lift::outer(r).is_some_and(|v| self.f.op(v).is_const() && matches!(self.f.op(v), Op::IConst | Op::FConst) && self.f.inst(v).imm() == 0),
        };
        match n.op {
            Op::Select if zero(n.args[1]) || zero(n.args[2]) => 2 * regs,
            Op::Mul if n.ty.is_int() => {
                // Bits of the operands before they were widened.
                let source = |r: R| match nest.node(r) {
                    Some(x) if matches!(x.op, Op::SExt | Op::ZExt) => (self.shape(nest, x, 1).from.bits(), x.op == Op::SExt),
                    Some(x) if x.kind == Kind::Affine && nest.poly(x).as_const().is_some_and(|c| (0..1 << 15).contains(&c)) => (8, false),
                    None if crate::lift::outer(r).and_then(|v| self.f.as_iconst(v)).is_some_and(|c| c < 1 << 15) => (8, false),
                    _ => (64, true),
                };
                let ((a, sa), (b, sb)) = (source(n.args[0]), source(n.args[1]));
                match n.ty.bits() {
                    64 if a <= 32 && b <= 32 => regs * if !sa && !sb || self.cost.sse41() { 2 } else { 8 },
                    32 if a <= 8 && b <= 8 => 2 * regs,
                    32 if a <= 16 && b <= 16 => whole.min(4 * regs),
                    _ => whole,
                }
            }
            _ => whole,
        }
    }
    /// Width of the masks of this loop: that of the widest comparison.
    fn mask_bits(&self, nest: &Nest, p: &Plan) -> u32 {
        p.nodes
            .iter()
            .map(|&n| &nest.nodes[n as usize])
            .filter(|n| matches!(n.op, Op::ICmp | Op::FCmp) && n.kind == Kind::Op)
            .map(|n| self.shape(nest, n, 1).from.bits())
            .max()
            .unwrap_or(32)
    }
}

const MASKED_WAIT: i32 = 20;

/// A vector read across two vectors written shortly before, or behind a masked store, waits for these to reach the cache. In half
/// micro-operations, ten for each cycle; measured on Lion Cove: 21 cycles when the store is in the same turn, 10, 5, then 3 when it is
/// one, two or more turns before. Loads that wait in one turn wait together.
fn waits(nest: &Nest, accs: &[Acc], p: &Plan) -> i32 {
    let row = |a: &Acc| a.coef.as_ref().and_then(|c| c.as_const()) == Some(a.size);
    let mut longest = 0;
    for (j, l) in accs.iter().enumerate().filter(|a| !a.1.write && p.need[a.1.node as usize] != 0 && row(a.1)) {
        for (i, s) in accs.iter().enumerate().filter(|a| a.1.write && row(a.1)) {
            let Some(d) = l.rest.distance(&s.rest) else { continue };
            // In elements. The vectors of the store that the load meets were made in turn `newest`, and in the one before; those that
            // exist yet are of turn `last` or older.
            let (d, n) = (d.div_euclid(s.size), p.vf as i64);
            let newest = d.div_euclid(n) + (d.rem_euclid(n) != 0) as i64;
            let last = if i < j { 0 } else { -1 };
            let whole = d.rem_euclid(n) == 0;
            let masked = nest.nodes[s.node as usize].pred != NOR;
            if whole && (!masked || newest > last) || newest - 1 > last {
                continue;
            }
            longest = longest.max(match last.min(newest) {
                // Only if some lanes are on and others off; then a branch would often be mispredicted.
                0 if whole => MASKED_WAIT,
                0 => 210,
                -1 => 100,
                -2 => 50,
                -6..=-3 => 30,
                _ => 0,
            });
        }
    }
    longest
}

// ---- output ----

/// Splits the edge `from -> to` with an empty block (without a terminator yet) and keeps the phis right.
pub fn split_edge(f: &mut Func, from: Block, to: Block) -> Block {
    let b = f.add_block();
    f.map_succs(f.term(from), |s| if s == to { b } else { s });
    f.rename_phi_pred(to, from, b);
    b
}

/// Writes the vector version of a lone loop before the original.
pub fn emit(ctx: &Ctx, f: &mut Func, nest: &Nest, polys: &Polys, feat: Feat, p: &Plan) -> Result<(), &'static str> {
    let l = p.l;
    let lp = nest.loops[l as usize].clone();
    let atom = lp.atom;
    let mut g = Gen::new(ctx, f, nest, polys, Cost::new(feat));
    let scalar = split_edge(g.f, lp.from, lp.header);
    let start = g.f.add_block();
    g.f.map_succs(g.f.term(lp.from), |s| if s == scalar { start } else { s });
    g.dims = vec![l];
    g.vloop = l;
    g.need = p.need.clone();

    let w = p.vf * p.uf;
    let gap = p.gap as u64;
    let first_vf = if p.tail != 0 { p.tail } else { w };
    // (block, iterations done, recurrences, last values) that go on with the scalar loop.
    let zero = g.f.iconst(Ty::I64, 0);
    let inits: Vec<Val> = lp.recs.iter().map(|r| crate::lift::outer(r.init).unwrap()).collect();
    let mut bail: Vec<Block> = Vec::new();

    g.enter(start);
    let none = [0; 4];
    let count = g.count(l, &none);
    let jump = |g: &mut Gen, cond: Val, bail: &mut Vec<Block>| {
        // To the scalar loop when `cond` holds.
        let next = g.f.add_block();
        let from = g.cur;
        g.f.push(from, Inst::cond_br(cond, scalar, next));
        bail.push(from);
        g.cur = next;
    };
    if g.f.as_iconst(count).is_none_or(|n| n < first_vf as u64 + gap) {
        let min = g.f.iconst(Ty::I64, first_vf as u64 + gap);
        let few = g.icmp(IPred::Ult, count, min);
        jump(&mut g, few, &mut bail);
    }
    // Do the arrays overlap?
    let mut clash: Option<Val> = None;
    for c in &p.checks {
        let bad = overlap(&mut g, c, count);
        clash = Some(match clash {
            None => bad,
            Some(c) => g.here(Inst::bin(Op::Or, Ty::I1, c, bad)),
        });
    }
    if let Some(c) = clash {
        jump(&mut g, c, &mut bail);
    }
    // A sum of counters is known from their number; with something computed at each turn in it, it is a value like the others.
    let counted = |n: &crate::lift::Node| n.kind == Kind::Affine && nest.poly_nodes[n.poly as usize].iter().all(|&a| nest.nodes[a as usize].vary >> l & 1 == 0);
    let lasts: Vec<R> = if lp.top_test {
        Vec::new()
    } else {
        nest.lives.iter().filter(|v| v.last && nest.node(v.node).is_some_and(|n| !counted(n))).map(|v| v.node).collect()
    };

    // What the vector loops leave: iterations done, recurrences, last values.
    struct Left {
        from: Block,
        done: Val,
        recs: Vec<Val>,
        lasts: Vec<Val>,
    }
    let usable = if gap != 0 {
        let one = g.f.iconst(Ty::I64, 1);
        g.here(Inst::bin(Op::Sub, Ty::I64, count, one))
    } else {
        count
    };
    let round = |g: &mut Gen, n: Val, w: u32| {
        let mask = g.f.iconst(Ty::I64, !(w as u64 - 1));
        if let Some(n) = g.f.as_iconst(n) { g.f.iconst(Ty::I64, n & !(w as u64 - 1)) } else { g.here(Inst::bin(Op::And, Ty::I64, n, mask)) }
    };
    let mut left: Vec<Left> = Vec::new();
    let mut tail_in: Vec<(Block, Val, Vec<Val>)> = Vec::new();
    if p.tail != 0 && g.f.as_iconst(count).is_none_or(|n| n < w as u64 + gap) {
        let min = g.f.iconst(Ty::I64, w as u64);
        let few = g.icmp(IPred::Ult, usable, min);
        let next = g.f.add_block();
        let from = g.cur;
        g.f.push(from, Inst::cond_br(few, Block(u32::MAX - 1), next));
        tail_in.push((from, zero, inits.clone()));
        g.cur = next;
    }
    let end = round(&mut g, usable, w);
    let (recs, last) = stage(&mut g, nest, p, p.vf, p.uf, zero, end, &inits, &lasts);
    if p.tail != 0 {
        let rest = g.here(Inst::bin(Op::Sub, Ty::I64, usable, end));
        let min = g.f.iconst(Ty::I64, p.tail as u64);
        let few = g.icmp(IPred::Ult, rest, min);
        let done = g.f.add_block();
        let tail = g.f.add_block();
        let from = g.cur;
        g.f.push(from, Inst::cond_br(few, done, tail));
        left.push(Left { from, done: end, recs: recs.clone(), lasts: last.clone() });
        tail_in.push((from, end, recs));
        for t in &tail_in {
            g.f.map_succs(g.f.term(t.0), |s| if s.0 == u32::MAX - 1 { tail } else { s });
        }
        g.reset();
        let merge = |g: &mut Gen, ty: Ty, vals: Vec<(Val, Block)>| {
            if vals.iter().all(|v| v.0 == vals[0].0) {
                return vals[0].0;
            }
            let i = g.f.phi(ty, &vals);
            g.f.push(tail, i)
        };
        let from_n = merge(&mut g, Ty::I64, tail_in.iter().map(|t| (t.1, t.0)).collect());
        let recs: Vec<Val> = (0..inits.len())
            .map(|k| {
                let ty = g.f.ty(inits[k]);
                merge(&mut g, ty, tail_in.iter().map(|t| (t.2[k], t.0)).collect())
            })
            .collect();
        g.enter(tail);
        // usable - usable % tail: the first loop ends on a multiple of it.
        let end = round(&mut g, usable, p.tail);
        let (recs, last) = stage(&mut g, nest, p, p.tail, 1, from_n, end, &recs, &lasts);
        let from = g.cur;
        g.f.push(from, Inst::br(done));
        left.push(Left { from, done: end, recs, lasts: last });
        g.cur = done;
    } else {
        let done = g.f.add_block();
        let from = g.cur;
        g.f.push(from, Inst::br(done));
        left.push(Left { from, done: end, recs, lasts: last });
        g.cur = done;
    }

    // After the vector loops: what is known, for the scalar one or for what follows.
    let done_block = g.cur;
    let merge = |g: &mut Gen, ty: Ty, vals: Vec<(Val, Block)>| {
        if vals.iter().all(|v| v.0 == vals[0].0) {
            return vals[0].0;
        }
        let i = g.f.phi(ty, &vals);
        g.f.push(done_block, i)
    };
    let n = merge(&mut g, Ty::I64, left.iter().map(|x| (x.done, x.from)).collect());
    let recs: Vec<Val> = (0..inits.len())
        .map(|k| {
            let ty = g.f.ty(inits[k]);
            merge(&mut g, ty, left.iter().map(|x| (x.recs[k], x.from)).collect())
        })
        .collect();
    let last: Vec<Val> = (0..lasts.len())
        .map(|k| {
            let ty = g.f.ty(left[0].lasts[k]);
            merge(&mut g, ty, left.iter().map(|x| (x.lasts[k], x.from)).collect())
        })
        .collect();
    g.reset();
    g.enter(done_block);
    // A counter, or anything made of counters, `n + by` iterations in.
    let at = |g: &mut Gen, p: &Poly, n: Val, by: i64, ty: Ty| -> Val {
        let Some((c, r)) = p.split(atom) else { return Val::NONE };
        let r = r.add_scaled(&c, by);
        let base = g.int(&r, &none);
        let c = g.int(&c, &none);
        let m = if g.f.as_iconst(c) == Some(1) { n } else { g.here(Inst::bin(Op::Mul, Ty::I64, n, c)) };
        let v = if g.f.ty(base).is_ptr() {
            g.here(Inst::gep(base, m, 1, 0))
        } else if g.f.as_iconst(base) == Some(0) {
            m
        } else {
            g.here(Inst::bin(Op::Add, Ty::I64, base, m))
        };
        let from = g.f.ty(v);
        if from == ty {
            v
        } else if ty.is_ptr() {
            g.here(Inst::un(Op::IntToPtr, ty, v))
        } else {
            let v = if from.is_ptr() { g.here(Inst::un(Op::PtrToInt, Ty::I64, v)) } else { v };
            if ty == Ty::I64 { v } else { g.here(Inst::un(Op::Trunc, ty, v)) }
        }
    };
    let ivs: Vec<(Val, Val)> = lp
        .ivs
        .iter()
        .map(|i| {
            let ty = g.f.ty(i.phi);
            let q = i.start.add(&Poly::atom(atom).mul(&i.step).unwrap());
            (i.phi, at(&mut g, &q, n, 0, ty))
        })
        .collect();
    let from;
    if lp.top_test {
        from = g.cur;
        g.f.push(from, Inst::br(scalar));
    } else {
        // Values used after the loop.
        let mut finals: Vec<(Val, Val)> = Vec::new();
        for v in &nest.lives {
            let x = if let Some(o) = crate::lift::outer(v.node) {
                o
            } else {
                let node = nest.nodes[v.node as usize];
                match node.kind {
                    Kind::Out => recs[node.args[0] as usize],
                    Kind::Affine if counted(&node) || !v.last => {
                        let q = nest.poly(&node).clone();
                        at(&mut g, &q, n, if v.last { -1 } else { 0 }, node.ty)
                    }
                    _ => last[lasts.iter().position(|&x| x == v.node).unwrap()],
                }
            };
            finals.push((v.val, x));
        }
        // The way out gets a block of its own.
        let out = split_edge(g.f, lp.exiting, lp.exit);
        g.f.push(out, Inst::br(lp.exit));
        let more = g.icmp(IPred::Ne, n, count);
        from = g.cur;
        g.f.push(from, Inst::cond_br(more, scalar, out));
        let mine: Vec<Block> = g.f.layout[g.f.layout.iter().position(|&b| b == scalar).unwrap()..].to_vec();
        let old = g.f.layout.clone();
        for (val, x) in finals {
            let ty = g.f.ty(val);
            let i = g.f.phi(ty, &[(val, lp.exiting), (x, from)]);
            let first = g.f.first(out);
            let phi = g.f.insert_before(first, i);
            for &b in &old {
                if mine.contains(&b) || lp.blocks.contains(&b) {
                    continue;
                }
                let mut v = g.f.first(b);
                while v.is_some() {
                    g.f.map_operands(v, |o| if o == val { phi } else { o });
                    v = g.f.next(v);
                }
            }
        }
    }
    // The scalar loop goes on from there.
    let resume: Vec<(Val, Val)> =
        ivs.into_iter().chain(lp.recs.iter().zip(&recs).map(|(r, &v)| (r.phi, v))).collect();
    for (phi, v) in resume {
        let init = g.f.phi_from(phi, scalar).unwrap();
        let mut pairs: Vec<(Val, Block)> = bail.iter().map(|&b| (init, b)).collect();
        pairs.push((v, from));
        let i = g.f.phi(g.f.ty(phi), &pairs);
        let r = g.f.push(scalar, i);
        let (a, k) = (g.f.inst(phi).a as usize, g.f.inst(phi).b as usize);
        for e in g.f.extra[a..a + 2 * k].chunks_exact_mut(2) {
            if e[1] == scalar.0 {
                e[0] = r.0;
            }
        }
    }
    g.f.push(scalar, Inst::br(lp.header));
    // It does not run long any more.
    let t = g.f.term(lp.exiting);
    if g.f.op(t) == Op::CondBr {
        let turns = (first_vf / 2).max(2) as u64;
        let stay = (65536 * (turns - 1) / turns) as u16;
        let i = g.f.inst_mut(t);
        i.sub = if lp.blocks.contains(&Block(i.b)) { stay } else { 65535 - stay };
    }
    match g.failed {
        Some(why) => Err(why),
        None => Ok(()),
    }
}

/// True at run time if a check fails.
fn overlap(g: &mut Gen, c: &Check, count: Val) -> Val {
    let none = [0; 4];
    let (a, b) = match c {
        Check::Near(d, low, high) => {
            let d = g.whole(&d.offset(-low - 1), &none);
            let k = g.f.iconst(Ty::I64, (high - low - 1) as u64);
            return g.icmp(IPred::Ult, d, k);
        }
        Check::Far(a, b) => (a, b),
    };
    let one = g.f.iconst(Ty::I64, 1);
    let last = g.here(Inst::bin(Op::Sub, Ty::I64, count, one));
    let ends = |g: &mut Gen, s: &Span| {
        let base = g.whole(&s.base, &none);
        let k = g.f.iconst(Ty::I64, s.coef as u64);
        let far = if s.coef == 0 { base } else {
            let m = g.here(Inst::bin(Op::Mul, Ty::I64, last, k));
            g.here(Inst::bin(Op::Add, Ty::I64, base, m))
        };
        let (lo, hi) = if s.coef >= 0 { (base, far) } else { (far, base) };
        let (a, b) = (g.f.iconst(Ty::I64, s.lo as u64), g.f.iconst(Ty::I64, s.hi as u64));
        (g.here(Inst::bin(Op::Add, Ty::I64, lo, a)), g.here(Inst::bin(Op::Add, Ty::I64, hi, b)))
    };
    let (alo, ahi) = ends(g, a);
    let (blo, bhi) = ends(g, b);
    let x = g.icmp(IPred::Ult, alo, bhi);
    let y = g.icmp(IPred::Ult, blo, ahi);
    g.here(Inst::bin(Op::And, Ty::I1, x, y))
}

/// One vector loop, from `start` to `end`. Gives what the recurrences are worth after it, and the last values asked for.
#[allow(clippy::too_many_arguments)]
fn stage(g: &mut Gen, nest: &Nest, p: &Plan, vf: u32, uf: u32, start: Val, end: Val, inits: &[Val], lasts: &[R]) -> (Vec<Val>, Vec<Val>) {
    let l = p.l;
    g.vf = vf;
    g.ways = p.ways.clone();
    g.groups = p.groups.clone();
    let parts: Vec<Copy4> = (0..uf).map(|u| [(u * vf) as u16, 0, 0, 0]).collect();
    let recs = &nest.loops[l as usize].recs;
    // First values of the partial results.
    let mut firsts: Vec<Vec<Val>> = Vec::new();
    for (k, r) in p.reds.iter().enumerate() {
        let ty = g.f.ty(inits[k]);
        let (ty, by) = r.sort.lanes(ty);
        let vt = Ty::vec(vf / by, ty).unwrap();
        let init = if g.f.ty(inits[k]).bits() < ty.bits() { g.here(Inst::un(Op::ZExt, ty, inits[k])) } else { inits[k] };
        if r.sort == Sort::Before {
            // Only the last lane counts.
            let (none, lane) = (g.f.poison(vt), g.f.iconst(Ty::I32, vf as u64 - 1));
            firsts.push(vec![g.here(Inst::new(Op::InsertElt, vt, none.0, inits[k].0, lane.0))]);
            continue;
        }
        let v = match r.neutral(g.f, ty) {
            Some(z) => {
                let zeros = const_vector(g.f, vt, &vec![z; (vf / by) as usize]);
                let lane = g.f.iconst(Ty::I32, 0);
                let first = if inits[k] == z || r.sort == Sort::Last { zeros } else { g.here(Inst::new(Op::InsertElt, vt, zeros.0, init.0, lane.0)) };
                (0..uf).map(|u| if u == 0 { first } else { zeros }).collect()
            }
            None => {
                let s = g.splat_at(g.levels.len() - 1, inits[k]);
                vec![s; uf as usize]
            }
        };
        firsts.push(v);
    }
    g.open(l, start, vf * uf);
    let mut phis: Vec<Vec<Val>> = Vec::new();
    g.before.clear();
    for (k, first) in firsts.iter().enumerate() {
        let mut v = Vec::new();
        if p.reds[k].sort == Sort::Before {
            let phi = g.phi(g.f.ty(first[0]), first[0]);
            g.before.insert((l, k as u32), phi);
            phis.push(vec![phi]);
            continue;
        }
        for (u, &init) in first.iter().enumerate() {
            let phi = g.phi(g.f.ty(init), init);
            g.recs.insert((l, k as u32, parts[u], true), phi);
            v.push(phi);
        }
        phis.push(v);
    }
    // Operations are made when something asks for them: all the loads first. With more of these than registers, each one is made in its turn.
    let loads = p.nodes.iter().filter(|&&n| nest.nodes[n as usize].kind == Kind::Load && p.need[n as usize] != 0).count();
    let in_order = loads as u32 * uf > 10;
    for &n in &p.nodes {
        let node = &nest.nodes[n as usize];
        if node.kind == Kind::Store || node.kind == Kind::Load && p.need[n as usize] != 0 || matches!(p.ways.get(&n), Some(Way::Group(i, _)) if p.groups[*i as usize].at == n) {
            g.access(n, &parts);
        } else if in_order && node.kind == Kind::Op && p.need[n as usize] & VECTOR != 0 && g.varies_v(node.vary) {
            for &c in &parts {
                g.vector(n, c);
            }
        }
    }
    let mut nexts: Vec<Vec<Val>> = Vec::new();
    for (k, r) in recs.iter().enumerate() {
        let mut v: Vec<Val> = match p.reds[k].sort {
            Sort::Dot(a, b) | Sort::Bytes(a, b) => (0..uf as usize).map(|u| special(g, p.reds[k].sort, phis[k][u], a, b, parts[u])).collect(),
            _ => parts.iter().map(|&c| g.vector(r.next, c)).collect(),
        };
        if p.reds[k].sort == Sort::Before {
            v = vec![v[uf as usize - 1]];
        }
        for (u, &x) in v.iter().enumerate() {
            g.set_next(phis[k][u], x);
        }
        nexts.push(v);
    }
    // Vectors stay reachable after the loop: take the last lane there.
    let last_vec: Vec<(Val, bool)> = lasts
        .iter()
        .map(|&r| {
            let mut c = parts[uf as usize - 1];
            if p.need[r as usize] & VECTOR != 0 && g.varies_v(nest.nodes[r as usize].vary) {
                return (g.vector(r, c), true);
            }
            c[0] += vf as u16 - 1;
            (g.scalar(r, c), false)
        })
        .collect();
    let next = g.next_iv();
    let more = g.icmp(IPred::Ne, next, end);
    g.close(more);
    let mut out = Vec::new();
    for (k, r) in p.reds.iter().enumerate() {
        let mut v = nexts[k].clone();
        while v.len() > 1 {
            v = v.chunks(2).map(|c| if c.len() == 2 { combine(g, r, c[0], c[1]) } else { c[0] }).collect();
        }
        if r.sort == Sort::Before {
            let lane = g.f.iconst(Ty::I32, vf as u64 - 1);
            out.push(g.here(Inst::new(Op::ExtractElt, g.f.ty(v[0]).scalar(), v[0].0, lane.0, 0)));
            continue;
        }
        let mut x = across(g, r, v[0]);
        let ty = g.f.ty(inits[k]);
        if g.f.ty(x).bits() > ty.bits() {
            x = g.here(Inst::un(Op::Trunc, ty, x));
        }
        if r.sort == Sort::Last {
            // Nothing noted: what it was before.
            let ty = g.f.ty(x);
            let none = r.neutral(g.f, ty).unwrap();
            let c = g.icmp(IPred::Eq, x, none);
            x = g.here(Inst::select(ty, c, inits[k], x));
        }
        out.push(x);
    }
    let last = last_vec
        .into_iter()
        .map(|(v, vector)| {
            if !vector {
                return v;
            }
            let lane = g.f.iconst(Ty::I32, vf as u64 - 1);
            g.here(Inst::new(Op::ExtractElt, g.f.ty(v).scalar(), v.0, lane.0, 0))
        })
        .collect();
    (out, last)
}

/// `sum` and the terms of one group of iterations, by an instruction made for it.
fn special(g: &mut Gen, sort: Sort, sum: Val, a: R, b: R, c: Copy4) -> Val {
    use Intrinsic::*;
    let (x, y) = (g.vector(a, c), g.vector(b, c));
    let wide = g.f.ty(x).bits() == 256;
    let i = match (sort, wide) {
        (Sort::Dot(..), false) => X86Pmaddwd128,
        (Sort::Dot(..), true) => X86Pmaddwd256,
        (_, false) => X86Psadbw128,
        (_, true) => X86Psadbw256,
    };
    let ty = g.f.ty(sum);
    let args = g.f.add_extra_vals(&[x, y]);
    let t = g.here(Inst { sub: i as u16, ..Inst::new(Op::Intrin, ty, args, 2, 0) });
    g.here(Inst::bin(Op::Add, ty, sum, t))
}

pub fn combine(g: &mut Gen, r: &Red, a: Val, b: Val) -> Val {
    let ty = g.f.ty(a);
    if r.op == Op::Intrin {
        let args = g.f.add_extra_vals(&[a, b]);
        return g.here(Inst { sub: r.sub, ..Inst::new(Op::Intrin, ty, args, 2, 0) }.with(r.flags));
    }
    g.here(Inst::bin(r.op, ty, a, b).with(r.flags))
}
/// The lanes of a partial result, put together.
pub fn across(g: &mut Gen, r: &Red, v: Val) -> Val {
    let ty = g.f.ty(v).scalar();
    let mut args = vec![v];
    if matches!(r.op, Op::FAdd | Op::FMul) {
        args.insert(0, r.neutral(g.f, ty).unwrap());
    }
    let at = g.f.add_extra_vals(&args);
    g.here(Inst { sub: r.across() as u16, ..Inst::new(Op::Intrin, ty, at, args.len() as u32, 0) }.with(r.flags))
}

/// Cost of an operation on `vf` lanes.
pub fn accesses_of(f: &Func, nest: &Nest, cost: Cost, n: &crate::lift::Node, vf: u32) -> i32 {
    let mut mem = Mem::default();
    let polys = Polys::default();
    let l = Leaf { ctx: &Ctx::default(), f, polys: &polys, mem: &mut mem, cost, graph: None };
    l.op_cost(nest, n, vf)
}

/// Atoms of a polynomial that are nodes of the nest.
pub fn atom_nodes(nest: &Nest, polys: &Polys, p: &Poly) -> Vec<u32> {
    let mut out = Vec::new();
    for (m, _) in &p.terms {
        for &a in m.iter().filter(|&&a| a != 0) {
            if let Atom::Val(v, _) = polys.kind(a)
                && let Some(&r) = nest.node_of.get(&v)
                && r & OUT == 0
                && !out.contains(&r)
            {
                out.push(r);
            }
        }
    }
    out
}
