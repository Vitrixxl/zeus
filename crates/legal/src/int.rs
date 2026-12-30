//! Integers of odd widths, in the next register size, and wide ones, in 64-bit limbs. Bits above the width are garbage in
//! the last piece until `normalize` says otherwise.
use crate::rt::Rt;
use crate::{Lg, Res, UNSET, shape};
use zeus_ir::*;

impl Lg<'_> {
    /// Clears the bits above the width, or copies the sign there.
    pub fn normalize(&mut self, x: &[Val], bits: u32, signed: bool) -> Vec<Val> {
        let mut x = x.to_vec();
        let last = x.last_mut().unwrap();
        let w = self.ty(*last).bits();
        let extra = w - (bits - 1) % w - 1;
        if extra != 0 && w > 1 {
            *last = if signed { self.sext_in(*last, w - extra) } else { self.and_imm(*last, u64::MAX >> (64 - w + extra)) };
        }
        x
    }
    /// Copies the sign of the low `bits` bits above them.
    fn sext_in(&mut self, v: Val, bits: u32) -> Val {
        let ty = self.ty(v);
        if let Some(x) = self.f.as_iconst(v) {
            return self.int(ty, sext(x, bits) as u64);
        }
        if let 8 | 16 | 32 = bits {
            let low = self.cast(Op::Trunc, v, Ty::int(bits));
            return self.cast(Op::SExt, low, ty);
        }
        let n = ty.bits() - bits;
        let v = self.shift(Op::Shl, v, n);
        self.shift(Op::AShr, v, n)
    }
    /// Pieces of an integer of `from` bits extended or cut to `to` bits.
    pub fn int_cast(&mut self, x: &[Val], from: u32, to: Ty, signed: Option<bool>) -> Vec<Val> {
        let types = self.piece_types(to);
        let grows = to.bits() > from;
        let x = match signed {
            Some(s) if grows => self.normalize(x, from, s),
            _ => x.to_vec(),
        };
        let mut out: Vec<Val> = Vec::with_capacity(types.len());
        for (k, &t) in types.iter().enumerate() {
            let v = match x.get(k) {
                Some(&v) if self.ty(v).bits() > t.bits() => self.cast(Op::Trunc, v, t),
                Some(&v) => self.cast(if signed == Some(true) { Op::SExt } else { Op::ZExt }, v, t),
                None if signed == Some(true) => {
                    let top = out[x.len() - 1];
                    self.shift(Op::AShr, top, 63)
                }
                None => self.int(t, 0),
            };
            out.push(v);
        }
        out
    }

    pub fn scalar(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        use Op::*;
        let p = match i.op {
            Add | Sub | Mul | UDiv | SDiv | URem | SRem | Shl | LShr | AShr | And | Or | Xor => {
                let (a, b) = (self.get(i.va()), self.get(i.vb()));
                self.int_bin(v, i.op, i.ty.bits(), &a, &b)?
            }
            ICmp => {
                let ty = self.ty(i.va());
                let (a, b) = (self.get(i.va()), self.get(i.vb()));
                let p = i.ipred();
                let signed = p.is_signed();
                let (a, b) = if ty.is_int() { (self.normalize(&a, ty.bits(), signed), self.normalize(&b, ty.bits(), signed)) } else { (a, b) };
                vec![if a.len() == 1 { self.icmp(p, a[0], b[0]) } else { self.wide_icmp(p, &a, &b) }]
            }
            Trunc | ZExt | SExt => {
                let from = self.ty(i.va()).bits();
                let x = self.get(i.va());
                self.int_cast(&x, from, i.ty, Some(i.op == SExt).filter(|_| i.op != Trunc))
            }
            PtrToInt => {
                let x = self.cast(PtrToInt, i.va(), Ty::I64);
                self.int_cast(&[x], 64, i.ty, Some(false))
            }
            IntToPtr => {
                let bits = self.ty(i.va()).bits();
                let x = self.get(i.va());
                let x = self.int_cast(&x, bits, Ty::I64, Some(false))[0];
                vec![self.emit(Inst::un(IntToPtr, Ty::PTR, x))]
            }
            BitCast => self.scalar_bitcast(i.va(), i.ty)?,
            _ => self.float(v)?,
        };
        self.done(v, &p);
        Ok(())
    }

    pub fn int_bin(&mut self, v: Val, op: Op, bits: u32, a: &[Val], b: &[Val]) -> Res<Vec<Val>> {
        if a.len() > 1 {
            // One of the two is a carry.
            if op == Op::Add && v.is_some() {
                let i = *self.f.inst(v);
                for (x, y, o) in [(a, b, i.vb()), (b, a, i.va())] {
                    if i.op == Op::Add && self.most(o, &mut Vec::new(), 8) <= 1 && let Some(r) = self.add_bit(x, y[0]) {
                        return Ok(r);
                    }
                }
            }
            return match op {
                Op::UDiv | Op::SDiv | Op::URem | Op::SRem => self.wide_div(v, op, bits, a, b),
                _ => self.wide_bin(op, bits, a, b),
            };
        }
        // What each side needs above its width.
        let (na, nb) = match op {
            Op::UDiv | Op::URem | Op::LShr => (Some(false), Some(false)),
            Op::SDiv | Op::SRem => (Some(true), Some(true)),
            Op::AShr => (Some(true), Some(false)),
            Op::Shl => (None, Some(false)),
            _ => (None, None),
        };
        let a = na.map_or(a[0], |s| self.normalize(a, bits, s)[0]);
        let b = nb.map_or(b[0], |s| self.normalize(b, bits, s)[0]);
        Ok(vec![self.bin(op, a, b)])
    }

    /// `a + b + carry` or `a - b - borrow`, 64 bits, with the carry out, NONE when it cannot be set. `carry`: NONE for zero.
    fn carry(&mut self, sub: bool, a: Val, b: Val, carry: Val) -> (Val, Val) {
        let none = |v: Val| self.f.as_iconst(v) == Some(0);
        match (none(a), none(b)) {
            (true, true) if !sub && carry.is_some() => return (self.cast(Op::ZExt, carry, Ty::I64), Val::NONE),
            (_, true) if carry.is_none() => return (a, Val::NONE),
            (true, _) if carry.is_none() && !sub => return (b, Val::NONE),
            _ => {}
        }
        let zero = self.int(Ty::I8, 0);
        let i = if sub { Intrinsic::X86Subborrow64 } else { Intrinsic::X86Addcarry64 };
        let ty = self.ctx.types.find(&TypeDef::Struct { fields: [Ty::I8, Ty::I64].into(), packed: false }).unwrap();
        let r = self.intrin(i, ty, &[if carry.is_none() { zero } else { carry }, a, b]);
        (self.field(Ty::I64, r, 1), self.field(Ty::I8, r, 0))
    }
    /// Sum or difference of numbers in limbs, and the last carry (an i8, NONE when it cannot be set).
    pub fn add_limbs(&mut self, sub: bool, a: &[Val], b: &[Val]) -> (Vec<Val>, Val) {
        let mut c = Val::NONE;
        let mut out = Vec::with_capacity(a.len());
        for (&a, &b) in a.iter().zip(b) {
            let (r, next) = self.carry(sub, a, b, c);
            out.push(r);
            c = next;
        }
        (out, c)
    }
    /// The two sides of each limb of a sum that `add_limbs` made, without a carry in.
    fn terms(&self, a: &[Val]) -> Option<Vec<(Val, Val)>> {
        let from = |v: Val, n: u32| {
            let i = self.f.inst(v);
            let r = i.va();
            (i.op == Op::ExtractValue && i.b == n && self.f.op(r) == Op::Intrin && Intrinsic::from(self.f.inst(r).sub) == Intrinsic::X86Addcarry64).then_some(r)
        };
        let mut terms = Vec::with_capacity(a.len());
        let mut last = Val::NONE;
        for (k, &v) in a.iter().enumerate() {
            let i = self.f.inst(v);
            // The carry of the one below.
            let follows = |c: Val| if k == 0 { self.f.as_iconst(c) == Some(0) } else { last.is_some() && from(c, 0) == Some(last) };
            if let Some(r) = from(v, 1) {
                let args = self.f.args(r);
                if !follows(args[0]) {
                    return None;
                }
                terms.push((args[1], args[2]));
                last = r;
            } else if k > 0 && (i.op == Op::ZExt && follows(i.va()) || last.is_none() && self.f.as_iconst(v) == Some(0)) {
                terms.push((Val::NONE, Val::NONE));
                last = Val::NONE;
            } else {
                return None;
            }
        }
        Some(terms)
    }
    /// `a + bit`, where a is a sum already: the same one with a carry in. (`a[i] + b[i] + carry`, in any order.)
    fn add_bit(&mut self, a: &[Val], bit: Val) -> Option<Vec<Val>> {
        let terms = self.terms(a)?;
        self.stale.extend(a);
        let zero = self.int(Ty::I64, 0);
        let mut c = self.cast(Op::Trunc, bit, Ty::I8);
        let mut out = Vec::with_capacity(a.len());
        for (x, y) in terms {
            let (x, y) = if x.is_none() { (zero, zero) } else { (x, y) };
            let (r, next) = self.carry(false, x, y, c);
            out.push(r);
            c = next;
        }
        Some(out)
    }
    /// The largest number that `v`, of the original function or not, can be. `open`: phis being looked at, taken for 0 or 1 until something says otherwise.
    pub fn most(&self, v: Val, open: &mut Vec<Val>, depth: u32) -> u128 {
        let ty = self.f.ty(v);
        if !ty.is_int() || ty.bits() > 128 {
            return u128::MAX;
        }
        let all = u128::MAX >> (128 - ty.bits());
        if ty.bits() == 1 || depth == 0 {
            return all;
        }
        let i = *self.f.inst(v);
        let number = |v: Val| -> Option<u128> {
            let b = self.f.const_bytes(v).filter(|b| b.len() <= 16)?;
            Some(b.iter().enumerate().fold(0u128, |n, (k, &b)| n | (b as u128) << (8 * k)))
        };
        let t = match i.op {
            Op::IConst | Op::WConst | Op::Zero => number(v).unwrap_or(all),
            Op::ZExt | Op::Trunc | Op::Freeze => self.most(i.va(), open, depth - 1),
            Op::Add => self.most(i.va(), open, depth - 1).checked_add(self.most(i.vb(), open, depth - 1)).unwrap_or(all),
            Op::And => self.most(i.va(), open, depth - 1).min(self.most(i.vb(), open, depth - 1)),
            Op::LShr => match number(i.vb()) {
                Some(n) if n < 128 => self.most(i.va(), open, depth - 1) >> n,
                _ => all,
            },
            Op::Select => self.most(i.vb(), open, depth - 1).max(self.most(i.vc(), open, depth - 1)),
            // Done already: its pieces.
            Op::Nop if v.ix() < self.parts.len() && self.parts[v.ix()] != UNSET => {
                let (at, n) = self.parts[v.ix()];
                let p = &self.pool[at as usize..(at + n) as usize];
                let sum = |t: u128, k: usize, x: u128| if k == 0 { t.checked_add(x) } else if x >> 64 == 0 { t.checked_add(x << 64) } else { None };
                match self.terms(p) {
                    Some(terms) => terms.iter().enumerate().filter(|t| t.1.0.is_some()).try_fold(0, |t, (k, &(x, y))| {
                        sum(t, k, self.most(x, open, depth - 1) + self.most(y, open, depth - 1))
                    }),
                    None => p.iter().enumerate().try_fold(0, |t, (k, &x)| sum(t, k, self.most(x, open, depth - 1))),
                }
                .unwrap_or(all)
            }
            Op::ExtractValue if ty == Ty::I8 && i.b == 0 && self.f.op(i.va()) == Op::Intrin => match Intrinsic::from(self.f.inst(i.va()).sub) {
                Intrinsic::X86Addcarry64 | Intrinsic::X86Addcarry32 | Intrinsic::X86Subborrow64 | Intrinsic::X86Subborrow32 => 1,
                _ => all,
            },
            Op::Phi if open.contains(&v) => 1,
            Op::Phi if open.len() < 4 => {
                open.push(v);
                let t = self.f.phi_pairs(v).map(|p| self.most(p.0, open, depth - 1)).max().unwrap_or(all);
                open.pop();
                // (True of the first turn, and of the next one if it was of this one.)
                if t <= 1 { t } else { all }
            }
            _ => all,
        };
        if t > all { all } else { t }
    }

    /// Full product of two limbs.
    pub fn mul_wide(&mut self, a: Val, b: Val, signed: bool) -> (Val, Val) {
        let zero = self.int(Ty::I64, 0);
        for (x, y) in [(a, b), (b, a)] {
            match self.f.as_iconst(x) {
                Some(0) => return (zero, zero),
                Some(1) => return (y, if signed { self.shift(Op::AShr, y, 63) } else { zero }),
                _ => {}
            }
        }
        let ty = self.ctx.types.find(&TypeDef::Struct { fields: [Ty::I64, Ty::I64].into(), packed: false }).unwrap();
        let r = self.intrin(if signed { Intrinsic::SMulWide } else { Intrinsic::UMulWide }, ty, &[a, b]);
        (self.field(Ty::I64, r, 0), self.field(Ty::I64, r, 1))
    }
    /// Is this limb the sign of `low`, all over?
    fn is_sign_of(&self, high: Val, low: Val) -> bool {
        let i = self.f.inst(high);
        i.op == Op::AShr && i.va() == low && self.f.as_iconst(i.vb()) == Some(63)
    }

    pub fn wide_bin(&mut self, op: Op, bits: u32, a: &[Val], b: &[Val]) -> Res<Vec<Val>> {
        Ok(match op {
            Op::And | Op::Or | Op::Xor => a.iter().zip(b).map(|(&a, &b)| self.bin(op, a, b)).collect(),
            Op::Add | Op::Sub => self.add_limbs(op == Op::Sub, a, b).0,
            Op::Mul => self.wide_mul(a, b),
            Op::Shl | Op::LShr | Op::AShr => {
                let a = if op == Op::Shl { a.to_vec() } else { self.normalize(a, bits, op == Op::AShr) };
                self.wide_shift(op, &a, b[0])
            }
            _ => unreachable!(),
        })
    }
    fn wide_mul(&mut self, a: &[Val], b: &[Val]) -> Vec<Val> {
        let n = a.len();
        if n == 2 && self.is_sign_of(a[1], a[0]) && self.is_sign_of(b[1], b[0]) {
            // Both were sign-extended from 64 bits.
            let (lo, hi) = self.mul_wide(a[0], b[0], true);
            return vec![lo, hi];
        }
        if n == 2 {
            let (lo, hi) = self.mul_wide(a[0], b[0], false);
            let (x, y) = (self.bin(Op::Mul, a[0], b[1]), self.bin(Op::Mul, a[1], b[0]));
            let hi = self.bin(Op::Add, hi, x);
            return vec![lo, self.bin(Op::Add, hi, y)];
        }
        // Row by row.
        let zero = self.int(Ty::I64, 0);
        let mut acc = vec![zero; n];
        for i in 0..n {
            let (mut lows, mut highs) = (vec![zero; n], vec![zero; n]);
            for j in 0..n - i {
                let (lo, hi) = if i + j + 1 < n { self.mul_wide(a[i], b[j], false) } else { (self.bin(Op::Mul, a[i], b[j]), zero) };
                lows[i + j] = lo;
                if i + j + 1 < n {
                    highs[i + j + 1] = hi;
                }
            }
            acc = self.add_limbs(false, &acc, &lows).0;
            acc = self.add_limbs(false, &acc, &highs).0;
        }
        acc
    }

    /// High half of `hi:lo` shifted left by `n` (0 to 63), or low half shifted right.
    fn funnel(&mut self, left: bool, hi: Val, lo: Val, n: Val) -> Val {
        if let Some(k) = self.f.as_iconst(n) {
            let k = k as u32;
            if k == 0 {
                return if left { hi } else { lo };
            }
            if self.f.as_iconst(if left { lo } else { hi }) == Some(0) {
                return if left { self.shift(Op::Shl, hi, k) } else { self.shift(Op::LShr, lo, k) };
            }
        }
        self.intrin(if left { Intrinsic::Fshl } else { Intrinsic::Fshr }, Ty::I64, &[hi, lo, n])
    }
    /// `a` must be normalized for right shifts. A count of the width or more gives anything.
    fn wide_shift(&mut self, op: Op, a: &[Val], n: Val) -> Vec<Val> {
        let len = a.len();
        let left = op == Op::Shl;
        let fill = if op == Op::AShr { self.shift(Op::AShr, a[len - 1], 63) } else { self.int(Ty::I64, 0) };
        let limb = |i: isize| if i < 0 || i >= len as isize { fill } else { a[i as usize] };
        if let Some(n) = self.f.as_iconst(n) {
            let (words, bits) = ((n / 64) as isize, self.int(Ty::I64, n % 64));
            return (0..len as isize)
                .map(|i| {
                    if left {
                        self.funnel(true, limb(i - words), limb(i - words - 1), bits)
                    } else {
                        self.funnel(false, limb(i + words + 1), limb(i + words), bits)
                    }
                })
                .collect();
        }
        // The bits first, then whole limbs by powers of two.
        let bits = self.and_imm(n, 63);
        let mut x: Vec<Val> = (0..len as isize)
            .map(|i| match (left, i) {
                (true, 0) => self.bin(Op::Shl, a[0], bits),
                (true, _) => self.funnel(true, limb(i), limb(i - 1), bits),
                (false, _) if i as usize == len - 1 => self.bin(op, a[len - 1], bits),
                (false, _) => self.funnel(false, limb(i + 1), limb(i), bits),
            })
            .collect();
        let mut step = 1;
        while step < len {
            let bit = self.and_imm(n, 64 * step as u64);
            let far = self.icmp0(IPred::Ne, bit);
            x = (0..len)
                .map(|i| {
                    let from = if left { i.checked_sub(step) } else { Some(i + step) };
                    let other = from.and_then(|k| x.get(k).copied()).unwrap_or(fill);
                    self.select(far, other, x[i])
                })
                .collect();
            step *= 2;
        }
        x
    }

    /// Compares normalized numbers of several limbs.
    pub fn wide_icmp(&mut self, p: IPred, a: &[Val], b: &[Val]) -> Val {
        let top = a.len() - 1;
        if matches!(p, IPred::Eq | IPred::Ne) {
            let mut all = self.int(Ty::I64, 0);
            if b.iter().all(|&b| self.f.as_iconst(b) == Some(u64::MAX)) {
                // All ones: and is as good and needs no constant.
                all = self.int(Ty::I64, u64::MAX);
                for &a in a {
                    all = self.bin(Op::And, all, a);
                }
                let ones = self.int(Ty::I64, u64::MAX);
                return self.icmp(p, all, ones);
            }
            for (&a, &b) in a.iter().zip(b) {
                let x = self.bin(Op::Xor, a, b);
                all = self.bin(Op::Or, all, x);
            }
            return self.icmp0(p, all);
        }
        // Signs alone, or a high half that is all there is.
        if b.iter().all(|&b| self.f.as_iconst(b) == Some(0)) && matches!(p, IPred::Slt | IPred::Sge) {
            return self.icmp0(p, a[top]);
        }
        if b.iter().all(|&b| self.f.as_iconst(b) == Some(u64::MAX)) && matches!(p, IPred::Sgt | IPred::Sle) {
            return self.icmp0(if p == IPred::Sgt { IPred::Sge } else { IPred::Slt }, a[top]);
        }
        // a < b is the borrow of a - b; a <= b is the contrary of b < a.
        let (mut a, mut b) = (a.to_vec(), b.to_vec());
        let swap = matches!(p, IPred::Ugt | IPred::Sgt | IPred::Ule | IPred::Sle);
        if swap {
            std::mem::swap(&mut a, &mut b);
        }
        if p.is_signed() {
            a[top] = self.xor_imm(a[top], 1 << 63);
            b[top] = self.xor_imm(b[top], 1 << 63);
        }
        let (_, c) = self.add_limbs(true, &a, &b);
        let less = matches!(p, IPred::Ugt | IPred::Sgt | IPred::Ult | IPred::Slt);
        if c.is_none() {
            return self.int(Ty::I1, !less as u64);
        }
        self.icmp0(if less { IPred::Ne } else { IPred::Eq }, c)
    }

    pub fn wide_div(&mut self, v: Val, op: Op, bits: u32, a: &[Val], b: &[Val]) -> Res<Vec<Val>> {
        let signed = matches!(op, Op::SDiv | Op::SRem);
        let (a, b) = (self.normalize(a, bits, signed), self.normalize(b, bits, signed));
        if !signed && a[1..].iter().chain(&b[1..]).all(|&x| self.f.as_iconst(x) == Some(0)) {
            let mut out = vec![self.int(Ty::I64, 0); a.len()];
            out[0] = self.emit(Inst::bin(op, Ty::I64, a[0], b[0]));
            return Ok(out);
        }
        if a.len() == 2 {
            let f = match op {
                Op::UDiv => Rt::UDivTi,
                Op::SDiv => Rt::SDivTi,
                Op::URem => Rt::URemTi,
                _ => Rt::SRemTi,
            };
            return self.rt(f, &[a[0], a[1], b[0], b[1]]);
        }
        // Signs apart, then one bit at a time.
        let top = a.len() - 1;
        let abs = |l: &mut Self, x: &[Val], s: Val| -> Vec<Val> {
            let y: Vec<Val> = x.iter().map(|&x| l.bin(Op::Xor, x, s)).collect();
            l.add_limbs(true, &y, &vec![s; y.len()]).0
        };
        let (mut x, mut y) = (a.clone(), b.clone());
        let (mut sa, mut sb) = (Val::NONE, Val::NONE);
        if signed {
            sa = self.shift(Op::AShr, a[top], 63);
            sb = self.shift(Op::AShr, b[top], 63);
            x = abs(self, &a, sa);
            y = abs(self, &b, sb);
        }
        let (q, r) = self.long_division(v, &x, &y);
        let quotient = matches!(op, Op::UDiv | Op::SDiv);
        let out = if quotient { q } else { r };
        if !signed {
            return Ok(out);
        }
        let s = if quotient { self.bin(Op::Xor, sa, sb) } else { sa };
        Ok(abs(self, &out, s))
    }
    /// Shift and subtract, for all the bits: quotient and remainder.
    fn long_division(&mut self, v: Val, a: &[Val], b: &[Val]) -> (Vec<Val>, Vec<Val>) {
        let n = a.len();
        let (before, after) = self.split(v);
        let body = self.block_after(before);
        self.f.push(before, Inst::br(body));
        let end = self.f.push(body, Inst::br(after));
        self.at = end;
        let zero = self.int(Ty::I64, 0);
        let count = self.int(Ty::I32, 64 * n as u64);
        let phi = |l: &mut Self, ty: Ty, first: Val| {
            let p = l.f.phi(ty, &[(first, before), (first, body)]);
            l.emit(p)
        };
        let left = phi(self, Ty::I32, count);
        // The dividend leaves by the top while the quotient enters by the bottom.
        let q: Vec<Val> = a.iter().map(|&x| phi(self, Ty::I64, x)).collect();
        let r: Vec<Val> = a.iter().map(|_| phi(self, Ty::I64, zero)).collect();
        let one = self.int(Ty::I64, 1);
        let both: Vec<Val> = q.iter().chain(&r).copied().collect();
        let mut shifted = self.wide_shift(Op::Shl, &both, one);
        let r2 = shifted.split_off(n);
        // The bit that left the remainder: it is then larger than any divisor.
        let out = self.shift(Op::LShr, r[n - 1], 63);
        let (d, borrow) = self.add_limbs(true, &r2, b);
        let mut fits = if borrow.is_none() { self.int(Ty::I1, 1) } else { self.icmp0(IPred::Eq, borrow) };
        let carried = self.icmp0(IPred::Ne, out);
        fits = self.bin(Op::Or, fits, carried);
        let bit = self.cast(Op::ZExt, fits, Ty::I64);
        shifted[0] = self.bin(Op::Or, shifted[0], bit);
        let r2: Vec<Val> = d.iter().zip(&r2).map(|(&d, &r)| self.select(fits, d, r)).collect();
        let minus = self.int(Ty::I32, u64::MAX);
        let next = self.bin(Op::Add, left, minus);
        let more = self.icmp0(IPred::Ne, next);
        for (phi, new) in std::iter::once((left, next)).chain(q.iter().copied().zip(shifted.iter().copied())).chain(r.iter().copied().zip(r2.iter().copied())) {
            let a = self.f.inst(phi).a as usize;
            self.f.extra[a + 2] = new.0;
        }
        self.f.insts[end.ix()] = Inst::cond_br(more, body, after);
        self.at = v;
        (shifted, r2)
    }

    // ---- bits ----

    /// The bits of any scalar or vector as an integer: 64-bit limbs, or one smaller piece.
    pub fn to_bits(&mut self, v: Val) -> Res<Vec<Val>> {
        let ty = self.ty(v);
        let x = self.canon(v)?;
        Ok(match ty.kind() {
            Kind::Int(_) | Kind::F16 | Kind::BF16 => x,
            Kind::Ptr | Kind::F32 | Kind::F64 => vec![self.bitcast(x[0], Ty::int(ty.bits()))],
            Kind::F128 => {
                let t = self.bitcast(x[0], Ty::vec(2, Ty::I64).unwrap());
                vec![self.extract(t, 0), self.extract(t, 1)]
            }
            Kind::F80 => {
                let s = self.stack(16, 4);
                self.emit(Inst::store(x[0], s, Mem::plain(4)));
                let hi = self.offset(s, 8);
                let lo = self.emit(Inst::load(Ty::I64, s, Mem::plain(4)));
                let hi = self.emit(Inst::load(Ty::I16, hi, Mem::plain(3)));
                vec![lo, self.cast(Op::ZExt, hi, Ty::I64)]
            }
            Kind::Vec { .. } => self.lanes_to_bits(ty, &x)?,
            _ => return Err(format!("bitcast of {ty:?}")),
        })
    }
    /// The contrary.
    pub fn from_bits(&mut self, ty: Ty, x: &[Val]) -> Res<Vec<Val>> {
        Ok(match ty.kind() {
            Kind::Int(_) | Kind::F16 | Kind::BF16 => {
                let t = self.piece_types(ty);
                x.iter().zip(t).map(|(&x, t)| if self.ty(x).bits() > t.bits() { self.cast(Op::Trunc, x, t) } else { self.cast(Op::ZExt, x, t) }).collect()
            }
            Kind::Ptr | Kind::F32 | Kind::F64 => vec![self.bitcast(x[0], ty)],
            Kind::F128 => {
                let t = self.build(Ty::I64, x)[0];
                vec![self.bitcast(t, ty)]
            }
            Kind::F80 => {
                let s = self.stack(16, 4);
                self.emit(Inst::store(x[0], s, Mem::plain(4)));
                let hi = self.offset(s, 8);
                let top = self.cast(Op::Trunc, x[1], Ty::I16);
                self.emit(Inst::store(top, hi, Mem::plain(3)));
                vec![self.emit(Inst::load(ty, s, Mem::plain(4)))]
            }
            Kind::Vec { .. } => self.bits_to_lanes(ty, x)?,
            _ => return Err(format!("bitcast to {ty:?}")),
        })
    }
    fn scalar_bitcast(&mut self, v: Val, to: Ty) -> Res<Vec<Val>> {
        let x = self.to_bits(v)?;
        self.from_bits(to, &x)
    }
    pub fn std(&self, bits: u32) -> Ty {
        shape::std_int(bits).unwrap()
    }
}
