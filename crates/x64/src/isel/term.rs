//! Ends of blocks: branches, switches, returns, invokes.
use super::*;

/// A run of consecutive case values that go to the same block.
#[derive(Copy, Clone, Debug)]
struct Run {
    lo: u64,
    hi: u64,
    to: Block,
    /// Share of the block's frequency.
    prob: f32,
}

/// What a leaf of the comparison tree does.
#[derive(Clone, Debug)]
enum Leaf {
    Run(Run),
    /// Jump table over runs `.0..=.1`.
    Table(usize, usize),
    /// Bit tests: at most three targets within 64 values.
    Bits(usize, usize),
}

impl Isel<'_> {
    pub(super) fn terminator(&mut self, t: Val) -> Res {
        let i = *self.f.inst(t);
        let b = self.blk;
        match i.op {
            Op::Br => {
                let to = Block(i.a);
                let args = self.phi_args(b, to)?;
                self.end(self.cur, Term::Jmp, &[(self.s.mb[to.ix()], 1.0, args)]);
            }
            Op::CondBr => {
                let (yes, no) = (Block(i.b), Block(i.c));
                if yes == no {
                    let args = self.phi_args(b, yes)?;
                    self.end(self.cur, Term::Jmp, &[(self.s.mb[yes.ix()], 1.0, args)]);
                    return Ok(());
                }
                let p = self.freq.prob(&self.s.cfg, b, 0);
                let mut way = |this: &mut Self, to: Block, p: f32| -> Res<(u32, f32, u32)> {
                    Ok(match this.way_out(b, to, p)? {
                        Some(x) => (x, p, 0),
                        None => {
                            let args = this.phi_args(b, to)?;
                            (this.s.mb[to.ix()], p, args)
                        }
                    })
                };
                let (y, n) = (way(self, yes, p)?, way(self, no, 1.0 - p)?);
                self.cond_br(i.va(), y, n, 0)?;
            }
            Op::Switch => self.switch(t)?,
            Op::IndirectBr => self.indirect_br(&i)?,
            Op::Ret => {
                if !self.tail_call(t)? {
                    self.ret(&i)?;
                }
            }
            Op::Unreachable => {
                // Nothing runs here. A call that never returns before it needs an instruction after its return address, for
                // the unwinder; alone, a trap is the shortest way to give the block an address.
                self.emit(MInst::new(O::UD2, Size::D));
            }
            Op::Invoke => {
                let [ok, pad] = self.f.invoke_targets(t);
                let (oa, pa) = (self.phi_args(b, ok)?, self.phi_args(b, pad)?);
                // The results are read in a block of their own: nothing of the normal path must run on the other.
                let after = self.new_block(self.s.blocks[self.cur as usize].freq);
                let cur = self.cur;
                let keep = std::mem::take(&mut self.s.seq);
                self.cur = after;
                self.results(t)?;
                self.fill(after);
                self.cur = cur;
                self.s.seq = keep;
                self.end(after, Term::Jmp, &[(self.s.mb[ok.ix()], 1.0, oa)]);
                let regs = self.result_mask(t)?;
                self.s.blocks[after as usize].live_in = regs;
                let mut lp = self.f.first(pad);
                while self.f.op(lp) == Op::Phi {
                    lp = self.f.next(lp);
                }
                if self.f.op(lp) != Op::LandingPad {
                    return Err("x64: unwind destination without a landing pad".into());
                }
                let action = self.a.eh.landing_pad(self.f, lp)?;
                let p = self.freq.prob(&self.s.cfg, b, 1);
                self.end(cur, Term::Invoke, &[(after, 1.0 - p, 0), (self.s.mb[pad.ix()], p, pa)]);
                let edge = self.m.edges.len() as u32 - 1;
                self.call_with(t, edge, action)?;
            }
            Op::Resume => {
                let v = i.va();
                let mut f = Vec::new();
                let whole = matches!(self.f.op(v), Op::LandingPad | Op::Phi);
                let e = if whole {
                    self.want_field(v, 0)
                } else {
                    self.resume_value(v, &mut f)?
                };
                self.pcopy(&[(R::phys(7), e)]);
                self.runtime_noreturn(b"_Unwind_Resume");
                self.emit(MInst::new(O::UD2, Size::D));
            }
            op => return Err(format!("x64: terminator {op:?}")),
        }
        Ok(())
    }
    fn result_mask(&self, v: Val) -> Res<Mask> {
        let ty = self.f.ty(v);
        let mut leaves = Vec::new();
        if !ty.is_void() {
            self.ctx.types.leaves(ty, 0, &mut leaves);
        }
        let (mut gp, mut fp, mut m) = (0usize, 0, 0);
        for (t, _) in leaves {
            if t == Ty::F80 {
                continue;
            }
            if class_of(t).0 {
                m |= 1 << (16 + fp);
                fp += 1;
            } else {
                m |= 1 << [0, 2, 1][gp.min(2)];
                gp += 1;
            }
        }
        Ok(m)
    }
    /// The entrance of `t` for indirect jumps, with the address that programs see.
    fn door(&mut self, t: Block, freq: f32, args: u32) -> u32 {
        let door = self.new_block(freq.max(1e-6));
        self.s.code.push(MInst::new(O::NOP, Size::D));
        let n = self.s.code.len() as u32;
        self.s.blocks[door as usize].code = (n - 1, n);
        self.end(door, Term::Jmp, &[(self.s.mb[t.ix()], 1.0, args)]);
        self.s.blocks[self.s.mb[t.ix()] as usize].ir = NONE;
        self.s.blocks[door as usize].ir = t.0;
        door
    }
    /// Jumps to an address go through one single place, and reach each block through an entrance of its own whose address is taken
    /// in its stead: there is somewhere to put the copies for the phis.
    fn indirect_br(&mut self, i: &Inst) -> Res {
        let b = self.blk;
        if self.hub.is_none() {
            let from: Vec<Block> = (0..self.f.blocks.len() as u32)
                .map(Block)
                .filter(|&x| self.s.mb[x.ix()] != NONE && self.f.op(self.f.term(x)) == Op::IndirectBr)
                .collect();
            let freq: f32 = from.iter().map(|&x| self.freq.of(x)).sum();
            // Inputs of the phis of all targets, by source; the first ones are the addresses.
            let mut inputs: Vec<Vec<Val>> = vec![from.iter().map(|&x| self.f.inst(self.f.term(x)).va()).collect()];
            let mut targets: Vec<(Block, f32, Vec<usize>)> = Vec::new();
            for &x in &from {
                for k in 0..self.s.cfg.succs(x).len() {
                    let t = self.s.cfg.succs(x)[k];
                    let p = self.freq.prob(&self.s.cfg, x, k) * self.freq.of(x) / freq.max(1e-6);
                    if let Some(e) = targets.iter_mut().find(|e| e.0 == t) {
                        e.1 += p;
                        continue;
                    }
                    let mut which = Vec::new();
                    let (p0, p1) = self.s.phi_at[t.ix()];
                    for q in p0..p1 {
                        let phi = self.s.phi_vals[q as usize];
                        let row: Vec<Val> = from.iter().map(|&x| self.f.phi_from(phi, x).unwrap_or(Val::NONE)).collect();
                        let n = inputs.iter().skip(1).position(|r| *r == row).map(|n| n + 1).unwrap_or_else(|| {
                            inputs.push(row);
                            inputs.len() - 1
                        });
                        which.push(n);
                    }
                    if self.f.first(t).is_some() && self.has_x87_phi(t) {
                        return Err("x64: x86_fp80 phi reached by an indirect branch".into());
                    }
                    targets.push((t, p, which));
                }
            }
            if from.len() == 1 {
                // This block is the only place: the values are at hand.
                let mut out = Vec::new();
                for (t, p, which) in targets {
                    let mut args = Vec::new();
                    for n in which {
                        args.push(self.phi_input(inputs[n][0])?);
                    }
                    let at = self.m.args.len() as u32;
                    self.m.args.extend_from_slice(&args);
                    out.push((self.door(t, freq * p, at), p, 0));
                }
                match self.foldable_load(inputs[0][0], 8) {
                    Some(m) => self.emit(MInst::new(O::JMPR, Size::Q).mem(m)),
                    None => {
                        let r = self.reg(inputs[0][0])?;
                        self.emit(MInst::new(O::JMPR, Size::Q).a(r));
                    }
                }
                self.end(self.cur, Term::End, &out);
                return Ok(());
            }
            let hub = self.new_block(freq.max(1e-6));
            // One phi of the hub for each different input.
            let mut regs = Vec::new();
            for row in &inputs {
                let v = row.iter().copied().find(|v| v.is_some()).unwrap_or(Val::NONE);
                let r = if v.is_none() { self.gpr(Size::Q) } else { self.new_reg(self.f.ty(v)) };
                regs.push(r);
            }
            let start = self.m.phis.len() as u32;
            self.m.phis.extend_from_slice(&regs);
            self.s.blocks[hub as usize].phis = (start, self.m.phis.len() as u32);
            let mut out = Vec::new();
            for (t, p, which) in targets {
                let args = self.m.args.len() as u32;
                self.m.args.extend(which.iter().map(|&n| regs[n]));
                out.push((self.door(t, freq * p, args), p, 0));
            }
            let keep = std::mem::take(&mut self.s.seq);
            self.emit(MInst::new(O::JMPR, Size::Q).a(regs[0]));
            self.fill(hub);
            self.s.seq = keep;
            self.end(hub, Term::End, &out);
            self.hub = Some(Hub { block: hub, from, inputs });
        }
        let h = self.hub.as_ref().unwrap();
        let (hub, k) = (h.block, h.from.iter().position(|&x| x == b).unwrap());
        let row: Vec<Val> = h.inputs.iter().map(|r| r[k]).collect();
        let mut args = Vec::new();
        for v in row {
            args.push(if v.is_none() { R::NONE } else { self.phi_input(v)? });
        }
        let _ = i;
        let at = self.m.args.len() as u32;
        self.m.args.extend_from_slice(&args);
        self.end(self.cur, Term::Jmp, &[(hub, 1.0, at)]);
        Ok(())
    }

    /// The register that holds field `n` of `v` (landing pad), asked for from here.
    fn want_field(&mut self, v: Val, n: u32) -> R {
        if let Some(r) = self.field(v, n) {
            return r;
        }
        let r = self.gpr(if n == 0 { Size::Q } else { Size::D });
        self.s.fields.insert((v.0, n), r);
        r
    }
    /// The exception pointer in the operand of a resume: put together again from the fields of a landing pad.
    fn resume_value(&mut self, v: Val, out: &mut Vec<Val>) -> Res<R> {
        let _ = out;
        let mut x = v;
        loop {
            let i = *self.f.inst(x);
            match i.op {
                Op::InsertValue if i.c == 0 => return self.reg(i.vb()),
                Op::InsertValue | Op::Freeze => x = i.va(),
                Op::LandingPad => return Ok(self.want_field(x, 0)),
                op => return Err(format!("x64: resume of {op:?}")),
            }
        }
    }
    fn runtime_noreturn(&mut self, name: &[u8]) {
        self.runtime(name, &[], None);
        // It throws: the frame must be described.
        let c = self.m.calls.last_mut().unwrap();
        c.attrs = FnAttr::NONE;
        c.uses = 1 << 7;
    }

    // ---- conditional branches ----

    /// Branches on `c`: two comparisons joined by and/or make two branches.
    fn cond_br(&mut self, c: Val, yes: (u32, f32, u32), no: (u32, f32, u32), depth: u32) -> Res {
        let o = self.origin(c);
        let i = *self.f.inst(o);
        if depth < 4 && self.s.off & 256 == 0 && self.single(o) && self.f.block_of(o) == self.blk && self.s.vmap[o.ix()].is_none() {
            if i.op == Op::Xor && self.f.as_iconst(i.vb()) == Some(1) {
                return self.cond_br(i.va(), no, yes, depth);
            }
            // select a, b, false is and; select a, true, b is or.
            let parts = match i.op {
                Op::And => Some((i.va(), i.vb(), true)),
                Op::Or => Some((i.va(), i.vb(), false)),
                Op::Select if self.f.as_iconst(i.vc()) == Some(0) => Some((i.va(), i.vb(), true)),
                Op::Select if self.f.as_iconst(i.vb()) == Some(1) => Some((i.va(), i.vc(), false)),
                _ => None,
            };
            if let Some((a, b, and)) = parts {
                let cheap = |this: &Self, v: Val| {
                    let o = this.origin(v);
                    let k = this.f.inst(o);
                    this.single(v)
                        && this.f.block_of(o) == this.blk
                        && this.s.vmap[o.ix()].is_none()
                        && (matches!(k.op, Op::ICmp | Op::FCmp) || matches!(k.op, Op::And | Op::Or | Op::Select | Op::Trunc | Op::Xor) && k.ty == Ty::I1)
                };
                // One that is the same at each turn of the loop is no jump to guess: after the other, when that one is there to be tested alone.
                let steady = |this: &Self, v: Val| {
                    let (o, l) = (this.origin(v), this.loops.of[this.blk.ix()]);
                    !this.f.op(o).is_const() && l != NONE && (this.f.op(o) == Op::Param || !this.within(this.f.block_of(o), l))
                };
                let tested = |this: &Self, v: Val| cheap(this, v) && matches!(this.f.op(this.origin(v)), Op::ICmp | Op::FCmp);
                let (a, b) = if steady(self, a) && tested(self, b) { (b, a) } else { (a, b) };
                if cheap(self, a) && cheap(self, b) || tested(self, a) && steady(self, b) {
                    // The second test sits in a block of its own.
                    let total = self.s.blocks[self.cur as usize].freq;
                    let (py, pn) = (yes.1.max(1e-6), no.1.max(1e-6));
                    // As if each test had half of the say.
                    let (p1, p2) = if and {
                        let q = (py / (py + pn)).sqrt();
                        (q, q)
                    } else {
                        let q = (pn / (py + pn)).sqrt();
                        (1.0 - q, 1.0 - q)
                    };
                    let reach = if and { p1 } else { 1.0 - p1 };
                    let second = self.new_block(total * reach);
                    let cur = self.cur;
                    let keep = std::mem::take(&mut self.s.seq);
                    self.cur = second;
                    let rev = std::mem::take(&mut self.s.rev);
                    self.cond_br(b, (yes.0, p2, yes.2), (no.0, 1.0 - p2, no.2), depth + 1)?;
                    self.flush();
                    let last = self.cur as usize;
                    self.close(last);
                    self.s.rev = rev;
                    self.cur = cur;
                    self.s.seq = keep;
                    let (y, n) = if and { ((second, p1, 0), (no.0, 1.0 - p1, no.2)) } else { ((yes.0, p1, yes.2), (second, 1.0 - p1, 0)) };
                    return self.cond_br(a, y, n, depth + 1);
                }
            }
        }
        let k = self.flags_of(o)?;
        self.branch(self.cur, k, yes, no);
        Ok(())
    }

    // ---- switch ----

    fn switch(&mut self, t: Val) -> Res {
        let i = *self.f.inst(t);
        let b = self.blk;
        let default = self.f.switch_default(t);
        let ty = self.f.ty(i.va());
        let bits = ty.bits();
        if bits > 64 {
            return Err(format!("x64: switch on {ty:?}"));
        }
        // One edge per target.
        let mut args: Vec<(Block, u32)> = Vec::new();
        for k in 0..self.s.cfg.succs(b).len() {
            let x = self.s.cfg.succs(b)[k];
            if !args.iter().any(|a| a.0 == x) {
                let n = self.phi_args(b, x)?;
                args.push((x, n));
            }
        }
        let args_of = |x: Block| args.iter().find(|a| a.0 == x).unwrap().1;
        // Cases sorted, merged in runs.
        let mut cases: Vec<Run> = (self.f.switch_cases(t).enumerate())
            .map(|(k, (v, to))| Run { lo: v, hi: v, to, prob: self.freq.prob(&self.s.cfg, b, k + 1) })
            .filter(|c| c.to != default)
            .collect();
        cases.sort_unstable_by_key(|c| c.lo);
        let mut runs: Vec<Run> = Vec::new();
        for c in cases {
            match runs.last_mut() {
                Some(r) if r.to == c.to && r.hi.wrapping_add(1) == c.lo => {
                    r.hi = c.hi;
                    r.prob += c.prob;
                }
                _ => runs.push(c),
            }
        }
        let dflt = (self.s.mb[default.ix()], args_of(default));
        if runs.is_empty() {
            self.end(self.cur, Term::Jmp, &[(dflt.0, 1.0, dflt.1)]);
            return Ok(());
        }
        // The default may be unable to happen.
        let dead_default = self.f.op(self.f.first(default)) == Op::Unreachable;
        let leaves = self.group(&runs, dead_default);
        let x = if leaves.len() == 1 && runs.len() == 1 && runs[0].lo == runs[0].hi { None } else { Some(self.zero_extended(i.va())?) };
        // (A single comparison is done like any other.)
        let sz = wide(ty);
        let Some(x) = x else {
            let r = runs[0];
            let c = self.reg_or_narrow(i.va(), r.lo, exact(ty))?;
            self.branch(self.cur, c, (self.s.mb[r.to.ix()], r.prob.max(1e-6), args_of(r.to)), (dflt.0, (1.0 - r.prob).max(1e-6), dflt.1));
            return Ok(());
        };
        let targets: Vec<(u32, u32)> = runs.iter().map(|r| (self.s.mb[r.to.ix()], args_of(r.to))).collect();
        let rest = (1.0 - runs.iter().map(|r| r.prob).sum::<f32>()).max(1e-6);
        let known = self.bits(i.va(), 0).min(bits);
        let max = u64::MAX >> (64 - known.max(1));
        let cx = Sw { x, sz, runs, targets, dflt, dead_default, rest };
        // The tree is built from its root, the current block; its other blocks are filled on the way.
        self.tree(&cx, &leaves, 0, max, self.cur, 1.0)?;
        self.s.seq = std::mem::take(&mut self.root_seq);
        Ok(())
    }
    fn reg_or_narrow(&mut self, v: Val, c: u64, sz: Size) -> Res<Cond> {
        let s = sext(c, 8 * sz.bytes());
        if s as i32 as i64 != s || sz == Size::W && s as i8 as i64 != s {
            let r = self.zero_extended(v)?;
            let sz = sz.max(Size::D);
            if c as i32 as i64 as u64 == c || sz == Size::D {
                self.emit(MInst::new(O::CMP, sz).a(r).i(c as i32));
            } else {
                let t = self.gpr(sz);
                self.emit(MInst::movi(t, c));
                self.emit(MInst::new(O::CMP, sz).a(r).b(t));
            }
        } else if let Some(m) = self.foldable_load(v, sz.bytes()) {
            self.emit(MInst::new(O::CMPM, sz).mem(m).i(s as i32));
        } else {
            let r = self.reg(v)?;
            self.emit(if s == 0 { MInst::new(O::TEST, sz).a(r).b(r) } else { MInst::new(O::CMP, sz).a(r).i(s as i32) });
        }
        Ok(Cond::Cc(Cc::E))
    }

    /// Groups runs: dense ones in jump tables, few targets in a small range as bit tests.
    fn group(&self, runs: &[Run], dead_default: bool) -> Vec<Leaf> {
        let n = runs.len();
        let mut out = Vec::new();
        let _ = dead_default;
        let small = self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE);
        let mut k = 0;
        while k < n {
            // Longest dense stretch from here. A run of several values counts for two comparisons.
            let (mut best, mut cost) = (k, 0u64);
            for e in k..n {
                let r = &runs[e];
                cost += if r.lo == r.hi { 1 } else { 2 };
                let range = (r.hi - runs[k].lo).saturating_add(1);
                if range > cost.max(4) * if small { 3 } else { 10 } || range > 1 << 16 {
                    if e - k > 64 {
                        break;
                    }
                    continue;
                }
                if cost >= 4 && e - k + 1 >= 4 {
                    best = e;
                }
            }
            if best > k {
                out.push(Leaf::Table(k, best));
                k = best + 1;
                continue;
            }
            // Bit tests.
            let mut e = k;
            let mut to: Vec<Block> = vec![runs[k].to];
            while e + 1 < n && runs[e + 1].hi - runs[k].lo < 64 {
                if !to.contains(&runs[e + 1].to) {
                    if to.len() == 2 {
                        break;
                    }
                    to.push(runs[e + 1].to);
                }
                e += 1;
            }
            let compares: usize = runs[k..=e].iter().map(|r| if r.lo == r.hi { 1 } else { 2 }).sum();
            if (to.len() == 1 && compares >= 3 || to.len() == 2 && compares >= 5) && e > k {
                out.push(Leaf::Bits(k, e));
                k = e + 1;
                continue;
            }
            out.push(Leaf::Run(runs[k]));
            k += 1;
        }
        out
    }

    /// Selects among `leaves` in block `b`, knowing that `lo <= x <= hi`. `p`: share of the frequency that gets here.
    fn tree(&mut self, cx: &Sw, leaves: &[Leaf], lo: u64, hi: u64, b: u32, p: f32) -> Res {
        let weight = |l: &Leaf| match *l {
            Leaf::Run(r) => r.prob,
            Leaf::Table(a, z) | Leaf::Bits(a, z) => cx.runs[a..=z].iter().map(|r| r.prob).sum::<f32>(),
        };
        let bounds = |l: &Leaf| match *l {
            Leaf::Run(r) => (r.lo, r.hi),
            Leaf::Table(a, z) | Leaf::Bits(a, z) => (cx.runs[a].lo, cx.runs[z].hi),
        };
        let total: f32 = leaves.iter().map(weight).sum::<f32>() + cx.rest;
        // Up to three: one after the other, hottest first.
        if leaves.len() <= 3 {
            let mut order: Vec<usize> = (0..leaves.len()).collect();
            order.sort_by(|&x, &y| weight(&leaves[y]).total_cmp(&weight(&leaves[x])));
            let mut b = b;
            let mut left = total;
            let (mut lo, mut hi) = (lo, hi);
            for (n, &k) in order.iter().enumerate() {
                let last = n + 1 == order.len();
                let w = weight(&leaves[k]);
                let (q, share) = ((w / left).clamp(1e-6, 1.0), left / total);
                let next = if last { NONE } else { self.new_block(self.s.blocks[self.cur as usize].freq * p * (share * (1.0 - q)).max(1e-6)) };
                let other = if last { cx.dflt } else { (next, 0) };
                self.leaf(cx, &leaves[k], lo, hi, b, q, other, last)?;
                // What failed at one end narrows the range.
                let (l, h) = bounds(&leaves[k]);
                if l == lo && h < hi {
                    lo = h + 1;
                } else if h == hi && l > lo {
                    hi = l - 1;
                }
                left -= w;
                b = next;
            }
            return Ok(());
        }
        // Splits where both sides weigh the same.
        let mut acc = 0.0;
        let mut m = 1;
        for k in 0..leaves.len() - 1 {
            acc += weight(&leaves[k]) + total / leaves.len() as f32;
            m = k + 1;
            if acc >= total {
                break;
            }
        }
        let pivot = bounds(&leaves[m]).0;
        let wl: f32 = leaves[..m].iter().map(weight).sum::<f32>() + cx.rest / 2.0;
        let q = (wl / total).clamp(0.01, 0.99);
        let f = self.s.blocks[self.cur as usize].freq * p;
        let (l, r) = (self.new_block(f * q), self.new_block(f * (1.0 - q)));
        self.cmp_const(cx, pivot);
        self.fill_tree(b);
        self.end(b, Term::If(Cc::B), &[(l, q, 0), (r, 1.0 - q, 0)]);
        self.tree(cx, &leaves[..m], lo, pivot - 1, l, p * q)?;
        self.tree(cx, &leaves[m..], pivot, hi, r, p * (1.0 - q))
    }
    /// Puts what was emitted in a block of the tree. The root is the current block, which goes on with what is before.
    fn fill_tree(&mut self, b: u32) {
        if b == self.cur {
            // What is in `seq` is the end of the current block: `terminator` flushes it later; keep it aside.
            let s = std::mem::take(&mut self.s.seq);
            self.root_seq = s;
        } else {
            self.fill(b);
        }
    }
    fn cmp_const(&mut self, cx: &Sw, c: u64) {
        if c == 0 {
            self.emit(MInst::new(O::TEST, cx.sz).a(cx.x).b(cx.x));
        } else if cx.sz == Size::D || c as i32 as i64 as u64 == c {
            self.emit(MInst::new(O::CMP, cx.sz).a(cx.x).i(c as i32));
        } else {
            let t = self.gpr(Size::Q);
            self.emit(MInst::movi(t, c));
            self.emit(MInst::new(O::CMP, cx.sz).a(cx.x).b(t));
        }
    }
    /// x - lo
    fn rebase(&mut self, cx: &Sw, lo: u64) -> R {
        if lo == 0 {
            return cx.x;
        }
        let d = self.gpr(cx.sz);
        if cx.sz == Size::D || lo as i32 as i64 as u64 == lo {
            let c = (lo as i64).wrapping_neg();
            if c as i32 as i64 == c || cx.sz == Size::D {
                self.emit(MInst::new(O::ADD, cx.sz).d(d).a(cx.x).i(c as i32));
                return d;
            }
        }
        let t = self.gpr(Size::Q);
        self.emit(MInst::movi(t, lo));
        self.emit(MInst::new(O::SUB, cx.sz).d(d).a(cx.x).b(t));
        d
    }

    #[allow(clippy::too_many_arguments)]
    fn leaf(&mut self, cx: &Sw, l: &Leaf, lo: u64, hi: u64, b: u32, q: f32, other: (u32, u32), last: bool) -> Res {
        let no = (other.0, 1.0 - q, other.1);
        match *l {
            Leaf::Run(r) => {
                let k = cx.runs.iter().position(|x| x.lo == r.lo).unwrap();
                let yes = (cx.targets[k].0, q, cx.targets[k].1);
                if r.lo <= lo && r.hi >= hi || last && cx.dead_default {
                    self.fill_tree(b);
                    self.end(b, Term::Jmp, &[(yes.0, 1.0, yes.2)]);
                    return Ok(());
                }
                let cc = if r.lo == r.hi {
                    self.cmp_const(cx, r.lo);
                    Cc::E
                } else if r.lo <= lo {
                    self.cmp_const(cx, r.hi + 1);
                    Cc::B
                } else if r.hi >= hi {
                    self.cmp_const(cx, r.lo);
                    Cc::Ae
                } else {
                    let d = self.rebase(cx, r.lo);
                    let n = r.hi - r.lo;
                    if n as i32 as i64 as u64 == n || cx.sz == Size::D {
                        self.emit(MInst::new(O::CMP, cx.sz).a(d).i(n as i32));
                    } else {
                        let t = self.gpr(Size::Q);
                        self.emit(MInst::movi(t, n));
                        self.emit(MInst::new(O::CMP, cx.sz).a(d).b(t));
                    }
                    Cc::Be
                };
                self.fill_tree(b);
                self.end(b, Term::If(cc), &[yes, no]);
            }
            Leaf::Table(a, z) => {
                let base = if lo <= cx.runs[a].lo && cx.runs[a].lo <= 8 && lo == 0 { 0 } else { cx.runs[a].lo };
                let top = cx.runs[z].hi;
                let d = self.rebase(cx, base);
                let covered = base <= lo && top >= hi || last && cx.dead_default;
                let mut jb = b;
                if !covered {
                    let n = top - base;
                    self.emit(MInst::new(O::CMP, cx.sz).a(d).i(n as i32));
                    let f = self.s.blocks[self.cur as usize].freq * q;
                    jb = self.new_block(f);
                    self.fill_tree(b);
                    self.end(b, Term::If(Cc::A), &[(no.0, no.1, no.2), (jb, q, 0)]);
                }
                let id = self.m.tables.len() as u32;
                let n = self.symref(MemKind::Table, id);
                let place = |this: &mut Self| {
                    let t = this.gpr(Size::Q);
                    let i = MInst::new(O::LEA, Size::Q).d(t).mem(Addr::sym(n, 0));
                    this.remat(t, i);
                    this.emit(i);
                    Ok(t)
                };
                // The dispatch of an interpreter, once a turn: the address of the table stays in a register if one is free. (Not that of a table that few turns
                // read: it would be in the way of the others.)
                let l = self.loops.of[self.blk.ix()];
                let always = l != NONE && self.freq.of(self.blk) >= 0.5 * self.freq.of(self.loops.loops[l as usize].header);
                let t = if always { self.hoist((n, NONE - 2), place)? } else { place(self)? };
                let (u, v) = (self.gpr(Size::Q), self.gpr(Size::Q));
                self.emit(MInst::new(O::MOVSX, Size::D).d(u).mem(Addr { base: t, idx: d, scale: 2, disp: 0 }).sz2(Size::Q));
                self.emit(MInst::new(O::ADD, Size::Q).d(v).a(u).b(t));
                self.emit(MInst::new(O::JMPR, Size::Q).a(v));
                self.fill_tree(jb);
                // One edge per target, then the entries.
                let start = self.m.edges.len() as u32;
                let mut to: Vec<(u32, f32, u32)> = Vec::new();
                let sum: f32 = cx.runs[a..=z].iter().map(|r| r.prob).sum::<f32>().max(1e-9);
                let mut add = |t: (u32, u32), p: f32| -> u32 {
                    match to.iter().position(|e| e.0 == t.0) {
                        Some(k) => {
                            to[k].1 += p;
                            k as u32
                        }
                        None => {
                            to.push((t.0, p, t.1));
                            to.len() as u32 - 1
                        }
                    }
                };
                let mut table = Vec::with_capacity((top - base + 1) as usize);
                let mut at = base;
                for k in a..=z {
                    let r = &cx.runs[k];
                    while at < r.lo {
                        let e = add(other, 0.0);
                        table.push(start + e);
                        at += 1;
                    }
                    let e = add(cx.targets[k], r.prob / sum);
                    for _ in r.lo..=r.hi {
                        table.push(start + e);
                    }
                    at = r.hi + 1;
                }
                self.m.tables.push(table);
                self.end(jb, Term::End, &to);
            }
            Leaf::Bits(a, z) => {
                let base = if cx.runs[z].hi < 64 && lo == 0 { 0 } else { cx.runs[a].lo };
                let n = cx.runs[z].hi - base;
                let d = self.rebase(cx, base);
                let covered = base <= lo && cx.runs[z].hi >= hi || last && cx.dead_default;
                let f = self.s.blocks[self.cur as usize].freq * q;
                let mut tb = b;
                if !covered {
                    self.emit(MInst::new(O::CMP, cx.sz).a(d).i(n as i32));
                    tb = self.new_block(f);
                    self.fill_tree(b);
                    self.end(b, Term::If(Cc::A), &[(no.0, no.1, no.2), (tb, q, 0)]);
                }
                // One mask per target.
                let mut masks: Vec<((u32, u32), u64, f32)> = Vec::new();
                for k in a..=z {
                    let r = &cx.runs[k];
                    let mut m = 0u64;
                    for v in r.lo..=r.hi {
                        m |= 1 << (v - base);
                    }
                    match masks.iter_mut().find(|x| x.0.0 == cx.targets[k].0) {
                        Some(x) => {
                            x.1 |= m;
                            x.2 += r.prob;
                        }
                        None => masks.push((cx.targets[k], m, r.prob)),
                    }
                }
                masks.sort_by(|a, b| b.2.total_cmp(&a.2));
                let all = u64::MAX >> (63 - n);
                let union = masks.iter().fold(0, |a, m| a | m.1);
                let count = masks.len();
                for (k, &(t, m, _)) in masks.iter().enumerate() {
                    let last_mask = k + 1 == count;
                    if last_mask && union == all {
                        self.fill_tree(tb);
                        self.end(tb, Term::Jmp, &[(t.0, 1.0, t.1)]);
                        break;
                    }
                    let s = if n < 32 { Size::D } else { Size::Q };
                    let r = self.gpr(s);
                    self.emit(MInst::movi(r, m));
                    self.emit(MInst::new(O::BT, s).a(r).b(d));
                    let next = if last_mask { other } else { (self.new_block(f * 0.5), 0) };
                    self.fill_tree(tb);
                    self.end(tb, Term::If(Cc::B), &[(t.0, 0.6, t.1), (next.0, 0.4, next.1)]);
                    tb = next.0;
                }
            }
        }
        Ok(())
    }
}

/// Where all the indirect branches of a function meet.
pub(super) struct Hub {
    block: u32,
    from: Vec<Block>,
    inputs: Vec<Vec<Val>>,
}

struct Sw {
    x: R,
    sz: Size,
    runs: Vec<Run>,
    /// Block and phi inputs of each run.
    targets: Vec<(u32, u32)>,
    dflt: (u32, u32),
    dead_default: bool,
    /// Frequency of the default.
    rest: f32,
}
