//! Jump threading: when the way a block is reached settles where it goes next, that way skips it.
use crate::{
    alias,
    bits::{self, Bits},
    clean,
    combine::implied_by,
    fold, simplify,
    ssa::Repair,
};
use zeus_ir::*;

/// Instructions of a block that may be copied for one path.
const MOST: usize = 8;

#[derive(Default)]
pub struct Threader {
    cfg: Cfg,
    preds: Vec<Vec<Block>>,
    repair: Repair,
    added: Vec<(Block, Block)>,
    flow: crate::flow::Flow,
    pub count: u32,
}

/// What a path tells: `cond` is `truth`, or `value` is `k`.
enum Told {
    Cond(Val, bool),
    Is(Val, u64),
}

impl Threader {
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        let choices = self.flow.choices(ctx, f);
        self.thread(ctx, f) | choices
    }

    fn thread(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        self.cfg.compute(f);
        let n = f.blocks.len();
        for p in &mut self.preds {
            p.clear();
        }
        if self.preds.len() < n {
            self.preds.resize_with(n, Vec::new);
        }
        let mut work = Vec::new();
        for &b in &self.cfg.rpo {
            let mut header = false;
            for &p in self.cfg.preds(b) {
                self.preds[b.ix()].push(p);
                header |= self.cfg.order[p.ix()] >= self.cfg.order[b.ix()];
            }
            // Threading through the head of a loop would give it two entries.
            if !header && self.cfg.preds(b).len() > 1 && !f.addr_taken.contains(&b) {
                work.push(b);
            }
        }
        self.added.clear();
        self.count = 0;
        let mut uses = Vec::new();
        for b in work {
            self.visit(ctx, f, b, &mut uses);
        }
        if self.count == 0 {
            return false;
        }
        if !self.added.is_empty() {
            // Copies next to what they come from.
            self.added.sort_by_key(|a| a.0);
            let mut layout = Vec::with_capacity(f.layout.len() + self.added.len());
            for &b in &f.layout {
                layout.push(b);
                let at = self.added.partition_point(|a| a.0 < b);
                layout.extend(self.added[at..].iter().take_while(|a| a.0 == b).map(|a| a.1));
            }
            f.layout = layout;
            if !f.counts.is_empty() {
                f.counts.resize(f.blocks.len(), 0);
            }
        }
        // Blocks nobody reaches any more.
        self.cfg.compute(f);
        for k in 0..f.layout.len() {
            let b = f.layout[k];
            if !self.cfg.reachable(b) {
                clean::clear_block(f, b);
            }
        }
        let cfg = &self.cfg;
        f.layout.retain(|b| cfg.reachable(*b));
        self.repair.run(f);
        true
    }

    fn visit(&mut self, ctx: &Ctx, f: &mut Func, b: Block, uses: &mut Vec<u32>) {
        let t = f.term(b);
        let ti = *f.inst(t);
        if !matches!(ti.op, Op::CondBr | Op::Switch) || ti.op == Op::CondBr && ti.b == ti.c {
            return;
        }
        let mut preds: Vec<Block> = Vec::with_capacity(self.preds[b.ix()].len());
        for &p in &self.preds[b.ix()] {
            if !preds.contains(&p) {
                preds.push(p);
            }
        }
        if preds.len() < 2 || preds.len() > 40 {
            return;
        }
        // Small enough to copy?
        let mut v = f.first(b);
        let mut size = 0;
        while v != t {
            match f.op(v) {
                Op::Phi => {}
                Op::Alloca | Op::LandingPad | Op::Asm | Op::Fence | Op::CmpXchg | Op::AtomicRmw => return,
                Op::Call => {
                    let a = alias::call_attrs(ctx, f, v);
                    if a.any(FnAttr::RETURNS_TWICE | FnAttr::NORETURN) {
                        return;
                    }
                    size += 4;
                }
                Op::Intrin if !Intrinsic::from(f.inst(v).sub).is_pure() => size += 1,
                _ => size += 1,
            }
            if size > MOST {
                return;
            }
            v = f.next(v);
        }
        let mut known: Vec<(Block, Block)> = Vec::new();
        for &p in &preds {
            if matches!(f.op(f.term(p)), Op::IndirectBr | Op::Invoke) || p == b {
                continue;
            }
            if let Some(k) = self.outcome(ctx, f, ti.va(), b, p) {
                let to = if ti.op == Op::CondBr {
                    Block(if k != 0 { ti.b } else { ti.c })
                } else {
                    f.switch_cases(t).find(|c| c.0 == k).map_or(f.switch_default(t), |c| c.1)
                };
                if to != b {
                    known.push((p, to));
                }
            }
        }
        if known.is_empty() {
            return;
        }
        self.count += 1;
        // Every way is known: one of the targets keeps the block.
        let mut stays = None;
        if known.len() == preds.len() {
            let best = known.iter().map(|k| k.1).max_by_key(|t| (known.iter().filter(|k| k.1 == *t).count(), t.0)).unwrap();
            known.retain(|k| k.1 != best);
            stays = Some(best);
        }
        if !known.is_empty() && uses.is_empty() {
            *uses = f.use_counts();
        }
        while let Some(&(_, to)) = known.first() {
            let group: Vec<Block> = known.iter().filter(|k| k.1 == to).map(|k| k.0).collect();
            known.retain(|k| k.1 != to);
            self.copy(ctx, f, b, &group, to, uses);
        }
        if let Some(to) = stays {
            // Only one edge to it is kept.
            let mut kept = false;
            let mut out = Vec::new();
            f.each_succ(t, |s| {
                if s == to && !kept {
                    kept = true;
                } else {
                    out.push(s);
                }
            });
            for s in out {
                f.remove_phi_pred(s, b, false);
                if let Some(k) = self.preds[s.ix()].iter().position(|&p| p == b) {
                    self.preds[s.ix()].swap_remove(k);
                }
            }
            *f.inst_mut(t) = Inst::br(to);
        }
    }

    /// The paths from `group` to `b` get their own copy of it, which goes to `to`.
    fn copy(&mut self, ctx: &Ctx, f: &mut Func, b: Block, group: &[Block], to: Block, uses: &mut Vec<u32>) {
        let new = f.new_block();
        self.added.push((b, new));
        self.preds.push(Vec::new());
        if self.preds.len() < f.blocks.len() {
            self.preds.resize_with(f.blocks.len(), Vec::new);
        }
        let mut map: Vec<(Val, Val)> = Vec::new();
        let get = |map: &[(Val, Val)], v: Val| map.iter().find(|m| m.0 == v).map_or(v, |m| m.1);
        let t = f.term(b);
        f.push(new, Inst::br(to));
        let end = f.term(new);
        let mut v = f.first(b);
        let mut phis = Vec::new();
        while v != t {
            let i = *f.inst(v);
            if i.op == Op::Phi {
                let pairs: Vec<(Val, Block)> = f.phi_pairs(v).filter(|p| group.contains(&p.1)).collect();
                let x = if pairs.iter().all(|p| p.0 == pairs[0].0) {
                    pairs[0].0
                } else {
                    let p = f.phi(i.ty, &pairs);
                    f.insert_before(end, p)
                };
                // All the phis read their inputs at the same time.
                phis.push((v, x));
            } else {
                if !phis.is_empty() {
                    map.append(&mut phis);
                }
                // The same operation on what this path gives.
                let mut c = i;
                if matches!(i.op, Op::Call | Op::Intrin | Op::Asm | Op::AggConst) {
                    let n = i.b + (i.op == Op::Call) as u32;
                    let words: Vec<u32> = f.extra[i.a as usize..][..n as usize].to_vec();
                    c.a = f.add_extra(&words);
                }
                let x = f.detached(c);
                f.map_operands(x, |o| get(&map, o));
                let c = *f.inst(x);
                let pure = i.op.is_pure() || i.op == Op::Intrin;
                match if pure { self.simplify(ctx, f, c) } else { None } {
                    Some(s) => {
                        *f.inst_mut(x) = Inst::NOP;
                        map.push((v, s));
                    }
                    None => {
                        f.place_before(end, x);
                        map.push((v, x));
                    }
                }
            }
            v = f.next(v);
        }
        map.append(&mut phis);
        // The target sees one more predecessor.
        let mut v = f.first(to);
        while v.is_some() && f.op(v) == Op::Phi {
            let x = f.phi_from(v, b).unwrap();
            let x = get(&map, x);
            let ty = f.ty(v);
            let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
            pairs.push((x, new));
            *f.inst_mut(v) = f.phi(ty, &pairs);
            v = f.next(v);
        }
        self.preds[to.ix()].push(new);
        // Counts stay right, or too high.
        uses.resize(f.insts.len(), 0);
        for &(_, x) in &map {
            uses[x.ix()] += 1;
            if f.block_of(x) == new {
                f.each_operand(x, |o| uses[o.ix()] += 1);
            }
        }
        for &p in group {
            f.map_succs(f.term(p), |s| if s == b { new } else { s });
            f.remove_phi_pred(b, p, true);
            self.preds[b.ix()].retain(|&q| q != p);
            self.preds[new.ix()].push(p);
        }
        // What is used after the block now has two versions.
        let mut inside: Vec<(Val, u32)> = map.iter().map(|m| (m.0, 0)).collect();
        let mut v = f.first(b);
        while v.is_some() {
            if f.op(v) != Op::Phi {
                f.each_operand(v, |o| {
                    if let Some(x) = inside.iter_mut().find(|x| x.0 == o) {
                        x.1 += 1;
                    }
                });
            }
            v = f.next(v);
        }
        for (&(v, x), &(_, n)) in map.iter().zip(&inside) {
            if uses.get(v.ix()).is_none_or(|&u| u > n) {
                self.repair.add(f, v, new, x);
            }
        }
    }

    /// Once something was copied, a value may have two versions, and what computes it only shows one of them: nothing can be
    /// concluded from operands any more, except from constants.
    fn simplify(&self, ctx: &Ctx, f: &mut Func, i: Inst) -> Option<Val> {
        if self.repair.is_empty() { simplify::simplify(ctx, f, i) } else { fold::inst(ctx, f, &i) }
    }

    /// The value of the condition `c` of block `b` when coming from `p`.
    fn outcome(&self, ctx: &Ctx, f: &mut Func, c: Val, b: Block, p: Block) -> Option<u64> {
        let v = self.follow(ctx, f, c, b, p, 0)?;
        if let Some(k) = f.as_iconst(v) {
            return Some(k);
        }
        self.told(f, v, b, p)
    }

    /// `v` as seen from `p`: an instruction of `b` is computed with what the phis give there.
    fn follow(&self, ctx: &Ctx, f: &mut Func, v: Val, b: Block, p: Block, depth: u32) -> Option<Val> {
        let i = *f.inst(v);
        if i.op.is_global() || f.block_of(v) != b {
            return Some(v);
        }
        if i.op == Op::Phi {
            let x = f.phi_from(v, p)?;
            return (x != v).then_some(x);
        }
        if depth > 5 {
            return Some(v);
        }
        match i.op {
            Op::ICmp => {
                let (x, y) = (self.follow(ctx, f, i.va(), b, p, depth + 1)?, self.follow(ctx, f, i.vb(), b, p, depth + 1)?);
                let j = Inst { a: x.0, b: y.0, ..i };
                if let Some(r) = fold::inst(ctx, f, &j) {
                    return Some(r);
                }
                if let Some(r) = self.told_cmp(f, i.ipred(), x, y, b, p) {
                    return Some(f.iconst(Ty::I1, r as u64));
                }
                // Facts that do not depend on the path, on what comes from there.
                if x != i.va() || y != i.vb() {
                    if let Some(r) = self.simplify(ctx, f, j) {
                        return Some(r);
                    }
                }
                Some(v)
            }
            Op::Select => {
                let c = self.follow(ctx, f, i.va(), b, p, depth + 1)?;
                let k = f.as_iconst(c).or_else(|| self.told(f, c, b, p));
                match k {
                    Some(k) => self.follow(ctx, f, if k != 0 { i.vb() } else { i.vc() }, b, p, depth + 1),
                    None => {
                        let x = self.follow(ctx, f, i.vb(), b, p, depth + 1)?;
                        let y = self.follow(ctx, f, i.vc(), b, p, depth + 1)?;
                        Some(if x == y && f.op(x).is_const() { x } else { v })
                    }
                }
            }
            op if op.is_int_bin() || op.is_cast() => {
                let mut j = i;
                let x = self.follow(ctx, f, i.va(), b, p, depth + 1)?;
                j.a = x.0;
                if op.is_int_bin() {
                    j.b = self.follow(ctx, f, i.vb(), b, p, depth + 1)?.0;
                    // One known operand can be enough.
                    if i.ty == Ty::I1 {
                        for x in [j.va(), j.vb()] {
                            let k = f.as_iconst(x).or_else(|| self.told(f, x, b, p));
                            match (op, k) {
                                (Op::And, Some(0)) => return Some(f.iconst(Ty::I1, 0)),
                                (Op::Or, Some(1)) => return Some(f.iconst(Ty::I1, 1)),
                                (Op::And | Op::Or, Some(_)) => {
                                    let o = if x == j.va() { j.vb() } else { j.va() };
                                    return Some(o);
                                }
                                _ => {}
                            }
                        }
                    }
                }
                Some(fold::inst(ctx, f, &j).unwrap_or(v))
            }
            Op::Freeze => {
                let x = self.follow(ctx, f, i.va(), b, p, depth + 1)?;
                Some(if f.op(x) == Op::IConst { x } else { v })
            }
            _ => Some(v),
        }
    }

    /// Walks up from the edge `p -> b`, telling `g` what each branch on the way settled, until it answers.
    fn upward<T>(&self, f: &Func, b: Block, p: Block, mut g: impl FnMut(Told) -> Option<T>) -> Option<T> {
        let (mut to, mut from) = (b, p);
        for _ in 0..6 {
            let t = f.term(from);
            let i = *f.inst(t);
            match i.op {
                Op::CondBr if i.b != i.c => {
                    if let Some(r) = g(Told::Cond(i.va(), i.b == to.0)) {
                        return Some(r);
                    }
                }
                Op::Switch => {
                    let mut only = f.switch_cases(t).filter(|c| c.1 == to);
                    if let (Some(k), None) = (only.next(), only.next())
                        && f.switch_default(t) != to
                        && let Some(r) = g(Told::Is(i.va(), k.0))
                    {
                        return Some(r);
                    }
                }
                _ => {}
            }
            let [q] = self.preds[from.ix()][..] else { break };
            (to, from) = (from, q);
        }
        None
    }

    fn told(&self, f: &Func, v: Val, b: Block, p: Block) -> Option<u64> {
        let i = *f.inst(v);
        if i.op == Op::ICmp
            && let Some(r) = self.told_cmp(f, i.ipred(), i.va(), i.vb(), b, p)
        {
            return Some(r as u64);
        }
        self.upward(f, b, p, |t| match t {
            Told::Is(x, k) => (x == v).then_some(k),
            Told::Cond(c, truth) => {
                let mut r = None;
                conditions(f, c, truth, 0, &mut |c, truth| {
                    if c == v {
                        r = Some(truth as u64);
                    }
                    let i = f.inst(c);
                    if i.op == Op::ICmp && i.va() == v && i.ipred() == if truth { IPred::Eq } else { IPred::Ne } {
                        r = r.or(f.as_iconst(i.vb()));
                    }
                });
                r
            }
        })
    }

    fn told_cmp(&self, f: &Func, q: IPred, x: Val, y: Val, b: Block, p: Block) -> Option<bool> {
        let w = bits::width(f.ty(x));
        let k = f.as_iconst(y);
        let mut known = Bits::top(w.unwrap_or(64));
        self.upward(f, b, p, |t| match t {
            Told::Is(v, j) => (v == x).then(|| k.map(|k| q.eval(j, k, w.unwrap()))).flatten(),
            Told::Cond(c, truth) => {
                let mut r = None;
                conditions(f, c, truth, 0, &mut |c, truth| {
                    let i = f.inst(c);
                    if i.op != Op::ICmp || r.is_some() {
                        return;
                    }
                    let m = if truth { i.ipred() } else { i.ipred().inverse() };
                    if (i.va(), i.vb()) == (x, y) {
                        r = implied_by(m, q);
                    } else if (i.va(), i.vb()) == (y, x) {
                        r = implied_by(m.swapped(), q);
                    } else if i.va() == x
                        && let (Some(j), Some(k), Some(w)) = (f.as_iconst(i.vb()), k, w)
                    {
                        known = known.meet(Bits::from_cmp(m, j, w), w);
                        r = known.compare(q, &Bits::konst(k, w));
                    }
                });
                r
            }
        })
    }
}

/// Calls `g` with every test known true or false when `c` is `truth`.
pub(crate) fn conditions(f: &Func, c: Val, truth: bool, depth: u32, g: &mut dyn FnMut(Val, bool)) {
    g(c, truth);
    if depth > 4 {
        return;
    }
    if let Some(x) = simplify::as_not(f, c) {
        return conditions(f, x, !truth, depth + 1, g);
    }
    let i = f.inst(c);
    let both = match i.op {
        Op::And if truth => Some((i.va(), i.vb())),
        Op::Or if !truth => Some((i.va(), i.vb())),
        Op::Select if truth && f.as_iconst(i.vc()) == Some(0) => Some((i.va(), i.vb())),
        Op::Select if !truth && f.as_iconst(i.vb()) == Some(1) => Some((i.va(), i.vc())),
        _ => None,
    };
    if let Some((x, y)) = both
        && i.ty == Ty::I1
    {
        conditions(f, x, truth, depth + 1, g);
        conditions(f, y, truth, depth + 1, g);
    }
}
