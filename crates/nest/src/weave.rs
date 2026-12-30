//! Writes a nest in the chosen order, and the tests that must hold before it.
use crate::cost::Cost;
use crate::emit::{Copy4, Gen, Way};
use crate::leaf::{across, combine, split_edge};
use crate::lift::{Kind, NOR, Nest, R, Rec, outer};
use crate::order::{Bounds, Deps, SLoop, Sched};
use crate::poly::{Poly, Polys};
use crate::sched::{Moves, lanes_along, way};
use crate::slp::const_vector;
use zeus_ir::{Block, Ctx, Fl, Func, IPred, Inst, Intrinsic, Op, Ty, Val};

pub struct Weave<'a> {
    g: Gen<'a>,
    moves: &'a Moves,
    deps: &'a Deps,
    /// What is known to be in memory: read or written by the code since the last loop began.
    slots: Vec<Slot>,
}

struct Slot {
    terms: Vec<(crate::poly::Mono, i64)>,
    k: i64,
    bytes: i64,
    ty: Ty,
    val: Val,
    /// The access that made it.
    node: u32,
    /// Not written yet: the store that will do it.
    late: Option<u32>,
    /// Kept in a register all along the loop.
    kept: Option<Kept>,
}
#[derive(Clone, Copy)]
struct Kept {
    phi: Val,
    ptr: Val,
    node: u32,
}

const START: Copy4 = [0; 4];

/// What a recurrence is worth between two parts of its loop, for one copy of the loops around.
#[derive(Clone, Copy)]
struct Sum {
    rec: u32,
    copy: Copy4,
    vector: bool,
    val: Val,
}

/// Can the values used after the nest be given back? Those of the last iteration only as sums of counters.
pub fn ends_well(nest: &Nest) -> bool {
    let sure = nest.loops[0].trip.exact.is_some_and(|n| n > 0) || nest.loops[0].trip.nonzero;
    nest.lives.iter().all(|v| nest.node(v.node).is_none_or(|n| match n.kind {
        Kind::Affine => (sure || !v.last) && nest.poly_nodes[n.poly as usize].is_empty() && nest.poly(n).terms.iter().all(|(m, _)| {
            // Counters of inner loops mean nothing any more.
            !nest.loops[1..].iter().any(|l| m.contains(&l.atom))
        }),
        Kind::Out => true,
        _ => false,
    }))
}

#[allow(clippy::too_many_arguments)]
pub fn emit(ctx: &Ctx, f: &mut Func, nest: &Nest, polys: &Polys, moves: &Moves, deps: &Deps, cost: Cost, s: &SLoop) -> Result<(), &'static str> {
    let root = nest.loops[0].clone();
    let g = Gen::new(ctx, f, nest, polys, cost);
    let mut w = Weave { g, moves, deps, slots: Vec::new() };
    let old = split_edge(w.g.f, root.from, root.header);
    let start = w.g.f.add_block();
    w.g.f.map_succs(w.g.f.term(root.from), |b| if b == old { start } else { b });
    w.g.enter(start);
    let bad = w.tests();
    let checked = bad.is_some();
    if let Some(bad) = bad {
        let next = w.g.f.add_block();
        w.g.f.push(start, Inst::cond_br(bad, old, next));
        w.g.cur = next;
    }
    w.run(s, 0);
    // What is used after.
    let mut finals: Vec<(Val, Val)> = Vec::new();
    for v in &nest.lives {
        let x = match nest.node(v.node) {
            None => outer(v.node).unwrap(),
            Some(n) if n.kind == Kind::Affine => {
                let count = w.g.count(0, &START);
                let p = nest.poly(n).clone();
                let Some((c, r)) = p.split(root.atom) else { return Err("degree") };
                let r = if v.last { r.sub(&c) } else { r };
                let (c, r) = (w.g.int(&c, &START), w.g.int(&r, &START));
                let m = w.g.here(Inst::bin(Op::Mul, Ty::I64, count, c));
                let x = if w.g.f.ty(r).is_ptr() { w.g.here(Inst::gep(r, m, 1, 0)) } else { w.g.here(Inst::bin(Op::Add, Ty::I64, r, m)) };
                cast(&mut w.g, x, n.ty)
            }
            Some(_) => w.g.scalar(v.node, START),
        };
        finals.push((v.val, x));
    }
    let end = w.g.cur;
    if let Some(why) = w.g.failed {
        return Err(why);
    }
    let f = w.g.f;
    if checked {
        f.push(old, Inst::br(root.header));
        // The two versions meet in a block of their own.
        let out = split_edge(f, root.exiting, root.exit);
        f.push(out, Inst::br(root.exit));
        f.push(end, Inst::br(out));
        let outside: Vec<Block> = f.layout.iter().copied().filter(|b| !root.blocks.contains(b)).collect();
        let mut swaps = Vec::new();
        for (val, x) in finals {
            let i = f.phi(f.ty(val), &[(val, root.exiting), (x, end)]);
            let first = f.first(out);
            swaps.push((val, f.insert_before(first, i)));
        }
        replace(f, &outside, &swaps);
    } else {
        // The old nest is gone.
        f.push(end, Inst::br(root.exit));
        f.rename_phi_pred(root.exit, root.exiting, end);
        let outside: Vec<Block> = f.layout.iter().copied().filter(|b| !root.blocks.contains(b) && *b != old).collect();
        replace(f, &outside, &finals);
        f.layout = outside;
        for &b in root.blocks.iter().chain([&old]) {
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                f.remove(v);
                v = next;
            }
        }
    }
    Ok(())
}

fn replace(f: &mut Func, blocks: &[Block], swaps: &[(Val, Val)]) {
    if swaps.is_empty() {
        return;
    }
    for &b in blocks {
        let mut v = f.first(b);
        while v.is_some() {
            if !swaps.iter().any(|s| s.1 == v) {
                f.map_operands(v, |o| swaps.iter().find(|s| s.0 == o).map_or(o, |s| s.1));
            }
            v = f.next(v);
        }
    }
}

fn cast(g: &mut Gen, v: Val, ty: Ty) -> Val {
    let from = g.f.ty(v);
    if from == ty {
        return v;
    }
    if ty.is_ptr() {
        return g.here(Inst::un(Op::IntToPtr, ty, v));
    }
    let v = if from.is_ptr() { g.here(Inst::un(Op::PtrToInt, Ty::I64, v)) } else { v };
    if ty.bits() < 64 { g.here(Inst::un(Op::Trunc, ty, v)) } else { v }
}

impl Weave<'_> {
    /// True at run time when arrays overlap or an assumption is wrong. None when there is nothing to test.
    fn tests(&mut self) -> Option<Val> {
        let mut bad: Option<Val> = None;
        let mut add = |g: &mut Gen, b: Val| {
            bad = Some(match bad {
                None => b,
                Some(x) => g.here(Inst::bin(Op::Or, Ty::I1, x, b)),
            });
        };
        for (lo, hi) in &self.deps.assume {
            let (a, b) = (self.g.whole(lo, &START), self.g.whole(hi, &START));
            let x = self.g.icmp(IPred::Sgt, a, b);
            add(&mut self.g, x);
        }
        // From its first byte to its last one, all accesses from one pointer together.
        let nest = self.g.nest;
        let bounds = Bounds { nest, polys: self.g.polys };
        let mut bases: Vec<u32> = self.deps.apart.iter().flat_map(|p| [p.0, p.1]).collect();
        bases.sort_unstable();
        bases.dedup();
        let mut ends: Vec<(u32, Val, Val)> = Vec::new();
        for &b in &bases {
            let mut side = |largest: bool| {
                let mut all: Vec<Poly> = Vec::new();
                for r in self.deps.refs.iter().filter(|r| r.base == Some(b)) {
                    let p = nest.poly(&nest.nodes[r.node as usize]);
                    let mut p = bounds.extreme(p, largest).expect("checked with the dependences");
                    if largest {
                        p.k += r.size;
                    }
                    match all.iter_mut().find(|q| q.terms == p.terms) {
                        Some(q) => q.k = if largest { q.k.max(p.k) } else { q.k.min(p.k) },
                        None => all.push(p),
                    }
                }
                let mut acc = Val::NONE;
                for p in all {
                    let v = self.g.int(&p, &START);
                    let v = cast(&mut self.g, v, Ty::I64);
                    acc = if acc.is_none() {
                        v
                    } else {
                        let c = self.g.icmp(if largest { IPred::Ugt } else { IPred::Ult }, v, acc);
                        self.g.here(Inst::select(Ty::I64, c, v, acc))
                    };
                }
                acc
            };
            let (lo, hi) = (side(false), side(true));
            ends.push((b, lo, hi));
        }
        for &(a, b) in &self.deps.apart {
            let x = *ends.iter().find(|e| e.0 == a).unwrap();
            let y = *ends.iter().find(|e| e.0 == b).unwrap();
            let c = self.g.icmp(IPred::Ult, x.1, y.2);
            let d = self.g.icmp(IPred::Ult, y.1, x.2);
            let both = self.g.here(Inst::bin(Op::And, Ty::I1, c, d));
            add(&mut self.g, both);
        }
        bad
    }

    /// Every combination of iterations of the widened loops, by groups of `vf` along `vloop`. Outer loops change the slowest.
    fn copies(&self, vloop: u32, vf: u32) -> Vec<Copy4> {
        let mut out = vec![START];
        for (i, &l) in self.g.dims.iter().enumerate() {
            let width = self.g.levels.iter().find(|x| x.l == l).map_or(1, |x| x.width);
            let step = if l == vloop { vf } else { 1 };
            let base = std::mem::take(&mut out);
            for b in base {
                for k in (0..width).step_by(step as usize) {
                    let mut c = b;
                    c[i] = k as u16;
                    out.push(c);
                }
            }
        }
        out
    }
    fn unique(&self, copies: &[Copy4], vary: u32) -> Vec<Copy4> {
        let mut out: Vec<Copy4> = Vec::new();
        for &c in copies {
            let c = self.g.norm(c, vary);
            if !out.contains(&c) {
                out.push(c);
            }
        }
        out
    }
    fn lanes(&mut self, vloop: u32, vf: u32) {
        (self.g.vloop, self.g.vf) = if vf > 1 { (vloop, vf) } else { (u32::MAX, 1) };
    }

    /// Writes loop `s`: as many turns of its full width as fit, then smaller ones, then one by one.
    fn run(&mut self, s: &SLoop, depth: u32) {
        let nest = self.g.nest;
        let lp = &nest.loops[s.l as usize];
        let count = self.g.count(s.l, &START);
        let known = self.g.f.as_iconst(count);
        let edges = !s.before.is_empty() || !s.after.is_empty();
        // Recurrences as scalars, or as lanes of a loop outside.
        let lanes_outside = s.vf > 1 && s.vloop != s.l && s.vloop != u32::MAX;
        self.lanes(s.vloop, if lanes_outside { s.vf } else { 1 });
        let around = self.copies(s.vloop, if lanes_outside { s.vf } else { 1 });
        // First values, one for each copy of the loops around. Those read just before the loop have to wait.
        let mut sums: Vec<Sum> = Vec::new();
        for (k, r) in lp.recs.iter().enumerate().filter(|x| s.recs >> x.0 & 1 != 0) {
            let vary = nest.nodes[r.node as usize].vary & !(1 << s.l);
            let vector = lanes_outside && vary >> s.vloop & 1 != 0;
            let late = r.last || depends(nest, r.init, &s.before);
            for copy in self.unique(&around, vary) {
                let val = match (late, vector) {
                    (true, _) => Val::NONE,
                    (_, true) => self.g.vector(r.init, copy),
                    _ => self.g.scalar(r.init, copy),
                };
                sums.push(Sum { rec: k as u32, copy, vector, val });
            }
        }
        let first: Vec<Val> = sums.iter().map(|x| x.val).collect();
        // Everything that depends on the loop running at all goes under one test.
        let some = (edges && !lp.trip.nonzero).then(|| {
            let zero = self.g.f.iconst(Ty::I64, 0);
            self.g.icmp(IPred::Ne, count, zero)
        });
        // And what comes under a condition of its own.
        let on = (lp.pred != NOR).then(|| self.g.scalar(lp.pred, START));
        let test = match (on, some) {
            (Some(a), Some(b)) => Some(self.g.here(Inst::bin(Op::And, Ty::I1, a, b))),
            (a, b) => a.or(b),
        };
        let test = test.map(|t| self.g.split(t));
        if edges {
            self.lanes(s.edge.0, s.edge.1);
            self.slots.clear();
            self.region(None, &s.before);
            self.flush(|_| true);
            self.slots.clear();
            self.lanes(s.vloop, if lanes_outside { s.vf } else { 1 });
            for x in sums.iter_mut().filter(|x| x.val.is_none() && !lp.recs[x.rec as usize].last) {
                let init = lp.recs[x.rec as usize].init;
                x.val = if x.vector { self.g.vector(init, x.copy) } else { self.g.scalar(init, x.copy) };
            }
        }
        let sure_runs = lp.trip.nonzero || edges && test.is_some();
        let mut steps: Vec<SLoop> = vec![s.clone()];
        if s.width > 1 {
            let vf = lanes_along(s, s.l);
            if vf > 1 && vf < s.width {
                let mut t = s.clone();
                t.width = vf;
                steps.push(t);
            }
            let mut t = s.clone();
            t.width = 1;
            crate::sched::narrow(&mut t, s.l);
            steps.push(t);
        }
        let mut at = self.g.f.iconst(Ty::I64, 0);
        for (i, t) in steps.iter().enumerate() {
            // Turns of `width` from `at`.
            let end = if t.width == 1 {
                count
            } else if let Some(n) = known {
                self.g.f.iconst(Ty::I64, n - n % t.width as u64)
            } else if t.width.is_power_of_two() {
                let m = self.g.f.iconst(Ty::I64, !(t.width as u64 - 1));
                self.g.here(Inst::bin(Op::And, Ty::I64, count, m))
            } else {
                // Counted from where the wider turns stopped.
                let w = self.g.f.iconst(Ty::I64, t.width as u64);
                let left = self.g.here(Inst::bin(Op::Sub, Ty::I64, count, at));
                let r = self.g.here(Inst::bin(Op::URem, Ty::I64, left, w));
                self.g.here(Inst::bin(Op::Sub, Ty::I64, count, r))
            };
            let (a, b) = (self.g.f.as_iconst(at), self.g.f.as_iconst(end));
            if a.is_some() && a == b {
                continue;
            }
            let sure = a.is_some() && b.is_some() || i == 0 && t.width == 1 && sure_runs;
            if sure {
                sums = self.turns(t, at, end, depth, &sums);
            } else {
                let more = self.g.icmp(IPred::Ult, at, end);
                let from = self.g.guard(more);
                let after = self.turns(t, at, end, depth, &sums);
                let inside = self.g.join(from);
                // What recurrences are worth, whether it ran or not.
                for (x, y) in sums.iter_mut().zip(after) {
                    let ty = self.g.f.ty(y.val);
                    let old = if x.val.is_none() { self.g.f.poison(ty) } else { x.val };
                    let i = self.g.f.phi(ty, &[(old, from), (y.val, inside)]);
                    let cur = self.g.cur;
                    x.val = self.g.f.push(cur, i);
                }
            }
            at = end;
        }
        let publish = |w: &mut Self, sums: &[Sum]| {
            w.lanes(s.vloop, if lanes_outside { s.vf } else { 1 });
            for x in sums.iter().filter(|x| x.val.is_some()) {
                if let Some(n) = w.out_node(s.l, x.rec) {
                    w.g.define(n, x.copy, x.vector, x.val);
                }
            }
        };
        publish(self, &sums);
        if edges {
            self.lanes(s.edge.0, s.edge.1);
            self.slots.clear();
            self.region(None, &s.after);
            self.flush(|_| true);
            self.slots.clear();
        }
        if let Some(test) = test {
            let from = test.0;
            let inside = self.g.rejoin(test);
            // Results of the loop, or what they were before it when that is known without running it.
            for (x, old) in sums.iter_mut().zip(first) {
                let ty = self.g.f.ty(x.val);
                let other = if old.is_none() { self.g.f.poison(ty) } else { old };
                let i = self.g.f.phi(ty, &[(other, from), (x.val, inside)]);
                let cur = self.g.cur;
                x.val = self.g.f.push(cur, i);
            }
            publish(self, &sums);
        }
    }

    /// Node of what recurrence `k` of `l` ends with.
    fn out_node(&self, l: u32, k: u32) -> Option<u32> {
        self.g.nest.nodes.iter().position(|n| n.kind == Kind::Out && n.args[0] == k && n.args[1] == l).map(|i| i as u32)
    }
    /// One loop, `at` to `end` by `width`. Gives what its recurrences end with: (recurrence, copy, lanes, value).
    fn turns(&mut self, s: &SLoop, at: Val, end: Val, depth: u32, starts: &[Sum]) -> Vec<Sum> {
        let nest = self.g.nest;
        let l = s.l;
        let leaf = !s.body.iter().any(|b| matches!(b, Sched::Loop(_)));
        let recs: Vec<Rec> = nest.loops[l as usize].recs.clone();
        self.hoist(s, 0);
        // Reductions along this very loop, or by several parts.
        let red = |k: u32| self.moves.reds[l as usize][k as usize];
        let own = s.vf > 1 && s.vloop == l;
        let parts = |k: u32| if red(k).is_some() && s.width > 1 { if own { s.width / s.vf } else { s.width } } else { 1 };
        self.lanes(s.vloop, s.vf);
        let mut firsts: Vec<Vec<Val>> = Vec::new();
        for x in starts {
            let (k, v) = (x.rec, x.val);
            if recs[k as usize].last {
                firsts.push(Vec::new());
                continue;
            }
            let n = parts(k);
            let mut f = vec![v];
            if n > 1 || own {
                let r = red(k).unwrap();
                let ty = self.g.f.ty(v);
                let vt = if own { self.g.vty(ty) } else { ty };
                let z = r.neutral(self.g.f, ty.scalar());
                match z {
                    Some(z) => {
                        let zeros = if vt.is_vec() { const_vector(self.g.f, vt, &vec![z; vt.lanes() as usize]) } else { z };
                        if own {
                            let lane = self.g.f.iconst(Ty::I32, 0);
                            f[0] = self.g.here(Inst::new(Op::InsertElt, vt, zeros.0, v.0, lane.0));
                        }
                        f.resize(n as usize, zeros);
                    }
                    None => {
                        let level = self.g.levels.len() - 1;
                        let x = if own { self.g.splat_at(level, v) } else { v };
                        f = vec![x; n as usize];
                    }
                }
            }
            firsts.push(f);
        }
        let kept = if leaf { self.keep_before(s) } else { Vec::new() };

        self.g.open(l, at, s.width);
        if s.width > 1 {
            self.g.dims.push(l);
        }
        let me = self.g.dim(l);
        self.slots.clear();
        let mut phis: Vec<Vec<Val>> = Vec::new();
        for (x, f) in starts.iter().zip(&firsts) {
            let node = recs[x.rec as usize].node;
            let mut v = Vec::new();
            for (u, &init) in f.iter().enumerate() {
                let phi = self.g.phi(self.g.f.ty(init), init);
                let mut c = x.copy;
                if u > 0 {
                    c[me.unwrap()] = u as u16 * if own { s.vf as u16 } else { 1 };
                }
                self.lanes(s.vloop, s.vf);
                self.g.define(node, c, x.vector || own, phi);
                v.push(phi);
            }
            phis.push(v);
        }
        for k in kept {
            let (ty, init) = (k.ty, k.val);
            let phi = self.g.phi(ty, init);
            let mut k = k;
            k.val = phi;
            k.kept.as_mut().unwrap().phi = phi;
            self.slots.push(k);
        }

        for b in &s.body {
            match b {
                Sched::Nodes(n) => {
                    self.lanes(s.vloop, s.vf);
                    self.region(Some(s), n);
                    if !leaf {
                        self.flush(|_| true);
                        self.slots.clear();
                    }
                }
                Sched::Loop(c) => self.run(c, depth + 1),
            }
        }
        // Places written at each turn and never read: only the last value goes there, after the loop.
        let mut sunk: Vec<Slot> = Vec::new();
        if leaf {
            let mut i = 0;
            while i < self.slots.len() {
                let once = self.slots[i].late.is_some_and(|id| {
                    let w = self.moves.walk(id).unwrap();
                    self.slots[i].kept.is_none() && s.body.iter().all(|b| matches!(b, Sched::Nodes(n) if self.moves.stays(nest, w, l, n, self.deps)))
                });
                if once { sunk.push(self.slots.remove(i)) } else { i += 1 }
            }
        }
        self.flush(|s| s.kept.is_none());

        // Next values.
        self.lanes(s.vloop, s.vf);
        let mut nexts: Vec<Vec<Val>> = Vec::new();
        for (i, x) in starts.iter().enumerate() {
            let r = &recs[x.rec as usize];
            if r.last {
                // The last copy, in lanes when that is how it was made.
                let mut c = x.copy;
                if let Some(d) = me {
                    c[d] = (s.width - if own { s.vf } else { 1 }) as u16;
                }
                let v = if x.vector || own { self.g.vector(r.next, c) } else { self.g.scalar(r.next, c) };
                nexts.push(vec![v]);
                continue;
            }
            let n = phis[i].len() as u32;
            let mut out = Vec::new();
            for u in 0..n {
                let mut c = x.copy;
                if let Some(d) = me {
                    // Each part takes its own turns; a chain ends with its last copy.
                    c[d] = if n > 1 { (u * if own { s.vf } else { 1 }) as u16 } else if own { 0 } else { s.width as u16 - 1 };
                }
                let v = if x.vector || own { self.g.vector(r.next, c) } else { self.g.scalar(r.next, c) };
                self.g.set_next(phis[i][u as usize], v);
                out.push(v);
            }
            nexts.push(out);
        }
        let kept: Vec<Slot> = self.slots.drain(..).filter(|s| s.kept.is_some()).collect();
        for k in &kept {
            self.g.set_next(k.kept.unwrap().phi, k.val);
        }
        let next = self.g.next_iv();
        let more = self.g.icmp(IPred::Ne, next, end);
        if s.width > 1 {
            self.g.dims.pop();
        }
        self.g.close(more);
        // This code may be under a test that what follows is not under.
        let mark = self.g.mark();
        self.slots = sunk;
        self.flush(|_| true);
        self.slots.clear();
        // What stayed in registers goes back.
        for k in kept {
            if k.late.is_some() {
                let x = k.kept.unwrap();
                let i = self.g.mem_inst(&nest.nodes[x.node as usize], k.ty, x.ptr);
                self.g.here(Inst { op: Op::Store, ty: Ty::VOID, a: k.val.0, b: x.ptr.0, flags: Fl::NONE, ..i });
            }
        }
        let mut outs = Vec::new();
        for (i, x) in starts.iter().enumerate() {
            let mut v = nexts[i].clone();
            if recs[x.rec as usize].last {
                if own {
                    let lane = self.g.f.iconst(Ty::I32, s.vf as u64 - 1);
                    let ty = self.g.f.ty(v[0]).scalar();
                    v[0] = self.g.here(Inst::new(Op::ExtractElt, ty, v[0].0, lane.0, 0));
                }
            } else if v.len() > 1 || own {
                let r = red(x.rec).unwrap();
                while v.len() > 1 {
                    v = v.chunks(2).map(|c| if c.len() == 2 { combine(&mut self.g, &r, c[0], c[1]) } else { c[0] }).collect();
                }
                if own {
                    v[0] = across(&mut self.g, &r, v[0]);
                }
            }
            outs.push(Sum { val: v[0], ..*x });
        }
        self.g.forget(mark);
        outs
    }

    /// Reads before loop `s` what changes neither in it nor in the loops down to where it is used. (A load that cannot leave a
    /// loop, because this loop may not run, is said to change in it.)
    fn hoist(&mut self, s: &SLoop, path: u32) {
        let nest = self.g.nest;
        let path = path | 1 << s.l;
        for b in &s.body {
            let nodes = match b {
                Sched::Nodes(n) => n,
                Sched::Loop(c) => {
                    self.hoist(c, path);
                    continue;
                }
            };
            for &id in nodes {
                let n = nest.nodes[id as usize];
                if n.kind != Kind::Load || n.pred != NOR || n.vary & path != 0 {
                    continue;
                }
                if !self.moves.walk(id).unwrap().calm {
                    continue;
                }
                let vector = s.vf > 1 && n.vary >> s.vloop & 1 != 0;
                self.lanes(s.vloop, if vector { s.vf } else { 1 });
                for c in self.unique(&self.copies(s.vloop, if vector { s.vf } else { 1 }), n.vary) {
                    if self.g.known(id, c, vector).is_none() {
                        let v = self.read(id, c, vector, (s.l, s.width));
                        self.g.define(id, c, vector, v);
                    }
                }
            }
        }
    }

    /// Places written at each turn, that nothing else touches in the meantime: read before the loop.
    fn keep_before(&mut self, s: &SLoop) -> Vec<Slot> {
        let nest = self.g.nest;
        let mut out: Vec<Slot> = Vec::new();
        for b in &s.body {
            let Sched::Nodes(nodes) = b else { continue };
            for &id in nodes {
                let w = self.moves.walk(id);
                let Some(w) = w.filter(|w| w.write && self.moves.stays(nest, w, s.l, nodes, self.deps)) else { continue };
                if self.moves.partner(w, nodes).is_none() {
                    continue;
                }
                let n = nest.nodes[id as usize];
                let along = self.moves.along(nest, w);
                let vector = s.vf > 1 && along >> s.vloop & 1 != 0;
                let vf = if vector { s.vf } else { 1 };
                if vector && way(w, s.vloop, s.vf, s.l, 1) != Way::Row {
                    continue;
                }
                self.lanes(s.vloop, vf);
                for c in self.unique(&self.copies(s.vloop, vf), along) {
                    let p = self.g.at_copy(&nest.poly(&n).clone(), &c);
                    let ty = if vector { self.g.vty(n.ty) } else { n.ty };
                    if out.iter().any(|o| o.terms == p.terms && o.k == p.k) {
                        continue;
                    }
                    let ptr = self.g.place(&p, &START, 0);
                    let i = self.g.mem_inst(&n, ty, ptr);
                    let val = self.g.here(i);
                    let bytes = ty.store_bytes() as i64;
                    out.push(Slot { terms: p.terms, k: p.k, bytes, ty, val, node: id, late: None, kept: Some(Kept { phi: Val::NONE, ptr, node: id }) });
                }
            }
        }
        out
    }

    /// Straight code, one copy after the other.
    fn region(&mut self, s: Option<&SLoop>, nodes: &[u32]) {
        let nest = self.g.nest;
        let (l, width) = s.map_or((u32::MAX, 1), |s| (s.l, s.width));
        let vf = self.g.vf;
        for c in self.copies(self.g.vloop, vf) {
            for &id in nodes {
                let n = nest.nodes[id as usize];
                if !matches!(n.kind, Kind::Load | Kind::Store) {
                    continue;
                }
                let along = self.moves.along(nest, self.moves.walk(id).unwrap());
                let vector = vf > 1 && along >> self.g.vloop & 1 != 0;
                if n.kind == Kind::Load {
                    // Only what is really different from one copy to the next.
                    let own = self.g.norm(c, n.vary);
                    let lanes = if vf > 1 && !vector && n.vary >> self.g.vloop & 1 != 0 { vf } else { 1 };
                    if lanes > 1 {
                        // One address, but maybe another value for each lane: never the case in a legal schedule.
                        let x = self.read(id, own, false, (l, width));
                        for i in 0..lanes {
                            let k = self.g.lane(own, i);
                            self.g.define(id, k, false, x);
                        }
                        continue;
                    }
                    if self.g.known(id, own, vector).is_none() {
                        let v = self.read(id, own, vector, (l, width));
                        self.g.define(id, own, vector, v);
                    }
                } else if vf > 1 && !vector && n.vary >> self.g.vloop & 1 != 0 {
                    // One place for all the lanes: what the last one writes stays.
                    for i in if n.pred == NOR { vf - 1 } else { 0 }..vf {
                        self.write(id, self.g.lane(c, i), false);
                    }
                } else {
                    self.write(id, c, vector);
                }
            }
        }
    }

    /// Value of a load, from memory or from what is known of it.
    fn read(&mut self, id: u32, c: Copy4, vector: bool, inner: (u32, u32)) -> Val {
        let nest = self.g.nest;
        let n = nest.nodes[id as usize];
        let ty = if vector { self.g.vty(n.ty) } else { n.ty };
        let w = self.moves.walk(id).unwrap();
        if vector {
            match way(w, self.g.vloop, self.g.vf, inner.0, inner.1) {
                Way::Row => {}
                Way::Back => {
                    self.settle(id, None);
                    let first = self.g.lane(c, self.g.vf - 1);
                    let a = self.g.address(&nest.poly(&n).clone(), &first, 0);
                    let i = self.g.mem_inst(&n, ty, a);
                    let v = self.g.here(i);
                    return self.g.reverse(v);
                }
                Way::Cross => return self.turn(id, c, inner.0),
                _ => {
                    self.settle(id, None);
                    let mut v = self.g.f.poison(ty);
                    for i in 0..self.g.vf {
                        let k = self.g.lane(c, i);
                        let a = self.g.address(&nest.poly(&n).clone(), &k, 0);
                        let load = self.g.mem_inst(&n, n.ty, a);
                        let x = self.g.here(load);
                        let lane = self.g.f.iconst(Ty::I32, i as u64);
                        v = self.g.here(Inst::new(Op::InsertElt, ty, v.0, x.0, lane.0));
                    }
                    return v;
                }
            }
        }
        let p = self.g.at_copy(&nest.poly(&n).clone(), &c);
        // Addresses made of values read in the nest cannot be compared.
        let known = !w.loose;
        if known && let Some(x) = self.slots.iter().find(|x| x.k == p.k && x.ty == ty && x.terms == p.terms) {
            return x.val;
        }
        self.settle(id, known.then_some((&p, ty.store_bytes() as i64)));
        let a = self.g.place(&p, &c, 0);
        let i = if n.pred != NOR && vector {
            let m = self.g.vector(n.pred, c);
            let zero = self.g.f.zero(ty);
            let args = self.g.f.add_extra_vals(&[a, m, zero]);
            Inst { sub: Intrinsic::MaskedLoad as u16, ..Inst::new(Op::Intrin, ty, args, 3, 0) }
        } else {
            self.g.mem_inst(&n, ty, a).with(n.flags)
        };
        let val = self.g.here(i);
        if n.pred == NOR && known && self.g.levels.len() > 1 {
            self.slots.push(Slot { terms: p.terms, k: p.k, bytes: ty.store_bytes() as i64, ty, val, node: id, late: None, kept: None });
        }
        val
    }

    /// A square of values read along the innermost loop, turned into lanes of the outer one.
    fn turn(&mut self, id: u32, c: Copy4, inner: u32) -> Val {
        let nest = self.g.nest;
        let n = nest.nodes[id as usize];
        let (vf, ty) = (self.g.vf, self.g.vty(n.ty));
        let m = self.g.dim(inner).unwrap();
        let mut first = c;
        first[m] -= c[m] % vf as u16;
        let rows: Vec<Val> = (0..vf)
            .map(|i| {
                let k = self.g.lane(first, i);
                let a = self.g.address(&nest.poly(&n).clone(), &k, 0);
                let i = self.g.mem_inst(&n, ty, a);
                self.g.here(i)
            })
            .collect();
        let cols = transpose(&mut self.g, rows);
        let mut mine = Val::NONE;
        for (i, v) in cols.into_iter().enumerate() {
            let mut k = first;
            k[m] += i as u16;
            if k == c { mine = v } else { self.g.define(id, k, true, v) }
        }
        mine
    }

    fn write(&mut self, id: u32, c: Copy4, vector: bool) {
        let nest = self.g.nest;
        let n = nest.nodes[id as usize];
        let w = self.moves.walk(id).unwrap();
        let x = if vector { self.g.vector(n.args[0], c) } else { Val::NONE };
        if vector {
            match way(w, self.g.vloop, self.g.vf, u32::MAX, 1) {
                Way::Row => {}
                Way::Back => {
                    self.settle(id, None);
                    let first = self.g.lane(c, self.g.vf - 1);
                    let a = self.g.address(&nest.poly(&n).clone(), &first, 0);
                    let x = self.g.reverse(x);
                    let i = self.g.mem_inst(&n, self.g.f.ty(x), a);
                    self.g.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
                    return;
                }
                _ => {
                    self.settle(id, None);
                    for i in 0..self.g.vf {
                        let k = self.g.lane(c, i);
                        let x = self.g.scalar(n.args[0], k);
                        let a = self.g.address(&nest.poly(&n).clone(), &k, 0);
                        let i = self.g.mem_inst(&n, n.ty, a);
                        self.g.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
                    }
                    return;
                }
            }
        }
        let x = if vector { x } else { self.g.scalar(n.args[0], c) };
        let ty = self.g.f.ty(x);
        let p = self.g.at_copy(&nest.poly(&n).clone(), &c);
        if w.loose {
            self.settle(id, None);
            let a = self.g.place(&p, &c, 0);
            let i = self.g.mem_inst(&n, ty, a);
            self.g.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
            return;
        }
        if n.pred != NOR {
            self.settle(id, None);
            let m = self.g.vector(n.pred, c);
            let a = self.g.place(&p, &c, 0);
            let args = self.g.f.add_extra_vals(&[x, a, m]);
            self.g.here(Inst { sub: Intrinsic::MaskedStore as u16, ..Inst::new(Op::Intrin, Ty::VOID, args, 3, 0) });
            return;
        }
        if let Some(i) = self.slots.iter().position(|s| s.k == p.k && s.ty == ty && s.terms == p.terms) {
            let mut old = self.slots.remove(i);
            (old.val, old.node, old.late) = (x, id, Some(id));
            // It moves after what was read or written since: that is all elsewhere.
            self.settle(id, Some((&p, ty.store_bytes() as i64)));
            self.slots.push(old);
            return;
        }
        self.settle(id, Some((&p, ty.store_bytes() as i64)));
        self.slots.push(Slot { terms: p.terms, k: p.k, bytes: ty.store_bytes() as i64, ty, val: x, node: id, late: Some(id), kept: None });
    }

    /// Before access `id` (at a given place, or anywhere): writes what it may meet, and for a store, forgets it.
    fn settle(&mut self, id: u32, at: Option<(&Poly, i64)>) {
        let write = self.g.nest.nodes[id as usize].kind == Kind::Store;
        let base = self.deps.refs.iter().find(|r| r.node == id).and_then(|r| r.base);
        let mut meets: Vec<bool> = Vec::with_capacity(self.slots.len());
        for s in &self.slots {
            let clear = match at {
                Some((p, bytes)) if s.terms == p.terms => {
                    let d = p.k - s.k;
                    d >= s.bytes || -d >= bytes
                }
                // Another array, found apart one way or the other. (It may not be: the copies of straight code follow each other as in the program.)
                _ => base.is_some_and(|b| !s.terms.iter().any(|t| t.0 == [b, 0, 0, 0])) && !self.deps.may_meet(id, s.node),
            };
            meets.push(!clear && (write || s.late.is_some()) && s.kept.is_none());
        }
        let mut i = 0;
        let gone: Vec<bool> = meets;
        self.flush(|_| {
            i += 1;
            gone[i - 1]
        });
        if write {
            let mut i = 0;
            self.slots.retain(|_| {
                i += 1;
                !gone[i - 1]
            });
        }
    }
    /// Writes the late stores that `which` picks, in order.
    fn flush(&mut self, mut which: impl FnMut(&Slot) -> bool) {
        for i in 0..self.slots.len() {
            if !which(&self.slots[i]) || self.slots[i].kept.is_some() {
                continue;
            }
            if let Some(id) = self.slots[i].late.take() {
                let p = Poly { k: self.slots[i].k, terms: self.slots[i].terms.clone() };
                let (x, ty) = (self.slots[i].val, self.slots[i].ty);
                let a = self.g.place(&p, &START, 0);
                let n = self.g.nest.nodes[id as usize];
                let inst = self.g.mem_inst(&n, ty, a);
                self.g.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..inst });
            }
        }
    }
}

/// Does this value come from one of these loads?
fn depends(nest: &Nest, r: R, on: &[u32]) -> bool {
    on.contains(&r) || nest.node(r).is_some_and(|n| n.kind == Kind::Op && n.args.iter().any(|&a| a != NOR && depends(nest, a, on)))
}

/// Rows into columns, for a square of 2, 4 or 8 vectors. Pairs of rows are zipped, by larger and larger pieces, inside 128 bits
/// first and across the halves last.
fn transpose(g: &mut Gen, rows: Vec<Val>) -> Vec<Val> {
    let n = rows.len() as u32;
    let piece = n.min(128 / g.f.ty(rows[0]).scalar().bits());
    let mut v = rows;
    let mut unit = 1;
    // After each step, vector i holds the units i / (n / unit / 2)... : kept simple by following (column, first row) of each vector.
    let mut tag: Vec<(u32, u32)> = (0..n).map(|r| (0, r)).collect();
    while unit < piece {
        let mut next = Vec::new();
        let mut tags = Vec::new();
        for i in 0..v.len() {
            let (col, row) = tag[i];
            if row / unit % 2 == 1 {
                continue;
            }
            let j = tag.iter().position(|&t| t == (col, row + unit)).unwrap();
            for high in 0..2 {
                let mask: Vec<u32> = (0..n)
                    .map(|l| {
                        let (h, l) = (l / piece * piece, l % piece);
                        let (u, k) = (l / unit, l % unit);
                        h + high * piece / 2 + u / 2 * unit + k + if u % 2 == 1 { n } else { 0 }
                    })
                    .collect();
                next.push(g.shuffle(v[i], v[j], &mask));
                tags.push((col + high * piece / 2 / unit, row));
            }
        }
        (v, tag) = (next, tags);
        unit *= 2;
    }
    if piece < n {
        // Low halves together, high halves together.
        let mut out = vec![Val::NONE; n as usize];
        for i in 0..v.len() {
            let (col, row) = tag[i];
            if row != 0 {
                continue;
            }
            let j = tag.iter().position(|&t| t == (col, piece)).unwrap();
            let lo: Vec<u32> = (0..n).map(|l| if l < piece { l } else { n + l - piece }).collect();
            let hi: Vec<u32> = lo.iter().map(|&l| l + piece).collect();
            out[col as usize] = g.shuffle(v[i], v[j], &lo);
            out[(col + piece) as usize] = g.shuffle(v[i], v[j], &hi);
        }
        return out;
    }
    let mut out = vec![Val::NONE; n as usize];
    for (i, t) in tag.iter().enumerate() {
        out[t.0 as usize] = v[i];
    }
    out
}
