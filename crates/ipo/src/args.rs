//! What goes through calls: constants, facts about pointers, arguments and results nobody looks at, pointers better passed as the
//! value they point to. Only touches the signature of functions whose every caller is known.
use crate::attrs::{exact, nonnull};
use crate::calls::{self, CallGraph, trim};
use crate::{Options, copy, par};
use zeus_ir::util::Map;
use zeus_ir::*;
use zeus_opt::fwd::Fwd;

/// A constant, whatever the function: the fields of its instruction.
type Key = (Op, Ty, u32, u32, u32);

#[derive(Copy, Clone, PartialEq, Debug, Default)]
enum Flow {
    /// Never called so far, or undefined: may be anything we like.
    #[default]
    Free,
    Const(Key),
    /// A parameter of the function the call is in.
    Param(u32),
    Other,
}

impl Flow {
    fn meet(self, o: Flow) -> Flow {
        match (self, o) {
            (Flow::Free, x) | (x, Flow::Free) => x,
            (a, b) if a == b => a,
            _ => Flow::Other,
        }
    }
}

/// What a call site knows of one argument.
#[derive(Copy, Clone, Debug)]
struct Arg {
    flow: Flow,
    nonnull: bool,
    align: u8,
    size: u32,
    /// Only this argument leads to the object it points to, but for the caller's own code: 1: a slot of the caller; 2: depends on
    /// the parameter in `flow`.
    private: u8,
}

struct Site {
    call: Val,
    callee: u32,
    args: Vec<Arg>,
    used: bool,
    /// Used, but only to be returned by the function the call is in.
    only_returned: bool,
}

struct Body {
    sites: Vec<Site>,
    ret: Flow,
    /// By parameter: used by something else than calls to functions we may change.
    live: Vec<bool>,
    /// Parameters given to the parameter of another function: (mine, callee, its).
    pass: Vec<(u32, u32, u32)>,
    promote: Vec<Option<Vec<Field>>>,
}

/// A value read through a pointer parameter.
#[derive(Copy, Clone, PartialEq, Debug)]
struct Field {
    off: i32,
    ty: Ty,
    align: u8,
    /// What its type says of its address ([`Alias::tbaa`]), if every read agrees. A read that was conditional and is not any more keeps it: nobody looks at
    /// the value when the condition does not hold.
    tbaa: u32,
}

/// The most values a pointer is replaced by.
const FIELDS: usize = 3;

/// True if something changed.
pub fn run(m: &mut Module, opts: &Options) -> bool {
    let cg = CallGraph::new(m, opts.threads);
    run_with(m, opts, &cg, &mut vec![false; m.funcs.len()])
}

/// The graph no longer describes the module if this returns true. Marks the functions whose code changed.
pub(crate) fn run_with(m: &mut Module, opts: &Options, cg: &CallGraph, touched: &mut [bool]) -> bool {
    let n = m.funcs.len();
    let ctx = &m.ctx;
    // Functions whose callers are all in the list.
    let open: Vec<bool> = (m.funcs.iter().enumerate())
        .map(|(k, f)| {
            let sig = ctx.get_sig(f.sig);
            !cg.escapes[k]
                && cg.ncalls[k] > 0
                && !sig.vararg
                && !f.attrs.any(FnAttr::NAKED | FnAttr::OPTNONE)
                && ctx.sym(f.sym).prefix.len == 0
                && !matches!(sig.cc, CallConv::Other | CallConv::Tail | CallConv::Win64)
        })
        .collect();
    let bodies: Vec<Body> = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, w: &mut Scan| {
        w.run(ctx, f, &cg.sites[k], &open)
    });

    // Constants and facts flow from callers to callees until nothing moves.
    #[derive(Clone, Copy)]
    struct In {
        flow: Flow,
        nonnull: bool,
        align: u8,
        size: u32,
        private: bool,
    }
    let top = In { flow: Flow::Free, nonnull: true, align: 63, size: u32::MAX, private: true };
    let start: Vec<usize> = (m.funcs.iter())
        .scan(0, |at, f| {
            let a = *at;
            *at += f.nparams as usize;
            Some(a)
        })
        .collect();
    let mut ins = vec![top; m.funcs.iter().map(|f| f.nparams as usize).sum()];
    let nothing = In { flow: Flow::Other, nonnull: false, align: 0, size: 0, private: false };
    for (k, f) in m.funcs.iter().enumerate().filter(|f| !open[f.0]) {
        let sig = ctx.get_sig(f.sig);
        for i in 0..f.nparams as usize {
            let p = sig.attr(i);
            ins[start[k] + i] = In {
                nonnull: p.attrs.has(ParamAttr::NONNULL),
                align: p.align,
                size: if p.attrs.has(ParamAttr::BYVAL) { 0 } else { p.size },
                private: p.attrs.has(ParamAttr::NOALIAS),
                ..nothing
            };
        }
    }
    // Callers first: the order in which facts travel.
    let (mut order, _) = cg.bottom_up_order();
    order.reverse();
    for _ in 0..8 {
        let mut moved = false;
        for &f in &order {
            for s in &bodies[f as usize].sites {
                let k = s.callee as usize;
                if !open[k] {
                    continue;
                }
                for (i, a) in s.args.iter().enumerate() {
                    let from = match a.flow {
                        Flow::Param(j) => Some(ins[start[f as usize] + j as usize]),
                        _ => None,
                    };
                    let old = ins[start[k] + i];
                    let new = In {
                        flow: old.flow.meet(match (a.flow, from) {
                            (Flow::Param(j), Some(p)) => {
                                // Its own parameter, unchanged, in a recursive call: says nothing new.
                                if f as usize == k && j as usize == i { Flow::Free } else { p.flow }
                            }
                            (x, _) => x,
                        }),
                        nonnull: old.nonnull && (a.nonnull || from.is_some_and(|p| p.nonnull)),
                        align: old.align.min(a.align.max(from.map_or(0, |p| p.align))),
                        size: old.size.min(a.size.max(from.map_or(0, |p| p.size))),
                        private: old.private && (a.private == 1 || a.private == 2 && from.is_some_and(|p| p.private)),
                    };
                    if new.flow != old.flow
                        || (new.nonnull, new.align, new.size, new.private) != (old.nonnull, old.align, old.size, old.private)
                    {
                        ins[start[k] + i] = new;
                        moved = true;
                    }
                }
            }
        }
        if !moved {
            break;
        }
    }
    // A chain longer than that: only what the last round confirmed is sure. Check once more, and give up on what still moves.
    loop {
        let mut wrong = false;
        for &f in &order {
            for s in bodies[f as usize].sites.iter().filter(|s| open[s.callee as usize]) {
                for (i, a) in s.args.iter().enumerate() {
                    let from = if let Flow::Param(j) = a.flow { Some(ins[start[f as usize] + j as usize]) } else { None };
                    let at = start[s.callee as usize] + i;
                    let own = matches!(a.flow, Flow::Param(j) if f == s.callee && j as usize == i);
                    let flow = from.map_or(a.flow, |p| p.flow);
                    let x = ins[at];
                    let bad = !own && x.flow.meet(flow) != x.flow
                        || x.nonnull && !(a.nonnull || from.is_some_and(|p| p.nonnull))
                        || x.align > a.align.max(from.map_or(0, |p| p.align))
                        || x.size > a.size.max(from.map_or(0, |p| p.size))
                        || x.private && !(a.private == 1 || a.private == 2 && from.is_some_and(|p| p.private));
                    if bad {
                        ins[at] = nothing;
                        wrong = true;
                    }
                }
            }
        }
        if !wrong {
            break;
        }
    }

    // Which parameters and results serve: from what surely does, back through the calls.
    let mut live: Vec<bool> = Vec::with_capacity(ins.len());
    bodies.iter().for_each(|b| live.extend_from_slice(&b.live));
    let mut work: Vec<usize> = Vec::new();
    let mut feeds: Vec<Vec<usize>> = vec![Vec::new(); live.len()];
    for (k, b) in bodies.iter().enumerate() {
        for &(mine, callee, its) in &b.pass {
            feeds[start[callee as usize] + its as usize].push(start[k] + mine as usize);
        }
    }
    for i in 0..live.len() {
        if !matches!(ins[i].flow, Flow::Const(_)) && live[i] {
            work.push(i);
        } else if live[i] {
            // Its uses become the constant.
            live[i] = false;
        }
    }
    while let Some(i) = work.pop() {
        for &j in &feeds[i] {
            if !live[j] && !matches!(ins[j].flow, Flow::Const(_)) {
                live[j] = true;
                work.push(j);
            }
        }
    }
    // Results that callers can do without.
    let rets: Vec<Flow> = (m.funcs.iter().enumerate())
        .map(|(k, f)| {
            let sig = m.ctx.get_sig(f.sig);
            if !exact(m.ctx.sym(f.sym)) || sig.ret.is_void() {
                return Flow::Other;
            }
            match bodies[k].ret {
                Flow::Param(j) => match ins[start[k] + j as usize].flow {
                    c @ Flow::Const(_) if open[k] => c,
                    _ if sig.params[j as usize] == sig.ret && !sig.attr(j as usize).attrs.has(ParamAttr::BYVAL) => Flow::Param(j),
                    _ => Flow::Other,
                },
                Flow::Const(c) => Flow::Const(c),
                _ => Flow::Other,
            }
        })
        .collect();
    let mut ret_live = vec![false; n];
    let mut ret_work: Vec<u32> = Vec::new();
    for k in 0..n {
        if !open[k] {
            ret_live[k] = true;
            ret_work.push(k as u32);
        }
    }
    for s in bodies.iter().flat_map(|b| &b.sites) {
        if s.used && !s.only_returned && rets[s.callee as usize] == Flow::Other && !std::mem::replace(&mut ret_live[s.callee as usize], true) {
            ret_work.push(s.callee);
        }
    }
    while let Some(k) = ret_work.pop() {
        for s in &bodies[k as usize].sites {
            if s.only_returned && rets[s.callee as usize] == Flow::Other && !std::mem::replace(&mut ret_live[s.callee as usize], true) {
                ret_work.push(s.callee);
            }
        }
    }

    // New signatures.
    let mut plans: Vec<Option<Plan>> = Vec::with_capacity(n);
    let mut any = false;
    for k in 0..n {
        let f = &m.funcs[k];
        let sig = m.ctx.get_sig(f.sig).clone();
        let mut plan = Plan { ret: rets[k], ..Default::default() };
        if open[k] {
            let mut new = Sig { params: Box::default(), param_attrs: Box::default(), ..sig.clone() };
            let (mut types, mut attrs) = (Vec::new(), Vec::new());
            let mut room = 6 - sig.params.iter().filter(|t| t.is_int_or_ptr()).count().min(6);
            let mut changed = false;
            for i in 0..f.nparams as usize {
                let x = ins[start[k] + i];
                let old = sig.attr(i);
                let abi = old.attrs.any(ParamAttr::BYVAL | ParamAttr::SRET | ParamAttr::INREG | ParamAttr::NEST | ParamAttr::SWIFTSELF | ParamAttr::SWIFTERROR);
                if let Flow::Const(c) = x.flow
                    && !abi
                {
                    plan.consts.push((i as u32, c));
                    plan.addresses |= sig.params[i].is_ptr();
                }
                if !live[start[k] + i] && !old.attrs.any(ParamAttr::INREG | ParamAttr::NEST | ParamAttr::SWIFTSELF | ParamAttr::SWIFTERROR | ParamAttr::BYVAL | ParamAttr::SRET) {
                    plan.params.push(To::Gone);
                    changed = true;
                    continue;
                }
                if let Some(fields) = &bodies[k].promote[i]
                    && !abi
                    && fields.len() <= 1 + room
                    && fields.iter().all(|f| f.off == 0 && fields.len() == 1 || x.size as i64 >= f.off as i64 + f.ty.store_bytes() as i64)
                {
                    room -= fields.len() - 1;
                    plan.params.push(To::Fields(fields.clone()));
                    for f in fields {
                        types.push(f.ty);
                        attrs.push(Param::default());
                    }
                    changed = true;
                    continue;
                }
                let mut p = old;
                if sig.params[i].is_ptr() && !abi {
                    if x.nonnull {
                        p.attrs |= ParamAttr::NONNULL;
                    }
                    if x.private {
                        p.attrs |= ParamAttr::NOALIAS;
                    }
                    p.align = p.align.max(if x.align == 63 { 0 } else { x.align });
                    p.size = p.size.max(if x.size == u32::MAX { 0 } else { x.size });
                }
                changed |= p != old;
                plan.params.push(To::Same);
                types.push(sig.params[i]);
                attrs.push(p);
            }
            if !ret_live[k] && !sig.ret.is_void() {
                plan.void = true;
                new.ret = Ty::VOID;
                new.ret_attr = Param::default();
                attrs.iter_mut().for_each(|p| p.attrs = p.attrs.without(ParamAttr::RETURNED));
                changed = true;
            }
            if changed {
                (new.params, new.param_attrs) = (types.into(), trim(attrs));
                plan.sig = Some(m.ctx.sig(new));
            }
        }
        let useful = plan.sig.is_some() || !plan.consts.is_empty() || plan.ret != Flow::Other;
        any |= useful;
        plans.push(useful.then_some(plan));
    }
    if !any {
        return false;
    }
    let ctx = &m.ctx;
    let changed = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, w: &mut Rewrite| {
        w.run(ctx, f, plans[k].as_ref(), &bodies[k].sites, &plans)
    });
    for (k, p) in plans.iter().enumerate() {
        if p.as_ref().is_some_and(|p| p.addresses) {
            let f = &mut m.funcs[k];
            f.attrs = f.attrs.without(FnAttr::ARGMEMONLY);
            if let SymKind::Func { attrs, .. } = &mut m.ctx.syms[f.sym.0 as usize].kind {
                *attrs = attrs.without(FnAttr::ARGMEMONLY);
            }
        }
        if let Some(sig) = p.as_ref().and_then(|p| p.sig) {
            let s = m.funcs[k].sym;
            m.funcs[k].sig = sig;
            if let SymKind::Func { sig: old, .. } = &mut m.ctx.syms[s.0 as usize].kind {
                *old = sig;
            }
        }
    }
    touched.iter_mut().zip(&changed).for_each(|(t, c)| *t |= c);
    let changed = changed.into_iter().any(|c| c);
    if changed {
        calls::refresh(m, opts.threads);
    }
    changed
}

#[derive(Clone, Debug)]
enum To {
    Same,
    Gone,
    Fields(Vec<Field>),
}

/// What happens to a function and to the calls to it.
#[derive(Default, Debug)]
struct Plan {
    /// Parameters that always hold a constant.
    consts: Vec<(u32, Key)>,
    params: Vec<To>,
    void: bool,
    /// The result, when it is a constant or one of the arguments.
    ret: Flow,
    sig: Option<SigId>,
    /// An address that was an argument is now in the body: it no longer touches memory only through its arguments.
    addresses: bool,
}

fn flow_of(f: &Func, v: Val) -> Flow {
    let i = f.inst(v);
    match i.op {
        Op::Param => Flow::Param(i.a),
        Op::Undef | Op::Poison => Flow::Free,
        Op::IConst | Op::FConst | Op::Zero | Op::SymAddr => Flow::Const((i.op, i.ty, i.a, i.b, i.c)),
        _ => Flow::Other,
    }
}

fn materialize(f: &mut Func, k: Key) -> Val {
    let i = Inst::new(k.0, k.1, k.2, k.3, k.4);
    match k.0 {
        Op::IConst => f.iconst(k.1, i.imm()),
        Op::FConst => f.fconst(k.1, i.imm()),
        Op::Zero => f.zero(k.1),
        _ => f.sym_addr(Sym(k.2), i.sym_off()),
    }
}

#[derive(Default)]
struct Scan {
    /// Slots and pointer parameters in use, and whether their address goes anywhere but to loads, stores and calls that do not
    /// keep it: then something else may lead to the same object.
    out: Map<Val, bool>,
}

impl Scan {
    fn run(&mut self, ctx: &Ctx, f: &Func, sites: &[calls::Site], open: &[bool]) -> Body {
        let sig = ctx.get_sig(f.sig);
        let n = f.nparams as usize;
        let mut live = vec![false; n];
        let mut pass = Vec::new();
        self.slots(ctx, f);

        // Uses of parameters and of the results of calls.
        const UNUSED: u8 = 0;
        const RETURNED: u8 = 1;
        const USED: u8 = 2;
        let mut result: Map<Val, u8> = sites.iter().map(|s| (s.call, UNUSED)).collect();
        let mut ret = Flow::Free;
        let mut next = 0;
        for &b in &f.layout {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                // Sites come in layout order.
                let site = sites.get(next).filter(|s| s.call == v).copied();
                next += site.is_some() as usize;
                let mut slot = 0u32;
                f.each_operand(v, |o| {
                    slot += 1;
                    match f.op(o) {
                        Op::Param => match site {
                            Some(s) if slot >= 2 && open[s.callee as usize] => pass.push((f.inst(o).a, s.callee, slot - 2)),
                            _ => live[f.inst(o).a as usize] = true,
                        },
                        Op::Call | Op::Invoke => {
                            if let Some(r) = result.get_mut(&o) {
                                *r = (*r).max(if i.op == Op::Ret { RETURNED } else { USED });
                            }
                        }
                        _ => {}
                    }
                });
                if i.op == Op::Ret && i.va().is_some() {
                    ret = ret.meet(flow_of(f, i.va()));
                }
            }
        }
        if sig.ret.is_void() || ret == Flow::Free {
            ret = Flow::Other;
        }
        let args = |s: &calls::Site| -> Vec<Arg> {
            let call_sig = ctx.get_sig(SigId(f.inst(s.call).c));
            let args = f.args(s.call);
            (0..args.len()).map(|k| self.arg(ctx, f, sig, args, call_sig.attr(k), k)).collect()
        };
        let sites = (sites.iter())
            .map(|s| {
                let how = result[&s.call];
                Site { call: s.call, callee: s.callee, args: args(s), used: how != UNUSED, only_returned: how == RETURNED }
            })
            .collect();
        let promote = if n > 0 && sig.params.iter().any(|t| t.is_ptr()) { promotable(f, sig, &live, &pass) } else { vec![None; n] };
        Body { sites, ret, live, pass, promote }
    }

    /// Follows the address of each slot, and each pointer received.
    fn slots(&mut self, ctx: &Ctx, f: &Func) {
        self.out.clear();
        let sig = ctx.get_sig(f.sig);
        if !f.block_insts(f.entry()).any(|v| f.op(v) == Op::Alloca) && !sig.params.iter().any(|t| t.is_ptr()) {
            return;
        }
        // Uses may come before definitions in the layout: GEP chains are walked up from each use instead.
        for &b in &f.layout {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                let mut slot = 0;
                f.each_operand(v, |o| {
                    slot += 1;
                    if !matches!(f.op(o), Op::Alloca | Op::Gep | Op::Param) || i.op == Op::Gep && slot == 1 || !f.ty(o).is_ptr() {
                        return;
                    }
                    let Some(s) = object(f, o) else { return };
                    let safe = match i.op {
                        Op::Load => true,
                        Op::Store => slot == 2,
                        Op::MemCpy | Op::MemMove | Op::MemSet => true,
                        Op::ICmp => true,
                        Op::Intrin => matches!(
                            Intrinsic::from(i.sub),
                            Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::Assume | Intrinsic::Prefetch
                        ),
                        Op::Call | Op::Invoke => {
                            slot >= 2
                                && ctx.get_sig(SigId(i.c)).attr(slot - 2).attrs.any(ParamAttr::NOCAPTURE | ParamAttr::BYVAL)
                        }
                        _ => false,
                    };
                    *self.out.entry(s).or_insert(false) |= !safe;
                });
            }
        }
    }

    fn arg(&self, ctx: &Ctx, f: &Func, sig: &Sig, args: &[Val], at: Param, k: usize) -> Arg {
        let a = args[k];
        let mut r = Arg { flow: flow_of(f, a), nonnull: false, align: 0, size: 0, private: 0 };
        if !f.ty(a).is_ptr() {
            return r;
        }
        if r.flow == Flow::Free {
            // Undefined: any pointer will do.
            return Arg { nonnull: false, ..r };
        }
        r.nonnull = at.attrs.has(ParamAttr::NONNULL) || nonnull(ctx, f, sig, a, 4);
        if !at.attrs.has(ParamAttr::BYVAL) {
            (r.align, r.size) = (at.align, at.size);
        }
        let (mut p, mut off) = (a, 0i64);
        for _ in 0..8 {
            match f.inst(p) {
                i if i.op == Op::Gep && i.vb().is_none() => {
                    off += i.disp() as i64;
                    p = i.va();
                }
                _ => break,
            }
        }
        let i = f.inst(p);
        let (size, align) = match i.op {
            Op::Alloca if !i.flags.has(Fl::DYNAMIC) => (i.a as u64, i.sub as u8),
            Op::SymAddr => {
                off += i.sym_off();
                match ctx.sym(Sym(i.a)) {
                    s if matches!(s.linkage, Linkage::ExternWeak | Linkage::Common) || s.linkage.is_interposable() => (0, 0),
                    Symbol { kind: SymKind::Data { size, init, .. }, align, .. } => (if *init == Init::Extern { 0 } else { *size }, *align),
                    _ => (0, 0),
                }
            }
            Op::Param => {
                let q = sig.attr(i.a as usize);
                (q.size as u64, q.align)
            }
            _ => (0, 0),
        };
        if off >= 0 {
            r.size = r.size.max(size.saturating_sub(off as u64).min(1 << 30) as u32);
            let off_align = if off == 0 { 63 } else { off.trailing_zeros() as u8 };
            r.align = r.align.max(align.min(off_align));
        }
        let alone = |same: &dyn Fn(Val) -> bool| args.iter().enumerate().all(|(j, &x)| j == k || !f.ty(x).is_ptr() || !same(x));
        r.private = if let Some(s) = slot_of(f, a) {
            // Pointers with several origins may lead to it too: they would have made it escape.
            (self.out.get(&s) == Some(&false) && alone(&|x| slot_of(f, x) == Some(s))) as u8
        } else if let Flow::Param(j) = r.flow {
            let kept = !sig.attr(j as usize).attrs.has(ParamAttr::NOCAPTURE) || self.out.get(&a) != Some(&false);
            // Any other pointer argument that is not a slot might come from the same parameter.
            if !kept && alone(&|x| object(f, x).map_or(!matches!(f.op(x), Op::SymAddr | Op::IConst), |o| o == a)) {
                2
            } else {
                0
            }
        } else {
            0
        };
        r
    }
}

/// The slot or the parameter a pointer is computed from by GEPs alone.
fn object(f: &Func, mut p: Val) -> Option<Val> {
    while f.op(p) == Op::Gep {
        p = f.inst(p).va();
    }
    matches!(f.op(p), Op::Alloca | Op::Param).then_some(p)
}

fn slot_of(f: &Func, p: Val) -> Option<Val> {
    object(f, p).filter(|&p| f.op(p) == Op::Alloca)
}

/// Pointer parameters that only serve to read a few values nothing can have changed since the call.
fn promotable(f: &Func, sig: &Sig, live: &[bool], pass: &[(u32, u32, u32)]) -> Vec<Option<Vec<Field>>> {
    let n = f.nparams as usize;
    let mut out: Vec<Option<Vec<Field>>> = (0..n)
        .map(|i| {
            let ok = sig.params[i].is_ptr() && live[i] && !sig.attr(i).attrs.any(ParamAttr::BYVAL | ParamAttr::SRET);
            ok.then(Vec::new)
        })
        .collect();
    for p in pass {
        out[p.0 as usize] = None;
    }
    if out.iter().all(|o| o.is_none()) {
        return out;
    }
    let base = |p: Val| {
        let (mut p, mut off) = (p, 0i64);
        while f.op(p) == Op::Gep && f.inst(p).vb().is_none() {
            off += f.inst(p).disp() as i64;
            p = f.inst(p).va();
        }
        (f.op(p) == Op::Param).then(|| (f.inst(p).a as usize, off))
    };
    // Is this read done whatever happens, before anything that writes?
    let mut always = true;
    let mut clean = true;
    let writes = |v: Val| match f.op(v) {
        Op::Store | Op::MemCpy | Op::MemMove | Op::MemSet | Op::CmpXchg | Op::AtomicRmw | Op::Fence | Op::VaArg => true,
        Op::Call | Op::Invoke | Op::Asm => {
            let own = f.inst(v).call_attrs();
            !own.any(FnAttr::READNONE | FnAttr::READONLY)
        }
        Op::Intrin => {
            use Intrinsic::*;
            let i = Intrinsic::from(f.inst(v).sub);
            !i.is_removable() && !matches!(i, LifetimeStart | LifetimeEnd | Assume | NoAliasScope | Prefetch)
        }
        _ => false,
    };
    let pure_body = !f.layout.iter().any(|&b| f.block_insts(b).any(writes));
    // Reads that are always done: those of the entry block, before a call that may not come back.
    let mut sure: Vec<(usize, i64, u32)> = Vec::new();
    for (n, &b) in f.layout.iter().enumerate() {
        always &= n == 0;
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if i.op == Op::Load
                && let Some((p, off)) = base(i.va())
            {
                let fields = &mut out[p];
                // More than 128 bits go in one register with AVX and in two without: caller and callee may not agree.
                let good = (pure_body || clean) && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic && i.ty.bits() <= 128;
                match (fields.as_mut(), i32::try_from(off)) {
                    (Some(l), Ok(off)) if good && (0..4096).contains(&off) => {
                        if always {
                            sure.push((p, off as i64, i.ty.store_bytes()));
                        }
                        let tbaa = if i.c == 0 { 0 } else { f.alias[i.c as usize - 1].tbaa };
                        let new = Field { off, ty: i.ty, align: i.mem().align, tbaa };
                        match l.iter().position(|x| x.off == off) {
                            Some(k) if l[k].ty == i.ty => {
                                l[k].align = l[k].align.min(new.align);
                                l[k].tbaa = if l[k].tbaa == tbaa { tbaa } else { 0 };
                            }
                            None if l.len() < FIELDS && l.iter().all(|x| apart(x, &new)) => l.push(new),
                            _ => *fields = None,
                        }
                    }
                    _ => *fields = None,
                }
                continue;
            }
            f.each_operand(v, |o| {
                let is_base = i.op == Op::Gep && i.vb().is_none() && o == i.va();
                if !is_base && let Some((p, _)) = base(o) {
                    out[p] = None;
                }
            });
            if matches!(i.op, Op::Call | Op::Invoke | Op::Asm) && !i.call_attrs().has(FnAttr::NOUNWIND | FnAttr::WILLRETURN) {
                always = false;
            }
            clean &= !writes(v);
        }
        // Only the entry block comes before everything else.
        clean = false;
    }
    for (p, l) in out.iter_mut().enumerate() {
        if let Some(fields) = l {
            // Offsets other than 0, or several fields, are checked against the size known by callers; a lone read at 0 must be sure.
            let lone = fields.len() == 1 && fields[0].off == 0;
            if fields.is_empty() || lone && !sure.iter().any(|s| s.0 == p && s.1 == 0) && sig.attr(p).size < fields[0].ty.store_bytes() {
                *l = None;
            }
        }
    }
    out
}

fn apart(a: &Field, b: &Field) -> bool {
    a.off + a.ty.store_bytes() as i32 <= b.off || b.off + b.ty.store_bytes() as i32 <= a.off
}

#[derive(Default)]
struct Rewrite {
    fwd: Fwd,
}

impl Rewrite {
    fn run(&mut self, ctx: &Ctx, f: &mut Func, plan: Option<&Plan>, sites: &[Site], plans: &[Option<Plan>]) -> bool {
        self.fwd.reset();
        let mut changed = false;
        // The calls first, while parameters have their old names.
        for s in sites {
            let Some(p) = &plans[s.callee as usize] else { continue };
            if p.addresses {
                f.inst_mut(s.call).sub &= !(FnAttr::ARGMEMONLY.0 as u16);
            }
            let i = *f.inst(s.call);
            if !i.ty.is_void() && s.used {
                let new = match p.ret {
                    Flow::Const(k) => Some(materialize(f, k)),
                    // Same type, checked with `rets`; the argument may be a call whose own result just went away.
                    Flow::Param(j) => Some(f.args(s.call)[j as usize]),
                    _ => None,
                };
                if let Some(new) = new
                    && new != s.call
                {
                    self.fwd.set(s.call, new);
                    changed = true;
                }
            }
            let Some(sig) = p.sig else { continue };
            changed = true;
            let args = f.args(s.call).to_vec();
            let mut run = vec![f.callee(s.call).0];
            for (a, to) in args.iter().zip(&p.params) {
                match to {
                    To::Gone => {}
                    To::Same => run.push(a.0),
                    To::Fields(fields) => {
                        for x in fields {
                            let at = if x.off == 0 { *a } else { f.insert_before(s.call, Inst::offset(*a, x.off)) };
                            let v = f.insert_before(s.call, Inst::load(x.ty, at, Mem::plain(x.align)));
                            if x.tbaa != 0 {
                                let known = Alias { tbaa: x.tbaa, ..Alias::default() };
                                let last = f.alias.len();
                                let n = (last.saturating_sub(32)..last).find(|&n| f.alias[n] == known).unwrap_or(last);
                                if n == last {
                                    f.alias.push(known);
                                }
                                f.inst_mut(v).c = n as u32 + 1;
                            }
                            run.push(v.0);
                        }
                    }
                }
            }
            let nargs = run.len() as u32 - 1;
            if i.op == Op::Invoke {
                run.extend(f.invoke_targets(s.call).map(|b| b.0));
            }
            let a = f.add_extra(&run);
            let new = f.inst_mut(s.call);
            (new.a, new.b, new.c) = (a, nargs, sig.0);
            if p.void {
                new.ty = Ty::VOID;
            }
        }
        if let Some(p) = plan {
            for &(i, k) in &p.consts {
                let c = materialize(f, k);
                self.fwd.set(Val(i), c);
                changed = true;
            }
            if let Some(sig) = p.sig {
                changed = true;
                self.params(ctx, f, p, sig);
            }
        }
        if changed {
            self.fwd.apply(f);
        }
        changed
    }

    /// Gives the function its new parameters.
    fn params(&mut self, ctx: &Ctx, f: &mut Func, p: &Plan, sig: SigId) {
        if p.void {
            for n in 0..f.layout.len() {
                let t = f.term(f.layout[n]);
                if f.op(t) == Op::Ret {
                    f.inst_mut(t).a = Val::NONE.0;
                }
            }
        }
        if p.params.iter().all(|t| matches!(t, To::Same)) {
            return;
        }
        // Stand-ins for the new parameters while the old ones are still there: (stand-in, its place).
        let mut names: Vec<(Val, Val)> = Vec::new();
        let mut gone: Vec<Val> = Vec::new();
        let mut fields: Vec<(Val, i32, Val)> = Vec::new();
        let mut k = 0;
        for (i, to) in p.params.iter().enumerate() {
            let old = Val(i as u32);
            match to {
                To::Same => {
                    names.push((old, Val(k)));
                    k += 1;
                }
                To::Gone => gone.push(old),
                To::Fields(l) => {
                    gone.push(old);
                    for x in l {
                        let v = f.detached(Inst::new(Op::Param, x.ty, k, 0, 0));
                        fields.push((old, x.off, v));
                        names.push((v, Val(k)));
                        k += 1;
                    }
                }
            }
        }
        if !fields.is_empty() {
            for n in 0..f.layout.len() {
                let mut v = f.first(f.layout[n]);
                while v.is_some() {
                    let next = f.next(v);
                    if f.op(v) == Op::Load {
                        let (mut q, mut off) = (f.inst(v).va(), 0);
                        while f.op(q) == Op::Gep && f.inst(q).vb().is_none() {
                            off += f.inst(q).disp();
                            q = f.inst(q).va();
                        }
                        if let Some(x) = fields.iter().find(|x| x.0 == q && x.1 == off) {
                            self.fwd.set(v, x.2);
                            f.remove(v);
                        }
                    }
                    v = next;
                }
            }
        }
        self.fwd.apply(f);
        self.fwd.reset();
        copy::rebuild(ctx, f, sig, |f, old, map| {
            for &(from, to) in &names {
                map[from.ix()] = to;
            }
            // Only computations nobody reads still use them.
            for &v in &gone {
                map[v.ix()] = f.poison(old.ty(v));
            }
        });
    }
}
