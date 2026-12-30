//! Copies code from one function into another.
use zeus_ir::*;

/// Gives a constant of `g` its place in `f`. `map` remembers it.
pub(crate) fn constant(f: &mut Func, g: &Func, map: &mut [Val], v: Val) -> Val {
    if map[v.ix()].is_some() {
        return map[v.ix()];
    }
    let i = *g.inst(v);
    let new = match i.op {
        Op::IConst => f.iconst(i.ty, i.imm()),
        Op::FConst => f.fconst(i.ty, i.imm()),
        Op::Zero => f.zero(i.ty),
        Op::Undef => f.undef(i.ty),
        Op::Poison => f.poison(i.ty),
        Op::SymAddr => f.sym_addr(Sym(i.a), i.sym_off()),
        Op::BlockAddr => f.block_addr(Sym(i.a), Block(i.b)),
        Op::WConst => {
            let a = f.add_extra(&g.extra[i.a as usize..(i.a + i.b) as usize]);
            f.detached(Inst { a, ..i })
        }
        Op::AggConst => {
            let fields: Vec<Val> = (0..i.b).map(|k| constant(f, g, map, g.extra_vals(i.a, i.b)[k as usize])).collect();
            f.agg_const(i.ty, &fields)
        }
        op => unreachable!("{op:?} is not a constant"),
    };
    map[v.ix()] = new;
    new
}

/// The run of [`Func::extra`] an instruction owns: its start and its length.
pub(crate) fn run_of(i: &Inst) -> Option<(u32, u32)> {
    Some(match i.op {
        Op::Shuffle => (i.c, i.ty.lanes()),
        Op::Phi | Op::LandingPad => (i.a, 2 * i.b),
        Op::Call => (i.a, i.b + 1),
        Op::Invoke => (i.a, i.b + 3),
        Op::Asm | Op::Intrin => (i.a, i.b),
        Op::Switch => (i.c, 3 * i.b + 1),
        Op::IndirectBr => (i.c, i.b),
        _ => return None,
    })
}

/// Writes at `to` (a value of `f` made in advance) a copy of `v` with its operands renamed. Block names are still those of `g`; so
/// are the indices in [`Func::alias`]. Constants get copied as they are met; every other operand must be in `map`.
pub(crate) fn inst(f: &mut Func, g: &Func, map: &mut [Val], v: Val, to: Val) {
    g.each_operand(v, |o| {
        if map[o.ix()].is_none() && g.op(o).is_const() {
            constant(f, g, map, o);
        }
    });
    let mut i = *g.inst(v);
    if let Some((at, n)) = run_of(&i) {
        let new = f.add_extra(&g.extra[at as usize..(at + n) as usize]);
        if matches!(i.op, Op::Shuffle | Op::Switch | Op::IndirectBr) { i.c = new } else { i.a = new }
    }
    if i.op == Op::Asm {
        f.asms.push(g.asms[i.c as usize].clone());
        i.c = f.asms.len() as u32 - 1;
    }
    *f.inst_mut(to) = i;
    f.map_operands(to, |o| {
        debug_assert!(map[o.ix()].is_some(), "{o:?} is not copied yet");
        map[o.ix()]
    });
}

/// Renames the blocks a phi comes from.
pub(crate) fn map_phi_blocks(f: &mut Func, phi: Val, mut to: impl FnMut(Block) -> Block) {
    let i = *f.inst(phi);
    for k in 0..i.b {
        let at = (i.a + 2 * k + 1) as usize;
        f.extra[at] = to(Block(f.extra[at])).0;
    }
}

/// Rewrites a function without the holes that passes left: values in layout order, no unused constant. Every [`Val`] changes.
pub fn compact(ctx: &Ctx, f: &mut Func) {
    rebuild(ctx, f, f.sig, |_, old, map| (0..old.nparams as usize).for_each(|i| map[i] = Val(i as u32)));
}

/// [`compact`], with another signature: `names` says what the old parameters become.
pub(crate) fn rebuild(ctx: &Ctx, f: &mut Func, sig: SigId, names: impl FnOnce(&mut Func, &Func, &mut [Val])) {
    let old = std::mem::replace(f, Func::new(ctx, f.sym, sig));
    let mut map = vec![Val::NONE; old.insts.len()];
    names(f, &old, &mut map);
    (f.attrs, f.personality, f.nscopes, f.entry_count) = (old.attrs, old.personality, old.nscopes, old.entry_count);
    // Blocks named from outside keep their number.
    let renumber = old.addr_taken.is_empty();
    let mut blocks = vec![Block::NONE; old.blocks.len()];
    if renumber {
        old.layout.iter().for_each(|&b| blocks[b.ix()] = f.add_block());
    } else {
        for (i, b) in blocks.iter_mut().enumerate() {
            f.new_block();
            *b = Block(i as u32);
        }
        f.layout.clone_from(&old.layout);
        f.addr_taken.clone_from(&old.addr_taken);
    }
    let count: usize = old.layout.iter().map(|&b| old.block_insts(b).count()).sum();
    f.insts.reserve(count + count / 4);
    f.links.reserve(count + count / 4);
    f.extra.reserve(old.extra.len());
    for &b in &old.layout {
        for v in old.block_insts(b) {
            map[v.ix()] = f.push(blocks[b.ix()], Inst::NOP);
        }
    }
    let mut alias = vec![0u32; old.alias.len()];
    for &b in &old.layout {
        for v in old.block_insts(b) {
            let to = map[v.ix()];
            inst(f, &old, &mut map, v, to);
            match f.op(to) {
                Op::Load | Op::Store if f.inst(to).c != 0 => {
                    let at = f.inst(to).c as usize - 1;
                    if alias[at] == 0 {
                        f.alias.push(old.alias[at]);
                        alias[at] = f.alias.len() as u32;
                    }
                    f.inst_mut(to).c = alias[at];
                }
                Op::Phi => map_phi_blocks(f, to, |b| blocks[b.ix()]),
                op if op.is_term() => f.map_succs(to, |b| blocks[b.ix()]),
                _ => {}
            }
        }
    }
    if let Some(d) = &old.debug {
        f.debug = Some(Box::new(d.renumbered(|v| Some(map[v.ix()]).filter(|n| n.is_some()))));
    }
    if old.counts.len() == old.blocks.len() {
        f.counts = vec![0; f.blocks.len()];
        for (b, new) in blocks.iter().enumerate().filter(|b| !b.1.is_none()) {
            f.counts[new.ix()] = old.counts[b];
        }
    }
}

/// Is a function mostly holes?
pub(crate) fn is_sparse(f: &Func) -> bool {
    let live: usize = f.layout.iter().map(|&b| f.block_insts(b).count()).sum();
    f.insts.len() > 64 + 3 * live
}
