//! The mutable object graph behind LLVM-C's handles. Every handle is the address of one of these objects; memory belongs to
//! the context, which reuses what is erased. One context is used by one thread at a time, as in LLVM.
use crate::{attrs::*, consts::Interner, meta::*, types::*};
use zeus_ir::util::Map;
use std::hash::{Hash, Hasher};

macro_rules! handle {
    ($(#[$m:meta])* $n:ident, $t:ty) => {
        $(#[$m])*
        #[repr(transparent)]
        #[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Debug)]
        pub struct $n(pub *mut $t);
        impl $n {
            pub const NULL: $n = $n(std::ptr::null_mut());
            #[inline]
            pub fn is_null(self) -> bool {
                self.0.is_null()
            }
            #[inline]
            pub fn some(self) -> Option<$n> {
                if self.0.is_null() { None } else { Some(self) }
            }
        }
        impl std::ops::Deref for $n {
            type Target = $t;
            #[inline]
            fn deref(&self) -> &$t {
                debug_assert!(!self.0.is_null());
                // SAFETY: handles come from this library and the C API's contract is that they are alive.
                unsafe { &*self.0 }
            }
        }
        impl std::ops::DerefMut for $n {
            #[inline]
            fn deref_mut(&mut self) -> &mut $t {
                debug_assert!(!self.0.is_null());
                // SAFETY: as above; references never live longer than one statement that touches this object.
                unsafe { &mut *self.0 }
            }
        }
        // SAFETY: only the global context crosses threads, and LLVM-C's users must serialize that themselves.
        unsafe impl Send for $n {}
        unsafe impl Sync for $n {}
    };
}

handle!(
    /// LLVMValueRef and LLVMBasicBlockRef.
    V, Value
);
handle!(
    /// LLVMTypeRef.
    T, Type
);
handle!(
    /// LLVMContextRef.
    C, Context
);
handle!(
    /// LLVMModuleRef.
    M, Module
);
handle!(
    /// LLVMUseRef.
    U, Use
);
handle!(
    /// LLVMMetadataRef.
    Md, Meta
);
handle!(
    /// LLVMAttributeRef.
    A, Attr
);
handle!(
    /// LLVMComdatRef.
    Cd, Comdat
);

pub(crate) use handle;

/// LLVMValueKind, plus FREE for a slot that holds nothing.
pub mod vk {
    pub const ARG: u8 = 0;
    pub const BLOCK: u8 = 1;
    pub const FUNC: u8 = 5;
    pub const ALIAS: u8 = 6;
    pub const IFUNC: u8 = 7;
    pub const GLOBAL: u8 = 8;
    pub const BLOCKADDR: u8 = 9;
    pub const EXPR: u8 = 10;
    pub const ARRAY: u8 = 11;
    pub const STRUCT: u8 = 12;
    pub const VECTOR: u8 = 13;
    pub const UNDEF: u8 = 14;
    pub const ZERO: u8 = 15;
    pub const DATA_ARRAY: u8 = 16;
    pub const DATA_VECTOR: u8 = 17;
    pub const INT: u8 = 18;
    pub const BYTE: u8 = 19;
    pub const FP: u8 = 20;
    pub const NULL: u8 = 21;
    pub const TOKEN_NONE: u8 = 22;
    pub const METADATA: u8 = 23;
    pub const ASM: u8 = 24;
    pub const INST: u8 = 25;
    pub const POISON: u8 = 26;
    pub const TARGET_NONE: u8 = 27;
    pub const PTRAUTH: u8 = 28;
    pub const FREE: u8 = 255;
}

/// LLVMOpcode.
pub mod op {
    macro_rules! ops { ($($n:ident $v:literal $s:literal),* $(,)?) => {
        $(pub const $n: u8 = $v;)*
        pub fn name(op: u8) -> &'static str { match op { $($v => $s,)* _ => "<bad>" } }
        /// The first operation of that name: `br` is the unconditional one.
        pub fn number(name: &[u8]) -> Option<u8> { [$(($v, $s)),*].iter().find(|o| o.1.as_bytes() == name).map(|o| o.0) }
    }; }
    ops! {
        RET 1 "ret", BR 70 "br", CONDBR 71 "br", SWITCH 3 "switch", INDIRECTBR 4 "indirectbr", INVOKE 5 "invoke",
        UNREACHABLE 7 "unreachable", CALLBR 67 "callbr", FNEG 66 "fneg", ADD 8 "add", FADD 9 "fadd", SUB 10 "sub", FSUB 11 "fsub",
        MUL 12 "mul", FMUL 13 "fmul", UDIV 14 "udiv", SDIV 15 "sdiv", FDIV 16 "fdiv", UREM 17 "urem", SREM 18 "srem",
        FREM 19 "frem", SHL 20 "shl", LSHR 21 "lshr", ASHR 22 "ashr", AND 23 "and", OR 24 "or", XOR 25 "xor",
        ALLOCA 26 "alloca", LOAD 27 "load", STORE 28 "store", GEP 29 "getelementptr", TRUNC 30 "trunc", ZEXT 31 "zext",
        SEXT 32 "sext", FPTOUI 33 "fptoui", FPTOSI 34 "fptosi", UITOFP 35 "uitofp", SITOFP 36 "sitofp", FPTRUNC 37 "fptrunc",
        FPEXT 38 "fpext", PTRTOINT 39 "ptrtoint", PTRTOADDR 69 "ptrtoaddr", INTTOPTR 40 "inttoptr", BITCAST 41 "bitcast",
        ADDRSPACECAST 60 "addrspacecast", ICMP 42 "icmp", FCMP 43 "fcmp", PHI 44 "phi", CALL 45 "call", SELECT 46 "select",
        VAARG 49 "va_arg", EXTRACTELT 50 "extractelement", INSERTELT 51 "insertelement", SHUFFLE 52 "shufflevector",
        EXTRACTVALUE 53 "extractvalue", INSERTVALUE 54 "insertvalue", FREEZE 68 "freeze", FENCE 55 "fence", CMPXCHG 56 "cmpxchg",
        ATOMICRMW 57 "atomicrmw", RESUME 58 "resume", LANDINGPAD 59 "landingpad", CLEANUPRET 61 "cleanupret",
        CATCHRET 62 "catchret", CATCHPAD 63 "catchpad", CLEANUPPAD 64 "cleanuppad", CATCHSWITCH 65 "catchswitch",
    }
    pub const fn is_term(o: u8) -> bool {
        matches!(o, RET | BR | CONDBR | SWITCH | INDIRECTBR | INVOKE | UNREACHABLE | CALLBR | RESUME | CLEANUPRET | CATCHRET | CATCHSWITCH)
    }
    pub const fn is_cast(o: u8) -> bool {
        matches!(o, TRUNC..=BITCAST | ADDRSPACECAST | PTRTOADDR)
    }
    pub const fn is_bin(o: u8) -> bool {
        matches!(o, ADD..=XOR)
    }
    pub const fn is_float_bin(o: u8) -> bool {
        matches!(o, FADD | FSUB | FMUL | FDIV | FREM)
    }
    pub const fn is_call(o: u8) -> bool {
        matches!(o, CALL | INVOKE | CALLBR)
    }
}

/// Flags of an instruction or a constant expression. The low 7 bits are LLVMFastMathFlags.
pub mod fl {
    pub const FMF: u32 = 127;
    pub const NUW: u32 = 1 << 7;
    pub const NSW: u32 = 1 << 8;
    pub const EXACT: u32 = 1 << 9;
    pub const DISJOINT: u32 = 1 << 10;
    pub const NNEG: u32 = 1 << 11;
    pub const SAMESIGN: u32 = 1 << 12;
    pub const INBOUNDS: u32 = 1 << 13;
    pub const NUSW: u32 = 1 << 14;
    pub const VOLATILE: u32 = 1 << 15;
    pub const WEAK: u32 = 1 << 16;
    pub const CLEANUP: u32 = 1 << 17;
    pub const INALLOCA: u32 = 1 << 18;
    pub const SWIFTERROR: u32 = 1 << 19;
    /// Two bits: LLVMTailCallKind.
    pub const TAIL_SHIFT: u32 = 20;
    /// A value some metadata points to: replacing or erasing it must tell the context.
    pub const IN_METADATA: u32 = 1 << 22;
    /// An instruction, or a block, that sits in its parent's list.
    pub const PLACED: u32 = 1 << 23;
    /// Debug records come before this instruction, or end this block.
    pub const RECORDS: u32 = 1 << 25;
    /// An atomicrmw on a vector, atomic for each element only.
    pub const ELEMENTWISE: u32 = 1 << 24;
}

/// A name with a NUL after it, for C. Empty: no name, no allocation.
#[derive(Default)]
pub struct Name(Option<Box<[u8]>>);

impl Name {
    pub fn new(s: &[u8]) -> Name {
        if s.is_empty() {
            return Name(None);
        }
        let mut b = Vec::with_capacity(s.len() + 1);
        b.extend_from_slice(s);
        b.push(0);
        Name(Some(b.into_boxed_slice()))
    }
    #[inline]
    pub fn bytes(&self) -> &[u8] {
        match &self.0 {
            Some(b) => &b[..b.len() - 1],
            None => &[],
        }
    }
    pub fn ptr(&self) -> *const u8 {
        match &self.0 {
            Some(b) => b.as_ptr(),
            None => c"".as_ptr().cast(),
        }
    }
    #[inline]
    pub fn is_empty(&self) -> bool {
        self.0.is_none()
    }
}

/// One operand slot, in the list of uses of its value (most recent first, as LLVM).
pub struct Use {
    pub val: V,
    pub user: V,
    pub next: U,
    /// The pointer that points here: the head of the list or the `next` of the previous use.
    prev: *mut U,
}

/// What only some kinds of values need.
#[derive(Default)]
pub enum X {
    #[default]
    None,
    /// Allocated type of an alloca, source element type of a GEP.
    Ty(T),
    /// A constant GEP that says which bytes it may be used for, from its result: `inrange(a, b)`.
    InRange(T, i64, i64),
    Call(Box<Call>),
    /// Indices of ExtractValue and InsertValue.
    Idx(Box<[u32]>),
    /// Shuffle mask, -1 for poison.
    Mask(Box<[i32]>),
    /// Incoming blocks of a phi, in step with its operands.
    Phi(Vec<V>),
    /// Values of a switch; its operands are the condition, the default block, then one block per case.
    Cases(Vec<V>),
    Glob(Box<Glob>),
    Block { first: V, last: V },
    /// Integer or float of 64 bits or less.
    Bits(u64),
    /// Wider ones, least significant word first.
    Wide(Box<[u64]>),
    /// Elements of a constant data array or vector, in memory order.
    Data(Box<[u8]>),
    Asm(Box<Asm>),
    Md(Md),
}

pub struct Value {
    pub ty: T,
    pub uses: U,
    pub ops: *mut Use,
    pub nops: u32,
    pub cap: u32,
    /// [`vk`]
    pub kind: u8,
    /// [`op`]
    pub op: u8,
    /// Comparison predicate or LLVMAtomicRMWBinOp.
    pub pred: u8,
    /// 1 + log2, 0 when unknown.
    pub align: u8,
    /// LLVMAtomicOrdering.
    pub order: u8,
    pub order2: u8,
    pub scope: u8,
    pub scope_set: u8,
    /// [`fl`]
    pub flags: u32,
    /// Index of an argument, hash of an interned constant.
    pub num: u32,
    pub name: Name,
    /// Function of an argument or a block, block of an instruction.
    pub parent: V,
    pub prev: V,
    pub next: V,
    pub mds: Option<Box<Vec<(u32, Md)>>>,
    pub x: X,
}

#[derive(Default)]
pub struct Call {
    pub fty: Option<T>,
    pub attrs: AttrList,
    pub cc: u32,
    /// Tag, first and past-the-end operand.
    pub bundles: Vec<(Box<[u8]>, u32, u32)>,
    /// callbr: how many indirect destinations.
    pub indirect: u32,
}

pub struct Asm {
    pub fty: T,
    pub text: Name,
    pub constraints: Name,
    pub side_effects: bool,
    pub align_stack: bool,
    pub intel: bool,
    pub can_throw: bool,
}

/// What a function, a variable, an alias or an ifunc has on top of a value.
pub struct Glob {
    pub module: M,
    pub ty: T,
    /// LLVMLinkage.
    pub linkage: u8,
    pub visibility: u8,
    pub dll: u8,
    pub unnamed: u8,
    pub tls: u8,
    pub constant: bool,
    pub ext_init: bool,
    pub dso_local: bool,
    pub section: Name,
    pub partition: Name,
    pub comdat: Cd,
    // Functions.
    pub args: Vec<V>,
    pub first: V,
    pub last: V,
    pub attrs: AttrList,
    pub cc: u32,
    pub gc: Name,
    pub symtab: SymTab,
    pub intrinsic: u32,
}

pub struct Comdat {
    pub name: Name,
    pub kind: u32,
}

/// Names of a function's values or of a module's globals.
#[derive(Default)]
pub struct SymTab {
    map: Map<NameKey, V>,
    last: u32,
}

/// Bytes of a name owned by the value that is in the table.
#[derive(Copy, Clone)]
struct NameKey(*const u8, usize);

impl NameKey {
    fn of(s: &[u8]) -> NameKey {
        NameKey(s.as_ptr(), s.len())
    }
    fn bytes(&self) -> &[u8] {
        // SAFETY: a key is removed before its value's name is dropped.
        unsafe { std::slice::from_raw_parts(self.0, self.1) }
    }
}
impl Hash for NameKey {
    fn hash<H: Hasher>(&self, h: &mut H) {
        h.write(self.bytes());
    }
}
impl PartialEq for NameKey {
    fn eq(&self, o: &NameKey) -> bool {
        self.bytes() == o.bytes()
    }
}
impl Eq for NameKey {}

impl SymTab {
    pub fn get(&self, name: &[u8]) -> V {
        self.map.get(&NameKey::of(name)).copied().unwrap_or(V::NULL)
    }
    /// Gives `v` that name, or the same with a number when it is taken.
    pub fn add(&mut self, mut v: V, name: Name) {
        let key = NameKey::of(name.bytes());
        if !self.map.contains_key(&key) {
            v.name = name;
            self.map.insert(key, v);
            return;
        }
        let base = name.bytes();
        let mut s = Vec::with_capacity(base.len() + 8);
        loop {
            s.clear();
            s.extend_from_slice(base);
            if v.is_global() {
                s.push(b'.');
            }
            self.last += 1;
            s.extend_from_slice(self.last.to_string().as_bytes());
            if !self.map.contains_key(&NameKey::of(&s)) {
                v.name = Name::new(&s);
                self.map.insert(NameKey::of(v.name.bytes()), v);
                return;
            }
        }
    }
    pub fn remove(&mut self, v: V) {
        if !v.name.is_empty() {
            self.map.remove(&NameKey::of(v.name.bytes()));
        }
    }
}

pub struct Module {
    pub ctx: C,
    pub id: Name,
    pub source: Name,
    pub triple: Name,
    pub layout: Name,
    /// Parsed form of `layout`.
    pub dl: Option<Box<crate::layout::DataLayout>>,
    /// Module-level assembly: what the target was for each piece (`target_cpu: "..."`), and its lines.
    pub asm: Vec<(Vec<u8>, Vec<u8>)>,
    pub globals: List,
    pub funcs: List,
    pub aliases: List,
    pub ifuncs: List,
    pub symtab: SymTab,
    pub named_md: Vec<NamedMd>,
    pub comdats: Vec<Cd>,
    /// Optimizations asked for and not done yet: they happen once, when code is made or the text is printed.
    pub pending: crate::pipeline::Pending,
    /// NUL-terminated copies handed out by getters returning borrowed strings.
    pub scratch: Name,
}

impl M {
    /// Adds module-level assembly, to the last piece when both are for the same target.
    pub fn append_asm(mut self, target: &[u8], text: &[u8]) {
        if text.is_empty() {
            return;
        }
        if self.asm.last().is_none_or(|l| l.0 != target) {
            self.asm.push((target.to_vec(), Vec::new()));
        }
        let l = &mut self.asm.last_mut().unwrap().1;
        l.extend_from_slice(text);
        if !l.ends_with(b"\n") {
            l.push(b'\n');
        }
    }
}

handle!(
    /// LLVMNamedMDNodeRef.
    NamedMd, NamedMeta
);

pub struct NamedMeta {
    pub module: M,
    pub name: Name,
    pub ops: Vec<Md>,
}

/// A doubly linked list threaded through `prev` and `next`.
#[derive(Copy, Clone)]
pub struct List {
    pub first: V,
    pub last: V,
}

impl List {
    pub const EMPTY: List = List { first: V::NULL, last: V::NULL };
    pub fn push(&mut self, mut v: V) {
        v.prev = self.last;
        v.next = V::NULL;
        match self.last.some() {
            Some(mut l) => l.next = v,
            None => self.first = v,
        }
        self.last = v;
    }
    pub fn insert_before(&mut self, mut at: V, mut v: V) {
        v.prev = at.prev;
        v.next = at;
        match at.prev.some() {
            Some(mut p) => p.next = v,
            None => self.first = v,
        }
        at.prev = v;
    }
    pub fn remove(&mut self, mut v: V) {
        match v.prev.some() {
            Some(mut p) => p.next = v.next,
            None => self.first = v.next,
        }
        match v.next.some() {
            Some(mut n) => n.prev = v.prev,
            None => self.last = v.prev,
        }
        v.prev = V::NULL;
        v.next = V::NULL;
    }
    pub fn iter(&self) -> Iter {
        Iter(self.first)
    }
}

/// Follows `next`; the current value may be erased once the iterator moved on.
pub struct Iter(pub V);
impl Iterator for Iter {
    type Item = V;
    fn next(&mut self) -> Option<V> {
        let v = self.0.some()?;
        self.0 = v.next;
        Some(v)
    }
}

const CHUNK: usize = 256;

/// Everything shared by the modules of a context.
pub struct Context {
    chunks: Vec<Box<[Value]>>,
    free: V,
    use_chunks: Vec<Box<[std::mem::MaybeUninit<Use>]>>,
    /// Free operand arrays by size class: the first word of each points to the next.
    use_free: [*mut Use; 40],
    use_at: usize,
    pub types: TypeTable,
    pub consts: Interner,
    pub ints: Map<(T, u64), V>,
    pub metas: MetaTable,
    pub attrs: AttrTable,
    pub modules: Vec<M>,
    pub scopes: Vec<Vec<u8>>,
    pub discard_names: bool,
    pub diag: Option<extern "C" fn(*mut crate::api::error::Diagnostic, *mut std::ffi::c_void)>,
    pub diag_ctx: *mut std::ffi::c_void,
    pub md_as_value: Map<Md, V>,
    pub value_as_md: Map<V, Md>,
    pub records: Map<V, Vec<Box<Record>>>,
}

impl Context {
    pub fn create() -> C {
        let c = C(Box::into_raw(Box::new(Context {
            chunks: Vec::new(),
            free: V::NULL,
            use_chunks: Vec::new(),
            use_free: [std::ptr::null_mut(); 40],
            use_at: 0,
            types: TypeTable::default(),
            consts: Interner::default(),
            ints: Map::default(),
            metas: MetaTable::new(),
            attrs: AttrTable::default(),
            modules: Vec::new(),
            scopes: vec![b"singlethread".to_vec(), Vec::new()],
            discard_names: false,
            diag: None,
            diag_ctx: std::ptr::null_mut(),
            md_as_value: Map::default(),
            value_as_md: Map::default(),
            records: Map::default(),
        })));
        TypeTable::init(c);
        c
    }
    pub fn dispose(c: C) {
        while let Some(&m) = c.modules.last() {
            crate::module::dispose(m);
        }
        // SAFETY: made by `create`; values, types and metadata are owned by its fields.
        drop(unsafe { Box::from_raw(c.0) });
    }
    /// An empty value; its memory comes from an erased one when there is one.
    pub fn new_value(&mut self, kind: u8, ty: T) -> V {
        if self.free.is_null() {
            let mut chunk: Box<[Value]> = (0..CHUNK).map(|_| Value::free()).collect();
            let base = chunk.as_mut_ptr();
            for i in (0..CHUNK).rev() {
                // SAFETY: inside the chunk.
                let mut v = V(unsafe { base.add(i) });
                v.next = self.free;
                self.free = v;
            }
            self.chunks.push(chunk);
        }
        let mut v = self.free;
        self.free = v.next;
        v.next = V::NULL;
        v.kind = kind;
        v.ty = ty;
        v
    }
    fn class(n: u32) -> (usize, usize) {
        if n <= 4 {
            (n as usize, n as usize)
        } else {
            let c = n.next_power_of_two();
            (2 + c.trailing_zeros() as usize, c as usize)
        }
    }
    /// Room for at least `n` operands.
    fn new_uses(&mut self, n: u32) -> (*mut Use, u32) {
        let (class, size) = Context::class(n);
        let head = self.use_free[class];
        if !head.is_null() {
            // SAFETY: free arrays hold the next free one in their first slot.
            self.use_free[class] = unsafe { (*head).user.0.cast() };
            return (head, size as u32);
        }
        let full = self.use_chunks.last().is_none_or(|c| self.use_at + size > c.len());
        if full {
            self.use_chunks.push(Box::new_uninit_slice(size.max(1024)));
            self.use_at = 0;
        }
        let p = self.use_chunks.last_mut().unwrap()[self.use_at..].as_mut_ptr().cast();
        self.use_at += size;
        (p, size as u32)
    }
    fn free_uses(&mut self, p: *mut Use, cap: u32) {
        if cap == 0 {
            return;
        }
        let class = Context::class(cap).0;
        // SAFETY: the array came from `new_uses` and nothing uses it any more.
        unsafe { (*p).user = V(self.use_free[class].cast()) };
        self.use_free[class] = p;
    }
}

impl Value {
    fn free() -> Value {
        Value {
            ty: T::NULL,
            uses: U::NULL,
            ops: std::ptr::null_mut(),
            nops: 0,
            cap: 0,
            kind: vk::FREE,
            op: 0,
            pred: 0,
            align: 0,
            order: 0,
            order2: 0,
            scope: 1,
            scope_set: 0,
            flags: 0,
            num: 0,
            name: Name(None),
            parent: V::NULL,
            prev: V::NULL,
            next: V::NULL,
            mds: None,
            x: X::None,
        }
    }
    #[inline]
    pub fn is_inst(&self) -> bool {
        self.kind == vk::INST
    }
    #[inline]
    pub fn is_op(&self, op: u8) -> bool {
        self.kind == vk::INST && self.op == op
    }
    pub fn is_global(&self) -> bool {
        matches!(self.kind, vk::FUNC | vk::ALIAS | vk::IFUNC | vk::GLOBAL)
    }
    pub fn is_const(&self) -> bool {
        matches!(self.kind, vk::FUNC..=vk::TOKEN_NONE | vk::POISON | vk::TARGET_NONE | vk::PTRAUTH)
    }
    /// A constant that lives in the context's table.
    pub fn is_interned(&self) -> bool {
        self.is_const() && !self.is_global()
    }
    pub fn is_term(&self) -> bool {
        self.kind == vk::INST && op::is_term(self.op)
    }
    #[inline]
    pub fn has(&self, f: u32) -> bool {
        self.flags & f != 0
    }
    pub fn set(&mut self, f: u32, on: bool) {
        if on {
            self.flags |= f;
        } else {
            self.flags &= !f;
        }
    }
    #[inline]
    pub fn operand(&self, i: u32) -> V {
        debug_assert!(i < self.nops);
        // SAFETY: below the number of operands.
        unsafe { (*self.ops.add(i as usize)).val }
    }
    pub fn use_at(&self, i: u32) -> U {
        // SAFETY: as above.
        U(unsafe { self.ops.add(i as usize) })
    }
    pub fn operands(&self) -> impl DoubleEndedIterator<Item = V> + ExactSizeIterator + '_ {
        (0..self.nops).map(|i| self.operand(i))
    }
    pub fn glob(&self) -> &Glob {
        match &self.x {
            X::Glob(g) => g,
            _ => panic!("not a function nor a global"),
        }
    }
    pub fn glob_mut(&mut self) -> &mut Glob {
        match &mut self.x {
            X::Glob(g) => g,
            _ => panic!("not a function nor a global"),
        }
    }
    pub fn call(&self) -> &Call {
        match &self.x {
            X::Call(c) => c,
            _ => panic!("not a call"),
        }
    }
    pub fn call_mut(&mut self) -> &mut Call {
        match &mut self.x {
            X::Call(c) => c,
            _ => panic!("not a call"),
        }
    }
    /// Allocated or source element type.
    pub fn elem_ty(&self) -> T {
        match self.x {
            X::Ty(t) | X::InRange(t, ..) => t,
            _ => T::NULL,
        }
    }
    pub fn incoming(&self) -> &Vec<V> {
        match &self.x {
            X::Phi(b) => b,
            _ => panic!("not a phi"),
        }
    }
    pub fn first_inst(&self) -> V {
        match self.x {
            X::Block { first, .. } => first,
            _ => V::NULL,
        }
    }
    pub fn last_inst(&self) -> V {
        match self.x {
            X::Block { last, .. } => last,
            _ => V::NULL,
        }
    }
    pub fn insts(&self) -> Iter {
        Iter(self.first_inst())
    }
    /// The blocks of a function.
    pub fn blocks(&self) -> Iter {
        Iter(self.glob().first)
    }
    pub fn terminator(&self) -> V {
        let l = self.last_inst();
        if !l.is_null() && l.is_term() { l } else { V::NULL }
    }
    pub fn align_bytes(&self) -> u64 {
        if self.align == 0 { 0 } else { 1 << (self.align - 1) }
    }
    pub fn set_align(&mut self, bytes: u64) {
        self.align = if bytes == 0 { 0 } else { bytes.trailing_zeros() as u8 + 1 };
    }
    /// Value of an integer or float constant of 64 bits or less.
    pub fn bits(&self) -> u64 {
        match &self.x {
            X::Bits(b) => *b,
            X::Wide(w) => w[0],
            _ => 0,
        }
    }
    pub fn metadata(&self, kind: u32) -> Md {
        self.mds.as_ref().and_then(|m| m.iter().find(|x| x.0 == kind)).map_or(Md::NULL, |x| x.1)
    }
    pub fn set_metadata(&mut self, kind: u32, md: Md) {
        let mds = self.mds.get_or_insert_default();
        match mds.iter().position(|x| x.0 == kind) {
            Some(i) if md.is_null() => {
                mds.remove(i);
            }
            Some(i) => mds[i].1 = md,
            None if md.is_null() => {}
            None => mds.push((kind, md)),
        }
        if mds.is_empty() {
            self.mds = None;
        }
    }
    pub fn uses(&self) -> impl Iterator<Item = U> + use<> {
        let mut u = self.uses;
        std::iter::from_fn(move || {
            let r = u.some()?;
            u = r.next;
            Some(r)
        })
    }
}

impl U {
    fn link(mut self) {
        let mut v = self.val;
        self.next = v.uses;
        self.prev = &mut v.uses;
        if let Some(mut n) = v.uses.some() {
            n.prev = &mut self.next;
        }
        v.uses = self;
    }
    fn unlink(self) {
        let (head, next) = (self.prev, self.next);
        // SAFETY: `prev` points to the head or to the previous use, both alive while this one is linked.
        unsafe { *head = next };
        if let Some(mut n) = self.next.some() {
            n.prev = self.prev;
        }
    }
    /// Points this operand to another value (or none).
    pub fn set(mut self, v: V) {
        if !self.val.is_null() {
            self.unlink();
        }
        self.val = v;
        if !v.is_null() {
            self.link();
        }
    }
    pub fn index(self) -> u32 {
        // SAFETY: both point into the operand array of the user.
        unsafe { self.0.offset_from(self.user.ops) as u32 }
    }
}

impl V {
    pub fn ctx(self) -> C {
        self.ty.ctx
    }
    /// The function an instruction, a block or an argument is in.
    pub fn function(self) -> V {
        match self.kind {
            vk::FUNC => self,
            vk::INST => self.parent.some().map_or(V::NULL, |b| b.parent),
            vk::BLOCK | vk::ARG => self.parent,
            _ => V::NULL,
        }
    }
    pub fn module(self) -> M {
        if self.is_global() {
            return self.glob().module;
        }
        self.function().some().map_or(M::NULL, |f| f.glob().module)
    }
    /// Replaces all operands of a value that has none yet.
    pub fn init_ops(mut self, ops: &[V]) {
        debug_assert_eq!(self.cap, 0);
        if ops.is_empty() {
            return;
        }
        (self.ops, self.cap) = self.ctx().new_uses(ops.len() as u32);
        self.nops = ops.len() as u32;
        for (i, &v) in ops.iter().enumerate() {
            // SAFETY: fresh memory for `cap` uses.
            unsafe { self.ops.add(i).write(Use { val: v, user: self, next: U::NULL, prev: std::ptr::null_mut() }) };
            if !v.is_null() {
                self.use_at(i as u32).link();
            }
        }
    }
    pub fn push_op(mut self, v: V) {
        if self.nops == self.cap {
            let (p, cap) = self.ctx().new_uses((self.cap * 2).max(2));
            for i in 0..self.nops {
                let old = self.use_at(i);
                // SAFETY: the new array is larger. Moving a use means telling its neighbours its new address.
                unsafe {
                    let new = U(p.add(i as usize));
                    new.0.write(Use { val: old.val, user: self, next: old.next, prev: old.prev });
                    if !old.val.is_null() {
                        let head = old.prev;
                        *head = new;
                        if let Some(mut n) = old.next.some() {
                            n.prev = &raw mut (*new.0).next;
                        }
                    }
                }
            }
            let (old, old_cap) = (self.ops, self.cap);
            self.ctx().free_uses(old, old_cap);
            self.ops = p;
            self.cap = cap;
        }
        // SAFETY: room was made.
        unsafe { self.ops.add(self.nops as usize).write(Use { val: v, user: self, next: U::NULL, prev: std::ptr::null_mut() }) };
        self.nops += 1;
        if !v.is_null() {
            self.use_at(self.nops - 1).link();
        }
    }
    /// Removes an operand and moves the ones after it down.
    pub fn remove_op(mut self, i: u32) {
        for k in i..self.nops - 1 {
            let next = self.operand(k + 1);
            self.use_at(k).set(next);
        }
        self.use_at(self.nops - 1).set(V::NULL);
        self.nops -= 1;
    }
    pub fn set_op(self, i: u32, v: V) {
        if self.is_interned() {
            crate::consts::change_operand(self, i, v);
        } else {
            self.use_at(i).set(v);
        }
    }
    pub fn drop_ops(mut self) {
        for i in 0..self.nops {
            self.use_at(i).set(V::NULL);
        }
        let (p, cap) = (self.ops, self.cap);
        self.ctx().free_uses(p, cap);
        self.nops = 0;
        self.cap = 0;
    }
    /// LLVMReplaceAllUsesWith.
    pub fn replace_all_uses(mut self, new: V) {
        if self == new {
            return;
        }
        if self.has(fl::IN_METADATA) {
            crate::meta::value_replaced(self, new);
        }
        while let Some(u) = self.uses.some() {
            if u.user.is_interned() {
                crate::consts::change_operand(u.user, u.index(), new);
            } else {
                u.set(new);
            }
        }
        if self.kind == vk::BLOCK && !self.parent.is_null() {
            // Phis name their blocks without using them.
            for b in self.parent.blocks() {
                rename_phi_block(b, self, new);
            }
        }
        self.uses = U::NULL;
    }
    pub fn set_name(mut self, name: &[u8]) {
        if self.name.bytes() == name || self.ty.is_void() && !self.is_global() {
            return;
        }
        if self.ctx().discard_names && !self.is_global() && !name.is_empty() {
            return;
        }
        // Constants have no name.
        if !matches!(self.kind, vk::INST | vk::BLOCK | vk::ARG) && !self.is_global() {
            return;
        }
        let new = Name::new(name);
        match self.symtab() {
            Some(st) => {
                st.remove(self);
                self.name = Name(None);
                if !new.is_empty() {
                    st.add(self, new);
                }
            }
            None => self.name = new,
        }
    }
    /// Takes the name of another value, which loses it.
    pub fn take_name(self, old: V) {
        let n = old.name.bytes().to_vec();
        old.set_name(b"");
        self.set_name(&n);
    }
    fn symtab(self) -> Option<&'static mut SymTab> {
        let p: *mut SymTab = if self.is_global() {
            let mut m = self.glob().module.some()?;
            &mut m.symtab
        } else {
            let mut f = self.function().some()?;
            &mut f.glob_mut().symtab
        };
        // SAFETY: the function or module outlives this statement-long borrow.
        Some(unsafe { &mut *p })
    }
    /// Puts the names of a value that just got a parent (and of what it contains) in the parent's table.
    fn register_names(mut self) {
        if !self.name.is_empty()
            && let Some(st) = self.symtab()
        {
            let n = std::mem::take(&mut self.name);
            st.add(self, n);
        }
        if self.kind == vk::BLOCK {
            for i in self.insts() {
                i.register_names();
            }
        }
    }
    fn unregister_names(self) {
        if self.kind == vk::BLOCK {
            for i in self.insts() {
                i.unregister_names();
            }
        }
        if !self.name.is_empty()
            && let Some(st) = self.symtab()
        {
            st.remove(self);
        }
    }

    // ---- instructions in blocks ----

    /// Puts an instruction in a block, before `at` or at the end.
    pub fn insert_inst(self, block: V, at: V) {
        self.insert_inst_at(block, at, false);
    }
    /// `head`: before the debug records of `at` too.
    pub fn insert_inst_at(mut self, mut block: V, at: V, head: bool) {
        let mut l = List { first: block.first_inst(), last: block.last_inst() };
        if at.is_null() { l.push(self) } else { l.insert_before(at, self) }
        block.x = X::Block { first: l.first, last: l.last };
        self.parent = block;
        if !at.is_null() && !head && at.has(fl::RECORDS) {
            self.adopt_records(at.take_records());
        } else if at.is_null() && block.has(fl::RECORDS) {
            // Records at the end of the block now come before this one.
            self.adopt_records(block.take_records());
        }
        if !self.name.is_empty() {
            self.register_names();
        }
    }
    pub fn unlink_inst(mut self) {
        let Some(mut block) = self.parent.some() else { return };
        self.unregister_names();
        let mut l = List { first: block.first_inst(), last: block.last_inst() };
        l.remove(self);
        block.x = X::Block { first: l.first, last: l.last };
        self.parent = V::NULL;
    }
    /// Unlinks and frees an instruction. Leftover uses read poison.
    pub fn erase_inst(self) {
        self.unlink_inst();
        self.free();
    }
    /// Gives a value's memory back.
    pub fn free(mut self) {
        self.take_records();
        if !self.uses.is_null() || self.has(fl::IN_METADATA) {
            if self.kind == vk::BLOCK {
                while let Some(u) = self.uses.some() {
                    u.set(V::NULL);
                }
            } else if !self.is_const() || self.is_global() {
                let p = crate::consts::poison(self.ty);
                self.replace_all_uses(p);
            }
        }
        if let Some(md) = self.ctx().md_as_value.get(&match self.x {
            X::Md(m) => m,
            _ => Md::NULL,
        }) && *md == self
        {
            let X::Md(m) = self.x else { unreachable!() };
            self.ctx().md_as_value.remove(&m);
        }
        if self.nops > 0 || self.cap > 0 {
            self.drop_ops();
        }
        let mut c = self.ctx();
        *self = Value::free();
        self.next = c.free;
        c.free = self;
    }

    // ---- blocks in functions ----

    /// Puts a block in a function, before `at` or at the end.
    pub fn insert_block(mut self, mut func: V, at: V) {
        let g = func.glob_mut();
        let mut l = List { first: g.first, last: g.last };
        if at.is_null() { l.push(self) } else { l.insert_before(at, self) }
        (g.first, g.last) = (l.first, l.last);
        self.parent = func;
        self.register_names();
    }
    pub fn unlink_block(mut self) {
        let Some(mut func) = self.parent.some() else { return };
        self.unregister_names();
        let g = func.glob_mut();
        let mut l = List { first: g.first, last: g.last };
        l.remove(self);
        (g.first, g.last) = (l.first, l.last);
        self.parent = V::NULL;
    }
    pub fn erase_block(self) {
        for i in self.insts() {
            i.drop_ops();
        }
        while !self.last_inst().is_null() {
            self.last_inst().erase_inst();
        }
        self.unlink_block();
        self.free();
    }
    /// Distinct or repeated predecessors, in LLVM's order: that of the uses.
    pub fn preds(self) -> impl Iterator<Item = V> {
        self.uses().filter(|u| u.user.is_term() && !u.user.parent.is_null()).map(|u| u.user.parent)
    }
    /// How many successors a terminator has.
    pub fn nsuccs(self) -> u32 {
        match self.op {
            op::BR => 1,
            op::CONDBR => 2,
            op::SWITCH => self.nops - 1,
            op::INDIRECTBR => self.nops - 1,
            op::INVOKE => 2,
            op::CALLBR => 1 + self.call().indirect,
            op::CATCHRET => 1,
            op::CLEANUPRET => self.nops - 1,
            op::CATCHSWITCH => self.nops - 1,
            _ => 0,
        }
    }
    /// The operand that holds a successor.
    pub fn succ_op(self, i: u32) -> u32 {
        match self.op {
            op::BR => 0,
            op::INVOKE => self.nops - 3 + i,
            op::CALLBR => self.nops - 2 - self.call().indirect + i,
            // Condition or address first.
            _ => 1 + i,
        }
    }
    pub fn succ(self, i: u32) -> V {
        self.operand(self.succ_op(i))
    }
    pub fn nargs(self) -> u32 {
        let fixed = match self.op {
            op::INVOKE => 3,
            op::CALLBR => 2 + self.call().indirect,
            _ => 1,
        };
        self.nops - fixed - self.call().bundles.iter().map(|b| b.2 - b.1).sum::<u32>()
    }
    pub fn callee(self) -> V {
        self.operand(self.nops - 1)
    }
    /// The function a call names directly, with the type it is called with.
    pub fn called_function(self) -> Option<V> {
        let c = self.callee();
        (c.kind == vk::FUNC && Some(c.glob().ty) == self.call().fty).then_some(c)
    }
}

/// In the phis of `b`, `old` becomes `new`.
pub fn rename_phi_block(b: V, old: V, new: V) {
    for mut i in b.insts() {
        if i.op != op::PHI {
            break;
        }
        if let X::Phi(blocks) = &mut i.x {
            blocks.iter_mut().filter(|x| **x == old).for_each(|x| *x = new);
        }
    }
}

/// A new instruction, in no block.
pub fn inst(op: u8, ty: T, ops: &[V]) -> V {
    let mut c = ty.ctx;
    let mut v = c.new_value(vk::INST, ty);
    v.op = op;
    v.init_ops(ops);
    v
}

pub fn new_block(mut c: C, name: &[u8]) -> V {
    let label = c.types.label;
    let mut b = c.new_value(vk::BLOCK, label);
    b.x = X::Block { first: V::NULL, last: V::NULL };
    b.set_name(name);
    b
}
