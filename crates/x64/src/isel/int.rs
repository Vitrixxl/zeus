//! Integer arithmetic.
use super::*;

/// Multiplication by a constant, as at most two simple instructions.
#[derive(Copy, Clone)]
enum Step {
    /// x << n
    Shl(u8),
    /// x + (x << n), n in 1..=3
    Lea(u8),
    /// y + (x << n) where x is the value multiplied
    AddShifted(u8),
    /// (x << n) - x
    ShlSub(u8),
}

fn mul_steps(c: u64) -> Option<([Option<Step>; 2], bool)> {
    let lea = |c: u64| match c {
        3 => Some(1),
        5 => Some(2),
        9 => Some(3),
        _ => None,
    };
    if c == 0 {
        return None;
    }
    let z = c.trailing_zeros() as u8;
    let odd = c >> z;
    if odd == 1 {
        return Some(([Some(Step::Shl(z)), None], false));
    }
    if let Some(n) = lea(odd) {
        return Some(([Some(Step::Lea(n)), (z > 0).then_some(Step::Shl(z))], false));
    }
    for a in [3u64, 5, 9] {
        if c % a == 0
            && let Some(n) = lea(c / a)
        {
            return Some(([Some(Step::Lea(lea(a).unwrap())), Some(Step::Lea(n))], false));
        }
    }
    // 2^n - 1
    if c.wrapping_add(1).is_power_of_two() {
        return Some(([Some(Step::ShlSub((c + 1).trailing_zeros() as u8)), None], false));
    }
    // 1 + a * 2^n
    for n in 1..=3u8 {
        if (c - 1) % (1 << n) == 0
            && let Some(a) = lea((c - 1) >> n)
        {
            return Some(([Some(Step::Lea(a)), Some(Step::AddShifted(n))], true));
        }
    }
    // 2^n + 1
    if (c - 1).is_power_of_two() {
        return Some(([Some(Step::Shl((c - 1).trailing_zeros() as u8)), Some(Step::AddShifted(0))], true));
    }
    None
}

/// Magic number to divide unsigned `bits`-bit integers: (multiplier, shift after the high part, needs the "add" fixup).
fn magic_u(d: u64, bits: u32, zeros: u32) -> (u64, u32, bool) {
    // Hacker's Delight, with the number of leading zeros of the dividend.
    let mut add = false;
    let mask = u64::MAX >> (64 - bits);
    let ones = mask >> zeros;
    let min = 1u64 << (bits - 1);
    let max = min - 1;
    let nc = ones - (ones - d + 1) % d;
    let mut p = bits - 1;
    let (mut q1, mut r1) = (min / nc, min % nc);
    let (mut q2, mut r2) = (max / d, max % d);
    loop {
        p += 1;
        if r1 >= nc - r1 {
            q1 = q1.wrapping_mul(2).wrapping_add(1) & mask;
            r1 = r1.wrapping_mul(2).wrapping_sub(nc) & mask;
        } else {
            q1 = q1.wrapping_mul(2) & mask;
            r1 = r1.wrapping_mul(2) & mask;
        }
        if r2 + 1 >= d - r2 {
            add |= q2 >= max;
            q2 = q2.wrapping_mul(2).wrapping_add(1) & mask;
            r2 = (r2.wrapping_mul(2).wrapping_add(1)).wrapping_sub(d) & mask;
        } else {
            add |= q2 >= min;
            q2 = q2.wrapping_mul(2) & mask;
            r2 = r2.wrapping_mul(2).wrapping_add(1) & mask;
        }
        let delta = d - 1 - r2;
        if !(p < bits * 2 && (q1 < delta || q1 == delta && r1 == 0)) {
            break;
        }
    }
    (q2.wrapping_add(1) & mask, p - bits, add)
}

fn magic_s(d: i64, bits: u32) -> (i64, u32) {
    let two = 1u64 << (bits - 1);
    let ad = trunc(d.unsigned_abs(), bits);
    let mask = u64::MAX >> (64 - bits);
    let t = two + (trunc(d as u64, bits) >> (bits - 1));
    let anc = t - 1 - t % ad;
    let mut p = bits - 1;
    let (mut q1, mut r1) = (two / anc, two % anc);
    let (mut q2, mut r2) = (two / ad, two % ad);
    loop {
        p += 1;
        q1 = q1.wrapping_mul(2) & mask;
        r1 = r1.wrapping_mul(2) & mask;
        if r1 >= anc {
            q1 = q1.wrapping_add(1) & mask;
            r1 = r1.wrapping_sub(anc) & mask;
        }
        q2 = q2.wrapping_mul(2) & mask;
        r2 = r2.wrapping_mul(2) & mask;
        if r2 >= ad {
            q2 = q2.wrapping_add(1) & mask;
            r2 = r2.wrapping_sub(ad) & mask;
        }
        let delta = ad - r2;
        if !(q1 < delta || q1 == delta && r1 == 0) {
            break;
        }
    }
    let m = sext(q2.wrapping_add(1) & mask, bits);
    (if d < 0 { m.wrapping_neg() } else { m }, p - bits)
}

impl Isel<'_> {
    /// The value with nothing above its type.
    pub(super) fn zero_extended(&mut self, v: Val) -> Res<R> {
        let bits = self.f.ty(v).bits();
        if bits >= 64 || self.bits(v, 0) <= bits {
            return self.reg(v);
        }
        let d = self.gpr(Size::D);
        if bits >= 8 && let Some(m) = self.foldable_load(v, bits / 8) {
            self.emit(MInst::new(O::MOVZX, exact(self.f.ty(v))).d(d).mem(m));
            return Ok(d);
        }
        let a = self.reg(v)?;
        self.zext_reg(d, a, bits);
        Ok(d)
    }
    fn zext_reg(&mut self, d: R, a: R, bits: u32) {
        match bits {
            8 => self.emit(MInst::new(O::MOVZX, Size::B).d(d).b(a)),
            16 => self.emit(MInst::new(O::MOVZX, Size::W).d(d).b(a)),
            32 => self.emit(MInst::new(O::MOVZX, Size::D).d(d).b(a)),
            _ => self.emit(MInst::new(O::AND, Size::D).d(d).a(a).i(((1u64 << bits) - 1) as i32)),
        }
    }
    /// The value sign-extended to at least `to`.
    pub(super) fn sign_extended(&mut self, v: Val, to: Size) -> Res<R> {
        let bits = self.f.ty(v).bits();
        if bits >= 8 * to.bytes() {
            return self.reg(v);
        }
        if let Some(c) = self.f.as_sconst(v) {
            let d = self.gpr(to);
            self.emit(MInst::movi(d, trunc(c as u64, 8 * to.bytes())));
            return Ok(d);
        }
        let d = self.gpr(to);
        if bits >= 8 && let Some(m) = self.foldable_load(v, bits / 8) {
            self.emit(MInst::new(O::MOVSX, exact(self.f.ty(v))).d(d).mem(m).sz2(to));
            return Ok(d);
        }
        let a = self.reg(v)?;
        if bits == 1 {
            self.emit(MInst::new(O::NEG, to).d(d).a(a));
        } else {
            self.emit(MInst::new(O::MOVSX, exact(self.f.ty(v))).d(d).b(a).sz2(to));
        }
        Ok(d)
    }

    /// The second operand of an operation of size `sz`: constant, memory or register.
    pub(super) fn src(&mut self, v: Val, sz: Size) -> Res<Src> {
        if let Some(c) = self.f.as_sconst(v) {
            // Narrow constants stay zero-extended: see `bits`.
            let c = if self.f.ty(v).bits() < 32 { self.f.inst(v).imm() as i64 } else { c };
            if c as i32 as i64 == c || sz <= Size::D {
                return Ok(Src::I(c as i32));
            }
        }
        if let Some(m) = self.foldable_load(v, sz.bytes()) {
            return Ok(Src::M(m));
        }
        Ok(Src::R(self.reg(v)?))
    }

    pub(super) fn int_bin(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let (mut x, mut y) = (i.va(), i.vb());
        let d = self.vreg_of(v);
        let sz = wide(i.ty);
        let bits = i.ty.bits();
        if i.op.is_commutative() && self.f.op(x).is_const() && !self.f.op(y).is_const() {
            std::mem::swap(&mut x, &mut y);
        }
        if bits == 1 {
            // One bit: no carry, and any count but 0 or divisor but 1 is undefined.
            match i.op {
                Op::Add | Op::Sub => return self.alu(O::XOR, d, x, y, sz),
                Op::Mul => return self.alu(O::AND, d, x, y, sz),
                Op::And | Op::Or | Op::Xor => {}
                Op::URem | Op::SRem => {
                    self.emit(MInst::movi(d, 0));
                    return Ok(());
                }
                _ => {
                    let a = self.reg(x)?;
                    self.emit(MInst::copy(d, a));
                    return Ok(());
                }
            }
        }
        match i.op {
            Op::Add => {
                if self.add_compare(v, d, sz)? {
                    return Ok(());
                }
                if !self.want_flags && bits >= 32 && self.add_lea(v, d, sz)? {
                    return Ok(());
                }
                // x - (-c)
                if let Some(c) = self.f.as_sconst(y)
                    && c == i32::MIN as i64
                {
                    let a = self.reg(x)?;
                    self.emit(MInst::new(O::ADD, sz).d(d).a(a).i(c as i32));
                    return Ok(());
                }
                self.alu(O::ADD, d, x, y, sz)
            }
            Op::Sub => {
                if self.add_compare(v, d, sz)? {
                    return Ok(());
                }
                if self.f.as_iconst(x) == Some(0) {
                    let a = self.reg(y)?;
                    self.emit(MInst::new(O::NEG, sz).d(d).a(a));
                    return Ok(());
                }
                // c - x with c = 31 or 63 as a shift count and the like is left to shift_count.
                let a = self.reg(x)?;
                let b = self.src(y, sz)?;
                self.emit(MInst::new(O::SUB, sz).d(d).a(a).src(b));
                Ok(())
            }
            Op::Mul => self.mul(d, x, y, sz, bits),
            Op::UDiv | Op::SDiv | Op::URem | Op::SRem => self.div(i, d),
            Op::Shl | Op::LShr | Op::AShr => self.shift(i, d),
            Op::And => self.and(d, x, y, sz, bits),
            Op::Or => {
                if self.or_shifts(v, d)? {
                    return Ok(());
                }
                if let Some(c) = self.f.as_iconst(y)
                    && c.is_power_of_two()
                    && c > i32::MAX as u64
                    && sz == Size::Q
                {
                    let a = self.reg(x)?;
                    self.emit(MInst::new(O::BTS, sz).d(d).a(a).i(c.trailing_zeros() as i32));
                    return Ok(());
                }
                if i.flags.has(Fl::DISJOINT) && !self.want_flags && bits >= 32 && self.add_lea(v, d, sz)? {
                    return Ok(());
                }
                self.alu(O::OR, d, x, y, sz)
            }
            Op::Xor => {
                if let Some(c) = self.f.as_iconst(y) {
                    if bits >= 32 && c == trunc(u64::MAX, bits) {
                        let a = self.reg(x)?;
                        self.emit(MInst::new(O::NOT, sz).d(d).a(a));
                        return Ok(());
                    }
                    if c.is_power_of_two() && c > i32::MAX as u64 && sz == Size::Q {
                        let a = self.reg(x)?;
                        self.emit(MInst::new(O::BTC, sz).d(d).a(a).i(c.trailing_zeros() as i32));
                        return Ok(());
                    }
                    // Not of a comparison.
                    if bits == 1 && c == 1 {
                        let o = self.origin(x);
                        if matches!(self.f.op(o), Op::ICmp | Op::FCmp) && self.single(o) && self.f.block_of(o) == self.blk {
                            return self.bool_of(o, d, true);
                        }
                    }
                }
                self.alu(O::XOR, d, x, y, sz)
            }
            _ => unreachable!(),
        }
    }

    /// `d = x op y` for a commutative operation: the operand that can stay in memory goes second.
    fn alu(&mut self, op: O, d: R, mut x: Val, mut y: Val, sz: Size) -> Res {
        let n = sz.bytes();
        if self.loaded(y, n).is_none() && self.loaded(x, n).is_some() && !self.f.op(y).is_const() {
            std::mem::swap(&mut x, &mut y);
        }
        let a = self.reg(x)?;
        let b = self.src(y, sz)?;
        self.emit(MInst::new(op, sz).d(d).a(a).src(b));
        Ok(())
    }

    /// `x + c`, `x - c` where c is an unsigned comparison, or one with zero, that nobody else needs: `cmp; adc` or `cmp; sbb`. If x is a sum of its own, it
    /// is done at the same time: `lo = a + b; hi = c + d + (lo < a)` is `add; adc`, once `reuse` has seen that the first addition answers.
    fn add_compare(&mut self, v: Val, d: R, sz: Size) -> Res<bool> {
        let i = *self.f.inst(v);
        if self.want_flags || sz < Size::D || i.ty.bits() < 32 || self.s.off & 16384 != 0 {
            return Ok(false);
        }
        let sides = if i.op == Op::Sub { [(i.va(), i.vb()), (Val::NONE, Val::NONE)] } else { [(i.va(), i.vb()), (i.vb(), i.va())] };
        for (x, z) in sides {
            if x.is_none() || self.f.op(x).is_const() {
                continue;
            }
            let k = *self.f.inst(z);
            if !matches!(k.op, Op::ZExt | Op::SExt) || !self.single(z) || self.s.vmap[z.ix()].is_some() {
                continue;
            }
            // (The carry of an operation is a byte: extended with zeros.)
            let mut c = self.origin(k.va());
            if self.f.op(c) == Op::Trunc && k.op == Op::ZExt && self.made_here(self.origin(self.f.inst(c).va())) {
                c = self.origin(self.f.inst(c).va());
            }
            let ours = if self.made_here(c) {
                k.op == Op::ZExt
            } else {
                // (Made again if others read it: `reuse` keeps one of the two when they are close.)
                self.f.ty(k.va()) == Ty::I1
                    && self.f.op(c) == Op::ICmp
                    && self.s.vmap[c.ix()].is_none()
                    && self.redo(c)
                    && (self.single(c) || self.s.uses[c.ix()] <= 3 && self.f.block_of(c) == self.blk)
            };
            if !ours {
                continue;
            }
            let Some((how, is_c)) = self.carry_plan(c) else { continue };
            let plus = (i.op == Op::Add) == (k.op == Op::ZExt);
            // The operation inside x, if only this reads it.
            let o = self.origin(x);
            let q = *self.f.inst(o);
            let inner = o == x && self.single(x) && self.s.vmap[x.ix()].is_none() && self.f.block_of(x) == self.blk && matches!(q.op, Op::Add | Op::Sub);
            let konst = if inner && q.op == Op::Add { self.f.as_sconst(q.vb()) } else { None };
            let small = |c: i64| i32::try_from(c).ok();
            // x + c is x + carry or x + 1 - carry; x - c is x - carry or x - 1 + carry.
            let (op, a, b) = match (plus, is_c) {
                (true, true) => match konst {
                    Some(n) if small(n).is_some() => (O::ADC, q.va(), Err(n as i32)),
                    None if inner && q.op == Op::Add => (O::ADC, q.va(), Ok(q.vb())),
                    _ => (O::ADC, x, Err(0)),
                },
                (false, true) => match konst {
                    Some(n) if small(-n).is_some() => (O::SBB, q.va(), Err(-n as i32)),
                    None if inner && q.op == Op::Sub => (O::SBB, q.va(), Ok(q.vb())),
                    _ => (O::SBB, x, Err(0)),
                },
                (true, false) => match konst {
                    Some(n) if small(-n - 1).is_some() => (O::SBB, q.va(), Err((-n - 1) as i32)),
                    _ => (O::SBB, x, Err(-1)),
                },
                (false, false) => match konst {
                    Some(n) if small(n - 1).is_some() => (O::ADC, q.va(), Err((n - 1) as i32)),
                    _ => (O::ADC, x, Err(-1)),
                },
            };
            let (mut a, mut b) = (a, b);
            if let (O::ADC, Ok(y)) = (op, b)
                && self.loaded(y, sz.bytes()).is_none()
                && self.loaded(a, sz.bytes()).is_some()
            {
                (a, b) = (y, Ok(a));
            }
            if self.f.op(a).is_const() {
                return Ok(false);
            }
            let a = self.reg(a)?;
            let b = match b {
                Ok(y) => self.src(y, sz)?,
                Err(n) => Src::I(n),
            };
            self.carry_flags(how)?;
            self.emit(MInst::new(op, sz).d(d).a(a).src(b));
            return Ok(true);
        }
        Ok(false)
    }

    /// Additions of three things or of a scaled one.
    fn add_lea(&mut self, v: Val, d: R, sz: Size) -> Res<bool> {
        let i = *self.f.inst(v);
        let shifted = |this: &Self, v: Val| -> Option<(Val, u8)> {
            let o = this.origin(v);
            let k = this.f.inst(o);
            let c = this.rhs(k);
            // The register must hold at least the bits of this addition.
            if this.f.ty(o).bits() < i.ty.bits() || this.s.vmap[o.ix()].is_some() || this.s.uses[o.ix()] > 2 {
                return None;
            }
            match (k.op, c) {
                (Op::Shl, Some(n @ 1..=3)) => Some((k.va(), n as u8)),
                (Op::Mul, Some(n @ (2 | 4 | 8))) => Some((k.va(), n.trailing_zeros() as u8)),
                _ => None,
            }
        };
        let inner = |this: &Self, v: Val| -> Option<(Val, Val)> {
            let o = this.origin(v);
            let k = this.f.inst(o);
            let add = k.op == Op::Add || k.op == Op::Or && k.flags.has(Fl::DISJOINT);
            (add && this.f.ty(o).bits() >= i.ty.bits() && this.s.vmap[o.ix()].is_none() && this.s.uses[o.ix()] == 1)
                .then_some((k.va(), k.vb()))
        };
        let (mut x, mut y) = (i.va(), i.vb());
        if self.f.op(x).is_const() {
            std::mem::swap(&mut x, &mut y);
        }
        let mut disp = 0i64;
        if let Some(c) = self.f.as_sconst(y) {
            disp = c;
            // (p + q) + c, (p << n) + c
            if let Some((p, q)) = inner(self, x)
                && !self.f.op(q).is_const()
            {
                (x, y) = (p, q);
            } else if let Some((p, n)) = shifted(self, x) {
                if disp as i32 as i64 != disp {
                    return Ok(false);
                }
                let r = self.reg(p)?;
                self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr { base: R::NONE, idx: r, scale: n, disp: disp as i32 }));
                return Ok(true);
            } else {
                return Ok(false);
            }
        } else {
            // (p + c) + y
            for _ in 0..2 {
                if let Some((p, q)) = inner(self, x)
                    && let Some(c) = self.f.as_sconst(q)
                {
                    x = p;
                    disp += c;
                }
                std::mem::swap(&mut x, &mut y);
            }
        }
        if disp as i32 as i64 != disp {
            return Ok(false);
        }
        let (mut idx, mut scale) = (y, 0);
        if let Some((p, n)) = shifted(self, y) {
            (idx, scale) = (p, n);
        } else if let Some((p, n)) = shifted(self, x) {
            (x, idx, scale) = (y, p, n);
        }
        if disp == 0 && scale == 0 || self.f.op(idx).is_const() || self.f.op(x).is_const() {
            return Ok(false);
        }
        let (a, b) = (self.reg(x)?, self.reg(idx)?);
        self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr { base: a, idx: b, scale, disp: disp as i32 }));
        Ok(true)
    }

    fn mul(&mut self, d: R, x: Val, y: Val, sz: Size, bits: u32) -> Res {
        if let Some(c) = self.f.as_sconst(y) {
            let u = trunc(c as u64, 8 * sz.bytes().max(4));
            let neg = trunc((c as u64).wrapping_neg(), 8 * sz.bytes().max(4));
            let _ = bits;
            if c == -1 {
                let a = self.reg(x)?;
                self.emit(MInst::new(O::NEG, sz).d(d).a(a));
                return Ok(());
            }
            let (steps, negate) = match (mul_steps(u), mul_steps(neg)) {
                (Some(s), _) => (Some(s), false),
                (None, Some(s)) if s.0[1].is_none() => (Some(s), true),
                _ => (None, false),
            };
            if let Some((steps, _)) = steps {
                let x = self.reg(x)?;
                let mut r = x;
                let last = 1 + steps[1].is_some() as usize;
                for (k, s) in steps.into_iter().flatten().enumerate() {
                    let t = if k + 1 == last && !negate { d } else { self.gpr(sz) };
                    match s {
                        Step::Shl(n) => self.emit(MInst::new(O::SHL, sz).d(t).a(r).i(n as i32)),
                        Step::Lea(n) => self.emit(MInst::new(O::LEA, sz).d(t).mem(Addr { base: r, idx: r, scale: n, disp: 0 })),
                        Step::AddShifted(0) => self.emit(MInst::new(O::ADD, sz).d(t).a(r).b(x)),
                        Step::AddShifted(n) => {
                            self.emit(MInst::new(O::LEA, sz).d(t).mem(Addr { base: x, idx: r, scale: n, disp: 0 }));
                        }
                        Step::ShlSub(n) => {
                            let u = self.gpr(sz);
                            self.emit(MInst::new(O::SHL, sz).d(u).a(r).i(n as i32));
                            self.emit(MInst::new(O::SUB, sz).d(t).a(u).b(x));
                        }
                    }
                    r = t;
                }
                if negate {
                    self.emit(MInst::new(O::NEG, sz).d(d).a(r));
                }
                return Ok(());
            }
            if c as i32 as i64 == c || sz == Size::D {
                let m = MInst::new(O::IMULI, sz).d(d).i(c as i32);
                let m = match self.foldable_load(x, sz.bytes()) {
                    Some(a) => m.mem(a),
                    None => m.a(self.reg(x)?),
                };
                self.emit(m);
                return Ok(());
            }
        }
        self.alu(O::IMUL, d, x, y, sz)
    }

    fn and(&mut self, d: R, mut x: Val, mut y: Val, sz: Size, bits: u32) -> Res {
        if let Some(c) = self.f.as_iconst(y) {
            // A load of only the bytes that stay.
            let n = 64 - c.leading_zeros();
            if matches!(c, 0xff | 0xffff | 0xffff_ffff) && n < bits.max(32) + (n == 32) as u32 {
                if let Some(m) = self.foldable_load(x, n / 8) {
                    self.emit(MInst::new(O::MOVZX, exact(Ty::int(n))).d(d).mem(m));
                    return Ok(());
                }
                let a = self.reg(x)?;
                self.zext_reg(d, a, n);
                return Ok(());
            }
            // The bits from n to 31: a shift of the low half.
            let i = *self.f.inst(x);
            if sz == Size::Q
                && !self.want_flags
                && i.op == Op::LShr
                && self.single(x)
                && self.s.vmap[x.ix()].is_none()
                && let Some(n) = self.f.as_iconst(i.vb())
                && (1..32).contains(&n)
                && c == u32::MAX as u64 >> n
            {
                let a = self.reg(i.va())?;
                self.emit(MInst::new(O::SHR, Size::D).d(d).a(a).i(n as i32));
                return Ok(());
            }
            let a = self.reg(x)?;
            if sz == Size::Q {
                let s = c as i64;
                if c >> 31 == 0 {
                    // The top half is cleared for free.
                    self.emit(MInst::new(O::AND, Size::D).d(d).a(a).i(c as i32));
                } else if s as i32 as i64 == s {
                    self.emit(MInst::new(O::AND, sz).d(d).a(a).i(c as i32));
                } else if c >> 32 == 0 && !self.want_flags {
                    self.emit(MInst::new(O::AND, Size::D).d(d).a(a).i(c as i32));
                } else if (!c).is_power_of_two() {
                    self.emit(MInst::new(O::BTR, sz).d(d).a(a).i((!c).trailing_zeros() as i32));
                } else if (c + 1).is_power_of_two() && self.feat.has(Feat::BMI2) {
                    let t = self.gpr(Size::D);
                    self.emit(MInst::movi(t, n as u64));
                    self.emit(MInst::new(O::BZHI, sz).d(d).a(a).b(t));
                } else if (c + 1).is_power_of_two() || (!c + 1).is_power_of_two() {
                    // Ones at one end: out and back.
                    let k = if (c + 1).is_power_of_two() { 64 - n } else { c.trailing_zeros() } as i32;
                    let (o1, o2) = if (c + 1).is_power_of_two() { (O::SHL, O::SHR) } else { (O::SHR, O::SHL) };
                    let t = self.gpr(sz);
                    self.emit(MInst::new(o1, sz).d(t).a(a).i(k));
                    self.emit(MInst::new(o2, sz).d(d).a(t).i(k));
                } else {
                    let t = self.reg(y)?;
                    self.emit(MInst::new(O::AND, sz).d(d).a(a).b(t));
                }
            } else {
                self.emit(MInst::new(O::AND, sz).d(d).a(a).i(c as i32));
            }
            return Ok(());
        }
        // !x & y
        if self.feat.has(Feat::BMI1) && bits >= 32 {
            let not = |this: &Self, v: Val| -> Option<Val> {
                let i = this.f.inst(v);
                (i.op == Op::Xor && this.f.as_iconst(i.vb()) == Some(trunc(u64::MAX, bits)) && this.single(v)).then(|| i.va())
            };
            if not(self, x).is_none() {
                std::mem::swap(&mut x, &mut y);
            }
            if let Some(n) = not(self, x) {
                let a = self.reg(n)?;
                let b = match self.src(y, sz)? {
                    Src::I(_) => Src::R(self.reg(y)?),
                    b => b,
                };
                self.emit(MInst::new(O::ANDN, sz).d(d).a(a).src(b));
                return Ok(());
            }
            // x & (x - 1), x & -x
            for _ in 0..2 {
                let i = self.f.inst(y);
                if self.single(y) {
                    let op = if i.op == Op::Add && i.va() == x && self.f.as_iconst(i.vb()) == Some(trunc(u64::MAX, bits)) {
                        Some(O::BLSR)
                    } else if i.op == Op::Sub && i.vb() == x && self.f.as_iconst(i.va()) == Some(0) {
                        Some(O::BLSI)
                    } else {
                        None
                    };
                    if let Some(op) = op {
                        let b = self.reg(x)?;
                        self.emit(MInst::new(op, sz).d(d).b(b));
                        return Ok(());
                    }
                }
                std::mem::swap(&mut x, &mut y);
            }
        }
        self.alu(O::AND, d, x, y, sz)
    }

    /// (x << n) | (y >> (bits - n)): rotations and double shifts.
    fn or_shifts(&mut self, v: Val, d: R) -> Res<bool> {
        let i = *self.f.inst(v);
        let bits = i.ty.bits();
        if bits < 32 {
            return Ok(false);
        }
        let (mut a, mut b) = (*self.f.inst(i.va()), *self.f.inst(i.vb()));
        if a.op == Op::LShr {
            std::mem::swap(&mut a, &mut b);
        }
        if a.op != Op::Shl || b.op != Op::LShr || !self.single(i.va()) || !self.single(i.vb()) {
            return Ok(false);
        }
        let (Some(n), Some(k)) = (self.f.as_iconst(a.vb()), self.f.as_iconst(b.vb())) else { return Ok(false) };
        if n == 0 || k == 0 || n + k != bits as u64 {
            return Ok(false);
        }
        self.funnel_const(d, a.va(), b.va(), n as u32, i.ty)?;
        Ok(true)
    }
    /// d = high bits of x:y after a shift left by n (0 < n < bits).
    pub(super) fn funnel_const(&mut self, d: R, x: Val, y: Val, n: u32, ty: Ty) -> Res {
        let sz = wide(ty);
        let bits = ty.bits();
        let a = self.reg(x)?;
        if x == y {
            if self.feat.has(Feat::BMI2) && bits >= 32 {
                self.emit(MInst::new(O::RORX, sz).d(d).a(a).i((bits - n) as i32));
            } else {
                self.emit(MInst::new(O::ROL, exact(ty)).d(d).a(a).i(n as i32));
            }
            return Ok(());
        }
        let b = self.reg(y)?;
        self.emit(MInst::new(O::SHLD, sz).d(d).a(a).b(b).i(n as i32));
        Ok(())
    }

    /// The register of a shift count for a value of type `ty`: masks that the processor applies itself are skipped.
    pub(super) fn shift_count(&mut self, n: Val, ty: Ty) -> Res<R> {
        let mut n = self.origin(n);
        let whole = n;
        let mask = if ty.bits() > 32 { 63 } else { 31 };
        loop {
            let i = self.f.inst(n);
            if ty.bits() >= 32 && i.op == Op::And && self.f.as_iconst(i.vb()).is_some_and(|c| c & mask == mask) {
                n = self.origin(i.va());
            } else if ty.bits() >= 32 && i.op == Op::ZExt {
                n = self.origin(i.va());
                // The low byte is all that is read.
                if self.f.ty(n).bits() < 8 {
                    return self.reg(n);
                }
            } else {
                break;
            }
        }
        // bits - n is -n for the processor. Not again at each turn of a loop, nor for many shifts.
        let i = *self.f.inst(n);
        let once = self.s.uses[whole.ix()] <= 2 && (i.op.is_global() || self.f.block_of(n) == self.blk || self.loops.of[self.f.block_of(n).ix()] == self.loops.of[self.blk.ix()]);
        if !once {
            return self.reg(whole);
        }
        if ty.bits() >= 32 && i.op == Op::Sub && self.f.as_iconst(i.va()).is_some_and(|c| c & mask == 0) && self.single(n) {
            let a = self.reg(i.vb())?;
            let d = self.gpr(Size::D);
            self.emit(MInst::new(O::NEG, Size::D).d(d).a(a));
            return Ok(d);
        }
        if ty.bits() >= 32 && i.op == Op::Sub && self.f.as_iconst(i.va()).is_some_and(|c| c & mask == mask) && self.single(n) {
            let a = self.reg(i.vb())?;
            let d = self.gpr(Size::D);
            self.emit(MInst::new(O::NOT, Size::D).d(d).a(a));
            return Ok(d);
        }
        self.reg(n)
    }

    fn shift(&mut self, i: Inst, d: R) -> Res {
        let (x, y) = (i.va(), i.vb());
        let bits = i.ty.bits();
        let sz = wide(i.ty);
        let op = match i.op {
            Op::Shl => O::SHL,
            Op::LShr => O::SHR,
            _ => O::SAR,
        };
        if let Some(n) = self.f.as_iconst(y) {
            let n = n as u32;
            if n >= bits {
                // (Undefined, but if it is frozen it still has nothing above its type.)
                self.emit(MInst::movi(d, 0));
                return Ok(());
            }
            // Extracting a field that ends at the top of a narrower load.
            if i.op == Op::LShr
                && bits >= 32
                && matches!(bits - n, 8 | 16 | 32)
                && let Some(m) = self.foldable_load(x, bits / 8)
            {
                self.emit(MInst::new(O::MOVZX, exact(Ty::int(bits - n))).d(d).mem(m.offset(n as i32 / 8)));
                return Ok(());
            }
            // Sign extension written with shifts.
            if i.op == Op::AShr
                && let k = *self.f.inst(x)
                && k.op == Op::Shl
                && self.f.as_iconst(k.vb()) == Some(n as u64)
                && self.single(x)
                && matches!(bits - n, 8 | 16 | 32)
            {
                let a = self.reg(k.va())?;
                self.emit(MInst::new(O::MOVSX, exact(Ty::int(bits - n))).d(d).b(a).sz2(sz));
                return Ok(());
            }
            let a = match i.op {
                Op::LShr if bits < 32 => self.zero_extended(x)?,
                Op::AShr if bits < 32 => self.sign_extended(x, Size::D)?,
                _ => self.reg(x)?,
            };
            // High bits already clear: the short form, unless nothing at all is left.
            let short = i.op == Op::LShr && sz == Size::Q && self.bits(x, 0) <= 32;
            if short && n >= 32 {
                self.emit(MInst::movi(d, 0));
                return Ok(());
            }
            let sz = if short { Size::D } else { sz };
            if n == 0 {
                self.copy_low(d, a, sz);
            } else {
                self.emit(MInst::new(op, sz).d(d).a(a).i(n as i32));
            }
            return Ok(());
        }
        let a = match i.op {
            Op::LShr if bits < 32 => Src::R(self.zero_extended(x)?),
            Op::AShr if bits < 32 => Src::R(self.sign_extended(x, Size::D)?),
            _ => match self.foldable_load(x, sz.bytes()) {
                Some(m) if self.feat.has(Feat::BMI2) => Src::M(m),
                _ => Src::R(self.reg(x)?),
            },
        };
        let n = self.shift_count(y, i.ty)?;
        self.shift_by(op, sz, d, a, n);
        Ok(())
    }
    /// d = a shifted by a register.
    pub(super) fn shift_by(&mut self, op: O, sz: Size, d: R, a: Src, n: R) {
        if self.feat.has(Feat::BMI2) && matches!(op, O::SHL | O::SHR | O::SAR) {
            let op = match op {
                O::SHL => O::SHLX,
                O::SHR => O::SHRX,
                _ => O::SARX,
            };
            let m = MInst::new(op, sz).d(d).b(n);
            self.emit(match a {
                Src::M(x) => m.mem(x),
                Src::R(r) => m.a(r),
                Src::I(_) => unreachable!(),
            });
            return;
        }
        let Src::R(a) = a else { unreachable!() };
        self.emit(MInst::new(O::COPY, Size::D).d(R::phys(1)).a(n));
        self.emit(MInst::new(op, sz).d(d).a(a).b(R::phys(1)));
    }

    // ---- division ----

    fn div(&mut self, i: Inst, d: R) -> Res {
        let (x, y) = (i.va(), i.vb());
        let signed = matches!(i.op, Op::SDiv | Op::SRem);
        let rem = matches!(i.op, Op::URem | Op::SRem);
        let bits = i.ty.bits();
        if let Some(c) = self.f.as_iconst(y)
            && c != 0
        {
            return if signed { self.sdiv_const(i, d, sext(c, bits), rem) } else { self.udiv_const(i, d, c, rem) };
        }
        // Narrow ones on 32 bits.
        let mut sz = wide(i.ty);
        let (a, b) = if signed {
            (self.sign_extended(x, Size::D)?, if bits < 32 { Src::R(self.sign_extended(y, Size::D)?) } else { self.src_reg_or_mem(y, sz)? })
        } else {
            // 64-bit divisions are slower, a little on recent processors, a lot on older ones.
            if sz == Size::Q && self.bits(x, 0) <= 32 && self.bits(y, 0) <= 32 {
                sz = Size::D;
            }
            let b = if bits < 32 { Src::R(self.zero_extended(y)?) } else { self.src_reg_or_mem(y, sz)? };
            (self.zero_extended_to(x, bits)?, b)
        };
        self.emit(MInst::copy(R::phys(0), a));
        if signed {
            self.emit(MInst::new(O::CDQ, sz));
            self.emit(MInst::new(O::IDIV, sz).src(b));
        } else {
            self.emit(MInst::movi(R::phys(2), 0));
            self.emit(MInst::new(O::DIV, sz).src(b));
        }
        self.emit(MInst::new(O::COPY, sz).d(d).a(R::phys(if rem { 2 } else { 0 })));
        Ok(())
    }
    fn zero_extended_to(&mut self, x: Val, bits: u32) -> Res<R> {
        if bits < 32 { self.zero_extended(x) } else { self.reg(x) }
    }
    pub(super) fn src_reg_or_mem(&mut self, v: Val, sz: Size) -> Res<Src> {
        Ok(match self.foldable_load(v, sz.bytes()) {
            Some(m) => Src::M(m),
            None => Src::R(self.reg(v)?),
        })
    }

    /// The high half of a product with a constant, for 64-bit values.
    fn mul_high(&mut self, a: R, c: u64, signed: bool) -> R {
        let t = self.gpr(Size::Q);
        self.emit(MInst::movi(t, c));
        self.emit(MInst::copy(R::phys(0), a));
        self.emit(MInst::new(if signed { O::IMULW } else { O::MULW }, Size::Q).b(t));
        let h = self.gpr(Size::Q);
        self.emit(MInst::copy(h, R::phys(2)));
        h
    }

    fn udiv_const(&mut self, i: Inst, d: R, c: u64, rem: bool) -> Res {
        let bits = i.ty.bits();
        let sz = wide(i.ty);
        let x = if bits < 32 { self.zero_extended(i.va())? } else { self.reg(i.va())? };
        if c.is_power_of_two() {
            let n = c.trailing_zeros() as i32;
            if n == 0 {
                if rem { self.emit(MInst::movi(d, 0)) } else { self.copy_low(d, x, sz) }
            } else if rem {
                let y = MInst::new(O::AND, sz).d(d).a(x);
                if c - 1 <= i32::MAX as u64 {
                    self.emit(y.i((c - 1) as i32));
                } else {
                    let t = self.gpr(sz);
                    self.emit(MInst::movi(t, c - 1));
                    self.emit(y.b(t));
                }
            } else {
                self.emit(MInst::new(O::SHR, sz).d(d).a(x).i(n));
            }
            return Ok(());
        }
        let known = (64 - self.bits(i.va(), 0).min(bits)).min(63);
        // Known to be smaller than the divisor.
        let zeros = known + bits - 64;
        if zeros >= bits || c > u64::MAX >> known {
            if rem { self.copy_low(d, x, sz) } else { self.emit(MInst::movi(d, 0)) }
            return Ok(());
        }
        let q = if rem { self.gpr(sz) } else { d };
        if bits <= 32 {
            // Whole product on 64 bits. The dividend must have a clean top half.
            let x = if bits == 32 && self.bits(i.va(), 0) > 32 {
                let t = self.gpr(Size::D);
                self.emit(MInst::new(O::MOVZX, Size::D).d(t).b(x));
                t
            } else {
                x
            };
            let (m, s, add) = magic_u(c, 32, zeros + 32 - bits);
            if !add {
                let p = self.gpr(Size::Q);
                if m <= i32::MAX as u64 {
                    self.emit(MInst::new(O::IMULI, Size::Q).d(p).a(x).i(m as i32));
                } else {
                    let t = self.gpr(Size::D);
                    self.emit(MInst::movi(t, m));
                    self.emit(MInst::new(O::IMUL, Size::Q).d(p).a(x).b(t));
                }
                self.emit(MInst::new(O::SHR, Size::Q).d(q).a(p).i(32 + s as i32));
            } else if c % 2 == 0 {
                // Halve first: the rest then has one bit less.
                let z = c.trailing_zeros();
                let h = self.gpr(Size::D);
                self.emit(MInst::new(O::SHR, Size::D).d(h).a(x).i(z as i32));
                let (m, s, _) = magic_u(c >> z, 32, z);
                let (p, t) = (self.gpr(Size::Q), self.gpr(Size::D));
                self.emit(MInst::movi(t, m));
                self.emit(MInst::new(O::IMUL, Size::Q).d(p).a(h).b(t));
                self.emit(MInst::new(O::SHR, Size::Q).d(q).a(p).i(32 + s as i32));
            } else {
                // ((x - high) >> 1) + high
                let (p, h, t) = (self.gpr(Size::Q), self.gpr(Size::Q), self.gpr(Size::D));
                self.emit(MInst::movi(t, m));
                self.emit(MInst::new(O::IMUL, Size::Q).d(p).a(x).b(t));
                self.emit(MInst::new(O::SHR, Size::Q).d(h).a(p).i(32));
                let (u, w, y) = (self.gpr(Size::D), self.gpr(Size::D), self.gpr(Size::D));
                self.emit(MInst::new(O::SUB, Size::D).d(u).a(x).b(h));
                self.emit(MInst::new(O::SHR, Size::D).d(w).a(u).i(1));
                self.emit(MInst::new(O::ADD, Size::D).d(y).a(w).b(h));
                self.emit(MInst::new(O::SHR, Size::D).d(q).a(y).i(s as i32 - 1));
            }
        } else {
            let (mut m, mut s, mut add) = magic_u(c, 64, zeros);
            let mut x2 = x;
            if add && c % 2 == 0 {
                let z = c.trailing_zeros();
                x2 = self.gpr(sz);
                self.emit(MInst::new(O::SHR, sz).d(x2).a(x).i(z as i32));
                (m, s, add) = magic_u(c >> z, 64, zeros + z);
            }
            let h = self.mul_high(x2, m, false);
            if !add {
                if s == 0 {
                    self.emit(MInst::copy(q, h));
                } else {
                    self.emit(MInst::new(O::SHR, sz).d(q).a(h).i(s as i32));
                }
            } else {
                let (u, w, y) = (self.gpr(sz), self.gpr(sz), self.gpr(sz));
                self.emit(MInst::new(O::SUB, sz).d(u).a(x2).b(h));
                self.emit(MInst::new(O::SHR, sz).d(w).a(u).i(1));
                self.emit(MInst::new(O::ADD, sz).d(y).a(w).b(h));
                self.emit(MInst::new(O::SHR, sz).d(q).a(y).i(s as i32 - 1));
            }
        }
        if rem {
            self.remainder(d, x, q, c, sz);
        }
        Ok(())
    }
    /// d = x - q * c
    fn remainder(&mut self, d: R, x: R, q: R, c: u64, sz: Size) {
        // All ones is -1 at this size: `q << 32` would be a shift by 0.
        if c == trunc(u64::MAX, 8 * sz.bytes()) {
            self.emit(MInst::new(O::ADD, sz).d(d).a(x).b(q));
            return;
        }
        let p = self.gpr(sz);
        match mul_steps(c) {
            Some((s, false)) if s[1].is_none() => match s[0].unwrap() {
                Step::Shl(n) => self.emit(MInst::new(O::SHL, sz).d(p).a(q).i(n as i32)),
                Step::Lea(n) => self.emit(MInst::new(O::LEA, sz).d(p).mem(Addr { base: q, idx: q, scale: n, disp: 0 })),
                Step::ShlSub(n) => {
                    // x - (q << n) + q
                    let (a, b) = (self.gpr(sz), self.gpr(sz));
                    self.emit(MInst::new(O::SHL, sz).d(a).a(q).i(n as i32));
                    self.emit(MInst::new(O::SUB, sz).d(b).a(q).b(a));
                    self.emit(MInst::new(O::ADD, sz).d(d).a(b).b(x));
                    return;
                }
                Step::AddShifted(_) => unreachable!(),
            },
            Some(([Some(Step::Lea(n)), Some(Step::Shl(k))], _)) => {
                let t = self.gpr(sz);
                self.emit(MInst::new(O::LEA, sz).d(t).mem(Addr { base: q, idx: q, scale: n, disp: 0 }));
                self.emit(MInst::new(O::SHL, sz).d(p).a(t).i(k as i32));
            }
            _ if c as i32 as i64 as u64 == c || sz == Size::D => {
                self.emit(MInst::new(O::IMULI, sz).d(p).a(q).i(c as i32));
            }
            _ => {
                let t = self.gpr(sz);
                self.emit(MInst::movi(t, c));
                self.emit(MInst::new(O::IMUL, sz).d(p).a(q).b(t));
            }
        }
        self.emit(MInst::new(O::SUB, sz).d(d).a(x).b(p));
    }

    fn sdiv_const(&mut self, i: Inst, d: R, c: i64, rem: bool) -> Res {
        let bits = i.ty.bits();
        let sz = wide(i.ty);
        let x = self.sign_extended(i.va(), Size::D)?;
        let wbits = 8 * sz.bytes();
        let abs = c.unsigned_abs();
        if abs == 1 {
            if rem {
                self.emit(MInst::movi(d, 0));
            } else if c == 1 {
                self.copy_low(d, x, sz);
            } else {
                self.emit(MInst::new(O::NEG, sz).d(d).a(x));
            }
            return Ok(());
        }
        // The most negative value of a narrow type is a power of two like another on 32 bits.
        let _ = bits;
        if abs.is_power_of_two() {
            let n = abs.trailing_zeros();
            let exact = i.flags.has(Fl::EXACT);
            let mut b = x;
            if !exact {
                // Rounds towards zero: adds 2^n - 1 to negative numbers.
                let t = if n == 1 {
                    let t = self.gpr(sz);
                    self.emit(MInst::new(O::SHR, sz).d(t).a(x).i(wbits as i32 - 1));
                    t
                } else {
                    let (s, t) = (self.gpr(sz), self.gpr(sz));
                    self.emit(MInst::new(O::SAR, sz).d(s).a(x).i(wbits as i32 - 1));
                    self.emit(MInst::new(O::SHR, sz).d(t).a(s).i((wbits - n) as i32));
                    t
                };
                b = self.gpr(sz);
                self.emit(MInst::new(O::ADD, sz).d(b).a(t).b(x));
            }
            if rem {
                // x - (b with its low bits cleared)
                let t = self.gpr(sz);
                if n < 31 {
                    self.emit(MInst::new(O::AND, sz).d(t).a(b).i(-(1i64 << n) as i32));
                } else {
                    let k = self.gpr(sz);
                    self.emit(MInst::new(O::SHR, sz).d(k).a(b).i(n as i32));
                    self.emit(MInst::new(O::SHL, sz).d(t).a(k).i(n as i32));
                }
                self.emit(MInst::new(O::SUB, sz).d(d).a(x).b(t));
            } else {
                let q = if c < 0 { self.gpr(sz) } else { d };
                self.emit(MInst::new(O::SAR, sz).d(q).a(b).i(n as i32));
                if c < 0 {
                    self.emit(MInst::new(O::NEG, sz).d(d).a(q));
                }
            }
            return Ok(());
        }
        let (m, s) = magic_s(c, wbits);
        let q = if rem { self.gpr(sz) } else { d };
        let half;
        if sz == Size::D {
            // The product on 64 bits, then its top half.
            let (w, p) = (self.gpr(Size::Q), self.gpr(Size::Q));
            self.emit(MInst::new(O::MOVSX, Size::D).d(w).b(x).sz2(Size::Q));
            self.emit(MInst::new(O::IMULI, Size::Q).d(p).a(w).i(m as i32));
            // x86 multiplies by the signed constant: exactly what the method wants, but for the correction when signs differ.
            if (c > 0 && m > 0) || (c < 0 && m < 0) {
                let (a, b) = (self.gpr(Size::Q), self.gpr(Size::Q));
                self.emit(MInst::new(O::SHR, Size::Q).d(a).a(p).i(63));
                self.emit(MInst::new(O::SAR, Size::Q).d(b).a(p).i(32 + s as i32));
                self.emit(MInst::new(O::ADD, Size::D).d(q).a(b).b(a));
                if rem {
                    self.remainder_s(d, x, q, c, sz);
                }
                return Ok(());
            }
            half = self.gpr(Size::Q);
            self.emit(MInst::new(O::SHR, Size::Q).d(half).a(p).i(32));
        } else {
            half = self.mul_high(x, m as u64, true);
        }
        let mut h = half;
        if c > 0 && m < 0 {
            let t = self.gpr(sz);
            self.emit(MInst::new(O::ADD, sz).d(t).a(h).b(x));
            h = t;
        } else if c < 0 && m > 0 {
            let t = self.gpr(sz);
            self.emit(MInst::new(O::SUB, sz).d(t).a(h).b(x));
            h = t;
        }
        let sign = self.gpr(sz);
        self.emit(MInst::new(O::SHR, sz).d(sign).a(h).i(wbits as i32 - 1));
        let mut t = h;
        if s > 0 {
            t = self.gpr(sz);
            self.emit(MInst::new(O::SAR, sz).d(t).a(h).i(s as i32));
        }
        self.emit(MInst::new(O::ADD, sz).d(q).a(t).b(sign));
        if rem {
            self.remainder_s(d, x, q, c, sz);
        }
        Ok(())
    }
    fn remainder_s(&mut self, d: R, x: R, q: R, c: i64, sz: Size) {
        if c > 0 {
            self.remainder(d, x, q, c as u64, sz);
        } else {
            let p = self.gpr(sz);
            if c as i32 as i64 == c {
                self.emit(MInst::new(O::IMULI, sz).d(p).a(q).i(c as i32));
            } else {
                let t = self.gpr(sz);
                self.emit(MInst::movi(t, c as u64));
                self.emit(MInst::new(O::IMUL, sz).d(p).a(q).b(t));
            }
            self.emit(MInst::new(O::SUB, sz).d(d).a(x).b(p));
        }
    }

    // ---- conversions ----

    pub(super) fn trunc(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if i.ty.is_vec() {
            return Err("x64: vector trunc (legal makes it a shuffle)".into());
        }
        let d = self.vreg_of(v);
        if i.ty == Ty::I1 {
            // 0 or 1.
            let k = self.f.inst(i.va());
            if k.op == Op::LShr && self.single(i.va()) && self.f.as_iconst(k.vb()).is_none() && k.ty.bits() >= 32 {
                let c = self.bit_flags(i.va(), 0);
                // (The flags must come after the zero.)
                let n = self.s.seq.pop().unwrap();
                let zero = self.gpr(Size::D);
                self.emit(MInst::movi(zero, 0));
                self.emit(n);
                self.set_from(c?, d, zero);
                return Ok(());
            }
            let a = self.reg(i.va())?;
            self.emit(MInst::new(O::AND, Size::D).d(d).a(a).i(1));
            return Ok(());
        }
        self.copy_of(v)
    }

    pub(super) fn extend(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if i.ty.is_vec() {
            return self.vec_extend(v);
        }
        let d = self.vreg_of(v);
        let s = self.f.ty(i.va());
        let bits = s.bits();
        if i.op == Op::ZExt {
            // (Otherwise it is only a name: see `same`.)
            if matches!(bits, 8 | 16 | 32)
                && let Some(m) = self.foldable_load(i.va(), bits / 8)
            {
                self.emit(MInst::new(O::MOVZX, exact(s)).d(d).mem(m));
                return Ok(());
            }
            let a = self.reg(i.va())?;
            self.zext_reg(d, a, bits);
            return Ok(());
        }
        let to = wide(i.ty);
        if bits == 1 {
            let o = self.origin(i.va());
            let is_cmp = matches!(self.f.op(o), Op::ICmp | Op::FCmp) && self.redo(o) && self.s.vmap[o.ix()].is_none();
            // x < y or x >= y, unsigned, neither a constant: the borrow is already the sign extension wanted, no need for zero, setcc and neg.
            if is_cmp && self.f.op(o) == Op::ICmp {
                let k = *self.f.inst(o);
                let p = k.ipred();
                if matches!(p, IPred::Ult | IPred::Uge) && self.f.as_iconst(k.va()).is_none() && self.f.as_iconst(k.vb()).is_none() {
                    let c = self.icmp_flags(o)?;
                    debug_assert_eq!(c, Cond::Cc(if p == IPred::Ult { Cc::B } else { Cc::Ae }));
                    // Any register will do, read twice: the borrow alone decides. One already there, so nothing new is defined by reading it.
                    let r = self.reg(k.va())?;
                    self.emit(MInst::new(O::SBB, to).d(d).a(r).b(r));
                    if p == IPred::Uge {
                        self.emit(MInst::new(O::NOT, to).d(d).a(d));
                    }
                    return Ok(());
                }
            }
            let t = self.gpr(Size::D);
            let a = if is_cmp {
                self.set_bool(o, t)?;
                t
            } else {
                self.reg(i.va())?
            };
            self.emit(MInst::new(O::NEG, to).d(d).a(a));
            return Ok(());
        }
        let m = MInst::new(O::MOVSX, exact(s)).d(d).sz2(to);
        if let Some(a) = self.foldable_load(i.va(), bits / 8) {
            self.emit(m.mem(a));
        } else {
            let a = self.reg(i.va())?;
            self.emit(m.b(a));
        }
        Ok(())
    }
}
