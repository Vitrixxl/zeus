//! Chooses the order of the loops of a nest, which ones go several iterations at a time, and which one gives the vector lanes, by
//! estimating what each choice costs.
use crate::cost::{Cost, NEVER};
use crate::emit::Way;
use crate::leaf::{Red, reduction};
use crate::lift::{Item, Kind, NOR, Nest, Node, R, outer};
use crate::order::{Deps, MAX_DEPTH, SLoop, Sched, as_written, chain};
use crate::poly::Polys;
use std::cell::{Cell, RefCell};
use zeus_ir::util::{Map, Set};
use zeus_ir::{Func, Op, Ty};

/// What an access does along each loop of the nest.
#[derive(Clone, Debug)]
pub struct Walk {
    pub node: u32,
    pub write: bool,
    pub size: i64,
    /// Bytes per iteration of each loop: None when not a number. (Zero where it does not move.)
    pub steps: Vec<Option<i64>>,
    /// Same number, same terms: the addresses are a constant apart.
    pub class: u32,
    pub k: i64,
    /// Depends on something read in the nest.
    pub loose: bool,
    /// Nothing in the nest writes what it reads.
    pub calm: bool,
    /// The only one of its class.
    lone: bool,
}

/// How the accesses and the recurrences of a nest behave.
pub struct Moves {
    pub walks: Vec<Walk>,
    /// By node: 1 + its number in `walks`.
    at: Vec<u32>,
    /// By loop: reductions among its recurrences (None: in order only).
    pub reds: Vec<Vec<Option<Red>>>,
}

impl Moves {
    pub fn walk(&self, node: u32) -> Option<&Walk> {
        self.walks.get((self.at[node as usize] as usize).wrapping_sub(1))
    }
    /// Accesses to one place all along loop `m` that can stay in a register: nothing else in there touches it.
    pub fn stays(&self, nest: &Nest, w: &Walk, m: u32, nodes: &[u32], deps: &Deps) -> bool {
        if w.loose || w.steps[m as usize] != Some(0) || nest.nodes[w.node as usize].pred != NOR || !nest.loops[m as usize].trip.nonzero {
            return false;
        }
        deps.alone(nest, w.node, m, nodes)
    }
    /// Loops in which the address changes.
    pub fn along(&self, nest: &Nest, w: &Walk) -> u32 {
        if w.loose {
            return nest.nodes[w.node as usize].vary;
        }
        w.steps.iter().enumerate().fold(0, |m, (l, s)| if *s == Some(0) { m } else { m | 1 << l })
    }
    /// The load of the place a store writes.
    pub fn partner(&self, w: &Walk, nodes: &[u32]) -> Option<u32> {
        nodes.iter().copied().find(|&n| self.walk(n).is_some_and(|x| !x.write && x.class == w.class && x.k == w.k && x.size == w.size))
    }
}

pub struct Estimator<'a> {
    pub f: &'a Func,
    pub nest: &'a Nest,
    pub polys: &'a Polys,
    pub cost: Cost,
    pub moves: Moves,
    /// By loop: iterations we expect.
    pub turns: Vec<f64>,
    /// Nodes looked at so far to estimate costs.
    pub spent: Cell<u32>,
    /// Pieces of straight code (nodes, and recurrences of their loop) in the schedules tried, numbered: most are in several of them.
    pieces: RefCell<Map<(Vec<u32>, u32), u32>>,
    /// Their numbers by place in the schedule being searched: key of the loop, and rank in its body, or `BEFORE` and `AFTER` it.
    ids: RefCell<Map<(u32, u32), u32>>,
    /// What each one costs, by loops that run together and lanes ([`Open::pack`]).
    costs: RefCell<Map<(u32, u64), f64>>,
    /// Accesses that stay in a register: piece, node, innermost loop.
    quiet: RefCell<Map<(u32, u32, u32), bool>>,
    scratch: RefCell<Scratch>,
}

const BEFORE: u32 = u32::MAX - 1;
const AFTER: u32 = u32::MAX;

/// Memory of [`Estimator::straight`], kept from one call to the next.
#[derive(Default)]
struct Scratch {
    /// Places read and written: class, bytes from the first one, written.
    seen: Set<(u32, i64, bool)>,
    touched: Set<(u32, i64)>,
    shared: Vec<i64>,
    need: Vec<u8>,
    todo: Vec<(R, u8)>,
}

/// The loops around a piece of code, outermost first, each with its iterations that run together.
#[derive(Clone, Copy, Debug, Default)]
struct Open {
    all: [(u32, u32); MAX_DEPTH],
    n: usize,
}

impl Open {
    fn loops(&self) -> &[(u32, u32)] {
        &self.all[..self.n]
    }
    fn with(mut self, l: u32, w: u32) -> Open {
        self.all[self.n] = (l, w);
        self.n += 1;
        self
    }
    /// All that the cost of a piece of code depends on: widths by loop (in any order), the innermost loop, and the lanes. None: too many
    /// wide loops.
    fn pack(&self, vloop: u32, vf: u32) -> Option<u64> {
        let mut wide = [(0, 0); 3];
        let mut n = 0;
        for &x in self.loops().iter().filter(|x| x.1 > 1) {
            *wide.get_mut(n)? = x;
            n += 1;
        }
        wide[..n].sort_unstable();
        let key = (vloop & 63) as u64 | (vf as u64) << 6 | (self.loops().last()?.0 as u64) << 14;
        Some(wide.iter().enumerate().fold(key, |k, (i, &(l, w))| k | (l as u64 | (w as u64) << 5) << (20 + 14 * i)))
    }
}

/// How an access is made in lanes of `v`, `m` being the innermost loop.
pub fn way(w: &Walk, v: u32, vf: u32, m: u32, m_width: u32) -> Way {
    if w.loose {
        return Way::Each;
    }
    match w.steps[v as usize] {
        Some(0) => Way::Same,
        Some(s) if s == w.size => Way::Row,
        Some(s) if s == -w.size => Way::Back,
        _ if w.calm && m != v && m != u32::MAX && m_width % vf == 0 && w.steps[m as usize] == Some(w.size) => Way::Cross,
        _ => Way::Each,
    }
}

/// More than any nest costs.
const IMPOSSIBLE: f64 = 1e40;

/// Cycles to bring a line that the hardware saw coming, and one that it did not.
const NEAR_LINE: f64 = 0.5;
const FAR_LINE: f64 = 4.0;
/// Times the straight code of a loop can be written side by side.
const MAX_COPIES: u32 = 16;
/// Loops exchanged, or run several iterations at a time: this many from an innermost one outwards. What is further out runs too seldom to
/// matter, and each level multiplies the schedules to try.
const MAX_BAND: usize = 3;
/// Nodes looked at to estimate the schedules of one nest (a few milliseconds). Past that no loop is widened any more: what was found
/// before stands. The largest nests of the bench need 25 000, all but heat-3d.
const MAX_SPENT: u32 = 40_000;

impl<'a> Estimator<'a> {
    pub fn new(f: &'a Func, nest: &'a Nest, polys: &'a Polys, cost: Cost, deps: &Deps) -> Estimator<'a> {
        let mut classes: Vec<Vec<(crate::poly::Mono, i64)>> = Vec::new();
        let mut walks = Vec::new();
        let mut at = vec![0; nest.nodes.len()];
        for r in &deps.refs {
            let n = &nest.nodes[r.node as usize];
            let p = nest.poly(n);
            let steps = nest
                .loops
                .iter()
                .map(|l| if !p.has(l.atom) { Some(0) } else { p.split(l.atom).and_then(|(c, _)| c.as_const()) })
                .collect();
            let class = classes.iter().position(|c| *c == p.terms).unwrap_or_else(|| {
                classes.push(p.terms.clone());
                classes.len() - 1
            });
            at[r.node as usize] = walks.len() as u32 + 1;
            walks.push(Walk {
                node: r.node,
                write: r.write,
                size: r.size,
                steps,
                class: class as u32,
                k: p.k,
                loose: !nest.poly_nodes[n.poly as usize].is_empty(),
                calm: !r.write && deps.untouched(r.node),
                lone: true,
            });
        }
        let mut users = vec![0; classes.len()];
        walks.iter().for_each(|w| users[w.class as usize] += 1);
        walks.iter_mut().for_each(|w| w.lone = users[w.class as usize] == 1);
        let reds = (0..nest.loops.len() as u32)
            .map(|l| {
                let nodes = crate::leaf::body(nest, l);
                let leaf = !nest.loops[l as usize].items.iter().any(|i| matches!(i, Item::Loop(_)));
                (0..nest.loops[l as usize].recs.len()).map(|k| if leaf { reduction(nest, l, k, &nodes) } else { None }).collect()
            })
            .collect();
        let turns = (0..nest.loops.len())
            .map(|l| match nest.loops[l].trip.exact {
                Some(n) => n as f64,
                // Triangular loops do half of their longest run on average.
                None if deps.most[l] < crate::system::FAR => (deps.most[l] as f64 / 2.0).max(1.0),
                None => 200.0,
            })
            .collect();
        Estimator { f, nest, polys, cost, moves: Moves { walks, at, reds }, turns, spent: Cell::default(), pieces: RefCell::default(), ids: RefCell::default(), costs: RefCell::default(), quiet: RefCell::default(), scratch: RefCell::default() }
    }
    pub fn walk(&self, node: u32) -> Option<&Walk> {
        self.moves.walk(node)
    }
    fn ty(&self, r: R) -> Ty {
        outer(r).map_or_else(|| self.nest.nodes[r as usize].ty, |v| self.f.ty(v))
    }

    /// Cycles of one turn of the straight code `nodes`, all copies together. `recs`: recurrences of the loop it takes care of.
    fn region(&self, deps: &Deps, place: (u32, u32), nodes: &[u32], open: &Open, vloop: u32, vf: u32, recs: u32) -> f64 {
        let sides = open.loops().iter().map(|x| x.1).product::<u32>() / vf;
        if sides > MAX_COPIES || sides as usize * nodes.len() > 600 {
            return IMPOSSIBLE;
        }
        let id = self.ids.borrow()[&place];
        let key = open.pack(vloop, vf).map(|k| (id, k));
        if let Some(t) = key.and_then(|k| self.costs.borrow().get(&k).copied()) {
            return t;
        }
        let t = self.straight(deps, id, nodes, open, vloop, vf, recs);
        if let Some(k) = key {
            self.costs.borrow_mut().insert(k, t);
        }
        t
    }
    /// Gives its number to each piece of code of a schedule about to be searched.
    fn number(&self, s: &SLoop) {
        let one = |rank: u32, nodes: &Vec<u32>, recs: u32| {
            let mut all = self.pieces.borrow_mut();
            let next = all.len() as u32;
            self.ids.borrow_mut().insert((s.key(), rank), *all.entry((nodes.clone(), recs)).or_insert(next));
        };
        one(BEFORE, &s.before, 0);
        one(AFTER, &s.after, 0);
        for (i, b) in s.body.iter().enumerate() {
            match b {
                Sched::Nodes(n) => one(i as u32, n, s.recs),
                Sched::Loop(c) => self.number(c),
            }
        }
    }
    fn straight(&self, deps: &Deps, id: u32, nodes: &[u32], open: &Open, vloop: u32, vf: u32, recs: u32) -> f64 {
        let nest = self.nest;
        let &(m, m_width) = open.loops().last().unwrap();
        let bit = |l: u32| 1u32 << l;
        let wide: Vec<(u32, u32)> = open.loops().iter().copied().filter(|x| x.1 > 1).collect();
        // Copies of something that changes in these loops, by scalars and by vectors.
        let copies = |vary: u32| wide.iter().filter(|x| vary & bit(x.0) != 0).map(|x| x.1 as i32).product::<i32>();
        let in_lanes = |vary: u32| vf > 1 && vary & bit(vloop) != 0;
        let count = |vary: u32, vector: bool| if vector && in_lanes(vary) { copies(vary) / vf as i32 } else { copies(vary) };
        let inner = |vary: u32| vary & bit(m) != 0;

        // What is asked for: (node, as a vector).
        let Scratch { seen, touched, shared, need, todo } = &mut *self.scratch.borrow_mut();
        need.clear();
        need.resize(nest.nodes.len(), 0);
        todo.clear();
        let (mut total, mut flops, mut lines) = (3i32, 0i32, 0f64);
        let (mut kept, mut latency) = (0i32, 0f64);
        seen.clear();
        touched.clear();
        let mut streams = 0;
        let is_leaf = !nest.loops[m as usize].items.iter().any(|i| matches!(i, Item::Loop(_)));
        let mut chains: Vec<(R, u32)> = Vec::new();
        let mut visited = nodes.len() as u32;
        for &node in nodes {
            let n = &nest.nodes[node as usize];
            if !matches!(n.kind, Kind::Load | Kind::Store) {
                continue;
            }
            let w = self.walk(node).unwrap();
            let write = w.write;
            let way = if vf > 1 { way(w, vloop, vf, m, m_width) } else { Way::Each };
            let vary = self.moves.along(nest, w);
            let vector = in_lanes(vary) || write && in_lanes(n.vary) && in_lanes(vary);
            if n.pred != NOR && !(vector && self.cost.avx2() && matches!(n.ty.bits(), 32 | 64) && matches!(way, Way::Row | Way::Back)) {
                return IMPOSSIBLE;
            }
            let quiet = is_leaf && *self.quiet.borrow_mut().entry((id, node, m)).or_insert_with(|| self.moves.stays(nest, w, m, nodes, deps));
            if write {
                if !vector && in_lanes(n.vary) && !quiet && vf > 1 && self.lanes_of(n.args[0]) & bit(vloop) != 0 {
                    // Lanes that all write one place: sums across lanes, not for now.
                    return IMPOSSIBLE;
                }
                todo.push((n.args[0], if vector && way != Way::Each { 1 } else { 2 }));
                if quiet && self.moves.partner(w, nodes).is_none() {
                    // Only the last one counts.
                    continue;
                }
                if quiet {
                    // Runs through the loop as a sum.
                    if let Some(l) = self.moves.partner(w, nodes) {
                        chains.push((n.args[0], l));
                    }
                }
            }
            if n.pred != NOR {
                todo.push((n.pred, 1));
            }
            // Different addresses among the copies.
            visited += 1;
            self.offsets(w, &wide, if vector { Some((vloop, vf)) } else { None }, shared);
            let fresh = if w.lone { shared.len() } else { shared.iter().filter(|&o| seen.insert((w.class, o + w.k, write))).count() } as i32;
            let mut last = None;
            for &o in shared.iter() {
                // Neighbours on the same line come together.
                let line = (o + w.k).div_euclid(64);
                if last.replace(line) == Some(line) || !w.lone && !touched.insert((w.class, line)) {
                    continue;
                }
                streams += 1;
                if !quiet {
                    lines += match w.steps[m as usize] {
                        Some(0) => 0.0,
                        Some(s) if s.abs() < 64 => s.abs() as f64 * m_width as f64 / 64.0 * NEAR_LINE,
                        _ => FAR_LINE,
                    };
                }
            }
            let regs = self.cost.regs(n.ty, vf);
            if quiet {
                kept += if write { 0 } else { fresh * if vector { regs } else { 1 } };
                // Once before and once after.
                total += (4.0 * fresh as f64 / self.turns[m as usize]) as i32;
                continue;
            }
            total += fresh
                * match way {
                    _ if !vector => 2,
                    Way::Row => 2 * regs + if n.pred != NOR { 2 * regs } else { 0 },
                    Way::Back => 2 * regs + self.cost.permute(n.ty, vf),
                    // A square of vectors turned round: as many loads, and log2 shuffles for each.
                    Way::Cross => (2 + 2 * vf.ilog2() as i32 + if vf * n.ty.bits() > 128 { 1 } else { 0 }) * regs,
                    _ => (0..vf).map(|i| 3 + if write { self.cost.extract(n.ty, i, vf) } else { self.cost.insert(n.ty, i) }).sum(),
                };
        }
        for (k, r) in nest.loops[m as usize].recs.iter().enumerate().filter(|x| recs >> x.0 & 1 != 0) {
            let red = self.moves.reds[m as usize][k];
            todo.push((r.next, 1));
            if r.last {
                continue;
            }
            if vf > 1 && vloop == m && red.is_none() {
                return IMPOSSIBLE;
            }
            let around = nest.nodes[r.node as usize].vary & !bit(m);
            let parts = if red.is_some() { m_width as i32 / if vloop == m { vf as i32 } else { 1 } } else { 1 };
            kept += parts * count(around, true).max(1);
            let one = self.latency(r.next, r.node, 0).unwrap_or(1.0);
            let in_order = if red.is_some() { 1.0 } else { m_width as f64 };
            latency = latency.max(one * in_order);
        }
        for (value, load) in chains {
            latency = latency.max(self.latency(value, load, 0).unwrap_or(0.0) * m_width as f64);
        }
        let mut splats = 0;
        let mut seen_out: Set<R> = Set::default();
        while let Some((r, what)) = todo.pop() {
            let Some(n) = nest.node(r) else {
                if what == 1 && vf > 1 && !self.f.op(outer(r).unwrap()).is_const() && seen_out.insert(r) {
                    splats += 1;
                }
                continue;
            };
            let what = if in_lanes(n.vary) { what } else { 2 };
            let was = need[r as usize];
            if !in_lanes(n.vary) && vf > 1 && what == 2 && was & 4 == 0 {
                // Used by vectors: put on every lane.
                need[r as usize] |= 4;
                if inner(n.vary) { total += self.cost.splat(n.ty, vf).min(2) * copies(n.vary) } else { splats += copies(n.vary) }
            }
            if was & what == what {
                continue;
            }
            need[r as usize] |= what;
            visited += 1;
            if n.kind != Kind::Op {
                if n.kind == Kind::Affine && inner(n.vary) {
                    total += if what == 1 { 2 * self.cost.regs(n.ty, vf) } else { 2 } * count(n.vary, what == 1);
                }
                continue;
            }
            let args = n.args.iter().filter(|&&a| a != NOR).count();
            for i in 0..args {
                todo.push((n.args[i], if Nest::flag_arg(n) && i == args - 1 { 2 } else { what }));
            }
            if !inner(n.vary) {
                continue;
            }
            let lanes = if what == 1 && in_lanes(n.vary) { vf } else { 1 };
            let one = self.op_cost(n, lanes);
            if one >= NEVER {
                return IMPOSSIBLE;
            }
            let times = count(n.vary, what == 1);
            total += one * times;
            if n.ty.is_float() && !matches!(n.op, Op::Select) {
                flops += times * self.cost.regs(n.ty, lanes) * if matches!(n.op, Op::FDiv) { 4 } else { 1 };
            }
        }
        self.spent.set(self.spent.get() + visited);
        // Registers: sums that run through the loop, values it reuses, and a few to work with.
        let live = kept + splats.min(8) + 2;
        if live > 16 {
            total += 3 * (live - 16);
        }
        // More places read and written at once than the caches and the prefetchers follow.
        lines += (streams as f64 - 12.0).max(0.0) * 0.7;
        (total as f64 / 10.0).max(flops as f64 / 2.0).max(latency) + lines
    }
    fn lanes_of(&self, r: R) -> u32 {
        self.nest.node(r).map_or(0, |n| n.vary)
    }
    /// Distances from the first copy, one per vector when there are lanes. Strides that are not numbers count as different places.
    fn offsets(&self, w: &Walk, wide: &[(u32, u32)], lanes: Option<(u32, u32)>, out: &mut Vec<i64>) {
        out.clear();
        out.push(0);
        for &(l, width) in wide {
            let step = match w.steps[l as usize] {
                _ if w.loose => 1 << 40,
                Some(s) => s,
                None => 1 << (36 + l),
            };
            if step == 0 {
                continue;
            }
            let by = lanes.filter(|v| v.0 == l).map_or(1, |v| v.1);
            let n = out.len();
            for i in 1..(width / by) as i64 {
                out.extend_from_within(..n);
                let at = out.len() - n;
                out[at..].iter_mut().for_each(|o| *o += i * by as i64 * step);
            }
        }
        out.sort_unstable();
        out.dedup();
    }
    /// Cycles from `from` to the value `r`, along the slowest path. None if it does not depend on it.
    fn latency(&self, r: R, from: u32, depth: u32) -> Option<f64> {
        if r == from {
            return Some(0.0);
        }
        let n = self.nest.node(r)?;
        if n.kind != Kind::Op || depth > 40 {
            return None;
        }
        let best = n.args.iter().filter(|&&a| a != NOR).filter_map(|&a| self.latency(a, from, depth + 1)).fold(None, |m: Option<f64>, x| {
            Some(m.map_or(x, |m| m.max(x)))
        })?;
        let own = match n.op {
            Op::FAdd | Op::FSub | Op::FMul => 4.0,
            Op::FDiv => 12.0,
            Op::Mul => 4.0,
            Op::Intrin if n.ty.is_float() => 4.0,
            _ => 1.0,
        };
        Some(best + own)
    }
    fn op_cost(&self, n: &Node, lanes: u32) -> i32 {
        use crate::cost::{Arg, Shape};
        let from = if n.op == Op::Intrin || n.args[0] == NOR { n.ty } else { self.ty(n.args[0]) };
        let arg = match n.args[1] {
            NOR => Arg::Any,
            a => match outer(a) {
                Some(v) => self.f.as_iconst(v).map_or(Arg::Uniform, Arg::Splat),
                None => Arg::Any,
            },
        };
        self.cost.op(Shape { op: n.op, sub: n.sub, ty: n.ty, from, n: lanes, arg })
    }

    /// Cycles of a whole schedule, per run of what is around it. `cut`: loops (by bit) done one by one, that give no lanes any more.
    fn total(&self, deps: &Deps, s: &SLoop, picks: &[Pick], open: &Open, cut: u32) -> f64 {
        let p = picks.iter().find(|p| p.key == s.key()).unwrap().without(cut);
        let turning = self.turning(deps, s, &p, open, |l| lanes(s, picks, cut, l), |w, c| {
            self.total(deps, c, picks, &open.with(s.l, w), cut | if w == 1 { 1 << s.l } else { 0 })
        });
        self.edges(deps, s, p.edge, open) + turning
    }
    /// What is made once before and after a loop.
    fn edges(&self, deps: &Deps, s: &SLoop, edge: (u32, u32), open: &Open) -> f64 {
        let one = |id: u32, n: &[u32]| {
            if n.is_empty() || open.loops().is_empty() { 0.0 } else { self.region(deps, (s.key(), id), n, open, edge.0, edge.1, 0) }
        };
        one(BEFORE, &s.before) + one(AFTER, &s.after)
    }
    /// The turns of a loop. `lanes`: how many come from it, in the loops inside; `inside`: cost of one of these, for so many iterations
    /// of this one at a time.
    fn turning(
        &self,
        deps: &Deps,
        s: &SLoop,
        p: &Pick,
        open: &Open,
        lanes: impl Fn(u32) -> u32,
        mut inside: impl FnMut(u32, &SLoop) -> f64,
    ) -> f64 {
        let mut once = |w: u32, vf: u32| {
            let o = open.with(s.l, w);
            s.body
                .iter()
                .enumerate()
                .map(|(i, b)| match b {
                    Sched::Nodes(n) => {
                        self.region(deps, (s.key(), i as u32), n, &o, if vf > 1 { p.vloop } else { u32::MAX }, vf, s.recs)
                    }
                    Sched::Loop(c) => inside(w, c),
                })
                .sum::<f64>()
                + 0.5
        };
        let n = self.turns[s.l as usize];
        let main = once(p.width, p.vf);
        if p.width == 1 {
            return n * main;
        }
        let exact = self.nest.loops[s.l as usize].trip.exact;
        let left = exact.map_or((p.width - 1) as f64 / 2.0, |n| (n % p.width as u64) as f64).min(n);
        let whole = ((n - left) / p.width as f64).max(0.0);
        if left == 0.0 {
            return whole * main;
        }
        // The last iterations go one by one, or by vectors when a part is one.
        let lanes = p.lanes(s.l).max(lanes(s.l));
        let own = |w: u32| if p.vloop == s.l && w == 1 { 1 } else { p.vf };
        let rest = if lanes > 1 && p.width > lanes {
            let v = (left / lanes as f64).floor();
            v * once(lanes, own(lanes)) + (left - v * lanes as f64) * once(1, own(1))
        } else {
            left * once(1, own(1))
        };
        whole * main + rest
    }
}

/// What is decided for one loop of a schedule.
#[derive(Clone, Copy, Debug)]
struct Pick {
    key: u32,
    width: u32,
    vloop: u32,
    vf: u32,
    edge: (u32, u32),
}

impl Pick {
    fn plain(s: &SLoop) -> Pick {
        Pick { key: s.key(), width: 1, vloop: u32::MAX, vf: 1, edge: (u32::MAX, 1) }
    }
    fn lanes(&self, l: u32) -> u32 {
        let of = |x: (u32, u32)| if x.0 == l { x.1 } else { 1 };
        of((self.vloop, self.vf)).max(of(self.edge))
    }
    fn without(mut self, cut: u32) -> Pick {
        if self.vloop != u32::MAX && cut >> self.vloop & 1 != 0 {
            (self.vloop, self.vf) = (u32::MAX, 1);
        }
        if self.edge.0 != u32::MAX && cut >> self.edge.0 & 1 != 0 {
            self.edge = (u32::MAX, 1);
        }
        self
    }
}

/// Lanes taken from loop `l` in the loops inside of `s`, or around them.
fn lanes(s: &SLoop, picks: &[Pick], cut: u32, l: u32) -> u32 {
    let inside = s.body.iter().filter_map(|b| if let Sched::Loop(c) = b { Some(c) } else { None });
    inside.fold(1, |n, c| {
        let p = picks.iter().find(|p| p.key == c.key()).unwrap().without(cut);
        n.max(p.lanes(l)).max(lanes(c, picks, cut, l))
    })
}
/// Lanes that some code of `s` takes along `l`: its turns must hold at least as many iterations.
pub fn lanes_along(s: &SLoop, l: u32) -> u32 {
    let of = |x: (u32, u32)| if x.0 == l { x.1 } else { 1 };
    let inside = s.body.iter().filter_map(|b| if let Sched::Loop(c) = b { Some(lanes_along(c, l)) } else { None });
    inside.fold(of((s.vloop, s.vf)).max(of(s.edge)), u32::max)
}
/// The schedule with these decisions.
fn decide(s: &SLoop, picks: &[Pick]) -> SLoop {
    let p = picks.iter().find(|p| p.key == s.key()).unwrap();
    let body = s.body.iter().map(|b| if let Sched::Loop(c) = b { Sched::Loop(decide(c, picks)) } else { b.clone() }).collect();
    SLoop { width: p.width, vloop: p.vloop, vf: p.vf, edge: p.edge, body, ..s.clone() }
}

/// No lanes along `l` any more.
pub fn narrow(s: &mut SLoop, l: u32) {
    if s.vloop == l {
        (s.vloop, s.vf) = (u32::MAX, 1);
    }
    if s.edge.0 == l {
        s.edge = (u32::MAX, 1);
    }
    for b in &mut s.body {
        if let Sched::Loop(c) = b {
            narrow(c, l);
        }
    }
}

struct Search<'a, 'b> {
    e: &'b Estimator<'a>,
    deps: &'b Deps,
    /// By loop: widths worth trying there when it is not innermost.
    widths: Vec<Vec<u32>>,
    vfs: Vec<u32>,
    /// Lanes that some code cannot take: (its loop, or `EDGE` + that loop for what is around it; loop of the lanes; lanes).
    bans: Vec<(u32, u32, u32)>,
}
const EDGE: u32 = 1 << 16;

impl<'a, 'b> Search<'a, 'b> {
    fn new(e: &'b Estimator<'a>, deps: &'b Deps, widths: Vec<Vec<u32>>, vfs: &[u32], bans: Vec<(u32, u32, u32)>) -> Search<'a, 'b> {
        Search { e, deps, widths, vfs: vfs.to_vec(), bans }
    }
    /// The best way to run the whole schedule, and its cost.
    fn run(&self, s: &SLoop) -> (f64, SLoop) {
        self.e.ids.borrow_mut().clear();
        self.e.number(s);
        let (t, picks) = self.best(s, &Open::default());
        (t, decide(s, &picks))
    }
    /// Chooses lanes for what is made around loop `s`, among those of the loops outside.
    fn edge(&self, s: &SLoop, open: &Open) -> (f64, (u32, u32)) {
        let mut best = (0.0, (u32::MAX, 1));
        if s.before.is_empty() && s.after.is_empty() || open.loops().is_empty() {
            return best;
        }
        best.0 = self.e.edges(self.deps, s, best.1, open);
        for &vf in &self.vfs {
            for &(l, _) in open.loops().iter().filter(|x| x.1 % vf == 0) {
                if self.bans.contains(&(EDGE + s.key(), l, vf)) {
                    continue;
                }
                let t = self.e.edges(self.deps, s, (l, vf), open);
                if t < best.0 {
                    best = (t, (l, vf));
                }
            }
        }
        best
    }
    /// Two loops at most run several iterations at a time around the innermost one, and then by powers of two, or all their iterations.
    fn pairs_well(&self, l: u32, w: u32, open: &Open) -> bool {
        let round = |l: u32, w: u32| w.is_power_of_two() || self.e.nest.loops[l as usize].trip.exact == Some(w as u64);
        let mut wide = open.loops().iter().filter(|o| o.1 > 1);
        match (wide.next(), wide.next()) {
            (None, _) => true,
            (Some(o), None) => round(l, w) && round(o.0, o.1),
            _ => false,
        }
    }
    /// Best way to run `s` inside of `open`: its cost, and what is decided for it and for the loops inside.
    fn best(&self, s: &SLoop, open: &Open) -> (f64, Vec<Pick>) {
        let leaf = !s.body.iter().any(|b| matches!(b, Sched::Loop(_)));
        let (edges, edge) = self.edge(s, open);
        let plain = Pick { edge, ..Pick::plain(s) };
        if leaf {
            let cost = |p: &Pick| self.e.turning(self.deps, s, p, open, |_| 1, |_, _| unreachable!()) + edges;
            let mut best = (cost(&plain), plain);
            let mut try_one = |width: u32, vloop: u32, vf: u32| {
                if self.bans.contains(&(s.key(), vloop, vf)) {
                    return;
                }
                let c = Pick { width, vloop, vf, ..plain };
                let t = cost(&c);
                if t < best.0 * 0.98 {
                    best = (t, c);
                }
            };
            for &vf in &self.vfs {
                for u in [1, 2, 4] {
                    try_one(u * vf, s.l, vf);
                }
                for &(l, w) in open.loops() {
                    if w % vf == 0 {
                        try_one(1, l, vf);
                        try_one(vf, l, vf);
                        try_one(2, l, vf);
                    }
                }
            }
            try_one(2, u32::MAX, 1);
            try_one(4, u32::MAX, 1);
            return (best.0, vec![best.1]);
        }
        let mut best = (f64::MAX, Vec::new());
        let own = s.body.iter().any(|b| matches!(b, Sched::Nodes(n) if n.iter().any(|&n| self.e.walk(n).is_some())));
        for &w in &self.widths[s.l as usize] {
            if w > 1 && (!self.pairs_well(s.l, w, open) || self.e.spent.get() > MAX_SPENT) {
                continue;
            }
            let o = open.with(s.l, w);
            let mut picks = vec![Pick { width: w, ..plain }];
            // Costs of the loops inside, by iterations of this one that run together.
            let mut known: Vec<(u32, u32, f64)> = Vec::new();
            for b in &s.body {
                if let Sched::Loop(x) = b {
                    let (t, p) = self.best(x, &o);
                    known.push((w, x.key(), t));
                    picks.extend(p);
                }
            }
            // The code between the loops takes the lanes of the loops, or its own.
            let mut options = vec![(u32::MAX, 1)];
            if own {
                for &vf in &self.vfs {
                    options.extend(o.loops().iter().filter(|x| x.1 % vf == 0 && !self.bans.contains(&(s.key(), x.0, vf))).map(|x| (x.0, vf)));
                }
            }
            for (vloop, vf) in options {
                (picks[0].vloop, picks[0].vf) = (vloop, vf);
                let turning = self.e.turning(self.deps, s, &picks[0], open, |l| lanes(s, &picks, 0, l), |w, c| {
                    if let Some(k) = known.iter().find(|k| (k.0, k.1) == (w, c.key())) {
                        return k.2;
                    }
                    let t = self.e.total(self.deps, c, &picks, &open.with(s.l, w), if w == 1 { 1 << s.l } else { 0 });
                    known.push((w, c.key(), t));
                    t
                });
                let t = edges + turning;
                if t < best.0 {
                    best = (t, picks.clone());
                }
            }
        }
        best
    }
}

/// Loops one directly inside the other, from the innermost loop `leaf` outwards, with nothing between them that matters.
fn band(nest: &Nest, deps: &Deps, leaf: u32) -> Vec<u32> {
    let mut b = vec![leaf];
    if !nest.loops[leaf as usize].recs.is_empty() {
        return b;
    }
    let mut l = leaf;
    loop {
        let p = nest.loops[l as usize].parent;
        let lp = &nest.loops[l as usize];
        if p == u32::MAX || !nest.loops[p as usize].recs.is_empty() || lp.pred != NOR || !lp.before.is_empty() || !lp.after.is_empty() {
            return b;
        }
        for i in &nest.loops[p as usize].items {
            match *i {
                Item::Loop(c) if c == l => {}
                Item::Loop(_) => return b,
                Item::Node(n) => match nest.nodes[n as usize].kind {
                    Kind::Store => return b,
                    Kind::Load if nest.nodes[n as usize].pred != NOR || !deps.untouched(n) => return b,
                    _ => {}
                },
            }
        }
        b.insert(0, p);
        l = p;
    }
}

/// The nest with the loops of a band in this order.
fn reorder(nest: &Nest, root: u32, band: &[u32], order: &[u32]) -> SLoop {
    fn rebuild(s: &SLoop, first: u32, new: &SLoop) -> SLoop {
        if s.l == first {
            return new.clone();
        }
        let body = s.body.iter().map(|b| if let Sched::Loop(c) = b { Sched::Loop(rebuild(c, first, new)) } else { b.clone() }).collect();
        SLoop { body, ..s.clone() }
    }
    // Everything the band holds goes to its innermost loop, in order.
    let mut nodes = Vec::new();
    for &l in band {
        nodes.extend(nest.loops[l as usize].items.iter().filter_map(|i| if let Item::Node(n) = i { Some(*n) } else { None }));
    }
    let mut body = vec![Sched::Nodes(nodes)];
    for &l in order.iter().rev() {
        // Only the outermost one can have something around it, and it keeps its place then.
        let lp = &nest.loops[band[0] as usize];
        let (before, after) = if l == order[0] { (lp.before.clone(), lp.after.clone()) } else { (Vec::new(), Vec::new()) };
        body = vec![Sched::Loop(SLoop { l, width: 1, vloop: u32::MAX, vf: 1, body, before, after, edge: (u32::MAX, 1), recs: !0, part: 0 })];
    }
    let Some(Sched::Loop(new)) = body.pop() else { unreachable!() };
    rebuild(&as_written(nest, root), band[0], &new)
}

fn permutations(items: &[u32]) -> Vec<Vec<u32>> {
    if items.len() < 2 {
        return vec![items.to_vec()];
    }
    let mut out = Vec::new();
    for i in 0..items.len() {
        let mut rest = items.to_vec();
        let x = rest.remove(i);
        for mut p in permutations(&rest) {
            p.insert(0, x);
            out.push(p);
        }
    }
    out
}

/// Can the count of each loop be computed before it, in this order?
fn counts_ok(nest: &Nest, order: &[u32]) -> bool {
    order.iter().enumerate().all(|(i, &l)| order[i + 1..].iter().all(|&o| nest.loops[l as usize].depends >> o & 1 == 0))
}

/// Cycles of a nest: as it is with its innermost loops vectorized alone, and in the best way found, if that is worth it.
pub struct Choice {
    pub alone: f64,
    pub best: Option<(SLoop, f64)>,
}

/// By loop: how many levels of loops it holds.
fn heights(nest: &Nest) -> Vec<usize> {
    let mut high = vec![0; nest.loops.len()];
    for l in 0..nest.loops.len() as u32 {
        for (up, &o) in chain(nest, l).iter().rev().enumerate() {
            high[o as usize] = high[o as usize].max(up);
        }
    }
    high
}

/// The schedule for the nest, if anything clearly beats doing the innermost loops alone.
pub fn choose(e: &Estimator, deps: &Deps, root: u32) -> Option<Choice> {
    let nest = e.nest;
    let small = e.moves.walks.iter().map(|w| w.size).min()?;
    let large = e.moves.walks.iter().map(|w| w.size).max()?;
    if small != large {
        // Mixed lanes: left to the innermost-loop vectorizer.
        crate::leaf::why("nest: lanes of several sizes");
    }
    let vfs: Vec<u32> = [16u32, 32].iter().filter(|&&b| b * 8 <= e.cost.width()).map(|b| b / large as u32).filter(|&v| v > 1).collect();
    let written = as_written(nest, root);
    // Baseline: what vectorizing innermost loops alone gives.
    let alone = {
        let bans = banned(nest, deps, &written, &vfs, None);
        Search::new(e, deps, vec![vec![1]; nest.loops.len()], &vfs, bans).run(&written).0
    };
    // How many iterations of each loop could run together, if that loop alone was widened.
    let mut wide = vec![vec![1u32]; nest.loops.len()];
    let high = heights(nest);
    for l in 0..nest.loops.len() as u32 {
        let lp = &nest.loops[l as usize];
        if high[l as usize] >= MAX_BAND {
            continue;
        }
        let holds: Vec<u32> = (0..nest.loops.len() as u32).filter(|&c| c != l && chain(nest, c).contains(&l)).collect();
        // Loops inside must run as many times for all copies, and recurrences go through them in order.
        let uniform = holds.iter().all(|&c| nest.loops[c as usize].depends >> l & 1 == 0);
        if !uniform || lp.recs.iter().any(|r| !r.last) {
            continue;
        }
        let max = lp.trip.exact.map_or(16, |n| n.min(16)) as u32;
        for w in [2, 3, 4, 6, 8, 12, 16] {
            if w <= max && (w <= 4 || w == 6 || vfs.iter().any(|v| w % v == 0)) {
                wide[l as usize].push(w);
            }
        }
    }
    let mut found: Vec<(f64, SLoop)> = Vec::new();
    let mut orders: Vec<(Vec<u32>, SLoop)> = vec![(Vec::new(), written.clone())];
    for l in 0..nest.loops.len() as u32 {
        if nest.loops[l as usize].items.iter().any(|i| matches!(i, Item::Loop(_))) {
            continue;
        }
        let mut b = band(nest, deps, l);
        if b.len() > MAX_BAND {
            b.drain(..b.len() - MAX_BAND);
        }
        if b.len() < 2 {
            continue;
        }
        let edges = !nest.loops[b[0] as usize].before.is_empty() || !nest.loops[b[0] as usize].after.is_empty();
        for p in permutations(&b) {
            if counts_ok(nest, &p) && !(edges && p[0] != b[0]) {
                orders.push((p.clone(), reorder(nest, root, &b, &p)));
            }
        }
    }
    // Innermost loops that do several unrelated things can do them one after the other: each can then have its own lanes.
    let cut: Vec<_> = orders.iter().filter_map(|(p, o)| cut_leaves(nest, deps, o).map(|c| (p.clone(), c))).collect();
    orders.extend(cut);
    for (_, o) in orders {
        // Widening a loop needs its order to allow it: checked one loop at a time first, to try fewer things.
        if !deps.legal(nest, std::slice::from_ref(&Sched::Loop(o.clone()))) {
            continue;
        }
        let mut widths = wide.clone();
        for l in 0..widths.len() {
            let fine = |&w: &u32| {
                let mut s = o.clone();
                widen(&mut s, l as u32, w);
                deps.legal(nest, std::slice::from_ref(&Sched::Loop(s)))
            };
            // More iterations together only bring more accesses together: the widest first, which is often fine or often not even two.
            if !widths[l].last().is_none_or(|w| *w == 1 || fine(w)) {
                let n = 1 + widths[l][1..].iter().take_while(|w| fine(w)).count();
                widths[l].truncate(n);
            }
        }
        let bans = banned(nest, deps, &o, &vfs, Some(&widths));
        let s = Search::new(e, deps, widths, &vfs, bans);
        let b = s.run(&o);
        if std::env::var_os("ZEUS_NEST_DUMP").is_some() {
            eprintln!("  try {:.0}: {} bans {:?}", b.0, show(&b.1), s.bans);
        }
        found.push(b);
    }
    found.sort_by(|a, b| a.0.total_cmp(&b.0));
    for (t, s) in found {
        if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
            eprintln!("  nest: {:.0} cycles, {alone:.0} by innermost loops alone: {}", t, show(&s));
        }
        if t > alone * 0.8 || t >= IMPOSSIBLE {
            break;
        }
        if deps.legal(nest, std::slice::from_ref(&Sched::Loop(s.clone()))) {
            return Some(Choice { alone, best: Some((s, t)) });
        }
        crate::leaf::why("nest: not legal");
    }
    Some(Choice { alone, best: None })
}

/// Lanes that the dependences rule out, for each piece of code taken alone. `widths`: what is tried of each loop; None: innermost loops
/// alone.
fn banned(nest: &Nest, deps: &Deps, s: &SLoop, vfs: &[u32], widths: Option<&[Vec<u32>]>) -> Vec<(u32, u32, u32)> {
    fn walk(s: &SLoop, path: &mut Vec<u32>, out: &mut Vec<(u32, bool, bool, Vec<u32>)>) {
        if !s.before.is_empty() || !s.after.is_empty() {
            out.push((s.key(), true, false, path.clone()));
        }
        path.push(s.l);
        let leaf = !s.body.iter().any(|b| matches!(b, Sched::Loop(_)));
        out.push((s.key(), false, leaf, path.clone()));
        for b in &s.body {
            if let Sched::Loop(c) = b {
                walk(c, path, out);
            }
        }
        path.pop();
    }
    fn lanes(s: &mut SLoop, l: u32, edge: bool, v: u32, vf: u32) {
        if s.key() == l {
            if edge { s.edge = (v, vf) } else { (s.vloop, s.vf) = (v, vf) }
        }
        for b in &mut s.body {
            if let Sched::Loop(c) = b {
                lanes(c, l, edge, v, vf);
            }
        }
    }
    let mut places = Vec::new();
    walk(s, &mut Vec::new(), &mut places);
    let mut out = Vec::new();
    for (l, edge, leaf, path) in places {
        for &v in &path {
            // An innermost loop is always tried by lanes of its own.
            let own = leaf && v == l & 255;
            if widths.is_none() && !own {
                continue;
            }
            // More lanes than what is already too many are too many as well: the most first.
            let tag = if edge { EDGE + l } else { l };
            let mut fine = false;
            for &vf in vfs.iter().rev() {
                // Nobody will ask when the loop is never that wide.
                if !own && widths.is_some_and(|w| w[v as usize].iter().all(|w| w % vf != 0)) {
                    continue;
                }
                let mut t = s.clone();
                widen(&mut t, v, vf);
                lanes(&mut t, l, edge, v, vf);
                fine = fine || deps.legal(nest, std::slice::from_ref(&Sched::Loop(t)));
                if !fine {
                    out.push((tag, v, vf));
                }
            }
        }
    }
    out
}

/// The schedule with its innermost loops cut into independent parts, if some have several.
fn cut_leaves(nest: &Nest, deps: &Deps, s: &SLoop) -> Option<SLoop> {
    let mut out = s.clone();
    let mut any = false;
    let mut body = Vec::new();
    for b in &s.body {
        match b {
            Sched::Nodes(_) => body.push(b.clone()),
            Sched::Loop(c) if !c.body.iter().any(|b| matches!(b, Sched::Loop(_))) => {
                let parts = cut(nest, deps, c);
                any |= parts.len() > 1;
                body.extend(parts.into_iter().map(Sched::Loop));
            }
            Sched::Loop(c) => match cut_leaves(nest, deps, c) {
                Some(n) => {
                    any = true;
                    body.push(Sched::Loop(n));
                }
                None => body.push(b.clone()),
            },
        }
    }
    out.body = body;
    any.then_some(out)
}
fn cut(nest: &Nest, deps: &Deps, s: &SLoop) -> Vec<SLoop> {
    let whole = vec![s.clone()];
    let [Sched::Nodes(nodes)] = &s.body[..] else { return whole };
    let lp = &nest.loops[s.l as usize];
    if !s.before.is_empty() || !s.after.is_empty() || !lp.trip.nonzero || lp.recs.len() > 16 {
        return whole;
    }
    // What the loop is for: stores and recurrences, with the loads each one needs.
    let mut sinks: Vec<(Option<u32>, u32, Vec<u32>, Vec<u32>)> = Vec::new();
    let needs = |roots: Vec<R>| {
        let (mut todo, mut seen, mut loads, mut recs) = (roots, Vec::new(), Vec::new(), Vec::new());
        while let Some(r) = todo.pop() {
            let Some(n) = nest.node(r) else { continue };
            if seen.contains(&r) {
                continue;
            }
            seen.push(r);
            match n.kind {
                Kind::Rec if n.args[1] == s.l => recs.push(n.args[0]),
                Kind::Load if nodes.contains(&r) => {
                    loads.push(r);
                    todo.push(n.pred);
                    todo.extend(&nest.poly_nodes[n.poly as usize]);
                }
                Kind::Op => {
                    todo.extend(n.args);
                    todo.push(n.pred);
                }
                Kind::Affine => todo.extend(&nest.poly_nodes[n.poly as usize]),
                _ => {}
            }
        }
        (loads, recs)
    };
    for &id in nodes {
        let n = &nest.nodes[id as usize];
        if n.kind == Kind::Store {
            let mut roots = vec![n.args[0], n.pred];
            roots.extend(&nest.poly_nodes[n.poly as usize]);
            let (loads, recs) = needs(roots);
            sinks.push((Some(id), 0, loads, recs));
        }
    }
    for (k, r) in lp.recs.iter().enumerate() {
        let (loads, mut recs) = needs(vec![r.next]);
        recs.push(k as u32);
        sinks.push((None, 1 << k, loads, recs));
    }
    if sinks.len() < 2 {
        return whole;
    }
    // Those that share a recurrence or may touch the same memory stay together.
    let mut group: Vec<usize> = (0..sinks.len()).collect();
    for i in 0..sinks.len() {
        for j in 0..i {
            let (a, b) = (&sinks[i], &sinks[j]);
            let touch = |x: Option<u32>, y: &Vec<u32>, z: Option<u32>| {
                x.is_some_and(|x| y.iter().chain(z.iter()).any(|&l| deps.may_meet(x, l)))
            };
            if a.3.iter().any(|r| b.3.contains(r)) || touch(a.0, &b.2, b.0) || touch(b.0, &a.2, a.0) {
                let (from, to) = (group[i], group[j]);
                group.iter_mut().filter(|g| **g == from).for_each(|g| *g = to);
            }
        }
    }
    let mut out: Vec<SLoop> = Vec::new();
    for g in 0..sinks.len() {
        let mine: Vec<usize> = (0..sinks.len()).filter(|&i| group[i] == g).collect();
        if mine.is_empty() {
            continue;
        }
        let keep: Vec<u32> = nodes
            .iter()
            .copied()
            .filter(|n| mine.iter().any(|&i| sinks[i].0 == Some(*n) || sinks[i].2.contains(n)))
            .collect();
        let recs = mine.iter().fold(0, |m, &i| m | sinks[i].1);
        out.push(SLoop { body: vec![Sched::Nodes(keep)], recs, part: out.len() as u32, ..s.clone() });
    }
    out
}

fn widen(s: &mut SLoop, l: u32, w: u32) {
    if s.l == l {
        s.width = w;
    }
    for b in &mut s.body {
        if let Sched::Loop(c) = b {
            widen(c, l, w);
        }
    }
}

pub fn show(s: &SLoop) -> String {
    let mut t = format!("L{}", s.l);
    if s.width > 1 {
        t += &format!("x{}", s.width);
    }
    if s.vf > 1 {
        t += &format!("(lanes of L{} by {})", s.vloop, s.vf);
    }
    if s.edge.1 > 1 {
        t += &format!("(around: L{} by {})", s.edge.0, s.edge.1);
    } else if !s.before.is_empty() || !s.after.is_empty() {
        t += "(around)";
    }
    let inner: Vec<String> = s.body.iter().map(|b| if let Sched::Loop(c) = b { show(c) } else { "..".into() }).collect();
    if inner.iter().any(|x| x != "..") {
        t += &format!(" {{ {} }}", inner.join(" "));
    }
    t
}


/// Loads that nothing in the nest writes to, and the loops in which their address moves.
pub fn calm(f: &Func, nest: &Nest, polys: &Polys, cost: Cost, deps: &Deps) -> Vec<(u32, u32)> {
    let e = Estimator::new(f, nest, polys, cost, deps);
    e.moves
        .walks
        .iter()
        .filter(|w| w.calm)
        .map(|w| {
            let n = &nest.nodes[w.node as usize];
            let mut own = w.steps.iter().enumerate().fold(0, |m, (l, s)| if *s == Some(0) { m } else { m | 1 << l });
            // Not read at all when a loop around it does not run: it cannot leave that loop.
            for l in chain(nest, n.home) {
                if !nest.loops[l as usize].trip.nonzero || nest.loops[l as usize].pred != NOR {
                    own |= 1 << l;
                }
            }
            (w.node, nest.poly_nodes[n.poly as usize].iter().fold(own, |m, &a| m | nest.nodes[a as usize].vary))
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn code_around_loops_has_lanes_too() {
        let one = |l, width, vloop, vf, edge, body| SLoop {
            l,
            width,
            vloop,
            vf,
            body,
            before: vec![0],
            after: Vec::new(),
            edge,
            recs: !0,
            part: 0,
        };
        // The code of loop 0 goes by 2, what is around loop 1 by 4: turns of 2 iterations would write two too many.
        let inner = one(1, 8, 1, 8, (0, 4), vec![Sched::Nodes(vec![1])]);
        let outer = one(0, 8, 0, 2, (u32::MAX, 1), vec![Sched::Nodes(vec![2]), Sched::Loop(inner)]);
        assert_eq!((lanes_along(&outer, 0), lanes_along(&outer, 1)), (4, 8));
        let picks = [Pick { key: 0, width: 8, vloop: 0, vf: 2, edge: (u32::MAX, 1) }, Pick { key: 1, width: 8, vloop: 1, vf: 8, edge: (0, 4) }];
        assert_eq!((lanes(&outer, &picks, 0, 0), lanes(&outer, &picks, 1, 0)), (4, 1));
    }

    #[test]
    fn costs_are_kept_by_width_whatever_the_order() {
        let a = Open::default().with(2, 1).with(0, 4).with(1, 128).with(3, 1);
        let b = Open::default().with(1, 128).with(0, 4).with(3, 1);
        assert_eq!(a.pack(0, 4), b.pack(0, 4));
        assert_ne!(a.pack(0, 4), a.pack(0, 2));
        assert_ne!(a.pack(0, 4), a.with(1, 1).pack(0, 4));
        assert_eq!(a.with(5, 2).with(6, 2).pack(0, 4), None);
    }
}
