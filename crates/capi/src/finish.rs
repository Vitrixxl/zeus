//! LLVMRunPasses only takes note of what to optimize; this does it, for a program that looks at the result before making
//! code. The graph becomes text, the driver optimizes it, and what comes back replaces the insides of the old objects:
//! programs hold pointers to functions, arguments and variables.
use crate::attrs::{FN, STRING};
use crate::graph::*;
use crate::module;
use crate::verify;
use zeus_ir::util::Set;

#[derive(Copy, Clone, Default, PartialEq, Eq, PartialOrd, Ord)]
pub enum Waiting {
    #[default]
    No,
    /// Passes on functions: every definition must still be there afterwards.
    Functions,
    /// Passes on the module: they may remove what nobody uses.
    Module,
}

/// More functions than that waiting: optimizing them together is faster than one by one.
const TOGETHER: usize = 4;

/// Before the whole module is looked at.
pub fn module(mut m: M) {
    let some = m.funcs.iter().any(|f| f.glob().waiting);
    if m.waiting == Waiting::No && !some {
        return;
    }
    // A function may still be half made when passes ran on another one.
    if verify::module(m).is_err() {
        return m.funcs.iter().filter(|f| f.glob().waiting).for_each(one);
    }
    let open = m.waiting != Waiting::Module;
    // Variables without a name need one to be found again.
    let list = |m: M| [m.globals, m.funcs, m.aliases, m.ifuncs].into_iter().flat_map(|l| l.iter());
    let unnamed: Vec<V> = list(m).filter(|g| g.name.is_empty()).collect();
    for (i, g) in unnamed.iter().enumerate() {
        g.set_name(format!("zeus.unnamed.{i}").as_bytes());
    }
    let unnamed: Set<Vec<u8>> = unnamed.iter().map(|g| g.name.bytes().to_vec()).collect();
    match read(m, &crate::print::short(m, open)) {
        Some(new) => replace(m, new, open),
        // As right as the optimized one.
        None => {}
    }
    for g in list(m).filter(|g| unnamed.contains(g.name.bytes())).collect::<Vec<_>>() {
        g.set_name(b"");
    }
    m.waiting = Waiting::No;
    m.funcs.iter().for_each(|mut f| f.glob_mut().waiting = false);
}

/// Before the list of symbols is looked at: only passes on the module change it.
pub fn symbols(m: M) {
    if m.waiting == Waiting::Module {
        module(m);
    }
}

/// Before the inside of a function is looked at.
pub fn function(f: V) {
    let m = f.module();
    if f.kind != vk::FUNC || m.is_null() {
        return;
    }
    let many = f.glob().waiting && m.funcs.iter().filter(|f| f.glob().waiting).nth(TOGETHER).is_some();
    if m.waiting != Waiting::No || many { module(m) } else { one(f) }
}

fn read(m: M, text: &[u8]) -> Option<M> {
    match crate::pipeline::optimize(m, text).and_then(|text| crate::parse::read(m.ctx, &text, m.id.bytes())) {
        Ok(m) => Some(m),
        Err(e) => {
            crate::api::error::diagnose(m.ctx, 1, &format!("not optimized: {e}"));
            None
        }
    }
}

/// Optimizes a function on its own.
fn one(mut f: V) {
    let m = f.module();
    if !f.glob().waiting || module::is_decl(f) {
        return;
    }
    // Others hold the addresses of its blocks: only the whole module can be done.
    let shared = f.blocks().any(|b| b.uses().any(|u| u.user.kind == vk::BLOCKADDR));
    if f.name.is_empty() || shared || verify::function(f).is_err() {
        return;
    }
    f.glob_mut().waiting = false;
    let Some(new) = read(m, &crate::print::short_one(f)) else { return };
    let n = new.symtab.get(f.name.bytes());
    module::delete_body(f);
    for g in all(new).into_iter().filter(|&g| g != n) {
        match m.symtab.get(g.name.bytes()) {
            old if old.is_null() => adopt(m, g),
            old => g.replace_all_uses(old),
        }
    }
    let linkage = f.glob().linkage;
    refill(f, n);
    f.glob_mut().linkage = linkage;
    module::dispose(new);
}

fn all(m: M) -> Vec<V> {
    [m.globals, m.funcs, m.aliases, m.ifuncs].iter().flat_map(|l| l.iter()).collect()
}

/// Takes a symbol of another module.
fn adopt(m: M, mut g: V) {
    module::unlink_global(g);
    let name = g.name.bytes().to_vec();
    g.name = Name::default();
    g.glob_mut().module = m;
    module::list_of(m, g.kind).push(g);
    g.set_name(&name);
}

/// Puts the content of `new` in `m`.
fn replace(mut m: M, new: M, open: bool) {
    m.funcs.iter().for_each(module::delete_body);
    let mut kept: Set<V> = Set::default();
    for n in all(new) {
        let old = m.symtab.get(n.name.bytes());
        if old.is_null() || old.kind != n.kind || old.glob().args.len() != n.glob().args.len() {
            adopt(m, n);
            kept.insert(n);
            continue;
        }
        // A private symbol whose definition went away: the old one goes too.
        let linkage = old.glob().linkage;
        if matches!(linkage, 8 | 9) && !open && module::is_decl(n) && n.uses().next().is_none() {
            continue;
        }
        kept.insert(old);
        refill(old, n);
        if open {
            { old }.glob_mut().linkage = linkage;
        }
    }
    for g in all(m).into_iter().filter(|g| !kept.contains(g)) {
        module::erase_global(g);
    }
    m.named_md.retain(|n| n.name.bytes() != b"llvm.dbg.cu");
    module::dispose(new);
}

/// Moves the body and the properties of `n` to `old`, which has no body any more.
fn refill(mut old: V, mut n: V) {
    n.replace_all_uses(old);
    for (&a, &b) in n.glob().args.iter().zip(&old.glob().args) {
        let name = b.name.bytes().to_vec();
        b.set_name(b"");
        a.replace_all_uses(b);
        b.set_name(if name.is_empty() { a.name.bytes() } else { &name });
    }
    while let Some(b) = n.glob().first.some() {
        b.unlink_block();
        b.insert_block(old, V::NULL);
    }
    let ops: Vec<V> = n.operands().collect();
    n.drop_ops();
    old.drop_ops();
    old.init_ops(&ops);
    old.align = n.align;
    std::mem::swap(&mut old.mds, &mut n.mds);
    let (x, y) = (old.glob_mut(), n.glob());
    // Names of types are lost on the way, so take the type of the new content; an alias has none.
    if !matches!(n.kind, vk::ALIAS | vk::IFUNC) {
        x.ty = y.ty;
    }
    (x.linkage, x.visibility, x.unnamed, x.constant, x.dso_local) = (y.linkage, y.visibility, y.unnamed, y.constant, y.dso_local);
    if n.kind == vk::FUNC {
        // Zeus only gives back the attributes it uses.
        let old = std::mem::replace(&mut x.attrs, y.attrs.clone());
        for a in old.func {
            let known = if a.kind == STRING { x.attrs.get_str(FN, a.text.0.bytes()) } else { x.attrs.get(FN, a.kind) };
            if known.is_null() {
                x.attrs.add(FN, a);
            }
        }
        x.cc = y.cc;
    }
}
