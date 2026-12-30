//! Numbers that fit in 16 bits, computed on 32-bit lanes: C does everything in `int`. The machine multiplies 16-bit lanes in one instruction, 32-bit ones in
//! eight (SSE2), and saturates while it narrows.
use crate::Lg;
use zeus_ir::*;

/// Is there a product of 32-bit lanes that comes from narrower numbers, on a machine that has the 32-bit one? (Without it, legal rewrites them all.)
pub fn any(f: &Func, c: crate::shape::Caps) -> bool {
    any_vector(f, c) || f.layout.iter().any(|&b| f.block_insts(b).any(|v| late_sign(f, v).is_some()))
}

/// `sext i64 (mul nsw i32 x, y)` where x and y were extended to 32 bits, or are constants: the product.
fn late_sign(f: &Func, v: Val) -> Option<Val> {
    let i = f.inst(v);
    if i.op != Op::SExt || i.ty != Ty::I64 {
        return None;
    }
    let m = f.inst(i.va());
    let grown = |v: Val| matches!(f.op(v), Op::SExt | Op::ZExt) && f.block_of(v) != Block::NONE;
    let ok = m.op == Op::Mul && m.ty == Ty::I32 && m.flags.has(Fl::NSW) && grown(m.va()) && (grown(m.vb()) || f.op(m.vb()) == Op::IConst);
    ok.then(|| i.va())
}

fn any_vector(f: &Func, c: crate::shape::Caps) -> bool {
    let grown = |v: Val| matches!(f.op(v), Op::SExt | Op::ZExt | Op::Sub | Op::Add | Op::AShr | Op::And);
    c.sse41
        && f.layout.iter().any(|&b| {
            f.block_insts(b).any(|v| {
                let i = f.inst(v);
                i.op == Op::Mul && i.ty.is_vec() && i.ty.scalar() == Ty::I32 && (grown(i.va()) || grown(i.vb()))
            })
        })
}

/// `trunc(min(max(x, lo), hi))`: the trunc, x, lo and hi.
pub type Clamp = (Val, Val, i64, i64);

impl Lg<'_> {
    /// Smallest and largest lane of a vector of integers of 32 bits or less, as signed numbers.
    pub fn lane_range(&self, v: Val, depth: u32) -> (i64, i64) {
        let i = *self.f.inst(v);
        let w = i.ty.scalar().bits();
        if !i.ty.is_vec() || !i.ty.scalar().is_int() || w > 32 || w == 1 {
            return (i64::MIN, i64::MAX);
        }
        let all = (-(1i64 << (w - 1)), (1i64 << (w - 1)) - 1);
        if let Some(l) = self.const_lanes(v) {
            let l = l.iter().map(|&x| sext(x, w));
            return l.clone().min().zip(l.max()).unwrap_or(all);
        }
        if depth == 0 {
            return all;
        }
        let of = |v: Val| self.lane_range(v, depth - 1);
        let by = |v: Val| self.const_splat(v).map(|n| n.min(w as u64 - 1) as u32);
        let r = match i.op {
            Op::SExt | Op::ZExt => {
                let n = self.f.ty(i.va()).scalar().bits();
                if n == 1 {
                    if i.op == Op::SExt { (-1, 0) } else { (0, 1) }
                } else if i.op == Op::ZExt {
                    let r = if n <= 32 { of(i.va()) } else { all };
                    if r.0 >= 0 { r } else { (0, (1 << n) - 1) }
                } else {
                    let r = of(i.va());
                    (r.0.max(-(1 << (n - 1))), r.1.min((1 << (n - 1)) - 1))
                }
            }
            Op::AShr | Op::LShr | Op::Shl => match by(i.vb()) {
                Some(n) => {
                    let r = of(i.va());
                    match i.op {
                        Op::Shl => (r.0 << n, r.1 << n),
                        Op::LShr if r.0 < 0 => if n > 0 { (0, (u32::MAX >> (32 - w) >> n) as i64) } else { all },
                        _ => (r.0 >> n, r.1 >> n),
                    }
                }
                None => all,
            },
            Op::And => {
                let (a, b) = (of(i.va()), of(i.vb()));
                match (a.0 >= 0, b.0 >= 0) {
                    (true, true) => (0, a.1.min(b.1)),
                    (true, false) => (0, a.1),
                    (false, true) => (0, b.1),
                    _ => all,
                }
            }
            Op::Add | Op::Sub => {
                let (a, b) = (of(i.va()), of(i.vb()));
                if i.op == Op::Add { (a.0 + b.0, a.1 + b.1) } else { (a.0 - b.1, a.1 - b.0) }
            }
            Op::Select => {
                let (a, b) = (of(i.vb()), of(i.vc()));
                (a.0.min(b.0), a.1.max(b.1))
            }
            Op::Intrin => {
                let k = Intrinsic::from(i.sub);
                if matches!(k, Intrinsic::SMin | Intrinsic::SMax) {
                    let a = self.f.args(v);
                    let (a, b) = (of(a[0]), of(a[1]));
                    if k == Intrinsic::SMin { (a.0.min(b.0), a.1.min(b.1)) } else { (a.0.max(b.0), a.1.max(b.1)) }
                } else {
                    all
                }
            }
            Op::BitCast => match self.with_zeros(i.va(), w) {
                Some((x, y)) => {
                    let (a, b) = (of(x), of(y));
                    if a.0 >= 0 && b.0 >= 0 { (0, a.1.max(b.1)) } else { (0, (1i64 << (w / 2)) - 1) }
                }
                None => all,
            },
            _ => all,
        };
        if r.0 < all.0 || r.1 > all.1 { all } else { r }
    }
    /// Lanes of half of `w` bits interleaved with zeros: what the other ones are taken from.
    fn with_zeros(&self, v: Val, w: u32) -> Option<(Val, Val)> {
        let i = self.f.inst(v);
        if i.op != Op::Shuffle || i.ty.scalar().bits() * 2 != w || self.f.ty(i.va()) != i.ty {
            return None;
        }
        let n = i.ty.lanes();
        let zero = |v: Val| self.const_lanes(v).is_some_and(|l| l.iter().all(|&x| x == 0));
        let (a, b) = (zero(i.va()), zero(i.vb()));
        let m = &self.f.extra[i.c as usize..][..n as usize];
        let high = m.iter().skip(1).step_by(2).all(|&m| m == u32::MAX || if m < n { a } else { b });
        let from = |second: bool| m.iter().step_by(2).any(|&m| m != u32::MAX && (m >= n) == second);
        let (x, y) = (from(false), from(true));
        (high && (x || y)).then(|| (if x { i.va() } else { i.vb() }, if y { i.vb() } else { i.va() }))
    }

    /// `y >> 16` with signs, y made of 16-bit lanes that go by two: y, and the one that both halves of each lane come from.
    fn doubled(&self, v: Val) -> Option<(Val, Val, Vec<u32>)> {
        let i = self.f.inst(v);
        if i.op != Op::AShr || self.const_splat(i.vb()) != Some(16) {
            return None;
        }
        let y = i.va();
        let s = self.f.inst(y);
        if s.op != Op::BitCast {
            return None;
        }
        let k = self.f.inst(s.va());
        let n = k.ty.lanes();
        if k.op != Op::Shuffle || k.ty.scalar() != Ty::I16 || self.f.ty(k.va()) != k.ty || k.va() != k.vb() {
            return None;
        }
        let m = &self.f.extra[k.c as usize..][..n as usize];
        m.chunks(2).all(|p| p[0] != u32::MAX && p[1] != u32::MAX && p[0] % n == p[1] % n).then(|| (y, k.va(), m.iter().step_by(2).map(|x| x % n).collect()))
    }

    /// Product of 32-bit lanes when both factors fit in 16 bits. None if they may not, or if it would not be faster.
    pub fn mul_shorts(&mut self, a: Val, b: Val) -> Option<Val> {
        use Intrinsic::*;
        let ty = self.ty(a);
        if self.const_splat(b).is_some_and(|k| k.is_power_of_two()) {
            return None;
        }
        let (ra, rb) = (self.lane_range(a, 6), self.lane_range(b, 6));
        let half = self.lanes_as(ty, 16);
        let wide = ty.bits() == 256;
        let short = |r: (i64, i64)| r.0 >= -0x8000 && r.1 <= 0x7fff;
        if short(ra) && short(rb) {
            // Each lane gives low * low + high * high: the high half of one of them has to be zero, the other can have anything there.
            let (z, o) = if ra.0 >= 0 {
                (a, b)
            } else if rb.0 >= 0 {
                (b, a)
            } else if self.f.op(b).is_const() {
                (self.and_imm(b, 0xffff), a)
            } else {
                (self.high_cleared(a), b)
            };
            let o = self.doubled(o).map_or(o, |d| d.0);
            let (z, o) = (self.bitcast(z, half), self.bitcast(o, half));
            return Some(self.intrin(if wide { X86Pmaddwd256 } else { X86Pmaddwd128 }, ty, &[z, o]));
        }
        let word = |r: (i64, i64)| r.0 >= 0 && r.1 <= 0xffff;
        if word(ra) && word(rb) && !self.c.sse41 {
            let (x, y) = (self.bitcast(a, half), self.bitcast(b, half));
            let low = self.bin(Op::Mul, x, y);
            let high = self.mul_high(x, y, false);
            let (low, high) = (self.bitcast(low, ty), self.bitcast(high, ty));
            let high = self.shift(Op::Shl, high, 16);
            return Some(self.bin(Op::Or, low, high));
        }
        None
    }
    /// A product that the machine has, but slower than on 16 bits.
    pub fn short_product(&mut self, v: Val) -> bool {
        let i = *self.f.inst(v);
        if i.op != Op::Mul || !i.ty.is_vec() || i.ty.scalar() != Ty::I32 || !self.c.sse41 || !crate::shape::legal(self.c, i.ty) {
            return false;
        }
        match self.mul_shorts(i.va(), i.vb()) {
            Some(r) => {
                self.replace(v, r);
                true
            }
            None => false,
        }
    }
    /// The same low 16 bits in each 32-bit lane, zeros above.
    fn high_cleared(&mut self, v: Val) -> Val {
        if let Some((_, x, m)) = self.doubled(v) {
            let t = self.ty(x);
            let zero = self.f.zero(t);
            let m: Vec<u32> = m.iter().flat_map(|&k| [k, t.lanes() + k]).collect();
            let r = self.shuffle(x, zero, t, &m);
            return self.bitcast(r, self.f.ty(v));
        }
        let i = *self.f.inst(v);
        match i.op {
            Op::SExt if self.f.ty(i.va()).scalar() == Ty::I16 => self.emit(Inst::un(Op::ZExt, i.ty, i.va())),
            Op::AShr if self.const_splat(i.vb()) == Some(16) => self.shift(Op::LShr, i.va(), 16),
            _ => self.and_imm(v, 0xffff),
        }
    }
    /// The low 16 bits of each 32-bit lane, copies of their sign above: only when they are not there yet.
    pub fn sign_from_16(&mut self, v: Val) -> Val {
        let i = *self.f.inst(v);
        match i.op {
            Op::LShr | Op::AShr => {
                if let Some(n @ 1..=16) = self.const_splat(i.vb()) {
                    let x = if n == 16 { i.va() } else { self.shift(Op::Shl, i.va(), 16 - n as u32) };
                    return self.shift(Op::AShr, x, 16);
                }
            }
            Op::And if self.const_lanes(i.vb()).is_some_and(|l| l.iter().all(|x| x & 0xffff == 0xffff)) => return self.sign_from_16(i.va()),
            _ => {}
        }
        let v = self.shift(Op::Shl, v, 16);
        self.shift(Op::AShr, v, 16)
    }

    /// A sum in 64 bits of products of shorts: the factors are extended to 64 bits at once, where `mov` and `movsx` cost the same, and the products need nothing
    /// more. (The first extension is made next to the one to 32 bits: often out of the loop.)
    pub fn long_products(&mut self) {
        let mut found = Vec::new();
        for &b in &self.f.layout {
            found.extend(self.f.block_insts(b).filter(|&v| late_sign(self.f, v).is_some()));
        }
        if found.is_empty() {
            return;
        }
        let uses = self.f.use_counts();
        let mut made: Vec<(Val, Val)> = Vec::new();
        for v in found {
            let m = late_sign(self.f, v).unwrap();
            if uses[m.ix()] != 1 {
                continue;
            }
            let i = *self.f.inst(m);
            let mut long = |l: &mut Self, x: Val| {
                if let Some(c) = l.f.as_sconst(x) {
                    return l.f.iconst(Ty::I64, c as u64);
                }
                if let Some(&(_, y)) = made.iter().find(|p| p.0 == x) {
                    return y;
                }
                let e = *l.f.inst(x);
                l.at = l.f.next(x);
                let y = l.emit(Inst::un(e.op, Ty::I64, e.va()));
                made.push((x, y));
                l.stale.push(x);
                y
            };
            let (x, y) = (long(self, i.va()), long(self, i.vb()));
            self.stale.push(m);
            *self.f.inst_mut(v) = Inst { flags: Fl::NSW, ..Inst::bin(Op::Mul, Ty::I64, x, y) };
        }
    }
    /// Finds the narrowings of a clamped number, before the clamp is taken apart.
    pub fn find_clamps(&mut self) {
        use Intrinsic::*;
        for &b in &self.f.layout {
            for v in self.f.block_insts(b) {
                let i = self.f.inst(v);
                if i.op != Op::Trunc || !i.ty.is_vec() {
                    continue;
                }
                let step = |v: Val| {
                    let i = self.f.inst(v);
                    if i.op != Op::Intrin {
                        return None;
                    }
                    let k = Intrinsic::from(i.sub);
                    let a = self.f.args(v);
                    let w = i.ty.scalar().bits();
                    matches!(k, SMin | SMax | UMin).then(|| self.const_splat(a[1]).map(|c| (k, a[0], sext(c, w))))?
                };
                let Some((k, y, c)) = step(i.va()) else { continue };
                let Some((l, x, d)) = step(y) else { continue };
                let (lo, hi) = match (k, l) {
                    (SMin, SMax) => (d, c),
                    (SMax, SMin) => (c, d),
                    (UMin, SMax) if d >= 0 && c >= 0 => (d, c),
                    _ => continue,
                };
                let (from, to) = (self.f.ty(x).scalar().bits(), i.ty.scalar().bits());
                let fits = |n: u32| lo >= -(1i64 << (n - 1)) && hi < 1i64 << (n - 1);
                let ok = matches!((from, to), (32, 16 | 8) | (16, 8)) && lo <= hi && (fits(to) || to == 8 && lo >= 0 && hi <= 255);
                if ok {
                    self.clamps.push((v, x, lo, hi));
                }
            }
        }
    }
    /// Pieces of `x`, `n` integers of 32 or 16 bits, kept between lo and hi and narrowed to `to`.
    pub fn clamp_to(&mut self, p: &[Val], n: u32, to: Ty, lo: i64, hi: i64) -> Vec<Val> {
        use Intrinsic::*;
        let mut p = p.to_vec();
        if self.ty(p[0]).scalar() == Ty::I32 {
            p = self.narrow_with(&p, n, &mut |l, a, b| l.pack_with([X86Packssdw128, X86Packssdw256], a, b));
        }
        let full = if to == Ty::I16 { lo == -0x8000 && hi == 0x7fff } else { lo == 0 && hi == 255 || lo == -128 && hi == 127 };
        if !full {
            p = p
                .iter()
                .map(|&x| {
                    let t = self.f.ty(x);
                    let (a, b) = (self.splat(t, lo as u64), self.splat(t, hi as u64));
                    let x = self.intrin(SMax, t, &[x, a]);
                    self.intrin(SMin, t, &[x, b])
                })
                .collect();
        }
        if to == Ty::I8 {
            let k = if lo >= 0 { [X86Packuswb128, X86Packuswb256] } else { [X86Packsswb128, X86Packsswb256] };
            p = self.narrow_with(&p, n, &mut |l, a, b| l.pack_with(k, a, b));
        }
        p
    }
}
