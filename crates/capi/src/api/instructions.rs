//! Core.h: reading and changing instructions.
use super::*;
use crate::consts;
use crate::module;

fn cases(v: &V) -> &[V] {
    match &v.x {
        X::Cases(c) => c,
        _ => &[],
    }
}
/// LLVMAtomicOrdering to and from our byte: the same numbers.
fn with_fmf(v: V) -> bool {
    v.is_inst()
        && (matches!(v.op, op::FNEG | op::FCMP | op::FPTRUNC | op::FPEXT) || op::is_float_bin(v.op)
            || matches!(v.op, op::PHI | op::SELECT | op::CALL) && {
                let mut t = v.ty;
                while t.kind == tk::ARRAY {
                    t = t.subs[0];
                }
                t.scalar().is_float() || t.kind == tk::STRUCT && !t.subs.is_empty() && t.subs.iter().all(|s| s.scalar().is_float() && *s == t.subs[0])
            }
            || matches!(v.op, op::UITOFP | op::SITOFP))
}

capi! {
    fn LLVMGetInstructionParent(i: V) -> V { i.parent }
    fn LLVMGetNextInstruction(i: V) -> V { i.next }
    fn LLVMGetPreviousInstruction(i: V) -> V { i.prev }
    fn LLVMInstructionRemoveFromParent(i: V) { i.unlink_inst(); }
    fn LLVMInstructionEraseFromParent(i: V) { i.erase_inst(); }
    fn LLVMDeleteInstruction(i: V) { i.erase_inst(); }
    fn LLVMGetInstructionOpcode(i: V) -> c_int { if i.is_inst() { i.op as c_int } else { 0 } }
    fn LLVMGetICmpPredicate(i: V) -> c_int { if i.op == op::ICMP { i.pred as c_int } else { 0 } }
    fn LLVMGetICmpSameSign(i: V) -> Bool { i.has(fl::SAMESIGN) as Bool }
    fn LLVMSetICmpSameSign(mut i: V, on: Bool) { i.set(fl::SAMESIGN, on != 0); }
    fn LLVMGetFCmpPredicate(i: V) -> c_int { if i.op == op::FCMP { i.pred as c_int } else { 0 } }
    fn LLVMInstructionClone(i: V) -> V {
        if !i.is_inst() {
            return V::NULL;
        }
        let ops: Vec<V> = i.operands().collect();
        let mut n = module::clone_with(i, &ops);
        n.num = i.num;
        n
    }

    // ---- calls ----
    fn LLVMGetNumArgOperands(i: V) -> c_uint {
        if matches!(i.op, op::CATCHPAD | op::CLEANUPPAD) { i.nops - 1 } else { i.nargs() }
    }
    fn LLVMSetInstructionCallConv(mut i: V, cc: c_uint) { i.call_mut().cc = cc; }
    fn LLVMGetInstructionCallConv(i: V) -> c_uint { i.call().cc }
    fn LLVMGetCalledFunctionType(i: V) -> T { i.call().fty.unwrap_or(T::NULL) }
    fn LLVMGetCalledValue(i: V) -> V { i.callee() }
    fn LLVMGetNumOperandBundles(i: V) -> c_uint { i.call().bundles.len() as c_uint }
    fn LLVMGetOperandBundleAtIndex(i: V, n: c_uint) -> *mut Bundle {
        let (tag, a, b) = &i.call().bundles[n as usize];
        Box::into_raw(Box::new(Bundle { tag: Name::new(tag), args: (*a..*b).map(|k| i.operand(k)).collect() }))
    }
    fn LLVMIsTailCall(i: V) -> Bool { matches!(i.flags >> fl::TAIL_SHIFT & 3, 1 | 2) as Bool }
    fn LLVMSetTailCall(i: V, on: Bool) { LLVMSetTailCallKind(i, (on != 0) as c_int); }
    fn LLVMGetTailCallKind(i: V) -> c_int { (i.flags >> fl::TAIL_SHIFT & 3) as c_int }
    fn LLVMSetTailCallKind(mut i: V, k: c_int) { i.flags = i.flags & !(3 << fl::TAIL_SHIFT) | (k as u32 & 3) << fl::TAIL_SHIFT; }

    fn LLVMCreateOperandBundle(tag: *const c_char, len: usize, args: *const V, n: c_uint) -> *mut Bundle {
        Box::into_raw(Box::new(Bundle { tag: Name::new(bytes(tag, len)), args: list(args, n as usize).to_vec() }))
    }
    fn LLVMDisposeOperandBundle(b: *mut Bundle) { drop(unsafe { Box::from_raw(b) }); }
    fn LLVMGetOperandBundleTag(b: *mut Bundle, len: *mut usize) -> *const c_char { name_out(unsafe { &(*b).tag }, len) }
    fn LLVMGetNumOperandBundleArgs(b: *mut Bundle) -> c_uint { unsafe { (&(*b).args).len() as c_uint } }
    fn LLVMGetOperandBundleArgAtIndex(b: *mut Bundle, i: c_uint) -> V { unsafe { (&(*b).args)[i as usize] } }

    // ---- terminators ----
    fn LLVMGetNormalDest(i: V) -> V { i.succ(0) }
    fn LLVMGetUnwindDest(i: V) -> V {
        match i.op {
            op::CLEANUPRET => if i.nops > 1 { i.operand(1) } else { V::NULL },
            op::CATCHSWITCH => if i.num != 0 { i.operand(1) } else { V::NULL },
            _ => i.succ(1),
        }
    }
    fn LLVMSetNormalDest(i: V, b: V) { i.set_op(i.succ_op(0), b); }
    fn LLVMSetUnwindDest(i: V, b: V) {
        match i.op {
            op::CLEANUPRET | op::CATCHSWITCH => i.set_op(1, b),
            _ => i.set_op(i.succ_op(1), b),
        }
    }
    fn LLVMGetCallBrDefaultDest(i: V) -> V { i.succ(0) }
    fn LLVMGetCallBrNumIndirectDests(i: V) -> c_uint { i.call().indirect }
    fn LLVMGetCallBrIndirectDest(i: V, n: c_uint) -> V { i.succ(n + 1) }
    fn LLVMGetNumSuccessors(i: V) -> c_uint { i.nsuccs() }
    fn LLVMGetSuccessor(i: V, n: c_uint) -> V { i.succ(n) }
    fn LLVMSetSuccessor(i: V, n: c_uint, b: V) { i.set_op(i.succ_op(n), b); }
    fn LLVMIsConditional(i: V) -> Bool { (i.op == op::CONDBR) as Bool }
    fn LLVMGetCondition(i: V) -> V { i.operand(0) }
    fn LLVMSetCondition(i: V, c: V) { i.set_op(0, c); }
    fn LLVMGetSwitchDefaultDest(i: V) -> V { i.operand(1) }
    fn LLVMGetSwitchCaseValue(i: V, n: c_uint) -> V { cases(&i)[n as usize - 1] }
    fn LLVMSetSwitchCaseValue(mut i: V, n: c_uint, v: V) {
        if let X::Cases(c) = &mut i.x {
            c[n as usize - 1] = v;
        }
    }
    fn LLVMAddCase(mut i: V, v: V, b: V) {
        i.push_op(b);
        if let X::Cases(c) = &mut i.x {
            c.push(v);
        }
    }
    fn LLVMAddDestination(i: V, b: V) { i.push_op(b); }

    // ---- exceptions ----
    fn LLVMGetNumClauses(i: V) -> c_uint { i.nops }
    fn LLVMGetClause(i: V, n: c_uint) -> V { i.operand(n) }
    fn LLVMAddClause(i: V, v: V) { i.push_op(v); }
    fn LLVMIsCleanup(i: V) -> Bool { i.has(fl::CLEANUP) as Bool }
    fn LLVMSetCleanup(mut i: V, on: Bool) { i.set(fl::CLEANUP, on != 0); }
    fn LLVMAddHandler(i: V, b: V) { i.push_op(b); }
    fn LLVMGetNumHandlers(i: V) -> c_uint { i.nops - 1 - i.num }
    fn LLVMGetHandlers(i: V, out: *mut V) { put_all(out, i.operands().skip(1 + i.num as usize)); }
    fn LLVMGetArgOperand(i: V, n: c_uint) -> V { i.operand(n) }
    fn LLVMSetArgOperand(i: V, n: c_uint, v: V) { i.set_op(n, v); }
    fn LLVMGetParentCatchSwitch(i: V) -> V { i.operand(i.nops - 1) }
    fn LLVMSetParentCatchSwitch(i: V, s: V) { i.set_op(i.nops - 1, s); }

    // ---- memory ----
    fn LLVMGetAllocatedType(i: V) -> T { i.elem_ty() }
    fn LLVMIsInBounds(i: V) -> Bool { i.has(fl::INBOUNDS) as Bool }
    fn LLVMSetIsInBounds(mut i: V, on: Bool) {
        i.set(if on != 0 { fl::INBOUNDS | fl::NUSW } else { fl::INBOUNDS }, on != 0);
    }
    fn LLVMGetGEPSourceElementType(i: V) -> T { i.elem_ty() }
    fn LLVMGEPGetNoWrapFlags(i: V) -> c_uint { values::from_gep_flags(i) }
    fn LLVMGEPSetNoWrapFlags(mut i: V, f: c_uint) {
        i.flags = i.flags & !(fl::INBOUNDS | fl::NUSW | fl::NUW) | values::to_gep_flags(f);
    }
    fn LLVMGetVolatile(i: V) -> Bool { i.has(fl::VOLATILE) as Bool }
    fn LLVMSetVolatile(mut i: V, on: Bool) { i.set(fl::VOLATILE, on != 0); }
    fn LLVMGetWeak(i: V) -> Bool { i.has(fl::WEAK) as Bool }
    fn LLVMSetWeak(mut i: V, on: Bool) { i.set(fl::WEAK, on != 0); }
    fn LLVMGetOrdering(i: V) -> c_int { i.order as c_int }
    fn LLVMSetOrdering(mut i: V, o: c_int) { i.order = o as u8; }
    fn LLVMGetAtomicRMWBinOp(i: V) -> c_int { i.pred as c_int }
    fn LLVMSetAtomicRMWBinOp(mut i: V, o: c_int) { i.pred = o as u8; }
    fn LLVMIsAtomicSingleThread(i: V) -> Bool { (i.scope == 0) as Bool }
    fn LLVMSetAtomicSingleThread(mut i: V, on: Bool) { i.scope = (on == 0) as u8; }
    fn LLVMIsAtomic(i: V) -> Bool {
        (matches!(i.op, op::CMPXCHG | op::ATOMICRMW | op::FENCE) || matches!(i.op, op::LOAD | op::STORE) && i.order != 0) as Bool
    }
    fn LLVMGetAtomicSyncScopeID(i: V) -> c_uint { i.scope as c_uint }
    fn LLVMSetAtomicSyncScopeID(mut i: V, s: c_uint) { i.scope = s as u8; }
    fn LLVMGetCmpXchgSuccessOrdering(i: V) -> c_int { i.order as c_int }
    fn LLVMSetCmpXchgSuccessOrdering(mut i: V, o: c_int) { i.order = o as u8; }
    fn LLVMGetCmpXchgFailureOrdering(i: V) -> c_int { i.order2 as c_int }
    fn LLVMSetCmpXchgFailureOrdering(mut i: V, o: c_int) { i.order2 = o as u8; }

    // ---- phis, aggregates, vectors ----
    fn LLVMAddIncoming(mut p: V, vals: *const V, blocks: *const V, n: c_uint) {
        for (&v, &b) in list(vals, n as usize).iter().zip(list(blocks, n as usize)) {
            p.push_op(v);
            if let X::Phi(l) = &mut p.x {
                l.push(b);
            }
        }
    }
    fn LLVMCountIncoming(p: V) -> c_uint { p.nops }
    fn LLVMGetIncomingValue(p: V, i: c_uint) -> V { p.operand(i) }
    fn LLVMGetIncomingBlock(p: V, i: c_uint) -> V { p.incoming()[i as usize] }
    fn LLVMGetNumIndices(i: V) -> c_uint {
        match &i.x {
            X::Idx(x) => x.len() as c_uint,
            _ => i.nops - 1,
        }
    }
    fn LLVMGetIndices(i: V) -> *const c_uint {
        match &i.x {
            X::Idx(x) => x.as_ptr(),
            _ => error::fatal("LLVMGetIndices applies only to extractvalue and insertvalue!"),
        }
    }
    fn LLVMGetNumMaskElements(i: V) -> c_uint { if let X::Mask(m) = &i.x { m.len() as c_uint } else { 0 } }
    fn LLVMGetUndefMaskElem() -> c_int { -1 }
    fn LLVMGetMaskValue(i: V, n: c_uint) -> c_int { if let X::Mask(m) = &i.x { m[n as usize] } else { -1 } }

    // ---- flags ----
    fn LLVMGetNUW(i: V) -> Bool { i.has(fl::NUW) as Bool }
    fn LLVMSetNUW(mut i: V, on: Bool) { i.set(fl::NUW, on != 0); }
    fn LLVMGetNSW(i: V) -> Bool { i.has(fl::NSW) as Bool }
    fn LLVMSetNSW(mut i: V, on: Bool) { i.set(fl::NSW, on != 0); }
    fn LLVMGetExact(i: V) -> Bool { i.has(fl::EXACT) as Bool }
    fn LLVMSetExact(mut i: V, on: Bool) { i.set(fl::EXACT, on != 0); }
    fn LLVMGetNNeg(i: V) -> Bool { i.has(fl::NNEG) as Bool }
    fn LLVMSetNNeg(mut i: V, on: Bool) { i.set(fl::NNEG, on != 0); }
    fn LLVMGetFastMathFlags(i: V) -> c_uint { i.flags & fl::FMF }
    fn LLVMSetFastMathFlags(mut i: V, f: c_uint) { i.flags = i.flags & !fl::FMF | f & fl::FMF; }
    fn LLVMCanValueUseFastMathFlags(i: V) -> Bool { with_fmf(i) as Bool }
    fn LLVMGetIsDisjoint(i: V) -> Bool { i.has(fl::DISJOINT) as Bool }
    fn LLVMSetIsDisjoint(mut i: V, on: Bool) { i.set(fl::DISJOINT, on != 0); }

    /// The opcode LLVM would choose for a conversion.
    fn LLVMGetCastOpcode(v: V, src_signed: Bool, dst: T, dst_signed: Bool) -> c_int {
        let (s, d) = (v.ty, dst);
        if s == d {
            return op::BITCAST as c_int;
        }
        let (s, d) = if s.is_vec() && d.is_vec() && s.n == d.n { (s.scalar(), d.scalar()) } else { (s, d) };
        let l = consts::sem(s).map_or(s.bits(), |m| m.bits);
        let r = d.bits();
        let signed = src_signed != 0;
        let o = match () {
            _ if d.is_int() && s.is_int() && r < l => op::TRUNC,
            _ if d.is_int() && s.is_int() && r > l => if signed { op::SEXT } else { op::ZEXT },
            _ if d.is_int() && s.is_float() => if dst_signed != 0 { op::FPTOSI } else { op::FPTOUI },
            _ if d.is_int() && s.is_ptr() => op::PTRTOINT,
            _ if d.is_float() && s.is_int() => if signed { op::SITOFP } else { op::UITOFP },
            _ if d.is_float() && s.is_float() && r < l => op::FPTRUNC,
            _ if d.is_float() && s.is_float() && r > l => op::FPEXT,
            _ if d.is_ptr() && s.is_ptr() => op::ADDRSPACECAST,
            _ if d.is_ptr() && s.is_int() => op::INTTOPTR,
            _ => op::BITCAST,
        };
        o as c_int
    }
}

/// LLVMOperandBundleRef.
pub struct Bundle {
    pub tag: Name,
    pub args: Vec<V>,
}
