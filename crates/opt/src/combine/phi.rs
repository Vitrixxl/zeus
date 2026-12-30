//! Phis.
use super::*;

impl Cx<'_> {
    pub(super) fn visit_phi(&mut self, v: Val) {
        let b = self.block;
        // Inputs, as known at the end of each predecessor.
        let (a, n) = (self.f.inst(v).a as usize, self.f.inst(v).b as usize);
        for k in 0..n {
            let (o, p) = (Val(self.f.extra[a + 2 * k]), Block(self.f.extra[a + 2 * k + 1]));
            let mut x = self.resolve(o, p);
            if !self.f.op(x).is_const()
                && let Some(c) = self.known_on_edge(x, p, b)
            {
                x = c;
            }
            if x != o {
                self.f.extra[a + 2 * k] = x.0;
                self.use_more(x, 1);
                self.release(o);
                self.s.changes += 1;
            }
        }
        let i = *self.f.inst(v);
        // One value.
        let mut same = Val::NONE;
        let mut undef = false;
        let mut many = false;
        for (o, _) in self.f.phi_pairs(v) {
            if o == v || self.f.op(o) == Op::Poison {
                continue;
            }
            if self.f.op(o) == Op::Undef {
                undef = true;
                continue;
            }
            if same.is_none() {
                same = o;
            } else if same != o {
                many = true;
                break;
            }
        }
        if !many {
            if same.is_none() {
                let u = if undef { self.f.undef(i.ty) } else { self.f.poison(i.ty) };
                return self.replace(v, u);
            }
            if self.reaches(same, b) && (!undef || bits::not_poison(self.ctx, self.f, same, 3)) {
                return self.replace(v, same);
            }
        }
        // The same phi, before in the block.
        let mut w = self.f.first(b);
        let mut limit = 32;
        while w != v && limit > 0 {
            let j = self.f.inst(w);
            if j.ty == i.ty && j.b == i.b {
                let n = 2 * i.b as usize;
                if self.f.extra[i.a as usize..][..n] == self.f.extra[j.a as usize..][..n] {
                    self.set_joined(w, v);
                    return self.replace(v, w);
                }
            }
            w = self.f.next(w);
            limit -= 1;
        }
        if self.sink_into(v, &i) {
            return;
        }
        self.phi_bits(v);
        if i.ty.is_ptr() {
            // Inputs may have changed since the addresses were computed.
            let r = self.s.alias.of(self.f, v).root;
            if r == v.0 {
                self.s.alias.add(self.ctx, self.f, v, v);
            } else if r >> 31 == 0 {
                let w = self.s.fwd.get(Val(r));
                if w.0 != r {
                    let r = self.s.alias.of(self.f, w).root;
                    self.s.alias.set_root(v, r);
                }
            }
        }
        if let Some(c) = bits::width(i.ty).and_then(|_| self.s.bits[v.ix()].is_const())
            && !i.ty.is_ptr()
        {
            let c = fold::int(self.f, i.ty, c as u128);
            self.replace(v, c);
        }
    }

    fn set_joined(&mut self, w: Val, v: Val) {
        if bits::width(self.f.ty(v)).is_some() {
            self.phi_bits(v);
            let (x, y) = (self.s.bits[w.ix()], self.s.bits[v.ix()]);
            if x.lo <= x.hi {
                self.s.bits[w.ix()] = x.join(y);
            }
        }
    }

    /// What the branch from `p` to `b` says of `x`, when it makes it a constant.
    /// What `x` is worth when the test `c` is known to be `truth`: one arm of a choice, a number made from it.
    fn settled(&mut self, x: Val, c: Val, truth: bool, depth: u32) -> Option<Val> {
        let x = self.s.fwd.get(x);
        if x == c {
            return Some(self.f.iconst(Ty::I1, truth as u64));
        }
        if crate::simplify::as_not(self.f, c) == Some(x) {
            return Some(self.f.iconst(Ty::I1, !truth as u64));
        }
        let mut i = *self.f.inst(x);
        if depth == 0 || i.op.is_const() {
            return None;
        }
        if i.op == Op::Select {
            let k = self.settled(i.va(), c, truth, depth - 1)?;
            let arm = if self.f.as_iconst(k)? != 0 { i.vb() } else { i.vc() };
            let arm = self.s.fwd.get(arm);
            return Some(self.settled(arm, c, truth, depth - 1).unwrap_or(arm));
        }
        if !i.ty.is_int() {
            return None;
        }
        if matches!(i.op, Op::ZExt | Op::SExt | Op::Trunc) {
            i.a = self.settled(i.va(), c, truth, depth - 1)?.0;
        } else if i.op.is_int_bin() && self.f.as_iconst(i.vb()).is_some() {
            i.a = self.settled(i.va(), c, truth, depth - 1)?.0;
        } else {
            return None;
        }
        self.f.as_iconst(i.va())?;
        fold::inst(self.ctx, self.f, &i)
    }
    fn known_on_edge(&mut self, x: Val, p: Block, b: Block) -> Option<Val> {
        let t = self.f.term(p);
        if t.is_none() {
            return None;
        }
        let i = *self.f.inst(t);
        match i.op {
            Op::CondBr if i.b != i.c => {
                let yes = i.b == b.0;
                let c = self.s.fwd.get(i.va());
                if c == x {
                    return Some(self.f.iconst(Ty::I1, yes as u64));
                }
                // What the branch has settled.
                if let Some(k) = self.settled(x, c, yes, 4) {
                    return Some(k);
                }
                let q = *self.f.inst(c);
                let p = if yes { IPred::Eq } else { IPred::Ne };
                if q.op == Op::ICmp && q.ipred() == p && q.va() == x {
                    let k = self.s.fwd.get(q.vb());
                    if self.f.op(k) == Op::IConst && (!self.f.ty(k).is_ptr() || self.f.inst(k).imm() == 0) {
                        return Some(k);
                    }
                }
                None
            }
            Op::Switch if i.va() == x => {
                let mut only = None;
                for (k, to) in self.f.switch_cases(t) {
                    if to == b && only.replace(k).is_some() {
                        return None;
                    }
                }
                if self.f.switch_default(t) == b {
                    return None;
                }
                let ty = self.f.ty(x);
                only.map(|k| self.f.iconst(ty, k))
            }
            _ => None,
        }
    }

    /// Facts on `x` when going from `p` to `b`.
    /// What an instruction gives whatever its operands are: a remainder by 10 is less than 10.
    fn whatever_goes_in(&self, i: &Inst, w: u32) -> Bits {
        if !matches!(i.op, Op::URem | Op::SRem | Op::UDiv | Op::SDiv | Op::And | Op::LShr | Op::AShr | Op::ZExt | Op::SExt) {
            return Bits::top(w);
        }
        bits::transfer(self.ctx, self.f, i, |x| {
            let w = bits::width(self.f.ty(x)).unwrap_or(64);
            self.f.as_iconst(x).map_or(Bits::top(w), |k| Bits::konst(k, w))
        })
    }
    /// The bits of `x`, supposing those of the phi `v` of a loop: through what this walk has not visited yet.
    fn supposing(&mut self, x: Val, v: Val, of_v: Bits, budget: &mut u32) -> Bits {
        if x == v {
            return of_v;
        }
        let w = self.width(x).unwrap_or(64);
        if let Some(k) = self.f.as_iconst(x) {
            return Bits::konst(k, w);
        }
        if self.s.done.get(x.ix()).copied().unwrap_or(false) {
            return self.bits(x);
        }
        let i = *self.f.inst(x);
        if *budget == 0 || !(i.op.is_int_bin() || matches!(i.op, Op::ZExt | Op::SExt | Op::Trunc | Op::Select)) {
            return Bits::top(w);
        }
        *budget -= 1;
        // The operands first: `transfer` only looks at them.
        let mut ops: [(Val, Bits); 3] = [(Val::NONE, Bits::top(64)); 3];
        let mut n = 0;
        let list: Vec<Val> = { let mut l = Vec::new(); self.f.each_operand(x, |o| l.push(o)); l };
        for o in list {
            ops[n] = (o, if self.width(o).is_some() { self.supposing(o, v, of_v, budget) } else { Bits::top(64) });
            n += 1;
        }
        bits::transfer(self.ctx, self.f, &i, |o| ops.iter().find(|p| p.0 == o).map_or(Bits::top(64), |p| p.1))
    }
    fn bits_on_edge(&mut self, x: Val, p: Block, b: Block) -> Bits {
        let mut r = self.bits_in(x, p);
        let i = *self.f.inst(self.f.term(p));
        if i.op == Op::CondBr
            && i.b != i.c
            && let Some(w) = self.width(x)
        {
            let q = *self.f.inst(i.va());
            if q.op == Op::ICmp
                && q.va() == x
                && let Some(k) = self.f.as_iconst(q.vb())
            {
                let p = if i.b == b.0 { q.ipred() } else { q.ipred().inverse() };
                r = r.meet(Bits::from_cmp(p, k, w), w);
            }
        }
        r
    }

    /// Joins what is known of the inputs.
    pub(super) fn phi_bits(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let Some(w) = bits::width(i.ty) else { return };
        let b = self.f.block_of(v);
        let old = self.s.bits[v.ix()];
        let mut r: Option<Bits> = None;
        let mut steps: Vec<Inst> = Vec::new();
        // What comes in from outside the loop, and what goes around it.
        let mut first: Option<Bits> = None;
        let mut later: Vec<Val> = Vec::new();
        for k in 0..i.b as usize {
            let (o, p) = (Val(self.f.extra[i.a as usize + 2 * k]), Block(self.f.extra[i.a as usize + 2 * k + 1]));
            if o == v || matches!(self.f.op(o), Op::Undef | Op::Poison) {
                continue;
            }
            let seen = self.f.op(o).is_global() || self.s.done[o.ix()];
            let d = *self.f.inst(o);
            if !seen && matches!(d.op, Op::Add | Op::Gep | Op::LShr | Op::And | Op::UDiv | Op::AShr) && d.va() == v {
                steps.push(d);
                continue;
            }
            let x = if seen || self.s.warm { self.bits_on_edge(o, p, b) } else { self.whatever_goes_in(&d, w) };
            r = Some(r.map_or(x, |r| r.join(x)));
            if seen { first = Some(first.map_or(x, |r| r.join(x))) } else { later.push(o) }
        }
        let t = Bits::top(w);
        let start = r.unwrap_or(t);
        let mut r = start;
        // Around a loop: what each step keeps.
        for d in &steps {
            let mut x = t;
            match d.op {
                Op::Add => {
                    let k = self.bits(d.vb());
                    let known = self.f.op(d.vb()).is_const();
                    let tz = start.trailing_zeros().min(if known { k.trailing_zeros() } else { 0 }).min(63);
                    x.zero |= ((1u64 << tz) - 1) & t.hi;
                    if d.flags.has(Fl::NUW) {
                        x.lo = start.lo;
                    }
                    if d.flags.has(Fl::NSW) && known {
                        if k.nonneg() {
                            x.slo = start.slo;
                        } else if k.neg() {
                            x.shi = start.shi;
                        }
                    }
                }
                Op::Gep => {
                    let k = Inst { a: d.b, ..*d };
                    let mut tz = (d.disp() as i64 as u64).trailing_zeros();
                    if k.va().is_some() {
                        tz = tz.min((d.sub as u64).trailing_zeros());
                    }
                    let tz = start.trailing_zeros().min(tz).min(63);
                    x.zero |= (1u64 << tz) - 1;
                    if d.flags.has(Fl::INBOUNDS) && start.nonzero() {
                        x.lo = 1;
                    }
                }
                // They can only make it smaller.
                Op::LShr | Op::And | Op::UDiv => {
                    x.hi = start.hi;
                    x.shi = if start.nonneg() { start.shi } else { t.shi };
                }
                _ => {
                    x.slo = start.slo.min(0);
                    x.shi = start.shi.max(-1);
                }
            }
            r = r.join(x.tidy(w));
        }
        // It starts positive. If a positive number always gives a positive one, it stays so: `x = (3877 * x + 29573) % 139968`.
        if let Some(first) = first
            && steps.is_empty()
            && !later.is_empty()
            && first.nonneg()
            && !r.nonneg()
            && !i.ty.is_ptr()
        {
            let any = Bits::srange(0, t.shi, w);
            let mut budget = 24;
            let next = later.iter().fold(first, |x, &o| x.join(self.supposing(o, v, any, &mut budget)));
            if next.nonneg() {
                r = r.meet(next, w);
            }
        }
        // Around the loop, as the previous walk knew it.
        if self.s.warm && old.lo <= old.hi && self.s.done.get(v.ix()).is_some() {
            r = r.meet(old, w);
        }
        self.s.bits[v.ix()] = r;
    }

    /// `phi (op a, x), (op b, x)` is `op (phi a, b), x`: one instruction instead of one per path.
    fn sink_into(&mut self, v: Val, i: &Inst) -> bool {
        let b = self.block;
        if i.b < 2 || i.b > 16 {
            return false;
        }
        let first = Val(self.f.extra[i.a as usize]);
        let d = *self.f.inst(first);
        let ok = d.op.is_int_bin() && !d.op.is_div()
            || d.op.is_float_bin() && d.op != Op::FRem
            || matches!(d.op, Op::ICmp | Op::FCmp | Op::FNeg | Op::Gep)
            || d.op.is_cast() && d.op != Op::BitCast;
        if !ok {
            return false;
        }
        let pairs: Vec<(Val, Block)> = self.f.phi_pairs(v).collect();
        let binary = !d.op.is_cast() && d.op != Op::FNeg;
        // At most one operand may differ.
        let (mut da, mut db) = (false, false);
        let mut flags = d.flags;
        for &(o, p) in &pairs {
            let e = self.f.inst(o);
            if e.op != d.op
                || e.sub != d.sub
                || e.ty != d.ty
                || self.uses(o) != 1
                || !self.s.done[o.ix()]
                || self.s.cfg.order[p.ix()] >= self.s.cfg.order[b.ix()]
                || d.op == Op::Gep && (e.c != d.c || e.vb().is_none() != d.vb().is_none())
                || self.f.ty(e.va()) != self.f.ty(d.va())
            {
                return false;
            }
            da |= e.a != d.a;
            db |= binary && e.b != d.b;
            flags = Fl(flags.0 & e.flags.0);
        }
        if da && db || d.op == Op::Gep && d.vb().is_none() && db {
            return false;
        }
        // A shift or a multiplication by a constant is cheaper than one by a phi of constants.
        if db && self.f.op(d.vb()).is_const() && !matches!(d.op, Op::Add | Op::Sub | Op::Or | Op::And | Op::Xor) {
            return false;
        }
        // The common operand must be available here, and it is if it dominates every predecessor.
        let common = if da { d.vb() } else { d.va() };
        if binary && common.is_some() && !self.reaches(common, b) {
            return false;
        }
        let at = self.f.first_non_phi(b);
        let mut new = Inst { flags, ..d };
        if da || db {
            let ty = self.f.ty(if da { d.va() } else { d.vb() });
            let inputs: Vec<(Val, Block)> =
                pairs.iter().map(|&(o, p)| (if da { self.f.inst(o).va() } else { self.f.inst(o).vb() }, p)).collect();
            let p = self.f.phi(ty, &inputs);
            let p = self.f.insert_before(v, p);
            self.grow();
            self.count_operands(p);
            self.s.done[p.ix()] = true;
            self.s.alias.add(self.ctx, self.f, p, v);
            self.phi_bits(p);
            if da { new.a = p.0 } else { new.b = p.0 }
        }
        // The phi becomes the operation, after the other phis: it is visited there.
        self.install(v, new);
        self.f.move_before(at, v);
        self.s.done[v.ix()] = false;
        true
    }
}
