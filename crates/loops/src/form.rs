//! The loop form other passes start from: a preheader, one latch, exits of its own.
use crate::an::Analyses;
use zeus_ir::{Block, Func, Inst, Op, Val};
use zeus_opt::fwd::Fwd;

/// Gives every loop that can have them a preheader, a single latch and dedicated exits (blocks only entered from the loop).
/// Loops entered or left by an indirect branch or a landing pad may miss some: passes check with [`Analyses::preheader`],
/// [`Analyses::latch`] and [`dedicated`]. True if the function changed; `an` is up to date after it.
pub fn run(f: &mut Func, an: &mut Analyses) -> bool {
    let mut changed = false;
    // Each time makes one loop more of those that hide several.
    for _ in 0..3 {
        if !separate(f, an) {
            break;
        }
        changed = true;
    }
    for exit in [false, true] {
        let mut e = Editor { f, placed: Vec::new() };
        for l in (0..an.loops.loops.len() as u32).rev() {
            if exit {
                exits(&mut e, an, l);
            } else {
                // The edges that enter a loop and those that go back are not the same: one analysis serves both.
                preheader(&mut e, an, l);
                latch(&mut e, an, l);
            }
        }
        if e.finish() {
            changed = true;
            an.update(f);
        }
    }
    changed
}

/// Ways back that make two loops of one: the one that goes on and leaves a variable alone, and the one that changes it.
/// `for (;;) { while (plain(s[i])) i++; .. start = i; }` often arrives as a single loop, whose short way pays for the variables of the long one.
fn separate(f: &mut Func, an: &mut Analyses) -> bool {
    let mut placed: Vec<(Block, Block, bool)> = Vec::new();
    let mut fwd = Fwd::default();
    for l in 0..an.loops.loops.len() as u32 {
        let h = an.header(l);
        let latches = unique(an.loops.loops[l as usize].latches.iter().copied());
        if !(2..=8).contains(&latches.len()) || h == f.entry() || starts_with_pad(f, h) {
            continue;
        }
        let preds = unique(an.cfg.preds(h).iter().copied());
        if preds.iter().any(|&p| f.op(f.term(p)) == Op::IndirectBr) {
            continue;
        }
        let phis: Vec<Val> = f.block_insts(h).take_while(|&v| f.op(v) == Op::Phi).collect();
        // The ways back that leave a variable as it is.
        let short = phis.iter().find_map(|&v| {
            let same: Vec<Block> = latches.iter().copied().filter(|&b| f.phi_pairs(v).filter(|p| p.1 == b).all(|p| p.0 == v)).collect();
            (!same.is_empty() && same.len() < latches.len()).then_some(same)
        });
        let Some(short) = short else { continue };
        // Only when the long way calls: the short one no longer pays for the registers a call takes. Without one, two loops test twice what one
        // tests once, and most ways are short (quicksort's `while (a[i] < x) i++` loses 3 %).
        let mut inner = vec![h];
        let mut todo = short.clone();
        while let Some(b) = todo.pop() {
            if !inner.contains(&b) {
                inner.push(b);
                todo.extend(an.cfg.preds(b).iter().copied().filter(|&p| an.loops.contains(l, p)));
            }
        }
        let calls = |b: Block| f.block_insts(b).any(|v| matches!(f.op(v), Op::Call | Op::Invoke));
        if inner.iter().any(|&b| calls(b)) || !an.loops.loops[l as usize].blocks.iter().any(|b| !inner.contains(b) && calls(*b)) {
            continue;
        }
        let rest: Vec<Block> = preds.into_iter().filter(|b| !short.contains(b)).collect();
        let n = merge_edges(f, &rest, h);
        placed.push((n, h, false));
        // What the short way leaves alone does not change in the inner loop.
        for v in phis {
            let own = f.phi_from(v, n).unwrap();
            if f.phi_pairs(v).all(|p| p.0 == v || p.0 == own) {
                fwd.set(v, own);
                f.remove(v);
            }
        }
    }
    if !place(f, &placed) {
        return false;
    }
    fwd.apply(f);
    an.update(f);
    true
}

/// Are all the ways into the exit blocks from the loop itself?
pub fn dedicated(an: &Analyses, l: u32) -> bool {
    an.exits(l).all(|(_, x)| an.cfg.preds(x).iter().all(|&p| an.loops.contains(l, p)))
}

struct Editor<'a> {
    f: &'a mut Func,
    /// (block, its place: right before or after another one)
    placed: Vec<(Block, Block, bool)>,
}

impl Editor<'_> {
    fn finish(self) -> bool {
        place(self.f, &self.placed)
    }
    /// Can the edges of `from` to `to` go through a new block?
    fn can_split(&self, from: Block, to: Block) -> bool {
        self.f.op(self.f.term(from)) != Op::IndirectBr && !starts_with_pad(self.f, to)
    }
}

/// Puts new blocks in the layout, each before or after a block of it. True if there are some.
pub(crate) fn place(f: &mut Func, placed: &[(Block, Block, bool)]) -> bool {
    if placed.is_empty() {
        return false;
    }
    let mut first = vec![u32::MAX; f.blocks.len()];
    let mut next = vec![u32::MAX; placed.len()];
    for (i, p) in placed.iter().enumerate().rev() {
        next[i] = std::mem::replace(&mut first[p.1.ix()], i as u32);
    }
    let old = std::mem::take(&mut f.layout);
    let mut out = Vec::with_capacity(old.len() + placed.len());
    // A new block can be placed next to another new one.
    fn emit(b: Block, placed: &[(Block, Block, bool)], first: &[u32], next: &[u32], out: &mut Vec<Block>) {
        for after in [false, true] {
            let mut i = first[b.ix()];
            while i != u32::MAX {
                if placed[i as usize].2 == after {
                    emit(placed[i as usize].0, placed, first, next, out);
                }
                i = next[i as usize];
            }
            if !after {
                out.push(b);
            }
        }
    }
    for b in old {
        emit(b, placed, &first, &next, &mut out);
    }
    f.layout = out;
    true
}

pub(crate) fn starts_with_pad(f: &Func, b: Block) -> bool {
    let mut v = f.first(b);
    while f.op(v) == Op::Phi {
        v = f.next(v);
    }
    f.op(v) == Op::LandingPad
}

/// Makes the edges from `preds` to `to` go through a new block (not in the layout), where the phi inputs they carried are merged.
pub(crate) fn merge_edges(f: &mut Func, preds: &[Block], to: Block) -> Block {
    let n = f.new_block();
    if !f.counts.is_empty() {
        let sum = preds.iter().map(|p| f.counts.get(p.ix()).copied().unwrap_or(0)).fold(0, u64::saturating_add);
        let c = sum.min(f.counts.get(to.ix()).copied().unwrap_or(0));
        f.set_count(n, c);
    }
    let mut v = f.first(to);
    let mut pairs = Vec::new();
    while f.op(v) == Op::Phi {
        pairs.clear();
        let mut rest = Vec::new();
        for p in f.phi_pairs(v) {
            if preds.contains(&p.1) { pairs.push(p) } else { rest.push(p) }
        }
        if !pairs.is_empty() {
            let one = pairs[0].0;
            let ty = f.ty(v);
            let x = if pairs.iter().all(|p| p.0 == one) {
                one
            } else {
                let i = f.phi(ty, &pairs);
                f.push(n, i)
            };
            rest.push((x, n));
            let i = f.phi(ty, &rest);
            *f.inst_mut(v) = i;
        }
        v = f.next(v);
    }
    f.push(n, Inst::br(to));
    for &p in preds {
        let t = f.term(p);
        f.map_succs(t, |s| if s == to { n } else { s });
    }
    n
}

fn unique(it: impl Iterator<Item = Block>) -> Vec<Block> {
    let mut v: Vec<Block> = it.collect();
    v.sort_unstable();
    v.dedup();
    v
}

fn preheader(e: &mut Editor, an: &Analyses, l: u32) {
    if an.preheader(l).is_some() {
        return;
    }
    let h = an.header(l);
    let from = unique(an.cfg.preds(h).iter().copied().filter(|&p| !an.loops.contains(l, p)));
    if h == e.f.entry() || from.iter().any(|&p| !e.can_split(p, h)) {
        return;
    }
    let n = merge_edges(e.f, &from, h);
    e.placed.push((n, h, false));
}

fn latch(e: &mut Editor, an: &Analyses, l: u32) {
    let latches = &an.loops.loops[l as usize].latches;
    let h = an.header(l);
    // One edge, not only one block.
    let edges = latches.iter().map(|&b| an.cfg.succs(b).iter().filter(|&&s| s == h).count()).sum::<usize>();
    if edges < 2 || latches.iter().any(|&p| !e.can_split(p, h)) {
        return;
    }
    let from = unique(latches.iter().copied());
    let last = *latches.iter().max_by_key(|b| an.cfg.order[b.ix()]).unwrap();
    let n = merge_edges(e.f, &from, h);
    e.placed.push((n, last, true));
}

fn exits(e: &mut Editor, an: &Analyses, l: u32) {
    let targets = unique(an.exits(l).map(|x| x.1));
    for x in targets {
        // Edges as they are now: an inner loop may have been given its own exit already.
        let inside = unique(an.cfg.preds(x).iter().copied().filter(|&p| an.loops.contains(l, p) && has_succ(e.f, p, x)));
        let outside = an.cfg.preds(x).iter().any(|&p| !an.loops.contains(l, p))
            || inside.len() < unique(an.cfg.preds(x).iter().copied().filter(|&p| an.loops.contains(l, p))).len();
        if inside.is_empty() || !outside || inside.iter().any(|&p| !e.can_split(p, x)) {
            continue;
        }
        let n = merge_edges(e.f, &inside, x);
        e.placed.push((n, x, false));
    }
}

fn has_succ(f: &Func, b: Block, s: Block) -> bool {
    let mut has = false;
    f.each_succ(f.term(b), |x| has |= x == s);
    has
}

/// Removes the blocks nothing reaches from the layout, and their edges from the phis. `an.cfg` must be up to date.
pub fn drop_unreachable(f: &mut Func, an: &Analyses) -> bool {
    let dead: Vec<Block> = f.layout.iter().copied().filter(|&b| !an.cfg.reachable(b)).collect();
    if dead.is_empty() {
        return false;
    }
    for &b in &dead {
        for &s in an.cfg.succs(b) {
            if an.cfg.reachable(s) {
                f.remove_phi_pred(s, b, true);
            }
        }
    }
    // An address taken keeps the block, empty of everything but an end.
    for &b in &dead {
        let mut v = f.first(b);
        while v.is_some() {
            let next = f.next(v);
            f.remove(v);
            v = next;
        }
        f.push(b, Inst::new(Op::Unreachable, zeus_ir::Ty::VOID, 0, 0, 0));
    }
    let taken = std::mem::take(&mut f.addr_taken);
    f.layout.retain(|b| an.cfg.reachable(*b) || taken.contains(b));
    f.addr_taken = taken;
    true
}

/// Puts all of `b` at the end of `a`, its only predecessor, whose only successor it is. The layout is the caller's business.
pub(crate) fn append_block(f: &mut Func, a: Block, b: Block, fwd: &mut zeus_opt::fwd::Fwd) {
    let t = f.term(a);
    f.remove(t);
    let mut v = f.first(b);
    while v.is_some() {
        let next = f.next(v);
        if f.op(v) == Op::Phi {
            let x = f.phi_from(v, a).expect("phi input");
            fwd.set(v, x);
            f.remove(v);
        } else {
            f.unlink(v);
            f.place_last(a, v);
        }
        v = next;
    }
    let mut succs = Vec::new();
    f.each_succ(f.term(a), |s| succs.push(s));
    for s in succs {
        f.rename_phi_pred(s, b, a);
    }
}
