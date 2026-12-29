//! LLVM bitcode to the graph, with everything LLVM's own reader keeps: names, struct types, metadata.
//! (`zeus_bc` reads straight to `zeus_ir`, faster, but drops what code generation does not need.)
use crate::api::values;
use crate::attrs::{self, AttrList, AttrVal, STRING};
use crate::consts::*;
use crate::fold;
use crate::graph::*;
use crate::meta::*;
use crate::module;
use crate::types::*;
use std::collections::BTreeMap;
use zeus_ir::util::Map;

type R<X> = Result<X, String>;
fn bad<X>(s: &str) -> R<X> {
    Err(format!("Invalid bitcode: {s}"))
}

// ---- bits ----

#[derive(Clone)]
enum Op {
    Literal(u64),
    Fixed(u32),
    Vbr(u32),
    Array,
    Char6,
    Blob,
}
type Abbrev = Vec<Op>;

struct Bits<'a> {
    s: &'a [u8],
    at: usize,
    /// Abbreviations BLOCKINFO gives to all blocks of an id.
    info: BTreeMap<u32, Vec<Abbrev>>,
}

struct Block {
    width: u32,
    abbrevs: Vec<Abbrev>,
}

#[derive(Default)]
struct Rec {
    code: u32,
    v: Vec<u64>,
    blob: (usize, usize),
}
impl Rec {
    fn at(&self, i: usize) -> u64 {
        self.v.get(i).copied().unwrap_or(0)
    }
    fn text(&self, from: usize) -> Vec<u8> {
        self.v.iter().skip(from).map(|&c| c as u8).collect()
    }
}

enum Entry {
    End,
    Sub(u32),
    Record,
}

impl Bits<'_> {
    fn fixed(&mut self, n: u32) -> u64 {
        let (byte, bit) = (self.at / 8, self.at % 8);
        let mut w = [0u8; 16];
        let have = self.s.len().saturating_sub(byte).min(16);
        w[..have].copy_from_slice(&self.s[byte.min(self.s.len())..][..have]);
        self.at += n as usize;
        (u128::from_le_bytes(w) >> bit) as u64 & if n >= 64 { u64::MAX } else { (1 << n) - 1 }
    }
    fn vbr(&mut self, n: u32) -> u64 {
        let (mut v, mut shift) = (0u64, 0);
        loop {
            let p = self.fixed(n);
            v |= (p & ((1 << (n - 1)) - 1)).checked_shl(shift).unwrap_or(0);
            if p >> (n - 1) == 0 || shift > 70 {
                return v;
            }
            shift += n - 1;
        }
    }
    fn align(&mut self) {
        self.at = self.at.next_multiple_of(32);
    }
    /// After the number of a nested block.
    fn enter(&mut self, id: u32) -> Block {
        let width = self.vbr(4) as u32;
        self.align();
        self.at += 32;
        Block { width, abbrevs: self.info.get(&id).cloned().unwrap_or_default() }
    }
    fn skip(&mut self) {
        self.vbr(4);
        self.align();
        let n = self.fixed(32) as usize;
        self.at += n * 32;
    }
    fn define(&mut self) -> Abbrev {
        let n = self.vbr(5);
        let mut a = Vec::new();
        for _ in 0..n {
            if self.fixed(1) == 1 {
                a.push(Op::Literal(self.vbr(8)));
                continue;
            }
            a.push(match self.fixed(3) {
                1 => match self.vbr(5) as u32 {
                    0 => Op::Literal(0),
                    w => Op::Fixed(w),
                },
                2 => match self.vbr(5) as u32 {
                    0 => Op::Literal(0),
                    w => Op::Vbr(w),
                },
                3 => Op::Array,
                4 => Op::Char6,
                _ => Op::Blob,
            });
        }
        a
    }
    fn scalar(&mut self, o: &Op) -> u64 {
        match *o {
            Op::Literal(v) => v,
            Op::Fixed(n) => self.fixed(n),
            Op::Vbr(n) => self.vbr(n),
            Op::Char6 => b"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._"[self.fixed(6) as usize] as u64,
            _ => 0,
        }
    }
    fn next(&mut self, b: &mut Block, r: &mut Rec) -> R<Entry> {
        loop {
            if self.at >= self.s.len() * 8 {
                return bad("unexpected end of file");
            }
            match self.fixed(b.width) {
                0 => {
                    self.align();
                    return Ok(Entry::End);
                }
                1 => return Ok(Entry::Sub(self.vbr(8) as u32)),
                2 => {
                    let a = self.define();
                    b.abbrevs.push(a);
                }
                3 => {
                    r.v.clear();
                    r.code = self.vbr(6) as u32;
                    let n = self.vbr(6);
                    for _ in 0..n.min(self.s.len() as u64 * 8) {
                        let v = self.vbr(6);
                        r.v.push(v);
                    }
                    return Ok(Entry::Record);
                }
                n => {
                    let a = b.abbrevs.get(n as usize - 4).ok_or("Invalid bitcode: unknown abbreviation")?.clone();
                    r.v.clear();
                    let mut i = 0;
                    while i < a.len() {
                        match &a[i] {
                            Op::Array => {
                                let n = self.vbr(6);
                                let e = a.get(i + 1).ok_or("Invalid bitcode: array without element")?;
                                for _ in 0..n.min(self.s.len() as u64 * 8) {
                                    let v = self.scalar(e);
                                    r.v.push(v);
                                }
                                break;
                            }
                            Op::Blob => {
                                let n = self.vbr(6) as usize;
                                self.align();
                                r.blob = (self.at / 8, self.at / 8 + n);
                                self.at += n * 8;
                                self.align();
                            }
                            o => {
                                let v = self.scalar(o);
                                r.v.push(v);
                            }
                        }
                        i += 1;
                    }
                    if r.v.is_empty() {
                        return bad("empty record");
                    }
                    r.code = r.v.remove(0) as u32;
                    return Ok(Entry::Record);
                }
            }
        }
    }
    fn block_info(&mut self) -> R<()> {
        let mut b = self.enter(0);
        let mut r = Rec::default();
        let mut of = 0;
        loop {
            if self.at >= self.s.len() * 8 {
                return bad("unexpected end of file");
            }
            match self.fixed(b.width) {
                0 => {
                    self.align();
                    return Ok(());
                }
                1 => {
                    self.vbr(8);
                    self.skip();
                }
                2 => {
                    let a = self.define();
                    self.info.entry(of).or_default().push(a);
                }
                _ => {
                    // Records here are never abbreviated.
                    self.at -= b.width as usize;
                    self.next(&mut b, &mut r)?;
                    if r.code == 1 {
                        of = r.at(0) as u32;
                    }
                }
            }
        }
    }
}

/// Numbers whose sign is in the lowest bit.
fn signed(v: u64) -> i64 {
    if v & 1 == 0 {
        (v >> 1) as i64
    } else if v == 1 {
        i64::MIN
    } else {
        -((v >> 1) as i64)
    }
}

// ---- the reader ----

/// A constant not made yet: it may use ones that come later.
#[derive(Clone)]
struct Raw {
    ty: T,
    code: u32,
    v: Vec<u64>,
}
#[derive(Clone)]
enum Slot {
    V(V),
    Raw(Box<Raw>),
}

/// What a function's record says that needs values.
struct Late {
    g: V,
    /// (operand, 1 + value number)
    ops: Vec<(u32, u64)>,
}

struct Reader<'a> {
    b: Bits<'a>,
    c: C,
    m: M,
    strtab: &'a [u8],
    types: Vec<T>,
    groups: Map<u64, AttrList>,
    lists: Vec<AttrList>,
    sections: Vec<Vec<u8>>,
    gcs: Vec<Vec<u8>>,
    comdats: Vec<Cd>,
    tags: Vec<Vec<u8>>,
    scopes: Vec<u8>,
    kinds: Map<u64, u32>,
    values: Vec<Slot>,
    late: Vec<Late>,
    bodies: Vec<V>,
    next_body: usize,
    asm_target: Vec<u8>,
    /// A file from before string tables.
    old: bool,
    mds: Vec<MdSlot>,
    /// Named nodes, and nodes attached to globals: made once all metadata is read.
    named: Vec<(Vec<u8>, Vec<u64>)>,
    decls: Vec<Vec<u64>>,
    // The function being read.
    f: V,
    blocks: Vec<V>,
    waiting: Map<u64, V>,
    /// Blocks whose address was taken before their function was read.
    early: Vec<(V, u64, V)>,
}
enum MdSlot {
    Done(Md),
    Raw(u32, Vec<u64>),
}

pub fn read(c: C, data: &[u8], name: &[u8]) -> R<M> {
    let mut s = data;
    // The wrapper some systems put around: magic, version, offset, size.
    if s.starts_with(&[0xde, 0xc0, 0x17, 0x0b]) && s.len() >= 20 {
        let n = |i: usize| u32::from_le_bytes(s[i..i + 4].try_into().unwrap()) as usize;
        s = s.get(n(8)..n(8) + n(12)).ok_or("Invalid bitcode wrapper header")?;
    }
    if !s.starts_with(b"BC\xc0\xde") {
        return Err("file doesn't start with bitcode header".into());
    }
    let mut b = Bits { s, at: 32, info: BTreeMap::new() };
    let mut top = Block { width: 2, abbrevs: Vec::new() };
    let mut r = Rec::default();
    let mut found = None;
    let mut strtab: &[u8] = &[];
    // The string table comes after the module.
    while b.at + 32 <= s.len() * 8 {
        let Entry::Sub(id) = b.next(&mut top, &mut r)? else { break };
        match id {
            8 if found.is_none() => {
                found = Some(b.at);
                b.skip();
            }
            23 => {
                let mut k = b.enter(23);
                while let Entry::Record = b.next(&mut k, &mut r)? {
                    if r.code == 1 {
                        strtab = s.get(r.blob.0..r.blob.1).ok_or("Invalid string table")?;
                    }
                }
            }
            _ => b.skip(),
        }
    }
    let Some(at) = found else { return bad("no module") };
    b.at = at;
    let m = module::create(c, name);
    let mut p = Reader {
        b,
        c,
        m,
        strtab,
        types: Vec::new(),
        groups: Map::default(),
        lists: Vec::new(),
        sections: Vec::new(),
        gcs: Vec::new(),
        comdats: Vec::new(),
        tags: Vec::new(),
        scopes: Vec::new(),
        kinds: Map::default(),
        values: Vec::new(),
        late: Vec::new(),
        bodies: Vec::new(),
        next_body: 0,
        asm_target: Vec::new(),
        old: false,
        mds: Vec::new(),
        named: Vec::new(),
        decls: Vec::new(),
        f: V::NULL,
        blocks: Vec::new(),
        waiting: Map::default(),
        early: Vec::new(),
    };
    p.module().map(|()| m).inspect_err(|_| module::dispose(m))
}

const LINKAGE: [u8; 20] = [0, 5, 7, 8, 2, 0, 0, 12, 14, 9, 6, 3, 1, 9, 9, 0, 5, 6, 2, 3];
const UNNAMED: [u8; 3] = [0, 2, 1];
pub const ORDERS: [u8; 7] = [0, 1, 2, 4, 5, 6, 7];
pub const CASTS: [u8; 14] = [
    op::TRUNC, op::ZEXT, op::SEXT, op::FPTOUI, op::FPTOSI, op::UITOFP, op::SITOFP, op::FPTRUNC, op::FPEXT, op::PTRTOINT,
    op::INTTOPTR, op::BITCAST, op::ADDRSPACECAST, op::PTRTOADDR,
];
pub const BINS: [(u8, u8); 13] = [
    (op::ADD, op::FADD), (op::SUB, op::FSUB), (op::MUL, op::FMUL), (op::UDIV, 0), (op::SDIV, op::FDIV), (op::UREM, 0),
    (op::SREM, op::FREM), (op::SHL, 0), (op::LSHR, 0), (op::ASHR, 0), (op::AND, 0), (op::OR, 0), (op::XOR, 0),
];

fn fast(v: u64) -> u32 {
    if v & 1 != 0 {
        return fl::FMF;
    }
    // reassoc is the last bit in files, the first one here.
    (v >> 7 & 1) as u32 | (v as u32 & 0x7e)
}
fn bin_flags(o: u8, v: u64) -> u32 {
    let bit = |n: u32, f: u32| if v >> n & 1 != 0 { f } else { 0 };
    match o {
        op::ADD | op::SUB | op::MUL | op::SHL => bit(0, fl::NUW) | bit(1, fl::NSW),
        op::UDIV | op::SDIV | op::LSHR | op::ASHR => bit(0, fl::EXACT),
        op::OR => bit(0, fl::DISJOINT),
        _ if op::is_float_bin(o) => fast(v),
        _ => 0,
    }
}
fn gep_flags(v: u64) -> u32 {
    let mut f = 0;
    for (n, x) in [fl::INBOUNDS | fl::NUSW, fl::NUSW, fl::NUW].into_iter().enumerate() {
        if v >> n & 1 != 0 {
            f |= x;
        }
    }
    f
}

impl Reader<'_> {
    fn ty(&self, i: u64) -> R<T> {
        self.types.get(i as usize).copied().ok_or_else(|| "Invalid bitcode: bad type number".into())
    }
    fn name(&self, r: &Rec) -> R<Vec<u8>> {
        let (a, n) = (r.at(0) as usize, r.at(1) as usize);
        self.strtab.get(a..a + n).map(<[u8]>::to_vec).ok_or_else(|| "Invalid bitcode: name out of the string table".into())
    }

    fn module(&mut self) -> R<()> {
        let mut b = self.b.enter(8);
        let mut r = Rec::default();
        let mut resolved = false;
        loop {
            match self.b.next(&mut b, &mut r)? {
                Entry::End => break,
                Entry::Sub(id) => match id {
                    0 => self.b.block_info()?,
                    9 => self.param_attrs()?,
                    10 => self.attr_groups()?,
                    11 => self.constants()?,
                    12 => {
                        if !resolved {
                            self.resolve()?;
                            resolved = true;
                        }
                        self.function()?;
                    }
                    15 => self.metadata()?,
                    17 => self.type_table()?,
                    21 | 26 => {
                        let mut k = self.b.enter(id);
                        while let Entry::Record = self.b.next(&mut k, &mut r)? {
                            let s = r.text(0);
                            if id == 21 {
                                self.tags.push(s);
                            } else {
                                self.scopes.push(crate::api::core::LLVMGetSyncScopeID(self.c, s.as_ptr().cast(), s.len()) as u8);
                            }
                        }
                    }
                    22 => {
                        let mut k = self.b.enter(id);
                        while let Entry::Record = self.b.next(&mut k, &mut r)? {
                            let n = self.c.md_kind(&r.text(1));
                            self.kinds.insert(r.at(0), n);
                        }
                    }
                    _ => self.b.skip(),
                },
                Entry::Record => self.module_record(&r)?,
            }
        }
        if !resolved {
            self.resolve()?;
        }
        if self.next_body != self.bodies.len() {
            return bad("function without a body");
        }
        Ok(())
    }
    fn module_record(&mut self, r: &Rec) -> R<()> {
        let mut m = self.m;
        match r.code {
            1 => self.old = r.at(0) != 2,
            7 | 8 | 14 | 18 if self.old => return bad("module version is not supported"),
            2 => m.triple = Name::new(&r.text(0)),
            3 => {
                let s = r.text(0);
                let s = crate::layout::upgrade(&s, m.triple.bytes());
                m.dl = Some(Box::new(crate::layout::DataLayout::parse(&s)?));
                m.layout = Name::new(&s);
            }
            4 => {
                let t = std::mem::take(&mut self.asm_target);
                m.append_asm(&t, &r.text(0));
            }
            5 => self.sections.push(r.text(0)),
            7 => {
                let name = self.name(r)?;
                let v = &r.v[2..];
                let at = |i: usize| v.get(i).copied().unwrap_or(0);
                let explicit = at(1) & 2 != 0;
                let t = self.ty(at(0))?;
                let (t, space) = if explicit { (t, (at(1) >> 2) as u32) } else { return bad("typed pointers are not supported") };
                let mut g = module::add_global(m, &name, t, space);
                self.values.push(Slot::V(g));
                g.align = at(4) as u8;
                let x = g.glob_mut();
                x.constant = at(1) & 1 != 0;
                x.linkage = LINKAGE[at(3) as usize % 20];
                x.visibility = if matches!(x.linkage, 8 | 9) { 0 } else { at(6) as u8 % 3 };
                x.tls = at(7) as u8 % 5;
                x.unnamed = UNNAMED[at(8) as usize % 3];
                x.ext_init = at(9) != 0;
                x.dll = at(10) as u8 % 3;
                self.common(g, at(5), at(11), at(13))?;
                if at(12) != 0 {
                    g.glob_mut().attrs.func = self.lists.get(at(12) as usize - 1).cloned().unwrap_or_default().func;
                }
                self.partition(g, at(14), at(15));
                if at(2) != 0 {
                    self.late.push(Late { g, ops: vec![(0, at(2))] });
                }
            }
            8 => {
                let name = self.name(r)?;
                let v = &r.v[2..];
                let at = |i: usize| v.get(i).copied().unwrap_or(0);
                let t = self.ty(at(0))?;
                if t.kind != tk::FUNC {
                    return bad("typed pointers are not supported");
                }
                let mut f = module::add_function(m, &name, t);
                f.ty = self.c.ptr(at(16) as u32);
                self.values.push(Slot::V(f));
                f.align = at(5) as u8;
                let known = crate::intrin::get(f.glob().intrinsic).filter(|i| i.mismatch(f).is_none());
                let x = f.glob_mut();
                x.cc = at(1) as u32;
                x.linkage = LINKAGE[at(3) as usize % 20];
                x.visibility = if matches!(x.linkage, 8 | 9) { 0 } else { at(7) as u8 % 3 };
                x.unnamed = UNNAMED[at(9) as usize % 3];
                x.dll = at(11) as u8 % 3;
                x.attrs = match known {
                    Some(i) => i.attrs(self.c),
                    None if at(4) != 0 => self.lists.get(at(4) as usize - 1).cloned().unwrap_or_default(),
                    None => AttrList::default(),
                };
                if at(8) != 0 {
                    x.gc = Name::new(self.gcs.get(at(8) as usize - 1).map_or(b"", |g| g));
                }
                self.common(f, at(6), at(12), at(15))?;
                self.partition(f, at(17), at(18));
                let ops: Vec<_> = [(2, at(10)), (1, at(13)), (0, at(14))].into_iter().filter(|o| o.1 != 0).collect();
                if !ops.is_empty() {
                    self.late.push(Late { g: f, ops });
                }
                if at(2) == 0 {
                    self.bodies.push(f);
                }
            }
            11 => self.gcs.push(r.text(0)),
            12 => {
                let n = self.name(r)?;
                let mut c = module::comdat(m, &n);
                c.kind = (r.at(2) as u32).clamp(1, 5) - 1;
                self.comdats.push(c);
            }
            14 | 18 => {
                let name = self.name(r)?;
                let v = &r.v[2..];
                let at = |i: usize| v.get(i).copied().unwrap_or(0);
                let alias = r.code == 14;
                let t = self.ty(at(0))?;
                let mut g = module::add_alias(m, if alias { vk::ALIAS } else { vk::IFUNC }, &name, t, at(1) as u32, V::NULL);
                self.values.push(Slot::V(g));
                let x = g.glob_mut();
                x.linkage = LINKAGE[at(3) as usize % 20];
                x.visibility = at(4) as u8 % 3;
                if alias {
                    (x.dll, x.tls, x.unnamed) = (at(5) as u8 % 3, at(6) as u8 % 5, UNNAMED[at(7) as usize % 3]);
                }
                self.common(g, 0, 0, at(if alias { 8 } else { 5 }))?;
                self.late.push(Late { g, ops: vec![(0, at(2) + 1)] });
            }
            16 => m.source = Name::new(&r.text(0)),
            // Of the assembly that follows: key, NUL, value.
            19 => {
                let t = r.text(0);
                if let Some(n) = t.iter().position(|&c| c == 0) {
                    let l = &mut self.asm_target;
                    if !l.is_empty() {
                        l.extend_from_slice(b", ");
                    }
                    l.extend_from_slice(&t[..n]);
                    l.extend_from_slice(b": ");
                    crate::print::quoted(l, &t[n + 1..]);
                }
            }
            _ => {}
        }
        Ok(())
    }
    /// Section, comdat and preemption of any global.
    fn common(&mut self, mut g: V, section: u64, comdat: u64, local: u64) -> R<()> {
        let x = g.glob_mut();
        if section != 0 {
            x.section = Name::new(self.sections.get(section as usize - 1).ok_or("Invalid bitcode: bad section")?);
        }
        if comdat != 0 {
            x.comdat = *self.comdats.get(comdat as usize - 1).ok_or("Invalid bitcode: bad comdat")?;
        }
        x.dso_local = local != 0 || matches!(x.linkage, 8 | 9) || x.visibility != 0 && x.linkage != 12;
        Ok(())
    }
    fn partition(&mut self, mut g: V, at: u64, n: u64) {
        if let Some(p) = self.strtab.get(at as usize..(at + n) as usize) {
            g.glob_mut().partition = Name::new(p);
        }
    }

    fn type_table(&mut self) -> R<()> {
        let c = self.c;
        let mut b = self.b.enter(17);
        let mut r = Rec::default();
        let mut name = Vec::new();
        while let Entry::Record = self.b.next(&mut b, &mut r)? {
            let list = |s: &Self, from: usize| -> R<Vec<T>> { r.v[from.min(r.v.len())..].iter().map(|&t| s.ty(t)).collect() };
            let t = match r.code {
                1 => continue,
                2 => c.simple(tk::VOID),
                3 => c.simple(tk::FLOAT),
                4 => c.simple(tk::DOUBLE),
                5 => c.simple(tk::LABEL),
                6 => c.named(&std::mem::take(&mut name)),
                7 => c.int(r.at(0) as u32),
                8 => c.ptr(r.at(1) as u32),
                10 => c.simple(tk::HALF),
                11 => c.array(self.ty(r.at(1))?, r.at(0)),
                12 if r.at(2) != 0 => c.scalable(self.ty(r.at(1))?, r.at(0) as u32),
                12 => c.vec(self.ty(r.at(1))?, r.at(0) as u32),
                13 => c.simple(tk::F80),
                14 => c.simple(tk::F128),
                15 => c.simple(tk::PPC128),
                16 => c.simple(tk::METADATA),
                18 => c.strukt(&list(self, 1)?, r.at(0) != 0),
                19 => {
                    name = r.text(0);
                    continue;
                }
                20 => {
                    let mut t = c.named(&std::mem::take(&mut name));
                    // It may contain pointers to itself only: fields come before it.
                    t.subs = list(self, 1)?;
                    t.flag = r.at(0) != 0;
                    t.has_body = true;
                    t
                }
                21 => {
                    let l = list(self, 1)?;
                    c.func(*l.first().ok_or("Invalid function record")?, &l[1..], r.at(0) != 0)
                }
                22 => c.simple(tk::TOKEN),
                23 => c.simple(tk::BFLOAT),
                24 => c.simple(tk::AMX),
                25 => c.ptr(r.at(0) as u32),
                26 => {
                    let n = r.at(0) as usize;
                    let types: R<Vec<T>> = r.v.iter().skip(1).take(n).map(|&t| self.ty(t)).collect();
                    let ints: Vec<u32> = r.v.iter().skip(1 + n).map(|&i| i as u32).collect();
                    c.target(&std::mem::take(&mut name), &types?, &ints)
                }
                27 => c.byte(r.at(0) as u32),
                _ => return bad("unknown type"),
            };
            self.types.push(t);
        }
        Ok(())
    }

    fn attr_groups(&mut self) -> R<()> {
        let names: Vec<&str> = include_str!("tables/bcattrs.txt").lines().collect();
        let c = self.c;
        let mut b = self.b.enter(10);
        let mut r = Rec::default();
        while let Entry::Record = self.b.next(&mut b, &mut r)? {
            if r.code != 3 {
                continue;
            }
            let idx = r.at(1) as u32;
            let mut l = AttrList::default();
            let mut i = 2;
            while i < r.v.len() {
                let form = r.v[i];
                i += 1;
                if matches!(form, 3 | 4) {
                    let mut text = || {
                        let from = i;
                        while r.at(i) != 0 && i < r.v.len() {
                            i += 1;
                        }
                        i += 1;
                        r.v[from..i - 1].iter().map(|&c| c as u8).collect::<Vec<u8>>()
                    };
                    let k = text();
                    let v = if form == 4 { text() } else { Vec::new() };
                    l.add(idx, c.attr(STRING, AttrVal::Str(k.into(), v.into())));
                    continue;
                }
                let number = r.at(i);
                let Some(name) = names.get(number as usize).copied().filter(|_| number != 0) else {
                    return Err(format!("Unknown attribute kind ({number})"));
                };
                i += 1;
                let kind = attrs::kind_id(name.as_bytes());
                let add = |l: &mut AttrList, k: u32, v: AttrVal| {
                    if k != 0 {
                        l.add(idx, c.attr(k, v));
                    }
                };
                match form {
                    0 | 5 => {
                        let memory = attrs::kind_id(b"memory");
                        match name {
                            "nocapture" => add(&mut l, attrs::kind_id(b"captures"), AttrVal::Int(0)),
                            // Before memory(...) existed.
                            "readnone" if idx == attrs::FN => add(&mut l, memory, AttrVal::Int(0)),
                            "readonly" if idx == attrs::FN => add(&mut l, memory, AttrVal::Int(0x555)),
                            "writeonly" if idx == attrs::FN => add(&mut l, memory, AttrVal::Int(0xaaa)),
                            "argmemonly" => add(&mut l, memory, AttrVal::Int(3)),
                            "inaccessiblememonly" => add(&mut l, memory, AttrVal::Int(12)),
                            "inaccessiblemem_or_argmemonly" => add(&mut l, memory, AttrVal::Int(15)),
                            _ if attrs::kinds()[kind as usize].1 == b't' => add(&mut l, kind, AttrVal::Ty(T::NULL)),
                            "uwtable" => add(&mut l, kind, AttrVal::Int(2)),
                            _ => add(&mut l, kind, AttrVal::None),
                        }
                    }
                    1 => {
                        let mut v = r.at(i);
                        i += 1;
                        if name == "memory" {
                            v = if v >> 56 == 0 {
                                // errno used to be part of the rest.
                                let other = v >> 4 & 3;
                                v & 15 | other << 4 | other << 6 | other << 8 | other << 10
                            } else {
                                v & 0xff_ffff_ffff_ffff
                            };
                        }
                        add(&mut l, kind, AttrVal::Int(v));
                    }
                    6 => {
                        let t = self.ty(r.at(i))?;
                        i += 1;
                        add(&mut l, kind, AttrVal::Ty(t));
                    }
                    7 => {
                        let bits = r.at(i) as u32;
                        i += 1;
                        let (lo, hi) = range(&r.v, &mut i, bits);
                        add(&mut l, kind, AttrVal::Range(bits, lo.into(), hi.into()));
                    }
                    8 => {
                        let (n, bits) = (r.at(i), r.at(i + 1) as u32);
                        i += 2;
                        let s = |w: &[u64]| crate::big::to_signed_string(w, bits);
                        let l2: Vec<String> = (0..n).map(|_| range(&r.v, &mut i, bits)).map(|(a, b)| format!("({}, {})", s(&a), s(&b))).collect();
                        add(&mut l, kind, AttrVal::Text(l2.join(", ").into_bytes().into()));
                    }
                    _ => return bad("unknown attribute form"),
                }
            }
            self.groups.insert(r.at(0), l);
        }
        Ok(())
    }
    fn param_attrs(&mut self) -> R<()> {
        let mut b = self.b.enter(9);
        let mut r = Rec::default();
        while let Entry::Record = self.b.next(&mut b, &mut r)? {
            let mut l = AttrList::default();
            for g in r.v.iter().filter_map(|g| self.groups.get(g)) {
                l.func.extend(&g.func);
                l.ret.extend(&g.ret);
                for (i, p) in g.params.iter().enumerate().filter(|p| !p.1.is_empty()) {
                    l.at_mut(i as u32 + 1).extend(p);
                }
            }
            self.lists.push(l);
        }
        Ok(())
    }

    // ---- constants ----

    fn constants(&mut self) -> R<()> {
        let mut b = self.b.enter(11);
        let mut r = Rec::default();
        let mut ty = self.c.int(32);
        while let Entry::Record = self.b.next(&mut b, &mut r)? {
            if r.code == 1 {
                ty = self.ty(r.at(0))?;
                continue;
            }
            self.values.push(Slot::Raw(Box::new(Raw { ty, code: r.code, v: std::mem::take(&mut r.v) })));
        }
        Ok(())
    }
    /// Value number `i`, made if it is a constant that was not.
    fn value(&mut self, i: u64) -> R<V> {
        let raw = match self.values.get(i as usize) {
            Some(Slot::V(v)) => return Ok(*v),
            Some(Slot::Raw(r)) => r.clone(),
            None => return bad("bad value number"),
        };
        let v = self.constant(&raw)?;
        self.values[i as usize] = Slot::V(v);
        Ok(v)
    }
    fn constant(&mut self, r: &Raw) -> R<V> {
        let t = r.ty;
        let at = |i: usize| r.v.get(i).copied().unwrap_or(0);
        let words = |v: &[u64]| -> Vec<u64> { v.iter().map(|&w| signed(w) as u64).collect() };
        Ok(match r.code {
            2 => null(t),
            3 => undef(t),
            26 => poison(t),
            4 | 35 => int(t, signed(at(0)) as u64),
            5 | 36 => int_wide(t, &crate::big::fit(words(&r.v), t.scalar().n as u32)),
            6 => {
                let bits = match t.scalar().kind {
                    tk::F80 => at(0) as u128 >> 48 << 64 | (at(0) as u128) << 16 & u64::MAX as u128 | at(1) as u128 & 0xffff,
                    _ => at(0) as u128 | (at(1) as u128) << 64,
                };
                fp(t, bits)
            }
            7 => {
                let l: R<Vec<V>> = r.v.iter().map(|&i| self.value(i)).collect();
                aggregate(t, &l?)
            }
            8 | 9 => {
                let mut s: Vec<u8> = r.v.iter().map(|&b| b as u8).collect();
                if r.code == 9 {
                    s.push(0);
                }
                data(t.elem(), &s)
            }
            22 => {
                let e = t.elem();
                let l: Vec<V> = r.v.iter().map(|&w| if e.is_float() { fp(e, w as u128) } else { int(e, w) }).collect();
                aggregate(t, &l)
            }
            10 => {
                let o = BINS[at(0) as usize % 13].0;
                let (x, y) = (self.value(at(1))?, self.value(at(2))?);
                fold::expr_bin(o, x, y, bin_flags(o, at(3)))
            }
            11 => {
                let v = self.value(at(2))?;
                fold::expr_cast(CASTS[at(0) as usize % 14], v, t)
            }
            12 | 20 | 24 | 31 | 32 => {
                let mut i = 1;
                let e = self.ty(at(0))?;
                let mut flags = if r.code == 20 { fl::INBOUNDS | fl::NUSW } else { 0 };
                let mut inrange = None;
                if r.code >= 31 {
                    flags = gep_flags(at(1));
                    i = 2;
                    if r.code == 31 {
                        let bits = at(2) as u32;
                        i = 3;
                        let (a, b) = range(&r.v, &mut i, bits);
                        inrange = Some((zeus_ir::sext(a[0], bits.min(64)), zeus_ir::sext(b[0], bits.min(64))));
                    }
                } else if r.code == 24 {
                    return bad("old inrange index");
                }
                let l: R<Vec<V>> = r.v[i..].chunks_exact(2).map(|p| self.value(p[1])).collect();
                let l = l?;
                let v = fold::expr_gep(e, *l.first().ok_or("Invalid gep")?, &l[1..], flags);
                match inrange {
                    Some((a, b)) if v.kind == vk::EXPR && v.op == op::GEP => {
                        key_expr(op::GEP, v.ty, &l, v.flags, KeyData::InRange(e, a, b))
                    }
                    _ => v,
                }
            }
            14 => {
                let (v, i) = (self.value(at(1))?, self.value(at(3))?);
                values::LLVMConstExtractElement(v, i)
            }
            15 => {
                let (v, e, i) = (self.value(at(0))?, self.value(at(1))?, self.value(at(3))?);
                values::LLVMConstInsertElement(v, e, i)
            }
            16 | 19 => {
                let o = (r.code == 19) as usize;
                let (a, b, m) = (self.value(at(o))?, self.value(at(o + 1))?, self.value(at(o + 2))?);
                values::LLVMConstShuffleVector(a, b, m)
            }
            21 => {
                let f = self.value(at(1))?;
                let b = self.block_of(f, at(2));
                block_address(f, b)
            }
            27 | 29 => self.value(at(1))?,
            33 | 34 => {
                let l: R<Vec<V>> = r.v.iter().take(4).map(|&i| self.value(i)).collect();
                let l = l?;
                values::LLVMConstantPtrAuth(l[0], l[1], l[2], l[3])
            }
            30 => {
                let f = self.ty(at(0))?;
                let n = at(2) as usize;
                let s: Vec<u8> = r.v.iter().skip(3).take(n).map(|&c| c as u8).collect();
                let k: Vec<u8> = r.v.iter().skip(4 + n).take(at(3 + n) as usize).map(|&c| c as u8).collect();
                let on = |b: u64| at(1) >> b & 1 != 0;
                values::inline_asm(f, &s, &k, on(0), on(1), on(2), on(3))
            }
            _ => return Err(format!("Invalid bitcode: constant of kind {} is not supported", r.code)),
        })
    }
    fn block_of(&mut self, f: V, n: u64) -> V {
        if f == self.f {
            return self.blocks.get(n as usize).copied().unwrap_or(V::NULL);
        }
        if let Some(b) = f.blocks().nth(n as usize) {
            return b;
        }
        if let Some(e) = self.early.iter().find(|e| e.0 == f && e.1 == n) {
            return e.2;
        }
        let b = new_block(self.c, b"");
        self.early.push((f, n, b));
        b
    }
    /// Initializers, aliasees, personalities, and what metadata says of globals.
    fn resolve(&mut self) -> R<()> {
        for l in std::mem::take(&mut self.late) {
            for (k, n) in l.ops {
                let v = self.value(n - 1)?;
                match l.g.kind {
                    vk::FUNC => values::set_func_op(l.g, k, v),
                    vk::GLOBAL => l.g.push_op(v),
                    _ => l.g.set_op(0, v),
                }
            }
        }
        for (name, ops) in std::mem::take(&mut self.named) {
            let mut n = module::named_md(self.m, &name);
            for o in ops {
                n.ops.push(self.md(o)?);
            }
        }
        for d in std::mem::take(&mut self.decls) {
            let mut g = self.value(d[0])?;
            for p in d[1..].chunks_exact(2) {
                let m = self.md(p[1])?;
                let k = self.kinds.get(&p[0]).copied().unwrap_or(p[0] as u32);
                g.mds.get_or_insert_default().push((k, m));
            }
        }
        Ok(())
    }

    // ---- metadata ----

    fn metadata(&mut self) -> R<()> {
        let mut b = self.b.enter(15);
        let mut r = Rec::default();
        let mut name = Vec::new();
        while let Entry::Record = self.b.next(&mut b, &mut r)? {
            match r.code {
                1 => {
                    let m = self.c.md_str(&r.text(0));
                    self.mds.push(MdSlot::Done(m));
                }
                4 => name = r.text(0),
                10 => self.named.push((std::mem::take(&mut name), std::mem::take(&mut r.v))),
                6 => {
                    let n = self.c.md_kind(&r.text(1));
                    self.kinds.insert(r.at(0), n);
                }
                35 => {
                    // Lengths as VBR6, then the characters.
                    let (n, off) = (r.at(0) as usize, r.at(1) as usize);
                    let blob = self.b.s.get(r.blob.0..r.blob.1).ok_or("Invalid metadata strings")?;
                    let mut len = Bits { s: blob, at: 0, info: BTreeMap::new() };
                    let mut at = off;
                    for _ in 0..n {
                        let l = len.vbr(6) as usize;
                        let s = blob.get(at..at + l).ok_or("Invalid metadata strings")?;
                        self.mds.push(MdSlot::Done(self.c.md_str(s)));
                        at += l;
                    }
                }
                36 => self.decls.push(std::mem::take(&mut r.v)),
                38 | 39 => {}
                _ => self.mds.push(MdSlot::Raw(r.code, std::mem::take(&mut r.v))),
            }
        }
        Ok(())
    }
    fn md_or_null(&mut self, i: u64) -> R<Md> {
        if i == 0 { Ok(Md::NULL) } else { self.md(i - 1) }
    }
    fn md(&mut self, i: u64) -> R<Md> {
        let (code, v) = match self.mds.get(i as usize) {
            Some(MdSlot::Done(m)) => return Ok(*m),
            Some(MdSlot::Raw(c, v)) => (*c, v.clone()),
            None => return bad("bad metadata number"),
        };
        if code == 2 {
            // Of a function, it may come later.
            let t = self.ty(v[0])?;
            let x = self.operand(v.get(1).copied().unwrap_or(0), Some(t))?;
            let m = self.c.md_val(x);
            self.mds[i as usize] = MdSlot::Done(m);
            return Ok(m);
        }
        // Stands for it while its operands are read: they may lead back here.
        let hole = self.c.md_temp(&[]);
        self.mds[i as usize] = MdSlot::Done(hole);
        let m = if matches!(code, 3 | 5) {
            let ops: R<Vec<Md>> = v.iter().map(|&o| self.md_or_null(o)).collect();
            if code == 5 { self.c.md_distinct(&ops?) } else { self.c.md_node(&ops?) }
        } else {
            self.di(code, &v)?
        };
        self.mds[i as usize] = MdSlot::Done(m);
        hole.replace_in_nodes(m);
        Ok(m)
    }
    /// A debug information node: `table` gives its fields in the order they are printed.
    fn di(&mut self, code: u32, v: &[u64]) -> R<Md> {
        use crate::api::debuginfo as d;
        let at = |i: usize| v.get(i).copied().unwrap_or(0);
        let Some((kind, table)) = d::layout_of(code) else {
            return Err(format!("Invalid bitcode: metadata of kind {code} is not supported"));
        };
        let mut fields = Vec::new();
        let mut tag = 0;
        if code == 29 {
            fields = d::expression(&v[1..]).into_iter().map(|s| ("", F::Raw(s))).collect();
        } else if code == 46 {
            for &o in v {
                fields.push(("", F::Md(self.md(o)?)));
            }
            return Ok(self.c.md_di(Di { kind, tag, fields }, false));
        } else if code == 14 {
            // Flags, width, name, value.
            let bits = if at(0) & 4 != 0 { at(1) as u32 } else { 64 };
            let w: Vec<u64> = if at(0) & 4 != 0 { v[3..].iter().map(|&w| signed(w) as u64).collect() } else { vec![signed(at(1)) as u64] };
            let unsigned = at(0) & 2 != 0;
            let s = if unsigned { crate::big::to_string(&w) } else { crate::big::to_signed_string(&w, bits) };
            let n = self.md_or_null(at(2))?;
            fields.push(("name", F::Str(n.some().and_then(|n| n.str().map(<[u8]>::to_vec)).unwrap_or_default())));
            fields.push(("value", F::Raw(s)));
            if unsigned {
                fields.push(("isUnsigned", F::Raw("true".into())));
            }
        }
        for &(name, i, how) in table {
            let x = at(i);
            let f = match how {
                b'M' | b'm' => {
                    let m = self.md_or_null(x)?;
                    if m.is_null() && how == b'm' {
                        continue;
                    }
                    F::Md(m)
                }
                // A number, or a node that tells how to compute it.
                b'c' => match self.md_or_null(x)?.some() {
                    None => continue,
                    Some(m) => match m.val().filter(|v| v.kind == vk::INT) {
                        Some(n) => F::Raw(zeus_ir::sext(n.bits(), (n.ty.n as u32).min(64)).to_string()),
                        None => F::Md(m),
                    },
                },
                // Numbered from 0.
                b'0' => F::Md(self.md(x)?),
                b's' | b'S' => {
                    let m = self.md_or_null(x)?;
                    match m.some().and_then(|m| m.str().map(<[u8]>::to_vec)) {
                        Some(s) => F::Str(s),
                        None if how == b'S' => F::Str(Vec::new()),
                        None => continue,
                    }
                }
                b'n' if x == 0 => continue,
                b'n' | b'N' => F::UInt(x),
                // A size, as a number or as metadata.
                b'z' => {
                    let as_md = if code == 18 { at(0) & 4 != 0 } else { at(0) & 2 != 0 };
                    let n = if as_md { self.md_or_null(x)?.some().and_then(|m| m.int()).unwrap_or(0) } else { x };
                    if n == 0 {
                        continue;
                    }
                    F::UInt(n)
                }
                b'a' if x == 0 => continue,
                b'a' => F::UInt(x - 1),
                b't' => {
                    tag = x as u16;
                    match d::shown_tag(kind, tag) {
                        Some(s) => F::Raw(s),
                        None => continue,
                    }
                }
                b'f' if x == 0 => continue,
                b'f' => {
                    fields.push(("_flags", F::UInt(x)));
                    F::Raw(d::flag_names(x as u32))
                }
                b'b' if x == 0 => continue,
                b'b' => F::Raw("true".into()),
                b'B' => F::Raw(if x != 0 { "true" } else { "false" }.into()),
                b'i' if x != 0 => continue,
                b'i' => F::Raw("false".into()),
                // The bit above the distinct one.
                b'x' if at(0) & 2 == 0 => continue,
                b'x' => F::Raw("true".into()),
                _ => match d::enumeration(name, x) {
                    Some(s) => F::Raw(s),
                    None => continue,
                },
            };
            fields.push((name, f));
        }
        if tag == 0 {
            tag = d::default_tag(kind);
        }
        Ok(self.c.md_di(Di { kind, tag, fields }, at(0) & 1 != 0))
    }

    // ---- functions ----

    fn function(&mut self) -> R<()> {
        let f = *self.bodies.get(self.next_body).ok_or("Invalid bitcode: too many bodies")?;
        self.next_body += 1;
        self.f = f;
        let (nvalues, nmds) = (self.values.len(), self.mds.len());
        self.blocks.clear();
        self.waiting.clear();
        for &a in &f.glob().args {
            self.values.push(Slot::V(a));
        }
        let mut b = self.b.enter(12);
        let mut r = Rec::default();
        let mut block = 0;
        let mut bundles: Vec<(Box<[u8]>, Vec<V>)> = Vec::new();
        let mut loc = Md::NULL;
        let mut last = V::NULL;
        let mut names: Vec<(V, Vec<u8>)> = Vec::new();
        let mut attachments = Vec::new();
        let mut insts = Vec::new();
        loop {
            match self.b.next(&mut b, &mut r)? {
                Entry::End => break,
                Entry::Sub(11) => self.constants()?,
                Entry::Sub(15) => self.metadata()?,
                Entry::Sub(14) => {
                    let mut k = self.b.enter(14);
                    while let Entry::Record = self.b.next(&mut k, &mut r)? {
                        let v = match r.code {
                            1 => self.value(r.at(0))?,
                            2 => *self.blocks.get(r.at(0) as usize).ok_or("Invalid bitcode: bad block name")?,
                            _ => continue,
                        };
                        names.push((v, r.text(1)));
                    }
                }
                Entry::Sub(16) => {
                    let mut k = self.b.enter(16);
                    while let Entry::Record = self.b.next(&mut k, &mut r)? {
                        attachments.push(std::mem::take(&mut r.v));
                    }
                }
                Entry::Sub(_) => self.b.skip(),
                Entry::Record => match r.code {
                    1 => {
                        for n in 0..r.at(0) {
                            let known = self.early.iter().position(|e| e.0 == f && e.1 == n).map(|i| self.early.swap_remove(i).2);
                            let k = known.unwrap_or_else(|| new_block(self.c, b""));
                            k.insert_block(f, V::NULL);
                            self.blocks.push(k);
                        }
                    }
                    33 => last.set_metadata(0, loc),
                    35 => {
                        let (scope, ia) = (self.md_or_null(r.at(2))?, self.md_or_null(r.at(3))?);
                        let mut l = vec![("line", F::UInt(r.at(0)))];
                        l.extend([("column", r.at(1))].iter().filter(|f| f.1 != 0).map(|f| (f.0, F::UInt(f.1))));
                        l.push(("scope", F::Md(scope)));
                        l.extend(ia.some().map(|ia| ("inlinedAt", F::Md(ia))));
                        l.extend((r.at(4) != 0).then(|| ("isImplicitCode", F::Raw("true".into()))));
                        l.extend([("atomGroup", r.at(5)), ("atomRank", r.at(6))].iter().filter(|f| f.1 != 0).map(|f| (f.0, F::UInt(f.1))));
                        loc = self.c.md_di(Di { kind: mk::LOCATION, tag: 0, fields: l }, false);
                        last.set_metadata(0, loc);
                    }
                    55 => {
                        let mut i = 1;
                        let mut l = Vec::new();
                        while i < r.v.len() {
                            l.push(self.pair(&r, &mut i)?);
                        }
                        let tag = self.tags.get(r.at(0) as usize).ok_or("Invalid bitcode: bad bundle")?;
                        bundles.push((tag.clone().into(), l));
                    }
                    60 => {}
                    61..=66 => {
                        let mut i = 3;
                        let label = r.code == 65;
                        let mut rec = Record {
                            kind: [2, 1, 3, 2, 0, 4][r.code as usize - 61],
                            loc: self.md(r.at(0))?,
                            var: self.md(r.at(1))?,
                            expr: if label { Md::NULL } else { self.md(r.at(2))? },
                            ..Default::default()
                        };
                        if r.code == 64 {
                            let v = self.pair(&r, &mut i)?;
                            rec.val = self.c.md_val(v);
                        } else if !label {
                            rec.val = self.md(r.at(3))?;
                        }
                        if r.code == 63 {
                            rec.assign = Some(Box::new((self.md(r.at(4))?, self.md(r.at(6))?, self.md(r.at(5))?)));
                        }
                        last.add_record(rec);
                    }
                    _ => {
                        let i = self.instruction(&r, &mut bundles)?;
                        let to = *self.blocks.get(block).ok_or("Invalid bitcode: instruction after the last block")?;
                        i.insert_inst(to, V::NULL);
                        block += i.is_term() as usize;
                        last = i;
                        insts.push(i);
                        if !i.ty.is_void() {
                            let n = self.values.len() as u64;
                            self.values.push(Slot::V(i));
                            if let Some(p) = self.waiting.remove(&n) {
                                if p.ty != i.ty {
                                    return bad("type mismatch of a value used before its definition");
                                }
                                p.replace_all_uses(i);
                                p.free();
                            }
                        }
                    }
                },
            }
        }
        if !self.waiting.is_empty() {
            return bad("use of an undefined value");
        }
        for (v, n) in names {
            v.set_name(&n);
        }
        for a in attachments {
            let (mut to, pairs) = if a.len() % 2 == 0 { (f, &a[..]) } else { (*insts.get(a[0] as usize).ok_or("Invalid attachment")?, &a[1..]) };
            for p in pairs.chunks_exact(2) {
                let k = self.kinds.get(&p[0]).copied().unwrap_or(p[0] as u32);
                let m = self.md(p[1])?;
                to.set_metadata(k, m);
            }
        }
        self.values.truncate(nvalues);
        self.mds.truncate(nmds);
        self.f = V::NULL;
        Ok(())
    }
    /// Value number `n`, or a placeholder when it is defined later.
    fn operand(&mut self, n: u64, t: Option<T>) -> R<V> {
        if (n as usize) < self.values.len() {
            return self.value(n);
        }
        let Some(t) = t else { return bad("value used before its definition without a type") };
        let mut c = self.c;
        Ok(*self.waiting.entry(n).or_insert_with(|| c.new_value(vk::ARG, t)))
    }
    fn number(&self, rel: u64) -> u64 {
        (self.values.len() as u64).wrapping_sub(rel as u32 as u64) & 0xffff_ffff
    }
    /// A relative number, followed by a type when it is a later value.
    fn pair(&mut self, r: &Rec, i: &mut usize) -> R<V> {
        let n = self.number(r.at(*i));
        *i += 1;
        let t = if n as usize >= self.values.len() {
            *i += 1;
            Some(self.ty(r.at(*i - 1))?)
        } else {
            None
        };
        self.operand(n, t)
    }
    /// A relative number whose type is known.
    fn typed(&mut self, r: &Rec, i: &mut usize, t: T) -> R<V> {
        *i += 1;
        if t.kind == tk::METADATA {
            let m = self.md(self.number(r.at(*i - 1)))?;
            return Ok(self.c.md_as_value(m));
        }
        self.operand(self.number(r.at(*i - 1)), Some(t))
    }
    fn bb(&self, i: u64) -> R<V> {
        self.blocks.get(i as usize).copied().ok_or_else(|| "Invalid bitcode: bad block number".into())
    }
    fn instruction(&mut self, r: &Rec, bundles: &mut Vec<(Box<[u8]>, Vec<V>)>) -> R<V> {
        let c = self.c;
        let void = c.types.void;
        let token = || c.simple(tk::TOKEN);
        let mut i = 0;
        let at = |i: usize| r.at(i);
        Ok(match r.code {
            2 => {
                let a = self.pair(r, &mut i)?;
                let b = self.typed(r, &mut i, a.ty)?;
                let (x, y) = BINS[at(i) as usize % 13];
                let o = if a.ty.scalar().is_float() { y } else { x };
                let mut v = inst(o, a.ty, &[a, b]);
                v.flags = bin_flags(o, at(i + 1));
                v
            }
            3 => {
                let a = self.pair(r, &mut i)?;
                let t = self.ty(at(i))?;
                let o = CASTS[at(i + 1) as usize % 14];
                let mut v = inst(o, t, &[a]);
                let f = at(i + 2);
                v.flags = match o {
                    op::ZEXT | op::UITOFP if a.ty.scalar().is_int() => if f & 1 != 0 { fl::NNEG } else { 0 },
                    op::TRUNC => bin_flags(op::ADD, f),
                    op::FPTRUNC | op::FPEXT | op::SITOFP => fast(f),
                    _ => 0,
                };
                v
            }
            43 => {
                let (flags, e) = (gep_flags(at(0)), self.ty(at(1))?);
                i = 2;
                let mut l = Vec::new();
                while i < r.v.len() {
                    l.push(self.pair(r, &mut i)?);
                }
                let mut v = inst(op::GEP, fold::gep_type(*l.first().ok_or("Invalid gep")?, &l[1..]), &l);
                v.x = X::Ty(e);
                v.flags = flags;
                v
            }
            26 | 27 => {
                let a = self.pair(r, &mut i)?;
                let mut l = vec![a];
                if r.code == 27 {
                    l.push(self.pair(r, &mut i)?);
                }
                let idx: Vec<u32> = r.v[i.min(r.v.len())..].iter().map(|&x| x as u32).collect();
                let mut t = a.ty;
                for &n in &idx {
                    if !t.is_agg() || n as u64 >= t.nfields() {
                        return bad("bad index in an aggregate");
                    }
                    t = t.field(n as u64);
                }
                let extract = r.code == 26;
                let mut v = inst(if extract { op::EXTRACTVALUE } else { op::INSERTVALUE }, if extract { t } else { a.ty }, &l);
                v.x = X::Idx(idx.into());
                v
            }
            29 => {
                let a = self.pair(r, &mut i)?;
                let b = self.typed(r, &mut i, a.ty)?;
                let k = self.pair(r, &mut i)?;
                let mut v = inst(op::SELECT, a.ty, &[k, a, b]);
                v.flags = fast(at(i));
                v
            }
            6 => {
                let a = self.pair(r, &mut i)?;
                let n = self.pair(r, &mut i)?;
                inst(op::EXTRACTELT, a.ty.scalar(), &[a, n])
            }
            7 => {
                let a = self.pair(r, &mut i)?;
                let e = self.typed(r, &mut i, a.ty.scalar())?;
                let n = self.pair(r, &mut i)?;
                inst(op::INSERTELT, a.ty, &[a, e, n])
            }
            8 => {
                let a = self.pair(r, &mut i)?;
                let b = self.typed(r, &mut i, a.ty)?;
                let m = self.pair(r, &mut i)?;
                let mask = if m.ty.kind == tk::SVEC { vec![if is_null(m) { 0 } else { -1 }; m.ty.n as usize] } else { values::shuffle_mask(m) };
                let mut v = inst(op::SHUFFLE, values::shuffle_type(a.ty, m.ty), &[a, b]);
                v.x = X::Mask(mask.into());
                v
            }
            9 | 28 => {
                let a = self.pair(r, &mut i)?;
                let b = self.typed(r, &mut i, a.ty)?;
                let float = a.ty.scalar().is_float();
                let mut v = inst(if float { op::FCMP } else { op::ICMP }, a.ty.with_scalar(c.int(1)), &[a, b]);
                v.pred = at(i) as u8;
                v.flags = if float { fast(at(i + 1)) } else if at(i + 1) & 1 != 0 { fl::SAMESIGN } else { 0 };
                v
            }
            10 if r.v.is_empty() => inst(op::RET, void, &[]),
            10 => {
                let a = self.pair(r, &mut i)?;
                inst(op::RET, void, &[a])
            }
            11 if r.v.len() == 1 => inst(op::BR, void, &[self.bb(at(0))?]),
            11 => {
                i = 2;
                let k = self.typed(r, &mut i, c.int(1))?;
                inst(op::CONDBR, void, &[k, self.bb(at(0))?, self.bb(at(1))?])
            }
            12 => {
                let t = self.ty(at(0))?;
                i = 1;
                let k = self.typed(r, &mut i, t)?;
                let (mut ops, mut cases) = (vec![k, self.bb(at(2))?], Vec::new());
                for p in r.v[3..].chunks_exact(2) {
                    cases.push(self.value(p[0])?);
                    ops.push(self.bb(p[1])?);
                }
                let mut v = inst(op::SWITCH, void, &ops);
                v.x = X::Cases(cases);
                v
            }
            31 => {
                let t = self.ty(at(0))?;
                i = 1;
                let mut ops = vec![self.typed(r, &mut i, t)?];
                for &b in &r.v[2..] {
                    ops.push(self.bb(b)?);
                }
                inst(op::INDIRECTBR, void, &ops)
            }
            15 => inst(op::UNREACHABLE, void, &[]),
            39 => {
                let a = self.pair(r, &mut i)?;
                inst(op::RESUME, void, &[a])
            }
            16 => {
                let t = self.ty(at(0))?;
                let n = (r.v.len() - 1) / 2;
                let (mut l, mut from) = (Vec::new(), Vec::new());
                for p in r.v[1..1 + 2 * n].chunks_exact(2) {
                    let num = (self.values.len() as i64 - signed(p[0])) as u64;
                    l.push(self.operand(num, Some(t))?);
                    from.push(self.bb(p[1])?);
                }
                let mut v = inst(op::PHI, t, &l);
                v.x = X::Phi(from);
                if r.v.len() % 2 == 0 {
                    v.flags = fast(at(r.v.len() - 1));
                }
                v
            }
            47 => {
                let t = self.ty(at(0))?;
                let mut l = Vec::new();
                i = 3;
                for _ in 0..at(2) {
                    i += 1;
                    l.push(self.pair(r, &mut i)?);
                }
                let mut v = inst(op::LANDINGPAD, t, &l);
                v.set(fl::CLEANUP, at(1) != 0);
                v
            }
            19 => {
                let t = self.ty(at(0))?;
                let n = self.value(at(2))?;
                let k = at(3);
                let space = if r.v.len() > 4 { at(4) as u32 } else { self.m.layout().alloca_space };
                let mut v = inst(op::ALLOCA, c.ptr(space), &[n]);
                v.x = X::Ty(t);
                v.align = (k & 31 | (k >> 8 & 7) << 5) as u8;
                v.set(fl::INALLOCA, k & 32 != 0);
                v.set(fl::SWIFTERROR, k & 128 != 0);
                v
            }
            20 | 41 => {
                let p = self.pair(r, &mut i)?;
                let t = self.ty(at(i))?;
                let mut v = inst(op::LOAD, t, &[p]);
                self.memory(&mut v, r, i + 1, r.code == 41);
                v
            }
            44 | 45 => {
                let p = self.pair(r, &mut i)?;
                let x = self.pair(r, &mut i)?;
                let mut v = inst(op::STORE, void, &[x, p]);
                self.memory(&mut v, r, i, r.code == 45);
                v
            }
            36 => {
                let mut v = inst(op::FENCE, void, &[]);
                v.order = ORDERS[at(0) as usize % 7];
                v.scope = self.scope(at(1));
                v
            }
            46 => {
                let p = self.pair(r, &mut i)?;
                let a = self.pair(r, &mut i)?;
                let b = self.typed(r, &mut i, a.ty)?;
                let mut v = inst(op::CMPXCHG, c.strukt(&[a.ty, c.int(1)], false), &[p, a, b]);
                v.set(fl::VOLATILE, at(i) != 0);
                v.order = ORDERS[at(i + 1) as usize % 7];
                v.scope = self.scope(at(i + 2));
                v.order2 = ORDERS[at(i + 3) as usize % 7];
                v.set(fl::WEAK, at(i + 4) != 0);
                v.align = at(i + 5) as u8;
                v
            }
            38 | 59 => {
                let p = self.pair(r, &mut i)?;
                let x = self.pair(r, &mut i)?;
                let mut v = inst(op::ATOMICRMW, x.ty, &[p, x]);
                v.pred = (at(i) & 31) as u8;
                v.set(fl::ELEMENTWISE, at(i) & 32 != 0);
                v.set(fl::VOLATILE, at(i + 1) != 0);
                v.order = ORDERS[at(i + 2) as usize % 7];
                v.scope = self.scope(at(i + 3));
                v.align = at(i + 4) as u8;
                v
            }
            23 => {
                let t = self.ty(at(0))?;
                i = 1;
                let l = self.typed(r, &mut i, t)?;
                inst(op::VAARG, self.ty(at(2))?, &[l])
            }
            58 => {
                let a = self.pair(r, &mut i)?;
                inst(op::FREEZE, a.ty, &[a])
            }
            56 => {
                let a = self.pair(r, &mut i)?;
                let mut v = inst(op::FNEG, a.ty, &[a]);
                v.flags = fast(at(i + 1));
                v
            }
            48 | 49 => {
                let p = self.typed(r, &mut i, token())?;
                let mut l = vec![p];
                if r.v.len() > 1 {
                    l.push(self.bb(at(1))?);
                }
                inst(if r.code == 48 { op::CLEANUPRET } else { op::CATCHRET }, void, &l)
            }
            50 | 51 => {
                let p = self.typed(r, &mut i, token())?;
                let n = at(i);
                i += 1;
                let mut l = Vec::new();
                for _ in 0..n {
                    l.push(self.pair(r, &mut i)?);
                }
                l.push(p);
                inst(if r.code == 50 { op::CATCHPAD } else { op::CLEANUPPAD }, token(), &l)
            }
            52 => {
                let p = self.typed(r, &mut i, token())?;
                let n = at(i) as usize;
                let to = at(i + 1 + n);
                let unwind = r.v.len() > i + 1 + n;
                let mut l = vec![p];
                if unwind {
                    l.push(self.bb(to)?);
                }
                for k in 0..n {
                    l.push(self.bb(at(i + 1 + k))?);
                }
                let mut v = inst(op::CATCHSWITCH, token(), &l);
                v.num = unwind as u32;
                v
            }
            34 | 13 | 57 => self.call(r, bundles)?,
            n => return Err(format!("Invalid bitcode: instruction of kind {n} is not supported")),
        })
    }
    fn scope(&self, n: u64) -> u8 {
        self.scopes.get(n as usize).copied().unwrap_or(n as u8)
    }
    /// Alignment, volatile, and the ordering of an atomic access.
    fn memory(&self, v: &mut V, r: &Rec, i: usize, atomic: bool) {
        v.align = r.at(i) as u8;
        v.set(fl::VOLATILE, r.at(i + 1) != 0);
        if atomic {
            v.order = ORDERS[r.at(i + 2) as usize % 7];
            v.scope = self.scope(r.at(i + 3));
        }
    }
    fn call(&mut self, r: &Rec, bundles: &mut Vec<(Box<[u8]>, Vec<V>)>) -> R<V> {
        let attrs = if r.at(0) == 0 { AttrList::default() } else { self.lists.get(r.at(0) as usize - 1).cloned().unwrap_or_default() };
        let cc = r.at(1);
        let mut i = 2;
        let mut dests = Vec::new();
        let mut flags = 0;
        let (o, conv) = match r.code {
            34 => {
                if cc >> 17 & 1 != 0 {
                    flags = fast(r.at(i));
                    i += 1;
                }
                let tail = if cc >> 14 & 1 != 0 { 2 } else if cc >> 16 & 1 != 0 { 3 } else { cc as u32 & 1 };
                flags |= tail << fl::TAIL_SHIFT;
                (op::CALL, cc >> 1 & 1023)
            }
            13 => {
                dests = vec![self.bb(r.at(2))?, self.bb(r.at(3))?];
                i = 4;
                (op::INVOKE, cc & !(1 << 13))
            }
            _ => {
                let n = r.at(3) as usize;
                dests.push(self.bb(r.at(2))?);
                for k in 0..n {
                    dests.push(self.bb(r.at(4 + k))?);
                }
                i = 4 + n;
                (op::CALLBR, cc >> 1 & 1023)
            }
        };
        let fty = self.ty(r.at(i))?;
        i += 1;
        if fty.kind != tk::FUNC {
            return bad("call without a function type");
        }
        let callee = self.pair(r, &mut i)?;
        let mut ops = Vec::new();
        for &p in fty.params() {
            if p.kind == tk::LABEL {
                ops.push(self.bb(r.at(i))?);
                i += 1;
            } else {
                ops.push(self.typed(r, &mut i, p)?);
            }
        }
        while fty.flag && i < r.v.len() {
            ops.push(self.pair(r, &mut i)?);
        }
        let mut bs = Vec::new();
        for (tag, l) in std::mem::take(bundles) {
            let from = ops.len() as u32;
            ops.extend(l);
            bs.push((tag, from, ops.len() as u32));
        }
        let indirect = if o == op::CALLBR { dests.len() as u32 - 1 } else { 0 };
        ops.extend(dests);
        ops.push(callee);
        let mut v = inst(o, fty.ret(), &ops);
        v.flags = flags;
        v.x = X::Call(Box::new(Call { fty: Some(fty), attrs, cc: conv as u32, bundles: bs, indirect }));
        Ok(v)
    }
}

/// Two bounds, in one word each or in several.
fn range(v: &[u64], i: &mut usize, bits: u32) -> (Vec<u64>, Vec<u64>) {
    let at = |i: usize| v.get(i).copied().unwrap_or(0);
    if bits <= 64 {
        *i += 2;
        let f = |x: u64| vec![mask(signed(x) as u64, bits)];
        return (f(at(*i - 2)), f(at(*i - 1)));
    }
    // Number of words of each, then the words.
    let (a, b) = (at(*i) as u32 as usize, (at(*i) >> 32) as usize);
    let take = |from: usize, n: usize| crate::big::fit((0..n).map(|k| signed(at(from + k)) as u64).collect(), bits);
    let r = (take(*i + 1, a), take(*i + 1 + a, b));
    *i += 1 + a + b;
    r
}
