//! How a type the machine lacks is cut into types it has.
use zeus_ir::*;

/// What matters of the target.
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
pub struct Caps {
    pub feat: Feat,
    pub ssse3: bool,
    pub sse41: bool,
    pub sse42: bool,
    pub avx: bool,
    pub avx2: bool,
    pub fma: bool,
    pub f16c: bool,
}

impl Caps {
    pub fn new(feat: Feat) -> Caps {
        let avx2 = feat.has(Feat::AVX2);
        let avx = avx2 || feat.has(Feat::AVX);
        let sse42 = avx || feat.has(Feat::SSE42);
        let sse41 = sse42 || feat.has(Feat::SSE41);
        let ssse3 = sse41 || feat.has(Feat::SSSE3);
        Caps { feat, ssse3, sse41, sse42, avx, avx2, fma: feat.has(Feat::FMA), f16c: feat.has(Feat::F16C) }
    }
    /// The three calling conventions: 0 SSE2, 1 AVX, 2 AVX2.
    pub fn level(n: usize) -> Caps {
        Caps::new([Feat::NONE, Feat::AVX, Feat::AVX | Feat::AVX2][n])
    }
    pub fn abi(self) -> usize {
        self.avx as usize + self.avx2 as usize
    }
    /// Bits of the widest vector with such lanes.
    pub fn width(self, elt: Ty) -> u32 {
        if self.avx2 || self.avx && elt.is_float() { 256 } else { 128 }
    }
}

/// How the lanes of a vector are stored once legal.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Lanes {
    /// In vectors with lanes of this type: the same, or wider for odd integers and half.
    Packed(Ty),
    /// Lanes of i1: as all-ones or zero integers, or as `<n x i1>` coming straight from a comparison.
    Mask,
    /// One scalar per lane.
    Split,
}

pub fn std_int(bits: u32) -> Option<Ty> {
    Some(match bits {
        0..=8 => Ty::I8,
        9..=16 => Ty::I16,
        17..=32 => Ty::I32,
        33..=64 => Ty::I64,
        _ => return None,
    })
}

pub fn lanes(ty: Ty) -> Lanes {
    let e = ty.scalar();
    if ty.lanes() == 1 {
        return Lanes::Split;
    }
    match e.kind() {
        Kind::Int(1) => Lanes::Mask,
        Kind::Int(b) => std_int(b).map_or(Lanes::Split, Lanes::Packed),
        Kind::F16 | Kind::BF16 => Lanes::Packed(Ty::I16),
        Kind::F32 | Kind::F64 | Kind::Ptr => Lanes::Packed(e),
        _ => Lanes::Split,
    }
}

/// Lane type of a mask of `n` lanes when nothing else decides: it fills an xmm.
pub fn mask_lane(n: u32) -> Ty {
    match n {
        0..=2 => Ty::I64,
        3..=4 => Ty::I32,
        5..=8 => Ty::I16,
        _ => Ty::I8,
    }
}

/// Vector types that hold `n` lanes of `elt`; the last one may have more lanes than needed.
pub fn layout(caps: Caps, elt: Ty, n: u32, out: &mut Vec<Ty>) {
    let b = elt.bits();
    let full = caps.width(elt) / b;
    let mut left = n;
    while left > 0 {
        let k = if left * b > 128 { full } else { 128 / b };
        out.push(Ty::vec(k, elt).unwrap());
        left = left.saturating_sub(k);
    }
}

pub fn legal_vec(caps: Caps, ty: Ty) -> bool {
    let e = ty.scalar();
    let ok = matches!(e.kind(), Kind::Int(8 | 16 | 32 | 64) | Kind::F32 | Kind::F64 | Kind::Ptr);
    let bits = ty.bits();
    ok && (bits == 128 || bits == 256 && caps.width(e) == 256)
}

/// A type values can keep. (`<n x i1>` is not: it depends on what the value is.)
#[inline]
pub fn legal(caps: Caps, ty: Ty) -> bool {
    match ty.kind() {
        Kind::Int(b) => matches!(b, 1 | 8 | 16 | 32 | 64),
        Kind::F16 | Kind::BF16 => false,
        Kind::Vec { .. } => legal_vec(caps, ty),
        Kind::Agg(_) => false,
        _ => true,
    }
}

/// The legal types a value of this type is made of.
pub fn pieces(types: &Types, caps: Caps, ty: Ty, out: &mut Vec<Ty>) {
    match ty.kind() {
        Kind::Void => {}
        _ if legal(caps, ty) => out.push(ty),
        Kind::Int(b) => match std_int(b) {
            Some(t) => out.push(t),
            None => out.extend((0..b.div_ceil(64)).map(|_| Ty::I64)),
        },
        Kind::F16 | Kind::BF16 => out.push(Ty::I16),
        Kind::Vec { lanes: n, elt } => match lanes(ty) {
            Lanes::Packed(t) => layout(caps, t, n, out),
            Lanes::Mask => layout(caps, mask_lane(n), n, out),
            Lanes::Split => (0..n).for_each(|_| pieces(types, caps, elt, out)),
        },
        Kind::Agg(_) => (0..types.fields(ty)).for_each(|i| pieces(types, caps, types.field(ty, i).0, out)),
        _ => out.push(ty),
    }
}

/// The same for parameters and results.
pub fn abi_pieces(types: &Types, caps: Caps, ty: Ty, out: &mut Vec<Ty>) {
    match ty.kind() {
        Kind::F16 | Kind::BF16 => out.push(Ty::F32),
        Kind::Agg(_) => (0..types.fields(ty)).for_each(|i| abi_pieces(types, caps, types.field(ty, i).0, out)),
        Kind::Vec { lanes: 1, elt } => abi_pieces(types, caps, elt, out),
        Kind::Vec { lanes: n, .. } if caps.avx && !caps.avx2 && !legal(caps, ty) => {
            // Integers travel in ymm registers even without instructions to compute there.
            let e = match lanes(ty) {
                Lanes::Packed(t) if !t.is_float() => t,
                Lanes::Mask => mask_lane(n),
                _ => return pieces(types, caps, ty, out),
            };
            let mut left = n * e.bits();
            while left > 128 {
                out.push(Ty::vec(8, Ty::F32).unwrap());
                left = left.saturating_sub(256);
            }
            if left > 0 {
                out.push(Ty::vec(128 / e.bits(), e).unwrap());
            }
        }
        _ => pieces(types, caps, ty, out),
    }
}
