//! Types are a single `u32`. Scalars and vectors encode themselves, so the hot paths never touch a table and passes
//! can make new ones without a lock. Only aggregates and function types live in [`Types`].
use crate::util::Map;

#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Default)]
#[repr(transparent)]
pub struct Ty(pub u32);

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Kind {
    Void,
    Label,
    Metadata,
    Token,
    /// Integer of that many bits.
    Int(u32),
    F16,
    BF16,
    F32,
    F64,
    F80,
    F128,
    Ptr,
    /// Fixed-length vector.
    Vec {
        lanes: u32,
        elt: Ty,
    },
    /// Array, struct or function type: see [`Types::def`].
    Agg(u32),
}

/// LLVM's spelling (`%N` for aggregates).
impl std::fmt::Debug for Ty {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self.kind() {
            Kind::Int(n) => write!(f, "i{n}"),
            Kind::Vec { lanes, elt } => write!(f, "<{lanes} x {elt:?}>"),
            Kind::Agg(n) => write!(f, "%{n}"),
            k => f.write_str(match k {
                Kind::Void => "void",
                Kind::Label => "label",
                Kind::Metadata => "metadata",
                Kind::Token => "token",
                Kind::F16 => "half",
                Kind::BF16 => "bfloat",
                Kind::F32 => "float",
                Kind::F64 => "double",
                Kind::F80 => "x86_fp80",
                Kind::F128 => "fp128",
                _ => "ptr",
            }),
        }
    }
}

const SPECIAL: u32 = 0;
const INT: u32 = 1;
const FLOAT: u32 = 2;
const PTR: u32 = 3;
const VEC: u32 = 4;
const AGG: u32 = 5;

impl Ty {
    pub const VOID: Ty = Ty(SPECIAL);
    pub const LABEL: Ty = Ty(1 << 3 | SPECIAL);
    pub const METADATA: Ty = Ty(2 << 3 | SPECIAL);
    pub const TOKEN: Ty = Ty(3 << 3 | SPECIAL);
    pub const I1: Ty = Ty::int(1);
    pub const I8: Ty = Ty::int(8);
    pub const I16: Ty = Ty::int(16);
    pub const I32: Ty = Ty::int(32);
    pub const I64: Ty = Ty::int(64);
    pub const I128: Ty = Ty::int(128);
    pub const F16: Ty = Ty(FLOAT);
    pub const BF16: Ty = Ty(1 << 3 | FLOAT);
    pub const F32: Ty = Ty(2 << 3 | FLOAT);
    pub const F64: Ty = Ty(3 << 3 | FLOAT);
    pub const F80: Ty = Ty(4 << 3 | FLOAT);
    pub const F128: Ty = Ty(5 << 3 | FLOAT);
    pub const PTR: Ty = Ty(PTR);

    pub const fn int(bits: u32) -> Ty {
        Ty(bits << 3 | INT)
    }
    /// `None` when the element cannot be encoded (integers over 128 bits, aggregates) or there are too many lanes.
    pub const fn vec(lanes: u32, elt: Ty) -> Option<Ty> {
        let code = match elt.0 & 7 {
            INT if elt.0 >> 3 <= 128 => elt.0 >> 3,
            FLOAT => 200 + (elt.0 >> 3),
            PTR => 210,
            _ => return None,
        };
        if lanes == 0 || lanes >= 1 << 20 {
            return None;
        }
        Some(Ty(lanes << 11 | code << 3 | VEC))
    }
    pub(crate) const fn agg(index: u32) -> Ty {
        Ty(index << 3 | AGG)
    }

    #[inline]
    pub const fn kind(self) -> Kind {
        let p = self.0 >> 3;
        match self.0 & 7 {
            SPECIAL => match p {
                0 => Kind::Void,
                1 => Kind::Label,
                2 => Kind::Metadata,
                _ => Kind::Token,
            },
            INT => Kind::Int(p),
            FLOAT => match p {
                0 => Kind::F16,
                1 => Kind::BF16,
                2 => Kind::F32,
                3 => Kind::F64,
                4 => Kind::F80,
                _ => Kind::F128,
            },
            PTR => Kind::Ptr,
            VEC => Kind::Vec { lanes: p >> 8, elt: Ty::from_code(p & 255) },
            _ => Kind::Agg(p),
        }
    }
    const fn from_code(code: u32) -> Ty {
        match code {
            210 => Ty::PTR,
            200.. => Ty((code - 200) << 3 | FLOAT),
            bits => Ty::int(bits),
        }
    }

    #[inline]
    pub const fn is_int(self) -> bool {
        self.0 & 7 == INT
    }
    #[inline]
    pub const fn is_float(self) -> bool {
        self.0 & 7 == FLOAT
    }
    #[inline]
    pub const fn is_ptr(self) -> bool {
        self.0 & 7 == PTR
    }
    #[inline]
    pub const fn is_vec(self) -> bool {
        self.0 & 7 == VEC
    }
    #[inline]
    pub const fn is_agg(self) -> bool {
        self.0 & 7 == AGG
    }
    #[inline]
    pub const fn is_void(self) -> bool {
        self.0 == 0
    }
    #[inline]
    pub const fn is_int_or_ptr(self) -> bool {
        self.is_int() || self.is_ptr()
    }
    /// The element of a vector, the type itself otherwise.
    #[inline]
    pub const fn scalar(self) -> Ty {
        if self.is_vec() { Ty::from_code(self.0 >> 3 & 255) } else { self }
    }
    /// 1 for a scalar.
    #[inline]
    pub const fn lanes(self) -> u32 {
        if self.is_vec() { self.0 >> 11 } else { 1 }
    }
    /// The same shape (scalar or vector) with another element.
    #[inline]
    pub const fn with_scalar(self, elt: Ty) -> Ty {
        if self.is_vec() {
            match Ty::vec(self.lanes(), elt) {
                Some(t) => t,
                None => panic!("vector element"),
            }
        } else {
            elt
        }
    }
    /// Size in bits of a scalar or a vector. Aggregates: [`Types::size`].
    #[inline]
    pub const fn bits(self) -> u32 {
        match self.0 & 7 {
            INT => self.0 >> 3,
            PTR => 64,
            FLOAT => match self.0 >> 3 {
                0 | 1 => 16,
                2 => 32,
                3 => 64,
                4 => 80,
                _ => 128,
            },
            VEC => self.lanes() * Ty::from_code(self.0 >> 3 & 255).bits(),
            _ => 0,
        }
    }
    /// Bytes a load or a store of this scalar or vector touches.
    #[inline]
    pub const fn store_bytes(self) -> u32 {
        self.bits().div_ceil(8)
    }
}

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub enum TypeDef {
    Array { elem: Ty, len: u64 },
    Struct { fields: Box<[Ty]>, packed: bool },
    Func { ret: Ty, params: Box<[Ty]>, vararg: bool },
    Opaque,
}

struct Entry {
    def: TypeDef,
    size: u64,
    align: u32,
    offsets: Box<[u64]>,
}

/// Aggregates and function types, interned by structure (names never matter once parsed), with their layout.
#[derive(Default)]
pub struct Types {
    entries: Vec<Entry>,
    map: Map<TypeDef, u32>,
}

impl Types {
    pub fn intern(&mut self, def: TypeDef) -> Ty {
        if let Some(&i) = self.map.get(&def) {
            return Ty::agg(i);
        }
        let (mut size, mut align, mut offsets) = (0u64, 1u32, Vec::new());
        match &def {
            TypeDef::Array { elem, len } => {
                size = self.size(*elem) * len;
                align = self.align(*elem);
            }
            TypeDef::Struct { fields, packed } => {
                for &f in fields {
                    let a = if *packed { 1 } else { self.align(f) };
                    align = align.max(a);
                    size = size.next_multiple_of(a as u64);
                    offsets.push(size);
                    size += self.size(f);
                }
                size = size.next_multiple_of(align as u64);
            }
            TypeDef::Func { .. } | TypeDef::Opaque => {}
        }
        let i = self.entries.len() as u32;
        self.entries.push(Entry { def: def.clone(), size, align, offsets: offsets.into() });
        self.map.insert(def, i);
        Ty::agg(i)
    }
    pub fn strukt(&mut self, fields: &[Ty], packed: bool) -> Ty {
        self.intern(TypeDef::Struct { fields: fields.into(), packed })
    }
    pub fn array(&mut self, elem: Ty, len: u64) -> Ty {
        self.intern(TypeDef::Array { elem, len })
    }
    pub fn func(&mut self, ret: Ty, params: &[Ty], vararg: bool) -> Ty {
        self.intern(TypeDef::Func { ret, params: params.into(), vararg })
    }
    /// Every interned type, in the order they were made: an aggregate only contains earlier ones.
    pub fn all(&self) -> impl ExactSizeIterator<Item = (Ty, &TypeDef)> {
        self.entries.iter().enumerate().map(|(i, e)| (Ty::agg(i as u32), &e.def))
    }
    /// The type with that definition, if it is already known.
    pub fn find(&self, def: &TypeDef) -> Option<Ty> {
        self.map.get(def).map(|&i| Ty::agg(i))
    }
    /// The definition of an aggregate or function type.
    pub fn def(&self, ty: Ty) -> &TypeDef {
        debug_assert!(ty.is_agg());
        &self.entries[(ty.0 >> 3) as usize].def
    }
    /// Bytes between two consecutive elements of this type in an array (LLVM's alloc size).
    pub fn size(&self, ty: Ty) -> u64 {
        if ty.is_agg() {
            return self.entries[(ty.0 >> 3) as usize].size;
        }
        (ty.store_bytes() as u64).next_multiple_of(self.align(ty) as u64)
    }
    /// ABI alignment (x86-64 and AArch64 System V agree on these).
    pub fn align(&self, ty: Ty) -> u32 {
        match ty.kind() {
            Kind::Agg(i) => self.entries[i as usize].align,
            Kind::Int(b) => b.div_ceil(8).next_power_of_two().min(16),
            Kind::F16 | Kind::BF16 => 2,
            Kind::F32 => 4,
            Kind::F64 | Kind::Ptr => 8,
            Kind::F80 | Kind::F128 => 16,
            Kind::Vec { .. } => ty.store_bytes().next_power_of_two(),
            _ => 1,
        }
    }
    /// Number of fields of a struct or an array.
    pub fn fields(&self, ty: Ty) -> u64 {
        match self.def(ty) {
            TypeDef::Array { len, .. } => *len,
            TypeDef::Struct { fields, .. } => fields.len() as u64,
            _ => 0,
        }
    }
    /// Type and byte offset of a field of a struct, an array or a vector.
    pub fn field(&self, ty: Ty, i: u64) -> (Ty, u64) {
        if ty.is_vec() {
            let e = ty.scalar();
            return (e, i * self.size(e));
        }
        let e = &self.entries[(ty.0 >> 3) as usize];
        match &e.def {
            TypeDef::Array { elem, .. } => (*elem, i * self.size(*elem)),
            TypeDef::Struct { fields, .. } => (fields[i as usize], e.offsets[i as usize]),
            _ => panic!("field of a non-aggregate"),
        }
    }
    /// Every scalar or vector leaf of a type with its byte offset, in order.
    pub fn leaves(&self, ty: Ty, base: u64, out: &mut Vec<(Ty, u64)>) {
        if !ty.is_agg() {
            if !ty.is_void() {
                out.push((ty, base));
            }
            return;
        }
        for i in 0..self.fields(ty) {
            let (t, o) = self.field(ty, i);
            self.leaves(t, base + o, out);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn encoding() {
        let v = Ty::vec(4, Ty::F32).unwrap();
        assert_eq!(v.kind(), Kind::Vec { lanes: 4, elt: Ty::F32 });
        assert_eq!((v.bits(), v.lanes(), v.scalar()), (128, 4, Ty::F32));
        assert_eq!(Ty::vec(2, Ty::PTR).unwrap().scalar(), Ty::PTR);
        assert_eq!(Ty::vec(8, Ty::I1).unwrap().store_bytes(), 1);
        assert_eq!(v.with_scalar(Ty::I1).lanes(), 4);
        assert!(Ty::I1.is_int() && Ty::PTR.is_ptr() && !Ty::VOID.is_int());
    }

    #[test]
    fn layout() {
        let mut t = Types::default();
        let s = t.strukt(&[Ty::I8, Ty::I32, Ty::I8], false);
        assert_eq!((t.size(s), t.align(s), t.field(s, 2)), (12, 4, (Ty::I8, 8)));
        let p = t.strukt(&[Ty::I8, Ty::I32, Ty::I8], true);
        assert_eq!((t.size(p), t.align(p)), (6, 1));
        assert_ne!(s, p);
        assert_eq!(s, t.strukt(&[Ty::I8, Ty::I32, Ty::I8], false));
        let a = t.array(s, 3);
        assert_eq!((t.size(a), t.field(a, 2).1), (36, 24));
        assert_eq!((t.size(Ty::F80), t.size(Ty::int(24)), t.size(Ty::I128)), (16, 4, 16));
        let mut l = Vec::new();
        t.leaves(a, 0, &mut l);
        assert_eq!((l.len(), l[8]), (9, (Ty::I8, 32)));
    }
}
