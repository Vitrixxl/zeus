//! Functions: flat arrays of 20-byte instructions, linked into blocks. No use lists: passes count uses when they need to
//! and replace values in one forward sweep.
use crate::{Ctx, FnAttr, SigId, Sym, Ty, flags, util::Map};

/// A value: a parameter, a constant or an instruction. Index in [`Func::insts`].
#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Debug)]
#[repr(transparent)]
pub struct Val(pub u32);

/// A basic block. Index in [`Func::blocks`].
#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Debug)]
#[repr(transparent)]
pub struct Block(pub u32);

impl Val {
    pub const NONE: Val = Val(u32::MAX);
    #[inline]
    pub const fn is_none(self) -> bool {
        self.0 == u32::MAX
    }
    #[inline]
    pub const fn is_some(self) -> bool {
        self.0 != u32::MAX
    }
    #[inline]
    pub const fn ix(self) -> usize {
        self.0 as usize
    }
}

impl Block {
    pub const NONE: Block = Block(u32::MAX);
    #[inline]
    pub const fn is_none(self) -> bool {
        self.0 == u32::MAX
    }
    #[inline]
    pub const fn ix(self) -> usize {
        self.0 as usize
    }
}

/// What each operation keeps in `a`, `b`, `c`, `sub` and `flags` is written next to it. `[..]` is a run of
/// [`Func::extra`] starting at that field.
#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
#[repr(u8)]
pub enum Op {
    /// Removed.
    Nop,

    // ---- values that belong to no block ----
    /// a: index.
    Param,
    /// Integer of 64 bits or less, or a constant pointer (null is 0). a, b: low and high half, zero-extended.
    IConst,
    /// f16, bf16, f32 or f64. a, b: low and high half of its bits.
    FConst,
    /// Any wider constant: i65+, x86_fp80, fp128, vectors without symbols. a: [bytes in memory order as LE words], b: words.
    WConst,
    /// All-zero vector, aggregate, wide integer or wide float. (Narrow scalars are always IConst or FConst.)
    Zero,
    Undef,
    Poison,
    /// a: `Sym`, b, c: low and high half of the i64 byte offset added to it.
    SymAddr,
    /// a: `Sym` of the function, b: `Block`.
    BlockAddr,
    /// Aggregate or vector out of constants, one per field. a: [vals], b: count.
    AggConst,

    // ---- arithmetic: a, b ----
    /// flags: NUW, NSW (Add, Sub, Mul, Shl).
    Add,
    Sub,
    Mul,
    /// flags: EXACT (UDiv, SDiv, LShr, AShr).
    UDiv,
    SDiv,
    URem,
    SRem,
    Shl,
    LShr,
    AShr,
    And,
    /// flags: DISJOINT.
    Or,
    Xor,
    /// Floating point. flags: fast-math ones.
    FAdd,
    FSub,
    FMul,
    FDiv,
    FRem,
    /// a.
    FNeg,

    /// a, b. sub: [`IPred`]. Result: i1, or a vector of i1.
    ICmp,
    /// a, b. sub: [`FPred`]. flags: fast-math ones.
    FCmp,
    /// a: condition (i1, or vector of i1), b: if true, c: if false.
    Select,
    /// a.
    Freeze,

    // ---- conversions: a ----
    /// flags: NUW, NSW.
    Trunc,
    /// flags: NNEG.
    ZExt,
    SExt,
    FpToUi,
    FpToSi,
    /// flags: NNEG.
    UiToFp,
    SiToFp,
    FpTrunc,
    FpExt,
    PtrToInt,
    IntToPtr,
    BitCast,

    // ---- memory ----
    /// Static (a: bytes, u32) or, with the DYNAMIC flag, b: size in bytes (i64). sub: log2 of the alignment. c: allocated
    /// type (a hint, `Ty`). Static ones sit in the entry block and are allocated once.
    Alloca,
    /// a: pointer, c: 0 or 1 + an index in [`Func::alias`]. sub: [`Mem`]. flags: VOLATILE, INVARIANT (memory never changes),
    /// NONTEMPORAL.
    Load,
    /// a: value, b: pointer, c: as Load. Type void. sub, flags: as Load.
    Store,
    /// `a + b * sub + c`: a: base pointer, b: i64 index or NONE, sub: scale (0 without index), c: i32 displacement.
    /// flags: INBOUNDS, NUW. Always scalar.
    Gep,
    /// sub: [`Mem`] (ordering only).
    Fence,
    /// a: pointer, b: expected, c: new. Type {T, i1}. sub: [`Mem`]. flags: VOLATILE, WEAK.
    CmpXchg,
    /// a: pointer, b: value, c: [`Rmw`]. sub: [`Mem`]. flags: VOLATILE.
    AtomicRmw,
    /// a: destination, b: source, c: length (i64). sub: log2 of the alignments, destination | source << 8. flags: VOLATILE,
    /// INLINE (must not become a call).
    MemCpy,
    MemMove,
    /// a: destination, b: i8 value, c: length (i64). sub: log2 of the alignment. flags: as MemCpy.
    MemSet,

    // ---- aggregates and vectors ----
    /// a: aggregate, b: field number (one level; deeper paths are chains).
    ExtractValue,
    /// a: aggregate, b: value, c: field number.
    InsertValue,
    /// a: vector, b: index (any integer type).
    ExtractElt,
    /// a: vector, b: value, c: index.
    InsertElt,
    /// a, b: vectors, c: [lane of a then b, u32::MAX for undefined], as many as the result has lanes.
    Shuffle,

    // ---- the rest ----
    /// a: [(Val, Block) pairs], b: number of pairs, one per distinct predecessor block... or per edge when a predecessor
    /// has several edges here (then all hold the same value). Phis come first in their block.
    Phi,
    /// a: [callee, args...], b: number of args, c: `SigId`. sub: low 16 bits of [`FnAttr`]. flags: TAIL, MUSTTAIL, NOTAIL.
    /// The callee is a SymAddr for a direct call.
    Call,
    /// a: [args...], b: number of args, c: index in [`Func::asms`]. sub: as Call.
    Asm,
    /// a: [args...], b: number of args, sub: [`crate::Intrinsic`]. flags: fast-math ones. c: free, 0.
    Intrin,
    /// a: pointer to the va_list.
    VaArg,
    /// Type {ptr, i32}. a: [(0 catch / 1 filter, Val) pairs], b: number of clauses. flags: CLEANUP.
    LandingPad,

    // ---- terminators ----
    /// a: `Block`.
    Br,
    /// a: i1 condition, b: `Block` if true, c: `Block` if false. sub: probability of true in 1/65536, 0 when unknown.
    CondBr,
    /// a: value (64 bits or less), b: number of cases, c: [default `Block`, (value low, value high, `Block`)...].
    Switch,
    /// a: address, b: count, c: [`Block`s].
    IndirectBr,
    /// a: value or NONE.
    Ret,
    Unreachable,
    /// Like Call; a: [callee, args..., normal `Block`, unwind `Block`].
    Invoke,
    /// a: {ptr, i32}.
    Resume,
}

impl Op {
    #[inline]
    pub const fn is_term(self) -> bool {
        self as u8 >= Op::Br as u8
    }
    /// Belongs to no block.
    #[inline]
    pub const fn is_const(self) -> bool {
        self as u8 >= Op::IConst as u8 && self as u8 <= Op::AggConst as u8
    }
    /// Constant or parameter: available everywhere in the function.
    #[inline]
    pub const fn is_global(self) -> bool {
        self as u8 >= Op::Param as u8 && self as u8 <= Op::AggConst as u8
    }
    /// Add to Xor.
    #[inline]
    pub const fn is_int_bin(self) -> bool {
        self as u8 >= Op::Add as u8 && self as u8 <= Op::Xor as u8
    }
    /// FAdd to FRem.
    #[inline]
    pub const fn is_float_bin(self) -> bool {
        self as u8 >= Op::FAdd as u8 && self as u8 <= Op::FRem as u8
    }
    #[inline]
    pub const fn is_cast(self) -> bool {
        self as u8 >= Op::Trunc as u8 && self as u8 <= Op::BitCast as u8
    }
    #[inline]
    pub const fn is_div(self) -> bool {
        matches!(self, Op::UDiv | Op::SDiv | Op::URem | Op::SRem)
    }
    #[inline]
    pub const fn is_commutative(self) -> bool {
        matches!(self, Op::Add | Op::Mul | Op::And | Op::Or | Op::Xor | Op::FAdd | Op::FMul)
    }
    /// No memory, no control flow, no trap: can be removed when unused, and merged with an identical one. Division is
    /// pure but may trap: it cannot be speculated (see [`Func::can_speculate`]).
    #[inline]
    pub const fn is_pure(self) -> bool {
        (self as u8 >= Op::Add as u8 && self as u8 <= Op::BitCast as u8)
            || matches!(
                self,
                Op::Gep | Op::ExtractValue | Op::InsertValue | Op::ExtractElt | Op::InsertElt | Op::Shuffle
            )
    }
}

flags! {
    /// Instruction flags: the same bits mean different things for different operations.
    Fl: u8 {
        NUW = 0, NSW = 1, EXACT = 2, DISJOINT = 3, NNEG = 4,
        // Gep (with NUW)
        INBOUNDS = 5,
        // memory
        VOLATILE = 0, INVARIANT = 1, NONTEMPORAL = 2, WEAK = 3, INLINE = 4, DYNAMIC = 5,
        // calls
        TAIL = 0, MUSTTAIL = 1, NOTAIL = 2,
        // landing pads
        CLEANUP = 0,
        // fast math
        NNAN = 0, NINF = 1, NSZ = 2, ARCP = 3, CONTRACT = 4, AFN = 5, REASSOC = 6,
    }
}

/// Alignment and ordering of a memory access, packed in `sub`.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Mem {
    /// log2, at most 32.
    pub align: u8,
    /// Success ordering for CmpXchg.
    pub order: Order,
    /// Failure ordering of CmpXchg.
    pub fail: Order,
    /// syncscope("singlethread")
    pub single: bool,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default, PartialOrd, Ord)]
#[repr(u8)]
pub enum Order {
    #[default]
    NotAtomic,
    Unordered,
    Monotonic,
    Acquire,
    Release,
    AcqRel,
    SeqCst,
}

impl Order {
    const fn from(n: u16) -> Order {
        match n & 7 {
            0 => Order::NotAtomic,
            1 => Order::Unordered,
            2 => Order::Monotonic,
            3 => Order::Acquire,
            4 => Order::Release,
            5 => Order::AcqRel,
            _ => Order::SeqCst,
        }
    }
}

impl Mem {
    pub const fn plain(align: u8) -> Mem {
        Mem { align, order: Order::NotAtomic, fail: Order::NotAtomic, single: false }
    }
    pub const fn pack(self) -> u16 {
        self.align as u16 | (self.order as u16) << 6 | (self.fail as u16) << 9 | (self.single as u16) << 12
    }
    pub const fn unpack(s: u16) -> Mem {
        Mem { align: (s & 63) as u8, order: Order::from(s >> 6), fail: Order::from(s >> 9), single: s >> 12 & 1 != 0 }
    }
}

macro_rules! small_enum {
    ($(#[$m:meta])* $name:ident { $($(#[$vm:meta])* $v:ident),* $(,)? }) => {
        $(#[$m])*
        #[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
        #[repr(u8)]
        pub enum $name { $($(#[$vm])* $v),* }
        impl $name {
            pub const ALL: &[$name] = &[$($name::$v),*];
            #[inline] pub const fn from(n: u16) -> $name { $name::ALL[n as usize] }
        }
    };
}

small_enum!(
    /// Integer comparisons.
    IPred { Eq, Ne, Ugt, Uge, Ult, Ule, Sgt, Sge, Slt, Sle }
);
small_enum!(
    /// Float comparisons: bit 0 equal, bit 1 greater, bit 2 less, bit 3 unordered (LLVM's numbering).
    FPred { False, Oeq, Ogt, Oge, Olt, Ole, One, Ord, Uno, Ueq, Ugt, Uge, Ult, Ule, Une, True }
);
small_enum!(
    /// Atomic read-modify-write operations.
    Rmw { Xchg, Add, Sub, And, Nand, Or, Xor, Max, Min, UMax, UMin, FAdd, FSub, FMax, FMin, UIncWrap, UDecWrap, USubCond, USubSat }
);

impl IPred {
    /// True when this one is false.
    pub const fn inverse(self) -> IPred {
        use IPred::*;
        match self {
            Eq => Ne,
            Ne => Eq,
            Ugt => Ule,
            Uge => Ult,
            Ult => Uge,
            Ule => Ugt,
            Sgt => Sle,
            Sge => Slt,
            Slt => Sge,
            Sle => Sgt,
        }
    }
    /// The same comparison with the operands swapped.
    pub const fn swapped(self) -> IPred {
        use IPred::*;
        match self {
            Eq => Eq,
            Ne => Ne,
            Ugt => Ult,
            Uge => Ule,
            Ult => Ugt,
            Ule => Uge,
            Sgt => Slt,
            Sge => Sle,
            Slt => Sgt,
            Sle => Sge,
        }
    }
    pub const fn is_signed(self) -> bool {
        self as u8 >= IPred::Sgt as u8
    }
    /// Compares two integers of `bits` bits (64 at most).
    pub fn eval(self, a: u64, b: u64, bits: u32) -> bool {
        use IPred::*;
        let (sa, sb) = (sext(a, bits), sext(b, bits));
        match self {
            Eq => a == b,
            Ne => a != b,
            Ugt => a > b,
            Uge => a >= b,
            Ult => a < b,
            Ule => a <= b,
            Sgt => sa > sb,
            Sge => sa >= sb,
            Slt => sa < sb,
            Sle => sa <= sb,
        }
    }
}

impl FPred {
    pub const fn inverse(self) -> FPred {
        FPred::from(self as u16 ^ 15)
    }
    pub const fn swapped(self) -> FPred {
        let n = self as u16;
        FPred::from(n & 9 | (n & 2) << 1 | (n & 4) >> 1)
    }
    pub fn eval(self, a: f64, b: f64) -> bool {
        let bit = match a.partial_cmp(&b) {
            Some(std::cmp::Ordering::Equal) => 1,
            Some(std::cmp::Ordering::Greater) => 2,
            Some(std::cmp::Ordering::Less) => 4,
            None => 8,
        };
        self as u16 & bit != 0
    }
}

/// Sign-extends the low `bits` bits (1 to 64).
#[inline]
pub const fn sext(v: u64, bits: u32) -> i64 {
    ((v << (64 - bits)) as i64) >> (64 - bits)
}
/// Keeps the low `bits` bits (1 to 64).
#[inline]
pub const fn trunc(v: u64, bits: u32) -> u64 {
    v & (u64::MAX >> (64 - bits))
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
#[repr(C)]
pub struct Inst {
    pub op: Op,
    pub flags: Fl,
    pub sub: u16,
    /// Type of the result; VOID when there is none.
    pub ty: Ty,
    pub a: u32,
    pub b: u32,
    pub c: u32,
}

const _: () = assert!(size_of::<Inst>() == 20);

impl Inst {
    pub const NOP: Inst = Inst { op: Op::Nop, flags: Fl(0), sub: 0, ty: Ty::VOID, a: 0, b: 0, c: 0 };

    #[inline]
    pub const fn new(op: Op, ty: Ty, a: u32, b: u32, c: u32) -> Inst {
        Inst { op, flags: Fl(0), sub: 0, ty, a, b, c }
    }
    #[inline]
    pub const fn bin(op: Op, ty: Ty, a: Val, b: Val) -> Inst {
        Inst::new(op, ty, a.0, b.0, 0)
    }
    /// An operation with one operand: casts, fneg, freeze.
    #[inline]
    pub const fn un(op: Op, ty: Ty, a: Val) -> Inst {
        Inst::new(op, ty, a.0, 0, 0)
    }
    pub const fn icmp(p: IPred, a: Val, b: Val) -> Inst {
        Inst { sub: p as u16, ..Inst::bin(Op::ICmp, Ty::I1, a, b) }
    }
    pub const fn select(ty: Ty, cond: Val, t: Val, f: Val) -> Inst {
        Inst::new(Op::Select, ty, cond.0, t.0, f.0)
    }
    pub const fn load(ty: Ty, ptr: Val, mem: Mem) -> Inst {
        Inst { sub: mem.pack(), ..Inst::new(Op::Load, ty, ptr.0, 0, 0) }
    }
    pub const fn store(val: Val, ptr: Val, mem: Mem) -> Inst {
        Inst { sub: mem.pack(), ..Inst::new(Op::Store, Ty::VOID, val.0, ptr.0, 0) }
    }
    /// `base + disp`
    pub const fn offset(base: Val, disp: i32) -> Inst {
        Inst::new(Op::Gep, Ty::PTR, base.0, Val::NONE.0, disp as u32)
    }
    /// `base + index * scale + disp`
    pub const fn gep(base: Val, index: Val, scale: u16, disp: i32) -> Inst {
        Inst { sub: scale, ..Inst::new(Op::Gep, Ty::PTR, base.0, index.0, disp as u32) }
    }
    pub const fn br(to: Block) -> Inst {
        Inst::new(Op::Br, Ty::VOID, to.0, 0, 0)
    }
    pub const fn cond_br(cond: Val, t: Block, f: Block) -> Inst {
        Inst::new(Op::CondBr, Ty::VOID, cond.0, t.0, f.0)
    }
    pub const fn ret(v: Val) -> Inst {
        Inst::new(Op::Ret, Ty::VOID, v.0, 0, 0)
    }
    #[must_use]
    pub const fn with(self, flags: Fl) -> Inst {
        Inst { flags, ..self }
    }

    #[inline]
    pub const fn va(&self) -> Val {
        Val(self.a)
    }
    #[inline]
    pub const fn vb(&self) -> Val {
        Val(self.b)
    }
    #[inline]
    pub const fn vc(&self) -> Val {
        Val(self.c)
    }
    /// IConst or FConst: its bits.
    #[inline]
    pub const fn imm(&self) -> u64 {
        self.a as u64 | (self.b as u64) << 32
    }
    /// SymAddr: the byte offset.
    #[inline]
    pub const fn sym_off(&self) -> i64 {
        (self.b as u64 | (self.c as u64) << 32) as i64
    }
    #[inline]
    pub const fn disp(&self) -> i32 {
        self.c as i32
    }
    #[inline]
    pub const fn ipred(&self) -> IPred {
        IPred::from(self.sub)
    }
    #[inline]
    pub const fn fpred(&self) -> FPred {
        FPred::from(self.sub)
    }
    #[inline]
    pub const fn mem(&self) -> Mem {
        Mem::unpack(self.sub)
    }
    #[inline]
    pub const fn call_attrs(&self) -> FnAttr {
        FnAttr(self.sub as u32)
    }
}

/// Where a value sits.
#[derive(Copy, Clone, Debug)]
pub struct Link {
    pub prev: Val,
    pub next: Val,
    /// NONE for constants, parameters and removed instructions.
    pub block: Block,
}

const UNPLACED: Link = Link { prev: Val::NONE, next: Val::NONE, block: Block::NONE };

#[derive(Copy, Clone, Debug)]
pub struct BlockData {
    pub first: Val,
    /// The terminator, once the block is complete.
    pub last: Val,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct InlineAsm {
    /// AT&T unless `intel`, with LLVM's `$0`, `${0:mod}`, `$$`, `{att|intel}` escapes.
    pub template: Box<[u8]>,
    pub constraints: Box<[u8]>,
    pub side_effect: bool,
    pub align_stack: bool,
    pub intel: bool,
    pub can_unwind: bool,
    pub sig: SigId,
    /// Element types of indirect (`*m`) operands, by argument; VOID elsewhere.
    pub elem_types: Box<[Ty]>,
}

/// What a load or a store tells about what it can overlap with.
#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, Default)]
pub struct Alias {
    /// 0 or 1 + an index in [`Ctx::tbaa_tags`].
    pub tbaa: u32,
    /// Scopes (bits, numbered per function: [`Func::nscopes`]) this access belongs to.
    pub scopes: u64,
    /// Scopes this access never overlaps with: disjoint from an access whose `scopes` are all in here.
    pub noalias: u64,
}

/// What makes two interned constants the same.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
struct ConstKey {
    op: Op,
    ty: Ty,
    a: u32,
    b: u32,
    c: u32,
}
impl std::hash::Hash for ConstKey {
    /// Two words instead of the five fields: every constant of every function goes through here.
    #[inline]
    fn hash<H: std::hash::Hasher>(&self, h: &mut H) {
        h.write_u64(self.op as u64 ^ (self.ty.0 as u64) << 8 ^ (self.c as u64) << 32);
        h.write_u64(self.a as u64 | (self.b as u64) << 32);
    }
}

#[derive(Clone, Debug)]
pub struct Func {
    pub sym: Sym,
    pub sig: SigId,
    pub attrs: FnAttr,
    pub insts: Vec<Inst>,
    /// Same length as `insts`.
    pub links: Vec<Link>,
    pub extra: Vec<u32>,
    pub blocks: Vec<BlockData>,
    /// Order of the live blocks; the first one is the entry, which has no predecessor.
    pub layout: Vec<Block>,
    /// The first `nparams` values are the parameters.
    pub nparams: u32,
    pub personality: Option<Sym>,
    pub asms: Vec<InlineAsm>,
    /// Some block's address is taken (BlockAddr, here or in data): those blocks must stay.
    pub addr_taken: Vec<Block>,
    pub alias: Vec<Alias>,
    /// Alias scopes in use, 64 at most: past that, accesses simply get no scope.
    pub nscopes: u8,
    /// How many times a profile saw this function run.
    pub entry_count: Option<u64>,
    /// Profiled number of runs of each block (same length as `blocks`), or empty. Passes that make blocks keep it in step
    /// through [`Func::set_count`] or clear it.
    pub counts: Vec<u64>,
    /// Where each value comes from, with `-g`.
    pub debug: Option<Box<crate::Debug>>,
    consts: Map<ConstKey, Val>,
}

impl Func {
    /// An empty function with its parameters as first values.
    pub fn new(ctx: &Ctx, sym: Sym, sig: SigId) -> Func {
        let params = &ctx.get_sig(sig).params;
        Func {
            sym,
            sig,
            attrs: FnAttr::NONE,
            insts: params.iter().enumerate().map(|(i, &t)| Inst::new(Op::Param, t, i as u32, 0, 0)).collect(),
            links: vec![UNPLACED; params.len()],
            extra: Vec::new(),
            blocks: Vec::new(),
            layout: Vec::new(),
            nparams: params.len() as u32,
            personality: None,
            asms: Vec::new(),
            addr_taken: Vec::new(),
            alias: Vec::new(),
            nscopes: 0,
            entry_count: None,
            counts: Vec::new(),
            debug: None,
            consts: Map::default(),
        }
    }
    /// Starts another function in the buffers of this one, which must be empty: new, or left by [`Func::take`].
    pub fn restart(&mut self, ctx: &Ctx, sym: Sym, sig: SigId) {
        debug_assert!(self.insts.is_empty() && self.consts.is_empty());
        let params = &ctx.get_sig(sig).params;
        (self.sym, self.sig, self.nparams) = (sym, sig, params.len() as u32);
        self.insts.extend(params.iter().enumerate().map(|(i, &t)| Inst::new(Op::Param, t, i as u32, 0, 0)));
        self.links.resize(params.len(), UNPLACED);
    }
    /// Moves the function out, in vectors of about the right size, and keeps the buffers here for the next one: readers build
    /// every function in memory that is already in the cache, and leave no hole.
    pub fn take(&mut self) -> Func {
        fn out<T: Copy>(v: &mut Vec<T>, spare: usize) -> Vec<T> {
            let mut o = Vec::with_capacity(v.len() + spare);
            o.extend_from_slice(v);
            v.clear();
            o
        }
        // Passes always add a few constants and instructions.
        let spare = self.insts.len() / 8 + 4;
        Func {
            sym: self.sym,
            sig: self.sig,
            attrs: std::mem::take(&mut self.attrs),
            insts: out(&mut self.insts, spare),
            links: out(&mut self.links, spare),
            extra: out(&mut self.extra, 0),
            blocks: out(&mut self.blocks, 0),
            layout: out(&mut self.layout, 0),
            nparams: self.nparams,
            personality: self.personality.take(),
            asms: std::mem::take(&mut self.asms),
            addr_taken: std::mem::take(&mut self.addr_taken),
            alias: out(&mut self.alias, 0),
            nscopes: std::mem::take(&mut self.nscopes),
            entry_count: self.entry_count.take(),
            counts: std::mem::take(&mut self.counts),
            debug: self.debug.take(),
            consts: std::mem::take(&mut self.consts),
        }
    }
    #[inline]
    pub fn entry(&self) -> Block {
        self.layout[0]
    }
    #[inline]
    pub fn inst(&self, v: Val) -> &Inst {
        &self.insts[v.0 as usize]
    }
    #[inline]
    pub fn inst_mut(&mut self, v: Val) -> &mut Inst {
        &mut self.insts[v.0 as usize]
    }
    #[inline]
    pub fn op(&self, v: Val) -> Op {
        self.insts[v.0 as usize].op
    }
    #[inline]
    pub fn ty(&self, v: Val) -> Ty {
        self.insts[v.0 as usize].ty
    }
    #[inline]
    pub fn block_of(&self, v: Val) -> Block {
        self.links[v.0 as usize].block
    }
    #[inline]
    pub fn next(&self, v: Val) -> Val {
        self.links[v.0 as usize].next
    }
    #[inline]
    pub fn prev(&self, v: Val) -> Val {
        self.links[v.0 as usize].prev
    }
    #[inline]
    pub fn first(&self, b: Block) -> Val {
        self.blocks[b.0 as usize].first
    }
    /// The terminator of a complete block.
    #[inline]
    pub fn term(&self, b: Block) -> Val {
        self.blocks[b.0 as usize].last
    }
    pub fn params(&self) -> impl Iterator<Item = Val> + use<> {
        (0..self.nparams).map(Val)
    }
    /// The instructions of a block, in order. The current one may be removed or replaced only through
    /// [`Func::next`]-style loops, as this borrows the function.
    #[inline]
    pub fn block_insts(&self, b: Block) -> impl Iterator<Item = Val> + '_ {
        let mut v = self.first(b);
        std::iter::from_fn(move || {
            if v.is_none() {
                return None;
            }
            let r = v;
            v = self.next(v);
            Some(r)
        })
    }

    // ---- building ----

    /// A new block, not in the layout yet.
    pub fn new_block(&mut self) -> Block {
        self.blocks.push(BlockData { first: Val::NONE, last: Val::NONE });
        Block(self.blocks.len() as u32 - 1)
    }
    /// A new block at the end of the layout.
    pub fn add_block(&mut self) -> Block {
        let b = self.new_block();
        self.layout.push(b);
        b
    }
    /// Adds an instruction that belongs to no block yet.
    #[inline]
    pub fn detached(&mut self, i: Inst) -> Val {
        self.insts.push(i);
        self.links.push(UNPLACED);
        Val(self.insts.len() as u32 - 1)
    }
    /// Puts an unplaced instruction at the end of a block.
    #[inline]
    pub fn place_last(&mut self, b: Block, v: Val) {
        let last = std::mem::replace(&mut self.blocks[b.ix()].last, v);
        self.links[v.ix()] = Link { prev: last, next: Val::NONE, block: b };
        if last.is_none() {
            self.blocks[b.ix()].first = v;
        } else {
            self.links[last.ix()].next = v;
        }
    }
    /// Puts an unplaced instruction right before another one.
    #[inline]
    pub fn place_before(&mut self, at: Val, v: Val) {
        let Link { prev, block, .. } = self.links[at.ix()];
        self.links[v.ix()] = Link { prev, next: at, block };
        self.links[at.ix()].prev = v;
        if prev.is_none() {
            self.blocks[block.ix()].first = v;
        } else {
            self.links[prev.ix()].next = v;
        }
    }
    /// Puts an unplaced instruction right after another one.
    pub fn place_after(&mut self, at: Val, v: Val) {
        let Link { next, block, .. } = self.links[at.ix()];
        if next.is_none() { self.place_last(block, v) } else { self.place_before(next, v) }
    }
    /// Appends an instruction to a block.
    #[inline]
    pub fn push(&mut self, b: Block, i: Inst) -> Val {
        let v = self.detached(i);
        self.place_last(b, v);
        v
    }
    #[inline]
    pub fn insert_before(&mut self, at: Val, i: Inst) -> Val {
        let v = self.detached(i);
        self.place_before(at, v);
        v
    }
    pub fn insert_after(&mut self, at: Val, i: Inst) -> Val {
        let v = self.detached(i);
        self.place_after(at, v);
        v
    }
    /// First instruction of a block that is neither a phi nor a landing pad: where new code can go.
    pub fn first_non_phi(&self, b: Block) -> Val {
        let mut v = self.first(b);
        while matches!(self.op(v), Op::Phi | Op::LandingPad) {
            v = self.next(v);
        }
        v
    }
    /// Takes an instruction out of its block; it keeps its content and can be placed elsewhere.
    #[inline]
    pub fn unlink(&mut self, v: Val) {
        let Link { prev, next, block } = std::mem::replace(&mut self.links[v.ix()], UNPLACED);
        if prev.is_none() {
            self.blocks[block.ix()].first = next;
        } else {
            self.links[prev.ix()].next = next;
        }
        if next.is_none() {
            self.blocks[block.ix()].last = prev;
        } else {
            self.links[next.ix()].prev = prev;
        }
    }
    /// Unlinks an instruction and turns it into a Nop. Its uses, if any, must go too.
    #[inline]
    pub fn remove(&mut self, v: Val) {
        self.unlink(v);
        self.insts[v.ix()] = Inst::NOP;
    }
    /// Moves an instruction right before another one.
    pub fn move_before(&mut self, at: Val, v: Val) {
        self.unlink(v);
        self.place_before(at, v);
    }
    /// Splits a block before `at`: it and what follows move to a new block (not in the layout, no branch added). Phis of the
    /// successors still name the old block: see [`Func::rename_phi_pred`].
    pub fn split_block(&mut self, at: Val) -> Block {
        let Link { prev, block, .. } = self.links[at.ix()];
        let new = self.new_block();
        self.blocks[new.ix()] = BlockData { first: at, last: self.blocks[block.ix()].last };
        self.blocks[block.ix()].last = prev;
        if prev.is_none() {
            self.blocks[block.ix()].first = Val::NONE;
        } else {
            self.links[prev.ix()].next = Val::NONE;
        }
        self.links[at.ix()].prev = Val::NONE;
        let mut v = at;
        while v.is_some() {
            self.links[v.ix()].block = new;
            v = self.links[v.ix()].next;
        }
        new
    }

    // ---- constants ----

    /// Makes room for that many interned constants more.
    pub fn reserve_consts(&mut self, n: usize) {
        self.consts.reserve(n);
    }
    fn intern(&mut self, i: Inst) -> Val {
        let key = ConstKey { op: i.op, ty: i.ty, a: i.a, b: i.b, c: i.c };
        if let Some(&v) = self.consts.get(&key) {
            return v;
        }
        let v = self.detached(i);
        self.consts.insert(key, v);
        v
    }
    /// An integer of 64 bits or less, or a constant pointer. Extra high bits are dropped.
    pub fn iconst(&mut self, ty: Ty, v: u64) -> Val {
        let bits = ty.bits();
        debug_assert!(ty.is_int_or_ptr() && bits <= 64);
        let v = trunc(v, bits);
        self.intern(Inst::new(Op::IConst, ty, v as u32, (v >> 32) as u32, 0))
    }
    /// A scalar float given by its bits (f16, bf16, f32, f64).
    pub fn fconst(&mut self, ty: Ty, bits: u64) -> Val {
        debug_assert!(ty.is_float() && ty.bits() <= 64);
        self.intern(Inst::new(Op::FConst, ty, bits as u32, (bits >> 32) as u32, 0))
    }
    /// Any constant without symbols, from its bytes in memory (little-endian, `ty.store_bytes()` long).
    pub fn wconst(&mut self, ty: Ty, bytes: &[u8]) -> Val {
        debug_assert_eq!(bytes.len(), ty.store_bytes() as usize);
        if !ty.is_vec() && ty.bits() <= 64 {
            let mut w = [0; 8];
            w[..bytes.len()].copy_from_slice(bytes);
            let w = u64::from_le_bytes(w);
            return if ty.is_float() { self.fconst(ty, w) } else { self.iconst(ty, w) };
        }
        if bytes.iter().all(|&b| b == 0) {
            return self.zero(ty);
        }
        let off = self.extra.len() as u32;
        self.extra.extend(bytes.chunks(4).map(|c| {
            let mut w = [0; 4];
            w[..c.len()].copy_from_slice(c);
            u32::from_le_bytes(w)
        }));
        self.detached(Inst::new(Op::WConst, ty, off, self.extra.len() as u32 - off, 0))
    }
    /// The bytes of an IConst, FConst, WConst or Zero scalar or vector, `ty.store_bytes()` long.
    pub fn const_bytes(&self, v: Val) -> Option<Vec<u8>> {
        let i = self.inst(v);
        let n = i.ty.store_bytes() as usize;
        let mut out = match i.op {
            Op::IConst | Op::FConst => i.imm().to_le_bytes().to_vec(),
            Op::WConst => self.extra[i.a as usize..][..i.b as usize].iter().flat_map(|w| w.to_le_bytes()).collect(),
            Op::Zero if !i.ty.is_agg() => vec![0; n],
            _ => return None,
        };
        out.truncate(n);
        Some(out)
    }
    /// Zero of any type.
    pub fn zero(&mut self, ty: Ty) -> Val {
        if ty.is_int_or_ptr() && ty.bits() <= 64 {
            self.iconst(ty, 0)
        } else if ty.is_float() && ty.bits() <= 64 {
            self.fconst(ty, 0)
        } else {
            self.intern(Inst::new(Op::Zero, ty, 0, 0, 0))
        }
    }
    pub fn undef(&mut self, ty: Ty) -> Val {
        self.intern(Inst::new(Op::Undef, ty, 0, 0, 0))
    }
    pub fn poison(&mut self, ty: Ty) -> Val {
        self.intern(Inst::new(Op::Poison, ty, 0, 0, 0))
    }
    pub fn sym_addr(&mut self, s: Sym, off: i64) -> Val {
        self.intern(Inst::new(Op::SymAddr, Ty::PTR, s.0, off as u32, (off as u64 >> 32) as u32))
    }
    pub fn block_addr(&mut self, f: Sym, b: Block) -> Val {
        self.intern(Inst::new(Op::BlockAddr, Ty::PTR, f.0, b.0, 0))
    }
    /// An aggregate or vector of constants.
    pub fn agg_const(&mut self, ty: Ty, fields: &[Val]) -> Val {
        let a = self.add_extra_vals(fields);
        self.detached(Inst::new(Op::AggConst, ty, a, fields.len() as u32, 0))
    }
    /// The value of an IConst.
    #[inline]
    pub fn as_iconst(&self, v: Val) -> Option<u64> {
        let i = self.inst(v);
        (i.op == Op::IConst).then(|| i.imm())
    }
    /// The value of an IConst, sign-extended from its width.
    #[inline]
    pub fn as_sconst(&self, v: Val) -> Option<i64> {
        let i = self.inst(v);
        (i.op == Op::IConst).then(|| sext(i.imm(), i.ty.bits()))
    }

    // ---- operands in the side array ----

    pub fn add_extra(&mut self, words: &[u32]) -> u32 {
        let off = self.extra.len() as u32;
        self.extra.extend_from_slice(words);
        off
    }
    pub fn add_extra_vals(&mut self, vals: &[Val]) -> u32 {
        let off = self.extra.len() as u32;
        self.extra.extend(vals.iter().map(|v| v.0));
        off
    }
    /// `n` values stored at `off`.
    #[inline]
    pub fn extra_vals(&self, off: u32, n: u32) -> &[Val] {
        let s = &self.extra[off as usize..(off + n) as usize];
        // SAFETY: Val is a transparent u32.
        unsafe { std::slice::from_raw_parts(s.as_ptr().cast(), s.len()) }
    }
    /// The arguments of a Call, Invoke, Asm or Intrin.
    #[inline]
    pub fn args(&self, v: Val) -> &[Val] {
        let i = self.inst(v);
        self.extra_vals(i.a + matches!(i.op, Op::Call | Op::Invoke) as u32, i.b)
    }
    /// The callee of a Call or Invoke.
    #[inline]
    pub fn callee(&self, v: Val) -> Val {
        Val(self.extra[self.inst(v).a as usize])
    }
    /// The function a Call or Invoke names directly.
    #[inline]
    pub fn callee_sym(&self, v: Val) -> Option<Sym> {
        let i = self.inst(self.callee(v));
        (i.op == Op::SymAddr && i.sym_off() == 0).then_some(Sym(i.a))
    }
    pub fn phi(&mut self, ty: Ty, pairs: &[(Val, Block)]) -> Inst {
        let off = self.extra.len() as u32;
        self.extra.extend(pairs.iter().flat_map(|&(v, b)| [v.0, b.0]));
        Inst::new(Op::Phi, ty, off, pairs.len() as u32, 0)
    }
    pub fn phi_pairs(&self, v: Val) -> impl ExactSizeIterator<Item = (Val, Block)> + '_ {
        self.phi_pairs_of(self.inst(v))
    }
    /// As [`Func::phi_pairs`], for a phi that may not be in `insts`.
    pub fn phi_pairs_of(&self, i: &Inst) -> impl ExactSizeIterator<Item = (Val, Block)> + '_ {
        self.extra[i.a as usize..(i.a + 2 * i.b) as usize].chunks_exact(2).map(|p| (Val(p[0]), Block(p[1])))
    }
    /// The value a phi takes when coming from `pred`.
    pub fn phi_from(&self, v: Val, pred: Block) -> Option<Val> {
        self.phi_pairs(v).find(|p| p.1 == pred).map(|p| p.0)
    }
    /// In the phis of `b`, entries coming from `old` now come from `new`.
    pub fn rename_phi_pred(&mut self, b: Block, old: Block, new: Block) {
        let mut v = self.first(b);
        while v.is_some() && self.op(v) == Op::Phi {
            let (a, n) = (self.inst(v).a as usize, self.inst(v).b as usize);
            for p in self.extra[a..a + 2 * n].chunks_exact_mut(2) {
                if p[1] == old.0 {
                    p[1] = new.0;
                }
            }
            v = self.next(v);
        }
    }
    /// In the phis of `b`, drops one entry (`all`: every entry) coming from `pred`: call it when removing an edge.
    pub fn remove_phi_pred(&mut self, b: Block, pred: Block, all: bool) {
        let mut v = self.first(b);
        while v.is_some() && self.op(v) == Op::Phi {
            let (a, n) = (self.inst(v).a as usize, self.inst(v).b as usize);
            let mut kept = 0;
            let mut dropped = false;
            for i in 0..n {
                let p = [self.extra[a + 2 * i], self.extra[a + 2 * i + 1]];
                if p[1] == pred.0 && (all || !dropped) {
                    dropped = true;
                    continue;
                }
                self.extra[a + 2 * kept..][..2].copy_from_slice(&p);
                kept += 1;
            }
            self.insts[v.ix()].b = kept as u32;
            v = self.next(v);
        }
    }
    /// The cases of a Switch: (value, block).
    pub fn switch_cases(&self, v: Val) -> impl ExactSizeIterator<Item = (u64, Block)> + '_ {
        let i = self.inst(v);
        let at = i.c as usize + 1;
        self.extra[at..at + 3 * i.b as usize]
            .chunks_exact(3)
            .map(|c| (c[0] as u64 | (c[1] as u64) << 32, Block(c[2])))
    }
    pub fn switch_default(&self, v: Val) -> Block {
        Block(self.extra[self.inst(v).c as usize])
    }
    pub fn switch(&mut self, on: Val, default: Block, cases: &[(u64, Block)]) -> Inst {
        let off = self.add_extra(&[default.0]);
        self.extra.extend(cases.iter().flat_map(|&(v, b)| [v as u32, (v >> 32) as u32, b.0]));
        Inst::new(Op::Switch, Ty::VOID, on.0, cases.len() as u32, off)
    }

    // ---- walking operands ----

    /// Calls `f` with every value operand of an instruction (phi inputs included, blocks excluded).
    #[inline]
    pub fn each_operand(&self, v: Val, mut f: impl FnMut(Val)) {
        let i = self.insts[v.ix()];
        use Op::*;
        match i.op {
            Nop | Param | IConst | FConst | WConst | Zero | Undef | Poison | SymAddr | BlockAddr | Fence | Br
            | Unreachable => {}
            Add | Sub | Mul | UDiv | SDiv | URem | SRem | Shl | LShr | AShr | And | Or | Xor | FAdd | FSub | FMul | FDiv
            | FRem | ICmp | FCmp | Store | AtomicRmw | InsertValue | ExtractElt | Shuffle => {
                f(i.va());
                f(i.vb());
            }
            Select | CmpXchg | MemCpy | MemMove | MemSet | InsertElt => {
                f(i.va());
                f(i.vb());
                f(i.vc());
            }
            FNeg | Freeze | Trunc | ZExt | SExt | FpToUi | FpToSi | UiToFp | SiToFp | FpTrunc | FpExt | PtrToInt | IntToPtr
            | BitCast | Load | ExtractValue | VaArg | CondBr | Switch | IndirectBr | Resume => f(i.va()),
            Alloca => {
                if i.flags.has(Fl::DYNAMIC) {
                    f(i.vb());
                }
            }
            Gep => {
                f(i.va());
                if i.vb().is_some() {
                    f(i.vb());
                }
            }
            Ret => {
                if i.va().is_some() {
                    f(i.va());
                }
            }
            AggConst | Asm | Intrin => self.extra_vals(i.a, i.b).iter().for_each(|&v| f(v)),
            Call | Invoke => self.extra_vals(i.a, i.b + 1).iter().for_each(|&v| f(v)),
            Phi | LandingPad => {
                let step = (i.op == LandingPad) as usize;
                self.extra[i.a as usize..(i.a + 2 * i.b) as usize].chunks_exact(2).for_each(|p| f(Val(p[step])));
            }
        }
    }
    /// Replaces every value operand by what `f` returns.
    #[inline]
    pub fn map_operands(&mut self, v: Val, mut f: impl FnMut(Val) -> Val) {
        let i = &mut self.insts[v.ix()];
        use Op::*;
        match i.op {
            Nop | Param | IConst | FConst | WConst | Zero | Undef | Poison | SymAddr | BlockAddr | Fence | Br
            | Unreachable => {}
            Add | Sub | Mul | UDiv | SDiv | URem | SRem | Shl | LShr | AShr | And | Or | Xor | FAdd | FSub | FMul | FDiv
            | FRem | ICmp | FCmp | Store | AtomicRmw | InsertValue | ExtractElt | Shuffle => {
                i.a = f(Val(i.a)).0;
                i.b = f(Val(i.b)).0;
            }
            Select | CmpXchg | MemCpy | MemMove | MemSet | InsertElt => {
                i.a = f(Val(i.a)).0;
                i.b = f(Val(i.b)).0;
                i.c = f(Val(i.c)).0;
            }
            FNeg | Freeze | Trunc | ZExt | SExt | FpToUi | FpToSi | UiToFp | SiToFp | FpTrunc | FpExt | PtrToInt | IntToPtr
            | BitCast | Load | ExtractValue | VaArg | CondBr | Switch | IndirectBr | Resume => i.a = f(Val(i.a)).0,
            Alloca => {
                if i.flags.has(Fl::DYNAMIC) {
                    i.b = f(Val(i.b)).0;
                }
            }
            Gep => {
                i.a = f(Val(i.a)).0;
                if i.b != u32::MAX {
                    i.b = f(Val(i.b)).0;
                }
            }
            Ret => {
                if i.a != u32::MAX {
                    i.a = f(Val(i.a)).0;
                }
            }
            AggConst | Asm | Intrin | Call | Invoke => {
                let n = i.b + matches!(i.op, Call | Invoke) as u32;
                for w in &mut self.extra[i.a as usize..(i.a + n) as usize] {
                    *w = f(Val(*w)).0;
                }
            }
            Phi | LandingPad => {
                let step = (i.op == LandingPad) as usize;
                for p in self.extra[i.a as usize..(i.a + 2 * i.b) as usize].chunks_exact_mut(2) {
                    p[step] = f(Val(p[step])).0;
                }
            }
        }
    }
    /// Calls `f` with the target of every outgoing edge of a terminator, duplicates included.
    #[inline]
    pub fn each_succ(&self, term: Val, mut f: impl FnMut(Block)) {
        let i = self.insts[term.ix()];
        match i.op {
            Op::Br => f(Block(i.a)),
            Op::CondBr => {
                f(Block(i.b));
                f(Block(i.c));
            }
            Op::Switch => {
                f(self.switch_default(term));
                self.switch_cases(term).for_each(|c| f(c.1));
            }
            Op::IndirectBr => self.extra[i.c as usize..(i.c + i.b) as usize].iter().for_each(|&b| f(Block(b))),
            Op::Invoke => self.invoke_targets(term).into_iter().for_each(f),
            _ => {}
        }
    }
    /// Normal and unwind destinations.
    pub fn invoke_targets(&self, v: Val) -> [Block; 2] {
        let i = self.inst(v);
        let at = (i.a + 1 + i.b) as usize;
        [Block(self.extra[at]), Block(self.extra[at + 1])]
    }
    /// Replaces the target of every outgoing edge.
    pub fn map_succs(&mut self, term: Val, mut f: impl FnMut(Block) -> Block) {
        let i = &mut self.insts[term.ix()];
        match i.op {
            Op::Br => i.a = f(Block(i.a)).0,
            Op::CondBr => {
                i.b = f(Block(i.b)).0;
                i.c = f(Block(i.c)).0;
            }
            Op::Switch => {
                let at = i.c as usize;
                self.extra[at] = f(Block(self.extra[at])).0;
                for c in self.extra[at + 1..at + 1 + 3 * i.b as usize].chunks_exact_mut(3) {
                    c[2] = f(Block(c[2])).0;
                }
            }
            Op::IndirectBr => {
                for b in &mut self.extra[i.c as usize..(i.c + i.b) as usize] {
                    *b = f(Block(*b)).0;
                }
            }
            Op::Invoke => {
                let at = (i.a + 1 + i.b) as usize;
                for b in &mut self.extra[at..at + 2] {
                    *b = f(Block(*b)).0;
                }
            }
            _ => {}
        }
    }

    // ---- properties ----

    /// Can two memory accesses (Load or Store) overlap, as far as their alias information tells?
    pub fn alias_info_may_overlap(&self, ctx: &Ctx, x: Val, y: Val) -> bool {
        let (x, y) = (self.inst(x).c, self.inst(y).c);
        if x == 0 || y == 0 {
            return true;
        }
        let (x, y) = (self.alias[x as usize - 1], self.alias[y as usize - 1]);
        let apart = |s: u64, n: u64| s != 0 && s & !n == 0;
        !apart(x.scopes, y.noalias) && !apart(y.scopes, x.noalias) && ctx.tbaa_may_alias(x.tbaa, y.tbaa)
    }
    /// Gives back the scopes that keep no two accesses apart any more: there are 64 for a function. True if some were.
    pub fn tidy_scopes(&mut self) -> bool {
        let mut used = vec![false; self.alias.len()];
        for i in &self.insts {
            if matches!(i.op, Op::Load | Op::Store) && i.c != 0 {
                used[i.c as usize - 1] = true;
            }
        }
        let each = |a: &[Alias], pick: fn(&Alias) -> u64| a.iter().zip(&used).filter(|x| *x.1).fold(0, |m, x| m | pick(x.0));
        let avoided = each(&self.alias, |a| a.noalias);
        // An access that is in a scope nobody avoids is never apart from another one.
        for a in &mut self.alias {
            if a.scopes & !avoided != 0 {
                a.scopes = 0;
            }
        }
        let keep = avoided & each(&self.alias, |a| a.scopes);
        if keep.count_ones() >= self.nscopes as u32 {
            return false;
        }
        let pack = |m: u64| {
            let (mut out, mut left, mut n) = (0, keep, 0);
            while left != 0 {
                let bit = left.isolate_lowest_one();
                left ^= bit;
                out |= ((m & bit != 0) as u64) << n;
                n += 1;
            }
            out
        };
        for a in &mut self.alias {
            (a.scopes, a.noalias) = (pack(a.scopes), pack(a.noalias));
        }
        for v in (0..self.insts.len()).map(|n| Val(n as u32)) {
            let i = self.insts[v.ix()];
            if i.op == Op::Intrin && i.sub == crate::Intrinsic::NoAliasScope as u16 && self.block_of(v) != Block::NONE {
                match pack(self.as_iconst(self.args(v)[0]).unwrap_or(0)) {
                    0 => self.remove(v),
                    m => {
                        let k = self.iconst(Ty::I64, m);
                        self.extra[i.a as usize] = k.0;
                    }
                }
            }
        }
        self.nscopes = keep.count_ones() as u8;
        true
    }

    /// Records the profiled count of a block.
    pub fn set_count(&mut self, b: Block, n: u64) {
        if !self.counts.is_empty() {
            self.counts.resize(self.blocks.len(), 0);
            self.counts[b.ix()] = n;
        }
    }

    /// Can this instruction be deleted when nothing uses it?
    pub fn is_removable(&self, v: Val) -> bool {
        let i = self.inst(v);
        match i.op {
            op if op.is_pure() => true,
            Op::Load => !i.flags.has(Fl::VOLATILE) && i.mem().order <= Order::Monotonic,
            Op::Alloca | Op::Phi | Op::Nop | Op::LandingPad => i.op != Op::LandingPad,
            Op::Call => {
                let a = i.call_attrs();
                a.any(FnAttr::READNONE | FnAttr::READONLY) && a.has(FnAttr::NOUNWIND | FnAttr::WILLRETURN)
            }
            Op::Intrin => crate::Intrinsic::from(i.sub).is_removable(),
            // Without `sideeffect`, assembly can still write memory: only what the call says rules it out.
            Op::Asm => !self.asms[i.c as usize].side_effect && i.call_attrs().any(FnAttr::READNONE | FnAttr::READONLY),
            _ => false,
        }
    }
    /// Can this instruction run where it would not have run, without changing what the program does? Loads: false, as it
    /// depends on the pointer.
    pub fn can_speculate(&self, v: Val) -> bool {
        let i = self.inst(v);
        match i.op {
            Op::UDiv | Op::URem => self.as_iconst(i.vb()).is_some_and(|d| d != 0),
            Op::SDiv | Op::SRem => self.as_sconst(i.vb()).is_some_and(|d| d != 0 && d != -1),
            Op::Intrin => crate::Intrinsic::from(i.sub).is_pure(),
            op => op.is_pure(),
        }
    }
    /// How many times each value is used by placed instructions. Constants used only by an AggConst count too.
    pub fn use_counts(&self) -> Vec<u32> {
        let mut n = vec![0u32; self.insts.len()];
        for &b in &self.layout {
            let mut v = self.first(b);
            while v.is_some() {
                self.each_operand(v, |o| n[o.ix()] += 1);
                v = self.next(v);
            }
        }
        for i in 0..self.insts.len() {
            if self.insts[i].op == Op::AggConst {
                self.each_operand(Val(i as u32), |o| n[o.ix()] += 1);
            }
        }
        n
    }
    /// Rebuilds the table of interned constants after `insts` was changed wholesale.
    pub fn rebuild_consts(&mut self) {
        self.consts.clear();
        for (n, i) in self.insts.iter().enumerate() {
            if i.op.is_const() && !matches!(i.op, Op::WConst | Op::AggConst) {
                let key = ConstKey { op: i.op, ty: i.ty, a: i.a, b: i.b, c: i.c };
                self.consts.entry(key).or_insert(Val(n as u32));
            }
        }
    }
}
