//! Merges modules into one (link-time optimization), then hides what nobody outside needs.
use crate::par;
use zeus_ir::util::{BitSet, Map, Set};
use zeus_ir::*;

/// How modules number things, against how the merged one does.
#[derive(Default)]
struct Remap {
    /// By index of [`Types`]; empty when nothing moves.
    types: Vec<Ty>,
    sigs: Vec<SigId>,
    syms: Vec<Sym>,
    /// Added to every tag, or a table when types were merged by name.
    tags: Vec<u32>,
    /// Symbols whose definition here lost (or that had none): the blocks named by a BlockAddr are gone.
    lost: BitSet,
    /// Library functions declared here and defined in another module: what was written on their calls came from
    /// `libc::annotate`, and says nothing of the new body.
    relearn: BitSet,
    /// Like `sigs`, without any claim about the arguments. Only made when `relearn` is not empty.
    bare: Vec<SigId>,
}

impl Remap {
    #[inline]
    fn ty(&self, t: Ty) -> Ty {
        match t.kind() {
            Kind::Agg(i) if !self.types.is_empty() => self.types[i as usize],
            _ => t,
        }
    }
}

/// Merges the modules, in order. For weak and linkonce definitions, the first one wins. Objects made elsewhere define the
/// symbols `native` says yes to, for good: our replaceable definitions of them are only there to be inlined (ODR ones), or go away.
pub fn link(mods: Vec<Module>, threads: usize, native: &dyn Fn(&[u8]) -> bool) -> Result<Module, String> {
    let mut m = merge(mods, threads)?;
    let mut gone = false;
    for i in 0..m.ctx.syms.len() {
        let s = &m.ctx.syms[i];
        if s.is_decl() || !(s.linkage.is_weak() || s.linkage == Linkage::Common) || !native(m.ctx.bytes(s.name)) {
            continue;
        }
        let odr = matches!(s.linkage, Linkage::LinkOnceOdr | Linkage::WeakOdr);
        let s = &mut m.ctx.syms[i];
        s.comdat = 0;
        s.dso_local = false;
        if odr && matches!(s.kind, SymKind::Func { .. } | SymKind::Data { .. }) {
            s.linkage = Linkage::AvailableExternally;
        } else {
            crate::dead::undefine(s);
            gone = true;
        }
    }
    if gone {
        crate::dead::sweep(&mut m);
    }
    Ok(m)
}

fn merge(mut mods: Vec<Module>, threads: usize) -> Result<Module, String> {
    if mods.len() <= 1 {
        return Ok(mods.pop().unwrap_or_default());
    }
    let mut out = Module::default();
    let nmods = mods.len();

    // Strings and data are glued together: offsets only shift.
    let (mut str_at, mut data_at, mut reloc_at) = (Vec::new(), Vec::new(), Vec::new());
    out.ctx.strtab = std::mem::take(&mut mods[0].ctx.strtab);
    out.ctx.data = std::mem::take(&mut mods[0].ctx.data);
    out.ctx.strtab.reserve(mods.iter().map(|m| m.ctx.strtab.len()).sum());
    out.ctx.data.reserve(mods.iter().map(|m| m.ctx.data.len()).sum());
    for m in &mods {
        let first = str_at.is_empty();
        str_at.push(if first { 0 } else { out.ctx.strtab.len() as u32 });
        data_at.push(if first { 0 } else { out.ctx.data.len() });
        reloc_at.push(out.ctx.relocs.len() as u32);
        out.ctx.strtab.extend_from_slice(&m.ctx.strtab);
        out.ctx.data.extend_from_slice(&m.ctx.data);
        // Symbols are filled in once they are known.
        out.ctx.relocs.extend_from_slice(&m.ctx.relocs);
    }
    let shift = |k: usize, s: Str| if s.len == 0 { s } else { Str { off: s.off + str_at[k], ..s } };
    for (k, m) in mods.iter_mut().enumerate() {
        for s in &mut m.ctx.syms {
            (s.name, s.section, s.prefix) = (shift(k, s.name), shift(k, s.section), shift(k, s.prefix));
        }
        for c in &mut m.ctx.comdats {
            c.0 = shift(k, c.0);
        }
    }
    out.ctx.triple = shift(0, mods[0].ctx.triple);
    out.ctx.source_name = shift(0, mods[0].ctx.source_name);

    let mut maps: Vec<Remap> = Vec::with_capacity(nmods);
    let mut tbaa = TbaaMerge::default();
    for (k, m) in mods.iter().enumerate() {
        let mut r = Remap::default();
        for (_, def) in m.ctx.types.all() {
            let def = match def {
                TypeDef::Array { elem, len } => TypeDef::Array { elem: r.ty(*elem), len: *len },
                TypeDef::Struct { fields, packed } => {
                    TypeDef::Struct { fields: fields.iter().map(|&t| r.ty(t)).collect(), packed: *packed }
                }
                TypeDef::Func { ret, params, vararg } => TypeDef::Func {
                    ret: r.ty(*ret),
                    params: params.iter().map(|&t| r.ty(t)).collect(),
                    vararg: *vararg,
                },
                TypeDef::Opaque => TypeDef::Opaque,
            };
            let t = out.ctx.types.intern(def);
            r.types.push(t);
        }
        for s in &m.ctx.sigs {
            let mut s = s.clone();
            s.ret = r.ty(s.ret);
            s.params.iter_mut().for_each(|t| *t = r.ty(*t));
            r.sigs.push(out.ctx.sig(s));
        }
        r.tags = tbaa.add(&m.ctx, &mut out.ctx, |s| shift(k, s));
        out.ctx.pic = out.ctx.pic.max(m.ctx.pic);
        out.ctx.pie = out.ctx.pie.max(m.ctx.pie);
        if !m.ctx.module_asm.is_empty() {
            if out.ctx.module_asm.last().is_some_and(|&c| c != b'\n') {
                out.ctx.module_asm.push(b'\n');
            }
            out.ctx.module_asm.extend_from_slice(&m.ctx.module_asm);
        }
        maps.push(r);
    }

    resolve(&mods, &mut out, &mut maps)?;
    for (r, m) in maps.iter_mut().zip(&mods) {
        r.relearn.reset(m.ctx.syms.len());
        for (i, s) in m.ctx.syms.iter().enumerate() {
            let new = out.ctx.sym(r.syms[i]);
            if s.is_decl() && s.is_func() && !new.is_decl() && crate::libc::is_known(out.ctx.bytes(new.name)) {
                r.relearn.add(i);
            }
        }
        if r.relearn.iter().next().is_some() {
            r.bare = (r.sigs.iter())
                .map(|&s| {
                    let bare = crate::calls::bare(out.ctx.get_sig(s));
                    out.ctx.sig(bare)
                })
                .collect();
        }
    }

    // Bodies that won, renumbered in parallel.
    let mut jobs: Vec<(usize, Func)> = Vec::new();
    for (k, m) in mods.iter_mut().enumerate() {
        for (i, f) in std::mem::take(&mut m.funcs).into_iter().enumerate() {
            let s = maps[k].syms[f.sym.0 as usize];
            if maps[k].lost.has(f.sym.0 as usize) {
                continue;
            }
            debug_assert!(matches!(m.ctx.sym(f.sym).kind, SymKind::Func { body: Some(b), .. } if b as usize == i));
            if let SymKind::Func { body, .. } = &mut out.ctx.syms[s.0 as usize].kind {
                *body = Some(jobs.len() as u32);
            }
            jobs.push((k, f));
        }
    }
    let table = &maps;
    par::map(&mut jobs, threads, |j| j.1.insts.len(), |_, (k, f), _: &mut ()| remap_func(f, &table[*k]));
    out.funcs = jobs.into_iter().map(|j| j.1).collect();

    for (k, m) in mods.iter().enumerate() {
        let (a, n) = (reloc_at[k] as usize, m.ctx.relocs.len());
        for r in &mut out.ctx.relocs[a..a + n] {
            if r.kind == DataRelocKind::Block64 && maps[k].lost.has(r.sym.0 as usize) {
                // Only the body that lost could jump there.
                (r.kind, r.addend) = (DataRelocKind::Abs64, 0);
            }
            r.sym = maps[k].syms[r.sym.0 as usize];
        }
        for (from, to) in [(&m.ctx.ctors, &mut out.ctx.ctors), (&m.ctx.dtors, &mut out.ctx.dtors)] {
            for &(prio, f, data) in from {
                // The associated data of a comdat member that lost: its constructor goes with it.
                if data.is_some_and(|d| maps[k].lost.has(d.0 as usize)) {
                    continue;
                }
                let map = |s: Sym| maps[k].syms[s.0 as usize];
                to.push((prio, map(f), data.map(map)));
            }
        }
        out.ctx.holes.extend(m.ctx.holes.iter().filter(|h| !maps[k].lost.has(h.0.0 as usize)).map(|h| (maps[k].syms[h.0.0 as usize], h.1, h.2)));
        for (i, s) in m.ctx.syms.iter().enumerate() {
            if let (SymKind::Data { init: Init::Bytes { off, relocs }, .. }, false) = (s.kind, maps[k].lost.has(i)) {
                let new = &mut out.ctx.syms[maps[k].syms[i].0 as usize].kind;
                if let SymKind::Data { init, .. } = new {
                    let relocs = (relocs.0 + reloc_at[k], relocs.1 + reloc_at[k]);
                    *init = Init::Bytes { off: off + data_at[k], relocs };
                }
            }
        }
    }
    out.ctx.sort_holes();
    if maps.iter().any(|r| !r.bare.is_empty()) {
        crate::calls::refresh(&mut out, threads);
    }
    Ok(out)
}

/// Gives every symbol of every module its place in the merged table.
fn resolve(mods: &[Module], out: &mut Module, maps: &mut [Remap]) -> Result<(), String> {
    let strtab = std::mem::take(&mut out.ctx.strtab);
    let bytes = |s: Str| &strtab[s.off as usize..(s.off + s.len) as usize];
    // Comdat groups: one module's wins, whole.
    let mut groups: Map<&[u8], (u32, usize, u64)> = Map::default();
    for (k, m) in mods.iter().enumerate() {
        for (c, &(name, kind)) in m.ctx.comdats.iter().enumerate() {
            let size = || {
                m.ctx.syms.iter().filter(|s| s.comdat == c as u32 + 1 && bytes(s.name) == bytes(name)).find_map(|s| match s.kind {
                    SymKind::Data { size, .. } => Some(size),
                    _ => None,
                })
            };
            let size = if kind == ComdatKind::Largest { size().unwrap_or(0) } else { 0 };
            match groups.get_mut(bytes(name)) {
                None => {
                    out.ctx.comdats.push((name, kind));
                    groups.insert(bytes(name), (out.ctx.comdats.len() as u32, k, size));
                }
                Some(g) if size > g.2 => (g.1, g.2) = (k, size),
                Some(_) => {}
            }
        }
    }

    let total = mods.iter().map(|m| m.ctx.syms.len()).sum();
    let mut names: Map<&[u8], Sym> = Map::with_capacity_and_hasher(total, Default::default());
    // Who gave the current definition of each merged symbol: (module, symbol), and whether from a group that lost.
    let mut from: Vec<(u32, u32, bool)> = Vec::with_capacity(total);
    let mut lost: Vec<(u32, u32)> = Vec::new();
    out.ctx.syms.reserve(total);
    for (k, m) in mods.iter().enumerate() {
        let r = &mut maps[k];
        r.lost.reset(m.ctx.syms.len());
        r.syms = vec![Sym(u32::MAX); m.ctx.syms.len()];
        for (i, s) in m.ctx.syms.iter().enumerate() {
            if s.linkage.is_local() {
                continue;
            }
            let mut s = s.clone();
            let mut group_lost = false;
            if s.comdat != 0 {
                let g = groups[bytes(m.ctx.comdats[s.comdat as usize - 1].0)];
                group_lost = g.1 != k;
                s.comdat = g.0;
            }
            if let SymKind::Func { sig, .. } = &mut s.kind {
                *sig = r.sigs[sig.0 as usize];
            }
            let new = match names.get(bytes(s.name)) {
                None => {
                    let id = out.ctx.add_sym(s.clone());
                    names.insert(bytes(s.name), id);
                    from.push((k as u32, i as u32, group_lost));
                    r.syms[i] = id;
                    continue;
                }
                Some(&id) => id,
            };
            r.syms[i] = new;
            let old = &mut out.ctx.syms[new.0 as usize];
            let owner = &mut from[new.0 as usize];
            let take = wins(old, owner.2, &s, group_lost).map_err(|e| format!("{e}: {}", String::from_utf8_lossy(bytes(s.name))))?;
            let (used, unnamed) = (old.used | s.used, old.unnamed_addr & s.unnamed_addr);
            let hidden = match (old.visibility, s.visibility) {
                (Visibility::Hidden, _) | (_, Visibility::Hidden) => Visibility::Hidden,
                (Visibility::Protected, _) | (_, Visibility::Protected) => Visibility::Protected,
                _ => Visibility::Default,
            };
            let common = (old.linkage == Linkage::Common && s.linkage == Linkage::Common).then(|| old.align.max(s.align));
            let loser = if take {
                *old = s;
                std::mem::replace(owner, (k as u32, i as u32, group_lost))
            } else {
                if old.is_decl() && s.is_decl() && old.linkage == Linkage::ExternWeak {
                    old.linkage = s.linkage;
                }
                (k as u32, i as u32, true)
            };
            lost.push((loser.0, loser.1));
            let new = &mut out.ctx.syms[new.0 as usize];
            (new.used, new.unnamed_addr, new.visibility) = (used, unnamed, hidden);
            if let Some(a) = common {
                new.align = a;
            }
        }
    }
    for (k, i) in lost {
        maps[k as usize].lost.add(i as usize);
    }

    // Local symbols last: they step aside when their name is taken.
    let mut extra: Vec<u8> = Vec::new();
    let mut taken: Set<Vec<u8>> = Set::default();
    let mut suffix: Map<&[u8], u32> = Map::default();
    for (k, m) in mods.iter().enumerate() {
        for (i, s) in m.ctx.syms.iter().enumerate() {
            if !s.linkage.is_local() {
                continue;
            }
            let mut s = s.clone();
            if s.comdat != 0 {
                let g = groups[bytes(m.ctx.comdats[s.comdat as usize - 1].0)];
                s.comdat = if g.1 == k { g.0 } else { 0 };
            }
            if let SymKind::Func { sig, .. } = &mut s.kind {
                *sig = maps[k].sigs[sig.0 as usize];
            }
            let id = Sym(out.ctx.syms.len() as u32);
            let name = bytes(s.name);
            if names.contains_key(name) || taken.contains(name) {
                let n = suffix.entry(name).or_insert(0);
                let new = loop {
                    *n += 1;
                    let mut new = name.to_vec();
                    new.push(b'.');
                    new.extend_from_slice(n.to_string().as_bytes());
                    if !names.contains_key(&new[..]) && !taken.contains(&new[..]) {
                        break new;
                    }
                };
                s.name = Str { off: (strtab.len() + extra.len()) as u32, len: new.len() as u32 };
                extra.extend_from_slice(&new);
                taken.insert(new);
            } else {
                names.insert(name, id);
            }
            out.ctx.syms.push(s);
            maps[k].syms[i] = id;
        }
    }
    drop((names, suffix, groups));
    // Aliases and resolvers name symbols too.
    let mut done = vec![false; out.ctx.syms.len()];
    for (k, m) in mods.iter().enumerate() {
        for (i, s) in m.ctx.syms.iter().enumerate() {
            let to = maps[k].syms[i].0 as usize;
            if maps[k].lost.has(i) || std::mem::replace(&mut done[to], true) {
                continue;
            }
            match (&mut out.ctx.syms[to].kind, s.kind) {
                (SymKind::Alias { target, .. }, SymKind::Alias { target: t, .. }) => *target = maps[k].syms[t.0 as usize],
                (SymKind::IFunc { resolver }, SymKind::IFunc { resolver: t }) => *resolver = maps[k].syms[t.0 as usize],
                _ => {}
            }
        }
    }
    out.ctx.strtab = strtab;
    out.ctx.strtab.extend_from_slice(&extra);
    Ok(())
}

/// Should the new symbol replace the one we have?
fn wins(old: &Symbol, old_lost: bool, new: &Symbol, new_lost: bool) -> Result<bool, &'static str> {
    // From the weakest to the strongest claim.
    let rank = |s: &Symbol, lost: bool| match s.linkage {
        _ if s.is_decl() => 0,
        Linkage::AvailableExternally => 1,
        _ if lost => 2,
        Linkage::LinkOnce | Linkage::LinkOnceOdr => 3,
        Linkage::Weak | Linkage::WeakOdr => 4,
        Linkage::Common => 5,
        _ => 6,
    };
    let (o, n) = (rank(old, old_lost), rank(new, new_lost));
    if o == 6 && n == 6 {
        return Err("symbol defined twice");
    }
    if o == 5 && n == 5 {
        // The largest common variable wins.
        let size = |s: &Symbol| if let SymKind::Data { size, .. } = s.kind { size } else { 0 };
        return Ok(size(new) > size(old));
    }
    Ok(n > o)
}

fn remap_func(f: &mut Func, r: &Remap) {
    let sym = |s: u32| r.syms[s as usize].0;
    let mut stripped = Vec::new();
    if !r.bare.is_empty() {
        for n in 0..f.insts.len() {
            let i = f.insts[n];
            if matches!(i.op, Op::Call | Op::Invoke) && f.callee_sym(Val(n as u32)).is_some_and(|s| r.relearn.has(s.0 as usize)) {
                f.insts[n].sub &= !(crate::calls::FACTS.0 as u16);
                stripped.push((n, r.bare[i.c as usize]));
            }
        }
    }
    f.sym = Sym(sym(f.sym.0));
    f.sig = r.sigs[f.sig.0 as usize];
    f.personality = f.personality.map(|p| Sym(sym(p.0)));
    for a in &mut f.asms {
        a.sig = r.sigs[a.sig.0 as usize];
        a.elem_types.iter_mut().for_each(|t| *t = r.ty(*t));
    }
    for a in &mut f.alias {
        if a.tbaa != 0 {
            a.tbaa = r.tags[a.tbaa as usize - 1];
        }
    }
    for i in &mut f.insts {
        i.ty = r.ty(i.ty);
        match i.op {
            Op::SymAddr => i.a = sym(i.a),
            Op::BlockAddr => {
                let lost = r.lost.has(i.a as usize);
                i.a = sym(i.a);
                if lost {
                    *i = Inst::new(Op::SymAddr, Ty::PTR, i.a, 0, 0);
                }
            }
            Op::Call | Op::Invoke => i.c = r.sigs[i.c as usize].0,
            Op::Alloca => i.c = r.ty(Ty(i.c)).0,
            _ => {}
        }
    }
    for (n, sig) in stripped {
        f.insts[n].c = sig.0;
    }
    f.rebuild_consts();
}

/// Type-based alias tables. Types with the same name and members are the same; without names (see [`Ctx::tbaa_names`]) each
/// module keeps its own, under its own root: accesses from two modules then always may overlap.
#[derive(Default)]
struct TbaaMerge {
    types: Map<(Vec<u8>, TbaaType), u32>,
    tags: Map<TbaaTag, u32>,
}

impl TbaaMerge {
    fn add(&mut self, from: &Ctx, to: &mut Ctx, shift: impl Fn(Str) -> Str) -> Vec<u32> {
        let named = from.tbaa_names.len() == from.tbaa_types.len();
        let n = from.tbaa_types.len();
        let mut map = vec![u32::MAX; n];
        if named {
            // Members may come after what contains them: go down first.
            let mut stack = Vec::new();
            for i in 0..n {
                stack.push(i);
                while let Some(&t) = stack.last() {
                    if map[t] != u32::MAX {
                        stack.pop();
                        continue;
                    }
                    let members = &from.tbaa_types[t].members;
                    let before = stack.len();
                    // A type under construction cannot appear in itself.
                    stack.extend(members.iter().map(|m| m.1 as usize).filter(|&m| map[m] == u32::MAX && m != t));
                    if stack.len() > before && stack.len() <= 4 * n + 4 {
                        continue;
                    }
                    stack.truncate(before - 1);
                    let ty = TbaaType { members: members.iter().map(|m| (m.0, map[m.1 as usize])).collect() };
                    let name = from.tbaa_names[t];
                    let key = (to.bytes(shift(name)).to_vec(), ty.clone());
                    let next = to.tbaa_types.len() as u32;
                    map[t] = *self.types.entry(key).or_insert(next);
                    if map[t] == next {
                        to.tbaa_types.push(ty);
                        to.tbaa_names.resize(next as usize, Str::default());
                        to.tbaa_names.push(shift(name));
                    }
                }
            }
        } else {
            let base = to.tbaa_types.len() as u32;
            to.tbaa_types.extend(
                from.tbaa_types.iter().map(|t| TbaaType { members: t.members.iter().map(|m| (m.0, m.1 + base)).collect() }),
            );
            (0..n).for_each(|i| map[i] = base + i as u32);
        }
        from.tbaa_tags
            .iter()
            .map(|t| {
                let t = TbaaTag { base: map[t.base as usize], access: map[t.access as usize], ..*t };
                *self.tags.entry(t).or_insert_with(|| {
                    to.tbaa_tags.push(t);
                    to.tbaa_tags.len() as u32
                })
            })
            .collect()
    }
}

/// Makes every definition local to the module, but those `keep` says yes to, those marked used, and those the code generator
/// may call by itself (memcpy, libm...).
pub fn internalize(m: &mut Module, keep: impl Fn(&[u8]) -> bool) {
    let mut visible_group = BitSet::new(m.ctx.comdats.len() + 1);
    let hide: Vec<bool> = m
        .ctx
        .syms
        .iter()
        .map(|s| {
            let name = m.ctx.bytes(s.name);
            let hide = !s.linkage.is_local()
                && !s.is_decl()
                && !matches!(s.linkage, Linkage::AvailableExternally | Linkage::Appending)
                && !s.used
                && !crate::libc::is_runtime(name)
                && !keep(name);
            if !hide && !s.is_decl() && !s.linkage.is_local() {
                visible_group.add(s.comdat as usize);
            }
            hide
        })
        .collect();
    for (s, hide) in m.ctx.syms.iter_mut().zip(hide) {
        if s.comdat != 0 && !visible_group.has(s.comdat as usize) {
            s.comdat = 0;
        }
        if hide {
            s.linkage = Linkage::Internal;
            s.visibility = Visibility::Default;
            s.dso_local = true;
            // A local variable needs no dynamic thread-local model.
            if s.tls != Tls::No {
                s.tls = if s.tls == Tls::LocalExec { Tls::LocalExec } else { Tls::LocalDynamic };
            }
        }
    }
}
