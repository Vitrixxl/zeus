//! Writes a lifted nest back as instructions, with several iterations of its loops side by side.
//!
//! A value of the nest is asked for by node and by *copy*: which iteration, among those that run together, of each widened loop
//! around it. Along one of these loops, the vector one, copies go by groups of `vf` lanes. Values are made on demand, where the
//! deepest loop they depend on is open, and kept until that loop closes. Loads and stores are made in program order.
use crate::cost::Cost;
use crate::lift::{Kind, NOR, Nest, Node, OUT, R, outer};
use crate::mesh::{self, Mesh};
use crate::poly::{Atom, Ext, Poly, Polys};
use crate::slp::{const_vector, merge_alias, splat};
use zeus_ir::util::Map;
use zeus_ir::{Block, Ctx, Fl, Func, IPred, Inst, Intrinsic, Mem as Access, Op, Ty, Val};

/// Iteration offsets, one per widened loop (see [`Gen::dims`]).
pub type Copy4 = [u16; 4];

/// How an access is made along the vector loop.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Way {
    /// One address for all lanes.
    Same,
    /// Side by side.
    Row,
    /// Side by side, last lane first.
    Back,
    /// Member of a group (index in [`Gen::groups`], place in the group).
    Group(u32, u32),
    /// One by one.
    Each,
    /// Side by side along the innermost loop, of which as many iterations run together: squares are read by rows and turned round.
    Cross,
}

/// Neighbouring accesses that together cover a structure.
#[derive(Clone, Debug)]
pub struct Group {
    /// Node of each member, NOR for a hole.
    pub members: Vec<u32>,
    pub write: bool,
    /// Made with the first member for loads, the last one for stores.
    pub at: u32,
    /// Its first byte.
    pub start: Poly,
    /// Stores: every field is computed the same way from fields of other groups, so that whole vectors can be kept in memory order.
    pub rolled: bool,
    /// Loads: such a computation uses it.
    pub raw: bool,
}

pub struct Level {
    /// Loop of the nest, or `u32::MAX` around it.
    pub l: u32,
    /// Counter: value for copy 0.
    pub iv: Val,
    pub width: u32,
    /// Where values of this level go while a deeper loop is open.
    gate: Val,
    header: Block,
    /// What must be forgotten when it closes.
    made: Vec<Key>,
    /// (phi, value for the next turn)
    phis: Vec<(Val, Val)>,
    /// Block that enters it.
    pre: Block,
    /// Not really a loop: see [`Gen::pretend`].
    fake: bool,
    /// Sums made, in order.
    log: Vec<Poly>,
}

/// Node, copy, and form: 0 for a scalar, `1 + dimension of the lanes | log2(lanes) << 3` for a vector.
type Key = (u32, Copy4, u8);

pub struct Gen<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a mut Func,
    pub nest: &'a Nest,
    pub polys: &'a Polys,
    pub cost: Cost,
    pub levels: Vec<Level>,
    /// Widened loops: their place in a `Copy4`.
    pub dims: Vec<u32>,
    /// Vector loop and lanes. 1 lane: all scalar.
    pub vloop: u32,
    pub vf: u32,
    /// By node: how accesses are made. `Each` by default.
    pub ways: Map<u32, Way>,
    pub groups: Vec<Group>,
    /// Vectors of a group of loads as they are in memory: (group, copy, rank).
    rows: Map<(u32, Copy4, u32), Val>,
    /// By node: wanted as vectors, wanted lane by lane.
    pub need: Vec<u8>,
    cache: Map<Key, Val>,
    /// By node: the open loop it is made in, for those that stay deeper than what they vary with (a load under a condition, what an inner loop
    /// ends with), and all that is computed from them.
    low: Map<u32, usize>,
    /// Forms of vectors made so far.
    forms: Vec<u8>,
    sums: Vec<Map<Poly, Val>>,
    pub cur: Block,
    /// Recurrences that are the value something had one iteration before: a vector of which the last lane is that of the last turn.
    pub before: Map<(u32, u32), Val>,
    /// Recurrence values given from outside: (loop, recurrence, copy, as a vector).
    pub recs: Map<(u32, u32, Copy4, bool), Val>,
    /// What recurrences ended with.
    pub outs: Map<(u32, u32, Copy4), Val>,
    pub failed: Option<&'static str>,
    /// What the code being written replaces: where it comes from, with `-g`.
    from: Val,
}

/// Alignment (log2) of an address `by` bytes away from one aligned to `align`.
pub fn align_past(align: u8, by: i64) -> u8 {
    if by == 0 { align } else { align.min(by.trailing_zeros() as u8) }
}

pub const VECTOR: u8 = 1;
pub const LANES: u8 = 2;

impl<'a> Gen<'a> {
    pub fn new(ctx: &'a Ctx, f: &'a mut Func, nest: &'a Nest, polys: &'a Polys, cost: Cost) -> Gen<'a> {
        let n = nest.nodes.len();
        Gen {
            ctx,
            f,
            nest,
            polys,
            cost,
            levels: Vec::new(),
            dims: Vec::new(),
            vloop: u32::MAX,
            vf: 1,
            ways: Map::default(),
            groups: Vec::new(),
            rows: Map::default(),
            need: vec![0; n],
            cache: Map::default(),
            low: Map::default(),
            forms: Vec::new(),
            sums: Vec::new(),
            cur: Block::NONE,
            before: Map::default(),
            recs: Map::default(),
            outs: Map::default(),
            failed: None,
            from: Val::NONE,
        }
    }

    // ---- where things go ----

    /// Starts writing in `b`: what depends on no open loop goes there.
    pub fn enter(&mut self, b: Block) {
        self.levels.push(Level {
            l: u32::MAX,
            iv: Val::NONE,
            width: 1,
            gate: Val::NONE,
            header: b,
            made: Vec::new(),
            phis: Vec::new(),
            pre: Block::NONE,
            fake: false,
            log: Vec::new(),
        });
        self.sums.push(Map::default());
        self.cur = b;
    }
    /// Forgets everything: the next `enter` starts from nothing.
    pub fn reset(&mut self) {
        self.levels.clear();
        self.sums.clear();
        self.cache.clear();
        self.recs.clear();
    }
    /// Opens a loop that counts from `start` by `width`. `cur` becomes its header.
    pub fn open(&mut self, l: u32, start: Val, width: u32) {
        let header = self.f.add_block();
        let pre = self.cur;
        let gate = self.f.push(pre, Inst::br(header));
        let around = self.levels.last_mut().unwrap();
        if around.gate.is_none() {
            around.gate = gate;
        }
        let phi = self.f.push(header, Inst::new(Op::Phi, Ty::I64, 0, 0, 0));
        let step = self.f.iconst(Ty::I64, width as u64);
        let next = self.f.push(header, Inst::bin(Op::Add, Ty::I64, phi, step).with(Fl::NUW));
        self.levels.push(Level {
            l,
            iv: phi,
            width,
            gate: Val::NONE,
            header,
            made: Vec::new(),
            phis: vec![(phi, next)],
            pre,
            fake: false,
            log: Vec::new(),
        });
        self.f.insts[phi.ix()].a = start.0;
        self.sums.push(Map::default());
        self.cur = header;
    }
    /// Goes on in a new block when `cond` holds. What is made for the current level later on still goes before the branch.
    pub fn guard(&mut self, cond: Val) -> Block {
        let (yes, from) = (self.f.add_block(), self.cur);
        let gate = self.f.push(from, Inst::cond_br(cond, yes, Block(u32::MAX - 1)));
        self.levels.last_mut().unwrap().gate = gate;
        self.cur = yes;
        from
    }
    /// Like `guard`, for code of the current level itself: what it makes is forgotten by `rejoin`.
    pub fn split(&mut self, cond: Val) -> (Block, usize, usize) {
        let from = self.guard(cond);
        self.levels.last_mut().unwrap().gate = Val::NONE;
        let (made, log) = self.mark();
        (from, made, log)
    }
    pub fn rejoin(&mut self, (from, made, log): (Block, usize, usize)) -> Block {
        self.forget((made, log));
        self.join(from)
    }
    /// What the current level has made so far.
    pub fn mark(&self) -> (usize, usize) {
        let lv = self.levels.last().unwrap();
        (lv.made.len(), lv.log.len())
    }
    /// What it made since then is not known everywhere from now on.
    pub fn forget(&mut self, (made, log): (usize, usize)) {
        let lv = self.levels.last_mut().unwrap();
        for k in lv.made.drain(made..) {
            self.cache.remove(&k);
        }
        for p in lv.log.drain(log..) {
            self.sums.last_mut().unwrap().remove(&p);
        }
    }
    /// Ends what `guard` started. Gives the block that comes from the guarded code; both meet in the new current block.
    pub fn join(&mut self, from: Block) -> Block {
        let after = self.f.add_block();
        let end = self.cur;
        self.f.push(end, Inst::br(after));
        self.f.map_succs(self.f.term(from), |s| if s.0 == u32::MAX - 1 { after } else { s });
        self.levels.last_mut().unwrap().gate = Val::NONE;
        self.cur = after;
        end
    }
    /// Makes loop `l` look open with its counter at `iv`, in the current block and without a loop.
    pub fn pretend(&mut self, l: u32, iv: Val, width: u32) {
        let (header, pre) = (self.cur, self.cur);
        let gate = self.f.push(self.cur, Inst::NOP);
        self.levels.last_mut().unwrap().gate = gate;
        self.levels.push(Level { l, iv, width, gate: Val::NONE, header, made: Vec::new(), log: Vec::new(), phis: Vec::new(), pre, fake: true });
        self.sums.push(Map::default());
    }
    pub fn drop_pretended(&mut self) {
        let lv = self.levels.pop().unwrap();
        self.sums.pop();
        for k in lv.made {
            self.cache.remove(&k);
        }
        self.rise();
        let around = self.levels.last_mut().unwrap();
        let gate = std::mem::replace(&mut around.gate, Val::NONE);
        self.f.remove(gate);
    }
    /// Counter of the next turn of the innermost open loop.
    pub fn next_iv(&self) -> Val {
        self.levels.last().unwrap().phis[0].1
    }
    pub fn level_header(&self) -> Block {
        self.levels.last().unwrap().header
    }
    /// A phi of the innermost open loop; its next value is given at the end.
    pub fn phi(&mut self, ty: Ty, init: Val) -> Val {
        let lv = self.levels.last_mut().unwrap();
        let first = self.f.blocks[lv.header.ix()].first;
        let p = self.f.insert_before(first, Inst::new(Op::Phi, ty, init.0, 0, 0));
        lv.phis.push((p, Val::NONE));
        p
    }
    pub fn set_next(&mut self, phi: Val, next: Val) {
        let lv = self.levels.last_mut().unwrap();
        lv.phis.iter_mut().find(|p| p.0 == phi).unwrap().1 = next;
    }
    /// Closes the innermost loop: again while `more`, else to a new block, which becomes the current one.
    pub fn close(&mut self, more: Val) {
        let lv = self.levels.pop().unwrap();
        self.sums.pop();
        for k in lv.made {
            self.cache.remove(&k);
        }
        self.rise();
        let after = self.f.add_block();
        self.f.push(self.cur, Inst::cond_br(more, lv.header, after));
        for (p, next) in lv.phis {
            let init = Val(self.f.inst(p).a);
            debug_assert!(next.is_some());
            let i = self.f.phi(self.f.ty(p), &[(init, lv.pre), (next, self.cur)]);
            *self.f.inst_mut(p) = i;
        }
        self.cur = after;
        self.levels.last_mut().unwrap().gate = Val::NONE;
    }

    pub fn put(&mut self, level: usize, i: Inst) -> Val {
        self.f.next_place(self.from);
        let gate = self.levels[level].gate;
        if gate.is_none() { self.f.push(self.cur, i) } else { self.f.insert_before(gate, i) }
    }
    pub fn here(&mut self, i: Inst) -> Val {
        self.put(self.levels.len() - 1, i)
    }
    /// Deepest open loop among these.
    fn level_of(&self, vary: u32) -> usize {
        (1..self.levels.len()).rev().find(|&i| vary >> self.levels[i].l & 1 != 0).unwrap_or(0)
    }
    /// Where the value of a node can be made: with all that it is computed from.
    fn level_at(&self, r: u32) -> usize {
        let own = self.level_of(self.nest.nodes[r as usize].vary);
        self.low.get(&r).map_or(own, |&l| own.max(l.min(self.levels.len() - 1)))
    }
    /// Node `r` was made at `level`, deeper than what it varies with: what reads it stays there too.
    fn sink(&mut self, r: u32, level: usize) {
        if self.low.get(&r).is_some_and(|&l| l >= level) {
            return;
        }
        self.low.insert(r, level);
        // Operands mostly come first, but for nodes added later.
        let mut again = true;
        while again {
            again = false;
            for (i, n) in self.nest.nodes.iter().enumerate() {
                let i = i as u32;
                if n.kind == Kind::Rec || self.low.get(&i).is_some_and(|&l| l >= level) {
                    continue;
                }
                let atoms = if n.poly != u32::MAX { crate::leaf::poly_nodes(self.nest, n.poly) } else { &[] };
                let on = |a: &u32| *a != NOR && *a & OUT == 0 && self.low.get(a).is_some_and(|&l| l >= level);
                if n.kind != Kind::Out && n.args.iter().any(on) || on(&n.pred) || atoms.iter().any(on) {
                    self.low.insert(i, level);
                    again = true;
                }
            }
        }
    }
    /// Forgets what was deeper than the loops still open.
    fn rise(&mut self) {
        let open = self.levels.len();
        self.low.retain(|_, l| *l < open);
    }
    fn keep(&mut self, level: usize, k: Key, v: Val) -> Val {
        self.cache.insert(k, v);
        self.levels[level].made.push(k);
        v
    }
    /// The form of vectors in the current code.
    fn form(&mut self) -> u8 {
        let d = self.dim(self.vloop).unwrap_or(7) as u8;
        let f = 1 + d | (self.vf.ilog2() as u8) << 3;
        if !self.forms.contains(&f) {
            self.forms.push(f);
        }
        f
    }
    /// Records the value of a node made by someone else.
    pub fn define(&mut self, r: u32, c: Copy4, vector: bool, v: Val) {
        let form = if vector { self.form() } else { 0 };
        let vary = self.nest.nodes[r as usize].vary;
        let c = self.norm(c, vary);
        let level = self.levels.len() - 1;
        if level > self.level_of(vary) {
            self.sink(r, level);
        }
        self.keep(level, (r, c, form), v);
    }
    pub fn known(&mut self, r: u32, c: Copy4, vector: bool) -> Option<Val> {
        let form = if vector { self.form() } else { 0 };
        let c = self.norm(c, self.nest.nodes[r as usize].vary);
        self.cache.get(&(r, c, form)).copied()
    }
    pub fn dim(&self, l: u32) -> Option<usize> {
        self.dims.iter().position(|&d| d == l)
    }
    pub fn norm(&self, mut c: Copy4, vary: u32) -> Copy4 {
        for (i, &l) in self.dims.iter().enumerate() {
            if vary >> l & 1 == 0 {
                c[i] = 0;
            }
        }
        c
    }
    /// The nest cannot be written this way after all: a mistake in what comes before. The function is put back as it was.
    fn broken(&mut self, why: &'static str) {
        if self.failed.is_none() && crate::VERBOSE.load(std::sync::atomic::Ordering::Relaxed) {
            eprintln!("{why}\n{}", std::backtrace::Backtrace::force_capture());
        }
        self.failed.get_or_insert(why);
    }
    fn fail<T: From<Val>>(&mut self, why: &'static str) -> T {
        self.broken(why);
        T::from(self.f.poison(Ty::I64))
    }
    fn fail_ty(&mut self, why: &'static str, ty: Ty) -> Val {
        self.broken(why);
        self.f.poison(ty)
    }
    pub fn varies_v(&self, vary: u32) -> bool {
        self.vf > 1 && vary >> self.vloop & 1 != 0
    }

    // ---- integers and addresses ----

    /// The poly at this copy: counters moved, so that only those of copy 0 are left.
    pub fn at_copy(&mut self, p: &Poly, c: &Copy4) -> Poly {
        let mut p = p.clone();
        for i in 0..self.dims.len() {
            if c[i] != 0 {
                let a = self.nest.loops[self.dims[i] as usize].atom;
                match p.subst(a, &Poly::atom(a).offset(c[i] as i64)) {
                    Some(q) => p = q,
                    None => return self.fail_poly("degree"),
                }
            }
        }
        p
    }
    fn fail_poly(&mut self, why: &'static str) -> Poly {
        self.broken(why);
        Poly::default()
    }
    fn atom_level(&self, a: u32) -> usize {
        match self.polys.kind(a) {
            Atom::Sym(_) => 0,
            Atom::Iv(h) => self
                .levels
                .iter()
                .position(|l| l.l != u32::MAX && self.nest.loops[l.l as usize].header.0 == h)
                .unwrap_or(0),
            Atom::Val(v, _) => match self.nest.node_of.get(&v) {
                Some(&r) if r & OUT == 0 => self.level_at(r),
                _ => 0,
            },
        }
    }
    fn is_ptr_atom(&self, a: u32) -> bool {
        match self.polys.kind(a) {
            Atom::Sym(_) => true,
            Atom::Val(v, _) => self.f.ty(v).is_ptr(),
            Atom::Iv(_) => false,
        }
    }
    /// An atom as a 64-bit integer or a pointer.
    fn atom_val(&mut self, a: u32, c: &Copy4) -> Val {
        match self.polys.kind(a) {
            Atom::Sym(s) => self.f.sym_addr(zeus_ir::Sym(s), 0),
            Atom::Iv(h) => {
                let l = self.levels.iter().find(|l| l.l != u32::MAX && self.nest.loops[l.l as usize].header.0 == h);
                match l {
                    Some(l) => l.iv,
                    None => self.fail("counter of a closed loop"),
                }
            }
            Atom::Val(v, e) => {
                let r = self.nest.node_of.get(&v).copied().unwrap_or(v.0 | OUT);
                let x = self.scalar(r, *c);
                if self.f.ty(x).bits() == 64 {
                    return x;
                }
                // Widened next to where it is made.
                let key = Poly::atom(a);
                let vary = self.nest.node(r).map_or(0, |n| n.vary);
                let c = self.norm(*c, vary);
                let level = if r & OUT == 0 { self.level_at(r) } else { 0 };
                if c == [0; 4]
                    && let Some(&w) = self.sums[level].get(&key)
                {
                    return w;
                }
                let w = self.put(level, Inst::un(if e == Ext::S { Op::SExt } else { Op::ZExt }, Ty::I64, x));
                if c == [0; 4] {
                    self.levels[level].log.push(key.clone());
                    self.sums[level].insert(key, w);
                }
                w
            }
        }
    }
    fn regular(&self, p: &Poly) -> bool {
        p.terms.iter().all(|(m, _)| {
            m.iter().filter(|&&a| a != 0).all(|&a| match self.polys.kind(a) {
                Atom::Val(v, _) => self.nest.node_of.get(&v).is_none_or(|r| r & OUT != 0),
                _ => true,
            })
        })
    }

    /// `p`, an integer or an address, as a base value (with pointer type if there is one in there) and a constant to add.
    /// `c` only serves values that are not counters: these must have been moved already.
    fn sum(&mut self, p: &Poly, c: &Copy4) -> (Val, i64) {
        let k = p.k;
        let body = Poly { k: 0, terms: p.terms.clone() };
        if body.terms.is_empty() {
            return (Val::NONE, k);
        }
        // Several copies share this only if it is made of counters and outside values.
        let shared = self.regular(&body);
        let level = body
            .terms
            .iter()
            .map(|(m, _)| m.iter().filter(|&&a| a != 0).map(|&a| self.atom_level(a)).max().unwrap())
            .max()
            .unwrap();
        if shared && let Some(&v) = self.sums[level].get(&body) {
            return (v, k);
        }
        // What changes at this level, and what does not.
        let (mut low, mut high) = (Poly::default(), Poly::default());
        for &(m, v) in &body.terms {
            let l = m.iter().filter(|&&a| a != 0).map(|&a| self.atom_level(a)).max().unwrap();
            if l == level && level > 0 { high.terms.push((m, v)) } else { low.terms.push((m, v)) }
        }
        let mut acc = Val::NONE;
        if level > 0 {
            if !low.terms.is_empty() {
                acc = self.sum(&low, c).0;
            }
        } else {
            // The pointer first.
            if let Some(i) = low.terms.iter().position(|&(m, v)| v == 1 && m[1] == 0 && self.is_ptr_atom(m[0])) {
                let (m, _) = low.terms.remove(i);
                acc = self.atom_val(m[0], c);
            }
            high = low;
        }
        while let Some(&(m, _)) = high.terms.first() {
            // Factor the deepest atom of the term.
            let a = m.into_iter().filter(|&a| a != 0).max_by_key(|&a| (self.atom_level(a), a)).unwrap();
            let Some((coef, left)) = high.split(a) else {
                // A square: this term alone, factor by factor.
                let (m, k) = high.terms.remove(0);
                let mut x = Val::NONE;
                for a in m.into_iter().filter(|&a| a != 0) {
                    let y = self.atom_val(a, c);
                    x = if x.is_none() { y } else { self.put(level, Inst::bin(Op::Mul, Ty::I64, x, y)) };
                }
                acc = self.add_mul(level, acc, x, &Poly::konst(k), c);
                continue;
            };
            high = left;
            let x = self.atom_val(a, c);
            let ptr = self.f.ty(x).is_ptr();
            if ptr && coef.as_const() == Some(1) && (acc.is_none() || !self.f.ty(acc).is_ptr()) {
                acc = if acc.is_none() { x } else { self.put(level, Inst::gep(x, acc, 1, 0)) };
                continue;
            }
            let x = if ptr { self.put(level, Inst::un(Op::PtrToInt, Ty::I64, x)) } else { x };
            acc = self.add_mul(level, acc, x, &coef, c);
        }
        if shared {
            self.levels[level].log.push(body.clone());
            self.sums[level].insert(body, acc);
        }
        (acc, k)
    }
    /// `acc + x * coef`
    fn add_mul(&mut self, level: usize, acc: Val, x: Val, coef: &Poly, c: &Copy4) -> Val {
        let is_ptr = acc.is_some() && self.f.ty(acc).is_ptr();
        if let Some(k) = coef.as_const() {
            if is_ptr && k > 0 && k <= u16::MAX as i64 {
                return self.put(level, Inst::gep(acc, x, k as u16, 0));
            }
            let y = if k == 1 {
                x
            } else {
                let k = self.f.iconst(Ty::I64, k as u64);
                self.put(level, Inst::bin(Op::Mul, Ty::I64, x, k))
            };
            return self.plus(level, acc, y);
        }
        let by = self.int(coef, c);
        let y = self.put(level, Inst::bin(Op::Mul, Ty::I64, x, by));
        self.plus(level, acc, y)
    }
    fn plus(&mut self, level: usize, acc: Val, y: Val) -> Val {
        if acc.is_none() {
            y
        } else if self.f.ty(acc).is_ptr() {
            self.put(level, Inst::gep(acc, y, 1, 0))
        } else {
            self.put(level, Inst::bin(Op::Add, Ty::I64, acc, y))
        }
    }
    /// A polynomial as an i64 (or a pointer if it holds one).
    pub fn int(&mut self, p: &Poly, c: &Copy4) -> Val {
        let (v, k) = self.sum(p, c);
        if v.is_none() {
            return self.f.iconst(Ty::I64, k as u64);
        }
        if k == 0 {
            return v;
        }
        let level = p.terms.iter().flat_map(|t| t.0).filter(|&a| a != 0).map(|a| self.atom_level(a)).max().unwrap_or(0);
        if self.f.ty(v).is_ptr() {
            return self.offset(level, v, k);
        }
        let k = self.f.iconst(Ty::I64, k as u64);
        self.put(level, Inst::bin(Op::Add, Ty::I64, v, k))
    }
    fn offset(&mut self, level: usize, p: Val, k: i64) -> Val {
        if k == 0 {
            p
        } else if let Ok(k) = i32::try_from(k) {
            self.put(level, Inst::offset(p, k))
        } else {
            let k = self.f.iconst(Ty::I64, k as u64);
            self.put(level, Inst::gep(p, k, 1, 0))
        }
    }
    /// The address `p` at copy `c`, moved by `extra` bytes.
    pub fn address(&mut self, p: &Poly, c: &Copy4, extra: i64) -> Val {
        let p = self.at_copy(p, c);
        self.place(&p, c, extra)
    }
    /// The same when the counters in `p` have been moved to copy `c` already.
    pub fn place(&mut self, p: &Poly, c: &Copy4, extra: i64) -> Val {
        let (v, k) = self.sum(p, c);
        if v.is_none() {
            return self.f.iconst(Ty::PTR, k.wrapping_add(extra) as u64);
        }
        let v = if self.f.ty(v).is_ptr() { v } else { self.here(Inst::un(Op::IntToPtr, Ty::PTR, v)) };
        self.offset(self.levels.len() - 1, v, k.wrapping_add(extra))
    }

    /// Cuts an i64 (or a pointer) to type `ty`.
    fn cut(&mut self, level: usize, v: Val, ty: Ty) -> Val {
        let from = self.f.ty(v);
        if from == ty {
            return v;
        }
        if ty.is_float() {
            // Only the constant zero comes this way.
            return self.f.zero(ty);
        }
        if let Some(k) = self.f.as_iconst(v)
            && from != Ty::PTR
        {
            return self.f.iconst(ty, k);
        }
        let v = if from.is_ptr() { self.put(level, Inst::un(Op::PtrToInt, Ty::I64, v)) } else { v };
        if ty.is_ptr() {
            self.put(level, Inst::un(Op::IntToPtr, ty, v))
        } else if ty.bits() < 64 {
            self.put(level, Inst::un(Op::Trunc, ty, v))
        } else {
            v
        }
    }

    // ---- values ----

    pub fn scalar(&mut self, r: R, c: Copy4) -> Val {
        if let Some(v) = outer(r) {
            return v;
        }
        let n = self.nest.nodes[r as usize];
        let c = self.norm(c, n.vary);
        if let Some(&v) = self.cache.get(&(r, c, 0)) {
            return v;
        }
        let level = self.level_at(r);
        // Take it from a vector if there is one.
        for i in 0..self.forms.len() {
            let form = self.forms[i];
            let (d, vf) = ((form as usize & 7) - 1, 1u16 << (form >> 3));
            if d >= self.dims.len() || n.vary >> self.dims[d] & 1 == 0 {
                continue;
            }
            let mut base = c;
            let lane = base[d] % vf;
            base[d] -= lane;
            if let Some(&v) = self.cache.get(&(r, base, form)) {
                let k = self.f.iconst(Ty::I32, lane as u64);
                let x = self.put(level, Inst::new(Op::ExtractElt, n.ty, v.0, k.0, 0));
                return self.keep(level, (r, c, 0), x);
            }
        }
        let v = match n.kind {
            Kind::Affine => {
                let p = self.nest.poly(&n).clone();
                let p = self.at_copy(&p, &c);
                let v = self.int(&p, &c);
                self.cut(level, v, n.ty)
            }
            Kind::Op => {
                let mut a = [Val::NONE; 3];
                for i in 0..3 {
                    if n.args[i] != NOR {
                        a[i] = self.scalar(n.args[i], c);
                    }
                }
                if n.pred != NOR {
                    let on = self.scalar(n.pred, c);
                    let one = self.f.iconst(n.ty, 1);
                    a[1] = self.put(level, Inst::select(n.ty, on, a[1], one));
                }
                self.make(level, &n, n.ty, &a)
            }
            Kind::Rec => {
                if let Some(&v) = self.recs.get(&(n.args[1], n.args[0], c, false)) {
                    return v;
                }
                // The previous copy's result.
                let d = self.dim(n.args[1]);
                match d {
                    Some(d) if c[d] == 0 && self.before.contains_key(&(n.args[1], n.args[0])) => {
                        let v = self.before[&(n.args[1], n.args[0])];
                        let k = self.f.iconst(Ty::I32, self.vf as u64 - 1);
                        self.put(level, Inst::new(Op::ExtractElt, n.ty, v.0, k.0, 0))
                    }
                    Some(d) if c[d] > 0 => {
                        let mut before = c;
                        before[d] -= 1;
                        let next = self.nest.loops[n.args[1] as usize].recs[n.args[0] as usize].next;
                        return self.scalar(next, before);
                    }
                    _ => self.fail_ty("recurrence", n.ty),
                }
            }
            Kind::Out => match self.outs.get(&(n.args[1], n.args[0], c)) {
                Some(&v) => return v,
                None => self.fail_ty("loop result", n.ty),
            },
            Kind::Load | Kind::Store => self.fail_ty("load out of order", n.ty),
        };
        self.keep(level, (r, c, 0), v)
    }

    /// An operation on scalars or vectors.
    pub fn make(&mut self, level: usize, n: &Node, ty: Ty, a: &[Val; 3]) -> Val {
        self.from = n.src;
        if n.op == Op::Xor && n.src.is_none() {
            // A negated condition.
            let ones = if ty.is_vec() { self.ones(ty) } else { self.f.iconst(Ty::I1, 1) };
            return self.put(level, Inst::bin(Op::Xor, ty, a[0], ones));
        }
        if n.op == Op::Intrin {
            let args: Vec<Val> = a.iter().copied().filter(|v| v.is_some()).collect();
            let at = self.f.add_extra_vals(&args);
            return self.put(level, Inst { a: at, b: args.len() as u32, ty, ..Nest::proto(n) });
        }
        let get = |v: Val| if v.is_none() { 0 } else { v.0 };
        self.put(level, Inst { a: get(a[0]), b: get(a[1]), c: get(a[2]), ty, ..Nest::proto(n) })
    }
    fn ones(&mut self, ty: Ty) -> Val {
        let one = self.f.iconst(ty.scalar(), u64::MAX);
        const_vector(self.f, ty, &vec![one; ty.lanes() as usize])
    }

    pub fn vty(&self, t: Ty) -> Ty {
        Ty::vec(self.vf, t).unwrap()
    }
    pub fn splat_at(&mut self, level: usize, x: Val) -> Val {
        let ty = self.vty(self.f.ty(x));
        let gate = self.levels[level].gate;
        if gate.is_some() {
            return splat(self.f, ty, x, gate, |_| {});
        }
        // At the end of an open block: behind a placeholder.
        let mark = self.f.push(self.cur, Inst::NOP);
        let v = splat(self.f, ty, x, mark, |_| {});
        self.f.remove(mark);
        v
    }

    /// Lanes `c[vloop] ..` of a value; `c[vloop]` is a multiple of `vf`.
    pub fn vector(&mut self, r: R, c: Copy4) -> Val {
        if let Some(v) = outer(r) {
            // Splats of outside values live around the nest.
            let form = 64 | (self.vf.ilog2() as u8) << 3;
            if let Some(&s) = self.cache.get(&(r, [0; 4], form)) {
                return s;
            }
            let s = self.splat_at(0, v);
            return self.keep(0, (r, [0; 4], form), s);
        }
        let n = self.nest.nodes[r as usize];
        let c = self.norm(c, n.vary);
        // Copies of one value on every lane do not depend on where the lanes come from.
        let form = if self.varies_v(n.vary) { self.form() } else { 64 | (self.vf.ilog2() as u8) << 3 };
        if let Some(&v) = self.cache.get(&(r, c, form)) {
            return v;
        }
        let level = self.level_at(r);
        if !self.varies_v(n.vary) {
            let x = self.scalar(r, c);
            let s = self.splat_at(level, x);
            return self.keep(level, (r, c, form), s);
        }
        let ty = self.vty(n.ty);
        let v = match n.kind {
            Kind::Affine => self.counter_vector(r, &n, c),
            Kind::Op => {
                let mut a = [Val::NONE; 3];
                let args = n.args.iter().filter(|&&a| a != NOR).count();
                for i in 0..args {
                    // Flags stay scalar, and so does a condition common to all lanes.
                    let one = Nest::flag_arg(&n) && i == args - 1
                        || n.op == Op::Select && i == 0 && !self.varies_v(self.nest.node(n.args[0]).map_or(0, |n| n.vary));
                    a[i] = if one { self.scalar(n.args[i], c) } else { self.vector(n.args[i], c) };
                }
                if n.pred != NOR {
                    // A division that may not run on every lane.
                    let on = self.vector(n.pred, c);
                    let one = self.f.iconst(n.ty, 1);
                    let one = const_vector(self.f, ty, &vec![one; self.vf as usize]);
                    a[1] = self.put(level, Inst::select(ty, on, a[1], one));
                }
                self.make(level, &n, ty, &a)
            }
            Kind::Rec if self.before.contains_key(&(n.args[1], n.args[0])) => {
                // The last lane of the group before, then all but the last one of this group.
                let d = self.dim(self.vloop).unwrap();
                let next = self.nest.loops[n.args[1] as usize].recs[n.args[0] as usize].next;
                let old = if c[d] == 0 {
                    self.before[&(n.args[1], n.args[0])]
                } else {
                    let mut b = c;
                    b[d] -= self.vf as u16;
                    self.vector(next, b)
                };
                let new = self.vector(next, c);
                let mask: Vec<u32> = (0..self.vf).map(|i| self.vf - 1 + i).collect();
                self.shuffle(old, new, &mask)
            }
            Kind::Rec if self.recs.contains_key(&(n.args[1], n.args[0], c, true)) => return self.recs[&(n.args[1], n.args[0], c, true)],
            Kind::Rec => match self.dim(n.args[1]) {
                // The previous copy's result.
                Some(d) if c[d] > 0 && n.args[1] != self.vloop => {
                    let mut before = c;
                    before[d] -= 1;
                    let next = self.nest.loops[n.args[1] as usize].recs[n.args[0] as usize].next;
                    return self.vector(next, before);
                }
                _ => self.collect(level, r, c, ty),
            },
            _ => {
                // Lane by lane.
                self.collect(level, r, c, ty)
            }
        };
        self.keep(level, (r, c, form), v)
    }
    /// A vector out of scalars that exist.
    fn collect(&mut self, level: usize, r: R, c: Copy4, ty: Ty) -> Val {
        let d = self.dim(self.vloop).unwrap();
        let mut v = self.f.poison(ty);
        for i in 0..self.vf {
            let mut c = c;
            c[d] += i as u16;
            let x = self.scalar(r, c);
            let k = self.f.iconst(Ty::I32, i as u64);
            v = self.put(level, Inst::new(Op::InsertElt, ty, v.0, x.0, k.0));
        }
        v
    }

    /// Lanes of a counter: a phi of its own, that jumps a whole turn at a time.
    fn counter_vector(&mut self, id: u32, n: &Node, c: Copy4) -> Val {
        let p = self.nest.poly(n).clone();
        let atom = self.nest.loops[self.vloop as usize].atom;
        let ty = self.vty(n.ty);
        let ity = if n.ty.is_ptr() { Ty::I64 } else { n.ty };
        let d = self.dim(self.vloop).unwrap();
        let level = self.level_at(id);
        // Anything else that changes from lane to lane?
        let loose = self.nest.poly_nodes[n.poly as usize].iter().any(|&a| self.varies_v(self.nest.nodes[a as usize].vary));
        let k = p.split(atom).and_then(|(k, _)| k.as_const()).filter(|_| !loose);
        let Some(k) = k else {
            // Its step is not constant: lane by lane.
            let mut v = self.f.poison(ty);
            for i in 0..self.vf {
                let mut c = c;
                c[d] += i as u16;
                let q = self.at_copy(&p, &c);
                let x = self.int(&q, &c);
                let x = self.cut(level, x, n.ty);
                let i = self.f.iconst(Ty::I32, i as u64);
                v = self.put(level, Inst::new(Op::InsertElt, ty, v.0, x.0, i.0));
            }
            return v;
        };
        let steps: Vec<Val> = (0..self.vf as i64).map(|i| self.f.iconst(ity, (i * k) as u64)).collect();
        let vt = self.vty(ity);
        let steps = const_vector(self.f, vt, &steps);
        let innermost = self.levels.len() - 1;
        let own = !self.levels[innermost].fake && self.levels[innermost].l == self.vloop && self.levels[innermost].width as u64 >= self.vf as u64;
        let v = if own && c[d] == 0 && self.regular(&p) {
            // Start of the loop: copy 0 with the counter's first value.
            let lv = &self.levels[innermost];
            let (width, start) = (lv.width, Val(self.f.inst(lv.iv).a));
            let Some((_, rest)) = p.split(atom) else { return self.fail_ty("counter", ty) };
            let rest = self.at_copy(&rest, &c);
            let base = self.int(&rest, &c);
            let base = if self.f.ty(base).is_ptr() { self.put(innermost - 1, Inst::un(Op::PtrToInt, Ty::I64, base)) } else { base };
            let mut first = base;
            if self.f.as_iconst(start) != Some(0) {
                let k = self.f.iconst(Ty::I64, k as u64);
                let m = self.put(innermost - 1, Inst::bin(Op::Mul, Ty::I64, start, k));
                first = self.put(innermost - 1, Inst::bin(Op::Add, Ty::I64, base, m));
            }
            let first = self.cut(innermost - 1, first, ity);
            let s = self.splat_at(innermost - 1, first);
            let init = self.put(innermost - 1, Inst::bin(Op::Add, vt, s, steps));
            let phi = self.phi(vt, init);
            let by = self.f.iconst(ity, (k * width as i64) as u64);
            let by = const_vector(self.f, vt, &vec![by; self.vf as usize]);
            let after = self.next_iv();
            let next = self.f.insert_after(after, Inst::bin(Op::Add, vt, phi, by));
            self.set_next(phi, next);
            phi
        } else if own && c[d] != 0 && self.regular(&p) {
            // From the first part.
            let mut zero = c;
            zero[d] = 0;
            let first = self.vector(id, zero);
            let first = if n.ty.is_ptr() { self.here(Inst::un(Op::PtrToInt, vt, first)) } else { first };
            let by = self.f.iconst(ity, (k * c[d] as i64) as u64);
            let by = const_vector(self.f, vt, &vec![by; self.vf as usize]);
            self.here(Inst::bin(Op::Add, vt, first, by))
        } else {
            let q = self.at_copy(&p, &c);
            let x = self.int(&q, &c);
            let x = self.cut(level, x, ity);
            let s = self.splat_at(level, x);
            self.put(level, Inst::bin(Op::Add, vt, s, steps))
        };
        if n.ty.is_ptr() { self.here(Inst::un(Op::IntToPtr, ty, v)) } else { v }
    }

    // ---- memory ----

    /// All copies of a load or a store, for the iterations given (`copies`: every copy, those of the vector loop by group).
    pub fn access(&mut self, id: u32, copies: &[Copy4]) {
        let n = self.nest.nodes[id as usize];
        let way = self.ways.get(&id).copied().unwrap_or(Way::Each);
        let vec = self.varies_v(n.vary);
        let mut done: Vec<Copy4> = Vec::new();
        for &c in copies {
            let c = self.norm(c, n.vary);
            if !vec && done.contains(&c) {
                continue;
            }
            done.push(c);
            if n.kind == Kind::Load { self.load(id, &n, way, c, vec) } else { self.store(id, &n, way, c, vec) }
        }
    }
    pub fn mem_inst(&mut self, n: &Node, ty: Ty, p: Val) -> Inst {
        let align = n.align();
        let mut c = self.f.inst(n.src).c;
        if self.nest.scoped && c != 0 {
            // Scopes declared in the loop say nothing of two iterations.
            let tbaa = self.f.alias[c as usize - 1].tbaa;
            self.f.alias.push(zeus_ir::Alias { tbaa, ..Default::default() });
            c = self.f.alias.len() as u32;
        }
        Inst { c, ..Inst::load(ty, p, Access::plain(align)) }
    }
    pub fn lane(&self, mut c: Copy4, i: u32) -> Copy4 {
        c[self.dim(self.vloop).unwrap()] += i as u16;
        c
    }

    fn load(&mut self, id: u32, n: &Node, way: Way, c: Copy4, vec: bool) {
        self.from = n.src;
        let p = self.nest.poly(n).clone();
        if !vec {
            let level = self.level_at(id);
            let a = self.address_at(level, &p, &c);
            let i = self.mem_inst(n, n.ty, a).with(n.flags);
            let v = self.put(level, i);
            self.keep(level, (id, c, 0), v);
            return;
        }
        let level = self.levels.len() - 1;
        let ty = self.vty(n.ty);
        let mask = if n.pred != NOR { Some(self.vector(n.pred, c)) } else { None };
        let v = match way {
            Way::Row | Way::Back => {
                let back = way == Way::Back;
                let a = if back { self.lane(c, self.vf - 1) } else { c };
                let a = self.address(&p, &a, 0);
                let v = if let Some(mut m) = mask {
                    if back {
                        m = self.reverse(m);
                    }
                    let zero = self.f.zero(ty);
                    let args = self.f.add_extra_vals(&[a, m, zero]);
                    let i = Inst { sub: Intrinsic::MaskedLoad as u16, ..Inst::new(Op::Intrin, ty, args, 3, 0) };
                    self.here(i)
                } else {
                    let i = self.mem_inst(n, ty, a).with(n.flags);
                    self.here(i)
                };
                if back { self.reverse(v) } else { v }
            }
            Way::Group(g, _) => {
                self.group_load(g, id, c);
                return;
            }
            Way::Same => {
                let a = self.address(&p, &c, 0);
                let i = self.mem_inst(n, n.ty, a);
                let x = self.here(i);
                self.splat_at(level, x)
            }
            Way::Each | Way::Cross => {
                for i in 0..self.vf {
                    let c = self.lane(c, i);
                    let a = self.address(&p, &c, 0);
                    let i = self.mem_inst(n, n.ty, a).with(n.flags);
                    let x = self.here(i);
                    self.keep(level, (id, c, 0), x);
                }
                return;
            }
        };
        let form = self.form();
        self.keep(level, (id, c, form), v);
    }
    fn address_at(&mut self, level: usize, p: &Poly, c: &Copy4) -> Val {
        let p = self.at_copy(p, c);
        let v = self.int(&p, c);
        if self.f.ty(v).is_ptr() { v } else { self.put(level, Inst::un(Op::IntToPtr, Ty::PTR, v)) }
    }
    pub fn reverse(&mut self, v: Val) -> Val {
        let mask: Vec<u32> = (0..self.vf).rev().collect();
        self.shuffle(v, v, &mask)
    }
    pub fn shuffle(&mut self, a: Val, b: Val, mask: &[u32]) -> Val {
        let ty = Ty::vec(mask.len() as u32, self.f.ty(a).scalar()).unwrap();
        let m = self.f.add_extra(mask);
        self.here(Inst::new(Op::Shuffle, ty, a.0, b.0, m))
    }

    fn store(&mut self, id: u32, n: &Node, way: Way, c: Copy4, vec: bool) {
        self.from = n.src;
        let p = self.nest.poly(n).clone();
        if !vec {
            let a = self.address(&p, &c, 0);
            let x = self.scalar(n.args[0], c);
            let i = self.mem_inst(n, n.ty, a);
            self.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
            return;
        }
        match way {
            Way::Row | Way::Back => {
                let back = way == Way::Back;
                let mut x = self.vector(n.args[0], c);
                let a = if back { self.lane(c, self.vf - 1) } else { c };
                let a = self.address(&p, &a, 0);
                if back {
                    x = self.reverse(x);
                }
                if n.pred != NOR {
                    let mut m = self.vector(n.pred, c);
                    if back {
                        m = self.reverse(m);
                    }
                    let args = self.f.add_extra_vals(&[x, a, m]);
                    self.here(Inst { sub: Intrinsic::MaskedStore as u16, ..Inst::new(Op::Intrin, Ty::VOID, args, 3, 0) });
                } else {
                    let ty = self.f.ty(x);
                    let i = self.mem_inst(n, ty, a);
                    self.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
                }
            }
            Way::Group(g, _) => self.group_store(g, id, c),
            Way::Same => {
                // Only the last one stays.
                let last = self.lane(c, self.vf - 1);
                let x = self.scalar(n.args[0], last);
                let a = self.address(&p, &last, 0);
                let i = self.mem_inst(n, n.ty, a);
                self.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
            }
            Way::Each | Way::Cross => {
                if n.args[0] & OUT == 0 && self.need[n.args[0] as usize] & VECTOR != 0 {
                    self.vector(n.args[0], c);
                }
                for i in 0..self.vf {
                    let c = self.lane(c, i);
                    let x = self.scalar(n.args[0], c);
                    let a = self.address(&p, &c, 0);
                    let i = self.mem_inst(n, n.ty, a);
                    self.here(Inst { op: Op::Store, ty: Ty::VOID, a: x.0, b: a.0, ..i });
                }
            }
        }
    }

    /// Alignment (log2) of what is `at` bytes after the start of a group. Each member only says it of its own address, at each of the
    /// iterations that run together: the start of a group, or a vector further on, may be the place of a less aligned one.
    fn group_align(&self, g: &Group, at: i64) -> u8 {
        let known = g.members.iter().enumerate().filter(|m| *m.1 != NOR).map(|(j, &m)| (j, &self.nest.nodes[m as usize]));
        let all = known.flat_map(|(j, n)| {
            let (size, own) = (n.ty.store_bytes() as i64, n.align());
            let first = at - j as i64 * size;
            (0..self.vf as i64).map(move |i| align_past(own, first - i * g.members.len() as i64 * size))
        });
        all.max().unwrap_or(0)
    }
    fn group_alias(&mut self, g: &Group) -> u32 {
        let srcs: Vec<Val> = g.members.iter().filter(|&&m| m != NOR).map(|&m| self.nest.nodes[m as usize].src).collect();
        if self.nest.scoped { 0 } else { merge_alias(self.f, &srcs) }
    }
    fn group_load(&mut self, gi: u32, id: u32, c: Copy4) {
        let g = self.groups[gi as usize].clone();
        if g.at != id {
            return;
        }
        let first = self.nest.nodes[id as usize];
        self.from = first.src;
        let ty = self.vty(first.ty);
        let size = first.ty.store_bytes() as i64;
        let k = g.members.len();
        let alias = self.group_alias(&g);
        let at = |j: u32| j as i64 * size;
        if g.raw {
            for j in 0..k as u32 {
                let align = self.group_align(&g, at(j * self.vf));
                let a = self.address(&g.start, &c, at(j * self.vf));
                let v = self.here(Inst { c: alias, ..Inst::load(ty, a, Access::plain(align)) });
                self.rows.insert((gi, c, j), v);
            }
        }
        let want: Vec<bool> = g.members.iter().map(|&m| m != NOR && self.need[m as usize] != 0).collect();
        if !want.contains(&true) {
            return;
        }
        // Pieces of one vector are as far apart as the whole group: shuffles then never cross them.
        let piece = self.piece(first.ty);
        let small = Ty::vec(piece, first.ty).unwrap();
        let rows: Vec<Val> = (0..k as u32)
            .map(|j| {
                let half = |s: &mut Self, h: u32| {
                    let off = at((h * k as u32 + j) * piece);
                    let align = s.group_align(&g, off);
                    let a = s.address(&g.start, &c, off);
                    s.here(Inst { c: alias, ..Inst::load(small, a, Access::plain(align)) })
                };
                let mut v: Vec<Val> = (0..self.vf / piece).map(|h| half(self, h)).collect();
                while v.len() > 1 {
                    let n = 2 * self.f.ty(v[0]).lanes();
                    v = v.chunks(2).map(|p| self.shuffle(p[0], p[1], &(0..n).collect::<Vec<_>>())).collect();
                }
                v[0]
            })
            .collect();
        let level = self.levels.len() - 1;
        let mesh = mesh::split(k, piece, &want);
        for (m, v) in self.weave(&mesh, rows, piece).into_iter().enumerate() {
            if want[m] {
                let form = self.form();
                self.keep(level, (g.members[m], c, form), v);
            }
        }
    }
    /// Lanes of the pieces shuffles work on: 128 bits, or the whole vector when it is smaller.
    fn piece(&self, ty: Ty) -> u32 {
        self.vf.min(128 / ty.bits())
    }
    /// The shuffles of a mesh, in each piece of the vectors.
    fn weave(&mut self, m: &Mesh, inputs: Vec<Val>, piece: u32) -> Vec<Val> {
        let mut v = inputs;
        for s in &m.steps {
            let mask: Vec<u32> = (0..self.vf)
                .map(|l| {
                    let (h, i) = (l / piece * piece, s.mask[(l % piece) as usize]);
                    match i {
                        u32::MAX => i,
                        _ if i < piece => h + i,
                        _ => self.vf + h + i - piece,
                    }
                })
                .collect();
            let x = self.shuffle(v[s.a], v[s.b], &mask);
            v.push(x);
        }
        m.out.iter().map(|&o| if o == usize::MAX { Val::NONE } else { v[o] }).collect()
    }
    fn group_store(&mut self, g: u32, id: u32, c: Copy4) {
        let g = self.groups[g as usize].clone();
        if g.at != id {
            return;
        }
        let first = self.nest.nodes[id as usize];
        self.from = first.src;
        let size = first.ty.store_bytes() as i64;
        let alias = self.group_alias(&g);
        if g.rolled {
            let vals: Vec<R> = g.members.iter().map(|&m| self.nest.nodes[m as usize].args[0]).collect();
            for j in 0..g.members.len() as u32 {
                let v = self.row(&vals, c, j);
                let off = j as i64 * self.vf as i64 * size;
                let align = self.group_align(&g, off);
                let a = self.address(&g.start, &c, off);
                self.here(Inst { c: alias, ..Inst::store(v, a, Access::plain(align)) });
            }
            return;
        }
        let cols: Vec<Val> = g.members.iter().map(|&m| self.vector(self.nest.nodes[m as usize].args[0], c)).collect();
        let (k, piece) = (cols.len() as u32, self.piece(first.ty));
        let rows = self.weave(&mesh::join(k as usize, piece), cols, piece);
        for h in 0..self.vf / piece {
            for (j, &v) in rows.iter().enumerate() {
                let part = if piece < self.vf { self.shuffle(v, v, &(h * piece..(h + 1) * piece).collect::<Vec<_>>()) } else { v };
                let off = ((h * k + j as u32) * piece) as i64 * size;
                let align = self.group_align(&g, off);
                let a = self.address(&g.start, &c, off);
                self.here(Inst { c: alias, ..Inst::store(part, a, Access::plain(align)) });
            }
        }
    }
    /// Vector number `j` of what interleaving these values would give.
    fn row(&mut self, vals: &[R], c: Copy4, j: u32) -> Val {
        let k = vals.len() as u32;
        let vary = |g: &Self, r: R| g.nest.node(r).is_some_and(|n| g.varies_v(n.vary));
        if vals.iter().all(|&v| v == vals[0]) {
            if !vary(self, vals[0]) {
                return self.vector(vals[0], c);
            }
            // One value for the whole structure.
            let v = self.vector(vals[0], c);
            let mask: Vec<u32> = (0..self.vf).map(|i| (j * self.vf + i) / k).collect();
            return self.shuffle(v, v, &mask);
        }
        if !vals.iter().any(|&v| vary(self, v)) {
            // The same few values again and again.
            let ty = self.vty(self.type_of(vals[0]));
            let lanes: Vec<Val> = (0..self.vf).map(|i| self.scalar(vals[((j * self.vf + i) % k) as usize], c)).collect();
            if lanes.iter().all(|&v| self.f.op(v).is_const() && self.f.op(v) != Op::SymAddr) {
                return const_vector(self.f, ty, &lanes);
            }
            let level = vals.iter().map(|&v| self.nest.node(v).map_or(0, |_| self.level_at(v))).max().unwrap();
            let mut v = self.f.poison(ty);
            for (i, x) in lanes.into_iter().enumerate() {
                let i = self.f.iconst(Ty::I32, i as u64);
                v = self.put(level, Inst::new(Op::InsertElt, ty, v.0, x.0, i.0));
            }
            return v;
        }
        let first = self.nest.nodes[vals[0] as usize];
        if let Some(&Way::Group(g, 0)) = self.ways.get(&vals[0]) {
            let c = self.norm(c, first.vary);
            return self.rows[&(g, c, j)];
        }
        let mut a = [Val::NONE; 3];
        for i in 0..3 {
            if first.args[i] != NOR {
                let args: Vec<R> = vals.iter().map(|&v| self.nest.nodes[v as usize].args[i]).collect();
                a[i] = self.row(&args, c, j);
            }
        }
        let ty = self.vty(first.ty);
        let level = self.levels.len() - 1;
        self.make(level, &first, ty, &a)
    }
    fn type_of(&self, r: R) -> Ty {
        outer(r).map_or_else(|| self.nest.nodes[r as usize].ty, |v| self.f.ty(v))
    }
    // ---- counts and conditions ----

    pub fn icmp(&mut self, p: IPred, a: Val, b: Val) -> Val {
        self.here(Inst::icmp(p, a, b))
    }
    /// A polynomial as an i64, whatever it is made of.
    pub fn whole(&mut self, p: &Poly, c: &Copy4) -> Val {
        let v = self.int(p, c);
        if self.f.ty(v).is_ptr() { self.here(Inst::un(Op::PtrToInt, Ty::I64, v)) } else { v }
    }
    /// Number of iterations of a loop, computed here.
    pub fn count(&mut self, l: u32, c: &Copy4) -> Val {
        let t = self.nest.loops[l as usize].trip.clone();
        if let Some(n) = t.exact {
            return self.f.iconst(Ty::I64, n);
        }
        let num = self.at_copy(&t.num, c);
        let num = self.whole(&num, c);
        let mut n = num;
        if t.den != 1 && t.divides {
            let d = self.f.iconst(Ty::I64, t.den as u64);
            n = self.here(Inst::bin(Op::UDiv, Ty::I64, num, d));
        } else if t.den != 1 {
            // Rounded up, without overflow: num is at least 1 when this is used.
            let one = self.f.iconst(Ty::I64, 1);
            let d = self.f.iconst(Ty::I64, t.den as u64);
            let x = self.here(Inst::bin(Op::Sub, Ty::I64, num, one));
            let q = self.here(Inst::bin(Op::UDiv, Ty::I64, x, d));
            n = self.here(Inst::bin(Op::Add, Ty::I64, q, one));
        }
        if let Some((p, a, b)) = t.test {
            let (a, b) = (self.at_copy(&a, c), self.at_copy(&b, c));
            let (a, b) = (self.whole(&a, c), self.whole(&b, c));
            let ok = self.icmp(p, a, b);
            let least = self.f.iconst(Ty::I64, t.least as u64);
            n = self.here(Inst::select(Ty::I64, ok, n, least));
        }
        n
    }
}
