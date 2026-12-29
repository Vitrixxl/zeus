//! Types: interned per context, except named structs which are all distinct.
use crate::graph::*;
use zeus_ir::util::Map;

/// LLVMTypeKind.
pub mod tk {
    pub const VOID: u8 = 0;
    pub const HALF: u8 = 1;
    pub const FLOAT: u8 = 2;
    pub const DOUBLE: u8 = 3;
    pub const F80: u8 = 4;
    pub const F128: u8 = 5;
    pub const PPC128: u8 = 6;
    pub const LABEL: u8 = 7;
    pub const INT: u8 = 8;
    pub const FUNC: u8 = 9;
    pub const STRUCT: u8 = 10;
    pub const ARRAY: u8 = 11;
    pub const PTR: u8 = 12;
    pub const VEC: u8 = 13;
    pub const METADATA: u8 = 14;
    pub const TOKEN: u8 = 16;
    pub const SVEC: u8 = 17;
    pub const BFLOAT: u8 = 18;
    pub const AMX: u8 = 19;
    pub const TARGET: u8 = 20;
    pub const BYTE: u8 = 21;
}

pub struct Type {
    pub ctx: C,
    /// [`tk`]
    pub kind: u8,
    /// Packed struct or variadic function.
    pub flag: bool,
    /// A struct that has a name slot: not interned by its content.
    pub identified: bool,
    pub has_body: bool,
    /// Bits of an integer, length of an array or vector, address space of a pointer.
    pub n: u64,
    /// Elements; for a function, the return type then the parameters.
    pub subs: Vec<T>,
    pub ints: Vec<u32>,
    pub name: Name,
}

#[derive(PartialEq, Eq, Hash)]
struct Key {
    kind: u8,
    flag: bool,
    n: u64,
    subs: Box<[T]>,
    ints: Box<[u32]>,
    name: Box<[u8]>,
}

pub struct TypeTable {
    all: Vec<Box<Type>>,
    simple: [T; 24],
    ints: Map<u64, T>,
    bytes: Map<u64, T>,
    ptrs: Map<u64, T>,
    map: Map<Key, T>,
    pub named: Map<Box<[u8]>, T>,
    name_count: u32,
    pub label: T,
    pub void: T,
    pub ptr: T,
    pub metadata: T,
}

impl Default for TypeTable {
    fn default() -> TypeTable {
        TypeTable {
            all: Vec::new(),
            simple: [T::NULL; 24],
            ints: Map::default(),
            bytes: Map::default(),
            ptrs: Map::default(),
            map: Map::default(),
            named: Map::default(),
            name_count: 0,
            label: T::NULL,
            void: T::NULL,
            ptr: T::NULL,
            metadata: T::NULL,
        }
    }
}

impl TypeTable {
    pub fn init(mut c: C) {
        c.types.void = c.simple(tk::VOID);
        c.types.label = c.simple(tk::LABEL);
        c.types.metadata = c.simple(tk::METADATA);
        c.types.ptr = c.ptr(0);
    }
}

impl C {
    fn new_type(mut self, kind: u8, n: u64, subs: &[T]) -> T {
        let mut b = Box::new(Type {
            ctx: self,
            kind,
            flag: false,
            identified: false,
            has_body: true,
            n,
            subs: subs.to_vec(),
            ints: Vec::new(),
            name: Name::default(),
        });
        let t = T(&mut *b);
        self.types.all.push(b);
        t
    }
    /// A type fully told by its kind.
    pub fn simple(mut self, kind: u8) -> T {
        let t = self.types.simple[kind as usize];
        if !t.is_null() {
            return t;
        }
        let t = self.new_type(kind, 0, &[]);
        self.types.simple[kind as usize] = t;
        t
    }
    pub fn int(mut self, bits: u32) -> T {
        if let Some(&t) = self.types.ints.get(&(bits as u64)) {
            return t;
        }
        let t = self.new_type(tk::INT, bits as u64, &[]);
        self.types.ints.insert(bits as u64, t);
        t
    }
    pub fn byte(mut self, bits: u32) -> T {
        if let Some(&t) = self.types.bytes.get(&(bits as u64)) {
            return t;
        }
        let t = self.new_type(tk::BYTE, bits as u64, &[]);
        self.types.bytes.insert(bits as u64, t);
        t
    }
    pub fn ptr(mut self, space: u32) -> T {
        if let Some(&t) = self.types.ptrs.get(&(space as u64)) {
            return t;
        }
        let t = self.new_type(tk::PTR, space as u64, &[]);
        self.types.ptrs.insert(space as u64, t);
        t
    }
    fn intern(mut self, kind: u8, flag: bool, n: u64, subs: &[T], ints: &[u32], name: &[u8]) -> T {
        let key = Key { kind, flag, n, subs: subs.into(), ints: ints.into(), name: name.into() };
        if let Some(&t) = self.types.map.get(&key) {
            return t;
        }
        let mut t = self.new_type(kind, n, subs);
        t.flag = flag;
        t.ints = ints.to_vec();
        t.name = Name::new(name);
        self.types.map.insert(key, t);
        t
    }
    pub fn array(self, elem: T, len: u64) -> T {
        self.intern(tk::ARRAY, false, len, &[elem], &[], b"")
    }
    pub fn vec(self, elem: T, len: u32) -> T {
        self.intern(tk::VEC, false, len as u64, &[elem], &[], b"")
    }
    pub fn scalable(self, elem: T, len: u32) -> T {
        self.intern(tk::SVEC, false, len as u64, &[elem], &[], b"")
    }
    pub fn strukt(self, fields: &[T], packed: bool) -> T {
        self.intern(tk::STRUCT, packed, 0, fields, &[], b"")
    }
    pub fn func(self, ret: T, params: &[T], vararg: bool) -> T {
        let mut subs = Vec::with_capacity(params.len() + 1);
        subs.push(ret);
        subs.extend_from_slice(params);
        self.intern(tk::FUNC, vararg, 0, &subs, &[], b"")
    }
    pub fn target(self, name: &[u8], types: &[T], ints: &[u32]) -> T {
        self.intern(tk::TARGET, false, 0, types, ints, name)
    }
    /// An opaque struct of its own. A name already taken gets a number, as LLVM does.
    pub fn named(mut self, name: &[u8]) -> T {
        let mut t = self.new_type(tk::STRUCT, 0, &[]);
        t.identified = true;
        t.has_body = false;
        if !name.is_empty() {
            let mut n = name.to_vec();
            while self.types.named.contains_key(&n[..]) {
                n.truncate(name.len());
                n.push(b'.');
                n.extend_from_slice(self.types.name_count.to_string().as_bytes());
                self.types.name_count += 1;
            }
            t.name = Name::new(&n);
            self.types.named.insert(n.into(), t);
        }
        t
    }
}

impl T {
    #[inline]
    pub fn is_void(self) -> bool {
        self.kind == tk::VOID
    }
    #[inline]
    pub fn is_int(self) -> bool {
        self.kind == tk::INT
    }
    #[inline]
    pub fn is_ptr(self) -> bool {
        self.kind == tk::PTR
    }
    pub fn is_float(self) -> bool {
        matches!(self.kind, tk::HALF | tk::BFLOAT | tk::FLOAT | tk::DOUBLE | tk::F80 | tk::F128 | tk::PPC128)
    }
    pub fn is_vec(self) -> bool {
        matches!(self.kind, tk::VEC | tk::SVEC)
    }
    pub fn is_agg(self) -> bool {
        matches!(self.kind, tk::STRUCT | tk::ARRAY)
    }
    /// Can be the type of an instruction's result.
    pub fn is_first_class(self) -> bool {
        !matches!(self.kind, tk::VOID | tk::FUNC) && !(self.kind == tk::STRUCT && !self.has_body)
    }
    /// Element of an array or vector, the type itself otherwise.
    pub fn elem(self) -> T {
        if matches!(self.kind, tk::VEC | tk::SVEC | tk::ARRAY) { self.subs[0] } else { self }
    }
    /// Element of a vector, the type itself otherwise.
    pub fn scalar(self) -> T {
        if self.is_vec() { self.subs[0] } else { self }
    }
    /// The same scalar or vector shape with another element.
    pub fn with_scalar(self, e: T) -> T {
        match self.kind {
            tk::VEC => self.ctx.vec(e, self.n as u32),
            tk::SVEC => self.ctx.scalable(e, self.n as u32),
            _ => e,
        }
    }
    pub fn ret(self) -> T {
        self.subs[0]
    }
    pub fn params(&self) -> &[T] {
        &self.subs[1..]
    }
    /// Bits of a scalar with a fixed width, 0 otherwise.
    pub fn bits(self) -> u32 {
        match self.kind {
            tk::INT | tk::BYTE => self.n as u32,
            tk::HALF | tk::BFLOAT => 16,
            tk::FLOAT => 32,
            tk::DOUBLE => 64,
            tk::F80 => 80,
            tk::F128 | tk::PPC128 => 128,
            _ => 0,
        }
    }
    pub fn is_sized(self) -> bool {
        match self.kind {
            tk::VOID | tk::LABEL | tk::METADATA | tk::TOKEN | tk::FUNC => false,
            tk::STRUCT => self.has_body && self.subs.iter().all(|t| t.is_sized()),
            tk::ARRAY | tk::VEC | tk::SVEC => self.subs[0].is_sized(),
            tk::TARGET => !matches!(self.name.bytes(), b"spirv.Image" | b"amdgcn.named.barrier") || true,
            _ => true,
        }
    }
    /// Type of the field `i` of an aggregate or vector.
    pub fn field(self, i: u64) -> T {
        if self.kind == tk::STRUCT { self.subs[i as usize] } else { self.subs[0] }
    }
    /// Number of fields of an aggregate or vector.
    pub fn nfields(self) -> u64 {
        if self.kind == tk::STRUCT { self.subs.len() as u64 } else { self.n }
    }
}

/// The type an operation reads through indices (GEP indices after the first one).
pub fn indexed(mut t: T, idx: &[V]) -> T {
    for &i in idx {
        t = match t.kind {
            tk::STRUCT => {
                let k = match i.x {
                    X::Data(ref d) => u64::from_le_bytes(std::array::from_fn(|n| d.get(n).copied().unwrap_or(0))) & 0xffff_ffff,
                    _ => i.bits(),
                };
                match t.subs.get(k as usize) {
                    Some(&f) => f,
                    None => return T::NULL,
                }
            }
            tk::ARRAY | tk::VEC | tk::SVEC => t.subs[0],
            _ => return T::NULL,
        };
    }
    t
}
