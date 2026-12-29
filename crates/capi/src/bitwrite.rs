//! The graph to LLVM bitcode, for LLVM's own tools: `llvm-dis`, `clang x.bc`, `lld -flto`. The mirror of [`crate::bitcode`].
//!
//! Records are written without LLVM's abbreviations, except where the format demands one. `Err` names what has no form here;
//! the caller then writes text, which the same tools read too, apart from a linker.
use crate::api::debuginfo as d;
use crate::attrs::{self, AttrVal, FN, STRING};
use crate::consts;
use crate::graph::*;
use crate::meta::*;
use crate::types::*;
use std::collections::BTreeMap;
use zeus_ir::util::Map;

type R<X> = Result<X, String>;

// ---- bits ----

/// Abbreviation numbers take this many bits in every block.
const WIDTH: u32 = 3;

#[derive(Default)]
struct Bits {
    w: Vec<u32>,
    cur: u64,
    n: u32,
}
impl Bits {
    fn fixed(&mut self, v: u64, n: u32) {
        self.cur |= v << self.n;
        self.n += n;
        if self.n >= 32 {
            self.w.push(self.cur as u32);
            self.cur >>= 32;
            self.n -= 32;
        }
    }
    fn vbr(&mut self, mut v: u64, n: u32) {
        let more = 1u64 << (n - 1);
        while v >= more {
            self.fixed(v & (more - 1) | more, n);
            v >>= n - 1;
        }
        self.fixed(v, n);
    }
    fn align(&mut self) {
        if self.n > 0 {
            self.w.push(self.cur as u32);
            (self.cur, self.n) = (0, 0);
        }
    }
    fn record(&mut self, code: u32, v: &[u64]) {
        self.fixed(3, WIDTH);
        self.vbr(code as u64, 6);
        self.vbr(v.len() as u64, 6);
        v.iter().for_each(|&v| self.vbr(v, 6));
    }
    fn text(&mut self, code: u32, s: &[u8]) {
        self.record(code, &s.iter().map(|&c| c as u64).collect::<Vec<_>>());
    }
    /// A finished block, inside this one or at the top of the file, where numbers take 2 bits.
    fn block(&mut self, id: u32, mut b: Bits, width: u32) {
        b.fixed(0, WIDTH);
        b.align();
        self.fixed(1, width);
        self.vbr(id as u64, 8);
        self.vbr(WIDTH as u64, 4);
        self.align();
        self.w.push(b.w.len() as u32);
        self.w.append(&mut b.w);
    }
    /// The first abbreviation of a block: a literal code, `numbers` numbers, then bytes.
    fn define_blob(&mut self, code: u64, numbers: u32) {
        self.fixed(2, WIDTH);
        self.vbr(2 + numbers as u64, 5);
        self.fixed(1, 1);
        self.vbr(code, 8);
        for _ in 0..numbers {
            self.fixed(0, 1);
            self.fixed(2, 3);
            self.vbr(6, 5);
        }
        self.fixed(0, 1);
        self.fixed(5, 3);
    }
    fn blob(&mut self, numbers: &[u64], s: &[u8]) {
        self.fixed(4, WIDTH);
        numbers.iter().for_each(|&n| self.vbr(n, 6));
        self.vbr(s.len() as u64, 6);
        self.align();
        self.w.extend(s.chunks(4).map(|c| {
            let mut w = [0; 4];
            w[..c.len()].copy_from_slice(c);
            u32::from_le_bytes(w)
        }));
    }
    /// The first abbreviation of a symbol table: a code of 2 bits, a number, then characters.
    fn define_names(&mut self) {
        self.fixed(2, WIDTH);
        self.vbr(4, 5);
        for (kind, n) in [(1, 2), (2, 8), (3, 0), (1, 8)] {
            self.fixed(0, 1);
            self.fixed(kind, 3);
            if kind != 3 {
                self.vbr(n, 5);
            }
        }
    }
    fn name(&mut self, code: u64, value: u64, s: &[u8]) {
        self.fixed(4, WIDTH);
        self.fixed(code, 2);
        self.vbr(value, 8);
        self.vbr(s.len() as u64, 6);
        s.iter().for_each(|&c| self.fixed(c as u64, 8));
    }
}

/// The sign goes to the lowest bit.
fn signed(v: i64) -> u64 {
    if v >= 0 { (v as u64) << 1 } else { v.wrapping_neg() as u64 * 2 | 1 }
}
fn number(v: i64) -> u64 {
    // The lowest number has no opposite: LLVM writes it as minus zero.
    if v == i64::MIN { 1 } else { signed(v) }
}

// ---- numbers of LLVM's enumerations ----

fn position(l: &[u8], x: u8) -> u64 {
    l.iter().position(|&y| y == x).unwrap_or(0) as u64
}
fn linkage(l: u8) -> u64 {
    [0, 12, 18, 19, 19, 16, 17, 2, 3, 9, 0, 0, 7, 0, 8, 9, 9].get(l as usize).copied().unwrap_or(0)
}
fn unnamed(u: u8) -> u64 {
    [0, 2, 1][u as usize % 3]
}
fn order(o: u8) -> u64 {
    position(&crate::bitcode::ORDERS, o)
}
fn fast(f: u32) -> u64 {
    (f as u64 & 1) << 7 | f as u64 & 0x7e
}
fn bin_flags(o: u8, f: u32) -> u64 {
    let bit = |b: u32, n: u32| if f & b != 0 { 1 << n } else { 0 };
    match o {
        op::ADD | op::SUB | op::MUL | op::SHL | op::TRUNC => bit(fl::NUW, 0) | bit(fl::NSW, 1),
        op::UDIV | op::SDIV | op::LSHR | op::ASHR => bit(fl::EXACT, 0),
        op::OR => bit(fl::DISJOINT, 0),
        op::ZEXT => bit(fl::NNEG, 0),
        op::UITOFP if f & fl::NNEG != 0 => 1,
        op::UITOFP | op::SITOFP | op::FPTRUNC | op::FPEXT => fast(f),
        _ if op::is_float_bin(o) => fast(f),
        _ => 0,
    }
}
fn gep_flags(f: u32) -> u64 {
    (f & fl::INBOUNDS != 0) as u64 | ((f & fl::NUSW != 0) as u64) << 1 | ((f & fl::NUW != 0) as u64) << 2
}
fn bin_code(o: u8) -> Option<u64> {
    crate::bitcode::BINS.iter().position(|b| b.0 == o || b.1 == o && o != 0).map(|i| i as u64)
}

// ---- the writer ----

struct Writer {
    m: M,
    types: Map<T, u64>,
    type_block: Bits,
    ntypes: u64,
    /// Attributes of one place (function, result, parameter), then the lists of them that functions and calls have.
    groups: Map<(u32, Vec<A>), u64>,
    group_block: Bits,
    lists: Map<Vec<u64>, u64>,
    list_block: Bits,
    values: Map<V, u64>,
    mds: Map<Md, u64>,
    strtab: Vec<u8>,
    tags: Vec<Vec<u8>>,
    /// Numbers of names of debug information, looked up once.
    names: Map<(&'static str, String), u64>,
    ops: Map<String, u64>,
}

/// What must be written in the block of constants or of metadata of a function or of the module.
#[derive(Default)]
struct Found {
    consts: Vec<V>,
    strs: Vec<Md>,
    nodes: Vec<Md>,
}

pub fn write(m: M) -> R<Vec<u8>> {
    let mut w = Writer {
        m,
        types: Map::default(),
        type_block: Bits::default(),
        ntypes: 0,
        groups: Map::default(),
        group_block: Bits::default(),
        lists: Map::default(),
        list_block: Bits::default(),
        values: Map::default(),
        mds: Map::default(),
        strtab: Vec::new(),
        tags: Vec::new(),
        names: Map::default(),
        ops: Map::default(),
    };
    let module = w.module()?;
    let mut out = Bits::default();
    out.w.push(u32::from_le_bytes(*b"BC\xc0\xde"));
    let mut id = Bits::default();
    id.text(1, b"LLVM23.1.0");
    id.record(2, &[0]);
    out.block(13, id, 2);
    out.block(8, module, 2);
    let mut names = Bits::default();
    names.define_blob(1, 0);
    names.blob(&[], &w.strtab);
    out.block(23, names, 2);
    Ok(out.w.iter().flat_map(|w| w.to_le_bytes()).collect())
}

impl Writer {
    fn module(&mut self) -> R<Bits> {
        let m = self.m;
        let globals: Vec<V> = [m.globals, m.funcs, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()).collect();
        for &g in &globals {
            self.values.insert(g, self.values.len() as u64);
        }
        // Everything global constants and metadata need, before anything is written.
        let mut found = Found::default();
        for &g in &globals {
            g.operands().filter(|o| !o.is_null()).for_each(|o| self.constant(o, &mut found));
        }
        for n in &m.named_md {
            n.ops.iter().for_each(|&o| self.md(o, &mut found));
        }
        for &g in &globals {
            self.attached(g, &mut found);
        }
        for i in m.funcs.iter().flat_map(|f| f.blocks()).flat_map(|b| b.insts()) {
            self.attached(i, &mut found);
            for r in i.records() {
                [r.loc, r.var, r.expr, r.val].into_iter().for_each(|o| self.md(o, &mut found));
                if let Some(a) = &r.assign {
                    [a.0, a.1, a.2].into_iter().for_each(|o| self.md(o, &mut found));
                }
            }
            if matches!(i.op, op::CALL | op::INVOKE) {
                for o in i.operands() {
                    if let X::Md(o) = o.x {
                        self.md(o, &mut found);
                    }
                }
            }
        }
        let constants = self.constants(&found.consts)?;
        let metadata = self.metadata(&found, &globals)?;

        let mut head = Bits::default();
        let mut comdats: BTreeMap<Cd, u64> = BTreeMap::new();
        for &g in &globals {
            if let Some(c) = g.glob().comdat.some()
                && !comdats.contains_key(&c)
            {
                comdats.insert(c, comdats.len() as u64 + 1);
                let (at, n) = self.string(c.name.bytes());
                head.record(12, &[at, n, c.kind as u64 + 1]);
            }
        }
        for (code, s) in [(2, &m.triple), (3, &m.layout)] {
            if !s.is_empty() {
                head.text(code, s.bytes());
            }
        }
        for (target, text) in &m.asm {
            // TODO: record 19, `key NUL value`, for each `key: "value"`; the values hold commas. Text meanwhile.
            if !target.is_empty() {
                return Err("module assembly with a target".into());
            }
            head.text(4, text);
        }
        let mut sections: Vec<&[u8]> = Vec::new();
        let mut gcs: Vec<&[u8]> = Vec::new();
        for g in &globals {
            for (l, code, s) in [(&mut sections, 5, &g.glob().section), (&mut gcs, 11, &g.glob().gc)] {
                if !s.is_empty() && !l.contains(&s.bytes()) {
                    l.push(s.bytes());
                    head.text(code, s.bytes());
                }
            }
        }
        if !m.source.is_empty() {
            head.text(16, m.source.bytes());
        }
        for &g in &globals {
            self.global(g, &mut head, &comdats, &sections, &gcs)?;
        }
        let mut functions = Vec::new();
        for f in m.funcs.iter().filter(|f| !f.glob().first.is_null()) {
            functions.push(self.function(f)?);
        }

        // What was numbered on the way comes first.
        let mut out = Bits::default();
        out.record(1, &[2]);
        let mut types = Bits::default();
        types.record(1, &[self.ntypes]);
        let rest = std::mem::take(&mut self.type_block);
        out.block(17, join(types, rest), WIDTH);
        if !self.groups.is_empty() {
            out.block(10, std::mem::take(&mut self.group_block), WIDTH);
            out.block(9, std::mem::take(&mut self.list_block), WIDTH);
        }
        out = join(out, head);
        if !found.consts.is_empty() {
            out.block(11, constants, WIDTH);
        }
        let mut kinds = Bits::default();
        for (i, k) in m.ctx.metas.kinds.iter().enumerate() {
            kinds.record(6, &std::iter::once(i as u64).chain(k.iter().map(|&c| c as u64)).collect::<Vec<_>>());
        }
        out.block(22, kinds, WIDTH);
        out.block(15, metadata, WIDTH);
        if !self.tags.is_empty() {
            let mut tags = Bits::default();
            self.tags.iter().for_each(|t| tags.text(1, t));
            out.block(21, tags, WIDTH);
        }
        let mut scopes = Bits::default();
        m.ctx.scopes.iter().for_each(|s| scopes.text(1, s));
        out.block(26, scopes, WIDTH);
        for f in functions {
            out.block(12, f, WIDTH);
        }
        Ok(out)
    }
    fn string(&mut self, s: &[u8]) -> (u64, u64) {
        let at = self.strtab.len() as u64;
        self.strtab.extend_from_slice(s);
        (at, s.len() as u64)
    }
    fn value(&self, v: V) -> R<u64> {
        self.values.get(&v).copied().ok_or_else(|| "a value that is not in the module".into())
    }

    fn global(&mut self, g: V, out: &mut Bits, comdats: &BTreeMap<Cd, u64>, sections: &[&[u8]], gcs: &[&[u8]]) -> R<()> {
        let x = g.glob();
        let (at, n) = self.string(g.name.bytes());
        let ty = self.ty(x.ty)?;
        let one = |l: &[&[u8]], s: &Name| l.iter().position(|x| *x == s.bytes()).map_or(0, |i| i as u64 + 1);
        let (section, comdat) = (one(sections, &x.section), comdats.get(&x.comdat).copied().unwrap_or(0));
        let (link, vis, dll, tls, un, local) =
            (linkage(x.linkage), x.visibility as u64, x.dll as u64, x.tls as u64, unnamed(x.unnamed), x.dso_local as u64);
        let part = if x.partition.is_empty() { (0, 0) } else { self.string(x.partition.bytes()) };
        let opt = |s: &Self, i: u32| -> R<u64> {
            if i < g.nops && !g.operand(i).is_null() { Ok(s.value(g.operand(i))? + 1) } else { Ok(0) }
        };
        match g.kind {
            vk::GLOBAL => {
                let attrs = self.attr_list(&attrs::AttrList { func: x.attrs.func.clone(), ..Default::default() })?;
                let how = x.constant as u64 | 2 | g.ty.n << 2;
                out.record(7, &[
                    at, n, ty, how, opt(self, 0)?, link, g.align as u64, section, vis, tls, un, x.ext_init as u64, dll, comdat, attrs, local,
                    part.0, part.1,
                ]);
            }
            vk::FUNC => {
                let attrs = self.attr_list(&x.attrs)?;
                out.record(8, &[
                    at, n, ty, x.cc as u64, x.first.is_null() as u64, link, attrs, g.align as u64, section, vis, one(gcs, &x.gc), un,
                    opt(self, 2)?, dll, comdat, opt(self, 1)?, opt(self, 0)?, local, g.ty.n, part.0, part.1,
                ]);
            }
            k => {
                let to = opt(self, 0)?.checked_sub(1).ok_or("an alias of nothing")?;
                if k == vk::ALIAS {
                    out.record(14, &[at, n, ty, g.ty.n, to, link, vis, dll, tls, un, local, part.0, part.1]);
                } else {
                    out.record(18, &[at, n, ty, g.ty.n, to, link, vis, local, part.0, part.1]);
                }
            }
        }
        Ok(())
    }

    // ---- types ----

    fn ty(&mut self, t: T) -> R<u64> {
        if let Some(&n) = self.types.get(&t) {
            return Ok(n);
        }
        let subs: R<Vec<u64>> = t.subs.iter().map(|&s| self.ty(s)).collect();
        let subs = subs?;
        let b = &mut self.type_block;
        let list = |first: &[u64]| [first, &subs].concat();
        if (t.identified || t.kind == tk::TARGET) && !t.name.is_empty() {
            b.text(19, t.name.bytes());
        }
        match t.kind {
            tk::VOID => b.record(2, &[]),
            tk::FLOAT => b.record(3, &[]),
            tk::DOUBLE => b.record(4, &[]),
            tk::LABEL => b.record(5, &[]),
            tk::HALF => b.record(10, &[]),
            tk::BFLOAT => b.record(23, &[]),
            tk::F80 => b.record(13, &[]),
            tk::F128 => b.record(14, &[]),
            tk::PPC128 => b.record(15, &[]),
            tk::METADATA => b.record(16, &[]),
            tk::TOKEN => b.record(22, &[]),
            tk::AMX => b.record(24, &[]),
            tk::INT => b.record(7, &[t.n]),
            tk::BYTE => b.record(27, &[t.n]),
            tk::PTR => b.record(25, &[t.n]),
            tk::ARRAY => b.record(11, &[t.n, subs[0]]),
            tk::VEC => b.record(12, &[t.n, subs[0]]),
            tk::SVEC => b.record(12, &[t.n, subs[0], 1]),
            tk::FUNC => b.record(21, &list(&[t.flag as u64])),
            tk::STRUCT if t.identified && !t.has_body => b.record(6, &[0]),
            tk::STRUCT => b.record(if t.identified { 20 } else { 18 }, &list(&[t.flag as u64])),
            tk::TARGET => {
                let mut l = list(&[subs.len() as u64]);
                l.extend(t.ints.iter().map(|&i| i as u64));
                b.record(26, &l);
            }
            k => return Err(format!("a type of kind {k}")),
        }
        self.types.insert(t, self.ntypes);
        self.ntypes += 1;
        Ok(self.ntypes - 1)
    }

    // ---- attributes ----

    /// 0 without attributes, else 1 + the number of the list.
    fn attr_list(&mut self, l: &attrs::AttrList) -> R<u64> {
        let mut groups = Vec::new();
        let places = std::iter::once((0, &l.ret)).chain(l.params.iter().enumerate().map(|(i, p)| (i as u32 + 1, p)));
        for (at, v) in places.chain([(FN, &l.func)]).filter(|p| !p.1.is_empty()) {
            groups.push(self.group(at, v)?);
        }
        if groups.is_empty() {
            return Ok(0);
        }
        if let Some(&n) = self.lists.get(&groups) {
            return Ok(n);
        }
        self.list_block.record(2, &groups);
        self.lists.insert(groups, self.lists.len() as u64 + 1);
        Ok(self.lists.len() as u64)
    }
    fn group(&mut self, at: u32, l: &[A]) -> R<u64> {
        let key = (at, l.to_vec());
        if let Some(&n) = self.groups.get(&key) {
            return Ok(n);
        }
        let n = self.groups.len() as u64 + 1;
        let mut r = vec![n, at as u64];
        for a in l {
            if a.kind == STRING {
                let AttrVal::Str(k, v) = &a.val else { continue };
                r.push(if v.is_empty() { 3 } else { 4 });
                for s in [k, v].into_iter().take(1 + !v.is_empty() as usize) {
                    r.extend(s.iter().map(|&c| c as u64));
                    r.push(0);
                }
                continue;
            }
            let name = attrs::kind_name(a.kind);
            let kind = attr_number(name).ok_or_else(|| format!("the attribute {name}"))?;
            match &a.val {
                AttrVal::None => r.extend([0, kind]),
                AttrVal::Int(v) => r.extend([1, kind, if name == "memory" { v | 2 << 56 } else { *v }]),
                AttrVal::Ty(t) if t.is_null() => r.extend([5, kind]),
                AttrVal::Ty(t) => {
                    let t = self.ty(*t)?;
                    r.extend([6, kind, t]);
                }
                AttrVal::Range(bits, lo, hi) => {
                    r.extend([7, kind, *bits as u64]);
                    range(&mut r, *bits, lo, hi);
                }
                AttrVal::Text(t) => {
                    // initializes((0, 8), (16, 24))
                    let t = String::from_utf8_lossy(t).replace(['(', ')', ' '], "");
                    let l: Result<Vec<i64>, _> = t.split(',').map(str::parse).collect();
                    let l = l.map_err(|_| format!("the attribute {name}"))?;
                    r.extend([8, kind, l.len() as u64 / 2, 64]);
                    r.extend(l.iter().map(|&n| number(n)));
                }
                AttrVal::Str(..) => {}
            }
        }
        self.group_block.record(3, &r);
        self.groups.insert(key, n);
        Ok(n)
    }

    // ---- constants ----

    /// Puts a constant after those it is made of.
    fn constant(&mut self, v: V, found: &mut Found) {
        if v.is_null() || v.is_global() || !v.is_const() && v.kind != vk::ASM || self.values.contains_key(&v) || matches!(v.x, X::Md(_)) {
            return;
        }
        // Its number is right once those before it have theirs.
        for o in v.operands() {
            if o.kind != vk::BLOCK {
                self.constant(o, found);
            }
        }
        self.values.insert(v, self.values.len() as u64);
        found.consts.push(v);
    }
    fn constants(&mut self, l: &[V]) -> R<Bits> {
        let mut b = Bits::default();
        let mut last = T::NULL;
        for &v in l {
            if v.ty != last {
                last = v.ty;
                b.record(1, &[self.ty(last)?]);
            }
            let (code, r) = self.constant_record(v)?;
            b.record(code, &r);
        }
        Ok(b)
    }
    fn constant_record(&mut self, v: V) -> R<(u32, Vec<u64>)> {
        let t = v.ty;
        let bits = t.scalar().n as u32;
        let ops = |s: &Self| -> R<Vec<u64>> { v.operands().map(|o| s.value(o)).collect() };
        Ok(match (v.kind, &v.x) {
            (vk::ZERO | vk::NULL | vk::TOKEN_NONE | vk::TARGET_NONE, _) => (2, vec![]),
            (vk::UNDEF, _) => (3, vec![]),
            (vk::POISON, _) => (26, vec![]),
            (vk::INT | vk::BYTE, x) => {
                if consts::is_null(v) {
                    return Ok((2, vec![]));
                }
                let (one, many) = if v.kind == vk::INT { (4, 5) } else { (35, 36) };
                match x {
                    X::Bits(n) => (one, vec![number(zeus_ir::sext(*n, bits))]),
                    X::Wide(w) => (many, w.iter().map(|&w| number(w as i64)).collect()),
                    _ => return Err("an integer without a value".into()),
                }
            }
            (vk::FP, x) => {
                let w: Vec<u64> = match x {
                    X::Bits(n) => vec![*n],
                    X::Wide(w) => w.to_vec(),
                    _ => return Err("a float without a value".into()),
                };
                let at = |i: usize| w.get(i).copied().unwrap_or(0);
                (6, if t.kind == tk::F80 { vec![at(1) << 48 | at(0) >> 16, at(0) & 0xffff] } else { w })
            }
            (vk::ARRAY | vk::STRUCT | vk::VECTOR, _) => (7, ops(self)?),
            (vk::DATA_ARRAY | vk::DATA_VECTOR, X::Data(s)) => {
                let e = t.subs[0];
                if t.kind == tk::ARRAY && e.kind == tk::INT && e.n == 8 {
                    return Ok(match s.split_last() {
                        Some((0, s)) if !s.contains(&0) => (9, s.iter().map(|&c| c as u64).collect()),
                        _ => (8, s.iter().map(|&c| c as u64).collect()),
                    });
                }
                let size = s.len() / t.n.max(1) as usize;
                let word = |c: &[u8]| c.iter().rev().fold(0, |w, &b| w << 8 | b as u64);
                (22, s.chunks_exact(size.max(1)).map(word).collect())
            }
            (vk::BLOCKADDR, _) => {
                let (f, b) = (v.operand(0), v.operand(1));
                let n = f.blocks().position(|x| x == b).ok_or("the address of a block of no function")?;
                (21, vec![self.ty(f.ty)?, self.value(f)?, n as u64])
            }
            (vk::ASM, X::Asm(a)) => {
                let mut r = vec![
                    self.ty(a.fty)?,
                    a.side_effects as u64 | (a.align_stack as u64) << 1 | (a.intel as u64) << 2 | (a.can_throw as u64) << 3,
                ];
                for s in [&a.text, &a.constraints] {
                    r.push(s.bytes().len() as u64);
                    r.extend(s.bytes().iter().map(|&c| c as u64));
                }
                (30, r)
            }
            (vk::EXPR, x) => {
                let l = ops(self)?;
                match (v.op, x) {
                    (op::GEP, X::Ty(e) | X::InRange(e, ..)) => {
                        let mut r = vec![self.ty(*e)?, gep_flags(v.flags)];
                        if let X::InRange(_, a, b) = x {
                            r.extend([64, number(*a), number(*b)]);
                        }
                        for (o, n) in v.operands().zip(l) {
                            r.extend([self.ty(o.ty)?, n]);
                        }
                        (if matches!(x, X::Ty(_)) { 32 } else { 31 }, r)
                    }
                    _ if let Some(o) = bin_code(v.op) => (10, vec![o, l[0], l[1], bin_flags(v.op, v.flags)]),
                    _ if crate::bitcode::CASTS.contains(&v.op) => {
                        let from = self.ty(v.operand(0).ty)?;
                        (11, vec![position(&crate::bitcode::CASTS, v.op), from, l[0]])
                    }
                    _ => return Err(format!("a constant {}", op::name(v.op))),
                }
            }
            (vk::PTRAUTH, _) => (33, ops(self)?),
            (k, _) => return Err(format!("a constant of kind {k}")),
        })
    }

    // ---- metadata ----

    fn attached(&mut self, v: V, found: &mut Found) {
        for &(k, m) in v.mds.iter().flat_map(|l| l.iter()) {
            // A location has a record of its own in functions: only what it points to is a node.
            if k == 0
                && v.is_inst()
                && let Some(l) = m.di()
            {
                l.fields.iter().for_each(|f| if let F::Md(m) = f.1 { self.md(m, found) });
                continue;
            }
            self.md(m, found);
        }
    }
    /// Puts a node after its operands. What belongs to one function is left for it.
    fn md(&mut self, m: Md, found: &mut Found) {
        if m.is_null() || self.mds.contains_key(&m) {
            return;
        }
        match &m.x {
            MX::Str(_) => {
                self.mds.insert(m, u64::MAX);
                found.strs.push(m);
            }
            MX::Val(v) => {
                if v.is_const() {
                    self.constant(*v, found);
                    self.mds.insert(m, u64::MAX);
                    found.nodes.push(m);
                }
            }
            MX::Di(l) if l.kind == mk::ARG_LIST => l.fields.iter().for_each(|f| if let F::Md(m) = f.1 { self.md(m, found) }),
            _ => {
                self.mds.insert(m, u64::MAX);
                match &m.x {
                    MX::Node(l) => l.iter().for_each(|&o| self.md(o, found)),
                    MX::Di(l) => {
                        for (k, f) in &l.fields {
                            match f {
                                F::Md(o) => self.md(*o, found),
                                F::Str(s) if !s.is_empty() => self.md(m.ctx.md_str(s), found),
                                F::Raw(n) if bound(l.kind, k) => {
                                    if let Some(o) = bound_node(m.ctx, n) {
                                        self.md(o, found);
                                    }
                                }
                                _ => {}
                            }
                        }
                    }
                    _ => {}
                }
                found.nodes.push(m);
            }
        }
    }
    fn md_id(&self, m: Md) -> R<u64> {
        self.mds.get(&m).copied().filter(|&n| n != u64::MAX).ok_or_else(|| "metadata out of its function".into())
    }
    fn md_or_null(&self, m: Md) -> R<u64> {
        if m.is_null() { Ok(0) } else { Ok(self.md_id(m)? + 1) }
    }
    fn metadata(&mut self, found: &Found, globals: &[V]) -> R<Bits> {
        for (i, &m) in found.strs.iter().chain(&found.nodes).enumerate() {
            self.mds.insert(m, i as u64);
        }
        let mut b = Bits::default();
        if !found.strs.is_empty() {
            let mut lens = Bits::default();
            let text = |m: &Md| m.str().unwrap_or_default().to_vec();
            found.strs.iter().for_each(|m| lens.vbr(text(m).len() as u64, 6));
            lens.align();
            let mut blob: Vec<u8> = lens.w.iter().flat_map(|w| w.to_le_bytes()).collect();
            let at = blob.len() as u64;
            found.strs.iter().for_each(|m| blob.extend(text(m)));
            b.define_blob(35, 2);
            b.blob(&[found.strs.len() as u64, at], &blob);
        }
        for &m in &found.nodes {
            self.node(m, &mut b)?;
        }
        for n in &self.m.named_md {
            b.text(4, n.name.bytes());
            let ops: R<Vec<u64>> = n.ops.iter().map(|&o| self.md_id(o)).collect();
            b.record(10, &ops?);
        }
        for &g in globals.iter().filter(|g| g.glob().first.is_null()) {
            if let Some(l) = &g.mds
                && !l.is_empty()
            {
                let mut r = vec![self.value(g)?];
                for &(k, m) in l.iter() {
                    r.extend([k as u64, self.md_id(m)?]);
                }
                b.record(36, &r);
            }
        }
        Ok(b)
    }
    fn node(&mut self, m: Md, b: &mut Bits) -> R<()> {
        match &m.x {
            MX::Val(v) => b.record(2, &[self.ty(v.ty)?, self.value(*v)?]),
            MX::Node(l) => {
                let ops: R<Vec<u64>> = l.iter().map(|&o| self.md_or_null(o)).collect();
                b.record(if m.distinct { 5 } else { 3 }, &ops?);
            }
            MX::Di(l) => {
                let (code, r) = self.di(m, l)?;
                b.record(code, &r);
            }
            MX::Str(_) => {}
        }
        Ok(())
    }
    /// The record of a debug information node, from the table the reader uses.
    fn di(&mut self, m: Md, l: &Di) -> R<(u32, Vec<u64>)> {
        let what = || d::node_name(l.kind);
        let Some((code, table)) = (7..50).filter_map(|c| d::layout_of(c).map(|t| (c, t))).find(|t| t.1.0 == l.kind).map(|t| (t.0, t.1.1)) else {
            return Err(what().into());
        };
        // Which form of the record this is, next to the distinct bit.
        let form = match code {
            18 | 19 | 28 => 2,
            13 | 27 => 4,
            21 => 6,
            29 => 6,
            _ => 0,
        };
        let size = match code {
            7 => 8,
            16 if l.fields.iter().any(|f| f.0 == "source") => 6,
            16 => 5,
            20 => 22,
            _ => table.iter().map(|f| f.1 + 1).max().unwrap_or(1),
        };
        let mut r = vec![0; size];
        r[0] = m.distinct as u64 | form;
        match code {
            14 => {
                let find = |k: &str| l.fields.iter().find(|f| f.0 == k).map(|f| &f.1);
                let Some(F::Raw(n)) = find("value") else { return Err(what().into()) };
                let n: i128 = n.parse().map_err(|_| what())?;
                let unsigned = find("isUnsigned").is_some();
                let name = match find("name") {
                    Some(F::Str(s)) if !s.is_empty() => self.md_or_null(m.ctx.md_str(s))?,
                    _ => 0,
                };
                let wide = i64::try_from(n).is_err() && !(unsigned && u64::try_from(n).is_ok());
                let mut r = vec![m.distinct as u64 | (unsigned as u64) << 1 | 4, if wide { 128 } else { 64 }, name, number(n as i64)];
                if wide {
                    r.push(number((n >> 64) as i64));
                }
                return Ok((code, r));
            }
            29 => {
                for f in &l.fields {
                    let F::Raw(s) = &f.1 else { return Err(what().into()) };
                    r.push(self.dwarf_op(s).ok_or_else(|| format!("the operation {s}"))?);
                }
                return Ok((code, r));
            }
            46 => {
                let ops: R<Vec<u64>> = l.fields.iter().filter_map(|f| if let F::Md(m) = f.1 { Some(m) } else { None }).map(|m| self.md_id(m)).collect();
                return Ok((code, ops?));
            }
            // The default of these is not 0.
            20 => r[16] = 1,
            34 => r[1] = 3,
            _ => {}
        }
        if let Some(t) = table.iter().find(|t| t.2 == b't') {
            r[t.1] = l.tag as u64;
        }
        for (k, f) in &l.fields {
            if *k == "_flags" {
                continue;
            }
            let Some(&(name, at, how)) = table.iter().find(|t| t.0 == *k) else {
                return Err(format!("{k} of {}", what()));
            };
            let no = || format!("{k} of {}", what());
            r[at] = match (how, f) {
                (b't', _) => continue,
                (b'0', F::Md(m)) => self.md_id(*m)?,
                (b'M' | b'm' | b'c', F::Md(m)) => self.md_or_null(*m)?,
                (b'c', F::Raw(n)) => self.md_or_null(bound_node(m.ctx, n).ok_or_else(no)?)?,
                (b's' | b'S', F::Str(s)) => if s.is_empty() { 0 } else { self.md_or_null(m.ctx.md_str(s))? },
                (b'n' | b'N' | b'z', F::UInt(n)) => *n,
                (b'a', F::UInt(n)) => n + 1,
                (b'b' | b'B' | b'i', F::Raw(s)) => (s == "true") as u64,
                (b'x', F::Raw(s)) => {
                    r[0] |= ((s == "true") as u64) << 1;
                    continue;
                }
                (b'f', F::Raw(s)) => match l.fields.iter().find(|f| f.0 == "_flags") {
                    Some((_, F::UInt(n))) => *n,
                    _ => flags(s).ok_or_else(no)?,
                },
                (_, F::Raw(s)) => self.enumeration(name, s).ok_or_else(no)?,
                (_, F::UInt(n)) => *n,
                _ => return Err(no()),
            };
        }
        Ok((code, r))
    }
    /// The number a name of an enumeration stands for.
    fn enumeration(&mut self, field: &'static str, s: &str) -> Option<u64> {
        if let Ok(n) = s.parse() {
            return Some(n);
        }
        if let Some(&n) = self.names.get(&(field, s.to_string())) {
            return Some(n);
        }
        let n = (0..1 << 14).find(|&n| d::enumeration(field, n).is_some_and(|x| x == s))?;
        self.names.insert((field, s.to_string()), n);
        Some(n)
    }
    fn dwarf_op(&mut self, s: &str) -> Option<u64> {
        if let Ok(n) = s.parse::<u64>() {
            return Some(n);
        }
        if self.ops.is_empty() {
            for n in (0..0x100).chain(0x1000..0x1010) {
                self.ops.insert(d::expression(&[n])[0].clone(), n);
            }
        }
        self.ops.get(s).copied().or_else(|| self.enumeration("encoding", s))
    }

    // ---- functions ----

    fn function(&mut self, f: V) -> R<Bits> {
        let nglobal = self.values.len() as u64;
        let nmds = self.mds.len() as u64;
        let mut mine: Vec<V> = f.glob().args.clone();
        for &a in &mine {
            self.values.insert(a, self.values.len() as u64);
        }
        let insts: Vec<V> = f.blocks().flat_map(|b| b.insts()).collect();
        let blocks: Map<V, u64> = f.blocks().zip(0..).collect();
        // Constants, among them the masks of shuffles; then the values metadata points to.
        let mut found = Found::default();
        let mut masks = Map::default();
        for &i in &insts {
            i.operands().for_each(|o| self.constant(o, &mut found));
            match &i.x {
                X::Cases(l) => l.iter().for_each(|&c| self.constant(c, &mut found)),
                X::Mask(l) => {
                    let m = mask(i.ty, l);
                    self.constant(m, &mut found);
                    masks.insert(i, m);
                }
                _ => {}
            }
        }
        let mut out = Bits::default();
        out.record(1, &[blocks.len() as u64]);
        if !found.consts.is_empty() {
            let b = self.constants(&found.consts)?;
            out.block(11, b, WIDTH);
        }
        let first = self.values.len() as u64;
        for &i in insts.iter().filter(|i| !i.ty.is_void()) {
            self.values.insert(i, self.values.len() as u64);
        }
        let mut locals = Vec::new();
        for &i in &insts {
            for o in i.operands() {
                if let X::Md(m) = o.x {
                    self.local(m, &mut locals);
                }
            }
            for r in i.records() {
                self.local(r.val, &mut locals);
                if let Some(a) = &r.assign {
                    self.local(a.1, &mut locals);
                }
            }
        }
        if !locals.is_empty() {
            let mut b = Bits::default();
            for &m in &locals {
                self.node(m, &mut b)?;
            }
            out.block(15, b, WIDTH);
        }

        let mut e = Ins { w: self, at: first, r: Vec::new(), blocks: &blocks };
        let mut loc = Md::NULL;
        for &i in &insts {
            for (tag, from, to) in if matches!(i.x, X::Call(_)) { &i.call().bundles[..] } else { &[] } {
                let known = e.w.tags.iter().position(|t| t[..] == tag[..]);
                let n = known.unwrap_or_else(|| {
                    e.w.tags.push(tag.to_vec());
                    e.w.tags.len() - 1
                });
                e.r = vec![n as u64];
                (*from..*to).try_for_each(|k| e.typed(i.operand(k)))?;
                out.record(55, &e.r);
            }
            e.r.clear();
            let code = e.instruction(i, masks.get(&i).copied())?;
            out.record(code, &e.r);
            e.at += !i.ty.is_void() as u64;
            if let Some(m) = i.mds.iter().flat_map(|l| l.iter()).find(|m| m.0 == 0).map(|m| m.1) {
                if m == loc {
                    out.record(33, &[]);
                } else {
                    let n = |k: &str| m.field_num(k);
                    let (scope, ia) = (e.w.md_or_null(m.field_md("scope"))?, e.w.md_or_null(m.field_md("inlinedAt"))?);
                    let implicit = m.field("isImplicitCode").is_some() as u64;
                    out.record(35, &[n("line"), n("column"), scope, ia, implicit, n("atomGroup"), n("atomRank")]);
                    loc = m;
                }
            }
            for r in i.records() {
                let mut l = vec![e.w.md_id(r.loc)?, e.w.md_id(r.var)?];
                if r.kind == 0 {
                    out.record(65, &l);
                    continue;
                }
                l.extend([e.w.md_id(r.expr)?, e.w.md_id(r.val)?]);
                if let Some(a) = &r.assign {
                    l.extend([e.w.md_id(a.0)?, e.w.md_id(a.2)?, e.w.md_id(a.1)?]);
                }
                out.record([65, 62, 61, 63, 66][r.kind as usize % 5], &l);
            }
        }

        let mut names = Bits::default();
        names.define_names();
        let mut any = false;
        for &v in f.glob().args.iter().chain(&insts).filter(|v| !v.name.is_empty()) {
            names.name(1, self.value(v)?, v.name.bytes());
            any = true;
        }
        for b in f.blocks().filter(|b| !b.name.is_empty()) {
            names.name(2, blocks[&b], b.name.bytes());
            any = true;
        }
        if any {
            out.block(14, names, WIDTH);
        }
        let mut attached = Bits::default();
        for (n, &v) in std::iter::once(&f).chain(&insts).enumerate() {
            let mut r = if n == 0 { vec![] } else { vec![n as u64 - 1] };
            for &(k, m) in v.mds.iter().flat_map(|l| l.iter()).filter(|m| n == 0 || m.0 != 0) {
                r.extend([k as u64, self.md_id(m)?]);
            }
            if r.len() > 1 {
                attached.record(11, &r);
            }
        }
        if !attached.w.is_empty() || attached.n > 0 {
            out.block(16, attached, WIDTH);
        }

        // The next function gives these numbers to its own values.
        mine.extend(insts);
        mine.extend(found.consts);
        for v in &mine {
            self.values.remove(v);
        }
        for m in &locals {
            self.mds.remove(m);
        }
        debug_assert!(self.values.len() as u64 == nglobal && self.mds.len() as u64 == nmds);
        Ok(out)
    }
    /// Metadata that points to values of the function.
    fn local(&mut self, m: Md, out: &mut Vec<Md>) {
        if m.is_null() || self.mds.contains_key(&m) {
            return;
        }
        if let MX::Di(l) = &m.x {
            l.fields.iter().for_each(|f| if let F::Md(m) = f.1 { self.local(m, out) });
        }
        self.mds.insert(m, self.mds.len() as u64);
        out.push(m);
    }
}

/// `b` after `a`, both unfinished. `b` only has records: a block inside would no longer start where it must.
fn join(mut a: Bits, b: Bits) -> Bits {
    b.w.iter().for_each(|&w| a.fixed(w as u64, 32));
    a.fixed(b.cur, b.n);
    a
}

fn attr_number(name: &str) -> Option<u64> {
    static T: std::sync::OnceLock<Map<&str, u64>> = std::sync::OnceLock::new();
    let t = T.get_or_init(|| include_str!("tables/bcattrs.txt").lines().zip(0..).filter(|l| !l.0.is_empty()).collect());
    t.get(name).copied()
}
fn range(r: &mut Vec<u64>, bits: u32, lo: &[u64], hi: &[u64]) {
    if bits <= 64 {
        return r.extend([lo, hi].map(|w| number(zeus_ir::sext(w[0], bits))));
    }
    r.push(lo.len() as u64 | (hi.len() as u64) << 32);
    r.extend(lo.iter().chain(hi).map(|&w| number(w as i64)));
}
/// Whether a field is a bound of an array: a number there is a constant for LLVM.
fn bound(kind: u8, field: &str) -> bool {
    kind == mk::SUBRANGE && matches!(field, "count" | "lowerBound" | "upperBound" | "stride")
}
fn bound_node(c: C, n: &str) -> Option<Md> {
    let n: i64 = n.parse().ok()?;
    Some(c.md_val(consts::int(c.int(64), n as u64)))
}
fn flags(s: &str) -> Option<u64> {
    s.split(" | ").try_fold(0, |f, s| {
        let bit = (0..30).map(|b| 1 << b).chain([3, 3 << 16]).find(|&b| d::flag_names(b) == s);
        bit.map(|b| f | b as u64)
    })
}
fn mask(t: T, l: &[i32]) -> V {
    let c = t.ctx;
    let i32t = c.int(32);
    if t.kind == tk::SVEC {
        let m = c.scalable(i32t, l.len() as u32);
        return if l.iter().all(|&i| i == 0) { consts::null(m) } else { consts::poison(m) };
    }
    let l: Vec<V> = l.iter().map(|&i| if i < 0 { consts::poison(i32t) } else { consts::int(i32t, i as u64) }).collect();
    consts::aggregate(c.vec(i32t, l.len() as u32), &l)
}

/// One instruction being written.
struct Ins<'a> {
    w: &'a mut Writer,
    /// Number the next value will have: operands count back from it.
    at: u64,
    r: Vec<u64>,
    blocks: &'a Map<V, u64>,
}

impl Ins<'_> {
    /// An operand whose type the reader knows.
    fn value(&mut self, v: V) -> R<()> {
        let n = if let X::Md(m) = v.x { self.w.md_id(m)? } else { self.w.value(v)? };
        self.r.push(self.at.wrapping_sub(n) as u32 as u64);
        Ok(())
    }
    /// An operand with its type, given when the value comes later.
    fn typed(&mut self, v: V) -> R<()> {
        if let X::Md(_) = v.x {
            return Err("metadata as a variadic argument".into());
        }
        self.value(v)?;
        if self.w.value(v)? >= self.at {
            let t = self.w.ty(v.ty)?;
            self.r.push(t);
        }
        Ok(())
    }
    fn ty(&mut self, t: T) -> R<()> {
        let t = self.w.ty(t)?;
        self.r.push(t);
        Ok(())
    }
    fn block(&mut self, b: V) -> R<()> {
        self.r.push(*self.blocks.get(&b).ok_or("a block of another function")?);
        Ok(())
    }
    fn some(&mut self, flags: u64) {
        if flags != 0 {
            self.r.push(flags);
        }
    }
    fn memory(&mut self, i: V) {
        self.r.extend([i.align as u64, i.has(fl::VOLATILE) as u64]);
        if i.order != 0 {
            self.r.extend([order(i.order), i.scope as u64]);
        }
    }
    fn instruction(&mut self, i: V, mask: Option<V>) -> R<u32> {
        let o = |k: u32| i.operand(k);
        Ok(match i.op {
            _ if let Some(code) = bin_code(i.op) => {
                self.typed(o(0))?;
                self.value(o(1))?;
                self.r.push(code);
                self.some(bin_flags(i.op, i.flags));
                2
            }
            _ if crate::bitcode::CASTS.contains(&i.op) => {
                self.typed(o(0))?;
                self.ty(i.ty)?;
                self.r.push(position(&crate::bitcode::CASTS, i.op));
                self.some(bin_flags(i.op, i.flags));
                3
            }
            op::FNEG => {
                self.typed(o(0))?;
                self.r.push(0);
                self.some(fast(i.flags));
                56
            }
            op::GEP => {
                let X::Ty(e) = i.x else { return Err("a getelementptr without a type".into()) };
                self.r.push(gep_flags(i.flags));
                self.ty(e)?;
                i.operands().try_for_each(|o| self.typed(o))?;
                43
            }
            op::EXTRACTVALUE | op::INSERTVALUE => {
                i.operands().try_for_each(|o| self.typed(o))?;
                if let X::Idx(l) = &i.x {
                    self.r.extend(l.iter().map(|&n| n as u64));
                }
                if i.op == op::EXTRACTVALUE { 26 } else { 27 }
            }
            op::SELECT => {
                self.typed(o(1))?;
                self.value(o(2))?;
                self.typed(o(0))?;
                self.some(fast(i.flags));
                29
            }
            op::EXTRACTELT => {
                self.typed(o(0))?;
                self.typed(o(1))?;
                6
            }
            op::INSERTELT => {
                self.typed(o(0))?;
                self.value(o(1))?;
                self.typed(o(2))?;
                7
            }
            op::SHUFFLE => {
                self.typed(o(0))?;
                self.value(o(1))?;
                self.typed(mask.ok_or("a shuffle without a mask")?)?;
                8
            }
            op::ICMP | op::FCMP => {
                self.typed(o(0))?;
                self.value(o(1))?;
                self.r.push(i.pred as u64);
                self.some(if i.op == op::FCMP { fast(i.flags) } else { i.has(fl::SAMESIGN) as u64 });
                28
            }
            op::RET => {
                i.operands().try_for_each(|o| self.typed(o))?;
                10
            }
            op::BR => {
                self.block(o(0))?;
                11
            }
            op::CONDBR => {
                self.block(o(1))?;
                self.block(o(2))?;
                self.value(o(0))?;
                11
            }
            op::SWITCH => {
                let X::Cases(cases) = &i.x else { return Err("a switch without cases".into()) };
                self.ty(o(0).ty)?;
                self.value(o(0))?;
                self.block(o(1))?;
                for (k, &c) in cases.iter().enumerate() {
                    self.r.push(self.w.value(c)?);
                    self.block(o(k as u32 + 2))?;
                }
                12
            }
            op::INDIRECTBR => {
                self.ty(o(0).ty)?;
                self.value(o(0))?;
                i.operands().skip(1).try_for_each(|b| self.block(b))?;
                31
            }
            op::UNREACHABLE => 15,
            op::RESUME => {
                self.typed(o(0))?;
                39
            }
            op::PHI => {
                let X::Phi(from) = &i.x else { return Err("a phi without blocks".into()) };
                self.ty(i.ty)?;
                for (v, &b) in i.operands().zip(from) {
                    self.r.push(number(self.at as i64 - self.w.value(v)? as i64));
                    self.block(b)?;
                }
                self.some(fast(i.flags));
                16
            }
            op::LANDINGPAD => {
                self.ty(i.ty)?;
                self.r.extend([i.has(fl::CLEANUP) as u64, i.nops as u64]);
                for c in i.operands() {
                    self.r.push((c.ty.kind == tk::ARRAY) as u64);
                    self.typed(c)?;
                }
                47
            }
            op::ALLOCA => {
                let X::Ty(t) = i.x else { return Err("an alloca without a type".into()) };
                self.ty(t)?;
                self.ty(o(0).ty)?;
                self.r.push(self.w.value(o(0))?);
                let a = i.align as u64;
                self.r.push(a & 31 | (a >> 5) << 8 | 1 << 6 | (i.has(fl::INALLOCA) as u64) << 5 | (i.has(fl::SWIFTERROR) as u64) << 7);
                if i.ty.n != self.w.m.layout().alloca_space as u64 {
                    self.r.push(i.ty.n);
                }
                19
            }
            op::LOAD => {
                self.typed(o(0))?;
                self.ty(i.ty)?;
                self.memory(i);
                if i.order != 0 { 41 } else { 20 }
            }
            op::STORE => {
                self.typed(o(1))?;
                self.typed(o(0))?;
                self.memory(i);
                if i.order != 0 { 45 } else { 44 }
            }
            op::FENCE => {
                self.r.extend([order(i.order), i.scope as u64]);
                36
            }
            op::CMPXCHG => {
                self.typed(o(0))?;
                self.typed(o(1))?;
                self.value(o(2))?;
                let (a, b) = (order(i.order), order(i.order2));
                self.r.extend([i.has(fl::VOLATILE) as u64, a, i.scope as u64, b, i.has(fl::WEAK) as u64, i.align as u64]);
                46
            }
            op::ATOMICRMW => {
                self.typed(o(0))?;
                self.typed(o(1))?;
                let what = i.pred as u64 | (i.has(fl::ELEMENTWISE) as u64) << 5;
                self.r.extend([what, i.has(fl::VOLATILE) as u64, order(i.order), i.scope as u64, i.align as u64]);
                59
            }
            op::VAARG => {
                self.ty(o(0).ty)?;
                self.value(o(0))?;
                self.ty(i.ty)?;
                23
            }
            op::FREEZE => {
                self.typed(o(0))?;
                58
            }
            op::CLEANUPRET | op::CATCHRET => {
                self.value(o(0))?;
                i.operands().skip(1).try_for_each(|b| self.block(b))?;
                if i.op == op::CLEANUPRET { 48 } else { 49 }
            }
            op::CATCHPAD | op::CLEANUPPAD => {
                let n = i.nops - 1;
                self.value(o(n))?;
                self.r.push(n as u64);
                (0..n).try_for_each(|k| self.typed(o(k)))?;
                if i.op == op::CATCHPAD { 50 } else { 51 }
            }
            op::CATCHSWITCH => {
                let skip = 1 + i.num;
                self.value(o(0))?;
                self.r.push((i.nops - skip) as u64);
                (skip..i.nops).try_for_each(|k| self.block(o(k)))?;
                if i.num != 0 {
                    self.block(o(1))?;
                }
                52
            }
            op::CALL | op::INVOKE | op::CALLBR => self.call(i)?,
            n => return Err(format!("the instruction {}", op::name(n))),
        })
    }
    fn call(&mut self, i: V) -> R<u32> {
        let c = i.call();
        let fty = c.fty.ok_or("a call without a function type")?;
        let attrs = self.w.attr_list(&c.attrs)?;
        let cc = c.cc as u64;
        self.r.push(attrs);
        let n = i.nops;
        let code = match i.op {
            op::CALL => {
                let tail = i.flags >> fl::TAIL_SHIFT & 3;
                let f = fast(i.flags);
                let kind = [0, 1, 1 | 1 << 14, 1 << 16][tail as usize];
                self.r.push(cc << 1 | kind | 1 << 15 | ((f != 0) as u64) << 17);
                self.some(f);
                34
            }
            op::INVOKE => {
                self.r.push(cc | 1 << 13);
                self.block(i.operand(n - 3))?;
                self.block(i.operand(n - 2))?;
                13
            }
            _ => {
                self.r.push(cc << 1 | 1 << 15);
                let first = n - 2 - c.indirect;
                self.block(i.operand(first))?;
                self.r.push(c.indirect as u64);
                (first + 1..n - 1).try_for_each(|k| self.block(i.operand(k)))?;
                57
            }
        };
        self.ty(fty)?;
        self.typed(i.callee())?;
        let fixed = fty.params().len() as u32;
        for k in 0..i.nargs() {
            let a = i.operand(k);
            if a.kind == vk::BLOCK {
                self.block(a)?;
            } else if k < fixed {
                self.value(a)?;
            } else {
                self.typed(a)?;
            }
        }
        Ok(code)
    }
}
