//! x86-64 encoder over an append-only buffer. Operands are in Intel's order: destination first.
//!
//! Every method emits the shortest encoding of exactly the instruction asked for; it never touches flags or registers the
//! instruction would not. Jumps to labels are laid out by [`Asm::finish`], short whenever they can be.
use crate::code::*;
use zeus_ir::{Block, Sym, util::Map};

/// 0 to 15: integer registers, by hardware number. 16 to 31: xmm/ymm registers. 36 to 39: ah, ch, dh, bh (byte operations
/// without any REX prefix only).
#[derive(Copy, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
#[repr(transparent)]
pub struct Reg(pub u8);

macro_rules! regs { ($($n:ident $v:expr),*) => { $(pub const $n: Reg = Reg($v);)* }; }
regs!(RAX 0, RCX 1, RDX 2, RBX 3, RSP 4, RBP 5, RSI 6, RDI 7, R8 8, R9 9, R10 10, R11 11, R12 12, R13 13, R14 14, R15 15);
regs!(XMM0 16, XMM1 17, XMM2 18, XMM3 19, XMM4 20, XMM5 21, XMM6 22, XMM7 23, XMM8 24, XMM9 25, XMM10 26, XMM11 27,
    XMM12 28, XMM13 29, XMM14 30, XMM15 31);
regs!(AH 36, CH 37, DH 38, BH 39);

impl Reg {
    pub const NONE: Reg = Reg(255);
    pub const fn xmm(n: u8) -> Reg {
        Reg(16 + n)
    }
    #[inline]
    pub const fn is_none(self) -> bool {
        self.0 == 255
    }
    #[inline]
    pub const fn is_some(self) -> bool {
        self.0 != 255
    }
    /// An integer register (of any size).
    #[inline]
    pub const fn is_gpr(self) -> bool {
        self.0 < 16
    }
    #[inline]
    pub const fn is_xmm(self) -> bool {
        self.0 & !15 == 16
    }
    /// The 4 bits the encoding uses.
    #[inline]
    pub const fn hw(self) -> u8 {
        self.0 & 15
    }
    /// Its low byte can only be named with a REX prefix.
    #[inline]
    const fn byte_rex(self) -> bool {
        self.0 >= 4 && self.0 < 8
    }
}

impl std::fmt::Debug for Reg {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self.0 {
            0..=15 => f.write_str(crate::names::GPR[3][self.0 as usize]),
            16..=31 => write!(f, "xmm{}", self.0 - 16),
            36..=39 => f.write_str(["ah", "ch", "dh", "bh"][self.0 as usize - 36]),
            _ => f.write_str("none"),
        }
    }
}

/// Operand size of an integer instruction.
#[derive(Copy, Clone, PartialEq, Eq, Debug, PartialOrd, Ord, Hash)]
#[repr(u8)]
pub enum Size {
    B,
    W,
    D,
    Q,
}

impl Size {
    pub const fn bytes(self) -> u32 {
        1 << self as u8
    }
    pub const fn from_bytes(n: u32) -> Option<Size> {
        Some(match n {
            1 => Size::B,
            2 => Size::W,
            4 => Size::D,
            8 => Size::Q,
            _ => return None,
        })
    }
}

/// How [`Mem::sym`] is meant.
#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
#[repr(u8)]
pub enum MemKind {
    /// `[base + index * scale + disp]`, any part optional.
    Plain,
    /// `[rip + symbol + disp]`
    Sym,
    /// `[symbol + base + index * scale + disp]`, for position-dependent code only (32-bit absolute relocation).
    Abs,
    /// `[rip + symbol@GOTPCREL]`: the address of the symbol is there. Relaxed by the linker when it can.
    Got,
    /// `[rip + symbol@GOTTPOFF]`: its offset from fs:0 is there (initial-exec).
    GotTpOff,
    /// `[base + index * scale + symbol@TPOFF + disp]` (local-exec).
    TpOff,
    /// `[base + index * scale + symbol@DTPOFF + disp]` (local-dynamic).
    DtpOff,
    TlsGd,
    TlsLd,
    /// `[rip + constant]`, see [`Asm::constant`].
    Const,
    /// `[rip + jump table]`, see [`Asm::jump_table`].
    Table,
    /// `[rip + label]`, for lea.
    Label,
    /// As Sym, Got and Abs, with an entry of [`Code::names`].
    Name,
    NameGot,
    NameAbs,
    /// `disp(%rip)`: so many bytes after this instruction. Only from assembly.
    Rip,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
#[repr(u8)]
pub enum Seg {
    None,
    Fs = 0x64,
    Gs = 0x65,
}

/// A memory operand.
#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
pub struct Mem {
    pub base: Reg,
    /// Anything but rsp (an xmm register for gathers).
    pub index: Reg,
    /// 1, 2, 4 or 8.
    pub scale: u8,
    pub kind: MemKind,
    pub seg: Seg,
    pub disp: i32,
    /// `Sym`, constant, table or label, following `kind`.
    pub sym: u32,
}

impl Mem {
    pub const fn new(base: Reg, index: Reg, scale: u8, disp: i32) -> Mem {
        Mem { base, index, scale, kind: MemKind::Plain, seg: Seg::None, disp, sym: 0 }
    }
    /// `[base + disp]`
    pub const fn base(base: Reg, disp: i32) -> Mem {
        Mem::new(base, Reg::NONE, 1, disp)
    }
    /// A 32-bit absolute address.
    pub const fn abs(disp: i32) -> Mem {
        Mem::new(Reg::NONE, Reg::NONE, 1, disp)
    }
    pub const fn of(kind: MemKind, sym: u32, disp: i32) -> Mem {
        Mem { kind, sym, ..Mem::abs(disp) }
    }
    /// `[rip + symbol + disp]`
    pub const fn sym(s: Sym, disp: i32) -> Mem {
        Mem::of(MemKind::Sym, s.0, disp)
    }
    pub const fn got(s: Sym) -> Mem {
        Mem::of(MemKind::Got, s.0, 0)
    }
    pub const fn label(l: Label) -> Mem {
        Mem::of(MemKind::Label, l.0, 0)
    }
    #[must_use]
    pub const fn offset(self, more: i32) -> Mem {
        Mem { disp: self.disp + more, ..self }
    }
    #[must_use]
    pub const fn seg(self, seg: Seg) -> Mem {
        Mem { seg, ..self }
    }
}

/// A register or a memory operand. Methods take `impl Into<Rm>`: pass a [`Reg`] or a [`Mem`].
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Rm {
    R(Reg),
    M(Mem),
}
impl From<Reg> for Rm {
    #[inline]
    fn from(r: Reg) -> Rm {
        Rm::R(r)
    }
}
impl From<Mem> for Rm {
    #[inline]
    fn from(m: Mem) -> Rm {
        Rm::M(m)
    }
}

macro_rules! hw_enum {
    ($(#[$m:meta])* $name:ident { $($(#[$vm:meta])* $v:ident $(= $n:expr)?),* $(,)? }) => {
        $(#[$m])*
        #[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
        #[repr(u8)]
        pub enum $name { $($(#[$vm])* $v $(= $n)?),* }
        impl $name { pub const ALL: &[$name] = &[$($name::$v),*]; }
    };
}

hw_enum!(
    /// Condition codes, by hardware number (flip bit 0 to invert).
    Cc { O = 0, No = 1, B = 2, Ae = 3, E = 4, Ne = 5, Be = 6, A = 7, S = 8, Ns = 9, P = 10, Np = 11, L = 12, Ge = 13, Le = 14, G = 15 }
);
impl Cc {
    #[inline]
    pub const fn from(n: u8) -> Cc {
        Cc::ALL[(n & 15) as usize]
    }
    pub const fn inverse(self) -> Cc {
        Cc::from(self as u8 ^ 1)
    }
    /// The condition once the two compared operands are exchanged.
    pub const fn swapped(self) -> Cc {
        match self {
            Cc::B => Cc::A,
            Cc::A => Cc::B,
            Cc::Ae => Cc::Be,
            Cc::Be => Cc::Ae,
            Cc::L => Cc::G,
            Cc::G => Cc::L,
            Cc::Ge => Cc::Le,
            Cc::Le => Cc::Ge,
            c => c,
        }
    }
}
hw_enum!(Alu { Add = 0, Or = 1, Adc = 2, Sbb = 3, And = 4, Sub = 5, Xor = 6, Cmp = 7 });
hw_enum!(Shift { Rol = 0, Ror = 1, Rcl = 2, Rcr = 3, Shl = 4, Shr = 5, Sar = 7 });
hw_enum!(
    /// One operand. Mul to Idiv work on rdx:rax (ax for bytes).
    Un { Not = 2, Neg = 3, Mul = 4, Imul = 5, Div = 6, Idiv = 7, Inc = 8, Dec = 9 }
);
hw_enum!(BitTest { Bt = 4, Bts = 5, Btr = 6, Btc = 7 });
hw_enum!(BitScan { Bsf, Bsr, Tzcnt, Lzcnt, Popcnt });
hw_enum!(
    /// BMI1, BMI2, ADX. See [`Asm::bmi`].
    Bmi {
        /// dst = !s1 & rm
        Andn,
        /// dst = s1 deposited/extracted by the mask rm
        Pdep, Pext,
        /// dst (high):s1 (low) = rdx * rm
        Mulx,
        /// dst = rm op s1 (the count or control)
        Bzhi, Bextr, Shlx, Shrx, Sarx,
        /// dst = op rm; s1 unused
        Blsr, Blsmsk, Blsi,
        /// dst += rm + carry (CF or OF); s1 unused
        Adcx, Adox,
    }
);
hw_enum!(Prefetch { Nta, T0, T1, T2, W, Wt1 });
hw_enum!(
    /// Instructions without operands.
    Fixed {
        Ud2, Int3, Ret, Leave, Cpuid, Rdtsc, Rdtscp, Pause, Mfence, Lfence, Sfence, Syscall, Hlt, Cld, Std, Xgetbv, Emms,
        Vzeroupper, Vzeroall, Endbr64, Clc, Stc, Cmc, Sahf, Lahf, Pushf, Popf, Rdpmc, Xend, Xtest, Cli, Sti, Wbinvd, Swapgs, Invd,
        /// Sign extensions: al to ax, ax to eax, eax to rax, ax to dx:ax, eax to edx:eax, rax to rdx:rax
        Cbw, Cwde, Cdqe, Cwd, Cdq, Cqo,
    }
);
impl Fixed {
    pub const fn bytes(self) -> &'static [u8] {
        use Fixed::*;
        match self {
            Ud2 => &[0x0f, 0x0b],
            Int3 => &[0xcc],
            Ret => &[0xc3],
            Leave => &[0xc9],
            Cpuid => &[0x0f, 0xa2],
            Rdtsc => &[0x0f, 0x31],
            Rdtscp => &[0x0f, 0x01, 0xf9],
            Pause => &[0xf3, 0x90],
            Mfence => &[0x0f, 0xae, 0xf0],
            Lfence => &[0x0f, 0xae, 0xe8],
            Sfence => &[0x0f, 0xae, 0xf8],
            Syscall => &[0x0f, 0x05],
            Hlt => &[0xf4],
            Cld => &[0xfc],
            Std => &[0xfd],
            Xgetbv => &[0x0f, 0x01, 0xd0],
            Emms => &[0x0f, 0x77],
            Vzeroupper => &[0xc5, 0xf8, 0x77],
            Vzeroall => &[0xc5, 0xfc, 0x77],
            Endbr64 => &[0xf3, 0x0f, 0x1e, 0xfa],
            Clc => &[0xf8],
            Stc => &[0xf9],
            Cmc => &[0xf5],
            Sahf => &[0x9e],
            Lahf => &[0x9f],
            Pushf => &[0x9c],
            Popf => &[0x9d],
            Rdpmc => &[0x0f, 0x33],
            Xend => &[0x0f, 0x01, 0xd5],
            Xtest => &[0x0f, 0x01, 0xd6],
            Cli => &[0xfa],
            Sti => &[0xfb],
            Wbinvd => &[0x0f, 0x09],
            Invd => &[0x0f, 0x08],
            Swapgs => &[0x0f, 0x01, 0xf8],
            Cbw => &[0x66, 0x98],
            Cwde => &[0x98],
            Cdqe => &[0x48, 0x98],
            Cwd => &[0x66, 0x99],
            Cdq => &[0x99],
            Cqo => &[0x48, 0x99],
        }
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
pub struct Label(pub u32);

/// A place in the code being written, still valid after the jumps before it change size.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Pos {
    at: u32,
    /// Fixups before it.
    nfix: u32,
}

const UNBOUND: Pos = Pos { at: u32::MAX, nfix: 0 };

#[derive(Copy, Clone)]
enum Fix {
    /// 2 bytes in the buffer: `eb` or `70+cc`, then a placeholder.
    Jump { label: Label, long: bool },
    /// No byte in the buffer. `code`: filled with nops, else zeros.
    Align { log2: u8, max: u16, code: bool },
    /// 4 bytes, followed by `tail` more in the same instruction.
    Disp { label: Label, tail: u8 },
    /// `size` bytes: distance between two labels, plus what is there already.
    Diff { to: Label, from: Label, size: u8 },
}

struct Fixup {
    at: u32,
    fix: Fix,
}

/// Opcode with its mandatory prefix (0, 0x66, 0xf3, 0xf2) and its map (0: one byte, 1: 0f, 2: 0f 38, 3: 0f 3a).
#[derive(Copy, Clone)]
pub(crate) struct Opc {
    pub pp: u8,
    pub map: u8,
    pub op: u8,
}
pub(crate) const fn opc(pp: u8, map: u8, op: u8) -> Opc {
    Opc { pp, map, op }
}

#[derive(Default)]
pub struct Asm {
    /// Vector instructions use their VEX (AVX) form.
    pub vex: bool,
    pub(crate) buf: Vec<u8>,
    labels: Vec<Pos>,
    fixups: Vec<Fixup>,
    align: u8,
    relocs: Vec<(u32, Reloc)>,
    const_bytes: Vec<u8>,
    consts: Vec<Const>,
    const_map: Map<([u64; 4], u32), u32>,
    tables: Vec<JumpTable>,
    table_labels: Vec<Label>,
    names: Vec<Box<[u8]>>,
    cfi: Vec<(Pos, Cfi)>,
    rows: Vec<(Pos, u32)>,
    sites: Vec<(Pos, Pos, Option<Label>, u32)>,
    blocks: Vec<(Block, Label)>,
    exports: Vec<(u32, Label)>,
    /// Relocations relative to a label: (number, label).
    from: Vec<(u32, Label)>,
    uniques: u32,
    pub(crate) units: Vec<crate::object::AsmUnit>,
    pub eh: Eh,
    pub personality: Option<Sym>,
    pub uwtable: bool,
}

impl Asm {
    pub fn new(vex: bool) -> Asm {
        Asm { vex, ..Default::default() }
    }
    /// Offset in the buffer. Only meaningful to tell whether something was emitted: jumps may grow.
    pub fn len(&self) -> usize {
        self.buf.len()
    }
    pub fn is_empty(&self) -> bool {
        self.buf.is_empty()
    }
    pub fn here(&self) -> Pos {
        Pos { at: self.buf.len() as u32, nfix: self.fixups.len() as u32 }
    }

    // ---- raw bytes ----

    #[inline]
    pub fn u8(&mut self, v: u8) {
        self.buf.push(v);
    }
    #[inline]
    pub fn u16(&mut self, v: u16) {
        self.buf.extend_from_slice(&v.to_le_bytes());
    }
    #[inline]
    pub fn u32(&mut self, v: u32) {
        self.buf.extend_from_slice(&v.to_le_bytes());
    }
    #[inline]
    pub fn u64(&mut self, v: u64) {
        self.buf.extend_from_slice(&v.to_le_bytes());
    }
    pub fn raw(&mut self, v: &[u8]) {
        self.buf.extend_from_slice(v);
    }
    /// A relocated field of 1, 2, 4 or 8 zero bytes (following the kind), here.
    pub fn reloc(&mut self, kind: RelKind, target: RelTarget, addend: i64) {
        let at = self.buf.len() as u32;
        self.relocs.push((self.fixups.len() as u32, Reloc { at, kind, target, addend }));
        let n = match kind {
            RelKind::Abs8 | RelKind::Pc8 => 1,
            RelKind::Abs16 | RelKind::Pc16 => 2,
            RelKind::Abs64 | RelKind::DtpOff64 | RelKind::TpOff64 | RelKind::Pc64 | RelKind::Size64 => 8,
            _ => 4,
        };
        self.buf.extend_from_slice(&[0; 8][..n]);
    }
    /// A symbol that may not be in `Ctx`: entry of [`Code::names`], for the `Name` kinds.
    pub fn name(&mut self, name: &[u8]) -> u32 {
        let i = self.names.iter().position(|n| **n == *name).unwrap_or_else(|| {
            self.names.push(name.into());
            self.names.len() - 1
        });
        i as u32
    }

    // ---- labels, constants, tables ----

    pub fn label(&mut self) -> Label {
        self.labels.push(UNBOUND);
        Label(self.labels.len() as u32 - 1)
    }
    /// `n` labels with consecutive numbers (one per block, say). Returns the first.
    pub fn labels(&mut self, n: u32) -> Label {
        let first = self.labels.len() as u32;
        self.labels.resize((first + n) as usize, UNBOUND);
        Label(first)
    }
    /// The label is here.
    pub fn bind(&mut self, l: Label) {
        debug_assert!(self.labels[l.0 as usize] == UNBOUND, "label bound twice");
        self.labels[l.0 as usize] = self.here();
    }
    /// A number never given before for this function.
    pub(crate) fn unique(&mut self) -> u32 {
        self.uniques += 1;
        self.uniques
    }
    pub fn is_bound(&self, l: Label) -> bool {
        self.labels[l.0 as usize] != UNBOUND
    }
    /// Pads with nops up to a multiple of `1 << log2`, unless that takes more than `max` bytes. (Then bind the label.)
    pub fn align_to(&mut self, log2: u8, max: u8) {
        self.align = self.align.max(log2);
        self.fixups.push(Fixup { at: self.buf.len() as u32, fix: Fix::Align { log2, max: max as u16, code: true } });
    }
    pub(crate) fn align_any(&mut self, log2: u8, max: u16, code: bool) {
        self.align = self.align.max(log2);
        self.fixups.push(Fixup { at: self.buf.len() as u32, fix: Fix::Align { log2, max, code } });
    }
    /// Alignment of the function itself, log2.
    pub fn align_func(&mut self, log2: u8) {
        self.align = self.align.max(log2);
    }
    /// Read-only bytes next to the code: 4, 8, 16 or 32 of them are shared across the program. Any other length works too.
    /// The address is aligned to the length rounded up to a power of two (32 at most).
    pub fn constant(&mut self, bytes: &[u8]) -> Mem {
        let small = bytes.len() <= 32;
        let mut key = ([0u64; 4], bytes.len() as u32);
        if small {
            for (w, c) in key.0.iter_mut().zip(bytes.chunks(8)) {
                let mut b = [0; 8];
                b[..c.len()].copy_from_slice(c);
                *w = u64::from_le_bytes(b);
            }
            if let Some(&i) = self.const_map.get(&key) {
                return Mem::of(MemKind::Const, i, 0);
            }
        }
        let i = self.consts.len() as u32;
        self.consts.push(Const { off: self.const_bytes.len() as u32, len: bytes.len() as u32 });
        self.const_bytes.extend_from_slice(bytes);
        if small {
            self.const_map.insert(key, i);
        }
        Mem::of(MemKind::Const, i, 0)
    }
    /// A jump table. `lea` its address, then for Rel32: `movsxd r, [t + i * 4]; add r, t; jmp r`. Position-dependent code can
    /// use Abs64 and `jmp [table + i * 8]` with [`MemKind::Table`], base NONE and an index.
    pub fn jump_table(&mut self, kind: TableKind, targets: impl IntoIterator<Item = Label>) -> Mem {
        let first = self.table_labels.len() as u32;
        self.table_labels.extend(targets);
        self.tables.push(JumpTable { kind, first, len: self.table_labels.len() as u32 - first });
        Mem::of(MemKind::Table, self.tables.len() as u32 - 1, 0)
    }
    /// Relocated field whose value also has `- from`, a label of this section: the linker subtracts the field's own address.
    pub(crate) fn reloc_from(&mut self, kind: RelKind, target: RelTarget, addend: i64, from: Label) {
        self.from.push((self.relocs.len() as u32, from));
        self.reloc(kind, target, addend);
    }
    /// The next relocation is minus this name (see [`crate::object::MINUS`]).
    pub(crate) fn reloc_minus(&mut self, name: u32) {
        let at = self.buf.len() as u32;
        self.relocs.push((self.fixups.len() as u32, Reloc { at, kind: crate::object::MINUS, target: RelTarget::Name(name), addend: 0 }));
    }
    /// `size` bytes: `to - from + add`.
    pub(crate) fn difference(&mut self, to: Label, from: Label, size: u8, add: i64) {
        self.fixups.push(Fixup { at: self.buf.len() as u32, fix: Fix::Diff { to, from, size } });
        self.raw(&add.to_le_bytes()[..size as usize]);
    }
    /// Gives a label a name that other sections and objects can use (an entry of [`Code::names`]).
    pub(crate) fn export_name(&mut self, name: u32, l: Label) {
        self.exports.push((name, l));
    }
    /// Something else than this function (data, another function) may hold the address of this block.
    pub fn export_block(&mut self, b: Block, l: Label) {
        self.blocks.push((b, l));
    }

    // ---- unwinding ----

    /// What the unwinder must know from here on.
    /// What follows comes from that place: 1 + an index in [`zeus_ir::Debug::places`].
    pub fn from_place(&mut self, place: u32) {
        if self.rows.last().is_none_or(|r| r.1 != place) {
            self.rows.push((self.here(), place));
        }
    }
    pub fn cfi(&mut self, c: Cfi) {
        self.cfi.push((self.here(), c));
    }
    /// The call emitted since `from` can throw. `pad`: landing pad and its [`Eh::landing_pad`] number for an invoke, `None`
    /// for a plain call. In a function with a personality, throwing out of an unlisted call terminates the program: that is
    /// what nounwind calls want.
    pub fn call_site(&mut self, from: Pos, pad: Option<(Label, u32)>) {
        let here = self.here();
        let (l, a) = pad.map_or((None, 0), |(l, a)| (Some(l), a));
        match self.sites.last_mut() {
            Some(s) if s.2 == l && s.3 == a => s.1 = here,
            _ => self.sites.push((from, here, l, a)),
        }
    }

    // ---- encoding ----

    /// ModRM, SIB, displacement. `tail`: bytes of immediate that follow.
    fn modrm(&mut self, o: Opc, rex: bool, reg: u8, rm: Rm, tail: u8) {
        let reg = (reg & 7) << 3;
        let m = match rm {
            Rm::R(r) => return self.u8(0xc0 | reg | r.0 & 7),
            Rm::M(m) => m,
        };
        let sym = RelTarget::Sym(zeus_ir::Sym(m.sym));
        use MemKind::*;
        let (kind, target) = match m.kind {
            Plain => return self.modrm_plain(reg, m, None),
            TpOff => return self.modrm_plain(reg, m, Some((RelKind::TpOff32, sym))),
            DtpOff => return self.modrm_plain(reg, m, Some((RelKind::DtpOff32, sym))),
            Abs => return self.modrm_plain(reg, m, Some((RelKind::Abs32S, sym))),
            NameAbs => return self.modrm_plain(reg, m, Some((RelKind::Abs32S, RelTarget::Name(m.sym)))),
            Const | Table | Sym | Name if m.base.is_some() || m.index.is_some() => {
                let t = match m.kind {
                    Const => RelTarget::Const(m.sym),
                    Table => RelTarget::Table(m.sym),
                    Name => RelTarget::Name(m.sym),
                    _ => sym,
                };
                return self.modrm_plain(reg, m, Some((RelKind::Abs32S, t)));
            }
            Sym => (RelKind::Pc32, sym),
            Name => (RelKind::Pc32, RelTarget::Name(m.sym)),
            Const => (RelKind::Pc32, RelTarget::Const(m.sym)),
            Table => (RelKind::Pc32, RelTarget::Table(m.sym)),
            GotTpOff => (RelKind::GotTpOff, sym),
            TlsGd => (RelKind::TlsGd, sym),
            TlsLd => (RelKind::TlsLd, sym),
            Got | NameGot => {
                // What linkers know how to rewrite when the symbol turns out to be near.
                let relax = o.map == 0 && (matches!(o.op, 0x8b | 0x85) || o.op & 0xc7 == 0x03 || o.op == 0xff && matches!(reg, 0x10 | 0x20));
                let kind = match (relax, rex) {
                    (true, true) => RelKind::RexGotPcRelX,
                    (true, false) => RelKind::GotPcRelX,
                    _ => RelKind::GotPcRel,
                };
                (kind, if m.kind == Got { sym } else { RelTarget::Name(m.sym) })
            }
            Rip => {
                self.u8(reg | 5);
                return self.u32(m.disp as u32);
            }
            Label => {
                self.u8(reg | 5);
                self.fixups.push(Fixup { at: self.buf.len() as u32, fix: Fix::Disp { label: self::Label(m.sym), tail } });
                return self.u32(m.disp as u32);
            }
        };
        self.u8(reg | 5);
        self.reloc(kind, target, m.disp as i64 - 4 - tail as i64);
    }
    #[inline]
    fn modrm_plain(&mut self, reg: u8, m: Mem, rel: Option<(RelKind, RelTarget)>) {
        let (b, x) = (m.base, m.index);
        let disp8 = m.disp as i8 as i32 == m.disp;
        let mode = match (b.is_none(), rel.is_some()) {
            (true, _) => 0,
            (_, true) => 0x80,
            _ if m.disp == 0 && b.0 & 7 != 5 => 0,
            _ if disp8 => 0x40,
            _ => 0x80,
        };
        if x.is_none() && b.is_some() && b.0 & 7 != 4 {
            self.u8(mode | reg | b.0 & 7);
        } else {
            debug_assert!(x != RSP, "rsp as an index");
            let ss = m.scale.trailing_zeros() as u8;
            let x = if x.is_none() { 4 } else { x.0 & 7 };
            let b = if b.is_none() { 5 } else { b.0 & 7 };
            self.buf.extend_from_slice(&[mode | reg | 4, ss << 6 | x << 3 | b]);
        }
        if let Some((kind, target)) = rel {
            self.reloc(kind, target, m.disp as i64);
        } else if mode == 0x40 {
            self.u8(m.disp as u8);
        } else if mode == 0x80 || b.is_none() {
            self.u32(m.disp as u32);
        }
    }
    /// A legacy instruction: prefixes, REX (`w`: 64-bit, `rex`: needed even if empty), opcode, operands.
    #[inline]
    pub(crate) fn enc(&mut self, o: Opc, w: bool, mut rex: bool, reg: u8, rm: Rm, tail: u8) {
        self.buf.reserve(24);
        let mut r = (w as u8) << 3 | (reg >> 3 & 1) << 2;
        match rm {
            Rm::R(b) => r |= b.0 >> 3 & 1,
            Rm::M(m) => {
                if m.seg != Seg::None {
                    self.u8(m.seg as u8);
                }
                if m.base.is_some() {
                    r |= m.base.0 >> 3 & 1;
                }
                if m.index.is_some() {
                    r |= (m.index.0 >> 3 & 1) << 1;
                }
            }
        }
        if o.pp != 0 {
            self.u8(o.pp);
        }
        rex |= r != 0;
        if rex {
            self.u8(0x40 | r);
        }
        match o.map {
            0 => {}
            1 => self.u8(0x0f),
            2 => self.raw(&[0x0f, 0x38]),
            _ => self.raw(&[0x0f, 0x3a]),
        }
        self.u8(o.op);
        self.modrm(o, rex, reg, rm, tail);
    }
    /// A VEX instruction. `v`: the second source (0 to 15, 0 when unused).
    #[inline]
    pub(crate) fn enc_vex(&mut self, o: Opc, w: bool, l: bool, reg: u8, v: u8, rm: Rm, tail: u8) {
        self.buf.reserve(24);
        let r = !reg >> 3 & 1;
        let (mut x, mut b) = (1, 1);
        match rm {
            Rm::R(r) => b = !r.0 >> 3 & 1,
            Rm::M(m) => {
                if m.seg != Seg::None {
                    self.u8(m.seg as u8);
                }
                if m.base.is_some() {
                    b = !m.base.0 >> 3 & 1;
                }
                if m.index.is_some() {
                    x = !m.index.0 >> 3 & 1;
                }
            }
        }
        let pp = match o.pp {
            0 => 0,
            0x66 => 1,
            0xf3 => 2,
            _ => 3,
        };
        let last = (!v & 15) << 3 | (l as u8) << 2 | pp;
        if x & b == 1 && !w && o.map == 1 {
            self.raw(&[0xc5, r << 7 | last, o.op]);
        } else {
            self.raw(&[0xc4, r << 7 | x << 6 | b << 5 | o.map, (w as u8) << 7 | last, o.op]);
        }
        self.modrm(o, true, reg, rm, tail);
    }
    /// An integer instruction whose opcode for bytes is `op` and `op + 1` for the other sizes.
    #[inline]
    fn int(&mut self, sz: Size, map: u8, op: u8, reg: Reg, rm: Rm, tail: u8) {
        let rex = sz == Size::B && (reg.byte_rex() || matches!(rm, Rm::R(r) if r.byte_rex()));
        self.int_ext(sz, map, op, reg.0 & 15, rm, tail, rex);
    }
    #[inline]
    fn int_ext(&mut self, sz: Size, map: u8, op: u8, reg: u8, rm: Rm, tail: u8, rex: bool) {
        let pp = if sz == Size::W { 0x66 } else { 0 };
        self.enc(opc(pp, map, op + (sz != Size::B) as u8), sz == Size::Q, rex, reg, rm, tail);
    }
    /// The same with an opcode extension instead of a register.
    #[inline]
    fn int_n(&mut self, sz: Size, op: u8, n: u8, rm: Rm, tail: u8) {
        let rex = sz == Size::B && matches!(rm, Rm::R(r) if r.byte_rex());
        self.int_ext(sz, 0, op, n, rm, tail, rex);
    }
    /// `op` is the same for all sizes but bytes, which do not exist.
    #[inline]
    fn wide(&mut self, sz: Size, map: u8, op: u8, reg: Reg, rm: Rm, tail: u8) {
        debug_assert!(sz != Size::B);
        let pp = if sz == Size::W { 0x66 } else { 0 };
        self.enc(opc(pp, map, op), sz == Size::Q, false, reg.0 & 15, rm, tail);
    }
    /// Immediate of an instruction of this size: 1, 2 or 4 bytes.
    #[inline]
    fn imm(&mut self, sz: Size, v: i32) {
        match sz {
            Size::B => self.u8(v as u8),
            Size::W => self.u16(v as u16),
            _ => self.u32(v as u32),
        }
    }

    // ---- moves ----

    /// Copies a register. B, W and D copy 32 bits (clearing the high half), Q copies 64.
    pub fn mov(&mut self, sz: Size, d: Reg, s: Reg) {
        self.wide(if sz == Size::Q { sz } else { Size::D }, 0, 0x89, s, d.into(), 0);
    }
    /// `mov` of exactly this size: B and W leave the rest of the register.
    pub fn mov_part(&mut self, sz: Size, d: Reg, s: Reg) {
        self.int(sz, 0, 0x88, s, d.into(), 0);
    }
    /// Any 64-bit constant, flags untouched. (5 bytes for a u32, 7 for a negative i32, else 10.)
    pub fn mov_i(&mut self, d: Reg, v: u64) {
        if v <= u32::MAX as u64 {
            if d.0 >= 8 {
                self.u8(0x41);
            }
            self.u8(0xb8 | d.0 & 7);
            self.u32(v as u32);
        } else if v as i32 as i64 as u64 == v {
            self.enc(opc(0, 0, 0xc7), true, false, 0, d.into(), 4);
            self.u32(v as u32);
        } else {
            self.raw(&[0x48 | d.0 >> 3, 0xb8 | d.0 & 7]);
            self.u64(v);
        }
    }
    /// The absolute address of a symbol, as a 64-bit immediate (large code model) or, `short`, a 32-bit one (non-PIC).
    pub fn mov_sym(&mut self, d: Reg, t: RelTarget, off: i64, short: bool) {
        if short {
            if d.0 >= 8 {
                self.u8(0x41);
            }
            self.u8(0xb8 | d.0 & 7);
            self.reloc(RelKind::Abs32, t, off);
        } else {
            self.raw(&[0x48 | d.0 >> 3, 0xb8 | d.0 & 7]);
            self.reloc(RelKind::Abs64, t, off);
        }
    }
    /// `xor d, d`: zeroes the register and clobbers the flags.
    pub fn zero(&mut self, d: Reg) {
        self.int(Size::D, 0, 0x30, d, d.into(), 0);
    }
    /// `mov d, [m]`. B and W leave the rest of the register: prefer [`Asm::movzx`].
    pub fn load(&mut self, sz: Size, d: Reg, m: Mem) {
        self.int(sz, 0, 0x8a, d, m.into(), 0);
    }
    pub fn store(&mut self, sz: Size, m: Mem, s: Reg) {
        self.int(sz, 0, 0x88, s, m.into(), 0);
    }
    /// The immediate is sign-extended to 64 bits for Q.
    pub fn store_i(&mut self, sz: Size, m: Mem, v: i32) {
        self.int_n(sz, 0xc6, 0, m.into(), sz.bytes().min(4) as u8);
        self.imm(sz, v);
    }
    /// Zero-extends `s`, of size `from`, to the whole register.
    pub fn movzx(&mut self, d: Reg, from: Size, s: impl Into<Rm>) {
        self.movzx_to(Size::D, d, from, s);
    }
    pub fn movzx_to(&mut self, to: Size, d: Reg, from: Size, s: impl Into<Rm>) {
        let s = s.into();
        match from {
            Size::B | Size::W => {
                let rex = from == Size::B && matches!(s, Rm::R(r) if r.byte_rex());
                let pp = if to == Size::W { 0x66 } else { 0 };
                self.enc(opc(pp, 1, 0xb6 + from as u8), to == Size::Q, rex, d.0, s, 0);
            }
            _ => self.wide(from, 0, 0x8b, d, s, 0),
        }
    }
    /// Sign-extends `s`, of size `from`, to size `to` (W, D, Q).
    pub fn movsx(&mut self, to: Size, d: Reg, from: Size, s: impl Into<Rm>) {
        let s = s.into();
        match from {
            Size::B | Size::W => {
                let rex = from == Size::B && matches!(s, Rm::R(r) if r.byte_rex());
                let pp = if to == Size::W { 0x66 } else { 0 };
                self.enc(opc(pp, 1, 0xbe + from as u8), to == Size::Q, rex, d.0, s, 0);
            }
            Size::D if to == Size::Q => self.enc(opc(0, 0, 0x63), true, false, d.0, s, 0),
            _ => self.wide(from, 0, 0x8b, d, s, 0),
        }
    }
    pub fn lea(&mut self, sz: Size, d: Reg, m: Mem) {
        self.wide(sz, 0, 0x8d, d, m.into(), 0);
    }
    pub fn movbe_load(&mut self, sz: Size, d: Reg, m: Mem) {
        self.wide(sz, 2, 0xf0, d, m.into(), 0);
    }
    pub fn movbe_store(&mut self, sz: Size, m: Mem, s: Reg) {
        self.wide(sz, 2, 0xf1, s, m.into(), 0);
    }
    pub fn bswap(&mut self, sz: Size, r: Reg) {
        let rex = 0x40 | ((sz == Size::Q) as u8) << 3 | r.0 >> 3;
        if rex != 0x40 {
            self.u8(rex);
        }
        self.raw(&[0x0f, 0xc8 | r.0 & 7]);
    }
    pub fn push(&mut self, r: Reg) {
        if r.0 >= 8 {
            self.u8(0x41);
        }
        self.u8(0x50 | r.0 & 7);
    }
    pub fn pop(&mut self, r: Reg) {
        if r.0 >= 8 {
            self.u8(0x41);
        }
        self.u8(0x58 | r.0 & 7);
    }
    pub fn push_i(&mut self, v: i32) {
        if v as i8 as i32 == v {
            self.raw(&[0x6a, v as u8]);
        } else {
            self.u8(0x68);
            self.u32(v as u32);
        }
    }
    pub fn push_m(&mut self, m: Mem) {
        self.enc(opc(0, 0, 0xff), false, false, 6, m.into(), 0);
    }
    pub fn pop_m(&mut self, m: Mem) {
        self.enc(opc(0, 0, 0x8f), false, false, 0, m.into(), 0);
    }

    // ---- arithmetic ----

    /// `d = d op s` (Cmp: only the flags).
    pub fn alu(&mut self, op: Alu, sz: Size, d: Reg, s: impl Into<Rm>) {
        match s.into() {
            // The form assemblers use between registers.
            Rm::R(s) => self.int(sz, 0, (op as u8) << 3, s, d.into(), 0),
            m => self.int(sz, 0, (op as u8) << 3 | 2, d, m, 0),
        }
    }
    /// `[m] = [m] op s`
    pub fn alu_mr(&mut self, op: Alu, sz: Size, m: Mem, s: Reg) {
        self.int(sz, 0, (op as u8) << 3, s, m.into(), 0);
    }
    /// The immediate is sign-extended to 64 bits for Q.
    pub fn alu_i(&mut self, op: Alu, mut sz: Size, d: impl Into<Rm>, v: i32) {
        let d = d.into();
        if matches!(d, Rm::R(_)) && op == Alu::And && sz == Size::Q && v >= 0 {
            // Same result and flags.
            sz = Size::D;
        }
        // The immediate as the operation sees it.
        let v = if sz == Size::W { v as i16 as i32 } else { v };
        if sz != Size::B && v as i8 as i32 == v {
            self.int_ext(sz, 0, 0x82, op as u8, d, 1, false);
            self.u8(v as u8);
        } else if d == Rm::R(RAX) {
            match sz {
                Size::W => self.u8(0x66),
                Size::Q => self.u8(0x48),
                _ => {}
            }
            self.u8((op as u8) << 3 | 4 | (sz != Size::B) as u8);
            self.imm(sz, v);
        } else {
            self.int_n(sz, 0x80, op as u8, d, sz.bytes().min(4) as u8);
            self.imm(sz, v);
        }
    }
    /// Without choosing a narrower form.
    pub(crate) fn alu_exact(&mut self, op: Alu, sz: Size, d: Rm, v: i32) {
        if op == Alu::And && sz == Size::Q && v >= 0 && matches!(d, Rm::R(_)) {
            if v < 128 {
                self.int_ext(sz, 0, 0x82, op as u8, d, 1, false);
                return self.u8(v as u8);
            }
            if d == Rm::R(RAX) {
                self.raw(&[0x48, 0x25]);
            } else {
                self.int_n(sz, 0x80, op as u8, d, 4);
            }
            return self.u32(v as u32);
        }
        self.alu_i(op, sz, d, v);
    }
    /// With the address of a symbol, on 32 bits.
    pub(crate) fn alu_reloc(&mut self, op: Alu, sz: Size, d: Rm, t: RelTarget, off: i64) {
        self.int_n(sz, 0x80, op as u8, d, 4);
        self.reloc(if sz == Size::Q { RelKind::Abs32S } else { RelKind::Abs32 }, t, off);
    }
    pub(crate) fn store_reloc(&mut self, sz: Size, m: Mem, t: RelTarget, off: i64) {
        self.int_n(sz, 0xc6, 0, m.into(), 4);
        self.reloc(if sz == Size::Q { RelKind::Abs32S } else { RelKind::Abs32 }, t, off);
    }
    pub(crate) fn test_exact(&mut self, sz: Size, a: Rm, v: i32) {
        if a == Rm::R(RAX) {
            match sz {
                Size::W => self.u8(0x66),
                Size::Q => self.u8(0x48),
                _ => {}
            }
            self.u8(0xa8 | (sz != Size::B) as u8);
        } else {
            self.int_n(sz, 0xf6, 0, a, sz.bytes().min(4) as u8);
        }
        self.imm(sz, v);
    }
    /// An opcode extension, on 16, 32 or 64 bits.
    pub(crate) fn wide_n(&mut self, sz: Size, map: u8, op: u8, n: u8, rm: Rm) {
        self.wide(sz, map, op, Reg(n), rm, 0);
    }
    pub fn test(&mut self, sz: Size, a: impl Into<Rm>, b: Reg) {
        self.int(sz, 0, 0x84, b, a.into(), 0);
    }
    pub fn test_i(&mut self, mut sz: Size, a: impl Into<Rm>, v: i32) {
        let a = a.into();
        if let Rm::R(r) = a
            && sz != Size::B
            && v >= 0
        {
            // Same flags with a narrower operation, as long as the sign bit stays 0.
            sz = if v < 0x80 && r.is_gpr() { Size::B } else if sz == Size::Q { Size::D } else { sz };
        }
        if a == Rm::R(RAX) {
            match sz {
                Size::W => self.u8(0x66),
                Size::Q => self.u8(0x48),
                _ => {}
            }
            self.u8(0xa8 | (sz != Size::B) as u8);
        } else {
            self.int_n(sz, 0xf6, 0, a, sz.bytes().min(4) as u8);
        }
        self.imm(sz, v);
    }
    pub fn un(&mut self, op: Un, sz: Size, d: impl Into<Rm>) {
        match op {
            Un::Inc | Un::Dec => self.int_n(sz, 0xfe, op as u8 - 8, d.into(), 0),
            _ => self.int_n(sz, 0xf6, op as u8, d.into(), 0),
        }
    }
    /// `d *= s` (W, D, Q)
    pub fn imul(&mut self, sz: Size, d: Reg, s: impl Into<Rm>) {
        self.wide(sz, 1, 0xaf, d, s.into(), 0);
    }
    /// `d = s * v`
    pub fn imul_i(&mut self, sz: Size, d: Reg, s: impl Into<Rm>, v: i32) {
        if v as i8 as i32 == v {
            self.wide(sz, 0, 0x6b, d, s.into(), 1);
            self.u8(v as u8);
        } else {
            self.wide(sz, 0, 0x69, d, s.into(), sz.bytes().min(4) as u8);
            self.imm(sz, v);
        }
    }
    pub fn shift_i(&mut self, op: Shift, sz: Size, d: impl Into<Rm>, n: u8) {
        if n == 1 {
            self.int_n(sz, 0xd0, op as u8, d.into(), 0);
        } else {
            self.int_n(sz, 0xc0, op as u8, d.into(), 1);
            self.u8(n);
        }
    }
    /// By cl.
    pub fn shift_cl(&mut self, op: Shift, sz: Size, d: impl Into<Rm>) {
        self.int_n(sz, 0xd2, op as u8, d.into(), 0);
    }
    /// shld (`left`) or shrd: shifts `d`, filling it with the bits of `s`. `n`: `None` for cl.
    pub fn shift_double(&mut self, left: bool, sz: Size, d: impl Into<Rm>, s: Reg, n: Option<u8>) {
        let op = if left { 0xa4 } else { 0xac };
        match n {
            Some(n) => {
                self.wide(sz, 1, op, s, d.into(), 1);
                self.u8(n);
            }
            None => self.wide(sz, 1, op + 1, s, d.into(), 0),
        }
    }
    /// The bit goes to CF. (A register index on a memory operand reaches out of it, and is slow.)
    pub fn bt(&mut self, op: BitTest, sz: Size, d: impl Into<Rm>, bit: Reg) {
        self.wide(sz, 1, 0x83 | (op as u8) << 3, bit, d.into(), 0);
    }
    pub fn bt_i(&mut self, op: BitTest, sz: Size, d: impl Into<Rm>, bit: u8) {
        self.wide(sz, 1, 0xba, Reg(op as u8), d.into(), 1);
        self.u8(bit);
    }
    pub fn scan(&mut self, op: BitScan, sz: Size, d: Reg, s: impl Into<Rm>) {
        let (rep, op) = match op {
            BitScan::Bsf => (false, 0xbc),
            BitScan::Bsr => (false, 0xbd),
            BitScan::Tzcnt => (true, 0xbc),
            BitScan::Lzcnt => (true, 0xbd),
            BitScan::Popcnt => (true, 0xb8),
        };
        let s = s.into();
        if sz == Size::W && rep {
            self.u8(0x66);
        }
        let pp = if rep { 0xf3 } else if sz == Size::W { 0x66 } else { 0 };
        self.enc(opc(pp, 1, op), sz == Size::Q, false, d.0, s, 0);
    }
    /// See [`Bmi`] for the role of the operands. `sz`: D or Q.
    pub fn bmi(&mut self, op: Bmi, sz: Size, d: Reg, s1: Reg, rm: impl Into<Rm>) {
        use Bmi::*;
        let (pp, code, ext) = match op {
            Andn => (0, 0xf2, None),
            Pdep => (0xf2, 0xf5, None),
            Pext => (0xf3, 0xf5, None),
            Mulx => (0xf2, 0xf6, None),
            Bzhi => (0, 0xf5, None),
            Bextr => (0, 0xf7, None),
            Shlx => (0x66, 0xf7, None),
            Shrx => (0xf2, 0xf7, None),
            Sarx => (0xf3, 0xf7, None),
            Blsr => (0, 0xf3, Some(1)),
            Blsmsk => (0, 0xf3, Some(2)),
            Blsi => (0, 0xf3, Some(3)),
            Adcx | Adox => {
                let pp = if op == Adcx { 0x66 } else { 0xf3 };
                return self.enc(opc(pp, 2, 0xf6), sz == Size::Q, false, d.0, rm.into(), 0);
            }
        };
        let (reg, v) = match ext {
            Some(n) => (n, d.0),
            None => (d.0, s1.0),
        };
        self.enc_vex(opc(pp, 2, code), sz == Size::Q, false, reg, v, rm.into(), 0);
    }
    /// `d = s` rotated right by `n`, flags untouched (BMI2).
    pub fn rorx(&mut self, sz: Size, d: Reg, s: impl Into<Rm>, n: u8) {
        self.enc_vex(opc(0xf2, 3, 0xf0), sz == Size::Q, false, d.0, 0, s.into(), 1);
        self.u8(n);
    }
    /// `sz`: size of the source. The destination is 32 bits, 64 for Q.
    pub fn crc32(&mut self, sz: Size, d: Reg, s: impl Into<Rm>) {
        let s = s.into();
        if sz == Size::W {
            self.u8(0x66);
        }
        let rex = sz == Size::B && matches!(s, Rm::R(r) if r.byte_rex());
        self.enc(opc(0xf2, 2, 0xf0 + (sz != Size::B) as u8), sz == Size::Q, rex, d.0, s, 0);
    }

    // ---- conditions ----

    /// Sets the low byte only.
    pub fn setcc(&mut self, cc: Cc, d: impl Into<Rm>) {
        let d = d.into();
        let rex = matches!(d, Rm::R(r) if r.byte_rex());
        self.enc(opc(0, 1, 0x90 | cc as u8), false, rex, 0, d, 0);
    }
    /// W, D, Q. A D one clears the high half even when the condition is false.
    pub fn cmov(&mut self, cc: Cc, sz: Size, d: Reg, s: impl Into<Rm>) {
        self.wide(sz, 1, 0x40 | cc as u8, d, s.into(), 0);
    }

    // ---- atomics ----

    /// Prefix of the next instruction.
    pub fn lock(&mut self) {
        self.u8(0xf0);
    }
    /// Always locked with a memory operand.
    pub fn xchg(&mut self, sz: Size, m: impl Into<Rm>, r: Reg) {
        self.int(sz, 0, 0x86, r, m.into(), 0);
    }
    pub fn xadd(&mut self, sz: Size, m: impl Into<Rm>, r: Reg) {
        self.int(sz, 1, 0xc0, r, m.into(), 0);
    }
    /// Compares with rax.
    pub fn cmpxchg(&mut self, sz: Size, m: impl Into<Rm>, new: Reg) {
        self.int(sz, 1, 0xb0, new, m.into(), 0);
    }
    /// Compares with rdx:rax, stores rcx:rbx. `wide`: 16 bytes instead of 8.
    pub fn cmpxchg_pair(&mut self, wide: bool, m: Mem) {
        self.enc(opc(0, 1, 0xc7), wide, false, 1, m.into(), 0);
    }

    // ---- control flow ----

    #[inline]
    fn jump(&mut self, op: u8, label: Label) {
        self.fixups.push(Fixup { at: self.buf.len() as u32, fix: Fix::Jump { label, long: false } });
        self.buf.extend_from_slice(&[op, 0]);
    }
    pub fn jmp(&mut self, l: Label) {
        self.jump(0xeb, l);
    }
    pub fn jcc(&mut self, cc: Cc, l: Label) {
        self.jump(0x70 | cc as u8, l);
    }
    /// Direct call, through the PLT if the linker has to.
    pub fn call(&mut self, s: Sym) {
        self.call_to(RelTarget::Sym(s));
    }
    /// Direct call of a function that may not be in `Ctx`.
    pub fn call_name(&mut self, name: &[u8]) {
        let n = self.name(name);
        self.call_to(RelTarget::Name(n));
    }
    pub fn call_to(&mut self, t: RelTarget) {
        self.u8(0xe8);
        self.reloc(RelKind::Plt32, t, -4);
    }
    /// Direct tail call.
    pub fn jmp_to(&mut self, t: RelTarget) {
        self.u8(0xe9);
        self.reloc(RelKind::Plt32, t, -4);
    }
    /// Conditional tail call.
    pub fn jcc_to(&mut self, cc: Cc, t: RelTarget) {
        self.raw(&[0x0f, 0x80 | cc as u8]);
        self.reloc(RelKind::Plt32, t, -4);
    }
    pub fn call_rm(&mut self, t: impl Into<Rm>) {
        self.enc(opc(0, 0, 0xff), false, false, 2, t.into(), 0);
    }
    pub fn jmp_rm(&mut self, t: impl Into<Rm>) {
        self.enc(opc(0, 0, 0xff), false, false, 4, t.into(), 0);
    }
    pub fn ret(&mut self) {
        self.u8(0xc3);
    }
    /// Also pops `n` bytes.
    pub fn ret_i(&mut self, n: u16) {
        self.u8(0xc2);
        self.u16(n);
    }

    // ---- the rest ----

    pub fn fixed(&mut self, f: Fixed) {
        self.raw(f.bytes());
    }
    pub fn prefetch(&mut self, p: Prefetch, m: Mem) {
        let (op, n) = match p {
            Prefetch::Nta => (0x18, 0),
            Prefetch::T0 => (0x18, 1),
            Prefetch::T1 => (0x18, 2),
            Prefetch::T2 => (0x18, 3),
            Prefetch::W => (0x0d, 1),
            Prefetch::Wt1 => (0x0d, 2),
        };
        self.enc(opc(0, 1, op), false, false, n, m.into(), 0);
    }
    pub fn clflush(&mut self, m: Mem) {
        self.enc(opc(0, 1, 0xae), false, false, 7, m.into(), 0);
    }
    fn string(&mut self, rep: bool, sz: Size, op: u8) {
        if rep {
            self.u8(0xf3);
        }
        match sz {
            Size::W => self.u8(0x66),
            Size::Q => self.u8(0x48),
            _ => {}
        }
        self.u8(op | (sz != Size::B) as u8);
    }
    /// rcx elements from [rsi] to [rdi].
    pub fn rep_movs(&mut self, sz: Size) {
        self.string(true, sz, 0xa4);
    }
    /// rcx times rax to [rdi].
    pub fn rep_stos(&mut self, sz: Size) {
        self.string(true, sz, 0xaa);
    }
    /// One of movs, stos, lods, cmps, scas (by opcode), without rep.
    pub(crate) fn string_op(&mut self, sz: Size, op: u8) {
        self.string(false, sz, op);
    }
    pub fn nop(&mut self, n: usize) {
        put_nops(&mut self.buf, n);
    }
    /// Loads the address of a thread-local variable in rax through `__tls_get_addr`, with the exact bytes linkers rewrite.
    /// The stack must be aligned as for any call; caller-saved registers are lost.
    pub fn tls_general_dynamic(&mut self, s: Sym) {
        self.u8(0x66);
        self.lea(Size::Q, RDI, Mem::of(MemKind::TlsGd, s.0, 0));
        self.raw(&[0x66, 0x66, 0x48]);
        self.call_name(b"__tls_get_addr");
    }
    /// Loads the base of this module's thread-local block in rax; then add [`MemKind::DtpOff`] of each variable. `s`: any
    /// thread-local symbol of the module.
    pub fn tls_local_dynamic(&mut self, s: Sym) {
        self.lea(Size::Q, RDI, Mem::of(MemKind::TlsLd, s.0, 0));
        self.call_name(b"__tls_get_addr");
    }

    // ---- the end ----

    /// Lays out the jumps and hands over the function. The assembler is empty again, ready for the next one.
    pub fn finish(&mut self, sym: Sym) -> Result<Code, String> {
        let mut c = self.finish_raw(sym)?;
        // Names that inline assembly made up are only unique in the function.
        for n in c.names.iter_mut().chain(c.units.iter_mut().flat_map(|u| &mut u.names)).filter(|n| n.first() == Some(&0)) {
            *n = [format!(".L{}$", sym.0).as_bytes(), &n[1..]].concat().into();
        }
        Ok(c)
    }
    pub(crate) fn finish_raw(&mut self, sym: Sym) -> Result<Code, String> {
        let shift = self.relax()?;
        let last = shift.last().copied().unwrap_or(0);
        let place = |p: Pos| (p.at as i64 + shift.get(p.nfix as usize).copied().unwrap_or(last) as i64) as u32;
        // Copy the code, opening the gaps.
        let mut out = Vec::with_capacity(self.buf.len() + last as usize);
        let mut from = 0;
        for f in &self.fixups {
            let at = f.at as usize;
            out.extend_from_slice(&self.buf[from..at]);
            from = at;
            let to = |l: Label| place(self.labels[l.0 as usize]) as i64;
            match f.fix {
                Fix::Jump { label, long } => {
                    let op = self.buf[at];
                    from += 2;
                    if !long {
                        let d = to(label) - out.len() as i64 - 2;
                        out.extend_from_slice(&[op, d as u8]);
                    } else if op == 0xeb {
                        let d = to(label) - out.len() as i64 - 5;
                        out.push(0xe9);
                        out.extend_from_slice(&(d as i32).to_le_bytes());
                    } else {
                        let d = to(label) - out.len() as i64 - 6;
                        out.extend_from_slice(&[0x0f, op + 0x10]);
                        out.extend_from_slice(&(d as i32).to_le_bytes());
                    }
                }
                Fix::Align { log2, max, code } => {
                    let n = padding(out.len() as u32, log2, max) as usize;
                    if code { put_nops(&mut out, n) } else { out.resize(out.len() + n, 0) }
                }
                Fix::Disp { label, tail } => {
                    let add = i32::from_le_bytes(self.buf[at..at + 4].try_into().unwrap());
                    let d = to(label) - out.len() as i64 - 4 - tail as i64 + add as i64;
                    out.extend_from_slice(&(d as i32).to_le_bytes());
                    from += 4;
                }
                Fix::Diff { to: a, from: b, size } => {
                    let n = size as usize;
                    let mut add = [0; 8];
                    add[..n].copy_from_slice(&self.buf[at..at + n]);
                    let d = (to(a) - to(b)).wrapping_add(i64::from_le_bytes(add));
                    out.extend_from_slice(&d.to_le_bytes()[..n]);
                    from += n;
                }
            }
        }
        out.extend_from_slice(&self.buf[from..]);
        let bound = |l: Label| place(self.labels[l.0 as usize]);
        if let Some(l) = self.table_labels.iter().chain(self.blocks.iter().map(|b| &b.1)).chain(self.exports.iter().map(|b| &b.1)).find(|l| !self.is_bound(**l)) {
            return Err(format!("label {} was never placed", l.0));
        }
        let mut code = Code {
            sym,
            align: self.align,
            relocs: self.relocs.iter().map(|&(nfix, r)| Reloc { at: place(Pos { at: r.at, nfix }), ..r }).collect(),
            const_bytes: std::mem::take(&mut self.const_bytes),
            consts: std::mem::take(&mut self.consts),
            tables: std::mem::take(&mut self.tables),
            table_targets: self.table_labels.iter().map(|&l| bound(l)).collect(),
            names: std::mem::take(&mut self.names),
            cfi: self.cfi.iter().map(|&(p, c)| (place(p), c)).collect(),
            rows: Vec::new(),
            debug: None,
            uwtable: self.uwtable,
            eh: self.personality.map(|_| std::mem::take(&mut self.eh)),
            sites: self
                .sites
                .iter()
                .map(|&(a, b, pad, action)| CallSite { start: place(a), end: place(b), pad: pad.map_or(0, bound), action })
                .collect(),
            personality: self.personality,
            blocks: self.blocks.iter().map(|&(b, l)| (b, bound(l))).collect(),
            labels: self.exports.iter().map(|&(n, l)| (n, bound(l))).collect(),
            units: std::mem::take(&mut self.units),
            bytes: out,
        };
        for &(p, n) in &self.rows {
            // Of two at the same offset, only the last has code.
            let at = place(p);
            if code.rows.last().is_some_and(|r| r.0 == at) {
                code.rows.pop();
            }
            code.rows.push((at, n));
        }
        for &(r, l) in &self.from {
            let r = &mut code.relocs[r as usize];
            r.addend += r.at as i64 - bound(l) as i64;
        }
        self.reset();
        Ok(code)
    }
    /// Forgets everything but the allocations.
    pub fn reset(&mut self) {
        self.buf.clear();
        self.labels.clear();
        self.fixups.clear();
        self.align = 0;
        self.relocs.clear();
        self.const_bytes.clear();
        self.consts.clear();
        self.const_map.clear();
        self.tables.clear();
        self.table_labels.clear();
        self.names.clear();
        self.cfi.clear();
        self.rows.clear();
        self.sites.clear();
        self.blocks.clear();
        self.exports.clear();
        self.from.clear();
        self.uniques = 0;
        self.units.clear();
        self.eh = Eh::default();
        self.personality = None;
        self.uwtable = false;
    }
    /// Chooses the size of each jump: all start short, and those that do not reach grow until nothing changes. Returns how
    /// many bytes were added before fixup `i`, for i from 0 to the number of fixups.
    fn relax(&mut self) -> Result<Vec<u32>, String> {
        let mut shift = vec![0u32; self.fixups.len() + 1];
        for round in 0.. {
            let mut s = 0;
            for (i, f) in self.fixups.iter().enumerate() {
                shift[i] = s;
                s += match f.fix {
                    Fix::Jump { long: true, .. } => 3 + (self.buf[f.at as usize] != 0xeb) as u32,
                    Fix::Align { log2, max, .. } => padding(f.at + s, log2, max),
                    _ => 0,
                };
            }
            *shift.last_mut().unwrap() = s;
            // Each round is linear; past a few, stop trying to be exact.
            let reach = if round < 10 { 127 } else { 0 };
            let mut changed = false;
            for (i, f) in self.fixups.iter_mut().enumerate() {
                if let Fix::Diff { to, from, .. } = f.fix
                    && [to, from].iter().any(|l| self.labels[l.0 as usize] == UNBOUND)
                {
                    return Err("assembly: distance to a label that does not exist".into());
                }
                let (Fix::Jump { label, .. } | Fix::Disp { label, .. }) = f.fix else { continue };
                let p = self.labels[label.0 as usize];
                if p == UNBOUND {
                    return Err(format!("label {} was never placed", label.0));
                }
                if let Fix::Jump { long, .. } = &mut f.fix
                    && !*long
                {
                    let to = p.at + shift[p.nfix as usize];
                    let d = to as i64 - (f.at + shift[i] + 2) as i64;
                    if !(-128..=127).contains(&d) || reach == 0 {
                        *long = true;
                        changed = true;
                    }
                }
            }
            if !changed {
                break;
            }
        }
        Ok(shift)
    }

}

#[inline]
fn padding(at: u32, log2: u8, max: u16) -> u32 {
    let n = at.wrapping_neg() & ((1 << log2) - 1);
    if n > max as u32 { 0 } else { n }
}

/// The recommended multi-byte nops, 9 bytes at most each (with up to one prefix more: 10).
pub(crate) fn put_nops(out: &mut Vec<u8>, mut n: usize) {
    const NOPS: [&[u8]; 11] = [
        &[],
        &[0x90],
        &[0x66, 0x90],
        &[0x0f, 0x1f, 0x00],
        &[0x0f, 0x1f, 0x40, 0x00],
        &[0x0f, 0x1f, 0x44, 0x00, 0x00],
        &[0x66, 0x0f, 0x1f, 0x44, 0x00, 0x00],
        &[0x0f, 0x1f, 0x80, 0x00, 0x00, 0x00, 0x00],
        &[0x0f, 0x1f, 0x84, 0x00, 0x00, 0x00, 0x00, 0x00],
        &[0x66, 0x0f, 0x1f, 0x84, 0x00, 0x00, 0x00, 0x00, 0x00],
        &[0x66, 0x2e, 0x0f, 0x1f, 0x84, 0x00, 0x00, 0x00, 0x00, 0x00],
    ];
    while n > 0 {
        let k = n.min(10);
        out.extend_from_slice(NOPS[k]);
        n -= k;
    }
}
