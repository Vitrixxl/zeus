//! Vectors: cutting, widening, shuffles, lane by lane fallbacks.
use crate::{Lg, Res, shape};
use shape::Lanes;
use zeus_ir::*;

/// Where a lane of a result comes from.
type From = Option<(Val, u32)>;
const NO: u32 = u32::MAX;

impl Lg<'_> {
    // ---- pieces ----

    /// Low (0) or high (1) half of a 256-bit vector.
    pub fn half(&mut self, v: Val, k: u32) -> Val {
        let t = self.ty(v);
        let n = t.lanes() / 2;
        let half = Ty::vec(n, t.scalar()).unwrap();
        let i = *self.f.inst(v);
        if i.op == Op::Shuffle && self.ty(i.va()) == half {
            return if k == 0 { i.va() } else { i.vb() };
        }
        // Asked again and again for the same vector: what this block already has is above.
        let here = self.f.block_of(self.at);
        if self.halved.0 != here {
            self.halved = (here, Vec::new());
        }
        if let Some(h) = self.halved.1.iter().rev().take(32).find(|h| h.0 == v && h.1 == k) {
            return h.2;
        }
        let p = self.poison(t);
        let h = self.shuffle(v, p, half, &(k * n..(k + 1) * n).collect::<Vec<_>>());
        self.halved.1.push((v, k, h));
        h
    }
    pub fn concat(&mut self, lo: Val, hi: Val) -> Val {
        let t = self.ty(lo);
        let n = t.lanes() * 2;
        if self.is_undef(lo) && self.is_undef(hi) {
            return self.poison(Ty::vec(n, t.scalar()).unwrap());
        }
        self.shuffle(lo, hi, Ty::vec(n, t.scalar()).unwrap(), &(0..n).collect::<Vec<_>>())
    }
    /// A narrow vector in the low lanes of a whole one.
    pub fn widen(&mut self, v: Val, t: Ty) -> Val {
        let n = self.ty(v).lanes();
        let p = self.poison(self.ty(v));
        self.shuffle(v, p, t, &(0..t.lanes()).map(|i| if i < n { i } else { NO }).collect::<Vec<_>>())
    }
    /// The low `n` lanes, less than 128 bits.
    pub fn narrow(&mut self, v: Val, n: u32) -> Val {
        let v = if self.ty(v).bits() == 256 { self.half(v, 0) } else { v };
        let t = Ty::vec(n, self.ty(v).scalar()).unwrap();
        let i = *self.f.inst(v);
        if i.op == Op::Shuffle && self.ty(i.va()) == t && (0..n).all(|k| self.f.extra[(i.c + k) as usize] == k) {
            return i.va();
        }
        let p = self.poison(self.ty(v));
        self.shuffle(v, p, t, &(0..n).collect::<Vec<_>>())
    }
    pub fn halves(&mut self, p: &[Val]) -> Vec<Val> {
        let mut out = Vec::with_capacity(p.len() * 2);
        for &v in p {
            if self.ty(v).bits() == 256 {
                out.push(self.half(v, 0));
                out.push(self.half(v, 1));
            } else {
                out.push(v);
            }
        }
        out
    }
    /// 128-bit pieces in the layout of `n` lanes of `elt`, which they already have.
    pub fn regroup(&mut self, p: Vec<Val>, elt: Ty, n: u32) -> Vec<Val> {
        let mut types = Vec::new();
        shape::layout(self.c, elt, n, &mut types);
        let mut rest = p.into_iter();
        types
            .iter()
            .map(|t| {
                let lo = rest.next().unwrap();
                if t.bits() == 128 {
                    return lo;
                }
                let hi = rest.next().unwrap_or_else(|| self.f.poison(self.f.ty(lo)));
                self.concat(lo, hi)
            })
            .collect()
    }
    fn const_all(&self, p: &[Val]) -> Option<Vec<u64>> {
        let mut out = Vec::new();
        for &v in p {
            if self.is_undef(v) {
                out.resize(out.len() + self.ty(v).lanes() as usize, 0);
            } else {
                out.extend(self.const_lanes(v)?);
            }
        }
        Some(out)
    }
    fn const_pack(&mut self, elt: Ty, n: u32, lanes: &[u64]) -> Vec<Val> {
        let mut types = Vec::new();
        shape::layout(self.c, elt, n, &mut types);
        let mut at = 0;
        types
            .iter()
            .map(|&t| {
                let k = t.lanes() as usize;
                let l: Vec<u64> = (at..at + k).map(|i| lanes.get(i).copied().unwrap_or(0)).collect();
                at += k;
                self.vconst(t, &l)
            })
            .collect()
    }

    /// Integer lanes in a wider type.
    pub fn extend(&mut self, p: &[Val], n: u32, to: Ty, signed: bool) -> Vec<Val> {
        let from = self.ty(p[0]).scalar();
        if from == to {
            return p.to_vec();
        }
        let w = from.bits();
        if let Some(l) = self.const_all(p) {
            let l: Vec<u64> = l.iter().map(|&x| if signed { sext(x, w) as u64 } else { x }).collect();
            return self.const_pack(to, n, &l);
        }
        if !self.c.sse41 {
            return self.extend_sse2(p, n, to, signed);
        }
        let p = self.halves(p);
        let per = 128 / w;
        let mut types = Vec::new();
        shape::layout(self.c, to, n, &mut types);
        let mut at = 0;
        let op = if signed { Op::SExt } else { Op::ZExt };
        types
            .into_iter()
            .map(|t| {
                let k = t.lanes();
                let x = p[(at / per) as usize];
                let off = at % per;
                at += k;
                let x = if k == per {
                    x
                } else {
                    let x = if off == 0 { x } else { self.shuffle1(x, &(0..per).map(|i| if i < k { off + i } else { NO }).collect::<Vec<_>>()) };
                    self.narrow(x, k)
                };
                self.emit(Inst::un(op, t, x))
            })
            .collect()
    }
    fn interleave(&mut self, a: Val, b: Val, high: bool) -> Val {
        let t = self.ty(a);
        let n = t.lanes();
        let from = if high { n / 2 } else { 0 };
        self.shuffle(a, b, t, &(0..n).map(|i| from + i / 2 + if i % 2 == 1 { n } else { 0 }).collect::<Vec<_>>())
    }
    /// With unpack instructions: each step doubles the width.
    fn extend_sse2(&mut self, p: &[Val], n: u32, to: Ty, signed: bool) -> Vec<Val> {
        let from = self.ty(p[0]).scalar().bits();
        if signed && to == Ty::I64 {
            let p = if from == 32 { p.to_vec() } else { self.extend_sse2(p, n, Ty::I32, true) };
            return self.double(&p, n, |l, x| l.shift(Op::AShr, x, 31));
        }
        let mut p = p.to_vec();
        let mut w = from;
        while w < to.bits() {
            // Signed: the value ends in the top bits, and comes down at the end.
            p = self.double(&p, n, |l, x| if signed { x } else { l.f.zero(l.f.ty(x)) });
            w *= 2;
        }
        if signed { p.into_iter().map(|x| self.shift(Op::AShr, x, w - from)).collect() } else { p }
    }
    fn double(&mut self, p: &[Val], n: u32, with: impl Fn(&mut Self, Val) -> Val) -> Vec<Val> {
        let w = self.ty(p[0]).scalar().bits();
        let t = Ty::vec(64 / w, Ty::int(2 * w)).unwrap();
        let mut out = Vec::new();
        for (k, &x) in p.iter().enumerate() {
            let y = with(self, x);
            for h in 0..2 {
                if (2 * k as u32 + h) * (64 / w) < n {
                    let r = self.interleave(x, y, h == 1);
                    out.push(self.bitcast(r, t));
                }
            }
        }
        out
    }

    /// The low half of each lane is all that matters: is the high half already zeros, or copies of the sign below?
    fn high_half(&self, v: Val) -> (bool, bool) {
        let i = self.f.inst(v);
        let w = self.ty(v).scalar().bits();
        match i.op {
            Op::And => {
                let m = self.const_lanes(i.vb()).or_else(|| self.const_lanes(i.va()));
                (m.is_some_and(|m| m.iter().all(|m| m >> (w / 2) == 0)), false)
            }
            Op::LShr => (self.const_splat(i.vb()).is_some_and(|n| n >= w as u64 / 2), false),
            Op::AShr => (false, self.const_splat(i.vb()).is_some_and(|n| n >= w as u64 / 2)),
            Op::ZExt => (true, false),
            Op::SExt => (false, true),
            Op::WConst | Op::Zero => {
                let l = self.const_lanes(v).unwrap_or_default();
                (l.iter().all(|x| x >> (w / 2) == 0), l.iter().all(|&x| sext(x, w) == sext(trunc(x, w / 2), w / 2)))
            }
            Op::Select => {
                let (a, b) = (self.high_half(i.vb()), self.high_half(i.vc()));
                (a.0 && b.0, a.1 && b.1)
            }
            Op::ICmp => (false, true),
            _ => (false, false),
        }
    }
    /// Integer lanes in a narrower type.
    pub fn truncate(&mut self, p: &[Val], n: u32, to: Ty) -> Vec<Val> {
        let w = self.ty(p[0]).scalar().bits();
        if w == to.bits() {
            return p.to_vec();
        }
        if let Some(l) = self.const_all(p) {
            return self.const_pack(to, n, &l);
        }
        let ratio = w / to.bits();
        if self.c.ssse3 && ratio > 2 && p.len() == 1 && self.ty(p[0]).bits() == 128 {
            let t = Ty::vec(128 / to.bits(), to).unwrap();
            let x = self.bitcast(p[0], t);
            return vec![self.shuffle1(x, &(0..t.lanes()).map(|i| if i < n { i * ratio } else { NO }).collect::<Vec<_>>())];
        }
        let p = self.narrow_with(p, n, &mut |l, a, b| l.pack(a, b));
        self.truncate(&p, n, to)
    }
    /// Lanes half as wide, made by `pack` from two pieces at a time.
    pub fn narrow_with(&mut self, p: &[Val], n: u32, pack: &mut dyn FnMut(&mut Self, Val, Val) -> Val) -> Vec<Val> {
        let w = self.ty(p[0]).scalar().bits();
        if self.c.avx2 && p.len() > 1 && self.ty(p[p.len() - 1]).bits() == 256 && p.len() % 2 == 0 {
            return p.chunks(2).map(|c| pack(self, c[0], c[1])).collect();
        }
        let p = self.halves(p);
        let mut packed: Vec<Val> = p.chunks(2).map(|c| pack(self, c[0], *c.last().unwrap())).collect();
        // Halves beyond the last lane may have come along.
        packed.truncate((n * w / 2).div_ceil(128) as usize);
        self.regroup(packed, Ty::int(w / 2), n)
    }
    /// The low halves of the lanes of `a`, then of `b`.
    fn pack(&mut self, a: Val, b: Val) -> Val {
        use Intrinsic::*;
        let t = self.ty(a);
        let w = t.scalar().bits();
        let half = Ty::vec(t.lanes() * 2, Ty::int(w / 2)).unwrap();
        if w == 64 {
            let (x, y) = (self.bitcast(a, half), self.bitcast(b, half));
            let n = half.lanes();
            return self.shuffle(x, y, half, &(0..n).map(|i| 2 * i).collect::<Vec<_>>());
        }
        let top = 1i64 << (w / 2);
        let (ra, rb) = (self.lane_range(a, 5), self.lane_range(b, 5));
        let zeros = |l: &Self, v: Val, r: (i64, i64)| r.0 >= 0 && r.1 < top || l.high_half(v).0;
        let signs = |l: &Self, v: Val, r: (i64, i64)| r.0 >= -top / 2 && r.1 < top / 2 || l.high_half(v).1;
        let ((za, sa), (zb, sb)) = ((zeros(self, a, ra), signs(self, a, ra)), (zeros(self, b, rb), signs(self, b, rb)));
        let unsigned = w == 16 || self.c.sse41;
        let (i, x, y) = if sa && sb {
            (if w == 16 { [X86Packsswb128, X86Packsswb256] } else { [X86Packssdw128, X86Packssdw256] }, a, b)
        } else if unsigned {
            let m = (1 << (w / 2)) - 1;
            let x = if za { a } else { self.and_imm(a, m) };
            let y = if a == b { x } else if zb { b } else { self.and_imm(b, m) };
            (if w == 16 { [X86Packuswb128, X86Packuswb256] } else { [X86Packusdw128, X86Packusdw256] }, x, y)
        } else {
            let x = if sa { a } else { self.sign_from_16(a) };
            (([X86Packssdw128, X86Packssdw256]), x, if a == b { x } else if sb { b } else { self.sign_from_16(b) })
        };
        self.pack_with(i, x, y)
    }
    /// By an instruction that packs: the lanes of `a`, then of `b`.
    pub fn pack_with(&mut self, i: [Intrinsic; 2], a: Val, b: Val) -> Val {
        let t = self.ty(a);
        let half = Ty::vec(t.lanes() * 2, Ty::int(t.scalar().bits() / 2)).unwrap();
        let wide = t.bits() == 256;
        let r = self.intrin(i[wide as usize], half, &[a, b]);
        if !wide {
            return r;
        }
        // Packed inside each half: put the quarters in order.
        let q = self.bitcast(r, Ty::vec(4, Ty::I64).unwrap());
        let q = self.shuffle1(q, &[0, 2, 1, 3]);
        self.bitcast(q, half)
    }

    // ---- lanes ----

    /// The pieces of lane `i`, as those of a scalar.
    pub fn lane(&mut self, v: Val, i: u32) -> Res<Vec<Val>> {
        let ty = self.ty(v);
        let p = self.canon(v)?;
        Ok(match shape::lanes(ty) {
            Lanes::Split => {
                let k = p.len() / ty.lanes() as usize;
                p[i as usize * k..][..k].to_vec()
            }
            class => {
                let mut i = i;
                let mut x = Val::NONE;
                for &v in &p {
                    let n = self.ty(v).lanes();
                    if i < n {
                        x = self.extract(v, i);
                        break;
                    }
                    i -= n;
                }
                if class == Lanes::Mask {
                    x = self.cast(Op::Trunc, x, Ty::I1);
                }
                vec![x]
            }
        })
    }
    pub fn from_lanes(&mut self, ty: Ty, lanes: Vec<Vec<Val>>) -> Vec<Val> {
        match shape::lanes(ty) {
            Lanes::Split => lanes.concat(),
            Lanes::Packed(_) => self.build(ty.scalar(), &lanes.concat()),
            Lanes::Mask => {
                let e = shape::mask_lane(ty.lanes());
                let l: Vec<Val> = lanes.into_iter().map(|l| self.cast(Op::SExt, l[0], e)).collect();
                self.build(e, &l)
            }
        }
    }
    /// `x` in every lane.
    pub fn broadcast(&mut self, x: Val, t: Ty) -> Val {
        let i = self.f.inst(x);
        if matches!(i.op, Op::IConst | Op::FConst) {
            return self.splat(t, i.imm());
        }
        if self.is_undef(x) {
            return self.poison(t);
        }
        if t.scalar() == Ty::I8 && !self.c.ssse3 {
            // Twice the byte, then words.
            let w = self.cast(Op::ZExt, x, Ty::I16);
            let h = self.shift(Op::Shl, w, 8);
            let w = self.bin(Op::Or, w, h);
            let v = self.broadcast(w, Ty::vec(t.lanes() / 2, Ty::I16).unwrap());
            return self.bitcast(v, t);
        }
        let p = self.poison(t);
        let v = self.insert(p, x, 0);
        self.shuffle1(v, &vec![0; t.lanes() as usize])
    }
    /// A vector out of scalars (one piece each).
    pub fn build(&mut self, elt: Ty, lanes: &[Val]) -> Vec<Val> {
        let ty = Ty::vec(lanes.len() as u32, elt).unwrap();
        let store = match shape::lanes(ty) {
            Lanes::Split => return lanes.to_vec(),
            Lanes::Packed(t) => t,
            Lanes::Mask => {
                let e = shape::mask_lane(ty.lanes());
                let l: Vec<Val> = lanes.iter().map(|&l| self.cast(Op::SExt, l, e)).collect();
                return self.build(e, &l);
            }
        };
        let mut types = Vec::new();
        shape::layout(self.c, store, ty.lanes(), &mut types);
        let mut at = 0;
        types
            .into_iter()
            .map(|t| {
                let k = t.lanes() as usize;
                let mine = &lanes[at..lanes.len().min(at + k)];
                at += k;
                self.build_piece(t, mine)
            })
            .collect()
    }
    fn build_piece(&mut self, t: Ty, lanes: &[Val]) -> Val {
        let known: Vec<Val> = lanes.iter().copied().filter(|&l| !self.is_undef(l)).collect();
        if known.is_empty() {
            return self.poison(t);
        }
        if known.len() > 1 && known.iter().all(|&l| l == known[0]) {
            return self.broadcast(known[0], t);
        }
        let imm = |l: &Self, v: Val| matches!(l.f.op(v), Op::IConst | Op::FConst).then(|| l.f.inst(v).imm());
        let constant = known.iter().all(|&v| imm(self, v).is_some());
        if t.bits() == 256 && !constant {
            let half = Ty::vec(t.lanes() / 2, t.scalar()).unwrap();
            let k = half.lanes() as usize;
            let lo = self.build_piece(half, &lanes[..k.min(lanes.len())]);
            let hi = self.build_piece(half, lanes.get(k..).unwrap_or(&[]));
            return self.concat(lo, hi);
        }
        // Constants together, then the others one by one.
        let mut v = if known.iter().any(|&v| imm(self, v).is_some()) {
            let l: Vec<u64> = (0..t.lanes() as usize).map(|i| lanes.get(i).and_then(|&v| imm(self, v)).unwrap_or(0)).collect();
            self.vconst(t, &l)
        } else {
            self.poison(t)
        };
        for (i, &x) in lanes.iter().enumerate() {
            if imm(self, x).is_none() {
                v = self.insert(v, x, i as u32);
            }
        }
        v
    }

    // ---- shuffles ----

    /// A vector of type `t` whose lanes come from anywhere in vectors with the same lanes, 128 or 256 bits wide.
    pub fn gather(&mut self, t: Ty, lanes: &[From]) -> Val {
        if lanes.iter().all(|l| l.is_none()) {
            return self.poison(t);
        }
        if t.bits() == 256 {
            if lanes.iter().flatten().all(|l| self.ty(l.0) == t) {
                return self.combine(t, lanes.to_vec());
            }
            let half = Ty::vec(t.lanes() / 2, t.scalar()).unwrap();
            let (lo, hi) = lanes.split_at(half.lanes() as usize);
            let (lo, hi) = (self.gather(half, lo), self.gather(half, hi));
            return self.concat(lo, hi);
        }
        let n = t.lanes();
        let lanes = lanes
            .iter()
            .map(|l| l.map(|(v, i)| if self.ty(v) == t { (v, i) } else { (self.half(v, i / n), i % n) }))
            .collect();
        self.combine(t, lanes)
    }
    /// All sources have the type of the result: two at a time.
    fn combine(&mut self, t: Ty, mut lanes: Vec<From>) -> Val {
        loop {
            let mut srcs: Vec<Val> = Vec::new();
            for l in lanes.iter_mut() {
                if let Some((v, _)) = l {
                    if self.is_undef(*v) {
                        *l = None;
                    } else if !srcs.contains(v) {
                        srcs.push(*v);
                    }
                }
            }
            let Some(&a) = srcs.first() else { return self.poison(t) };
            let b = srcs.get(1).copied().unwrap_or_else(|| self.f.poison(t));
            let n = t.lanes();
            let mask: Vec<u32> = lanes
                .iter()
                .map(|l| match *l {
                    Some((v, i)) if v == a => i,
                    Some((v, i)) if v == b => n + i,
                    _ => NO,
                })
                .collect();
            let r = self.shuffle(a, b, t, &mask);
            if srcs.len() <= 2 {
                return r;
            }
            for (i, l) in lanes.iter_mut().enumerate() {
                if l.is_some_and(|l| l.0 == a || l.0 == b) {
                    *l = Some((r, i as u32));
                }
            }
        }
    }
    /// Lane `i` of the pieces.
    fn find(&self, p: &[Val], mut i: u32) -> From {
        for &v in p {
            let n = self.ty(v).lanes();
            if i < n {
                return Some((v, i));
            }
            i -= n;
        }
        None
    }
    fn shuffle_inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.ty(i.va());
        let n = from.lanes();
        let mask = self.f.extra[i.c as usize..][..i.ty.lanes() as usize].to_vec();
        if n == 1 || i.ty.lanes() == 1 || shape::lanes(i.ty) == Lanes::Split {
            let poison: Vec<Val> = self.piece_types(i.ty.scalar()).into_iter().map(|t| self.f.poison(t)).collect();
            let mut lanes = Vec::new();
            for &m in &mask {
                lanes.push(match m {
                    NO => poison.clone(),
                    m if m < n => self.lane(i.va(), m)?,
                    m => self.lane(i.vb(), m - n)?,
                });
            }
            let p = self.from_lanes(i.ty, lanes);
            self.done(v, &p);
            return Ok(());
        }
        let (a, b, types) = if self.is_mask_ty(i.ty) {
            // Both with the lanes of the result.
            let e = shape::mask_lane(i.ty.lanes());
            (self.mask_lanes(i.va(), e)?, self.mask_lanes(i.vb(), e)?, self.piece_types(i.ty))
        } else {
            (self.get(i.va()), self.get(i.vb()), self.piece_types(i.ty))
        };
        let mut at = 0;
        let mut out = Vec::new();
        for t in types {
            let lanes: Vec<From> = (at..at + t.lanes())
                .map(|k| match mask.get(k as usize) {
                    None | Some(&NO) => None,
                    Some(&m) if m < n => self.find(&a, m),
                    Some(&m) => self.find(&b, m - n),
                })
                .collect();
            at += t.lanes();
            out.push(self.gather(t, &lanes));
        }
        self.done(v, &out);
        Ok(())
    }

    // ---- bits ----

    /// Pieces of a vector to 64-bit limbs, or one smaller integer.
    pub fn lanes_to_bits(&mut self, ty: Ty, p: &[Val]) -> Res<Vec<Val>> {
        let (n, e) = (ty.lanes(), ty.scalar());
        let total = ty.bits();
        match shape::lanes(ty) {
            Lanes::Mask => {
                // Through any value that has these pieces.
                let stand_in = self.f.detached(Inst { ty, ..Inst::NOP });
                self.parts.resize(self.f.insts.len(), crate::UNSET);
                self.fwd.resize(self.f.insts.len(), Val::NONE);
                self.set_keep(stand_in, p);
                let bits = self.movmsk(stand_in)?;
                if total > 64 {
                    return Ok(bits);
                }
                let t = self.std(total);
                Ok(vec![if self.ty(bits[0]).bits() > t.bits() { self.cast(Op::Trunc, bits[0], t) } else { self.cast(Op::ZExt, bits[0], t) }])
            }
            Lanes::Packed(t) if t.bits() == e.bits() => {
                let p = self.halves(p);
                if total < 64 {
                    let t = self.std(total);
                    if t.bits() == total {
                        let v = self.bitcast(p[0], Ty::vec(128 / total, t).unwrap());
                        return Ok(vec![self.extract(v, 0)]);
                    }
                }
                let wide = Ty::vec(2, Ty::I64).unwrap();
                Ok((0..total.div_ceil(64))
                    .map(|k| {
                        let v = self.bitcast(p[k as usize / 2], wide);
                        let x = self.extract(v, k % 2);
                        if total < 64 { self.cast(Op::Trunc, x, self.std(total)) } else { x }
                    })
                    .collect())
            }
            _ => {
                // Lane by lane, packed without holes.
                let (b, out) = (e.bits(), Ty::int(total));
                let mut acc: Vec<Val> = self.piece_types(out).into_iter().map(|t| self.f.iconst(t, 0)).collect();
                let k = p.len() / n as usize;
                for i in 0..n {
                    let x = match shape::lanes(ty) {
                        Lanes::Split => p[i as usize * k..][..k].to_vec(),
                        _ => {
                            let (v, l) = self.find(p, i).unwrap();
                            vec![self.extract(v, l)]
                        }
                    };
                    let x = self.scalar_bits(e, &x)?;
                    let x = self.int_cast(&x, b, out, Some(false));
                    let by = self.int(self.ty(x[0]), (i * b) as u64);
                    let x = if x.len() == 1 { vec![self.bin(Op::Shl, x[0], by)] } else { self.wide_bin(Op::Shl, total, &x, &[by])? };
                    acc = acc.iter().zip(&x).map(|(&a, &x)| self.bin(Op::Or, a, x)).collect();
                }
                Ok(acc)
            }
        }
    }
    fn scalar_bits(&mut self, ty: Ty, x: &[Val]) -> Res<Vec<Val>> {
        if ty.is_int() || matches!(ty.kind(), Kind::F16 | Kind::BF16) {
            return Ok(x.to_vec());
        }
        if shape::legal(self.c, ty) {
            return self.to_bits(x[0]);
        }
        Err(format!("bitcast of a vector of {ty:?}"))
    }
    pub fn bits_to_lanes(&mut self, ty: Ty, x: &[Val]) -> Res<Vec<Val>> {
        let (n, e) = (ty.lanes(), ty.scalar());
        match shape::lanes(ty) {
            Lanes::Mask => Ok(self.bits_to_mask(n, x)),
            Lanes::Packed(t) if t.bits() == e.bits() => {
                let first = self.ty(x[0]);
                let whole = Ty::vec(128 / first.bits(), first).unwrap();
                let each = whole.lanes() as usize;
                let v: Vec<Val> = x.chunks(each).map(|c| self.build_piece(whole, c)).collect();
                let as_t = Ty::vec(128 / t.bits(), t).unwrap();
                let v = v.into_iter().map(|v| self.bitcast(v, as_t)).collect();
                Ok(self.regroup(v, t, n))
            }
            _ => {
                let b = e.bits();
                let total = ty.bits();
                let mut lanes = Vec::new();
                for i in 0..n {
                    let by = self.int(self.ty(x[0]), (i * b) as u64);
                    let y = if x.len() == 1 { vec![self.bin(Op::LShr, x[0], by)] } else { self.wide_bin(Op::LShr, total, x, &[by])? };
                    let y = self.int_cast(&y, total, Ty::int(b), None);
                    lanes.push(if e.is_int() { y } else { self.from_bits(e, &y)? });
                }
                Ok(self.from_lanes(ty, lanes))
            }
        }
    }
    fn bitcast_inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.ty(i.va());
        let same = |t: Ty| matches!(shape::lanes(t), Lanes::Packed(s) if s.bits() == t.scalar().bits());
        let p = if from.is_vec() && i.ty.is_vec() && same(from) && same(i.ty) {
            let (Lanes::Packed(e), x) = (shape::lanes(i.ty), self.get(i.va())) else { unreachable!() };
            let to = self.piece_types(i.ty);
            if x.len() == to.len() && x.iter().zip(&to).all(|(&x, t)| self.ty(x).bits() == t.bits()) {
                x.iter().zip(&to).map(|(&x, &t)| self.bitcast(x, t)).collect()
            } else {
                let half = Ty::vec(128 / e.bits(), e).unwrap();
                let x = self.halves(&x).into_iter().map(|x| self.bitcast(x, half)).collect();
                self.regroup(x, e, i.ty.lanes())
            }
        } else {
            let x = self.to_bits(i.va())?;
            self.from_bits(i.ty, &x)?
        };
        self.done(v, &p);
        Ok(())
    }

    // ---- instructions ----

    /// Lanes of a multiple of 8 bits, in pieces, cleaned above their width as an operation wants them.
    pub fn normal_lanes(&mut self, v: Val, signed: Option<bool>) -> Vec<Val> {
        let p = self.get(v);
        let e = self.ty(v).scalar();
        let w = self.ty(p[0]).scalar().bits();
        let Some(signed) = signed.filter(|_| e.is_int() && e.bits() != w) else { return p };
        p.into_iter()
            .map(|x| {
                if signed {
                    let x = self.vshift(Op::Shl, x, w - e.bits());
                    self.vshift(Op::AShr, x, w - e.bits())
                } else {
                    self.and_imm(x, u64::MAX >> (64 - e.bits()))
                }
            })
            .collect()
    }
    pub fn vshift(&mut self, op: Op, x: Val, n: u32) -> Val {
        let n = self.splat(self.ty(x), n as u64);
        self.vbin(op, x, n, Fl::NONE)
    }

    /// Each lane on its own.
    pub fn each_lane(&mut self, v: Val, args: &[Val], mut op: impl FnMut(&mut Self, &[Vec<Val>]) -> Res<Vec<Val>>) -> Res {
        let ty = self.f.ty(v);
        let mut lanes = Vec::new();
        for i in 0..ty.lanes() {
            let mut a = Vec::new();
            for &x in args {
                a.push(if self.ty(x).is_vec() { self.lane(x, i)? } else { self.get(x) });
            }
            lanes.push(op(self, &a)?);
        }
        let p = self.from_lanes(ty, lanes);
        self.done(v, &p);
        Ok(())
    }

    pub fn vector(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let split = |t: Ty| t.is_vec() && shape::lanes(t) == Lanes::Split;
        use Op::*;
        match i.op {
            _ if i.op.is_int_bin() => {
                if self.is_mask_ty(i.ty) {
                    return self.mask_logic(v);
                }
                let bits = i.ty.scalar().bits();
                if split(i.ty) {
                    return self.each_lane(v, &[i.va(), i.vb()], |l, a| l.int_bin(v, i.op, bits, &a[0], &a[1]));
                }
                let (na, nb) = match i.op {
                    UDiv | URem | LShr => (Some(false), Some(false)),
                    SDiv | SRem => (Some(true), Some(true)),
                    AShr => (Some(true), Some(false)),
                    Shl => (None, Some(false)),
                    _ => (None, None),
                };
                let (a, b) = (self.normal_lanes(i.va(), na), self.normal_lanes(i.vb(), nb));
                let n = i.ty.lanes();
                let mut left = n;
                let p: Vec<Val> = a
                    .iter()
                    .zip(&b)
                    .map(|(&a, &b)| {
                        let k = self.ty(a).lanes();
                        let used = left.min(k);
                        left -= used;
                        if i.op.is_div() { self.vdiv(i.op, a, b, used) } else { self.vbin(i.op, a, b, i.flags) }
                    })
                    .collect();
                self.done(v, &p);
            }
            _ if i.op.is_float_bin() => {
                let e = i.ty.scalar();
                if split(i.ty) || i.op == FRem {
                    return self.each_lane(v, &[i.va(), i.vb()], |l, a| l.fop(i.op, e, &a[0], &a[1], i.flags));
                }
                let (a, b) = (self.floats(i.va())?, self.floats(i.vb())?);
                let p: Vec<Val> = a.iter().zip(&b).map(|(&a, &b)| self.fbin(i.op, a, b, i.flags)).collect();
                self.set_floats(v, p)?;
            }
            FNeg => {
                let e = i.ty.scalar();
                if split(i.ty) {
                    return self.each_lane(v, &[i.va()], |l, a| l.fneg(e, &a[0]));
                }
                let half = e.bits() == 16;
                let p: Vec<Val> = self
                    .get(i.va())
                    .into_iter()
                    .map(|x| if half { self.xor_imm(x, 0x8000) } else { self.emit(Inst::un(FNeg, self.f.ty(x), x).with(i.flags)) })
                    .collect();
                self.done(v, &p);
            }
            ICmp => {
                let t = self.ty(i.va());
                let p = i.ipred();
                if split(t) {
                    let bits = t.scalar().bits();
                    return self.each_lane(v, &[i.va(), i.vb()], |l, a| {
                        let (x, y) = if bits > 64 { (l.normalize(&a[0], bits, p.is_signed()), l.normalize(&a[1], bits, p.is_signed())) } else { (a[0].clone(), a[1].clone()) };
                        Ok(vec![if x.len() == 1 { l.icmp(p, x[0], y[0]) } else { l.wide_icmp(p, &x, &y) }])
                    });
                }
                let (a, b) = if self.is_mask_ty(t) {
                    (self.canon(i.va())?, self.canon(i.vb())?)
                } else {
                    let s = Some(p.is_signed());
                    (self.normal_lanes(i.va(), s), self.normal_lanes(i.vb(), s))
                };
                let r: Vec<Val> = a.iter().zip(&b).map(|(&a, &b)| self.vicmp(p, a, b)).collect();
                self.set(v, &r);
            }
            FCmp => {
                let e = self.ty(i.va()).scalar();
                if split(self.ty(i.va())) {
                    return self.each_lane(v, &[i.va(), i.vb()], |l, a| Ok(vec![l.fcmp_scalar(i.fpred(), e, &a[0], &a[1])?]));
                }
                let (a, b) = (self.floats(i.va())?, self.floats(i.vb())?);
                let r: Vec<Val> = a.iter().zip(&b).map(|(&a, &b)| self.fcmp(i.fpred(), a, b)).collect();
                self.set(v, &r);
            }
            Select => {
                if self.is_mask_ty(i.ty) {
                    let e = Ty::int(self.mask_width(i.va()));
                    let (c, a, b) = (self.mask_lanes(i.va(), e)?, self.mask_lanes(i.vb(), e)?, self.mask_lanes(i.vc(), e)?);
                    let mut p = Vec::new();
                    for ((&c, &a), &b) in c.iter().zip(&a).zip(&b) {
                        let x = self.bin(And, c, a);
                        let n = self.not(c);
                        let y = self.bin(And, n, b);
                        p.push(self.bin(Or, x, y));
                    }
                    self.set(v, &p);
                } else if split(i.ty) {
                    return self.each_lane(v, &[i.va(), i.vb(), i.vc()], |l, a| {
                        Ok(a[1].iter().zip(&a[2]).map(|(&x, &y)| l.select(a[0][0], x, y)).collect())
                    });
                } else {
                    let (a, b) = (self.get(i.vb()), self.get(i.vc()));
                    let types: Vec<Ty> = a.iter().map(|&a| self.ty(a)).collect();
                    let m = self.mask_for(i.va(), &types)?;
                    let p: Vec<Val> = m.iter().zip(a.iter().zip(&b)).map(|(&m, (&a, &b))| self.select(m, a, b)).collect();
                    self.done(v, &p);
                }
            }
            Trunc | ZExt | SExt => self.vector_int_cast(v)?,
            BitCast => self.bitcast_inst(v)?,
            PtrToInt | IntToPtr => {
                let x = self.get(i.va());
                let from = self.ty(i.va()).scalar();
                if split(i.ty) {
                    return self.each_lane(v, &[i.va()], |l, a| Ok(vec![l.bitcast(a[0][0], if i.op == PtrToInt { Ty::I64 } else { Ty::PTR })]));
                }
                if i.op == PtrToInt && i.ty.scalar() == Ty::I64 || i.op == IntToPtr && from == Ty::I64 {
                    let p: Vec<Val> = x.iter().map(|&x| self.bitcast(x, self.f.ty(x).with_scalar(i.ty.scalar()))).collect();
                    self.done(v, &p);
                    return Ok(());
                }
                let e = i.ty.scalar();
                return self.each_lane(v, &[i.va()], |l, a| {
                    if i.op == PtrToInt {
                        let x = l.bitcast(a[0][0], Ty::I64);
                        return Ok(l.int_cast(&[x], 64, e, None));
                    }
                    let x = l.int_cast(&a[0], from.bits(), Ty::I64, Some(false));
                    Ok(vec![l.bitcast(x[0], Ty::PTR)])
                });
            }
            FpToUi | FpToSi | UiToFp | SiToFp | FpTrunc | FpExt => self.vector_convert(v)?,
            ExtractElt => self.extract_inst(v)?,
            InsertElt => self.insert_inst(v)?,
            Shuffle => self.shuffle_inst(v)?,
            _ => return self.unsupported(v, "vector operation"),
        }
        Ok(())
    }
    fn vector_int_cast(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let from = self.ty(i.va());
        let (n, a, b) = (i.ty.lanes(), from.scalar(), i.ty.scalar());
        let split = |t| shape::lanes(t) == Lanes::Split;
        if split(from) || split(i.ty) {
            let s = Some(i.op == Op::SExt).filter(|_| i.op != Op::Trunc);
            return self.each_lane(v, &[i.va()], |l, x| Ok(l.int_cast(&x[0], a.bits(), b, s)));
        }
        if i.op == Op::Trunc && b == Ty::I1 {
            // Bit 0 to the sign.
            let p = self.get(i.va());
            let w = self.ty(p[0]).scalar().bits();
            let p: Vec<Val> = p
                .into_iter()
                .map(|x| {
                    let one = self.and_imm(x, 1);
                    if w == 64 && !self.c.sse41 {
                        return self.neg(one);
                    }
                    let one1 = self.splat(self.f.ty(x), 1);
                    let m = self.icmp(IPred::Eq, one, one1);
                    self.emit(Inst::un(Op::SExt, self.f.ty(x), m))
                })
                .collect();
            self.set(v, &p);
            return Ok(());
        }
        let Lanes::Packed(to) = shape::lanes(i.ty) else { unreachable!() };
        let p = if a == Ty::I1 {
            let p = self.mask_lanes(i.va(), to)?;
            if i.op == Op::ZExt { p.into_iter().map(|x| self.vshift(Op::LShr, x, to.bits() - 1)).collect() } else { p }
        } else if let Some(&(_, x, lo, hi)) = self.clamps.iter().find(|c| c.0 == v) {
            let p = self.get(x);
            self.clamp_to(&p, n, to, lo, hi)
        } else if i.op == Op::Trunc {
            let p = self.get(i.va());
            self.truncate(&p, n, to)
        } else {
            let p = self.normal_lanes(i.va(), Some(i.op == Op::SExt));
            self.extend(&p, n, to, i.op == Op::SExt)
        };
        self.done(v, &p);
        Ok(())
    }
    /// The vector in memory, for an index that is not known.
    fn spill(&mut self, ty: Ty, p: &[Val]) -> Res<(Val, Vec<(Ty, u32)>)> {
        let mut at = 0;
        let list: Vec<(Ty, u32)> = p
            .iter()
            .map(|&x| {
                let t = self.f.ty(x);
                let here = at;
                at += t.store_bytes().next_multiple_of(if ty.scalar() == Ty::F80 { 16 } else { 1 });
                (t, here)
            })
            .collect();
        // Not more than the stack has: realigning it costs more than an unaligned store.
        let s = self.stack(at, 4);
        for (&x, &(_, off)) in p.iter().zip(&list) {
            let q = self.offset(s, off as i64);
            self.emit(Inst::store(x, q, Mem::plain(if off == 0 { 4 } else { off.trailing_zeros().min(4) as u8 })));
        }
        Ok((s, list))
    }
    fn index(&mut self, v: Val, n: u32) -> Val {
        let ty = self.ty(v);
        let x = self.get(v);
        let x = self.int_cast(&x, ty.bits(), Ty::I64, Some(false))[0];
        // Out of range gives anything, but must not touch other memory.
        if n.is_power_of_two() {
            return self.and_imm(x, n as u64 - 1);
        }
        let max = self.int(Ty::I64, n as u64 - 1);
        self.intrin(Intrinsic::UMin, Ty::I64, &[x, max])
    }
    fn extract_inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = self.ty(i.va());
        let n = ty.lanes();
        if let Some(k) = self.f.as_iconst(self.res(i.vb())) {
            let p = if k < n as u64 { self.lane(i.va(), k as u32)? } else { self.piece_types(i.ty).into_iter().map(|t| self.f.poison(t)).collect() };
            self.done(v, &p);
            return Ok(());
        }
        let p = self.canon(i.va())?;
        let idx = self.index(i.vb(), n);
        let (s, list) = self.spill(ty, &p)?;
        let mut out = Vec::new();
        match shape::lanes(ty) {
            Lanes::Split => {
                let each = list.len() / n as usize;
                let stride = if each < list.len() { list[each].1 } else { 0 };
                for &(t, off) in &list[..each] {
                    let q = self.scaled(s, idx, stride, off);
                    out.push(self.emit(Inst::load(t, q, Mem::plain(0))));
                }
            }
            class => {
                let e = self.ty(p[0]).scalar();
                let q = self.scaled(s, idx, e.bits() / 8, 0);
                let x = self.emit(Inst::load(e, q, Mem::plain((e.bits() / 8).trailing_zeros() as u8)));
                out.push(if class == Lanes::Mask { self.cast(Op::Trunc, x, Ty::I1) } else { x });
            }
        }
        self.done(v, &out);
        Ok(())
    }
    fn scaled(&mut self, base: Val, idx: Val, by: u32, off: u32) -> Val {
        self.emit(Inst::gep(base, idx, by as u16, off as i32))
    }
    fn insert_inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let n = i.ty.lanes();
        let mut p = self.canon(i.va())?;
        let class = shape::lanes(i.ty);
        let mut x = self.get(i.vb());
        let idx = self.res(i.vc());
        if class == Lanes::Split {
            let each = p.len() / n as usize;
            if let Some(k) = self.f.as_iconst(idx) {
                if k < n as u64 {
                    p.splice(k as usize * each..(k as usize + 1) * each, x);
                }
            } else {
                let idx = self.index(idx, n);
                for k in 0..n {
                    let here = self.int(Ty::I64, k as u64);
                    let c = self.icmp(IPred::Eq, idx, here);
                    for j in 0..each {
                        let at = k as usize * each + j;
                        p[at] = self.select(c, x[j], p[at]);
                    }
                }
            }
            self.done(v, &p);
            return Ok(());
        }
        let e = self.ty(p[0]).scalar();
        if class == Lanes::Mask {
            x[0] = self.cast(Op::SExt, x[0], e);
        }
        if let Some(k) = self.f.as_iconst(idx) {
            let mut k = k;
            for q in &mut p {
                let l = self.f.ty(*q).lanes() as u64;
                if k < l {
                    *q = self.insert(*q, x[0], k as u32);
                    break;
                }
                k -= l;
            }
            self.done(v, &p);
            return Ok(());
        }
        // Compare the index with the number of each lane: no trip through memory.
        let int = Ty::int(e.bits());
        let ity = self.ty(idx);
        let idx = self.get(idx);
        let idx = self.int_cast(&idx, ity.bits(), int, Some(false))[0];
        let mut at = 0;
        for q in &mut p {
            let t = self.f.ty(*q);
            let ti = t.with_scalar(int);
            if !shape::legal(self.c, ti) {
                // AVX without AVX2.
                let mut h = [self.half(*q, 0), self.half(*q, 1)];
                for h in &mut h {
                    *h = self.insert_at(*h, x[0], idx, &mut at);
                }
                *q = self.concat(h[0], h[1]);
                continue;
            }
            *q = self.insert_at(*q, x[0], idx, &mut at);
        }
        self.done(v, &p);
        Ok(())
    }
    fn insert_at(&mut self, q: Val, x: Val, idx: Val, at: &mut u64) -> Val {
        let t = self.ty(q);
        let ti = t.with_scalar(self.ty(idx));
        let numbers: Vec<u64> = (*at..*at + t.lanes() as u64).collect();
        *at += t.lanes() as u64;
        let numbers = self.vconst(ti, &numbers);
        let all = self.broadcast(idx, ti);
        let m = self.vicmp(IPred::Eq, all, numbers);
        let new = self.broadcast(x, t);
        self.emit(Inst::select(t, m, new, q))
    }
}
