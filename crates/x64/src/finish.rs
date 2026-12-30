//! From virtual to physical registers: rewrites the instructions, adds the copies that two-address forms, cut live ranges and
//! block edges need.
use crate::check::Ev;
use crate::color::{Color, NOWHERE, SLOT};
use crate::live::{Live, NONE, edge_args};
use crate::mir::*;
use crate::spill::Spill;
use zeus_obj::{MemKind, Size, V};

/// A block of the final code.
#[derive(Copy, Clone, Debug)]
pub struct FBlock {
    pub first: u32,
    pub end: u32,
    pub term: Term,
    /// Targets (final blocks) of Jmp, If, IfOeq, Invoke.
    pub to: [u32; 2],
    /// Probability of the first one.
    pub prob: f32,
    pub freq: f32,
    /// Exception action if it is a landing pad.
    pub pad: Option<u32>,
    pub ir: u32,
    /// Callee-saved registers that hold a value somewhere in it, used there or only passing through.
    pub keeps: Mask,
}

#[derive(Copy, Clone, Debug)]
struct Mv {
    to: R,
    from: R,
    /// log2 of the bytes, and class.
    size: u8,
    xmm: bool,
}

/// Final code, before layout. The first blocks have the numbers of the [`MFunc`]; those made for edges follow.
#[derive(Default)]
pub struct Fin {
    pub insts: Vec<MInst>,
    pub blocks: Vec<FBlock>,
    /// The final block each edge leads to.
    pub edge_to: Vec<u32>,
    /// Blocks that nothing reaches any more: not to be written.
    pub dead: Vec<bool>,
    /// The vreg that names the slot of each one, and those whose slot is used.
    pub home: Vec<u32>,
    pub slots: Vec<bool>,
    /// A place to save a register for a moment.
    pub scratch_slot: bool,
    /// For the checker: what each part of the code is, when `traced`; the block of each event; edges whose phis are named by an event.
    pub traced: bool,
    pub trace: Vec<(u32, Ev)>,
    pub trace_block: Vec<u32>,
    pub edge_late: Vec<bool>,
    block: u32,
    /// Registers that can be written without the caller noticing.
    pub usable: Mask,
    /// Blocks added around the frame: source, block, probability.
    pub wrapped: Vec<(u32, u32, f32)>,
    inline: Vec<(u32, Mv)>,
    moves: Vec<Mv>,
    pending: Vec<Mv>,
}

struct Cx<'a> {
    m: &'a MFunc,
    l: &'a Live,
    s: Option<&'a Spill>,
    c: &'a Color,
}

impl Cx<'_> {
    /// Does anyone read, from a register, what is written in `r` at the point `p` of block `b`?
    fn read_later(&self, b: usize, r: R, p: u32) -> bool {
        let (m, v) = (self.m, r.v());
        if self.l.ranges_of(v).any(|x| x.s <= p && x.e > p + 1) {
            return true;
        }
        // At the end of a block: by what comes after it.
        p + 1 == 2 * m.blocks[b].end
            && m.succs(b).iter().any(|e| {
                let at = 2 * m.blocks[e.to as usize].first;
                edge_args(m, e).contains(&r) || self.l.ranges_of(v).any(|x| x.s <= at && x.e > at)
            })
    }
    fn slot(&self, v: usize) -> R {
        R::slot_of(self.s.map_or(v, |s| s.home[v] as usize))
    }
    fn reg(&self, v: usize, p: u32) -> R {
        match self.c.at(v, p) {
            SLOT => self.slot(v),
            NOWHERE => R::NONE,
            r => R::phys(r),
        }
    }
    fn mv(&self, v: usize, to: R, from: R) -> Mv {
        let i = self.m.vregs[v];
        Mv { to, from, size: i.size, xmm: i.xmm }
    }
    /// What to do when control goes through an edge.
    fn edge_moves(&self, n: usize, out: &mut Vec<Mv>) {
        out.clear();
        let e = &self.m.edges[n];
        let (from, to) = (e.from as usize, e.to as usize);
        let pe = 2 * self.m.blocks[from].end - 1;
        let bs = 2 * self.m.blocks[to].first;
        // Where a value is at the end of the source.
        let at_end = |v: usize| {
            if self.s.is_some_and(|s| !s.exit.of(from).contains(&(v as u32))) {
                let rem = self.m.vregs[v].remat;
                return if rem != 0 { R::remat(rem - 1) } else { self.slot(v) };
            }
            self.reg(v, pe)
        };
        if let Some(s) = self.s {
            let a = s.edge_stores.partition_point(|x| x.0 < n as u32);
            for &(_, v) in s.edge_stores[a..].iter().take_while(|x| x.0 == n as u32) {
                out.push(self.mv(v as usize, self.slot(v as usize), at_end(v as usize)));
            }
            for &v in s.entry.of(to) {
                if self.l.def_block[v as usize] != to as u32 {
                    let (d, f) = (self.reg(v as usize, bs), at_end(v as usize));
                    if d != f && d.is_some() {
                        out.push(self.mv(v as usize, d, f));
                    }
                }
            }
        } else {
            for &v in &self.c.split {
                if self.l.is_live_in(to, v as usize) {
                    let (d, f) = (self.reg(v as usize, bs), self.reg(v as usize, pe));
                    if d != f && d.is_some() {
                        out.push(self.mv(v as usize, d, f));
                    }
                }
            }
        }
        let (p0, p1) = self.m.blocks[to].phis;
        for (&p, &a) in self.m.phis[p0 as usize..p1 as usize].iter().zip(edge_args(self.m, e)) {
            let in_mem = self.s.is_some_and(|s| s.mem_phi[p.v()]);
            let both = self.s.is_some_and(|s| s.both[p.v()]);
            if a.is_none() || self.l.head[p.v()] == NONE && !in_mem && !both {
                continue;
            }
            let f = if a.is_v() { at_end(a.v()) } else { a };
            if in_mem || both {
                // (In the slot already, even if a register has it too.)
                let d = self.slot(p.v());
                let there = a.is_v() && self.slot(a.v()) == d && self.s.is_some_and(|s| s.stored(a.v()));
                if !there && d != f {
                    out.push(self.mv(p.v(), d, f));
                }
            }
            // (Nothing may read the register before the value leaves it.)
            if !in_mem && self.s.is_none_or(|s| s.entry.of(to).contains(&(p.v() as u32))) {
                let d = self.reg(p.v(), bs);
                if d != f && d.is_some() {
                    out.push(self.mv(p.v(), d, f));
                }
            }
        }
    }
}

impl Cx<'_> {
    /// Copies that both edges out of a branch make, when nothing prevents them from being made before it.
    fn common(&self, b: usize, out: &mut Vec<Mv>) -> bool {
        out.clear();
        let bl = &self.m.blocks[b];
        let (s0, s1) = bl.succs;
        if !matches!(bl.term, Term::If(_) | Term::IfOeq) || s1 - s0 != 2 || self.m.edges[s0 as usize].to == self.m.edges[s0 as usize + 1].to {
            return false;
        }
        self.edge_moves(s0 as usize, out);
        if out.is_empty() {
            return false;
        }
        let mut other = Vec::new();
        self.edge_moves(s0 as usize + 1, &mut other);
        // Only into registers, and none that a copy left on one side still reads.
        let same = |a: &Mv, b: &Mv| a.to == b.to && a.from == b.from && a.size == b.size;
        let keep: Vec<Mv> = out.iter().filter(|v| v.to.is_p() && other.iter().any(|o| same(v, o))).copied().collect();
        let rest = |l: &[Mv]| l.iter().filter(|v| !keep.iter().any(|k| same(k, v))).copied().collect::<Vec<_>>();
        let (r0, r1) = (rest(out), rest(&other));
        let clash = r0.iter().chain(&r1).any(|v| keep.iter().any(|k| k.to == v.from));
        *out = keep;
        if clash {
            out.clear();
        }
        !out.is_empty()
    }
    fn drop_common(&self, e: u32, moves: &mut Vec<Mv>) {
        if moves.is_empty() {
            return;
        }
        let mut done = Vec::new();
        if self.common(self.m.edges[e as usize].from as usize, &mut done) {
            moves.retain(|v| !done.iter().any(|d| d.to == v.to && d.from == v.from));
        }
    }
}

/// Load of a slot whose value may be narrower than the register wants: a 32-bit one is zero-extended.
fn slot_read(m: &MFunc, d: R, mv: &Mv, slot: usize) -> MInst {
    let size = mv.size.min(m.vregs[slot].size);
    slot_load(d, &Mv { size, ..*mv }, slot)
}
/// Load of a slot, or store.
fn slot_load(d: R, mv: &Mv, slot: usize) -> MInst {
    let mem = Addr::base(R::SLOT, slot as i32);
    match (mv.xmm, mv.size) {
        (false, 3) => MInst::new(O::LD, Size::Q).d(d).mem(mem),
        (false, _) => MInst::new(O::LD, Size::D).d(d).mem(mem),
        (true, 2) => MInst::new(O::v(Shape::V2, V::Movss), Size::D).d(d).mem(mem),
        (true, 3) => MInst::new(O::v(Shape::V2, V::Movsd), Size::Q).d(d).mem(mem),
        (true, 4) => MInst::new(O::v(Shape::V2, V::Movaps), Size::Q).d(d).mem(mem),
        (true, _) => MInst::new(O::v(Shape::V2, V::Movups), Size::Q).d(d).mem(mem).fl(MFl::Y),
    }
}
fn slot_store(a: R, mv: &Mv, slot: usize) -> MInst {
    let mem = Addr::base(R::SLOT, slot as i32);
    match (mv.xmm, mv.size) {
        (false, 3) => MInst::new(O::ST, Size::Q).a(a).mem(mem),
        (false, _) => MInst::new(O::ST, Size::D).a(a).mem(mem),
        (true, 2) => MInst::new(O::v(Shape::Store, V::Movss), Size::D).a(a).mem(mem),
        (true, 3) => MInst::new(O::v(Shape::Store, V::Movsd), Size::Q).a(a).mem(mem),
        (true, 4) => MInst::new(O::v(Shape::Store, V::Movaps), Size::Q).a(a).mem(mem),
        (true, _) => MInst::new(O::v(Shape::Store, V::Movups), Size::Q).a(a).mem(mem).fl(MFl::Y),
    }
}
fn reg_copy(d: R, a: R, mv: &Mv) -> MInst {
    if mv.xmm {
        let c = MInst::new(O::v(Shape::V2, V::Movaps), Size::Q).d(d).b(a);
        if mv.size == 5 { c.fl(MFl::Y) } else { c }
    } else {
        MInst::new(O::COPY, if mv.size == 3 { Size::Q } else { Size::D }).d(d).a(a)
    }
}

impl Fin {
    fn note(&mut self, e: Ev) {
        if self.traced {
            self.trace.push((self.insts.len() as u32, e));
            self.trace_block.push(self.block);
        }
    }
    fn note_slot(&mut self, r: R) {
        if let Some(v) = r.as_slot() {
            self.slots[v] = true;
        }
    }

    /// Emits a set of simultaneous copies between registers, slots and constants. `free`: registers with nothing in them, before
    /// and after.
    fn parallel(&mut self, m: &MFunc, moves: &mut Vec<Mv>, mut free: Mask) {
        moves.retain(|v| v.to != v.from);
        if moves.is_empty() {
            return;
        }
        // Only registers that this function may destroy.
        free &= self.usable;
        for v in moves.iter() {
            self.note_slot(v.to);
            self.note_slot(v.from);
            for r in [v.to, v.from] {
                if r.is_p() {
                    free &= !r.bit();
                }
            }
        }
        let mut pending = std::mem::take(&mut self.pending);
        pending.clear();
        pending.append(moves);
        // Stores first, they free registers; then copies; loads and constants last.
        pending.sort_by_key(|v| match (v.to.is_p(), v.from.is_p()) {
            (false, true) => 0,
            (true, true) => 1,
            (false, false) => 2,
            _ => 3 + v.from.as_remat().is_some() as u8,
        });
        while !pending.is_empty() {
            // Those whose target nobody still has to read.
            let mut k = 0;
            let mut stuck = true;
            while k < pending.len() {
                let v = pending[k];
                if pending.iter().any(|o| o.from == v.to) {
                    k += 1;
                    continue;
                }
                self.one_move(m, &v, free);
                pending.remove(k);
                stuck = false;
            }
            if stuck {
                self.break_cycle(m, &mut pending, &mut free);
            }
        }
        self.pending = pending;
    }
    fn one_move(&mut self, m: &MFunc, v: &Mv, free: Mask) {
        if v.to.is_p() {
            if v.from.is_p() {
                self.insts.push(reg_copy(v.to, v.from, v));
            } else {
                self.load_place(m, v.to, v);
            }
            return;
        }
        let s = v.to.as_slot().unwrap();
        if v.from.is_p() {
            self.insts.push(slot_store(v.from, v, s));
            return;
        }
        // A constant that fits in the store.
        if let Some(n) = v.from.as_remat()
            && !v.xmm
            && m.remat[n].op == O::MOVI
            && let x = m.remat[n].imm64()
            && (v.size < 3 || x as i32 as i64 as u64 == x)
        {
            self.note(Ev::Remat(n as u32));
            self.insts.push(MInst::new(O::ST, if v.size == 3 { Size::Q } else { Size::D }).i(x as i32).mem(Addr::base(R::SLOT, s as i32)));
            return;
        }
        // Memory to memory, through a free register or one that is put aside for a moment.
        let class = if v.xmm { XMMS } else { GPRS };
        if free & class != 0 {
            let t = R::phys((free & class).trailing_zeros() as u8);
            self.load_place(m, t, v);
            self.insts.push(slot_store(t, v, s));
            return;
        }
        let t = R::phys(if v.xmm { 31 } else { 0 });
        let keep = Mv { to: t, from: t, size: if !v.xmm { 3 } else if m.ymm { 5 } else { 4 }, xmm: v.xmm };
        let aside = self.scratch(m, 1);
        self.insts.push(slot_store(t, &keep, aside));
        self.load_place(m, t, v);
        self.insts.push(slot_store(t, v, s));
        self.insts.push(slot_load(t, &keep, aside));
    }
    /// Puts the value of a slot or a constant in a register.
    fn load_place(&mut self, m: &MFunc, d: R, v: &Mv) {
        if let Some(n) = v.from.as_remat() {
            self.note(Ev::Remat(n as u32));
            self.insts.push(m.remat[n].d(d));
            return;
        }
        let x = v.from.as_slot().unwrap();
        // (One put aside by `break_cycle` holds the whole value.)
        self.insts.push(if x < m.vregs.len() { slot_read(m, d, v, x) } else { slot_load(d, v, x) });
    }
    /// One of the two places kept for these copies, past the slots of the values.
    fn scratch(&mut self, m: &MFunc, n: usize) -> usize {
        self.scratch_slot = true;
        m.vregs.len() + n
    }
    /// Every copy left waits for another one: puts one source elsewhere.
    fn break_cycle(&mut self, m: &MFunc, pending: &mut Vec<Mv>, free: &mut Mask) {
        // Between registers if there is one.
        let v = *pending.iter().find(|v| v.from.is_p()).unwrap_or(&pending[0]);
        let class = if v.xmm { XMMS } else { GPRS };
        let old = v.from;
        let size = pending.iter().filter(|o| o.from == old).map(|o| o.size).max().unwrap();
        let whole = Mv { size, ..v };
        if *free & class != 0 {
            let t = R::phys((*free & class).trailing_zeros() as u8);
            *free &= !t.bit();
            if old.is_p() { self.insts.push(reg_copy(t, old, &whole)) } else { self.load_place(m, t, &whole) }
            pending.iter_mut().filter(|o| o.from == old).for_each(|o| o.from = t);
            return;
        }
        if !v.xmm && old.is_p() && v.to.is_p() {
            // The two registers exchange: whoever wanted either now finds it in the other.
            self.insts.push(MInst::new(O::XCHG, Size::Q).d(v.to).a(v.to).b(old));
            for o in pending.iter_mut() {
                if o.from == v.to {
                    o.from = old;
                } else if o.from == old {
                    o.from = v.to;
                }
            }
            pending.retain(|o| o.to != o.from);
            return;
        }
        let aside = self.scratch(m, 0);
        self.one_move(m, &Mv { to: R::slot_of(aside), ..whole }, *free);
        pending.iter_mut().filter(|o| o.from == old).for_each(|o| o.from = R::slot_of(aside));
    }

    pub fn run(&mut self, m: &MFunc, l: &Live, s: Option<&Spill>, c: &Color) {
        self.insts.clear();
        self.blocks.clear();
        self.slots.clear();
        self.slots.resize(m.vregs.len() + 2, false);
        self.home.clear();
        match s {
            Some(s) => self.home.extend_from_slice(&s.home),
            None => self.home.extend(0..m.vregs.len() as u32),
        }
        self.scratch_slot = false;
        self.usable = !m.kept | c.saved;
        self.trace.clear();
        self.trace_block.clear();
        self.edge_late.clear();
        self.edge_late.resize(m.edges.len(), false);
        self.wrapped.clear();
        self.edge_to.clear();
        self.edge_to.extend(m.edges.iter().map(|e| e.to));
        let cx = Cx { m, l, s, c };
        // Moves inside blocks, where the pieces of a cut range meet.
        let mut inline = std::mem::take(&mut self.inline);
        inline.clear();
        for &v in &c.split {
            for w in c.pieces_of(v as usize).windows(2) {
                if w[0].e == w[1].s && w[0].reg != w[1].reg {
                    let p = w[1].s;
                    let b = m.blocks.partition_point(|b| 2 * b.end <= p);
                    if 2 * m.blocks[b].first != p {
                        let loc = |r: u8| if r == SLOT { cx.slot(v as usize) } else { R::phys(r) };
                        inline.push((p, cx.mv(v as usize, loc(w[1].reg), loc(w[0].reg))));
                    }
                }
            }
        }
        inline.sort_by_key(|x| x.0);
        let mut at = 0;
        let mut moves = std::mem::take(&mut self.moves);
        self.blocks.resize(
            m.blocks.len(),
            FBlock {
                first: 0,
                end: 0,
                term: Term::End,
                to: [0; 2],
                prob: 1.0,
                freq: 0.0,
                pad: None,
                ir: NONE,
                keeps: 0,
            },
        );
        let mut extra: Vec<FBlock> = Vec::new();
        for (b, bl) in m.blocks.iter().enumerate() {
            self.block = b as u32;
            let first = self.insts.len() as u32;
            let preds = m.pred_edges(b);
            if let &[e] = preds {
                let from = m.edges[e as usize].from as usize;
                if m.succs(from).len() > 1 {
                    self.note(Ev::Edge(e));
                    self.edge_late[e as usize] = true;
                    cx.edge_moves(e as usize, &mut moves);
                    cx.drop_common(e, &mut moves);
                    let free = !(c.occ[2 * m.blocks[from].end as usize - 1] | c.occ[2 * bl.first as usize]);
                    self.parallel(m, &mut moves, free);
                }
            }
            for n in bl.first..bl.end {
                while at < inline.len() && inline[at].0 <= 2 * n + 1 {
                    let p = inline[at].0;
                    moves.clear();
                    while at < inline.len() && inline[at].0 == p {
                        moves.push(inline[at].1);
                        at += 1;
                    }
                    let free = !(c.occ[2 * n as usize] | c.occ[2 * n as usize - 1]);
                    self.parallel(m, &mut moves, free);
                }
                self.note(Ev::Start(n));
                self.inst(&cx, b, n, &mut moves);
                self.note(Ev::End(n));
            }
            // Outgoing edges.
            let (s0, s1) = bl.succs;
            if s1 - s0 == 1 {
                cx.edge_moves(s0 as usize, &mut moves);
                let to = m.edges[s0 as usize].to as usize;
                let free = !(c.occ[2 * bl.end as usize - 1] | c.occ[2 * m.blocks[to].first as usize]);
                self.parallel(m, &mut moves, free);
            } else {
                // What both ways do is done once, before the branch.
                if cx.common(b, &mut moves) {
                    let to = |e: u32| m.blocks[m.edges[e as usize].to as usize].first as usize * 2;
                    let free = !(c.occ[2 * bl.end as usize - 1] | c.occ[to(s0)] | c.occ[to(s0 + 1)]);
                    self.parallel(m, &mut moves, free);
                }
                for e in s0..s1 {
                    let to = m.edges[e as usize].to as usize;
                    if m.pred_edges(to).len() == 1 {
                        continue;
                    }
                    cx.edge_moves(e as usize, &mut moves);
                    cx.drop_common(e, &mut moves);
                    moves.retain(|v| v.to != v.from);
                    if moves.is_empty() {
                        continue;
                    }
                    if self.hoist(&cx, b, e, &mut moves) {
                        continue;
                    }
                    // A block of its own. Its instructions come later.
                    let id = (m.blocks.len() + extra.len()) as u32;
                    self.edge_to[e as usize] = id;
                    let t = &m.blocks[to];
                    extra.push(FBlock {
                        first: e,
                        end: 0,
                        term: Term::Jmp,
                        to: [to as u32, NONE],
                        prob: 1.0,
                        freq: bl.freq * m.edges[e as usize].prob,
                                pad: t.pad,
                        ir: NONE,
                        keeps: 0,
                    });
                }
            }
            let points = 2 * bl.first as usize..2 * bl.end as usize;
            let keeps = c.occ[points.clone()].iter().zip(&l.fixed[points]).fold(0, |a, (o, f)| a | o & !f) & m.kept;
            self.blocks[b] = FBlock {
                first,
                end: self.insts.len() as u32,
                term: bl.term,
                to: [NONE; 2],
                prob: m.succs(b).first().map_or(1.0, |e| e.prob),
                freq: bl.freq,
                pad: bl.pad,
                ir: bl.ir,
                keeps,
            };
        }
        for mut x in extra {
            let e = x.first as usize;
            x.first = self.insts.len() as u32;
            self.block = self.blocks.len() as u32;
            self.note(Ev::Edge(e as u32));
            self.edge_late[e] = true;
            cx.edge_moves(e, &mut moves);
            cx.drop_common(e as u32, &mut moves);
            let (from, to) = (m.edges[e].from as usize, m.edges[e].to as usize);
            let free = !(c.occ[2 * m.blocks[from].end as usize - 1] | c.occ[2 * m.blocks[to].first as usize]);
            self.parallel(m, &mut moves, free);
            x.end = self.insts.len() as u32;
            // (What is only on one side of the edge is in its copies.)
            x.keeps = self.blocks[from].keeps & self.blocks[to].keeps;
            self.blocks.push(x);
        }
        for (b, bl) in m.blocks.iter().enumerate() {
            if !matches!(bl.term, Term::End) {
                for (k, e) in (bl.succs.0..bl.succs.1).enumerate() {
                    self.blocks[b].to[k] = self.edge_to[e as usize];
                }
            }
        }
        self.moves = moves;
        self.inline = inline;
    }

    /// Copies for one edge out of a branch can go before the branch when they do not hurt the other way.
    fn hoist(&mut self, cx: &Cx, b: usize, e: u32, moves: &mut Vec<Mv>) -> bool {
        let m = cx.m;
        let bl = &m.blocks[b];
        // A lone constant costs one instruction there, and a block, a jump and a longer way for nothing here.
        let worth = if moves.len() == 1 && moves[0].from.as_remat().is_some_and(|n| m.remat[n].op == O::MOVI) { 0.2 } else { 0.4 };
        if !matches!(bl.term, Term::If(_) | Term::IfOeq) || m.edges[e as usize].prob < worth {
            return false;
        }
        let other = if e == bl.succs.0 { e + 1 } else { e };
        let other = if other == e { e - 1 } else { other };
        if moves.len() > 3 || moves.iter().any(|v| !v.to.is_p()) {
            return false;
        }
        let o = &m.edges[other as usize];
        // What the other way needs: what is live there, and the sources of its own copies.
        let mut busy = cx.c.occ[2 * m.blocks[o.to as usize].first as usize];
        let mut theirs = Vec::new();
        cx.edge_moves(other as usize, &mut theirs);
        cx.drop_common(other, &mut theirs);
        for v in &theirs {
            if v.from.is_p() {
                busy |= v.from.bit();
            }
        }
        if m.edges[e as usize].to == o.to || moves.iter().any(|v| v.to.bit() & busy != 0) {
            return false;
        }
        let to = m.edges[e as usize].to as usize;
        let free = !(cx.c.occ[2 * bl.end as usize - 1] | cx.c.occ[2 * m.blocks[to].first as usize] | busy);
        self.parallel(m, moves, free);
        true
    }

    fn inst(&mut self, cx: &Cx, b: usize, n: u32, moves: &mut Vec<Mv>) {
        let m = cx.m;
        let mut i = m.insts[n as usize];
        let (p0, p1) = (2 * n, 2 * n + 1);
        let get = |r: R, p: u32| if r.is_v() { cx.reg(r.v(), p) } else { r };
        match i.op {
            O::NOP => return,
            O::PCOPY => {
                moves.clear();
                for p in m.pairs(&i).chunks_exact(2) {
                    let (d, a) = (R(p[0]), R(p[1]));
                    let v = if d.is_v() {
                        d.v()
                    } else if a.is_v() {
                        a.v()
                    } else if let Some(v) = a.as_slot() {
                        v
                    } else {
                        let (to, from) = (d, a);
                        moves.push(Mv { to, from, size: 3, xmm: d.0 >= 16 });
                        continue;
                    };
                    let (to, from) = (get(d, p1), if a.as_slot().is_some() { cx.slot(v) } else { get(a, p0) });
                    if to.is_some() {
                        moves.push(cx.mv(v, to, from));
                    }
                }
                let free = !(cx.c.occ[p0 as usize] | cx.c.occ[p1 as usize]);
                self.parallel(m, moves, free);
                return;
            }
            O::SPILL => {
                let v = i.disp as usize;
                let from = get(i.a, p0);
                if from.is_p() {
                    let s = cx.slot(v);
                    self.note_slot(s);
                    self.insts.push(slot_store(from, &cx.mv(v, from, from), s.as_slot().unwrap()));
                }
                return;
            }
            O::RELOAD => {
                let v = i.disp as usize;
                let d = get(i.d, p1);
                let at = cx.slot(v);
                self.note_slot(at);
                match d.as_slot() {
                    None => {
                        let size = if i.d.is_v() { m.vregs[i.d.v()].size } else { 5 };
                        let mv = cx.mv(v, d, d);
                        self.insts.push(slot_load(d, &Mv { size: size.min(mv.size), ..mv }, at.as_slot().unwrap()));
                    }
                    // Cut right there: the slot holds it already.
                    Some(_) => debug_assert_eq!(d, at),
                }
                return;
            }
            O::COPY => {
                let (d, a) = (get(i.d, p1), get(i.a, p0));
                if d != a {
                    let xmm = d.is_p() && d.0 >= 16;
                    let size = |r: R| if r.is_v() { m.vregs[r.v()].size } else { if xmm { 4 } else { 3 } };
                    let sz = if xmm { size(i.d).max(size(i.a)) } else { size(i.d).min(size(i.a)) };
                    self.insts.push(reg_copy(d, a, &Mv { to: d, from: a, size: sz, xmm }));
                }
                return;
            }
            _ => {}
        }
        // A constant or an address made above a loop, that everyone in the loop makes again: nobody reads this one.
        if i.d.is_v()
            && let rem = m.vregs[i.d.v()].remat
            && rem != 0
            && m.remat[rem as usize - 1].op == i.op
            && !cx.read_later(b, i.d, p1)
        {
            return;
        }
        i.d = get(i.d, p1);
        i.a = get(i.a, p0);
        i.b = get(i.b, p0);
        i.base = get(i.base, p0);
        i.idx = get(i.idx, p0);
        if i.base == R::SLOT && i.has(MFl::MEM) {
            i.disp = self.home[i.disp as usize] as i32;
            self.slots[i.disp as usize] = true;
            if i.b.as_slot().is_some() {
                // (Only the name of what it leaves there.)
                i.b = R::NONE;
            }
        }
        self.two_address(m, i);
    }

    /// Makes `d` and `a` one register where the instruction wants it.
    fn two_address(&mut self, m: &MFunc, mut i: MInst) {
        let vec = i.op.is_vec();
        if vec && i.op.shape() == Shape::Fma {
            return self.fma(i);
        }
        if !i.tied(m.vex) || i.d == i.a || i.d.is_none() {
            self.insts.push(i);
            return;
        }
        if i.op.flags().has(OFl::COMM) && i.b == i.d && !i.has(MFl::MEM) {
            i.b = i.a;
            i.a = i.d;
            if i.op == O::CMOV {
                i = i.cc(i.cond().inverse());
            }
            self.insts.push(i);
            return;
        }
        if i.lea_able() {
            if i.op == O::ADD {
                let lea = MInst::new(O::LEA, i.size()).d(i.d);
                self.insts.push(if i.has(MFl::IMM) {
                    lea.mem(Addr::base(i.a, i.imm))
                } else {
                    lea.mem(Addr { base: i.a, idx: i.b, scale: 0, disp: 0 })
                });
                return;
            }
            if i.imm == 1 {
                self.insts.push(MInst::new(O::LEA, i.size()).d(i.d).mem(Addr { base: i.a, idx: i.a, scale: 0, disp: 0 }));
                return;
            }
        }
        debug_assert!(i.b != i.d || i.a == i.b || i.has(MFl::MEM), "{} overwrites its operand", i.op.name());
        let copy = if vec {
            let c = MInst::new(O::v(Shape::V2, V::Movaps), Size::Q).d(i.d).b(i.a);
            if i.has(MFl::Y) { c.fl(MFl::Y) } else { c }
        } else {
            MInst::new(O::COPY, i.size().max(Size::D)).d(i.d).a(i.a)
        };
        self.insts.push(copy);
        if i.b == i.a && !i.has(MFl::MEM) {
            i.b = i.d;
        }
        i.a = i.d;
        self.insts.push(i);
    }

    /// d = a * b + c, c in `base` or memory; with `imm` 1, d = a * memory + b. In the final code `d` is also read, `a` is the
    /// other register operand and `b` or the memory operand the last one.
    fn fma(&mut self, mut i: MInst) {
        let id = i.op.vop() as isize;
        // In the table: four 132, then four 213, then four 231.
        let form = |k: isize| O::v(Shape::Fma, V::ALL[(id + 4 * k) as usize]);
        let (a, b, c) = (i.a, i.b, i.base);
        let mem = i.has(MFl::MEM);
        if i.d != a && i.d != b && (mem || i.d != c) {
            self.insts.push({
                let x = MInst::new(O::v(Shape::V2, V::Movaps), Size::Q).d(i.d).b(a);
                if i.has(MFl::Y) { x.fl(MFl::Y) } else { x }
            });
        }
        if mem && i.imm == 1 {
            (i.op, i.a) = if i.d == b && i.d != a { (form(1), a) } else { (form(-1), b) };
        } else if mem {
            i.a = if i.d == b && i.d != a { a } else { b };
        } else if i.d == c && i.d != a && i.d != b {
            (i.op, i.a, i.b) = (form(1), a, b);
        } else {
            (i.a, i.b) = (if i.d == b && i.d != a { a } else { b }, c);
        }
        if !mem {
            i.base = R::NONE;
        }
        i.imm = 0;
        self.insts.push(i);
    }

    /// Removes the instructions that do nothing.
    pub fn squeeze(&mut self) {
        let mut n = 0;
        for bl in &mut self.blocks {
            let first = n;
            for k in bl.first..bl.end {
                let i = self.insts[k as usize];
                if i.op != O::NOP {
                    self.insts[n as usize] = i;
                    n += 1;
                }
            }
            (bl.first, bl.end) = (first, n);
        }
        self.insts.truncate(n as usize);
    }
    /// Copies short ends of the function (returns, jumps to an address) in place of the jumps that lead to them. `framed`: whether
    /// each block runs with the frame, and how many instructions leaving it takes.
    pub fn duplicate_ends(&mut self, m: &MFunc, named: &[zeus_ir::Block], framed: impl Fn(usize) -> bool, leave: usize) {
        let n = self.blocks.len();
        let mut grown = 0;
        // Ways into each block.
        let mut preds = vec![0u32; n];
        for (b, bl) in self.blocks.iter().enumerate() {
            match bl.term {
                Term::End if b < m.blocks.len() => {
                    (m.blocks[b].succs.0..m.blocks[b].succs.1).for_each(|e| preds[self.edge_to[e as usize] as usize] += 1);
                }
                Term::End => {}
                Term::Jmp => preds[bl.to[0] as usize] += 1,
                _ => bl.to.iter().filter(|&&t| t != NONE).for_each(|&t| preds[t as usize] += 1),
            }
        }
        let placed = preds.clone();
        self.dead.clear();
        self.dead.resize(n, false);
        for b in 0..n {
            let bl = self.blocks[b];
            if bl.term != Term::Jmp || self.dead[b] {
                continue;
            }
            // On the way there: blocks with one way out, often the copies of an edge.
            let mut way = [bl.to[0] as usize; 4];
            let (mut n_way, mut before, mut plain) = (0, 0, true);
            let mut t = bl.to[0] as usize;
            while n_way < 4 {
                let x = &self.blocks[t];
                if x.term != Term::Jmp || x.pad.is_some() || x.to[0] as usize == t {
                    break;
                }
                before += (x.end - x.first) as usize;
                plain &= !framed(t);
                way[n_way] = t;
                n_way += 1;
                t = x.to[0] as usize;
            }
            let x = self.blocks[t];
            let len = before + (x.end - x.first) as usize;
            if x.term != Term::End || x.first == x.end || t == b || way[..n_way].contains(&b) || x.pad.is_some() || bl.pad.is_some() && bl.first == bl.end {
                continue;
            }
            let last = &self.insts[x.end as usize - 1];
            // (The table of a switch: as LLVM, one jump for all.)
            let table = self.insts[x.first as usize..x.end as usize]
                .iter()
                .any(|i| i.op == O::LEA && i.idx.as_sym().is_some_and(|n| m.syms[n as usize].kind == MemKind::Table));
            let ok = match last.op {
                // One less jump on every return.
                O::RET => len <= 3 && (!framed(t) || leave <= 3),
                O::TAILCALL => len <= 2 && plain && !framed(t),
                // The processor also predicts each copy by itself.
                // (Alone, it is shorter than the jump to it.)
                O::JMPR => !table && (len <= 2 || len <= 12 && bl.freq >= 0.001 * x.freq),
                _ => false,
            };
            // A block whose only way in was this one when they were placed follows it anyway.
            if !ok || grown > 4000 || placed[t] == 1 && bl.to[0] as usize == t {
                continue;
            }
            grown += len;
            // The new block goes at the end of the array: what is before stays where it is.
            let first = self.insts.len() as u32;
            self.insts.extend_from_within(bl.first as usize..bl.end as usize);
            for &w in &way[..n_way] {
                self.insts.extend_from_within(self.blocks[w].first as usize..self.blocks[w].end as usize);
            }
            self.insts.extend_from_within(x.first as usize..x.end as usize);
            let y = &mut self.blocks[b];
            (y.first, y.end, y.term) = (first, self.insts.len() as u32, Term::End);
            // Whatever nothing leads to any more goes (blocks whose address is known stay).
            let mut u = bl.to[0] as usize;
            loop {
                preds[u] -= 1;
                if preds[u] > 0 || named.iter().any(|b| b.0 == self.blocks[u].ir) || self.blocks[u].pad.is_some() || u == 0 {
                    break;
                }
                self.dead[u] = true;
                if u == t {
                    break;
                }
                u = self.blocks[u].to[0] as usize;
            }
        }
    }

    /// The end of a loop's turn, when it is short, instead of the jump that leads to it: a turn costs one jump less, and the processor, which remembers the last
    /// jumps taken to guess the next, sees further back. `order`: the blocks as they will be written; `forward`: what stands for each.
    pub fn repeat_latches(&mut self, order: &[u32], forward: &[u32]) {
        let mut at = vec![NONE; self.blocks.len()];
        order.iter().zip(0..).for_each(|(&b, k)| at[b as usize] = k);
        for (&b, k) in order.iter().zip(0u32..) {
            let bl = self.blocks[b as usize];
            if bl.term != Term::Jmp {
                continue;
            }
            let t = forward[bl.to[0] as usize];
            let x = self.blocks[t as usize];
            // A block that is written after this one is reached without a jump.
            if t == b || at[t as usize] == k + 1 || !matches!(x.term, Term::If(_) | Term::IfOeq) || x.pad.is_some() || x.end - x.first > 3 {
                continue;
            }
            let turns = |to: u32, p: f32| p >= 0.5 && at[forward[to as usize] as usize] <= at[t as usize].min(k);
            if !(turns(x.to[0], x.prob) || turns(x.to[1], 1.0 - x.prob)) || bl.freq < 0.1 * x.freq || x.freq < 2.0 {
                continue;
            }
            let first = self.insts.len() as u32;
            self.insts.extend_from_within(bl.first as usize..bl.end as usize);
            self.insts.extend_from_within(x.first as usize..x.end as usize);
            let y = &mut self.blocks[b as usize];
            (y.first, y.end, y.term, y.to, y.prob) = (first, self.insts.len() as u32, x.term, x.to, x.prob);
        }
    }

    /// Adds the prologues and epilogues where the frame starts and ends to be needed. Returns the state of each block, the new ones
    /// included.
    pub fn wrap(&mut self, m: &MFunc, mut on: Vec<bool>) -> Vec<bool> {
        let n = self.blocks.len();
        // Edges into each block from the other side.
        let mut preds = vec![(0u32, 0u32); n];
        let targets = |f: &Fin, b: usize| -> Vec<u32> {
            let bl = &f.blocks[b];
            match bl.term {
                Term::End if b < m.blocks.len() => (m.blocks[b].succs.0..m.blocks[b].succs.1).map(|k| f.edge_to[k as usize]).collect(),
                Term::End => Vec::new(),
                Term::Jmp => vec![bl.to[0]],
                _ if bl.to[1] == NONE => vec![bl.to[0]],
                _ => bl.to.to_vec(),
            }
        };
        for b in 0..n {
            for t in targets(self, b) {
                let p = &mut preds[t as usize];
                p.0 += 1;
                p.1 += (on[b] != on[t as usize]) as u32;
            }
        }
        // At the start of a block when every way in changes, on the edge otherwise.
        let mut start: Vec<bool> = preds.iter().enumerate().map(|(b, p)| b != 0 && p.0 > 0 && p.0 == p.1).collect();
        start.resize(n, false);
        let mut split: Vec<(usize, usize, u32)> = Vec::new();
        for b in 0..n {
            for (k, t) in targets(self, b).into_iter().enumerate() {
                if on[b] != on[t as usize] && !start[t as usize] {
                    split.push((b, k, t));
                }
            }
        }
        let op = |on: bool| MInst::new(if on { O::ENTER } else { O::LEAVE }, Size::Q);
        let mut insts = Vec::with_capacity(self.insts.len() + split.len() + 8);
        for b in 0..n {
            let bl = self.blocks[b];
            let first = insts.len() as u32;
            if start[b] {
                insts.push(op(on[b]));
            }
            insts.extend_from_slice(&self.insts[bl.first as usize..bl.end as usize]);
            self.blocks[b].first = first;
            self.blocks[b].end = insts.len() as u32;
        }
        for (b, k, t) in split {
            let id = self.blocks.len() as u32;
            let first = insts.len() as u32;
            insts.push(op(on[t as usize]));
            let from = self.blocks[b];
            let p = if from.term == Term::Jmp { 1.0 } else if k == 0 { from.prob } else { 1.0 - from.prob };
            self.blocks.push(FBlock {
                first,
                end: insts.len() as u32,
                term: Term::Jmp,
                to: [t, NONE],
                prob: 1.0,
                freq: from.freq * p,
                pad: None,
                ir: NONE,
                keeps: 0,
            });
            on.push(on[t as usize]);
            if from.term == Term::End {
                let e = m.blocks[b].succs.0 as usize + k;
                self.edge_to[e] = id;
            } else {
                self.blocks[b].to[k] = id;
            }
            self.wrapped.push((b as u32, id, p));
        }
        self.insts = insts;
        on
    }
}
