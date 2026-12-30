//! Control flow: branches turned into choices, tests joined, common code shared, chains of comparisons made into switches.
use crate::{alias, clean, fwd::Fwd, simplify};
use zeus_ir::*;

#[derive(Default)]
pub struct Flow {
    cfg: Cfg,
    preds: Vec<Vec<Block>>,
    uses: Vec<u32>,
    fwd: Fwd,
    /// Heads of loops, when the pass started.
    header: Vec<bool>,
    /// Last run: assumptions are of no use any more.
    last: bool,
    /// Only choices between values that are there already: see `choices`.
    free: bool,
    pub(crate) tables: Vec<crate::Pending>,
}

/// Work that may be done for nothing when a branch goes away.
const ONE_SIDE: u32 = 2;
const TWO_SIDES: u32 = 4;

/// Does `b` end with a test whose sides, empty or nearly so, meet at once? (Without looking at who else leads there.)
fn may_choose(f: &Func, b: Block) -> bool {
    let t = f.term(b);
    if t.is_none() || f.op(t) != Op::CondBr {
        return false;
    }
    let i = f.inst(t);
    let goes = |s: u32| {
        let s = Block(s);
        let j = f.inst(f.term(s));
        (j.op == Op::Br && f.block_insts(s).take(4).count() < 4).then_some(j.a)
    };
    let (x, y) = (goes(i.b), goes(i.c));
    x.is_some() && x == y || x == Some(i.c) || y == Some(i.b)
}

impl Flow {
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, last: bool) -> bool {
        self.last = last;
        self.fwd.reset();
        self.uses = f.use_counts();
        let mut any = false;
        for _ in 0..3 {
            self.survey(f);
            let mut changed = false;
            for k in (0..self.cfg.rpo.len()).rev() {
                let b = self.cfg.rpo[k];
                if b != f.entry() && f.first(b).is_some() && self.preds[b.ix()].is_empty() && !f.addr_taken.contains(&b) {
                    // Its last way in is gone: its phis have nothing left to say.
                    self.forget(f, b);
                    changed = true;
                    continue;
                }
                let mut limit = 32;
                while f.first(b).is_some() && limit > 0 && self.block(ctx, f, b) {
                    changed = true;
                    limit -= 1;
                    if cfg!(debug_assertions) {
                        self.check(f, b);
                    }
                }
            }
            any |= changed;
            if !changed {
                break;
            }
            self.fwd.apply(f);
            self.fwd.reset();
            f.layout.retain(|&b| f.blocks[b.ix()].first.is_some());
        }
        if any && !f.counts.is_empty() {
            f.counts.resize(f.blocks.len(), 0);
        }
        any
    }

    /// Blocks, ways into each one, heads of loops.
    fn survey(&mut self, f: &mut Func) {
        self.cfg.compute(f);
        let n = f.blocks.len();
        for p in &mut self.preds {
            p.clear();
        }
        if self.preds.len() < n {
            self.preds.resize_with(n, Vec::new);
        }
        // The round before may have cut some blocks off.
        if self.cfg.rpo.len() != f.layout.len() {
            for k in 0..f.layout.len() {
                if !self.cfg.reachable(f.layout[k]) {
                    clean::clear_block(f, f.layout[k]);
                }
            }
            let cfg = &self.cfg;
            f.layout.retain(|b| cfg.reachable(*b));
            f.addr_taken.retain(|b| cfg.reachable(*b));
        }
        self.header.clear();
        self.header.resize(n, false);
        for &b in &self.cfg.rpo {
            for &p in self.cfg.preds(b) {
                self.preds[b.ix()].push(p);
                self.header[b.ix()] |= self.cfg.order[p.ix()] >= self.cfg.order[b.ix()];
            }
        }
    }

    /// `if (c) x = a; else x = b;` with nothing to compute on either side becomes a choice. Before the threading of jumps, which would
    /// otherwise split the ways that pass there when the next test depends on `c`, and leave a jump where a choice was enough.
    pub fn choices(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        // Most functions have none: seen before anything is computed.
        if !f.layout.iter().any(|&b| may_choose(f, b)) {
            return false;
        }
        self.last = false;
        self.free = true;
        self.fwd.reset();
        self.uses = f.use_counts();
        self.survey(f);
        let mut any = false;
        for k in (0..self.cfg.rpo.len()).rev() {
            let b = self.cfg.rpo[k];
            let t = f.term(b);
            if t.is_none() || f.op(t) != Op::CondBr {
                continue;
            }
            self.refresh(f, t);
            let i = *f.inst(t);
            any |= i.b != i.c && self.to_select(ctx, f, b, t, &i);
        }
        self.free = false;
        if any {
            self.fwd.apply(f);
            self.fwd.reset();
            f.layout.retain(|&b| f.blocks[b.ix()].first.is_some());
        }
        any
    }

    /// Debug builds: the lists of predecessors say what the code says.
    fn check(&self, f: &Func, at: Block) {
        let mut real: Vec<Vec<Block>> = vec![Vec::new(); f.blocks.len()];
        for &b in &f.layout {
            if f.first(b).is_some() {
                f.each_succ(f.term(b), |s| real[s.ix()].push(b));
            }
        }
        for &b in &f.layout {
            let mut have = self.preds[b.ix()].clone();
            have.sort_unstable();
            real[b.ix()].sort_unstable();
            assert!(f.first(b).is_none() || have == real[b.ix()], "b{}: {have:?}, not {:?} (after work on b{})", b.0, real[b.ix()], at.0);
        }
    }

    fn get(&mut self, v: Val) -> Val {
        self.fwd.get(v)
    }
    /// Brings the operands of `v` up to date.
    fn refresh(&mut self, f: &mut Func, v: Val) {
        if !self.fwd.is_empty() {
            let fwd = &mut self.fwd;
            f.map_operands(v, |o| fwd.get(o));
        }
    }
    fn used(&mut self, v: Val, n: u32) {
        if self.uses.len() <= v.ix() {
            self.uses.resize(v.ix() + 64, 0);
        }
        self.uses[v.ix()] += n;
    }
    fn count(&self, v: Val) -> u32 {
        self.uses.get(v.ix()).copied().unwrap_or(0)
    }

    /// Removes a block nobody reaches.
    fn forget(&mut self, f: &mut Func, b: Block) {
        let mut out = Vec::new();
        f.each_succ(f.term(b), |s| out.push(s));
        for s in out {
            self.drop_pred(s, b);
        }
        clean::clear_block(f, b);
    }

    fn drop_pred(&mut self, b: Block, p: Block) {
        let l = &mut self.preds[b.ix()];
        if let Some(k) = l.iter().position(|&x| x == p) {
            l.swap_remove(k);
        }
    }
    fn only_pred(&self, b: Block, p: Block) -> bool {
        self.preds[b.ix()].len() == 1 && self.preds[b.ix()][0] == p
    }

    /// An instruction put before the end of `b`, or an equal value.
    fn emit(&mut self, ctx: &Ctx, f: &mut Func, b: Block, i: Inst) -> Val {
        if let Some(v) = simplify::simplify(ctx, f, i) {
            return v;
        }
        let t = f.term(b);
        let v = f.insert_before(t, i);
        let mut ops = Vec::new();
        f.each_operand(v, |o| ops.push(o));
        for o in ops {
            self.used(o, 1);
        }
        v
    }

    /// One simplification that involves the end of `b`. True if something changed.
    fn block(&mut self, ctx: &Ctx, f: &mut Func, b: Block) -> bool {
        if self.cut_dead_end(ctx, f, b) {
            return true;
        }
        let t = f.term(b);
        self.refresh(f, t);
        let i = *f.inst(t);
        match i.op {
            Op::Br => {
                let s = Block(i.a);
                if s != b && s != f.entry() && self.only_pred(s, b) && !f.addr_taken.contains(&s) {
                    // What its phis stand for gets their uses.
                    let mut v = f.first(s);
                    while v.is_some() && f.op(v) == Op::Phi {
                        if let Some((x, _)) = f.phi_pairs(v).next() {
                            let (x, n) = (self.fwd.get(x), self.count(v));
                            self.used(x, n);
                        }
                        v = f.next(v);
                    }
                    clean::merge_into(f, b, s, &mut self.fwd);
                    self.preds[s.ix()].clear();
                    // Its successors see `b` instead.
                    let mut out = Vec::new();
                    f.each_succ(f.term(b), |x| out.push(x));
                    for x in out {
                        for p in &mut self.preds[x.ix()] {
                            if *p == s {
                                *p = b;
                            }
                        }
                    }
                    return true;
                }
                false
            }
            Op::CondBr => {
                if i.b == i.c || f.op(i.va()) == Op::IConst {
                    let mut out = Vec::new();
                    f.each_succ(t, |s| out.push(s));
                    if clean::fold_term(f, b) {
                        let to = Block(f.inst(f.term(b)).a);
                        let k = out.iter().position(|&s| s == to).unwrap();
                        out.swap_remove(k);
                        for s in out {
                            self.drop_pred(s, b);
                        }
                        return true;
                    }
                }
                self.to_select(ctx, f, b, t, &i)
                    || self.hoist(ctx, f, b, t, &i)
                    || self.unreachable_side(ctx, f, b, t, &i)
                    || self.join(ctx, f, b, t, &i)
                    || self.chain(ctx, f, b, t, &i)
            }
            Op::Switch => self.switch(ctx, f, b, t, &i),
            _ => false,
        }
    }

    /// Nothing runs after a call that does not return.
    fn cut_dead_end(&mut self, ctx: &Ctx, f: &mut Func, b: Block) -> bool {
        let t = f.term(b);
        if f.op(t) == Op::Unreachable {
            // What leads to it for sure can go too, when it has no effect.
            let p = f.prev(t);
            if p.is_some() && f.op(p) != Op::Phi && (f.is_removable(p) || matches!(f.op(p), Op::Store | Op::MemSet | Op::MemCpy) && !f.inst(p).flags.has(Fl::VOLATILE)) && self.count(p) == 0 {
                f.remove(p);
                return true;
            }
            return false;
        }
        // Only calls next to the end or the first ones matter in practice; a scan is cheap.
        let mut v = f.first(b);
        while v != t {
            if f.op(v) == Op::Call && alias::call_attrs(ctx, f, v).has(FnAttr::NORETURN) {
                if f.op(f.next(v)) == Op::Unreachable {
                    return false;
                }
                let mut out = Vec::new();
                f.each_succ(t, |s| out.push(s));
                for s in out {
                    f.remove_phi_pred(s, b, false);
                    self.drop_pred(s, b);
                }
                let mut w = f.next(v);
                while w.is_some() {
                    let n = f.next(w);
                    if !f.ty(w).is_void() {
                        let p = f.poison(f.ty(w));
                        self.fwd.set(w, p);
                    }
                    f.remove(w);
                    w = n;
                }
                f.push(b, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
                return true;
            }
            v = f.next(v);
        }
        false
    }

    /// What running `v` for nothing costs, `None` when it must not.
    fn price(&self, ctx: &Ctx, f: &Func, v: Val) -> Option<u32> {
        let i = f.inst(v);
        if i.op == Op::Load {
            // From memory that is always there.
            let p = f.inst(i.va());
            let n = i.ty.store_bytes() as u64;
            let ok = !i.flags.has(Fl::VOLATILE)
                && i.mem().order == Order::NotAtomic
                && match p.op {
                    Op::Alloca => !p.flags.has(Fl::DYNAMIC) && n <= p.a as u64,
                    Op::SymAddr => ctx.syms.get(p.a as usize).is_some_and(|s| match s.kind {
                        SymKind::Data { size, .. } => {
                            s.linkage != Linkage::ExternWeak && p.sym_off() >= 0 && p.sym_off() as u64 + n <= size
                        }
                        _ => false,
                    }),
                    _ => false,
                };
            return ok.then_some(2);
        }
        if !f.can_speculate(v) {
            return None;
        }
        use Op::*;
        Some(match i.op {
            Trunc | BitCast | PtrToInt | IntToPtr | Freeze | ExtractValue => 0,
            Gep if i.vb().is_none() => 0,
            ZExt if i.flags.has(Fl::NNEG) => 0,
            Add | Sub | And | Or | Xor | Shl | LShr | AShr | ICmp | ZExt | SExt | Gep => 1,
            Select => 1,
            Mul => 2,
            FNeg | FAdd | FSub | FMul | FCmp | FpExt | FpTrunc => 2,
            UDiv | SDiv | URem | SRem => 4,
            Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::SMin | Intrinsic::SMax | Intrinsic::UMin | Intrinsic::UMax | Intrinsic::Bswap => 1,
                Intrinsic::Fshl | Intrinsic::Fshr | Intrinsic::Fabs | Intrinsic::Abs | Intrinsic::Copysign => 1,
                Intrinsic::USubSat | Intrinsic::UCmp | Intrinsic::SCmp => 2,
                _ => return None,
            },
            _ => return None,
        })
    }

    /// The cost of all of `b` but its end and `free`, when it can run for nothing.
    fn side(&self, ctx: &Ctx, f: &Func, b: Block, free: Val) -> Option<u32> {
        let mut v = f.first(b);
        let t = f.term(b);
        let mut cost = 0;
        while v != t {
            if v != free {
                cost += self.price(ctx, f, v)?;
            }
            if cost > 8 {
                return None;
            }
            v = f.next(v);
        }
        Some(cost)
    }

    /// `x = c ? *p : *q`: a load on each side, read only by one phi of `m`. One of the two always runs, so a single load can take their
    /// place, whose address is chosen: nothing is read that was not.
    fn two_loads(&self, f: &Func, m: Block, y: Block, n: Block) -> Option<(Val, Val)> {
        let mut v = f.first(m);
        while f.op(v) == Op::Phi {
            let (p, q) = (f.phi_from(v, y)?, f.phi_from(v, n)?);
            let (i, j) = (f.inst(p), f.inst(q));
            let plain = |i: &Inst| i.op == Op::Load && !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic;
            if plain(i) && plain(j) && i.ty == j.ty && f.block_of(p) == y && f.block_of(q) == n && self.count(p) == 1 && self.count(q) == 1 {
                return Some((p, q));
            }
            v = f.next(v);
        }
        None
    }

    /// The address `c ? p : q`. Two neighbours are one address with `c` as its index.
    fn either(&mut self, ctx: &Ctx, f: &mut Func, b: Block, c: Val, p: Val, q: Val) -> Val {
        if p == q {
            return p;
        }
        let place = |v: Val| {
            let i = f.inst(v);
            if i.op == Op::Gep && i.vb().is_none() { (i.va(), i.disp()) } else { (v, 0) }
        };
        let ((x, at), (y, or)) = (place(p), place(q));
        let gap = at as i64 - or as i64;
        if x == y && matches!(gap.abs(), 1 | 2 | 4 | 8) {
            let far = if gap > 0 {
                c
            } else {
                let yes = f.iconst(Ty::I1, 1);
                self.emit(ctx, f, b, Inst::bin(Op::Xor, Ty::I1, c, yes))
            };
            let k = self.emit(ctx, f, b, Inst::un(Op::ZExt, Ty::I64, far));
            return self.emit(ctx, f, b, Inst::gep(x, k, gap.unsigned_abs() as u16, at.min(or)));
        }
        self.emit(ctx, f, b, Inst::select(Ty::PTR, c, p, q))
    }

    /// `if (c) x = a; else x = b;` is `x = c ? a : b`.
    fn to_select(&mut self, ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        let (yes, no) = (Block(i.b), Block(i.c));
        let goes = |f: &Func, s: Block| {
            let j = f.inst(f.term(s));
            (j.op == Op::Br).then_some(Block(j.a))
        };
        let single = |s: &Self, x: Block| s.only_pred(x, b) && x != b;
        let (yt, nt) = (goes(f, yes).filter(|_| single(self, yes)), goes(f, no).filter(|_| single(self, no)));
        // Where both sides meet.
        let (m, y_side, n_side) = if yt.is_some() && yt == nt {
            (yt.unwrap(), Some(yes), Some(no))
        } else if yt == Some(no) {
            (no, Some(yes), None)
        } else if nt == Some(yes) {
            (yes, None, Some(no))
        } else {
            return false;
        };
        if m == b || f.op(f.first(m)) == Op::LandingPad || f.addr_taken.contains(&yes) || f.addr_taken.contains(&no) {
            return false;
        }
        for s in [y_side, n_side].into_iter().flatten() {
            if f.op(f.first(s)) == Op::Phi {
                return false;
            }
        }
        // One store at the end of a side, or the same on both: see first if it can become unconditional.
        if !self.free && self.share_store(ctx, f, b, m, y_side, n_side) {
            return true;
        }
        let loads = y_side.zip(n_side).and_then(|(y, n)| self.two_loads(f, m, y, n));
        let (ly, ln) = loads.unwrap_or((Val::NONE, Val::NONE));
        let (Some(cy), Some(cn)) =
            (y_side.map_or(Some(0), |s| self.side(ctx, f, s, ly)), n_side.map_or(Some(0), |s| self.side(ctx, f, s, ln)))
        else {
            return false;
        };
        // How many choices, and how hard.
        let from = |f: &Func, v: Val, s: Option<Block>| f.phi_from(v, s.unwrap_or(b)).unwrap();
        let mut picks = 0;
        let mut easy = 0;
        let mut v = f.first(m);
        while f.op(v) == Op::Phi {
            let (x, y) = (from(f, v, y_side), from(f, v, n_side));
            let ty = f.ty(v);
            if x != y {
                if ty.is_agg() || ty.scalar().bits() > 64 && !ty.is_vec() {
                    return false;
                }
                // Between numbers, or booleans: arithmetic.
                let num = |v: Val| f.op(v) == Op::IConst;
                if ty == Ty::I1 || num(x) && num(y) {
                    easy += 1;
                } else {
                    picks += 1;
                }
            }
            v = f.next(v);
        }
        let limit = if y_side.is_some() && n_side.is_some() { TWO_SIDES } else { ONE_SIDE };
        if cy + cn > limit || picks > 2 || picks + easy > 3 {
            return false;
        }
        if self.free && (cy + cn > 0 || loads.is_some() || picks + easy > 1) {
            return false;
        }
        // Mostly one way: the other side should not be paid for each time.
        if i.sub != 0 {
            let p = i.sub as u32;
            let (rare_y, rare_n) = (p < 65536 / 20, p > 65536 - 65536 / 20);
            if (rare_y && cy + picks > 1) || (rare_n && cn + picks > 1) {
                return false;
            }
        }
        for s in [y_side, n_side].into_iter().flatten() {
            let end = f.term(s);
            let mut v = f.first(s);
            while v != end {
                let n = f.next(v);
                if v != ly && v != ln {
                    f.move_before(t, v);
                }
                self.refresh(f, v);
                v = n;
            }
            self.preds[s.ix()].clear();
            self.drop_pred(m, s);
        }
        let c = i.va();
        if loads.is_some() {
            let (p, q) = (*f.inst(ly), *f.inst(ln));
            let at = self.either(ctx, f, b, c, p.va(), q.va());
            f.move_before(t, ly);
            let k = f.inst_mut(ly);
            k.a = at.0;
            if p.c != q.c {
                k.c = 0;
            }
            k.sub = Mem::plain(p.mem().align.min(q.mem().align)).pack();
            k.flags = Fl(p.flags.0 & q.flags.0);
            self.used(at, 1);
            f.remove(ln);
            self.fwd.set(ln, ly);
        }
        let mut v = f.first(m);
        while f.op(v) == Op::Phi {
            let (x, y) = (from(f, v, y_side), from(f, v, n_side));
            let (x, y) = (self.get(x), self.get(y));
            let ty = f.ty(v);
            let s = if x == y { x } else { self.emit(ctx, f, b, Inst::select(ty, c, x, y)) };
            let mut pairs: Vec<(Val, Block)> =
                f.phi_pairs(v).filter(|p| p.1 != b && Some(p.1) != y_side && Some(p.1) != n_side).collect();
            pairs.push((s, b));
            self.used(s, 1);
            *f.inst_mut(v) = f.phi(ty, &pairs);
            v = f.next(v);
        }
        *f.inst_mut(t) = Inst::br(m);
        for s in [y_side, n_side].into_iter().flatten() {
            f.remove(f.term(s));
        }
        self.preds[m.ix()].retain(|&p| p != b);
        self.preds[m.ix()].push(b);
        true
    }

    /// Stores at the end of one or both sides of a test that can be one store after it.
    fn share_store(&mut self, ctx: &Ctx, f: &mut Func, b: Block, m: Block, y: Option<Block>, n: Option<Block>) -> bool {
        let last_store = |f: &Func, s: Block| {
            let v = f.prev(f.term(s));
            let ok = v.is_some() && f.op(v) == Op::Store && {
                let i = f.inst(v);
                !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic
            };
            ok.then_some(v)
        };
        if let (Some(y), Some(n)) = (y, n) {
            if self.preds[m.ix()].len() != 2 {
                return false;
            }
            let (Some(p), Some(q)) = (last_store(f, y), last_store(f, n)) else { return false };
            self.refresh(f, p);
            self.refresh(f, q);
            let (i, j) = (*f.inst(p), *f.inst(q));
            if i.b != j.b || f.ty(i.va()) != f.ty(j.va()) {
                return false;
            }
            // The address is known before the test, or computed on both sides: only the first case is handled.
            if !f.op(i.vb()).is_global() && (f.block_of(i.vb()) == y || f.block_of(i.vb()) == n) {
                return false;
            }
            let x = if i.a == j.a {
                i.va()
            } else {
                let phi = f.phi(f.ty(i.va()), &[(i.va(), y), (j.va(), n)]);
                let first = f.first(m);
                let v = f.insert_before(first, phi);
                self.used(v, 1);
                v
            };
            f.remove(q);
            f.unlink(p);
            let at = f.first_non_phi(m);
            f.place_before(at, p);
            let k = f.inst_mut(p);
            k.a = x.0;
            if i.c != j.c {
                k.c = 0;
            }
            k.sub = Mem::plain(i.mem().align.min(j.mem().align)).pack();
            return true;
        }
        // One side: the place must have been written just before, so that writing it back is harmless.
        let (s, taken) = if let Some(y) = y { (y, true) } else { (n.unwrap(), false) };
        let Some(p) = last_store(f, s) else { return false };
        self.refresh(f, p);
        let i = *f.inst(p);
        if !f.op(i.vb()).is_global() && f.block_of(i.vb()) == s {
            return false;
        }
        // Nothing else but cheap things in there.
        let mut cost = 0;
        let mut v = f.first(s);
        while v != p {
            match self.price(ctx, f, v) {
                Some(c) => cost += c,
                None => return false,
            }
            v = f.next(v);
        }
        if cost > 1 {
            return false;
        }
        let ty = f.ty(i.va());
        if ty.is_agg() {
            return false;
        }
        let mut v = f.prev(f.term(b));
        let mut limit = 12;
        let old = loop {
            if v.is_none() || limit == 0 {
                return false;
            }
            limit -= 1;
            let j = *f.inst(v);
            if j.op == Op::Store && !j.flags.has(Fl::VOLATILE) && j.mem().order == Order::NotAtomic {
                let (a, w) = (self.get(j.vb()), self.get(j.va()));
                if a == i.vb() && f.ty(w) == ty {
                    break w;
                }
                return false;
            }
            if !(j.op.is_pure() || j.op == Op::Phi || j.op == Op::Load && j.mem().order == Order::NotAtomic || j.op == Op::Intrin && Intrinsic::from(j.sub).is_pure()) {
                return false;
            }
            v = f.prev(v);
        };
        let t = f.term(b);
        let c = self.get(f.inst(t).va());
        let end = p;
        let mut v = f.first(s);
        while v != end {
            let n = f.next(v);
            f.move_before(t, v);
            self.refresh(f, v);
            v = n;
        }
        let x = if taken { Inst::select(ty, c, i.va(), old) } else { Inst::select(ty, c, old, i.va()) };
        let x = self.emit(ctx, f, b, x);
        self.used(x, 1);
        f.move_before(t, p);
        f.inst_mut(p).a = x.0;
        true
    }

    /// The same first instructions on both sides: they run before the test.
    fn hoist(&mut self, _ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        let (x, y) = (Block(i.b), Block(i.c));
        if !self.only_pred(x, b) || !self.only_pred(y, b) || x == b || y == b {
            return false;
        }
        let mut changed = false;
        let mut limit = 24;
        while limit > 0 {
            limit -= 1;
            let (p, q) = (f.first(x), f.first(y));
            self.refresh(f, p);
            self.refresh(f, q);
            let (j, k) = (*f.inst(p), *f.inst(q));
            if j.op != k.op
                || j.ty != k.ty
                || j.sub != k.sub
                || j.op.is_term()
                || matches!(j.op, Op::Phi | Op::LandingPad | Op::Alloca | Op::Asm)
            {
                break;
            }
            let memory = matches!(j.op, Op::Load | Op::Store);
            let same = match j.op {
                Op::Call | Op::Intrin => {
                    let n = j.b + (j.op == Op::Call) as u32;
                    // Musttail calls stay next to their return.
                    j.b == k.b
                        && j.c == k.c
                        && !(j.op == Op::Call && j.flags.has(Fl::MUSTTAIL))
                        && f.extra_vals(j.a, n) == f.extra_vals(k.a, n)
                }
                Op::Shuffle => {
                    let n = j.ty.lanes() as usize;
                    j.a == k.a && j.b == k.b && f.extra[j.c as usize..][..n] == f.extra[k.c as usize..][..n]
                }
                _ if memory => j.a == k.a && (j.op == Op::Load || j.b == k.b) && j.flags == k.flags,
                _ => (j.a, j.b, j.c) == (k.a, k.b, k.c),
            };
            if !same {
                break;
            }
            f.move_before(t, p);
            let l = f.inst_mut(p);
            l.flags = Fl(j.flags.0 & k.flags.0);
            if memory && j.c != k.c {
                l.c = 0;
            }
            if !k.ty.is_void() {
                self.fwd.set(q, p);
                let n = self.count(q);
                self.used(p, n);
            }
            f.remove(q);
            changed = true;
        }
        changed
    }

    /// One side cannot run: the test always goes the other way.
    fn unreachable_side(&mut self, _ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        for (dead, other, truth) in [(Block(i.b), Block(i.c), true), (Block(i.c), Block(i.b), false)] {
            if f.op(f.first(dead)) != Op::Unreachable {
                continue;
            }
            if !self.last {
                // Remember what that means.
                let mut c = i.va();
                if truth {
                    let one = f.iconst(Ty::I1, 1);
                    c = f.insert_before(t, Inst::bin(Op::Xor, Ty::I1, c, one));
                    self.used(i.va(), 1);
                }
                let a = f.add_extra_vals(&[c]);
                f.insert_before(t, Inst { sub: Intrinsic::Assume as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) });
                self.used(c, 1);
            }
            f.remove_phi_pred(dead, b, false);
            self.drop_pred(dead, b);
            *f.inst_mut(t) = Inst::br(other);
            if self.preds[dead.ix()].is_empty() && dead != f.entry() {
                self.forget(f, dead);
            }
            return true;
        }
        false
    }

    /// Would one test do for both?
    fn joins(&mut self, f: &Func, c: Val, d: Val) -> bool {
        let (i, j) = (*f.inst(c), *f.inst(d));
        if i.op != j.op || !matches!(i.op, Op::ICmp | Op::FCmp) {
            return false;
        }
        let (a, b) = (self.get(i.va()), self.get(i.vb()));
        let (x, y) = (self.get(j.va()), self.get(j.vb()));
        if (a, b) == (x, y) || (a, b) == (y, x) {
            return true;
        }
        if i.op == Op::FCmp || !f.ty(a).is_int() || f.ty(a) != f.ty(x) {
            return false;
        }
        let k = |v: Val| f.as_iconst(v);
        let base = |v: Val| {
            let d = f.inst(v);
            if matches!(d.op, Op::Add | Op::And) && k(d.vb()).is_some() { d.va() } else { v }
        };
        if let (Some(k), Some(l)) = (k(b), k(y)) {
            let eq = |p: IPred| matches!(p, IPred::Eq | IPred::Ne);
            // Ranges of one value; fields of one value; several values against zero.
            if base(a) == base(x) {
                return a == x || f.op(a) == f.op(x) || eq(i.ipred()) == eq(j.ipred());
            }
            return k == 0 && l == 0 && eq(i.ipred()) && eq(j.ipred());
        }
        // 0 <= x && x < n
        k(b).is_some() && (x == a || y == a) || k(y).is_some() && (a == x || b == x)
    }

    /// Two tests in a row that lead to a common place, and that one test can replace.
    fn join(&mut self, ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        for (second, common, first_true) in [(Block(i.c), Block(i.b), true), (Block(i.b), Block(i.c), false)] {
            if !self.only_pred(second, b) || second == b || second == common || f.addr_taken.contains(&second) {
                continue;
            }
            let u = f.term(second);
            let j = *f.inst(u);
            if j.op != Op::CondBr || j.b == j.c || f.op(f.first(second)) == Op::Phi {
                continue;
            }
            let (other, second_true) = if j.b == common.0 {
                (Block(j.c), true)
            } else if j.c == common.0 {
                (Block(j.b), false)
            } else {
                continue;
            };
            if other == b || other == second {
                continue;
            }
            let (c, d) = (self.get(i.va()), self.get(j.va()));
            if !self.joins(f, c, d) {
                continue;
            }
            // The rest of the second block runs for nothing: only the test, and something to feed it.
            if self.side(ctx, f, second, Val::NONE).is_none_or(|n| n > 2) {
                continue;
            }
            // The phis of the common target must not tell the two ways apart.
            let mut v = f.first(common);
            let mut same = true;
            while v.is_some() && f.op(v) == Op::Phi {
                let (x, y) = (f.phi_from(v, b).unwrap(), f.phi_from(v, second).unwrap());
                same &= self.get(x) == self.get(y);
                v = f.next(v);
            }
            if !same {
                continue;
            }
            let mut v = f.first(second);
            while v != u {
                let n = f.next(v);
                f.move_before(t, v);
                self.refresh(f, v);
                v = n;
            }
            // Goes to `common` when the first or the second says so.
            let (yes, no) = (f.iconst(Ty::I1, 1), f.iconst(Ty::I1, 0));
            let flip = |s: &mut Self, f: &mut Func, v: Val, keep: bool| {
                if keep { v } else { s.emit(ctx, f, b, Inst::bin(Op::Xor, Ty::I1, v, yes)) }
            };
            let r = if first_true {
                let d = flip(self, f, d, second_true);
                self.emit(ctx, f, b, Inst::select(Ty::I1, c, yes, d))
            } else {
                // Goes on when the first is true and the second does not say common.
                let d = flip(self, f, d, !second_true);
                self.emit(ctx, f, b, Inst::select(Ty::I1, c, d, no))
            };
            self.used(r, 1);
            *f.inst_mut(t) = if first_true { Inst::cond_br(r, common, other) } else { Inst::cond_br(r, other, common) };
            f.remove_phi_pred(common, second, true);
            f.rename_phi_pred(other, second, b);
            f.remove(u);
            self.preds[second.ix()].clear();
            self.preds[common.ix()].retain(|&p| p != second);
            for p in &mut self.preds[other.ix()] {
                if *p == second {
                    *p = b;
                }
            }
            return true;
        }
        false
    }

    /// `if (x == 1) .. else if (x == 2) .. else if (x == 5) ..`
    fn chain(&mut self, _ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        // The values that go to the target, when the test is about a few values of one number.
        let few = |s: &mut Self, f: &Func, c: Val| -> Option<(Val, bool, Vec<u64>)> {
            let c = s.get(c);
            let i = *f.inst(c);
            if i.op != Op::ICmp {
                return None;
            }
            let (a, k) = (s.get(i.va()), f.as_iconst(i.vb())?);
            let ty = f.ty(a);
            if !ty.is_int() || ty.bits() > 64 || ty == Ty::I1 {
                return None;
            }
            match i.ipred() {
                IPred::Eq => Some((a, true, vec![k])),
                IPred::Ne => Some((a, false, vec![k])),
                IPred::Ult | IPred::Ugt => {
                    let d = f.inst(a);
                    let c = if d.op == Op::Add { f.as_iconst(d.vb()) } else { None };
                    let (x, low) = match c {
                        Some(c) => (s.get(d.va()), c.wrapping_neg()),
                        _ => (a, 0),
                    };
                    let n = if i.ipred() == IPred::Ult { k } else { k.checked_add(1)? };
                    if n == 0 || n > 6 {
                        return None;
                    }
                    let list = (0..n).map(|j| trunc(low.wrapping_add(j), ty.bits())).collect();
                    Some((x, i.ipred() == IPred::Ult, list))
                }
                _ => None,
            }
        };
        let Some((x, _, _)) = few(self, f, i.va()) else { return false };
        // Start at the top of the chain only.
        if let [p] = self.preds[b.ix()][..]
            && p != b
            && f.op(f.term(p)) == Op::CondBr
            && f.next(f.first(b)) == t
            && few(self, f, f.inst(f.term(p)).va()).is_some_and(|q| q.0 == x)
        {
            return false;
        }
        let mut cases: Vec<(u64, Block, Block)> = Vec::new();
        let mut inner: Vec<Block> = Vec::new();
        let mut tests = 0;
        let mut at = b;
        let mut default;
        loop {
            let t = f.term(at);
            let i = *f.inst(t);
            if i.op == Op::Switch && self.get(i.va()) == x && at != b {
                for (k, to) in f.switch_cases(t) {
                    if !cases.iter().any(|c| c.0 == k) {
                        cases.push((k, to, at));
                    }
                }
                default = (f.switch_default(t), at);
                tests += 2;
                break;
            }
            let Some((_, eq, list)) = (if i.op == Op::CondBr { few(self, f, i.va()).filter(|q| q.0 == x) } else { None }) else {
                unreachable!()
            };
            let (hit, miss) = if eq { (Block(i.b), Block(i.c)) } else { (Block(i.c), Block(i.b)) };
            for k in list {
                if !cases.iter().any(|c| c.0 == k) {
                    cases.push((k, hit, at));
                }
            }
            tests += 1;
            default = (miss, at);
            // Does the other side go on with the same number, and nothing else?
            if !self.only_pred(miss, at) || miss == b || inner.contains(&miss) || f.addr_taken.contains(&miss) || tests > 200 {
                break;
            }
            let u = f.term(miss);
            let j = *f.inst(u);
            let alone = f.first(miss) == u || f.next(f.first(miss)) == u;
            let ok = match j.op {
                Op::CondBr if j.b != j.c => {
                    let c = j.va();
                    alone && (f.first(miss) == u || f.first(miss) == c) && few(self, f, c).is_some_and(|q| q.0 == x)
                }
                Op::Switch => f.first(miss) == u && self.get(j.va()) == x,
                _ => false,
            };
            if !ok {
                break;
            }
            inner.push(miss);
            at = miss;
        }
        if tests < 3 || cases.len() < 3 {
            return false;
        }
        // A target reached by several ways: its phis must agree.
        let mut targets: Vec<(Block, Block)> = cases.iter().map(|c| (c.1, c.2)).collect();
        targets.push(default);
        targets.sort_unstable();
        targets.dedup();
        for k in 1..targets.len() {
            if targets[k].0 == targets[k - 1].0 {
                let mut v = f.first(targets[k].0);
                while v.is_some() && f.op(v) == Op::Phi {
                    let (p, q) = (f.phi_from(v, targets[k].1).unwrap(), f.phi_from(v, targets[k - 1].1).unwrap());
                    if self.get(p) != self.get(q) {
                        return false;
                    }
                    v = f.next(v);
                }
            }
        }
        // One edge per case, all from `b`.
        let mut edges: Vec<Block> = cases.iter().map(|c| c.1).collect();
        edges.push(default.0);
        let mut done: Vec<Block> = Vec::new();
        for &(to, from) in &targets {
            if done.contains(&to) {
                continue;
            }
            done.push(to);
            let n = edges.iter().filter(|&&e| e == to).count();
            let old = |p: Block| p == b || inner.contains(&p);
            let mut v = f.first(to);
            while v.is_some() && f.op(v) == Op::Phi {
                let x = f.phi_from(v, from).unwrap();
                let ty = f.ty(v);
                let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).filter(|p| !old(p.1)).collect();
                pairs.extend(std::iter::repeat_n((x, b), n));
                *f.inst_mut(v) = f.phi(ty, &pairs);
                v = f.next(v);
            }
            let l = &mut self.preds[to.ix()];
            l.retain(|&p| !old(p));
            l.extend(std::iter::repeat_n(b, n));
        }
        // Targets of cases an earlier test had taken already: nothing goes there any more from here.
        let mut lost: Vec<(Block, Block)> = Vec::new();
        for &p in inner.iter().chain([&b]) {
            f.each_succ(f.term(p), |s| {
                if !done.contains(&s) && !inner.contains(&s) {
                    lost.push((s, p));
                }
            });
        }
        for (s, p) in lost {
            f.remove_phi_pred(s, p, true);
            self.preds[s.ix()].retain(|&q| q != p);
        }
        let list: Vec<(u64, Block)> = cases.iter().map(|c| (c.0, c.1)).collect();
        let s = f.switch(x, default.0, &list);
        *f.inst_mut(t) = s;
        self.used(x, 1);
        for m in inner {
            self.preds[m.ix()].clear();
            // The tests, in case something else reads them, then the end of the block.
            while f.first(m) != f.term(m) {
                let c = f.first(m);
                f.move_before(t, c);
                self.refresh(f, c);
            }
            f.remove(f.term(m));
        }
        true
    }

    fn switch(&mut self, ctx: &Ctx, f: &mut Func, b: Block, t: Val, i: &Inst) -> bool {
        let x = i.va();
        let ty = f.ty(x);
        let d = f.switch_default(t);
        // On nothing: any way will do.
        if matches!(f.op(x), Op::Undef | Op::Poison) && i.b > 0 {
            let to = f.switch_cases(t).next().unwrap();
            for (_, s) in f.switch_cases(t).skip(1).collect::<Vec<_>>().into_iter().chain([(0, d)]) {
                f.remove_phi_pred(s, b, false);
                self.drop_pred(s, b);
            }
            *f.inst_mut(t) = Inst::br(to.1);
            return true;
        }
        // On one of two constants: a branch.
        let two = *f.inst(x);
        if two.op == Op::Select
            && let (Some(k), Some(l)) = (f.as_iconst(two.vb()), f.as_iconst(two.vc()))
        {
            let mut out: Vec<(u64, Block)> = f.switch_cases(t).collect();
            let to = |k| out.iter().find(|c| c.0 == k).map_or(d, |c| c.1);
            let (yes, no) = (to(k), to(l));
            out.push((0, d));
            // One edge stays for each.
            let mut keep = vec![yes];
            if no != yes {
                keep.push(no);
            }
            for (_, s) in out {
                if let Some(at) = keep.iter().position(|&x| x == s) {
                    keep.swap_remove(at);
                } else {
                    f.remove_phi_pred(s, b, false);
                    self.drop_pred(s, b);
                }
            }
            let c = self.get(two.va());
            if yes != no {
                self.used(c, 1);
            }
            *f.inst_mut(t) = if yes == no { Inst::br(yes) } else { Inst::cond_br(c, yes, no) };
            return true;
        }
        let share = f.switch_cases(t).next().map(|c| *f.inst(f.term(c.1))).filter(|j| j.op == Op::Br);
        if share.is_some_and(|j| self.share_load(f, Block(j.a))) {
            return true;
        }
        // Cases that do what the default does.
        if f.switch_cases(t).any(|c| c.1 == d) {
            let keep: Vec<(u64, Block)> = f.switch_cases(t).filter(|c| c.1 != d).collect();
            for _ in keep.len()..i.b as usize {
                f.remove_phi_pred(d, b, false);
                self.drop_pred(d, b);
            }
            *f.inst_mut(t) = if keep.is_empty() { Inst::br(d) } else { f.switch(x, d, &keep) };
            return true;
        }
        // The default cannot happen: another target takes its place, the one with most cases.
        if f.op(f.first(d)) == Op::Unreachable && i.b > 1 {
            let mut count: Vec<(usize, Block)> = Vec::new();
            for (_, to) in f.switch_cases(t) {
                match count.iter_mut().find(|c| c.1 == to) {
                    Some(c) => c.0 += 1,
                    None => count.push((1, to)),
                }
            }
            // With many targets, a jump table without a limit check is better: leave that to the code generator.
            if count.len() <= 3 {
                let best = count.iter().max_by_key(|c| (c.0, std::cmp::Reverse(c.1))).unwrap().1;
                f.remove_phi_pred(d, b, false);
                self.drop_pred(d, b);
                // One edge more to that block.
                let mut v = f.first(best);
                while v.is_some() && f.op(v) == Op::Phi {
                    let x = f.phi_from(v, b).unwrap();
                    let ty = f.ty(v);
                    let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
                    pairs.push((x, b));
                    *f.inst_mut(v) = f.phi(ty, &pairs);
                    v = f.next(v);
                }
                self.preds[best.ix()].push(b);
                let cases: Vec<(u64, Block)> = f.switch_cases(t).collect();
                *f.inst_mut(t) = f.switch(x, best, &cases);
                if self.preds[d.ix()].is_empty() {
                    self.forget(f, d);
                }
                return true;
            }
        }
        // All cases go to one place, and form a range.
        let mut cases: Vec<(u64, Block)> = f.switch_cases(t).collect();
        cases.sort_unstable();
        let to = cases[0].1;
        let range = cases.last().unwrap().0 - cases[0].0 == cases.len() as u64 - 1;
        let pair = cases.len() == 2 && (cases[0].0 ^ cases[1].0).is_power_of_two();
        if cases.iter().all(|c| c.1 == to) && (range || pair) {
            let n = cases.len();
            for _ in 1..n {
                f.remove_phi_pred(to, b, false);
                self.drop_pred(to, b);
            }
            let c = if n == 1 {
                let k = f.iconst(ty, cases[0].0);
                self.emit(ctx, f, b, Inst::icmp(IPred::Eq, x, k))
            } else if range {
                let k = f.iconst(ty, cases[0].0.wrapping_neg());
                let y = self.emit(ctx, f, b, Inst::bin(Op::Add, ty, x, k));
                let k = f.iconst(ty, n as u64);
                self.emit(ctx, f, b, Inst::icmp(IPred::Ult, y, k))
            } else {
                let bit = cases[0].0 ^ cases[1].0;
                let k = f.iconst(ty, !bit);
                let y = self.emit(ctx, f, b, Inst::bin(Op::And, ty, x, k));
                let k = f.iconst(ty, cases[0].0 & !bit);
                self.emit(ctx, f, b, Inst::icmp(IPred::Eq, y, k))
            };
            self.used(c, 1);
            let t = f.term(b);
            *f.inst_mut(t) = Inst::cond_br(c, to, d);
            return true;
        }
        // Two places, one for a single case.
        if cases.len() == 2 && f.op(f.first(d)) != Op::Unreachable {
            return false;
        }
        self.switch_values(ctx, f, b, t, &cases)
    }

    /// Three ways or more that each do nothing but read a field of the same object, then meet: the field is chosen, and read once. (Two are for `to_select`.)
    fn share_load(&mut self, f: &mut Func, m: Block) -> bool {
        let mut v = f.first(m);
        while v.is_some() && f.op(v) == Op::Phi {
            if self.preds[m.ix()].len() > 2 && self.share_load_of(f, m, v) {
                return true;
            }
            v = f.next(v);
        }
        false
    }

    fn share_load_of(&mut self, f: &mut Func, m: Block, v: Val) -> bool {
        let ty = f.ty(v);
        let pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
        let mut base = Val::NONE;
        let mut mem = None::<Inst>;
        let mut parts: Vec<(Val, Val, i64)> = Vec::new();
        for &(x, p) in &pairs {
            let i = *f.inst(x);
            let plain = i.op == Op::Load && !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic;
            if !plain || i.ty != ty || f.block_of(x) != p || self.count(x) != 1 || f.op(f.term(p)) != Op::Br || f.next(x) != f.term(p) {
                return false;
            }
            // Before it, its address at most.
            let a = i.va();
            let (from, field, off) = match f.inst(a) {
                g if g.op == Op::Gep && g.vb().is_none() && f.block_of(a) == p && self.count(a) == 1 => (g.va(), a, g.disp() as i64),
                _ => (a, Val::NONE, 0),
            };
            let from = self.get(from);
            if f.prev(x) != field || field.is_some() && f.prev(field).is_some() || base.is_some() && from != base {
                return false;
            }
            base = from;
            let all = mem.get_or_insert(i);
            all.flags = Fl(all.flags.0 & i.flags.0);
            all.sub = if all.mem().align <= i.mem().align { all.sub } else { i.sub };
            all.c = if all.c == i.c { all.c } else { 0 };
            parts.push((x, field, off));
        }
        let Some(mut load) = mem else { return false };
        let choices: Vec<(Val, Block)> = parts.iter().zip(&pairs).map(|(x, p)| (f.iconst(Ty::I64, x.2 as u64), p.1)).collect();
        let which = f.phi(Ty::I64, &choices);
        let which = f.insert_before(v, which);
        let at = f.first_non_phi(m);
        let field = f.insert_before(at, Inst::gep(base, which, 1, 0));
        load.a = field.0;
        let new = f.insert_before(at, load);
        for x in [base, which, field] {
            self.used(x, 1);
        }
        let n = self.count(v);
        self.used(new, n);
        self.fwd.set(v, new);
        f.remove(v);
        for (x, field, _) in parts {
            f.remove(x);
            if field.is_some() {
                f.remove(field);
            }
        }
        true
    }

    /// A switch that only chooses values: computed, or read from a table.
    fn switch_values(&mut self, ctx: &Ctx, f: &mut Func, b: Block, t: Val, cases: &[(u64, Block)]) -> bool {
        let x = f.inst(t).va();
        let d = f.switch_default(t);
        let ty = f.ty(x);
        // Each target is the common one, or an empty block that goes there. (Others may go through it: they keep it.)
        let through = |f: &Func, c: Block| -> (Block, Block) {
            let j = f.inst(f.first(c));
            if j.op == Op::Br && !f.addr_taken.contains(&c) {
                (Block(j.a), c)
            } else {
                (c, b)
            }
        };
        let (m, _) = through(f, cases[0].1);
        if m == b || f.op(f.first(m)) != Op::Phi || cases.len() < 3 {
            return false;
        }
        let dead_default = f.op(f.first(d)) == Op::Unreachable;
        if cases.iter().any(|c| through(f, c.1).0 != m) {
            return false;
        }
        let default = through(f, d);
        // The default does something else: a test before.
        let inside = default.0 == m;
        let (lo, hi) = (cases[0].0, cases.last().unwrap().0);
        let size = hi.wrapping_sub(lo).wrapping_add(1);
        if size == 0 || size > 4096 || (cases.len() as u64) * 100 < size * 40 {
            return false;
        }
        let holes = cases.len() as u64 != size;
        if holes && !inside && !dead_default {
            return false;
        }
        // The value of each phi for each index.
        let mut phis = Vec::new();
        let mut v = f.first(m);
        while f.op(v) == Op::Phi {
            let vt = f.ty(v);
            if vt.is_agg() || vt.is_vec() || vt.bits() > 64 || phis.len() >= 4 {
                return false;
            }
            let other = if inside { f.phi_from(v, default.1).map(|x| self.get(x)) } else { None };
            let mut vals: Vec<Val> = Vec::with_capacity(size as usize);
            let mut c = 0;
            for k in 0..size {
                if c < cases.len() && cases[c].0 - lo == k {
                    let from = through(f, cases[c].1).1;
                    let x = f.phi_from(v, from).unwrap();
                    vals.push(self.get(x));
                    c += 1;
                } else {
                    vals.push(other.unwrap_or(Val::NONE));
                }
            }
            // Same value everywhere, and available: no table.
            let first = *vals.iter().find(|x| x.is_some()).unwrap();
            let same = vals.iter().all(|&x| x == first || x.is_none());
            if !same && !vals.iter().all(|&x| x.is_none() || matches!(f.op(x), Op::IConst | Op::FConst | Op::SymAddr | Op::Undef | Op::Poison)) {
                return false;
            }
            phis.push((v, vals, same, other));
            v = f.next(v);
        }
        // How each one is made; tables only at the very end, when the caller can add them.
        let mut plans = Vec::new();
        for (v, vals, same, _) in &phis {
            let vt = f.ty(*v);
            let plan = if *same {
                Plan::Same(*vals.iter().find(|x| x.is_some()).unwrap())
            } else if let Some(p) = linear(f, vals, vt, ty) {
                p
            } else if let Some(p) = bitmap(f, vals, vt, self.last) {
                p
            } else if self.last {
                Plan::Table
            } else {
                return false;
            };
            plans.push(plan);
        }
        if plans.iter().filter(|p| matches!(p, Plan::Table)).count() > 2 {
            return false;
        }
        // Does the default need its own value?
        let checked = !dead_default && !(size as u128 == 1u128 << ty.bits());
        let base = f.iconst(ty, lo.wrapping_neg());
        let at = self.emit(ctx, f, b, Inst::bin(Op::Add, ty, x, base));
        // Where the values are computed: here if it is cheap, in a block of its own otherwise.
        let tables = plans.iter().any(|p| matches!(p, Plan::Table));
        let split = checked && (tables || !inside);
        let mut made = b;
        let n = f.iconst(ty, size);
        let small = if checked { Some(self.emit(ctx, f, b, Inst::icmp(IPred::Ult, at, n))) } else { None };
        // Edges of the old switch.
        let mut out: Vec<Block> = Vec::new();
        f.each_succ(t, |s| out.push(s));
        if split {
            made = f.new_block();
            self.preds.push(Vec::new());
            if self.preds.len() < f.blocks.len() {
                self.preds.resize_with(f.blocks.len(), Vec::new);
            }
            self.header.resize(f.blocks.len(), false);
            let k = f.layout.iter().position(|&x| x == b).unwrap();
            f.layout.insert(k + 1, made);
            f.push(made, Inst::br(m));
        }
        let mut results = Vec::new();
        for ((v, vals, _, _), plan) in phis.iter().zip(&plans) {
            let vt = f.ty(*v);
            let r = match plan {
                Plan::Same(x) => *x,
                Plan::Linear { first, step } => {
                    let y = resize(self, ctx, f, made, at, vt);
                    let k = f.iconst(vt, *step);
                    let y = self.emit(ctx, f, made, Inst::bin(Op::Mul, vt, y, k));
                    let k = f.iconst(vt, *first);
                    self.emit(ctx, f, made, Inst::bin(Op::Add, vt, y, k))
                }
                Plan::Bits { word, map, each } => {
                    let y = resize(self, ctx, f, made, at, *word);
                    let k = f.iconst(*word, *each as u64);
                    let y = self.emit(ctx, f, made, Inst::bin(Op::Mul, *word, y, k));
                    let k = f.iconst(*word, *map);
                    let y = self.emit(ctx, f, made, Inst::bin(Op::LShr, *word, k, y));
                    let y = if *each < vt.bits().min(word.bits()) {
                        let k = f.iconst(*word, trunc(u64::MAX, *each));
                        self.emit(ctx, f, made, Inst::bin(Op::And, *word, y, k))
                    } else {
                        y
                    };
                    resize(self, ctx, f, made, y, vt)
                }
                Plan::Table => {
                    // Small numbers in a small table.
                    let most = vals.iter().filter(|x| x.is_some()).map(|&x| if f.op(x) == Op::IConst { f.inst(x).imm() } else { u64::MAX }).max().unwrap_or(0);
                    let ty = if vt.is_int() && vt.bits() > 8 && most < 256 { Ty::I8 } else { vt };
                    let bytes = ty.store_bytes().next_power_of_two();
                    let mut t = crate::Pending { bytes: Vec::new(), addresses: Vec::new(), align: bytes.trailing_zeros() as u8 };
                    for &x in vals {
                        let at = t.bytes.len();
                        let mut w = 0u64;
                        if x.is_some() {
                            let i = f.inst(x);
                            match i.op {
                                Op::IConst | Op::FConst => w = i.imm(),
                                Op::SymAddr => t.addresses.push((at as u64, Sym(i.a), i.sym_off())),
                                _ => {}
                            }
                        }
                        t.bytes.extend_from_slice(&w.to_le_bytes()[..bytes as usize]);
                    }
                    let s = Sym(crate::PENDING | self.tables.len() as u32);
                    self.tables.push(t);
                    let s = f.sym_addr(s, 0);
                    let y = resize(self, ctx, f, made, at, Ty::I64);
                    let p = self.emit(ctx, f, made, Inst::gep(s, y, bytes as u16, 0).with(Fl::INBOUNDS));
                    let l = Inst::load(ty, p, Mem::plain(bytes.trailing_zeros() as u8)).with(Fl::INVARIANT);
                    let end = f.term(made);
                    let l = f.insert_before(end, l);
                    self.used(p, 1);
                    resize(self, ctx, f, made, l, vt)
                }
            };
            results.push(r);
        }
        // The new end of the block, then the phis.
        if split {
            let e = if inside { m } else { d };
            *f.inst_mut(t) = Inst::cond_br(small.unwrap(), made, e);
            self.used(small.unwrap(), 1);
            self.preds[made.ix()].push(b);
        } else {
            *f.inst_mut(t) = Inst::br(m);
        }
        let (old, kept): (Vec<Block>, Vec<Block>) =
            (out.iter().copied().filter(|&s| s != m && !(s == d && !inside))).partition(|s| self.preds[s.ix()].iter().all(|&p| p == b));
        for s in kept {
            self.drop_pred(s, b);
        }
        for ((v, _, _, other), r) in phis.iter().zip(results) {
            let ty = f.ty(*v);
            let mut pairs: Vec<(Val, Block)> = f.phi_pairs(*v).filter(|p| p.1 != b && !old.contains(&p.1)).collect();
            if split {
                pairs.push((r, made));
                if inside {
                    pairs.push((other.unwrap(), b));
                }
            } else {
                let r = match (small, other) {
                    (Some(c), Some(o)) if inside => self.emit(ctx, f, b, Inst::select(ty, c, r, *o)),
                    _ => r,
                };
                pairs.push((r, b));
            }
            *f.inst_mut(*v) = f.phi(ty, &pairs);
            let l: Vec<Val> = pairs.iter().map(|p| p.0).collect();
            for x in l {
                self.used(x, 1);
            }
        }
        let l = &mut self.preds[m.ix()];
        l.retain(|&p| p != b && !old.contains(&p));
        l.push(made);
        if split && inside {
            l.push(b);
        }
        for s in old {
            if f.first(s).is_some() {
                f.remove(f.first(s));
                self.preds[s.ix()].clear();
            }
        }
        if !inside {
            // The edge to the default: gone, or from the new test.
            self.preds[d.ix()].retain(|&p| p != b);
            if split {
                self.preds[d.ix()].push(b);
            } else {
                f.remove_phi_pred(d, b, true);
                if self.preds[d.ix()].is_empty() {
                    self.forget(f, d);
                }
            }
        }
        true
    }

    pub fn take_tables(&mut self) -> Vec<crate::Pending> {
        std::mem::take(&mut self.tables)
    }
}

enum Plan {
    Same(Val),
    Linear { first: u64, step: u64 },
    /// All the answers in one register.
    Bits { word: Ty, map: u64, each: u32 },
    Table,
}

fn resize(s: &mut Flow, ctx: &Ctx, f: &mut Func, b: Block, v: Val, ty: Ty) -> Val {
    let from = f.ty(v);
    if from == ty {
        return v;
    }
    let op = if from.bits() < ty.bits() { Op::ZExt } else { Op::Trunc };
    s.emit(ctx, f, b, Inst::un(op, ty, v))
}

/// `first + index * step`
fn linear(f: &Func, vals: &[Val], vt: Ty, _index: Ty) -> Option<Plan> {
    if !vt.is_int() || vals.len() < 3 {
        return None;
    }
    let v: Option<Vec<u64>> = vals.iter().map(|&x| if x.is_some() { f.as_iconst(x) } else { None }).collect();
    let v = v?;
    let w = vt.bits();
    let step = trunc(v[1].wrapping_sub(v[0]), w);
    v.windows(2).all(|p| trunc(p[1].wrapping_sub(p[0]), w) == step).then_some(Plan::Linear { first: v[0], step })
}

/// `packed`: small numbers of a larger type too, which hides them from the passes that follow values through phis.
fn bitmap(f: &Func, vals: &[Val], vt: Ty, packed: bool) -> Option<Plan> {
    if !vt.is_int() {
        return None;
    }
    let mut each = vt.bits();
    if packed && each > 8 {
        let most = vals.iter().filter(|x| x.is_some()).map(|&x| if f.op(x) == Op::IConst { f.inst(x).imm() } else { 0 }).max()?;
        each = (64 - most.leading_zeros()).next_power_of_two().max(4).min(each);
    }
    let total = each as usize * vals.len();
    if total > 64 {
        return None;
    }
    let mut map = 0u64;
    for (k, &x) in vals.iter().enumerate() {
        if x.is_some() && !matches!(f.op(x), Op::Undef | Op::Poison) {
            map |= f.as_iconst(x)? << (k as u32 * each);
        }
    }
    let word = if total <= 32 { Ty::I32 } else { Ty::I64 };
    Some(Plan::Bits { word, map, each })
}
