//! Moves work out of loops: computations that never change go before, memory locations live in registers meanwhile, and what is only
//! needed after goes after.
use crate::an::Analyses;
use crate::scev::always_goes_on;
use crate::ssa::{Frontier, Var};
use zeus_ir::{Alias as Tag, Block, Ctx, Fl, FnAttr, Func, Inst, Mem, Op, Order, Ty, Val};
use zeus_opt::alias::{Alias, Loc, Rel, call_attrs};
use zeus_opt::fwd::Fwd;

/// Alias queries allowed per loop.
const BUDGET: u32 = 4000;

#[derive(Default)]
pub struct Licm {
    alias: Alias,
    blocks: Vec<Block>,
    /// Instructions of the loop that read or write memory, and those that write.
    mems: Vec<Val>,
    writes: Vec<Val>,
    /// Uses of a value inside the current loop.
    inside: Vec<u32>,
}

/// What holds for one loop while it is processed.
struct Here<'a> {
    ctx: &'a Ctx,
    an: &'a Analyses,
    l: u32,
    /// Every block that ends an iteration or leaves is dominated by this one: what dominates it runs whenever the loop does.
    sure: Block,
    budget: u32,
}

impl Here<'_> {
    fn inv(&self, f: &Func, v: Val) -> bool {
        !self.an.defined_in(f, v, self.l)
    }
}

impl Licm {
    /// All loops, inner ones first. The control flow does not change.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, an: &Analyses, fwd: &mut Fwd) -> bool {
        let n = an.loops.loops.len() as u32;
        if n == 0 {
            return false;
        }
        self.alias.compute(ctx, f, &an.cfg);
        let mut fr = None;
        let mut changed = false;
        fwd.reset();
        for l in (0..n).rev() {
            let Some(pre) = an.preheader(l) else { continue };
            self.blocks.clear();
            self.blocks.extend_from_slice(&an.loops.loops[l as usize].blocks);
            self.blocks.sort_unstable_by_key(|b| an.cfg.order[b.ix()]);
            let mut sure = Block::NONE;
            for b in an.loops.loops[l as usize].latches.iter().copied().chain(an.exits(l).map(|e| e.0)) {
                sure = common(an, sure, b);
            }
            let mut h = Here { ctx, an, l, sure, budget: BUDGET };
            self.collect(ctx, f, fwd);
            changed |= self.hoist(f, &mut h, pre, fwd);
            changed |= self.promote(f, &mut h, pre, &mut fr, fwd);
            changed |= self.sink(f, &h, fwd);
        }
        fwd.apply(f);
        changed
    }

    fn collect(&mut self, ctx: &Ctx, f: &mut Func, fwd: &mut Fwd) {
        self.mems.clear();
        self.writes.clear();
        let forward = !fwd.is_empty();
        for &b in &self.blocks {
            let mut v = f.first(b);
            while v.is_some() {
                if forward {
                    f.map_operands(v, |o| fwd.get(o));
                }
                let i = f.inst(v);
                let (touches, writes) = match i.op {
                    Op::Load => (true, i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Monotonic),
                    Op::Store | Op::MemCpy | Op::MemMove | Op::MemSet | Op::CmpXchg | Op::AtomicRmw | Op::Fence | Op::VaArg => {
                        (true, true)
                    }
                    Op::Call | Op::Invoke => {
                        let a = call_attrs(ctx, f, v);
                        (!a.has(FnAttr::READNONE), !a.any(FnAttr::READNONE | FnAttr::READONLY))
                    }
                    Op::Asm => (true, !i.call_attrs().any(FnAttr::READNONE | FnAttr::READONLY)),
                    Op::Intrin => {
                        let e = zeus_ir::Intrinsic::from(i.sub).effect();
                        (e != zeus_ir::Effect::Pure, e == zeus_ir::Effect::Effect)
                    }
                    _ => (false, false),
                };
                if touches {
                    self.mems.push(v);
                }
                if writes {
                    self.writes.push(v);
                }
                v = f.next(v);
            }
        }
        // Calls clobber the most: asking them first ends most queries at once.
        self.writes.sort_by_key(|&v| !matches!(f.op(v), Op::Call | Op::Invoke | Op::Asm));
    }

    fn hoist(&mut self, f: &mut Func, h: &mut Here, pre: Block, fwd: &mut Fwd) -> bool {
        let at = f.term(pre);
        let mut known = false;
        let mut stopped = false;
        let mut changed = false;
        let mustprogress = f.attrs.has(FnAttr::MUSTPROGRESS);
        for bi in 0..self.blocks.len() {
            let b = self.blocks[bi];
            // A loop inside may never end.
            stopped |= !mustprogress && bi > 0 && h.an.header(h.an.loops.of[b.ix()]) == b;
            let sure = h.an.dom.dominates(b, h.sure);
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                if known {
                    f.map_operands(v, |o| fwd.get(o));
                }
                let i = *f.inst(v);
                let runs = sure && !stopped;
                if !matches!(i.op, Op::Phi | Op::Alloca | Op::LandingPad) && !i.op.is_term() {
                    let mut inv = true;
                    f.each_operand(v, |o| inv = inv && h.inv(f, o));
                    if inv && self.can_hoist(f, h, v, &i, runs) {
                        f.move_before(at, v);
                        changed = true;
                        if i.op == Op::Load
                            && let Some(o) = self.earlier(f, h, pre, v)
                        {
                            // Not removed: what is known of the addresses may name it.
                            fwd.set(v, o);
                            known = true;
                        }
                        v = next;
                        continue;
                    }
                }
                stopped |= !always_goes_on(h.ctx, f, v);
                v = next;
            }
        }
        if changed {
            self.mems.retain(|&m| !h.inv(f, m));
        }
        if known {
            self.still(f, h, fwd);
        }
        changed
    }
    /// A value read before the loop and in it, at the same place: its phi, which receives the same thing from both sides, does not move either. Left
    /// alone, it would look like a first turn that is not like the others.
    fn still(&mut self, f: &mut Func, h: &Here, fwd: &mut Fwd) {
        let mut v = f.first(h.an.header(h.l));
        while f.op(v) == Op::Phi {
            let next = f.next(v);
            let mut only = Val::NONE;
            let same = f.phi_pairs(v).all(|(x, _)| {
                let x = fwd.get(x);
                let ok = x == v || only.is_none() || x == only;
                if x != v {
                    only = x;
                }
                ok
            });
            if same && only.is_some() {
                fwd.set(v, only);
            }
            v = next;
        }
        for &b in &self.blocks {
            let mut v = f.first(b);
            while v.is_some() {
                f.map_operands(v, |o| fwd.get(o));
                v = f.next(v);
            }
        }
    }
    /// What this load, now at the end of `pre`, reads: was it read or written just before, with no write in between?
    fn earlier(&mut self, f: &Func, h: &mut Here, pre: Block, v: Val) -> Option<Val> {
        let i = *f.inst(v);
        let l = self.alias.loc(f, v);
        let (mut b, mut w) = (pre, f.prev(v));
        for _ in 0..3 {
            for _ in 0..24 {
                if w.is_none() {
                    break;
                }
                let o = f.inst(w);
                match o.op {
                    Op::Load if o.a == i.a && o.ty == i.ty && simple(o) => return Some(w),
                    Op::Store if o.b == i.a && f.ty(o.va()) == i.ty && simple(o) => return Some(o.va()),
                    _ if zeus_opt::memory::writes(h.ctx, f, w) => {
                        if h.budget == 0 {
                            return None;
                        }
                        h.budget -= 1;
                        if self.alias.mod_ref(h.ctx, f, w, &l, true).writes {
                            return None;
                        }
                    }
                    _ => {}
                }
                w = f.prev(w);
            }
            if w.is_some() {
                return None;
            }
            let &[up] = h.an.cfg.preds(b) else { return None };
            b = up;
            w = f.term(b);
        }
        None
    }
    fn can_hoist(&mut self, f: &Func, h: &mut Here, v: Val, i: &Inst, runs: bool) -> bool {
        match i.op {
            Op::Load => {
                if i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Unordered {
                    return false;
                }
                let l = self.alias.loc(f, v);
                (runs || self.dereferenceable(h.ctx, f, &l)) && (i.flags.has(Fl::INVARIANT) || !self.clobbered(f, h, &l))
            }
            Op::Call => {
                let a = call_attrs(h.ctx, f, v);
                // It is about to run in any case. If it never returns, that must not hide what the loop writes before it.
                runs && a.has(FnAttr::NOUNWIND) && (a.has(FnAttr::WILLRETURN) || self.writes.is_empty())
                    && (a.has(FnAttr::READNONE) || a.has(FnAttr::READONLY) && self.writes.is_empty())
                    && !a.any(FnAttr::RETURNS_TWICE | FnAttr::ALLOC)
            }
            op if op.is_div() => runs || f.can_speculate(v),
            Op::Intrin => f.can_speculate(v),
            op => op.is_pure() && !matches!(i.ty, Ty::TOKEN | Ty::METADATA),
        }
    }
    /// Can the bytes be read at any moment without a fault?
    fn dereferenceable(&self, ctx: &Ctx, f: &Func, l: &Loc) -> bool {
        let a = &l.addr;
        if a.idx != u32::MAX || a.base != a.root || a.off < 0 {
            return false;
        }
        let size = self.alias.object_size(ctx, f, a.root).or_else(|| {
            // What the caller promises, as long as nothing here can free it.
            let p = Val(a.root);
            let attr = (a.global().is_none() && f.op(p) == Op::Param).then(|| ctx.get_sig(f.sig).attr(f.inst(p).a as usize))?;
            attr.attrs.has(zeus_ir::ParamAttr::NOFREE).then_some(attr.size as u64)
        });
        size.is_some_and(|s| a.off as u64 + l.size <= s)
    }
    /// Was that very place read or written on the way to the loop, with nothing since that could free it? `s[i] = 0; for (j..) if (..) s[i] ^= ..`
    fn touched(&self, h: &Here, f: &Func, pre: Block, l: &Loc) -> bool {
        let own = l.addr.global().is_none() && f.op(Val(l.addr.root)) == Op::Alloca;
        let mut b = pre;
        for _ in 0..4 {
            let mut v = f.term(b);
            for _ in 0..80 {
                if v.is_none() {
                    break;
                }
                let i = f.inst(v);
                match i.op {
                    Op::Load | Op::Store if simple(i) => {
                        let m = self.alias.loc(f, v);
                        if m.size >= l.size && m.size != u64::MAX && self.alias.relate(h.ctx, f, l, &m, true) == Rel::At(0) {
                            return true;
                        }
                    }
                    Op::Intrin if matches!(zeus_ir::Intrinsic::from(i.sub), zeus_ir::Intrinsic::LifetimeEnd) => return false,
                    // A stack slot of ours stays.
                    Op::Call | Op::Invoke | Op::Asm | Op::Intrin if !own && !f.is_removable(v) => return false,
                    _ => {}
                }
                v = f.prev(v);
            }
            let d = h.an.dom.idom[b.ix()];
            if d.is_none() || d == b {
                return false;
            }
            b = d;
        }
        false
    }
    /// Can something in the loop write these bytes? They are at the same place at every iteration.
    fn clobbered(&mut self, f: &Func, h: &mut Here, l: &Loc) -> bool {
        for &w in &self.writes {
            if h.budget == 0 {
                return true;
            }
            h.budget -= 1;
            if self.alias.mod_ref(h.ctx, f, w, l, fixed(f, h, w)).writes {
                return true;
            }
        }
        false
    }

    // ---- memory to registers ----

    fn promote(&mut self, f: &mut Func, h: &mut Here, pre: Block, fr: &mut Option<Frontier>, fwd: &mut Fwd) -> bool {
        let mut done: Vec<Val> = Vec::new();
        let (mut changed, mut any) = (false, false);
        let stores: Vec<Val> = self.writes.iter().copied().filter(|&v| f.op(v) == Op::Store && f.block_of(v) != Block::NONE).collect();
        if stores.len() > 200 {
            return false;
        }
        for s in stores {
            if f.block_of(s).is_none() {
                continue;
            }
            // The address may be a load that was just replaced by a register.
            if changed {
                for &m in &self.mems {
                    f.map_operands(m, |o| fwd.get(o));
                }
                changed = false;
                any = true;
            }
            let i = *f.inst(s);
            if done.contains(&s) || !h.inv(f, i.vb()) || !simple(&i) {
                continue;
            }
            let ty = f.ty(i.va());
            let loc = self.alias.loc(f, s);
            // Everything that writes it must be a plain store to exactly it. Something else that may read it only means that the
            // stores stay where they are.
            let mut group = Vec::new();
            let mut ok = true;
            let mut read = false;
            for &m in &self.mems {
                if h.budget == 0 {
                    ok = false;
                    break;
                }
                h.budget -= 1;
                let mi = f.inst(m);
                let exact = fixed(f, h, m);
                if matches!(mi.op, Op::Load | Op::Store) && simple(mi) && exact {
                    let ml = self.alias.loc(f, m);
                    let mty = if mi.op == Op::Load { mi.ty } else { f.ty(mi.va()) };
                    match self.alias.relate(h.ctx, f, &loc, &ml, true) {
                        Rel::No => continue,
                        Rel::At(0) if mty == ty => {
                            group.push(m);
                            continue;
                        }
                        _ => {}
                    }
                }
                let t = self.alias.mod_ref(h.ctx, f, m, &loc, exact);
                read |= t.reads;
                if t.writes {
                    ok = false;
                    break;
                }
            }
            if !ok || !group.contains(&s) {
                continue;
            }
            done.extend_from_slice(&group);
            changed |= self.promote_one(f, h, pre, i.vb(), ty, loc, &group, read, fr, fwd);
        }
        changed || any
    }
    #[allow(clippy::too_many_arguments)]
    fn promote_one(
        &mut self,
        f: &mut Func,
        h: &Here,
        pre: Block,
        ptr: Val,
        ty: Ty,
        loc: Loc,
        group: &[Val],
        read: bool,
        fr: &mut Option<Frontier>,
        fwd: &mut Fwd,
    ) -> bool {
        let runs = |f: &Func, v: Val| h.an.dom.dominates(f.block_of(v), h.sure) && self.reached(h, f, v);
        let is_store = |f: &Func, v: Val| f.op(v) == Op::Store;
        let hidden = self.alias.is_local(h.ctx, f, loc.addr.root)
            && !self.alias.is_captured(loc.addr.root)
            && f.op(Val(loc.addr.root)) == Op::Alloca;
        let deref = self.dereferenceable(h.ctx, f, &loc) || self.touched(h, f, pre, &loc);
        if !deref && !group.iter().any(|&v| runs(f, v)) {
            return false;
        }
        // Writing after the loop is only right if the loop wrote, or if nobody can tell.
        let mut may_store = hidden && deref || group.iter().any(|&v| is_store(f, v) && runs(f, v));
        let exits: Vec<Block> = {
            let mut e: Vec<Block> = h.an.exits(h.l).map(|e| e.1).collect();
            e.sort_unstable();
            e.dedup();
            e
        };
        may_store &= !read && exits.len() <= 8 && crate::form::dedicated(h.an, h.l);
        if !may_store && !group.iter().any(|&v| !is_store(f, v)) {
            return false;
        }
        let align = group.iter().map(|&v| f.inst(v).mem().align).min().unwrap_or(0);
        let tag = shared_tag(f, group);
        // Loaded before the loop, even when every path writes it first: unused, it goes away.
        let end = f.term(pre);
        let first = f.insert_before(end, Inst { c: tag, ..Inst::load(ty, ptr, Mem::plain(align)) });
        self.alias.add(h.ctx, f, first, end);
        let mut blocks: Vec<Block> = group.iter().map(|&v| f.block_of(v)).collect();
        blocks.sort_unstable();
        blocks.dedup();
        let mut defs = vec![(pre, first)];
        // In each block, loads after a store read it; the ones before wait for the value the block starts with.
        let mut early: Vec<(Block, Val)> = Vec::new();
        for &b in &blocks {
            let mut last = Val::NONE;
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                if group.contains(&v) {
                    if is_store(f, v) {
                        last = f.inst(v).va();
                        if may_store {
                            f.remove(v);
                        }
                    } else if last.is_some() {
                        fwd.set(v, last);
                        f.remove(v);
                    } else {
                        early.push((b, v));
                    }
                }
                v = next;
            }
            if last.is_some() {
                defs.push((b, last));
            }
        }
        let fr = fr.get_or_insert_with(|| Frontier::new(h.an));
        let mut var = Var::new(fr, ty, &defs);
        for (b, v) in early {
            let x = var.at_start(f, h.an, b);
            if x != v {
                fwd.set(v, x);
                f.remove(v);
            }
        }
        if may_store {
            for x in exits {
                let v = var.at_start(f, h.an, x);
                let at = f.first_non_phi(x);
                let s = f.insert_before(at, Inst { c: tag, ..Inst::store(v, ptr, Mem::plain(align)) });
                self.alias.add(h.ctx, f, s, at);
            }
        }
        var.finish(f, h.an, fwd);
        let alive = |f: &Func, v: &Val| !f.block_of(*v).is_none();
        self.mems.retain(|v| alive(f, v));
        self.writes.retain(|v| alive(f, v));
        true
    }
    /// Does it run whenever its block, which dominates every way out, is on the path? Not if something before may stop.
    fn reached(&self, h: &Here, f: &Func, v: Val) -> bool {
        let b = f.block_of(v);
        let mustprogress = f.attrs.has(FnAttr::MUSTPROGRESS);
        for (bi, &x) in self.blocks.iter().enumerate() {
            if !mustprogress && bi > 0 && h.an.header(h.an.loops.of[x.ix()]) == x {
                return false;
            }
            let mut i = f.first(x);
            while i.is_some() {
                if i == v {
                    return true;
                }
                if !always_goes_on(h.ctx, f, i) {
                    return false;
                }
                i = f.next(i);
            }
            if x == b {
                return false;
            }
        }
        false
    }

    // ---- after the loop ----

    fn sink(&mut self, f: &mut Func, h: &Here, fwd: &mut Fwd) -> bool {
        let Some(x) = h.an.exit_block(h.l) else { return false };
        if h.an.cfg.preds(x).iter().any(|&p| !h.an.loops.contains(h.l, p)) || f.op(f.term(x)) == Op::Unreachable {
            return false;
        }
        self.inside.resize(f.insts.len(), 0);
        for &b in &self.blocks {
            let mut v = f.first(b);
            while v.is_some() {
                if !fwd.is_empty() {
                    f.map_operands(v, |o| fwd.get(o));
                }
                f.each_operand(v, |o| self.inside[o.ix()] += 1);
                v = f.next(v);
            }
        }
        // Inputs of phis are read before leaving.
        let mut v = f.first(x);
        while f.op(v) == Op::Phi {
            if !fwd.is_empty() {
                f.map_operands(v, |o| fwd.get(o));
            }
            f.each_operand(v, |o| self.inside[o.ix()] += 1);
            v = f.next(v);
        }
        let mut at = v;
        let mut changed = false;
        for bi in (0..self.blocks.len()).rev() {
            let b = self.blocks[bi];
            // What is read after the loop comes from such a block; dead code can be anywhere.
            if !h.an.dom.dominates(b, x) {
                continue;
            }
            let mut v = f.term(b);
            while v.is_some() {
                let prev = f.prev(v);
                let i = f.inst(v);
                let free = match i.op {
                    Op::Load => self.writes.is_empty() && simple(i),
                    Op::Phi | Op::Alloca | Op::LandingPad => false,
                    Op::Intrin => zeus_ir::Intrinsic::from(i.sub).is_pure(),
                    op => op.is_pure(),
                };
                if free && self.inside[v.ix()] == 0 && !matches!(i.ty, Ty::TOKEN | Ty::METADATA) {
                    f.each_operand(v, |o| self.inside[o.ix()] -= 1);
                    f.move_before(at, v);
                    at = v;
                    changed = true;
                }
                v = prev;
            }
        }
        // Zero again, for the next loop.
        for &b in &self.blocks {
            for v in f.block_insts(b) {
                f.each_operand(v, |o| self.inside[o.ix()] = 0);
            }
        }
        for v in f.block_insts(x) {
            f.each_operand(v, |o| self.inside[o.ix()] = 0);
        }
        changed
    }
}

/// Nearest block that dominates both.
pub(crate) fn common(an: &Analyses, a: Block, b: Block) -> Block {
    if a.is_none() {
        return b;
    }
    let mut x = a;
    while !an.dom.dominates(x, b) {
        x = an.dom.idom[x.ix()];
    }
    x
}

/// A load or a store that can be moved, made or removed.
fn simple(i: &Inst) -> bool {
    !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic
}

/// Does this access touch the same address at every iteration? Values then name one address each.
fn fixed(f: &Func, h: &Here, m: Val) -> bool {
    let i = f.inst(m);
    match i.op {
        Op::Load | Op::AtomicRmw | Op::CmpXchg | Op::MemSet => h.inv(f, i.va()),
        Op::Store => h.inv(f, i.vb()),
        Op::MemCpy | Op::MemMove => h.inv(f, i.va()) && h.inv(f, i.vb()),
        _ => false,
    }
}

/// The alias information that is true of all these accesses, anywhere.
fn shared_tag(f: &mut Func, group: &[Val]) -> u32 {
    let tbaa = |f: &Func, v: Val| match f.inst(v).c {
        0 => 0,
        c => f.alias[c as usize - 1].tbaa,
    };
    let t = tbaa(f, group[0]);
    if t == 0 || group.iter().any(|&v| tbaa(f, v) != t) {
        return 0;
    }
    let plain = Tag { tbaa: t, scopes: 0, noalias: 0 };
    let c = f.inst(group[0]).c;
    if f.alias[c as usize - 1] == plain {
        return c;
    }
    f.alias.push(plain);
    f.alias.len() as u32
}
