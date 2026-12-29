//! Metadata: strings, nodes, values seen as metadata, and debug information nodes (kept and printed, not compiled yet).
use crate::graph::*;
use zeus_ir::util::Map;

pub struct Meta {
    pub ctx: C,
    pub x: MX,
    pub distinct: bool,
    /// Made to be replaced later (LLVMTemporaryMDNode).
    pub temp: bool,
    /// Nodes that hold this temporary one.
    users: Vec<Md>,
}

pub enum MX {
    Str(Name),
    Node(Vec<Md>),
    /// A constant or a function's value.
    Val(V),
    Di(Box<Di>),
}

/// A debug information node: its fields in the order LLVM prints them, those with the default value left out.
#[derive(Clone, PartialEq, Eq, Hash)]
pub struct Di {
    /// LLVMMetadataKind.
    pub kind: u8,
    pub tag: u16,
    pub fields: Vec<(&'static str, F)>,
}

#[derive(Clone, PartialEq, Eq, Hash)]
pub enum F {
    Md(Md),
    Str(Vec<u8>),
    Int(i64),
    UInt(u64),
    /// Written as is.
    Raw(String),
}

/// LLVMDbgRecordRef: what a debugger learns between two instructions.
pub struct Record {
    /// LLVMDbgRecordKind: label, declare, value, assign; then 4, a declare of a value.
    pub kind: std::ffi::c_int,
    /// The variable, or the label.
    pub var: Md,
    pub val: Md,
    pub expr: Md,
    pub loc: Md,
    /// Identifier, address and its expression, of an assign.
    pub assign: Option<Box<(Md, Md, Md)>>,
    /// The instruction it comes before, or the block it ends.
    pub owner: V,
}
impl Default for Record {
    fn default() -> Record {
        Record { kind: 0, var: Md::NULL, val: Md::NULL, expr: Md::NULL, loc: Md::NULL, assign: None, owner: V::NULL }
    }
}

impl V {
    pub fn records(&self) -> &[Box<Record>] {
        if !self.has(fl::RECORDS) {
            return &[];
        }
        let c = self.ctx();
        let p: *const [Box<Record>] = c.records.get(self).map_or(&[], |r| &r[..]);
        // SAFETY: lives in the context until the value goes.
        unsafe { &*p }
    }
    /// Puts a record before an instruction, or at the end of a block.
    pub fn add_record(mut self, mut r: Record) -> *mut Record {
        r.owner = self;
        self.flags |= fl::RECORDS;
        let mut c = self.ctx();
        let l = c.records.entry(self).or_default();
        l.push(Box::new(r));
        &mut **l.last_mut().unwrap()
    }
    /// Records that were elsewhere: programs may hold them, they keep their address.
    pub fn adopt_records(mut self, mut l: Vec<Box<Record>>) {
        l.iter_mut().for_each(|r| r.owner = self);
        self.flags |= fl::RECORDS;
        self.ctx().records.entry(self).or_default().extend(l);
    }
    pub fn take_records(mut self) -> Vec<Box<Record>> {
        if !self.has(fl::RECORDS) {
            return Vec::new();
        }
        self.flags &= !fl::RECORDS;
        self.ctx().records.remove(&self).unwrap_or_default()
    }
}

/// LLVMMetadataKind.
pub mod mk {
    pub const STR: u8 = 0;
    pub const CONST: u8 = 1;
    pub const LOCAL: u8 = 2;
    pub const TUPLE: u8 = 4;
    pub const LOCATION: u8 = 5;
    pub const EXPRESSION: u8 = 6;
    pub const GLOBAL_EXPR: u8 = 7;
    pub const SUBRANGE: u8 = 9;
    pub const ENUMERATOR: u8 = 10;
    pub const BASIC: u8 = 11;
    pub const DERIVED: u8 = 12;
    pub const COMPOSITE: u8 = 13;
    pub const SUBROUTINE: u8 = 14;
    pub const FILE: u8 = 15;
    pub const UNIT: u8 = 16;
    pub const SUBPROGRAM: u8 = 17;
    pub const BLOCK: u8 = 18;
    pub const BLOCK_FILE: u8 = 19;
    pub const NAMESPACE: u8 = 20;
    pub const MODULE: u8 = 21;
    pub const GLOBAL_VAR: u8 = 24;
    pub const LOCAL_VAR: u8 = 25;
    pub const LABEL: u8 = 26;
    pub const OBJC_PROPERTY: u8 = 27;
    pub const IMPORTED: u8 = 28;
    pub const MACRO: u8 = 29;
    pub const MACRO_FILE: u8 = 30;
    pub const ARG_LIST: u8 = 34;
    pub const SUBRANGE_TYPE: u8 = 36;
}

pub struct MetaTable {
    all: Vec<Box<Meta>>,
    strs: Map<Box<[u8]>, Md>,
    nodes: Map<Box<[Md]>, Md>,
    dis: Map<Di, Md>,
    pub kinds: Vec<Vec<u8>>,
}

impl MetaTable {
    pub fn new() -> MetaTable {
        let kinds = include_str!("tables/mdkinds.txt").lines().map(|l| l.as_bytes().to_vec()).collect();
        MetaTable { all: Vec::new(), strs: Map::default(), nodes: Map::default(), dis: Map::default(), kinds }
    }
}

impl C {
    fn new_md(mut self, x: MX) -> Md {
        let mut b = Box::new(Meta { ctx: self, x, distinct: false, temp: false, users: Vec::new() });
        let m = Md(&mut *b);
        self.metas.all.push(b);
        m
    }
    pub fn md_str(mut self, s: &[u8]) -> Md {
        if let Some(&m) = self.metas.strs.get(s) {
            return m;
        }
        let m = self.new_md(MX::Str(Name::new(s)));
        self.metas.strs.insert(s.into(), m);
        m
    }
    fn watch_temps(self, m: Md, ops: impl Iterator<Item = Md>) {
        for mut o in ops.filter(|o| !o.is_null() && o.temp) {
            o.users.push(m);
        }
    }
    pub fn md_node(mut self, ops: &[Md]) -> Md {
        if let Some(&m) = self.metas.nodes.get(ops) {
            return m;
        }
        let m = self.new_md(MX::Node(ops.to_vec()));
        self.metas.nodes.insert(ops.into(), m);
        self.watch_temps(m, ops.iter().copied());
        m
    }
    pub fn md_distinct(self, ops: &[Md]) -> Md {
        let mut m = self.new_md(MX::Node(ops.to_vec()));
        m.distinct = true;
        self.watch_temps(m, ops.iter().copied());
        m
    }
    pub fn md_temp(self, ops: &[Md]) -> Md {
        let mut m = self.md_distinct(ops);
        m.temp = true;
        m
    }
    pub fn md_val(mut self, mut v: V) -> Md {
        // Metadata seen as a value goes back to itself.
        if let X::Md(m) = v.x {
            return m;
        }
        if let Some(&m) = self.value_as_md.get(&v) {
            return m;
        }
        let m = self.new_md(MX::Val(v));
        v.flags |= fl::IN_METADATA;
        self.value_as_md.insert(v, m);
        m
    }
    pub fn md_di(mut self, d: Di, distinct: bool) -> Md {
        if !distinct && let Some(&m) = self.metas.dis.get(&d) {
            return m;
        }
        let refs: Vec<Md> = d.fields.iter().filter_map(|f| if let F::Md(m) = f.1 { Some(m) } else { None }).collect();
        let mut m = self.new_md(MX::Di(Box::new(d.clone())));
        m.distinct = distinct;
        if !distinct {
            self.metas.dis.insert(d, m);
        }
        self.watch_temps(m, refs.into_iter());
        m
    }
    /// LLVMMetadataAsValue.
    pub fn md_as_value(mut self, m: Md) -> V {
        if let Some(&v) = self.md_as_value.get(&m) {
            return v;
        }
        let ty = self.types.metadata;
        let mut v = self.new_value(vk::METADATA, ty);
        v.x = X::Md(m);
        self.md_as_value.insert(m, v);
        v
    }
    pub fn md_kind(mut self, name: &[u8]) -> u32 {
        if let Some(i) = self.metas.kinds.iter().position(|k| k == name) {
            return i as u32;
        }
        self.metas.kinds.push(name.to_vec());
        self.metas.kinds.len() as u32 - 1
    }
}

impl Md {
    pub fn ops(&self) -> &[Md] {
        match &self.x {
            MX::Node(o) => o,
            _ => &[],
        }
    }
    /// Written where it is used rather than by its number.
    pub fn is_inline(self) -> bool {
        matches!(self.kind(), mk::EXPRESSION | mk::ARG_LIST)
    }
    pub fn is_node(self) -> bool {
        matches!(self.x, MX::Node(_) | MX::Di(_))
    }
    pub fn str(&self) -> Option<&[u8]> {
        match &self.x {
            MX::Str(s) => Some(s.bytes()),
            _ => None,
        }
    }
    pub fn val(self) -> Option<V> {
        match self.x {
            MX::Val(v) => Some(v),
            _ => None,
        }
    }
    /// An integer constant's value.
    pub fn int(self) -> Option<u64> {
        self.val().filter(|v| v.kind == vk::INT).map(|v| v.bits())
    }
    pub fn di(&self) -> Option<&Di> {
        match &self.x {
            MX::Di(d) => Some(d),
            _ => None,
        }
    }
    pub fn field(&self, name: &str) -> Option<&F> {
        self.di()?.fields.iter().find(|f| f.0 == name).map(|f| &f.1)
    }
    pub fn field_md(&self, name: &str) -> Md {
        match self.field(name) {
            Some(F::Md(m)) => *m,
            _ => Md::NULL,
        }
    }
    pub fn field_num(&self, name: &str) -> u64 {
        match self.field(name) {
            Some(F::Int(n)) => *n as u64,
            Some(F::UInt(n)) => *n,
            _ => 0,
        }
    }
    pub fn set_field(mut self, name: &'static str, v: F) {
        if let MX::Di(d) = &mut self.x {
            match d.fields.iter_mut().find(|f| f.0 == name) {
                Some(f) => f.1 = v,
                None => {
                    d.fields.push((name, v));
                    crate::api::debuginfo::sort_fields(d);
                }
            }
        }
    }
    pub fn kind(self) -> u8 {
        match &self.x {
            MX::Str(_) => mk::STR,
            MX::Node(_) => mk::TUPLE,
            MX::Val(v) if v.is_const() => mk::CONST,
            MX::Val(_) => mk::LOCAL,
            MX::Di(d) => d.kind,
        }
    }
    pub fn set_op(mut self, i: usize, m: Md) {
        if let MX::Node(o) = &mut self.x {
            o[i] = m;
        }
    }
    /// Everything that held this temporary node now holds `new`.
    pub fn replace_temp(self, new: Md) {
        self.replace_in_nodes(new);
        let c = self.ctx;
        for v in c.modules.iter().flat_map(|m| m.funcs.iter()) {
            replace_attached(v, self, new);
            v.blocks().flat_map(|b| b.insts()).for_each(|i| replace_attached(i, self, new));
        }
        for mut n in c.modules.iter().flat_map(|m| m.named_md.iter().copied()) {
            n.ops.iter_mut().filter(|m| **m == self).for_each(|m| *m = new);
        }
    }
    /// The same when only other nodes can hold it.
    pub fn replace_in_nodes(mut self, new: Md) {
        let mut c = self.ctx;
        for mut u in std::mem::take(&mut self.users) {
            let distinct = u.distinct;
            let me = u;
            match &mut u.x {
                MX::Node(o) => o.iter_mut().filter(|m| **m == self).for_each(|m| *m = new),
                MX::Di(d) => {
                    let mut e = (**d).clone();
                    e.fields.iter_mut().filter(|f| f.1 == F::Md(self)).for_each(|f| f.1 = F::Md(new));
                    if !distinct {
                        c.metas.dis.remove(d);
                        c.metas.dis.entry(e.clone()).or_insert(me);
                    }
                    **d = e;
                }
                _ => {}
            }
            c.watch_temps(u, [new].into_iter());
        }
    }
}

fn replace_attached(mut v: V, old: Md, new: Md) {
    if let Some(mds) = &mut v.mds {
        mds.iter_mut().filter(|m| m.1 == old).for_each(|m| m.1 = new);
    }
}

/// Metadata that pointed to `old` points to `new`.
pub fn value_replaced(mut old: V, mut new: V) {
    old.flags &= !fl::IN_METADATA;
    let mut c = old.ctx();
    if let Some(mut m) = c.value_as_md.remove(&old) {
        m.x = MX::Val(new);
        new.flags |= fl::IN_METADATA;
        c.value_as_md.entry(new).or_insert(m);
    }
}
