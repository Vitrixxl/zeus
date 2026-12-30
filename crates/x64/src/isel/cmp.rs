//! Conditions: comparisons that end in the flags, and what reads them.
use super::*;
use zeus_obj::V;

fn int_cc(p: IPred) -> Cc {
    match p {
        IPred::Eq => Cc::E,
        IPred::Ne => Cc::Ne,
        IPred::Ugt => Cc::A,
        IPred::Uge => Cc::Ae,
        IPred::Ult => Cc::B,
        IPred::Ule => Cc::Be,
        IPred::Sgt => Cc::G,
        IPred::Sge => Cc::Ge,
        IPred::Slt => Cc::L,
        IPred::Sle => Cc::Le,
    }
}

/// An operation that leaves in the carry: x < n, a < b, whether a + b overflows, or a carry made above in the block.
#[derive(Copy, Clone)]
pub(super) enum Carry {
    Below(Val, i32),
    Less(Val, Val),
    Sum(Val, Val),
    Bit(Val),
}

impl Isel<'_> {
    /// Can the comparison `v` be done again here rather than reading its result?
    pub(super) fn redo(&self, v: Val) -> bool {
        // Not when it would keep its operands alive in a loop it is out of.
        let b = self.f.block_of(v);
        if b == self.blk {
            return true;
        }
        if self.s.vmap[v.ix()].is_some() {
            return false;
        }
        let i = self.f.inst(v);
        // One register either way when the other operand is a constant.
        self.loops.of[b.ix()] == self.loops.of[self.blk.ix()]
            || i.op == Op::ICmp && self.f.as_sconst(i.vb()).is_some_and(|c| c as i32 as i64 == c)
    }

    /// Emits what puts the condition `v` in the flags, and says how to read it. Nothing may touch the flags in between.
    pub(super) fn flags_of(&mut self, v: Val) -> Res<Cond> {
        let v = self.origin(v);
        let i = *self.f.inst(v);
        match i.op {
            Op::IConst => return Ok(Cond::Const(i.imm() & 1 != 0)),
            Op::Undef | Op::Poison => return Ok(Cond::Const(false)),
            Op::ICmp if self.redo(v) => return self.icmp_flags(v),
            Op::FCmp if self.redo(v) => return self.fcmp_flags(v),
            Op::Xor if self.f.as_iconst(i.vb()) == Some(1) => return Ok(self.flags_of(i.va())?.inverse()),
            Op::Trunc => return self.bit_flags(i.va(), 0),
            Op::ExtractValue if i.b == 1 => {
                if let Some(c) = self.overflow_flags(i.va())? {
                    return Ok(c);
                }
            }
            Op::Intrin => {
                if let Some(c) = self.intrin_flags(v)? {
                    return Ok(c);
                }
            }
            Op::And | Op::Or if self.single(v) && self.f.block_of(v) == self.blk && self.s.vmap[v.ix()].is_none() => {
                let (a, b) = (self.reg(i.va())?, self.reg(i.vb())?);
                if i.op == Op::And {
                    self.emit(MInst::new(O::TEST, Size::D).a(a).b(b));
                } else {
                    let d = self.gpr(Size::D);
                    self.emit(MInst::new(O::OR, Size::D).d(d).a(a).b(b).fl(MFl::FLAGS));
                }
                return Ok(Cond::Cc(Cc::Ne));
            }
            _ => {}
        }
        let r = self.reg(v)?;
        self.emit(MInst::new(O::TEST, Size::D).a(r).b(r));
        Ok(Cond::Cc(Cc::Ne))
    }

    /// Flags telling whether bit `k` of `x` is set.
    pub(super) fn bit_flags(&mut self, x: Val, k: u32) -> Res<Cond> {
        let (mut x, mut k) = (self.origin(x), k);
        if k == 0 && self.made_here(x) {
            self.carry_in(x)?;
            return Ok(Cond::Cc(Cc::B));
        }
        // Where that bit comes from, through what only moves it.
        for _ in 0..8 {
            let i = *self.f.inst(x);
            if !self.single(x) || self.s.vmap[x.ix()].is_some() || self.f.block_of(x) != self.blk || i.ty.is_vec() {
                break;
            }
            let c = self.rhs(&i);
            let clear = |v: Val| {
                let j = self.f.inst(v);
                // Nothing that high, or shifted in from below.
                self.bits(v, 0).min(self.f.ty(v).bits()) <= k || j.op == Op::Shl && self.rhs(j).is_some_and(|c| c > k as u64)
            };
            let next = match i.op {
                Op::Or | Op::Xor | Op::Add if c.is_none() && clear(i.vb()) && (i.op != Op::Add || clear(i.va())) => i.va(),
                Op::Or | Op::Xor if c.is_none() && clear(i.va()) => i.vb(),
                Op::And if c.is_some_and(|c| c >> k & 1 != 0) => i.va(),
                Op::Shl if c.is_some_and(|c| c <= k as u64) => {
                    k -= c.unwrap() as u32;
                    i.va()
                }
                Op::ZExt if k < self.f.ty(i.va()).bits() => i.va(),
                _ => break,
            };
            x = self.origin(next);
        }
        let i = *self.f.inst(x);
        if i.op == Op::LShr && self.single(x) && self.f.block_of(x) == self.blk {
            if let Some(n) = self.f.as_iconst(i.vb())
                && n + (k as u64) < i.ty.bits() as u64
            {
                return self.bit_flags(i.va(), k + n as u32);
            }
            // Bit number in a register: bt takes it modulo the size.
            if k == 0 && i.ty.bits() >= 32 {
                let (a, n) = (self.reg(i.va())?, self.shift_count(i.vb(), i.ty)?);
                self.emit(MInst::new(O::BT, wide(i.ty)).a(a).b(n));
                return Ok(Cond::Cc(Cc::B));
            }
        }
        if k < 31 {
            // The byte that holds it, when it is read from memory.
            if let Some(m) = self.foldable_load(x, 1) {
                self.emit(MInst::new(O::TEST, Size::B).mem(m.offset(k as i32 / 8)).i((1i32 << (k % 8)) as i8 as i32));
                return Ok(Cond::Cc(Cc::Ne));
            }
            let a = self.reg(x)?;
            let (sz, m) = if k < 8 { (Size::B, (1i32 << k) as i8 as i32) } else { (Size::D, 1 << k) };
            self.emit(MInst::new(O::TEST, sz).a(a).i(m));
            return Ok(Cond::Cc(Cc::Ne));
        }
        let a = self.reg(x)?;
        self.emit(MInst::new(O::BT, if k < 32 { Size::D } else { Size::Q }).a(a).i(k as i32));
        Ok(Cond::Cc(Cc::B))
    }

    pub(super) fn icmp_flags(&mut self, v: Val) -> Res<Cond> {
        let i = *self.f.inst(v);
        let (mut p, mut x, mut y) = (i.ipred(), i.va(), i.vb());
        if self.f.op(x).is_const() && !self.f.op(y).is_const() {
            (p, x, y) = (p.swapped(), y, x);
        }
        let ty = self.f.ty(x);
        let once = self.single(v);
        let konst = self.f.as_iconst(y);
        if ty == Ty::I1 {
            // On whole registers; signed ones see -1 for true.
            if p.is_signed() {
                p = p.swapped();
                p = match p {
                    IPred::Sgt => IPred::Ugt,
                    IPred::Sge => IPred::Uge,
                    IPred::Slt => IPred::Ult,
                    _ => IPred::Ule,
                };
            }
            if konst == Some(0) && matches!(p, IPred::Ne | IPred::Eq | IPred::Ugt) || konst == Some(1) && matches!(p, IPred::Eq | IPred::Ne) {
                let c = self.flags_of(x)?;
                let want = (p == IPred::Eq) == (konst == Some(1)) || p == IPred::Ugt;
                return Ok(if want { c } else { c.inverse() });
            }
            let (a, b) = (self.reg(x)?, self.reg(y)?);
            self.emit(MInst::new(O::CMP, Size::D).a(a).b(b));
            return Ok(Cond::Cc(int_cc(p)));
        }
        if let Some(c) = konst {
            // x < 1 is x == 0, and so on: tests are shorter.
            match (p, c) {
                (IPred::Ult, 1) => return self.zero_flags(x, IPred::Eq, once),
                (IPred::Uge, 1) => return self.zero_flags(x, IPred::Ne, once),
                (IPred::Ugt, 0) => return self.zero_flags(x, IPred::Ne, once),
                (IPred::Ule, 0) => return self.zero_flags(x, IPred::Eq, once),
                (IPred::Slt, 1) => return self.zero_flags(x, IPred::Sle, once),
                (IPred::Sge, 1) => return self.zero_flags(x, IPred::Sgt, once),
                (_, 0) => return self.zero_flags(x, p, once),
                _ => {}
            }
            let all = trunc(u64::MAX, ty.bits());
            match (p, c == all) {
                (IPred::Sgt, true) => return self.zero_flags(x, IPred::Sge, once),
                (IPred::Sle, true) => return self.zero_flags(x, IPred::Slt, once),
                _ => {}
            }
            // (x & m) == m with a single bit
            if matches!(p, IPred::Eq | IPred::Ne) && c.is_power_of_two() {
                let o = self.origin(x);
                let a = *self.f.inst(o);
                if a.op == Op::And && self.f.as_iconst(a.vb()) == Some(c) && self.s.uses[o.ix()] == 1 {
                    let t = self.bit_flags(a.va(), c.trailing_zeros())?;
                    return Ok(if p == IPred::Eq { t } else { t.inverse() });
                }
            }
        }
        // Extended only to be compared: the value itself will do.
        if !p.is_signed()
            && let Some((x2, n)) = self.narrow(x)
        {
            let small = Ty::int(n);
            if let Some(c) = konst {
                let short = sext(c, n);
                if c <= trunc(u64::MAX, n) && (n != 16 || short as i8 as i64 == short) && short as i32 as i64 == short {
                    return self.cmp_imm(x2, short as i32, exact(small), p, once);
                }
            } else if let Some((y2, n2)) = self.narrow(y)
                && n == n2
            {
                let (a, b) = (self.reg(x2)?, self.reg(y2)?);
                self.emit(MInst::new(O::CMP, exact(small)).a(a).b(b));
                return Ok(Cond::Cc(int_cc(p)));
            }
        }
        let mut sz = exact(ty);
        let bits = ty.bits();
        // Immediates of 16 bits are slow to decode: compare on 32.
        if let Some(c) = konst {
            let short = sext(c, bits);
            if sz == Size::W && short as i8 as i64 != short {
                let a = if p.is_signed() { self.sign_extended(x, Size::D)? } else { self.zero_extended(x)? };
                let imm = if p.is_signed() { short } else { c as i64 };
                self.emit(MInst::new(O::CMP, Size::D).a(a).i(imm as i32));
                return Ok(Cond::Cc(int_cc(p)));
            }
            // An unsigned bound that only fits after a step of one.
            if sz == Size::Q && short as i32 as i64 != short {
                let next = c.wrapping_add(1);
                match p {
                    IPred::Ugt if next as i32 as i64 as u64 == next && next != 0 => {
                        return self.cmp_imm(x, next as i32, sz, IPred::Uge, once);
                    }
                    IPred::Ule if next as i32 as i64 as u64 == next && next != 0 => {
                        return self.cmp_imm(x, next as i32, sz, IPred::Ult, once);
                    }
                    _ => {}
                }
                // Both known to be 32-bit values.
                if c >> 32 == 0 && self.bits(x, 0) <= 32 && !p.is_signed() {
                    let a = self.reg(x)?;
                    self.emit(MInst::new(O::CMP, Size::D).a(a).i(c as i32));
                    return Ok(Cond::Cc(int_cc(p)));
                }
            }
            if short as i32 as i64 == short {
                return self.cmp_imm(x, short as i32, sz, p, once);
            }
        }
        // Narrow values that both sit zero-extended compare just as well on 32 bits: no prefix, no partial register.
        if bits < 32 && !p.is_signed() && self.bits(x, 0) <= bits && self.bits(y, 0) <= bits && self.loaded(y, bits / 8).is_none() {
            sz = Size::D;
        }
        if once {
            if let Some(m) = self.foldable_load(y, sz.bytes()) {
                let a = self.reg(x)?;
                self.emit(MInst::new(O::CMP, sz).a(a).mem(m));
                return Ok(Cond::Cc(int_cc(p)));
            }
            if let Some(m) = self.foldable_load(x, sz.bytes()) {
                let b = self.reg(y)?;
                self.emit(MInst::new(O::CMPM, sz).a(b).mem(m));
                return Ok(Cond::Cc(int_cc(p)));
            }
        }
        let (a, b) = (self.reg(x)?, self.reg(y)?);
        self.emit(MInst::new(O::CMP, sz).a(a).b(b));
        Ok(Cond::Cc(int_cc(p)))
    }

    /// Is it the carry of an operation of this block?
    pub(super) fn made_here(&self, c: Val) -> bool {
        let i = self.f.inst(c);
        i.op == Op::ExtractValue && i.b == 0 && self.f.op(i.va()) == Op::Intrin && self.is_carry_op(i.va()) && self.f.block_of(i.va()) == self.blk
    }
    /// How to have the carry say `c`, a comparison, or its opposite (false).
    pub(super) fn carry_plan(&self, c: Val) -> Option<(Carry, bool)> {
        if self.made_here(c) {
            return Some((Carry::Bit(c), true));
        }
        let i = self.f.inst(c);
        if i.op != Op::ICmp {
            return None;
        }
        let (mut p, mut x, mut y) = (i.ipred(), i.va(), i.vb());
        if self.f.op(x).is_const() && !self.f.op(y).is_const() {
            (p, x, y) = (p.swapped(), y, x);
        }
        let ty = self.f.ty(x);
        if !(ty.is_ptr() || ty.is_int() && matches!(ty.bits(), 8 | 16 | 32 | 64)) || self.f.op(x).is_const() {
            return None;
        }
        if self.f.op(y) == Op::IConst || self.f.as_iconst(y).is_some() {
            let k = self.f.as_iconst(y)?;
            // x < n, or not.
            let (n, is_c) = match p {
                IPred::Ult => (k, true),
                IPred::Uge => (k, false),
                IPred::Ule => (k.wrapping_add(1), true),
                IPred::Ugt => (k.wrapping_add(1), false),
                IPred::Eq if k == 0 => (1, true),
                IPred::Ne if k == 0 => (1, false),
                _ => return None,
            };
            let n = trunc(n, ty.bits());
            let short = sext(n, ty.bits());
            let fits = short as i32 as i64 == short && (ty.bits() != 16 || short as i8 as i64 == short);
            return (n != 0 && fits).then_some((Carry::Below(x, short as i32), is_c));
        }
        if self.f.op(y).is_const() {
            return None;
        }
        // x > !y: x + y does not fit.
        let not = |v: Val| {
            let k = self.f.inst(v);
            (k.op == Op::Xor && ty.is_int() && ty.bits() >= 32 && self.single(v) && self.s.vmap[v.ix()].is_none() && self.f.as_sconst(k.vb()) == Some(-1)).then(|| k.va())
        };
        let (a, b, is_c) = match p {
            IPred::Ult => (x, y, true),
            IPred::Uge => (x, y, false),
            IPred::Ugt => (y, x, true),
            IPred::Ule => (y, x, false),
            _ => return None,
        };
        // a < b
        Some((not(a).map_or(Carry::Less(a, b), |a| Carry::Sum(a, b)), is_c))
    }
    pub(super) fn carry_flags(&mut self, c: Carry) -> Res {
        match c {
            Carry::Below(x, n) => {
                let sz = exact(self.f.ty(x));
                self.cmp_imm(x, n, sz, IPred::Ult, true)?;
            }
            Carry::Less(a, b) => {
                let sz = exact(self.f.ty(a));
                if let Some(m) = self.foldable_load(b, sz.bytes()) {
                    let a = self.reg(a)?;
                    self.emit(MInst::new(O::CMP, sz).a(a).mem(m));
                } else if let Some(m) = self.foldable_load(a, sz.bytes()) {
                    let b = self.reg(b)?;
                    self.emit(MInst::new(O::CMPM, sz).a(b).mem(m));
                } else {
                    let (a, b) = (self.reg(a)?, self.reg(b)?);
                    self.emit(MInst::new(O::CMP, sz).a(a).b(b));
                }
            }
            Carry::Bit(c) => self.carry_in(c)?,
            Carry::Sum(a, b) => {
                let sz = exact(self.f.ty(a));
                let t = self.gpr(sz);
                let (a, b) = (self.reg(a)?, self.src(b, sz)?);
                self.emit(MInst::new(O::ADD, sz).d(t).a(a).src(b).fl(MFl::FLAGS));
            }
        }
        Ok(())
    }

    /// If `x` is made of the low 8, 16 or 32 bits of another value, by an instruction that only this needs: that value and the bits.
    fn narrow(&self, x: Val) -> Option<(Val, u32)> {
        let i = self.f.inst(x);
        if !self.single(x) || self.s.vmap[x.ix()].is_some() || self.same(x).is_some() || i.ty.is_vec() {
            return None;
        }
        let n = match i.op {
            Op::ZExt => self.f.ty(i.va()).bits(),
            Op::And => match self.rhs(i)? {
                0xff => 8,
                0xffff => 16,
                0xffff_ffff => 32,
                _ => return None,
            },
            _ => return None,
        };
        matches!(n, 8 | 16 | 32).then(|| (i.va(), n))
    }
    fn cmp_imm(&mut self, x: Val, c: i32, sz: Size, p: IPred, once: bool) -> Res<Cond> {
        if once && let Some(m) = self.foldable_load(x, sz.bytes()) {
            self.emit(MInst::new(O::CMPM, sz).mem(m).i(c));
        } else {
            let a = self.reg(x)?;
            self.emit(MInst::new(O::CMP, sz).a(a).i(c));
        }
        Ok(Cond::Cc(int_cc(p)))
    }

    /// x compared with 0 (signed predicates, eq and ne).
    fn zero_flags(&mut self, x: Val, p: IPred, once: bool) -> Res<Cond> {
        let cc = match p {
            IPred::Slt => Cc::S,
            IPred::Sge => Cc::Ns,
            // Nothing is below 0.
            IPred::Ult => return Ok(Cond::Const(false)),
            IPred::Uge => return Ok(Cond::Const(true)),
            IPred::Ugt => Cc::Ne,
            IPred::Ule => Cc::E,
            _ => int_cc(p),
        };
        let o = self.origin(x);
        let i = *self.f.inst(o);
        let ty = self.f.ty(x);
        let sz = exact(ty);
        let eq = matches!(cc, Cc::E | Cc::Ne);
        if eq && self.made_here(o) {
            self.carry_in(o)?;
            return Ok(Cond::Cc(if cc == Cc::Ne { Cc::B } else { Cc::Ae }));
        }
        // The origin may have more bits than x: only the low ones count.
        let same_width = self.f.ty(o).bits() == ty.bits();
        if i.op == Op::And && self.s.uses[o.ix()] == 1 && self.f.block_of(o) == self.blk {
            if let Some(c) = self.f.as_iconst(i.vb()) {
                let mut c = trunc(c, ty.bits());
                // A mask of a mask.
                let mut i = i;
                loop {
                    let v = self.origin(i.va());
                    let j = *self.f.inst(v);
                    match self.rhs(&j) {
                        Some(m) if j.op == Op::And && self.single(v) && self.s.vmap[v.ix()].is_none() && self.f.block_of(v) == self.blk => {
                            c &= m;
                            i = j;
                        }
                        _ => break,
                    }
                }
                if eq && c.is_power_of_two() {
                    let t = self.bit_flags(i.va(), c.trailing_zeros())?;
                    return Ok(if cc == Cc::Ne { t } else { t.inverse() });
                }
                // The narrowest test that sees all of the mask.
                let c = if eq { c } else { sext(c, ty.bits()) as u64 };
                let tsz = if !eq {
                    sz
                } else if c < 128 {
                    Size::B
                } else if c >> 31 == 0 {
                    Size::D
                } else {
                    sz
                };
                let fits = sext(c, 8 * tsz.bytes()) as i32 as i64 == sext(c, 8 * tsz.bytes());
                if fits && tsz != Size::W {
                    let imm = sext(c, 8 * tsz.bytes()) as i32;
                    if once && let Some(m) = self.foldable_load(i.va(), tsz.bytes()) {
                        self.emit(MInst::new(O::TEST, tsz).mem(m).i(imm));
                    } else {
                        let a = self.reg(i.va())?;
                        self.emit(MInst::new(O::TEST, tsz).a(a).i(imm));
                    }
                    return Ok(Cond::Cc(cc));
                }
            } else if same_width {
                if once && let Some(m) = self.foldable_load(i.vb(), sz.bytes()) {
                    let a = self.reg(i.va())?;
                    self.emit(MInst::new(O::TEST, sz).a(a).mem(m));
                    return Ok(Cond::Cc(cc));
                }
                let (a, b) = (self.reg(i.va())?, self.reg(i.vb())?);
                self.emit(MInst::new(O::TEST, sz).a(a).b(b));
                return Ok(Cond::Cc(cc));
            }
        }
        // An addition or the like that nothing needs before here can set the flags itself.
        let sign = matches!(cc, Cc::S | Cc::Ns);
        if i.op.is_int_bin() && same_width && ty.bits() >= 32 && (eq || sign || matches!(i.op, Op::And | Op::Or | Op::Xor)) && self.sinks_here(o) {
            let d = self.vreg_of(o);
            let n = self.s.seq.len();
            self.want_flags = true;
            let r = self.int_bin(o);
            self.want_flags = false;
            r?;
            if self.s.seq.len() > n
                && let Some(last) = self.s.seq.last_mut()
                && last.d == d
                && matches!(last.op, O::ADD | O::SUB | O::AND | O::OR | O::XOR | O::NEG)
            {
                last.fl.set(MFl::FLAGS);
                self.s.done[o.ix()] = true;
                return Ok(Cond::Cc(cc));
            }
            self.s.done[o.ix()] = true;
        }
        if once && let Some(m) = self.foldable_load(x, sz.bytes()) {
            self.emit(MInst::new(O::CMPM, sz).mem(m).i(0));
        } else {
            let a = self.reg(x)?;
            // Zero-extended narrow values: on 32 bits when only equality matters.
            let sz = if eq && sz < Size::D && self.bits(x, 0) <= ty.bits() { Size::D } else { sz };
            self.emit(MInst::new(O::TEST, sz).a(a).b(a));
        }
        Ok(Cond::Cc(cc))
    }

    /// Can `v`, defined earlier in this block, be computed at the current instruction instead? Only if nothing between needs it.
    /// (Only integer operations and overflow intrinsics.)
    pub(super) fn sinks_here(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        if self.f.block_of(v) != self.blk || !(i.op.is_int_bin() || i.op == Op::Intrin) || self.s.done[v.ix()] {
            return false;
        }
        let mut n = 0;
        let mut x = self.f.next(v);
        while x.is_some() && x != self.at {
            n += 1;
            if n > 40 {
                return false;
            }
            let mut hit = false;
            self.f.each_operand(x, |o| hit |= o == v);
            if hit {
                let k = self.f.inst(x);
                if k.op == Op::ICmp {
                    // Done where it is used: fine if that is here.
                    let mut here = false;
                    self.f.each_operand(self.at, |o| here |= o == x);
                    if !here || self.s.uses[x.ix()] > 1 || self.s.vmap[x.ix()].is_some() {
                        return false;
                    }
                } else if !(k.op == Op::ExtractValue || self.same(x) == Some(v)) || !self.sinks_name(x) {
                    // Another name, or a field: what counts is who uses it.
                    return false;
                }
            }
            x = self.f.next(x);
        }
        x == self.at
    }
    fn sinks_name(&self, v: Val) -> bool {
        let mut x = self.f.next(v);
        while x.is_some() && x != self.at {
            let mut hit = false;
            self.f.each_operand(x, |o| hit |= o == v);
            if hit {
                return false;
            }
            x = self.f.next(x);
        }
        true
    }

    fn fcmp_flags(&mut self, v: Val) -> Res<Cond> {
        let i = *self.f.inst(v);
        let (p, mut x, mut y) = (i.fpred(), i.va(), i.vb());
        let ty = self.f.ty(x);
        if ty == Ty::F80 {
            return self.x87_cmp(v);
        }
        if !matches!(ty, Ty::F32 | Ty::F64) {
            return Err(format!("x64: comparison of {ty:?}"));
        }
        let ordered = i.flags.has(Fl::NNAN);
        let c = match p {
            FPred::False => return Ok(Cond::Const(false)),
            FPred::True => return Ok(Cond::Const(true)),
            FPred::Oeq if ordered => Cond::Cc(Cc::E),
            FPred::Une if ordered => Cond::Cc(Cc::Ne),
            FPred::Oeq => Cond::Oeq,
            FPred::Une => Cond::Une,
            FPred::Ueq => Cond::Cc(Cc::E),
            FPred::One => Cond::Cc(Cc::Ne),
            FPred::Ord => Cond::Cc(Cc::Np),
            FPred::Uno => Cond::Cc(Cc::P),
            FPred::Ogt => Cond::Cc(Cc::A),
            FPred::Oge => Cond::Cc(Cc::Ae),
            FPred::Ult => Cond::Cc(Cc::B),
            FPred::Ule => Cond::Cc(Cc::Be),
            FPred::Olt | FPred::Ole | FPred::Ugt | FPred::Uge => {
                std::mem::swap(&mut x, &mut y);
                Cond::Cc(match p {
                    FPred::Olt => Cc::A,
                    FPred::Ole => Cc::Ae,
                    FPred::Ugt => Cc::B,
                    _ => Cc::Be,
                })
            }
        };
        // Equality does not care about the order: a load or a constant goes second.
        let sym = matches!(p, FPred::Oeq | FPred::Une | FPred::Ueq | FPred::One | FPred::Ord | FPred::Uno);
        let bytes = ty.store_bytes();
        if sym && self.loaded(y, bytes).is_none() && (self.loaded(x, bytes).is_some() || self.f.op(x).is_const()) {
            std::mem::swap(&mut x, &mut y);
        }
        let op = if ty == Ty::F32 { V::Ucomiss } else { V::Ucomisd };
        let a = self.reg(x)?;
        let b = self.float_src(y, self.single(v))?;
        self.emit(MInst::new(O::v(Shape::Flags, op), Size::Q).a(a).src(b));
        Ok(c)
    }

    /// d = condition, as 0 or 1 in the whole register.
    pub(super) fn set_bool(&mut self, v: Val, d: R) -> Res {
        self.bool_of(v, d, false)
    }
    pub(super) fn bool_of(&mut self, v: Val, d: R, invert: bool) -> Res {
        let i = *self.f.inst(v);
        // Ordered equality needs two flags: a mask is shorter.
        if i.op == Op::FCmp && matches!(i.fpred(), FPred::Oeq | FPred::Une) && !i.flags.has(Fl::NNAN) && self.f.ty(i.va()) != Ty::F80 {
            let ty = self.f.ty(i.va());
            let op = if ty == Ty::F32 { V::Cmpss } else { V::Cmpsd };
            let (a, b) = (self.reg(i.va())?, self.float_src(i.vb(), self.single(v))?);
            let t = self.new_reg(ty);
            let want = (i.fpred() == FPred::Oeq) != invert;
            self.emit(MInst::new(O::v(Shape::V3I, op), Size::Q).d(t).a(a).src(b).fl(MFl::IMM));
            self.s.seq.last_mut().unwrap().imm = if want { 0 } else { 4 };
            let g = self.gpr(Size::D);
            self.emit(MInst::new(O::v(Shape::Store, V::Movd), Size::D).d(g).a(t));
            self.emit(MInst::new(O::AND, Size::D).d(d).a(g).i(1));
            return Ok(());
        }
        // The sign bit is one shift away.
        if i.op == Op::ICmp && self.f.as_iconst(i.vb()) == Some(0) {
            let ty = self.f.ty(i.va());
            let neg = i.ipred() == IPred::Slt && !invert || i.ipred() == IPred::Sge && invert;
            if neg && ty.bits() >= 32 {
                let a = self.reg(i.va())?;
                self.emit(MInst::new(O::SHR, wide(ty)).d(d).a(a).i(ty.bits() as i32 - 1));
                return Ok(());
            }
        }
        let zero = self.gpr(Size::D);
        self.emit(MInst::movi(zero, 0));
        let mut c = self.flags_of_def(v)?;
        if invert {
            c = c.inverse();
        }
        self.set_from(c, d, zero);
        Ok(())
    }
    /// As `flags_of`, for the instruction that defines `v` itself.
    fn flags_of_def(&mut self, v: Val) -> Res<Cond> {
        match self.f.op(v) {
            Op::ICmp => self.icmp_flags(v),
            Op::FCmp => self.fcmp_flags(v),
            _ => self.flags_of(v),
        }
    }
    /// d = flags; `zero` holds 0 since before they were set.
    pub(super) fn set_from(&mut self, c: Cond, d: R, zero: R) {
        match c {
            Cond::Cc(cc) => self.emit(MInst::new(O::SETCC, Size::B).d(d).a(zero).cc(cc)),
            Cond::Const(b) => self.emit(MInst::movi(d, b as u64)),
            Cond::Oeq | Cond::Une => {
                let (x, y) = if c == Cond::Oeq { (Cc::E, Cc::Np) } else { (Cc::Ne, Cc::P) };
                let (t, u, z2) = (self.gpr(Size::D), self.gpr(Size::D), self.gpr(Size::D));
                self.emit(MInst::new(O::SETCC, Size::B).d(t).a(zero).cc(x));
                self.emit(MInst::movi(z2, 0));
                self.emit(MInst::new(O::SETCC, Size::B).d(u).a(z2).cc(y));
                self.emit(MInst::new(if c == Cond::Oeq { O::AND } else { O::OR }, Size::D).d(d).a(t).b(u));
            }
        }
    }

    // ---- select ----

    pub(super) fn select(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let (c, t, e) = (i.va(), i.vb(), i.vc());
        if self.f.ty(c).is_vec() {
            return self.vec_select(v);
        }
        let d = self.vreg_of(v);
        if i.ty.is_vec() || i.ty.is_float() || i.ty.bits() > 64 {
            if self.float_select(v, d)? {
                return Ok(());
            }
            return self.branch_select(v);
        }
        if self.s.guess.binary_search(&v).is_ok() {
            return self.branch_select(v);
        }
        let sz = wide(i.ty);
        // Constants.
        if let (Some(x), Some(y), true) = (self.f.as_iconst(t), self.f.as_iconst(e), i.ty == Ty::I1) {
            if x == y {
                self.emit(MInst::movi(d, x & 1));
                return Ok(());
            }
            return self.cond_bool(c, d, x == 0);
        }
        if let (Some(x), Some(y)) = (self.f.as_iconst(t), self.f.as_iconst(e)) {
            let bits = i.ty.bits();
            let diff = sext(trunc(x.wrapping_sub(y), bits), bits);
            let neg = diff.unsigned_abs();
            let scale = |n: u64| matches!(n, 1 | 2 | 3 | 4 | 5 | 8 | 9);
            // y + c * diff, or x + !c * -diff
            if diff != 0 && (scale(neg) || neg.is_power_of_two() && (x == 0 || y == 0 || sext(x.min(y), bits) as i32 as i64 == sext(x.min(y), bits))) {
                let (base, invert) = if diff > 0 { (sext(y, bits), false) } else { (sext(x, bits), true) };
                if base as i32 as i64 == base {
                    let b = self.gpr(Size::D);
                    let b = if neg == 1 && base == 0 { d } else { b };
                    self.cond_bool(c, b, invert)?;
                    if neg == 1 && base == 0 {
                        return Ok(());
                    }
                    // Narrow results keep the promise that constants make: nothing above their bits.
                    let base = if bits < 32 { trunc(base as u64, bits) as i64 } else { base };
                    if neg.is_power_of_two() && base == 0 {
                        self.emit(MInst::new(O::SHL, sz).d(d).a(b).i(neg.trailing_zeros() as i32));
                    } else if scale(neg) && neg.is_power_of_two() {
                        let m = Addr { base: R::NONE, idx: b, scale: neg.trailing_zeros() as u8, disp: base as i32 };
                        let m = if neg == 1 { Addr::base(b, base as i32) } else { m };
                        self.emit(MInst::new(O::LEA, sz).d(d).mem(m));
                    } else if scale(neg) {
                        let m = Addr { base: b, idx: b, scale: (neg - 1).trailing_zeros() as u8, disp: base as i32 };
                        self.emit(MInst::new(O::LEA, sz).d(d).mem(m));
                    } else {
                        let s = self.gpr(sz);
                        self.emit(MInst::new(O::SHL, sz).d(s).a(b).i(neg.trailing_zeros() as i32));
                        self.emit(MInst::new(O::ADD, sz).d(d).a(s).i(base as i32));
                    }
                    return Ok(());
                }
            }
        }
        if i.ty == Ty::I1 {
            // and, or
            let (kt, ke) = (self.f.as_iconst(t), self.f.as_iconst(e));
            if ke == Some(0) || kt == Some(1) {
                let (op, o) = if ke == Some(0) { (O::AND, t) } else { (O::OR, e) };
                let (a, b) = (self.reg(c)?, self.reg(o)?);
                self.emit(MInst::new(op, Size::D).d(d).a(a).b(b));
                return Ok(());
            }
        }
        // x == c ? c : y needs no other c than x.
        let k = *self.f.inst(self.origin(c));
        let (mut t, mut e) = (t, e);
        // (But a narrow x can have anything above its type, and the constant has not.)
        let clean = |x: Val| i.ty.bits() >= 32 || self.bits(x, 0) <= i.ty.bits();
        if k.op == Op::ICmp && self.f.as_iconst(k.vb()).is_some() && self.f.ty(k.va()) == i.ty && clean(k.va()) {
            match k.ipred() {
                IPred::Eq if t == k.vb() => t = k.va(),
                IPred::Ne if e == k.vb() => e = k.va(),
                _ => {}
            }
        }
        // Operands first: making a constant must not hurt the flags.
        let mut a = self.reg(e)?;
        // The narrow result of a 32-bit cmov has the bits of its operands above its type: see `bits`.
        let mut b = match self.foldable_load(t, sz.bytes()) {
            Some(m) if i.ty.bits() >= 32 => Src::M(m),
            _ => Src::R(self.reg(t)?),
        };
        let k = self.flags_of(c)?;
        match k {
            Cond::Cc(cc) => self.emit(MInst::new(O::CMOV, sz).d(d).a(a).src(b).cc(cc)),
            Cond::Const(true) => match b {
                Src::M(m) => self.emit(MInst::new(O::LD, sz).d(d).mem(m)),
                Src::R(b) => self.copy_low(d, b, sz),
                Src::I(_) => unreachable!(),
            },
            Cond::Const(false) => self.copy_low(d, a, sz),
            Cond::Oeq | Cond::Une => {
                // Une: b if NE, b if P. Oeq is the same with the operands exchanged.
                if k == Cond::Oeq {
                    let r = match b {
                        Src::R(r) => r,
                        _ => {
                            let r = self.gpr(sz);
                            let Src::M(m) = b else { unreachable!() };
                            let at = self.s.seq.len() - 1;
                            // Before the comparison.
                            self.s.seq.insert(at, MInst::new(O::LD, sz).d(r).mem(m));
                            r
                        }
                    };
                    b = Src::R(a);
                    a = r;
                }
                let m = self.gpr(sz);
                self.emit(MInst::new(O::CMOV, sz).d(m).a(a).src(b).cc(Cc::Ne));
                self.emit(MInst::new(O::CMOV, sz).d(d).a(m).src(b).cc(Cc::P));
            }
        }
        Ok(())
    }
    /// d = c or !c, as 0 or 1.
    pub(super) fn cond_bool(&mut self, c: Val, d: R, invert: bool) -> Res {
        let o = self.origin(c);
        if matches!(self.f.op(o), Op::ICmp | Op::FCmp) && self.redo(o) && (self.s.vmap[o.ix()].is_none() || invert) {
            return self.bool_of(o, d, invert);
        }
        let r = self.reg(o)?;
        if invert {
            self.emit(MInst::new(O::XOR, Size::D).d(d).a(r).i(1));
        } else {
            self.emit(MInst::copy(d, r));
        }
        Ok(())
    }

    /// A select that no instruction does: jumps over the copy of one of the values.
    pub(super) fn branch_select(&mut self, v: Val) -> Res {
        // Selects on the same condition right before this one go together.
        let c = self.f.inst(v).va();
        let mut all = vec![v];
        let mut p = self.f.prev(v);
        while p.is_some() && all.len() < 8 {
            let i = self.f.inst(p);
            let same_kind = i.op == Op::Select && i.va() == c && !self.s.done[p.ix()] && (i.ty.is_float() || i.ty.is_vec() || self.s.guess.binary_search(&p).is_ok()) && i.ty != Ty::F80;
            if !same_kind {
                break;
            }
            // (Not those that feed one already there.)
            if all.iter().any(|&x| self.f.inst(x).vb() == p || self.f.inst(x).vc() == p) {
                break;
            }
            if self.s.vmap[p.ix()].is_some() {
                all.push(p);
            }
            p = self.f.prev(p);
        }
        self.at = v;
        let tail = self.cut();
        let freq = self.s.blocks[self.cur as usize].freq;
        // What only one side needs is computed there, in a block of its own. (One of them must exist: the edges differ.)
        let mut arms = [Vec::new(), Vec::new()];
        for &s in &all {
            let i = *self.f.inst(s);
            for (k, x) in [(0, i.vb()), (1, i.vc())] {
                if self.sinks_in_arm(x) {
                    arms[k].push(x);
                }
            }
        }
        let start = self.m.phis.len() as u32;
        let (mut yes, mut no) = (Vec::new(), Vec::new());
        for &s in &all {
            let i = *self.f.inst(s);
            let d = self.vreg_of(s);
            self.m.phis.push(d);
            yes.push(self.phi_input(i.vb())?);
            no.push(self.phi_input(i.vc())?);
            self.s.done[s.ix()] = true;
        }
        self.s.blocks[tail as usize].phis = (start, self.m.phis.len() as u32);
        let ya = self.m.args.len() as u32;
        self.m.args.extend_from_slice(&yes);
        let na = self.m.args.len() as u32;
        self.m.args.extend_from_slice(&no);
        let sure = match self.f.op(self.origin(c)) {
            Op::IConst => Some(self.f.as_iconst(self.origin(c)) == Some(1)),
            Op::Undef | Op::Poison => Some(false),
            _ => None,
        };
        if let Some(b) = sure {
            self.end(self.cur, Term::Jmp, &[(tail, 1.0, if b { ya } else { na })]);
            return Ok(());
        }
        let p = self.likely(c);
        let mut to = [(tail, p, ya), (tail, 1.0 - p, na)];
        for k in 0..2 {
            if arms[k].is_empty() && (k == 0 || to[0].0 != tail) {
                continue;
            }
            let arm = self.new_block(freq * to[k].1);
            let cur = std::mem::replace(&mut self.cur, arm);
            let keep = (std::mem::take(&mut self.s.seq), std::mem::take(&mut self.s.rev));
            // Users before operands, as everywhere.
            let mut work = std::mem::take(&mut arms[k]);
            work.sort_unstable_by_key(|x| self.s.pos[x.ix()]);
            while let Some(x) = work.pop() {
                self.s.done[x.ix()] = true;
                self.inst(x)?;
                self.flush();
                let mut more = Vec::new();
                self.f.each_operand(x, |o| more.push(o));
                for o in more {
                    if self.s.vmap[o.ix()].is_some() && self.sinks_in_arm(o) && !work.contains(&o) {
                        work.push(o);
                    }
                }
                work.sort_unstable_by_key(|x| self.s.pos[x.ix()]);
            }
            self.close(arm as usize);
            (self.s.seq, self.s.rev) = keep;
            self.cur = cur;
            self.end(arm, Term::Jmp, &[(tail, 1.0, to[k].2)]);
            to[k] = (arm, to[k].1, 0);
        }
        let k = self.flags_of(c)?;
        self.branch(self.cur, k, to[0], to[1]);
        Ok(())
    }
    /// Chances that a condition holds, from what it compares: equalities and negative numbers are rather rare.
    fn likely(&self, c: Val) -> f32 {
        let i = self.f.inst(self.origin(c));
        match i.op {
            Op::ICmp => match i.ipred() {
                IPred::Eq => 0.3,
                IPred::Ne => 0.7,
                IPred::Slt | IPred::Sle if self.f.as_sconst(i.vb()).is_some_and(|c| (-1..=1).contains(&c)) => 0.375,
                IPred::Sgt | IPred::Sge if self.f.as_sconst(i.vb()).is_some_and(|c| (-1..=1).contains(&c)) => 0.625,
                _ => 0.5,
            },
            Op::FCmp => match i.fpred() {
                FPred::Oeq | FPred::Ueq => 0.3,
                FPred::One | FPred::Une => 0.7,
                FPred::Uno => 0.01,
                FPred::Ord => 0.99,
                _ => 0.5,
            },
            _ => 0.5,
        }
    }
    /// Is `x` only computed for one side of a select, by something that can wait until that side is chosen?
    fn sinks_in_arm(&self, x: Val) -> bool {
        let i = self.f.inst(x);
        let ok = i.op.is_float_bin() && i.op != Op::FRem || i.op == Op::FNeg || matches!(i.op, Op::FpExt | Op::FpTrunc | Op::SiToFp);
        ok && i.ty != Ty::F80 && self.single(x) && self.f.block_of(x) == self.blk && !self.s.done[x.ix()] && self.same(x).is_none()
    }
    /// Ends a block with a branch on a condition.
    pub(super) fn branch(&mut self, b: u32, c: Cond, yes: (u32, f32, u32), no: (u32, f32, u32)) {
        match c {
            Cond::Cc(cc) => self.end(b, Term::If(cc), &[yes, no]),
            Cond::Oeq => self.end(b, Term::IfOeq, &[yes, no]),
            Cond::Une => self.end(b, Term::IfOeq, &[no, yes]),
            Cond::Const(true) => self.end(b, Term::Jmp, &[(yes.0, 1.0, yes.2)]),
            Cond::Const(false) => self.end(b, Term::Jmp, &[(no.0, 1.0, no.2)]),
        }
    }
}
