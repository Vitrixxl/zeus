//! A module: what is shared and read-only while functions compile ([`Ctx`]), and the functions themselves.
use crate::{Func, Ty, Types, flags, util::Map};

flags! {
    /// What is known of a function, or of one call.
    FnAttr: u32 {
        NOUNWIND = 0,
        NORETURN = 1,
        /// Neither reads nor writes memory the caller can see.
        READNONE = 2,
        READONLY = 3,
        WRITEONLY = 4,
        /// Only touches memory through its pointer arguments (and memory the program cannot see).
        ARGMEMONLY = 5,
        WILLRETURN = 6,
        RETURNS_TWICE = 7,
        NOINLINE = 8,
        ALWAYSINLINE = 9,
        COLD = 10,
        /// Must not be treated as the libc function of that name.
        NOBUILTIN = 11,
        /// Returns fresh memory nobody else points to.
        ALLOC = 12,
        // The ones below only make sense on a function, not on a call.
        INLINEHINT = 16,
        OPTSIZE = 17,
        MINSIZE = 18,
        OPTNONE = 19,
        NAKED = 20,
        /// Needs an unwind table entry.
        UWTABLE = 21,
        NOREDZONE = 22,
        /// Keep a frame pointer.
        FRAMEPOINTER = 23,
        NORECURSE = 24,
        STRICTFP = 25,
        /// Stack probes for large frames (Rust: "probe-stack"="inline-asm").
        PROBESTACK = 26,
        HOT = 27,
        /// Loops without side effects end.
        MUSTPROGRESS = 28,
        /// A canary under the return address: if there is an array of 8 characters or more; if there is any array or a local whose address leaves; always.
        SSP = 29,
        SSPSTRONG = 30,
        SSPREQ = 31,
        /// Called with a stack that may not be aligned.
        REALIGN = 13,
    }
}

flags! {
    /// Attributes of a parameter or of a return value.
    ParamAttr: u32 {
        ZEXT = 0, SEXT = 1, INREG = 2, SRET = 3,
        /// The pointed bytes are copied on the stack (see [`Param::size`]).
        BYVAL = 4,
        NEST = 5, NOALIAS = 6, NONNULL = 7, READONLY = 8, READNONE = 9, WRITEONLY = 10,
        /// The callee keeps no copy of the pointer.
        NOCAPTURE = 11,
        /// The function returns this argument.
        RETURNED = 12,
        NOUNDEF = 13, SWIFTSELF = 14, SWIFTERROR = 15, NOFREE = 16,
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Default, Debug)]
pub struct Param {
    pub attrs: ParamAttr,
    /// log2 of the alignment, 0 when unknown. For BYVAL: that of the copy.
    pub align: u8,
    /// Bytes known to be dereferenceable. For BYVAL: size of the copy.
    pub size: u32,
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Default, Debug)]
#[repr(u8)]
pub enum CallConv {
    #[default]
    C,
    Fast,
    Cold,
    /// Everything but the return register is preserved by the callee.
    PreserveMost,
    PreserveAll,
    Win64,
    Tail,
    /// Nothing is preserved but the frame pointer: arguments in as many registers as there are (interpreters that jump from one operation to the next).
    PreserveNone,
    RegCall,
    /// Any other: a code generator must refuse it.
    Other,
}

/// A signature with everything a caller must know. Interned: compare the ids.
#[derive(Clone, PartialEq, Eq, Hash, Default, Debug)]
pub struct Sig {
    pub ret: Ty,
    pub params: Box<[Ty]>,
    pub vararg: bool,
    pub cc: CallConv,
    pub ret_attr: Param,
    /// Never longer than the arguments; missing entries are the default. May go past `params` (variadic calls).
    pub param_attrs: Box<[Param]>,
}

impl Sig {
    #[inline]
    pub fn attr(&self, i: usize) -> Param {
        self.param_attrs.get(i).copied().unwrap_or_default()
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
#[repr(transparent)]
pub struct SigId(pub u32);

/// A function, a global variable or an alias.
#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug, PartialOrd, Ord)]
#[repr(transparent)]
pub struct Sym(pub u32);

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
#[repr(u8)]
pub enum Linkage {
    #[default]
    External,
    /// May be missing at link time (address null).
    ExternWeak,
    /// Has a body for the optimizer, is emitted elsewhere.
    AvailableExternally,
    LinkOnce,
    LinkOnceOdr,
    Weak,
    WeakOdr,
    Common,
    /// llvm.global_ctors and the like: read into [`Ctx::ctors`] instead, never emitted.
    Appending,
    Internal,
    Private,
}

impl Linkage {
    /// Not visible out of this object.
    pub const fn is_local(self) -> bool {
        matches!(self, Linkage::Internal | Linkage::Private)
    }
    /// The definition may be replaced by another one that behaves differently: do not look into it.
    pub const fn is_interposable(self) -> bool {
        matches!(self, Linkage::Weak | Linkage::LinkOnce | Linkage::Common | Linkage::ExternWeak)
    }
    /// Can be dropped when nothing in this module uses it.
    pub const fn is_discardable(self) -> bool {
        matches!(
            self,
            Linkage::Internal | Linkage::Private | Linkage::LinkOnce | Linkage::LinkOnceOdr | Linkage::AvailableExternally
        )
    }
    /// ELF weak binding.
    pub const fn is_weak(self) -> bool {
        matches!(
            self,
            Linkage::ExternWeak | Linkage::LinkOnce | Linkage::LinkOnceOdr | Linkage::Weak | Linkage::WeakOdr
        )
    }
}

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
pub enum Visibility {
    #[default]
    Default,
    Hidden,
    Protected,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
pub enum Tls {
    #[default]
    No,
    GeneralDynamic,
    LocalDynamic,
    InitialExec,
    LocalExec,
}

/// A piece of [`Ctx::strtab`].
#[derive(Copy, Clone, PartialEq, Eq, Debug, Default, Hash)]
pub struct Str {
    pub off: u32,
    pub len: u32,
}

#[derive(Copy, Clone, PartialEq, Debug)]
pub enum Init {
    /// Declared here, defined elsewhere.
    Extern,
    Zero,
    /// `size` bytes at `off` in [`Ctx::data`], and the relocations `relocs.0..relocs.1` of [`Ctx::relocs`], sorted.
    Bytes { off: usize, relocs: (u32, u32) },
}

#[derive(Copy, Clone, PartialEq, Debug)]
pub enum SymKind {
    /// `body` indexes [`Module::funcs`]; `None` for a declaration.
    Func { sig: SigId, body: Option<u32>, attrs: FnAttr },
    Data { size: u64, init: Init, constant: bool },
    Alias { target: Sym, offset: i64 },
    /// The address is what the resolver function returns.
    IFunc { resolver: Sym },
}

#[derive(Clone, Debug)]
pub struct Symbol {
    /// The final name in the object file (no `\x01` prefix left).
    pub name: Str,
    pub kind: SymKind,
    pub linkage: Linkage,
    pub visibility: Visibility,
    pub tls: Tls,
    /// The address does not matter: identical ones can be merged.
    pub unnamed_addr: bool,
    /// Known to resolve in the same linked image: no GOT nor PLT needed.
    pub dso_local: bool,
    /// Listed in llvm.used or llvm.compiler.used: never drop it.
    pub used: bool,
    /// A variable whose address is never stored, passed on nor returned: a pointer that comes from a load, a parameter or a call
    /// does not lead to it (one that comes from a phi or a select may: look at their inputs), and functions of other modules
    /// neither read nor write it, unless they call back into this one. Set by `ipo::globals`; a pass that hands an address to a new function
    /// must call [`Ctx::lend`].
    pub unescaped: bool,
    /// A variable that is one integer, and what it can hold (signed): every store in the program was seen. Set by `ipo::globals`.
    pub range: Option<(i64, i64)>,
    /// log2 of the alignment.
    pub align: u8,
    pub section: Str,
    /// 1 + index in [`Ctx::comdats`], 0 for none.
    pub comdat: u32,
    /// Extensions this function may use on top of the target's ("target-features").
    pub feat: crate::Feat,
    /// Bytes put before a function's entry point, and right after it (prefix/prologue data). Rarely present.
    pub prefix: Str,
}

impl Symbol {
    pub fn new(name: Str, kind: SymKind) -> Symbol {
        Symbol {
            name,
            kind,
            linkage: Linkage::External,
            visibility: Visibility::Default,
            tls: Tls::No,
            unnamed_addr: false,
            dso_local: false,
            used: false,
            unescaped: false,
            range: None,
            align: 0,
            section: Str::default(),
            comdat: 0,
            feat: crate::Feat::NONE,
            prefix: Str::default(),
        }
    }
    pub fn is_func(&self) -> bool {
        matches!(self.kind, SymKind::Func { .. } | SymKind::IFunc { .. })
    }
    pub fn is_decl(&self) -> bool {
        matches!(self.kind, SymKind::Func { body: None, .. } | SymKind::Data { init: Init::Extern, .. })
    }
}

/// `*(at) = sym + addend`, or `sym + addend - minus` truncated to 4 bytes for relative tables.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct DataReloc {
    /// Offset from the start of the symbol's own bytes.
    pub at: u64,
    pub sym: Sym,
    pub addend: i64,
    /// `Rel32`: 32-bit `sym + addend - address of this field`.
    pub kind: DataRelocKind,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum DataRelocKind {
    Abs64,
    Abs32,
    Rel32,
    Rel64,
    /// Address of block `addend` of the function `sym`.
    Block64,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum ComdatKind {
    Any,
    ExactMatch,
    Largest,
    NoDeduplicate,
    SameSize,
}

/// Type descriptors of type-based alias analysis.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct TbaaType {
    /// (offset, type) of each member; for a scalar, its parent at offset 0. Empty for a root.
    pub members: Box<[(u64, u32)]>,
}

/// An access: a scalar `access` at `offset` in a `base`.
#[derive(Copy, Clone, Debug, PartialEq, Eq, Hash)]
pub struct TbaaTag {
    pub base: u32,
    pub access: u32,
    pub offset: u64,
    /// Points to memory that never changes.
    pub constant: bool,
}

/// Everything functions share. Read-only while they compile in parallel.
#[derive(Default)]
pub struct Ctx {
    pub types: Types,
    pub strtab: Vec<u8>,
    pub syms: Vec<Symbol>,
    pub sigs: Vec<Sig>,
    sig_map: Map<Sig, SigId>,
    /// Initial bytes of all variables, back to back; relocated places hold zeros.
    pub data: Vec<u8>,
    pub relocs: Vec<DataReloc>,
    /// Bytes of constants that the program leaves undefined: (variable, first, end), sorted. [`Ctx::data`] holds zeros there. A missing one
    /// only costs speed.
    pub holes: Vec<(Sym, u64, u64)>,
    pub comdats: Vec<(Str, ComdatKind)>,
    /// (priority, function, associated data)
    pub ctors: Vec<(u32, Sym, Option<Sym>)>,
    pub dtors: Vec<(u32, Sym, Option<Sym>)>,
    pub module_asm: Vec<u8>,
    pub source_name: Str,
    pub triple: Str,
    pub tbaa_types: Vec<TbaaType>,
    /// Name of each of them (`!"int"`), or empty when a reader did not keep them: lets the linker match types across modules.
    pub tbaa_names: Vec<Str>,
    /// [`crate::Alias::tbaa`] holds 1 + an index in there.
    pub tbaa_tags: Vec<TbaaTag>,
    /// Module flags "PIC Level" and "PIE Level" (0: position-dependent).
    pub pic: u8,
    pub pie: u8,
    /// Runtime functions the code generator may call, numbered by `zeus_legal`, with their signatures.
    pub runtime: Vec<(Sym, SigId)>,
    /// By `SigId`: the signature once its types are ones the machine has, for SSE2, AVX and AVX2. Also filled by `zeus_legal`.
    pub legal_sigs: Vec<[SigId; 3]>,
}

#[derive(Default)]
pub struct Module {
    pub ctx: Ctx,
    pub funcs: Vec<Func>,
}

impl Ctx {
    pub fn str(&mut self, s: &[u8]) -> Str {
        if s.is_empty() {
            return Str::default();
        }
        let off = self.strtab.len() as u32;
        self.strtab.extend_from_slice(s);
        Str { off, len: s.len() as u32 }
    }
    #[inline]
    pub fn bytes(&self, s: Str) -> &[u8] {
        &self.strtab[s.off as usize..(s.off + s.len) as usize]
    }
    pub fn name(&self, s: Sym) -> &[u8] {
        self.bytes(self.syms[s.0 as usize].name)
    }
    #[inline]
    pub fn sym(&self, s: Sym) -> &Symbol {
        &self.syms[s.0 as usize]
    }
    pub fn add_sym(&mut self, s: Symbol) -> Sym {
        self.syms.push(s);
        Sym(self.syms.len() as u32 - 1)
    }
    pub fn sig(&mut self, s: Sig) -> SigId {
        if let Some(&id) = self.sig_map.get(&s) {
            return id;
        }
        let id = SigId(self.sigs.len() as u32);
        self.sigs.push(s.clone());
        self.sig_map.insert(s, id);
        id
    }
    /// The number of a signature already known.
    pub fn find_sig(&self, s: &Sig) -> Option<SigId> {
        self.sig_map.get(s).copied()
    }
    #[inline]
    pub fn get_sig(&self, s: SigId) -> &Sig {
        &self.sigs[s.0 as usize]
    }
    /// Initial bytes of a variable, when it has some of its own.
    pub fn init_bytes(&self, s: Sym) -> Option<&[u8]> {
        match self.sym(s).kind {
            SymKind::Data { size, init: Init::Bytes { off, .. }, .. } => Some(&self.data[off..off + size as usize]),
            _ => None,
        }
    }
    pub fn init_relocs(&self, s: Sym) -> &[DataReloc] {
        match self.sym(s).kind {
            SymKind::Data { init: Init::Bytes { relocs: (a, b), .. }, .. } => &self.relocs[a as usize..b as usize],
            _ => &[],
        }
    }
    /// For readers: `n` bytes of `s` from `at` on have no value. [`Ctx::sort_holes`] once the module is read.
    pub fn add_hole(&mut self, s: Sym, at: u64, n: u64) {
        let known = matches!(self.syms.get(s.0 as usize), Some(Symbol { kind: SymKind::Data { constant: true, .. }, .. }));
        if !known || n == 0 || self.holes.len() > 1 << 20 {
            return;
        }
        match self.holes.last_mut() {
            Some(h) if h.0 == s && h.2 == at => h.2 += n,
            _ => self.holes.push((s, at, at + n)),
        }
    }
    pub fn sort_holes(&mut self) {
        self.holes.sort_unstable_by_key(|h| (h.0.0, h.1));
    }
    /// The undefined bytes of a variable.
    pub fn holes_of(&self, s: Sym) -> &[(Sym, u64, u64)] {
        let a = self.holes.partition_point(|h| h.0.0 < s.0);
        let n = self.holes[a..].partition_point(|h| h.0 == s);
        &self.holes[a..a + n]
    }
    /// The part of bytes `a..b` of a variable that runs from its first defined byte to its last one: empty when there is none.
    pub fn defined_part(&self, s: Sym, mut a: u64, mut b: u64) -> (u64, u64) {
        let h = self.holes_of(s);
        // Neighbours may have been noted apart.
        h.iter().for_each(|h| if h.1 <= a && h.2 > a { a = h.2.min(b) });
        h.iter().rev().for_each(|h| if h.2 >= b && h.1 < b { b = h.1.max(a) });
        (a, b)
    }
    /// `v`, a value of `f`, is passed to a function that did not get it before, or stored where it was not: the variables it may point to are
    /// [`Symbol::unescaped`] no more. For passes that move code to a function of its own.
    pub fn lend(&mut self, f: &crate::Func, v: crate::Val) {
        use crate::Op;
        if !f.ty(v).is_ptr() {
            return;
        }
        let mut seen = vec![v];
        let mut k = 0;
        while k < seen.len() {
            let p = seen[k];
            let i = f.inst(p);
            k += 1;
            let mut from = |o: crate::Val| {
                if !seen.contains(&o) {
                    seen.push(o);
                }
            };
            match i.op {
                Op::SymAddr => {
                    if let Some(s) = self.syms.get_mut(i.a as usize) {
                        s.unescaped = false;
                    }
                }
                Op::Gep | Op::Freeze | Op::BitCast => from(i.va()),
                Op::Phi => f.phi_pairs(p).for_each(|x| from(x.0)),
                Op::Select => {
                    from(i.vb());
                    from(i.vc());
                }
                _ => {}
            }
        }
    }
    /// Can two accesses with these tags (as in [`crate::Alias::tbaa`], 0 for none) overlap?
    pub fn tbaa_may_alias(&self, a: u32, b: u32) -> bool {
        if a == 0 || b == 0 || a == b {
            return true;
        }
        let (a, b) = (self.tbaa_tags[a as usize - 1], self.tbaa_tags[b as usize - 1]);
        self.tbaa_reaches(a, b) || self.tbaa_reaches(b, a)
    }
    /// Walks down from the base type of `a` to its access; true if it meets the base type of `b` where both can overlap.
    /// Different roots answer true.
    fn tbaa_reaches(&self, a: TbaaTag, b: TbaaTag) -> bool {
        let (mut ty, mut off) = (a.base, a.offset);
        loop {
            if ty == b.base {
                return off == b.offset || a.access == a.base || b.access == b.base;
            }
            let members = &self.tbaa_types[ty as usize].members;
            // The last member that starts at or before the offset.
            let Some(&(at, next)) = members.iter().rev().find(|m| m.0 <= off) else {
                // Reached a root without meeting b: they alias only if b lives under another root.
                return self.tbaa_root(b.base) != ty;
            };
            (ty, off) = (next, off - at);
        }
    }
    fn tbaa_root(&self, mut ty: u32) -> u32 {
        while let Some(&(_, next)) = self.tbaa_types[ty as usize].members.first() {
            ty = next;
        }
        ty
    }
}
