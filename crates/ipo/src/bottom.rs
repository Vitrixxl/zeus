//! Goes through the program from the leaves up: inlines into each function those it calls, already optimized, then optimizes it.
use crate::calls::{CallGraph, func_kind, same_shape};
use crate::cost::{self, Known, Sim};
use crate::inline::Inliner;
use crate::par::{self, Slots};
use crate::summary::Summary;
use crate::{Options, copy};
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use zeus_ir::*;

/// What the inliner did.
#[derive(Default, Debug, Clone, Copy, PartialEq)]
pub struct InlineStats {
    pub inlined: u64,
    pub refused: u64,
    /// Rounds run again because an indirect call became direct.
    pub again: u64,
}

/// Bonus for the only call to a function: its body disappears.
const ONLY_CALL: u32 = 15_000;
/// The part of a call's work that inlining usually saves: calls that save more may cost more.
const USUAL_GAIN: f32 = 0.15;
/// A function with one caller goes in whatever it saves up to this size.
const SMALL_ONLY: u32 = 1500;
/// Runs per call of the function under which a block is cold.
const COLD: f32 = 0.03;
/// What a call that a profile says is hot may cost.
const HOT_CALL: u32 = 3000;
/// A caller stops growing there, but for tiny callees.
const MAX_CALLER: u32 = 250_000;
/// Instructions of other functions a caller may copy into itself: that many times what it had, or this much if it was small. Past
/// that only small bodies go in, and past twice that nothing does. Counts what is copied, not what we hope is left of it: code
/// whose objects stay in memory hardly shrinks.
const GROWTH: u32 = 3;
const ROOM: u32 = 3000;
/// A large function does not move into its only caller if both make more instructions than that: passes would take too long.
const MOVED: u32 = 25_000;
/// All reasons to pay more for a call, together, do not go past that many times the usual limit.
const MOST: f32 = 2.6;
/// The same when a good part of the body would leave the loop around the call.
const MOST_LEAVES: f32 = 4.0;
const LEAVES: f32 = 0.1;
/// How much of what could leave a loop does: something in it may write there.
const BELIEVED: f32 = 0.75;
/// A body so small that it is hardly more than the call.
const SMALL: u32 = 100;
/// Stack a callee may bring into a function that recurses.
const RECURSIVE_STACK: u32 = 256;
const MAX_STACK: u32 = 16 << 10;

#[derive(Default)]
struct Worker<S> {
    user: S,
    inl: Inliner,
    sim: Sim,
    /// By function: `turn` if it is known to be finished; the same if calls to it were already looked at.
    ready: Vec<u32>,
    looked: Vec<u32>,
    certain: Vec<u32>,
    turn: u32,
    queue: Vec<Pending>,
    /// (callee, previous): which bodies a call came through.
    history: Vec<(u32, u32)>,
    args: Vec<Known>,
    /// How often the stack slots of the caller are written.
    slots: Slotted,
}

/// By stack slot: runs of the block that writes it the most. Good for a function of so many instructions.
#[derive(Default)]
struct Slotted {
    most: Vec<(Val, f32)>,
    good: usize,
    /// Instructions that may still be looked at for this caller.
    left: usize,
}
const LOOKS: usize = 1_000_000;

impl Slotted {
    /// The slot an address leads to.
    fn root(f: &Func, inl: &mut Inliner, mut v: Val) -> Option<Val> {
        for _ in 0..8 {
            v = inl.value(v);
            match f.op(v) {
                Op::Alloca => return Some(v),
                Op::Gep => v = f.inst(v).va(),
                _ => return None,
            }
        }
        None
    }
    /// Is this slot only written by blocks that run `rare` times at most?
    fn quiet(&mut self, f: &Func, inl: &mut Inliner, slot: Val, rare: f32) -> bool {
        if self.good != f.insts.len() {
            if self.left < f.insts.len() {
                return false;
            }
            self.left -= f.insts.len();
            self.good = f.insts.len();
            self.most.clear();
            for v in (0..f.insts.len() as u32).map(Val) {
                let b = f.block_of(v);
                let i = f.inst(v);
                if b.is_none() || matches!(i.op, Op::Load | Op::Gep | Op::Phi | Op::ICmp) {
                    // (A phi of addresses is a use like another only when something is done with it: too rare to look at.)
                    if i.op != Op::Phi || b.is_none() {
                        continue;
                    }
                }
                let marker = i.op == Op::Intrin && matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd);
                let often = if matches!(i.op, Op::Phi) || i.op == Op::Store && Self::root(f, inl, i.va()).is_some() { f32::MAX } else { inl.freq[b.ix()] };
                let most = &mut self.most;
                f.each_operand(v, |o| {
                    if !marker && f.ty(o).is_ptr() && let Some(s) = Self::root(f, inl, o) {
                        most.push((s, often));
                    }
                });
            }
            self.most.sort_unstable_by(|a, b| a.0.cmp(&b.0).then(b.1.total_cmp(&a.1)));
            self.most.dedup_by_key(|x| x.0);
        }
        let k = self.most.binary_search_by_key(&slot, |x| x.0);
        k.is_ok_and(|k| self.most[k].1 <= rare)
    }
}

#[derive(Copy, Clone)]
struct Pending {
    call: Val,
    callee: u32,
    /// Index in `history`, `u32::MAX` for a call that was in the function from the start.
    via: u32,
    original: bool,
}

/// Everything threads share.
struct Shared<'a, F> {
    ctx: &'a Ctx,
    opts: &'a Options,
    cg: &'a CallGraph,
    funcs: Slots<Func>,
    done: Slots<Option<Summary>>,
    calls: Slots<Affinity>,
    scc: Vec<u32>,
    recursive: Vec<bool>,
    /// Functions named by each one that are finished before it starts, sorted.
    before: Vec<Vec<u32>>,
    called: Vec<bool>,
    simplify: F,
    /// With a profile, how often a hot block runs; 0 without.
    hot: u64,
    /// The fields of [`InlineStats`].
    stats: [AtomicU64; 3],
}

/// Runs `simplify` on every function once the functions it calls are done and inlined into it where it pays off.
pub fn bottom_up<S: Default>(
    m: &mut Module,
    opts: &Options,
    simplify: impl Fn(&Ctx, &mut Func, &mut S) + Sync,
) -> InlineStats {
    let cg = CallGraph::new(m, opts.threads);
    bottom_up_with(m, opts, &cg, simplify).0
}

/// (caller, callee, runs of the calls for one run of the caller).
pub(crate) type Affinity = Vec<(Sym, Sym, f32)>;

pub(crate) fn bottom_up_with<S: Default>(
    m: &mut Module,
    opts: &Options,
    cg: &CallGraph,
    simplify: impl Fn(&Ctx, &mut Func, &mut S) + Sync,
) -> (InlineStats, Affinity) {
    let n = m.funcs.len();
    let (order, scc) = cg.bottom_up_order();
    let mut position = vec![0u32; n];
    order.iter().enumerate().for_each(|(i, &f)| position[f as usize] = i as u32);

    // Tasks: the functions in order and, after each component of several functions, one that waits for all of them.
    let mut task_func: Vec<u32> = Vec::with_capacity(n);
    let mut whole = vec![0u32; n]; // by component: the task that ends it
    let mut own = vec![0u32; n];
    let mut recursive = vec![false; n];
    let mut i = 0;
    while i < n {
        let c = scc[order[i] as usize];
        let start = i;
        while i < n && scc[order[i] as usize] == c {
            own[order[i] as usize] = task_func.len() as u32;
            task_func.push(order[i]);
            i += 1;
        }
        if i - start > 1 {
            task_func.push(u32::MAX);
            order[start..i].iter().for_each(|&f| recursive[f as usize] = true);
        }
        whole[c as usize] = task_func.len() as u32 - 1;
    }
    let ntasks = task_func.len();
    let mut waits = vec![0u32; ntasks];
    let mut edges: Vec<(u32, u32)> = Vec::new();
    let mut before: Vec<Vec<u32>> = vec![Vec::new(); n];
    let mut called = vec![false; n];
    for f in 0..n {
        let mut deps: Vec<u32> = Vec::new();
        for g in cg.sites[f].iter().map(|s| s.callee).chain(cg.refs[f].iter().copied()) {
            called[g as usize] = true;
            if g as usize == f {
                recursive[f] = true;
            }
            if position[g as usize] < position[f] {
                before[f].push(g);
                deps.push(if scc[g as usize] == scc[f] { own[g as usize] } else { whole[scc[g as usize] as usize] });
            }
        }
        if recursive[f] && whole[scc[f] as usize] != own[f] {
            edges.push((own[f], whole[scc[f] as usize]));
        }
        deps.sort_unstable();
        deps.dedup();
        edges.extend(deps.into_iter().map(|d| (d, own[f])));
        before[f].sort_unstable();
        before[f].dedup();
    }
    let mut at = vec![0u32; ntasks + 1];
    for &(a, b) in &edges {
        at[a as usize + 1] += 1;
        waits[b as usize] += 1;
    }
    (0..ntasks).for_each(|i| at[i + 1] += at[i]);
    let mut fill = at.clone();
    let mut after = vec![0u32; edges.len()];
    for &(a, b) in &edges {
        after[fill[a as usize] as usize] = b;
        fill[a as usize] += 1;
    }
    let weight: Vec<u32> =
        task_func.iter().map(|&f| if f == u32::MAX { 0 } else { m.funcs[f as usize].insts.len() as u32 }).collect();

    let hot = crate::profile::hot_count(m);
    let mut done: Vec<Option<Summary>> = vec![None; n];
    let mut calls: Vec<Affinity> = vec![Vec::new(); n];
    let shared = Shared {
        ctx: &m.ctx,
        opts,
        cg,
        funcs: Slots::new(&mut m.funcs),
        done: Slots::new(&mut done),
        calls: Slots::new(&mut calls),
        scc,
        recursive,
        before,
        called,
        simplify,
        hot,
        stats: Default::default(),
    };
    par::graph(
        &waits,
        |i| &after[at[i as usize] as usize..at[i as usize + 1] as usize],
        &weight,
        opts.threads,
        |t, w: &mut Worker<S>| {
            let f = task_func[t as usize];
            if f != u32::MAX {
                w.function(&shared, f);
            }
        },
    );
    let [inlined, refused, again] = shared.stats.map(|n| n.into_inner());
    for f in &m.funcs {
        if let SymKind::Func { attrs, .. } = &mut m.ctx.syms[f.sym.0 as usize].kind {
            *attrs = f.attrs;
        }
    }
    (InlineStats { inlined, refused, again }, calls.concat())
}

/// Inlines the functions of these names, and only them, wherever they are called from code that is not cold; then runs `after` on
/// the functions that changed.
pub fn inline_only<S: Default>(
    m: &mut Module,
    opts: &Options,
    names: &[&[u8]],
    after: impl Fn(&Ctx, &mut Func, &mut S) + Sync,
) -> InlineStats {
    let ctx = &m.ctx;
    let bodies: Vec<(u32, Func, Summary)> = (m.funcs.iter().enumerate())
        .filter(|(_, f)| names.contains(&ctx.name(f.sym)))
        .map(|(k, f)| (k as u32, f.clone(), Summary::new(ctx, f)))
        .collect();
    if bodies.is_empty() {
        return InlineStats::default();
    }
    let done = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, (inl, user): &mut (Inliner, S)| {
        let mut stats = InlineStats::default();
        if bodies.iter().any(|b| b.0 == k as u32) || f.attrs.any(FnAttr::COLD | FnAttr::MINSIZE | FnAttr::OPTNONE) {
            return stats;
        }
        let mut sites: Vec<(Val, usize)> = Vec::new();
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if let Some(c) = direct_body(ctx, f, v)
                    && let Some(at) = bodies.iter().position(|b| b.0 == c)
                {
                    sites.push((v, at));
                }
            }
        }
        if sites.is_empty() {
            return stats;
        }
        let cfg = Cfg::new(f);
        let freq = Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)));
        inl.begin(f, &freq.block);
        for (v, at) in sites {
            let (_, g, s) = &bodies[at];
            let home = f.block_of(v);
            let cold = inl.freq[home.ix()] < COLD || f.counts.get(home.ix()) == Some(&0);
            if inl.dead.has(home.ix()) || cold || !Inliner::can(ctx, f, v, g, s) {
                stats.refused += 1;
                continue;
            }
            inl.inline(ctx, f, v, g, s);
            stats.inlined += 1;
        }
        if inl.end(f) {
            after(ctx, f, user);
        }
        stats
    });
    let mut stats = InlineStats::default();
    done.iter().for_each(|s| (stats.inlined, stats.refused) = (stats.inlined + s.inlined, stats.refused + s.refused));
    stats
}

impl<S: Default> Worker<S> {
    fn function<F: Fn(&Ctx, &mut Func, &mut S) + Sync>(&mut self, sh: &Shared<F>, me: u32) {
        // SAFETY: only this task touches this function until it ends, and the graph makes those that read it wait.
        let f = unsafe { sh.funcs.get_mut(me as usize) };
        let n = sh.called.len();
        if self.ready.len() < n {
            self.ready.resize(n, 0);
            self.looked.resize(n, 0);
            self.certain.resize(n, 0);
        }
        self.turn += 1;
        for &g in &sh.before[me as usize] {
            self.ready[g as usize] = self.turn;
            self.certain[g as usize] = self.turn;
        }
        self.queue.clear();
        self.history.clear();
        for s in &sh.cg.sites[me as usize] {
            // A call inside a cycle does not say that the callee is ready, but whoever waits for us waits for it too.
            self.certain[s.callee as usize] = self.turn;
            self.queue.push(Pending { call: s.call, callee: s.callee, via: u32::MAX, original: true });
        }
        for round in 0..3 {
            self.inline_all(sh, f, me);
            (sh.simplify)(sh.ctx, f, &mut self.user);
            if round == 2 || !self.new_calls(sh, f, me) {
                break;
            }
            sh.stats[2].fetch_add(1, Relaxed);
        }
        let called = sh.called[me as usize];
        if called && copy::is_sparse(f) {
            copy::compact(sh.ctx, f);
        }
        let mut s = Summary::new(sh.ctx, f);
        // SAFETY: as above.
        let calls = unsafe { sh.calls.get_mut(me as usize) };
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if let Some(k) = direct_body(sh.ctx, f, v) {
                    if self.certain[k as usize] != self.turn {
                        s.uncertain.push(k);
                    }
                    let to = f.callee_sym(v).expect("a direct call");
                    calls.push((f.sym, to, s.freq.get(b.ix()).copied().unwrap_or(1.0)));
                }
            }
        }
        if !called {
            return;
        }
        s.uncertain.sort_unstable();
        s.uncertain.dedup();
        // SAFETY: as above.
        unsafe { *sh.done.get_mut(me as usize) = Some(s) };
    }

    /// Queues direct calls to functions no call named before the last simplification.
    fn new_calls<F>(&mut self, sh: &Shared<F>, f: &Func, me: u32) -> bool {
        self.queue.clear();
        self.history.clear();
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if let Some(k) = direct_body(sh.ctx, f, v)
                    && k != me
                    && self.ready[k as usize] == self.turn
                    && self.looked[k as usize] != self.turn
                {
                    self.queue.push(Pending { call: v, callee: k, via: u32::MAX, original: false });
                }
            }
        }
        !self.queue.is_empty()
    }

    fn inline_all<F>(&mut self, sh: &Shared<F>, f: &mut Func, me: u32) {
        let ctx = sh.ctx;
        self.queue.retain(|p| p.callee != me && self.ready[p.callee as usize] == self.turn);
        if self.queue.is_empty() {
            return;
        }
        let cfg = Cfg::new(f);
        let loops = Loops::new(&cfg, &Dom::new(&cfg));
        let freq = Freq::new(ctx, f, &cfg, &loops);
        let (mut size, ..) = cost::body(ctx, f, &cfg.rpo, |_| 1.0);
        self.inl.begin(f, &freq.block);
        (self.slots.good, self.slots.left) = (0, LOOKS);
        // Room for copies. A function with one caller moves in: it adds nothing to the program.
        let insts: usize = f.layout.iter().map(|&b| f.block_insts(b).count()).sum();
        let room = (insts as u32).saturating_mul(GROWTH).max(ROOM);
        let mut taken = 0u32;
        // Small bodies first: a large caller must not run out of room for them.
        let mut later: Vec<Pending> = Vec::new();
        let (mut at, mut next) = (0, 0);
        loop {
            let p = if at < self.queue.len() {
                at += 1;
                let p = self.queue[at - 1];
                // SAFETY: as below.
                if unsafe { sh.done.get(p.callee as usize) }.as_ref().is_some_and(|s| s.size > SMALL) {
                    later.push(p);
                    continue;
                }
                p
            } else if next < later.len() {
                next += 1;
                later[next - 1]
            } else {
                break;
            };
            self.looked[p.callee as usize] = self.turn;
            let home = f.block_of(p.call);
            if self.inl.dead.has(home.ix()) || self.inl.freq[home.ix()] == 0.0 {
                continue;
            }
            // SAFETY: it is finished (see `ready`), nobody writes to it any more.
            let Some(s) = (unsafe { sh.done.get(p.callee as usize) }) else { continue };
            let g = unsafe { sh.funcs.get(p.callee as usize) };
            let full = if taken > 2 * room { Full::Nothing } else if taken > room { Full::Small } else { Full::No };
            let Some(left) = self.pays_off(sh, f, me, size, full, p, g, s) else {
                sh.stats[1].fetch_add(1, Relaxed);
                continue;
            };
            sh.stats[0].fetch_add(1, Relaxed);
            self.inl.inline(ctx, f, p.call, g, s);
            size += left;
            if !(p.original && moves(sh, p.callee)) {
                taken += s.insts;
            }
            // What it waited for is finished for us too: its vtables may give us new calls.
            for &k in &sh.before[p.callee as usize] {
                self.ready[k as usize] = self.turn;
                self.certain[k as usize] = self.turn;
            }
            let via = self.history.len() as u32;
            self.history.push((p.callee, p.via));
            for k in 0..self.inl.calls.len() {
                let (v, was_direct) = self.inl.calls[k];
                let callee = self.inl.value(f.callee(v));
                let i = f.inst(callee);
                if i.op != Op::SymAddr || i.sym_off() != 0 {
                    continue;
                }
                let Some((sig, Some(c), _)) = func_kind(ctx, Sym(i.a)) else { continue };
                if s.uncertain.binary_search(&c).is_ok() || !same_shape(ctx.get_sig(sig), ctx.get_sig(SigId(f.inst(v).c))) {
                    continue;
                }
                if was_direct {
                    self.certain[c as usize] = self.turn;
                    if sh.scc[c as usize] != sh.scc[me as usize] {
                        self.ready[c as usize] = self.turn;
                    }
                }
                if c == me || self.ready[c as usize] != self.turn {
                    continue;
                }
                let mut h = via;
                while h != u32::MAX && self.history[h as usize].0 != c {
                    h = self.history[h as usize].1;
                }
                if h == u32::MAX {
                    self.queue.push(Pending { call: v, callee: c, via, original: false });
                }
            }
        }
        self.inl.end(f);
    }

    /// Decides. Gives what the body will add to the caller.
    #[allow(clippy::too_many_arguments)]
    fn pays_off<F>(&mut self, sh: &Shared<F>, f: &Func, me: u32, size: u32, full: Full, p: Pending, g: &Func, s: &Summary) -> Option<u32> {
        let ctx = sh.ctx;
        let i = f.inst(p.call);
        if !Inliner::can(ctx, f, p.call, g, s) {
            return None;
        }
        if g.attrs.has(FnAttr::ALWAYSINLINE) {
            return Some(s.size);
        }
        if s.calls_itself && p.via != u32::MAX || s.stack > MAX_STACK && s.stack > f_stack(f) {
            return None;
        }
        if sh.recursive[me as usize] && (s.stack > RECURSIVE_STACK || s.dynamic_stack) {
            return None;
        }
        let home = f.block_of(p.call);
        let freq = self.inl.freq[home.ix()];
        // Runs of this very call, when a profile tells.
        let runs = if sh.hot > 0 { f.counts.get(home.ix()).copied() } else { None };
        let cold = freq < COLD
            || runs == Some(0)
            || (i.call_attrs() | g.attrs).any(FnAttr::COLD | FnAttr::NORETURN) || f.attrs.has(FnAttr::COLD);
        let overhead = cost::call_overhead(ctx, f, p.call);
        let mut limit = sh.opts.inline_limit;
        if g.attrs.any(FnAttr::INLINEHINT | FnAttr::HOT) {
            limit = limit * 13 / 10;
        }
        if s.calls_itself {
            limit /= 2;
        }
        if cold || f.attrs.has(FnAttr::MINSIZE) {
            limit = 0;
        } else if f.attrs.has(FnAttr::OPTSIZE) {
            limit = 50;
        } else if runs.is_some_and(|n| n >= sh.hot) {
            limit = limit.max(HOT_CALL);
        } else if runs.is_some_and(|n| n < sh.hot / 256) {
            limit /= 4;
        } else if freq >= 4.0 {
            // Each loop around the call makes it worth more.
            limit = (limit as f32 * (1.0 + freq.log2() / 5.0).min(2.1)) as u32;
        }
        if size > MAX_CALLER && s.size > SMALL {
            limit = limit.min(25);
        }
        let fits = s.insts < ROOM || f.insts.len() as u32 + s.insts < MOVED;
        let only = p.original && !cold && moves(sh, p.callee) && size < MAX_CALLER && fits;
        match full {
            Full::Nothing if !only => return None,
            Full::Small if !only && s.size > SMALL => limit = limit.min(25),
            _ => {}
        }
        // What the arguments bring.
        self.args.clear();
        let mut worth = false;
        // Arguments computed much less often than the call runs: the same from one call to the next.
        let mut steady = 0u64;
        for n in 0..f.args(p.call).len().min(64) {
            let a = f.args(p.call)[n];
            let a = self.inl.value(a);
            if n < 63 && freq >= 4.0 && f.op(a) != Op::Alloca && steady_value(f, &mut self.inl, &mut self.slots, a, freq / 4.0, 4) {
                steady |= 1 << n;
            }
            let known = argument(f, &mut self.inl, a);
            let useful = match known {
                Known::Nothing => false,
                Known::Slot(..) => s.useful.slot >> n & 1 != 0 || s.useful.constant >> n & 1 != 0,
                _ => s.useful.constant >> n & 1 != 0 || matches!(known, Known::Addr(..)) && s.useful.slot >> n & 1 != 0,
            };
            worth |= useful;
            self.args.push(if let Known::Slot(_, off) = known { Known::Slot(n as u8, off) } else { known });
        }
        // The part of one call's work that goes away, from what is left of the body: a call is nothing next to a long loop, but
        // a lot next to a test that often returns at once.
        // Paying more than usual is for code that runs many times.
        let leaves = BELIEVED * s.repeated.iter().filter(|r| r.0 & !steady == 0).map(|r| r.1).sum::<f32>();
        let many = freq >= 4.0 && leaves >= LEAVES * s.work;
        let generous = if many {
            3.0
        } else if freq >= 4.0 || runs.is_some_and(|n| n >= sh.hot) {
            2.0
        } else {
            1.0
        };
        let most = if many { MOST_LEAVES } else { MOST };
        // A loop too long to go away stays a loop: fine to copy a few times (the inner product of a matrix product), not in twenty places.
        let stays = s.size + s.unrolled > cost::UNROLLED && sh.cg.ncalls[p.callee as usize] <= 4;
        let unrolled = if stays { 0 } else { s.unrolled };
        let slot = self.args.iter().any(|a| matches!(a, Known::Slot(..))) && worth;
        let bound = |left: u32, straight: bool| -> u32 {
            let saved = overhead as f32 + leaves + (s.work - leaves) * (1.0 - left as f32 / s.size.max(1) as f32);
            let part = saved / (s.work + overhead as f32);
            let mut l = limit as f32 * (part / USUAL_GAIN).clamp(0.4, generous);
            if straight {
                l *= 1.5;
            }
            l = l.min((sh.opts.inline_limit as f32 * most).max(limit as f32));
            if only && (part >= 0.02 || slot || s.size <= SMALL_ONLY) {
                l += ONLY_CALL as f32;
            }
            (l as u32 + overhead).saturating_sub(unrolled)
        };
        // A short function that seldom needs a long one is better off without it: it can then go into its own callers.
        let small = sh.opts.inline_limit;
        // (Called from a single place, that is only worth something in a loop.)
        let wanted = (sh.cg.ncalls[me as usize] >= 2 || sh.cg.again[me as usize] && !moves(sh, me)) && !f.attrs.any(FnAttr::NOINLINE | FnAttr::COLD);
        let defers = |left: u32| wanted && freq <= 0.6 && left > SMALL && size <= small && size + left > small;
        if s.size <= bound(s.size, s.blocks == 1) && !defers(s.size) {
            return Some(s.size);
        }
        if !worth {
            return None;
        }
        let r = self.sim.run(ctx, g, &s.rpo, &self.args, bound(0, true));
        (r.cost <= bound(r.cost, r.straight) + r.bonus && !defers(r.cost)).then_some(r.cost)
    }
}

/// How much room a caller has left for copies.
#[derive(Copy, Clone)]
enum Full {
    No,
    Small,
    Nothing,
}

/// Is there one call to this function in the whole program? Its body then goes there, and nowhere else.
fn moves<F>(sh: &Shared<F>, callee: u32) -> bool {
    sh.cg.ncalls[callee as usize] == 1 && !sh.cg.escapes[callee as usize]
}

/// Is this value computed in a block that runs `rare` times at most, or only from such values? What is read in the stack slots of the caller
/// (often an object just inlined, not yet split) must not be written more often either.
fn steady_value(f: &Func, inl: &mut Inliner, slots: &mut Slotted, v: Val, rare: f32, depth: u32) -> bool {
    let i = *f.inst(v);
    let b = f.block_of(v);
    if b.is_none() || inl.freq[b.ix()] <= rare {
        return true;
    }
    let load = i.op == Op::Load && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic;
    if depth == 0 || !(i.op.is_pure() || load) {
        return false;
    }
    if load && let Some(slot) = Slotted::root(f, inl, i.va()) {
        return slots.quiet(f, inl, slot, rare);
    }
    let mut ok = true;
    f.each_operand(v, |o| {
        if ok {
            let o = inl.value(o);
            ok = steady_value(f, inl, slots, o, rare, depth - 1);
        }
    });
    ok
}

/// What is known of an argument. The number of a slot is filled in by the caller.
fn argument(f: &Func, inl: &mut Inliner, a: Val) -> Known {
    let (mut v, mut off) = (a, 0i64);
    for _ in 0..6 {
        let i = f.inst(v);
        match i.op {
            Op::IConst if off == 0 => return Known::Int(i.imm()),
            Op::SymAddr => return Known::Addr(Sym(i.a), i.sym_off().wrapping_add(off)),
            Op::Alloca if !i.flags.has(Fl::DYNAMIC) => return Known::Slot(0, off),
            Op::Gep if i.vb().is_none() => {
                off += i.disp() as i64;
                v = inl.value(i.va());
            }
            _ => break,
        }
    }
    Known::Nothing
}

fn f_stack(f: &Func) -> u32 {
    f.block_insts(f.entry()).filter(|&v| f.op(v) == Op::Alloca).fold(0, |n, v| n.saturating_add(f.inst(v).a))
}

/// The body a call names, when it can be put in its place.
fn direct_body(ctx: &Ctx, f: &Func, v: Val) -> Option<u32> {
    let i = f.inst(v);
    if !matches!(i.op, Op::Call | Op::Invoke) {
        return None;
    }
    let (sig, body, _) = func_kind(ctx, f.callee_sym(v)?)?;
    if !same_shape(ctx.get_sig(sig), ctx.get_sig(SigId(i.c))) {
        return None;
    }
    body
}
