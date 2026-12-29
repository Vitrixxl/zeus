//! Making instructions, folding the obvious on the way: this pass runs after the optimizer.
use crate::Lg;
use zeus_ir::*;

impl Lg<'_> {
    #[inline]
    pub fn emit(&mut self, i: Inst) -> Val {
        self.f.insert_before(self.at, i)
    }
    pub fn int(&mut self, ty: Ty, v: u64) -> Val {
        self.f.iconst(ty, v)
    }
    /// The same bits in each lane of a vector, or in a scalar.
    pub fn splat(&mut self, ty: Ty, bits: u64) -> Val {
        let e = ty.scalar();
        if !ty.is_vec() {
            return if e.is_float() { self.f.fconst(e, bits) } else { self.f.iconst(e, bits) };
        }
        if let Some(&v) = self.splats.get(&(ty, bits)) {
            return v;
        }
        let one = &bits.to_le_bytes()[..e.store_bytes() as usize];
        let v = self.f.wconst(ty, &one.repeat(ty.lanes() as usize));
        self.splats.insert((ty, bits), v);
        v
    }
    pub fn vconst(&mut self, ty: Ty, lanes: &[u64]) -> Val {
        let n = ty.scalar().store_bytes() as usize;
        let bytes: Vec<u8> = lanes.iter().flat_map(|l| l.to_le_bytes()[..n].to_vec()).collect();
        self.f.wconst(ty, &bytes)
    }
    pub fn poison(&mut self, ty: Ty) -> Val {
        self.f.poison(ty)
    }
    pub fn ty(&self, v: Val) -> Ty {
        self.f.ty(v)
    }
    /// Constant lanes of a value: one per lane, or `None`.
    pub fn const_lanes(&self, v: Val) -> Option<Vec<u64>> {
        let ty = self.f.ty(v);
        let n = ty.scalar().store_bytes() as usize;
        if n > 8 || ty.is_agg() || ty.scalar() == Ty::I1 && ty.is_vec() {
            return None;
        }
        let bytes = self.f.const_bytes(v)?;
        Some(
            bytes
                .chunks(n)
                .map(|c| {
                    let mut w = [0; 8];
                    w[..c.len()].copy_from_slice(c);
                    u64::from_le_bytes(w)
                })
                .collect(),
        )
    }
    pub fn const_splat(&self, v: Val) -> Option<u64> {
        let l = self.const_lanes(v)?;
        l.iter().all(|x| *x == l[0]).then(|| l[0])
    }
    pub fn is_undef(&self, v: Val) -> bool {
        matches!(self.f.op(v), Op::Undef | Op::Poison)
    }

    /// An integer or float operation on legal types.
    pub fn bin(&mut self, op: Op, a: Val, b: Val) -> Val {
        let ty = self.f.ty(a);
        debug_assert_eq!(ty, self.f.ty(b), "{op:?}");
        if ty.is_int()
            && let Some(v) = self.fold(op, ty, a, b)
        {
            return v;
        }
        if ty.is_vec() && !ty.scalar().is_float() {
            let (x, y) = (self.const_splat(a), self.const_splat(b));
            let ones = trunc(u64::MAX, ty.scalar().bits());
            match (op, x, y) {
                (Op::Add | Op::Or | Op::Xor, Some(0), _) => return b,
                (Op::Add | Op::Sub | Op::Or | Op::Xor | Op::Shl | Op::LShr | Op::AShr, _, Some(0)) => return a,
                (Op::And, Some(0), _) => return a,
                (Op::And, _, Some(0)) => return b,
                (Op::And, _, Some(m)) if m == ones => return a,
                (Op::And, Some(m), _) if m == ones => return b,
                _ => {}
            }
        }
        self.emit(Inst::bin(op, ty, a, b))
    }
    fn fold(&mut self, op: Op, ty: Ty, a: Val, b: Val) -> Option<Val> {
        let w = ty.bits();
        let ones = trunc(u64::MAX, w);
        let (x, y) = (self.f.as_iconst(a), self.f.as_iconst(b));
        if let (Some(x), Some(y)) = (x, y) {
            let r = match op {
                Op::Add => x.wrapping_add(y),
                Op::Sub => x.wrapping_sub(y),
                Op::Mul => x.wrapping_mul(y),
                Op::And => x & y,
                Op::Or => x | y,
                Op::Xor => x ^ y,
                Op::Shl if y < w as u64 => x << y,
                Op::LShr if y < w as u64 => x >> y,
                Op::AShr if y < w as u64 => (sext(x, w) >> y) as u64,
                _ => return None,
            };
            return Some(self.int(ty, r));
        }
        if a == b {
            match op {
                Op::Sub | Op::Xor => return Some(self.int(ty, 0)),
                Op::And | Op::Or => return Some(a),
                _ => {}
            }
        }
        match (op, x, y) {
            (Op::Add | Op::Or | Op::Xor, Some(0), _) | (Op::Mul, Some(1), _) => Some(b),
            (Op::Add | Op::Sub | Op::Or | Op::Xor | Op::Shl | Op::LShr | Op::AShr, _, Some(0)) | (Op::Mul, _, Some(1)) => Some(a),
            (Op::And | Op::Mul | Op::Shl | Op::LShr | Op::AShr, Some(0), _) => Some(a),
            (Op::And | Op::Mul, _, Some(0)) => Some(b),
            (Op::And, _, Some(m)) | (Op::Or, _, Some(m)) if m == ones => Some(if op == Op::And { a } else { b }),
            (Op::And, Some(m), _) | (Op::Or, Some(m), _) if m == ones => Some(if op == Op::And { b } else { a }),
            _ => None,
        }
    }
    /// Shift by a constant, 0 to the width included.
    pub fn shift(&mut self, op: Op, a: Val, n: u32) -> Val {
        let ty = self.f.ty(a);
        let w = ty.scalar().bits();
        if n >= w {
            if op != Op::AShr {
                return self.f.zero(ty);
            }
            let n = self.splat(ty, w as u64 - 1);
            return self.bin(op, a, n);
        }
        let n = self.splat(ty, n as u64);
        self.bin(op, a, n)
    }
    pub fn and_imm(&mut self, a: Val, m: u64) -> Val {
        let ty = self.f.ty(a);
        let m = self.splat(ty, trunc(m, ty.scalar().bits()));
        self.bin(Op::And, a, m)
    }
    pub fn xor_imm(&mut self, a: Val, m: u64) -> Val {
        let ty = self.f.ty(a);
        let m = self.splat(ty, trunc(m, ty.scalar().bits()));
        self.bin(Op::Xor, a, m)
    }
    pub fn not(&mut self, a: Val) -> Val {
        self.xor_imm(a, u64::MAX)
    }
    pub fn neg(&mut self, a: Val) -> Val {
        let z = self.f.zero(self.f.ty(a));
        self.bin(Op::Sub, z, a)
    }
    pub fn icmp(&mut self, p: IPred, a: Val, b: Val) -> Val {
        let ty = self.f.ty(a);
        if let (Some(x), Some(y)) = (self.f.as_iconst(a), self.f.as_iconst(b)) {
            let r = p.eval(x, y, ty.bits());
            return self.int(Ty::I1, r as u64);
        }
        self.emit(Inst { ty: ty.with_scalar(Ty::I1), ..Inst::icmp(p, a, b) })
    }
    pub fn icmp0(&mut self, p: IPred, a: Val) -> Val {
        let z = self.f.zero(self.f.ty(a));
        self.icmp(p, a, z)
    }
    pub fn fcmp(&mut self, p: FPred, a: Val, b: Val) -> Val {
        let ty = self.f.ty(a).with_scalar(Ty::I1);
        self.emit(Inst { sub: p as u16, ..Inst::bin(Op::FCmp, ty, a, b) })
    }
    pub fn select(&mut self, c: Val, a: Val, b: Val) -> Val {
        if a == b {
            return a;
        }
        match self.f.as_iconst(c) {
            Some(0) => b,
            Some(_) => a,
            None => self.emit(Inst::select(self.f.ty(a), c, a, b)),
        }
    }
    /// A conversion between legal types.
    pub fn cast(&mut self, op: Op, a: Val, to: Ty) -> Val {
        let from = self.f.ty(a);
        if from == to && matches!(op, Op::BitCast | Op::Trunc | Op::ZExt | Op::SExt) {
            return a;
        }
        if from.is_int()
            && to.is_int()
            && let Some(x) = self.f.as_iconst(a)
        {
            return self.int(to, if op == Op::SExt { sext(x, from.bits()) as u64 } else { x });
        }
        if op == Op::Trunc && self.f.op(a) == Op::ZExt && self.f.ty(self.f.inst(a).va()) == to {
            return self.f.inst(a).va();
        }
        self.emit(Inst::un(op, to, a))
    }
    pub fn bitcast(&mut self, a: Val, to: Ty) -> Val {
        let from = self.f.ty(a);
        if from == to {
            return a;
        }
        // Vectors of pointers only change with vectors of i64.
        let (p, q) = (from.is_vec() && from.scalar().is_ptr(), to.is_vec() && to.scalar().is_ptr());
        if p != q && self.f.const_bytes(a).is_none() && !self.is_undef(a) {
            let mid = Ty::vec(if p { from.lanes() } else { to.lanes() }, Ty::I64).unwrap();
            if p {
                let i = *self.f.inst(a);
                let x = if i.op == Op::IntToPtr { i.va() } else { self.emit(Inst::un(Op::PtrToInt, mid, a)) };
                return self.bitcast(x, to);
            }
            let x = self.bitcast(a, mid);
            return self.emit(Inst::un(Op::IntToPtr, to, x));
        }
        let i = *self.f.inst(a);
        match i.op {
            Op::BitCast if self.f.ty(i.va()) == to => return i.va(),
            Op::Undef => return self.f.undef(to),
            Op::Poison => return self.f.poison(to),
            _ => {}
        }
        if let Some(b) = self.f.const_bytes(a)
            && !from.is_agg()
            && from.store_bytes() == to.store_bytes()
        {
            return self.f.wconst(to, &b);
        }
        let op = match (from.is_ptr(), to.is_ptr()) {
            (true, false) if to.is_int() => Op::PtrToInt,
            (false, true) if from.is_int() => Op::IntToPtr,
            _ => Op::BitCast,
        };
        self.emit(Inst::un(op, to, a))
    }
    pub fn fbin(&mut self, op: Op, a: Val, b: Val, flags: Fl) -> Val {
        self.emit(Inst::bin(op, self.f.ty(a), a, b).with(flags))
    }
    pub fn intrin(&mut self, i: Intrinsic, ty: Ty, args: &[Val]) -> Val {
        let a = self.f.add_extra_vals(args);
        self.emit(Inst { sub: i as u16, ..Inst::new(Op::Intrin, ty, a, args.len() as u32, 0) })
    }
    pub fn field(&mut self, ty: Ty, agg: Val, n: u32) -> Val {
        self.emit(Inst::new(Op::ExtractValue, ty, agg.0, n, 0))
    }
    pub fn shuffle(&mut self, a: Val, b: Val, ty: Ty, mask: &[u32]) -> Val {
        let from = self.f.ty(a);
        debug_assert_eq!(mask.len(), ty.lanes() as usize);
        if mask.iter().all(|&m| m == u32::MAX) {
            return self.poison(ty);
        }
        if from == ty && mask.iter().enumerate().all(|(i, &m)| m == i as u32 || m == u32::MAX) {
            return a;
        }
        // What one shuffle of constants is worth.
        if self.f.op(a).is_const() && (self.f.op(b).is_const())
            && let (Some(x), y) = (self.const_lanes(a), self.const_lanes(b))
        {
            let y = y.unwrap_or_else(|| vec![0; x.len()]);
            let all: Vec<u64> = x.into_iter().chain(y).collect();
            let l: Vec<u64> = mask.iter().map(|&m| all.get(m as usize).copied().unwrap_or(0)).collect();
            return self.vconst(ty, &l);
        }
        let c = self.f.add_extra(mask);
        self.emit(Inst::new(Op::Shuffle, ty, a.0, b.0, c))
    }
    pub fn shuffle1(&mut self, a: Val, mask: &[u32]) -> Val {
        let ty = self.f.ty(a);
        let p = self.poison(ty);
        self.shuffle(a, p, ty, mask)
    }
    pub fn extract(&mut self, v: Val, lane: u32) -> Val {
        let e = self.f.ty(v).scalar();
        if let Some(l) = self.const_lanes(v) {
            return if e.is_float() { self.f.fconst(e, l[lane as usize]) } else { self.f.iconst(e, l[lane as usize]) };
        }
        let i = *self.f.inst(v);
        if i.op == Op::InsertElt
            && let Some(n) = self.f.as_iconst(i.vc())
        {
            return if n == lane as u64 { i.vb() } else { self.extract(i.va(), lane) };
        }
        if self.is_undef(v) {
            return self.poison(e);
        }
        if e == Ty::I8 && !self.c.sse41 {
            // SSE2 only reads 16-bit lanes.
            let w = self.bitcast(v, Ty::vec(self.f.ty(v).lanes() / 2, Ty::I16).unwrap());
            let h = self.extract(w, lane / 2);
            let h = self.shift(Op::LShr, h, lane % 2 * 8);
            return self.cast(Op::Trunc, h, Ty::I8);
        }
        let n = self.int(Ty::I32, lane as u64);
        self.emit(Inst::bin(Op::ExtractElt, e, v, n))
    }
    pub fn insert(&mut self, v: Val, x: Val, lane: u32) -> Val {
        let ty = self.f.ty(v);
        if self.is_undef(x) {
            return v;
        }
        if ty.scalar() == Ty::I8 && !self.c.sse41 {
            let wide = Ty::vec(ty.lanes() / 2, Ty::I16).unwrap();
            let w = self.bitcast(v, wide);
            let x = self.cast(Op::ZExt, x, Ty::I16);
            let x = if lane % 2 == 1 { self.shift(Op::Shl, x, 8) } else { x };
            let keep = if lane % 2 == 1 { 0xff } else { 0xff00 };
            let h = self.extract(w, lane / 2);
            // The other byte may be undefined: that must not spread.
            let h = if self.is_undef(h) { self.int(Ty::I16, 0) } else { self.emit(Inst::un(Op::Freeze, Ty::I16, h)) };
            let h = self.and_imm(h, keep);
            let h = self.bin(Op::Or, h, x);
            let w = self.insert(w, h, lane / 2);
            return self.bitcast(w, ty);
        }
        let n = self.int(Ty::I32, lane as u64);
        self.emit(Inst::new(Op::InsertElt, ty, v.0, x.0, n.0))
    }
    /// Memory in the frame.
    pub fn stack(&mut self, bytes: u32, align: u8) -> Val {
        let first = self.f.first(self.f.entry());
        self.f.insert_before(first, Inst { sub: align as u16, ..Inst::new(Op::Alloca, Ty::PTR, bytes, 0, 0) })
    }
    pub fn offset(&mut self, p: Val, off: i64) -> Val {
        if off == 0 { p } else { self.emit(Inst::offset(p, off as i32)) }
    }
}
