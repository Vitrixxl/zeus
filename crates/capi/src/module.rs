//! Modules: making, copying, linking and freeing them.
use crate::attrs::*;
use crate::graph::*;
use crate::meta::*;
use zeus_ir::util::Map;

pub fn create(mut c: C, id: &[u8]) -> M {
    let m = M(Box::into_raw(Box::new(Module {
        ctx: c,
        id: Name::new(id),
        source: Name::new(id),
        triple: Name::default(),
        layout: Name::default(),
        dl: None,
        asm: Vec::new(),
        globals: List::EMPTY,
        funcs: List::EMPTY,
        aliases: List::EMPTY,
        ifuncs: List::EMPTY,
        symtab: SymTab::default(),
        named_md: Vec::new(),
        comdats: Vec::new(),
        level: 0,
        waiting: Default::default(),
        scratch: Name::default(),
    })));
    c.modules.push(m);
    m
}

pub fn dispose(m: M) {
    let mut c = m.ctx;
    // Uses first: values may refer to each other in any order.
    for f in m.funcs.iter() {
        for b in f.blocks() {
            b.insts().for_each(|i| i.drop_ops());
        }
        f.drop_ops();
    }
    [m.globals, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()).for_each(|g| g.drop_ops());
    for f in m.funcs.iter() {
        free_body(f);
    }
    for g in [m.funcs, m.globals, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()) {
        crate::consts::drop_users(g);
        free_global(g);
    }
    c.modules.retain(|&x| x != m);
    // SAFETY: made by `create` or `insert_comdat`, and no longer in the context.
    unsafe {
        m.comdats.iter().for_each(|c| drop(Box::from_raw(c.0)));
        m.named_md.iter().for_each(|n| drop(Box::from_raw(n.0)));
        drop(Box::from_raw(m.0));
    }
}

/// Frees the blocks of a function; no name is looked up any more.
fn free_body(mut f: V) {
    let g = f.glob_mut();
    g.symtab = SymTab::default();
    let first = g.first;
    (g.first, g.last) = (V::NULL, V::NULL);
    for b in Iter(first) {
        for mut i in b.insts() {
            i.parent = V::NULL;
            i.free();
        }
        crate::consts::drop_users(b);
        b.free();
    }
}
fn free_global(mut g: V) {
    for mut a in std::mem::take(&mut g.glob_mut().args) {
        a.parent = V::NULL;
        a.free();
    }
    g.free();
}

/// Turns a definition into a declaration.
pub fn delete_body(f: V) {
    for b in f.blocks() {
        b.insts().for_each(|i| i.drop_ops());
    }
    while let Some(b) = f.glob().last.some() {
        b.erase_block();
    }
}

fn new_global(kind: u8, m: M, ty: T, space: u32, linkage: u8, name: &[u8]) -> V {
    let mut c = m.ctx;
    let p = c.ptr(space);
    let mut v = c.new_value(kind, p);
    v.x = X::Glob(Box::new(Glob {
        module: m,
        ty,
        linkage,
        visibility: 0,
        dll: 0,
        unnamed: 0,
        tls: 0,
        constant: false,
        ext_init: false,
        dso_local: matches!(linkage, 8 | 9),
        section: Name::default(),
        partition: Name::default(),
        comdat: Cd::NULL,
        args: Vec::new(),
        first: V::NULL,
        last: V::NULL,
        attrs: AttrList::default(),
        cc: 0,
        gc: Name::default(),
        symtab: SymTab::default(),
        intrinsic: 0,
        waiting: false,
    }));
    v.set_name(name);
    v
}

pub fn list_of(mut m: M, kind: u8) -> &'static mut List {
    let l: *mut List = match kind {
        vk::FUNC => &mut m.funcs,
        vk::GLOBAL => &mut m.globals,
        vk::ALIAS => &mut m.aliases,
        _ => &mut m.ifuncs,
    };
    // SAFETY: used within one statement while the module is alive.
    unsafe { &mut *l }
}

pub fn add_function(m: M, name: &[u8], ty: T) -> V {
    let mut c = m.ctx;
    let mut f = new_global(vk::FUNC, m, ty, 0, 0, name);
    let args = ty
        .params()
        .iter()
        .enumerate()
        .map(|(i, &t)| {
            let mut a = c.new_value(vk::ARG, t);
            a.parent = f;
            a.num = i as u32;
            a
        })
        .collect();
    f.glob_mut().args = args;
    if let Some(i) = crate::intrin::find(f.name.bytes()) {
        f.glob_mut().intrinsic = i.id;
        f.glob_mut().attrs = i.attrs(c);
    }
    list_of(m, vk::FUNC).push(f);
    f
}

pub fn add_global(m: M, name: &[u8], ty: T, space: u32) -> V {
    let g = new_global(vk::GLOBAL, m, ty, space, 0, name);
    list_of(m, vk::GLOBAL).push(g);
    g
}

/// An alias or an ifunc of `target`.
pub fn add_alias(m: M, kind: u8, name: &[u8], ty: T, space: u32, target: V) -> V {
    let g = new_global(kind, m, ty, space, 0, name);
    g.init_ops(&[target]);
    list_of(m, kind).push(g);
    g
}

pub fn unlink_global(g: V) {
    let mut m = g.glob().module;
    list_of(m, g.kind).remove(g);
    m.symtab.remove(g);
}
pub fn erase_global(g: V) {
    if g.kind == vk::FUNC {
        delete_body(g);
    }
    unlink_global(g);
    crate::consts::drop_users(g);
    free_global(g);
}

/// A definition from the linker's point of view.
pub fn is_decl(g: V) -> bool {
    match g.kind {
        vk::FUNC => g.glob().first.is_null(),
        vk::GLOBAL => g.nops == 0,
        _ => false,
    }
}

pub fn comdat(mut m: M, name: &[u8]) -> Cd {
    if let Some(&c) = m.comdats.iter().find(|c| c.name.bytes() == name) {
        return c;
    }
    let c = Cd(Box::into_raw(Box::new(Comdat { name: Name::new(name), kind: 0 })));
    m.comdats.push(c);
    c
}

pub fn named_md(mut m: M, name: &[u8]) -> NamedMd {
    if let Some(&n) = m.named_md.iter().find(|n| n.name.bytes() == name) {
        return n;
    }
    let n = NamedMd(Box::into_raw(Box::new(NamedMeta { module: m, name: Name::new(name), ops: Vec::new() })));
    m.named_md.push(n);
    n
}
pub fn get_named_md(m: M, name: &[u8]) -> Option<NamedMd> {
    m.named_md.iter().copied().find(|n| n.name.bytes() == name)
}

// ---- copies ----

/// Values already copied.
#[derive(Default)]
pub struct Copies {
    pub map: Map<V, V>,
    /// Self-referencing nodes and attachments of a copied function keep pointing to the original's values otherwise.
    mds: Map<Md, Md>,
}

impl Copies {
    pub fn value(&mut self, v: V) -> V {
        if v.is_null() {
            return v;
        }
        if let Some(&n) = self.map.get(&v) {
            return n;
        }
        if v.kind == vk::METADATA {
            let X::Md(m) = v.x else { return v };
            let n = self.md(m);
            return v.ctx().md_as_value(n);
        }
        if !v.is_interned() || v.nops == 0 {
            return v;
        }
        let ops: Vec<V> = v.operands().collect();
        let new: Vec<V> = ops.iter().map(|&o| self.value(o)).collect();
        let r = if new == ops { v } else { crate::consts::rebuild(v, &new) };
        self.map.insert(v, r);
        r
    }
    pub fn md(&mut self, m: Md) -> Md {
        if m.is_null() {
            return m;
        }
        if let Some(&n) = self.mds.get(&m) {
            return n;
        }
        match &m.x {
            MX::Val(v) => {
                let n = self.value(*v);
                if n == *v { m } else { m.ctx.md_val(n) }
            }
            MX::Node(ops) if !m.distinct => {
                self.mds.insert(m, m);
                let new: Vec<Md> = ops.iter().map(|&o| self.md(o)).collect();
                let r = if new == *ops { m } else { m.ctx.md_node(&new) };
                self.mds.insert(m, r);
                r
            }
            _ => m,
        }
    }
    /// Copies what is not an operand.
    fn attach(&mut self, old: V, mut new: V) {
        if let Some(mds) = &old.mds {
            new.mds = Some(Box::new(mds.iter().map(|&(k, m)| (k, self.md(m))).collect()));
        }
    }
    pub fn inst(&mut self, i: V) -> V {
        let ops: Vec<V> = i.operands().map(|o| self.value(o)).collect();
        let n = clone_with(i, &ops);
        if let X::Phi(b) = &i.x {
            let b = b.iter().map(|&b| self.value(b)).collect();
            let mut n = n;
            n.x = X::Phi(b);
        }
        self.attach(i, n);
        for r in i.records() {
            let assign = r.assign.as_ref().map(|a| Box::new((self.md(a.0), self.md(a.1), self.md(a.2))));
            n.add_record(Record { kind: r.kind, var: r.var, val: self.md(r.val), expr: r.expr, loc: r.loc, assign, owner: n });
        }
        self.map.insert(i, n);
        n
    }
    /// Copies the blocks of `old` to the empty function `new`; their arguments are mapped here.
    pub fn body(&mut self, old: V, new: V) {
        let c = old.ctx();
        for (&a, &b) in old.glob().args.iter().zip(&new.glob().args) {
            b.set_name(a.name.bytes());
            self.map.insert(a, b);
        }
        for b in old.blocks() {
            let n = new_block(c, b.name.bytes());
            n.insert_block(new, V::NULL);
            self.map.insert(b, n);
        }
        let mut later = Vec::new();
        for b in old.blocks() {
            let to = self.map[&b];
            for i in b.insts() {
                let n = self.inst(i);
                n.insert_inst(to, V::NULL);
                n.set_name(i.name.bytes());
                later.push((i, n));
            }
        }
        // Operands defined after their use.
        for (i, n) in later {
            for k in 0..i.nops {
                let v = self.value(i.operand(k));
                if v != n.operand(k) {
                    n.set_op(k, v);
                }
            }
        }
    }
}

/// The same instruction on other operands, in no block and without a name.
pub fn clone_with(i: V, ops: &[V]) -> V {
    let mut n = inst(i.op, i.ty, ops);
    (n.pred, n.align, n.order, n.order2, n.scope) = (i.pred, i.align, i.order, i.order2, i.scope);
    n.flags = i.flags & !(fl::IN_METADATA | fl::PLACED | fl::RECORDS);
    n.mds = i.mds.as_ref().map(|m| Box::new(m.to_vec()));
    n.x = match &i.x {
        X::Ty(t) => X::Ty(*t),
        X::Idx(x) => X::Idx(x.clone()),
        X::Mask(x) => X::Mask(x.clone()),
        X::Phi(b) => X::Phi(b.clone()),
        X::Cases(b) => X::Cases(b.clone()),
        X::Call(c) => X::Call(Box::new(Call {
            fty: c.fty,
            attrs: c.attrs.clone(),
            cc: c.cc,
            bundles: c.bundles.clone(),
            indirect: c.indirect,
        })),
        _ => X::None,
    };
    n
}

fn copy_props(old: V, mut new: V, m: M) {
    let (align, flags) = (old.align, old.flags & !fl::IN_METADATA);
    new.align = align;
    new.flags |= flags;
    let o = old.glob();
    let cd = o.comdat.some().map_or(Cd::NULL, |c| {
        let mut n = comdat(m, c.name.bytes());
        n.kind = c.kind;
        n
    });
    let g = new.glob_mut();
    (g.linkage, g.visibility, g.dll, g.unnamed, g.tls) = (o.linkage, o.visibility, o.dll, o.unnamed, o.tls);
    (g.constant, g.ext_init, g.dso_local, g.cc, g.waiting) = (o.constant, o.ext_init, o.dso_local, o.cc, o.waiting);
    g.section = Name::new(o.section.bytes());
    g.partition = Name::new(o.partition.bytes());
    g.gc = Name::new(o.gc.bytes());
    g.attrs = o.attrs.clone();
    g.comdat = cd;
}

pub fn clone(m: M) -> M {
    let mut n = create(m.ctx, m.id.bytes());
    n.source = Name::new(m.source.bytes());
    n.triple = Name::new(m.triple.bytes());
    n.layout = Name::new(m.layout.bytes());
    n.asm = m.asm.clone();
    (n.level, n.waiting) = (m.level, m.waiting);
    let mut c = Copies::default();
    for g in [m.globals, m.funcs, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()) {
        let o = g.glob();
        let x = match g.kind {
            vk::GLOBAL => add_global(n, g.name.bytes(), o.ty, g.ty.n as u32),
            vk::FUNC => add_function(n, g.name.bytes(), o.ty),
            k => {
                let x = new_global(k, n, o.ty, g.ty.n as u32, 0, g.name.bytes());
                list_of(n, k).push(x);
                x
            }
        };
        copy_props(g, x, n);
        c.map.insert(g, x);
    }
    for g in [m.globals, m.funcs, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()) {
        let x = c.map[&g];
        let ops: Vec<V> = g.operands().map(|o| c.value(o)).collect();
        x.init_ops(&ops);
        c.attach(g, x);
        if g.kind == vk::FUNC {
            c.body(g, x);
        }
    }
    for md in &m.named_md {
        let mut to = named_md(n, md.name.bytes());
        to.ops = md.ops.iter().map(|&o| c.md(o)).collect();
    }
    n
}

// ---- linking ----

/// Moves everything of `src` into `dst` and frees it, as LLVMLinkModules2.
pub fn link(mut dst: M, src: M) -> Result<(), String> {
    if dst.triple.is_empty() {
        dst.triple = Name::new(src.triple.bytes());
    }
    if dst.layout.is_empty() {
        dst.layout = Name::new(src.layout.bytes());
        dst.dl = None;
    }
    src.asm.iter().for_each(|a| dst.append_asm(&a.0, &a.1));
    // Errors first, so that a refusal leaves both as they were.
    let all = || [src.globals, src.funcs, src.aliases, src.ifuncs].into_iter().flat_map(|l| l.iter());
    let strong = |g: V| !is_decl(g) && !matches!(g.glob().linkage, 1..=6 | 12 | 14);
    let local = |g: V| matches!(g.glob().linkage, 8 | 9);
    for g in all().filter(|&g| !local(g)) {
        let d = dst.symtab.get(g.name.bytes());
        if !d.is_null() && !local(d) && strong(g) && strong(d) && g.glob().linkage != 7 {
            let n = String::from_utf8_lossy(g.name.bytes()).into_owned();
            return Err(format!("Linking globals named '{n}': symbol multiply defined!"));
        }
    }
    let list: Vec<V> = all().collect();
    for mut g in list {
        let name = g.name.bytes().to_vec();
        let d = if local(g) || name.is_empty() { V::NULL } else { dst.symtab.get(&name) };
        if !d.is_null() && g.glob().linkage == 7 && d.glob().linkage == 7 {
            append(d, g);
            continue;
        }
        unlink_global(g);
        g.glob_mut().module = dst;
        g.glob_mut().comdat = match g.glob().comdat.some() {
            Some(c) => {
                let mut n = comdat(dst, c.name.bytes());
                n.kind = c.kind;
                n
            }
            None => Cd::NULL,
        };
        if let Some(d) = d.some() {
            if local(d) {
                // The local one gives its name away.
                let n = d.name.bytes().to_vec();
                d.set_name(b"");
                place(dst, g, &name);
                d.set_name(&n);
                continue;
            }
            // Which one stays: a definition over a declaration, then a strong one over a weak one, then the first.
            let keep_new = match (is_decl(d), is_decl(g)) {
                (true, false) => true,
                (false, true) | (true, true) => false,
                (false, false) => (d.glob().linkage == 1) || strong(g) && !strong(d) || d.glob().linkage == 14 && {
                    let l = dst.layout();
                    g.glob().linkage == 14 && l.size(g.glob().ty) > l.size(d.glob().ty)
                },
            };
            if keep_new {
                if is_decl(d) && d.glob().visibility > g.glob().visibility {
                    g.glob_mut().visibility = d.glob().visibility;
                }
                d.replace_all_uses(g);
                erase_global(d);
                place(dst, g, &name);
            } else {
                g.replace_all_uses(d);
                if g.kind == vk::FUNC {
                    delete_body(g);
                }
                crate::consts::drop_users(g);
                free_global(g);
            }
            continue;
        }
        place(dst, g, &name);
    }
    for md in &src.named_md {
        let mut to = named_md(dst, md.name.bytes());
        if md.name.bytes() == b"llvm.module.flags" {
            merge_flags(to, &md.ops)?;
        } else {
            to.ops.extend_from_slice(&md.ops);
        }
    }
    dst.level = dst.level.max(src.level);
    dst.waiting = dst.waiting.max(src.waiting);
    dispose(src);
    Ok(())
}

fn place(dst: M, mut g: V, name: &[u8]) {
    // Already out of its old table: only the new one must learn the name.
    g.name = Name::default();
    list_of(dst, g.kind).push(g);
    g.set_name(name);
}

/// llvm.global_ctors and the like: one array after the other.
fn append(d: V, s: V) {
    let m = d.glob().module;
    let elem = d.glob().ty.subs[0];
    let mut vals: Vec<V> = Vec::new();
    for g in [d, s] {
        if g.nops > 0 {
            let i = g.operand(0);
            vals.extend((0..g.glob().ty.n).filter_map(|k| crate::consts::element(i, k)));
        }
    }
    let init = crate::consts::array(elem, &vals);
    let name = d.name.bytes().to_vec();
    let mut n = new_global(vk::GLOBAL, m, init.ty, d.ty.n as u32, 7, b"");
    n.init_ops(&[init]);
    n.align = d.align;
    n.glob_mut().section = Name::new(d.glob().section.bytes());
    n.glob_mut().constant = d.glob().constant;
    list_of(m, vk::GLOBAL).insert_before(d, n);
    d.replace_all_uses(n);
    s.replace_all_uses(n);
    erase_global(d);
    erase_global(s);
    n.set_name(&name);
}

/// A module flag: behaviour, key, value.
pub fn flag(m: Md) -> Option<(u64, &'static [u8], Md)> {
    let o = m.ops();
    if o.len() != 3 {
        return None;
    }
    let key: *const [u8] = o[1].str()?;
    // SAFETY: strings live as long as the context.
    Some((o[0].int()?, unsafe { &*key }, o[2]))
}

fn merge_flags(mut to: NamedMd, from: &[Md]) -> Result<(), String> {
    for &f in from {
        let Some((how, key, val)) = flag(f) else { continue };
        let Some(i) = to.ops.iter().position(|&o| flag(o).is_some_and(|x| x.1 == key)) else {
            to.ops.push(f);
            continue;
        };
        let (old_how, _, old) = flag(to.ops[i]).unwrap();
        let (a, b) = (old.int(), val.int());
        let new = match (old_how, how) {
            // Override
            (4, _) => continue,
            (_, 4) => f,
            // Max
            (7, _) | (_, 7) => if b > a { f } else { continue },
            // Min
            (8, _) | (_, 8) => if b < a { f } else { continue },
            (5 | 6, _) => {
                let mut l = old.ops().to_vec();
                l.extend(val.ops().iter().filter(|x| how != 6 || !old.ops().contains(x)));
                let c = f.ctx;
                c.md_node(&[to.ops[i].ops()[0], to.ops[i].ops()[1], c.md_node(&l)])
            }
            (1, 1) if old != val => {
                let k = String::from_utf8_lossy(key).into_owned();
                return Err(format!("linking module flags '{k}': IDs have conflicting values"));
            }
            _ => continue,
        };
        to.ops[i] = new;
    }
    Ok(())
}
