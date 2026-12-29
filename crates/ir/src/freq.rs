//! How often each block runs: from a profile when there is one, else guessed from the shape of the code. Shared by the inliner,
//! the loop passes and the code generator (hot paths first, spills on cold ones).
use crate::{Block, Cfg, Ctx, FPred, FnAttr, Func, IPred, Intrinsic, Loops, Op, SymKind, Val};

const NONE: u32 = u32::MAX;

/// Iterations a loop is supposed to make when nothing tells.
const ITERATIONS: f32 = 24.0;
/// A loop around a switch goes around at least this many times for each case: interpreters, state machines, parsers.
const PER_CASE: f32 = 4.0;
/// Fewer cases than that say nothing.
const WIDE: u32 = 8;
/// No loop is supposed to multiply its frequency by more than this.
const MAX_SCALE: f32 = 4096.0;
/// What a branch to a cold block, and one to a block that cannot return, are worth.
const COLD: f32 = 1.0 / 64.0;
const DEAD: f32 = 1.0 / 1_048_576.0;

/// Estimated or measured frequencies, relative to one call of the function.
#[derive(Default, Clone)]
pub struct Freq {
    /// By block number; 0 for an unreachable block.
    pub block: Vec<f32>,
    /// By edge, in the order of [`Cfg::succs`].
    edge: Vec<f32>,
    /// True if it comes from a profile.
    pub measured: bool,
}

#[derive(Copy, Clone, PartialEq, Eq, PartialOrd, Ord)]
enum Heat {
    /// Every path from here ends in `unreachable`.
    Dead,
    /// Every path from here goes through a call marked cold.
    Cold,
    Warm,
}

impl Freq {
    pub fn new(ctx: &Ctx, f: &Func, cfg: &Cfg, loops: &Loops) -> Freq {
        let mut q = Freq { block: vec![0.0; f.blocks.len()], edge: vec![0.0; cfg.succs.len()], measured: false };
        let heat = heats(ctx, f, cfg);
        for &b in &cfg.rpo {
            let at = cfg.succ_at[b.ix()] as usize;
            let succs = cfg.succs(b);
            if !succs.is_empty() {
                let edge = &mut q.edge[at..at + succs.len()];
                edge_probs(f, loops, &heat, b, succs, edge);
            }
        }
        q.propagate(f, cfg, loops, &heat);
        if f.counts.len() == f.blocks.len() && f.entry_count.is_some_and(|n| n > 0) {
            q.measure(f, cfg);
        }
        q
    }
    /// Runs of `b` for one call of the function.
    #[inline]
    pub fn of(&self, b: Block) -> f32 {
        self.block[b.ix()]
    }
    /// Probability of the `i`-th edge of `cfg.succs(b)`.
    #[inline]
    pub fn prob(&self, cfg: &Cfg, b: Block, i: usize) -> f32 {
        self.edge[cfg.succ_at[b.ix()] as usize + i]
    }

    /// Wu and Larus: inner loops first, each one's scale is known when an outer one walks through its header.
    fn propagate(&mut self, f: &Func, cfg: &Cfg, loops: &Loops, heat: &[Heat]) {
        let mut scale = vec![1.0f32; loops.loops.len()];
        // What enters a loop leaves it. When the scale does not come from the probabilities of the exits, these are off by that much.
        let mut leave = vec![1.0f32; loops.loops.len()];
        let mut cases = vec![0u32; loops.loops.len()];
        for &b in &cfg.rpo {
            let (l, t) = (loops.of[b.ix()], f.inst(f.term(b)));
            if l != NONE && matches!(t.op, Op::Switch | Op::IndirectBr) && t.b >= WIDE {
                let n = &mut cases[l as usize];
                *n = (*n).max(t.b);
            }
        }
        // One dispatch loop: computed gotos look like many of them, one inside another.
        for l in 0..cases.len() {
            let mut up = loops.loops[l].parent;
            while up != NONE && cases[up as usize] == 0 {
                up = loops.loops[up as usize].parent;
            }
            if up != NONE {
                cases[l] = 0;
            }
        }
        let mut order = Vec::new();
        for (l, lp) in loops.loops.iter().enumerate().rev() {
            order.clear();
            order.extend(lp.blocks.iter().map(|b| cfg.order[b.ix()]));
            order.sort_unstable();
            let back = self.sweep(cfg, loops, &scale, &leave, &order, l as u32);
            let out = 1.0 - back.min(1.0 - 1.0 / MAX_SCALE);
            let guess = (1.0 / out).max((cases[l] as f32 * PER_CASE).min(MAX_SCALE));
            scale[l] = match constant_trips(f, loops, l as u32) {
                Some((n, at)) => {
                    let n = (n as f32).clamp(1.0, MAX_SCALE);
                    let other_exit = lp.blocks.iter().any(|&b| {
                        let out = |s: &Block| heat[s.ix()] == Heat::Warm && !loops.contains(l as u32, *s);
                        b != at && cfg.succs(b).iter().any(out)
                    });
                    if other_exit { n.min(guess) } else { n }
                }
                None => guess,
            };
            leave[l] = 1.0 / (scale[l] * out);
        }
        order.clear();
        order.extend(0..cfg.rpo.len() as u32);
        self.sweep(cfg, loops, &scale, &leave, &order, NONE);
    }
    /// Pushes a frequency of 1 from the header of `l` (or the entry) through the blocks at `order`. Returns what comes back.
    fn sweep(&mut self, cfg: &Cfg, loops: &Loops, scale: &[f32], leave: &[f32], order: &[u32], l: u32) -> f32 {
        for &i in order {
            self.block[cfg.rpo[i as usize].ix()] = 0.0;
        }
        let head = cfg.rpo[order[0] as usize];
        self.block[head.ix()] = 1.0;
        let mut back = 0.0;
        for &i in order {
            let b = cfg.rpo[i as usize];
            let inner = loops.of[b.ix()];
            if b != head && inner != NONE && loops.loops[inner as usize].header == b {
                self.block[b.ix()] *= scale[inner as usize];
            } else if b == head && l == NONE && inner != NONE && loops.loops[inner as usize].header == b {
                // The entry cannot be a loop header, but a caller may pass such a graph.
                self.block[b.ix()] = scale[inner as usize];
            }
            let w = self.block[b.ix()];
            for (e, &s) in (cfg.succ_at[b.ix()]..).zip(cfg.succs(b)) {
                let mut w = w * self.edge[e as usize];
                let mut m = inner;
                while m != l && m != NONE && !loops.contains(m, s) {
                    w *= leave[m as usize];
                    m = loops.loops[m as usize].parent;
                }
                if s == head {
                    back += w;
                } else if cfg.order[s.ix()] > i && (l == NONE || loops.contains(l, s)) {
                    self.block[s.ix()] += w;
                }
            }
        }
        back
    }
    /// Replaces the guess by the profile. Edges only follow it when their target is not shared: weights on the branches
    /// (which `edge_probs` has already used) say more.
    fn measure(&mut self, f: &Func, cfg: &Cfg) {
        self.measured = true;
        let one = 1.0 / f.entry_count.unwrap_or(1).max(1) as f32;
        for &b in &cfg.rpo {
            self.block[b.ix()] = f.counts[b.ix()] as f32 * one;
            let term = f.term(b);
            if f.op(term) == Op::CondBr && f.inst(term).sub != 0 || f.counts[b.ix()] == 0 {
                continue;
            }
            let succs = cfg.succs(b);
            if succs.len() > 1 && succs.iter().all(|&s| cfg.preds(s).len() == 1) {
                let total: u64 = succs.iter().map(|s| f.counts[s.ix()]).sum();
                if total > 0 {
                    for (e, s) in (cfg.succ_at[b.ix()] as usize..).zip(succs) {
                        self.edge[e] = f.counts[s.ix()] as f32 / total as f32;
                    }
                }
            }
        }
    }
}

/// Backwards: which blocks only lead to `unreachable` or to a cold call.
fn heats(ctx: &Ctx, f: &Func, cfg: &Cfg) -> Vec<Heat> {
    let mut heat = vec![Heat::Warm; f.blocks.len()];
    for &b in cfg.rpo.iter().rev() {
        let term = f.term(b);
        let mut h = match f.op(term) {
            Op::Unreachable => Heat::Dead,
            Op::Resume => Heat::Cold,
            _ => cfg.succs(b).iter().map(|s| heat[s.ix()]).max().unwrap_or(Heat::Warm),
        };
        if let (Heat::Warm, Op::Invoke) = (h, f.op(term)) {
            // Only its normal way out counts.
            h = heat[f.invoke_targets(term)[0].ix()];
        }
        if h == Heat::Warm && f.first(b).is_some() && f.op(f.first(b)) == Op::LandingPad {
            h = Heat::Cold;
        }
        if h != Heat::Dead {
            h = h.min(calls_heat(ctx, f, b));
        }
        heat[b.ix()] = h;
    }
    heat
}

/// Cold if it calls something cold, dead if it calls what never returns.
fn calls_heat(ctx: &Ctx, f: &Func, b: Block) -> Heat {
    let mut h = Heat::Warm;
    for v in f.block_insts(b) {
        if matches!(f.op(v), Op::Call | Op::Invoke) {
            let known = match f.callee_sym(v).map(|s| ctx.sym(s).kind) {
                Some(SymKind::Func { attrs, .. }) => attrs,
                _ => FnAttr::NONE,
            };
            let a = f.inst(v).call_attrs() | known;
            if a.has(FnAttr::NORETURN) {
                return Heat::Dead;
            }
            if a.has(FnAttr::COLD) {
                h = Heat::Cold;
            }
        }
    }
    h
}

fn edge_probs(f: &Func, loops: &Loops, heat: &[Heat], b: Block, succs: &[Block], out: &mut [f32]) {
    let n = succs.len();
    if n == 1 {
        out[0] = 1.0;
        return;
    }
    let term = f.term(b);
    let i = f.inst(term);
    if i.op == Op::Invoke {
        out.copy_from_slice(&[1.0 - DEAD, DEAD]);
        return;
    }
    if i.op == Op::CondBr && i.sub != 0 {
        let p = i.sub as f32 / 65536.0;
        out.copy_from_slice(&[p, 1.0 - p]);
        return;
    }
    // Weight of each edge: what its target leads to, then whether it stays in the loop.
    let l = loops.of[b.ix()];
    let mut special = false;
    for (w, &s) in out.iter_mut().zip(succs) {
        *w = match heat[s.ix()] {
            Heat::Dead => DEAD,
            Heat::Cold => COLD,
            Heat::Warm => 1.0,
        };
        special |= *w != 1.0;
    }
    if l != NONE && !(special && n == 2) {
        // Leaving any loop of the nest counts once: the innermost one that the edge leaves.
        let leaves = |s: Block| !loops.contains(l, s);
        let stay = succs.iter().filter(|&&s| !leaves(s)).count();
        if stay > 0 && stay < n {
            special = true;
            let exits = (n - stay) as f32;
            for (w, &s) in out.iter_mut().zip(succs) {
                if leaves(s) {
                    *w *= stay as f32 / (exits * (ITERATIONS - 1.0));
                }
            }
        }
    }
    if n == 2 && !special {
        out[0] = compare_prob(f, i.va());
        out[1] = 1.0 - out[0];
        return;
    }
    let total: f32 = out.iter().sum();
    out.iter_mut().for_each(|w| *w /= total);
}

/// Ball and Larus: comparisons with null, zero, a negative number or for equality of floats are mostly false.
fn compare_prob(f: &Func, cond: Val) -> f32 {
    const UNLIKELY: f32 = 0.375;
    let i = f.inst(cond);
    match i.op {
        Op::ICmp => {
            let (x, y) = (i.va(), i.vb());
            if f.ty(x).is_ptr() {
                return match i.ipred() {
                    IPred::Eq => UNLIKELY,
                    IPred::Ne => 1.0 - UNLIKELY,
                    _ => 0.5,
                };
            }
            let Some(c) = f.as_sconst(y) else { return 0.5 };
            // A test of one bit says nothing.
            if f.op(x) == Op::And && f.as_iconst(f.inst(x).vb()).is_some_and(|m| m.is_power_of_two()) {
                return 0.5;
            }
            match (i.ipred(), c) {
                (IPred::Eq, 0 | -1) | (IPred::Slt, 0) | (IPred::Sle, 0 | -1) | (IPred::Slt, 1) => UNLIKELY,
                (IPred::Ne, 0 | -1) | (IPred::Sgt, 0 | -1) | (IPred::Sge, 0 | 1) => 1.0 - UNLIKELY,
                (IPred::Eq, _) => 0.45,
                (IPred::Ne, _) => 0.55,
                _ => 0.5,
            }
        }
        Op::FCmp => match i.fpred() {
            FPred::Oeq | FPred::Ueq => UNLIKELY,
            FPred::One | FPred::Une => 1.0 - UNLIKELY,
            FPred::Ord => 1.0 - DEAD,
            FPred::Uno => DEAD,
            _ => 0.5,
        },
        Op::Intrin if Intrinsic::from(i.sub) == Intrinsic::IsConstant => DEAD,
        _ => 0.5,
    }
}

/// For a loop that counts from a constant to a constant by a constant step: how many times its body runs if it leaves by no
/// other exit (4096 at most), and the block of that test.
pub fn constant_trips(f: &Func, loops: &Loops, l: u32) -> Option<(u64, Block)> {
    let lp = &loops.loops[l as usize];
    let &[latch] = &lp.latches[..] else { return None };
    [latch, lp.header].into_iter().find_map(|b| counted_exit(f, loops, l, latch, b).map(|n| (n, b)))
}

fn counted_exit(f: &Func, loops: &Loops, l: u32, latch: Block, at: Block) -> Option<u64> {
    let header = loops.loops[l as usize].header;
    let t = f.inst(f.term(at));
    if t.op != Op::CondBr || loops.contains(l, Block(t.b)) == loops.contains(l, Block(t.c)) {
        return None;
    }
    let (cond, stay) = (t.va(), loops.contains(l, Block(t.b)));
    let c = *f.inst(cond);
    if c.op != Op::ICmp || f.block_of(cond).is_none() {
        return None;
    }
    let end = f.as_iconst(c.vb())?;
    let bits = f.ty(c.va()).bits();
    let step_of = |v: Val| {
        let i = f.inst(v);
        (i.op == Op::Add).then(|| Some((i.va(), f.as_iconst(i.vb())?))).flatten()
    };
    // The compared value is the phi, or the phi plus its step.
    let (phi, next) = match step_of(c.va()) {
        Some((p, s)) if f.op(p) == Op::Phi => (p, Some(s)),
        _ => (c.va(), None),
    };
    if f.op(phi) != Op::Phi || f.block_of(phi) != header || f.inst(phi).b != 2 {
        return None;
    }
    let (mut start, mut step) = (None, None);
    for (v, from) in f.phi_pairs(phi) {
        if from == latch {
            step = step_of(v).filter(|s| s.0 == phi).map(|s| s.1);
        } else {
            start = f.as_iconst(v);
        }
    }
    let (start, step) = (start?, step?);
    if step == 0 || next.is_some_and(|s| s != step) {
        return None;
    }
    // Run it: cheap for the short loops that matter, and exact whatever the overflow. Long ones all look the same.
    let mask = u64::MAX >> (64 - bits);
    let mut x = if next.is_some() { start.wrapping_add(step) & mask } else { start };
    for n in 1..=MAX_SCALE as u64 {
        if c.ipred().eval(x, end, bits) != stay {
            // A test in the header runs once more than the body; the last run costs next to nothing.
            return Some(if at == header && at != latch { n.saturating_sub(1).max(1) } else { n });
        }
        x = x.wrapping_add(step) & mask;
    }
    Some(MAX_SCALE as u64)
}

/// Makes a branch weight out of two counts, for `CondBr.sub`: never 0 (unknown) once something is known.
pub fn weight(taken: u64, not_taken: u64) -> u16 {
    let total = taken as f64 + not_taken as f64;
    if total == 0.0 {
        return 0;
    }
    ((taken as f64 / total * 65536.0) as u32).clamp(1, 65535) as u16
}

#[cfg(test)]
mod tests {
    use crate::*;

    fn func(n: usize) -> (Ctx, Func, Vec<Block>) {
        let mut ctx = Ctx::default();
        let sig = ctx.sig(Sig { params: [Ty::I32, Ty::I1].into(), ..Default::default() });
        let mut f = Func::new(&ctx, Sym(0), sig);
        let b = (0..n).map(|_| f.add_block()).collect();
        (ctx, f, b)
    }
    fn freq(ctx: &Ctx, f: &Func) -> Freq {
        let cfg = Cfg::new(f);
        Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)))
    }

    #[test]
    fn nested_loops_multiply() {
        let (ctx, mut f, b) = func(5);
        f.push(b[0], Inst::br(b[1]));
        f.push(b[1], Inst::br(b[2]));
        f.push(b[2], Inst::cond_br(Val(1), b[2], b[3]));
        f.push(b[3], Inst::cond_br(Val(1), b[1], b[4]));
        f.push(b[4], Inst::ret(Val::NONE));
        let q = freq(&ctx, &f);
        let near = |b: Block, x: f32| assert!((q.of(b) / x - 1.0).abs() < 0.01, "{:?} {}", b, q.of(b));
        near(b[0], 1.0);
        near(b[1], 24.0);
        near(b[2], 24.0 * 24.0);
        near(b[4], 1.0);
    }

    #[test]
    fn constant_loop_and_dead_path() {
        let (ctx, mut f, b) = func(5);
        // for (i = 0; i < 10; i++) if (c) abort();
        f.push(b[0], Inst::br(b[1]));
        let (zero, one, ten) = (f.iconst(Ty::I32, 0), f.iconst(Ty::I32, 1), f.iconst(Ty::I32, 10));
        let next = f.detached(Inst::NOP);
        let phi = f.phi(Ty::I32, &[(zero, b[0]), (next, b[2])]);
        let phi = f.push(b[1], phi);
        f.push(b[1], Inst::cond_br(Val(1), b[3], b[2]));
        *f.inst_mut(next) = Inst::bin(Op::Add, Ty::I32, phi, one);
        f.place_last(b[2], next);
        let c = f.push(b[2], Inst::icmp(IPred::Slt, next, ten));
        f.push(b[2], Inst::cond_br(c, b[1], b[4]));
        f.push(b[3], Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
        f.push(b[4], Inst::ret(Val::NONE));
        let q = freq(&ctx, &f);
        assert!((q.of(b[1]) - 10.0).abs() < 0.01, "{}", q.of(b[1]));
        assert!(q.of(b[3]) < 0.001);
        assert_eq!((weight(0, 10), weight(5, 5), weight(0, 0)), (1, 32768, 0));
    }

    /// What follows a loop runs as often as what precedes it, whatever its number of turns.
    #[test]
    fn after_constant_loops() {
        for turns in [1, 3, 24, 1000] {
            let (ctx, mut f, b) = func(6);
            f.push(b[0], Inst::br(b[1]));
            let (zero, one, end) = (f.iconst(Ty::I32, 0), f.iconst(Ty::I32, 1), f.iconst(Ty::I32, turns));
            for (from, at, to) in [(0, 1, 2), (2, 3, 4)] {
                let next = f.detached(Inst::NOP);
                let phi = f.phi(Ty::I32, &[(zero, b[from]), (next, b[at])]);
                let phi = f.push(b[at], phi);
                *f.inst_mut(next) = Inst::bin(Op::Add, Ty::I32, phi, one);
                f.place_last(b[at], next);
                let c = f.push(b[at], Inst::icmp(IPred::Slt, next, end));
                f.push(b[at], Inst::cond_br(c, b[at], b[to]));
            }
            f.push(b[2], Inst::br(b[3]));
            // Both around again.
            f.push(b[4], Inst::cond_br(Val(1), b[5], b[0]));
            f.push(b[5], Inst::ret(Val::NONE));
            let entry = f.add_block();
            f.push(entry, Inst::br(b[0]));
            let last = f.layout.pop().unwrap();
            f.layout.insert(0, last);
            let q = freq(&ctx, &f);
            let near = |b: Block, x: f32| assert!((q.of(b) / x - 1.0).abs() < 0.01, "{turns} turns, {:?}: {} for {x}", b, q.of(b));
            near(b[0], 24.0);
            near(b[1], 24.0 * turns as f32);
            near(b[2], 24.0);
            near(b[3], 24.0 * turns as f32);
            near(b[4], 24.0);
            near(b[5], 1.0);
        }
    }

    #[test]
    fn profile_wins() {
        let (ctx, mut f, b) = func(3);
        f.push(b[0], Inst::cond_br(Val(1), b[1], b[2]));
        f.push(b[1], Inst::ret(Val::NONE));
        f.push(b[2], Inst::ret(Val::NONE));
        f.entry_count = Some(100);
        f.counts = vec![100, 90, 10];
        let cfg = Cfg::new(&f);
        let q = freq(&ctx, &f);
        assert!(q.measured && (q.of(b[1]) - 0.9).abs() < 1e-6 && (q.prob(&cfg, b[0], 0) - 0.9).abs() < 1e-6);
    }
}
