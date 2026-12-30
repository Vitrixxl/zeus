//! Metadata attached to instructions: TBAA, alias scopes, branch weights. Each thread numbers the TBAA descriptors it meets for
//! itself; [`Merger`] gives them their final numbers in the order of the functions, whatever thread read them.
use crate::bits::{Cursor, Entry, R, Rec, Sub, bad, truncated};
use crate::body::Worker;
use crate::md::{Kind as MdKind, Md, NONE};
use zeus_ir::util::Map;
use zeus_ir::*;

struct Type {
    /// Id of its node when it is in the module's block: several threads may meet it.
    md: u32,
    /// Id of its name, and its place in the file.
    name: (u32, u32),
    members: Vec<(u64, u32)>,
}
struct Tag {
    md: u32,
    tag: TbaaTag,
}

/// Not looked at yet.
const NEW: u32 = 0;
/// Not a descriptor at all.
const INVALID: u32 = u32::MAX;
const BUSY: u32 = u32::MAX - 1;

#[derive(Default)]
struct Numbers {
    /// 1 + index in `types` and in `tags`.
    ty: Vec<u32>,
    tag: Vec<u32>,
    /// What goes in `c` of an instruction that has this tag and nothing else, and the function that is for.
    c: Vec<(u32, u32)>,
}
impl Numbers {
    fn resize(&mut self, n: usize) {
        self.ty.resize(n, NEW);
        self.tag.resize(n, NEW);
        self.c.resize(n, (0, 0));
    }
}

/// The descriptors one thread has met.
pub struct Tbaa {
    types: Vec<Type>,
    tags: Vec<Tag>,
    /// By node: those of the module's block, those of the function's.
    module: Numbers,
    local: Numbers,
    nmod: u32,
    func: u32,
    /// Masks of the lists of scopes of this function, by node and use.
    masks: Map<(u32, bool), u64>,
    /// Probabilities already computed: of the module's nodes, of the function's.
    weights: [Map<u32, u16>; 2],
    /// The function's own !prof was read.
    counted: bool,
}

impl Tbaa {
    pub fn new(nmod: u32) -> Tbaa {
        let mut module = Numbers::default();
        module.resize(nmod as usize);
        Tbaa {
            types: Vec::new(),
            tags: Vec::new(),
            module,
            local: Numbers::default(),
            nmod,
            func: 0,
            masks: Map::default(),
            weights: Default::default(),
            counted: false,
        }
    }
    pub fn next_func(&mut self) {
        self.func += 1;
        self.local.resize(0);
        self.masks.clear();
        self.weights[1].clear();
        self.counted = false;
    }
    #[inline]
    fn at(&mut self, id: u32) -> (&mut Numbers, usize) {
        if id < self.nmod { (&mut self.module, id as usize) } else { (&mut self.local, (id - self.nmod) as usize) }
    }
}

impl Worker<'_, '_, '_> {
    /// METADATA_ATTACHMENT: [instruction, (kind, node)...], or without the instruction for the function itself.
    pub fn attachments(&mut self, cur: &mut Cursor, sub: Sub, rec: &mut Rec) -> R<()> {
        self.tbaa.local.resize(self.md.len() as usize);
        let kinds = &self.sh.kinds;
        let mut block = cur.enter(sub, self.sh.info);
        let tbaa = kinds.iter().position(|&k| k == MdKind::Tbaa).unwrap_or(usize::MAX) as u64;
        loop {
            // Nearly all of them are [instruction, tbaa, node], without abbreviation: read from a single word.
            let (id, mut w) = cur.word(&block);
            if id == 3 && w.fixed(12) == 11 | 3 << 6 {
                let (inst, kind, node) = (w.vbr6(), w.vbr6(), w.vbr6());
                if w.fits()
                    && kind == tbaa
                    && let Some(&v) = self.insts.get(inst as usize)
                    && !v.is_none()
                {
                    if matches!(self.func().op(v), Op::Load | Op::Store) {
                        let c = self.tbaa_only(node as u32)?;
                        self.func().inst_mut(v).c = c;
                    }
                    cur.take(w);
                    if cur.pos > sub.end {
                        return truncated();
                    }
                    continue;
                }
            }
            match cur.next(&mut block, rec)? {
                Entry::End => return Ok(()),
                Entry::Block(s) => {
                    cur.pos = s.end;
                    continue;
                }
                Entry::Record(11) => {}
                Entry::Record(_) => continue,
            }
            let kind = |n: u64| kinds.get(n as usize).copied().unwrap_or(MdKind::Ignored);
            let mut fields = &rec[..];
            let mut inst = None;
            if fields.len() % 2 != 0 {
                inst = Some(fields[0] as u32);
                fields = &fields[1..];
            }
            // One instruction, or those an aggregate was split into.
            let v = inst.and_then(|i| self.insts.get(i as usize).copied()).unwrap_or(Val::NONE);
            let many = inst.filter(|_| v.is_none()).and_then(|i| self.many.binary_search_by_key(&i, |m| m.0).ok()).map(|n| (self.many[n].1, self.many[n].2));
            let (from, to) = many.unwrap_or(if v.is_none() { (0, 0) } else { (v.0, v.0 + 1) });
            // Only these keep what they alias with: scopes on a call would use up bits for nothing.
            let access = many.is_some() || (!v.is_none() && matches!(self.func().op(v), Op::Load | Op::Store));
            let mut alias = Alias::default();
            let mut flags = Fl::NONE;
            for p in fields.chunks_exact(2) {
                let node = p[1] as u32;
                match kind(p[0]) {
                    MdKind::Dbg if inst.is_none() => self.own_places = Some(node),
                    MdKind::Ignored | MdKind::Dbg => {}
                    MdKind::Tbaa | MdKind::Scope | MdKind::NoAlias if !access => {}
                    MdKind::Tbaa => alias.tbaa = self.tag(node)?,
                    MdKind::Scope => alias.scopes = self.scopes(node, false)?,
                    MdKind::NoAlias => alias.noalias = self.scopes(node, true)?,
                    MdKind::Invariant => flags |= Fl::INVARIANT,
                    MdKind::NonTemporal => flags |= Fl::NONTEMPORAL,
                    MdKind::Prof => match inst {
                        None if self.tbaa.counted => {}
                        None => {
                            self.tbaa.counted = true;
                            self.func().entry_count = self.entry_count(node)?;
                        }
                        Some(_) => {
                            if !v.is_none() && self.func().op(v) == Op::CondBr {
                                let p = self.probability(node)?;
                                self.func().inst_mut(v).sub = p;
                            }
                        }
                    },
                }
            }
            if alias == Alias::default() && flags == Fl::NONE {
                continue;
            }
            let mut c = NONE;
            for v in from..to {
                let op = self.func().op(Val(v));
                if !matches!(op, Op::Load | Op::Store) {
                    continue;
                }
                if c == NONE {
                    let mut t = std::mem::take(&mut self.aliases);
                    c = t.add(self.func(), alias);
                    self.aliases = t;
                }
                let i = self.func().inst_mut(Val(v));
                i.c = c;
                i.flags |= if op == Op::Load { flags } else { Fl(flags.0 & Fl::NONTEMPORAL.0) };
            }
        }
    }

    #[inline]
    fn tbaa_only(&mut self, node: u32) -> R<u32> {
        let func = self.tbaa.func;
        let (n, i) = self.tbaa.at(node);
        match n.c.get(i) {
            Some(&(f, c)) if f == func => return Ok(c),
            Some(_) => {}
            None => return bad("bitcode: invalid metadata id"),
        }
        let tbaa = self.tag(node)?;
        let mut t = std::mem::take(&mut self.aliases);
        let c = t.add(self.func(), Alias { tbaa, ..Alias::default() });
        self.aliases = t;
        let (n, i) = self.tbaa.at(node);
        n.c[i] = (func, c);
        Ok(c)
    }

    // ---- nodes ----

    /// Operands of a node, as 0 for null or 1 + id. Empty if it is something else.
    fn operands(&mut self, id: u32) -> R<Vec<u32>> {
        let mut rec = std::mem::take(&mut self.recs[0]);
        let block = if id < self.sh.md.len() { &self.sh.md } else { &self.md };
        let kind = block.node(self.sh.data, id, &mut rec)?;
        let out = if kind == Md::Node { rec.iter().map(|&x| x as u32).collect() } else { Vec::new() };
        self.recs[0] = rec;
        Ok(out)
    }
    fn is_string(&self, op: u32) -> bool {
        op != 0 && (self.sh.md.is_string(op - 1) || self.md.is_string(op - 1))
    }
    fn string(&self, op: u32) -> &[u8] {
        let id = op.wrapping_sub(1);
        let block = if id < self.sh.md.len() { &self.sh.md } else { &self.md };
        block.string(self.sh.data, id).unwrap_or(b"")
    }
    /// The integer an operand is.
    fn int(&mut self, op: u32) -> R<Option<u64>> {
        if op == 0 || self.is_string(op) {
            return Ok(None);
        }
        let id = op - 1;
        let mut rec = std::mem::take(&mut self.recs[1]);
        let block = if id < self.sh.md.len() { &self.sh.md } else { &self.md };
        let kind = block.node(self.sh.data, id, &mut rec)?;
        self.recs[1] = rec;
        Ok(match kind {
            Md::Value(v) => self.number(v),
            _ => None,
        })
    }

    /// Mask of a list of scopes. `noalias`: for !noalias or a declaration.
    pub fn scopes(&mut self, node: u32, noalias: bool) -> R<u64> {
        if let Some(&m) = self.tbaa.masks.get(&(node, noalias)) {
            return Ok(m);
        }
        let list = self.operands(node)?;
        let mut t = std::mem::take(&mut self.aliases);
        let m = if noalias { t.noalias_mask(self.func(), &list) } else { t.scope_mask(self.func(), &list) };
        self.aliases = t;
        self.tbaa.masks.insert((node, noalias), m);
        Ok(m)
    }

    /// !{!"rsp"}: see [`zeus_ir::lower::register`].
    /// See `lower::strict_text`.
    pub fn strict_text(&self, text: u32) -> u64 {
        zeus_ir::lower::strict_text(self.string(text + 1))
    }
    pub fn register(&mut self, node: u32) -> R<u64> {
        Ok(self.operands(node)?.first().map_or(0, |&name| zeus_ir::lower::register(self.string(name))))
    }

    /// !{!"function_entry_count", i64 n, ...}
    fn entry_count(&mut self, node: u32) -> R<Option<u64>> {
        match self.operands(node)?[..] {
            [name, n, ..] if self.string(name) == b"function_entry_count" => self.int(n),
            _ => Ok(None),
        }
    }
    /// !{!"branch_weights", (!"expected",) i32 a, i32 b}, as CondBr wants it.
    fn probability(&mut self, node: u32) -> R<u16> {
        let which = (node >= self.sh.md.len()) as usize;
        if let Some(&p) = self.tbaa.weights[which].get(&node) {
            return Ok(p);
        }
        let ops = self.operands(node)?;
        let mut p = 0;
        if let [name, ref list @ ..] = ops[..]
            && self.string(name) == b"branch_weights"
        {
            let list = if list.first().is_some_and(|&x| self.is_string(x)) { &list[1..] } else { list };
            if let &[a, b] = list
                && let (Some(a), Some(b)) = (self.int(a)?, self.int(b)?)
            {
                p = lower::probability(a, b);
            }
        }
        self.tbaa.weights[which].insert(node, p);
        Ok(p)
    }

    // ---- TBAA ----

    /// 1 + the number of a tag on this thread, 0 when it says nothing.
    fn tag(&mut self, node: u32) -> R<u32> {
        let (n, i) = self.tbaa.at(node);
        match n.tag.get(i) {
            Some(&NEW) => {}
            Some(&INVALID) => return Ok(0),
            Some(&t) => return Ok(t),
            None => return bad("bitcode: invalid metadata id"),
        }
        let ops = self.operands(node)?;
        let mut tag = None;
        match ops[..] {
            // Path tag: base, access, offset, and with the newer format the size; then "constant".
            [base, access, offset, ..] if !self.is_string(base) => {
                if let Some(offset) = self.int(offset)? {
                    let sized = self.is_sized(base)?;
                    let constant = match ops.get(3 + sized as usize) {
                        Some(&c) => self.int(c)?.is_some_and(|c| c & 1 != 0),
                        None => false,
                    };
                    if let (Some(base), Some(access)) = (self.tbaa_type(base, 0)?, self.tbaa_type(access, 0)?) {
                        tag = Some(TbaaTag { base, access, offset, constant });
                    }
                }
            }
            // Tag of old: the scalar type itself.
            [name, parent, ..] if self.is_string(name) && !self.is_string(parent) => {
                let constant = match ops.get(2) {
                    Some(&c) => self.int(c)? == Some(1),
                    None => false,
                };
                if let Some(t) = self.tbaa_type(node + 1, 0)? {
                    tag = Some(TbaaTag { base: t, access: t, offset: 0, constant });
                }
            }
            _ => {}
        }
        let n = match tag {
            None => INVALID,
            Some(tag) => {
                self.tbaa.tags.push(Tag { md: if node < self.tbaa.nmod { node } else { NONE }, tag });
                self.tbaa.tags.len() as u32
            }
        };
        let (t, i) = self.tbaa.at(node);
        t.tag[i] = n;
        Ok(if n == INVALID { 0 } else { n })
    }
    /// The newer format of types starts with the parent and a size.
    fn is_sized(&mut self, op: u32) -> R<bool> {
        if op == 0 || self.is_string(op) {
            return Ok(false);
        }
        match self.operands(op - 1)?[..] {
            [parent, size, _, ..] if parent != 0 && !self.is_string(parent) => Ok(self.int(size)?.is_some()),
            _ => Ok(false),
        }
    }
    /// The number of a type on this thread.
    fn tbaa_type(&mut self, op: u32, depth: u32) -> R<Option<u32>> {
        if op == 0 || self.is_string(op) {
            return Ok(None);
        }
        if depth > 1000 {
            return bad("TBAA types nested over 1000 deep are not supported");
        }
        let node = op - 1;
        let (n, i) = self.tbaa.at(node);
        match n.ty.get(i) {
            Some(&NEW) => n.ty[i] = BUSY,
            Some(&(INVALID | BUSY)) => return Ok(None),
            Some(&t) => return Ok(Some(t - 1)),
            None => return bad("bitcode: invalid metadata id"),
        }
        let ops = self.operands(node)?;
        let mut members: Vec<(u64, u32)> = Vec::new();
        let mut name = 0;
        let mut valid = true;
        let sized = match ops[..] {
            [parent, size, ..] if ops.len() >= 3 && parent != 0 && !self.is_string(parent) => self.int(size)?.is_some(),
            _ => false,
        };
        if sized {
            // Parent, size, name, then (type, offset, size) of each member.
            name = ops[2];
            for m in ops[3..].chunks_exact(3) {
                if let Some(off) = self.int(m[1])? {
                    match self.tbaa_type(m[0], depth + 1)? {
                        Some(t) => members.push((off, t)),
                        None => valid = false,
                    }
                }
            }
            if members.is_empty() {
                match self.tbaa_type(ops[0], depth + 1)? {
                    Some(t) => members.push((0, t)),
                    None => valid = false,
                }
            }
        } else if ops.first().is_some_and(|&n| self.is_string(n)) {
            // Name, then (type, offset) of each member. One without offset is at 0.
            name = ops[0];
            for m in ops[1..].chunks(2) {
                let off = match m.get(1) {
                    Some(&o) => self.int(o)?,
                    None => Some(0),
                };
                if m[0] == 0 || self.is_string(m[0]) {
                    continue;
                }
                let Some(off) = off else { continue };
                match self.tbaa_type(m[0], depth + 1)? {
                    Some(t) => members.push((off, t)),
                    None => valid = false,
                }
            }
        }
        // Else a root: "!{}" or "distinct !{self}".
        if !members.is_sorted_by_key(|m| m.0) {
            members.sort_by_key(|m| m.0);
        }
        let number = if valid {
            let name = if name == 0 { (0, 0) } else { self.place(name) };
            self.tbaa.types.push(Type { md: if node < self.tbaa.nmod { node } else { NONE }, name, members });
            self.tbaa.types.len() as u32
        } else {
            INVALID
        };
        let (n, i) = self.tbaa.at(node);
        n.ty[i] = number;
        Ok(valid.then(|| number - 1))
    }
    /// Where a string is in the file.
    fn place(&self, op: u32) -> (u32, u32) {
        let s = self.string(op);
        if s.is_empty() {
            return (0, 0);
        }
        ((s.as_ptr() as usize - self.sh.data.as_ptr() as usize) as u32, s.len() as u32)
    }
}

/// Final numbers of what one thread has met.
pub struct Final {
    tbaa: Tbaa,
    types: Vec<u32>,
    tags: Vec<u32>,
}

impl Final {
    pub fn new(tbaa: Tbaa) -> Final {
        Final { types: vec![NONE; tbaa.types.len()], tags: vec![NONE; tbaa.tags.len()], tbaa }
    }
}

/// Final numbers of the nodes of the module's block, that several threads may have met.
#[derive(Default)]
pub struct Merger {
    types: Map<u32, u32>,
    tags: Map<u32, u32>,
}

impl Merger {
    /// `n`: 1 + a number of that thread, as in [`Alias::tbaa`]. Returns the same for the whole module.
    pub fn tag(&mut self, ctx: &mut Ctx, data: &[u8], from: &mut Final, n: u32) -> u32 {
        let i = n as usize - 1;
        if from.tags[i] != NONE {
            return from.tags[i];
        }
        let Tag { md, tag } = from.tbaa.tags[i];
        let known = if md == NONE { None } else { self.tags.get(&md).copied() };
        let id = known.unwrap_or_else(|| {
            let base = self.ty(ctx, data, from, tag.base);
            let access = self.ty(ctx, data, from, tag.access);
            ctx.tbaa_tags.push(TbaaTag { base, access, ..tag });
            let id = ctx.tbaa_tags.len() as u32;
            if md != NONE {
                self.tags.insert(md, id);
            }
            id
        });
        from.tags[i] = id;
        id
    }
    fn ty(&mut self, ctx: &mut Ctx, data: &[u8], from: &mut Final, n: u32) -> u32 {
        let i = n as usize;
        if from.types[i] != NONE {
            return from.types[i];
        }
        let md = from.tbaa.types[i].md;
        if let Some(&id) = self.types.get(&md) {
            from.types[i] = id;
            return id;
        }
        let mut members = std::mem::take(&mut from.tbaa.types[i].members);
        for m in &mut members {
            m.1 = self.ty(ctx, data, from, m.1);
        }
        let (at, len) = from.tbaa.types[i].name;
        let name = ctx.str(&data[at as usize..(at + len) as usize]);
        ctx.tbaa_types.push(TbaaType { members: members.into() });
        ctx.tbaa_names.push(name);
        let id = ctx.tbaa_types.len() as u32 - 1;
        if md != NONE {
            self.types.insert(md, id);
        }
        from.types[i] = id;
        id
    }
}
