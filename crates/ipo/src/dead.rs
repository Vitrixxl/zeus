//! Removes functions and variables that nothing reaches.
use crate::calls::{may_name, walk_agg};
use zeus_ir::util::BitSet;
use zeus_ir::*;

/// Turns a definition into a declaration. Its uses, if any are left, now name something defined elsewhere.
pub(crate) fn undefine(s: &mut Symbol) {
    match &mut s.kind {
        SymKind::Func { body, .. } => *body = None,
        SymKind::Data { init, constant, .. } => (*init, *constant) = (Init::Extern, false),
        k @ SymKind::Alias { .. } => *k = SymKind::Data { size: 0, init: Init::Extern, constant: false },
        // Has no body to lose: a declaration of a plain function would need a signature.
        k @ SymKind::IFunc { .. } => *k = SymKind::Data { size: 0, init: Init::Extern, constant: false },
    }
    s.linkage = Linkage::External;
    s.visibility = Visibility::Default;
    s.comdat = 0;
    s.used = false;
    s.section = Str::default();
    s.prefix = Str::default();
    s.dso_local = false;
}

/// Drops from `m.funcs` those whose symbol no longer has them as body.
pub(crate) fn sweep(m: &mut Module) {
    let mut n = 0u32;
    let mut i = 0u32;
    let ctx = &mut m.ctx;
    m.funcs.retain(|f| {
        let k = &mut ctx.syms[f.sym.0 as usize].kind;
        let keep = match k {
            SymKind::Func { body: Some(b), .. } if *b == i => {
                *b = n;
                n += 1;
                true
            }
            _ => false,
        };
        i += 1;
        keep
    });
}

/// Calls `out` with every symbol a function names.
pub(crate) fn func_syms(f: &Func, mut out: impl FnMut(Sym)) {
    let mut seen = |f: &Func, v: Val| {
        let i = f.inst(v);
        if matches!(i.op, Op::SymAddr | Op::BlockAddr) {
            out(Sym(i.a));
        }
    };
    for &b in &f.layout {
        for v in f.block_insts(b).filter(|&v| may_name(f.op(v))) {
            f.each_operand(v, |o| if f.op(o) == Op::AggConst { walk_agg(f, o, &mut |x| seen(f, x)) } else { seen(f, o) });
        }
    }
    if let Some(p) = f.personality {
        out(p);
    }
}

/// Forgets the functions that are only there to be copied (`available_externally`): another object has the real ones. For the end of the
/// optimizer, or the object would define them a second time.
pub fn drop_copies(m: &mut Module) {
    let mut any = false;
    for s in m.ctx.syms.iter_mut() {
        // (Data stays: what a constant holds is still worth knowing, and it is not written.)
        if s.linkage == Linkage::AvailableExternally && matches!(s.kind, SymKind::Func { body: Some(_), .. }) {
            undefine(s);
            any = true;
        }
    }
    if any {
        sweep(m);
        remove_dead(m);
    }
}

/// Removes what nothing visible reaches. True if something went away.
pub fn remove_dead(m: &mut Module) -> bool {
    let ctx = &mut m.ctx;
    let n = ctx.syms.len();
    let mut live = BitSet::new(n);
    let mut work: Vec<Sym> = Vec::new();
    // A comdat group stays or goes as a whole, but for its local members.
    let mut members: Vec<Vec<Sym>> = vec![Vec::new(); ctx.comdats.len() + 1];
    let asm = !ctx.module_asm.is_empty();
    let named_in_asm = |name: &[u8]| {
        !name.is_empty() && ctx.module_asm.windows(name.len()).any(|w| w == name)
    };
    let associated = |s: Sym| ctx.ctors.iter().chain(&ctx.dtors).any(|c| c.1 == s && c.2.is_some());
    for (i, s) in ctx.syms.iter().enumerate() {
        let id = Sym(i as u32);
        if s.is_decl() {
            continue;
        }
        if s.comdat != 0 {
            members[s.comdat as usize].push(id);
        }
        // Someone may name a local symbol in assembly without llvm.used.
        if s.used || !s.linkage.is_discardable() || asm && s.linkage.is_local() && named_in_asm(ctx.bytes(s.name)) {
            work.push(id);
        }
    }
    for c in ctx.ctors.iter().chain(&ctx.dtors) {
        // With associated data, the constructor only counts if the data does.
        if c.2.is_none() {
            work.push(c.1);
        }
    }
    work.iter().for_each(|s| _ = live.add(s.0 as usize));
    let mut late: Vec<(Sym, Sym)> =
        ctx.ctors.iter().chain(&ctx.dtors).filter_map(|c| c.2.map(|d| (d, c.1))).filter(|c| associated(c.1)).collect();
    loop {
        while let Some(s) = work.pop() {
            let mut add = |s: Sym| {
                if live.add(s.0 as usize) {
                    work.push(s);
                }
            };
            let sym = &ctx.syms[s.0 as usize];
            match sym.kind {
                SymKind::Func { body: Some(b), .. } => func_syms(&m.funcs[b as usize], &mut add),
                SymKind::Data { init: Init::Bytes { relocs, .. }, .. } => {
                    ctx.relocs[relocs.0 as usize..relocs.1 as usize].iter().for_each(|r| add(r.sym));
                }
                SymKind::Alias { target, .. } => add(target),
                SymKind::IFunc { resolver } => add(resolver),
                _ => {}
            }
            if sym.comdat != 0 && !sym.is_decl() {
                std::mem::take(&mut members[sym.comdat as usize]).into_iter().for_each(add);
            }
        }
        // Constructors of data that turned out to be used.
        let before = work.len();
        late.retain(|&(data, f)| {
            let used = live.has(data.0 as usize);
            if used && live.add(f.0 as usize) {
                work.push(f);
            }
            !used
        });
        if work.len() == before {
            break;
        }
    }
    let mut any = false;
    for (i, s) in ctx.syms.iter_mut().enumerate() {
        if !s.is_decl() && !live.has(i) {
            undefine(s);
            any = true;
        }
    }
    if any {
        let keep = |c: &(u32, Sym, Option<Sym>)| live.has(c.1.0 as usize);
        ctx.ctors.retain(keep);
        ctx.dtors.retain(keep);
        sweep(m);
    }
    any
}
