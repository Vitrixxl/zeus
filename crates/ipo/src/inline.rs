//! Replaces a call by the body of the function it names.
use crate::copy;
use crate::summary::{Summary, TRACKED, UNKNOWN};
use zeus_ir::util::{BitSet, Map};
use zeus_ir::*;
use zeus_opt::fwd::Fwd;

/// Inlines into one function at a time: [`Inliner::begin`], [`Inliner::inline`] as often as wanted, [`Inliner::end`].
#[derive(Default)]
pub(crate) struct Inliner {
    map: Vec<Val>,
    /// First and last block of `f` for each block of the callee.
    start: Vec<Block>,
    stop: Vec<Block>,
    args: Vec<Val>,
    fwd: Fwd,
    /// The layout, as a linked list by block number.
    follow: Vec<Block>,
    alias: Map<Alias, u32>,
    alias_ready: bool,
    /// Scopes in use from which they are worth tidying again.
    tidy_at: u8,
    /// Landing pads already split so that a resumed exception can enter: (landing pad, what follows it).
    resumes: Vec<(Block, Block)>,
    /// Blocks no longer reachable because the callee never returns.
    pub dead: BitSet,
    /// Runs of each block per call of `f`.
    pub freq: Vec<f32>,
    /// Calls that came with the last body, and whether they already named their callee there.
    pub calls: Vec<(Val, bool)>,
    active: bool,
}

/// How the blocks of a body get in.
struct Site {
    call: Val,
    invoke: bool,
    tail: bool,
    nounwind: bool,
}

impl Inliner {
    pub fn begin(&mut self, f: &Func, freq: &[f32]) {
        self.fwd.reset();
        self.follow.clear();
        self.follow.resize(f.blocks.len(), Block::NONE);
        for w in f.layout.windows(2) {
            self.follow[w[0].ix()] = w[1];
        }
        self.alias_ready = false;
        self.tidy_at = 0;
        self.resumes.clear();
        self.dead.reset(f.blocks.len());
        self.freq.clear();
        self.freq.extend_from_slice(freq);
        self.active = false;
    }
    /// Current value of an operand that earlier inlinings may have replaced.
    pub fn value(&mut self, v: Val) -> Val {
        self.fwd.get(v)
    }
    /// Puts every use and the layout in order. True if something was inlined.
    pub fn end(&mut self, f: &mut Func) -> bool {
        if !self.active {
            return false;
        }
        let entry = f.layout[0];
        f.layout.clear();
        let mut b = entry;
        while !b.is_none() {
            if !self.dead.has(b.ix()) {
                f.layout.push(b);
            }
            b = self.follow[b.ix()];
        }
        self.fwd.apply(f);
        prune(f);
        true
    }

    fn new_block(&mut self, f: &mut Func, freq: f32) -> Block {
        let b = f.new_block();
        self.follow.push(Block::NONE);
        self.freq.push(freq);
        if f.blocks.len() > self.dead.words.len() * 64 {
            self.dead.words.push(0);
        }
        b
    }
    /// Lays `b` out right after `at`.
    fn lay(&mut self, at: Block, b: Block) {
        self.follow[b.ix()] = std::mem::replace(&mut self.follow[at.ix()], b);
    }

    /// Can `g` be inlined at this call, whatever it costs?
    pub fn can(ctx: &Ctx, f: &Func, call: Val, g: &Func, s: &Summary) -> bool {
        let i = f.inst(call);
        s.never.is_none()
            && !i.flags.has(Fl::MUSTTAIL)
            && !i.call_attrs().has(FnAttr::NOINLINE)
            && !f.attrs.any(FnAttr::OPTNONE | FnAttr::NAKED)
            && f.attrs.has(FnAttr::STRICTFP) == g.attrs.has(FnAttr::STRICTFP)
            // Code for a newer processor must stay behind the test that guards the call.
            && ctx.sym(f.sym).feat.has(ctx.sym(g.sym).feat)
            && (f.personality.is_none() || g.personality.is_none() || f.personality == g.personality)
            && (!s.returns_twice || f.attrs.has(FnAttr::RETURNS_TWICE))
            && crate::calls::same_shape(ctx.get_sig(SigId(i.c)), ctx.get_sig(g.sig))
    }

    /// Where the copies come from: what has a number of `had` or more was made for them.
    fn places(&self, f: &mut Func, g: &Func, call: Val, had: usize) {
        if let (Some(d), Some(from)) = (&mut f.debug, &g.debug) {
            let at = d.at(call);
            d.inlined(from, at, |v| self.map.get(v.ix()).copied().filter(|t| t.is_some() && t.ix() >= had));
        }
    }
    /// Does it. The call must be placed in a live block, and [`Inliner::can`] have said yes.
    pub fn inline(&mut self, ctx: &Ctx, f: &mut Func, call: Val, g: &Func, s: &Summary) {
        self.active = true;
        let had = f.insts.len();
        let i = *f.inst(call);
        let site = Site {
            call,
            invoke: i.op == Op::Invoke,
            tail: i.flags.has(Fl::TAIL),
            nounwind: i.call_attrs().has(FnAttr::NOUNWIND),
        };
        let home = f.block_of(call);
        let freq = self.freq[home.ix()];
        let count = f.counts.get(home.ix()).copied();
        self.args.clear();
        self.args.extend_from_slice(f.args(call));
        for a in &mut self.args {
            *a = self.fwd.get(*a);
        }
        self.map.clear();
        self.map.resize(g.insts.len(), Val::NONE);
        self.byval(ctx, f, call, g);
        self.map[..self.args.len()].copy_from_slice(&self.args);
        self.merge_attrs(f, g);
        self.calls.clear();

        let scopes = self.scopes(ctx, f, call, g, s, freq);
        let mut stack = None;
        if s.dynamic_stack {
            stack = Some(f.insert_before(call, Inst::new(Op::Intrin, Ty::PTR, 0, 0, 0)));
            f.inst_mut(stack.unwrap()).sub = Intrinsic::StackSave as u16;
        }
        // Slots with a constant size become ours; those without markers live as long as the call did.
        let entry_at = f.first(f.entry());
        let mut slots: Vec<Val> = Vec::new();
        let marked = marked_slots(g);
        for v in g.block_insts(g.entry()) {
            let a = *g.inst(v);
            if a.op == Op::Alloca && !a.flags.has(Fl::DYNAMIC) {
                let new = f.insert_before(entry_at, a);
                self.map[v.ix()] = new;
                if !marked.contains(&v) {
                    slots.push(new);
                }
            }
        }
        for &p in &slots {
            lifetime(f, call, p, Intrinsic::LifetimeStart);
        }

        if !site.invoke && g.layout.len() == 1 && g.op(g.term(g.entry())) == Op::Ret {
            self.straight(f, g, &site, &scopes);
            self.places(f, g, call, had);
            for &p in &slots {
                lifetime(f, call, p, Intrinsic::LifetimeEnd);
            }
            if let Some(sp) = stack {
                stack_restore(f, call, sp);
            }
            f.remove(call);
            return;
        }

        // Cut the block at the call; the body goes in between.
        let tail = f.split_block(call);
        let made = self.new_block_from_split(tail, freq);
        debug_assert_eq!(made, tail);
        if let Some(n) = count {
            f.counts.resize(f.blocks.len(), 0);
            f.counts[tail.ix()] = n;
        }
        self.lay(home, tail);
        let mut succs: Vec<Block> = Vec::new();
        f.each_succ(f.term(tail), |s| succs.push(s));
        succs.sort_unstable();
        succs.dedup();
        for s in succs {
            f.rename_phi_pred(s, home, tail);
        }

        // Names first: a body refers to values and blocks that come later.
        self.start.clear();
        self.start.resize(g.blocks.len(), Block::NONE);
        self.stop.clone_from(&self.start);
        let mut last = home;
        for (n, &b) in g.layout.iter().enumerate() {
            let new = if n == 0 {
                home
            } else {
                let w = s.freq.get(b.ix()).copied().unwrap_or(1.0);
                let new = self.new_block(f, freq * w);
                if let Some(c) = count {
                    let c = match (g.counts.get(b.ix()), g.entry_count) {
                        (Some(&n), Some(e)) if e > 0 => (n as u128 * c as u128 / e as u128) as u64,
                        _ => (c as f64 * w as f64) as u64,
                    };
                    f.counts.resize(f.blocks.len(), 0);
                    f.counts[new.ix()] = c;
                }
                self.lay(last, new);
                new
            };
            last = new;
            self.start[b.ix()] = new;
            for v in g.block_insts(b) {
                if self.map[v.ix()].is_none() {
                    self.map[v.ix()] = f.detached(Inst::NOP);
                }
            }
        }
        let mut rets: Vec<(Val, Block)> = Vec::new();
        let mut throws: Vec<Block> = Vec::new();
        let mut resumed: Vec<(Val, Block)> = Vec::new();
        let unwind = site.invoke.then(|| f.invoke_targets(call)[1]);
        for &b in &g.layout {
            let mut at = self.start[b.ix()];
            for v in g.block_insts(b) {
                let i = *g.inst(v);
                match i.op {
                    Op::Alloca if !i.flags.has(Fl::DYNAMIC) => continue,
                    Op::Ret => {
                        let r = if i.va().is_some() { self.operand(f, g, i.va()) } else { Val::NONE };
                        rets.push((r, at));
                        for &p in &slots {
                            let end = marker(f, p, Intrinsic::LifetimeEnd);
                            f.push(at, end);
                        }
                        if let Some(sp) = stack {
                            let a = f.add_extra_vals(&[sp]);
                            f.push(at, Inst { sub: Intrinsic::StackRestore as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) });
                        }
                        f.push(at, Inst::br(tail));
                        continue;
                    }
                    Op::Resume if unwind.is_some() => {
                        resumed.push((self.operand(f, g, i.va()), at));
                        // Its target is only known once the landing pad is cut.
                        continue;
                    }
                    _ => {}
                }
                let new = self.map[v.ix()];
                if !self.copy(f, g, v, new, &site, &scopes) {
                    continue;
                }
                f.place_last(at, new);
                let direct = matches!(i.op, Op::Call | Op::Invoke) && g.op(g.callee(v)) == Op::SymAddr;
                match f.op(new) {
                    Op::Call => {
                        self.calls.push((new, direct));
                        if let Some(to) = unwind
                            && !throws_nothing(ctx, f, new)
                        {
                            let next = self.new_block(f, self.freq[at.ix()]);
                            if count.is_some() {
                                f.counts.resize(f.blocks.len(), 0);
                                f.counts[next.ix()] = f.counts[at.ix()];
                            }
                            self.lay(at, next);
                            to_invoke(f, new, next, to);
                            throws.push(at);
                            at = next;
                        }
                    }
                    Op::Invoke => self.calls.push((new, direct)),
                    _ => {}
                }
                if f.op(new).is_term() && self.calls.last().is_none_or(|c| c.0 != new) || i.op == Op::Invoke {
                    let start = &self.start;
                    f.map_succs(new, |b| start[b.ix()]);
                }
                if let (Op::LandingPad, Some(u)) = (i.op, unwind) {
                    add_clauses(f, new, u);
                }
            }
            self.stop[b.ix()] = at;
        }
        self.places(f, g, call, had);
        for &b in &g.layout {
            let mut v = g.first(b);
            while v.is_some() && g.op(v) == Op::Phi {
                let stop = &self.stop;
                copy::map_phi_blocks(f, self.map[v.ix()], |b| stop[b.ix()]);
                v = g.next(v);
            }
        }

        if let Some(u) = unwind {
            self.unwind_edges(f, u, tail, &throws, &resumed);
        }
        // What the call gave now comes from the returns.
        let ty = i.ty;
        let result = match &rets[..] {
            _ if ty.is_void() => Val::NONE,
            [] => f.poison(ty),
            [(v, _)] => *v,
            [(v, _), rest @ ..] if rest.iter().all(|r| r.0 == *v) => *v,
            _ => {
                let phi = f.phi(ty, &rets);
                f.insert_before(call, phi)
            }
        };
        if result.is_some() {
            self.fwd.set(call, result);
        }
        if site.invoke {
            let normal = f.invoke_targets(call)[0];
            f.insert_before(call, Inst::br(normal));
        }
        f.remove(call);
        if rets.is_empty() {
            self.kill(f, tail);
        }
    }

    fn new_block_from_split(&mut self, b: Block, freq: f32) -> Block {
        self.follow.push(Block::NONE);
        self.freq.push(freq);
        if b.ix() >= self.dead.words.len() * 64 {
            self.dead.words.push(0);
        }
        Block(self.freq.len() as u32 - 1)
    }

    /// A block nothing leads to any more. Blocks after it may be unreachable too: the next cleanup sees to it.
    fn kill(&mut self, f: &mut Func, b: Block) {
        self.dead.add(b.ix());
        let mut succs: Vec<Block> = Vec::new();
        f.each_succ(f.term(b), |s| succs.push(s));
        for s in succs {
            f.remove_phi_pred(s, b, true);
        }
    }

    /// An operand of `g` in `f`, constant or not.
    fn operand(&mut self, f: &mut Func, g: &Func, v: Val) -> Val {
        if self.map[v.ix()].is_none() {
            return copy::constant(f, g, &mut self.map, v);
        }
        self.map[v.ix()]
    }

    /// One block and a return: no need to cut anything.
    fn straight(&mut self, f: &mut Func, g: &Func, site: &Site, scopes: &Scopes) {
        for v in g.block_insts(g.entry()) {
            let i = *g.inst(v);
            if i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC) {
                continue;
            }
            if i.op == Op::Ret {
                if i.va().is_some() {
                    let r = self.operand(f, g, i.va());
                    self.fwd.set(site.call, r);
                }
                break;
            }
            let new = f.detached(Inst::NOP);
            self.map[v.ix()] = new;
            if self.copy(f, g, v, new, site, scopes) {
                f.place_before(site.call, new);
                if i.op == Op::Call {
                    self.calls.push((new, g.op(g.callee(v)) == Op::SymAddr));
                }
            }
        }
    }

    /// Copies one instruction, with what depends on the place it goes to. False if it is not worth placing.
    fn copy(&mut self, f: &mut Func, g: &Func, v: Val, new: Val, site: &Site, scopes: &Scopes) -> bool {
        copy::inst(f, g, &mut self.map, v, new);
        match f.op(new) {
            Op::Load | Op::Store => {
                let c = self.alias(f, g, v, scopes);
                f.inst_mut(new).c = c;
            }
            Op::Call | Op::Invoke | Op::Asm => {
                let i = f.inst_mut(new);
                // It may now see slots of the caller.
                if !site.tail && i.flags.has(Fl::TAIL) && !i.flags.has(Fl::MUSTTAIL) {
                    i.flags = i.flags.without(Fl::TAIL);
                }
                if site.nounwind && i.op == Op::Call {
                    i.sub |= FnAttr::NOUNWIND.0 as u16;
                }
            }
            Op::Intrin if f.inst(new).sub == Intrinsic::NoAliasScope as u16 => {
                let mask = f.as_iconst(f.args(new)[0]).unwrap_or(0);
                let mask = scopes.shift(mask);
                if mask == 0 {
                    return false;
                }
                let m = f.iconst(Ty::I64, mask);
                let a = f.inst(new).a as usize;
                f.extra[a] = m.0;
            }
            _ => {}
        }
        true
    }

    fn alias(&mut self, f: &mut Func, g: &Func, v: Val, scopes: &Scopes) -> u32 {
        let c = g.inst(v).c;
        let mut a = if c == 0 { Alias::default() } else { g.alias[c as usize - 1] };
        (a.scopes, a.noalias) = (scopes.shift(a.scopes), scopes.shift(a.noalias));
        if let Ok(k) = scopes.origins.binary_search_by_key(&v, |o| o.0) {
            let o = scopes.origins[k].1;
            let known = o & UNKNOWN == 0;
            let only_these = o != 0 && o & !scopes.params == 0;
            let mut left = scopes.params;
            let mut bit = 1 << scopes.first;
            while left != 0 {
                let p = left.isolate_lowest_one();
                left ^= p;
                if o & p == 0 {
                    if known || scopes.captured & p == 0 {
                        a.noalias |= bit;
                    }
                } else if only_these {
                    a.scopes |= bit;
                }
                bit <<= 1;
            }
        }
        if a == Alias::default() {
            return 0;
        }
        if !self.alias_ready {
            self.alias_ready = true;
            self.alias.clear();
            for (n, &a) in f.alias.iter().enumerate() {
                self.alias.entry(a).or_insert(n as u32 + 1);
            }
        }
        *self.alias.entry(a).or_insert_with(|| {
            f.alias.push(a);
            f.alias.len() as u32
        })
    }

    /// Reserves scopes for those of the callee and for its noalias parameters.
    fn scopes<'a>(&mut self, ctx: &Ctx, f: &mut Func, call: Val, g: &Func, s: &'a Summary, freq: f32) -> Scopes<'a> {
        let mut r = Scopes { origins: &s.origins, params: 0, captured: s.captured, first: 0, own: None };
        // The runtime of a language can use them all before the loop that matters comes in.
        if f.nscopes >= self.tidy_at && f.nscopes as usize + g.nscopes as usize + ctx.get_sig(g.sig).params.len() > 64 {
            if f.tidy_scopes() {
                self.alias_ready = false;
            }
            self.tidy_at = f.nscopes + 8;
        }
        if g.nscopes > 0 && f.nscopes + g.nscopes <= 64 {
            r.own = Some(f.nscopes);
            f.nscopes += g.nscopes;
        }
        if s.origins.is_empty() || freq < 0.05 {
            return r;
        }
        let sig = ctx.get_sig(g.sig);
        let (mut based, mut others) = (0, 0u64);
        for (k, p) in sig.param_attrs.iter().enumerate().take(TRACKED as usize) {
            if !p.attrs.has(ParamAttr::NOALIAS) || p.attrs.has(ParamAttr::BYVAL) || !sig.params.get(k).is_some_and(|t| t.is_ptr()) {
                continue;
            }
            // Only worth a scope if some accesses go through it and some do not.
            let bit = 1u64 << k;
            if s.origins.iter().any(|o| o.1 & !bit == 0 && o.1 != 0) {
                based |= bit;
            }
            if s.origins.iter().any(|o| o.1 & bit == 0 && (o.1 & UNKNOWN == 0 || s.captured & bit == 0)) {
                others |= bit;
            }
        }
        let params = based & others;
        let n = params.count_ones() as u8;
        if n == 0 || f.nscopes + n > 64 {
            return r;
        }
        (r.params, r.first) = (params, f.nscopes);
        f.nscopes += n;
        // They only hold during this run of the body.
        for k in 0..n {
            let m = f.iconst(Ty::I64, 1 << (r.first + k));
            let a = f.add_extra_vals(&[m]);
            f.insert_before(call, Inst { sub: Intrinsic::NoAliasScope as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) });
        }
        r
    }

    /// The callee owns a copy of what byval parameters point to.
    fn byval(&mut self, ctx: &Ctx, f: &mut Func, call: Val, g: &Func) {
        let sig = ctx.get_sig(g.sig);
        let at_call = ctx.get_sig(SigId(f.inst(call).c));
        for k in 0..sig.param_attrs.len().max(at_call.param_attrs.len()).min(self.args.len()) {
            let (p, q) = (sig.attr(k), at_call.attr(k));
            if !p.attrs.has(ParamAttr::BYVAL) && !q.attrs.has(ParamAttr::BYVAL) {
                continue;
            }
            let (size, align) = (p.size.max(q.size), p.align.max(q.align).max(3));
            let at = f.first(f.entry());
            let slot = f.insert_before(at, Inst { sub: align as u16, ..Inst::new(Op::Alloca, Ty::PTR, size, 0, Ty::I8.0) });
            lifetime(f, call, slot, Intrinsic::LifetimeStart);
            let n = f.iconst(Ty::I64, size as u64);
            let from = q.align.max(p.align) as u16;
            f.insert_before(call, Inst { sub: align as u16 | from << 8, ..Inst::new(Op::MemCpy, Ty::VOID, slot.0, self.args[k].0, n.0) });
            self.args[k] = slot;
        }
    }

    fn merge_attrs(&self, f: &mut Func, g: &Func) {
        // (The strongest protection of the stack wins: the arrays of `g` are in the frame of `f` now.)
        let from = FnAttr::NOREDZONE | FnAttr::PROBESTACK | FnAttr::UWTABLE | FnAttr::SSP | FnAttr::SSPSTRONG | FnAttr::SSPREQ;
        f.attrs |= FnAttr(g.attrs.0 & from.0);
        if !g.attrs.has(FnAttr::MUSTPROGRESS) {
            f.attrs = f.attrs.without(FnAttr::MUSTPROGRESS);
        }
        if f.personality.is_none() {
            f.personality = g.personality;
        }
    }

    /// The landing pad `u` was entered from the call at `tail`: it now is from each call in the body that may throw, and what
    /// follows it from each exception the body lets go.
    fn unwind_edges(&mut self, f: &mut Func, u: Block, tail: Block, throws: &[Block], resumed: &[(Val, Block)]) {
        if !resumed.is_empty() {
            let after = self.after_pad(f, u);
            // The phis of `after` stand for the values of `u`, in the same order, then for the exception.
            let mut from = f.first(u);
            let mut to = f.first(after);
            while to.is_some() && f.op(to) == Op::Phi && from.is_some() {
                let same = if f.op(from) == Op::Phi { f.phi_from(from, tail) } else { None };
                let is_pad = f.op(from) == Op::LandingPad;
                let mut pairs: Vec<(Val, Block)> = f.phi_pairs(to).collect();
                for &(exception, at) in resumed {
                    pairs.push((if is_pad { exception } else { same.expect("the call was a predecessor") }, at));
                }
                let new = f.phi(f.ty(to), &pairs);
                *f.inst_mut(to) = new;
                (from, to) = (f.next(from), f.next(to));
            }
            for &(_, at) in resumed {
                f.push(at, Inst::br(after));
            }
        }
        let mut v = f.first(u);
        while v.is_some() && f.op(v) == Op::Phi {
            let pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
            let from_call = pairs.iter().find(|p| p.1 == tail).expect("the call was a predecessor").0;
            let mut new: Vec<(Val, Block)> = pairs.into_iter().filter(|p| p.1 != tail).collect();
            new.extend(throws.iter().map(|&b| (from_call, b)));
            let new = f.phi(f.ty(v), &new);
            *f.inst_mut(v) = new;
            v = f.next(v);
        }
    }

    /// The block after the landing pad of `u`, whose phis have one entry for each phi of `u` and one for the exception. The
    /// values keep their names there: it is `u` that gets new ones.
    fn after_pad(&mut self, f: &mut Func, u: Block) -> Block {
        if let Some(r) = self.resumes.iter().find(|r| r.0 == u) {
            return r.1;
        }
        let mut heads: Vec<Val> = Vec::new();
        let mut v = f.first(u);
        loop {
            heads.push(v);
            if f.op(v) == Op::LandingPad {
                break;
            }
            v = f.next(v);
        }
        let after = f.split_block(f.next(v));
        let made = self.new_block_from_split(after, self.freq[u.ix()]);
        debug_assert_eq!(made, after);
        if !f.counts.is_empty() {
            f.set_count(after, f.counts[u.ix()]);
        }
        self.lay(u, after);
        let mut succs: Vec<Block> = Vec::new();
        f.each_succ(f.term(after), |s| succs.push(s));
        succs.sort_unstable();
        succs.dedup();
        for s in succs {
            f.rename_phi_pred(s, u, after);
        }
        let first = f.first(after);
        for old in heads {
            let i = *f.inst(old);
            f.unlink(old);
            let new = f.push(u, i);
            let phi = f.phi(i.ty, &[(new, u)]);
            *f.inst_mut(old) = phi;
            f.place_before(first, old);
        }
        f.push(u, Inst::br(after));
        self.resumes.push((u, after));
        after
    }
}

/// Takes away the blocks nothing leads to, and what phis say of them.
pub(crate) fn prune(f: &mut Func) {
    let mut seen = BitSet::new(f.blocks.len());
    let mut work = vec![f.entry()];
    seen.add(f.entry().ix());
    while let Some(b) = work.pop() {
        f.each_succ(f.term(b), |s| {
            if seen.add(s.ix()) {
                work.push(s);
            }
        });
    }
    let gone: Vec<Block> = f.layout.iter().copied().filter(|b| !seen.has(b.ix())).collect();
    if gone.is_empty() {
        return;
    }
    let mut succs: Vec<Block> = Vec::new();
    for b in gone {
        succs.clear();
        f.each_succ(f.term(b), |s| succs.push(s));
        for &s in succs.iter().filter(|s| seen.has(s.ix())) {
            f.remove_phi_pred(s, b, true);
        }
    }
    f.layout.retain(|b| seen.has(b.ix()));
}

struct Scopes<'a> {
    origins: &'a [(Val, u64)],
    /// Parameters that got a scope, from `first` on.
    params: u64,
    captured: u64,
    first: u8,
    /// Where the scopes of the callee start now.
    own: Option<u8>,
}

impl Scopes<'_> {
    fn shift(&self, mask: u64) -> u64 {
        self.own.map_or(0, |by| mask.checked_shl(by as u32).unwrap_or(0))
    }
}

fn throws_nothing(ctx: &Ctx, f: &Func, call: Val) -> bool {
    f.inst(call).call_attrs().has(FnAttr::NOUNWIND)
        || f.callee_sym(call)
            .and_then(|s| crate::calls::func_kind(ctx, s))
            .is_some_and(|(_, _, a)| a.has(FnAttr::NOUNWIND))
}

fn marker(f: &mut Func, slot: Val, what: Intrinsic) -> Inst {
    let a = f.add_extra_vals(&[slot]);
    Inst { sub: what as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) }
}
fn lifetime(f: &mut Func, at: Val, slot: Val, what: Intrinsic) {
    let i = marker(f, slot, what);
    f.insert_before(at, i);
}
fn stack_restore(f: &mut Func, at: Val, sp: Val) {
    lifetime(f, at, sp, Intrinsic::StackRestore);
}

/// Slots whose lifetime the body tells itself.
fn marked_slots(g: &Func) -> Vec<Val> {
    let mut out = Vec::new();
    if !g.block_insts(g.entry()).any(|v| g.op(v) == Op::Alloca) {
        return out;
    }
    for &b in &g.layout {
        for v in g.block_insts(b) {
            let i = g.inst(v);
            if i.op == Op::Intrin && i.sub == Intrinsic::LifetimeStart as u16 {
                out.push(g.args(v)[0]);
            }
        }
    }
    out
}

/// A call at the end of its block becomes an invoke.
fn to_invoke(f: &mut Func, call: Val, normal: Block, unwind: Block) {
    let i = *f.inst(call);
    let run: Vec<u32> = f.extra[i.a as usize..(i.a + i.b + 1) as usize].to_vec();
    let a = f.add_extra(&run);
    f.add_extra(&[normal.0, unwind.0]);
    let flags = i.flags.without(Fl::TAIL | Fl::NOTAIL);
    *f.inst_mut(call) = Inst { op: Op::Invoke, a, flags, ..i };
}

/// An exception that a landing pad of the body does not want goes on to `u`: its clauses come after.
fn add_clauses(f: &mut Func, pad: Val, u: Block) {
    let mut outer = f.first(u);
    while f.op(outer) != Op::LandingPad {
        outer = f.next(outer);
    }
    let (p, o) = (*f.inst(pad), *f.inst(outer));
    let mut run: Vec<u32> = f.extra[p.a as usize..(p.a + 2 * p.b) as usize].to_vec();
    run.extend_from_slice(&f.extra[o.a as usize..(o.a + 2 * o.b) as usize]);
    let a = f.add_extra(&run);
    let i = f.inst_mut(pad);
    (i.a, i.b) = (a, p.b + o.b);
    i.flags |= o.flags;
}
