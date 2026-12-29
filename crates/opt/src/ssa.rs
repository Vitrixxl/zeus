//! SSA form: where phis are needed, and rebuilding it for values that got several definitions.
use zeus_ir::*;

const NONE: u32 = u32::MAX;

/// What a block does with a variable, in the order of the code.
#[derive(Copy, Clone)]
pub struct Event {
    pub block: Block,
    /// Needs the value from before.
    pub reads: bool,
    /// Gives a new value.
    pub writes: bool,
}

/// Dominance frontiers.
#[derive(Default)]
struct Frontier {
    at: Vec<u32>,
    list: Vec<Block>,
    last: Vec<u32>,
}

/// Finds where variables need phis: only where they are live.
#[derive(Default)]
pub struct Placer {
    frontier: Frontier,
    def: Vec<u32>,
    live: Vec<u32>,
    has: Vec<u32>,
    work: Vec<Block>,
    queue: Vec<Block>,
    found: Vec<Block>,
}

impl Placer {
    /// `events[at[v]..at[v + 1]]` are those of variable `v`. Adds (block, variable) to `out`, sorted.
    pub fn place(&mut self, f: &Func, cfg: &Cfg, dom: &Dom, events: &[Event], at: &[u32], out: &mut Vec<(Block, u32)>) {
        let nb = f.blocks.len();
        // Stamps instead of sets: one per variable.
        for v in [&mut self.def, &mut self.live, &mut self.has] {
            v.clear();
            v.resize(nb, 0);
        }
        let mut ready = false;
        for v in 0..at.len() - 1 {
            let ev = &events[at[v] as usize..at[v + 1] as usize];
            if ev.is_empty() {
                continue;
            }
            let id = v as u32 + 1;
            // Reads of a value that comes from another block?
            self.work.clear();
            let mut defs = false;
            for e in ev {
                let b = e.block.ix();
                if e.reads && self.def[b] != id && self.live[b] != id {
                    self.live[b] = id;
                    self.work.push(e.block);
                }
                if e.writes {
                    self.def[b] = id;
                    defs = true;
                }
            }
            if self.work.is_empty() || !defs {
                continue;
            }
            if !ready {
                self.frontier.compute(f, cfg, dom);
                ready = true;
            }
            // Iterated frontier of the definitions.
            self.found.clear();
            self.queue.clear();
            let mut last = Block::NONE;
            for e in ev {
                if e.writes && e.block != last {
                    last = e.block;
                    self.queue.push(e.block);
                }
            }
            while let Some(b) = self.queue.pop() {
                for &j in self.frontier.of(b) {
                    if self.has[j.ix()] != id {
                        self.has[j.ix()] = id;
                        self.found.push(j);
                        if self.def[j.ix()] != id {
                            self.queue.push(j);
                        }
                    }
                }
            }
            if self.found.is_empty() {
                continue;
            }
            // Where the value is needed.
            while let Some(b) = self.work.pop() {
                for &q in cfg.preds(b) {
                    if self.live[q.ix()] != id && self.def[q.ix()] != id {
                        self.live[q.ix()] = id;
                        self.work.push(q);
                    }
                }
            }
            for &b in &self.found {
                if self.live[b.ix()] == id {
                    out.push((b, v as u32));
                }
            }
        }
        out.sort_unstable();
    }
}

impl Frontier {
    fn compute(&mut self, f: &Func, cfg: &Cfg, dom: &Dom) {
        let n = f.blocks.len();
        let Frontier { at, list, last } = self;
        at.clear();
        at.resize(n + 2, 0);
        let mut walk = |go: &mut dyn FnMut(Block, Block)| {
            last.clear();
            last.resize(n, NONE);
            for &b in &cfg.rpo {
                if cfg.preds(b).len() < 2 {
                    continue;
                }
                let stop = dom.idom[b.ix()];
                for &p in cfg.preds(b) {
                    let mut r = p;
                    while r != stop && last[r.ix()] != b.0 {
                        last[r.ix()] = b.0;
                        go(r, b);
                        r = dom.idom[r.ix()];
                    }
                }
            }
        };
        walk(&mut |r, _| at[r.ix() + 2] += 1);
        for i in 2..n + 2 {
            at[i] += at[i - 1];
        }
        list.clear();
        list.resize(at[n + 1] as usize, Block::NONE);
        walk(&mut |r, b| {
            let at = &mut at[r.ix() + 1];
            list[*at as usize] = b;
            *at += 1;
        });
    }
    fn of(&self, b: Block) -> &[Block] {
        &self.list[self.at[b.ix()] as usize..self.at[b.ix() + 1] as usize]
    }
}

/// Values that have copies: SSA form is rebuilt for their uses.
#[derive(Default)]
pub struct Repair {
    placer: Placer,
    /// (original value, block, its copy, available at the end of that block)
    copies: Vec<(Val, Block, Val)>,
    /// The type of each: the original may be gone by the time of [`Repair::run`], with its block.
    types: Vec<Ty>,
    var: Vec<u32>,
}

impl Repair {
    /// `copy`, in block `b`, stands for `v` for what follows `b`.
    pub fn add(&mut self, f: &Func, v: Val, b: Block, copy: Val) {
        self.copies.push((v, b, copy));
        self.types.push(f.ty(v));
    }
    pub fn is_empty(&self) -> bool {
        self.copies.is_empty()
    }

    /// Rewrites the uses of all the values that got copies. The graph must have no unreachable block.
    pub fn run(&mut self, f: &mut Func) {
        if self.copies.is_empty() {
            return;
        }
        let cfg = Cfg::new(f);
        let dom = Dom::new(&cfg);
        self.var.clear();
        self.var.resize(f.insts.len(), NONE);
        let mut vars: Vec<Val> = Vec::new();
        let mut types: Vec<Ty> = Vec::new();
        for (&(v, b, _), &ty) in self.copies.iter().zip(&self.types) {
            if self.var[v.ix()] == NONE && cfg.reachable(b) {
                self.var[v.ix()] = vars.len() as u32;
                vars.push(v);
                types.push(ty);
            }
        }
        // Events in the order of the code: the copies and the originals as writes, all other mentions as reads.
        let mut list: Vec<(u32, u32, Event)> = Vec::new();
        for (n, &b) in cfg.rpo.iter().enumerate() {
            let mut v = f.first(b);
            while v.is_some() {
                if f.op(v) == Op::Phi {
                    for (o, p) in f.phi_pairs(v) {
                        let x = self.var[o.ix()];
                        // Read at the end of the predecessor: after everything there.
                        if x != NONE && f.block_of(o) != p && !self.copies.iter().any(|c| c.0 == o && c.1 == p) {
                            list.push((x, cfg.order[p.ix()] * 2 + 1, Event { block: p, reads: true, writes: false }));
                        }
                    }
                } else {
                    f.each_operand(v, |o| {
                        let x = self.var[o.ix()];
                        if x != NONE && f.block_of(o) != b {
                            list.push((x, n as u32 * 2, Event { block: b, reads: true, writes: false }));
                        }
                    });
                }
                v = f.next(v);
            }
        }
        for (k, &v) in vars.iter().enumerate() {
            let b = f.block_of(v);
            if !b.is_none() && cfg.reachable(b) {
                list.push((k as u32, cfg.order[b.ix()] * 2, Event { block: b, reads: false, writes: true }));
            }
        }
        for &(v, b, c) in &self.copies {
            if cfg.reachable(b) {
                // The copy can be another value that has copies.
                let x = self.var[c.ix()];
                if x != NONE && f.block_of(c) != b {
                    list.push((x, cfg.order[b.ix()] * 2, Event { block: b, reads: true, writes: false }));
                }
                list.push((self.var[v.ix()], cfg.order[b.ix()] * 2, Event { block: b, reads: false, writes: true }));
            }
        }
        // A read in a block that also has a copy comes first only if it needs the value from before; the copy was made for
        // the block, whose own uses name it already.
        list.sort_by_key(|e| (e.0, e.1, e.2.reads));
        let mut at = vec![0u32; vars.len() + 1];
        for e in &list {
            at[e.0 as usize + 1] += 1;
        }
        for k in 0..vars.len() {
            at[k + 1] += at[k];
        }
        let events: Vec<Event> = list.iter().map(|e| e.2).collect();
        let mut places = Vec::new();
        self.placer.place(f, &cfg, &dom, &events, &at, &mut places);
        let mut phi_at = vec![0u32; f.blocks.len() + 1];
        for p in &places {
            phi_at[p.0.ix() + 1] += 1;
        }
        for b in 0..f.blocks.len() {
            phi_at[b + 1] += phi_at[b];
        }
        let mut phis = Vec::with_capacity(places.len());
        for &(b, x) in &places {
            let a = f.extra.len() as u32;
            let n = cfg.preds(b).len();
            f.extra.resize(f.extra.len() + 2 * n, NONE);
            let i = Inst::new(Op::Phi, types[x as usize], a, 0, 0);
            let first = f.first(b);
            phis.push(f.insert_before(first, i));
        }
        // Definitions by block.
        let mut defs: Vec<(Block, u32, Val)> = Vec::new();
        for (k, &v) in vars.iter().enumerate() {
            defs.push((f.block_of(v), k as u32, v));
        }
        defs.extend(self.copies.iter().filter(|c| cfg.reachable(c.1)).map(|&(v, b, c)| (b, self.var[v.ix()], c)));
        defs.sort_by_key(|d| (d.0, d.1));
        let mut cur: Vec<Val> = types.iter().map(|&t| f.poison(t)).collect();
        let mut undo: Vec<(u32, Val)> = Vec::new();
        let mut depth: Vec<(Block, usize)> = Vec::new();
        for &b in &dom.preorder {
            while let Some(&(d, mark)) = depth.last() {
                if d == dom.idom[b.ix()] && d != b {
                    break;
                }
                for (x, v) in undo.drain(mark..).rev() {
                    cur[x as usize] = v;
                }
                depth.pop();
            }
            depth.push((b, undo.len()));
            for k in phi_at[b.ix()]..phi_at[b.ix() + 1] {
                let x = places[k as usize].1;
                undo.push((x, std::mem::replace(&mut cur[x as usize], phis[k as usize])));
            }
            let mut v = f.first(b);
            while v.is_some() {
                if f.op(v) != Op::Phi {
                    let var = &self.var;
                    let mut hit = false;
                    f.each_operand(v, |o| hit |= var.get(o.ix()).is_some_and(|&x| x != NONE));
                    if hit {
                        let links: Vec<bool> = {
                            let mut l = Vec::new();
                            f.each_operand(v, |o| l.push(f.block_of(o) == b));
                            l
                        };
                        let mut k = 0;
                        f.map_operands(v, |o| {
                            k += 1;
                            match var.get(o.ix()) {
                                Some(&x) if x != NONE && !links[k - 1] => cur[x as usize],
                                _ => o,
                            }
                        });
                    }
                }
                v = f.next(v);
            }
            // From here on, what this block defines.
            let at = defs.partition_point(|d| d.0 < b);
            for d in defs[at..].iter().take_while(|d| d.0 == b) {
                let x = self.var.get(d.2.ix()).copied().unwrap_or(NONE);
                let new = if x != NONE && f.block_of(d.2) != b { cur[x as usize] } else { d.2 };
                undo.push((d.1, std::mem::replace(&mut cur[d.1 as usize], new)));
            }
            for &s in cfg.succs(b) {
                // One entry per edge: the last loop fills the new phis; the old ones are renamed here.
                let mut v = f.first(s);
                while v.is_some() && f.op(v) == Op::Phi {
                    let i = *f.inst(v);
                    for k in 0..i.b as usize {
                        let at = i.a as usize + 2 * k;
                        if f.extra[at + 1] == b.0
                            && let Some(&x) = self.var.get(f.extra[at] as usize)
                            && x != NONE
                        {
                            f.extra[at] = cur[x as usize].0;
                        }
                    }
                    v = f.next(v);
                }
                for k in phi_at[s.ix()]..phi_at[s.ix() + 1] {
                    let v = phis[k as usize];
                    let i = f.inst_mut(v);
                    let at = (i.a + 2 * i.b) as usize;
                    i.b += 1;
                    f.extra[at] = cur[places[k as usize].1 as usize].0;
                    f.extra[at + 1] = b.0;
                }
            }
        }
        self.copies.clear();
        self.types.clear();
    }
}
