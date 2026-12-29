//! Moves computations down to where they are needed: a value used on one path only is not computed on the others.
use zeus_ir::*;

#[derive(Default)]
pub struct Sink {
    cfg: Cfg,
    dom: Dom,
    /// By value: the lowest block that dominates all the uses seen so far.
    late: Vec<Block>,
    /// By position in postorder: the next block every path goes through, `END` when paths end in different places.
    after: Vec<u32>,
}

const NONE: u32 = u32::MAX;
const END: u32 = u32::MAX - 1;

impl Sink {
    /// Immediate postdominators, blocks being numbered in postorder: exits first.
    fn postdominators(&mut self) {
        let n = self.cfg.rpo.len();
        let num = |cfg: &Cfg, b: Block| n as u32 - 1 - cfg.order[b.ix()];
        self.after.clear();
        self.after.resize(n, NONE);
        // An answer that is not final yet only means a move not made, or made for nothing: no need to insist.
        for _ in 0..8 {
            let mut changed = false;
            for k in 0..n {
                let b = self.cfg.rpo[n - 1 - k];
                let succs = self.cfg.succs(b);
                let mut new = if succs.is_empty() { END } else { NONE };
                for &s in succs {
                    let mut s = num(&self.cfg, s);
                    // Not reached yet by this walk: around a loop.
                    if s != k as u32 && self.after[s as usize] == NONE || s == k as u32 {
                        continue;
                    }
                    if new == NONE {
                        new = s;
                        continue;
                    }
                    // The first block both lead to. Numbers go down along the way, so the larger one moves.
                    let mut limit = 2 * n;
                    while s != new && s != END && new != END && limit > 0 {
                        limit -= 1;
                        if s > new { s = self.after[s as usize] } else { new = self.after[new as usize] }
                        if s == NONE || new == NONE {
                            new = END;
                        }
                    }
                    if s != new {
                        new = END;
                    }
                }
                if new != NONE && self.after[k] != new {
                    self.after[k] = new;
                    changed = true;
                }
            }
            if !changed {
                break;
            }
        }
    }
    /// Does every path from `a` go through `b`?
    fn always(&self, a: Block, b: Block) -> bool {
        let n = self.cfg.rpo.len() as u32;
        let to = n - 1 - self.cfg.order[b.ix()];
        let mut x = n - 1 - self.cfg.order[a.ix()];
        for _ in 0..n {
            x = self.after[x as usize];
            if x == to {
                return true;
            }
            if x >= n {
                return false;
            }
        }
        false
    }

    /// The graph of blocks stays as it is; no unreachable block must remain.
    pub fn run(&mut self, f: &mut Func) -> bool {
        // Somewhere to go to: a branch.
        if f.layout.len() < 3 {
            return false;
        }
        self.cfg.compute(f);
        self.dom.compute(&self.cfg);
        let loops = Loops::new(&self.cfg, &self.dom);
        if loops.irreducible {
            // The depth of a cycle that is no loop is not known: moving into one would repeat the work.
            return false;
        }
        self.postdominators();
        self.late.clear();
        self.late.resize(f.insts.len(), Block::NONE);
        // A phi reads its inputs at the end of the predecessors. All of them first: some come around loops.
        for &b in &self.cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() && f.op(v) == Op::Phi {
                for (o, p) in f.phi_pairs(v) {
                    used(&mut self.late, &self.dom, f, o, p);
                }
                v = f.next(v);
            }
        }
        let mut changed = false;
        // Users before what they use.
        for &b in self.cfg.rpo.iter().rev() {
            let mut v = f.term(b);
            while v.is_some() && f.op(v) != Op::Phi {
                let prev = f.prev(v);
                let mut home = b;
                if movable(f, v) {
                    let mut to = self.late[v.ix()];
                    // Never into a loop.
                    while !to.is_none() && to != b && loops.depth(to) > loops.depth(b) {
                        to = self.dom.idom[to.ix()];
                    }
                    // A place that is always reached would only make the operands live longer.
                    if !to.is_none() && to != b && !self.always(b, to) {
                        // First there: what uses it in that block, or was moved there before, comes after.
                        let at = f.first_non_phi(to);
                        f.move_before(at, v);
                        home = to;
                        changed = true;
                    }
                }
                let (late, dom) = (&mut self.late, &self.dom);
                f.each_operand(v, |o| used(late, dom, f, o, home));
                v = prev;
            }
        }
        changed
    }
}

/// `v` is read in `b`.
fn used(late: &mut [Block], dom: &Dom, f: &Func, v: Val, b: Block) {
    if f.op(v).is_global() {
        return;
    }
    let l = &mut late[v.ix()];
    if l.is_none() {
        *l = b;
        return;
    }
    while !dom.dominates(*l, b) {
        *l = dom.idom[l.ix()];
    }
}

/// Gives the same value wherever it runs, and does nothing else.
fn movable(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        // The result of a call is best read right after it.
        Op::ExtractValue => false,
        Op::Intrin => Intrinsic::from(i.sub).is_pure(),
        op => op.is_pure(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// `always` against the definition, on random graphs: no way to an end, or to a cycle, that avoids the block.
    #[test]
    fn always_reached() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I1].into(), ..Default::default() });
        let mut x = 88172645463325252u64;
        let mut next = |n: usize| {
            x ^= x << 13;
            x ^= x >> 7;
            x ^= x << 17;
            (x >> 33) as usize % n
        };
        let mut s = Sink::default();
        let (mut said, mut missed) = (0, 0);
        for _ in 0..600 {
            let n = 3 + next(9);
            let mut f = Func::new(&ctx, Sym(0), sig);
            let b: Vec<Block> = (0..n).map(|_| f.add_block()).collect();
            for (k, &p) in b.iter().enumerate() {
                // Forward mostly, back sometimes.
                let mut to = || if k + 1 < n && next(8) > 0 { b[k + 1 + next(n - k - 1)] } else { b[1 + next(n - 1)] };
                let (t, e) = (to(), to());
                f.push(p, if k + 1 == n || next(9) == 0 { Inst::ret(Val::NONE) } else { Inst::cond_br(Val(0), t, e) });
            }
            s.cfg.compute(&f);
            s.postdominators();
            for &p in &s.cfg.rpo {
                for &q in &s.cfg.rpo {
                    if p == q {
                        continue;
                    }
                    // Can an exit be reached from p without going through q?
                    let mut seen = vec![false; n];
                    let mut todo = vec![p];
                    let mut avoids = false;
                    while let Some(u) = todo.pop() {
                        if u == q || std::mem::replace(&mut seen[u.ix()], true) {
                            continue;
                        }
                        avoids |= s.cfg.succs(u).is_empty();
                        todo.extend(s.cfg.succs(u));
                    }
                    if s.always(p, q) {
                        assert!(!avoids, "{p:?} {q:?}");
                        said += 1;
                    } else if !avoids {
                        missed += 1;
                    }
                }
            }
        }
        // Missing some only costs a useless move; missing most would make this useless.
        assert!(said > 4 * missed, "{said} found, {missed} missed");
    }

    /// entry: x = a + b; y = x * a; if c { use y } else { loop { use b } }: both go to the first side.
    #[test]
    fn goes_to_the_side_that_needs_it() {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { ret: Ty::I32, params: [Ty::I32, Ty::I32, Ty::I1].into(), ..Default::default() });
        let mut f = Func::new(&ctx, Sym(0), sig);
        let b: Vec<Block> = (0..4).map(|_| f.add_block()).collect();
        let (p, q, c) = (Val(0), Val(1), Val(2));
        let x = f.push(b[0], Inst::bin(Op::Add, Ty::I32, p, q));
        let y = f.push(b[0], Inst::bin(Op::Mul, Ty::I32, x, p));
        // Used in the loop: must stay out of it.
        let z = f.push(b[0], Inst::bin(Op::Xor, Ty::I32, p, q));
        f.push(b[0], Inst::cond_br(c, b[1], b[2]));
        f.push(b[1], Inst::ret(y));
        let w = f.push(b[2], Inst::icmp(IPred::Eq, z, q));
        f.push(b[2], Inst::cond_br(w, b[2], b[3]));
        f.push(b[3], Inst::ret(q));
        assert!(Sink::default().run(&mut f));
        assert_eq!((f.block_of(x), f.block_of(y), f.block_of(z)), (b[1], b[1], b[0]));
        assert_eq!(f.block_insts(b[1]).collect::<Vec<_>>()[..2], [x, y]);
    }
}
