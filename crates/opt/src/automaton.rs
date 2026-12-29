//! State machines: `for (;;) switch (state)` where each case says what the next state is. Between the end of a case and the switch there is only a
//! little code (read the next byte, look for the end): each known state gets its own copy of it, which jumps straight to its case. The state
//! is no longer looked up in a table, and the processor learns what follows each state instead of one jump for all.
use crate::{alias, clean, fold, ssa::Repair};
use zeus_ir::*;

/// Cases a switch must have.
const CASES: u32 = 3;
/// Instructions between the end of a case and the switch, blocks, and what all the copies may add.
const SIZE: usize = 40;
const BLOCKS: usize = 16;
const GROWTH: usize = 400;

#[derive(Default)]
pub struct Automaton {
    cfg: Cfg,
    repair: Repair,
}

/// What is known of the state on an edge that brings it.
#[derive(Copy, Clone)]
enum Way {
    Known(u64),
    /// (condition, state if it is true, state if not)
    Either(Val, u64, u64),
    Unknown,
}

/// The code that leads to a switch, and who enters it.
struct Region {
    blocks: Vec<Block>,
    /// The phi that carries the state in some of these blocks.
    web: Vec<(Block, Val)>,
    entries: Vec<(Block, Block, Way)>,
}

impl Automaton {
    /// True if something changed. Branches on constants are left for the others.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        let mut heads: Vec<Block> = Vec::new();
        for &b in &f.layout {
            let t = f.inst(f.term(b));
            if t.op == Op::Switch && t.b >= CASES && f.op(t.va()) == Op::Phi && heads.len() < 8 {
                heads.push(b);
            }
        }
        let mut changed = false;
        for s in heads {
            // One may have gone with the work on another.
            if !f.layout.contains(&s) || f.op(f.term(s)) != Op::Switch {
                continue;
            }
            self.cfg.compute(f);
            let dom = Dom::new(&self.cfg);
            if let Some(r) = self.region(ctx, f, &dom, s) {
                self.split(ctx, f, s, r);
                changed = true;
            }
        }
        changed
    }

    fn region(&self, ctx: &Ctx, f: &mut Func, dom: &Dom, s: Block) -> Option<Region> {
        let state = f.inst(f.term(s)).va();
        let ty = f.ty(state);
        // Blocks a case can lead to: the switch must be among them.
        let mut after = util::BitSet::new(f.blocks.len());
        let mut stack = vec![s];
        while let Some(b) = stack.pop() {
            for &n in self.cfg.succs(b) {
                if after.add(n.ix()) {
                    stack.push(n);
                }
            }
        }
        if !after.has(s.ix()) || !after.has(f.block_of(state).ix()) {
            return None;
        }
        let mut r = Region { blocks: vec![s], web: vec![(f.block_of(state), state)], entries: Vec::new() };
        let (mut k, mut size) = (0, 0);
        while k < r.blocks.len() {
            let b = r.blocks[k];
            k += 1;
            if b == f.entry() || f.addr_taken.contains(&b) || r.blocks.len() > BLOCKS || !matches!(f.op(f.term(b)), Op::Br | Op::CondBr | Op::Switch) {
                return None;
            }
            for v in f.block_insts(b) {
                size += match f.op(v) {
                    Op::Phi | Op::Br => 0,
                    Op::Alloca | Op::LandingPad | Op::Asm | Op::Fence | Op::CmpXchg | Op::AtomicRmw => return None,
                    Op::Call if alias::call_attrs(ctx, f, v).any(FnAttr::RETURNS_TWICE | FnAttr::NORETURN) => return None,
                    Op::Call => 4,
                    Op::Intrin if !Intrinsic::from(f.inst(v).sub).is_pure() => return None,
                    _ => 1,
                };
            }
            if size > SIZE {
                return None;
            }
            let carries = r.web.iter().find(|w| w.0 == b).map(|w| w.1);
            let mut preds = self.cfg.preds(b).to_vec();
            preds.sort_unstable();
            preds.dedup();
            for p in preds {
                if let Some(phi) = carries {
                    let x = f.phi_from(phi, p)?;
                    let from = f.block_of(x);
                    let way = if let Some(k) = f.as_iconst(x) {
                        Way::Known(k)
                    } else if f.op(x) == Op::Phi && dom.dominates(s, p) && !dom.dominates(s, from) {
                        // The state as the switch saw it.
                        self.case(f, dom, s, p).map_or(Way::Unknown, Way::Known)
                    } else if f.op(x) == Op::Phi && after.has(from.ix()) {
                        // Another phi carries it that far.
                        match r.web.iter().find(|w| w.0 == from) {
                            Some(w) if w.1 != x => return None,
                            Some(_) => {}
                            None => r.web.push((from, x)),
                        }
                        if p == s {
                            return None;
                        }
                        if !r.blocks.contains(&p) {
                            r.blocks.push(p);
                        }
                        continue;
                    } else if f.op(f.term(p)) == Op::Br
                        && let Some((c, x, y)) = either(ctx, f, x, 0)
                    {
                        Way::Either(c, f.as_iconst(x)?, f.as_iconst(y)?)
                    } else {
                        Way::Unknown
                    };
                    r.entries.push((p, b, way));
                } else {
                    if p == s {
                        return None;
                    }
                    if !r.blocks.contains(&p) {
                        r.blocks.push(p);
                    }
                }
            }
        }
        // A block found to carry the state after its predecessors were followed, or a known way that starts inside.
        if r.web.iter().any(|w| !r.blocks.contains(&w.0) || f.ty(w.1) != ty)
            || r.entries.iter().any(|e| r.blocks.contains(&e.0) && !matches!(e.2, Way::Unknown))
        {
            return None;
        }
        // Worth it when most cases say what comes next.
        let mut states: Vec<u64> = Vec::new();
        let (mut sure, mut not) = (0, 0);
        for e in r.entries.iter().filter(|e| after.has(e.0.ix())) {
            match e.2 {
                Way::Known(_) => sure += 1,
                Way::Either(..) => sure += 2,
                Way::Unknown if e.0 != s => not += 1,
                Way::Unknown => {}
            }
        }
        for e in &r.entries {
            match e.2 {
                Way::Known(k) => states.push(k),
                Way::Either(_, x, y) => states.extend([x, y]),
                Way::Unknown => {}
            }
        }
        states.sort_unstable();
        states.dedup();
        (sure >= 3 && sure > 2 * not && states.len() > 1 && states.len() * (size + 1) <= GROWTH).then_some(r)
    }

    /// The only value of the switch that leads to `b`.
    fn case(&self, f: &Func, dom: &Dom, s: Block, b: Block) -> Option<u64> {
        let mut c = b;
        while c != s && dom.idom[c.ix()] != s {
            c = dom.idom[c.ix()];
        }
        if c == s || self.cfg.preds(c) != [s] || f.switch_default(f.term(s)) == c {
            return None;
        }
        let mut to = f.switch_cases(f.term(s)).filter(|x| x.1 == c);
        let k = to.next()?.0;
        to.next().is_none().then_some(k)
    }

    fn split(&mut self, ctx: &Ctx, f: &mut Func, s: Block, r: Region) {
        let carries = |b: Block| r.web.iter().find(|w| w.0 == b).map(|w| w.1);
        // Two known states: a branch for each.
        let mut known: Vec<(u64, Block, Block)> = Vec::new();
        for &(p, to, way) in &r.entries {
            match way {
                Way::Known(k) => known.push((k, p, to)),
                Way::Unknown => {}
                Way::Either(c, x, y) => {
                    let n = f.new_block();
                    copy_count(f, p, n);
                    f.push(n, Inst::br(to));
                    let t = f.term(p);
                    *f.inst_mut(t) = Inst::cond_br(c, n, to);
                    let mut v = f.first(to);
                    while f.op(v) == Op::Phi {
                        let ty = f.ty(v);
                        let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
                        let old = f.phi_from(v, p).unwrap();
                        pairs.push((old, n));
                        if Some(v) == carries(to) {
                            let (x, y) = (f.iconst(ty, x), f.iconst(ty, y));
                            for q in &mut pairs {
                                if q.1 == n {
                                    q.0 = x;
                                } else if q.1 == p {
                                    q.0 = y;
                                }
                            }
                        }
                        *f.inst_mut(v) = f.phi(ty, &pairs);
                        v = f.next(v);
                    }
                    let at = f.layout.iter().position(|&b| b == p).unwrap();
                    f.layout.insert(at + 1, n);
                    known.extend([(x, n, to), (y, p, to)]);
                }
            }
        }
        known.sort_unstable();
        let mut states: Vec<u64> = known.iter().map(|k| k.0).collect();
        states.dedup();
        // Values read out of the block that makes them.
        let mut out = util::BitSet::new(f.insts.len());
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if f.op(v) == Op::Phi {
                    f.phi_pairs(v).for_each(|(o, _)| _ = out.add(o.ix()));
                } else {
                    f.each_operand(v, |o| {
                        if f.block_of(o) != b {
                            out.add(o.ix());
                        }
                    });
                }
            }
        }
        // From one block of the region to another, the state being carried or not changing.
        let inside = |p: Block, b: Block| r.blocks.contains(&b) && !r.entries.iter().any(|e| (e.0, e.1) == (p, b));
        let mut copies: Vec<Block> = Vec::new();
        for &state in &states {
            let first = f.blocks.len() as u32;
            for &b in &r.blocks {
                let n = f.new_block();
                copy_count(f, b, n);
                copies.push(n);
            }
            let twin = |b: Block| Block(first + r.blocks.iter().position(|&x| x == b).unwrap() as u32);
            for &b in &r.blocks {
                let n = twin(b);
                let mut map: Vec<(Val, Val)> = Vec::new();
                let get = |map: &[(Val, Val)], v: Val| map.iter().find(|m| m.0 == v).map_or(v, |m| m.1);
                let t = f.term(b);
                let mut v = f.first(b);
                while v != t {
                    let i = *f.inst(v);
                    let x = if Some(v) == carries(b) {
                        f.iconst(i.ty, state)
                    } else if i.op == Op::Phi {
                        // Values of other blocks keep their name: the repair finds which version arrives.
                        let mut pairs: Vec<(Val, Block)> = Vec::new();
                        for (x, p) in f.phi_pairs(v) {
                            if known.contains(&(state, p, b)) {
                                pairs.push((x, p));
                            } else if r.blocks.contains(&p) && inside(p, b) {
                                pairs.push((x, twin(p)));
                            }
                        }
                        if pairs.is_empty() {
                            f.poison(i.ty)
                        } else {
                            let p = f.phi(i.ty, &pairs);
                            f.push(n, p)
                        }
                    } else {
                        let mut c = i;
                        if matches!(i.op, Op::Call | Op::Intrin | Op::AggConst) {
                            let len = i.b + (i.op == Op::Call) as u32;
                            let words: Vec<u32> = f.extra[i.a as usize..][..len as usize].to_vec();
                            c.a = f.add_extra(&words);
                        }
                        let x = f.detached(c);
                        f.map_operands(x, |o| get(&map, o));
                        let c = *f.inst(x);
                        match if i.op.is_pure() { fold::inst(ctx, f, &c) } else { None } {
                            Some(k) => {
                                *f.inst_mut(x) = Inst::NOP;
                                k
                            }
                            None => {
                                f.place_last(n, x);
                                x
                            }
                        }
                    };
                    map.push((v, x));
                    if out.has(v.ix()) {
                        self.repair.add(f, v, n, x);
                    }
                    v = f.next(v);
                }
                // Where it goes.
                if b == s {
                    let to = f.switch_cases(t).find(|c| c.0 == state).map_or(f.switch_default(t), |c| c.1);
                    f.push(n, Inst::br(to));
                } else {
                    let i = *f.inst(t);
                    let i = if i.op == Op::Switch {
                        let cases: Vec<(u64, Block)> = f.switch_cases(t).collect();
                        let d = f.switch_default(t);
                        f.switch(i.va(), d, &cases)
                    } else {
                        i
                    };
                    let x = f.push(n, i);
                    f.map_operands(x, |o| get(&map, o));
                    f.map_succs(x, |to| if inside(b, to) { twin(to) } else { to });
                }
                let mut tos: Vec<Block> = Vec::new();
                f.each_succ(f.term(n), |to| {
                    if to.0 < first && !tos.contains(&to) {
                        tos.push(to);
                    }
                });
                for to in tos {
                    let mut v = f.first(to);
                    while f.op(v) == Op::Phi {
                        let ty = f.ty(v);
                        let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
                        let mut more: Vec<(Val, Block)> = pairs.iter().filter(|p| p.1 == b).map(|p| (get(&map, p.0), n)).collect();
                        if b == s {
                            more.truncate(1);
                        }
                        pairs.append(&mut more);
                        *f.inst_mut(v) = f.phi(ty, &pairs);
                        v = f.next(v);
                    }
                }
            }
            for &(_, p, to) in known.iter().filter(|k| k.0 == state) {
                let n = twin(to);
                let t = f.term(p);
                f.map_succs(t, |x| if x == to { n } else { x });
                f.remove_phi_pred(to, p, true);
            }
        }
        let at = f.layout.iter().position(|&b| b == s).unwrap();
        f.layout.splice(at + 1..at + 1, copies);
        // What nobody reaches must not count as a way in, but the repair still wants to know the types of its values.
        self.cfg.compute(f);
        let gone: Vec<Block> = f.layout.iter().copied().filter(|&b| !self.cfg.reachable(b)).collect();
        for &b in &gone {
            let mut tos = Vec::new();
            f.each_succ(f.term(b), |x| tos.push(x));
            tos.into_iter().for_each(|x| f.remove_phi_pred(x, b, true));
        }
        let cfg = &self.cfg;
        f.layout.retain(|b| cfg.reachable(*b));
        self.repair.run(f);
        gone.into_iter().for_each(|b| clean::clear_block(f, b));
        if !f.counts.is_empty() {
            f.counts.resize(f.blocks.len(), 0);
        }
    }
}

fn copy_count(f: &mut Func, from: Block, to: Block) {
    if let Some(&n) = f.counts.get(from.ix()) {
        f.set_count(to, n);
    }
}

/// Is `v` one of two constants, chosen by one bit? (bit, constant when it is set, when it is not)
fn either(ctx: &Ctx, f: &mut Func, v: Val, depth: u32) -> Option<(Val, Val, Val)> {
    let i = *f.inst(v);
    if depth > 6 || i.op.is_const() {
        return None;
    }
    match i.op {
        Op::Select if f.op(i.vb()) == Op::IConst && f.op(i.vc()) == Op::IConst => Some((i.va(), i.vb(), i.vc())),
        op if op.is_int_bin() || matches!(op, Op::ZExt | Op::SExt | Op::Trunc) => {
            let second = op.is_int_bin() && f.op(i.va()) == Op::IConst;
            if op.is_int_bin() && !second && f.op(i.vb()) != Op::IConst {
                return None;
            }
            let (c, x, y) = either(ctx, f, if second { i.vb() } else { i.va() }, depth + 1)?;
            let mut with = |k: Val| {
                let j = if second { Inst { b: k.0, ..i } } else { Inst { a: k.0, ..i } };
                fold::inst(ctx, f, &j).filter(|&r| f.op(r) == Op::IConst)
            };
            Some((c, with(x)?, with(y)?))
        }
        _ if i.ty == Ty::I1 => {
            let (x, y) = (f.iconst(Ty::I1, 1), f.iconst(Ty::I1, 0));
            Some((v, x, y))
        }
        _ => None,
    }
}
