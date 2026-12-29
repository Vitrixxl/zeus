//! Vectors of i1. A comparison gives `<n x i1>` whose lanes have the width of what was compared; everything else keeps them as
//! integer lanes that are 0 or -1, and goes from one to the other when the user wants it.
use crate::{Lg, Res, shape};
use zeus_ir::*;

/// Lane width of a mask that some comparison made, or `None`.
pub fn width(f: &Func, mut m: Val) -> Option<u32> {
    for _ in 0..32 {
        let i = f.inst(m);
        match i.op {
            Op::ICmp | Op::FCmp => {
                let t = f.ty(i.va());
                return Some(t.scalar().bits()).filter(|_| t.scalar() != Ty::I1);
            }
            Op::And | Op::Or | Op::Xor | Op::Freeze => m = i.va(),
            _ => return None,
        }
    }
    None
}

impl Lg<'_> {
    pub fn is_mask_ty(&self, ty: Ty) -> bool {
        ty.is_vec() && ty.scalar() == Ty::I1 && ty.lanes() > 1
    }
    fn is_i1(&self, v: Val) -> bool {
        self.ty(v).scalar() == Ty::I1
    }
    /// Lane width of the pieces of a mask.
    pub fn mask_width(&mut self, v: Val) -> u32 {
        let p = self.get(v)[0];
        if self.is_i1(p) { width(self.f, p).unwrap() } else { self.ty(p).scalar().bits() }
    }
    /// The mask as lanes of 0 or -1 of this type, in the layout of that type.
    pub fn mask_lanes(&mut self, v: Val, elt: Ty) -> Res<Vec<Val>> {
        let p = self.get(v);
        let n = self.ty(v).lanes();
        let mut own = elt;
        let mut out = Vec::with_capacity(p.len());
        for m in p {
            if !self.is_i1(m) {
                own = self.ty(m).scalar();
                out.push(m);
                continue;
            }
            let w = width(self.f, m).ok_or("mask of unknown width")?;
            own = Ty::int(w);
            let k = self.ty(m).lanes();
            let int = Ty::vec(k, own).unwrap();
            if shape::legal(self.c, int) {
                out.push(self.unmask(m, int));
                continue;
            }
            // AVX without AVX2: only floats fill a ymm.
            let ft = Ty::vec(k, if w == 32 { Ty::F32 } else { Ty::F64 }).unwrap();
            let (ones, zero) = (self.splat(ft, u64::MAX), self.f.zero(ft));
            let x = self.select(m, ones, zero);
            for h in 0..2 {
                let h = self.half(x, h);
                out.push(self.bitcast(h, Ty::vec(k / 2, own).unwrap()));
            }
        }
        match own.bits().cmp(&elt.bits()) {
            std::cmp::Ordering::Equal => Ok(out),
            std::cmp::Ordering::Less => Ok(self.extend(&out, n, elt, true)),
            std::cmp::Ordering::Greater => Ok(self.truncate(&out, n, elt)),
        }
    }
    fn unmask(&mut self, m: Val, int: Ty) -> Val {
        let i = *self.f.inst(m);
        if i.op == Op::ICmp && i.flags.has(Fl::EXACT) && self.ty(i.va()) == int {
            return i.va();
        }
        self.emit(Inst::un(Op::SExt, int, m))
    }
    /// Lanes that are 0 or -1 as `<n x i1>`.
    pub fn as_mask(&mut self, x: Val) -> Val {
        let i = *self.f.inst(x);
        if i.op == Op::SExt && self.is_i1(i.va()) {
            return i.va();
        }
        if self.ty(x).scalar().is_float() {
            // -1 is a NaN.
            return self.fcmp(FPred::Uno, x, x);
        }
        let z = self.f.zero(self.ty(x));
        let m = self.icmp(IPred::Slt, x, z);
        self.f.inst_mut(m).flags = Fl::EXACT;
        m
    }
    /// The mask cut as values of these types are, as `<n x i1>` with their lane width.
    pub fn mask_for(&mut self, v: Val, types: &[Ty]) -> Res<Vec<Val>> {
        let w = types[0].scalar().bits();
        let p = self.get(v);
        let fits = p.len() == types.len()
            && p.iter().zip(types).all(|(&m, t)| self.is_i1(m) && self.ty(m).lanes() == t.lanes() && width(self.f, m) == Some(w));
        if fits {
            return Ok(p);
        }
        let lanes = self.mask_lanes(v, Ty::int(w))?;
        let mut out = Vec::new();
        let mut rest = lanes.into_iter();
        for t in types {
            let x = rest.next().unwrap();
            let x = if self.ty(x).bits() == t.bits() {
                x
            } else {
                let half = Ty::vec(t.lanes() / 2, t.scalar()).unwrap();
                let (lo, hi) = (self.bitcast(x, half), rest.next());
                let hi = hi.map_or(self.poison(half), |h| self.bitcast(h, half));
                self.concat(lo, hi)
            };
            out.push(self.as_mask(x));
        }
        Ok(out)
    }

    /// And, Or, Xor of masks (and what is the same on one bit).
    pub fn mask_logic(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let op = match i.op {
            Op::Add | Op::Sub | Op::Xor => Op::Xor,
            Op::Mul | Op::And | Op::UDiv | Op::SDiv => Op::And,
            Op::Or => Op::Or,
            Op::Shl | Op::LShr | Op::AShr | Op::URem | Op::SRem => {
                // Only a null count is defined, and only a divisor of one.
                let p = if i.op.is_div() { self.piece_types(i.ty).into_iter().map(|t| self.f.zero(t)).collect() } else { self.canon(i.va())? };
                self.set(v, &p);
                return Ok(());
            }
            _ => return self.unsupported(v, "operation on a mask"),
        };
        let (a, b) = (self.get(i.va()), self.get(i.vb()));
        let same = a.len() == b.len()
            && a.iter().zip(&b).all(|(&a, &b)| {
                self.is_i1(a) && self.ty(a) == self.ty(b) && width(self.f, a).is_some() && width(self.f, a) == width(self.f, b)
            });
        let p: Vec<Val> = if same {
            a.iter().zip(&b).map(|(&a, &b)| self.emit(Inst::bin(op, self.ty(a), a, b))).collect()
        } else {
            let from = if self.f.op(self.res(i.va())).is_const() { i.vb() } else { i.va() };
            let elt = Ty::int(self.mask_width(from));
            let (a, b) = (self.mask_lanes(i.va(), elt)?, self.mask_lanes(i.vb(), elt)?);
            a.iter().zip(&b).map(|(&a, &b)| self.bin(op, a, b)).collect()
        };
        self.set(v, &p);
        Ok(())
    }

    /// One bit per lane: an i32, or i64 limbs past 32 lanes.
    pub fn movmsk(&mut self, v: Val) -> Res<Vec<Val>> {
        let n = self.ty(v).lanes();
        let w = self.mask_width(v);
        let mut p = self.mask_lanes(v, Ty::int(w))?;
        let w = if w == 16 || w > 8 && p.len() > 1 {
            p = self.truncate(&p, n, Ty::I8);
            8
        } else {
            w
        };
        let mut out: Vec<Val> = Vec::new();
        let mut at = 0;
        for x in p {
            let t = self.ty(x);
            let wide = t.bits() == 256;
            let (i, arg) = match w {
                8 => (if wide { Intrinsic::X86Pmovmskb256 } else { Intrinsic::X86Pmovmskb128 }, t),
                32 => (if wide { Intrinsic::X86Movmskps256 } else { Intrinsic::X86Movmskps }, t.with_scalar(Ty::F32)),
                _ => (if wide { Intrinsic::X86Movmskpd256 } else { Intrinsic::X86Movmskpd }, t.with_scalar(Ty::F64)),
            };
            let x = self.bitcast(x, arg);
            let m = self.intrin(i, Ty::I32, &[x]);
            if n <= 32 {
                let m = self.shift(Op::Shl, m, at);
                match out.last_mut() {
                    Some(l) => *l = self.bin(Op::Or, *l, m),
                    None => out.push(m),
                }
            } else {
                let m = self.cast(Op::ZExt, m, Ty::I64);
                let m = self.shift(Op::Shl, m, at % 64);
                if at % 64 == 0 {
                    out.push(m);
                } else {
                    let l = *out.last().unwrap();
                    *out.last_mut().unwrap() = self.bin(Op::Or, l, m);
                }
            }
            at += t.lanes();
        }
        Ok(out)
    }
    /// A bit per lane to lanes of 0 or -1, in the usual layout for that many lanes.
    pub fn bits_to_mask(&mut self, n: u32, x: &[Val]) -> Vec<Val> {
        let elt = shape::mask_lane(n);
        if n <= 8 {
            let t = Ty::vec(128 / elt.bits(), elt).unwrap();
            let x = if self.ty(x[0]).bits() > elt.bits() { self.cast(Op::Trunc, x[0], elt) } else { self.cast(Op::ZExt, x[0], elt) };
            let all = self.broadcast(x, t);
            let bit: Vec<u64> = (0..t.lanes()).map(|i| 1 << i).collect();
            return vec![self.has_bits(all, &bit)];
        }
        let bytes = Ty::vec(16, Ty::I8).unwrap();
        let bit: Vec<u64> = (0..16).map(|i| 1 << (i % 8)).collect();
        let mut out = Vec::new();
        for at in (0..n).step_by(16) {
            let limb = x[(at / 64) as usize];
            let h = self.shift(Op::LShr, limb, at % 64);
            let h = self.cast(Op::Trunc, h, Ty::I16);
            let p = self.poison(Ty::vec(8, Ty::I16).unwrap());
            let v = self.insert(p, h, 0);
            let v = self.bitcast(v, bytes);
            // By steps that SSE2 has.
            let v = self.shuffle1(v, &[0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7]);
            let v = self.bitcast(v, Ty::vec(8, Ty::I16).unwrap());
            let v = self.shuffle1(v, &[0, 0, 0, 0, 1, 1, 1, 1]);
            let v = self.bitcast(v, bytes);
            out.push(self.has_bits(v, &bit));
        }
        self.regroup(out, Ty::I8, n)
    }
    fn has_bits(&mut self, v: Val, bits: &[u64]) -> Val {
        let t = self.ty(v);
        let b = self.vconst(t, bits);
        let x = self.bin(Op::And, v, b);
        self.cmp_lanes(IPred::Eq, x, b)
    }

    /// Are all lanes true, or any?
    pub fn reduce_mask(&mut self, v: Val, all: bool) -> Res<Val> {
        let n = self.ty(v).lanes();
        let bits = self.movmsk(v)?;
        let bits = self.normalize_mask(&bits, n);
        let mut acc = if all { self.int(Ty::I1, 1) } else { self.int(Ty::I1, 0) };
        for (k, &x) in bits.iter().enumerate() {
            let t = self.ty(x);
            let left = (n - 64 * k as u32).min(t.bits());
            let (p, with) = if all { (IPred::Eq, u64::MAX >> (64 - left)) } else { (IPred::Ne, 0) };
            let with = self.int(t, with);
            let c = self.icmp(p, x, with);
            acc = self.bin(if all { Op::And } else { Op::Or }, acc, c);
        }
        Ok(acc)
    }
    /// Clears the bits of the lanes that do not exist.
    pub fn normalize_mask(&mut self, bits: &[Val], n: u32) -> Vec<Val> {
        let mut out = bits.to_vec();
        let last = out.last_mut().unwrap();
        let t = self.ty(*last);
        let left = n - (bits.len() as u32 - 1) * 64;
        // Lanes come from whole registers: 2, 4, 8... of them.
        if !left.is_power_of_two() || left < 2 {
            *last = self.and_imm(*last, u64::MAX >> (64 - left.min(t.bits())));
        }
        out
    }
}
