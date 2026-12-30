//! Global variables: finds those that never change, those nobody reads, function pointers with one possible target; splits the others
//! into independent pieces, and turns those of `main` into locals.
use crate::calls::{func_kind, may_name, resolve, walk_agg};
use crate::{Options, par};
use zeus_ir::util::{Map, mix};
use zeus_ir::*;

/// How an instruction uses the address of a variable.
#[derive(Copy, Clone, PartialEq, Debug)]
enum How {
    Read,
    Write,
    /// Read by a function that gets the address, but does not keep it.
    Lent,
    /// Compared, or anything that does not touch the content.
    Address,
    /// Anything else: the address may be anywhere now.
    Escape,
}

#[derive(Copy, Clone, PartialEq, Debug)]
enum Stored {
    Bits(u64),
    Addr(Sym, i64),
    Unknown,
}

/// One use of a variable by an instruction.
#[derive(Copy, Clone, Debug)]
struct Use {
    sym: Sym,
    func: u32,
    how: How,
    /// Bytes touched, `None` when that depends on a variable.
    range: Option<(u64, u64)>,
    stored: Stored,
    /// The address is a constant, right in the load or the store.
    direct: bool,
    volatile: bool,
    /// The instruction.
    at: Val,
    /// Alignment (log2) the access counts on.
    align: u8,
}

/// The variable a pointer is computed from, with a constant offset if it has one.
fn root(f: &Func, mut p: Val) -> Option<(Sym, Option<i64>)> {
    let mut off = Some(0i64);
    for _ in 0..32 {
        let i = f.inst(p);
        match i.op {
            Op::SymAddr => return Some((Sym(i.a), off.map(|o| o.wrapping_add(i.sym_off())))),
            Op::Gep => {
                off = if i.vb().is_none() { off.map(|o| o.wrapping_add(i.disp() as i64)) } else { None };
                p = i.va();
            }
            _ => return None,
        }
    }
    None
}

fn uses(ctx: &Ctx, f: &Func, func: u32) -> Vec<Use> {
    let mut out = Vec::new();
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = *f.inst(v);
            if !may_name(i.op) {
                continue;
            }
            let mut slot = 0;
            f.each_operand(v, |o| {
                slot += 1;
                match f.op(o) {
                    Op::SymAddr => {}
                    Op::Gep if i.op != Op::Gep => {}
                    Op::AggConst => {
                        walk_agg(f, o, &mut |x| {
                            if f.op(x) == Op::SymAddr {
                                out.push(Use { sym: Sym(f.inst(x).a), ..escape(func) });
                            }
                        });
                        return;
                    }
                    _ => return,
                }
                if i.op == Op::Gep && slot == 1 {
                    return;
                }
                let Some((sym, off)) = root(f, o) else {
                    // Too long a chain: find its root the slow way.
                    if let Some(s) = far_root(f, o) {
                        out.push(Use { sym: s, ..escape(func) });
                    }
                    return;
                };
                if !matches!(ctx.sym(sym).kind, SymKind::Data { .. } | SymKind::Alias { .. }) {
                    return;
                }
                let at = |n: Option<u64>| Some((u64::try_from(off?).ok()?, n?)).and_then(|(o, n)| Some((o, o.checked_add(n)?)));
                let direct = f.op(o) == Op::SymAddr;
                let volatile = matches!(i.op, Op::Load | Op::Store | Op::MemCpy | Op::MemMove | Op::MemSet) && i.flags.has(Fl::VOLATILE);
                let mut u = Use { sym, func, how: How::Escape, range: None, stored: Stored::Unknown, direct, volatile, at: v, align: 0 };
                match (i.op, slot) {
                    (Op::Load, 1) => {
                        (u.how, u.range, u.align) = (How::Read, at(Some(i.ty.store_bytes() as u64)), i.mem().align);
                    }
                    (Op::Store, 2) => {
                        let ty = f.ty(i.va());
                        (u.how, u.range, u.align) = (How::Write, at(Some(ty.store_bytes() as u64)), i.mem().align);
                        let x = f.inst(i.va());
                        u.stored = match x.op {
                            Op::IConst | Op::FConst => Stored::Bits(x.imm()),
                            Op::SymAddr => Stored::Addr(Sym(x.a), x.sym_off()),
                            _ => Stored::Unknown,
                        };
                    }
                    (Op::MemCpy | Op::MemMove | Op::MemSet, 1) => {
                        (u.how, u.range) = (How::Write, at(f.as_iconst(i.vc())));
                        u.align = i.sub as u8;
                        if i.op == Op::MemSet && f.as_iconst(i.vb()) == Some(0) {
                            u.stored = Stored::Bits(0);
                        }
                    }
                    (Op::MemCpy | Op::MemMove, 2) => {
                        (u.how, u.range) = (How::Read, at(f.as_iconst(i.vc())));
                        u.align = (i.sub >> 8) as u8;
                    }
                    (Op::ICmp, _) => u.how = How::Address,
                    (Op::Call | Op::Invoke, 2..) => {
                        // Lent for the time of the call, to read only.
                        let k = slot - 2;
                        let sig = ctx.get_sig(SigId(i.c)).attr(k);
                        let a = i.call_attrs() | f.callee_sym(v).and_then(|s| func_kind(ctx, s)).map_or(FnAttr::NONE, |k| k.2);
                        let reads = sig.attrs.any(ParamAttr::READONLY | ParamAttr::READNONE) || a.any(FnAttr::READNONE | FnAttr::READONLY);
                        if sig.attrs.has(ParamAttr::BYVAL) || sig.attrs.has(ParamAttr::NOCAPTURE) && reads {
                            u.how = How::Lent;
                        }
                    }
                    (Op::Intrin, _) => match Intrinsic::from(i.sub) {
                        Intrinsic::Prefetch | Intrinsic::Assume => u.how = How::Address,
                        Intrinsic::MaskedLoad if slot == 1 => u.how = How::Read,
                        Intrinsic::ThreadLocalAddress => {}
                        _ => {}
                    },
                    _ => {}
                }
                out.push(u);
            });
        }
    }
    out
}

fn escape(func: u32) -> Use {
    Use { sym: Sym(0), func, how: How::Escape, range: None, stored: Stored::Unknown, direct: false, volatile: false, at: Val::NONE, align: 0 }
}

fn far_root(f: &Func, mut p: Val) -> Option<Sym> {
    while f.op(p) == Op::Gep {
        p = f.inst(p).va();
    }
    (f.op(p) == Op::SymAddr).then(|| Sym(f.inst(p).a))
}

/// What to do with the uses of a variable.
#[derive(Clone, Debug, PartialEq)]
enum Action {
    /// Nobody reads it: its stores go away.
    DropStores,
    /// Pointers read from these offsets can only be called if they are that function.
    Targets(Vec<(u64, Sym)>),
    /// Independent pieces: (start, end, new symbol).
    Split(Vec<(u64, u64, Sym)>),
    /// Becomes a stack slot of the only function that uses it.
    Local(u32),
}

/// Runs everything on the variables that only this module can see. True if something changed.
pub fn run(m: &mut Module, opts: &Options) -> bool {
    run_with(m, opts, &mut vec![false; m.funcs.len()])
}

/// Also marks the functions whose code changed.
pub(crate) fn run_with(m: &mut Module, opts: &Options, touched: &mut [bool]) -> bool {
    let all = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), {
        let ctx = &m.ctx;
        move |k, f, _: &mut ()| uses(ctx, f, k as u32)
    });
    let ctx = &mut m.ctx;
    let n = ctx.syms.len();
    // Uses by symbol.
    let mut at = vec![0u32; n + 1];
    all.iter().flatten().for_each(|u| at[u.sym.0 as usize + 1] += 1);
    (0..n).for_each(|i| at[i + 1] += at[i]);
    let mut sorted = vec![escape(0); at[n] as usize];
    let mut fill = at.clone();
    for u in all.iter().flatten() {
        let k = &mut fill[u.sym.0 as usize];
        sorted[*k as usize] = *u;
        *k += 1;
    }
    // Variables whose address is somewhere in the data.
    let mut held = vec![false; n];
    for r in &ctx.relocs {
        held[r.sym.0 as usize] = true;
    }
    for s in &ctx.syms {
        if let SymKind::Alias { target, .. } = s.kind {
            held[target.0 as usize] = true;
            held[resolve(ctx, target).0 as usize] = true;
        }
    }
    for c in ctx.ctors.iter().chain(&ctx.dtors) {
        c.2.iter().for_each(|d| held[d.0 as usize] = true);
    }
    // What later passes do cannot make an address escape, but for those that take code out to a new function: see `Ctx::lend`.
    for i in 0..n {
        let s = &ctx.syms[i];
        let open = !matches!(s.kind, SymKind::Data { constant: false, .. }) || !s.linkage.is_local() || s.used || s.is_decl() || held[i];
        let uses = &sorted[at[i] as usize..at[i + 1] as usize];
        ctx.syms[i].unescaped = !open && !uses.iter().any(|u| matches!(u.how, How::Escape | How::Lent));
    }
    ranges(ctx, &m.funcs, |i| &sorted[at[i] as usize..at[i + 1] as usize]);
    let once = runs_once(ctx, &m.funcs, opts);

    let mut actions: Vec<Option<Action>> = vec![None; n];
    let mut any = false;
    for i in 0..n {
        let s = &ctx.syms[i];
        let SymKind::Data { size, init, constant } = s.kind else { continue };
        if !s.linkage.is_local() || s.used || init == Init::Extern || s.section.len != 0 {
            continue;
        }
        let uses = &sorted[at[i] as usize..at[i + 1] as usize];
        let escapes = held[i] || uses.iter().any(|u| u.how == How::Escape);
        if uses.iter().any(|u| u.volatile) {
            continue;
        }
        if escapes {
            continue;
        }
        let sym = Sym(i as u32);
        let reads = uses.iter().any(|u| matches!(u.how, How::Read | How::Lent));
        let writes = uses.iter().filter(|u| u.how == How::Write);
        if !reads {
            if !uses.is_empty() && !constant && writes.clone().next().is_some() {
                actions[i] = Some(Action::DropStores);
                any = true;
            }
            continue;
        }
        if constant {
            continue;
        }
        // Stores that change nothing: always what was there from the start.
        if writes.clone().all(|u| u.range.is_some_and(|r| initial(ctx, sym, r) == Some(u.stored))) {
            if writes.clone().next().is_some() {
                actions[i] = Some(Action::DropStores);
            }
            if let SymKind::Data { constant, .. } = &mut ctx.syms[i].kind {
                *constant = true;
            }
            any = true;
            continue;
        }
        if s.tls != Tls::No {
            continue;
        }
        let user = uses[0].func;
        let whole_fields = ctx.init_relocs(sym).iter().all(|r| r.at % 8 == 0 && r.kind == DataRelocKind::Abs64);
        if once == Some(user) && size <= 64 && whole_fields && uses.iter().all(|u| u.func == user && u.range.is_some_and(|r| r.1 <= size)) {
            actions[i] = Some(Action::Local(user));
            any = true;
            continue;
        }
        if let Some(parts) = pieces(uses, size, s.align, ctx.init_relocs(sym)) {
            let new = split(ctx, sym, &parts);
            actions[i] = Some(Action::Split(new));
            any = true;
            continue;
        }
        let targets = targets(ctx, sym, uses);
        if !targets.is_empty() {
            actions[i] = Some(Action::Targets(targets));
        }
    }
    if actions.iter().any(|a| a.is_some()) {
        let ctx = &m.ctx;
        let changed = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, _: &mut ()| apply(ctx, f, k as u32, &actions));
        for (t, c) in touched.iter_mut().zip(changed) {
            *t |= c;
            any |= c;
        }
    }
    any
}

/// What each private number can hold: its first value, and what is stored in it, supposing that all of them hold what is said so far, until nothing changes.
/// `last = (last * 3877 + 29573) % 139968` stays between 0 and 139967.
fn ranges<'a>(ctx: &mut Ctx, funcs: &[Func], uses: impl Fn(usize) -> &'a [Use]) {
    let mut open: Vec<(usize, Vec<(u32, Val)>, u32)> = Vec::new();
    for i in 0..ctx.syms.len() {
        ctx.syms[i].range = None;
        let s = &ctx.syms[i];
        let SymKind::Data { size: size @ (1 | 2 | 4 | 8), constant: false, .. } = s.kind else { continue };
        if !s.unescaped {
            continue;
        }
        let whole = |u: &Use| {
            let f = &funcs[u.func as usize];
            let k = f.inst(u.at);
            k.op == Op::Store && u.range == Some((0, size)) && f.ty(k.va()).is_int() && f.ty(k.va()).bits() as u64 == 8 * size
        };
        let mine = uses(i);
        let writes: Vec<(u32, Val)> = mine.iter().filter(|u| u.how == How::Write).map(|u| (u.func, u.at)).collect();
        if writes.is_empty() || writes.len() > 64 || mine.iter().any(|u| u.volatile || u.how == How::Write && !whole(u)) || !mine.iter().any(|u| u.how == How::Read) {
            continue;
        }
        let Some(Stored::Bits(first)) = initial(ctx, Sym(i as u32), (0, size)) else { continue };
        let w = 8 * size as u32;
        let first = (first << (64 - w)) as i64 >> (64 - w);
        ctx.syms[i].range = Some((first, first));
        open.push((i, writes, w));
    }
    for round in 0..64 {
        let mut changed = false;
        for (i, writes, w) in &open {
            let Some(old) = ctx.syms[*i].range else { continue };
            let (mut lo, mut hi) = old;
            for &(k, at) in writes {
                let f = &funcs[k as usize];
                let b = zeus_opt::bits::known(ctx, f, f.inst(at).va());
                (lo, hi) = (lo.min(b.slo), hi.max(b.shi));
            }
            if (lo, hi) == old {
                continue;
            }
            // One that goes on growing will not stop.
            let (least, most) = (i64::MIN >> (64 - w), i64::MAX >> (64 - w));
            if round > 3 {
                (lo, hi) = (if lo == old.0 { lo } else if lo >= 0 { 0 } else { least }, if hi == old.1 { hi } else { most });
            }
            ctx.syms[*i].range = (round < 32 && (lo, hi) != (least, most)).then_some((lo, hi));
            changed = true;
        }
        if !changed {
            return;
        }
    }
    open.iter().for_each(|o| ctx.syms[o.0].range = None);
}

/// The function that starts the program, if it runs only once.
fn runs_once(ctx: &Ctx, funcs: &[Func], opts: &Options) -> Option<u32> {
    if !opts.whole {
        return None;
    }
    let main = funcs.iter().position(|f| ctx.name(f.sym) == b"main" && ctx.sym(f.sym).linkage == Linkage::External)?;
    let sym = funcs[main].sym;
    let mut named = ctx.relocs.iter().any(|r| r.sym == sym);
    for f in funcs {
        // Constants only: a call to it names it too. An unused leftover only makes us miss the occasion.
        named |= f.insts.iter().any(|i| matches!(i.op, Op::SymAddr | Op::BlockAddr) && i.a == sym.0);
    }
    (!named).then_some(main as u32)
}

/// What a variable holds at the start.
fn initial(ctx: &Ctx, s: Sym, (from, to): (u64, u64)) -> Option<Stored> {
    let SymKind::Data { size, .. } = ctx.sym(s).kind else { return None };
    if to > size {
        return None;
    }
    let mut relocs = ctx.init_relocs(s).iter().filter(|r| r.at < to && r.at + 8 > from);
    if let Some(r) = relocs.next() {
        let whole = r.at == from && to - from == 8 && r.kind == DataRelocKind::Abs64 && relocs.next().is_none();
        return whole.then_some(Stored::Addr(r.sym, r.addend));
    }
    let Some(b) = ctx.init_bytes(s) else { return Some(Stored::Bits(0)) };
    let b = &b[from as usize..to as usize];
    if b.iter().all(|&b| b == 0) {
        return Some(Stored::Bits(0));
    }
    if b.len() > 8 {
        return None;
    }
    let mut w = [0; 8];
    w[..b.len()].copy_from_slice(b);
    Some(Stored::Bits(u64::from_le_bytes(w)))
}

/// Groups of bytes that no access has in common with another group, when there are several. Each starts where what its accesses count on, an address
/// that is a multiple of 16, still holds once it is a variable of its own.
fn pieces(uses: &[Use], size: u64, align: u8, relocs: &[DataReloc]) -> Option<Vec<(u64, u64)>> {
    if size > 4096 || uses.len() > 4096 {
        return None;
    }
    // Start, end, alignment, does something look at it?
    let mut r: Vec<(u64, u64, u8, bool)> = Vec::with_capacity(uses.len());
    for u in uses {
        if u.how == How::Address || !u.direct {
            return None;
        }
        let x = u.range.filter(|x| x.0 < x.1 && x.1 <= size)?;
        // What a function does with an address given to it is not known here.
        r.push((x.0, x.1, if matches!(u.how, How::Read | How::Write) { u.align.min(align) } else { align }, true));
    }
    // A relocation cannot be cut.
    r.extend(relocs.iter().map(|r| (r.at, (r.at + 8).min(size), 0, false)));
    r.sort_unstable();
    let mut out: Vec<(u64, u64, u8, bool)> = Vec::new();
    for mut x in r {
        // The piece it falls in may have to start earlier, and meet the one before.
        loop {
            x.0 &= !((1 << x.2) - 1);
            match out.last() {
                Some(l) if x.0 < l.1 => {
                    let l = out.pop().unwrap();
                    x = (l.0.min(x.0), l.1.max(x.1), l.2.max(x.2), l.3 | x.3);
                }
                _ => break,
            }
        }
        out.push(x);
    }
    out.retain(|x| x.3);
    (out.len() > 1 || out[0].1 - out[0].0 < size).then(|| out.iter().map(|x| (x.0, x.1)).collect())
}

/// Makes a variable for each piece.
fn split(ctx: &mut Ctx, s: Sym, parts: &[(u64, u64)]) -> Vec<(u64, u64, Sym)> {
    let old = ctx.sym(s).clone();
    let SymKind::Data { init, .. } = old.kind else { unreachable!() };
    let relocs: Vec<DataReloc> = ctx.init_relocs(s).to_vec();
    let mut out = Vec::new();
    for (k, &(a, b)) in parts.iter().enumerate() {
        let mut name = ctx.bytes(old.name).to_vec();
        name.extend_from_slice(format!(".{k}").as_bytes());
        let init = match init {
            Init::Bytes { off, .. } => {
                let at = ctx.relocs.len() as u32;
                let mine = relocs.iter().filter(|r| r.at >= a && r.at < b);
                ctx.relocs.extend(mine.map(|r| DataReloc { at: r.at - a, ..*r }));
                let end = ctx.relocs.len() as u32;
                if at == end && ctx.data[off + a as usize..off + b as usize].iter().all(|&x| x == 0) {
                    Init::Zero
                } else {
                    Init::Bytes { off: off + a as usize, relocs: (at, end) }
                }
            }
            i => i,
        };
        let align = if a == 0 { old.align } else { old.align.min(a.trailing_zeros() as u8) };
        let name = ctx.str(&name);
        let new = ctx.add_sym(Symbol { name, align, kind: SymKind::Data { size: b - a, init, constant: false }, ..old.clone() });
        out.push((a, b, new));
    }
    out
}

/// Places of a variable that only ever hold null or one function.
fn targets(ctx: &Ctx, s: Sym, uses: &[Use]) -> Vec<(u64, Sym)> {
    let mut out: Vec<(u64, Sym)> = Vec::new();
    let mut seen: Vec<u64> = Vec::new();
    if uses.iter().any(|u| u.how == How::Write && u.range.is_none()) {
        return out;
    }
    for u in uses {
        let Some((from, to)) = u.range else { continue };
        if u.how != How::Read || to - from != 8 || seen.contains(&from) || seen.len() > 64 {
            continue;
        }
        seen.push(from);
        let mut only: Option<Sym> = None;
        let mut take = |x: Stored| match x {
            Stored::Bits(0) => true,
            Stored::Addr(f, 0) if func_kind(ctx, f).is_some() => only.replace(f).is_none_or(|o| o == f),
            _ => false,
        };
        let mut ok = initial(ctx, s, (from, to)).is_some_and(&mut take);
        for w in uses.iter().filter(|w| w.how == How::Write) {
            let Some(r) = w.range else { continue };
            if r.1 <= from || r.0 >= to {
                continue;
            }
            ok &= (r == (from, to) || w.stored == Stored::Bits(0)) && take(w.stored);
        }
        if let (true, Some(f)) = (ok, only) {
            out.push((from, f));
        }
    }
    out
}

fn apply(ctx: &Ctx, f: &mut Func, me: u32, actions: &[Option<Action>]) -> bool {
    let action = |s: Sym| actions.get(s.0 as usize).and_then(|a| a.as_ref());
    if !f.insts.iter().any(|i| i.op == Op::SymAddr && action(Sym(i.a)).is_some()) {
        return false;
    }
    let mut changed = false;
    let mut slots: Map<u32, Val> = Map::default();
    for n in 0..f.layout.len() {
        let mut v = f.first(f.layout[n]);
        while v.is_some() {
            let next = f.next(v);
            let i = *f.inst(v);
            let ptr = match i.op {
                Op::Store => i.vb(),
                Op::MemCpy | Op::MemMove | Op::MemSet => i.va(),
                _ => Val::NONE,
            };
            if ptr.is_some()
                && let Some((s, _)) = root(f, ptr)
                && action(s) == Some(&Action::DropStores)
            {
                f.remove(v);
                changed = true;
                v = next;
                continue;
            }
            // A call through a pointer just read.
            if matches!(i.op, Op::Call | Op::Invoke) {
                let c = f.callee(v);
                let l = *f.inst(c);
                if l.op == Op::Load
                    && let Some((s, Some(off))) = root(f, l.va())
                    && let Some(Action::Targets(t)) = action(s)
                    && let Some(&(_, to)) = t.iter().find(|t| t.0 as i64 == off)
                {
                    let to = f.sym_addr(to, 0);
                    f.extra[i.a as usize] = to.0;
                    changed = true;
                }
            }
            // Names that change.
            let mut new: [(Val, Val); 3] = [(Val::NONE, Val::NONE); 3];
            let mut k = 0;
            f.each_operand(v, |o| {
                if f.op(o) == Op::SymAddr
                    && matches!(action(Sym(f.inst(o).a)), Some(Action::Split(_) | Action::Local(_)))
                    && k < 3
                    && new.iter().all(|n| n.0 != o)
                {
                    new[k].0 = o;
                    k += 1;
                }
            });
            for r in &mut new[..k] {
                let o = *f.inst(r.0);
                r.1 = match action(Sym(o.a)) {
                    Some(Action::Split(parts)) => {
                        let off = o.sym_off() as u64;
                        let p = parts.iter().find(|p| p.0 <= off && off < p.1).expect("every access is in a piece");
                        f.sym_addr(p.2, (off - p.0) as i64)
                    }
                    Some(Action::Local(who)) => {
                        debug_assert_eq!(*who, me);
                        let slot = *slots.entry(o.a).or_insert_with(|| local(ctx, f, Sym(o.a)));
                        if o.sym_off() == 0 {
                            slot
                        } else {
                            // Next to the slot, so that it is there for every use.
                            f.insert_after(slot, Inst::offset(slot, o.sym_off() as i32))
                        }
                    }
                    _ => unreachable!(),
                };
            }
            if k > 0 {
                f.map_operands(v, |o| new[..k].iter().find(|n| n.0 == o).map_or(o, |n| n.1));
                changed = true;
            }
            v = next;
        }
    }
    changed
}

/// A stack slot with the initial value of a variable.
fn local(ctx: &Ctx, f: &mut Func, s: Sym) -> Val {
    let y = ctx.sym(s);
    let SymKind::Data { size, .. } = y.kind else { unreachable!() };
    let at = f.first(f.entry());
    let slot = f.insert_before(at, Inst { sub: y.align as u16, ..Inst::new(Op::Alloca, Ty::PTR, size as u32, 0, Ty::I8.0) });
    let mut off = 0;
    let align = |off: u64| if off == 0 { y.align } else { y.align.min(off.trailing_zeros() as u8) };
    while off < size {
        let n = [8, 4, 2, 1].into_iter().find(|n| off + n <= size && off % n == 0).unwrap();
        // Relocations are 8 bytes, aligned in practice: a cut one gives no value, and `run` would not have come here.
        let x = match initial(ctx, s, (off, off + n)) {
            Some(Stored::Addr(t, o)) => f.sym_addr(t, o),
            Some(Stored::Bits(b)) => f.iconst(Ty::int(8 * n as u32), b),
            _ => unreachable!("cut relocation"),
        };
        let p = if off == 0 { slot } else { f.insert_before(at, Inst::offset(slot, off as i32)) };
        f.insert_before(at, Inst::store(x, p, Mem::plain(align(off))));
        off += n;
    }
    slot
}

/// Merges constants with the same bytes when their address does not matter. True if some went away.
pub fn merge_constants(m: &mut Module, opts: &Options) -> bool {
    let ctx = &m.ctx;
    let mut known: Map<u64, Vec<Sym>> = Map::default();
    let mut to: Vec<Sym> = (0..ctx.syms.len() as u32).map(Sym).collect();
    let mut any = false;
    for (i, s) in ctx.syms.iter().enumerate() {
        let SymKind::Data { size, init: Init::Bytes { relocs, .. }, constant: true } = s.kind else { continue };
        if !s.linkage.is_local() || !s.unnamed_addr || s.used || s.tls != Tls::No || relocs.0 != relocs.1 || size > 4096 || s.section.len != 0 {
            continue;
        }
        let id = Sym(i as u32);
        let bytes = ctx.init_bytes(id).unwrap();
        let mut h = size;
        for c in bytes.chunks(8) {
            let mut w = [0; 8];
            w[..c.len()].copy_from_slice(c);
            h = mix(h, u64::from_le_bytes(w));
        }
        let same = known.entry(h ^ h >> 32).or_default();
        let holes = |s: Sym| ctx.holes_of(s).iter().map(|h| (h.1, h.2));
        let twin = |o: Sym| ctx.init_bytes(o) == Some(bytes) && ctx.sym(o).align >= s.align && holes(o).eq(holes(id));
        match same.iter().find(|&&o| twin(o)) {
            Some(&o) => {
                to[i] = o;
                any = true;
            }
            None => same.push(id),
        }
    }
    if any {
        rename(m, &to, opts.threads);
    }
    any
}

/// Every use of symbol `s` becomes a use of `to[s]`.
pub(crate) fn rename(m: &mut Module, to: &[Sym], threads: usize) {
    par::map(&mut m.funcs, threads, |f| f.insts.len(), |_, f, fwd: &mut zeus_opt::fwd::Fwd| {
        fwd.reset();
        f.personality = f.personality.map(|p| to[p.0 as usize]);
        for n in 0..f.insts.len() {
            let i = f.insts[n];
            // Constants stay unique: the old one is forwarded to the one with the new name.
            if i.op == Op::SymAddr && (i.a as usize) < to.len() && to[i.a as usize].0 != i.a {
                let new = f.sym_addr(to[i.a as usize], i.sym_off());
                fwd.set(Val(n as u32), new);
            }
        }
        if !fwd.is_empty() {
            for n in 0..f.insts.len() {
                if f.insts[n].op == Op::AggConst {
                    f.map_operands(Val(n as u32), |o| fwd.get(o));
                }
            }
            fwd.apply(f);
        }
    });
    let ctx = &mut m.ctx;
    ctx.relocs.iter_mut().filter(|r| r.kind != DataRelocKind::Block64).for_each(|r| r.sym = to[r.sym.0 as usize]);
    for s in &mut ctx.syms {
        if let SymKind::Alias { target: t, .. } | SymKind::IFunc { resolver: t } = &mut s.kind {
            *t = to[t.0 as usize];
        }
    }
    for c in ctx.ctors.iter_mut().chain(&mut ctx.dtors) {
        c.1 = to[c.1.0 as usize];
        c.2 = c.2.map(|d| to[d.0 as usize]);
    }
}
