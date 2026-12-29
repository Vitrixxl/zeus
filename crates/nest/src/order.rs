//! Dependences of a whole nest, and whether another order of its iterations respects them.
use crate::facts::Facts;
use crate::leaf::atom_nodes;
use crate::lift::{Item, Kind, Nest};
use crate::mem::Mem;
use crate::poly::{Atom, Mono, Poly, Polys};
use crate::system::{FAR, System};
use std::cell::{Cell, RefCell};
use zeus_ir::util::Map;
use zeus_ir::{Ctx, Func, Op, Val};

/// A schedule: loops of the nest, in any order, several iterations at a time.
#[derive(Clone, Debug)]
pub enum Sched {
    /// Loads and stores in program order, with the other nodes of that place.
    Nodes(Vec<u32>),
    Loop(SLoop),
}

#[derive(Clone, Debug)]
pub struct SLoop {
    pub l: u32,
    /// Iterations that run together.
    pub width: u32,
    /// Loop of which iterations become vector lanes in here (innermost loops only), and lanes.
    pub vloop: u32,
    pub vf: u32,
    pub body: Vec<Sched>,
    /// Made before and after it, once, if it runs; and in which lanes.
    pub before: Vec<u32>,
    pub after: Vec<u32>,
    pub edge: (u32, u32),
    /// Recurrences it takes care of, by bit: a loop can be cut in several.
    pub recs: u32,
    /// Which piece of it this is.
    pub part: u32,
}

impl SLoop {
    pub fn key(&self) -> u32 {
        self.l | self.part << 8
    }
}

#[derive(Copy, Clone, Debug, PartialEq)]
pub enum Step {
    /// Rank among the parts of a body.
    At(u32),
    In { l: u32, width: u32 },
    /// Rank in a piece of straight code. The iterations that run together follow each other there, one copy of the code after the
    /// other, but for the `vf` lanes along `vloop`: each operation does them all at once.
    Last { rank: u32, vloop: u32, vf: u32 },
}

/// Distance along one dimension of an array: this many bytes, times a product of values from outside.
#[derive(Clone, Debug, PartialEq)]
struct Unit {
    mono: Mono,
    bytes: i64,
}

/// Position along one dimension: `Σ loops + Σ outside values + k`.
#[derive(Clone, Debug, Default)]
struct Sub {
    loops: Vec<(u32, i64)>,
    outside: Vec<(u32, i64)>,
    k: i64,
}

pub struct MemRef {
    pub node: u32,
    pub write: bool,
    pub size: i64,
    pub ptr: Val,
    pub src: Val,
    /// Loops around it, outermost first, and its rank among the items of each.
    pub path: Vec<(u32, u32)>,
    /// The pointer everything starts from; None when there is no single one.
    pub base: Option<u32>,
    /// None: an address we cannot follow.
    subs: Option<Vec<Sub>>,
}

/// One pair that may touch the same place, `a` before `b` in program order when all their common loops are at the same iteration.
struct Pair {
    a: usize,
    b: usize,
    /// None: any two instances may meet.
    system: Option<System>,
    common: Vec<u32>,
    /// Ways the program may have them in one order: bit `i` when the common loops up to `i` stand still and loop `i` goes forward (bit
    /// `common.len()`: all stand still). First from `a` to `b`, then from `b` to `a`. Found when first asked for.
    cases: Cell<Option<[u16; 2]>>,
}

/// Distances between two instances along their common loops, outermost first: bounds, both included.
type Gap = [(i64, i64); MAX_DEPTH];
const ANY: Gap = [(-FAR, FAR); MAX_DEPTH];

pub struct Deps {
    pub refs: Vec<MemRef>,
    /// Those that may meet at some iterations.
    pairs: Vec<Pair>,
    /// Different pointers that must be found apart at run time: pairs of base atoms.
    pub apart: Vec<(u32, u32)>,
    /// `lo <= hi` (signed), to be true at run time.
    pub assume: Vec<(Poly, Poly)>,
    /// Loops: at most this many iterations.
    pub most: Vec<i64>,
    /// By node: 1 + its number in `refs`.
    at: Vec<u32>,
    /// Answers given on a pair and distances ([`pack`]): the same ones come back for every schedule that is tried.
    known: RefCell<Map<(u32, u128), bool>>,
    /// Systems solved so far to judge schedules.
    pub solved: Cell<u32>,
}

const MAX_REFS: usize = 60;
/// Loops one inside the other. The ones inside a deeper nest are tried alone.
pub const MAX_DEPTH: usize = 8;
/// Systems solved for one nest. Past that no schedule is legal any more: what was found before stands. The bench needs 700 at most.
const MAX_SOLVED: u32 = 2000;

/// `gap` in a few bytes, or None when it does not fit. Bounds that say nothing more than the loops do are all one.
fn pack(gap: &Gap, n: usize, most: impl Fn(usize) -> i64) -> Option<u128> {
    let mut key = 0;
    for (i, &(lo, hi)) in gap[..n].iter().enumerate() {
        let far = most(i) - 1;
        let lo = if lo <= -far { i8::MIN } else { i8::try_from(lo).ok().filter(|&x| x != i8::MIN)? };
        let hi = if hi >= far { i8::MAX } else { i8::try_from(hi).ok().filter(|&x| x != i8::MAX)? };
        key = key << 16 | (lo as u8 as u128) << 8 | hi as u8 as u128;
    }
    Some(key)
}

/// The loops around each loop, outermost first.
pub fn chain(nest: &Nest, mut l: u32) -> Vec<u32> {
    let mut c = Vec::new();
    while l != u32::MAX {
        c.push(l);
        l = nest.loops[l as usize].parent;
    }
    c.reverse();
    c
}

/// Rank of each node and loop in the items of its loop.
fn ranks(nest: &Nest) -> (Vec<u32>, Vec<u32>) {
    let (mut nodes, mut loops) = (vec![0; nest.nodes.len()], vec![0; nest.loops.len()]);
    for l in &nest.loops {
        let mut i = 0;
        let mut next = || {
            i += 1;
            i
        };
        for it in &l.items {
            match *it {
                Item::Node(n) => nodes[n as usize] = next(),
                Item::Loop(c) => {
                    nest.loops[c as usize].before.iter().for_each(|&n| nodes[n as usize] = next());
                    loops[c as usize] = next();
                    nest.loops[c as usize].after.iter().for_each(|&n| nodes[n as usize] = next());
                }
            }
        }
    }
    (nodes, loops)
}

pub struct Bounds<'a> {
    pub nest: &'a Nest,
    pub polys: &'a Polys,
}

impl Bounds<'_> {
    /// Largest (or smallest) value of `p` over the iterations of the nest, as a polynomial of outside values. Counters are
    /// replaced from the innermost loop outwards by one of their ends.
    pub fn extreme(&self, p: &Poly, largest: bool) -> Option<Poly> {
        let mut p = p.clone();
        for l in (0..self.nest.loops.len()).rev() {
            let lp = &self.nest.loops[l];
            if !p.has(lp.atom) {
                continue;
            }
            let (c, r) = p.split(lp.atom)?;
            // Only numbers have a sign we know.
            let c = c.as_const()?;
            p = if (c > 0) == largest {
                let last = self.last(l)?;
                r.add_scaled(&last, c)
            } else {
                r
            };
        }
        // Counts may depend on values made in the nest.
        atom_nodes(self.nest, self.polys, &p).is_empty().then_some(p)
    }
    /// Counter of the last iteration, when it is a sum. (Rounded up when the count is a quotient.)
    fn last(&self, l: usize) -> Option<Poly> {
        let t = &self.nest.loops[l].trip;
        if t.den == 1 {
            return Some(t.num.offset(-1));
        }
        t.num.as_const().map(|n| Poly::konst((n as u64).div_ceil(t.den as u64) as i64 - 1))
    }
}

impl Deps {
    /// None when the nest is too big, or has accesses nothing can be said about.
    pub fn new(ctx: &Ctx, f: &Func, nest: &Nest, polys: &Polys, mem: &mut Mem, facts: &Facts) -> Option<Deps> {
        if (0..nest.loops.len()).any(|l| chain(nest, l as u32).len() > MAX_DEPTH) {
            return None;
        }
        let (rank, loop_rank) = ranks(nest);
        let bounds = Bounds { nest, polys };
        let mut d = Deps {
            refs: Vec::new(),
            pairs: Vec::new(),
            apart: Vec::new(),
            assume: Vec::new(),
            most: Vec::new(),
            at: vec![0; nest.nodes.len()],
            known: RefCell::default(),
            solved: Cell::default(),
        };
        for l in &nest.loops {
            let m = l.trip.exact.map(|n| n as i64).or_else(|| {
                let n = bounds.extreme(&l.trip.num, true)?.as_const()?;
                Some((n.max(0) as u64).div_ceil(l.trip.den as u64) as i64)
            });
            d.most.push(m.unwrap_or(FAR).min(FAR));
        }
        for (id, n) in nest.nodes.iter().enumerate() {
            if !matches!(n.kind, Kind::Load | Kind::Store) {
                continue;
            }
            if d.refs.len() == MAX_REFS {
                return None;
            }
            let i = f.inst(n.src);
            let mut path = Vec::new();
            let around = chain(nest, n.home);
            for (k, &l) in around.iter().enumerate() {
                path.push((l, around.get(k + 1).map_or(rank[id], |&c| loop_rank[c as usize])));
            }
            d.at[id] = d.refs.len() as u32 + 1;
            d.refs.push(MemRef {
                node: id as u32,
                write: n.kind == Kind::Store,
                size: n.ty.store_bytes() as i64,
                ptr: if i.op == Op::Load { i.va() } else { i.vb() },
                src: n.src,
                path,
                base: crate::mem::base_atom(f, polys, nest.poly(n)),
                subs: None,
            });
        }
        d.subscripts(f, nest, polys, facts);
        // Pointers of which everything that is accessed can be bounded before the nest.
        let bounded = |base: u32| {
            d.refs.iter().filter(|r| r.base == Some(base)).all(|r| {
                let p = nest.poly(&nest.nodes[r.node as usize]);
                atom_nodes(nest, polys, p).is_empty() && bounds.extreme(p, true).is_some() && bounds.extreme(p, false).is_some()
            })
        };
        let mut bases: Vec<u32> = d.refs.iter().filter_map(|r| r.base).collect();
        bases.sort_unstable();
        bases.dedup();
        bases.retain(|&b| bounded(b));
        for a in 0..d.refs.len() {
            for b in a..d.refs.len() {
                let (x, y) = (&d.refs[a], &d.refs[b]);
                if !x.write && !y.write {
                    continue;
                }
                if x.base.is_none() || y.base.is_none() || x.base != y.base {
                    if mem.distinct(ctx, f, x.ptr, y.ptr) || !crate::dep::may_overlap(ctx, f, nest.scoped, x.src, y.src) {
                        continue;
                    }
                    if let (Some(p), Some(q)) = (x.base, y.base)
                        && p != q
                    {
                        if bases.contains(&p) && bases.contains(&q) {
                            let pair = (p.min(q), p.max(q));
                            if !d.apart.contains(&pair) {
                                d.apart.push(pair);
                            }
                            continue;
                        }
                    }
                    d.add(nest, a, b, None);
                    continue;
                }
                let system = d.system(nest, polys, a, b, &d.common(a, b));
                d.add(nest, a, b, system);
            }
        }
        (d.apart.len() <= 16).then_some(d)
    }

    /// Notes a pair, unless it never meets: every pair of the list may.
    fn add(&mut self, nest: &Nest, a: usize, b: usize, system: Option<System>) {
        let p = Pair { a, b, system, common: self.common(a, b), cases: Cell::default() };
        if self.meets(&p, &ANY, nest.loops.len() as u32, false, &mut Vec::new()) {
            self.pairs.push(p);
        }
    }
    fn cases(&self, pair: usize, n: u32, scratch: &mut Vec<(i64, i64)>) -> [u16; 2] {
        let p = &self.pairs[pair];
        if let Some(c) = p.cases.get() {
            return c;
        }
        let deep = p.common.len();
        let mut cases = [0; 2];
        for (side, swapped) in [(0, false), (1, true)] {
            for i in 0..=deep {
                let possible = i < deep || p.a != p.b && self.textual(p) != swapped;
                cases[side] |= ((possible && self.may(pair, &case(i, deep), n, swapped, scratch)) as u16) << i;
            }
        }
        p.cases.set(Some(cases));
        cases
    }
    /// Can the two accesses of this pair touch the same place this far apart? `swapped`: distances go from `b` to `a`.
    fn meets(&self, p: &Pair, gap: &Gap, n: u32, swapped: bool, scratch: &mut Vec<(i64, i64)>) -> bool {
        if gap[..p.common.len()].iter().any(|g| g.0 > g.1) {
            return false;
        }
        let Some(s) = &p.system else { return true };
        let mut extra = [(0, 0, 0); MAX_DEPTH];
        for (x, (&l, &(lo, hi))) in extra.iter_mut().zip(p.common.iter().zip(gap)) {
            *x = if swapped { (n + l, -hi, -lo) } else { (n + l, lo, hi) };
        }
        s.feasible(&extra[..p.common.len()], scratch)
    }
    /// Same thing, for a pair of the list, remembering the answers. When too many were asked for: yes.
    fn may(&self, i: usize, gap: &Gap, n: u32, swapped: bool, scratch: &mut Vec<(i64, i64)>) -> bool {
        let p = &self.pairs[i];
        if p.system.is_none() {
            return self.meets(p, gap, n, swapped, scratch);
        }
        let key = pack(gap, p.common.len(), |k| self.most[p.common[k] as usize]).map(|k| ((i as u32) << 1 | swapped as u32, k));
        if let Some(yes) = key.as_ref().and_then(|k| self.known.borrow().get(k).copied()) {
            return yes;
        }
        if self.solved.get() >= MAX_SOLVED {
            return true;
        }
        self.solved.set(self.solved.get() + 1);
        let yes = self.meets(p, gap, n, swapped, scratch);
        if let Some(k) = key {
            self.known.borrow_mut().insert(k, yes);
        }
        yes
    }

    fn common(&self, a: usize, b: usize) -> Vec<u32> {
        let (x, y) = (&self.refs[a].path, &self.refs[b].path);
        x.iter().zip(y).take_while(|(p, q)| p.0 == q.0).map(|(p, _)| p.0).collect()
    }

    /// Splits addresses into one position per array dimension, for all accesses from one pointer at once.
    fn subscripts(&mut self, f: &Func, nest: &Nest, polys: &Polys, facts: &Facts) {
        let mut bases: Vec<u32> = self.refs.iter().filter_map(|r| r.base).collect();
        bases.sort_unstable();
        bases.dedup();
        for base in bases {
            let members: Vec<usize> = (0..self.refs.len()).filter(|&i| self.refs[i].base == Some(base)).collect();
            if !members.iter().any(|&i| self.refs[i].write) {
                continue;
            }
            self.group(f, nest, polys, facts, base, &members);
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn group(&mut self, f: &Func, nest: &Nest, polys: &Polys, facts: &Facts, base: u32, members: &[usize]) {
        let counter = |a: u32| nest.loops.iter().position(|l| l.atom == a).map(|l| l as u32);
        // Terms as (outside product, loop or none, coefficient).
        let mut all: Vec<(usize, Vec<(Mono, Option<u32>, i64)>, i64)> = Vec::new();
        for &m in members {
            let p = nest.poly(&nest.nodes[self.refs[m].node as usize]);
            if !atom_nodes(nest, polys, p).is_empty() {
                return;
            }
            let mut terms = Vec::new();
            for &(mono, c) in &p.terms {
                if mono == [base, 0, 0, 0] {
                    continue;
                }
                let mut out = [0; 4];
                let (mut n, mut l) = (0, None);
                for a in mono.into_iter().filter(|&a| a != 0) {
                    match counter(a) {
                        Some(x) if l.is_none() => l = Some(x),
                        Some(_) => return,
                        None => {
                            out[n] = a;
                            n += 1;
                        }
                    }
                }
                terms.push((out, l, c));
            }
            all.push((m, terms, p.k));
        }
        // Products that step along a dimension: those that multiply a counter.
        let mut monos: Vec<Mono> = all.iter().flat_map(|a| a.1.iter().filter(|t| t.1.is_some()).map(|t| t.0)).collect();
        monos.push([0; 4]);
        monos.sort_unstable_by_key(|m| (std::cmp::Reverse(m.iter().filter(|&&a| a != 0).count()), *m));
        monos.dedup();
        let mut units: Vec<Unit> = Vec::new();
        for &mono in &monos {
            let mut steps: Vec<i64> =
                all.iter().flat_map(|a| a.1.iter().filter(|t| t.0 == mono && t.1.is_some()).map(|t| t.2.abs())).collect();
            steps.sort_unstable();
            steps.dedup();
            let mut basis: Vec<i64> = Vec::new();
            for s in steps {
                let mut rest = s;
                for &b in basis.iter().rev() {
                    if rest / b <= 16 {
                        rest %= b;
                    }
                }
                if rest != 0 || basis.is_empty() {
                    if basis.last().is_some_and(|b| s % b != 0) {
                        // Strides that do not nest: one dimension with the finest step.
                        continue;
                    }
                    basis.push(s);
                }
            }
            if mono == [0; 4] && basis.is_empty() {
                basis.push(1);
            }
            units.extend(basis.into_iter().rev().map(|bytes| Unit { mono, bytes }));
        }
        // Everything in units. The finest one is counted in bytes.
        let last = units.len() - 1;
        let mut subs: Vec<Vec<Sub>> = Vec::new();
        for (_, terms, k) in &all {
            let mut s = vec![Sub::default(); units.len()];
            for &(mono, l, c) in terms {
                let mut rest = c;
                let mut placed = false;
                for (u, unit) in units.iter().enumerate() {
                    if unit.mono != mono {
                        continue;
                    }
                    let fine = u == last || units[u + 1].mono != mono;
                    let step = if u == last { 1 } else { unit.bytes };
                    // Nearest multiple: 8n + 8 is one row and one column.
                    let q = if fine && u != last && rest % step != 0 { return } else if u == last { rest } else { rest / step };
                    rest -= q * step;
                    if q != 0 {
                        match l {
                            Some(l) => s[u].loops.push((l, q)),
                            None => match mono {
                                // `8n` alone is a constant number of rows.
                                m if m[0] != 0 => s[u].k += q,
                                _ => {}
                            },
                        }
                    }
                    placed = true;
                }
                if !placed {
                    // A product without a counter: goes to the finest dimension if it is a plain value there.
                    if mono[1] != 0 || l.is_some() {
                        return;
                    }
                    s[last].outside.push((mono[0], c));
                }
            }
            // The constant: rounded down in each dimension, so that what is left is positive.
            let mut rest = *k;
            for (u, unit) in units.iter().enumerate() {
                if unit.mono != [0; 4] {
                    continue;
                }
                if u == last {
                    s[u].k += rest;
                } else {
                    let q = rest.div_euclid(unit.bytes);
                    s[u].k += q;
                    rest -= q * unit.bytes;
                }
            }
            subs.push(s);
        }
        // Each finer position must stay inside one step of the next coarser one, or rows would overlap.
        let bounds = Bounds { nest, polys };
        let mut assume = Vec::new();
        if units.len() > 1 {
            for (i, s) in subs.iter().enumerate() {
                let size = self.refs[all[i].0].size;
                // From the finest up: the sum of everything finer than unit u, in bytes.
                let mut fine = Poly::default();
                for u in (1..units.len()).rev() {
                    let step = if u == last { 1 } else { units[u].bytes };
                    let mut p = Poly::konst(s[u].k);
                    for &(l, c) in &s[u].loops {
                        p = p.add_scaled(&Poly::atom(nest.loops[l as usize].atom), c);
                    }
                    for &(a, c) in &s[u].outside {
                        p = p.add_scaled(&Poly::atom(a), c);
                    }
                    let one = Poly { k: 0, terms: vec![(units[u].mono, 1)] };
                    let scaled = if units[u].mono == [0; 4] { p.scale(step) } else { match p.mul(&one) { Some(x) => x.scale(step), None => return } };
                    fine = fine.add(&scaled);
                    let above = &units[u - 1];
                    let room = if above.mono == [0; 4] { Poly::konst(above.bytes) } else { Poly { k: 0, terms: vec![(above.mono, above.bytes)] } };
                    // Within one dimension: compare positions divided by the common step when both are symbolic.
                    let (Some(lo), Some(hi)) = (bounds.extreme(&fine, false), bounds.extreme(&fine, true)) else { return };
                    for (a, b) in [(Poly::konst(0), lo), (hi.offset(size), room)] {
                        if !facts.prove(f, polys, true, &a, &b, false) && !self.surely(f, polys, facts, &a, &b) {
                            if a.as_const().is_some() && b.as_const().is_some() {
                                return;
                            }
                            assume.push((a, b));
                        }
                    }
                }
            }
        }
        for a in assume {
            if !self.assume.contains(&a) {
                self.assume.push(a);
            }
        }
        for ((m, ..), s) in all.iter().zip(subs) {
            self.refs[*m].subs = Some(s);
        }
    }
    /// `a <= b` where the difference is a sum of things known to be positive.
    fn surely(&self, f: &Func, polys: &Polys, facts: &Facts, a: &Poly, b: &Poly) -> bool {
        let d = b.sub(a);
        d.k >= 0
            && d.terms.iter().all(|&(m, c)| {
                c > 0 && m[1] == 0 && matches!(polys.kind(m[0]), Atom::Val(..)) && {
                    let x = Poly::atom(m[0]);
                    facts.prove(f, polys, true, &Poly::konst(0), &x, false)
                }
            })
    }

    /// Conditions under which `a` and `b` touch the same bytes. Variables: counters of `a`, then for each loop of `b` the
    /// distance to the counter of `a` (common loops) or the counter itself.
    fn system(&self, nest: &Nest, polys: &Polys, a: usize, b: usize, common: &[u32]) -> Option<System> {
        let (x, y) = (&self.refs[a], &self.refs[b]);
        let (sx, sy) = (x.subs.as_ref()?, y.subs.as_ref()?);
        let n = nest.loops.len() as u32;
        let mut s = System::default();
        let most = |l: u32| self.most[l as usize];
        s.vars = (0..n).map(|l| (0, if most(l) >= FAR { FAR } else { most(l) - 1 })).collect();
        s.vars.extend((0..n).map(|l| {
            let m = if most(l) >= FAR { FAR } else { most(l) - 1 };
            if common.contains(&l) { (-m, m) } else { (0, m) }
        }));
        let mut outside: Vec<u32> = Vec::new();
        let mut place = |s: &mut System, atom: u32| {
            let i = outside.iter().position(|&o| o == atom).unwrap_or_else(|| {
                outside.push(atom);
                s.vars.push((-FAR, FAR));
                outside.len() - 1
            });
            2 * n + i as u32
        };
        // Counter of `b` in the variables above, times c.
        let of_b = |l: u32, c: i64, out: &mut Vec<(u32, i64)>| {
            if common.contains(&l) {
                out.push((l, c));
            }
            out.push((n + l, c));
        };
        let last = sx.len() - 1;
        for (u, (p, q)) in sx.iter().zip(sy).enumerate() {
            let mut t: Vec<(u32, i64)> = p.loops.clone();
            for &(l, c) in &q.loops {
                of_b(l, -c, &mut t);
            }
            for &(o, c) in &p.outside {
                let v = place(&mut s, o);
                t.push((v, c));
            }
            for &(o, c) in &q.outside {
                let v = place(&mut s, o);
                t.push((v, -c));
            }
            let k = p.k - q.k;
            let (lo, hi) = if u == last { (1 - x.size, y.size - 1) } else { (0, 0) };
            s.add(t, lo - k, hi - k);
        }
        // Counters stay in their loops, also when a count depends on an outer counter; and distances in between.
        for (side, r) in [(0, x), (1, y)] {
            for &(l, _) in &r.path {
                let trip = &nest.loops[l as usize].trip;
                let mut t = Vec::new();
                let count = |v: u32, c: i64, t: &mut Vec<(u32, i64)>| if side == 0 { t.push((v, c)) } else { of_b(v, c, t) };
                // counter * den + 1 <= num
                count(l, trip.den, &mut t);
                let mut linear = true;
                for &(m, c) in &trip.num.terms {
                    if m[1] != 0 {
                        linear = false;
                        break;
                    }
                    match nest.loops.iter().position(|x| x.atom == m[0]) {
                        Some(o) => count(o as u32, -c, &mut t),
                        None if atom_nodes(nest, polys, &Poly::atom(m[0])).is_empty() => {
                            let v = place(&mut s, m[0]);
                            t.push((v, -c));
                        }
                        None => linear = false,
                    }
                }
                if linear {
                    s.add(t, -FAR, trip.num.k - 1);
                }
                if side == 1 && common.contains(&l) {
                    // Counter of `b` in range.
                    let m = most(l);
                    s.add(vec![(l, 1), (n + l, 1)], 0, if m >= FAR { FAR } else { m - 1 });
                }
            }
        }
        Some(s)
    }

    /// Where each access goes in a schedule. An access may be made in more loops than before, or in several places.
    fn places(&self, sched: &[Sched]) -> Vec<Vec<Vec<Step>>> {
        fn walk(d: &Deps, s: &[Sched], (vloop, vf): (u32, u32), at: &mut Vec<Step>, out: &mut Vec<Vec<Vec<Step>>>) {
            let code = |nodes: &[u32], (vloop, vf): (u32, u32), at: &mut Vec<Step>, out: &mut Vec<Vec<Vec<Step>>>| {
                for (j, n) in nodes.iter().enumerate() {
                    if let Some(r) = d.number(*n) {
                        at.push(Step::Last { rank: j as u32, vloop, vf });
                        out[r].push(at.clone());
                        at.pop();
                    }
                }
            };
            for (i, x) in s.iter().enumerate() {
                let i = 3 * i as u32;
                match x {
                    Sched::Nodes(nodes) => {
                        at.push(Step::At(i));
                        code(nodes, (vloop, vf), at, out);
                    }
                    Sched::Loop(l) => {
                        at.push(Step::At(i));
                        code(&l.before, l.edge, at, out);
                        at.pop();
                        at.push(Step::At(i + 2));
                        code(&l.after, l.edge, at, out);
                        at.pop();
                        at.push(Step::At(i + 1));
                        at.push(Step::In { l: l.l, width: l.width });
                        walk(d, &l.body, (l.vloop, l.vf), at, out);
                        at.pop();
                    }
                }
                at.pop();
            }
        }
        let mut out = vec![Vec::new(); self.refs.len()];
        walk(self, sched, (u32::MAX, 1), &mut Vec::new(), &mut out);
        out
    }

    fn number(&self, node: u32) -> Option<usize> {
        (self.at[node as usize] as usize).checked_sub(1)
    }

    /// Does this schedule give every read the value it had, and leave the same memory?
    pub fn legal(&self, nest: &Nest, sched: &[Sched]) -> bool {
        let places = self.places(sched);
        let n = nest.loops.len() as u32;
        let mut scratch = Vec::new();
        for (i, p) in self.pairs.iter().enumerate() {
            for x in &places[p.a] {
                for y in &places[p.b] {
                    // Both orders of the original program.
                    if !self.pair_ok(i, x, y, n, false, &mut scratch) || !self.pair_ok(i, y, x, n, true, &mut scratch) {
                        if std::env::var_os("ZEUS_NEST_DUMP").is_some() {
                            eprintln!("  clash n{} n{} {:?}", self.refs[p.a].node, self.refs[p.b].node, p.system);
                        }
                        return false;
                    }
                }
            }
        }
        true
    }

    /// `first` ran before `second`. `swapped`: `first` is `b` of the pair. Can the new order put `second` first?
    fn pair_ok(&self, pair: usize, first: &[Step], second: &[Step], n: u32, swapped: bool, scratch: &mut Vec<(i64, i64)>) -> bool {
        let p = &self.pairs[pair];
        let deep = p.common.len();
        let rank = |l: u32| p.common.iter().position(|&c| c == l);
        let narrow = |g: &mut (i64, i64), lo: i64, hi: i64| *g = (g.0.max(lo), g.1.min(hi));
        // How the original program had them in that order: some loop went forward, or all stood still and the body did it.
        let cases = self.cases(pair, n, scratch)[swapped as usize];
        for i in (0..=deep).filter(|i| cases >> i & 1 != 0) {
            // How the new one could turn them round.
            let mut gap = case(i, deep);
            for (x, y) in first.iter().zip(second) {
                match (*x, *y) {
                    (Step::At(i), Step::At(j)) if i == j => {}
                    (Step::In { l, width }, Step::In { l: m, .. }) if l == m => {
                        let Some(k) = rank(l) else {
                            // An access repeated in a loop it was not in: in any order.
                            if self.may(pair, &gap, n, swapped, scratch) {
                                return false;
                            }
                            continue;
                        };
                        let was = gap[k];
                        narrow(&mut gap[k], -FAR, -1);
                        if self.may(pair, &gap, n, swapped, scratch) {
                            return false;
                        }
                        gap[k] = was;
                        let w = width as i64 - 1;
                        narrow(&mut gap[k], -w, w);
                    }
                    (Step::Last { rank: i, vloop, vf }, Step::Last { rank: j, .. }) => {
                        // One piece of code: only lanes can be out of order.
                        if j < i {
                            for s in first {
                                if let Step::In { l, .. } = *s
                                    && let Some(k) = rank(l)
                                {
                                    let w = if l == vloop { vf as i64 - 1 } else { 0 };
                                    narrow(&mut gap[k], -w, w);
                                }
                            }
                            if self.may(pair, &gap, n, swapped, scratch) {
                                return false;
                            }
                        }
                    }
                    (Step::At(i), Step::At(j)) if i < j => break,
                    _ => {
                        if self.may(pair, &gap, n, swapped, scratch) {
                            return false;
                        }
                        break;
                    }
                }
            }
        }
        true
    }
    /// Is `a` before `b` in the body of their innermost common loop?
    fn textual(&self, p: &Pair) -> bool {
        let (x, y) = (&self.refs[p.a].path, &self.refs[p.b].path);
        let k = p.common.len();
        if k == 0 {
            return p.a < p.b;
        }
        x[k - 1].1 <= y[k - 1].1
    }

    /// All along loop `m`, is the place this access touches touched by nothing else among `nodes` than accesses of exactly that place?
    pub fn alone(&self, nest: &Nest, node: u32, m: u32, nodes: &[u32]) -> bool {
        let Some(r) = self.number(node) else { return false };
        let same = |a: u32, b: u32| nest.poly(&nest.nodes[a as usize]) == nest.poly(&nest.nodes[b as usize]) && nest.nodes[a as usize].ty == nest.nodes[b as usize].ty;
        let n = nest.loops.len() as u32;
        let mut scratch = Vec::new();
        self.pairs.iter().enumerate().all(|(i, p)| {
            let other = if p.a == r { p.b } else if p.b == r { p.a } else { return true };
            let o = self.refs[other].node;
            if !nodes.contains(&o) || same(o, node) {
                return true;
            }
            // At the same iteration of the loops around `m`.
            let mut gap = ANY;
            for (g, _) in gap.iter_mut().zip(&p.common).filter(|x| *x.1 != m) {
                *g = (0, 0);
            }
            !self.may(i, &gap, n, false, &mut scratch)
        })
    }

    /// Can these two accesses meet at all?
    pub fn may_meet(&self, a: u32, b: u32) -> bool {
        self.pairs.iter().any(|p| {
            let (x, y) = (self.refs[p.a].node, self.refs[p.b].node);
            (x, y) == (a, b) || (y, x) == (a, b)
        })
    }

    /// Can this load be made again in loops that were not around it, or before others? Only if nothing in the nest writes there.
    pub fn untouched(&self, node: u32) -> bool {
        self.number(node).is_some_and(|r| self.pairs.iter().all(|p| p.a != r && p.b != r))
    }
}

/// The first `i` of `deep` loops stand still, and the next one goes forward.
fn case(i: usize, deep: usize) -> Gap {
    let mut gap = ANY;
    gap[..i].fill((0, 0));
    if i < deep {
        gap[i] = (1, FAR);
    }
    gap
}

/// The schedule the program is written in.
pub fn as_written(nest: &Nest, l: u32) -> SLoop {
    let mut body = Vec::new();
    let mut nodes = Vec::new();
    for it in &nest.loops[l as usize].items {
        match *it {
            Item::Node(n) => nodes.push(n),
            Item::Loop(c) => {
                if !nodes.is_empty() {
                    body.push(Sched::Nodes(std::mem::take(&mut nodes)));
                }
                body.push(Sched::Loop(as_written(nest, c)));
            }
        }
    }
    if !nodes.is_empty() {
        body.push(Sched::Nodes(nodes));
    }
    let lp = &nest.loops[l as usize];
    SLoop { l, width: 1, vloop: u32::MAX, vf: 1, body, before: lp.before.clone(), after: lp.after.clone(), edge: (u32::MAX, 1), recs: !0, part: 0 }
}
