//! Two small things about the way out of a function.
//!
//! [`peel`]: `count(t) { if (!t) return 0; .. count(t->left) + count(t->right) }`: half of the calls are for nothing, one per leaf of the tree. The test
//! is made before the call too, and the call only when it does not return at once.
//!
//! [`returns`]: a call right before a jump to a block that only returns gets a return of its own: it is a jump then, not a call.
use crate::fwd::Fwd;
use zeus_ir::*;

/// Instructions of the test, calls of the function to itself.
const TEST: usize = 6;
const SITES: usize = 8;

/// What the function returns when its first test says so.
struct Early {
    /// Instructions the test needs, in order; then its condition.
    test: Vec<Val>,
    cond: Val,
    /// The side of the test that returns at once.
    yes: bool,
    value: Option<Val>,
    weight: u16,
}

/// The value returned from block `b` coming from `from`, when it does nothing else. `Some(None)`: returns nothing.
fn only_returns(f: &Func, b: Block, from: Block) -> Option<Option<Val>> {
    let v = f.first_non_phi(b);
    let i = f.inst(v);
    match i.op {
        Op::Ret if i.va().is_none() => Some(None),
        Op::Ret => {
            let x = i.va();
            let own = f.op(x) == Op::Phi && f.block_of(x) == b;
            Some(Some(if own { f.phi_from(x, from)? } else { x }))
        }
        _ => None,
    }
}

fn early(f: &Func) -> Option<Early> {
    let e = f.entry();
    let t = f.term(e);
    let i = *f.inst(t);
    if i.op != Op::CondBr || i.b == i.c {
        return None;
    }
    let out = |b: Block| {
        only_returns(f, b, e).or_else(|| {
            let j = f.inst(f.first(b));
            (j.op == Op::Br).then(|| only_returns(f, Block(j.a), b)).flatten()
        })
    };
    let (yes, value) = match (out(Block(i.b)), out(Block(i.c))) {
        (Some(v), None) => (true, v),
        (None, Some(v)) => (false, v),
        _ => return None,
    };
    // Nothing may happen before the test but what it reads.
    if f.block_insts(e).any(|v| v != t && !(f.op(v).is_pure() || matches!(f.op(v), Op::Alloca | Op::Phi) || plain_load(f, v))) {
        return None;
    }
    let mut need = vec![i.va()];
    need.extend(value);
    let mut test: Vec<Val> = Vec::new();
    while let Some(v) = need.pop() {
        if f.op(v).is_global() || f.op(v) == Op::Param || test.contains(&v) {
            continue;
        }
        if f.block_of(v) != e || matches!(f.op(v), Op::Alloca | Op::Phi) || test.len() == TEST {
            return None;
        }
        test.push(v);
        f.each_operand(v, |o| need.push(o));
    }
    // In the order of the block.
    let test = f.block_insts(e).filter(|v| test.contains(v)).collect();
    Some(Early { test, cond: i.va(), yes, value, weight: i.sub })
}

fn plain_load(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    i.op == Op::Load && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic
}

pub fn peel(ctx: &Ctx, f: &mut Func) -> bool {
    if f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE | FnAttr::COLD | FnAttr::RETURNS_TWICE) || ctx.sym(f.sym).linkage.is_interposable() || f.layout.len() < 3 {
        return false;
    }
    let mut sites: Vec<Val> = Vec::new();
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if matches!(i.op, Op::Call | Op::Invoke) && f.callee_sym(v) == Some(f.sym) && SigId(i.c) == f.sig && !i.flags.has(Fl::MUSTTAIL) {
                sites.push(v);
            }
        }
    }
    if sites.is_empty() || sites.len() > SITES {
        return false;
    }
    let Some(e) = early(f) else { return false };
    let ret = ctx.get_sig(f.sig).ret;
    let mut joins: Vec<(Val, Val, Block, Val, Block)> = Vec::new();
    let mut fwd = Fwd::default();
    for v in sites {
        let b = f.block_of(v);
        let count = f.counts.get(b.ix()).copied();
        // Its own block for the call, and one where both ways meet.
        let (call, join);
        if f.op(v) == Op::Call {
            let next = f.next(v);
            join = f.split_block(next);
            call = f.split_block(v);
            let mut to: Vec<Block> = Vec::new();
            f.each_succ(f.term(join), |s| to.push(s));
            to.into_iter().for_each(|s| f.rename_phi_pred(s, b, join));
            f.push(call, Inst::br(join));
        } else {
            let [normal, unwind] = f.invoke_targets(v);
            call = f.split_block(v);
            join = f.new_block();
            f.push(join, Inst::br(normal));
            f.rename_phi_pred(normal, b, join);
            f.rename_phi_pred(unwind, b, call);
            let mut first = true;
            f.map_succs(v, |s| if std::mem::take(&mut first) { join } else { s });
        }
        let k = f.layout.iter().position(|&x| x == b).unwrap();
        f.layout.splice(k + 1..k + 1, [call, join]);
        if let Some(n) = count {
            f.set_count(call, n);
            f.set_count(join, n);
        }
        // The test with what this call gives.
        let args = f.args(v).to_vec();
        let mut map: Vec<(Val, Val)> = Vec::with_capacity(e.test.len());
        let get = |f: &Func, map: &[(Val, Val)], o: Val| {
            if f.op(o) == Op::Param { args[f.inst(o).a as usize] } else { map.iter().find(|m| m.0 == o).map_or(o, |m| m.1) }
        };
        for &t in &e.test {
            let new = copy_inst(f, t, |f, o| get(f, &map, o));
            let new = f.push(b, new);
            map.push((t, new));
        }
        let c = get(f, &map, e.cond);
        let (yes, no) = if e.yes { (join, call) } else { (call, join) };
        f.push(b, Inst { sub: e.weight, ..Inst::cond_br(c, yes, no) });
        if !ret.is_void() {
            let x = e.value.map(|x| get(f, &map, x)).unwrap();
            let phi = f.phi(ret, &[(x, b), (v, call)]);
            let at = f.first(join);
            let phi = f.insert_before(at, phi);
            fwd.set(v, phi);
            joins.push((phi, x, b, v, call));
        }
    }
    fwd.apply(f);
    // Those phis read the calls themselves.
    for (phi, x, b, v, call) in joins {
        let x = fwd.get(x);
        let ty = f.ty(phi);
        *f.inst_mut(phi) = { f.phi(ty, &[(x, b), (v, call)]) };
    }
    true
}

/// A copy of an instruction, its operands renamed.
fn copy_inst(f: &mut Func, v: Val, mut get: impl FnMut(&Func, Val) -> Val) -> Inst {
    let mut i = *f.inst(v);
    if i.op == Op::Intrin {
        let args: Vec<Val> = f.args(v).to_vec().into_iter().map(|a| get(f, a)).collect();
        i.a = f.add_extra_vals(&args);
        return i;
    }
    let new = f.detached(i);
    let mut from: Vec<Val> = Vec::new();
    f.each_operand(new, |o| from.push(o));
    let to: Vec<Val> = from.iter().map(|&o| get(f, o)).collect();
    let mut n = 0;
    f.map_operands(new, |_| { n += 1; to[n - 1] });
    let i = *f.inst(new);
    *f.inst_mut(new) = Inst::NOP;
    i
}

pub fn returns(f: &mut Func) -> bool {
    let mut changed = false;
    for k in 0..f.layout.len() {
        let b = f.layout[k];
        let t = f.term(b);
        let i = *f.inst(t);
        if i.op != Op::Br || Block(i.a) == b {
            continue;
        }
        let v = f.prev(t);
        if v.is_none() || f.op(v) != Op::Call || !f.inst(v).flags.has(Fl::TAIL) {
            continue;
        }
        let to = Block(i.a);
        let Some(x) = only_returns(f, to, b) else { continue };
        if x.is_some_and(|x| x != v) {
            continue;
        }
        f.remove_phi_pred(to, b, false);
        *f.inst_mut(t) = Inst::ret(x.unwrap_or(Val::NONE));
        changed = true;
    }
    if changed {
        // Blocks nobody jumps to any more.
        let mut used = vec![false; f.blocks.len()];
        used[f.entry().ix()] = true;
        for &b in &f.layout {
            f.each_succ(f.term(b), |s| used[s.ix()] = true);
        }
        f.addr_taken.iter().for_each(|b| used[b.ix()] = true);
        let dead: Vec<Block> = f.layout.iter().copied().filter(|b| !used[b.ix()]).collect();
        for &b in &dead {
            crate::clean::clear_block(f, b);
        }
        f.layout.retain(|b| used[b.ix()]);
    }
    changed
}
