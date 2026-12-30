//! From a loop nest in the control-flow graph to a tree of loops around straight-line code.
//!
//! Every loop becomes `for iv in 0..count`, count computed before it; conditions inside a body become predicates and
//! selects. What does not fit (calls, several exits, irreducible flow) is refused, and the nests inside are tried alone.
use crate::facts::{Facts, side};
use crate::mem::{Touch, is_simple, touch};
use crate::poly::{Atom, Ext, Poly, Polys};
use crate::slp::{has_flag, lanewise};
use zeus_ir::util::{Map, Set};
use zeus_ir::{Block, Cfg, Ctx, Dom, FPred, Fl, Func, IPred, Inst, Intrinsic, Loops, Mem as Access, Op, Ty, Val};

/// An operand: a node of the nest, or (with `OUT`) a value made outside of it.
pub type R = u32;
pub const OUT: u32 = 1 << 31;
pub const NOR: R = u32::MAX;

#[inline]
pub fn outer(r: R) -> Option<Val> {
    (r != NOR && r & OUT != 0).then_some(Val(r & !OUT))
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Kind {
    /// The operation `op` on `args`.
    Op,
    /// An integer or a pointer that is `polys[poly]`, cut to the width of its type.
    Affine,
    /// From address `polys[poly]`.
    Load,
    /// `args[0]` to address `polys[poly]`.
    Store,
    /// Value at the start of an iteration of recurrence `args[0]` of loop `args[1]`.
    Rec,
    /// Value of recurrence `args[0]` when loop `args[1]` ends (its initial one when it does not run).
    Out,
}

#[derive(Copy, Clone, Debug)]
pub struct Node {
    pub kind: Kind,
    pub op: Op,
    pub flags: Fl,
    pub sub: u16,
    pub ty: Ty,
    pub args: [R; 3],
    /// The instruction it stands for (accesses always have one).
    pub src: Val,
    /// Innermost loop around it.
    pub home: u32,
    /// Runs only when this i1 is true.
    pub pred: R,
    /// Loops (by bit) in which its value may change.
    pub vary: u32,
    pub poly: u32,
}

impl Node {
    /// Alignment (log2) of the address of an access, true when it runs.
    pub fn align(&self) -> u8 {
        Access::unpack(self.sub).align
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Item {
    Node(u32),
    Loop(u32),
}

/// Number of iterations: `ceil(num / den)` when `test` holds (or is None), `least` otherwise.
#[derive(Clone, Debug)]
pub struct Trip {
    pub num: Poly,
    pub den: i64,
    /// The division has no rest.
    pub divides: bool,
    pub test: Option<(IPred, Poly, Poly)>,
    pub least: u8,
    /// At least one iteration, for sure.
    pub nonzero: bool,
    pub exact: Option<u64>,
}

#[derive(Clone, Debug)]
pub struct Rec {
    pub phi: Val,
    pub init: R,
    pub next: R,
    pub node: u32,
    /// Not a recurrence: just a value of which the last one is used after the loop. No phi, no first value.
    pub last: bool,
}

#[derive(Clone, Debug)]
pub struct Iv {
    pub phi: Val,
    pub start: Poly,
    pub step: Poly,
}

#[derive(Clone, Debug)]
pub struct LoopN {
    /// Index in [`Loops`].
    pub src: u32,
    pub parent: u32,
    pub trip: Trip,
    pub items: Vec<Item>,
    /// Loads and stores made once, before and after it, if it runs at all.
    pub before: Vec<u32>,
    pub after: Vec<u32>,
    /// Loops (by bit) in which its count or its condition changes. See [`Nest::settle`].
    pub depends: u32,
    /// Iterations at most, when some bound is known.
    pub most: Option<i128>,
    /// Its count is right only if it does not run forever.
    pub endless: bool,
    pub recs: Vec<Rec>,
    pub ivs: Vec<Iv>,
    /// Number of the atom of its counter.
    pub atom: u32,
    /// Tested before each iteration (the header ends the loop) rather than after.
    pub top_test: bool,
    pub header: Block,
    /// The one block that enters it.
    pub from: Block,
    pub latch: Block,
    /// The edge that leaves it.
    pub exiting: Block,
    pub exit: Block,
    pub pred: R,
    /// All its blocks.
    pub blocks: Vec<Block>,
}

/// A value of the nest used after it.
#[derive(Copy, Clone, Debug)]
pub struct Live {
    pub val: Val,
    pub node: R,
    /// It is the one of the last iteration of the root (not what a recurrence ends with).
    pub last: bool,
}

pub struct Nest {
    pub nodes: Vec<Node>,
    pub loops: Vec<LoopN>,
    pub polys: Vec<Poly>,
    pub node_of: Map<Val, R>,
    pub lives: Vec<Live>,
    /// Alias scopes are declared in there.
    pub scoped: bool,
    /// By polynomial: nodes among its atoms.
    pub poly_nodes: Vec<Vec<u32>>,
    /// Ways out of a lone loop besides the end of its count. See [`lift_search`].
    pub breaks: Vec<Break>,
}

/// The loop is left when `cond` holds, if `pred` does.
#[derive(Clone, Copy, Debug)]
pub struct Break {
    pub cond: R,
    pub pred: R,
    /// Nodes made before the test.
    pub at: u32,
}

pub struct Lifter<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a Func,
    pub cfg: &'a Cfg,
    pub dom: &'a Dom,
    pub loops: &'a Loops,
    pub polys: &'a mut Polys,
    nest: Nest,
    /// Predicate and weight (of 1 << 60) of the blocks seen.
    pred: Map<Block, (R, u64)>,
    /// Weight and predicate of edges.
    edges: Map<(Block, Block), (R, u64)>,
    /// Conditions that only skip a loop which would not iterate.
    guards: Map<R, u32>,
    /// Several exits are fine.
    search: bool,
}

const MAX_NODES: usize = 1500;

pub fn const_steps(p: &Poly) -> Option<i64> {
    p.as_const()
}

/// Values used out of the loop they are made in, each with the block that uses it, in the order of the program: once for all the loops of
/// a function.
pub fn leaving(f: &Func, cfg: &Cfg, loops: &Loops) -> Vec<(Val, Block)> {
    let mut out: Vec<(Val, Block)> = Vec::new();
    for &b in &cfg.rpo {
        for v in f.block_insts(b) {
            f.each_operand(v, |o| {
                let d = f.block_of(o);
                if !d.is_none() && loops.of[d.ix()] != u32::MAX && !loops.contains(loops.of[d.ix()], b) && out.last() != Some(&(o, b)) {
                    out.push((o, b));
                }
            });
        }
    }
    out
}

#[allow(clippy::too_many_arguments)]
pub fn lift<'a>(
    ctx: &'a Ctx,
    f: &'a Func,
    cfg: &'a Cfg,
    dom: &'a Dom,
    loops: &'a Loops,
    leaving: &[(Val, Block)],
    polys: &'a mut Polys,
    root: u32,
) -> Option<Nest> {
    // Only the counters of this nest are known as such.
    let mut l = lifter(ctx, f, cfg, dom, loops, polys);
    l.lift_loop(root, u32::MAX, NOR)?;
    l.live_out(root, leaving)?;
    l.edges_of_loops();
    l.same_place();
    let mut nest = l.nest;
    nest.poly_nodes = nest.polys.iter().map(|p| crate::leaf::atom_nodes(&nest, l.polys, p)).collect();
    Some(nest)
}

fn lifter<'a>(ctx: &'a Ctx, f: &'a Func, cfg: &'a Cfg, dom: &'a Dom, loops: &'a Loops, polys: &'a mut Polys) -> Lifter<'a> {
    polys.clear();
    let nest = Nest {
        nodes: Vec::new(),
        loops: Vec::new(),
        polys: Vec::new(),
        node_of: Map::default(),
        lives: Vec::new(),
        scoped: false,
        poly_nodes: Vec::new(),
        breaks: Vec::new(),
    };
    Lifter { ctx, f, cfg, dom, loops, polys, nest, pred: Map::default(), edges: Map::default(), guards: Map::default(), search: false }
}

/// A lone loop that may be left from the middle, or that has no count at all (then `exiting` is none). What it computes for the code after
/// it is not looked at.
pub fn lift_search<'a>(
    ctx: &'a Ctx,
    f: &'a Func,
    cfg: &'a Cfg,
    dom: &'a Dom,
    loops: &'a Loops,
    polys: &'a mut Polys,
    root: u32,
) -> Option<Nest> {
    let mut l = lifter(ctx, f, cfg, dom, loops, polys);
    l.search = true;
    l.lift_loop(root, u32::MAX, NOR)?;
    let mut nest = l.nest;
    nest.poly_nodes = nest.polys.iter().map(|p| crate::leaf::atom_nodes(&nest, l.polys, p)).collect();
    Some(nest)
}

/// Something in there that no nest can hold? Blocks of inner loops included.
pub fn hopeless(f: &Func, blocks: &[Block]) -> bool {
    blocks.iter().any(|&b| {
        !matches!(f.op(f.term(b)), Op::Br | Op::CondBr)
            || f.block_insts(b).any(|v| {
                let i = f.inst(v);
                !i.op.is_term()
                    && match i.op {
                        Op::Load | Op::Store => !is_simple(f, v),
                        Op::Phi => false,
                        Op::Intrin => {
                            let n = Intrinsic::from(i.sub);
                            !(lanewise(n) || matches!(n, Intrinsic::Assume | Intrinsic::NoAliasScope))
                        }
                        Op::ExtractValue | Op::InsertValue => true,
                        op => !op.is_pure() || touch(f, v) != Touch::Nothing,
                    }
            })
    })
}

/// Refuses, saying where when asked to.
#[inline]
fn no<T>(line: u32) -> Option<T> {
    if crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
        eprintln!("  nest: refused at lift.rs:{line}");
    }
    None
}

impl Lifter<'_> {
    fn poly_id(&mut self, p: Poly) -> u32 {
        self.nest.polys.push(p);
        self.nest.polys.len() as u32 - 1
    }
    fn invariant(&self, p: &Poly, l: u32) -> bool {
        p.terms.iter().all(|(m, _)| {
            m.iter().filter(|&&a| a != 0).all(|&a| match self.polys.kind(a) {
                Atom::Sym(_) => true,
                Atom::Iv(h) => !self.loops.contains(l, Block(h)),
                Atom::Val(v, _) => {
                    let b = self.f.block_of(v);
                    b.is_none() || !self.loops.contains(l, b)
                }
            })
        })
    }

    /// `v` as header phi + distance, with what the additions on the way promise: (phi, distance, nsw, nuw).
    fn chain(&mut self, v: Val, h: Block, l: u32) -> Option<(Val, Poly, bool, bool)> {
        let (mut at, mut dist, mut nsw, mut nuw) = (v, Poly::default(), true, true);
        for _ in 0..8 {
            let i = *self.f.inst(at);
            match i.op {
                Op::Phi if self.f.block_of(at) == h => return Some((at, dist, nsw, nuw)),
                Op::Add | Op::Sub => {
                    let (mut a, mut b) = (i.va(), i.vb());
                    if i.op == Op::Add && (self.f.op(a).is_global() || self.outside(a, l)) {
                        (a, b) = (b, a);
                    }
                    if !self.f.op(b).is_global() && !self.outside(b, l) {
                        return no(line!());
                    }
                    let d = self.polys.ext(self.f, b, Ext::S);
                    dist = dist.add_scaled(&d, if i.op == Op::Add { 1 } else { -1 });
                    nsw &= i.flags.has(Fl::NSW);
                    // Adding a negative constant without unsigned wrap says something else.
                    nuw &= i.op == Op::Add && i.flags.has(Fl::NUW) && d.as_const().is_some_and(|c| c >= 0);
                    at = a;
                }
                Op::Gep => {
                    if i.vb().is_some() {
                        if !self.f.op(i.vb()).is_global() && !self.outside(i.vb(), l) {
                            return no(line!());
                        }
                        dist = dist.add_scaled(&self.polys.ext(self.f, i.vb(), Ext::S), i.sub as i64);
                    }
                    dist = dist.offset(i.disp() as i64);
                    nuw &= i.flags.any(Fl::NUW | Fl::INBOUNDS);
                    nsw &= i.flags.any(Fl::NUW | Fl::INBOUNDS);
                    at = i.va();
                }
                _ => return no(line!()),
            }
        }
        None
    }
    fn outside(&self, v: Val, l: u32) -> bool {
        let b = self.f.block_of(v);
        b.is_none() || !self.loops.contains(l, b)
    }

    fn lift_loop(&mut self, l: u32, parent: u32, pred: R) -> Option<u32> {
        let lp = &self.loops.loops[l as usize];
        let h = lp.header;
        let [latch] = lp.latches[..] else { return no(line!()) };
        // One way in, one way out.
        let preds = self.cfg.preds(h);
        if preds.len() != 2 || self.nest.loops.len() >= 24 {
            return no(line!());
        }
        let from = if preds[0] == latch { preds[1] } else { preds[0] };
        let (mut exiting, mut exit) = (Block::NONE, Block::NONE);
        let mut exits: Vec<(Block, Block)> = Vec::new();
        for &b in &lp.blocks {
            for &s in self.cfg.succs(b) {
                if !self.loops.contains(l, s) {
                    if !exit.is_none() && !self.search {
                        return no(line!());
                    }
                    (exiting, exit) = (b, s);
                    exits.push((b, s));
                }
            }
        }
        if self.search {
            // Which one ends the count is found below.
            if exits.is_empty() || exits.len() > 4 {
                return no(line!());
            }
            (exiting, exit) = (Block::NONE, Block::NONE);
        } else if exit.is_none() || exiting != h && exiting != latch || self.loops.of[exiting.ix()] != l || self.loops.of[latch.ix()] != l {
            return no(line!());
        }
        let top_test = exiting != latch;
        if top_test && self.f.block_insts(h).any(|v| !matches!(self.f.op(v), Op::Phi | Op::Load) && !self.f.op(v).is_term() && !self.f.can_speculate(v)) {
            return no(line!());
        }
        let id = self.nest.loops.len() as u32;
        let atom = self.polys.id(Atom::Iv(h.0));
        self.nest.loops.push(LoopN {
            src: l,
            parent,
            trip: Trip { num: Poly::default(), den: 1, divides: true, test: None, least: 0, nonzero: false, exact: None },
            items: Vec::new(),
            before: Vec::new(),
            after: Vec::new(),
            depends: !0,
            most: None,
            endless: false,
            recs: Vec::new(),
            ivs: Vec::new(),
            atom,
            top_test,
            header: h,
            from,
            latch,
            exiting,
            exit,
            pred,
            blocks: lp.blocks.clone(),
        });

        // Induction variables.
        let phis: Vec<Val> = self.f.block_insts(h).take_while(|&v| self.f.op(v) == Op::Phi).collect();
        let iv = Poly::atom(atom);
        let mut others = Vec::new();
        let mut loose = Vec::new();
        for &p in &phis {
            let ty = self.f.ty(p);
            let (init, next) = (self.f.phi_from(p, from)?, self.f.phi_from(p, latch)?);
            if ty.is_int_or_ptr() && ty.bits() <= 64 && ty != Ty::I1
                && let Some((q, step, nsw, nuw)) = self.chain(next, h, l)
                && q == p
                && self.invariant(&step, l)
            {
                let wide = ty.bits() == 64;
                let start = self.polys.ext(self.f, init, Ext::S);
                let Some(run) = iv.mul(&step) else {
                    others.push(p);
                    continue;
                };
                if wide || nsw {
                    self.polys.set(p, Ext::S, start.add(&run));
                }
                if !wide && nuw {
                    let s = self.polys.ext(self.f, init, Ext::Z);
                    self.polys.set(p, Ext::Z, s.add(&run));
                }
                loose.push((p, next, nsw || wide, nuw));
                self.nest.loops[id as usize].ivs.push(Iv { phi: p, start, step });
            } else {
                others.push(p);
            }
        }
        let trip = if self.search {
            let mut found = None;
            for &(b, to) in exits.iter().filter(|e| e.0 == h || e.0 == latch) {
                let lp = &mut self.nest.loops[id as usize];
                (lp.exiting, lp.exit, lp.top_test) = (b, to, b != latch);
                found = self.trip(l, id, from, latch, b != latch, &loose);
                if found.is_some() {
                    break;
                }
            }
            found.unwrap_or_else(|| {
                // No count: until something is found.
                let lp = &mut self.nest.loops[id as usize];
                (lp.exiting, lp.exit, lp.top_test) = (Block::NONE, Block::NONE, false);
                Trip { num: Poly::default(), den: 1, divides: true, test: None, least: 1, nonzero: true, exact: None }
            })
        } else {
            self.trip(l, id, from, latch, top_test, &loose)?
        };
        exiting = self.nest.loops[id as usize].exiting;
        let most = trip.exact.map(|n| n as i128).or_else(|| self.range(&trip.num).map(|r| r.1.max(trip.least as i128)));
        self.nest.loops[id as usize].most = most;
        self.nest.loops[id as usize].trip = trip;
        for (p, ..) in loose {
            let i = self.nest.loops[id as usize].ivs.iter().find(|i| i.phi == p).unwrap();
            let value = i.start.add(&iv.mul(&i.step).unwrap());
            let n = self.affine(p, value, id);
            // The same number once widened with its sign.
            let exact = self.f.ty(p).bits() < 64 && self.polys.known(p, Ext::S).is_some();
            self.nest.nodes[n as usize].flags = if exact { Fl::NSW } else { Fl::NONE };
            self.nest.node_of.insert(p, n);
        }
        // What a counter was one iteration before is a counter too, if it starts one step behind.
        for i in (0..others.len()).rev() {
            let p = others[i];
            let ty = self.f.ty(p);
            if !ty.is_int_or_ptr() || ty.bits() > 64 || ty == Ty::I1 {
                continue;
            }
            let (init, next) = (self.f.phi_from(p, from)?, self.f.phi_from(p, latch)?);
            let Some((q, dist, ..)) = self.chain(next, h, l) else { continue };
            let Some(c) = self.nest.loops[id as usize].ivs.iter().find(|i| i.phi == q).cloned() else { continue };
            let start = self.polys.ext(self.f, init, Ext::S);
            if start != c.start.sub(&c.step).add(&dist) {
                continue;
            }
            let value = start.add(&iv.mul(&c.step).unwrap());
            let still = dist.as_const() == Some(0);
            if still && self.polys.known(q, Ext::S).is_some() {
                self.polys.set(p, Ext::S, value.clone());
            }
            let z = self.polys.ext(self.f, init, Ext::Z);
            if still && ty.bits() < 64 && z == start && self.polys.known(q, Ext::Z).is_some() {
                self.polys.set(p, Ext::Z, value.clone());
            }
            let n = self.affine(p, value, id);
            let exact = ty.bits() < 64 && self.polys.known(p, Ext::S).is_some();
            self.nest.nodes[n as usize].flags = if exact { Fl::NSW } else { Fl::NONE };
            self.nest.node_of.insert(p, n);
            self.nest.loops[id as usize].ivs.push(Iv { phi: p, start, step: c.step });
            others.remove(i);
        }
        // Recurrences. They are taken to change in every loop around.
        for p in others {
            if !(lane_ok(self.f.ty(p))) {
                return no(line!());
            }
            let k = self.nest.loops[id as usize].recs.len() as u32;
            let init = self.operand(self.f.phi_from(p, from)?)?;
            let vary = self.around(id);
            let node = self.push(Node { args: [k, id, NOR], vary, src: p, ..blank(Kind::Rec, self.f.ty(p), id) });
            self.nest.loops[id as usize].recs.push(Rec { phi: p, init, next: NOR, node, last: false });
            self.nest.node_of.insert(p, node);
        }

        // The body, in topological order.
        let mut order: Vec<Block> = lp.blocks.clone();
        order.sort_unstable_by_key(|b| self.cfg.order[b.ix()]);
        self.pred.insert(h, (NOR, 1 << 60));
        let mut items = Vec::new();
        for b in order {
            let of = self.loops.of[b.ix()];
            if of != l {
                let inner = &self.loops.loops[of as usize];
                // Only the header of a direct child; the rest is lifted with it.
                if inner.header == b && inner.parent == l {
                    let from = *self.cfg.preds(b).iter().find(|p| !inner.latches.contains(p))?;
                    let (r, w) = *self.edges.get(&(from, b))?;
                    let c = self.lift_loop(of, id, r)?;
                    self.drop_guard(c, r);
                    items.push(Item::Loop(c));
                    let c = &self.nest.loops[c as usize];
                    self.edges.insert((c.exiting, c.exit), (r, w));
                }
                continue;
            }
            if b != h {
                self.join(b, id, &mut items)?;
            }
            let (r, w) = self.pred[&b];
            let first = self.nest.nodes.len() as u32;
            let mut v = if b == h { self.f.first_non_phi(b) } else { self.f.first(b) };
            while v != self.f.term(b) {
                if self.f.op(v) != Op::Phi {
                    self.lift_inst(v, id, r)?;
                }
                v = self.f.next(v);
            }
            let t = *self.f.inst(self.f.term(b));
            match t.op {
                Op::Br => {
                    self.edges.insert((b, Block(t.a)), (r, w));
                }
                Op::CondBr if b == exiting => {
                    let stay = if self.loops.contains(l, Block(t.b)) { Block(t.b) } else { Block(t.c) };
                    if stay != h {
                        self.edges.insert((b, stay), (r, w));
                    }
                }
                Op::CondBr if t.b == t.c => return no(line!()),
                Op::CondBr if self.search && (!self.loops.contains(l, Block(t.b)) || !self.loops.contains(l, Block(t.c))) => {
                    let c = self.operand(t.va())?;
                    let (cond, stay) = if self.loops.contains(l, Block(t.b)) { (self.not(c, id), Block(t.b)) } else { (c, Block(t.c)) };
                    let at = self.nest.nodes.len() as u32;
                    self.nest.breaks.push(Break { cond, pred: r, at });
                    if stay != h {
                        self.edges.insert((b, stay), (r, w));
                    }
                }
                Op::CondBr => {
                    if w & 1 != 0 {
                        return no(line!());
                    }
                    let c = self.operand(t.va())?;
                    let yes = self.both(r, c, id);
                    let no = self.not(c, id);
                    let no = self.both(r, no, id);
                    self.edges.insert((b, Block(t.b)), (yes, w / 2));
                    self.edges.insert((b, Block(t.c)), (no, w / 2));
                }
                _ => return no(line!()),
            }
            items.extend((first..self.nest.nodes.len() as u32).map(Item::Node));
        }
        self.nest.loops[id as usize].items = items;
        for k in 0..self.nest.loops[id as usize].recs.len() {
            let p = self.nest.loops[id as usize].recs[k].phi;
            let next = self.operand(self.f.phi_from(p, latch)?)?;
            self.nest.loops[id as usize].recs[k].next = next;
        }
        if self.nest.loops[id as usize].endless {
            let atom = self.nest.loops[id as usize].atom;
            let walks = self.nest.nodes.iter().any(|n| {
                n.home == id
                    && matches!(n.kind, Kind::Load | Kind::Store)
                    && n.pred == NOR
                    && self.nest.polys[n.poly as usize].split(atom).is_some_and(|(c, _)| c.as_const().is_some_and(|c| c != 0))
            });
            if !walks {
                return no(line!());
            }
        }
        // Seen from around, what the loop computes is what its recurrences end with. In a loop tested at the top, values of the
        // header itself are those of one more iteration: refused in `operand`.
        Some(id)
    }

    fn around(&self, mut l: u32) -> u32 {
        let mut m = 0;
        while l != u32::MAX {
            m |= 1 << l;
            l = self.nest.loops[l as usize].parent;
        }
        m
    }
    fn push(&mut self, n: Node) -> u32 {
        self.nest.nodes.push(n);
        self.nest.nodes.len() as u32 - 1
    }
    fn affine(&mut self, src: Val, p: Poly, home: u32) -> u32 {
        let vary = self.vary_of(&p);
        let poly = self.poly_id(p);
        self.push(Node { poly, src, vary, ..blank(Kind::Affine, self.f.ty(src), home) })
    }
    /// Loops of the nest a polynomial changes in.
    fn vary_of(&self, p: &Poly) -> u32 {
        let mut m = 0;
        for (t, _) in &p.terms {
            for &a in t.iter().filter(|&&a| a != 0) {
                m |= match self.polys.kind(a) {
                    Atom::Sym(_) => 0,
                    Atom::Iv(h) => self.nest.loops.iter().position(|l| l.header.0 == h).map_or(0, |i| 1 << i),
                    Atom::Val(v, _) => self.nest.node_of.get(&v).map_or(0, |&r| if r & OUT == 0 { self.nest.nodes[r as usize].vary } else { 0 }),
                };
            }
        }
        m
    }

    /// An operand as the current place sees it.
    fn operand(&mut self, v: Val) -> Option<R> {
        if self.f.op(v).is_global() {
            return Some(v.0 | OUT);
        }
        if let Some(&r) = self.nest.node_of.get(&v) {
            return Some(r);
        }
        let b = self.f.block_of(v);
        if self.loops.contains(self.nest.loops[0].src, b) {
            // Something we did not lift, or not yet.
            return no(line!());
        }
        Some(v.0 | OUT)
    }

    fn join(&mut self, b: Block, home: u32, items: &mut Vec<Item>) -> Option<()> {
        let preds = self.cfg.preds(b);
        let mut ins = Vec::with_capacity(preds.len());
        let mut total = 0;
        for &p in preds {
            let e = *self.edges.get(&(p, b))?;
            total += e.1;
            ins.push((p, e.0));
        }
        // The edge that leaves a guarded loop says it best.
        if let Some(k) = ins.iter().position(|i| self.guards.contains_key(&i.1)) {
            ins.swap(0, k);
        }
        // All paths from the immediate dominator lead here: they run together.
        let d = self.dom.idom[b.ix()];
        let first = self.nest.nodes.len() as u32;
        let r = match self.pred.get(&d) {
            Some(&(r, w)) if w == total => r,
            _ if ins.len() == 1 => ins[0].1,
            _ => {
                let mut r = ins[0].1;
                for i in &ins[1..] {
                    r = self.either(r, i.1, home);
                }
                r
            }
        };
        self.pred.insert(b, (r, total));
        let mut v = self.f.first(b);
        while self.f.op(v) == Op::Phi {
            if !lane_ok(self.f.ty(v)) && self.f.ty(v) != Ty::I1 {
                return no(line!());
            }
            let mut acc = self.operand(self.f.phi_from(v, ins[ins.len() - 1].0)?)?;
            for i in (0..ins.len() - 1).rev() {
                let x = self.operand(self.f.phi_from(v, ins[i].0)?)?;
                acc = self.choose(ins[i].1, r, x, acc, home, v);
            }
            self.nest.node_of.insert(v, acc);
            v = self.f.next(v);
        }
        items.extend((first..self.nest.nodes.len() as u32).map(Item::Node));
        Some(())
    }

    /// `if c { t } else { e }`, at a place that runs when `here` holds.
    fn choose(&mut self, c: R, here: R, t: R, e: R, home: u32, src: Val) -> R {
        if t == e {
            return t;
        }
        // Only the part of the condition that `here` does not give.
        let mut c = c;
        if let Some(&l) = self.guards.get(&c) {
            // Around a loop that would not run: its recurrences then end with their initial values.
            if let Some(n) = self.nest.nodes.get(t as usize)
                && n.kind == Kind::Out
                && n.args[1] == l
                && self.nest.loops[l as usize].recs[n.args[0] as usize].init == e
            {
                return t;
            }
        }
        while let Some(n) = self.nest.nodes.get(c as usize).filter(|n| n.kind == Kind::Op && n.src.is_none()) {
            c = match n.op {
                Op::And if n.args[0] == here => n.args[1],
                // The branch on it was taken: not poison.
                Op::Freeze => n.args[0],
                _ => break,
            };
        }
        let (mut t, mut e) = (t, e);
        if let Some((_, i)) = self.negated(c) {
            c = i;
            std::mem::swap(&mut t, &mut e);
        }
        let ty = self.f.ty(src);
        self.op(Op::Select, ty, [c, t, e], home, src)
    }
    fn negated(&self, c: R) -> Option<(u32, R)> {
        let n = self.nest.nodes.get(c as usize)?;
        (n.op == Op::Xor && n.kind == Kind::Op && n.src.is_none()).then_some((c, n.args[0]))
    }
    fn op(&mut self, op: Op, ty: Ty, args: [R; 3], home: u32, src: Val) -> R {
        let vary = args.iter().fold(0, |m, &a| if a & OUT == 0 { m | self.nest.nodes[a as usize].vary } else { m });
        self.push(Node { op, args, vary, src, ..blank(Kind::Op, ty, home) })
    }
    /// `a && b`; `a` is known not to be poison when it is not NOR.
    fn both(&mut self, a: R, b: R, home: u32) -> R {
        if a == NOR {
            return b;
        }
        let b = self.op(Op::Freeze, Ty::I1, [b, NOR, NOR], home, Val::NONE);
        self.op(Op::And, Ty::I1, [a, b, NOR], home, Val::NONE)
    }
    fn either(&mut self, a: R, b: R, home: u32) -> R {
        if a == NOR || b == NOR {
            return NOR;
        }
        self.op(Op::Or, Ty::I1, [a, b, NOR], home, Val::NONE)
    }
    fn not(&mut self, a: R, home: u32) -> R {
        if let Some((_, r)) = self.negated(a) {
            return r;
        }
        self.op(Op::Xor, Ty::I1, [a, NOR, NOR], home, Val::NONE)
    }

    /// If `r` holds exactly when loop `c` iterates (inside the condition around it), forget it.
    fn drop_guard(&mut self, c: u32, r: R) {
        if r == NOR {
            return;
        }
        let around = {
            let from = self.nest.loops[c as usize].from;
            // The block that tests the guard: the one before an empty preheader, or the entering block itself.
            let mut b = from;
            for _ in 0..3 {
                if self.f.op(self.f.term(b)) == Op::CondBr {
                    break;
                }
                let [p] = self.cfg.preds(b)[..] else { return };
                b = p;
            }
            b
        };
        let t = *self.f.inst(self.f.term(around));
        if t.op != Op::CondBr || self.f.op(t.va()) != Op::ICmp || !self.f.ty(self.f.inst(t.va()).va()).is_int_or_ptr() {
            return;
        }
        let Some(&(outer, _)) = self.pred.get(&around) else { return };
        // Does the condition say more than "at least one iteration"?
        let mut b = self.nest.loops[c as usize].from;
        let mut to = self.nest.loops[c as usize].header;
        while b != around {
            to = b;
            b = self.cfg.preds(b)[0];
        }
        let i = *self.f.inst(t.va());
        let p = if t.b == to.0 { i.ipred() } else { i.ipred().inverse() };
        let trip = self.nest.loops[c as usize].trip.clone();
        // Without the guard, the loop runs `ceil(num / den)` times if that is positive.
        let signed = p.is_signed();
        let (x, y) = (side(self.polys, self.f, i.va(), signed), side(self.polys, self.f, i.vb(), signed));
        let (lo, hi) = match p {
            IPred::Slt | IPred::Ult => (x, y),
            IPred::Sgt | IPred::Ugt => (y, x),
            // Unsigned or known positive numbers: not zero is at least one.
            IPred::Ne if y.as_const() == Some(0) => (y, x),
            IPred::Ne if x.as_const() == Some(0) => (x, y),
            _ => return,
        };
        if hi.sub(&lo) != trip.num || trip.exact.is_some() {
            return;
        }
        let l = &mut self.nest.loops[c as usize];
        let q = if p == IPred::Ne { p } else if signed { IPred::Slt } else { IPred::Ult };
        l.trip.test = Some((q, lo, hi));
        l.trip.least = 0;
        l.trip.nonzero = false;
        l.pred = outer;
        self.guards.insert(r, c);
    }

    fn lift_inst(&mut self, v: Val, home: u32, pred: R) -> Option<()> {
        let i = *self.f.inst(v);
        match i.op {
            Op::Load => {
                if !is_simple(self.f, v) || !lane_ok(i.ty) {
                    return no(line!());
                }
                let p = self.address(i.va())?;
                let vary = self.around(home);
                let poly = self.poly_id(p);
                let n = Node { op: i.op, flags: i.flags, sub: i.sub, src: v, pred, vary, poly, ..blank(Kind::Load, i.ty, home) };
                let n = self.push(n);
                self.nest.node_of.insert(v, n);
            }
            Op::Store => {
                let ty = self.f.ty(i.va());
                if !is_simple(self.f, v) || !lane_ok(ty) {
                    return no(line!());
                }
                let x = self.operand(i.va())?;
                let p = self.address(i.vb())?;
                let vary = self.around(home);
                let poly = self.poly_id(p);
                let n = Node { op: i.op, sub: i.sub, src: v, pred, vary, poly, args: [x, NOR, NOR], ..blank(Kind::Store, ty, home) };
                self.push(n);
            }
            Op::Intrin if Intrinsic::from(i.sub) == Intrinsic::Assume => {}
            Op::Intrin if Intrinsic::from(i.sub) == Intrinsic::NoAliasScope => self.nest.scoped = true,
            op if op.is_pure() || op == Op::Intrin => {
                // Values that are sums of counters are made from the counters.
                if lane_ok(i.ty) && !i.ty.is_float() && !matches!(op, Op::Freeze | Op::Intrin | Op::Select) {
                    let mut p = self.polys.ext(self.f, v, Ext::S);
                    if op == Op::Trunc && !self.is_affine(&p) && self.f.ty(i.va()).bits() == 64 {
                        // A wide counter that fits in fewer bits.
                        let q = self.polys.get(self.f, i.va());
                        let half = 1i128 << (i.ty.bits() - 1);
                        if self.is_affine(&q) && self.range(&q).is_some_and(|r| r.0 >= -half && r.1 < half) {
                            p = q;
                        }
                    }
                    if self.is_affine(&p) {
                        let n = self.affine(v, p, home);
                        if i.ty.bits() < 64 {
                            self.nest.nodes[n as usize].flags = Fl::NSW;
                        }
                        self.nest.node_of.insert(v, n);
                        return Some(());
                    }
                }
                if !lane_ok(i.ty) && i.ty != Ty::I1 {
                    return no(line!());
                }
                if i.op == Op::Gep {
                    // Pointer arithmetic on something loaded: kept as its address only.
                    let p = self.polys.get(self.f, v);
                    let n = self.affine(v, p, home);
                    self.nest.node_of.insert(v, n);
                    return Some(());
                }
                let mut args = [NOR; 3];
                let mut n = 0;
                let mut ok = true;
                let mut ops = Vec::with_capacity(3);
                self.f.each_operand(v, |o| ops.push(o));
                for o in ops {
                    if n == 3 {
                        return no(line!());
                    }
                    match self.operand(o) {
                        Some(r) => args[n] = r,
                        None => ok = false,
                    }
                    n += 1;
                }
                if !ok || op == Op::Intrin && !lanewise(Intrinsic::from(i.sub)) || matches!(op, Op::ExtractElt | Op::InsertElt | Op::Shuffle) {
                    return no(line!());
                }
                let r = self.op(op, i.ty, args, home, v);
                let n = &mut self.nest.nodes[r as usize];
                (n.flags, n.sub, n.pred) = (i.flags, i.sub, if self.f.can_speculate(v) { NOR } else { pred });
                if op == Op::Select {
                    self.minmax(r);
                }
                self.nest.node_of.insert(v, r);
            }
            _ => return no(line!()),
        }
        (self.nest.nodes.len() < MAX_NODES).then_some(())
    }

    /// Smallest and largest value of a sum of counters and of outside values narrower than 64 bits.
    fn range(&self, p: &Poly) -> Option<(i128, i128)> {
        let (mut lo, mut hi) = (p.k as i128, p.k as i128);
        for &(m, c) in &p.terms {
            if m[1] != 0 {
                return None;
            }
            let (a, b) = match self.polys.kind(m[0]) {
                Atom::Sym(_) => return None,
                Atom::Iv(h) => (0, self.nest.loops.iter().find(|l| l.header.0 == h)?.most? - 1),
                Atom::Val(v, e) => match self.f.ty(v).bits() {
                    64.. => return None,
                    b if e == Ext::S => (-(1i128 << (b - 1)), (1i128 << (b - 1)) - 1),
                    b => (0, (1i128 << b) - 1),
                },
            };
            let c = c as i128;
            lo += if c > 0 { c * a } else { c * b };
            hi += if c > 0 { c * b } else { c * a };
        }
        Some((lo, hi))
    }
    /// Only counters and values from outside.
    fn is_affine(&self, p: &Poly) -> bool {
        p.terms.iter().all(|(m, _)| {
            let counters = m.iter().filter(|&&a| a != 0 && matches!(self.polys.kind(a), Atom::Iv(_))).count();
            counters < 2 && m.iter().filter(|&&a| a != 0).all(|&a| match self.polys.kind(a) {
                Atom::Sym(_) | Atom::Iv(_) => true,
                Atom::Val(v, _) => self.f.op(v).is_global() || !self.loops.contains(self.nest.loops[0].src, self.f.block_of(v)),
            })
        })
    }
    /// The atoms of an address must be things we have.
    fn address(&mut self, p: Val) -> Option<Poly> {
        let p = self.polys.get(self.f, p);
        for (m, _) in &p.terms {
            for &a in m.iter().filter(|&&a| a != 0) {
                if let Atom::Val(v, _) = self.polys.kind(a) {
                    self.operand(v)?;
                }
            }
        }
        Some(p)
    }

    /// `a < b ? a : b` as a minimum, for integers.
    fn minmax(&mut self, r: R) {
        let n = self.nest.nodes[r as usize];
        let Some(c) = self.nest.nodes.get(n.args[0] as usize).copied() else { return };
        if c.kind != Kind::Op || c.op != Op::ICmp || !n.ty.is_int() {
            return;
        }
        let p = IPred::from(c.sub);
        let p = if (c.args[0], c.args[1]) == (n.args[1], n.args[2]) {
            p
        } else if (c.args[1], c.args[0]) == (n.args[1], n.args[2]) {
            p.swapped()
        } else {
            return;
        };
        let i = match p {
            IPred::Slt | IPred::Sle => Intrinsic::SMin,
            IPred::Sgt | IPred::Sge => Intrinsic::SMax,
            IPred::Ult | IPred::Ule => Intrinsic::UMin,
            IPred::Ugt | IPred::Uge => Intrinsic::UMax,
            _ => return,
        };
        let n = &mut self.nest.nodes[r as usize];
        (n.op, n.sub, n.flags, n.args) = (Op::Intrin, i as u16, Fl::NONE, [n.args[1], n.args[2], NOR]);
    }

    /// `runs ? what the loop ends with : read a[0]`, where the loop starts from `a[n]` and does not run when n is 0: that is what the
    /// loop ends with when it starts from `a[n]` in all cases.
    fn same_place(&mut self) {
        for s in 0..self.nest.nodes.len() {
            let n = self.nest.nodes[s];
            if n.op != Op::Select || n.kind != Kind::Op {
                continue;
            }
            let (Some(o), Some(x)) = (self.nest.node(n.args[1]).copied(), self.nest.node(n.args[2]).copied()) else { continue };
            if o.kind != Kind::Out || x.kind != Kind::Load || self.guards.get(&n.args[0]) != Some(&o.args[1]) {
                continue;
            }
            let c = o.args[1] as usize;
            let lp = &self.nest.loops[c];
            let first = lp.recs[o.args[0] as usize].init;
            let Some(y) = self.nest.node(first).copied() else { continue };
            // Each read on its side of the test, and nothing else.
            if y.kind != Kind::Load || !lp.before.contains(&first) || y.ty != x.ty || x.home != lp.parent || self.negated(x.pred).map(|p| p.1) != Some(n.args[0]) {
                continue;
            }
            // Zero iterations: num is not positive, and it is a counter, so it is zero.
            let num = &lp.trip.num;
            let [(m, k)] = num.terms[..] else { continue };
            if num.k != 0 || k <= 0 || m[1] != 0 || !matches!(self.polys.kind(m[0]), Atom::Iv(_)) {
                continue;
            }
            let (p, q) = (self.nest.poly(&y), self.nest.poly(&x));
            let (Some(p), Some(q)) = (p.subst(m[0], &Poly::default()), q.subst(m[0], &Poly::default())) else { continue };
            if p != q {
                continue;
            }
            let Some(src) = crate::leaf::either_source(self.f, x.src, y.src) else { continue };
            let parent = lp.parent as usize;
            let moved = &mut self.nest.nodes[first as usize];
            (moved.src, moved.sub) = (src, Access::plain(x.align().min(y.align())).pack());
            self.nest.loops[c].before.retain(|&b| b != first);
            let items = &mut self.nest.loops[parent].items;
            items.retain(|i| *i != Item::Node(n.args[2]));
            let at = items.iter().position(|i| *i == Item::Loop(c as u32)).unwrap();
            items.insert(at, Item::Node(first));
            // The one that is gone: nobody reads it any more.
            self.nest.nodes[n.args[2] as usize] = Node { kind: Kind::Affine, poly: 0, ..blank(Kind::Affine, x.ty, x.home) };
            let out = n.args[1];
            for m in &mut self.nest.nodes {
                for a in &mut m.args {
                    if *a == s as u32 && matches!(m.kind, Kind::Op | Kind::Store) {
                        *a = out;
                    }
                }
            }
            for l in &mut self.nest.loops {
                for r in &mut l.recs {
                    for v in [&mut r.init, &mut r.next] {
                        if *v == s as u32 {
                            *v = out;
                        }
                    }
                }
            }
            for v in &mut self.nest.lives {
                if v.node == s as u32 {
                    v.node = out;
                }
            }
        }
    }

    /// What a front end or a loop pass left between the test "does this loop run?" and the loop belongs to the loop.
    fn edges_of_loops(&mut self) {
        let guards: Vec<(R, u32)> = self.guards.iter().map(|(&r, &c)| (r, c)).collect();
        for (r, c) in guards {
            let p = self.nest.loops[c as usize].parent;
            if p == u32::MAX {
                continue;
            }
            let items = self.nest.loops[p as usize].items.clone();
            let Some(at) = items.iter().position(|i| *i == Item::Loop(c)) else { continue };
            let mine = |i: &Item| match *i {
                Item::Loop(_) => None,
                Item::Node(n) => {
                    let n = &self.nest.nodes[n as usize];
                    if !matches!(n.kind, Kind::Load | Kind::Store) { Some(false) } else if n.pred == r { Some(true) } else { None }
                }
            };
            let id = |i: &Item| if let Item::Node(n) = *i { n } else { unreachable!() };
            let mut before: Vec<u32> = items[..at].iter().rev().map_while(|i| mine(i).map(|m| (m, id(i)))).filter(|x| x.0).map(|x| x.1).collect();
            before.reverse();
            let after: Vec<u32> = items[at + 1..].iter().map_while(|i| mine(i).map(|m| (m, id(i)))).filter(|x| x.0).map(|x| x.1).collect();
            for &n in before.iter().chain(&after) {
                self.nest.nodes[n as usize].pred = NOR;
            }
            self.nest.loops[p as usize].items.retain(|i| !matches!(i, Item::Node(n) if before.contains(n) || after.contains(n)));
            let l = &mut self.nest.loops[c as usize];
            (l.before, l.after) = (before, after);
        }
    }

    /// Values of the root loop used after it, and those of inner loops used after them.
    fn live_out(&mut self, root: u32, leaving: &[(Val, Block)]) -> Option<()> {
        // Inner loops first: a value of theirs used in the nest must be what a recurrence ends with. `operand` gave the node
        // of the last iteration: see `fix_uses`.
        self.fix_uses()?;
        let mut seen: Set<Val> = Set::default();
        for &(o, b) in leaving {
            if self.loops.contains(root, self.f.block_of(o)) && !self.loops.contains(root, b) && seen.insert(o) {
                let live = self.after(o, 0)?;
                self.nest.lives.push(live);
            }
        }
        Some(())
    }

    /// What `v`, defined in loop `l`, is worth once the loop has ended.
    fn after(&mut self, v: Val, l: u32) -> Option<Live> {
        let r = *self.nest.node_of.get(&v)?;
        let lp = &self.nest.loops[l as usize];
        if lp.top_test {
            // The header ran once more: only its phis are known.
            if let Some(k) = lp.recs.iter().position(|x| x.node == r) {
                let node = self.out(l, k as u32);
                return Some(Live { val: v, node, last: false });
            }
            if lp.ivs.iter().any(|i| i.phi == v) || r & OUT == 0 && self.nest.nodes[r as usize].kind == Kind::Affine {
                return Some(Live { val: v, node: r, last: false });
            }
            return no(line!());
        }
        if let Some(k) = lp.recs.iter().position(|x| x.next == r) {
            let node = self.out(l, k as u32);
            return Some(Live { val: v, node, last: false });
        }
        Some(Live { val: v, node: r, last: true })
    }
    fn out(&mut self, l: u32, k: u32) -> u32 {
        if let Some(n) = self.nest.nodes.iter().position(|n| n.kind == Kind::Out && n.args == [k, l, NOR]) {
            return n as u32;
        }
        let (ty, home) = (self.nest.nodes[self.nest.loops[l as usize].recs[k as usize].node as usize].ty, self.nest.loops[l as usize].parent);
        let vary = if home == u32::MAX { 0 } else { self.around(home) };
        self.push(Node { args: [k, l, NOR], vary, ..blank(Kind::Out, ty, home) })
    }

    /// Operands taken from a loop that has ended name its last iteration; make them name what is left after it.
    fn fix_uses(&mut self) -> Option<()> {
        let inside = |nest: &Nest, mut a: u32, l: u32| {
            while a != u32::MAX && a != l {
                a = nest.loops[a as usize].parent;
            }
            a == l
        };
        let n = self.nest.nodes.len();
        for at in 0..n {
            let node = self.nest.nodes[at];
            let count = if matches!(node.kind, Kind::Op | Kind::Store) { 3 } else { 0 };
            for k in 0..count {
                let r = node.args[k];
                if let Some(x) = self.crossing(r, node.home, &inside)? {
                    self.nest.nodes[at].args[k] = x;
                }
            }
            if node.pred != NOR
                && let Some(x) = self.crossing(node.pred, node.home, &inside)?
            {
                self.nest.nodes[at].pred = x;
            }
        }
        for l in 0..self.nest.loops.len() {
            for k in 0..self.nest.loops[l].recs.len() {
                let Rec { init, next, last, .. } = self.nest.loops[l].recs[k];
                if last {
                    continue;
                }
                if let Some(x) = self.crossing(init, self.nest.loops[l].parent, &inside)? {
                    self.nest.loops[l].recs[k].init = x;
                }
                if let Some(x) = self.crossing(next, l as u32, &inside)? {
                    self.nest.loops[l].recs[k].next = x;
                }
            }
        }
        // Addresses and trip counts use values, not nodes: those of an ended loop are refused.
        for at in 0..n {
            let node = self.nest.nodes[at];
            if node.poly != u32::MAX {
                let p = self.nest.polys[node.poly as usize].clone();
                self.visible(&p, node.home, &inside)?;
            }
        }
        for l in 0..self.nest.loops.len() {
            let t = self.nest.loops[l].trip.clone();
            self.visible(&t.num, self.nest.loops[l].parent, &inside)?;
        }
        Some(())
    }
    fn visible(&self, p: &Poly, home: u32, inside: &impl Fn(&Nest, u32, u32) -> bool) -> Option<()> {
        for (m, _) in &p.terms {
            for &a in m.iter().filter(|&&a| a != 0) {
                let of = match self.polys.kind(a) {
                    Atom::Sym(_) => continue,
                    Atom::Iv(h) => match self.nest.loops.iter().position(|l| l.header.0 == h) {
                        Some(l) => l as u32,
                        None => return no(line!()),
                    },
                    Atom::Val(v, _) => match self.nest.node_of.get(&v) {
                        Some(&r) if r & OUT == 0 => self.nest.nodes[r as usize].home,
                        _ => continue,
                    },
                };
                if !(home != u32::MAX && inside(&self.nest, home, of)) {
                    return no(line!());
                }
            }
        }
        Some(())
    }
    #[allow(clippy::type_complexity)]
    fn crossing(&mut self, r: R, home: u32, inside: &impl Fn(&Nest, u32, u32) -> bool) -> Option<Option<R>> {
        if r & OUT != 0 {
            return Some(None);
        }
        let mut r = r;
        let mut changed = false;
        loop {
            let n = self.nest.nodes[r as usize];
            if home != u32::MAX && inside(&self.nest, home, n.home) {
                return Some(changed.then_some(r));
            }
            // One loop out.
            let l = n.home;
            let lp = &self.nest.loops[l as usize];
            let k = match lp.recs.iter().position(|x| if lp.top_test { x.node == r } else { x.next == r }) {
                Some(k) => k,
                None if lp.top_test || !matches!(n.kind, Kind::Op | Kind::Load) => return no(line!()),
                None => {
                    // What the last iteration made. The loop has run, or nobody could use it.
                    let vary = self.around(l);
                    let k = lp.recs.len();
                    let node = self.push(Node { args: [k as u32, l, NOR], vary, ..blank(Kind::Rec, n.ty, l) });
                    self.nest.loops[l as usize].recs.push(Rec { phi: Val::NONE, init: NOR, next: r, node, last: true });
                    k
                }
            };
            r = self.out(l, k as u32);
            changed = true;
        }
    }

    // ---- trip counts ----

    /// Is this integer surely not the largest one of its type? Something was compared with it, or it comes from smaller numbers.
    fn below_top(&mut self, v: Val, signed: bool, at: Block, facts: &Facts, depth: u32) -> bool {
        let i = *self.f.inst(v);
        let bits = i.ty.bits();
        let top = if signed { (1u64 << (bits - 1)) - 1 } else { u64::MAX >> (64 - bits) };
        match i.op {
            Op::IConst => return i.imm() != top,
            Op::ZExt => return true,
            Op::SExt if signed => return true,
            Op::LShr if self.f.as_iconst(i.vb()).is_some_and(|c| c > signed as u64) => return true,
            _ => {}
        }
        let p = side(self.polys, self.f, v, signed);
        if facts.less.iter().any(|k| k.strict && k.signed == signed && k.lo == p) {
            return true;
        }
        if i.op != Op::Phi || depth > 2 || i.b > 4 {
            return false;
        }
        let _ = at;
        let ins: Vec<(Val, Block)> = self.f.phi_pairs(v).collect();
        ins.into_iter().all(|(x, from)| {
            if self.f.op(x) == Op::IConst {
                return self.f.inst(x).imm() != top;
            }
            // What the branch taken from there says of it.
            let t = *self.f.inst(self.f.term(from));
            if t.op == Op::CondBr && t.b != t.c && self.f.op(t.va()) == Op::ICmp {
                let c = *self.f.inst(t.va());
                let p = if Block(t.b) == self.f.block_of(v) { c.ipred() } else { c.ipred().inverse() };
                let less = if signed { IPred::Slt } else { IPred::Ult };
                for (a, b, p) in [(c.va(), c.vb(), p), (c.vb(), c.va(), p.swapped())] {
                    if p == less && a == x {
                        return true;
                    }
                    // `y < 239` and x = y + 1.
                    let j = self.f.inst(x);
                    if p == less
                        && j.op == Op::Add
                        && j.va() == a
                        && let (Some(k), Some(d)) = (self.f.as_iconst(b), self.f.as_iconst(j.vb()))
                        && k <= top
                        && d < 1 << 20
                        && k < top - d
                    {
                        return true;
                    }
                }
            }
            x != v && self.below_top(x, signed, from, facts, depth + 1)
        })
    }

    fn trip(&mut self, l: u32, id: u32, from: Block, latch: Block, top_test: bool, loose: &[(Val, Val, bool, bool)]) -> Option<Trip> {
        let (h, exiting) = (self.nest.loops[id as usize].header, self.nest.loops[id as usize].exiting);
        let t = *self.f.inst(self.f.term(exiting));
        if t.op != Op::CondBr || t.b == t.c {
            return no(line!());
        }
        let c = *self.f.inst(t.va());
        if c.op != Op::ICmp || !self.f.ty(c.va()).is_int_or_ptr() || self.f.ty(c.va()).bits() > 64 {
            return no(line!());
        }
        let mut p = if self.loops.contains(l, Block(t.b)) { c.ipred() } else { c.ipred().inverse() };
        let (mut x, mut bound) = (c.va(), c.vb());
        let mut form = self.chain(x, h, l);
        if form.is_none() {
            (x, bound) = (bound, x);
            p = p.swapped();
            form = self.chain(x, h, l);
        }
        let (phi, dist, fsw, fuw) = form?;
        let iv = self.nest.loops[id as usize].ivs.iter().find(|i| i.phi == phi)?.clone();
        let &(_, next, nsw, nuw) = loose.iter().find(|i| i.0 == phi)?;
        let step = iv.step.as_const()?;
        let dist = dist.as_const()?;
        if step == 0 || step == i64::MIN {
            return no(line!());
        }
        let bits = self.f.ty(phi).bits();
        let wide = bits == 64;
        // `<=` as `<`: fine when the counter would overflow otherwise, which is then undefined.
        let signed = match p {
            IPred::Eq => return no(line!()),
            IPred::Ne => nsw || wide,
            _ => p.is_signed(),
        };
        let e = if signed { Ext::S } else { Ext::Z };
        let flagged = if signed { nsw && fsw || wide && p == IPred::Ne } else { nuw && fuw };
        let init = self.f.phi_from(phi, from)?;
        let start = self.polys.ext(self.f, init, e);
        let mut n = self.polys.ext(self.f, bound, e);
        if !self.invariant(&n, l) || !self.invariant(&start, l) {
            return no(line!());
        }
        // Steps of more than one land on the bound, or the counter wraps.
        if p == IPred::Ne && step.abs() > 1 && !(nsw && fsw || nuw && fuw) {
            return no(line!());
        }
        // First value tested.
        let first = start.offset(dist);
        let up = step > 0;
        let mut facts = Facts::at(self.f, self.cfg, self.dom, self.polys, h);
        facts.moved(self.f, self.polys, init);
        // `i <= n` is `i < n + 1`, but for the largest n of all: it never ends then.
        if wide && matches!(p, IPred::Sle | IPred::Ule) && up && !(signed && flagged) {
            if !self.below_top(bound, signed, h, &facts, 0) {
                // No loop that reads or writes further and further can go through the whole address space.
                self.nest.loops[id as usize].endless = true;
            }
            n = n.offset(1);
            p = if signed { IPred::Slt } else { IPred::Ult };
        }
        if !flagged {
            // Counting one by one towards the bound cannot jump over it.
            let toward = match p {
                IPred::Slt | IPred::Ult if up && step < 1 << 20 => {
                    // By larger steps: the bound must leave room for one.
                    let top = if signed { (1i128 << (bits - 1)) - 1 } else { (1i128 << bits) - 1 };
                    step == 1 || self.range(&n).is_some_and(|r| r.1 + step as i128 <= top && (signed || r.0 >= 0))
                }
                IPred::Sgt | IPred::Ugt => step == -1,
                // Down to a constant that the first number tested is not below. One is reached from anything but zero.
                IPred::Ne if !up && step == -1 && !signed => n.as_const().is_some_and(|c| {
                    c == 0
                        || c > 0 && self.range(&first).is_some_and(|r| r.0 >= c as i128)
                        || c == 1 && dist == 0 && facts.differ(self.f, self.polys, &first, &Poly::default())
                }),
                // A bound already passed is only met after going around zero. (One step short of the first test: see `nonzero`.)
                IPred::Ne => up && step == 1 && !signed && first.as_const().is_some_and(|c| {
                    let low = c - !top_test as i64;
                    c >= 0 && (low <= 0 || self.range(&n).is_some_and(|r| r.0 >= low as i128))
                        || facts.prove(self.f, self.polys, false, &first, &n, false)
                }),
                _ => false,
            };
            // The first value tested must be the exact one too.
            let exact = dist == 0 || start.as_const().is_some_and(|s| {
                let v = s as i128 + dist as i128;
                let (lo, hi) = if signed { (-(1i128 << (bits - 1)), 1i128 << (bits - 1)) } else { (0, 1i128 << bits.min(127)) };
                v >= lo && v < hi
            }) || dist == 1 && up && self.below_top(init, signed, from, &facts, 0)
                || self.range(&first).is_some_and(|(a, b)| {
                    let (lo, hi) = if signed { (-(1i128 << (bits - 1)), 1i128 << (bits - 1)) } else { (0, 1i128 << bits) };
                    a >= lo && b < hi
                });
            if !toward || !exact {
                return no(line!());
            }
        }
        match p {
            IPred::Slt | IPred::Ult | IPred::Sle | IPred::Ule if !up => return no(line!()),
            IPred::Sgt | IPred::Ugt | IPred::Sge | IPred::Uge if up => return no(line!()),
            IPred::Sle | IPred::Ule => {
                n = n.offset(1);
            }
            IPred::Sge | IPred::Uge => {
                n = n.offset(-1);
                if !signed {
                    return no(line!());
                }
            }
            _ => {}
        }
        // In the narrow case, and past that one, the counter never wrapped: both widened forms hold if one does.
        let atom = Poly::atom(self.nest.loops[id as usize].atom);
        if !wide {
            let i = start.add(&atom.scale(step));
            if self.polys.known(phi, e).is_none() {
                self.polys.set(phi, e, i.clone());
                if self.polys.known(next, e).is_none() {
                    self.polys.set(next, e, i.offset(step));
                }
            }
            // From zero up: the same number either way, as long as it stays below 2^(bits-1).
            if e == Ext::S && start.as_const().is_some_and(|s| s >= 0) && up && self.polys.known(phi, Ext::Z).is_none() {
                self.polys.set(phi, Ext::Z, i.clone());
                self.polys.set(next, Ext::Z, i.offset(step));
            }
        }
        let den = step.abs();
        let ne = p == IPred::Ne;
        let sp = if signed { IPred::Slt } else { IPred::Ult };
        let (lo, hi) = if up { (first.clone(), n.clone()) } else { (n.clone(), first.clone()) };
        let mut trip = if top_test {
            debug_assert!(latch != exiting);
            let sure = !ne && facts.prove(self.f, self.polys, signed, &lo, &hi, true);
            Trip { num: hi.sub(&lo), den, divides: ne, test: (!ne && !sure).then_some((sp, lo, hi)), least: 0, nonzero: sure, exact: None }
        } else {
            // One iteration came before the first test.
            let before = first.offset(-step);
            let (blo, bhi) = if up { (before, n) } else { (n, before) };
            let num = bhi.sub(&blo);
            let sure = ne || facts.prove(self.f, self.polys, signed, &blo, &bhi, true);
            let nonzero = !ne || facts.differ(self.f, self.polys, &blo, &bhi) || num.as_const().is_some_and(|c| c > 0);
            Trip { num, den, divides: ne, test: (!sure).then_some((sp, lo, hi)), least: 1, nonzero, exact: None }
        };
        if let Some((q, a, b)) = &trip.test
            && let (Some(a), Some(b)) = (a.as_const(), b.as_const())
        {
            if q.eval(a as u64, b as u64, 64) {
                trip.test = None;
            } else {
                trip.exact = Some(trip.least as u64);
            }
        }
        if trip.exact.is_none()
            && trip.test.is_none()
            && let Some(k) = trip.num.as_const()
        {
            trip.exact = Some((k as u64).div_ceil(den as u64));
        }
        // Counters start from zero: `i + 1` is at least one.
        trip.nonzero |= !top_test && trip.test.is_some()
            || trip.test.is_none()
                && trip.num.k > 0
                && trip.num.terms.iter().all(|&(m, c)| c > 0 && m[1] == 0 && matches!(self.polys.kind(m[0]), Atom::Iv(_)));
        if let Some(n) = trip.exact {
            trip.nonzero = n > 0;
            trip.test = None;
            (trip.num, trip.den) = (Poly::konst(n as i64), 1);
        }
        Some(trip)
    }
}

fn lane_ok(ty: Ty) -> bool {
    crate::cost::Cost::lane_ok(ty)
}

fn blank(kind: Kind, ty: Ty, home: u32) -> Node {
    Node { kind, op: Op::Nop, flags: Fl::NONE, sub: 0, ty, args: [NOR; 3], src: Val::NONE, home, pred: NOR, vary: 0, poly: u32::MAX }
}

impl Nest {
    pub fn node(&self, r: R) -> Option<&Node> {
        if r & OUT == 0 { self.nodes.get(r as usize) } else { None }
    }
    pub fn poly(&self, n: &Node) -> &Poly {
        &self.polys[n.poly as usize]
    }
    /// A constant of its own.
    pub fn constant(&mut self, ty: Ty, k: i64) -> R {
        self.polys.push(Poly::konst(k));
        self.poly_nodes.push(Vec::new());
        self.nodes.push(Node { poly: self.polys.len() as u32 - 1, ..blank(Kind::Affine, ty, 0) });
        self.nodes.len() as u32 - 1
    }
    /// Recomputes in which loops operations change, after some of their operands were found not to.
    pub fn refresh(&mut self, nodes: &[u32]) {
        for &id in nodes {
            let n = self.nodes[id as usize];
            if n.kind == Kind::Op {
                self.nodes[id as usize].vary =
                    n.args.iter().fold(0, |m, &a| if a & OUT == 0 { m | self.nodes[a as usize].vary } else { m });
            }
        }
    }
    /// Loads that nothing in the nest writes to only change with their address: says so, and what follows from it.
    pub fn settle(&mut self, polys: &Polys, calm: &[(u32, u32)]) {
        self.spread(calm);
        for l in 0..self.loops.len() {
            let lp = &self.loops[l];
            let mut m = self.node(lp.pred).map_or(0, |n| n.vary);
            let test = lp.trip.test.iter().flat_map(|t| [&t.1, &t.2]);
            for p in test.chain([&lp.trip.num]) {
                for (i, o) in self.loops.iter().enumerate() {
                    if p.has(o.atom) {
                        m |= 1 << i;
                    }
                }
                m = crate::leaf::atom_nodes(self, polys, p).iter().fold(m, |m, &a| m | self.nodes[a as usize].vary);
            }
            self.loops[l].depends = m;
        }
    }
    fn spread(&mut self, calm: &[(u32, u32)]) {
        for &(n, vary) in calm {
            self.nodes[n as usize].vary = vary;
        }
        for _ in 0..8 {
            let mut moved = false;
            for i in 0..self.nodes.len() {
                let n = self.nodes[i];
                let of = |r: R| if r & OUT == 0 { self.nodes[r as usize].vary } else { 0 };
                let new = match n.kind {
                    Kind::Op => n.args.iter().fold(0, |m, &a| m | of(a)),
                    Kind::Affine if !self.poly_nodes[n.poly as usize].is_empty() => {
                        let p = &self.polys[n.poly as usize];
                        let own = self.loops.iter().enumerate().fold(0, |m, (i, l)| if p.has(l.atom) { m | 1 << i } else { m });
                        self.poly_nodes[n.poly as usize].iter().fold(own, |m, &a| m | of(a))
                    }
                    _ => continue,
                };
                if new != n.vary {
                    self.nodes[i].vary = new;
                    moved = true;
                }
            }
            if !moved {
                return;
            }
        }
    }
    /// The instruction a node stands for, operands left out.
    pub fn proto(n: &Node) -> Inst {
        Inst { flags: n.flags, sub: n.sub, ..Inst::new(n.op, n.ty, 0, 0, 0) }
    }
    pub fn flag_arg(n: &Node) -> bool {
        n.op == Op::Intrin && has_flag(Intrinsic::from(n.sub))
    }
    pub fn fpred(n: &Node) -> FPred {
        FPred::from(n.sub)
    }
}

/// For debugging: loops, nodes and recurrences.
impl std::fmt::Debug for Nest {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let r = |r: R| match outer(r) {
            _ if r == NOR => "-".to_string(),
            Some(v) => format!("v{}", v.0),
            None => format!("n{r}"),
        };
        for (i, l) in self.loops.iter().enumerate() {
            writeln!(f, "L{i} in {} trip {:?} pred {} atom {} before {:?} after {:?}", l.parent as i32, l.trip, r(l.pred), l.atom, l.before, l.after)?;
            for x in &l.recs {
                writeln!(f, "  rec n{} init {} next {} last {}", x.node, r(x.init), r(x.next), x.last)?;
            }
            writeln!(f, "  items {:?}", l.items)?;
        }
        for (i, n) in self.nodes.iter().enumerate() {
            let p = if n.poly != u32::MAX { format!("{:?}", self.polys[n.poly as usize]) } else { String::new() };
            let a: Vec<String> = n.args.iter().filter(|&&a| a != NOR).map(|&a| r(a)).collect();
            writeln!(f, "n{i} L{} {:?} {:?} {:?} ({}) pred {} vary {:b} src v{} {p}", n.home as i32, n.kind, n.op, n.ty, a.join(" "), r(n.pred), n.vary, n.src.0 as i32)?;
        }
        Ok(())
    }
}
