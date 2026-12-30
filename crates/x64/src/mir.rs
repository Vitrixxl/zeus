//! Machine IR: flat arrays of 32-byte x86 instructions on virtual registers, grouped in blocks.
//!
//! Every value has one definition until spilling adds reloads. Two-address instructions keep their three operands (`d = a op b`)
//! to the very end: the emitter adds the copy when the allocator could not put `d` and `a` together.
use zeus_ir::{Block, FnAttr, flags};
use zeus_obj::{Cc, MemKind, Size, V, vec::VFl};

/// A register operand: physical (0 to 15 integer, 16 to 31 vector), virtual, or one of the places a memory operand starts from.
#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
#[repr(transparent)]
pub struct R(pub u32);

const VIRT: u32 = 64;
const SLOTREF: u32 = 0x8000_0000;
const REMREF: u32 = 0xA000_0000;
const SYMREF: u32 = 0xC000_0000;

impl R {
    pub const NONE: R = R(u32::MAX);
    /// Static allocas; the displacement is the offset in their area.
    pub const FRAME: R = R(u32::MAX - 1);
    /// Spill slots; the displacement is the virtual register, then (once allocated) an offset in their area.
    pub const SLOT: R = R(u32::MAX - 2);
    /// Outgoing stack arguments.
    pub const ARGS: R = R(u32::MAX - 3);
    /// Incoming stack arguments (0 is right above the return address).
    pub const INARG: R = R(u32::MAX - 4);
    /// `fs:`
    pub const FS: R = R(u32::MAX - 5);

    pub const fn phys(n: u8) -> R {
        R(n as u32)
    }
    pub const fn virt(n: u32) -> R {
        R(n + VIRT)
    }
    /// In a parallel copy: the spill slot of virtual register `n`.
    pub const fn slot_of(v: usize) -> R {
        R(SLOTREF | v as u32)
    }
    /// In a parallel copy or a phi input: the value that [`MFunc::remat`]`[n]` makes.
    pub const fn remat(n: u32) -> R {
        R(REMREF | n)
    }
    #[inline]
    pub const fn as_slot(self) -> Option<usize> {
        if self.0 >= SLOTREF && self.0 < REMREF { Some((self.0 & !SLOTREF) as usize) } else { None }
    }
    #[inline]
    pub const fn as_remat(self) -> Option<usize> {
        if self.0 >= REMREF && self.0 < SYMREF { Some((self.0 & !REMREF) as usize) } else { None }
    }
    /// Index part of a memory operand that names entry `n` of [`MFunc::syms`].
    pub const fn sym(n: u32) -> R {
        R(SYMREF | n)
    }
    #[inline]
    pub const fn is_none(self) -> bool {
        self.0 == u32::MAX
    }
    #[inline]
    pub const fn is_some(self) -> bool {
        self.0 != u32::MAX
    }
    #[inline]
    pub const fn is_v(self) -> bool {
        self.0 >= VIRT && self.0 < SLOTREF
    }
    #[inline]
    pub const fn is_p(self) -> bool {
        self.0 < 32
    }
    #[inline]
    pub const fn as_sym(self) -> Option<u32> {
        if self.0 >= SYMREF && self.0 < 0xFFFF_0000 { Some(self.0 & !SYMREF) } else { None }
    }
    /// Index of a virtual register.
    #[inline]
    pub const fn v(self) -> usize {
        (self.0 - VIRT) as usize
    }
    /// Bit of a physical register in a [`Mask`].
    #[inline]
    pub const fn bit(self) -> Mask {
        1 << self.0
    }
}

impl std::fmt::Debug for R {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match *self {
            R::NONE => f.write_str("-"),
            R::FRAME => f.write_str("frame"),
            R::SLOT => f.write_str("slot"),
            R::ARGS => f.write_str("args"),
            R::INARG => f.write_str("inarg"),
            R::FS => f.write_str("fs"),
            r if r.is_p() => write!(f, "{:?}", zeus_obj::Reg(r.0 as u8)),
            r if r.is_v() => write!(f, "v{}", r.v()),
            r => match (r.as_sym(), r.as_slot(), r.as_remat()) {
                (Some(n), ..) => write!(f, "sym{n}"),
                (_, Some(n), _) => write!(f, "slot(v{n})"),
                (.., Some(n)) => write!(f, "remat{n}"),
                _ => write!(f, "?{:x}", r.0),
            },
        }
    }
}

/// A set of physical registers: integer ones in the low half, vector ones in the high half.
pub type Mask = u32;
pub const GPRS: Mask = 0x0000_ffff;
pub const XMMS: Mask = 0xffff_0000;
/// rbx, rbp, r12 to r15: what a function of the C convention gives back as it was. (For the function being compiled: `MFunc::kept`.)
pub const CALLEE_SAVED: Mask = 1 << 3 | 1 << 5 | 0xf000;

/// rdi, rsi, rdx, rcx, r8, r9
pub const ARG_GPRS: Mask = 1 << 7 | 1 << 6 | 1 << 2 | 1 << 1 | 1 << 8 | 1 << 9;
/// xmm0 to xmm7
pub const ARG_XMMS: Mask = 0x00ff_0000;

/// What an instruction does. Below 256: integer and control instructions, the constants here. Above: a [`Shape`] and a [`V`].
#[derive(Copy, Clone, PartialEq, Eq, Hash)]
#[repr(transparent)]
pub struct O(pub u16);

flags! {
    /// Facts about an integer operation.
    OFl: u16 {
        /// `d` must be `a` in the end.
        TIED = 0,
        /// `a` and `b` can be exchanged.
        COMM = 1,
        /// Destroys the flags.
        SETS = 2,
        /// Needs the flags of the instruction before.
        READS = 3,
        /// The memory operand is written (also read, but for plain stores).
        STORES = 4,
        /// Its memory operand is an address only.
        LEA = 5,
        /// Leaves the block, never to come back.
        END = 6,
        /// Uses, sets or destroys registers that are not among its operands: see [`MFunc::implicit`].
        IMPL = 7,
    }
}

macro_rules! ops {
    ($($(#[$m:meta])* $n:ident $f:expr;)*) => {
        #[allow(non_camel_case_types, clippy::upper_case_acronyms)]
        #[repr(u8)]
        enum N { $($n),* }
        impl O { $($(#[$m])* pub const $n: O = O(N::$n as u16);)* }
        const NAMES: &[&str] = &[$(stringify!($n)),*];
        const FLAGS: &[OFl] = &[$(OFl($f)),*];
    };
}
const T: u16 = OFl::TIED.0;
const C: u16 = OFl::COMM.0;
const F: u16 = OFl::SETS.0;
const FR: u16 = OFl::READS.0;
const ST: u16 = OFl::STORES.0;
const LE: u16 = OFl::LEA.0;
const E: u16 = OFl::END.0;
const IM: u16 = OFl::IMPL.0;

// `src` is `b`, the memory operand (MEM) or the immediate (IMM). Sizes are [`MInst::sz`]; `d` of a 32-bit one has its top half clear.
ops! {
    /// Holds a place in an empty block.
    NOP 0;
    /// d = whatever is there
    UNDEF 0;
    /// d = a. The size says how much matters; vector registers: whole.
    COPY 0;
    /// d = [`MInst::imm64`]. The size is D when the top half is zero.
    MOVI 0;
    /// d = 0, once it is known that nobody reads the flags
    ZERO F;
    /// Vector register d = 0, or all ones
    VZERO 0;
    VONES 0;
    /// d = address
    LEA LE;
    /// d = memory (size D or Q)
    LD 0;
    /// d = src of size `sz`, zero-extended to 64 bits
    MOVZX 0;
    /// d = src of size `sz`, sign-extended to `sz2`
    MOVSX 0;
    /// memory = a, or the immediate
    ST ST;
    ADD T|C|F;
    OR T|C|F;
    ADC T|C|F|FR;
    SBB T|F|FR;
    AND T|C|F;
    SUB T|F;
    XOR T|C|F;
    /// flags of a - src
    CMP F;
    /// flags of a & src
    TEST C|F;
    /// flags of memory - (a or the immediate)
    CMPM F;
    /// memory op= a, or the immediate
    ADDM F|ST;
    ORM F|ST;
    ADCM F|ST|FR;
    SBBM F|ST|FR;
    ANDM F|ST;
    SUBM F|ST;
    XORM F|ST;
    IMUL T|C|F;
    /// d = src * imm (src: a or the memory operand)
    IMULI F;
    /// d = a shifted by the immediate, or by cl (then b is rcx)
    ROL T|F;
    ROR T|F;
    SHL T|F;
    SHR T|F;
    SAR T|F;
    /// memory shifted by the immediate, or by cl
    ROLM F|ST;
    RORM F|ST;
    SHLM F|ST;
    SHRM F|ST;
    SARM F|ST;
    /// d = (a or memory) shifted by b
    SHLX 0;
    SHRX 0;
    SARX 0;
    /// d = (a or memory) rotated by imm
    RORX 0;
    /// d = a shifted, filled from b, by the immediate, or by cl (then idx is rcx)
    SHLD T|F;
    SHRD T|F;
    NEG T|F;
    NOT T;
    NEGM F|ST;
    NOTM ST;
    /// rdx:rax = rax * src
    MULW F|IM;
    IMULW F|IM;
    /// rdx:rax divided by src: quotient in rax, remainder in rdx
    DIV F|IM;
    IDIV F|IM;
    /// rdx = sign of rax
    CDQ IM;
    /// d = scan of src
    BSF F;
    BSR F;
    TZCNT F;
    LZCNT F;
    POPCNT F;
    BSWAP T;
    /// d = byte-swapped memory, and the reverse
    LDBE 0;
    STBE ST;
    /// carry = bit src of a
    BT F;
    BTS T|F;
    BTR T|F;
    BTC T|F;
    /// d = a (zero, or anything when only the low byte matters) with its low byte set to cc
    SETCC T|FR;
    /// memory byte = cc
    SETCCM FR|ST;
    /// d = cc ? src : a. Exchanging them inverts the condition.
    CMOV T|C|FR;
    /// d = !a & src
    ANDN F;
    BLSR F;
    BLSI F;
    BLSMSK F;
    PDEP 0;
    PEXT 0;
    /// d = (a or memory) op b
    BZHI F;
    BEXTR F;
    /// d = memory, memory = a
    XCHG T|ST;
    /// d = memory, memory += a
    XADD T|ST|F;
    /// if memory == rax then memory = b, else rax = memory
    CMPXCHG F|ST|IM;
    /// The same with rdx:rax and rcx:rbx.
    CMPXCHG16 F|ST|IM;
    CRC32 T;
    /// A lone instruction: `imm` is a [`zeus_obj::Fixed`].
    FIXED IM;
    /// `imm`: a [`zeus_obj::Prefetch`]
    PREFETCH LE;
    CLFLUSH LE;
    REPMOVS IM;
    REPSTOS IM;
    /// Parallel copy: `imm` pairs (to, from) of registers at `disp` in [`MFunc::extra`].
    PCOPY 0;
    /// `imm`: index in [`MFunc::calls`]. The target is a, the memory operand, or the symbol in idx without MEM.
    CALL F|IM;
    /// The same as the last thing the function does.
    TAILCALL F|E|IM;
    /// `disp`: mask of the registers with results.
    RET E|IM;
    /// Jump to src through a table: the targets are the successors.
    JMPR E;
    UD2 E;
    /// rsp -= a (rounded by the caller); d = rsp + the outgoing arguments
    DYNALLOC T|F;
    /// d = rsp; rsp = a
    GETSP 0;
    SETSP 0;
    /// d = address of the frame's return address slot (`imm` 0) or frame pointer (1)
    FRAMEADDR 0;
    /// Saves the registers that hold variadic arguments: `a` is al. `disp`: offset in the alloca area.
    VASAVE F|IM;
    /// `imm`: index in [`MFunc::asms`]
    ASM F|IM;
    /// Store of `a` in the slot of virtual register `disp`.
    SPILL ST;
    /// d = its slot
    RELOAD 0;
    /// x87: push memory (`imm`: [`X87Mem`]), pop to memory, or a list of operations (`imm`: index in [`MFunc::x87`]).
    X87LD 0;
    X87ST ST;
    X87OP 0;
    /// Sets eflags from the x87 comparison of st0 with st1, and pops both.
    X87CMP F;
    /// rax = address of thread-local symbol (general dynamic), clobbers as a call
    TLSGD F|IM;
    TLSLD F|IM;
    VZEROUPPER 0;
    /// Set up or undo the frame in the middle of the function.
    ENTER F;
    LEAVE F;
    /// Writes the address of block `imm` (an IR number) in memory, where a jump may come back with no register left: all of them are
    /// lost. The last instruction of its block.
    SJSET F|ST|IM;
    /// rbp = b, rsp = base, jump to a
    SJJMP E;
    /// Loads or stores mxcsr (`imm`)
    MXCSR 0;
    /// Only a label: `imm` is the number of a block whose address is taken.
    LABEL 0;
}

/// Operand layout of vector instructions (high bits of [`O`]).
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
#[repr(u8)]
pub enum Shape {
    /// d = a op src
    V3 = 1,
    /// d = a op src, imm
    V3I,
    /// d = op src
    V2,
    /// d = op src, imm
    V2I,
    /// memory (or d) = a
    Store,
    /// memory (or d) = op a, imm
    StoreI,
    /// d = a shifted by imm
    ShiftI,
    /// d = idx < 0 ? src : a (src is never memory)
    Blend,
    /// d (from a) = gathered [base + idx * scale], mask b destroyed
    Gather,
    /// memory = a where b < 0
    MaskStore,
    /// d = a op b op (base, or memory)
    Fma,
    /// flags of a op src
    Flags,
}

impl O {
    pub const fn v(s: Shape, v: V) -> O {
        O((s as u16) << 11 | v as u16)
    }
    #[inline]
    pub const fn is_vec(self) -> bool {
        self.0 >= 1 << 11
    }
    #[inline]
    pub fn shape(self) -> Shape {
        const ALL: [Shape; 13] = [
            Shape::V3,
            Shape::V3,
            Shape::V3I,
            Shape::V2,
            Shape::V2I,
            Shape::Store,
            Shape::StoreI,
            Shape::ShiftI,
            Shape::Blend,
            Shape::Gather,
            Shape::MaskStore,
            Shape::Fma,
            Shape::Flags,
        ];
        ALL[(self.0 >> 11) as usize]
    }
    #[inline]
    pub fn vop(self) -> V {
        V::ALL[(self.0 & 0x7ff) as usize]
    }
    #[inline]
    pub fn flags(self) -> OFl {
        if self.is_vec() {
            let base = match self.shape() {
                Shape::V3 | Shape::V3I | Shape::ShiftI | Shape::Blend | Shape::Gather | Shape::Fma => OFl::TIED,
                Shape::Store | Shape::StoreI | Shape::MaskStore => OFl::STORES,
                Shape::Flags => OFl::SETS,
                Shape::V2 | Shape::V2I => OFl::NONE,
            };
            if matches!(self.shape(), Shape::V3) && self.vop().row().flags.has(VFl::C) { base | OFl::COMM } else { base }
        } else {
            FLAGS[self.0 as usize]
        }
    }
    pub fn name(self) -> &'static str {
        if self.is_vec() { self.vop().row().name } else { NAMES[self.0 as usize] }
    }
}

flags! {
    MFl: u8 {
        // Bits 0 and 1: log2 of the scale of the index.
        MEM = 2,
        IMM = 3,
        LOCK = 4,
        /// The flags it sets are read.
        FLAGS = 5,
        /// 256 bits.
        Y = 6,
        /// The upper lanes of `a` do not matter, only the destination register is written whole: break the dependency.
        FALSEDEP = 7,
    }
}

#[derive(Copy, Clone)]
#[repr(C)]
pub struct MInst {
    pub op: O,
    /// Bits 0-1: size; 2-3: second size; 4-7: condition code.
    pub w: u8,
    pub fl: MFl,
    pub d: R,
    pub a: R,
    pub b: R,
    pub base: R,
    pub idx: R,
    pub disp: i32,
    pub imm: i32,
    /// With `-g`, where it comes from (see [`zeus_ir::Debug::at`]). Only for `emit`: nothing else may look at it.
    pub place: u32,
}

const _: () = assert!(size_of::<MInst>() == 36);

/// A memory operand on its own.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Addr {
    pub base: R,
    pub idx: R,
    /// log2
    pub scale: u8,
    pub disp: i32,
}

impl Addr {
    pub const fn base(base: R, disp: i32) -> Addr {
        Addr { base, idx: R::NONE, scale: 0, disp }
    }
    pub const fn sym(n: u32, disp: i32) -> Addr {
        Addr { base: R::NONE, idx: R::sym(n), scale: 0, disp }
    }
    pub const fn offset(self, more: i32) -> Addr {
        Addr { disp: self.disp + more, ..self }
    }
}

/// The second operand of most instructions.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Src {
    R(R),
    I(i32),
    M(Addr),
}
impl From<R> for Src {
    fn from(r: R) -> Src {
        Src::R(r)
    }
}
impl From<Addr> for Src {
    fn from(a: Addr) -> Src {
        Src::M(a)
    }
}

impl MInst {
    pub const fn new(op: O, sz: Size) -> MInst {
        MInst {
            op,
            w: sz as u8,
            fl: MFl::NONE,
            d: R::NONE,
            a: R::NONE,
            b: R::NONE,
            base: R::NONE,
            idx: R::NONE,
            disp: 0,
            imm: 0,
            place: 0,
        }
    }
    #[must_use]
    pub const fn d(mut self, d: R) -> MInst {
        self.d = d;
        self
    }
    #[must_use]
    pub const fn a(mut self, a: R) -> MInst {
        self.a = a;
        self
    }
    #[must_use]
    pub const fn b(mut self, b: R) -> MInst {
        self.b = b;
        self
    }
    #[must_use]
    pub const fn mem(mut self, m: Addr) -> MInst {
        self.base = m.base;
        self.idx = m.idx;
        self.disp = m.disp;
        self.fl = MFl(self.fl.0 & !3 | m.scale | MFl::MEM.0);
        self
    }
    #[must_use]
    pub const fn i(mut self, imm: i32) -> MInst {
        self.imm = imm;
        self.fl = self.fl.with(MFl::IMM);
        self
    }
    #[must_use]
    pub const fn cc(mut self, cc: Cc) -> MInst {
        self.w = self.w & 15 | (cc as u8) << 4;
        self
    }
    #[must_use]
    pub const fn sz2(mut self, s: Size) -> MInst {
        self.w = self.w & !12 | (s as u8) << 2;
        self
    }
    #[must_use]
    pub const fn fl(mut self, f: MFl) -> MInst {
        self.fl = self.fl.with(f);
        self
    }
    /// Sets the second operand, whatever it is.
    #[must_use]
    pub fn src(self, s: impl Into<Src>) -> MInst {
        match s.into() {
            Src::R(r) => self.b(r),
            Src::I(i) => self.i(i),
            Src::M(m) => self.mem(m),
        }
    }
    pub const fn movi(d: R, v: u64) -> MInst {
        let sz = if v >> 32 == 0 { Size::D } else { Size::Q };
        let mut m = MInst::new(O::MOVI, sz).d(d);
        m.imm = v as i32;
        m.disp = (v >> 32) as i32;
        m
    }
    pub const fn copy(d: R, a: R) -> MInst {
        MInst::new(O::COPY, Size::Q).d(d).a(a)
    }

    #[inline]
    pub const fn size(&self) -> Size {
        const S: [Size; 4] = [Size::B, Size::W, Size::D, Size::Q];
        S[(self.w & 3) as usize]
    }
    #[inline]
    pub const fn size2(&self) -> Size {
        const S: [Size; 4] = [Size::B, Size::W, Size::D, Size::Q];
        S[(self.w >> 2 & 3) as usize]
    }
    #[inline]
    pub const fn cond(&self) -> Cc {
        Cc::from(self.w >> 4)
    }
    #[inline]
    pub const fn has(&self, f: MFl) -> bool {
        self.fl.has(f)
    }
    #[inline]
    pub const fn imm64(&self) -> u64 {
        self.imm as u32 as u64 | (self.disp as u32 as u64) << 32
    }
    #[inline]
    pub const fn addr(&self) -> Addr {
        Addr { base: self.base, idx: self.idx, scale: self.fl.0 & 3, disp: self.disp }
    }
    /// The registers read, vreg or physical, in the fixed fields.
    #[inline]
    pub fn uses(&self) -> [R; 4] {
        [self.a, self.b, self.base, self.idx]
    }
    /// Must `d` and `a` be the same register, a copy being needed otherwise? Additions that nobody reads the flags of can become
    /// a lea instead.
    #[inline]
    pub fn tied(&self, vex: bool) -> bool {
        if self.op.is_vec() {
            let s = self.op.shape();
            // Those of SHA only have the old form.
            let old = || self.op.vop().row().flags.has(VFl::L);
            return self.op.flags().has(OFl::TIED) && (!vex || matches!(s, Shape::Gather | Shape::Fma) || old()) && self.a.is_some();
        }
        self.op.flags().has(OFl::TIED) && self.a.is_some()
    }
    /// Can this be written with `d` different from `a` at no cost (lea)?
    #[inline]
    pub fn lea_able(&self) -> bool {
        let sz_ok = matches!(self.size(), Size::D | Size::Q);
        sz_ok
            && !self.has(MFl::FLAGS)
            && !self.has(MFl::MEM)
            && (self.op == O::ADD || self.op == O::SHL && self.has(MFl::IMM) && (self.imm as u32) <= 3)
    }
    /// Must (`b`, the memory operand) stay out of the register of `d`? They must when a copy of `a` into `d` may come first.
    #[inline]
    pub fn late(&self, vex: bool) -> (bool, bool) {
        let t = self.tied(vex) && !self.lea_able();
        if !t {
            return (false, false);
        }
        if self.op.is_vec() && self.op.shape() == Shape::Fma {
            // Any of the three registers can be the destination.
            return (false, self.has(MFl::MEM));
        }
        (!self.op.flags().has(OFl::COMM) && self.b != self.a, true)
    }
}

/// What a call does to registers.
#[derive(Copy, Clone, Debug)]
pub struct CallInfo {
    /// Registers holding arguments.
    pub uses: Mask,
    /// Registers with results.
    pub defs: Mask,
    /// Registers lost, results included.
    pub clobbers: Mask,
    /// Bytes of outgoing arguments on the stack.
    pub stack: u32,
    pub attrs: FnAttr,
    /// For an invoke: the edge (index in [`MFunc::edges`]) to its landing pad.
    pub unwind: u32,
    /// The exception action of that pad.
    pub action: u32,
    /// Bytes the callee pops.
    pub popped: u32,
    /// Passes or returns 256-bit registers.
    pub ymm: bool,
}

/// How a block ends. The targets are its outgoing edges, in order.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Term {
    /// The last instruction is the end (return, trap, tail call, jump through a table).
    End,
    Jmp,
    /// First edge if the condition holds, second otherwise.
    If(Cc),
    /// First edge if E and not P (ordered and equal), second otherwise.
    IfOeq,
    /// The last instruction is a call; edges: normal, unwind.
    Invoke,
}

#[derive(Copy, Clone, Debug)]
pub struct Edge {
    pub from: u32,
    pub to: u32,
    pub prob: f32,
    /// In [`MFunc::args`]: one entry for each phi of the target.
    pub args: u32,
}

#[derive(Copy, Clone, Debug)]
pub struct MBlock {
    /// Range in [`MFunc::insts`].
    pub first: u32,
    pub end: u32,
    /// Range in [`MFunc::edges`].
    pub succs: (u32, u32),
    /// Range in [`MFunc::preds`].
    pub preds: (u32, u32),
    /// Range in [`MFunc::phis`].
    pub phis: (u32, u32),
    pub term: Term,
    pub freq: f32,
    /// Innermost loop, index in [`MFunc::loops`], or `u32::MAX`.
    pub lp: u32,
    /// Starts a loop.
    pub header: bool,
    /// Physical registers with a value on entry (landing pads, function entry).
    pub live_in: Mask,
    /// The exception handling action, for a landing pad.
    pub pad: Option<u32>,
    /// Number of the IR block it starts, or `u32::MAX`.
    pub ir: u32,
}

/// What a virtual register is.
#[derive(Copy, Clone, Debug)]
pub struct VInfo {
    pub xmm: bool,
    /// log2 of the bytes that matter: 2 to 5.
    pub size: u8,
    /// 1 + index in [`MFunc::remat`] when it can be computed again anywhere.
    pub remat: u32,
}

#[derive(Copy, Clone, Debug, PartialEq, Eq, Hash)]
pub struct SymRef {
    pub kind: MemKind,
    /// `Sym`, entry of `consts` or `tables`, or IR block (Label).
    pub id: u32,
}

#[derive(Copy, Clone, Debug)]
pub struct MLoop {
    pub parent: u32,
}

#[derive(Clone, Debug)]
pub struct MAsm {
    /// Index in `Func::asms`.
    pub id: u32,
    /// One per operand of the template.
    pub ops: Vec<AsmOp>,
    pub uses: Mask,
    pub defs: Mask,
    pub clobbers: Mask,
}
#[derive(Copy, Clone, Debug)]
pub enum AsmOp {
    /// A fixed register and its size.
    Reg(u8, Size),
    /// A vector register (true: ymm), or one of the x87 stack.
    Vec(u8, bool),
    St(u8),
    Mem(Addr),
    Imm(i64),
    /// Symbol + offset.
    Sym(u32, i64),
    Label(Block),
}

/// A function in machine IR. Reused from one function to the next.
#[derive(Default)]
pub struct MFunc {
    pub insts: Vec<MInst>,
    /// In layout order.
    pub blocks: Vec<MBlock>,
    pub edges: Vec<Edge>,
    /// Indices of incoming edges, by block.
    pub preds: Vec<u32>,
    /// Inputs of phis: a virtual register, a remat, or NONE when undefined.
    pub args: Vec<R>,
    pub phis: Vec<R>,
    pub vregs: Vec<VInfo>,
    /// Outer loops before the ones they contain.
    pub loops: Vec<MLoop>,
    pub extra: Vec<u32>,
    pub calls: Vec<CallInfo>,
    pub remat: Vec<MInst>,
    pub syms: Vec<SymRef>,
    /// Bytes of the constant pool, and (offset, length) of its entries.
    pub const_bytes: Vec<u8>,
    pub consts: Vec<(u32, u32)>,
    /// Jump tables: edges.
    pub tables: Vec<Vec<u32>>,
    pub asms: Vec<MAsm>,
    /// Size of the static allocas and log2 of their alignment (4 at most: more is made by hand).
    pub alloca_size: u32,
    /// The secret word of `-fstack-protector`, from the start of the allocas.
    pub guard: Option<i32>,
    pub args_size: u32,
    /// Alignment their area needs, when more than 16: the frame is then addressed from rbp.
    pub args_align: u32,
    /// Has dynamic allocas: rsp moves, the frame goes through rbp.
    pub dynamic: bool,
    pub frame_pointer: bool,
    /// May be called with a stack that is not aligned: the prologue aligns it, arguments are read from rbp and locals from what is aligned.
    pub realign: bool,
    /// The registers this function must give back as they were: its convention says which.
    pub kept: Mask,
    /// Its convention is not C's: the frame is set up at the top.
    pub special: bool,
    pub calls_any: bool,
    /// Calls a function that may return twice: a slot keeps the same value all along.
    pub setjmp: bool,
    /// Has a SJSET: every callee-saved register must be saved.
    pub sjlj: bool,
    /// Uses 256-bit registers.
    pub ymm: bool,
    pub vex: bool,
}

impl MFunc {
    /// A register for the prologue and for the checks before leaving: it holds nothing on the way in nor on the way out.
    pub fn scratch(&self) -> Mask {
        if self.kept & 1 << 3 == 0 { 1 << 3 } else { 1 << 11 }
    }
    /// Its locals are addressed from rbx: rbp is not aligned and rsp moves.
    pub fn based(&self) -> bool {
        self.realign && (self.dynamic || self.args_align > 16)
    }
    pub fn clear(&mut self) {
        self.insts.clear();
        self.blocks.clear();
        self.edges.clear();
        self.preds.clear();
        self.args.clear();
        self.phis.clear();
        self.vregs.clear();
        self.loops.clear();
        self.extra.clear();
        self.calls.clear();
        self.remat.clear();
        self.syms.clear();
        self.const_bytes.clear();
        self.consts.clear();
        self.tables.clear();
        self.asms.clear();
        self.alloca_size = 0;
        self.guard = None;
        self.args_size = 0;
        self.args_align = 16;
        self.dynamic = false;
        self.frame_pointer = false;
        self.realign = false;
        self.kept = CALLEE_SAVED;
        self.special = false;
        self.calls_any = false;
        self.setjmp = false;
        self.sjlj = false;
        self.ymm = false;
        self.vex = false;
    }
    pub fn vreg(&mut self, xmm: bool, size: u8) -> R {
        self.vregs.push(VInfo { xmm, size, remat: 0 });
        R::virt(self.vregs.len() as u32 - 1)
    }
    #[inline]
    pub fn info(&self, r: R) -> VInfo {
        self.vregs[r.v()]
    }
    #[inline]
    pub fn succs(&self, b: usize) -> &[Edge] {
        let (s, e) = self.blocks[b].succs;
        &self.edges[s as usize..e as usize]
    }
    #[inline]
    pub fn pred_edges(&self, b: usize) -> &[u32] {
        let (s, e) = self.blocks[b].preds;
        &self.preds[s as usize..e as usize]
    }
    /// Physical registers an instruction uses, defines and destroys (definitions included) beyond its operands.
    pub fn implicit(&self, i: &MInst) -> (Mask, Mask, Mask) {
        const RAX: Mask = 1;
        const RCX: Mask = 2;
        const RDX: Mask = 4;
        const RBX: Mask = 8;
        const RSI: Mask = 64;
        const RDI: Mask = 128;
        if !i.op.flags().has(OFl::IMPL) {
            return (0, 0, 0);
        }
        let (u, d) = match i.op {
            O::MULW | O::IMULW => (RAX, RAX | RDX),
            O::DIV | O::IDIV => (RAX | RDX, RAX | RDX),
            O::CDQ => (RAX, RDX),
            O::CMPXCHG => (RAX, RAX),
            O::CMPXCHG16 => (RAX | RBX | RCX | RDX, RAX | RDX),
            O::REPMOVS => (RSI | RDI | RCX, RSI | RDI | RCX),
            O::REPSTOS => (RAX | RDI | RCX, RDI | RCX),
            O::FIXED => match zeus_obj::Fixed::ALL[i.imm as usize] {
                zeus_obj::Fixed::Rdtsc => (0, RAX | RDX),
                zeus_obj::Fixed::Rdtscp => (0, RAX | RCX | RDX),
                zeus_obj::Fixed::Xgetbv => (RCX, RAX | RDX),
                _ => (0, 0),
            },
            O::CALL | O::TAILCALL => {
                let c = &self.calls[i.imm as usize];
                return (c.uses, c.defs, c.clobbers | c.defs);
            }
            O::RET => (i.disp as Mask, 0),
            O::VASAVE => (RAX | ARG_GPRS | ARG_XMMS, 0),
            O::ASM => {
                let a = &self.asms[i.imm as usize];
                return (a.uses, a.defs, a.clobbers | a.defs);
            }
            O::SJSET => return (0, 0, !(1 << 4 | 1 << 5)),
            O::TLSGD | O::TLSLD => return (0, RAX, (GPRS & !CALLEE_SAVED & !(1 << 4)) | XMMS),
            _ => (0, 0),
        };
        (u, d, d)
    }
    /// Pairs (to, from) of a PCOPY.
    #[inline]
    pub fn pairs(&self, i: &MInst) -> &[u32] {
        &self.extra[i.disp as usize..i.disp as usize + 2 * i.imm as usize]
    }
}
