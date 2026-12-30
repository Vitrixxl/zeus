//! A compiled function: what a code generator hands to the object writer.
use crate::asm::Reg;
use zeus_ir::{Block, Func, Op, Sym, Val};

/// ELF's numbers for x86-64.
#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
#[repr(u8)]
pub enum RelKind {
    Abs64 = 1,
    Pc32 = 2,
    Plt32 = 4,
    GotPcRel = 9,
    Abs32 = 10,
    Abs32S = 11,
    Abs16 = 12,
    Pc16 = 13,
    Abs8 = 14,
    Pc8 = 15,
    DtpOff64 = 17,
    TpOff64 = 18,
    TlsGd = 19,
    TlsLd = 20,
    DtpOff32 = 21,
    GotTpOff = 22,
    TpOff32 = 23,
    Pc64 = 24,
    Size32 = 32,
    Size64 = 33,
    GotPcRelX = 41,
    RexGotPcRelX = 42,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug, Hash)]
pub enum RelTarget {
    Sym(Sym),
    /// Entry of [`Code::consts`].
    Const(u32),
    /// Entry of [`Code::tables`].
    Table(u32),
    /// Entry of [`Code::names`]: a symbol known by its name only (runtime functions, inline assembly).
    Name(u32),
    /// The function itself; the addend is an offset in it.
    Here,
}

/// `field at `at` = target + addend`, PC-relative kinds subtracting the address of the field (so call and RIP-relative
/// addends include the usual -4).
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Reloc {
    pub at: u32,
    pub kind: RelKind,
    pub target: RelTarget,
    pub addend: i64,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum TableKind {
    /// 4 bytes per entry: target - start of the table.
    Rel32,
    /// 8 bytes per entry: absolute addresses.
    Abs64,
}

/// A jump table, in read-only data. Its entries are `Code::table_targets[first..first + len]`.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct JumpTable {
    pub kind: TableKind,
    pub first: u32,
    pub len: u32,
}

/// Bytes of [`Code::const_bytes`]; the alignment is the length rounded up to a power of two, 32 at most.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Const {
    pub off: u32,
    pub len: u32,
}

/// Call frame information: what an unwinder must know from this point on. A function starts with CFA = rsp + 8 and the
/// return address at CFA - 8.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Cfi {
    /// CFA = register + offset.
    DefCfa(Reg, i32),
    CfaOffset(i32),
    CfaReg(Reg),
    /// This register is saved at CFA + offset (a negative multiple of 8).
    Save(Reg, i32),
    /// It holds its original value again.
    Restore(Reg),
    /// Pushes the whole state (before an epilogue in the middle of a function)...
    Remember,
    /// ... and pops it (after its `ret`).
    Recall,
}

/// Calls in `start..end` unwind to `pad` (0: no landing pad, the unwinder goes on).
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct CallSite {
    pub start: u32,
    pub end: u32,
    pub pad: u32,
    /// 0 for cleanup only, or 1 + index in [`Eh::pads`].
    pub action: u32,
}

/// Exception tables of a function.
#[derive(Clone, Default, Debug, PartialEq)]
pub struct Eh {
    /// Type infos; `None` catches everything. Selector value of entry `i`: i + 1.
    pub types: Vec<Option<Sym>>,
    /// Exception specifications: selector value of the one starting at `i`: -(i + 1). Each is 1-based type ids then 0.
    pub filters: Vec<u32>,
    /// Selector values each landing pad looks for, in order; 0 is a cleanup, always last.
    pub pads: Vec<Vec<i32>>,
}

impl Eh {
    /// The selector value of a type info (`None`: catch-all): what `llvm.eh.typeid.for` returns.
    pub fn type_id(&mut self, ty: Option<Sym>) -> i32 {
        if let Some(i) = self.types.iter().position(|&t| t == ty) {
            return i as i32 + 1;
        }
        self.types.push(ty);
        self.types.len() as i32
    }
    /// Registers a LandingPad instruction. Returns the `action` of the call sites that lead there.
    pub fn landing_pad(&mut self, f: &Func, v: Val) -> Result<u32, String> {
        let i = *f.inst(v);
        let info = |f: &Func, v: Val| -> Result<Option<Sym>, String> {
            let c = f.inst(v);
            match c.op {
                Op::SymAddr if c.sym_off() == 0 => Ok(Some(Sym(c.a))),
                Op::IConst | Op::Zero if c.imm() == 0 => Ok(None),
                _ => Err("landing pad clause that is not a symbol".into()),
            }
        };
        let mut list = Vec::new();
        for n in 0..i.b {
            let at = (i.a + 2 * n) as usize;
            let (filter, val) = (f.extra[at] != 0, Val(f.extra[at + 1]));
            if !filter {
                let ty = info(f, val)?;
                list.push(self.type_id(ty));
                continue;
            }
            let vals = match f.op(val) {
                Op::AggConst => f.extra_vals(f.inst(val).a, f.inst(val).b).to_vec(),
                // An empty array: nothing may be thrown.
                _ => Vec::new(),
            };
            let mut ids = Vec::new();
            for v in vals {
                let ty = info(f, v)?;
                ids.push(self.type_id(ty) as u32);
            }
            ids.push(0);
            let at = self.filters.windows(ids.len()).position(|w| w == ids).unwrap_or_else(|| {
                self.filters.extend_from_slice(&ids);
                self.filters.len() - ids.len()
            });
            list.push(-(at as i32 + 1));
        }
        if i.flags.has(zeus_ir::Fl::CLEANUP) {
            if list.is_empty() {
                return Ok(0);
            }
            list.push(0);
        }
        if let Some(i) = self.pads.iter().position(|p| *p == list) {
            return Ok(i as u32 + 1);
        }
        self.pads.push(list);
        Ok(self.pads.len() as u32)
    }
}

/// A compiled function. All offsets are final and in increasing order.
#[derive(Clone, Debug)]
pub struct Code {
    pub sym: Sym,
    pub bytes: Vec<u8>,
    /// log2 of the alignment of the first byte.
    pub align: u8,
    pub relocs: Vec<Reloc>,
    pub const_bytes: Vec<u8>,
    pub consts: Vec<Const>,
    pub tables: Vec<JumpTable>,
    /// Offsets in `bytes`.
    pub table_targets: Vec<u32>,
    pub names: Vec<Box<[u8]>>,
    pub cfi: Vec<(u32, Cfi)>,
    /// With `-g`: from this offset on, the code comes from that place of `debug` (1 + its index).
    pub rows: Vec<(u32, u32)>,
    pub debug: Option<Box<zeus_ir::Debug>>,
    /// Emit an unwind table entry even though nothing here can unwind.
    pub uwtable: bool,
    /// Can only be there with call sites; needs `personality`.
    pub eh: Option<Eh>,
    pub sites: Vec<CallSite>,
    pub personality: Option<Sym>,
    /// Where blocks whose address is taken ended up.
    pub blocks: Vec<(Block, u32)>,
    /// Labels that inline assembly named: entry of `names`, offset.
    pub labels: Vec<(u32, u32)>,
    /// Other sections and symbols that inline assembly defined.
    pub units: Vec<crate::object::AsmUnit>,
}
