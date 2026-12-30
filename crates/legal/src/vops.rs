//! Integer operations on one legal vector: the instruction when there is one, a few others when there is not.
use crate::shape::Caps;
use crate::{Lg, shape};
use zeus_ir::*;

/// Is every lane of `v` the same constant, or a shuffle of one lane? That is what shift instructions take as a count.
fn is_splat(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Shuffle => {
            let m = &f.extra[i.c as usize..][..i.ty.lanes() as usize];
            m[0] < i.ty.lanes() && m.iter().all(|x| *x == m[0])
        }
        Op::Zero => true,
        Op::WConst => {
            let w = i.ty.scalar().store_bytes() as usize;
            f.const_bytes(v).is_some_and(|b| b.chunks(w).all(|c| c == &b[..w]))
        }
        _ => false,
    }
}

/// Does the machine have this integer operation on this legal type? `b`: its second operand.
pub fn has(c: Caps, f: &Func, op: Op, ty: Ty, b: Val) -> bool {
    let w = ty.scalar().bits();
    match op {
        Op::Add | Op::Sub | Op::And | Op::Or | Op::Xor => true,
        Op::Mul => w == 16 || w == 32 && c.sse41,
        Op::Shl | Op::LShr | Op::AShr => {
            w != 8 && !(w == 64 && op == Op::AShr) && (is_splat(f, b) || c.avx2 && w >= 32)
        }
        _ => false,
    }
}
pub fn has_icmp(c: Caps, ty: Ty, p: IPred) -> bool {
    ty.scalar().bits() != 64 || c.sse42 || c.sse41 && matches!(p, IPred::Eq | IPred::Ne)
}
/// Min, max, abs, saturating additions.
pub fn has_intrin(c: Caps, i: Intrinsic, ty: Ty) -> bool {
    use Intrinsic::*;
    let w = ty.scalar().bits();
    match i {
        UMin | UMax => w == 8 || w < 64 && c.sse41,
        SMin | SMax => w == 16 || w < 64 && c.sse41,
        Abs => w < 64 && c.ssse3,
        SAddSat | UAddSat | SSubSat | USubSat => w <= 16,
        _ => false,
    }
}

impl Lg<'_> {
    pub fn vbin(&mut self, op: Op, a: Val, b: Val, _: Fl) -> Val {
        let ty = self.ty(a);
        if op == Op::Mul
            && ty.scalar() == Ty::I32
            && let Some(r) = self.mul_shorts(a, b)
        {
            return r;
        }
        if has(self.c, self.f, op, ty, b) {
            return self.bin(op, a, b);
        }
        match op {
            Op::Mul => self.vmul(a, b),
            Op::Shl | Op::LShr | Op::AShr => self.vshift_var(op, a, b),
            _ => unreachable!("{op:?}"),
        }
    }

    // ---- multiplication ----

    pub fn lanes_as(&self, ty: Ty, w: u32) -> Ty {
        Ty::vec(ty.bits() / w, Ty::int(w)).unwrap()
    }
    /// 64-bit products of the even 32-bit lanes.
    pub fn mul_even(&mut self, a: Val, b: Val, signed: bool) -> Val {
        use Intrinsic::*;
        let t = self.lanes_as(self.ty(a), 64);
        let i = match (signed, t.bits() == 256) {
            (false, false) => X86Pmuludq128,
            (false, true) => X86Pmuludq256,
            (true, false) => X86Pmuldq128,
            (true, true) => X86Pmuldq256,
        };
        let (a, b) = (self.even32(a), self.even32(b));
        let (a, b) = (self.bitcast(a, t), self.bitcast(b, t));
        self.intrin(i, t, &[a, b])
    }
    /// Odd 32-bit lanes moved to the even places.
    fn odds(&mut self, a: Val) -> Val {
        let t = self.lanes_as(self.ty(a), 32);
        let a = self.bitcast(a, t);
        if self.const_splat(a).is_some() {
            return a;
        }
        self.shuffle1(a, &(0..t.lanes()).map(|i| i | 1).collect::<Vec<_>>())
    }
    fn vmul(&mut self, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        if let Some(k) = self.const_splat(b)
            && k.is_power_of_two()
        {
            return self.vshift(Op::Shl, a, k.trailing_zeros());
        }
        match w {
            8 => {
                // Even and odd bytes apart, in 16-bit lanes.
                let t = self.lanes_as(ty, 16);
                let (x, y) = (self.bitcast(a, t), self.bitcast(b, t));
                let even = self.bin(Op::Mul, x, y);
                let even = self.and_imm(even, 0xff);
                let x = self.shift(Op::LShr, x, 8);
                let y = self.and_imm(y, 0xff00);
                let odd = self.bin(Op::Mul, x, y);
                let r = self.bin(Op::Or, even, odd);
                self.bitcast(r, ty)
            }
            32 => {
                let even = self.mul_even(a, b, false);
                let (x, y) = (self.odds(a), self.odds(b));
                let odd = self.mul_even(x, y, false);
                let (e, o) = (self.bitcast(even, ty), self.bitcast(odd, ty));
                let (e, o) = (self.shuffle1(e, &[0, 2, u32::MAX, u32::MAX]), self.shuffle1(o, &[0, 2, u32::MAX, u32::MAX]));
                self.shuffle(e, o, ty, &[0, 4, 1, 5])
            }
            _ => {
                let low = self.mul_even(a, b, false);
                let (za, zb) = (self.small(a), self.small(b));
                if za && zb {
                    return low;
                }
                let mut high = Val::NONE;
                for (x, y, zero) in [(a, b, za), (b, a, zb)] {
                    if zero {
                        continue;
                    }
                    let x = self.shift(Op::LShr, x, 32);
                    let p = self.mul_even(x, y, false);
                    high = if high.is_none() { p } else { self.bin(Op::Add, high, p) };
                }
                let high = self.shift(Op::Shl, high, 32);
                self.bin(Op::Add, low, high)
            }
        }
    }
    /// Are the high 32 bits of each 64-bit lane zeros, or anything?
    fn small(&self, v: Val) -> bool {
        (0..self.ty(v).bits() / 64).all(|n| self.zero32(v, 2 * n + 1, 8))
    }
    /// The same for the 32 bits number `n` of a vector.
    fn zero32(&self, v: Val, n: u32, depth: u32) -> bool {
        let i = *self.f.inst(v);
        if depth == 0 || !i.ty.is_vec() {
            return false;
        }
        let w = i.ty.scalar().bits();
        if matches!(w, 32 | 64)
            && let Some(l) = self.const_lanes(v)
        {
            return (l[(32 * n / w) as usize] >> (32 * n % w)) as u32 == 0;
        }
        match i.op {
            Op::BitCast => self.zero32(i.va(), n, depth - 1),
            Op::And => self.zero32(i.va(), n, depth - 1) || self.zero32(i.vb(), n, depth - 1),
            Op::Or | Op::Xor => self.zero32(i.va(), n, depth - 1) && self.zero32(i.vb(), n, depth - 1),
            Op::ZExt => w == 64 && n % 2 == 1,
            Op::LShr => w == 64 && n % 2 == 1 && self.const_splat(i.vb()).is_some_and(|k| k >= 32),
            Op::Shuffle if w == 32 => {
                let m = self.f.extra[i.c as usize + n as usize];
                let lanes = self.ty(i.va()).lanes();
                m == u32::MAX || if m < lanes { self.zero32(i.va(), m, depth - 1) } else { self.zero32(i.vb(), m - lanes, depth - 1) }
            }
            _ => false,
        }
    }
    /// The simplest value with the same even 32-bit lanes: a product only reads those.
    fn even32(&mut self, mut v: Val) -> Val {
        // Lanes of a constant that keep all of what they are anded with.
        let keeps = |this: &Self, v: Val, n: u32| {
            let w = this.ty(v).scalar().bits();
            matches!(w, 32 | 64) && this.const_lanes(v).is_some_and(|l| (l[(32 * n / w) as usize] >> (32 * n % w)) as u32 == u32::MAX)
        };
        for _ in 0..8 {
            let i = *self.f.inst(v);
            let pairs = i.ty.bits() / 64;
            match i.op {
                Op::BitCast if self.ty(i.va()).is_vec() => v = i.va(),
                Op::And if (0..pairs).all(|n| keeps(self, i.vb(), 2 * n)) => v = i.va(),
                Op::And if (0..pairs).all(|n| keeps(self, i.va(), 2 * n)) => v = i.vb(),
                Op::Shuffle if i.ty.scalar().bits() == 32 && self.ty(i.va()) == i.ty => {
                    // The lanes taken from `x & constant`.
                    let k = *self.f.inst(i.va());
                    let m: Vec<u32> = (0..2 * pairs).map(|n| if n % 2 == 0 { self.f.extra[(i.c + n) as usize] } else { u32::MAX }).collect();
                    let all = |this: &Self, c: Val| m.iter().step_by(2).all(|&m| m < 2 * pairs && keeps(this, c, m));
                    if k.op != Op::And {
                        break;
                    }
                    let x = if all(self, k.vb()) {
                        k.va()
                    } else if all(self, k.va()) {
                        k.vb()
                    } else {
                        break;
                    };
                    return self.shuffle1(x, &m);
                }
                _ => break,
            }
        }
        v
    }
    /// High halves of the products.
    pub fn mul_high(&mut self, a: Val, b: Val, signed: bool) -> Val {
        use Intrinsic::*;
        let ty = self.ty(a);
        if ty.scalar() == Ty::I16 {
            let i = match (signed, ty.bits() == 256) {
                (false, false) => X86Pmulhuw128,
                (false, true) => X86Pmulhuw256,
                (true, false) => X86Pmulhw128,
                (true, true) => X86Pmulhw256,
            };
            return self.intrin(i, ty, &[a, b]);
        }
        if signed && !self.c.sse41 {
            // The unsigned one, corrected for each negative operand.
            let h = self.mul_high(a, b, false);
            let (sa, sb) = (self.shift(Op::AShr, a, 31), self.shift(Op::AShr, b, 31));
            let (x, y) = (self.bin(Op::And, sa, b), self.bin(Op::And, sb, a));
            let h = self.bin(Op::Sub, h, x);
            return self.bin(Op::Sub, h, y);
        }
        let even = self.mul_even(a, b, signed);
        let (x, y) = (self.odds(a), self.odds(b));
        let odd = self.mul_even(x, y, signed);
        let even = self.odds(even);
        let odd = self.bitcast(odd, ty);
        let n = ty.lanes();
        self.shuffle(even, odd, ty, &(0..n).map(|i| if i % 2 == 0 { i } else { n + i }).collect::<Vec<_>>())
    }

    // ---- shifts ----

    fn vshift_var(&mut self, op: Op, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let ones = trunc(u64::MAX, w);
        if let Some(n) = self.const_splat(b) {
            let n = n.min(w as u64 - 1) as u32;
            return match (w, op) {
                (8, Op::Shl | Op::LShr) => {
                    let x = self.bitcast(a, self.lanes_as(ty, 16));
                    let x = self.shift(op, x, n);
                    let x = self.bitcast(x, ty);
                    self.and_imm(x, if op == Op::Shl { ones << n } else { ones >> n })
                }
                (8, _) if n == 7 => {
                    let z = self.f.zero(ty);
                    let m = self.icmp(IPred::Slt, a, z);
                    self.emit(Inst::un(Op::SExt, ty, m))
                }
                (8, _) => {
                    let x = self.vshift(Op::LShr, a, n);
                    let s = self.splat(ty, 0x80 >> n);
                    let x = self.bin(Op::Xor, x, s);
                    self.bin(Op::Sub, x, s)
                }
                // Only the arithmetic shift of 64-bit lanes is left: 32 bits at a time.
                _ => {
                    let t = self.lanes_as(ty, 32);
                    let x = self.bitcast(a, t);
                    let k = t.lanes();
                    let r = if n >= 32 {
                        let sign = self.shift(Op::AShr, x, 31);
                        let low = self.shift(Op::AShr, x, n - 32);
                        self.shuffle(low, sign, t, &(0..k).map(|i| if i % 2 == 0 { i + 1 } else { k + i }).collect::<Vec<_>>())
                    } else {
                        let high = self.shift(Op::AShr, x, n);
                        let low = self.shift(Op::LShr, a, n);
                        let low = self.bitcast(low, t);
                        self.shuffle(low, high, t, &(0..k).map(|i| if i % 2 == 0 { i } else { k + i }).collect::<Vec<_>>())
                    };
                    self.bitcast(r, ty)
                }
            };
        }
        if w == 64 && op == Op::AShr && (self.c.avx2 || is_splat(self.f, b)) {
            // Logical, then the sign spread from where it went.
            let s = self.splat(ty, 1 << 63);
            let s = self.bin(Op::LShr, s, b);
            let x = self.bin(Op::LShr, a, b);
            let x = self.bin(Op::Xor, x, s);
            return self.bin(Op::Sub, x, s);
        }
        if w == 8 && is_splat(self.f, b) {
            // In 16-bit lanes; the bits that came from the neighbour are cut by the same shift of all ones.
            let t = self.lanes_as(ty, 16);
            let n = self.bitcast(b, t);
            let n = self.and_imm(n, 0xff);
            let n = self.shuffle1(n, &vec![0; t.lanes() as usize]);
            let logical = if op == Op::Shl { Op::Shl } else { Op::LShr };
            let x = self.bitcast(a, t);
            let x = self.bin(logical, x, n);
            let m = self.splat(t, 0xffff);
            let m = self.bin(logical, m, n);
            let m = self.bitcast(m, ty);
            let m = self.shuffle1(m, &vec![(op != Op::Shl) as u32; ty.lanes() as usize]);
            let x = self.bitcast(x, ty);
            let x = self.bin(Op::And, x, m);
            if op != Op::AShr {
                return x;
            }
            let s = self.splat(t, 0x8080);
            let s = self.bin(Op::LShr, s, n);
            let s = self.bitcast(s, ty);
            let s = self.shuffle1(s, &vec![1; ty.lanes() as usize]);
            let x = self.bin(Op::Xor, x, s);
            return self.bin(Op::Sub, x, s);
        }
        if w == 16
            && op != Op::Shl
            && let Some(l) = self.const_lanes(b)
            && l.iter().all(|&n| n < 16 && n >= if op == Op::AShr { 2 } else { 1 })
        {
            // The high half of a product by 2^(16 - n).
            let k: Vec<u64> = l.iter().map(|&n| 1 << (16 - n)).collect();
            let k = self.vconst(ty, &k);
            return self.mul_high(a, k, op == Op::AShr);
        }
        if op == Op::Shl
            && (16..=32).contains(&w)
            && let Some(l) = self.const_lanes(b)
        {
            let k: Vec<u64> = l.iter().map(|&n| if n < w as u64 { 1 << n } else { 0 }).collect();
            let k = self.vconst(ty, &k);
            return self.vbin(Op::Mul, a, k, Fl::NONE);
        }
        if w == 8 {
            return match self.const_lanes(b) {
                Some(l) => self.shift_bytes_const(op, a, &l),
                None => self.shift_bytes(op, a, b),
            };
        }
        if w == 16 {
            return self.shift_pairs(op, a, b);
        }
        if op == Op::Shl && w == 32 {
            // 2^b through the exponent of a float.
            let e = self.shift(Op::Shl, b, 23);
            let one = self.splat(ty, 0x3f80_0000);
            let e = self.bin(Op::Add, e, one);
            let ft = ty.with_scalar(Ty::F32);
            let e = self.bitcast(e, ft);
            let k = self.emit(Inst::un(Op::FpToSi, ty, e));
            return self.vbin(Op::Mul, a, k, Fl::NONE);
        }
        // One shift per different count, then pick the lanes.
        let n = ty.lanes();
        let counts = self.const_lanes(b);
        let mut lanes = Vec::new();
        let mut made: Vec<(u64, Val)> = Vec::new();
        for i in 0..n {
            let key = counts.as_ref().map_or(i as u64, |c| c[i as usize]);
            let x = match made.iter().find(|m| m.0 == key) {
                Some(m) => m.1,
                None => {
                    let by = if counts.is_some() { self.splat(ty, key.min(w as u64 - 1)) } else { self.shuffle1(b, &vec![i; n as usize]) };
                    let x = self.vbin(op, a, by, Fl::NONE);
                    made.push((key, x));
                    x
                }
            };
            lanes.push(Some((x, i)));
        }
        self.gather(ty, &lanes)
    }
    /// Bytes by known counts: products of 16-bit lanes, even and odd bytes apart. A shift right by n is one left by 8 - n, then by
    /// 8 right for all.
    fn shift_bytes_const(&mut self, op: Op, a: Val, by: &[u64]) -> Val {
        let ty = self.ty(a);
        let t = self.lanes_as(ty, 16);
        let factor = |n: u64| if op == Op::Shl { if n < 8 { 1 << n } else { 0 } } else { 1u64 << (8 - n.min(8)) };
        let k: [Vec<u64>; 2] = [0, 1].map(|odd| by.iter().skip(odd).step_by(2).map(|&n| factor(n)).collect());
        let [ke, ko] = k.map(|k| self.vconst(t, &k));
        let x = self.bitcast(a, t);
        let (mut even, mut odd);
        match op {
            Op::Shl => {
                even = self.bin(Op::Mul, x, ke);
                even = self.and_imm(even, 0xff);
                odd = self.and_imm(x, 0xff00);
                odd = self.bin(Op::Mul, odd, ko);
            }
            Op::LShr => {
                even = self.and_imm(x, 0xff);
                even = self.bin(Op::Mul, even, ke);
                even = self.shift(Op::LShr, even, 8);
                odd = self.shift(Op::LShr, x, 8);
                odd = self.bin(Op::Mul, odd, ko);
                odd = self.and_imm(odd, 0xff00);
            }
            _ => {
                even = self.shift(Op::Shl, x, 8);
                even = self.shift(Op::AShr, even, 8);
                even = self.bin(Op::Mul, even, ke);
                even = self.shift(Op::LShr, even, 8);
                odd = self.shift(Op::AShr, x, 8);
                odd = self.bin(Op::Mul, odd, ko);
                odd = self.and_imm(odd, 0xff00);
            }
        }
        let r = self.bin(Op::Or, even, odd);
        self.bitcast(r, ty)
    }
    /// Bytes by any counts: by 4, 2 and 1, where that bit of the count is set.
    fn shift_bytes(&mut self, op: Op, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let t = self.lanes_as(ty, 16);
        // Bit 2 of each count becomes the sign of its byte.
        let n = self.bitcast(b, t);
        let n = self.shift(Op::Shl, n, 5);
        let mut n = self.bitcast(n, ty);
        let mut x = a;
        for k in [4, 2, 1] {
            let y = self.vshift(op, x, k);
            let z = self.f.zero(ty);
            let m = self.icmp(IPred::Slt, n, z);
            x = self.emit(Inst::select(ty, m, y, x));
            if k > 1 {
                n = self.bin(Op::Add, n, n);
            }
        }
        x
    }
    /// Shifts of 16-bit lanes in lanes twice as wide, even and odd ones apart.
    fn shift_pairs(&mut self, op: Op, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let t = self.lanes_as(ty, 2 * w);
        let low = u64::MAX >> (64 - w);
        let (x, y) = (self.bitcast(a, t), self.bitcast(b, t));
        // Counts of each half.
        let (ny, hy) = (self.and_imm(y, low), self.shift(Op::LShr, y, w));
        let (even, odd) = match op {
            Op::Shl => {
                let e = self.vbin(op, x, ny, Fl::NONE);
                let h = self.and_imm(x, low << w);
                (self.and_imm(e, low), self.vbin(op, h, hy, Fl::NONE))
            }
            Op::LShr => {
                let e = self.and_imm(x, low);
                let e = self.vbin(op, e, ny, Fl::NONE);
                let h = self.vbin(op, x, hy, Fl::NONE);
                (e, self.and_imm(h, low << w))
            }
            _ => {
                let e = self.vshift(Op::Shl, x, w);
                let e = self.vbin(op, e, ny, Fl::NONE);
                let h = self.vbin(op, x, hy, Fl::NONE);
                (self.vshift(Op::LShr, e, w), self.and_imm(h, low << w))
            }
        };
        let r = self.bin(Op::Or, even, odd);
        self.bitcast(r, ty)
    }

    // ---- comparisons ----

    /// A comparison as `<n x i1>`.
    pub fn vicmp(&mut self, p: IPred, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let it = ty.with_scalar(Ty::int(ty.scalar().bits()));
        let (a, b) = (self.bitcast(a, it), self.bitcast(b, it));
        if has_icmp(self.c, it, p) {
            return self.icmp(p, a, b);
        }
        // 64-bit lanes out of 32-bit ones.
        let t = self.lanes_as(ty, 32);
        if matches!(p, IPred::Eq | IPred::Ne) {
            let (x, y) = (self.bitcast(a, t), self.bitcast(b, t));
            let e = self.cmp_lanes(IPred::Eq, x, y);
            let s = self.shuffle1(e, &[1, 0, 3, 2]);
            let e = self.bin(Op::And, e, s);
            let e = if p == IPred::Ne { self.not(e) } else { e };
            let e = self.bitcast(e, it);
            return self.as_mask(e);
        }
        let (a, b) = if matches!(p, IPred::Ult | IPred::Uge | IPred::Slt | IPred::Sge) { (b, a) } else { (a, b) };
        let not = matches!(p, IPred::Uge | IPred::Ule | IPred::Sge | IPred::Sle);
        // Signed on 32 bits: turn the low halves, and the high ones if unsigned.
        let turn = if p.is_signed() { 0x8000_0000 } else { 0x8000_0000_8000_0000 };
        let (x, y) = (self.xor_imm(a, turn), self.xor_imm(b, turn));
        let (x, y) = (self.bitcast(x, t), self.bitcast(y, t));
        let (gt, eq) = (self.cmp_lanes(IPred::Sgt, x, y), self.cmp_lanes(IPred::Eq, x, y));
        let (gh, gl, eh) = (self.shuffle1(gt, &[1, 1, 3, 3]), self.shuffle1(gt, &[0, 0, 2, 2]), self.shuffle1(eq, &[1, 1, 3, 3]));
        let r = self.bin(Op::And, eh, gl);
        let r = self.bin(Op::Or, gh, r);
        let r = if not { self.not(r) } else { r };
        let r = self.bitcast(r, it);
        self.as_mask(r)
    }
    /// A comparison as lanes of 0 or -1.
    pub fn cmp_lanes(&mut self, p: IPred, a: Val, b: Val) -> Val {
        let ty = self.ty(a);
        let m = self.vicmp(p, a, b);
        let i = *self.f.inst(m);
        if i.op == Op::ICmp && i.flags.has(Fl::EXACT) {
            return i.va();
        }
        self.emit(Inst::un(Op::SExt, ty.with_scalar(Ty::int(ty.scalar().bits())), m))
    }

    // ---- division ----

    /// Divides lanes. Only the first `used` ones matter.
    pub fn vdiv(&mut self, op: Op, a: Val, b: Val, used: u32) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let signed = matches!(op, Op::SDiv | Op::SRem);
        let quotient = matches!(op, Op::UDiv | Op::SDiv);
        let n = ty.lanes();
        let consts = self.const_lanes(b).filter(|l| l[..used as usize].iter().all(|&d| d != 0));
        if w == 64 || self.f.attrs.has(FnAttr::STRICTFP) && consts.is_none() {
            let mut out = Vec::new();
            for i in 0..used {
                let (x, y) = (self.extract(a, i), self.extract(b, i));
                out.push(self.emit(Inst::bin(op, ty.scalar(), x, y)));
            }
            out.resize_with(n as usize, || self.f.poison(ty.scalar()));
            return self.build(ty.scalar(), &out)[0];
        }
        if let Some(d) = consts {
            if !signed && d.iter().take(used as usize).all(|d| d.is_power_of_two()) {
                let k: Vec<u64> = d.iter().map(|&d| if quotient { d.trailing_zeros() as u64 % w as u64 } else { d.wrapping_sub(1) }).collect();
                let k = self.vconst(ty, &k);
                return self.vbin(if quotient { Op::LShr } else { Op::And }, a, k, Fl::NONE);
            }
            if w == 8 {
                return self.div_wider(op, a, b, n, Ty::I16);
            }
            let d: Vec<u64> = (0..n as usize).map(|i| if i < used as usize { d[i] } else { d[0] }).collect();
            let q = if signed { self.sdiv_const(a, &d) } else { self.udiv_const(a, &d) };
            if quotient {
                return q;
            }
            let d = self.vconst(ty, &d);
            let p = self.vbin(Op::Mul, q, d, Fl::NONE);
            return self.bin(Op::Sub, a, p);
        }
        // Exact in the next float that holds them: divisions of floats are done several at a time.
        if w < 32 {
            return self.div_wider(op, a, b, n, Ty::I32);
        }
        let q = self.div_floats(a, b, n, signed);
        if quotient {
            return q;
        }
        let p = self.vbin(Op::Mul, q, b, Fl::NONE);
        self.bin(Op::Sub, a, p)
    }
    fn div_wider(&mut self, op: Op, a: Val, b: Val, n: u32, to: Ty) -> Val {
        let signed = matches!(op, Op::SDiv | Op::SRem);
        let from = self.ty(a).scalar();
        let (x, y) = (self.extend(&[a], n, to, signed), self.extend(&[b], n, to, signed));
        let q: Vec<Val> = x
            .iter()
            .zip(&y)
            .map(|(&x, &y)| {
                let k = self.ty(x).lanes();
                if to == Ty::I16 {
                    return self.vdiv(op, x, y, k);
                }
                let ft = self.ty(x).with_scalar(Ty::F32);
                let (fx, fy) = (self.emit(Inst::un(Op::SiToFp, ft, x)), self.emit(Inst::un(Op::SiToFp, ft, y)));
                let q = self.fbin(Op::FDiv, fx, fy, Fl::NONE);
                let q = self.emit(Inst::un(Op::FpToSi, self.f.ty(x), q));
                if matches!(op, Op::UDiv | Op::SDiv) {
                    return q;
                }
                let p = self.vbin(Op::Mul, q, y, Fl::NONE);
                self.bin(Op::Sub, x, p)
            })
            .collect();
        self.truncate(&q, n, from)[0]
    }
    /// 32-bit quotients through doubles.
    fn div_floats(&mut self, a: Val, b: Val, n: u32, signed: bool) -> Val {
        let (x, y) = (self.i32_to_f64(&[a], n, signed), self.i32_to_f64(&[b], n, signed));
        let q: Vec<Val> = x.iter().zip(&y).map(|(&x, &y)| self.fbin(Op::FDiv, x, y, Fl::NONE)).collect();
        self.f64_to_i32(&q, n, signed)[0]
    }
    fn udiv_const(&mut self, a: Val, d: &[u64]) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let one = 1u128;
        if d.iter().all(|&x| x == d[0]) {
            let d = d[0] as u128;
            if d.is_power_of_two() {
                return self.vshift(Op::LShr, a, d.trailing_zeros());
            }
            // A multiplier of w bits is enough for many divisors, some once the zeros at the end are gone.
            let mut before = 0;
            loop {
                let (d, bits) = (d >> before, w - before);
                for s in 0..=(128 - d.leading_zeros()) {
                    let m = (one << (w + s)).div_ceil(d);
                    if m < one << w && m * d - (one << (w + s)) <= one << (w + s - bits) {
                        let m = self.splat(ty, m as u64);
                        let x = self.vshift(Op::LShr, a, before);
                        let h = self.mul_high(x, m, false);
                        return self.vshift(Op::LShr, h, s);
                    }
                }
                if before != 0 || d % 2 != 0 {
                    break;
                }
                before = d.trailing_zeros();
            }
        }
        // Granlund and Montgomery, any divisor.
        let log = |d: u64| 64 - (d - 1).leading_zeros();
        let m: Vec<u64> = d.iter().map(|&d| (((one << w) * ((one << log(d)) - d as u128)) / d as u128 + 1) as u64).collect();
        let s1: Vec<u64> = d.iter().map(|&d| log(d).min(1) as u64).collect();
        let s2: Vec<u64> = d.iter().map(|&d| log(d).saturating_sub(1) as u64).collect();
        let (m, s1, s2) = (self.vconst(ty, &m), self.vconst(ty, &s1), self.vconst(ty, &s2));
        let t = self.mul_high(a, m, false);
        let r = self.bin(Op::Sub, a, t);
        let r = self.vbin(Op::LShr, r, s1, Fl::NONE);
        let r = self.bin(Op::Add, r, t);
        self.vbin(Op::LShr, r, s2, Fl::NONE)
    }
    fn sdiv_const(&mut self, a: Val, d: &[u64]) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let abs = |d: u64| sext(d, w).unsigned_abs();
        let sign = self.shift(Op::AShr, a, w - 1);
        let same = d.iter().all(|&x| x == d[0]);
        if same && abs(d[0]).is_power_of_two() {
            let k = abs(d[0]).trailing_zeros();
            let mut q = a;
            if k > 0 {
                let bias = self.shift(Op::LShr, sign, w - k);
                q = self.bin(Op::Add, a, bias);
                q = self.shift(Op::AShr, q, k);
            }
            return if sext(d[0], w) < 0 { self.neg(q) } else { q };
        }
        let log = |d: u64| (64 - (abs(d) - 1).leading_zeros()).max(1);
        let m: Vec<u64> = d.iter().map(|&d| ((1u128 << (w + log(d) - 1)) / abs(d) as u128 + 1) as u64).collect();
        let s: Vec<u64> = d.iter().map(|&d| log(d) as u64 - 1).collect();
        let (mv, sv) = (self.vconst(ty, &m), self.vconst(ty, &s));
        let mut q = self.mul_high(a, mv, true);
        // The multiplier has w + 1 bits, the last one counting for `a` itself.
        q = self.bin(Op::Add, q, a);
        q = self.vbin(Op::AShr, q, sv, Fl::NONE);
        q = self.bin(Op::Sub, q, sign);
        if d.iter().any(|&d| sext(d, w) < 0) {
            let neg: Vec<u64> = d.iter().map(|&d| if sext(d, w) < 0 { u64::MAX } else { 0 }).collect();
            let neg = self.vconst(ty, &neg);
            q = self.bin(Op::Xor, q, neg);
            q = self.bin(Op::Sub, q, neg);
        }
        q
    }

    // ---- intrinsics ----

    /// An integer intrinsic on legal vectors.
    pub fn vintrin(&mut self, i: Intrinsic, a: &[Val]) -> Option<Val> {
        use Intrinsic::*;
        let ty = self.ty(a[0]);
        let w = ty.scalar().bits();
        if has_intrin(self.c, i, ty) {
            return Some(if i == Abs {
                let no = self.int(Ty::I1, 0);
                self.intrin(i, ty, &[a[0], no])
            } else {
                self.intrin(i, ty, a)
            });
        }
        let ones = trunc(u64::MAX, w);
        let min = 1u64 << (w - 1);
        Some(match i {
            UMin | UMax if w == 16 => {
                let d = self.intrin(USubSat, ty, &[a[0], a[1]]);
                if i == UMin { self.bin(Op::Sub, a[0], d) } else { self.bin(Op::Add, a[1], d) }
            }
            UMin | UMax | SMin | SMax => {
                let p = match i {
                    UMin => IPred::Ult,
                    UMax => IPred::Ugt,
                    SMin => IPred::Slt,
                    _ => IPred::Sgt,
                };
                let m = self.vicmp(p, a[0], a[1]);
                self.emit(Inst::select(ty, m, a[0], a[1]))
            }
            Abs if w <= 16 => {
                let n = self.neg(a[0]);
                self.intrin(if w == 8 { UMin } else { SMax }, ty, &[a[0], n])
            }
            Abs => {
                let s = self.vshift(Op::AShr, a[0], w - 1);
                let x = self.bin(Op::Xor, a[0], s);
                self.bin(Op::Sub, x, s)
            }
            UCmp | SCmp => {
                let (lt, gt) = if i == UCmp { (IPred::Ult, IPred::Ugt) } else { (IPred::Slt, IPred::Sgt) };
                let (lt, gt) = (self.cmp_lanes(lt, a[0], a[1]), self.cmp_lanes(gt, a[0], a[1]));
                self.bin(Op::Sub, lt, gt)
            }
            UAddSat => {
                let r = self.bin(Op::Add, a[0], a[1]);
                let o = self.cmp_lanes(IPred::Ult, r, a[0]);
                self.bin(Op::Or, r, o)
            }
            USubSat => {
                let r = self.bin(Op::Sub, a[0], a[1]);
                let o = self.cmp_lanes(IPred::Ugt, a[0], a[1]);
                self.bin(Op::And, r, o)
            }
            SAddSat | SSubSat => {
                let sub = i == SSubSat;
                let r = self.bin(if sub { Op::Sub } else { Op::Add }, a[0], a[1]);
                let x = self.bin(Op::Xor, a[0], r);
                let y = if sub { self.bin(Op::Xor, a[0], a[1]) } else { self.bin(Op::Xor, a[1], r) };
                let o = self.bin(Op::And, x, y);
                let o = self.vshift(Op::AShr, o, w - 1);
                let o = self.as_mask(o);
                // The result has the wrong sign: the bound is on the other side.
                let s = self.vshift(Op::AShr, r, w - 1);
                let s = self.xor_imm(s, min);
                self.emit(Inst::select(ty, o, s, r))
            }
            SShlSat | UShlSat => {
                let back = if i == UShlSat { Op::LShr } else { Op::AShr };
                let r = self.vbin(Op::Shl, a[0], a[1], Fl::NONE);
                let b = self.vbin(back, r, a[1], Fl::NONE);
                let same = self.vicmp(IPred::Eq, b, a[0]);
                let bound = if i == UShlSat {
                    self.splat(ty, ones)
                } else {
                    let s = self.vshift(Op::AShr, a[0], w - 1);
                    self.xor_imm(s, ones >> 1)
                };
                self.emit(Inst::select(ty, same, r, bound))
            }
            Fshl | Fshr => self.vfunnel(i == Fshl, a[0], a[1], a[2]),
            Bswap => self.vbswap(a[0]),
            BitReverse => {
                let x = if w == 8 { a[0] } else { self.vbswap(a[0]) };
                let t = self.lanes_as(ty, 8);
                let mut x = self.bitcast(x, t);
                for (n, m) in [(4, 0x0f), (2, 0x33), (1, 0x55)] {
                    let h = self.vshift(Op::LShr, x, n);
                    let h = self.and_imm(h, m);
                    let l = self.and_imm(x, m);
                    let l = self.vshift(Op::Shl, l, n);
                    x = self.bin(Op::Or, h, l);
                }
                self.bitcast(x, ty)
            }
            Ctpop => self.vpopcount(a[0]),
            Cttz => {
                // The bits under the lowest one.
                let m = self.splat(ty, ones);
                let d = self.bin(Op::Add, a[0], m);
                let n = self.not(a[0]);
                let x = self.bin(Op::And, d, n);
                self.vpopcount(x)
            }
            Ctlz => {
                let mut x = a[0];
                let mut n = 1;
                while n < w {
                    let y = self.vshift(Op::LShr, x, n);
                    x = self.bin(Op::Or, x, y);
                    n *= 2;
                }
                let x = self.not(x);
                self.vpopcount(x)
            }
            _ => return None,
        })
    }
    /// Result and overflow (lanes of 0 or -1) of an operation on lanes of 8 to 64 bits. `None` for products of 64.
    pub fn voverflow(&mut self, i: Intrinsic, a: Val, b: Val) -> Option<(Val, Val)> {
        use Intrinsic::*;
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        Some(match i {
            UAddO => {
                let r = self.bin(Op::Add, a, b);
                (r, self.cmp_lanes(IPred::Ult, r, a))
            }
            USubO => (self.bin(Op::Sub, a, b), self.cmp_lanes(IPred::Ult, a, b)),
            SAddO | SSubO => {
                let sub = i == SSubO;
                let r = self.bin(if sub { Op::Sub } else { Op::Add }, a, b);
                let x = self.bin(Op::Xor, a, r);
                let y = self.bin(Op::Xor, b, if sub { a } else { r });
                let o = self.bin(Op::And, x, y);
                let z = self.f.zero(ty);
                (r, self.cmp_lanes(IPred::Slt, o, z))
            }
            _ if w == 64 => return None,
            _ if w == 8 => {
                let signed = i == SMulO;
                let n = ty.lanes();
                let (x, y) = (self.extend(&[a], n, Ty::I16, signed), self.extend(&[b], n, Ty::I16, signed));
                let p: Vec<Val> = x.iter().zip(&y).map(|(&x, &y)| self.bin(Op::Mul, x, y)).collect();
                let o: Vec<Val> = p
                    .iter()
                    .map(|&p| {
                        let back = if signed {
                            let l = self.shift(Op::Shl, p, 8);
                            self.shift(Op::AShr, l, 8)
                        } else {
                            self.and_imm(p, 0xff)
                        };
                        let e = self.cmp_lanes(IPred::Eq, back, p);
                        self.not(e)
                    })
                    .collect();
                let o: Vec<Val> = o.into_iter().map(|o| self.shift(Op::AShr, o, 15)).collect();
                (self.truncate(&p, n, Ty::I8)[0], self.truncate(&o, n, Ty::I8)[0])
            }
            _ => {
                let signed = i == SMulO;
                let r = self.vbin(Op::Mul, a, b, Fl::NONE);
                let h = self.mul_high(a, b, signed);
                let want = if signed { self.shift(Op::AShr, r, w - 1) } else { self.f.zero(ty) };
                let e = self.cmp_lanes(IPred::Eq, h, want);
                (r, self.not(e))
            }
        })
    }
    fn vfunnel(&mut self, left: bool, a: Val, b: Val, n: Val) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        if let Some(k) = self.const_splat(n) {
            let k = (k % w as u64) as u32;
            if k == 0 {
                return if left { a } else { b };
            }
            let k = if left { k } else { w - k };
            if a == b && k % 8 == 0 && (self.c.ssse3 || k == 16 && w == 32) {
                // A rotation by whole bytes is a shuffle.
                let unit = if k % 16 == 0 { 16 } else { 8 };
                let t = self.lanes_as(ty, unit);
                let (per, by) = (w / unit, k / unit);
                let x = self.bitcast(a, t);
                let x = self.shuffle1(x, &(0..t.lanes()).map(|i| i / per * per + (i % per + per - by) % per).collect::<Vec<_>>());
                return self.bitcast(x, ty);
            }
            let x = self.vshift(Op::Shl, a, k);
            let y = self.vshift(Op::LShr, b, w - k);
            return self.bin(Op::Or, x, y);
        }
        let k = self.and_imm(n, w as u64 - 1);
        let r = self.xor_imm(k, w as u64 - 1);
        let (x, y) = if left {
            let y = self.vshift(Op::LShr, b, 1);
            (self.vbin(Op::Shl, a, k, Fl::NONE), self.vbin(Op::LShr, y, r, Fl::NONE))
        } else {
            let x = self.vshift(Op::Shl, a, 1);
            (self.vbin(Op::Shl, x, r, Fl::NONE), self.vbin(Op::LShr, b, k, Fl::NONE))
        };
        self.bin(Op::Or, x, y)
    }
    fn vbswap(&mut self, a: Val) -> Val {
        let ty = self.ty(a);
        let per = ty.scalar().bits() / 8;
        if self.c.ssse3 {
            let t = self.lanes_as(ty, 8);
            let x = self.bitcast(a, t);
            let x = self.shuffle1(x, &(0..t.lanes()).map(|i| i / per * per + per - 1 - i % per).collect::<Vec<_>>());
            return self.bitcast(x, ty);
        }
        let t = self.lanes_as(ty, 16);
        let x = self.bitcast(a, t);
        let (h, l) = (self.shift(Op::LShr, x, 8), self.shift(Op::Shl, x, 8));
        let x = self.bin(Op::Or, h, l);
        let per = per / 2;
        let x = self.shuffle1(x, &(0..t.lanes()).map(|i| i / per * per + per - 1 - i % per).collect::<Vec<_>>());
        self.bitcast(x, ty)
    }
    fn vpopcount(&mut self, a: Val) -> Val {
        let ty = self.ty(a);
        let w = ty.scalar().bits();
        let t = self.lanes_as(ty, 8);
        let x = self.bitcast(a, t);
        let bytes = if self.c.ssse3 {
            // A table of the 16 half bytes.
            let table: Vec<u64> = (0..t.lanes() as u64).map(|i| (i % 16).count_ones() as u64).collect();
            let table = self.vconst(t, &table);
            let l = self.and_imm(x, 15);
            let h = self.vshift(Op::LShr, x, 4);
            let i = if t.bits() == 256 { Intrinsic::X86Pshufb256 } else { Intrinsic::X86Pshufb128 };
            let (l, h) = (self.intrin(i, t, &[table, l]), self.intrin(i, t, &[table, h]));
            self.bin(Op::Add, l, h)
        } else {
            let h = self.vshift(Op::LShr, x, 1);
            let h = self.and_imm(h, 0x55);
            let x = self.bin(Op::Sub, x, h);
            let l = self.and_imm(x, 0x33);
            let h = self.vshift(Op::LShr, x, 2);
            let h = self.and_imm(h, 0x33);
            let x = self.bin(Op::Add, l, h);
            let h = self.vshift(Op::LShr, x, 4);
            let x = self.bin(Op::Add, x, h);
            self.and_imm(x, 15)
        };
        if w == 64 {
            let z = self.f.zero(t);
            let i = if t.bits() == 256 { Intrinsic::X86Psadbw256 } else { Intrinsic::X86Psadbw128 };
            return self.intrin(i, ty, &[bytes, z]);
        }
        // Sum the bytes of each lane in its top one.
        let mut x = self.bitcast(bytes, ty);
        let mut n = 8;
        while n < w {
            let y = self.shift(Op::Shl, x, n);
            x = self.bin(Op::Add, x, y);
            n *= 2;
        }
        self.shift(Op::LShr, x, w - 8)
    }
    pub fn int_layout(&self, n: u32, e: Ty) -> Vec<Ty> {
        let mut t = Vec::new();
        shape::layout(self.c, e, n, &mut t);
        t
    }
}
