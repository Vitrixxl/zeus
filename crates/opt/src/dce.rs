//! Removal of everything the program does not need, and exact use counts.
use zeus_ir::*;

/// Removes unused instructions, dead cycles of phis included. `uses` gets the number of uses of each value.
pub fn dce(ctx: &Ctx, f: &mut Func, uses: &mut Vec<u32>, stack: &mut Vec<Val>) -> bool {
    uses.clear();
    uses.resize(f.insts.len(), 0);
    stack.clear();
    let mark = |f: &Func, v: Val, uses: &mut [u32], stack: &mut Vec<Val>| {
        f.each_operand(v, |o| {
            uses[o.ix()] += 1;
            if uses[o.ix()] == 1 && !matches!(f.op(o), Op::Param | Op::IConst | Op::SymAddr) {
                stack.push(o);
            }
        });
    };
    // From what must stay to what it needs.
    let mut removable = 0;
    for i in 0..f.layout.len() {
        let mut v = f.first(f.layout[i]);
        while v.is_some() {
            if removable_call(ctx, f, v) {
                removable += 1;
            } else {
                mark(f, v, uses, stack);
                while let Some(o) = stack.pop() {
                    // An instruction that must stay is a root: it was or will be scanned as such.
                    if f.block_of(o).is_none() || removable_call(ctx, f, o) {
                        mark(f, o, uses, stack);
                    }
                }
            }
            v = f.next(v);
        }
    }
    if removable == 0 {
        return false;
    }
    let mut changed = false;
    for i in 0..f.layout.len() {
        let mut v = f.first(f.layout[i]);
        while v.is_some() {
            let next = f.next(v);
            if uses[v.ix()] == 0 && removable_call(ctx, f, v) {
                f.remove(v);
                changed = true;
            }
            v = next;
        }
    }
    changed
}

/// As [`Func::is_removable`], knowing what the callee is too.
#[inline]
pub fn removable_call(ctx: &Ctx, f: &Func, v: Val) -> bool {
    if f.is_removable(v) {
        return true;
    }
    let i = f.inst(v);
    if i.op != Op::Call {
        return false;
    }
    let a = crate::alias::call_attrs(ctx, f, v);
    a.any(FnAttr::READNONE | FnAttr::READONLY) && a.has(FnAttr::NOUNWIND | FnAttr::WILLRETURN)
}
