//! The way out of a loop. What is only read after it is computed there, not at each turn; and a counter that has been stepped is read as its next value less the step:
//! kept alive for that, the old value would take a second register and a copy at each turn.
use super::*;

impl Isel<'_> {
    pub(super) fn within(&self, b: Block, l: u32) -> bool {
        let mut k = self.loops.of[b.ix()];
        while k != NONE && k != l {
            k = self.loops.loops[k as usize].parent;
        }
        k == l
    }
    /// If `v` is a counter of a loop that is over here (or whose turn is over: `edge`), after its step: its next value, and what to add to get `v`. This holds
    /// wherever the step has been made: coming back to the counter goes through the step again.
    pub(super) fn past(&self, v: Val) -> Option<(Val, i64)> {
        let i = self.f.inst(v);
        if i.op != Op::Phi || !(i.ty.is_ptr() || matches!(i.ty, Ty::I32 | Ty::I64)) || self.s.off & 32768 != 0 {
            return None;
        }
        let h = self.f.block_of(v);
        let l = self.loops.of[h.ix()];
        if l == NONE || self.loops.loops[l as usize].header != h || !self.edge && self.within(self.blk, l) {
            return None;
        }
        let mut next = Val::NONE;
        for (x, p) in self.f.phi_pairs(v) {
            if self.s.cfg.order[p.ix()] >= self.s.cfg.order[h.ix()] {
                if next.is_some() && next != x {
                    return None;
                }
                next = x;
            }
        }
        if next.is_none() || self.f.op(next).is_const() {
            return None;
        }
        let k = self.f.inst(next);
        let by = match k.op {
            Op::Add if k.va() == v => self.f.as_sconst(k.vb())?,
            Op::Gep if k.va() == v && k.vb().is_none() => k.disp() as i64,
            _ => return None,
        };
        let ok = i32::try_from(by).is_ok_and(|b| b != i32::MIN) && by != 0 && self.dom.dominates(self.f.block_of(next), self.blk);
        ok.then_some((next, -by))
    }
    /// Its register, made once at the top of the block.
    pub(super) fn past_reg(&mut self, v: Val) -> Res<Option<R>> {
        if let Some(p) = self.gone.iter().find(|p| p.0 == v) {
            return Ok(Some(p.1));
        }
        let Some((next, by)) = self.past(v) else { return Ok(None) };
        let sz = wide(self.f.ty(v));
        let d = self.gpr(sz);
        let a = self.vreg_of(next);
        let i = MInst::new(O::LEA, sz).d(d).mem(Addr::base(a, by as i32));
        if self.edge {
            self.emit(i);
        } else {
            self.gone.push((v, d, i));
        }
        Ok(Some(d))
    }

    /// Going from `from` to `to`, out of the loop: if a phi there takes something that only it reads, or a counter as it was before its step, a block of
    /// its own for this edge, where that is computed.
    pub(super) fn way_out(&mut self, from: Block, to: Block, p: f32) -> Res<Option<u32>> {
        let l = self.loops.of[from.ix()];
        // Out of the loop, always: a rare back edge would otherwise try to compute the next turn's value from the phi it is still being given.
        if l == NONE || self.within(to, l) || self.has_x87_phi(to) || self.s.off & 32768 != 0 {
            return Ok(None);
        }
        let rare = p < 0.1;
        let (p0, p1) = self.s.phi_at[to.ix()];
        let mut args = Vec::new();
        for k in p0..p1 {
            let q = self.s.phi_vals[k as usize];
            if self.s.shifted.iter().any(|s| s.0 == q) {
                return Ok(None);
            }
            args.push(self.f.phi_from(q, from).ok_or("x64: phi without an entry for a predecessor")?);
        }
        self.edge = true;
        let late: Vec<bool> = args.iter().map(|&v| self.only_after(v, from, rare)).collect();
        let old: Vec<bool> = args.iter().map(|&v| self.past(v).is_some()).collect();
        self.edge = false;
        if !late.iter().chain(&old).any(|&x| x) {
            return Ok(None);
        }
        let b = self.new_block(self.s.blocks[self.cur as usize].freq * p.max(1e-6));
        self.s.blocks[b as usize].lp = self.loops.of[to.ix()];
        let keep = std::mem::take(&mut self.s.seq);
        self.edge = true;
        let mut out = Vec::with_capacity(args.len());
        for (k, &v) in args.iter().enumerate() {
            out.push(if late[k] {
                self.here(v)?
            } else if old[k] {
                self.past_reg(v)?.unwrap()
            } else {
                self.phi_input(v)?
            });
        }
        self.edge = false;
        let start = self.m.args.len() as u32;
        self.m.args.extend_from_slice(&out);
        self.fill(b);
        self.s.seq = keep;
        self.end(b, Term::Jmp, &[(self.s.mb[to.ix()], 1.0, start)]);
        Ok(Some(b))
    }
    /// Is `v` computed in `from` for one phi after the loop and nothing else, in one instruction, from what the loop still has at the end? If the way there is
    /// `rare`, its operand may also be kept until then: one register or the other.
    fn only_after(&self, v: Val, from: Block, rare: bool) -> bool {
        self.f.block_of(v) == from && self.once_after(v, |x| self.past(x).is_some() || self.not_yet(x, from) || rare && self.plain(x))
    }
    /// An integer or a pointer in a register, and no counter.
    fn plain(&self, x: Val) -> bool {
        let i = self.f.inst(x);
        (i.ty.is_ptr() || matches!(i.ty, Ty::I32 | Ty::I64)) && (i.op == Op::Param || !i.op.is_const() && !matches!(i.op, Op::Alloca | Op::Phi)) && !self.s.done[self.origin(x).ix()]
    }
    /// The same, from a block after the loop that leads to the phi.
    pub(super) fn left_behind(&self, v: Val) -> bool {
        let b = self.f.block_of(v);
        !b.is_none() && self.loops.of[b.ix()] != NONE && !self.within(self.blk, self.loops.of[b.ix()]) && self.once_after(v, |x| self.past(x).is_some())
    }
    fn once_after(&self, v: Val, from_counter: impl Fn(Val) -> bool) -> bool {
        let i = self.f.inst(v);
        if i.op.is_const() || self.s.uses[v.ix()] != 1 || self.s.vmap[v.ix()].is_some() || self.s.done[v.ix()] || self.same(v).is_some() {
            return false;
        }
        // Its operand must be there without that: a counter, stepped or still to be.
        match i.op {
            Op::Gep => i.vb().is_none() && from_counter(i.va()),
            // (i | 1 is i + 1 when i is even.)
            Op::Add | Op::Or if (i.op == Op::Add || i.flags.has(Fl::DISJOINT)) && matches!(i.ty, Ty::I32 | Ty::I64) => {
                from_counter(self.low_of(i.va())) && self.f.as_sconst(i.vb()).is_some_and(|c| c as i32 as i64 == c)
            }
            _ => false,
        }
    }
    /// A 32-bit operation only reads the low half of a 64-bit counter.
    fn low_of(&self, v: Val) -> Val {
        let i = self.f.inst(v);
        if i.op == Op::Trunc && i.ty == Ty::I32 && self.f.ty(i.va()) == Ty::I64 { i.va() } else { v }
    }
    /// Is `x` a counter of a loop around `b` whose step is made later in the turn? It is then alive at the end of `b`.
    fn not_yet(&self, x: Val, b: Block) -> bool {
        let i = self.f.inst(x);
        if i.op != Op::Phi || !(i.ty.is_ptr() || matches!(i.ty, Ty::I32 | Ty::I64)) {
            return false;
        }
        let h = self.f.block_of(x);
        let l = self.loops.of[h.ix()];
        if l == NONE || self.loops.loops[l as usize].header != h || !self.within(b, l) || self.s.shifted.iter().any(|s| s.0 == x) {
            return false;
        }
        self.f.phi_pairs(x).filter(|p| self.s.cfg.order[p.1.ix()] >= self.s.cfg.order[h.ix()]).any(|(n, _)| {
            let k = self.f.inst(n);
            matches!(k.op, Op::Add | Op::Gep) && k.va() == x && self.f.block_of(n) != b && !self.dom.dominates(self.f.block_of(n), b)
        })
    }
    /// `v`, here instead of in the loop.
    pub(super) fn here(&mut self, v: Val) -> Res<R> {
        let d = self.vreg_of(v);
        self.after(v, d)?;
        self.s.done[v.ix()] = true;
        Ok(d)
    }
    fn after(&mut self, v: Val, d: R) -> Res {
        let i = *self.f.inst(v);
        let c = if i.op == Op::Gep { i.disp() as i64 } else { self.f.as_sconst(i.vb()).unwrap() };
        let sz = wide(i.ty);
        let x = self.low_of(i.va());
        let (a, by) = match self.past(x) {
            Some((next, by)) => (self.vreg_of(next), by),
            None if self.f.op(x) == Op::Phi => (self.vreg_of(x), 0),
            None => (self.reg(x)?, 0),
        };
        let c = c.wrapping_add(by);
        let c = if sz == Size::D { c as i32 as i64 } else { c };
        match i32::try_from(c) {
            Ok(0) => self.copy_low(d, a, sz),
            Ok(c) => self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr::base(a, c))),
            Err(_) => {
                let t = self.gpr(sz);
                self.emit(MInst::movi(t, c as u64));
                self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr { base: a, idx: t, scale: 0, disp: 0 }));
            }
        }
        Ok(())
    }
}
