//! Puts a function back in SSA form when some values have several definitions.
use crate::an::Analyses;
use zeus_ir::{Block, Func, Op, Ty, Val, util::Map};
use zeus_opt::fwd::Fwd;

/// Dominance frontiers, as lists per block.
pub struct Frontier {
    at: Vec<u32>,
    of: Vec<Block>,
}

impl Frontier {
    pub fn new(an: &Analyses) -> Frontier {
        let n = an.cfg.order.len();
        let mut pairs: Vec<(Block, Block)> = Vec::new();
        let mut seen = vec![Block::NONE; n];
        for &j in &an.cfg.rpo {
            let preds = an.cfg.preds(j);
            if preds.len() < 2 {
                continue;
            }
            for &p in preds {
                let mut x = p;
                while x != an.dom.idom[j.ix()] && seen[x.ix()] != j {
                    seen[x.ix()] = j;
                    pairs.push((x, j));
                    x = an.dom.idom[x.ix()];
                }
            }
        }
        let mut at = vec![0u32; n + 1];
        for p in &pairs {
            at[p.0.ix() + 1] += 1;
        }
        for i in 0..n {
            at[i + 1] += at[i];
        }
        let mut of = vec![Block::NONE; pairs.len()];
        let mut fill = at.clone();
        for (b, j) in pairs {
            of[fill[b.ix()] as usize] = j;
            fill[b.ix()] += 1;
        }
        Frontier { at, of }
    }
    fn of(&self, b: Block) -> &[Block] {
        &self.of[self.at[b.ix()] as usize..self.at[b.ix() + 1] as usize]
    }
}

/// One variable: its definitions, each at the end of a block, and the phis found to be needed so far.
pub struct Var {
    ty: Ty,
    /// Blocks where a phi goes if something reads the variable there.
    joins: Vec<Block>,
    ends: Map<Block, Val>,
    starts: Map<Block, Val>,
    todo: Vec<(Block, Val)>,
}

impl Var {
    /// The last definition given for a block wins.
    pub fn new(fr: &Frontier, ty: Ty, defs: &[(Block, Val)]) -> Var {
        let mut ends = Map::default();
        let mut work: Vec<Block> = Vec::new();
        for &(b, v) in defs {
            if ends.insert(b, v).is_none() {
                work.push(b);
            }
        }
        let mut joins: Vec<Block> = Vec::new();
        while let Some(b) = work.pop() {
            for &j in fr.of(b) {
                if !joins.contains(&j) {
                    joins.push(j);
                    work.push(j);
                }
            }
        }
        Var { ty, joins, ends, starts: Map::default(), todo: Vec::new() }
    }
    /// The value at the end of a block.
    pub fn at_end(&mut self, f: &mut Func, an: &Analyses, b: Block) -> Val {
        match self.ends.get(&b) {
            Some(&v) => v,
            None => self.at_start(f, an, b),
        }
    }
    /// The value at the start of a block. Where nothing was defined yet: poison.
    pub fn at_start(&mut self, f: &mut Func, an: &Analyses, b: Block) -> Val {
        let mut path = Vec::new();
        let mut x = b;
        let v = loop {
            if let Some(&v) = self.starts.get(&x) {
                break v;
            }
            path.push(x);
            if self.joins.contains(&x) {
                let i = f.phi(self.ty, &[]);
                let first = f.first(x);
                let v = f.insert_before(first, i);
                self.todo.push((x, v));
                break v;
            }
            let d = an.dom.idom[x.ix()];
            if d == x || d.is_none() {
                break f.poison(self.ty);
            }
            if let Some(&v) = self.ends.get(&d) {
                break v;
            }
            x = d;
        };
        for b in path {
            self.starts.insert(b, v);
        }
        v
    }
    /// Gives the new phis their inputs. The ones that turn out useless go in `fwd`, and are removed.
    pub fn finish(&mut self, f: &mut Func, an: &Analyses, fwd: &mut Fwd) {
        let mut made = Vec::new();
        while let Some((b, phi)) = self.todo.pop() {
            let mut pairs = Vec::new();
            for &p in an.cfg.preds(b) {
                if !pairs.iter().any(|q: &(Val, Block)| q.1 == p) {
                    pairs.push((self.at_end(f, an, p), p));
                }
            }
            let i = f.phi(self.ty, &pairs);
            *f.inst_mut(phi) = i;
            made.push(phi);
        }
        loop {
            let before = made.len();
            made.retain(|&phi| {
                let mut one = Val::NONE;
                for (v, _) in f.phi_pairs(phi) {
                    let v = fwd.get(v);
                    if v != phi && v != one {
                        if one.is_some() {
                            return true;
                        }
                        one = v;
                    }
                }
                if one.is_none() {
                    return true;
                }
                fwd.set(phi, one);
                f.remove(phi);
                false
            });
            if made.len() == before {
                break;
            }
        }
    }
}

/// Values that got copies in other blocks: each use must read the one that reaches it.
#[derive(Default)]
pub struct Repair {
    /// (original, block, copy). A copy counts from the end of its block.
    copies: Vec<(Val, Block, Val, Ty)>,
}

impl Repair {
    /// `copy` does in `b` what `orig` does in its own block.
    pub fn add(&mut self, f: &Func, orig: Val, b: Block, copy: Val) {
        // The original may be gone by the time this runs: its type is kept.
        self.copies.push((orig, b, copy, f.ty(orig)));
    }
    pub fn is_empty(&self) -> bool {
        self.copies.is_empty()
    }
    /// Rewrites every use of the originals. `an` must be up to date; `fwd` gets replacements to apply to the whole function.
    pub fn run(&mut self, f: &mut Func, an: &Analyses, fwd: &mut Fwd) {
        if self.copies.is_empty() {
            return;
        }
        let mut r = Run { index: vec![NONE; f.insts.len()], groups: Vec::new(), vars: Vec::new(), fr: Frontier::new(an) };
        for (orig, b, copy, ty) in self.copies.drain(..) {
            let i = &mut r.index[orig.ix()];
            if *i == NONE {
                *i = r.groups.len() as u32;
                let home = f.block_of(orig);
                r.groups.push((orig, ty, if home.is_none() { Vec::new() } else { vec![(home, orig)] }));
                r.vars.push(None);
            }
            r.groups[*i as usize].2.push((b, copy));
        }
        let mut new = Vec::new();
        for bi in 0..f.layout.len() {
            let b = f.layout[bi];
            if !an.cfg.reachable(b) {
                continue;
            }
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                // Past the table: a phi made here.
                if v.ix() < r.index.len() {
                    new.clear();
                    if f.op(v) == Op::Phi {
                        let i = *f.inst(v);
                        for at in (i.a..i.a + 2 * i.b).step_by(2) {
                            let (o, from) = (Val(f.extra[at as usize]), Block(f.extra[at as usize + 1]));
                            if let Some(i) = r.is_var(o)
                                && an.cfg.reachable(from)
                            {
                                let n = r.at_end(f, an, i, from);
                                f.extra[at as usize] = n.0;
                            }
                        }
                    } else {
                        f.each_operand(v, |o| new.extend(r.is_var(o)));
                        if !new.is_empty() {
                            // After its own definition in the same block, a use reads that one.
                            let vals: Vec<Val> = new.iter().map(|&i| r.at_end(f, an, i, b)).collect();
                            let mut k = 0;
                            f.map_operands(v, |o| {
                                if r.is_var(o).is_some() {
                                    k += 1;
                                    vals[k - 1]
                                } else {
                                    o
                                }
                            });
                        }
                    }
                }
                v = next;
            }
        }
        for var in r.vars.iter_mut().flatten() {
            var.finish(f, an, fwd);
        }
    }
}

const NONE: u32 = u32::MAX;

struct Run {
    /// Number of the variable of each original value.
    index: Vec<u32>,
    groups: Vec<(Val, Ty, Vec<(Block, Val)>)>,
    vars: Vec<Option<Var>>,
    fr: Frontier,
}

impl Run {
    fn is_var(&self, v: Val) -> Option<u32> {
        self.index.get(v.ix()).copied().filter(|&i| i != NONE)
    }
    fn at_end(&mut self, f: &mut Func, an: &Analyses, i: u32, b: Block) -> Val {
        if self.vars[i as usize].is_none() {
            let (orig, ty, mut defs) = std::mem::replace(&mut self.groups[i as usize], (Val::NONE, Ty::VOID, Vec::new()));
            // A copy may be another original: what it stands for where the copy was made. Its definition dominates ours, so
            // this ends.
            for d in &mut defs {
                if d.1 != orig
                    && let Some(j) = self.is_var(d.1)
                    && an.cfg.reachable(d.0)
                {
                    d.1 = self.at_end(f, an, j, d.0);
                }
            }
            defs.retain(|d| an.cfg.reachable(d.0));
            self.vars[i as usize] = Some(Var::new(&self.fr, ty, &defs));
        }
        self.vars[i as usize].as_mut().unwrap().at_end(f, an, b)
    }
}
