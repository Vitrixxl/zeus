//! ELF64 relocatable files.
//!
//! First every function, variable and table gets a place (section, offset); then bytes are copied once, straight into the
//! output, and relocations are either applied on the spot (same section, not replaceable) or written for the linker.
use crate::code::*;
use crate::unwind;
use zeus_ir::{util::Map, *};

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
pub struct Options {
    /// One section per function, or per variable, for `--gc-sections`.
    pub function_sections: bool,
    pub data_sections: bool,
}

pub const PROGBITS: u32 = 1;
const SYMTAB: u32 = 2;
const STRTAB: u32 = 3;
const RELA: u32 = 4;
pub const NOTE: u32 = 7;
pub const NOBITS: u32 = 8;
pub const INIT_ARRAY: u32 = 14;
pub const FINI_ARRAY: u32 = 15;
pub const PREINIT_ARRAY: u32 = 16;
const GROUP: u32 = 17;
const SYMTAB_SHNDX: u32 = 18;
const UNWIND: u32 = 0x7000_0001;

pub const W: u64 = 1;
pub const A: u64 = 2;
pub const X: u64 = 4;
pub const M: u64 = 0x10;
pub const S: u64 = 0x20;
const INFO_LINK: u64 = 0x40;
pub const G: u64 = 0x200;
pub const T: u64 = 0x400;

const COMMON: u32 = 0xfff2;
const ABS: u32 = 0xfff1;

/// In a section of assembly: subtract this target from the next relocation. Both are in one section, so that only the difference is
/// written. (ELF gives this number to the size of a symbol, which nothing here asks for.)
pub const MINUS: RelKind = RelKind::Size32;

/// A section of module-level or inline assembly.
#[derive(Clone, Debug, Default)]
pub struct AsmSection {
    pub name: Box<[u8]>,
    pub kind: u32,
    pub flags: u64,
    pub entsize: u64,
    /// Signature of the comdat group, or empty.
    pub group: Box<[u8]>,
    pub align: u8,
    pub bytes: Vec<u8>,
    /// Targets: Name (in [`AsmUnit::names`]) or Here (this section).
    pub relocs: Vec<Reloc>,
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum AsmPlace {
    Undefined,
    /// Section number, offset.
    At(u32, u64),
    Absolute(u64),
    /// Size, alignment.
    Common(u64, u64),
    /// Another name plus an offset (`.set`).
    Same(u32, i64),
}

#[derive(Copy, Clone, Debug)]
pub struct AsmSymbol {
    pub place: AsmPlace,
    /// ELF's numbers. Binding: 0 local, 1 global, 2 weak.
    pub bind: u8,
    pub vis: u8,
    pub kind: u8,
    pub size: u64,
}

/// What assembly text defines.
#[derive(Clone, Debug, Default)]
pub struct AsmUnit {
    pub sections: Vec<AsmSection>,
    pub names: Vec<Box<[u8]>>,
    /// Same length as `names`.
    pub symbols: Vec<AsmSymbol>,
}

/// Where something was put. Section 0: nowhere.
#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
struct Place {
    sec: u32,
    off: u64,
}

/// What a relocation points to, once symbols have a place.
#[derive(Copy, Clone, Debug)]
enum To {
    /// Always through this symbol.
    Sym(Sym),
    /// A place in a section, through the section's symbol.
    At(Place),
    /// A local symbol by number.
    Local(u32),
    /// Entry of `Obj::extra`.
    Extra(u32),
}

struct Fix {
    at: u64,
    kind: RelKind,
    to: To,
    addend: i64,
}

#[derive(Default)]
struct Sec<'a> {
    name: u32,
    kind: u32,
    flags: u64,
    align: u8,
    entsize: u64,
    size: u64,
    /// Contents, by increasing offset; holes are zeros (nops in code).
    parts: Vec<(u64, &'a [u8])>,
    owned: Vec<(u64, Vec<u8>)>,
    /// Relocations of what was built here; those of functions and variables are read from them.
    fixes: Vec<Fix>,
    codes: Vec<(u64, u32)>,
    datas: Vec<(u64, Sym)>,
    units: Vec<(u64, u32, u32)>,
    rela: Vec<u8>,
    rela_index: u32,
    /// Its place in the file.
    at: u64,
    /// Number of its symbol, 0 if nothing needed it.
    symbol: u32,
}

/// Names seen in assembly or asked for by the code generator that match no `Sym`.
struct Extra {
    name: u32,
    index: u32,
    place: Place,
    abs: Option<u64>,
    common: Option<(u64, u64)>,
    bind: u8,
    vis: u8,
    kind: u8,
    size: u64,
}

struct Obj<'a> {
    ctx: &'a Ctx,
    target: &'a Target,
    opt: &'a Options,
    codes: &'a [Code],
    secs: Vec<Sec<'a>>,
    by_name: Map<(Vec<u8>, u32), u32>,
    /// Usual sections, by [`Std`].
    std: [u32; 24],
    shstr: Vec<u8>,
    strtab: Vec<u8>,
    /// By `Sym`.
    places: Vec<Place>,
    code_at: Vec<Place>,
    /// By `Sym`: index in the symbol table, 0 if none yet. High bit: in `globals`.
    index: Vec<u32>,
    locals: Vec<u8>,
    globals: Vec<u8>,
    /// Section numbers that do not fit in 16 bits.
    big_shndx: Vec<(u32, u32)>,
    /// First symbol number of the constants of each function; numbers are in `const_syms`.
    const_first: Vec<u32>,
    const_syms: Vec<To>,
    tables: Vec<Vec<Place>>,
    names: Map<&'a [u8], Sym>,
    extra: Vec<Extra>,
    extra_map: Map<Vec<u8>, u32>,
    /// Names with a version, by the plain names that assembly gives them.
    versions: Map<Vec<u8>, Vec<u8>>,
    units: Vec<&'a AsmUnit>,
    /// By `Sym`: index in `codes`, or `u32::MAX`.
    code_of: Vec<u32>,
    /// Group sections by comdat name: (section, members).
    groups: Vec<(u32, Vec<u32>, bool, Vec<u8>)>,
    group_map: Map<Vec<u8>, u32>,
}

#[derive(Copy, Clone)]
#[repr(usize)]
enum Std {
    Text,
    Unlikely,
    Hot,
    Rodata,
    Data,
    Bss,
    RelRo,
    Tdata,
    Tbss,
    Cst4,
    Cst8,
    Cst16,
    Cst32,
    Str1,
    Str2,
    Str4,
    EhFrame,
    Lsda,
}

const STD: [(&str, u32, u64, u64); 18] = [
    (".text", PROGBITS, A | X, 0),
    (".text.unlikely.", PROGBITS, A | X, 0),
    (".text.hot.", PROGBITS, A | X, 0),
    (".rodata", PROGBITS, A, 0),
    (".data", PROGBITS, A | W, 0),
    (".bss", NOBITS, A | W, 0),
    (".data.rel.ro", PROGBITS, A | W, 0),
    (".tdata", PROGBITS, A | W | T, 0),
    (".tbss", NOBITS, A | W | T, 0),
    (".rodata.cst4", PROGBITS, A | M, 4),
    (".rodata.cst8", PROGBITS, A | M, 8),
    (".rodata.cst16", PROGBITS, A | M, 16),
    (".rodata.cst32", PROGBITS, A | M, 32),
    (".rodata.str1.1", PROGBITS, A | M | S, 1),
    (".rodata.str2.2", PROGBITS, A | M | S, 2),
    (".rodata.str4.4", PROGBITS, A | M | S, 4),
    (".eh_frame", UNWIND, A, 0),
    (".gcc_except_table", PROGBITS, A, 0),
];

/// Type and flags of a section from its name, on top of what its content calls for.
pub fn section_kind(name: &[u8], flags: u64) -> (u32, u64) {
    let is = |p: &str| name == p.as_bytes() || name.starts_with(p.as_bytes()) && name.get(p.len()) == Some(&b'.');
    if is(".bss") || is(".sbss") {
        (NOBITS, flags | W)
    } else if is(".tbss") {
        (NOBITS, flags | W | T)
    } else if is(".tdata") {
        (PROGBITS, flags | W | T)
    } else if is(".init_array") {
        (INIT_ARRAY, flags | W)
    } else if is(".fini_array") {
        (FINI_ARRAY, flags | W)
    } else if is(".preinit_array") {
        (PREINIT_ARRAY, flags | W)
    } else if is(".note") {
        (NOTE, flags)
    } else if is(".eh_frame") {
        (UNWIND, flags)
    } else {
        (PROGBITS, flags)
    }
}

fn intern(tab: &mut Vec<u8>, name: &[u8]) -> u32 {
    if name.is_empty() {
        return 0;
    }
    let at = tab.len() as u32;
    tab.extend_from_slice(name);
    tab.push(0);
    at
}

/// Writes the object file. `codes`: the compiled functions, in the order they get in memory. [`Ctx::module_asm`] is assembled
/// here; `units`: other assembly, already parsed by [`crate::inline::module`].
pub fn write_object(ctx: &Ctx, target: &Target, opt: &Options, codes: &[Code], units: &[AsmUnit]) -> Result<Vec<u8>, String> {
    let mut units = units.to_vec();
    if !ctx.module_asm.is_empty() {
        units.push(crate::inline::module(ctx, &ctx.module_asm)?);
    }
    let n = ctx.syms.len();
    let mut o = Obj {
        ctx,
        target,
        opt,
        codes,
        secs: vec![Sec::default()],
        by_name: Map::default(),
        std: [0; 24],
        shstr: vec![0],
        strtab: vec![0],
        places: vec![Place::default(); n],
        code_at: Vec::with_capacity(codes.len()),
        index: vec![0; n],
        locals: vec![0; 24],
        globals: Vec::new(),
        big_shndx: Vec::new(),
        const_first: Vec::with_capacity(codes.len()),
        const_syms: Vec::new(),
        tables: Vec::with_capacity(codes.len()),
        names: Map::default(),
        extra: Vec::new(),
        extra_map: Map::default(),
        versions: Map::default(),
        units: codes.iter().flat_map(|c| &c.units).chain(&units).collect(),
        code_of: vec![u32::MAX; n],
        groups: Vec::new(),
        group_map: Map::default(),
    };
    o.strtab.reserve(ctx.strtab.len());
    let text: usize = codes.iter().map(|c| c.bytes.len() + 16).sum();
    if codes.iter().any(|c| !c.names.is_empty()) || !o.units.is_empty() {
        o.names = ctx.syms.iter().enumerate().map(|(i, s)| (ctx.bytes(s.name), Sym(i as u32))).collect();
    }
    if ctx.source_name.len != 0 {
        let src = ctx.bytes(ctx.source_name);
        let base = src.rsplit(|&b| b == b'/').next().unwrap();
        let name = intern(&mut o.strtab, base);
        put_sym(&mut o.locals, name, 4, 0, ABS as u16, 0, 0);
    }
    o.place_codes();
    o.place_data()?;
    o.place_units()?;
    o.place_pools()?;
    o.arrays()?;
    o.unwind()?;
    o.debug();
    o.local_symbols()?;
    o.finish(text)
}

fn put_sym(out: &mut Vec<u8>, name: u32, info: u8, vis: u8, shndx: u16, value: u64, size: u64) {
    out.extend_from_slice(&name.to_le_bytes());
    out.extend_from_slice(&[info, vis]);
    out.extend_from_slice(&shndx.to_le_bytes());
    out.extend_from_slice(&value.to_le_bytes());
    out.extend_from_slice(&size.to_le_bytes());
}

const GLOBAL: u32 = 1 << 31;

impl<'a> Obj<'a> {
    // ---- sections ----

    /// Finds or makes a section; `group`: number of its comdat group plus one, or 0.
    fn section(&mut self, name: &[u8], kind: u32, flags: u64, entsize: u64, group: u32) -> u32 {
        if let Some(&s) = self.by_name.get(&(name.to_vec(), group)) {
            // A relocation-free constant may have opened a section that later gets writable data.
            self.secs[s as usize].flags |= flags & W;
            return s;
        }
        let s = self.fresh_section(name, kind, flags, entsize, group);
        self.by_name.insert((name.to_vec(), group), s);
        s
    }
    fn fresh_section(&mut self, name: &[u8], kind: u32, flags: u64, entsize: u64, group: u32) -> u32 {
        let name = intern(&mut self.shstr, name);
        let flags = if group != 0 { flags | G } else { flags };
        self.secs.push(Sec { name, kind, flags, entsize, ..Default::default() });
        let s = self.secs.len() as u32 - 1;
        if group != 0 {
            self.groups[group as usize - 1].1.push(s);
        }
        s
    }
    fn std(&mut self, s: Std) -> u32 {
        if self.std[s as usize] == 0 {
            let (name, kind, flags, ent) = STD[s as usize];
            self.std[s as usize] = self.section(name.as_bytes(), kind, flags, ent, 0);
        }
        self.std[s as usize]
    }
    /// The usual section, or one of its own named after a symbol.
    fn own(&mut self, s: Std, name: &[u8], own: bool, group: u32) -> u32 {
        if !own && group == 0 {
            return self.std(s);
        }
        let (base, kind, flags, ent) = STD[s as usize];
        let mut full = base.trim_end_matches('.').as_bytes().to_vec();
        full.push(b'.');
        full.extend_from_slice(name);
        // Names of symbols are unique: no need to look for it.
        self.fresh_section(&full, kind, flags, ent, group)
    }
    /// Number (plus one) of a comdat group, made at first use.
    fn group(&mut self, name: &[u8], comdat: bool) -> u32 {
        if let Some(&g) = self.group_map.get(name) {
            return g;
        }
        // Its header comes before those of its members.
        let sec = self.fresh_section(b".group", GROUP, 0, 4, 0);
        self.secs[sec as usize].align = 2;
        self.groups.push((sec, Vec::new(), comdat, name.to_vec()));
        self.group_map.insert(name.to_vec(), self.groups.len() as u32);
        self.groups.len() as u32
    }
    fn comdat(&mut self, c: u32) -> Result<u32, String> {
        if c == 0 {
            return Ok(0);
        }
        let (name, kind) = self.ctx.comdats[c as usize - 1];
        let name = self.ctx.bytes(name);
        match kind {
            ComdatKind::Any => Ok(self.group(name, true)),
            ComdatKind::NoDeduplicate => Ok(self.group(name, false)),
            _ => Err(format!("comdat {}: ELF only has 'any' and 'nodeduplicate'", String::from_utf8_lossy(name))),
        }
    }
    /// Reserves room at the end of a section.
    #[inline]
    fn room(&mut self, sec: u32, size: u64, align: u8) -> Place {
        let s = &mut self.secs[sec as usize];
        s.align = s.align.max(align);
        let off = s.size.next_multiple_of(1 << align);
        s.size = off + size;
        Place { sec, off }
    }
    fn put(&mut self, sec: u32, bytes: Vec<u8>, align: u8) -> Place {
        let p = self.room(sec, bytes.len() as u64, align);
        self.secs[sec as usize].owned.push((p.off, bytes));
        p
    }

    // ---- places ----

    fn place_codes(&mut self) {
        for (i, c) in self.codes.iter().enumerate() {
            let s = self.ctx.sym(c.sym);
            let attrs = match s.kind {
                SymKind::Func { attrs, .. } => attrs,
                _ => FnAttr::NONE,
            };
            // Kinds that ELF lacks were reported while placing data.
            let group = self.comdat(s.comdat).unwrap_or(0);
            let sec = if s.section.len != 0 {
                self.section(self.ctx.bytes(s.section), PROGBITS, A | X, 0, group)
            } else {
                let std = if attrs.has(FnAttr::COLD) {
                    Std::Unlikely
                } else if attrs.has(FnAttr::HOT) {
                    Std::Hot
                } else {
                    Std::Text
                };
                self.own(std, self.ctx.bytes(s.name), self.opt.function_sections, group)
            };
            let align = c.align.max(s.align);
            let align = if attrs.any(FnAttr::MINSIZE) { align } else { align.max(4) };
            let mut p = self.room(sec, (c.bytes.len() as u64) + s.prefix.len as u64, align);
            if s.prefix.len != 0 {
                // Prefix data ends right where the function starts, which stays aligned.
                let start = (p.off + s.prefix.len as u64).next_multiple_of(1 << align);
                self.secs[sec as usize].size = start + c.bytes.len() as u64;
                self.secs[sec as usize].parts.push((start - s.prefix.len as u64, self.ctx.bytes(s.prefix)));
                p.off = start;
            }
            let q = &mut self.secs[sec as usize];
            q.parts.push((p.off, &c.bytes));
            q.codes.push((p.off, i as u32));
            self.places[c.sym.0 as usize] = p;
            self.code_of[c.sym.0 as usize] = i as u32;
            self.code_at.push(p);
        }
    }

    fn place_data(&mut self) -> Result<(), String> {
        for c in 1..=self.ctx.comdats.len() as u32 {
            if !matches!(self.ctx.comdats[c as usize - 1].1, ComdatKind::Any | ComdatKind::NoDeduplicate) {
                self.comdat(c)?;
            }
        }
        for (i, s) in self.ctx.syms.iter().enumerate() {
            let SymKind::Data { size, init, constant } = s.kind else { continue };
            if init == Init::Extern || matches!(s.linkage, Linkage::AvailableExternally | Linkage::Appending) {
                continue;
            }
            let sym = Sym(i as u32);
            if s.linkage == Linkage::Common && s.section.len == 0 && s.tls == Tls::No {
                self.places[i] = Place { sec: COMMON | GLOBAL, off: 1 << s.align };
                continue;
            }
            let name = self.ctx.bytes(s.name);
            let section = self.ctx.bytes(s.section);
            if section == b"llvm.metadata" {
                continue;
            }
            let bytes = self.ctx.init_bytes(sym);
            let relocs = !self.ctx.init_relocs(sym).is_empty();
            let zero = !relocs && bytes.is_none_or(|b| b.iter().all(|&b| b == 0));
            let group = self.comdat(s.comdat)?;
            let mut align = s.align;
            let sec = if !section.is_empty() {
                let mut flags = A;
                if !constant || relocs && self.target.pic {
                    flags |= W;
                }
                if s.tls != Tls::No {
                    flags |= W | T;
                }
                let (kind, flags) = section_kind(section, flags);
                self.section(section, kind, flags, 0, group)
            } else {
                let kind = if s.tls != Tls::No {
                    if zero { Std::Tbss } else { Std::Tdata }
                } else if !constant {
                    if zero { Std::Bss } else { Std::Data }
                } else if relocs && self.target.pic {
                    Std::RelRo
                } else if relocs || !s.unnamed_addr || group != 0 {
                    Std::Rodata
                } else {
                    mergeable(bytes, size, align)
                };
                let merge = kind as usize >= Std::Cst4 as usize && kind as usize <= Std::Str4 as usize;
                if !merge && s.tls == Tls::No && size >= 16 {
                    // Wide copies and vectors like it, and nobody can tell.
                    align = align.max(if size >= 32 { 5 } else { 4 });
                }
                let name = name.strip_prefix(b".L").unwrap_or(name);
                self.own(kind, name, self.opt.data_sections && !merge, group)
            };
            let p = self.room(sec, size, align);
            let q = &mut self.secs[sec as usize];
            if q.kind == NOBITS && !zero {
                return Err(format!("{}: initialized data in a zero-initialized section", String::from_utf8_lossy(name)));
            }
            if let Some(b) = bytes
                && q.kind != NOBITS
            {
                q.parts.push((p.off, b));
                if relocs {
                    q.datas.push((p.off, sym));
                }
            }
            self.places[i] = p;
        }
        Ok(())
    }

    /// Constants and jump tables of the functions.
    fn place_pools(&mut self) -> Result<(), String> {
        let mut seen: Map<&'a [u8], To> = Map::default();
        let mut merged: Vec<(Place, u32)> = Vec::new();
        for (i, c) in self.codes.iter().enumerate() {
            self.const_first.push(self.const_syms.len() as u32);
            for k in &c.consts {
                let bytes = &c.const_bytes[k.off as usize..][..k.len as usize];
                if let Some(&t) = seen.get(bytes) {
                    self.const_syms.push(t);
                    continue;
                }
                let std = match k.len {
                    4 => Std::Cst4,
                    8 => Std::Cst8,
                    16 => Std::Cst16,
                    32 => Std::Cst32,
                    _ => Std::Rodata,
                };
                let sec = self.std(std);
                let align = (k.len.max(1).next_power_of_two().trailing_zeros() as u8).min(5);
                let p = self.room(sec, k.len as u64, align);
                self.secs[sec as usize].parts.push((p.off, bytes));
                let t = if k.len.is_power_of_two() && (4..=32).contains(&k.len) {
                    // Pieces of a mergeable section move: a PC-relative reference needs a symbol of its own.
                    merged.push((p, k.len));
                    To::Local(merged.len() as u32 - 1)
                } else {
                    To::At(p)
                };
                seen.insert(bytes, t);
                self.const_syms.push(t);
            }
            let mut places = Vec::new();
            if !c.tables.is_empty() {
                let s = self.ctx.sym(c.sym);
                let group = self.comdat(s.comdat)?;
                let code = self.code_at[i];
                let sec = self.own(Std::Rodata, self.ctx.bytes(s.name), self.opt.function_sections, group);
                for t in &c.tables {
                    let targets = &c.table_targets[t.first as usize..][..t.len as usize];
                    let step = if t.kind == TableKind::Rel32 { 4u64 } else { 8 };
                    let p = self.put(sec, vec![0; targets.len() * step as usize], step.trailing_zeros() as u8);
                    let q = &mut self.secs[sec as usize];
                    q.fixes.extend(targets.iter().zip(0u64..).map(|(&to, n)| {
                        let (kind, add) = if step == 4 { (RelKind::Pc32, 4 * n as i64) } else { (RelKind::Abs64, 0) };
                        let to = To::At(Place { sec: code.sec, off: code.off + to as u64 });
                        Fix { at: p.off + step * n, kind, to, addend: add }
                    }));
                    places.push(p);
                }
            }
            self.tables.push(places);
        }
        // Their symbols, nameless and local, come first in the table: numbers are known right now.
        let base = self.locals.len() as u32 / 24;
        for (n, (p, size)) in merged.iter().enumerate() {
            self.local(0, 0, *p, *size as u64, base + n as u32);
        }
        for t in &mut self.const_syms {
            if let To::Local(n) = t {
                *n += base;
            }
        }
        Ok(())
    }

    fn arrays(&mut self) -> Result<(), String> {
        for (list, base, kind) in [(&self.ctx.ctors, ".init_array", INIT_ARRAY), (&self.ctx.dtors, ".fini_array", FINI_ARRAY)] {
            for &(prio, func, data) in list {
                let mut group = 0;
                if let Some(d) = data {
                    let p = self.places[d.0 as usize];
                    if p.sec == 0 && self.ctx.sym(d).is_decl() {
                        // Whoever defines that variable also runs its constructor.
                        continue;
                    }
                    group = self.comdat(self.ctx.sym(d).comdat)?;
                }
                let name = if prio == 65535 { base.into() } else { format!("{base}.{prio:05}") };
                let sec = self.section(name.as_bytes(), kind, A | W, 0, group);
                let p = self.put(sec, vec![0; 8], 3);
                let to = self.to(func);
                self.secs[sec as usize].fixes.push(Fix { at: p.off, kind: RelKind::Abs64, to, addend: 0 });
            }
        }
        Ok(())
    }

    /// A pointer to a symbol, shared by the whole program or at least by this object: exception tables hold no address.
    fn stub(&mut self, stubs: &mut Map<Sym, To>, s: Sym, personality: bool) -> To {
        if let Some(&t) = stubs.get(&s) {
            return t;
        }
        let to = self.to(s);
        let t = if personality {
            let name = [b"DW.ref.", self.ctx.name(s)].concat();
            let group = self.group(&name, true);
            let sec = self.section(&[b".data.rel.local.", &name[..]].concat(), PROGBITS, A | W, 0, group);
            let p = self.put(sec, vec![0; 8], 3);
            self.secs[sec as usize].fixes.push(Fix { at: p.off, kind: RelKind::Abs64, to, addend: 0 });
            let x = self.extra(&name);
            self.extra[x as usize] = Extra { place: p, bind: 2, vis: 2, kind: 1, size: 8, ..self.new_extra(0) };
            self.extra[x as usize].name = intern(&mut self.strtab, &name);
            To::Extra(x)
        } else {
            let sec = self.std(Std::RelRo);
            let p = self.put(sec, vec![0; 8], 3);
            self.secs[sec as usize].fixes.push(Fix { at: p.off, kind: RelKind::Abs64, to, addend: 0 });
            To::At(p)
        };
        stubs.insert(s, t);
        t
    }

    fn unwind(&mut self) -> Result<(), String> {
        let wanted = |c: &Code| c.uwtable || c.eh.is_some() && !c.sites.is_empty();
        if !self.codes.iter().any(wanted) {
            return Ok(());
        }
        let mut frame = Vec::with_capacity(self.codes.len() * 48);
        let mut fixes = Vec::with_capacity(self.codes.len());
        let mut stubs = Map::default();
        // Personality to CIE.
        let mut cies: Vec<(Option<Sym>, usize)> = Vec::new();
        for (i, c) in self.codes.iter().enumerate() {
            if !wanted(c) {
                continue;
            }
            // Known personalities do nothing in a function without landing pads.
            let eh = c.eh.as_ref().filter(|_| {
                c.sites.iter().any(|s| s.pad != 0)
                    || !matches!(
                        c.personality.map(|p| self.ctx.name(p)),
                        None | Some(b"__gxx_personality_v0" | b"__gcc_personality_v0" | b"rust_eh_personality" | b"__gnat_personality_v0")
                    )
            });
            let pers = c.personality.filter(|_| eh.is_some());
            let cie = match cies.iter().find(|x| x.0 == pers) {
                Some(x) => x.1,
                None => {
                    let at = frame.len();
                    if let Some(field) = unwind::cie(&mut frame, pers.is_some()) {
                        let to = self.stub(&mut stubs, pers.unwrap(), true);
                        fixes.push(Fix { at: field as u64, kind: RelKind::Pc32, to, addend: 0 });
                    }
                    cies.push((pers, at));
                    at
                }
            };
            let (func, table) = unwind::fde(&mut frame, cie, c, eh.is_some());
            fixes.push(Fix { at: func as u64, kind: RelKind::Pc32, to: To::At(self.code_at[i]), addend: 0 });
            let Some(eh) = eh else { continue };
            let mut bytes = Vec::new();
            let types = unwind::lsda(&mut bytes, c, eh);
            let s = self.ctx.sym(c.sym);
            let group = self.comdat(s.comdat)?;
            let sec = self.own(Std::Lsda, self.ctx.bytes(s.name), false, group);
            let p = self.put(sec, bytes, 2);
            for (at, ty) in types {
                let to = self.stub(&mut stubs, ty, false);
                self.secs[sec as usize].fixes.push(Fix { at: p.off + at as u64, kind: RelKind::Pc32, to, addend: 0 });
            }
            fixes.push(Fix { at: table as u64, kind: RelKind::Pc32, to: To::At(p), addend: 0 });
        }
        let sec = self.std(Std::EhFrame);
        let base = self.put(sec, frame, 3).off;
        self.secs[sec as usize].fixes.extend(fixes.into_iter().map(|f| Fix { at: f.at + base, ..f }));
        Ok(())
    }

    /// Sections of debug information, with `-g`.
    fn debug(&mut self) {
        let Some(made) = crate::dwarf::build(self.codes) else { return };
        let secs: Vec<u32> = crate::dwarf::NAMES
            .iter()
            .enumerate()
            .map(|(i, name)| self.section(name, PROGBITS, if i == crate::dwarf::STRINGS { M | S } else { 0 }, (i == crate::dwarf::STRINGS) as u64, 0))
            .collect();
        for (s, &sec) in made.into_iter().zip(&secs) {
            // Assembly may have made some of these: ours comes after.
            let base = self.put(sec, s.bytes, 0).off;
            let fixes = s.fixes.into_iter().map(|(at, kind, to, addend)| {
                let p = match to {
                    crate::dwarf::Ref::Code(c) => self.code_at[c],
                    crate::dwarf::Ref::Section(n) => Place { sec: secs[n], off: 0 },
                };
                Fix { at: at + base, kind, to: To::At(p), addend }
            });
            let fixes: Vec<Fix> = fixes.collect();
            self.secs[sec as usize].fixes.extend(fixes);
        }
    }

    // ---- assembly ----

    fn new_extra(&self, name: u32) -> Extra {
        Extra { name, index: 0, place: Place::default(), abs: None, common: None, bind: 1, vis: 0, kind: 0, size: 0 }
    }
    fn extra(&mut self, name: &[u8]) -> u32 {
        if let Some(&x) = self.extra_map.get(name) {
            return x;
        }
        let e = self.new_extra(0);
        self.extra.push(e);
        let x = self.extra.len() as u32 - 1;
        self.extra_map.insert(name.to_vec(), x);
        x
    }
    /// A symbol by name: the module's if it has one.
    fn named(&mut self, name: &[u8]) -> To {
        if let Some(&s) = self.names.get(name)
            && !self.extra_map.contains_key(name)
        {
            return self.to(s);
        }
        let x = self.extra(name);
        if self.extra[x as usize].name == 0 {
            self.extra[x as usize].name = intern(&mut self.strtab, self.versions.get(name).map_or(name, |v| v));
        }
        To::Extra(x)
    }

    fn place_units(&mut self) -> Result<(), String> {
        for (i, c) in self.codes.iter().enumerate() {
            for &(n, off) in &c.labels {
                let name = &c.names[n as usize];
                let x = self.extra(name);
                let str = if name.starts_with(b".L") { 0 } else { intern(&mut self.strtab, name) };
                let p = self.code_at[i];
                self.extra[x as usize] = Extra { place: Place { off: p.off + off as u64, ..p }, bind: 0, ..self.new_extra(str) };
            }
        }
        for (u, unit) in self.units.clone().into_iter().enumerate() {
            let mut secs = Vec::new();
            for (n, s) in unit.sections.iter().enumerate() {
                let group = if s.group.is_empty() { 0 } else { self.group(&s.group, true) };
                let sec = self.section(&s.name, s.kind, s.flags, s.entsize, group);
                let p = self.room(sec, s.bytes.len() as u64, s.align);
                let q = &mut self.secs[sec as usize];
                if q.kind != NOBITS {
                    q.parts.push((p.off, &s.bytes));
                }
                q.units.push((p.off, u as u32, n as u32));
                secs.push(p);
            }
            for (name, s) in unit.names.iter().zip(&unit.symbols) {
                let mut s = *s;
                let mut add = 0;
                // `.set a, b + 4`
                for _ in 0..16 {
                    let AsmPlace::Same(to, off) = s.place else { break };
                    s.place = unit.symbols[to as usize].place;
                    add += off;
                    if s.place == AsmPlace::Undefined {
                        // A symbol of the module, which has its place already if it is a function.
                        let at = self.names.get(&*unit.names[to as usize]).map(|s| self.places[s.0 as usize]);
                        match at {
                            Some(p) if p.sec != 0 => {
                                let x = self.extra(name);
                                let str = intern(&mut self.strtab, name);
                                let place = Place { sec: p.sec, off: p.off.wrapping_add_signed(add) };
                                self.extra[x as usize] = Extra { place, bind: s.bind, vis: s.vis, kind: s.kind, size: s.size, ..self.new_extra(str) };
                            }
                            // `.symver old_memcpy, memcpy@GLIBC_2.2.5`: the name under which to ask for it elsewhere.
                            _ if name.contains(&b'@') && add == 0 => {
                                self.versions.insert(unit.names[to as usize].to_vec(), name.to_vec());
                            }
                            _ => return Err(format!("assembly: {} set to something not defined here", String::from_utf8_lossy(name))),
                        }
                    }
                }
                let known = self.names.get(&**name).copied();
                let p = match s.place {
                    AsmPlace::At(sec, off) => {
                        let base = secs[sec as usize];
                        Place { sec: base.sec, off: (base.off + off).wrapping_add_signed(add) }
                    }
                    AsmPlace::Undefined => {
                        if let Some(&x) = self.extra_map.get(&**name)
                            && self.extra[x as usize].place.sec != 0
                        {
                            // Defined inside a function: this says how it is seen.
                            let e = &mut self.extra[x as usize];
                            (e.bind, e.vis, e.kind) = (s.bind, s.vis, s.kind);
                            continue;
                        }
                        // Only directives such as .weak or .hidden are worth keeping.
                        if known.is_none() && (s.bind == 2 || s.vis != 0) {
                            let x = self.extra(name);
                            let str = intern(&mut self.strtab, name);
                            self.extra[x as usize] = Extra { bind: s.bind.max(1), vis: s.vis, kind: s.kind, ..self.new_extra(str) };
                        }
                        continue;
                    }
                    _ => Place::default(),
                };
                if let Some(k) = known
                    && p.sec != 0
                    && self.ctx.sym(k).is_decl()
                    && s.bind == 0
                {
                    // Declared in the module, defined as a local label in the assembly.
                    self.places[k.0 as usize] = p;
                }
                let x = self.extra(name);
                let str = if name.starts_with(b".L") { 0 } else { intern(&mut self.strtab, name) };
                let mut e = Extra { place: p, bind: s.bind, vis: s.vis, kind: s.kind, size: s.size, ..self.new_extra(str) };
                match s.place {
                    AsmPlace::Absolute(v) => e.abs = Some(v.wrapping_add_signed(add)),
                    AsmPlace::Common(size, align) => (e.common, e.kind) = (Some((size, align)), 1),
                    _ => {}
                }
                self.extra[x as usize] = e;
            }
        }
        Ok(())
    }

    // ---- symbols ----

    /// A local symbol for a section. `expect`: its number.
    fn local(&mut self, name: u32, kind: u8, p: Place, size: u64, expect: u32) {
        debug_assert_eq!(self.locals.len() as u32 / 24, expect);
        let shndx = self.shndx(p.sec, expect);
        put_sym(&mut self.locals, name, kind, 0, shndx, p.off, size);
    }
    fn shndx(&mut self, sec: u32, index: u32) -> u16 {
        if sec < 0xff00 {
            return sec as u16;
        }
        self.big_shndx.push((index, sec));
        0xffff
    }
    /// Where an alias leads, through other aliases.
    fn resolve(&self, mut s: Sym) -> (Sym, i64) {
        let mut off = 0;
        for _ in 0..64 {
            match self.ctx.sym(s).kind {
                SymKind::Alias { target, offset } => (s, off) = (target, off + offset),
                _ => break,
            }
        }
        (s, off)
    }
    fn place_of(&self, s: Sym) -> Place {
        let (t, off) = self.resolve(s);
        let p = self.places[t.0 as usize];
        Place { off: p.off.wrapping_add_signed(off), ..p }
    }
    /// How to point to a symbol of the module.
    fn to(&self, s: Sym) -> To {
        let sym = self.ctx.sym(s);
        if !sym.linkage.is_local() || sym.tls != Tls::No || matches!(sym.kind, SymKind::IFunc { .. }) {
            return To::Sym(s);
        }
        let p = self.place_of(s);
        if p.sec == 0 || p.sec & GLOBAL != 0 || self.secs[p.sec as usize].flags & M != 0 {
            return To::Sym(s);
        }
        To::At(p)
    }
    fn sym_kind(&self, s: Sym) -> u8 {
        let sym = self.ctx.sym(s);
        let base = self.ctx.sym(self.resolve(s).0);
        match (sym.kind, base.kind) {
            (SymKind::IFunc { .. }, _) => 10,
            _ if base.tls != Tls::No => 6,
            (_, SymKind::Func { .. }) => 2,
            (_, SymKind::IFunc { .. }) => 10,
            _ => 1,
        }
    }
    fn sym_size(&self, s: Sym) -> u64 {
        let (t, off) = self.resolve(s);
        let size = match self.ctx.sym(t).kind {
            SymKind::Data { size, .. } => size,
            _ => self.codes.get(self.code_of[t.0 as usize] as usize).map_or(0, |c| c.bytes.len() as u64),
        };
        size.saturating_sub(off as u64)
    }

    /// Everything local, and the definitions the rest of the program can see.
    fn local_symbols(&mut self) -> Result<(), String> {
        for (i, s) in self.ctx.syms.iter().enumerate() {
            let sym = Sym(i as u32);
            let mut p = self.place_of(sym);
            if let SymKind::IFunc { resolver } = s.kind {
                p = self.place_of(resolver);
            }
            if p.sec == 0 {
                if matches!(s.kind, SymKind::Alias { .. }) && !s.linkage.is_local() {
                    return Err(format!("alias {} to something not defined here", String::from_utf8_lossy(self.ctx.name(sym))));
                }
                continue;
            }
            let name = self.ctx.bytes(s.name);
            if self.extra_map.contains_key(name) && s.is_decl() {
                // The assembly defines it.
                continue;
            }
            let kind = self.sym_kind(sym);
            let size = self.sym_size(sym);
            if s.linkage.is_local() {
                let merge = p.sec & GLOBAL == 0 && self.secs[p.sec as usize].flags & M != 0;
                let private = s.linkage == Linkage::Private;
                if private && !merge && kind != 6 && kind != 10 {
                    continue;
                }
                let n = self.locals.len() as u32 / 24;
                let name = if private { 0 } else { intern(&mut self.strtab, name) };
                self.local(name, kind, p, size, n);
                self.index[i] = n;
                continue;
            }
            let bind = if s.linkage.is_weak() { 2 } else { 1 };
            self.global(sym, bind, kind, p, size);
        }
        for x in 0..self.extra.len() {
            let e = &self.extra[x];
            if e.bind == 0 && (e.place.sec != 0 || e.abs.is_some()) {
                let n = self.locals.len() as u32 / 24;
                let (name, kind, vis, size) = (e.name, e.kind, e.vis, e.size);
                let (sec, value) = match e.abs {
                    Some(v) => (ABS as u16, v),
                    None => (self.shndx(self.extra[x].place.sec, n), self.extra[x].place.off),
                };
                put_sym(&mut self.locals, name, kind, vis, sec, value, size);
                self.extra[x].index = n;
            }
        }
        // Section symbols: only the linker needs them, one each is cheap.
        for s in 1..self.secs.len() as u32 {
            let q = &self.secs[s as usize];
            // (`.debug_str` is named by offsets: linkers follow its strings where they go.)
            if q.kind != GROUP && (q.flags & M == 0 || q.flags & A == 0) {
                let n = self.locals.len() as u32 / 24;
                self.local(0, 3, Place { sec: s, off: 0 }, 0, n);
                self.secs[s as usize].symbol = n;
            }
        }
        Ok(())
    }
    fn global(&mut self, sym: Sym, bind: u8, kind: u8, p: Place, size: u64) -> u32 {
        let s = self.ctx.sym(sym);
        let n = self.globals.len() as u32 / 24;
        let name = intern(&mut self.strtab, self.versions.get(self.ctx.bytes(s.name)).map_or(self.ctx.bytes(s.name), |v| v));
        let shndx = if p.sec & GLOBAL != 0 { COMMON as u16 } else { self.shndx(p.sec, n | GLOBAL) };
        let vis = match s.visibility {
            Visibility::Default => 0,
            Visibility::Hidden => 2,
            Visibility::Protected => 3,
        };
        put_sym(&mut self.globals, name, bind << 4 | kind, vis, shndx, p.off, size);
        self.index[sym.0 as usize] = n | GLOBAL;
        n | GLOBAL
    }
    /// Number of the symbol a relocation names, declared at first use.
    fn number(&mut self, to: To) -> Result<(u32, i64), String> {
        match to {
            To::Local(n) => Ok((n, 0)),
            To::At(p) => Ok((self.secs[p.sec as usize].symbol, p.off as i64)),
            To::Sym(s) => {
                let n = self.index[s.0 as usize];
                if n != 0 {
                    return Ok((n, 0));
                }
                let q = self.ctx.sym(s);
                if q.linkage.is_local() {
                    return Err(format!("{} is local but has no definition", String::from_utf8_lossy(self.ctx.name(s))));
                }
                if self.extra_map.contains_key(self.ctx.name(s)) {
                    let x = self.extra_map[self.ctx.name(s)];
                    return self.number(To::Extra(x));
                }
                let bind = if q.linkage == Linkage::ExternWeak { 2 } else { 1 };
                let kind = if q.tls != Tls::No { 6 } else { 0 };
                Ok((self.global(s, bind, kind, Place::default(), 0), 0))
            }
            To::Extra(x) => {
                let e = &self.extra[x as usize];
                if e.index == 0 {
                    self.extra_global(x);
                }
                Ok((self.extra[x as usize].index, 0))
            }
        }
    }
    fn extra_global(&mut self, x: u32) {
        let n = self.globals.len() as u32 / 24;
        let e = &self.extra[x as usize];
        let (name, info, vis, size) = (e.name, e.bind.max(1) << 4 | e.kind, e.vis, e.size);
        let (shndx, value, size) = match (e.abs, e.common) {
            (Some(v), _) => (ABS as u16, v, size),
            (_, Some((size, align))) => (COMMON as u16, align, size),
            _ => (self.shndx(self.extra[x as usize].place.sec, n | GLOBAL), self.extra[x as usize].place.off, size),
        };
        put_sym(&mut self.globals, name, info, vis, shndx, value, size);
        self.extra[x as usize].index = n | GLOBAL;
    }

    /// Can a reference from section `sec` be settled now, with no relocation? Then where.
    fn direct(&self, to: To, kind: RelKind, sec: u32) -> Option<u64> {
        if !matches!(kind, RelKind::Pc32 | RelKind::Plt32 | RelKind::Pc64 | RelKind::Pc8 | RelKind::Pc16) {
            return None;
        }
        let p = match to {
            To::At(p) => p,
            To::Sym(s) => {
                let q = self.ctx.sym(s);
                let fixed = q.linkage.is_local() || !q.linkage.is_weak() && (q.visibility != Visibility::Default || self.target.exe || q.dso_local);
                if !fixed || self.sym_kind(s) == 10 {
                    return None;
                }
                self.place_of(s)
            }
            To::Extra(x) if self.extra[x as usize].bind == 0 => self.extra[x as usize].place,
            _ => return None,
        };
        (p.sec == sec && p.sec != 0 && self.secs[sec as usize].flags & M == 0).then_some(p.off)
    }

    fn known_place(&self, to: To) -> Option<Place> {
        let p = match to {
            To::At(p) => p,
            To::Sym(s) => self.place_of(s),
            To::Extra(x) => self.extra[x as usize].place,
            To::Local(_) => return None,
        };
        (p.sec != 0 && p.sec & GLOBAL == 0).then_some(p)
    }

    // ---- output ----

    /// Applies or records one relocation of section `sec`, whose bytes are at `base` in `out`.
    #[inline]
    fn fix(&mut self, out: &mut [u8], sec: u32, f: Fix) -> Result<(), String> {
        let base = self.secs[sec as usize].at;
        if let Some(to) = self.direct(f.to, f.kind, sec) {
            let v = to as i64 + f.addend - f.at as i64;
            let at = (base + f.at) as usize;
            let n = match f.kind {
                RelKind::Pc64 => 8,
                RelKind::Pc16 => 2,
                RelKind::Pc8 => 1,
                _ => 4,
            };
            if n < 8 && (v << (64 - 8 * n)) >> (64 - 8 * n) != v {
                return Err("assembly: jump target out of range".into());
            }
            out[at..at + n].copy_from_slice(&v.to_le_bytes()[..n]);
            return Ok(());
        }
        let (n, off) = self.number(f.to)?;
        let r = &mut self.secs[sec as usize].rela;
        r.extend_from_slice(&f.at.to_le_bytes());
        r.extend_from_slice(&(f.kind as u32).to_le_bytes());
        r.extend_from_slice(&n.to_le_bytes());
        r.extend_from_slice(&(f.addend + off).to_le_bytes());
        Ok(())
    }

    fn finish(mut self, text: usize) -> Result<Vec<u8>, String> {
        let nsecs = self.secs.len();
        // Everything has a place: copy.
        let size: u64 = self.secs.iter().filter(|s| s.kind != NOBITS).map(|s| s.size + (1 << s.align)).sum();
        let relocs: usize = self.codes.iter().map(|c| c.relocs.len()).sum::<usize>() + self.ctx.relocs.len();
        let mut out = Vec::with_capacity(size as usize + text / 8 + relocs * 24 + self.strtab.len() + self.ctx.syms.len() * 24 + nsecs * 100);
        out.extend_from_slice(&[0; 64]);
        for s in &mut self.secs[1..] {
            pad(&mut out, 1 << s.align);
            s.at = out.len() as u64;
            if s.kind == NOBITS || s.kind == GROUP {
                continue;
            }
            // Owned pieces are few and rarely mixed with the others.
            let mut owned = s.owned.iter().peekable();
            let code = s.flags & X != 0;
            let gap = |out: &mut Vec<u8>, to: u64| {
                let n = (s.at + to) as usize - out.len();
                if code { crate::asm::put_nops(out, n) } else { out.resize(out.len() + n, 0) }
            };
            for &(off, bytes) in &s.parts {
                while let Some((o, b)) = owned.next_if(|x| x.0 < off) {
                    gap(&mut out, *o);
                    out.extend_from_slice(b);
                }
                gap(&mut out, off);
                out.extend_from_slice(bytes);
            }
            for (o, b) in owned {
                gap(&mut out, *o);
                out.extend_from_slice(b);
            }
            gap(&mut out, s.size);
        }
        // Relocations.
        let codes = self.codes;
        for sec in 1..nsecs as u32 {
            let q = &mut self.secs[sec as usize];
            let (list, datas, fixes, units) =
                (std::mem::take(&mut q.codes), std::mem::take(&mut q.datas), std::mem::take(&mut q.fixes), std::mem::take(&mut q.units));
            for (off, i) in list {
                let c = &codes[i as usize];
                for r in &c.relocs {
                    let to = match r.target {
                        RelTarget::Sym(s) => {
                            // The address of the GOT entry, or a thread-local offset, belongs to the symbol itself.
                            match self.to(s) {
                                To::At(_) if matches!(r.kind, RelKind::GotPcRel | RelKind::GotPcRelX | RelKind::RexGotPcRelX) => To::Sym(s),
                                t => t,
                            }
                        }
                        RelTarget::Const(k) => self.const_syms[(self.const_first[i as usize] + k) as usize],
                        RelTarget::Table(t) => To::At(self.tables[i as usize][t as usize]),
                        RelTarget::Name(n) => self.named(&c.names[n as usize]),
                        RelTarget::Here => To::At(Place { sec, off }),
                    };
                    self.fix(&mut out, sec, Fix { at: off + r.at as u64, kind: r.kind, to, addend: r.addend })?;
                }
            }
            for (off, s) in datas {
                for r in self.ctx.init_relocs(s) {
                    let mut to = self.to(r.sym);
                    let mut addend = r.addend;
                    let kind = match r.kind {
                        DataRelocKind::Abs64 => RelKind::Abs64,
                        DataRelocKind::Abs32 => RelKind::Abs32,
                        DataRelocKind::Rel32 => {
                            let t = self.ctx.sym(r.sym);
                            if t.is_func() && !t.dso_local && !t.linkage.is_local() { RelKind::Plt32 } else { RelKind::Pc32 }
                        }
                        DataRelocKind::Rel64 => RelKind::Pc64,
                        DataRelocKind::Block64 => {
                            let p = self.places[r.sym.0 as usize];
                            let c = codes.get(self.code_of[r.sym.0 as usize] as usize);
                            let at = c.and_then(|c| c.blocks.iter().find(|b| b.0.0 as i64 == r.addend));
                            // A block that was removed is never jumped to; its address only has to be non-null.
                            to = To::At(Place { sec: p.sec, off: p.off + at.map_or(1, |b| b.1 as u64) });
                            addend = 0;
                            if p.sec == 0 {
                                return Err(format!("address of a block of {}, not compiled here", String::from_utf8_lossy(self.ctx.name(r.sym))));
                            }
                            RelKind::Abs64
                        }
                    };
                    self.fix(&mut out, sec, Fix { at: off + r.at, kind, to, addend })?;
                }
            }
            for f in fixes {
                self.fix(&mut out, sec, f)?;
            }
            for (off, u, n) in units {
                let unit = self.units[u as usize];
                let mut minus = None;
                for r in &unit.sections[n as usize].relocs {
                    let to = match r.target {
                        RelTarget::Name(n) => self.named(&unit.names[n as usize]),
                        _ => To::At(Place { sec, off }),
                    };
                    if r.kind == MINUS {
                        minus = self.known_place(to);
                        if minus.is_none() {
                            return Err("assembly: distance to something not defined here".into());
                        }
                        continue;
                    }
                    if let Some(m) = minus.take() {
                        let p = self.known_place(to).filter(|p| p.sec == m.sec).ok_or("assembly: distance between two sections")?;
                        let v = (p.off as i64 - m.off as i64 + r.addend).to_le_bytes();
                        let at = (self.secs[sec as usize].at + off + r.at as u64) as usize;
                        let n = match r.kind {
                            RelKind::Abs8 => 1,
                            RelKind::Abs16 => 2,
                            RelKind::Abs32 => 4,
                            _ => 8,
                        };
                        out[at..at + n].copy_from_slice(&v[..n]);
                        continue;
                    }
                    self.fix(&mut out, sec, Fix { at: off + r.at as u64, kind: r.kind, to, addend: r.addend })?;
                }
            }
        }
        // Symbols that assembly made visible, even if nothing here names them.
        for x in 0..self.extra.len() {
            let e = &self.extra[x];
            if e.index == 0 && e.bind != 0 && e.name != 0 && (e.place.sec != 0 || e.abs.is_some() || e.common.is_some() || e.vis != 0 || e.bind == 2) {
                self.extra_global(x as u32);
            }
        }
        // Groups name a symbol.
        let nlocal = self.locals.len() as u32 / 24;
        let number = |n: u32| if n & GLOBAL != 0 { (n & !GLOBAL) + nlocal } else { n };
        let mut signatures = Vec::new();
        for g in 0..self.groups.len() {
            let name = self.groups[g].3.clone();
            let known = self.names.get(&name[..]).copied().or_else(|| {
                // `names` is only filled when something needed it.
                self.ctx.syms.iter().position(|s| self.ctx.bytes(s.name) == &name[..]).map(|i| Sym(i as u32))
            });
            let n = match known {
                Some(s) if self.index[s.0 as usize] != 0 => self.index[s.0 as usize],
                _ => {
                    let x = self.extra(&name);
                    if self.extra[x as usize].name == 0 {
                        self.extra[x as usize].name = intern(&mut self.strtab, &name);
                    }
                    self.number(To::Extra(x))?.0
                }
            };
            signatures.push(number(n));
        }

        // Relocation sections, numbered after the others.
        let mut rela = Vec::new();
        for s in 1..nsecs {
            if !self.secs[s].rela.is_empty() {
                self.secs[s].rela_index = (nsecs + rela.len()) as u32;
                rela.push(s as u32);
            }
        }
        let symtab = (nsecs + rela.len()) as u32;
        let (strtab, shstrtab) = (symtab + 1, symtab + 2);
        let mut headers = Vec::with_capacity((shstrtab as usize + 2) * 64);
        headers.extend_from_slice(&[0; 64]);
        for g in 0..self.groups.len() {
            let (sec, members, comdat, _) = &self.groups[g];
            pad(&mut out, 4);
            let at = out.len();
            out.extend_from_slice(&(*comdat as u32).to_le_bytes());
            for &m in members {
                out.extend_from_slice(&m.to_le_bytes());
                if self.secs[m as usize].rela_index != 0 {
                    out.extend_from_slice(&self.secs[m as usize].rela_index.to_le_bytes());
                }
            }
            let sec = *sec as usize;
            self.secs[sec].at = at as u64;
            self.secs[sec].size = (out.len() - at) as u64;
        }
        let mut group_of = vec![u32::MAX; nsecs];
        for (g, x) in self.groups.iter().enumerate() {
            group_of[x.0 as usize] = g as u32;
        }
        for (i, s) in self.secs.iter().enumerate().skip(1) {
            let (link, info) = if s.kind == GROUP { (symtab, signatures[group_of[i] as usize]) } else { (0, 0) };
            header(&mut headers, s.name, s.kind, s.flags, s.at, s.size, link, info, 1 << s.align, s.entsize);
        }
        for &s in &rela {
            pad(&mut out, 8);
            let at = out.len() as u64;
            let q = &mut self.secs[s as usize];
            for r in q.rela.chunks_exact_mut(24) {
                let n = u32::from_le_bytes(r[12..16].try_into().unwrap());
                r[12..16].copy_from_slice(&number(n).to_le_bytes());
            }
            out.extend_from_slice(&q.rela);
            let end = self.shstr[q.name as usize..].iter().position(|&b| b == 0).unwrap() + q.name as usize;
            let name = [b".rela", &self.shstr[q.name as usize..end]].concat();
            let flags = INFO_LINK | q.flags & G;
            let size = q.rela.len() as u64;
            let name = intern(&mut self.shstr, &name);
            header(&mut headers, name, RELA, flags, at, size, symtab, s, 8, 24);
        }
        pad(&mut out, 8);
        let at = out.len() as u64;
        out.extend_from_slice(&self.locals);
        out.extend_from_slice(&self.globals);
        let name = intern(&mut self.shstr, b".symtab");
        header(&mut headers, name, SYMTAB, 0, at, out.len() as u64 - at, strtab, nlocal, 8, 24);
        let at = out.len() as u64;
        out.extend_from_slice(&self.strtab);
        let name = intern(&mut self.shstr, b".strtab");
        header(&mut headers, name, STRTAB, 0, at, out.len() as u64 - at, 0, 0, 1, 0);
        let (name, note) = (intern(&mut self.shstr, b".shstrtab"), intern(&mut self.shstr, b".note.GNU-stack"));
        let big = intern(&mut self.shstr, b".symtab_shndx");
        let at = out.len() as u64;
        out.extend_from_slice(&self.shstr);
        header(&mut headers, name, STRTAB, 0, at, out.len() as u64 - at, 0, 0, 1, 0);
        header(&mut headers, note, PROGBITS, 0, out.len() as u64, 0, 0, 0, 1, 0);
        if !self.big_shndx.is_empty() {
            pad(&mut out, 4);
            let at = out.len();
            out.resize(at + (self.locals.len() + self.globals.len()) / 6, 0);
            for &(n, sec) in &self.big_shndx {
                let p = at + number(n) as usize * 4;
                out[p..p + 4].copy_from_slice(&sec.to_le_bytes());
            }
            header(&mut headers, big, SYMTAB_SHNDX, 0, at as u64, (out.len() - at) as u64, symtab, 0, 4, 4);
        }
        pad(&mut out, 8);
        let shoff = out.len() as u64;
        let count = headers.len() / 64;
        let (mut e_count, mut e_str) = (count as u16, shstrtab as u16);
        if count >= 0xff00 {
            headers[32..40].copy_from_slice(&(count as u64).to_le_bytes());
            headers[40..44].copy_from_slice(&shstrtab.to_le_bytes());
            (e_count, e_str) = (0, 0xffff);
        }
        out.extend_from_slice(&headers);
        let h = &mut out[..64];
        h[..20].copy_from_slice(&[0x7f, b'E', b'L', b'F', 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 62, 0]);
        h[20] = 1;
        h[40..48].copy_from_slice(&shoff.to_le_bytes());
        h[52] = 64;
        h[58] = 64;
        h[60..62].copy_from_slice(&e_count.to_le_bytes());
        h[62..64].copy_from_slice(&e_str.to_le_bytes());
        Ok(out)
    }
}

/// Section for a constant without relocations whose address does not matter.
fn mergeable(bytes: Option<&[u8]>, size: u64, align: u8) -> Std {
    let Some(b) = bytes.filter(|_| size > 0 && size <= 1 << 20) else { return Std::Rodata };
    let text = |w: usize| {
        b.len() % w == 0 && {
            let mut c = b.chunks_exact(w).rev();
            c.next().is_some_and(|c| c.iter().all(|&b| b == 0)) && c.all(|c| c.iter().any(|&b| b != 0))
        }
    };
    match align {
        0 if text(1) => Std::Str1,
        1 if text(2) => Std::Str2,
        2 if text(4) => Std::Str4,
        _ => match size {
            4 if align <= 2 => Std::Cst4,
            8 if align <= 3 => Std::Cst8,
            16 if align <= 4 => Std::Cst16,
            32 if align <= 5 => Std::Cst32,
            _ => Std::Rodata,
        },
    }
}

fn pad(out: &mut Vec<u8>, align: usize) {
    out.resize(out.len().next_multiple_of(align), 0);
}

#[allow(clippy::too_many_arguments)]
fn header(out: &mut Vec<u8>, name: u32, kind: u32, flags: u64, at: u64, size: u64, link: u32, info: u32, align: u64, ent: u64) {
    out.extend_from_slice(&name.to_le_bytes());
    out.extend_from_slice(&kind.to_le_bytes());
    out.extend_from_slice(&flags.to_le_bytes());
    out.extend_from_slice(&0u64.to_le_bytes());
    out.extend_from_slice(&at.to_le_bytes());
    out.extend_from_slice(&size.to_le_bytes());
    out.extend_from_slice(&link.to_le_bytes());
    out.extend_from_slice(&info.to_le_bytes());
    out.extend_from_slice(&align.to_le_bytes());
    out.extend_from_slice(&ent.to_le_bytes());
}
