//! Loads that are redundant on some paths only: the value flows through phis, and the one path that lacks it loads it early.
use super::*;
use crate::alias::Loc;

impl Cx<'_> {
    /// After the walk, when every load is known.
    pub(super) fn partial_loads(&mut self) {
        let loads = std::mem::take(&mut self.s.loads);
        for &v in &loads {
            if self.f.op(v) != Op::Load || self.uses(v) == 0 {
                continue;
            }
            let ver = self.s.mem.resolve(self.s.mem.before[v.ix()]);
            let Some(m) = ver.as_meet() else { continue };
            if self.f.first(m).is_none() || self.f.block_of(v).is_none() {
                continue;
            }
            self.partial_load(v, m);
        }
        self.s.loads = loads;
    }

    /// Number of edges from `p` to `b` now.
    pub(super) fn edges(&self, p: Block, b: Block) -> usize {
        let t = self.f.term(p);
        // (A block found dead during this walk has nothing left.)
        if t.is_none() {
            return 0;
        }
        let mut n = 0;
        self.f.each_succ(t, |s| n += (s == b) as usize);
        n
    }

    fn partial_load(&mut self, v: Val, m: Block) {
        let i = *self.f.inst(v);
        if i.ty.is_agg() || i.flags.any(Fl::VOLATILE | Fl::INVARIANT) || i.mem().order != Order::NotAtomic {
            return;
        }
        // Before looking at them one by one.
        if self.s.cfg.preds(m).len() > 24 {
            return;
        }
        let preds: Vec<Block> = {
            let mut l: Vec<Block> = Vec::new();
            for &p in self.s.cfg.preds(m) {
                // Branches may have gone since the graph was computed.
                if !l.contains(&p) && self.f.first(p).is_some() && self.edges(p, m) > 0 {
                    l.push(p);
                }
            }
            l
        };
        if preds.len() < 2 || preds.len() > 12 {
            return;
        }
        let home = self.f.block_of(v);
        let l = self.s.alias.loc(self.f, v);
        // The address on each way in.
        let mut found: Vec<(Block, Result<Val, Loc>)> = Vec::new();
        let mut missing = 0;
        let mut useful = false;
        (self.at, self.block) = (v, home);
        for &p in &preds {
            // One edge only: something may have to be put there.
            let Some(ptr) = self.translate(i.va(), m, p, false, 0) else { return };
            let mut l2 = Loc { at: self.f.term(p), ..l };
            if let Some(ptr) = ptr {
                l2.addr = self.s.alias.of(self.f, ptr);
            } else if !self.moves_with(&l, m, p, &mut l2) {
                return;
            }
            let from = self.s.mem.block_out[p.ix()];
            let r = self.at_end(p, |s| s.content(&l2, i.ty, from, p, true, 1));
            match r {
                Ok(x) if x != v || self.s.dom.dominates(home, p) => {
                    useful = true;
                    found.push((p, Ok(x)));
                }
                _ => {
                    missing += 1;
                    if missing > 1 || self.f.op(self.f.term(p)) != Op::Br {
                        return;
                    }
                    found.push((p, Err(l2)));
                }
            }
        }
        if !useful {
            return;
        }
        if missing > 0 && !self.always_reached(m, v) {
            return;
        }
        let mut pairs: Vec<(Val, Block)> = Vec::new();
        for (p, r) in found {
            let x = match r {
                Ok(x) => x,
                Err(_) => {
                    let Some(Some(ptr)) = self.translate(i.va(), m, p, true, 0) else { return };
                    let t = self.f.term(p);
                    let x = self.f.insert_before(t, Inst { a: ptr.0, ..i });
                    self.grow();
                    self.count_operands(x);
                    self.s.done[x.ix()] = true;
                    self.s.alias.add(self.ctx, self.f, x, t);
                    self.s.mem.before[x.ix()] = self.s.mem.block_out[p.ix()];
                    x
                }
            };
            // Per edge.
            for _ in 0..self.edges(p, m) {
                pairs.push((x, p));
            }
        }
        // Around a loop, the load itself: the phi takes its place there too.
        let own = pairs.iter().any(|p| p.0 == v);
        if own {
            let phi = self.f.phi(i.ty, &pairs);
            let first = self.f.first(m);
            let n = self.f.insert_before(first, phi);
            self.grow();
            self.count_operands(n);
            self.s.done[n.ix()] = true;
            self.s.alias.add(self.ctx, self.f, n, first);
            self.replace(v, n);
            let fwd = &mut self.s.fwd;
            self.f.map_operands(n, |o| fwd.get(o));
            self.phi_bits(n);
        } else if let Some(n) = self.phi_of(i.ty, m, &pairs) {
            self.replace(v, n);
        }
    }

    /// The pointer `v`, used in or under `m`, when coming from `p`. `Some(None)`: it would have to be computed there, which
    /// `make` allows. `None`: impossible.
    fn translate(&mut self, v: Val, m: Block, p: Block, make: bool, depth: u32) -> Option<Option<Val>> {
        let v = self.s.fwd.get(v);
        let i = *self.f.inst(v);
        if i.op.is_global() {
            return Some(Some(v));
        }
        let h = self.f.block_of(v);
        if h.is_none() {
            return None;
        }
        if h != m && self.s.dom.dominates(h, m) {
            return Some(Some(v));
        }
        if i.op == Op::Phi && h == m {
            let x = self.f.phi_from(v, p)?;
            return Some(Some(self.s.fwd.get(x)));
        }
        if depth > 3 || !(matches!(i.op, Op::Gep | Op::Add | Op::Shl | Op::Mul) || matches!(i.op, Op::SExt | Op::ZExt)) {
            return None;
        }
        let a = self.translate(i.va(), m, p, make, depth + 1)?;
        let two = i.op.is_int_bin() || i.op == Op::Gep && i.vb().is_some();
        let b = if two { self.translate(i.vb(), m, p, make, depth + 1)? } else { Some(i.vb()) };
        let (Some(a), Some(b)) = (a, b) else { return Some(None) };
        let mut n = Inst { a: a.0, ..i };
        if two {
            n.b = b.0;
        }
        if make {
            return Some(Some(self.at_end(p, |s| s.emit(n))));
        }
        // Computed there already?
        match self.at_end(p, |s| s.look_up(n)) {
            Some(x) => Some(Some(x)),
            None => Some(None),
        }
    }

    /// An existing value for `n`, seen from the end of the current block.
    fn look_up(&mut self, n: Inst) -> Option<Val> {
        let t = Table { s: self.s, block: self.block };
        if let Some(x) = fold::inst(self.ctx, self.f, &n).or_else(|| simplify::simplify_with(self.ctx, self.f, &t, &n)) {
            return Some(self.s.fwd.get(x));
        }
        let v = self.f.detached(n);
        self.grow();
        let r = self.find(v);
        *self.f.inst_mut(v) = Inst::NOP;
        r
    }

    /// The address `l` when coming from `p`, when only its parts can be translated.
    fn moves_with(&mut self, l: &Loc, m: Block, p: Block, out: &mut Loc) -> bool {
        let mut a = l.addr;
        if a.base >> 31 == 0 {
            let Some(Some(b)) = self.translate(Val(a.base), m, p, false, 0) else { return false };
            let q = self.s.alias.of(self.f, b);
            if q.idx != u32::MAX && a.idx != u32::MAX {
                (a.root, a.base) = (q.root, b.0);
            } else if a.idx == u32::MAX {
                a = crate::alias::Addr { off: q.off.wrapping_add(a.off), ..q };
            } else {
                a = crate::alias::Addr { root: q.root, base: q.base, off: q.off.wrapping_add(a.off), ..a };
            }
        }
        if a.idx != u32::MAX && a.idx == l.addr.idx {
            let Some(Some(x)) = self.translate(Val(a.idx), m, p, false, 0) else { return false };
            if let Some(k) = self.f.as_sconst(x) {
                a.off = a.off.wrapping_add(k.wrapping_mul(a.scale as i64));
                (a.idx, a.scale) = (u32::MAX, 0);
            } else {
                a.idx = x.0;
                // The next turn's a[i] is this turn's a[i + 1]: written with i and 4 more bytes.
                for _ in 0..3 {
                    let d = *self.f.inst(Val(a.idx));
                    let Some(k) = (d.op == Op::Add && d.ty == Ty::I64).then(|| self.f.as_sconst(d.vb())).flatten() else { break };
                    a.off = a.off.wrapping_add(k.wrapping_mul(a.scale as i64));
                    a.idx = self.s.fwd.get(d.va()).0;
                }
            }
        }
        out.addr = a;
        true
    }

    /// Does entering `m` always lead to `v`?
    fn always_reached(&self, m: Block, v: Val) -> bool {
        let mut b = m;
        let mut steps = 0;
        loop {
            let mut w = self.f.first(b);
            while w.is_some() {
                if w == v {
                    return true;
                }
                steps += 1;
                if steps > 200 || !goes_on(self.ctx, self.f, w) {
                    return false;
                }
                w = self.f.next(w);
            }
            let t = self.f.inst(self.f.term(b));
            if t.op != Op::Br || Block(t.a) == m {
                return false;
            }
            b = Block(t.a);
        }
    }
}

/// Does the next instruction always run after this one?
pub(crate) fn goes_on(ctx: &Ctx, f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Call => alias::call_attrs(ctx, f, v).has(FnAttr::NOUNWIND | FnAttr::WILLRETURN),
        Op::Asm | Op::Invoke => false,
        Op::Load | Op::Store => !i.flags.has(Fl::VOLATILE),
        Op::Intrin => {
            let n = Intrinsic::from(i.sub);
            n.is_removable()
                || matches!(n, Intrinsic::Assume | Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::Prefetch | Intrinsic::NoAliasScope)
        }
        op => !op.is_term() || op == Op::Br,
    }
}
