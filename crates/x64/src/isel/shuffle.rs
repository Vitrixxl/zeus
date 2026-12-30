//! Shuffles: from a list of lanes to as few instructions as possible.
use super::*;

const ANY: u32 = u32::MAX;

fn vt(lanes: u32, e: Ty) -> Ty {
    Ty::vec(lanes, e).unwrap()
}

/// Where a two-bit-per-lane immediate takes each lane from; undefined lanes stay in place.
fn imm4(m: &[u32]) -> i32 {
    m.iter().enumerate().map(|(k, &l)| (if l == ANY { k as u32 } else { l & 3 }) << (2 * k)).sum::<u32>() as i32
}
fn fits(m: &[u32], want: impl Fn(u32) -> u32) -> bool {
    m.iter().enumerate().all(|(k, &l)| l == ANY || l == want(k as u32))
}

impl Isel<'_> {
    /// A shuffle that takes the first lanes of a register is only another name for it.
    pub(super) fn low_part(&self, v: Val) -> Option<Val> {
        let i = self.f.inst(v);
        let n = i.ty.lanes();
        let from = self.f.ty(i.va());
        if from.is_vec() && from.scalar() == Ty::I1 {
            return None;
        }
        let m = &self.f.extra[i.c as usize..(i.c + n) as usize];
        // Narrower or of the same size: a wider register would need its top half to exist.
        let ok = i.ty.bits() <= from.bits() || from.bits() < 128 && i.ty.bits() <= 128;
        let from_lanes = from.lanes();
        // (A ymm seen as an xmm keeps its vreg: only its low half is then used.)
        (ok && m.iter().enumerate().all(|(k, &l)| l == ANY || l == k as u32 && l < from_lanes)).then(|| i.va())
    }

    pub(super) fn shuffle(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.f.ty(i.va());
        let n = i.ty.lanes();
        let mask: Vec<u32> = self.f.extra[i.c as usize..(i.c + n) as usize].to_vec();
        let d = self.vreg_of(v);
        let e = i.ty.scalar();
        if from.scalar() == Ty::I1 {
            return Err("x64: shuffle of masks".into());
        }
        let half = 128 / e.bits();
        // Halves of a 256-bit register.
        if from.bits() == 256 && i.ty.bits() <= 128 {
            if fits(&mask, |k| k + half) {
                let a = self.reg(i.va())?;
                let op = if e.is_float() || !self.feat.has(Feat::AVX2) { V::Vextractf128 } else { V::Vextracti128 };
                self.vop_imm(Shape::StoreI, op, from, d, a, R::NONE, 1);
                return Ok(());
            }
            return Err(format!("x64: shuffle from {from:?} to {:?}", i.ty));
        }
        if from.bits() <= 128 && i.ty.bits() == 256 {
            // Two registers side by side.
            let fl = from.lanes();
            let (lo, hi) = mask.split_at(half as usize);
            if from.bits() == 128 && fits(lo, |k| k) && fits(hi, |k| k + fl) {
                let undef = hi.iter().all(|&l| l == ANY);
                let a = self.reg(i.va())?;
                let t = self.new_reg(i.ty);
                self.emit(MInst::copy(t, a));
                if undef {
                    self.emit(MInst::copy(d, t));
                    return Ok(());
                }
                let op = if e.is_float() || !self.feat.has(Feat::AVX2) { V::Vinsertf128 } else { V::Vinserti128 };
                let b = self.float_src(i.vb(), true)?;
                self.vop_imm(Shape::V3I, op, i.ty, d, t, b, 1);
                return Ok(());
            }
            // The same one twice, or a splat of its first lane.
            if from.bits() == 128 && fits(lo, |k| k) && fits(hi, |k| k) {
                let a = self.reg(i.va())?;
                let t = self.new_reg(i.ty);
                self.emit(MInst::copy(t, a));
                self.vop_imm(Shape::V3I, V::Vinsertf128, i.ty, d, t, a, 1);
                return Ok(());
            }
            if self.broadcast(i.ty, d, i.va(), &mask)? {
                return Ok(());
            }
            return Err(format!("x64: shuffle from {from:?} to {:?}", i.ty));
        }
        if from.bits() < 128 || i.ty.bits() < 128 {
            // Narrow vectors: any register of 128 bits will do.
            let wide = vt(half, e);
            let fl = from.lanes();
            let mut m: Vec<u32> = mask.iter().map(|&l| if l == ANY || l < fl { l } else { l - fl + half }).collect();
            m.resize(half as usize, ANY);
            return self.shuffle_lanes(wide, d, i.va(), i.vb(), &m);
        }
        self.shuffle_lanes(i.ty, d, i.va(), i.vb(), &mask)
    }

    /// Splat of lane 0.
    fn broadcast(&mut self, ty: Ty, d: R, x: Val, mask: &[u32]) -> Res<bool> {
        if !fits(mask, |_| 0) || !self.feat.has(Feat::AVX) {
            return Ok(false);
        }
        let e = ty.scalar();
        let bits = e.bits();
        let k = self.f.inst(x);
        // From memory: any AVX.
        if k.op == Op::InsertElt && self.f.as_iconst(k.vc()) == Some(0) && self.single(x) && self.s.vmap[x.ix()].is_none() && bits >= 32 {
            let y = k.vb();
            if let Some(m) = self.foldable_load(y, bits / 8) {
                let op = match (bits, ty.bits()) {
                    (32, _) => V::Vbroadcastss,
                    (_, 256) => V::Vbroadcastsd,
                    _ => V::Movddup,
                };
                self.vop(Shape::V2, op, ty, d, R::NONE, m);
                return Ok(true);
            }
        }
        if !self.feat.has(Feat::AVX2) {
            return Ok(false);
        }
        let a = self.reg(x)?;
        let op = match (e.is_float(), bits) {
            (true, 32) => V::Vbroadcastss,
            (true, _) if ty.bits() == 256 => V::Vbroadcastsd,
            (true, _) => V::Movddup,
            (_, 8) => V::Vpbroadcastb,
            (_, 16) => V::Vpbroadcastw,
            (_, 32) => V::Vpbroadcastd,
            _ => V::Vpbroadcastq,
        };
        self.vop(Shape::V2, op, ty, d, R::NONE, a);
        Ok(true)
    }

    /// d = the first lane of `a`, a register of 128 bits, in every lane.
    pub(super) fn splat_first(&mut self, ty: Ty, d: R, a: R) -> Res {
        let e = ty.scalar();
        if self.feat.has(Feat::AVX2) {
            let op = match (e.is_float(), e.bits()) {
                (true, 32) => V::Vbroadcastss,
                (true, _) if ty.bits() == 256 => V::Vbroadcastsd,
                (true, _) => V::Movddup,
                (_, 8) => V::Vpbroadcastb,
                (_, 16) => V::Vpbroadcastw,
                (_, 32) => V::Vpbroadcastd,
                _ => V::Vpbroadcastq,
            };
            self.vop(Shape::V2, op, ty, d, R::NONE, a);
            return Ok(());
        }
        let half = vt(128 / e.bits(), e);
        let zeros = vec![0; half.lanes() as usize];
        if ty.bits() == 128 {
            return self.shuffle_regs(half, d, a, a, false, &zeros);
        }
        let (r, t) = (self.new_reg(half), self.new_reg(ty));
        self.shuffle_regs(half, r, a, a, false, &zeros)?;
        self.emit(MInst::copy(t, r));
        self.vop_imm(Shape::V3I, V::Vinsertf128, ty, d, t, r, 1);
        Ok(())
    }

    /// Any shuffle of two vectors of the type of the result.
    pub(super) fn shuffle_lanes(&mut self, ty: Ty, d: R, x: Val, y: Val, mask: &[u32]) -> Res {
        let n = ty.lanes();
        let undef = |this: &Self, v: Val| matches!(this.f.op(v), Op::Undef | Op::Poison);
        let mut mask: Vec<u32> = mask
            .iter()
            .map(|&l| if l == ANY || l < n && undef(self, x) || l >= n && undef(self, y) { ANY } else if x == y && l >= n { l - n } else { l })
            .collect();
        let (mut x, mut y) = (x, y);
        let uses_x = mask.iter().any(|&l| l < n);
        let uses_y = mask.iter().any(|&l| l != ANY && l >= n);
        if !uses_x && !uses_y {
            self.emit(MInst::new(O::UNDEF, Size::D).d(d));
            return Ok(());
        }
        // Zeros can come from either side: a constant goes second.
        if !uses_x || uses_y && self.f.op(x).is_const() {
            std::mem::swap(&mut x, &mut y);
            mask.iter_mut().filter(|l| **l != ANY).for_each(|l| *l = (*l + n) % (2 * n));
        }
        let two = uses_x && uses_y;
        if !two && self.broadcast(ty, d, x, &mask)? {
            return Ok(());
        }
        let a = self.reg(x)?;
        let b = if two { self.reg(y)? } else { a };
        self.shuffle_regs(ty, d, a, b, two, &mask)
    }

    /// d = lanes of a (0..n) and b (n..2n).
    fn shuffle_regs(&mut self, ty: Ty, d: R, a: R, b: R, two: bool, mask: &[u32]) -> Res {
        // Wider lanes first: they have more instructions.
        let mut m = mask.to_vec();
        let mut bits = ty.scalar().bits();
        while bits < 64 && m.len() > 2 && m.chunks(2).all(|p| (p[0] == ANY || p[0] % 2 == 0) && (p[1] == ANY || p[1] % 2 == 1) && (p[0] == ANY || p[1] == ANY || p[1] == p[0] + 1)) {
            m = m.chunks(2).map(|p| if p[0] != ANY { p[0] / 2 } else if p[1] != ANY { p[1] / 2 } else { ANY }).collect();
            bits *= 2;
        }
        let e = match (ty.scalar().is_float(), bits) {
            (true, 32) => Ty::F32,
            (true, _) => Ty::F64,
            (false, b) => Ty::int(b),
        };
        let t = vt(ty.bits() / bits, e);
        if ty.bits() == 256 { self.shuffle_256(t, d, a, b, two, &m) } else { self.shuffle_128(t, d, a, b, two, &m) }
    }

    /// Tries one instruction that does the same thing in each 128-bit half (`m`: the lanes of one half, of a then b).
    fn one_step(&mut self, ty: Ty, d: R, a: R, b: R, two: bool, m: &[u32]) -> bool {
        let e = ty.scalar();
        let bits = e.bits();
        let n = m.len() as u32;
        let float = e.is_float();
        if !two && fits(m, |k| k) {
            self.emit(MInst::copy(d, a));
            return true;
        }
        // Interleaving, in both orders.
        let unpack = |hi: bool| match (float, bits) {
            (true, 32) => if hi { V::Unpckhps } else { V::Unpcklps },
            (true, _) => if hi { V::Unpckhpd } else { V::Unpcklpd },
            (_, 8) => if hi { V::Punpckhbw } else { V::Punpcklbw },
            (_, 16) => if hi { V::Punpckhwd } else { V::Punpcklwd },
            (_, 32) => if hi { V::Punpckhdq } else { V::Punpckldq },
            _ => if hi { V::Punpckhqdq } else { V::Punpcklqdq },
        };
        // One operand, 32 or 64-bit lanes: any order.
        if !two && bits >= 32 {
            let m4: Vec<u32> = if bits == 32 { m.to_vec() } else { m.iter().flat_map(|&l| if l == ANY { [ANY; 2] } else { [2 * l, 2 * l + 1] }).collect() };
            if float && bits == 64 && fits(m, |_| 0) && self.feat.has(Feat::SSE3) {
                self.vop(Shape::V2, V::Movddup, ty, d, R::NONE, a);
                return true;
            }
            if float && self.m.vex && bits == 32 {
                self.vop_imm(Shape::V2I, V::VpermilpsI, ty, d, R::NONE, a, imm4(&m4));
            } else if float {
                // (Legacy: pshufd saves the copy; one cycle of delay between domains at worst.)
                if self.m.vex {
                    let i = m.iter().enumerate().map(|(k, &l)| (if l == ANY { k as u32 } else { l }) << k).sum::<u32>();
                    let i = if ty.bits() > 128 { i | i << 2 } else { i };
                    self.vop_imm(Shape::V2I, V::VpermilpdI, ty, d, R::NONE, a, i as i32);
                } else {
                    self.vop_imm(Shape::V2I, V::Pshufd, ty, d, R::NONE, a, imm4(&m4));
                }
            } else {
                self.vop_imm(Shape::V2I, V::Pshufd, ty, d, R::NONE, a, imm4(&m4));
            }
            return true;
        }
        for hi in [false, true] {
            let base = if hi { n / 2 } else { 0 };
            let second = if two { n } else { 0 };
            if fits(m, |k| base + k / 2 + if k % 2 == 1 { second } else { 0 }) {
                self.vop(Shape::V3, unpack(hi), ty, d, a, b);
                return true;
            }
            if two && fits(m, |k| base + k / 2 + if k % 2 == 0 { second } else { 0 }) {
                self.vop(Shape::V3, unpack(hi), ty, d, b, a);
                return true;
            }
        }
        // 16-bit lanes that stay in their 64-bit half.
        if !two && bits == 16 {
            let (lo, hi) = m.split_at(4);
            let lo_id = fits(lo, |k| k);
            let hi_id = fits(hi, |k| k + 4);
            if hi_id && lo.iter().all(|&l| l == ANY || l < 4) {
                self.vop_imm(Shape::V2I, V::Pshuflw, ty, d, R::NONE, a, imm4(lo));
                return true;
            }
            if lo_id && hi.iter().all(|&l| l == ANY || l >= 4) {
                self.vop_imm(Shape::V2I, V::Pshufhw, ty, d, R::NONE, a, imm4(hi));
                return true;
            }
        }
        // Lanes that stay in place, from one or the other.
        if two && m.iter().enumerate().all(|(k, &l)| l == ANY || l % n == k as u32) {
            let sel: u32 = m.iter().enumerate().map(|(k, &l)| ((l != ANY && l >= n) as u32) << k).sum();
            if self.feat.has(Feat::SSE41) && bits >= 16 {
                let wide = |sel: u32, by: u32| (0..n * by).map(|k| (sel >> (k / by) & 1) << k).sum::<u32>();
                let y = ty.bits() > 128;
                let (op, imm) = if float || y && !self.feat.has(Feat::AVX2) {
                    if bits == 32 { (V::Blendps, sel | if y { sel << 4 } else { 0 }) } else { (V::Blendpd, sel | if y { sel << 2 } else { 0 }) }
                } else if bits >= 32 && self.feat.has(Feat::AVX2) {
                    let s = wide(sel, bits / 32);
                    (V::Vpblendd, s | if y { s << 4 } else { 0 })
                } else {
                    (V::Pblendw, wide(sel, bits / 16))
                };
                self.vop_imm(Shape::V3I, op, ty, d, a, b, imm as i32);
                return true;
            }
            if bits == 64 && ty.bits() == 128 {
                // [b0, a1] or [a0, b1]
                if sel == 1 {
                    self.v3(V::Movsd, d, a, b);
                } else {
                    self.v3(V::Movsd, d, b, a);
                }
                return true;
            }
            // The first from one, the others (those that matter) from the other.
            let all = |r: std::ops::Range<usize>, second: bool| m[r].iter().all(|&l| l == ANY || (l >= n) == second);
            if bits == 32 && ty.bits() == 128 && (all(0..1, true) && all(1..4, false) || all(0..1, false) && all(1..4, true)) {
                if all(0..1, true) && all(1..4, false) { self.v3(V::Movss, d, a, b) } else { self.v3(V::Movss, d, b, a) }
                return true;
            }
        }
        // Low half from one, high half from the other.
        if two && bits == 32 {
            let side = |p: &[u32]| {
                let mut s = None;
                for &l in p {
                    if l != ANY {
                        if s.is_some_and(|x| x != (l >= 4)) {
                            return None;
                        }
                        s = Some(l >= 4);
                    }
                }
                Some(s)
            };
            if let (Some(l), Some(h)) = (side(&m[..2]), side(&m[2..])) {
                let (l, h) = (l.unwrap_or(false), h.unwrap_or(true));
                let (p, q) = (if l { b } else { a }, if h { b } else { a });
                self.vop_imm(Shape::V3I, V::Shufps, ty, d, p, q, imm4(m));
                return true;
            }
        }
        if two && bits == 64 {
            let (l, h) = (if m[0] == ANY { 0 } else { m[0] }, if m[1] == ANY { 3 } else { m[1] });
            let (p, q) = (if l >= 2 { b } else { a }, if h >= 2 { b } else { a });
            let i = (l & 1) | (h & 1) << 1;
            let i = if ty.bits() > 128 { i | i << 2 } else { i };
            self.vop_imm(Shape::V3I, V::Shufpd, ty, d, p, q, i as i32);
            return true;
        }
        // A window on the two registers one after the other.
        let bytes = bits / 8;
        for k in 1..n * 2 {
            if !two && k < n && fits(&m.iter().map(|&l| if l == ANY { ANY } else { (l + n - k) % n }).collect::<Vec<_>>(), |x| x) && self.feat.has(Feat::SSSE3) {
                self.vop_imm(Shape::V3I, V::Palignr, ty, d, a, a, (k * bytes) as i32);
                return true;
            }
            if two && k < n && self.feat.has(Feat::SSSE3) {
                if fits(m, |x| x + k) {
                    self.vop_imm(Shape::V3I, V::Palignr, ty, d, b, a, (k * bytes) as i32);
                    return true;
                }
                if fits(m, |x| (x + k + n) % (2 * n)) {
                    self.vop_imm(Shape::V3I, V::Palignr, ty, d, a, b, (k * bytes) as i32);
                    return true;
                }
            }
            if !two && k < n {
                // Undefined lanes let bytes fall off.
                if m[(n - k) as usize..].iter().all(|&l| l == ANY) && fits(m, |x| x + k) {
                    self.vop_imm(Shape::ShiftI, V::Psrldq, ty, d, a, R::NONE, (k * bytes) as i32);
                    return true;
                }
                if m[..k as usize].iter().all(|&l| l == ANY) && fits(&m[k as usize..], |x| x) {
                    self.vop_imm(Shape::ShiftI, V::Pslldq, ty, d, a, R::NONE, (k * bytes) as i32);
                    return true;
                }
            }
        }
        false
    }

    fn shuffle_128(&mut self, ty: Ty, d: R, a: R, b: R, two: bool, m: &[u32]) -> Res {
        if self.one_step(ty, d, a, b, two, m) {
            return Ok(());
        }
        let bits = ty.scalar().bits();
        let n = m.len() as u32;
        // One byte everywhere, without `pshufb`: twice the byte, then words.
        if bits == 8
            && !two
            && !self.feat.has(Feat::SSSE3)
            && let Some(k) = m.iter().copied().find(|&l| l != ANY)
            && m.iter().all(|&l| l == ANY || l == k)
        {
            let v8 = vt(8, Ty::I16);
            let t = self.new_reg(v8);
            self.v3(if k < 8 { V::Punpcklbw } else { V::Punpckhbw }, t, a, a);
            return self.shuffle_regs(v8, d, t, t, false, &[k % 8; 8]);
        }
        if two && bits == 32 {
            // Two shufps: gather the lanes wanted, then put them in order.
            let mut want: Vec<u32> = Vec::new();
            for half in [&m[..2], &m[2..]] {
                for &l in half {
                    if l != ANY && !want.contains(&l) {
                        want.push(l);
                    }
                }
            }
            let from_a: Vec<u32> = want.iter().copied().filter(|&l| l < 4).collect();
            let from_b: Vec<u32> = want.iter().copied().filter(|&l| l >= 4).collect();
            if from_a.len() <= 2 && from_b.len() <= 2 {
                let g = [from_a.first().copied().unwrap_or(0), from_a.get(1).copied().unwrap_or(1), from_b.first().copied().unwrap_or(4), from_b.get(1).copied().unwrap_or(5)];
                let t = self.xmm();
                self.vop_imm(Shape::V3I, V::Shufps, ty, t, a, b, imm4(&g));
                let o: Vec<u32> = m.iter().map(|&l| if l == ANY { ANY } else { g.iter().position(|&x| x == l).unwrap() as u32 }).collect();
                self.vop_imm(Shape::V3I, V::Shufps, ty, d, t, t, imm4(&o));
                return Ok(());
            }
            // Three from one side: the lone one is first put in the register of the others, next to a lane they do not need.
            let (big, small, bl, sl) = if from_a.len() == 3 { (a, b, 0, 4) } else { (b, a, 4, 0) };
            let lone = *m.iter().find(|&&l| l != ANY && (l >= 4) == (sl == 4)).unwrap();
            let k = m.iter().position(|&l| l == lone).unwrap();
            let mate = k ^ 1;
            let other = if m[mate] == ANY { bl } else { m[mate] };
            // t = [lone, lone, other, other]
            let t = self.xmm();
            self.vop_imm(Shape::V3I, V::Shufps, ty, t, small, big, imm4(&[lone & 3, lone & 3, other & 3, other & 3]));
            let pick = |l: u32, k: usize| if l == ANY { k as u32 & 3 } else { l & 3 };
            let (p, q) = if k % 2 == 0 { (0, 2) } else { (2, 0) };
            if k < 2 {
                self.vop_imm(Shape::V3I, V::Shufps, ty, d, t, big, imm4(&[p, q, pick(m[2], 2), pick(m[3], 3)]));
            } else {
                self.vop_imm(Shape::V3I, V::Shufps, ty, d, big, t, imm4(&[pick(m[0], 0), pick(m[1], 1), p, q]));
            }
            return Ok(());
        }
        // Bytes.
        let by = bits / 8;
        let bm: Vec<u32> = m.iter().flat_map(|&l| (0..by).map(move |k| if l == ANY { ANY } else { l * by + k })).collect();
        let _ = n;
        if self.feat.has(Feat::SSSE3) {
            let part = |second: bool| -> Vec<u8> { bm.iter().map(|&l| if l == ANY || (l >= 16) != second { 0x80 } else { (l & 15) as u8 }).collect() };
            let ca = self.shuffle_control(&part(false))?;
            if !two {
                self.v3(V::Pshufb, d, a, ca);
                return Ok(());
            }
            let cb = self.shuffle_control(&part(true))?;
            let (t, u) = (self.xmm(), self.xmm());
            self.v3(V::Pshufb, t, a, ca);
            self.v3(V::Pshufb, u, b, cb);
            self.v3(V::Por, d, t, u);
            return Ok(());
        }
        if bits == 16 && !two && self.words(ty, d, a, m) || two && bits <= 16 && self.narrow_two(ty, d, a, b, m) {
            return Ok(());
        }
        // Baseline: lane by lane through words.
        let mut r = R::NONE;
        for w in 0..8usize {
            let (l, h) = (bm[2 * w], bm[2 * w + 1]);
            if l == ANY && h == ANY {
                continue;
            }
            let g = self.gpr(Size::D);
            let v8 = vt(8, Ty::I16);
            let word = |this: &mut Self, l: u32| {
                let t = this.gpr(Size::D);
                this.vop_imm(Shape::V2I, V::Pextrw2, v8, t, R::NONE, if l >= 16 { b } else { a }, ((l & 15) / 2) as i32);
                t
            };
            if l != ANY && l % 2 == 0 && (h == ANY || h == l + 1) {
                let t = word(self, l);
                self.emit(MInst::copy(g, t));
            } else {
                let byte = |this: &mut Self, l: u32| {
                    let t = word(this, l);
                    let u = this.gpr(Size::D);
                    if l % 2 == 0 {
                        this.emit(MInst::new(O::MOVZX, Size::B).d(u).b(t));
                    } else {
                        this.emit(MInst::new(O::SHR, Size::D).d(u).a(t).i(8));
                    }
                    u
                };
                let lo = if l == ANY { None } else { Some(byte(self, l)) };
                if h == ANY {
                    self.emit(MInst::copy(g, lo.unwrap()));
                } else {
                    let hi = byte(self, h);
                    let s = self.gpr(Size::D);
                    self.emit(MInst::new(O::SHL, Size::D).d(s).a(hi).i(8));
                    match lo {
                        Some(lo) => self.emit(MInst::new(O::OR, Size::D).d(g).a(s).b(lo)),
                        None => self.emit(MInst::copy(g, s)),
                    }
                }
            }
            let next = self.xmm();
            if r.is_none() {
                r = self.xmm();
                self.emit(MInst::new(O::UNDEF, Size::D).d(r));
            }
            self.vop_imm(Shape::V3I, V::Pinsrw, v8, next, r, g, w as i32);
            r = next;
        }
        self.emit(MInst::copy(d, r));
        Ok(())
    }
    /// 16-bit lanes of one register, with SSE2: pshuflw and pshufhw put words side by side that go together, pshufd moves the pairs, pshuflw and pshufhw put them
    /// in order. Any of the five may be nothing. False when that is not enough.
    fn words(&mut self, ty: Ty, d: R, a: R, m: &[u32]) -> bool {
        const SAME: [u32; 4] = [0, 1, 2, 3];
        /// Pairs of words for one half of the result, and their order, if two are enough.
        fn half(m: &[u32], place: &[u32; 8]) -> Option<([u32; 2], [u32; 4])> {
            let mut p = [ANY; 2];
            let mut o = [ANY; 4];
            for (k, &l) in m.iter().enumerate() {
                if l == ANY {
                    continue;
                }
                let at = place[l as usize];
                // In its place if it can be.
                let q = [k / 2, 1 - k / 2].into_iter().find(|&q| p[q] == at / 2).or_else(|| [k / 2, 1 - k / 2].into_iter().find(|&q| p[q] == ANY))?;
                p[q] = at / 2;
                o[k] = 2 * q as u32 + at % 2;
            }
            Some((p, o))
        }
        let still = |o: &[u32], from: u32| o.iter().enumerate().all(|(k, &l)| l == ANY || l == from + k as u32);
        let used = |lo: u32| m.iter().any(|&l| l != ANY && l / 4 == lo);
        type Way = (u32, [u32; 4], [u32; 4], [u32; 4], [u32; 4], [u32; 4]);
        let mut best: Option<Way> = None;
        for x in 0..24u32 {
            for y in 0..24u32 {
                if x > 0 && !used(0) || y > 0 && !used(1) {
                    continue;
                }
                let order = |mut n: u32| {
                    let mut left = vec![0, 1, 2, 3];
                    [6, 2, 1, 1].map(|by| {
                        let k = n / by;
                        n %= by;
                        left.remove(k as usize % left.len())
                    })
                };
                let (s, t) = (order(x), order(y));
                let mut place = [0; 8];
                for k in 0..4 {
                    place[s[k] as usize] = k as u32;
                    place[4 + t[k] as usize] = 4 + k as u32;
                }
                let (Some((p, lo)), Some((q, hi))) = (half(&m[..4], &place), half(&m[4..], &place)) else { continue };
                let four = [p[0], p[1], q[0], q[1]];
                let cost = [&s, &t, &four, &lo, &hi].iter().map(|o| !still(*o, 0) as u32).sum::<u32>();
                if best.is_none_or(|b| cost < b.0) {
                    best = Some((cost, s, t, four, lo, hi));
                }
            }
        }
        let Some((_, s, t, four, lo, hi)) = best else { return false };
        let steps: Vec<(V, i32)> = [(V::Pshuflw, s), (V::Pshufhw, t), (V::Pshufd, four), (V::Pshuflw, lo), (V::Pshufhw, hi)]
            .iter()
            .filter(|x| x.1.iter().enumerate().any(|(k, &l)| l != ANY && l != SAME[k]))
            .map(|x| (x.0, imm4(&x.1)))
            .collect();
        if steps.is_empty() {
            self.emit(MInst::copy(d, a));
        }
        let mut from = a;
        for (k, &(op, imm)) in steps.iter().enumerate() {
            let to = if k + 1 == steps.len() { d } else { self.xmm() };
            self.vop_imm(Shape::V2I, op, ty, to, R::NONE, from, imm);
            from = to;
        }
        true
    }
    /// Lanes of two registers without pshufb: every other one, or each register put in order and the two merged.
    fn narrow_two(&mut self, ty: Ty, d: R, a: R, b: R, m: &[u32]) -> bool {
        let bits = ty.scalar().bits();
        let (even, odd) = (fits(m, |k| 2 * k), fits(m, |k| 2 * k + 1));
        if even || odd {
            let wide = vt(64 / bits, Ty::int(2 * bits));
            let t = [a, b].map(|x| {
                let r = self.xmm();
                if bits == 8 && even {
                    let c = self.pool(&[0xff, 0].repeat(8));
                    self.v3(V::Pand, r, x, Src::M(c));
                } else if bits == 8 {
                    self.vop_imm(Shape::ShiftI, V::PsrlwI, wide, r, x, R::NONE, 8);
                } else {
                    let mut x = x;
                    if even {
                        let l = self.xmm();
                        self.vop_imm(Shape::ShiftI, V::PslldI, wide, l, x, R::NONE, 16);
                        x = l;
                    }
                    self.vop_imm(Shape::ShiftI, V::PsradI, wide, r, x, R::NONE, 16);
                }
                r
            });
            self.v3(if bits == 8 { V::Packuswb } else { V::Packssdw }, d, t[0], t[1]);
            return true;
        }
        if bits != 16 {
            return false;
        }
        let (t, u) = (self.xmm(), self.xmm());
        let n = self.s.seq.len();
        for (r, x, from) in [(t, a, 0), (u, b, 8)] {
            let one: Vec<u32> = m.iter().map(|&l| if l != ANY && l / 8 == from / 8 { l - from } else { ANY }).collect();
            if fits(&one, |k| k) {
                self.emit(MInst::copy(r, x));
            } else if !self.one_step(ty, r, x, x, false, &one) && !self.words(ty, r, x, &one) {
                self.s.seq.truncate(n);
                return false;
            }
        }
        let keep: Vec<u8> = m.iter().flat_map(|&l| if l != ANY && l < 8 { [0xff; 2] } else { [0; 2] }).collect();
        let c = self.pool(&keep);
        let (k, x, y) = (self.xmm(), self.xmm(), self.xmm());
        let l = self.load_xmm(vt(2, Ty::F64), c);
        self.emit(MInst::copy(k, l));
        self.v3(V::Pand, x, t, k);
        self.v3(V::Pandn, y, k, u);
        self.v3(V::Por, d, x, y);
        true
    }
    /// The control of a pshufb, in memory or (in a loop) in a register.
    fn shuffle_control(&mut self, b: &[u8]) -> Res<Src> {
        let a = self.pool(b);
        if self.home().is_none() {
            return Ok(Src::M(a));
        }
        let wide = vt(b.len() as u32 / 8, Ty::F64);
        Ok(Src::R(self.hoist((a.idx.0, NONE - 1), |this| Ok(this.load_xmm(wide, a)))?))
    }

    fn shuffle_256(&mut self, ty: Ty, d: R, a: R, b: R, two: bool, m: &[u32]) -> Res {
        let n = m.len() as u32;
        let h = n / 2;
        let bits = ty.scalar().bits();
        let float = ty.scalar().is_float();
        let avx2 = self.feat.has(Feat::AVX2);
        // Lanes in place, with a different choice in each half.
        if two && bits >= 32 && m.iter().enumerate().all(|(k, &l)| l == ANY || l % n == k as u32) {
            let sel: u32 = m.iter().enumerate().map(|(k, &l)| ((l != ANY && l >= n) as u32) << k).sum();
            let s32 = if bits == 32 { sel } else { (0..8).map(|k| (sel >> (k / 2) & 1) << k).sum() };
            self.vop_imm(Shape::V3I, if float || !avx2 { V::Blendps } else { V::Vpblendd }, ty, d, a, b, s32 as i32);
            return Ok(());
        }
        // Whole halves.
        let halves = |m: &[u32]| -> Option<u32> {
            let mut r = None;
            for (k, &l) in m.iter().enumerate() {
                if l != ANY {
                    if l % h != k as u32 || r.is_some_and(|x| x != l / h) {
                        return None;
                    }
                    r = Some(l / h);
                }
            }
            Some(r.unwrap_or(8))
        };
        if let (Some(l), Some(g)) = (halves(&m[..h as usize]), halves(&m[h as usize..])) {
            self.vop_imm(Shape::V3I, if float || !avx2 { V::Vperm2f128 } else { V::Vperm2i128 }, ty, d, a, b, (l | g << 4) as i32);
            return Ok(());
        }
        // The same thing in both halves, each one from itself.
        let local = |m: &[u32]| -> Option<Vec<u32>> {
            let mut r = vec![ANY; h as usize];
            for (k, &l) in m.iter().enumerate() {
                if l == ANY {
                    continue;
                }
                let (side, half, at) = (l / n, l % n / h, l % h);
                if half != k as u32 / h {
                    return None;
                }
                let w = side * h + at;
                let s = &mut r[k % h as usize];
                if *s != ANY && *s != w {
                    return None;
                }
                *s = w;
            }
            Some(r)
        };
        if let Some(l) = local(m)
            && (avx2 || float)
        {
            let n = self.s.seq.len();
            if self.one_step(ty, d, a, b, two, &l) {
                return Ok(());
            }
            self.s.seq.truncate(n);
        }
        if !two && bits == 64 && avx2 {
            self.vop_imm(Shape::V2I, if float { V::Vpermpd } else { V::Vpermq }, ty, d, R::NONE, a, imm4(m));
            return Ok(());
        }
        if !avx2 {
            return self.shuffle_avx1(ty, d, a, b, two, m);
        }
        if !two && bits == 32 {
            let mut c = Vec::new();
            for &l in m {
                c.extend_from_slice(&(if l == ANY { 0 } else { l }).to_le_bytes());
            }
            let p = self.pool(&c);
            let x = if self.home().is_none() { self.load_xmm(vt(8, Ty::I32), p) } else { self.hoist((p.idx.0, NONE - 1), |t| Ok(t.load_xmm(vt(8, Ty::I32), p)))? };
            self.vop(Shape::V3, if float { V::Vpermps } else { V::Vpermd }, ty, d, x, a);
            return Ok(());
        }
        if two && bits >= 32 {
            // Each side brought in place, then a blend.
            let side = |second: bool| -> Vec<u32> { m.iter().map(|&l| if l != ANY && (l >= n) == second { l % n } else { ANY }).collect() };
            let (t, u) = (self.new_reg(ty), self.new_reg(ty));
            self.shuffle_regs(ty, t, a, a, false, &side(false))?;
            self.shuffle_regs(ty, u, b, b, false, &side(true))?;
            let in_place: Vec<u32> = m.iter().enumerate().map(|(k, &l)| if l == ANY { ANY } else { k as u32 + if l >= n { n } else { 0 } }).collect();
            return self.shuffle_256(ty, d, t, u, true, &in_place);
        }
        // Bytes: from each register, its halves as they are and exchanged, one pshufb for each, all merged.
        let by = bits / 8;
        let bm: Vec<u32> = m.iter().flat_map(|&l| (0..by).map(move |k| if l == ANY { ANY } else { l * by + k })).collect();
        let mut parts = Vec::new();
        for (side, r) in [(0, a), (1, b)] {
            if side == 1 && !two {
                break;
            }
            for cross in [false, true] {
                let c: Vec<u8> = (bm.iter().enumerate())
                    .map(|(k, &l)| {
                        let mine = l != ANY && l / 32 == side && ((l % 32 / 16 != k as u32 / 16) == cross);
                        if mine { (l & 15) as u8 } else { 0x80 }
                    })
                    .collect();
                if c.iter().all(|&x| x == 0x80) {
                    continue;
                }
                let mut s = r;
                if cross {
                    s = self.new_reg(ty);
                    self.vop_imm(Shape::V2I, V::Vpermq, ty, s, R::NONE, r, 0x4e);
                }
                let k = self.shuffle_control(&c)?;
                let t = self.new_reg(ty);
                self.vop(Shape::V3, V::Pshufb, ty, t, s, k);
                parts.push(t);
            }
        }
        while parts.len() > 1 {
            let (p, q) = (parts.remove(0), parts.remove(0));
            let t = self.new_reg(ty);
            self.vop(Shape::V3, V::Por, ty, t, p, q);
            parts.push(t);
        }
        self.emit(MInst::copy(d, parts[0]));
        Ok(())
    }
    /// AVX without AVX2: half by half.
    fn shuffle_avx1(&mut self, ty: Ty, d: R, a: R, b: R, two: bool, m: &[u32]) -> Res {
        let n = m.len() as u32;
        let h = n / 2;
        let half = vt(h, ty.scalar());
        // The four halves as registers of their own.
        let mut regs = Vec::new();
        for r in if two { vec![a, b] } else { vec![a] } {
            let (l, g) = (self.new_reg(half), self.new_reg(half));
            self.emit(MInst::copy(l, r));
            self.vop_imm(Shape::StoreI, V::Vextractf128, ty, g, r, R::NONE, 1);
            regs.extend([l, g]);
        }
        let mut out = Vec::new();
        for part in m.chunks(h as usize) {
            let mut from: Vec<u32> = Vec::new();
            for &l in part {
                if l != ANY && !from.contains(&(l / h)) {
                    from.push(l / h);
                }
            }
            if from.len() > 2 {
                // First two sources, then the rest over them.
                let mut acc = self.new_reg(half);
                self.emit(MInst::new(O::UNDEF, Size::D).d(acc));
                for f in from {
                    let next = self.new_reg(half);
                    let mm: Vec<u32> = (part.iter().enumerate()).map(|(k, &l)| if l != ANY && l / h == f { l % h + h } else { k as u32 }).collect();
                    self.shuffle_regs(half, next, acc, regs[f as usize], true, &mm)?;
                    acc = next;
                }
                out.push(acc);
                continue;
            }
            let r = self.new_reg(half);
            let p = from.first().copied().unwrap_or(0);
            let q = from.get(1).copied().unwrap_or(p);
            let mm: Vec<u32> = part.iter().map(|&l| if l == ANY { ANY } else if l / h == p { l % h } else { l % h + h }).collect();
            self.shuffle_regs(half, r, regs[p as usize], regs[q as usize], p != q, &mm)?;
            out.push(r);
        }
        let t = self.new_reg(ty);
        self.emit(MInst::copy(t, out[0]));
        self.vop_imm(Shape::V3I, V::Vinsertf128, ty, d, t, out[1], 1);
        Ok(())
    }
}
