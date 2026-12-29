//! Recursion that is only a loop: a call to the function itself right before it returns jumps back to its start.
use crate::alias::{self, Alias};
use zeus_ir::*;

/// A recursive call whose result is returned, as it is or combined with something else.
struct Site {
    block: Block,
    call: Val,
    /// `result op something`, op being associative: what is left to do goes in an accumulator.
    rest: Option<Val>,
}

pub fn run(ctx: &Ctx, f: &mut Func) -> bool {
    let sig = ctx.get_sig(f.sig);
    if sig.vararg || ctx.sym(f.sym).linkage.is_interposable() || f.personality.is_some() && f.layout.len() > 4000 {
        return false;
    }
    let special = ParamAttr::BYVAL | ParamAttr::SRET | ParamAttr::INREG | ParamAttr::NEST | ParamAttr::SWIFTSELF | ParamAttr::SWIFTERROR;
    if sig.param_attrs.iter().any(|p| p.attrs.any(special)) {
        return false;
    }
    let mut sites: Vec<Site> = Vec::new();
    let mut op = None;
    for &b in &f.layout {
        if let Some(s) = site(ctx, f, b) {
            if let Some(r) = s.rest {
                let o = f.op(r);
                if *op.get_or_insert(o) != o {
                    continue;
                }
            }
            sites.push(s);
        }
    }
    if sites.is_empty() {
        return false;
    }
    // The frame is shared by all the levels: nothing must still point into it.
    let cfg = Cfg::new(f);
    let al = Alias::new(ctx, f, &cfg);
    let mut v = f.first(f.entry());
    let mut frame = false;
    while v.is_some() {
        if f.op(v) == Op::Alloca {
            if al.is_captured(v.0) {
                return false;
            }
            frame = true;
        }
        v = f.next(v);
    }
    for &b in &f.layout[1..] {
        if f.block_insts(b).any(|v| f.op(v) == Op::Alloca) {
            return false;
        }
    }
    if frame {
        for s in &sites {
            if f.args(s.call).iter().any(|&a| f.ty(a).is_ptr() && is_frame(f, &al, a)) {
                return false;
            }
        }
    }

    // A new entry, with the allocas; the old one becomes the head of the loop.
    let old = f.entry();
    let new = f.new_block();
    f.layout.insert(0, new);
    if !f.counts.is_empty() {
        let n = f.entry_count.unwrap_or(0);
        f.set_count(new, n);
    }
    f.push(new, Inst::br(old));
    let end = f.term(new);
    let mut v = f.first(old);
    while v.is_some() {
        let next = f.next(v);
        if f.op(v) == Op::Alloca && !f.inst(v).flags.has(Fl::DYNAMIC) {
            f.move_before(end, v);
        }
        v = next;
    }
    let ret = ctx.get_sig(f.sig).ret;
    let n = f.nparams as usize;
    let first = f.first(old);
    let mut heads = Vec::with_capacity(n);
    for k in 0..n {
        let p = Val(k as u32);
        let mut pairs = vec![(p, new)];
        pairs.extend(sites.iter().map(|s| (f.args(s.call)[k], s.block)));
        let i = f.phi(f.ty(p), &pairs);
        heads.push(f.insert_before(first, i));
    }
    // The accumulator starts as what changes nothing.
    let acc = op.map(|o| {
        let start = match o {
            Op::Mul => crate::fold::int(f, ret, 1),
            Op::And => crate::fold::all_ones(f, ret),
            _ => f.zero(ret),
        };
        let i = f.phi(ret, &[(start, new)]);
        (o, f.insert_before(first, i))
    });
    // Everything reads the phis instead of the parameters.
    for b in 1..f.layout.len() {
        let mut v = f.first(f.layout[b]);
        while v.is_some() {
            let k = heads.iter().position(|&h| h == v);
            let own = f.inst(v).a;
            f.map_operands(v, |o| if (o.0 as usize) < n { heads[o.ix()] } else { o });
            if k.is_some() {
                // The first entry of the phi stays the parameter.
                f.extra[own as usize] = k.unwrap() as u32;
            }
            v = f.next(v);
        }
    }
    let mut accs: Vec<(Val, Block)> = Vec::new();
    for s in &sites {
        let t = f.term(s.block);
        if let Some((_, a)) = acc {
            let x = match s.rest {
                // As the operation names it now.
                Some(r) => {
                    let j = *f.inst(r);
                    let other = if j.va() == s.call { j.vb() } else { j.va() };
                    f.insert_before(t, Inst::bin(j.op, ret, a, other))
                }
                None => a,
            };
            accs.push((x, s.block));
        }
        let mut out = Vec::new();
        f.each_succ(t, |s| out.push(s));
        for x in out {
            f.remove_phi_pred(x, s.block, false);
        }
        *f.inst_mut(t) = Inst::br(old);
        if let Some(r) = s.rest {
            f.remove(r);
        }
        f.remove(s.call);
    }
    if let Some((o, a)) = acc {
        let mut pairs: Vec<(Val, Block)> = f.phi_pairs(a).collect();
        pairs.extend(accs);
        *f.inst_mut(a) = f.phi(ret, &pairs);
        // The other returns finish the work.
        for k in 0..f.layout.len() {
            let t = f.term(f.layout[k]);
            if f.op(t) == Op::Ret {
                let x = f.inst(t).va();
                let r = f.insert_before(t, Inst::bin(o, ret, a, x));
                f.inst_mut(t).a = r.0;
            }
        }
    }
    true
}

fn is_frame(f: &Func, al: &Alias, p: Val) -> bool {
    let r = al.of(f, p).root;
    r >> 31 == 0 && f.op(Val(r)) == Op::Alloca
}

/// Does block `b` end with a call to the function itself, whose result is returned?
fn site(ctx: &Ctx, f: &Func, b: Block) -> Option<Site> {
    let t = f.term(b);
    // What is returned from here.
    let i = f.inst(t);
    let result = match i.op {
        Op::Ret => i.va(),
        Op::Br => {
            // A block that only returns.
            let r = Block(i.a);
            let u = f.term(r);
            if f.op(u) != Op::Ret {
                return None;
            }
            let mut v = f.first(r);
            while v != u {
                if f.op(v) != Op::Phi {
                    return None;
                }
                v = f.next(v);
            }
            let x = f.inst(u).va();
            if x.is_some() && f.op(x) == Op::Phi && f.block_of(x) == r { f.phi_from(x, b)? } else { x }
        }
        _ => return None,
    };
    let mut v = f.prev(t);
    // Something to do with the result.
    let mut rest = None;
    if v.is_some() && result == v && f.ty(v).is_int() {
        let j = f.inst(v);
        if matches!(j.op, Op::Add | Op::Mul | Op::And | Op::Or | Op::Xor) {
            let c = f.prev(v);
            if c.is_some() && f.op(c) == Op::Call {
                if (j.va() == c) != (j.vb() == c) {
                    rest = Some(v);
                    v = c;
                }
            }
        }
    }
    // Lifetime markers may follow the call.
    while v.is_some() && f.op(v) == Op::Intrin && Intrinsic::from(f.inst(v).sub) == Intrinsic::LifetimeEnd {
        v = f.prev(v);
    }
    if v.is_none() || f.op(v) != Op::Call || f.callee_sym(v) != Some(f.sym) {
        return None;
    }
    let c = f.inst(v);
    if c.flags.any(Fl::NOTAIL | Fl::MUSTTAIL) || ctx.get_sig(SigId(c.c)).params != ctx.get_sig(f.sig).params || c.ty != ctx.get_sig(f.sig).ret {
        return None;
    }
    let returned = rest.is_some() || result.is_none() || result == v || matches!(f.op(result), Op::Undef | Op::Poison);
    returned.then_some(Site { block: b, call: v, rest })
}

/// Marks the calls that need nothing of the frame: the code generator can turn them into jumps.
pub fn mark(ctx: &Ctx, f: &mut Func, cfg: &Cfg, al: &Alias) {
    let sig = ctx.get_sig(f.sig);
    if sig.param_attrs.iter().any(|p| p.attrs.has(ParamAttr::BYVAL)) {
        return;
    }
    let mut calls = Vec::new();
    for &b in &cfg.rpo {
        let mut v = f.first(b);
        while v.is_some() {
            let i = f.inst(v);
            match i.op {
                Op::Alloca if al.is_captured(v.0) => return,
                Op::Intrin
                    if matches!(
                        Intrinsic::from(i.sub),
                        Intrinsic::FrameAddress | Intrinsic::AddressOfReturnAddress | Intrinsic::StackSave | Intrinsic::SetJmp
                    ) =>
                {
                    return;
                }
                Op::Call => {
                    if alias::call_attrs(ctx, f, v).has(FnAttr::RETURNS_TWICE) {
                        return;
                    }
                    if !i.flags.any(Fl::NOTAIL | Fl::MUSTTAIL | Fl::TAIL)
                        && !f.args(v).iter().any(|&a| f.ty(a).is_ptr() && is_frame(f, al, a))
                    {
                        calls.push(v);
                    }
                }
                _ => {}
            }
            v = f.next(v);
        }
    }
    for v in calls {
        f.inst_mut(v).flags |= Fl::TAIL;
    }
}
