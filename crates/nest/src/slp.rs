//! Superword-level parallelism: finds the same computation done on neighbouring values in straight-line code, and does it once
//! on a vector.
//!
//! From a seed (consecutive stores, the terms of a long sum, phis of one block) a tree of bundles grows towards the operands.
//! It is costed, then scheduled: each block it touches is reordered so that the members of a bundle meet. A cycle in there means
//! that the bundle is not possible, and the seed is dropped.
use crate::cost::{Arg, Cost, NEVER, Shape};
use crate::mem::{Mem, Touch, access, is_simple, root, touch};
use crate::poly::Polys;
use zeus_ir::util::{Map, Set};
use zeus_ir::{Alias, Block, Cfg, Ctx, Dom, Feat, Fl, Func, Inst, Intrinsic, Loops, Mem as Access, Op, Ty, Val};
use std::cmp::Reverse;
use std::collections::BinaryHeap;

const MAX_DEPTH: u32 = 12;
const MAX_NODES: usize = 192;
/// Instructions between the first and the last member of the bundles of a block.
const MAX_REGION: usize = 4000;
/// Pairs of memory accesses compared for one tree.
const MAX_PAIRS: usize = 20_000;
/// Terms taken from one sum that keeps its order.
const MAX_TERMS: usize = 64;
/// Values looked at to find the next lane of a bundle that has no order of its own.
const PARTNERS: usize = 8;
/// What two divisions side by side must gain on top of the rest: the first one now waits for what the second one needs.
const DOUBT: i32 = 3;
/// Instructions looked at on each side to know what can be read.
const MAX_NEAR: usize = 400;

#[derive(Clone, PartialEq, Debug)]
enum Kind {
    Const,
    Splat,
    /// Built lane by lane.
    Gather,
    /// Lanes of another node.
    Perm(u32, Vec<u32>),
    /// Consecutive loads of which some are lanes of another vector already: read once more, which costs less than moving lanes around.
    Again,
    /// Scalars taken out of one or two vectors that were there before: a shuffle of these.
    Taken(Val, Val, Vec<u32>),
    /// Two nodes of half the size.
    Concat(u32, u32),
    /// Consecutive, in order.
    Load,
    /// Loads of small integers at a regular distance, two to eight times their size: a vector of integers as large as that distance, of
    /// which each lane is a part, numbered from the lowest one. With the alias information of all that is read.
    Every { ty: Ty, part: u32, alias: u32 },
    Store,
    /// The same operation on every lane. For comparisons, lanes written the other way round have their operands swapped.
    Same,
    /// Two operations on the same operands: the second one where the mask says so.
    Alt(Op, u64),
    /// One condition for all lanes.
    SelectOne,
    Phi,
}

#[derive(Clone, Debug)]
struct Node {
    kind: Kind,
    lanes: Vec<Val>,
    ops: Vec<u32>,
    /// Once emitted.
    vec: Val,
    /// Where `vec` can be used again (nodes that belong to no block of their own).
    at: Block,
}

impl Kind {
    /// The scalars of the bundle go away.
    fn is_bundle(&self) -> bool {
        matches!(self, Kind::Load | Kind::Every { .. } | Kind::Store | Kind::Same | Kind::Alt(..) | Kind::SelectOne | Kind::Phi)
    }
}

struct Slp<'a> {
    ctx: &'a Ctx,
    f: &'a mut Func,
    cost: Cost,
    polys: Polys,
    mem: Mem,
    places: Places,
    depth: Vec<u32>,
    order: Vec<u32>,
    /// Users of each value, as chains in `chain`.
    head: Vec<u32>,
    chain: Vec<(Val, u32)>,
    /// Rank of an instruction in its block.
    pos: Vec<u32>,
    stale: Vec<bool>,
    // ---- the current tree ----
    nodes: Vec<Node>,
    bundled: Map<Val, (u32, u32)>,
    /// Nodes that are wanted for themselves before an instruction, and their vectors once the tree is written.
    roots: Option<(Vec<u32>, Val)>,
    vecs: Vec<Val>,
    /// Values that something new will read one by one, before `wanted_at`: they stay, even when a bundle makes them.
    wanted: Set<Val>,
    wanted_at: Val,
    /// What the lanes of an `Every` are the low bits of.
    raw: Map<u32, Val>,
    /// Operations of a reduction, replaced as a whole.
    inner: Set<Val>,
    scalars: Map<Val, Val>,
}

const END: u32 = u32::MAX;

/// Where a Load or a Store goes, as far as it takes to compare it with another one.
#[derive(Clone, Copy)]
struct Place {
    /// Addresses of one class are a constant apart.
    class: u32,
    k: i64,
    size: i64,
    /// Object it comes from and alias information.
    from: u32,
}

/// Places of the accesses seen, and which origins may be the same memory.
#[derive(Default)]
struct Places {
    of: Map<Val, Place>,
    classes: Map<Vec<(crate::poly::Mono, i64)>, u32>,
    origins: Map<(Val, u32), u32>,
    /// By two origins, the first `ORIGINS` ones: 0 not known yet, 1 no, 2 yes.
    meet: Vec<u8>,
}
const ORIGINS: usize = 128;

/// Quick look: is there anything to start from?
fn worth_it(f: &Func) -> bool {
    for &b in &f.layout {
        let (mut stores, mut phis, mut sums, mut slow, mut lanes) = (0, 0, 0, 0, 0);
        for v in f.block_insts(b) {
            match f.op(v) {
                Op::Store => stores += 1,
                Op::Phi if f.ty(v).is_float() => phis += 1,
                Op::FDiv => slow += 1,
                Op::InsertElt => lanes += 1,
                Op::Intrin if Intrinsic::from(f.inst(v).sub) == Intrinsic::Sqrt => slow += 1,
                Op::Add | Op::FAdd | Op::Xor | Op::Or | Op::And => sums += 1,
                _ => {}
            }
        }
        if stores >= 2 || phis >= 2 || sums >= 3 || slow >= 2 || lanes >= 2 {
            return true;
        }
    }
    false
}

pub fn run(ctx: &Ctx, f: &mut Func, feat: Feat) -> bool {
    if !worth_it(f) {
        return false;
    }
    let cfg = Cfg::new(f);
    let depth = {
        let loops = Loops::new(&cfg, &Dom::new(&cfg));
        (0..f.blocks.len()).map(|b| loops.depth(Block(b as u32))).collect()
    };
    let n = f.insts.len();
    let mut s = Slp {
        ctx,
        cost: Cost::new(feat),
        polys: Polys::default(),
        mem: Mem::default(),
        places: Places::default(),
        depth,
        order: cfg.order.clone(),
        head: vec![END; n],
        chain: Vec::with_capacity(2 * n),
        pos: vec![0; n],
        stale: vec![true; f.blocks.len()],
        nodes: Vec::new(),
        bundled: Map::default(),
        raw: Map::default(),
        roots: None,
        vecs: Vec::new(),
        wanted: Set::default(),
        wanted_at: Val::NONE,
        inner: Set::default(),
        scalars: Map::default(),
        f,
    };
    for &b in &cfg.rpo {
        let mut v = s.f.first(b);
        while v.is_some() {
            s.add_uses(v);
            v = s.f.next(v);
        }
    }
    let mut changed = false;
    // Users before what they use: trees grow upwards.
    for &b in cfg.rpo.iter().rev() {
        changed |= s.factor(b);
        changed |= s.stores(b);
        changed |= s.inserts(b);
        changed |= s.reductions(b);
        changed |= s.phis(b);
        changed |= s.chains(b);
    }
    if changed {
        s.tidy();
    }
    changed
}

impl Slp<'_> {
    // ---- bookkeeping ----

    fn add_uses(&mut self, v: Val) {
        let (f, head, chain) = (&*self.f, &mut self.head, &mut self.chain);
        f.each_operand(v, |o| {
            if !f.op(o).is_const() {
                chain.push((v, head[o.ix()]));
                head[o.ix()] = chain.len() as u32 - 1;
            }
        });
    }
    /// Instructions that use `v` now. One that uses it twice may come twice.
    fn users(&self, v: Val) -> impl Iterator<Item = Val> + '_ {
        let mut at = self.head[v.ix()];
        std::iter::from_fn(move || {
            while at != END {
                let (u, next) = self.chain[at as usize];
                at = next;
                let mut uses = false;
                self.f.each_operand(u, |o| uses |= o == v);
                if uses && !self.f.block_of(u).is_none() {
                    return Some(u);
                }
            }
            None
        })
    }
    fn one_use(&self, v: Val) -> bool {
        let mut n = 0;
        let mut at = self.head[v.ix()];
        while at != END && n < 2 {
            let (u, next) = self.chain[at as usize];
            at = next;
            if !self.f.block_of(u).is_none() {
                self.f.each_operand(u, |o| n += (o == v) as u32);
            }
        }
        n == 1
    }
    fn insert(&mut self, at: Val, i: Inst) -> Val {
        self.f.next_place(at);
        let v = self.f.insert_before(at, i);
        self.grown(v);
        v
    }
    fn grown(&mut self, v: Val) {
        self.head.resize(self.f.insts.len(), END);
        self.pos.resize(self.f.insts.len(), 0);
        self.add_uses(v);
        self.stale[self.f.block_of(v).ix()] = true;
    }
    fn number(&mut self, b: Block) {
        if std::mem::replace(&mut self.stale[b.ix()], false) {
            let (mut v, mut n) = (self.f.first(b), 0);
            while v.is_some() {
                self.pos[v.ix()] = n;
                n += 1;
                v = self.f.next(v);
            }
        }
    }
    fn replace(&mut self, old: Val, new: Val, only: impl Fn(&Self, Val) -> bool) {
        let users: Vec<Val> = self.users(old).collect();
        for u in users {
            if u != new && only(self, u) {
                self.f.map_operands(u, |o| if o == old { new } else { o });
                self.chain.push((u, self.head[new.ix()]));
                self.head[new.ix()] = self.chain.len() as u32 - 1;
            }
        }
    }

    // ---- seeds ----

    fn stores(&mut self, b: Block) -> bool {
        // Groups of stores with the same type and the same address but for a constant.
        let mut groups: Vec<(Ty, Vec<(i64, Val)>)> = Vec::new();
        let mut key: Map<(Ty, Vec<(crate::poly::Mono, i64)>), usize> = Map::default();
        let all: Vec<Val> = self.f.block_insts(b).filter(|&v| self.f.op(v) == Op::Store).collect();
        if all.len() < 2 {
            return false;
        }
        for v in all {
            let i = *self.f.inst(v);
            let ty = self.f.ty(i.va());
            if !Cost::lane_ok(ty) || !is_simple(self.f, v) {
                continue;
            }
            let p = self.polys.get(self.f, i.vb());
            let g = *key.entry((ty, p.terms)).or_insert_with(|| {
                groups.push((ty, Vec::new()));
                groups.len() - 1
            });
            groups[g].1.push((p.k, v));
        }
        let mut changed = false;
        for (ty, mut g) in groups {
            if g.len() < 2 {
                continue;
            }
            // Stable: of two stores to one place, the first in program order comes first. Runs take each place once.
            g.sort_by_key(|s| s.0);
            let step = ty.store_bytes() as i64;
            while g.len() >= 2 {
                let (mut run, mut rest) = (vec![g[0].1], Vec::new());
                let mut at = g[0].0;
                for &(k, v) in &g[1..] {
                    if k == at + step && rest.is_empty() || k == at + step && run.len() < 64 {
                        run.push(v);
                        at = k;
                    } else {
                        rest.push((k, v));
                    }
                }
                changed |= self.store_run(ty, &run);
                g = rest;
            }
        }
        changed
    }

    fn store_run(&mut self, ty: Ty, run: &[Val]) -> bool {
        let mut done = vec![false; run.len()];
        let mut changed = false;
        let mut n = (self.cost.width() / ty.bits()) as usize;
        while n >= 2 {
            // Vectors of less than 8 bytes are not worth handling.
            if n as u32 * ty.bits() < 64 {
                break;
            }
            let mut i = 0;
            while i + n <= run.len() {
                if done[i..i + n].contains(&true) {
                    i += 1;
                    continue;
                }
                if self.try_stores(&run[i..i + n]) {
                    done[i..i + n].fill(true);
                    changed = true;
                    i += n;
                } else {
                    i += 1;
                }
            }
            n /= 2;
        }
        changed
    }

    fn try_stores(&mut self, s: &[Val]) -> bool {
        self.start();
        let vals: Vec<Val> = s.iter().map(|&v| self.f.inst(v).va()).collect();
        // Cheap rejection: something must look alike in what is stored.
        let f = &*self.f;
        let alike = vals.windows(2).filter(|w| f.op(w[0]) == f.op(w[1]) || f.op(w[0]).is_const() && f.op(w[1]).is_const()).count();
        if alike * 2 < vals.len() - 1 {
            return false;
        }
        let root = self.node(Kind::Store, s);
        let val = self.build(&vals, 0);
        self.nodes[root as usize].ops.push(val);
        self.finish(0)
    }

    /// Vectors written lane by lane, all their lanes: what is written may be one operation.
    fn inserts(&mut self, b: Block) -> bool {
        let mut changed = false;
        let mut v = self.f.term(b);
        while v.is_some() {
            let prev = self.f.prev(v);
            if self.f.op(v) == Op::InsertElt && self.built(v, b) {
                changed = true;
                v = self.back(prev, b);
            } else {
                v = prev;
            }
        }
        changed
    }
    fn built(&mut self, last: Val, b: Block) -> bool {
        let ty = self.f.ty(last);
        let n = ty.lanes() as usize;
        if !(2..=32).contains(&n) || !Cost::lane_ok(ty.scalar()) || ty.bits() < 64 || ty.bits() > self.cost.width() {
            return false;
        }
        // From the last lane written to the first one; what was there before does not matter, as all are.
        let mut lanes = vec![Val::NONE; n];
        let (mut chain, mut at) = (Vec::new(), last);
        while lanes.contains(&Val::NONE) {
            let i = *self.f.inst(at);
            if i.op != Op::InsertElt {
                return false;
            }
            let Some(k) = self.f.as_iconst(i.vc()).filter(|&k| k < n as u64) else { return false };
            if self.f.block_of(at) != b || at != last && !self.one_use(at) {
                return false;
            }
            chain.push(at);
            if lanes[k as usize].is_none() {
                lanes[k as usize] = i.vb();
            }
            at = i.va();
        }
        self.start();
        self.inner.extend(chain.iter().copied());
        let root = self.build(&lanes, 0);
        if matches!(self.nodes[root as usize].kind, Kind::Gather | Kind::Splat | Kind::Const) {
            return false;
        }
        let writes: i32 = lanes.iter().enumerate().filter(|x| !self.f.op(*x.1).is_const()).map(|(k, _)| self.cost.insert(ty.scalar(), k as u32)).sum();
        self.wants(vec![root], last);
        if !self.finish(-writes) {
            return false;
        }
        let new = self.vecs[0];
        self.replace(last, new, |_, _| true);
        for v in chain {
            self.f.remove(v);
        }
        self.stale[b.ix()] = true;
        true
    }

    /// Values that this root of the tree takes one by one: they stay wanted, even if a bundle makes them too.
    fn loose(&self, id: u32, out: &mut Set<Val>) {
        let n = &self.nodes[id as usize];
        match n.kind {
            Kind::Concat(a, b) => {
                self.loose(a, out);
                self.loose(b, out);
            }
            Kind::Gather | Kind::Splat => out.extend(n.lanes.iter().copied()),
            _ => {}
        }
    }
    /// The vectors of these nodes will be asked for at `at`, by something new.
    fn wants(&mut self, roots: Vec<u32>, at: Val) {
        let mut loose = Set::default();
        for &r in &roots {
            self.loose(r, &mut loose);
        }
        self.wanted = loose;
        self.wanted_at = at;
        self.roots = Some((roots, at));
    }

    fn phis(&mut self, b: Block) -> bool {
        let phis: Vec<Val> = self.f.block_insts(b).take_while(|&v| self.f.op(v) == Op::Phi).collect();
        let mut changed = false;
        let mut i = 0;
        while i + 1 < phis.len() {
            let ty = self.f.ty(phis[i]);
            if !ty.is_float() || !Cost::lane_ok(ty) || self.f.block_of(phis[i]).is_none() {
                i += 1;
                continue;
            }
            let mut n = (self.cost.width() / ty.bits()) as usize;
            let mut ok = false;
            while n >= 2 && !ok {
                if i + n <= phis.len() {
                    let s = &phis[i..i + n];
                    if s.iter().all(|&p| self.f.ty(p) == ty && !self.f.block_of(p).is_none()) {
                        self.start();
                        self.build(s, 0);
                        ok = self.nodes[0].kind == Kind::Phi && self.finish(0);
                    }
                }
                n /= if ok { 1 } else { 2 };
            }
            changed |= ok;
            i += if ok { n } else { 1 };
        }
        changed
    }

    /// `x * k + y * k` is `(x + y) * k`, for integers: one multiplication instead of many, and a plain sum that vectors like.
    fn factor(&mut self, b: Block) -> bool {
        let mut changed = false;
        let mut v = self.f.term(b);
        while v.is_some() {
            let prev = self.f.prev(v);
            if self.sums(v) && !self.users(v).any(|u| self.sums(u) && self.f.block_of(u) == b && self.one_use(v)) {
                if self.factor_sum(v, b) {
                    changed = true;
                    v = self.back(prev, b);
                    continue;
                }
            }
            v = prev;
        }
        changed
    }
    fn sums(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        matches!(i.op, Op::Add | Op::Sub) && matches!(i.ty, Ty::I8 | Ty::I16 | Ty::I32 | Ty::I64)
    }
    fn factor_sum(&mut self, root: Val, b: Block) -> bool {
        // The terms, and which ones are taken away.
        let mut terms: Vec<(Val, bool)> = Vec::new();
        let mut inside = vec![(root, false)];
        let mut at = 0;
        while at < inside.len() {
            let (v, minus) = inside[at];
            let i = *self.f.inst(v);
            for (o, m) in [(i.va(), minus), (i.vb(), minus ^ (i.op == Op::Sub))] {
                if self.sums(o) && self.f.block_of(o) == b && self.one_use(o) && inside.len() < MAX_TERMS {
                    inside.push((o, m));
                } else {
                    terms.push((o, m));
                }
            }
            at += 1;
        }
        // (factor, term, what is left of it)
        let mut found: Vec<(Val, usize, Val)> = Vec::new();
        for (n, &(t, _)) in terms.iter().enumerate() {
            let i = self.f.inst(t);
            if i.op == Op::Mul && self.f.block_of(t) == b && self.one_use(t) {
                found.push((i.vb(), n, i.va()));
                if i.va() != i.vb() {
                    found.push((i.va(), n, i.vb()));
                }
            }
        }
        let most = found.iter().map(|x| (found.iter().filter(|y| y.0 == x.0).count(), Reverse(x.0))).max();
        let Some((count, Reverse(by))) = most.filter(|m| m.0 >= 2) else { return false };
        let ty = self.f.ty(root);
        let zero = self.f.iconst(ty, 0);
        let mut taken = vec![false; terms.len()];
        // Those added first: a sum that starts with a subtraction would need one more operation.
        let mut parts: Vec<(Val, bool)> = found.iter().filter(|x| x.0 == by).map(|x| { taken[x.1] = true; (x.2, terms[x.1].1) }).collect();
        debug_assert_eq!(count, parts.len());
        parts.sort_by_key(|p| p.1);
        let all = |s: &mut Self, first: Val, list: &[(Val, bool)]| {
            let mut acc = first;
            for &(x, minus) in list {
                acc = if acc == zero && !minus { x } else { s.insert(root, Inst::bin(if minus { Op::Sub } else { Op::Add }, ty, acc, x)) };
            }
            acc
        };
        let sum = all(self, zero, &parts);
        let product = self.insert(root, Inst::bin(Op::Mul, ty, sum, by));
        // What goes around a loop comes last: it waits for nothing else then.
        let mut rest: Vec<(Val, bool)> = terms.iter().zip(&taken).filter(|t| !t.1).map(|t| *t.0).collect();
        rest.sort_by_key(|t| self.f.op(t.0) == Op::Phi);
        let new = all(self, product, &rest);
        self.replace(root, new, |_, _| true);
        for (v, _) in inside {
            self.f.remove(v);
        }
        for (n, _) in taken.iter().enumerate().filter(|t| *t.1) {
            self.f.remove(terms[n].0);
        }
        self.stale[b.ix()] = true;
        true
    }

    /// Independent computations side by side, whatever becomes of them: divisions and square roots, which cost the same for one
    /// lane as for all, and the terms of sums whose order must stay (what is added is still added one by one).
    fn chains(&mut self, b: Block) -> bool {
        let mut slow: Vec<Val> = Vec::new();
        let mut terms: Vec<Vec<Val>> = Vec::new();
        for v in self.f.block_insts(b) {
            let i = self.f.inst(v);
            if !matches!(i.ty, Ty::F32 | Ty::F64) {
                continue;
            }
            match i.op {
                Op::FDiv => slow.push(v),
                Op::Intrin if Intrinsic::from(i.sub) == Intrinsic::Sqrt => slow.push(v),
                // The last addition of a sum.
                Op::FAdd | Op::FSub if !self.users(v).any(|u| self.adds(u, v)) => {
                    let (mut at, mut list) = (v, Vec::new());
                    while list.len() < MAX_TERMS {
                        let i = self.f.inst(at);
                        list.push(i.vb());
                        let sum = i.va();
                        if self.f.block_of(sum) != b || !matches!(self.f.op(sum), Op::FAdd | Op::FSub) || !self.one_use(sum) {
                            list.push(sum);
                            break;
                        }
                        at = sum;
                    }
                    if list.len() > 2 {
                        list.reverse();
                        terms.push(list);
                    }
                }
                _ => {}
            }
        }
        let mut changed = self.side_by_side(b, &slow, DOUBT);
        for t in terms {
            changed |= self.side_by_side(b, &t, 0);
        }
        changed
    }
    /// Is `u` a step of a sum that `v` is the running value of?
    fn adds(&self, u: Val, v: Val) -> bool {
        let i = self.f.inst(u);
        matches!(i.op, Op::FAdd | Op::FSub) && i.va() == v
    }

    /// Bundles made of `list`, values of block `b` in its order, that gain more than `doubt`. Each one takes as partners those before it that
    /// look most like it.
    fn side_by_side(&mut self, b: Block, list: &[Val], doubt: i32) -> bool {
        let mut left = list.to_vec();
        let mut changed = false;
        loop {
            // Constants, values of other blocks, those that a tree took.
            left.retain(|&v| self.f.block_of(v) == b);
            if left.len() < 2 {
                return changed;
            }
            let last = left.pop().unwrap();
            let mut n = (self.cost.width() / self.f.ty(last).bits()) as usize;
            while n >= 2 && n as u32 * self.f.ty(last).bits() >= 64 {
                if left.len() + 1 >= n {
                    let mut lanes = vec![last];
                    let mut from = left.len();
                    while lanes.len() < n && from > 0 {
                        // Ties go to the closest one.
                        let first = from.saturating_sub(PARTNERS);
                        let best = (first..from).rev().max_by_key(|&k| (self.score(left[k], lanes[0], 3), k)).unwrap();
                        lanes.insert(0, left[best]);
                        from = best;
                    }
                    if lanes.len() == n {
                        self.start();
                        let root = self.build(&lanes, 0);
                        if self.nodes[root as usize].kind.is_bundle() && self.finish(doubt) {
                            left.retain(|v| !lanes.contains(v));
                            changed = true;
                            break;
                        }
                    }
                }
                n /= 2;
            }
        }
    }

    /// A scalar that has become a lane since it was repeated on all lanes of a vector: one shuffle does both.
    fn tidy(&mut self) {
        for b in self.f.layout.clone() {
            let mut v = self.f.first(b);
            while v.is_some() {
                let i = *self.f.inst(v);
                if i.op == Op::Shuffle && self.f.op(i.va()) == Op::InsertElt {
                    let d = *self.f.inst(i.va());
                    let n = i.ty.lanes();
                    let same = self.f.extra[i.c as usize..][..n as usize].iter().all(|&l| l == 0) && self.f.as_iconst(d.vc()) == Some(0);
                    if same
                        && let Some((from, l)) = self.lane_of(d.vb())
                        && self.f.ty(from) == i.ty
                    {
                        let c = self.f.add_extra(&vec![l; n as usize]);
                        let poison = self.f.poison(i.ty);
                        *self.f.inst_mut(v) = Inst::new(Op::Shuffle, i.ty, from.0, poison.0, c);
                    }
                }
                v = self.f.next(v);
            }
        }
    }

    /// Sums (and products, minima...) of many terms: the terms are bundled, then added across.
    fn reductions(&mut self, b: Block) -> bool {
        let mut changed = false;
        let mut v = self.f.term(b);
        while v.is_some() {
            let prev = self.f.prev(v);
            if self.reduction_op(v).is_some() {
                // Only from the last operation of the chain.
                let op = self.reduction_op(v);
                let mut users = self.users(v);
                let first = users.next();
                let last = users.next().is_some() || first.is_none_or(|u| self.reduction_op(u) != op || self.f.block_of(u) != b);
                drop(users);
                if last && (self.dots(v) || self.reduction(v)) {
                    changed = true;
                    v = self.back(prev, b);
                    continue;
                }
            }
            v = prev;
        }
        changed
    }
    /// Where to go on in `b` after a change: `prev`, or from the end again if it is gone.
    fn back(&self, prev: Val, b: Block) -> Val {
        if prev.is_none() || self.f.block_of(prev) == b { prev } else { self.f.term(b) }
    }
    /// The intrinsic that does this operation across a vector.
    fn reduction_op(&self, v: Val) -> Option<Intrinsic> {
        let i = self.f.inst(v);
        if !Cost::lane_ok(i.ty) {
            return None;
        }
        Some(match i.op {
            Op::Add => Intrinsic::ReduceAdd,
            Op::Mul => Intrinsic::ReduceMul,
            Op::And => Intrinsic::ReduceAnd,
            Op::Or => Intrinsic::ReduceOr,
            Op::Xor => Intrinsic::ReduceXor,
            Op::FAdd if i.flags.has(Fl::REASSOC) => Intrinsic::ReduceFAdd,
            Op::FMul if i.flags.has(Fl::REASSOC) => Intrinsic::ReduceFMul,
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::SMin => Intrinsic::ReduceSMin,
                Intrinsic::SMax => Intrinsic::ReduceSMax,
                Intrinsic::UMin => Intrinsic::ReduceUMin,
                Intrinsic::UMax => Intrinsic::ReduceUMax,
                _ => return None,
            },
            _ => return None,
        })
    }
    fn two_args(&self, v: Val) -> [Val; 2] {
        let i = self.f.inst(v);
        if i.op == Op::Intrin {
            let a = self.f.args(v);
            [a[0], a[1]]
        } else {
            [i.va(), i.vb()]
        }
    }

    /// The two extensions of 16-bit numbers that `v`, of 32 bits or more, is the product of; and what goes away with `v`.
    fn short_product(&self, v: Val, b: Block) -> Option<([Val; 2], Vec<Val>)> {
        let mut with = vec![v];
        let mut m = v;
        if self.f.op(m) == Op::SExt && self.f.ty(self.f.inst(m).va()) == Ty::I32 {
            m = self.f.inst(m).va();
            with.push(m);
        }
        let i = *self.f.inst(m);
        if i.op != Op::Mul || with.iter().any(|&w| self.f.block_of(w) != b || !self.one_use(w)) {
            return None;
        }
        let mut of = [Val::NONE; 2];
        for (k, o) in [i.va(), i.vb()].into_iter().enumerate() {
            let j = self.f.inst(o);
            if j.op != Op::SExt || self.f.ty(j.va()) != Ty::I16 {
                return None;
            }
            of[k] = o;
        }
        Some((of, with))
    }

    /// Sums of products of 16-bit numbers: one instruction (pmaddwd) makes eight products and adds them two by two. When the sum has 64 bits,
    /// two products can make 2^31, one too many for 32 bits; the opposite never does: it is what gets widened, and taken away.
    fn dots(&mut self, root: Val) -> bool {
        let (ty, b) = (self.f.ty(root), self.f.block_of(root));
        if self.f.op(root) != Op::Add || !matches!(ty, Ty::I32 | Ty::I64) {
            return false;
        }
        let (mut chain, mut leaves) = (vec![root], Vec::new());
        let mut at = 0;
        while at < chain.len() {
            let i = *self.f.inst(chain[at]);
            for o in [i.va(), i.vb()] {
                if self.f.op(o) == Op::Add && self.f.block_of(o) == b && self.one_use(o) && chain.len() < 256 {
                    chain.push(o);
                } else {
                    leaves.push(o);
                }
            }
            at += 1;
        }
        // The products, both sides sorted: the same array on the same side, by address.
        let mut found: Vec<(usize, [Val; 2], Vec<Val>)> = Vec::new();
        for (n, &l) in leaves.iter().enumerate() {
            if let Some((of, with)) = self.short_product(l, b) {
                found.push((n, of, with));
            }
        }
        if found.len() < 8 {
            return false;
        }
        // Asked again each time: a tree may have changed what is extended.
        let place = |s: &mut Self, v: Val| Some(s.f.inst(v).va()).filter(|&v| s.f.op(v) == Op::Load && is_simple(s.f, v)).map(|v| s.polys.get(s.f, s.f.inst(v).va()));
        let first = [place(self, found[0].1[0]), place(self, found[0].1[1])];
        let mut keyed: Vec<(i64, usize)> = Vec::new();
        for (k, x) in found.iter_mut().enumerate() {
            let p = [place(self, x.1[0]), place(self, x.1[1])];
            let far = |a: &Option<crate::poly::Poly>, b: &Option<crate::poly::Poly>| a.as_ref().zip(b.as_ref()).and_then(|(a, b)| a.distance(b));
            let (mut d, mut e) = (far(&p[0], &first[0]), far(&p[1], &first[1]));
            if d.is_none() && e.is_none() {
                (d, e) = (far(&p[1], &first[0]), far(&p[0], &first[1]));
                if d.is_some() || e.is_some() {
                    x.1.swap(0, 1);
                }
            }
            // By the side that is in memory.
            let Some(at) = (if first[1].is_some() { e } else { d }) else { continue };
            keyed.push((at, k));
        }
        keyed.sort_unstable();
        let mut done = vec![false; leaves.len()];
        // By number of products: the sums so far.
        let mut sums: Vec<(usize, Val)> = Vec::new();
        let half = |n: usize| Ty::vec(n as u32 / 2, Ty::I32).unwrap();
        let mut at = 0;
        while at + 8 <= keyed.len() {
            let mut n = (self.cost.width() / 16) as usize;
            let mut ok = false;
            while n >= 8 && !ok {
                if at + n <= keyed.len() {
                    let group: Vec<usize> = keyed[at..at + n].iter().map(|k| k.1).collect();
                    self.start();
                    self.inner.extend(chain.iter().copied());
                    for &k in &group {
                        self.inner.extend(found[k].2.iter().copied());
                    }
                    // The extensions that nothing else reads go as well.
                    let mut scalar = 0;
                    let mut wide: Vec<Val> = Vec::new();
                    for &k in &group {
                        let m = *self.f.inst(*found[k].2.last().unwrap());
                        scalar += 4 + found[k].2.len() as i32 - 1;
                        wide.extend([m.va(), m.vb()].into_iter().filter(|&w| !leaves.contains(&w) && self.users(w).all(|u| self.inner.contains(&u))));
                    }
                    self.inner.extend(wide.iter().copied());
                    let side = |j: usize| -> Vec<Val> { group.iter().map(|&k| self.f.inst(found[k].1[j]).va()).collect() };
                    let (x, y) = (side(0), side(1));
                    let (x, y) = (self.build(&x, 0), self.build(&y, 0));
                    let regs = self.cost.regs(Ty::I16, n as u32);
                    let widen = Shape { op: Op::SExt, sub: 0, ty: Ty::I64, from: Ty::I32, n: n as u32 / 2, arg: Arg::Any };
                    let extra = 4 * regs + if ty == Ty::I64 { 2 * regs + self.cost.op(widen) + 2 * self.cost.regs(Ty::I64, n as u32 / 2) } else { 0 } - scalar;
                    self.wants(vec![x, y], root);
                    self.wanted.extend(leaves.iter().enumerate().filter(|l| !done[l.0]).map(|l| *l.1));
                    if self.finish(extra) {
                        ok = true;
                        self.renew(&mut leaves);
                        let (x, y) = (self.vecs[0], self.vecs[1]);
                        let madd = if n == 8 { Intrinsic::X86Pmaddwd128 } else { Intrinsic::X86Pmaddwd256 };
                        let args = self.f.add_extra_vals(&[x, y]);
                        let mut p = self.insert(root, Inst { sub: madd as u16, ..Inst::new(Op::Intrin, half(n), args, 2, 0) });
                        if ty == Ty::I64 {
                            let zero = self.f.zero(half(n));
                            p = self.insert(root, Inst::bin(Op::Sub, half(n), zero, p));
                            p = self.insert(root, Inst::un(Op::SExt, Ty::vec(n as u32 / 2, Ty::I64).unwrap(), p));
                        }
                        match sums.iter_mut().find(|s| s.0 == n) {
                            Some(s) => {
                                let t = self.f.ty(p);
                                s.1 = self.insert(root, Inst::bin(Op::Add, t, s.1, p));
                            }
                            None => sums.push((n, p)),
                        }
                        for &k in &group {
                            done[found[k].0] = true;
                            for &v in &found[k].2 {
                                self.f.remove(v);
                            }
                        }
                        for v in wide {
                            if !self.f.block_of(v).is_none() {
                                self.stale[self.f.block_of(v).ix()] = true;
                                self.f.remove(v);
                            }
                        }
                        self.stale[b.ix()] = true;
                    }
                }
                if !ok {
                    n /= 2;
                }
            }
            at += if ok { n } else { 1 };
        }
        if sums.is_empty() {
            return false;
        }
        // The rest, what goes around a loop last.
        let mut rest: Vec<Val> = leaves.iter().zip(&done).filter(|x| !x.1).map(|x| *x.0).collect();
        rest.sort_by_key(|&v| self.f.op(v) == Op::Phi);
        let mut acc = Val::NONE;
        for (_, v) in sums {
            let args = self.f.add_extra_vals(&[v]);
            let x = self.insert(root, Inst { sub: Intrinsic::ReduceAdd as u16, ..Inst::new(Op::Intrin, ty, args, 1, 0) });
            acc = if acc.is_none() { x } else { self.insert(root, Inst::bin(Op::Add, ty, acc, x)) };
        }
        if ty == Ty::I64 {
            let zero = self.f.iconst(ty, 0);
            let first = if rest.is_empty() { zero } else { rest.remove(0) };
            acc = self.insert(root, Inst::bin(Op::Sub, ty, first, acc));
        }
        for v in rest {
            acc = self.insert(root, Inst::bin(Op::Add, ty, acc, v));
        }
        self.replace(root, acc, |_, _| true);
        for v in chain {
            self.f.remove(v);
        }
        self.stale[b.ix()] = true;
        true
    }

    /// Terms that the last tree made as lanes of a vector are now taken from it.
    fn renew(&self, terms: &mut [Val]) {
        terms.iter_mut().for_each(|v| *v = self.scalar(*v));
    }

    fn reduction(&mut self, root: Val) -> bool {
        let (rop, block, proto) = (self.reduction_op(root), self.f.block_of(root), *self.f.inst(root));
        let (mut leaves, mut chain) = (Vec::new(), vec![root]);
        let mut flags = proto.flags;
        let mut i = 0;
        while i < chain.len() {
            for o in self.two_args(chain[i]) {
                if self.reduction_op(o) == rop && self.f.block_of(o) == block && self.one_use(o) && chain.len() < 256 {
                    flags = Fl(flags.0 & self.f.inst(o).flags.0);
                    chain.push(o);
                } else {
                    leaves.push(o);
                }
            }
            i += 1;
        }
        if leaves.len() < 4 {
            return false;
        }
        leaves.reverse();
        // Terms that look alike together; loads of one array by address.
        let mut keyed: Vec<((Op, u16, u32, i64), usize, Val)> = Vec::new();
        let mut bases: Map<Vec<(crate::poly::Mono, i64)>, u32> = Map::default();
        for (n, &l) in leaves.iter().enumerate() {
            if self.f.op(l).is_global() || self.f.block_of(l) != block || !self.one_use(l) {
                continue;
            }
            let i = *self.f.inst(l);
            // A product or a cast is sorted by the first load below it.
            let mut p = l;
            for _ in 0..4 {
                let j = self.f.inst(p);
                if j.op == Op::Load || self.f.op(p).is_global() || j.op == Op::Phi {
                    break;
                }
                let mut o = Val::NONE;
                self.f.each_operand(p, |x| if o.is_none() && !self.f.op(x).is_global() { o = x });
                if o.is_none() {
                    break;
                }
                p = o;
            }
            let (mut base, mut k) = (u32::MAX, 0);
            if self.f.op(p) == Op::Load {
                let a = self.polys.get(self.f, self.f.inst(p).va());
                let next = bases.len() as u32;
                base = *bases.entry(a.terms).or_insert(next);
                k = a.k;
            }
            let sub = if i.op == Op::Load { 0 } else { i.sub };
            keyed.push(((i.op, sub, base, k), n, l));
        }
        keyed.sort_by(|a, b| (a.0.0, a.0.1, a.0.2, a.0.3, a.1).cmp(&(b.0.0, b.0.1, b.0.2, b.0.3, b.1)));
        let mut done: Vec<Val> = Vec::new();
        let mut sums: Vec<Val> = Vec::new();
        self.start();
        let mut i = 0;
        while i < keyed.len() {
            let same = keyed[i..].iter().take_while(|k| k.0.0 == keyed[i].0.0 && k.0.1 == keyed[i].0.1).count();
            let max = (self.cost.width() / proto.ty.bits()) as usize;
            let mut n = max.min(if same < 2 { 1 } else { 1 << same.ilog2() });
            let mut ok = false;
            while n >= 4 || n >= 2 && proto.ty.bits() == 64 && !ok {
                self.start();
                self.inner.extend(chain.iter().copied());
                let lanes: Vec<Val> = keyed[i..i + n].iter().map(|k| k.2).collect();
                let tree = self.build(&lanes, 0);
                // The other terms are still to be read, even if this tree holds them too (a number and its minimum with zero).
                let times = |v: &[Val], l: Val| v.iter().filter(|&&x| x == l).count();
                self.wanted = leaves.iter().copied().filter(|&l| times(&leaves, l) > times(&lanes, l)).collect();
                self.wanted_at = root;
                let op = Shape { op: proto.op, sub: proto.sub, ty: proto.ty, from: proto.ty, n: n as u32, arg: Arg::Any };
                let one = self.cost.op(Shape { n: 1, ..op });
                // The first vector is added across, the next ones to it.
                let extra = if sums.is_empty() {
                    self.cost.reduce(self.cost.op(op).min(NEVER), proto.ty, n as u32) - (n as i32 - 1) * one
                } else {
                    self.cost.op(op).min(NEVER) - n as i32 * one
                };
                if self.nodes[tree as usize].kind.is_bundle() && self.finish(extra) {
                    sums.push(self.nodes[tree as usize].vec);
                    done.extend(lanes);
                    self.renew(&mut leaves);
                    ok = true;
                    break;
                }
                n /= 2;
            }
            i += if ok { n } else { 1 };
        }
        if sums.is_empty() {
            return false;
        }
        // What is left, and the sums across.
        let keep = Fl(if proto.op.is_float_bin() { flags.0 } else { 0 });
        let mut terms: Vec<Val> = Vec::new();
        // Vectors together first, the widest ones folded in two until they meet the others: one sum across for all.
        let mut join = |s: &mut Self, a: Val, b: Val| {
            let ty = s.f.ty(a);
            let i = if proto.op == Op::Intrin {
                let args = s.f.add_extra_vals(&[a, b]);
                Inst { a: args, ty, ..proto }
            } else {
                Inst::bin(proto.op, ty, a, b).with(keep)
            };
            s.insert(root, i)
        };
        sums.sort_by_key(|&v| self.f.ty(v).lanes());
        while sums.len() > 1 {
            let (a, b) = (sums.pop().unwrap(), *sums.last().unwrap());
            let (ty, n) = (self.f.ty(a), self.f.ty(a).lanes());
            let next = if ty == self.f.ty(b) {
                sums.pop();
                join(self, a, b)
            } else {
                let half = Ty::vec(n / 2, ty.scalar()).unwrap();
                let (lo, hi): (Vec<u32>, Vec<u32>) = ((0..n / 2).collect(), (n / 2..n).collect());
                let (lo, hi) = (self.shuffle(half, a, a, &lo, root), self.shuffle(half, a, a, &hi, root));
                join(self, lo, hi)
            };
            let at = sums.partition_point(|&v| self.f.ty(v).lanes() <= self.f.ty(next).lanes());
            sums.insert(at, next);
        }
        for v in sums {
            let ty = self.f.ty(v);
            let args = if proto.op.is_float_bin() {
                // The neutral element: -0.0 for a sum, 1 for a product.
                let bits = match (proto.op, ty.scalar()) {
                    (Op::FAdd, Ty::F32) => 1 << 31,
                    (Op::FAdd, _) => 1 << 63,
                    (_, Ty::F32) => 1f32.to_bits() as u64,
                    _ => 1f64.to_bits(),
                };
                vec![self.f.fconst(ty.scalar(), bits), v]
            } else {
                vec![v]
            };
            let a = self.f.add_extra_vals(&args);
            let i = Inst { sub: rop.unwrap() as u16, ..Inst::new(Op::Intrin, proto.ty, a, args.len() as u32, 0) };
            terms.push(self.insert(root, i.with(keep)));
        }
        let mut taken = done.clone();
        for l in leaves {
            if let Some(p) = taken.iter().position(|&d| d == l) {
                taken.swap_remove(p);
            } else {
                terms.push(l);
            }
        }
        let mut acc = terms[0];
        for &t in &terms[1..] {
            let i = if proto.op == Op::Intrin {
                let a = self.f.add_extra_vals(&[acc, t]);
                Inst { a, ..proto }
            } else {
                Inst::bin(proto.op, proto.ty, acc, t).with(keep)
            };
            acc = self.insert(root, i);
        }
        self.replace(root, acc, |_, _| true);
        for v in chain {
            self.f.remove(v);
        }
        self.stale[block.ix()] = true;
        true
    }

    // ---- growing the tree ----

    fn start(&mut self) {
        self.nodes.clear();
        self.bundled.clear();
        self.raw.clear();
        self.roots = None;
        self.wanted.clear();
        self.inner.clear();
        self.scalars.clear();
    }
    fn node(&mut self, kind: Kind, lanes: &[Val]) -> u32 {
        let id = self.nodes.len() as u32;
        if kind.is_bundle() {
            for (i, &v) in lanes.iter().enumerate() {
                self.bundled.insert(v, (id, i as u32));
            }
        }
        self.nodes.push(Node { kind, lanes: lanes.to_vec(), ops: Vec::new(), vec: Val::NONE, at: Block::NONE });
        id
    }

    fn build(&mut self, s: &[Val], depth: u32) -> u32 {
        let f = &*self.f;
        if s.iter().all(|&v| f.op(v).is_const() && !matches!(f.op(v), Op::SymAddr | Op::BlockAddr)) {
            return self.node(Kind::Const, s);
        }
        if s.iter().all(|&v| v == s[0]) {
            return self.node(Kind::Splat, s);
        }
        // The same operand twice, as in x * x.
        if let Some(n) = self.nodes.iter().position(|n| matches!(n.kind, Kind::Gather | Kind::Taken(..)) && n.lanes == s) {
            return n as u32;
        }
        if let Some(k) = self.taken(s) {
            return self.node(k, s);
        }
        // Already there, maybe in another order.
        if let Some(&(n, _)) = self.bundled.get(&s[0]) {
            let mask: Vec<u32> = s.iter().filter_map(|v| self.bundled.get(v).filter(|b| b.0 == n).map(|b| b.1)).collect();
            if mask.len() == s.len() {
                if s == self.nodes[n as usize].lanes {
                    return n;
                }
                if self.nodes[n as usize].lanes.len() == s.len() {
                    return self.node(Kind::Perm(n, mask), s);
                }
            }
            return self.gathered(s);
        }
        if depth > MAX_DEPTH || self.nodes.len() > MAX_NODES {
            return self.node(Kind::Gather, s);
        }
        // The same value on several lanes.
        let mut unique: Vec<Val> = Vec::with_capacity(s.len());
        let mask: Vec<u32> = s
            .iter()
            .map(|v| {
                unique.iter().position(|u| u == v).unwrap_or_else(|| {
                    unique.push(*v);
                    unique.len() - 1
                }) as u32
            })
            .collect();
        if unique.len() < s.len() {
            // Widened by repeating: the shuffle works on vectors of the same number of lanes.
            if unique.len() >= 2 && unique.len().is_power_of_two() && self.alike(&unique) {
                let n = self.build(&unique, depth);
                if self.nodes[n as usize].kind.is_bundle() || matches!(self.nodes[n as usize].kind, Kind::Perm(..)) {
                    return self.node(Kind::Perm(n, mask), s);
                }
            }
            return self.node(Kind::Gather, s);
        }
        if !self.alike(s) {
            if s.len() >= 4 {
                let (lo, hi) = s.split_at(s.len() / 2);
                if self.f.ty(s[0]).bits() * lo.len() as u32 >= 64 && self.alike(lo) && self.alike(hi) {
                    let lo = self.build(lo, depth + 1);
                    let hi = self.build(hi, depth + 1);
                    return self.node(Kind::Concat(lo, hi), s);
                }
            }
            return self.gathered(s);
        }
        self.bundle(s, depth)
    }

    /// Lane by lane, or by another load of the same memory.
    fn gathered(&mut self, s: &[Val]) -> u32 {
        let f = &*self.f;
        let b = f.block_of(s[0]);
        let like = |v: Val| f.op(v) == Op::Load && f.block_of(v) == b && is_simple(f, v) && f.ty(v) == f.ty(s[0]);
        let loads = !b.is_none() && s.iter().all(|&v| like(v));
        let some = s.iter().any(|v| self.bundled.contains_key(v));
        let again = loads && some && Cost::lane_ok(f.ty(s[0])) && {
            self.load_order(s).is_some_and(|o| o.iter().enumerate().all(|(i, &o)| i as u32 == o))
        };
        self.node(if again { Kind::Again } else { Kind::Gather }, s)
    }

    /// The vector and the lane that `v` was taken from.
    fn lane_of(&self, v: Val) -> Option<(Val, u32)> {
        let i = self.f.inst(v);
        (i.op == Op::ExtractElt).then(|| Some((i.va(), self.f.as_iconst(i.vb())? as u32))).flatten()
    }
    fn taken(&self, s: &[Val]) -> Option<Kind> {
        let from: Vec<(Val, u32)> = s.iter().map(|&v| self.lane_of(v)).collect::<Option<_>>()?;
        let a = from[0].0;
        let b = from.iter().map(|l| l.0).find(|&v| v != a).unwrap_or(a);
        // Of one type, as long as what is wanted or longer.
        let ty = self.f.ty(a);
        let n = ty.lanes();
        if n < s.len() as u32 {
            return None;
        }
        let fits = |v: Val, l: u32| (v == a || v == b) && self.f.ty(v) == ty && l < n;
        let mask = || from.iter().map(|&(v, l)| if v == a { l } else { n + l }).collect();
        from.iter().all(|&(v, l)| fits(v, l)).then(|| Kind::Taken(a, b, mask()))
    }

    /// Could these be one bundle? They are instructions of one block and one operation (or an operation and its opposite),
    /// not in the tree yet. Loads must be neighbours.
    fn alike(&mut self, s: &[Val]) -> bool {
        let f = &*self.f;
        let (first, block) = (*f.inst(s[0]), f.block_of(s[0]));
        if block.is_none() || !(Cost::lane_ok(first.ty) || first.ty == Ty::I1) {
            return false;
        }
        let mut other = first.op;
        for &v in s {
            let i = f.inst(v);
            if f.block_of(v) != block || i.ty != first.ty || self.bundled.contains_key(&v) || self.inner.contains(&v) {
                return false;
            }
            if i.op != first.op {
                let pair = matches!((first.op, i.op), (Op::Add, Op::Sub) | (Op::Sub, Op::Add) | (Op::FAdd, Op::FSub) | (Op::FSub, Op::FAdd));
                if !pair {
                    return false;
                }
                other = i.op;
            }
        }
        if other != first.op {
            return true;
        }
        match first.op {
            Op::Load => s.iter().all(|&v| is_simple(f, v)) && first.ty != Ty::I1 && (self.load_order(s).is_some() || self.every(s).is_some()),
            Op::Phi => true,
            Op::ICmp | Op::FCmp => {
                let ty = f.ty(first.va());
                Cost::lane_ok(ty)
                    && s.iter().all(|&v| {
                        let i = f.inst(v);
                        f.ty(i.va()) == ty && (i.sub == first.sub || swapped(i) == first.sub)
                    })
            }
            op if op.is_cast() => {
                let ty = f.ty(first.va());
                (Cost::lane_ok(ty) || ty == Ty::I1) && s.iter().all(|&v| f.ty(f.inst(v).va()) == ty)
            }
            Op::Select => s.iter().all(|&v| f.ty(f.inst(v).va()) == Ty::I1),
            Op::Intrin => {
                let id = Intrinsic::from(first.sub);
                lanewise(id) && s.iter().all(|&v| f.inst(v).sub == first.sub && f.ty(f.args(v)[0]) == first.ty) && {
                    // A flag argument must be the same everywhere.
                    let last = |v: Val| *f.args(v).last().unwrap();
                    !has_flag(id) || s.iter().all(|&v| last(v) == last(s[0]))
                }
            }
            Op::FNeg | Op::Freeze => true,
            op if op.is_int_bin() || op.is_float_bin() => first.ty != Ty::I1 || matches!(op, Op::And | Op::Or | Op::Xor),
            _ => false,
        }
    }

    /// Where each load goes in the vector that covers them all.
    fn load_order(&mut self, s: &[Val]) -> Option<Vec<u32>> {
        let step = self.f.ty(s[0]).store_bytes() as i64;
        let first = self.polys.get(self.f, self.f.inst(s[0]).va());
        let mut at = Vec::with_capacity(s.len());
        for &v in s {
            at.push(self.polys.get(self.f, self.f.inst(v).va()).distance(&first)?);
        }
        let min = *at.iter().min().unwrap();
        let mut seen = 0u64;
        for a in &mut at {
            *a -= min;
            if *a % step != 0 || *a / step >= s.len() as i64 {
                return None;
            }
            *a /= step;
            seen |= 1 << *a;
        }
        (seen.count_ones() as usize == s.len()).then(|| at.iter().map(|&a| a as u32).collect())
    }

    /// Lanes at a regular distance, when all that is between them can be read too.
    fn every(&mut self, s: &[Val]) -> Option<Kind> {
        let ty = self.f.ty(s[0]);
        let size = ty.store_bytes() as i64;
        if !matches!(ty, Ty::I8 | Ty::I16) || s.len() < 4 {
            return None;
        }
        let first = self.polys.get(self.f, self.f.inst(s[0]).va());
        let mut at = Vec::with_capacity(s.len());
        for &v in s {
            at.push(self.polys.get(self.f, self.f.inst(v).va()).distance(&first)?);
        }
        let step = at[1];
        if step <= size || step > 8 || !(step as u64).is_power_of_two() || at.iter().enumerate().any(|(i, &a)| a != i as i64 * step) {
            return None;
        }
        // Around the first lane: the integer it is a part of starts at one of these places.
        let len = step * s.len() as i64;
        // At a multiple of the distance rather than elsewhere: the other fields then want the same vectors.
        let k = self.place(s[0])?.k;
        let whole = |p: &i64| (k - p * size).rem_euclid(step) != 0;
        let mut parts: Vec<i64> = (0..step / size).collect();
        parts.sort_by_key(whole);
        let (part, alias) = parts.into_iter().find_map(|p| Some((p, self.readable(s[0], -p * size, len)?)))?;
        Some(Kind::Every { ty: Ty::int(step as u32 * 8), part: part as u32, alias })
    }
    /// Can `len` bytes (128 at most) from `v`'s address plus `from` be read wherever `v` is? Gives alias information that is true of them.
    fn readable(&mut self, v: Val, from: i64, len: i64) -> Option<u32> {
        let here = self.place(v)?;
        if len > 128 {
            return None;
        }
        // Other accesses of the block, with nothing in between that might not come back or give the memory away.
        let all = u128::MAX >> (128 - len);
        let (mut seen, mut who) = (0u128, Vec::new());
        for back in [true, false] {
            let mut at = v;
            for _ in 0..MAX_NEAR {
                if at.is_none() || seen == all {
                    break;
                }
                if self.f.op(at) == Op::Call || touch(self.f, at) == Touch::Barrier {
                    break;
                }
                if let Some(p) = self.place(at).filter(|p| p.class == here.class) {
                    let (lo, hi) = (p.k - here.k - from, p.k - here.k - from + p.size);
                    if hi > 0 && lo < len {
                        let (lo, hi) = (lo.max(0), hi.min(len));
                        seen |= (u128::MAX >> (128 - (hi - lo))) << lo;
                        who.push(at);
                    }
                }
                at = if back { self.f.prev(at) } else { self.f.next(at) };
            }
        }
        if seen == all {
            return Some(merge_alias(self.f, &who));
        }
        let p = self.polys.get(self.f, access(self.f, v)?.0);
        let size = crate::search::size_of(self.ctx, self.f, &self.polys, &p)?;
        (p.terms.len() == 1 && p.k + from >= 0 && p.k + from + len <= size).then_some(0)
    }

    fn bundle(&mut self, s: &[Val], depth: u32) -> u32 {
        let first = *self.f.inst(s[0]);
        let f = &*self.f;
        match first.op {
            Op::Load => {
                let Some(order) = self.load_order(s) else {
                    let k = self.every(s).unwrap();
                    return self.node(k, s);
                };
                if order.iter().enumerate().all(|(i, &o)| i as u32 == o) {
                    return self.node(Kind::Load, s);
                }
                let mut sorted = s.to_vec();
                for (i, &o) in order.iter().enumerate() {
                    sorted[o as usize] = s[i];
                }
                let n = self.node(Kind::Load, &sorted);
                self.node(Kind::Perm(n, order), s)
            }
            Op::Phi => {
                let preds: Vec<Block> = f.phi_pairs(s[0]).map(|p| p.1).collect();
                let mut ins: Vec<Vec<Val>> = Vec::with_capacity(preds.len());
                for &p in &preds {
                    match s.iter().map(|&v| f.phi_from(v, p)).collect::<Option<Vec<Val>>>() {
                        Some(i) => ins.push(i),
                        None => return self.node(Kind::Gather, s),
                    }
                }
                let n = self.node(Kind::Phi, s);
                for i in ins {
                    let o = self.build(&i, depth + 1);
                    self.nodes[n as usize].ops.push(o);
                }
                n
            }
            Op::Select if s.iter().all(|&v| f.inst(v).va() == first.va()) => {
                let (t, e): (Vec<Val>, Vec<Val>) = s.iter().map(|&v| (f.inst(v).vb(), f.inst(v).vc())).unzip();
                let n = self.node(Kind::SelectOne, s);
                let t = self.build(&t, depth + 1);
                let e = self.build(&e, depth + 1);
                self.nodes[n as usize].ops = vec![t, e];
                n
            }
            _ => {
                let count = match first.op {
                    Op::Select => 3,
                    Op::Intrin => f.args(s[0]).len() - has_flag(Intrinsic::from(first.sub)) as usize,
                    op if op.is_cast() || matches!(op, Op::FNeg | Op::Freeze) => 1,
                    _ => 2,
                };
                let mut cols: Vec<Vec<Val>> = vec![Vec::with_capacity(s.len()); count];
                for &v in s {
                    let i = f.inst(v);
                    let mut k = 0;
                    f.each_operand(v, |o| {
                        if k < count {
                            cols[k].push(o);
                        }
                        k += 1;
                    });
                    if matches!(i.op, Op::ICmp | Op::FCmp) && i.sub != first.sub {
                        let (a, b) = (cols[0].pop().unwrap(), cols[1].pop().unwrap());
                        cols[0].push(b);
                        cols[1].push(a);
                    }
                }
                let mut alt = 0u64;
                let mut other = first.op;
                for (l, &v) in s.iter().enumerate() {
                    if f.op(v) != first.op {
                        alt |= 1 << l;
                        other = f.op(v);
                    }
                }
                self.align_operands(s, &mut cols);
                let n = self.node(if alt != 0 { Kind::Alt(other, alt) } else { Kind::Same }, s);
                for c in cols {
                    let o = self.build(&c, depth + 1);
                    self.nodes[n as usize].ops.push(o);
                }
                n
            }
        }
    }

    /// Swaps the operands of commutative lanes so that both columns look like something.
    fn align_operands(&mut self, s: &[Val], cols: &mut [Vec<Val>]) {
        if cols.len() != 2 {
            return;
        }
        let commutes = |f: &Func, v: Val| {
            let i = f.inst(v);
            i.op.is_commutative()
                || i.op == Op::Intrin && commutative(Intrinsic::from(i.sub))
                || i.op == Op::ICmp && i.sub <= 1
                || i.op == Op::FCmp && swapped(i) == i.sub
        };
        for l in 1..s.len() {
            if !commutes(self.f, s[l]) {
                continue;
            }
            let (a, b) = (cols[0][l], cols[1][l]);
            // A commutative first lane may be the odd one: try both of its orders with the second lane.
            if l == 1 && commutes(self.f, s[0]) {
                let (p, q) = (cols[0][0], cols[1][0]);
                let keep = self.score(p, a, 2) + self.score(q, b, 2);
                let swap = self.score(p, b, 2) + self.score(q, a, 2);
                if swap > keep {
                    cols[0][1] = b;
                    cols[1][1] = a;
                }
                continue;
            }
            let (p, q) = (cols[0][l - 1], cols[1][l - 1]);
            let keep = self.score(p, a, 2) + self.score(q, b, 2);
            let swap = self.score(p, b, 2) + self.score(q, a, 2);
            if swap > keep {
                cols[0][l] = b;
                cols[1][l] = a;
            }
        }
    }
    /// How well `b` follows `a` on the next lane.
    fn score(&mut self, a: Val, b: Val, depth: u32) -> i32 {
        if a == b {
            return 6;
        }
        let (x, y) = (*self.f.inst(a), *self.f.inst(b));
        if x.op.is_const() && y.op.is_const() {
            return 6;
        }
        if x.op != y.op || x.ty != y.ty || self.f.block_of(a) != self.f.block_of(b) {
            let pair = matches!((x.op, y.op), (Op::Add, Op::Sub) | (Op::Sub, Op::Add) | (Op::FAdd, Op::FSub) | (Op::FSub, Op::FAdd));
            return if pair && x.ty == y.ty { 2 } else { 0 };
        }
        if x.op == Op::Load {
            let (p, q) = (self.polys.get(self.f, x.va()), self.polys.get(self.f, y.va()));
            return match q.distance(&p) {
                Some(d) if d == x.ty.store_bytes() as i64 => 12,
                Some(d) if d.abs() <= 64 => 5,
                Some(_) => 3,
                None => 1,
            };
        }
        if x.op.is_global() || x.op == Op::Phi {
            return 1;
        }
        let mut best = 4;
        if depth > 0 && x.op != Op::Intrin && x.op != Op::Select && x.sub == y.sub {
            if x.op.is_int_bin() || x.op.is_float_bin() {
                let straight = self.score(x.va(), y.va(), depth - 1) + self.score(x.vb(), y.vb(), depth - 1);
                let cross = if x.op.is_commutative() {
                    self.score(x.va(), y.vb(), depth - 1) + self.score(x.vb(), y.va(), depth - 1)
                } else {
                    0
                };
                best += straight.max(cross) / 4;
            } else if x.op.is_cast() || x.op == Op::FNeg {
                best += self.score(x.va(), y.va(), depth - 1) / 2;
            }
        }
        best
    }

    // ---- cost ----

    fn arg_of(&self, n: u32) -> Arg {
        let n = &self.nodes[n as usize];
        match n.kind {
            Kind::Const if n.lanes.iter().all(|&v| v == n.lanes[0]) => {
                self.f.as_iconst(n.lanes[0]).map_or(Arg::Const, Arg::Splat)
            }
            Kind::Const => Arg::Const,
            Kind::Splat => Arg::Uniform,
            _ => Arg::Any,
        }
    }
    fn shape(&self, v: Val, n: u32, arg: Arg) -> Shape {
        let i = self.f.inst(v);
        let from = match i.op {
            Op::Intrin => i.ty,
            Op::Store => self.f.ty(i.va()),
            _ => self.f.ty(i.va()),
        };
        Shape { op: i.op, sub: i.sub, ty: if i.op == Op::Store { from } else { i.ty }, from, n, arg }
    }

    /// Vector minus scalar.
    fn tree_cost(&self) -> i32 {
        let mut total = 0;
        for (id, n) in self.nodes.iter().enumerate() {
            total += self.node_cost(id, n);
            if total > NEVER / 2 {
                return NEVER;
            }
        }
        total
    }
    fn node_cost(&self, id: usize, n: &Node) -> i32 {
        let lanes = n.lanes.len() as u32;
        let elt = self.f.ty(n.lanes[0]);
        let mut total = match &n.kind {
            Kind::Const => {
                let zero = n.lanes.iter().all(|&v| matches!(self.f.op(v), Op::Undef | Op::Poison) || self.f.inst(v).imm() == 0);
                if zero { 0 } else { 1 }
            }
            Kind::Splat => {
                let mut c = self.cost.splat(elt, lanes);
                if self.f.op(n.lanes[0]) == Op::Load && self.cost.avx2() {
                    c = 1;
                }
                self.hoisted(id as u32, c)
            }
            Kind::Gather => self.hoisted(id as u32, self.gather_cost(n)),
            Kind::Perm(from, _) => {
                if self.nodes[*from as usize].lanes.len() == n.lanes.len() {
                    self.cost.permute(elt, lanes)
                } else {
                    self.cost.permute(elt, lanes).max(2)
                }
            }
            Kind::Again => {
                // Scalars that had no other use.
                let alone = |v: Val| !self.bundled.contains_key(&v) && self.users(v).all(|u| self.bundled.contains_key(&u));
                2 * self.cost.regs(elt, lanes) - 2 * n.lanes.iter().filter(|&&v| alone(v)).count() as i32
            }
            Kind::Taken(a, b, mask) => {
                let from = self.f.ty(*a).lanes();
                let c = if a != b {
                    self.cost.shuffle2(elt, lanes)
                } else if mask.iter().enumerate().all(|(i, &l)| i as u32 == l) {
                    0
                } else {
                    self.cost.permute(elt, lanes)
                };
                // Scalars that nothing else wants any more.
                let alone = |v: Val| self.users(v).all(|u| self.bundled.contains_key(&u));
                let freed: i32 =
                    n.lanes.iter().zip(mask).filter(|(v, _)| alone(**v)).map(|(_, &l)| self.cost.extract(elt, l % from, from)).sum();
                self.hoisted(id as u32, c) - freed
            }
            Kind::Concat(..) => 2,
            Kind::Load => 2 * self.cost.regs(elt, lanes) - 2 * lanes as i32,
            Kind::Every { ty, part, .. } => {
                let cut = Shape { op: Op::Trunc, sub: 0, ty: elt, from: *ty, n: lanes, arg: Arg::Any };
                let regs = self.cost.regs(*ty, lanes);
                2 * regs + if *part != 0 { 2 * regs } else { 0 } + self.cost.op(cut) - 2 * lanes as i32
            }
            Kind::Store => {
                let elt = self.f.ty(self.f.inst(n.lanes[0]).va());
                2 * self.cost.regs(elt, lanes) - 2 * lanes as i32
            }
            Kind::Phi => 0,
            Kind::SelectOne => self.cost.op(self.shape(n.lanes[0], lanes, Arg::Any)) + 4 - self.scalar_cost(n),
            Kind::Same => {
                let arg = n.ops.get(1).map_or(Arg::Any, |&o| self.arg_of(o));
                let mut c = self.cost.op(self.shape(n.lanes[0], lanes, arg));
                if elt == Ty::I1 {
                    c = c.min(2);
                }
                c - self.scalar_cost(n)
            }
            Kind::Alt(op, mask) => {
                let s = self.shape(n.lanes[0], lanes, Arg::Any);
                let every_other = matches!(*mask & 3, 1 | 2) && (0..lanes).all(|l| (mask >> l & 1 != 0) == (mask >> (l & 1) & 1 != 0));
                if s.ty.is_float() && every_other && self.cost.feat.has(Feat::SSE3) && {
                    // addsub subtracts on even lanes.
                    (*op == Op::FSub) == (mask & 1 != 0)
                } {
                    self.cost.op(s) - self.scalar_cost(n)
                } else {
                    self.cost.op(s) + self.cost.op(Shape { op: *op, ..s }) + self.cost.blend(elt, lanes) - self.scalar_cost(n)
                }
            }
        };
            // Scalars still wanted outside.
            if n.kind.is_bundle() && n.kind != Kind::Store {
                for (l, &v) in n.lanes.iter().enumerate() {
                    if let Some(d) = self.outside(v) {
                        let c = self.cost.extract(elt, l as u32, lanes);
                        total += if d < self.depth[self.f.block_of(v).ix()] { c / 4 } else { c };
                    }
                }
            }
        total
    }
    fn scalar_cost(&self, n: &Node) -> i32 {
        n.lanes
            .iter()
            .map(|&v| {
                let i = self.f.inst(v);
                let arg = if i.op.is_int_bin() { self.f.as_iconst(i.vb()).map_or(Arg::Any, Arg::Splat) } else { Arg::Any };
                self.cost.op(self.shape(v, 1, arg))
            })
            .sum()
    }
    fn gather_cost(&self, n: &Node) -> i32 {
        let elt = self.f.ty(n.lanes[0]);
        let mut c = 0;
        let konst = n.lanes.iter().any(|&v| self.f.op(v).is_const());
        for (l, &v) in n.lanes.iter().enumerate() {
            if self.f.op(v).is_const() {
                continue;
            }
            // Loads straight into a lane, and values that already are in vectors, cost less than integers in registers.
            let mut one = self.cost.insert(elt, l as u32);
            if self.f.op(v) == Op::Load && self.one_use(v) && (elt.bits() >= 32 || self.cost.sse41()) {
                one = if elt.is_float() { one } else { one - 2 };
            }
            c += one;
        }
        let far = n.lanes.len() as u32 * elt.bits() > 128;
        c + 2 * konst as i32 + 2 * far as i32
    }
    /// The cost of making `n`, when it can be made out of the loop that uses it.
    fn hoisted(&self, id: u32, cost: i32) -> i32 {
        let user = self.nodes.iter().find(|n| n.kind.is_bundle() && n.ops.contains(&id));
        let Some(user) = user else { return cost };
        let mut at = self.f.block_of(user.lanes[0]);
        if user.kind == Kind::Phi {
            let k = user.ops.iter().position(|&o| o == id).unwrap();
            at = self.f.phi_pairs(user.lanes[0]).nth(k).unwrap().1;
        }
        let n = &self.nodes[id as usize];
        let inner = self.depth[at.ix()];
        let mine = self.depth[self.f.block_of(user.lanes[0]).ix()];
        if self.home(&n.lanes).is_some_and(|h| self.depth[h.ix()] < inner) || inner < mine { cost / 4 } else { cost }
    }
    /// The last block, among those that define these values: all are available at its end. None if one is in the tree.
    fn home(&self, lanes: &[Val]) -> Option<Block> {
        let mut home = self.f.entry();
        for &v in lanes {
            if self.bundled.contains_key(&v) {
                return None;
            }
            let b = self.f.block_of(v);
            if !b.is_none() && self.order[b.ix()] > self.order[home.ix()] {
                home = b;
            }
        }
        Some(home)
    }
    /// Is `v`, of a bundle, used by something that stays scalar? Gives the smallest loop depth of such users.
    fn outside(&self, v: Val) -> Option<u32> {
        let mut best = self.wanted.contains(&v).then(|| self.depth[self.f.block_of(self.wanted_at).ix()]);
        for u in self.users(v) {
            if self.inner.contains(&u) {
                continue;
            }
            if let Some(&(n, l)) = self.bundled.get(&u) {
                // Fine if the vector user takes it from a bundle, on the lane where it wants it.
                if self.fed(n, l, v) {
                    continue;
                }
            }
            let d = self.depth[self.f.block_of(u).ix()];
            best = Some(best.map_or(d, |b| b.max(d)));
        }
        best
    }
    /// Does lane `l` of bundle `n` get `v` from vectors everywhere it uses it?
    fn fed(&self, n: u32, l: u32, v: Val) -> bool {
        fn direct(nodes: &[Node], o: u32, l: u32, v: Val) -> Option<bool> {
            let n = &nodes[o as usize];
            if n.lanes[l as usize] != v {
                return None;
            }
            Some(match n.kind {
                Kind::Concat(a, b) => {
                    let half = n.lanes.len() as u32 / 2;
                    let (o, l) = if l < half { (a, l) } else { (b, l - half) };
                    direct(nodes, o, l, v).unwrap_or(false)
                }
                Kind::Gather | Kind::Splat => false,
                _ => true,
            })
        }
        let node = &self.nodes[n as usize];
        if node.kind == Kind::SelectOne && self.f.inst(node.lanes[0]).va() == v {
            return false;
        }
        let mut seen = false;
        for &o in &node.ops {
            match direct(&self.nodes, o, l, v) {
                Some(false) => return false,
                Some(true) => seen = true,
                None => {}
            }
        }
        seen
    }

    // ---- scheduling and output ----

    /// Emits the tree if it pays and can be scheduled. `extra`: cost of what is done with the root.
    fn finish(&mut self, extra: i32) -> bool {
        let cost = self.tree_cost() + extra;
        if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
            self.dump(cost);
        }
        if self.nodes.len() > MAX_NODES || cost > -2 || self.nodes.iter().any(|n| n.kind == Kind::Phi) && self.waits(cost) {
            return false;
        }
        let mut blocks: Vec<Block> =
            self.nodes.iter().filter(|n| n.kind.is_bundle()).map(|n| self.f.block_of(n.lanes[0])).collect();
        blocks.sort_by_key(|b| self.order[b.ix()]);
        blocks.dedup();
        let mut plans = Vec::new();
        for &b in &blocks {
            match self.schedule(b) {
                Some(p) => plans.push((b, p)),
                None => return false,
            }
        }
        self.emit(plans);
        true
    }

    /// In a loop where each turn needs the results of the one before, vectors only help if there is more work than waiting: hashes multiply four
    /// numbers side by side, each by its own chain, and a vector multiplication takes three times longer to give its result.
    fn waits(&self, cost: i32) -> bool {
        for (id, n) in self.nodes.iter().enumerate() {
            if n.kind != Kind::Phi {
                continue;
            }
            let head = self.f.block_of(n.lanes[0]);
            let first = self.order[head.ix()];
            let Some((k, latch)) = self.f.phi_pairs(n.lanes[0]).map(|p| p.1).enumerate().find(|(_, p)| self.order[p.ix()] >= first) else { continue };
            // [vector, scalar]
            let mut far: Vec<Option<[i32; 2]>> = vec![None; self.nodes.len()];
            let [vec, one] = self.wait(n.ops[k], id as u32, &mut far);
            if vec <= one {
                continue;
            }
            // Half operations of one turn, as scalars.
            let (deep, last) = (self.depth[head.ix()], self.order[latch.ix()]);
            let mut work = 0;
            for &b in &self.f.layout {
                if !(first..=last).contains(&self.order[b.ix()]) || self.depth[b.ix()] < deep {
                    continue;
                }
                if self.depth[b.ix()] > deep {
                    work = 0;
                    break;
                }
                for v in self.f.block_insts(b) {
                    if !matches!(self.f.op(v), Op::Phi | Op::Call | Op::Invoke) {
                        work += self.cost.op(self.shape(v, 1, Arg::Any)).min(100);
                    }
                }
            }
            if work > 0 && vec.max((work + cost) / 10) > one.max(work / 10) {
                return true;
            }
        }
        false
    }
    /// Cycles between phi `from` and node `n`, for vectors and for one lane; negative when `n` does not depend on it.
    fn wait(&self, n: u32, from: u32, far: &mut Vec<Option<[i32; 2]>>) -> [i32; 2] {
        const NO: [i32; 2] = [i32::MIN; 2];
        if n == from {
            return [0, 0];
        }
        if let Some(r) = far[n as usize] {
            return r;
        }
        far[n as usize] = Some(NO);
        let node = &self.nodes[n as usize];
        let mut r = NO;
        let below: Vec<u32> = match node.kind {
            Kind::Phi => Vec::new(),
            Kind::Perm(o, _) => vec![o],
            Kind::Concat(a, b) => vec![a, b],
            _ => node.ops.clone(),
        };
        for o in below {
            let x = self.wait(o, from, far);
            r = [r[0].max(x[0]), r[1].max(x[1])];
        }
        if r != NO {
            let lanes = node.lanes.len() as u32;
            let arg = node.ops.get(1).map_or(Arg::Any, |&o| self.arg_of(o));
            let own = match node.kind {
                Kind::Same | Kind::SelectOne | Kind::Alt(..) => [
                    self.cost.latency(self.shape(node.lanes[0], lanes, arg)) + matches!(node.kind, Kind::Alt(..)) as i32,
                    self.cost.latency(self.shape(node.lanes[0], 1, arg)),
                ],
                _ => [1, 0],
            };
            r = [r[0] + own[0], r[1] + own[1]];
        }
        far[n as usize] = Some(r);
        r
    }

    fn dump(&self, cost: i32) {
        eprintln!("  tree of {} nodes, {} lanes: {cost}", self.nodes.len(), self.nodes[0].lanes.len());
        for (id, n) in self.nodes.iter().enumerate() {
            eprintln!("    {id}: {:?} {:?}{:?} {:?}: {}", n.kind, self.f.op(n.lanes[0]), n.lanes.iter().map(|v| v.0).collect::<Vec<_>>(), n.ops, self.node_cost(id, n));
        }
    }

    /// None: not a Load nor a Store.
    fn place(&mut self, v: Val) -> Option<Place> {
        if let Some(&p) = self.places.of.get(&v) {
            return Some(p);
        }
        let (ptr, size, _) = access(self.f, v)?;
        let a = self.polys.get(self.f, ptr);
        let (classes, origins) = (self.places.classes.len() as u32, self.places.origins.len() as u32);
        let p = Place {
            class: *self.places.classes.entry(a.terms).or_insert(classes),
            k: a.k,
            size: size as i64,
            from: *self.places.origins.entry((root(self.f, ptr), self.f.inst(v).c)).or_insert(origins),
        };
        self.places.of.insert(v, p);
        Some(p)
    }
    /// Can these accesses `x` and `y`, at places `p` and `q`, of one run of straight code overlap?
    fn meet(&mut self, (x, p): (Val, Option<Place>), (y, q): (Val, Option<Place>)) -> bool {
        let (Some(p), Some(q)) = (p, q) else { return true };
        if p.class == q.class {
            let d = p.k.wrapping_sub(q.k);
            return d < q.size && -d < p.size;
        }
        let (i, j) = (p.from.min(q.from) as usize, p.from.max(q.from) as usize);
        let at = (j < ORIGINS).then_some(i * ORIGINS + j);
        if at.is_some() && self.places.meet.is_empty() {
            self.places.meet.resize(ORIGINS * ORIGINS, 0);
        }
        if let Some(known) = at.map(|at| self.places.meet[at]).filter(|&k| k != 0) {
            return known == 2;
        }
        let ptr = |v: Val| access(self.f, v).unwrap().0;
        let yes = !self.mem.distinct(self.ctx, self.f, ptr(x), ptr(y)) && self.f.alias_info_may_overlap(self.ctx, x, y);
        if let Some(at) = at {
            self.places.meet[at] = 1 + yes as u8;
        }
        yes
    }

    /// Does bundle `n` take `id` as an operand, directly or through a shuffle?
    fn reaches(&self, n: u32, id: u32) -> bool {
        self.nodes[n as usize].ops.iter().any(|&o| {
            let mut todo = vec![o];
            while let Some(o) = todo.pop() {
                if o == id {
                    return true;
                }
                match self.nodes[o as usize].kind {
                    Kind::Perm(x, _) => todo.push(x),
                    Kind::Concat(x, y) => todo.extend([x, y]),
                    _ => {}
                }
            }
            false
        })
    }

    /// New order of the part of `b` between the first and the last member of its bundles, and the instruction that follows it.
    #[allow(clippy::type_complexity)]
    fn schedule(&mut self, b: Block) -> Option<(Vec<Item>, Val)> {
        self.number(b);
        let (mut lo, mut hi) = (Val::NONE, Val::NONE);
        for n in &self.nodes {
            let here = n.kind.is_bundle() && n.kind != Kind::Phi || n.kind == Kind::Again;
            if !here || self.f.block_of(n.lanes[0]) != b {
                continue;
            }
            for &v in &n.lanes {
                if lo.is_none() || self.pos[v.ix()] < self.pos[lo.ix()] {
                    lo = v;
                }
                if hi.is_none() || self.pos[v.ix()] > self.pos[hi.ix()] {
                    hi = v;
                }
            }
        }
        if lo.is_none() {
            return Some((Vec::new(), Val::NONE));
        }
        let base = self.pos[lo.ix()];
        let len = (self.pos[hi.ix()] - base + 1) as usize;
        if len > MAX_REGION {
            return None;
        }
        // Groups: one per instruction, but the members of a bundle share that of the first one.
        let mut group: Vec<u32> = (0..len as u32).collect();
        let mut key: Vec<u32> = (0..len as u32).collect();
        let mut bundle: Vec<u32> = vec![u32::MAX; len];
        for (id, n) in self.nodes.iter().enumerate() {
            if !n.kind.is_bundle() || n.kind == Kind::Phi || self.f.block_of(n.lanes[0]) != b {
                continue;
            }
            let g = n.lanes.iter().map(|v| self.pos[v.ix()] - base).min().unwrap();
            bundle[g as usize] = id as u32;
            for v in &n.lanes {
                let at = self.pos[v.ix()] - base;
                group[at as usize] = g;
                key[g as usize] = key[g as usize].max(at);
            }
        }
        let mut edges: Vec<(u32, u32)> = Vec::with_capacity(2 * len);
        let mut items: Vec<Val> = Vec::with_capacity(len);
        let mut memory: Vec<(u32, Touch, Option<Place>)> = Vec::new();
        let mut barrier: Option<u32> = None;
        let mut pairs = 0;
        let mut v = lo;
        for at in 0..len as u32 {
            items.push(v);
            if self.inner.contains(&v) {
                v = self.f.next(v);
                continue;
            }
            let g = group[at as usize];
            let mut bad = false;
            self.f.each_operand(v, |o| {
                if self.f.block_of(o) == b && self.f.op(o) != Op::Phi && self.pos[o.ix()] >= base {
                    let from = self.pos[o.ix()] - base;
                    if from < at {
                        let from = group[from as usize];
                        bad |= from == g;
                        edges.push((from, g));
                    }
                }
            });
            if bad {
                return None;
            }
            let t = touch(self.f, v);
            if t != Touch::Nothing {
                let place = self.place(v);
                for &(other, u, there) in &memory {
                    if t == Touch::Read && u == Touch::Read {
                        continue;
                    }
                    pairs += 1;
                    let o = group[other as usize];
                    let both = self.f.op(v) != Op::Call && self.f.op(items[other as usize]) != Op::Call;
                    let clash = t == Touch::Barrier
                        || u == Touch::Barrier
                        || !both
                        || self.meet((v, place), (items[other as usize], there));
                    if clash {
                        if o == g {
                            return None;
                        }
                        edges.push((o, g));
                    }
                }
                if pairs > MAX_PAIRS {
                    return None;
                }
                memory.push((at, t, place));
                if t == Touch::Barrier {
                    barrier = Some(g);
                }
            } else if let Some(o) = barrier
                && !self.f.can_speculate(v)
            {
                edges.push((o, g));
            }
            v = self.f.next(v);
        }
        // Loads made once more: groups of their own at the end, between the stores that each lane is between.
        let again: Vec<u32> = (0..self.nodes.len() as u32)
            .filter(|&id| self.nodes[id as usize].kind == Kind::Again && self.f.block_of(self.nodes[id as usize].lanes[0]) == b)
            .collect();
        for (k, &id) in again.iter().enumerate() {
            let g = (len + k) as u32;
            let lanes = self.nodes[id as usize].lanes.clone();
            let ptr = self.f.inst(lanes[0]).va();
            if self.f.block_of(ptr) == b && self.f.op(ptr) != Op::Phi && self.pos[ptr.ix()] >= base {
                edges.push((group[(self.pos[ptr.ix()] - base) as usize], g));
            }
            for &(at, t, there) in memory.iter().filter(|m| m.1 != Touch::Read) {
                let o = group[at as usize];
                for &l in &lanes {
                    pairs += 1;
                    let place = self.place(l);
                    let apart = t == Touch::Write && self.f.op(items[at as usize]) != Op::Call && !self.meet((l, place), (items[at as usize], there));
                    if !apart {
                        edges.push(if at < self.pos[l.ix()] - base { (o, g) } else { (g, o) });
                    }
                }
                if pairs > MAX_PAIRS {
                    return None;
                }
            }
            for (user, n) in self.nodes.iter().enumerate() {
                if n.kind.is_bundle() && n.kind != Kind::Phi && self.f.block_of(n.lanes[0]) == b && self.reaches(user as u32, id) {
                    edges.push((g, group[(self.pos[n.lanes[0].ix()] - base) as usize]));
                }
            }
            key.push(lanes.iter().map(|v| self.pos[v.ix()] - base).max().unwrap());
            group.push(g);
            bundle.push(id);
        }
        let real = len;
        let len = len + again.len();
        // Topological order, as close to the current one as it can.
        edges.sort_unstable();
        edges.dedup();
        let mut waits = vec![0u32; len];
        let mut start = vec![0u32; len + 1];
        for &(a, b) in &edges {
            waits[b as usize] += 1;
            start[a as usize + 1] += 1;
        }
        for i in 0..len {
            start[i + 1] += start[i];
        }
        let live = |i: usize| i >= real || group[i] as usize == i && !self.inner.contains(&items[i]);
        let mut heap: BinaryHeap<Reverse<(u32, u32)>> =
            (0..len).filter(|&i| live(i) && waits[i] == 0).map(|i| Reverse((key[i], i as u32))).collect();
        let total = (0..len).filter(|&i| live(i)).count();
        let mut out = Vec::with_capacity(total);
        while let Some(Reverse((_, g))) = heap.pop() {
            out.push(if bundle[g as usize] != u32::MAX { Item::Bundle(bundle[g as usize]) } else { Item::One(items[g as usize]) });
            for &(_, t) in &edges[start[g as usize] as usize..start[g as usize + 1] as usize] {
                waits[t as usize] -= 1;
                if waits[t as usize] == 0 {
                    heap.push(Reverse((key[t as usize], t)));
                }
            }
        }
        (out.len() == total).then(|| (out, self.f.next(hi)))
    }

    fn emit(&mut self, plans: Vec<(Block, (Vec<Item>, Val))>) {
        // Phis first: they are used before their operands exist.
        for id in 0..self.nodes.len() as u32 {
            let n = &self.nodes[id as usize];
            if n.kind != Kind::Phi {
                continue;
            }
            let ty = Ty::vec(n.lanes.len() as u32, self.f.ty(n.lanes[0])).unwrap();
            let first = n.lanes[0];
            let v = self.f.insert_before(first, Inst::new(Op::Phi, ty, 0, 0, 0));
            self.grown(v);
            self.nodes[id as usize].vec = v;
            let at = self.f.first_non_phi(self.f.block_of(first));
            self.extracts(id, at);
        }
        for (_, (items, at)) in &plans {
            for i in items {
                match *i {
                    Item::One(v) => self.f.move_before(*at, v),
                    Item::Bundle(id) => {
                        self.emit_bundle(id, *at);
                        self.extracts(id, *at);
                    }
                }
            }
        }
        for id in 0..self.nodes.len() as u32 {
            if self.nodes[id as usize].kind != Kind::Phi {
                continue;
            }
            let (first, ops, v) = (self.nodes[id as usize].lanes[0], self.nodes[id as usize].ops.clone(), self.nodes[id as usize].vec);
            let preds: Vec<Block> = self.f.phi_pairs(first).map(|p| p.1).collect();
            let mut pairs = Vec::with_capacity(preds.len());
            for (o, p) in ops.into_iter().zip(preds) {
                let at = self.f.term(p);
                pairs.push((self.value(o, at), p));
            }
            let i = self.f.phi(self.f.ty(v), &pairs);
            *self.f.inst_mut(v) = i;
            self.add_uses(v);
        }
        // While the scalars are there: a shuffle of a bundle still asks what they are.
        if let Some((ids, at)) = self.roots.take() {
            self.vecs = ids.into_iter().map(|id| self.value(id, at)).collect();
        }
        let gone: Vec<Val> = self.nodes.iter().filter(|n| n.kind.is_bundle()).flat_map(|n| n.lanes.iter().copied()).collect();
        for v in gone {
            self.stale[self.f.block_of(v).ix()] = true;
            self.f.remove(v);
        }
        for (b, _) in &plans {
            self.stale[b.ix()] = true;
        }
    }

    /// Right after a bundle: scalars for whoever still wants some.
    fn extracts(&mut self, id: u32, at: Val) {
        let (vec, lanes) = (self.nodes[id as usize].vec, self.nodes[id as usize].lanes.clone());
        if matches!(self.nodes[id as usize].kind, Kind::Store | Kind::Again) {
            return;
        }
        let deep = self.depth[self.f.block_of(at).ix()];
        for (l, &v) in lanes.iter().enumerate() {
            if self.outside(v).is_none() {
                continue;
            }
            let lane = self.f.iconst(Ty::I32, l as u64);
            // What is only wanted after the loop is taken there.
            let far = |s: &Self, u: Val| {
                !s.inner.contains(&u) && !s.bundled.contains_key(&u) && s.f.op(u) != Op::Phi && s.depth[s.f.block_of(u).ix()] < deep
            };
            loop {
                let Some(u) = self.users(v).find(|&u| far(self, u)) else { break };
                let b = self.f.block_of(u);
                let x = self.insert(self.f.first_non_phi(b), Inst::new(Op::ExtractElt, self.f.ty(v), vec.0, lane.0, 0));
                self.replace(v, x, |s, u| far(s, u) && s.f.block_of(u) == b);
            }
            if self.outside(v).is_none() {
                continue;
            }
            let x = self.insert(at, Inst::new(Op::ExtractElt, self.f.ty(v), vec.0, lane.0, 0));
            self.scalars.insert(v, x);
            // Bundled users go away: what they need goes through `value`.
            self.replace(v, x, |s, u| !s.bundled.contains_key(&u));
        }
    }
    fn scalar(&self, v: Val) -> Val {
        self.scalars.get(&v).copied().unwrap_or(v)
    }

    /// The vector of a node, for use before `at`.
    fn value(&mut self, id: u32, at: Val) -> Val {
        let n = &self.nodes[id as usize];
        let here = self.f.block_of(at);
        if n.kind.is_bundle() {
            debug_assert!(n.vec.is_some());
            return n.vec;
        }
        if n.vec.is_some() && (n.at == here || n.at.is_none() || n.kind == Kind::Again) {
            return n.vec;
        }
        let (kind, lanes) = (n.kind.clone(), n.lanes.clone());
        let elt = self.f.ty(lanes[0]);
        let ty = Ty::vec(lanes.len() as u32, elt).unwrap();
        let mut home = here;
        let v = match kind {
            Kind::Const => {
                home = Block::NONE;
                const_vector(self.f, ty, &lanes)
            }
            Kind::Perm(from, mask) => {
                let x = self.value(from, at);
                self.shuffle(ty, x, x, &mask, at)
            }
            // No shuffle at all, nothing to place.
            Kind::Taken(a, _, mask) if self.f.ty(a) == ty && mask.iter().enumerate().all(|(i, &l)| i as u32 == l) => {
                home = Block::NONE;
                a
            }
            Kind::Taken(a, b, mask) => self.shuffle(ty, a, b, &mask, at),
            Kind::Concat(lo, hi) => {
                let (lo, hi) = (self.value(lo, at), self.value(hi, at));
                let mask: Vec<u32> = (0..lanes.len() as u32).collect();
                self.shuffle(ty, lo, hi, &mask, at)
            }
            _ => {
                // Out of the loop when nothing in there is needed.
                let mut at = at;
                if let Some(h) = self.home(&lanes)
                    && self.depth[h.ix()] < self.depth[here.ix()]
                {
                    home = h;
                    at = self.f.term(h);
                }
                if kind == Kind::Splat {
                    let x = self.scalar(lanes[0]);
                    splat(self.f, ty, x, at, |_| {})
                } else {
                    self.gather(ty, &lanes, at)
                }
            }
        };
        self.catch_up();
        let n = &mut self.nodes[id as usize];
        (n.vec, n.at) = (v, home);
        v
    }
    /// Takes note of instructions inserted behind our back.
    fn catch_up(&mut self) {
        for i in self.head.len()..self.f.insts.len() {
            self.head.push(END);
            self.pos.push(0);
            let v = Val(i as u32);
            if !self.f.block_of(v).is_none() {
                self.add_uses(v);
                self.stale[self.f.block_of(v).ix()] = true;
            }
        }
    }
    fn shuffle(&mut self, ty: Ty, a: Val, b: Val, mask: &[u32], at: Val) -> Val {
        let c = self.f.add_extra(mask);
        self.f.next_place(at);
        let v = self.f.insert_before(at, Inst::new(Op::Shuffle, ty, a.0, b.0, c));
        self.catch_up();
        v
    }
    fn gather(&mut self, ty: Ty, lanes: &[Val], at: Val) -> Val {
        // Lanes that all sit in one or two vectors: a shuffle.
        let from: Vec<Option<(u32, u32)>> = lanes.iter().map(|v| self.bundled.get(v).copied()).collect();
        if from.iter().all(|f| f.is_some_and(|(n, _)| self.nodes[n as usize].vec.is_some())) {
            let a = from[0].unwrap().0;
            let b = from.iter().map(|f| f.unwrap().0).find(|&n| n != a).unwrap_or(a);
            let (va, vb) = (self.nodes[a as usize].vec, self.nodes[b as usize].vec);
            let two = from.iter().all(|f| f.unwrap().0 == a || f.unwrap().0 == b);
            if two && self.f.ty(va) == self.f.ty(vb) {
                let n = self.f.ty(va).lanes();
                let mask: Vec<u32> = from.iter().map(|f| f.unwrap()).map(|(m, l)| if m == a { l } else { n + l }).collect();
                return self.shuffle(ty, va, vb, &mask, at);
            }
        }
        let poison = self.f.poison(ty.scalar());
        let consts: Vec<Val> =
            lanes.iter().map(|&v| if self.f.op(v).is_const() && self.f.op(v) != Op::SymAddr { v } else { poison }).collect();
        let mut x = if consts.iter().all(|&c| c == poison) { self.f.poison(ty) } else { const_vector(self.f, ty, &consts) };
        for (l, &v) in lanes.iter().enumerate() {
            if consts[l] == poison {
                let s = self.scalar(v);
                let lane = self.f.iconst(Ty::I32, l as u64);
                x = self.f.insert_before(at, Inst::new(Op::InsertElt, ty, x.0, s.0, lane.0));
            }
        }
        x
    }

    fn emit_bundle(&mut self, id: u32, at: Val) {
        let Node { kind, lanes, ops, .. } = self.nodes[id as usize].clone();
        let first = *self.f.inst(lanes[0]);
        let n = lanes.len() as u32;
        let args: Vec<Val> = ops.iter().map(|&o| self.value(o, at)).collect();
        // Only what is true on every lane.
        let mut flags = lanes.iter().fold(Fl(255), |fl, &v| Fl(fl.0 & self.f.inst(v).flags.0));
        let vec = |t: Ty| Ty::vec(n, t).unwrap();
        let i = match kind {
            Kind::Load | Kind::Again => {
                let c = self.alias_of(&lanes);
                let mem = Access::plain(first.mem().align);
                let ptr = self.scalar(first.va());
                Inst { c, ..Inst::load(vec(first.ty), ptr, mem) }
            }
            Kind::Store => {
                let c = self.alias_of(&lanes);
                let mem = Access::plain(first.mem().align);
                let ptr = self.scalar(first.vb());
                Inst { c, ..Inst::store(args[0], ptr, mem) }
            }
            Kind::Every { ty, part, alias } => {
                let by = part * first.ty.store_bytes();
                let mut align = first.mem().align;
                let mut ptr = self.scalar(first.va());
                if by != 0 {
                    align = align.min(by.trailing_zeros() as u8);
                    ptr = self.insert(at, Inst::gep(ptr, Val::NONE, 0, -(by as i32)));
                }
                let mut wide = self.insert(at, Inst { c: alias, ..Inst::load(vec(ty), ptr, Access::plain(align)) });
                if part != 0 {
                    let k = self.f.iconst(ty, part as u64 * first.ty.bits() as u64);
                    let k = const_vector(self.f, vec(ty), &vec![k; n as usize]);
                    self.catch_up();
                    wide = self.insert(at, Inst::bin(Op::LShr, vec(ty), wide, k));
                }
                self.raw.insert(id, wide);
                Inst::un(Op::Trunc, vec(first.ty), wide)
            }
            // Out of the wide integers at once.
            Kind::Same if first.op == Op::ZExt && self.raw.contains_key(&ops[0]) => {
                let raw = self.raw[&ops[0]];
                let (wide, from) = (self.f.ty(raw), self.f.ty(first.va()));
                let k = self.f.iconst(wide.scalar(), (1u64 << from.bits()) - 1);
                let k = const_vector(self.f, wide, &vec![k; n as usize]);
                self.catch_up();
                let low = self.insert(at, Inst::bin(Op::And, wide, raw, k));
                flags = Fl::NONE;
                match first.ty.bits().cmp(&wide.scalar().bits()) {
                    std::cmp::Ordering::Less => Inst::un(Op::Trunc, vec(first.ty), low),
                    std::cmp::Ordering::Greater => Inst::un(Op::ZExt, vec(first.ty), low),
                    std::cmp::Ordering::Equal => Inst::un(Op::Freeze, wide, low),
                }
            }
            Kind::SelectOne => Inst::new(Op::Select, vec(first.ty), self.scalar(first.va()).0, args[0].0, args[1].0),
            Kind::Alt(other, mask) => {
                let ty = vec(first.ty);
                flags = Fl(flags.0 & if first.ty.is_float() { 255 } else { 0 });
                let x = self.insert(at, Inst::bin(first.op, ty, args[0], args[1]).with(flags));
                let y = self.insert(at, Inst::bin(other, ty, args[0], args[1]).with(flags));
                let mask: Vec<u32> = (0..n).map(|l| if mask >> l & 1 != 0 { n + l } else { l }).collect();
                let c = self.f.add_extra(&mask);
                flags = Fl::NONE;
                Inst::new(Op::Shuffle, ty, x.0, y.0, c)
            }
            _ if first.op == Op::Intrin => {
                let mut args = args;
                if has_flag(Intrinsic::from(first.sub)) {
                    args.push(*self.f.args(lanes[0]).last().unwrap());
                }
                let a = self.f.add_extra_vals(&args);
                Inst { sub: first.sub, ..Inst::new(Op::Intrin, vec(first.ty), a, args.len() as u32, 0) }
            }
            _ => {
                let get = |k: usize| args.get(k).map_or(0, |v| v.0);
                Inst { sub: first.sub, ..Inst::new(first.op, vec(first.ty), get(0), get(1), get(2)) }
            }
        };
        let v = self.insert(at, i.with(flags));
        self.nodes[id as usize].vec = v;
    }

    /// What holds for all these accesses.
    fn alias_of(&mut self, lanes: &[Val]) -> u32 {
        merge_alias(self.f, lanes)
    }
}

/// Alias information true of an access that covers all of these.
pub fn merge_alias(f: &mut Func, accesses: &[Val]) -> u32 {
    let first = f.inst(accesses[0]).c;
    if accesses.iter().all(|&v| f.inst(v).c == first) {
        return first;
    }
    if accesses.iter().any(|&v| f.inst(v).c == 0) {
        return 0;
    }
    let mut all = f.alias[first as usize - 1];
    for &v in &accesses[1..] {
        let a = f.alias[f.inst(v).c as usize - 1];
        if a.tbaa != all.tbaa {
            all.tbaa = 0;
        }
        all.scopes = if a.scopes == 0 || all.scopes == 0 { 0 } else { a.scopes | all.scopes };
        all.noalias &= a.noalias;
    }
    if all == Alias::default() {
        return 0;
    }
    f.alias.push(all);
    f.alias.len() as u32
}

enum Item {
    One(Val),
    Bundle(u32),
}

fn swapped(i: &Inst) -> u16 {
    if i.op == Op::ICmp { i.ipred().swapped() as u16 } else { i.fpred().swapped() as u16 }
}

/// Works lane by lane on arguments of the type of the result.
pub fn lanewise(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(
        i,
        Ctpop | Ctlz | Cttz | Bswap | BitReverse | Fshl | Fshr | Abs | SMin | SMax | UMin | UMax | SAddSat | UAddSat | SSubSat
            | USubSat | Fabs | Sqrt | Copysign | Floor | Ceil | TruncF | Rint | NearbyInt | RoundEven | Fma | FMulAdd | MinNum
            | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum
    )
}
/// The last argument is an i1 that stays scalar.
pub fn has_flag(i: Intrinsic) -> bool {
    matches!(i, Intrinsic::Ctlz | Intrinsic::Cttz | Intrinsic::Abs)
}
fn commutative(i: Intrinsic) -> bool {
    use Intrinsic::*;
    matches!(i, SMin | SMax | UMin | UMax | SAddSat | UAddSat | MinNum | MaxNum | Minimum | Maximum | MinimumNum | MaximumNum)
}

/// A vector of constants, one per lane.
pub fn const_vector(f: &mut Func, ty: Ty, lanes: &[Val]) -> Val {
    let step = ty.scalar().store_bytes() as usize;
    if ty.scalar() != Ty::I1 && lanes.iter().all(|&v| matches!(f.op(v), Op::IConst | Op::FConst)) {
        let mut bytes = Vec::with_capacity(lanes.len() * step);
        for &v in lanes {
            bytes.extend_from_slice(&f.inst(v).imm().to_le_bytes()[..step]);
        }
        return f.wconst(ty, &bytes);
    }
    if lanes.iter().all(|&v| f.op(v) == Op::Poison) {
        return f.poison(ty);
    }
    f.agg_const(ty, lanes)
}

/// `x` on every lane, built before `at`.
pub fn splat(f: &mut Func, ty: Ty, x: Val, at: Val, mut made: impl FnMut(Val)) -> Val {
    let n = ty.lanes();
    if matches!(f.op(x), Op::IConst | Op::FConst) {
        return const_vector(f, ty, &vec![x; n as usize]);
    }
    let (poison, zero) = (f.poison(ty), f.iconst(Ty::I32, 0));
    let one = f.insert_before(at, Inst::new(Op::InsertElt, ty, poison.0, x.0, zero.0));
    made(one);
    let c = f.add_extra(&vec![0; n as usize]);
    let v = f.insert_before(at, Inst::new(Op::Shuffle, ty, one.0, poison.0, c));
    made(v);
    v
}
