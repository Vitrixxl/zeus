//! Finds out what functions do and what they do with their arguments, callees first, and writes it on them and on their calls.
use crate::calls::{self, CallGraph, func_kind, trim};
use crate::par::{self, Slots};
use crate::summary::{FRESH, GLOBAL, Origins, PARAMS, STACK, TRACKED, UNKNOWN};
use crate::Options;
use zeus_ir::*;

/// What was found of one function.
#[derive(Default, Clone, PartialEq, Debug)]
struct Facts {
    attrs: FnAttr,
    params: Vec<Param>,
    ret: Param,
}

/// Memory touched: by a function, through its arguments and elsewhere.
#[derive(Default, Copy, Clone)]
struct Effects {
    /// Origins read and written.
    read: u64,
    write: u64,
}

/// The definition we see is the one that runs, as it is.
pub(crate) fn exact(s: &Symbol) -> bool {
    matches!(s.linkage, Linkage::External | Linkage::Internal | Linkage::Private) && !s.is_decl()
}

/// Can something be read from the body? A naked function returns, or not, in its assembly.
fn readable(ctx: &Ctx, f: &Func) -> bool {
    exact(ctx.sym(f.sym)) && !f.attrs.any(FnAttr::NAKED | FnAttr::OPTNONE)
}

/// Infers attributes for every function. True if something new was found.
pub fn infer(m: &mut Module, opts: &Options) -> bool {
    calls::refresh(m, opts.threads);
    let cg = CallGraph::new(m, opts.threads);
    infer_with(m, opts, &cg)
}

/// Calls must already have what the declarations say ([`calls::refresh`]). The graph stays right: only attributes change.
pub(crate) fn infer_with(m: &mut Module, opts: &Options, cg: &CallGraph) -> bool {
    let n = m.funcs.len();
    let (order, scc) = cg.bottom_up_order();
    // One task for each component.
    let mut groups: Vec<(usize, usize)> = Vec::new();
    for (i, &f) in order.iter().enumerate() {
        if scc[f as usize] as usize == groups.len() {
            groups.push((i, i));
        }
        groups.last_mut().unwrap().1 = i + 1;
    }
    let mut waits = vec![0u32; groups.len()];
    let mut after: Vec<Vec<u32>> = vec![Vec::new(); groups.len()];
    for (f, sites) in cg.sites.iter().enumerate() {
        for s in sites {
            let (a, b) = (scc[s.callee as usize], scc[f]);
            if a != b && after[a as usize].last() != Some(&b) {
                after[a as usize].push(b);
                waits[b as usize] += 1;
            }
        }
    }
    let weight: Vec<u32> =
        groups.iter().map(|g| order[g.0..g.1].iter().map(|&f| m.funcs[f as usize].insts.len() as u32 / 4).sum()).collect();
    // Place of each function in its component.
    let mut place = vec![0u32; n];
    for g in &groups {
        order[g.0..g.1].iter().enumerate().for_each(|(k, &f)| place[f as usize] = k as u32);
    }
    let mut facts: Vec<Facts> = vec![Facts::default(); n];
    let slots = Slots::new(&mut facts);
    let (ctx, funcs) = (&m.ctx, &m.funcs);
    par::graph(&waits, |i| &after[i as usize], &weight, opts.threads, |g, w: &mut Work| {
        let (a, b) = groups[g as usize];
        // SAFETY: this task writes the facts of its own functions; those it reads are of tasks it waited for.
        w.component(ctx, funcs, cg, &Members { list: &order[a..b], place: &place, scc: &scc }, &slots);
    });

    let mut any = false;
    for (f, new) in m.funcs.iter_mut().zip(facts) {
        if !readable(&m.ctx, f) {
            continue;
        }
        let attrs = f.attrs | new.attrs;
        let sig = m.ctx.get_sig(f.sig);
        let mut s = sig.clone();
        let mut p = s.param_attrs.to_vec();
        p.resize(p.len().max(new.params.len()), Param::default());
        for (p, q) in p.iter_mut().zip(&new.params) {
            add(p, q);
        }
        add(&mut s.ret_attr, &new.ret);
        s.param_attrs = trim(p);
        if s != *sig || attrs != f.attrs {
            any = true;
            f.attrs = attrs;
            f.sig = m.ctx.sig(s);
            m.ctx.syms[f.sym.0 as usize].kind = match m.ctx.syms[f.sym.0 as usize].kind {
                SymKind::Func { body, .. } => SymKind::Func { sig: f.sig, body, attrs },
                k => k,
            };
        }
    }
    if any {
        calls::refresh(m, opts.threads);
    }
    any
}

fn add(p: &mut Param, q: &Param) {
    p.attrs |= q.attrs;
    // One replaces the others.
    if p.attrs.has(ParamAttr::READNONE) || p.attrs.has(ParamAttr::READONLY | ParamAttr::WRITEONLY) {
        p.attrs = p.attrs.without(ParamAttr::READONLY | ParamAttr::WRITEONLY).with(ParamAttr::READNONE);
    }
    if !p.attrs.has(ParamAttr::BYVAL) {
        p.size = p.size.max(q.size);
        p.align = p.align.max(q.align);
    }
}

/// A component of the call graph.
struct Members<'a> {
    list: &'a [u32],
    place: &'a [u32],
    scc: &'a [u32],
}

#[derive(Default)]
struct Work {
    origins: Origins,
    cfg: Cfg,
    /// Blocks that can run, in reverse postorder: a call that never returns ends its path.
    rpo: Vec<Block>,
    /// The calls of these blocks, up to the one that ends the path, with all that is known of the callee.
    calls: Vec<(Block, Val, FnAttr)>,
    guess: Vec<Facts>,
}

impl Work {
    fn component(&mut self, ctx: &Ctx, funcs: &[Func], cg: &CallGraph, m: &Members, done: &Slots<Facts>) {
        let members = m.list;
        // Inside a cycle, suppose the best of each other, then check until nothing changes.
        let best = |f: &Func| {
            let sig = ctx.get_sig(f.sig);
            let all = ParamAttr::NOCAPTURE | ParamAttr::READNONE | ParamAttr::NOFREE;
            let params = sig.params.iter().map(|t| Param { attrs: if t.is_ptr() { all } else { ParamAttr::NONE }, ..Default::default() });
            Facts { attrs: FnAttr::NOUNWIND | FnAttr::READNONE | FnAttr::ARGMEMONLY, params: params.collect(), ret: Param::default() }
        };
        self.guess.clear();
        if members.len() > 1 || self_calls(funcs, members[0]) {
            for &f in members {
                let known = readable(ctx, &funcs[f as usize]);
                self.guess.push(if known { best(&funcs[f as usize]) } else { Facts::default() });
            }
            // Who must be looked at again when the facts of a member change.
            let inside = |f: u32| m.scc[f as usize] == m.scc[members[0] as usize];
            let mut callers: Vec<Vec<u32>> = vec![Vec::new(); members.len()];
            for (k, &f) in members.iter().enumerate() {
                for s in cg.sites[f as usize].iter().filter(|s| inside(s.callee)) {
                    let l = &mut callers[m.place[s.callee as usize] as usize];
                    if l.last() != Some(&(k as u32)) {
                        l.push(k as u32);
                    }
                }
            }
            let mut look: Vec<bool> = members.iter().map(|&f| readable(ctx, &funcs[f as usize])).collect();
            let mut times = vec![0u8; members.len()];
            loop {
                let mut changed = false;
                for (k, &f) in members.iter().enumerate() {
                    if !std::mem::replace(&mut look[k], false) {
                        continue;
                    }
                    times[k] += 1;
                    // Facts only get weaker; give up on those that take their time.
                    let new = if times[k] <= 6 { self.function(ctx, funcs, f, m, done) } else { Facts::default() };
                    if new != self.guess[k] {
                        self.guess[k] = new;
                        changed = true;
                        for &c in &callers[k] {
                            look[c as usize] = times[c as usize] <= 6 && readable(ctx, &funcs[members[c as usize] as usize]);
                        }
                    }
                }
                if !changed {
                    break;
                }
            }
            for (k, &f) in members.iter().enumerate() {
                unsafe { *done.get_mut(f as usize) = std::mem::take(&mut self.guess[k]) };
            }
            return;
        }
        let f = members[0];
        if readable(ctx, &funcs[f as usize]) {
            let new = self.function(ctx, funcs, f, m, done);
            unsafe { *done.get_mut(f as usize) = new };
        }
    }

    fn function(&mut self, ctx: &Ctx, funcs: &[Func], me: u32, m: &Members, done: &Slots<Facts>) -> Facts {
        let f = &funcs[me as usize];
        let sig = ctx.get_sig(f.sig);
        self.cfg.compute(f);
        let cycle = !self.guess.is_empty();
        let guess = &self.guess;
        // Facts of a callee, if it has some.
        let of = |v: Val| -> Option<&Facts> {
            let (_, body, _) = func_kind(ctx, f.callee_sym(v)?)?;
            let k = body?;
            if cycle && m.scc[k as usize] == m.scc[me as usize] {
                return guess.get(m.place[k as usize] as usize);
            }
            // SAFETY: a task we waited for wrote them.
            Some(unsafe { done.get(k as usize) })
        };
        self.calls.clear();
        for &b in &self.cfg.rpo {
            for v in f.block_insts(b) {
                if matches!(f.op(v), Op::Call | Op::Invoke) {
                    let sym = f.callee_sym(v).and_then(|s| func_kind(ctx, s)).map_or(FnAttr::NONE, |k| k.2);
                    let a = f.inst(v).call_attrs() | sym | of(v).map_or(FnAttr::NONE, |k| k.attrs);
                    self.calls.push((b, v, a));
                    if a.has(FnAttr::NORETURN) {
                        break;
                    }
                }
            }
        }
        reach(f, &self.cfg, &mut self.calls, &mut self.rpo);
        let effect = self.calls.iter().any(|c| !c.2.any(FnAttr::READNONE | FnAttr::READONLY));
        let mut next = 0;
        let mut last: (Val, Option<&Facts>) = (Val::NONE, None);
        let mut param = |v: Val, k: usize| {
            if last.0 != v {
                last = (v, of(v));
            }
            let own = ctx.get_sig(SigId(f.inst(v).c)).attr(k).attrs;
            own | last.1.and_then(|x| x.params.get(k)).map_or(ParamAttr::NONE, |p| p.attrs)
        };
        self.origins.run_with(ctx, f, &self.rpo, &mut param);
        let o = &self.origins;

        let mut e = Effects::default();
        // The copy of a byval argument belongs to the callee, but making it reads the caller's memory.
        for k in 0..sig.param_attrs.len() {
            if sig.attr(k).attrs.has(ParamAttr::BYVAL) {
                e.read |= if k < TRACKED as usize { 1 << k } else { UNKNOWN };
            }
        }
        let mut freed = 0u64;
        let (mut nounwind, mut willreturn, mut norecurse, mut returns) = (true, !cycle, !cycle, false);
        let mut result: Option<Val> = None;
        let mut same_result = true;
        for &b in &self.rpo {
            let mut over = false;
            for v in f.block_insts(b) {
                if over {
                    break;
                }
                let i = f.inst(v);
                let at = |x: Val| o.of[x.ix()] | if o.of[x.ix()] == 0 { UNKNOWN } else { 0 };
                match i.op {
                    Op::Load => {
                        if i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Monotonic {
                            (e.read, e.write) = (e.read | UNKNOWN | at(i.va()), e.write | UNKNOWN);
                        } else if !constant_memory(ctx, f, i.va()) && !i.flags.has(Fl::INVARIANT) {
                            e.read |= at(i.va());
                        } else {
                            // Still a use of the parameter, if it comes from one.
                            e.read |= at(i.va()) & PARAMS;
                        }
                    }
                    Op::Store => {
                        e.write |= at(i.vb());
                        if i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Monotonic {
                            (e.read, e.write) = (e.read | UNKNOWN, e.write | UNKNOWN);
                            willreturn &= !i.flags.has(Fl::VOLATILE);
                        }
                    }
                    Op::Fence => (e.read, e.write) = (e.read | UNKNOWN, e.write | UNKNOWN),
                    Op::CmpXchg | Op::AtomicRmw => {
                        let o = at(i.va()) | if i.mem().order > Order::Monotonic || i.flags.has(Fl::VOLATILE) { UNKNOWN } else { 0 };
                        (e.read, e.write) = (e.read | o, e.write | o);
                    }
                    Op::MemCpy | Op::MemMove => {
                        e.write |= at(i.va());
                        if !constant_memory(ctx, f, i.vb()) {
                            e.read |= at(i.vb());
                        }
                        if i.flags.has(Fl::VOLATILE) {
                            (e.read, e.write) = (e.read | UNKNOWN, e.write | UNKNOWN);
                        }
                    }
                    Op::MemSet => {
                        e.write |= at(i.va()) | if i.flags.has(Fl::VOLATILE) { UNKNOWN } else { 0 };
                    }
                    Op::VaArg => (e.read, e.write) = (e.read | at(i.va()), e.write | at(i.va())),
                    Op::Resume => nounwind = false,
                    Op::Ret => {
                        returns = true;
                        same_result &= result.is_none_or(|r| r == i.va());
                        result = Some(i.va());
                    }
                    Op::IndirectBr => willreturn = false,
                    Op::Asm => {
                        let a = &f.asms[i.c as usize];
                        nounwind &= !a.can_unwind;
                        willreturn &= !a.side_effect;
                        if !i.call_attrs().has(FnAttr::READNONE) {
                            if !i.call_attrs().has(FnAttr::READONLY) {
                                e.write = !0;
                            }
                            e.read = !0;
                        }
                    }
                    Op::Intrin => {
                        use Intrinsic::*;
                        let args = f.args(v);
                        match Intrinsic::from(i.sub) {
                            LifetimeStart | LifetimeEnd | Assume | NoAliasScope | StackSave | StackRestore => {}
                            Prefetch => e.read |= at(args[0]) & PARAMS,
                            MaskedLoad => e.read |= at(args[0]),
                            MaskedStore => e.write |= at(args[1]),
                            VaStart => e.write |= at(args[0]),
                            VaEnd => (e.read, e.write) = (e.read | at(args[0]), e.write | at(args[0])),
                            VaCopy => (e.read, e.write) = (e.read | at(args[1]), e.write | at(args[0])),
                            MaskedGather => e.read |= !0,
                            Trap | UbsanTrap | LongJmp => {
                                (e.read, e.write) = (e.read | UNKNOWN, e.write | UNKNOWN);
                                willreturn = false;
                            }
                            // Reading the clock twice gives two answers.
                            x if x.effect() == Effect::Effect => (e.read, e.write) = (e.read | UNKNOWN, e.write | UNKNOWN),
                            _ => {}
                        }
                    }
                    Op::Call | Op::Invoke => {
                        let known = of(v);
                        let a = self.calls[next].2;
                        next += 1;
                        // The exception of an invoke still goes on.
                        over = a.has(FnAttr::NORETURN) && i.op == Op::Call;
                        nounwind &= i.op == Op::Invoke || a.has(FnAttr::NOUNWIND);
                        willreturn &= a.has(FnAttr::WILLRETURN);
                        norecurse &= a.has(FnAttr::NORECURSE);
                        if a.has(FnAttr::READNONE) {
                            continue;
                        }
                        let call = ctx.get_sig(SigId(i.c));
                        for (k, &x) in f.args(v).iter().enumerate() {
                            let p = o.of[x.ix()];
                            let q = call.attr(k).attrs | known.and_then(|n| n.params.get(k)).map_or(ParamAttr::NONE, |p| p.attrs);
                            if p == 0 || q.has(ParamAttr::READNONE) && !q.has(ParamAttr::BYVAL) {
                                continue;
                            }
                            let keeps = ParamAttr::NOFREE | ParamAttr::READONLY | ParamAttr::BYVAL;
                            if !q.any(keeps) && !a.has(FnAttr::READONLY) {
                                freed |= p;
                            }
                            if q.has(ParamAttr::BYVAL) || !q.has(ParamAttr::WRITEONLY) && !a.has(FnAttr::WRITEONLY) {
                                e.read |= p;
                            }
                            if !q.any(ParamAttr::READONLY | ParamAttr::BYVAL) && !a.has(FnAttr::READONLY) {
                                e.write |= p;
                            }
                        }
                        if !a.has(FnAttr::ARGMEMONLY) {
                            if !a.has(FnAttr::WRITEONLY) {
                                e.read |= UNKNOWN;
                            }
                            if !a.has(FnAttr::READONLY) {
                                e.write |= UNKNOWN;
                            }
                        }
                    }
                    _ => {}
                }
            }
        }
        // Once somewhere in memory, a pointer may be used by anyone who reads or writes there.
        let anywhere = |e: u64| if e & (UNKNOWN | GLOBAL) != 0 { e | o.captured } else { e };
        (e.read, e.write) = (anywhere(e.read), anywhere(e.write));

        let mut new = Facts::default();
        let mut set = |a: FnAttr, yes: bool| if yes { new.attrs |= a };
        // Its own slots and what it allocates are nobody's business.
        let seen = !(STACK | FRESH);
        let (r, w) = (e.read & seen, e.write & seen);
        set(FnAttr::READNONE, r | w == 0);
        set(FnAttr::READONLY, w == 0 && r != 0);
        set(FnAttr::WRITEONLY, r == 0 && w != 0);
        set(FnAttr::ARGMEMONLY, (r | w) & !PARAMS == 0 && r | w != 0);
        // Allocating is an effect of its own: two calls give two results.
        if new.attrs.has(FnAttr::READNONE) && effect {
            new.attrs = new.attrs.without(FnAttr::READNONE).with(FnAttr::ARGMEMONLY);
        } else if new.attrs.has(FnAttr::READONLY) && effect {
            new.attrs = new.attrs.without(FnAttr::READONLY);
        }
        let mut set = |a: FnAttr, yes: bool| if yes { new.attrs |= a };
        set(FnAttr::NOUNWIND, nounwind);
        set(FnAttr::NORETURN, !returns);
        set(FnAttr::NORECURSE, norecurse);
        set(FnAttr::COLD, all_cold(f, &self.cfg, &self.rpo, &self.calls));
        if willreturn {
            let loops = Loops::new(&self.cfg, &Dom::new(&self.cfg));
            let ends = |l: usize| constant_trips(f, &loops, l as u32).is_some_and(|t| t.0 < 4096);
            let progress = f.attrs.has(FnAttr::MUSTPROGRESS) && w == 0;
            set(FnAttr::WILLRETURN, returns && (progress || !loops.irreducible && (0..loops.loops.len()).all(ends)));
        }

        new.params = self.entry_facts(ctx, f, sig, &of);
        if effect {
            // The memory may be freed before the end: it is not safe to read at any time.
            new.params.iter_mut().for_each(|p| p.size = 0);
        }
        for (k, t) in sig.params.iter().enumerate().take(TRACKED as usize) {
            if !t.is_ptr() || sig.attr(k).attrs.has(ParamAttr::BYVAL) {
                continue;
            }
            let bit = 1u64 << k;
            let p = &mut new.params[k].attrs;
            if (o.captured | o.returned) & bit == 0 {
                *p |= ParamAttr::NOCAPTURE;
            }
            if (o.captured | freed) & bit == 0 {
                *p |= ParamAttr::NOFREE;
            }
            match (e.read & bit != 0, e.write & bit != 0) {
                (false, false) => *p |= ParamAttr::READNONE,
                (true, false) => *p |= ParamAttr::READONLY,
                (false, true) => *p |= ParamAttr::WRITEONLY,
                _ => {}
            }
            // What comes back in the result may be written by the caller: that is not this function's doing.
        }
        if let (Some(r), true) = (result, same_result)
            && r.is_some()
            && f.op(r) == Op::Param
            && f.ty(r) == sig.ret
        {
            new.params[f.inst(r).a as usize].attrs |= ParamAttr::RETURNED;
        }
        if sig.ret.is_ptr() && returns {
            let fresh = o.returned & !FRESH == 0 && o.returned != 0 && o.captured & FRESH == 0;
            if fresh {
                new.ret.attrs |= ParamAttr::NOALIAS;
            }
            let all = self.rpo.iter().all(|&b| {
                let t = f.inst(f.term(b));
                t.op != Op::Ret || nonnull(ctx, f, sig, t.va(), 6)
            });
            if all {
                new.ret.attrs |= ParamAttr::NONNULL;
            }
        }
        new
    }

    /// What the first instructions, those that always run, prove of the parameters: a null pointer would already be undefined
    /// behaviour.
    fn entry_facts<'a>(&self, ctx: &Ctx, f: &Func, sig: &Sig, of: &impl Fn(Val) -> Option<&'a Facts>) -> Vec<Param> {
        let mut out = vec![Param::default(); sig.params.len()];
        // Bytes read or written through each parameter.
        let mut ranges: Vec<(u32, u32, u32)> = Vec::new();
        let mut b = f.entry();
        let mut steps = 0;
        'walk: loop {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                let mut touch = |p: Val, bytes: u32| {
                    let (mut p, mut off) = (p, 0i64);
                    while f.op(p) == Op::Gep && f.inst(p).vb().is_none() {
                        off += f.inst(p).disp() as i64;
                        p = f.inst(p).va();
                    }
                    if f.op(p) == Op::Param && (0..1 << 20).contains(&off) && bytes != 0 {
                        ranges.push((f.inst(p).a, off as u32, off as u32 + bytes));
                    }
                };
                match i.op {
                    Op::Load => touch(i.va(), i.ty.store_bytes()),
                    Op::Store => touch(i.vb(), f.ty(i.va()).store_bytes()),
                    Op::MemCpy | Op::MemMove => {
                        let n = f.as_iconst(i.vc()).unwrap_or(0).min(1 << 20) as u32;
                        touch(i.va(), n);
                        touch(i.vb(), n);
                    }
                    Op::MemSet => touch(i.va(), f.as_iconst(i.vc()).unwrap_or(0).min(1 << 20) as u32),
                    Op::Call | Op::Invoke => {
                        let known = of(v);
                        let s = ctx.get_sig(SigId(i.c));
                        for (k, &a) in f.args(v).iter().enumerate() {
                            let q = s.attr(k);
                            let more = known.and_then(|n| n.params.get(k)).copied().unwrap_or_default();
                            if f.op(a) == Op::Param && f.ty(a).is_ptr() {
                                let p = &mut out[f.inst(a).a as usize];
                                if q.attrs.has(ParamAttr::NONNULL | ParamAttr::NOUNDEF) || more.attrs.has(ParamAttr::NONNULL) && more.size > 0 {
                                    p.attrs |= ParamAttr::NONNULL;
                                }
                                p.size = p.size.max(more.size);
                            }
                        }
                        let a = i.call_attrs() | known.map_or(FnAttr::NONE, |k| k.attrs);
                        if !a.has(FnAttr::NOUNWIND | FnAttr::WILLRETURN) {
                            break 'walk;
                        }
                    }
                    Op::Asm | Op::Fence => break 'walk,
                    Op::Intrin if !Intrinsic::from(i.sub).is_removable() => {
                        use Intrinsic::*;
                        if !matches!(Intrinsic::from(i.sub), LifetimeStart | LifetimeEnd | Assume | NoAliasScope | Prefetch) {
                            break 'walk;
                        }
                    }
                    _ => {}
                }
            }
            steps += 1;
            match self.cfg.succs(b) {
                &[s] if steps < 8 && s != b => b = s,
                _ => break,
            }
        }
        ranges.sort_unstable();
        for r in ranges {
            let p = &mut out[r.0 as usize];
            p.attrs |= ParamAttr::NONNULL;
            if r.1 <= p.size {
                p.size = p.size.max(r.2);
            }
        }
        out
    }
}

/// Blocks reached from the entry without going past a call that never returns, in reverse postorder. Keeps the calls of those only.
fn reach(f: &Func, cfg: &Cfg, calls: &mut Vec<(Block, Val, FnAttr)>, out: &mut Vec<Block>) {
    out.clear();
    out.extend_from_slice(&cfg.rpo);
    let mut stops: Vec<u32> = calls.iter().filter(|c| c.2.has(FnAttr::NORETURN) && f.op(c.1) == Op::Call).map(|c| cfg.order[c.0.ix()]).collect();
    stops.retain(|&b| !cfg.succs(cfg.rpo[b as usize]).is_empty());
    if stops.is_empty() {
        return;
    }
    let mut live = vec![false; cfg.rpo.len()];
    let mut work = vec![0u32];
    live[0] = true;
    while let Some(i) = work.pop() {
        // In the order of the blocks, as the calls are.
        if stops.binary_search(&i).is_ok() {
            continue;
        }
        for s in cfg.succs(cfg.rpo[i as usize]) {
            let j = cfg.order[s.ix()];
            if !std::mem::replace(&mut live[j as usize], true) {
                work.push(j);
            }
        }
    }
    out.retain(|b| live[cfg.order[b.ix()] as usize]);
    calls.retain(|c| live[cfg.order[c.0.ix()] as usize]);
}

/// Cuts what follows the calls that never return. True if something went away.
pub(crate) fn cut_dead_ends(f: &mut Func) -> bool {
    let mut any = false;
    for n in 0..f.layout.len() {
        let b = f.layout[n];
        let ends = |f: &Func, v: Val| f.op(v) == Op::Call && f.inst(v).call_attrs().has(FnAttr::NORETURN) && !f.inst(v).flags.has(Fl::MUSTTAIL);
        let Some(call) = f.block_insts(b).find(|&v| ends(f, v)) else { continue };
        if f.op(f.next(call)) == Op::Unreachable {
            continue;
        }
        any = true;
        let mut succs: Vec<Block> = Vec::new();
        f.each_succ(f.term(b), |s| succs.push(s));
        succs.into_iter().for_each(|s| f.remove_phi_pred(s, b, true));
        let mut v = f.next(call);
        while v.is_some() {
            let next = f.next(v);
            f.remove(v);
            v = next;
        }
        f.push(b, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
    }
    if any {
        crate::inline::prune(f);
    }
    any
}

fn self_calls(funcs: &[Func], f: u32) -> bool {
    let f = &funcs[f as usize];
    f.layout.iter().any(|&b| f.block_insts(b).any(|v| matches!(f.op(v), Op::Call | Op::Invoke) && f.callee_sym(v) == Some(f.sym)))
}

/// A variable that never changes.
fn constant_memory(ctx: &Ctx, f: &Func, mut p: Val) -> bool {
    while f.op(p) == Op::Gep {
        p = f.inst(p).va();
    }
    f.op(p) == Op::SymAddr && matches!(ctx.sym(Sym(f.inst(p).a)).kind, SymKind::Data { constant: true, .. })
}

/// Does every path from the start go through a call marked cold?
fn all_cold(f: &Func, cfg: &Cfg, rpo: &[Block], calls: &[(Block, Val, FnAttr)]) -> bool {
    if !calls.iter().any(|c| c.2.has(FnAttr::COLD)) {
        return false;
    }
    let mut cold = vec![false; f.blocks.len()];
    let mut over = vec![false; f.blocks.len()];
    for (b, _, a) in calls {
        cold[b.ix()] |= a.has(FnAttr::COLD);
        // Leaving the program is not a sign of coldness by itself.
        over[b.ix()] |= a.has(FnAttr::NORETURN);
    }
    for &b in rpo.iter().rev() {
        let s = if over[b.ix()] { &[] } else { cfg.succs(b) };
        cold[b.ix()] |= !s.is_empty() && s.iter().all(|s| cold[s.ix()]);
    }
    cold[f.entry().ix()]
}

/// Can this pointer be null?
pub(crate) fn nonnull(ctx: &Ctx, f: &Func, sig: &Sig, v: Val, depth: u32) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Alloca => true,
        Op::SymAddr => i.sym_off() == 0 && ctx.sym(Sym(i.a)).linkage != Linkage::ExternWeak,
        Op::IConst => i.imm() != 0,
        Op::Param => sig.attr(i.a as usize).attrs.any(ParamAttr::NONNULL | ParamAttr::BYVAL) || sig.attr(i.a as usize).size > 0,
        Op::Gep if i.flags.has(Fl::INBOUNDS) => depth > 0 && nonnull(ctx, f, sig, i.va(), depth - 1),
        Op::Freeze => depth > 0 && nonnull(ctx, f, sig, i.va(), depth - 1),
        Op::Select => depth > 0 && nonnull(ctx, f, sig, i.vb(), depth - 1) && nonnull(ctx, f, sig, i.vc(), depth - 1),
        Op::Phi => depth > 0 && f.phi_pairs(v).all(|(x, _)| x == v || nonnull(ctx, f, sig, x, depth.min(3) - 1)),
        Op::Call | Op::Invoke => ctx.get_sig(SigId(i.c)).ret_attr.attrs.has(ParamAttr::NONNULL),
        _ => false,
    }
}
