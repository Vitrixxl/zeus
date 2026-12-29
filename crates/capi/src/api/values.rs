//! Core.h: values, constants, globals, functions, arguments and blocks.
use super::*;
use crate::big;
use crate::consts::*;
use crate::finish;
use crate::fold;
use crate::intrin;
use crate::module;

/// Whoever walks through a function sees it optimized.
fn finished(f: V) -> V {
    finish::function(f);
    f
}

/// Declares the LLVMIsA... functions: the value itself when the test holds, null otherwise.
macro_rules! is_a {
    ($($name:ident $v:ident $test:expr;)*) => {
        $(#[unsafe(no_mangle)] pub extern "C" fn $name($v: V) -> V { if !$v.is_null() && $test { $v } else { V::NULL } })*
    };
}

fn intrinsic(v: V) -> &'static [u8] {
    if v.is_op(op::CALL)
        && let c = v.callee()
        && c.kind == vk::FUNC
        && let Some(i) = intrin::get(c.glob().intrinsic)
    {
        return i.name.as_bytes();
    }
    b""
}

is_a! {
    LLVMIsAArgument v v.kind == vk::ARG;
    LLVMIsABasicBlock v v.kind == vk::BLOCK;
    LLVMIsAInlineAsm v v.kind == vk::ASM;
    LLVMIsAUser v v.is_const() || v.is_inst();
    LLVMIsAConstant v v.is_const();
    LLVMIsABlockAddress v v.kind == vk::BLOCKADDR;
    LLVMIsAConstantAggregateZero v v.kind == vk::ZERO;
    LLVMIsAConstantArray v v.kind == vk::ARRAY;
    LLVMIsAConstantDataSequential v matches!(v.kind, vk::DATA_ARRAY | vk::DATA_VECTOR);
    LLVMIsAConstantDataArray v v.kind == vk::DATA_ARRAY;
    LLVMIsAConstantDataVector v v.kind == vk::DATA_VECTOR;
    LLVMIsAConstantExpr v v.kind == vk::EXPR;
    LLVMIsAConstantFP v v.kind == vk::FP;
    LLVMIsAConstantInt v v.kind == vk::INT;
    LLVMIsAConstantByte v v.kind == vk::BYTE;
    LLVMIsAConstantPointerNull v v.kind == vk::NULL;
    LLVMIsAConstantStruct v v.kind == vk::STRUCT;
    LLVMIsAConstantTokenNone v v.kind == vk::TOKEN_NONE;
    LLVMIsAConstantVector v v.kind == vk::VECTOR;
    LLVMIsAConstantPtrAuth v v.kind == vk::PTRAUTH;
    LLVMIsAGlobalValue v v.is_global();
    LLVMIsAGlobalAlias v v.kind == vk::ALIAS;
    LLVMIsAGlobalObject v v.is_global() && v.kind != vk::ALIAS;
    LLVMIsAFunction v v.kind == vk::FUNC;
    LLVMIsAGlobalVariable v v.kind == vk::GLOBAL;
    LLVMIsAGlobalIFunc v v.kind == vk::IFUNC;
    LLVMIsAUndefValue v is_undef(v);
    LLVMIsAPoisonValue v v.kind == vk::POISON;
    LLVMIsAInstruction v v.is_inst();
    LLVMIsAUnaryOperator v v.is_op(op::FNEG);
    LLVMIsABinaryOperator v v.is_inst() && op::is_bin(v.op);
    LLVMIsACallInst v v.is_op(op::CALL);
    LLVMIsAIntrinsicInst v !intrinsic(v).is_empty();
    LLVMIsADbgInfoIntrinsic v intrinsic(v).starts_with(b"llvm.dbg.");
    LLVMIsADbgVariableIntrinsic v matches!(intrinsic(v), b"llvm.dbg.declare" | b"llvm.dbg.value" | b"llvm.dbg.assign");
    LLVMIsADbgDeclareInst v intrinsic(v) == b"llvm.dbg.declare";
    LLVMIsADbgLabelInst v intrinsic(v) == b"llvm.dbg.label";
    LLVMIsAMemIntrinsic v [&b"llvm.memcpy"[..], b"llvm.memmove", b"llvm.memset"].iter().any(|n| intrinsic(v).starts_with(n));
    LLVMIsAMemCpyInst v matches!(intrinsic(v), b"llvm.memcpy" | b"llvm.memcpy.inline");
    LLVMIsAMemMoveInst v intrinsic(v) == b"llvm.memmove";
    LLVMIsAMemSetInst v matches!(intrinsic(v), b"llvm.memset" | b"llvm.memset.inline");
    LLVMIsACmpInst v v.is_op(op::ICMP) || v.is_op(op::FCMP);
    LLVMIsAFCmpInst v v.is_op(op::FCMP);
    LLVMIsAICmpInst v v.is_op(op::ICMP);
    LLVMIsAExtractElementInst v v.is_op(op::EXTRACTELT);
    LLVMIsAGetElementPtrInst v v.is_op(op::GEP);
    LLVMIsAInsertElementInst v v.is_op(op::INSERTELT);
    LLVMIsAInsertValueInst v v.is_op(op::INSERTVALUE);
    LLVMIsALandingPadInst v v.is_op(op::LANDINGPAD);
    LLVMIsAPHINode v v.is_op(op::PHI);
    LLVMIsASelectInst v v.is_op(op::SELECT);
    LLVMIsAShuffleVectorInst v v.is_op(op::SHUFFLE);
    LLVMIsAStoreInst v v.is_op(op::STORE);
    LLVMIsAUncondBrInst v v.is_op(op::BR);
    LLVMIsACondBrInst v v.is_op(op::CONDBR);
    LLVMIsABranchInst v v.is_op(op::BR) || v.is_op(op::CONDBR);
    LLVMIsAIndirectBrInst v v.is_op(op::INDIRECTBR);
    LLVMIsAInvokeInst v v.is_op(op::INVOKE);
    LLVMIsAReturnInst v v.is_op(op::RET);
    LLVMIsASwitchInst v v.is_op(op::SWITCH);
    LLVMIsAUnreachableInst v v.is_op(op::UNREACHABLE);
    LLVMIsAResumeInst v v.is_op(op::RESUME);
    LLVMIsACleanupReturnInst v v.is_op(op::CLEANUPRET);
    LLVMIsACatchReturnInst v v.is_op(op::CATCHRET);
    LLVMIsACatchSwitchInst v v.is_op(op::CATCHSWITCH);
    LLVMIsACallBrInst v v.is_op(op::CALLBR);
    LLVMIsAFuncletPadInst v v.is_op(op::CATCHPAD) || v.is_op(op::CLEANUPPAD);
    LLVMIsACatchPadInst v v.is_op(op::CATCHPAD);
    LLVMIsACleanupPadInst v v.is_op(op::CLEANUPPAD);
    LLVMIsAUnaryInstruction v v.is_inst() && (op::is_cast(v.op)
        || matches!(v.op, op::ALLOCA | op::EXTRACTVALUE | op::LOAD | op::VAARG | op::FNEG | op::FREEZE));
    LLVMIsAAllocaInst v v.is_op(op::ALLOCA);
    LLVMIsACastInst v v.is_inst() && op::is_cast(v.op);
    LLVMIsAAddrSpaceCastInst v v.is_op(op::ADDRSPACECAST);
    LLVMIsABitCastInst v v.is_op(op::BITCAST);
    LLVMIsAFPExtInst v v.is_op(op::FPEXT);
    LLVMIsAFPToSIInst v v.is_op(op::FPTOSI);
    LLVMIsAFPToUIInst v v.is_op(op::FPTOUI);
    LLVMIsAFPTruncInst v v.is_op(op::FPTRUNC);
    LLVMIsAIntToPtrInst v v.is_op(op::INTTOPTR);
    LLVMIsAPtrToIntInst v v.is_op(op::PTRTOINT);
    LLVMIsASExtInst v v.is_op(op::SEXT);
    LLVMIsASIToFPInst v v.is_op(op::SITOFP);
    LLVMIsATruncInst v v.is_op(op::TRUNC);
    LLVMIsAUIToFPInst v v.is_op(op::UITOFP);
    LLVMIsAZExtInst v v.is_op(op::ZEXT);
    LLVMIsAExtractValueInst v v.is_op(op::EXTRACTVALUE);
    LLVMIsALoadInst v v.is_op(op::LOAD);
    LLVMIsAVAArgInst v v.is_op(op::VAARG);
    LLVMIsAFreezeInst v v.is_op(op::FREEZE);
    LLVMIsAAtomicCmpXchgInst v v.is_op(op::CMPXCHG);
    LLVMIsAAtomicRMWInst v v.is_op(op::ATOMICRMW);
    LLVMIsAFenceInst v v.is_op(op::FENCE);
    LLVMIsATerminatorInst v v.is_term();
    LLVMIsAMDNode v matches!(v.x, X::Md(m) if m.is_node() || m.val().is_some());
    LLVMIsAMDString v matches!(v.x, X::Md(m) if m.str().is_some());
    LLVMIsAValueAsMetadata v matches!(v.x, X::Md(m) if m.val().is_some());
}

/// Constant expressions with one name per operation.
macro_rules! const_bin {
    ($($name:ident $op:ident $flags:expr;)*) => {
        $(#[unsafe(no_mangle)] pub extern "C" fn $name(a: V, b: V) -> V { fold::expr_bin(op::$op, a, b, $flags) })*
    };
}
const_bin! {
    LLVMConstAdd ADD 0; LLVMConstNSWAdd ADD fl::NSW; LLVMConstNUWAdd ADD fl::NUW;
    LLVMConstSub SUB 0; LLVMConstNSWSub SUB fl::NSW; LLVMConstNUWSub SUB fl::NUW;
    LLVMConstXor XOR 0;
}

pub fn size_of(t: T) -> V {
    let c = t.ctx;
    let p = fold::expr_gep(t, null(c.ptr(0)), &[int(c.int(32), 1)], 0);
    fold::expr_cast(op::PTRTOINT, p, c.int(64))
}

fn gep_flags(f: c_uint) -> u32 {
    let mut r = 0;
    for (bit, x) in [(1, fl::INBOUNDS | fl::NUSW), (2, fl::NUSW), (4, fl::NUW)] {
        if f & bit != 0 {
            r |= x;
        }
    }
    r
}
pub fn to_gep_flags(f: c_uint) -> u32 {
    gep_flags(f)
}
pub fn from_gep_flags(v: V) -> c_uint {
    v.has(fl::INBOUNDS) as c_uint | (v.has(fl::NUSW) as c_uint) << 1 | (v.has(fl::NUW) as c_uint) << 2
}

fn real_text(t: T, s: &[u8]) -> V {
    let s = String::from_utf8_lossy(s);
    match sem(t.scalar()).and_then(|m| m.parse(s.trim())) {
        Some(b) => fp(t, b),
        None => error::fatal(&format!("Invalid floating-point constant: {s}")),
    }
}

fn next_in(v: V) -> V {
    v.next
}

capi! {
    // ---- any value ----
    fn LLVMTypeOf(v: V) -> T { v.ty }
    fn LLVMGetValueKind(v: V) -> c_int { v.kind as c_int }
    fn LLVMGetValueName2(v: V, len: *mut usize) -> *const c_char { name_out(&v.name, len) }
    fn LLVMGetValueName(v: V) -> *const c_char { v.name.ptr().cast() }
    fn LLVMSetValueName2(v: V, name: *const c_char, len: usize) { v.set_name(bytes(name, len)); }
    fn LLVMSetValueName(v: V, name: *const c_char) { v.set_name(cstr(name)); }
    fn LLVMDumpValue(v: V) {
        finish::function(v);
        eprintln!("{}", text(&crate::print::value(v)));
    }
    fn LLVMPrintValueToString(v: V) -> *mut c_char {
        if v.is_null() {
            return message("Printing <null> Value");
        }
        finish::function(v);
        message(crate::print::value(v))
    }
    fn LLVMGetValueContext(v: V) -> C { v.ctx() }
    fn LLVMReplaceAllUsesWith(old: V, new: V) { old.replace_all_uses(new); }
    fn LLVMIsConstant(v: V) -> Bool { v.is_const() as Bool }
    fn LLVMIsUndef(v: V) -> Bool { is_undef(v) as Bool }
    fn LLVMIsPoison(v: V) -> Bool { (v.kind == vk::POISON) as Bool }

    fn LLVMGetFirstUse(v: V) -> U { v.uses }
    fn LLVMGetNextUse(u: U) -> U { u.next }
    fn LLVMGetUser(u: U) -> V { u.user }
    fn LLVMGetUsedValue(u: U) -> V { u.val }

    fn LLVMGetOperand(v: V, i: c_uint) -> V {
        if v.kind == vk::METADATA {
            return metadata::operand(v, i as usize);
        }
        let o = v.operand(i);
        if o.is_null() && v.kind == vk::FUNC { null(v.ty) } else { o }
    }
    fn LLVMGetOperandUse(v: V, i: c_uint) -> U { v.use_at(i) }
    fn LLVMSetOperand(v: V, i: c_uint, x: V) { v.set_op(i, x); }
    fn LLVMGetNumOperands(v: V) -> c_int {
        if v.kind == vk::METADATA { metadata::operand_count(v) as c_int } else { v.nops as c_int }
    }

    // ---- constants ----
    fn LLVMConstNull(t: T) -> V { null(t) }
    fn LLVMConstAllOnes(t: T) -> V { all_ones(t) }
    fn LLVMGetUndef(t: T) -> V { undef(t) }
    fn LLVMGetPoison(t: T) -> V { poison(t) }
    fn LLVMIsNull(v: V) -> Bool { is_null(v) as Bool }
    fn LLVMConstPointerNull(t: T) -> V { null(t) }
    fn LLVMConstInt(t: T, n: u64, signed: Bool) -> V { if signed != 0 { sint(t, n as i64) } else { int(t, n) } }
    fn LLVMConstIntOfArbitraryPrecision(t: T, n: c_uint, w: *const u64) -> V { arbitrary(t, list(w, n as usize)) }
    fn LLVMConstIntOfString(t: T, s: *const c_char, radix: u8) -> V { int_text(t, cstr(s), radix) }
    fn LLVMConstIntOfStringAndSize(t: T, s: *const c_char, len: c_uint, radix: u8) -> V { int_text(t, bytes(s, len as usize), radix) }
    fn LLVMConstByte(t: T, n: u64) -> V { int(t, n) }
    fn LLVMConstByteOfArbitraryPrecision(t: T, n: c_uint, w: *const u64) -> V { arbitrary(t, list(w, n as usize)) }
    fn LLVMConstByteOfStringAndSize(t: T, s: *const c_char, len: usize, radix: u8) -> V { int_text(t, bytes(s, len), radix) }
    fn LLVMConstReal(t: T, d: f64) -> V { real(t, d) }
    fn LLVMConstRealOfString(t: T, s: *const c_char) -> V { real_text(t, cstr(s)) }
    fn LLVMConstRealOfStringAndSize(t: T, s: *const c_char, len: c_uint) -> V { real_text(t, bytes(s, len as usize)) }
    fn LLVMConstFPFromBits(t: T, w: *const u64) -> V {
        let w = list(w, t.scalar().bits().div_ceil(64) as usize);
        fp(t, w[0] as u128 | (w.get(1).copied().unwrap_or(0) as u128) << 64)
    }
    fn LLVMConstIntGetZExtValue(v: V) -> u64 { v.bits() }
    fn LLVMConstIntGetSExtValue(v: V) -> i64 { zeus_ir::sext(v.bits(), (v.ty.n as u32).min(64)) }
    fn LLVMConstByteGetZExtValue(v: V) -> u64 { v.bits() }
    fn LLVMConstByteGetSExtValue(v: V) -> i64 { zeus_ir::sext(v.bits(), (v.ty.n as u32).min(64)) }
    fn LLVMConstRealGetDouble(v: V, loses: *mut Bool) -> f64 {
        let Some(m) = sem(v.ty) else {
            put(loses, (fp_bits(v) >> 64 != 0) as Bool);
            return f64::from_bits(v.bits());
        };
        let d = m.to_f64(fp_bits(v));
        put(loses, (m.from_f64(d) != fp_bits(v)) as Bool);
        d
    }
    fn LLVMConstStringInContext(c: C, s: *const c_char, len: c_uint, no_nul: Bool) -> V { string(c, bytes(s, len as usize), no_nul == 0) }
    fn LLVMConstStringInContext2(c: C, s: *const c_char, len: usize, no_nul: Bool) -> V { string(c, bytes(s, len), no_nul == 0) }
    fn LLVMConstString(s: *const c_char, len: c_uint, no_nul: Bool) -> V {
        string(core::global_context(), bytes(s, len as usize), no_nul == 0)
    }
    fn LLVMIsConstantString(v: V) -> Bool {
        (v.kind == vk::DATA_ARRAY && v.ty.subs[0].is_int() && v.ty.subs[0].n == 8) as Bool
    }
    fn LLVMGetAsString(v: V, len: *mut usize) -> *const c_char { raw_data(v, len) }
    fn LLVMGetRawDataValues(v: V, len: *mut usize) -> *const c_char { raw_data(v, len) }
    fn LLVMConstStructInContext(c: C, vals: *const V, n: c_uint, packed: Bool) -> V { literal(c, list(vals, n as usize), packed) }
    fn LLVMConstStruct(vals: *const V, n: c_uint, packed: Bool) -> V {
        let vals = list(vals, n as usize);
        literal(vals.first().map_or_else(core::global_context, |v| v.ctx()), vals, packed)
    }
    fn LLVMConstArray(t: T, vals: *const V, n: c_uint) -> V { array(t, list(vals, n as usize)) }
    fn LLVMConstArray2(t: T, vals: *const V, n: u64) -> V { array(t, list(vals, n as usize)) }
    fn LLVMConstDataArray(t: T, p: *const c_char, len: usize) -> V { data(t, bytes(p, len)) }
    fn LLVMConstNamedStruct(t: T, vals: *const V, n: c_uint) -> V { strukt(t, list(vals, n as usize)) }
    fn LLVMGetAggregateElement(v: V, i: c_uint) -> V { element(v, i as u64).unwrap_or(V::NULL) }
    fn LLVMGetElementAsConstant(v: V, i: c_uint) -> V { element(v, i as u64).unwrap_or(V::NULL) }
    fn LLVMConstVector(vals: *const V, n: c_uint) -> V { vector(list(vals, n as usize)) }
    fn LLVMConstantPtrAuth(p: V, key: V, disc: V, addr: V) -> V {
        Key { kind: vk::PTRAUTH, op: 0, flags: 0, ty: p.ty, ops: &[p, key, disc, addr], data: KeyData::None }.get()
    }
    fn LLVMGetConstantPtrAuthPointer(v: V) -> V { v.operand(0) }
    fn LLVMGetConstantPtrAuthKey(v: V) -> V { v.operand(1) }
    fn LLVMGetConstantPtrAuthDiscriminator(v: V) -> V { v.operand(2) }
    fn LLVMGetConstantPtrAuthAddrDiscriminator(v: V) -> V { v.operand(3) }
    fn LLVMGetConstOpcode(v: V) -> c_int { v.op as c_int }
    fn LLVMAlignOf(t: T) -> V {
        let c = t.ctx;
        let s = c.strukt(&[c.int(1), t], false);
        let p = fold::expr_gep(s, null(c.ptr(0)), &[int(c.int(64), 0), int(c.int(32), 1)], 0);
        fold::expr_cast(op::PTRTOINT, p, c.int(64))
    }
    fn LLVMSizeOf(t: T) -> V { size_of(t) }
    fn LLVMConstNeg(v: V) -> V { fold::expr_bin(op::SUB, null(v.ty), v, 0) }
    fn LLVMConstNSWNeg(v: V) -> V { fold::expr_bin(op::SUB, null(v.ty), v, fl::NSW) }
    fn LLVMConstNUWNeg(v: V) -> V { fold::expr_bin(op::SUB, null(v.ty), v, 0) }
    fn LLVMConstNot(v: V) -> V { fold::expr_bin(op::XOR, v, all_ones(v.ty), 0) }
    fn LLVMConstGEP2(t: T, p: V, idx: *const V, n: c_uint) -> V { fold::expr_gep(t, p, list(idx, n as usize), 0) }
    fn LLVMConstInBoundsGEP2(t: T, p: V, idx: *const V, n: c_uint) -> V { fold::expr_gep(t, p, list(idx, n as usize), gep_flags(1)) }
    fn LLVMConstGEPWithNoWrapFlags(t: T, p: V, idx: *const V, n: c_uint, f: c_uint) -> V {
        fold::expr_gep(t, p, list(idx, n as usize), gep_flags(f))
    }
    fn LLVMConstTrunc(v: V, t: T) -> V { fold::expr_cast(op::TRUNC, v, t) }
    fn LLVMConstPtrToInt(v: V, t: T) -> V { fold::expr_cast(op::PTRTOINT, v, t) }
    fn LLVMConstIntToPtr(v: V, t: T) -> V { fold::expr_cast(op::INTTOPTR, v, t) }
    fn LLVMConstBitCast(v: V, t: T) -> V { fold::expr_cast(op::BITCAST, v, t) }
    fn LLVMConstAddrSpaceCast(v: V, t: T) -> V { fold::expr_cast(op::ADDRSPACECAST, v, t) }
    fn LLVMConstTruncOrBitCast(v: V, t: T) -> V {
        fold::expr_cast(if v.ty.scalar().bits() == t.scalar().bits() { op::BITCAST } else { op::TRUNC }, v, t)
    }
    fn LLVMConstPointerCast(v: V, t: T) -> V {
        let o = if t.scalar().is_int() { op::PTRTOINT } else if v.ty != t { op::ADDRSPACECAST } else { op::BITCAST };
        fold::expr_cast(o, v, t)
    }
    fn LLVMConstExtractElement(v: V, i: V) -> V {
        fold::extract_elt(v, i).unwrap_or_else(|| key_expr(op::EXTRACTELT, v.ty.subs[0], &[v, i], 0, KeyData::None))
    }
    fn LLVMConstInsertElement(v: V, e: V, i: V) -> V {
        fold::insert_elt(v, e, i).unwrap_or_else(|| key_expr(op::INSERTELT, v.ty, &[v, e, i], 0, KeyData::None))
    }
    fn LLVMConstShuffleVector(a: V, b: V, mask: V) -> V {
        let m = shuffle_mask(mask);
        fold::shuffle(a, b, &m).unwrap_or_else(|| {
            let t = shuffle_type(a.ty, mask.ty);
            key_expr(op::SHUFFLE, t, &[a, b], 0, KeyData::Mask(&m))
        })
    }
    fn LLVMBlockAddress(f: V, b: V) -> V { block_address(f, b) }
    fn LLVMGetBlockAddressFunction(v: V) -> V { v.operand(0) }
    fn LLVMGetBlockAddressBasicBlock(v: V) -> V { v.operand(1) }

    // ---- inline assembly ----
    fn LLVMGetInlineAsm(t: T, s: *const c_char, sl: usize, k: *const c_char, kl: usize, effects: Bool, align: Bool, dialect: c_int, throws: Bool) -> V {
        inline_asm(t, bytes(s, sl), bytes(k, kl), effects != 0, align != 0, dialect == 1, throws != 0)
    }
    fn LLVMConstInlineAsm(t: T, s: *const c_char, k: *const c_char, effects: Bool, align: Bool) -> V {
        inline_asm(t, cstr(s), cstr(k), effects != 0, align != 0, false, false)
    }
    fn LLVMGetInlineAsmAsmString(v: V, len: *mut usize) -> *const c_char { name_out(&asm(&v).text, len) }
    fn LLVMGetInlineAsmConstraintString(v: V, len: *mut usize) -> *const c_char { name_out(&asm(&v).constraints, len) }
    fn LLVMGetInlineAsmDialect(v: V) -> c_int { asm(&v).intel as c_int }
    fn LLVMGetInlineAsmFunctionType(v: V) -> T { asm(&v).fty }
    fn LLVMGetInlineAsmHasSideEffects(v: V) -> Bool { asm(&v).side_effects as Bool }
    fn LLVMGetInlineAsmNeedsAlignedStack(v: V) -> Bool { asm(&v).align_stack as Bool }
    fn LLVMGetInlineAsmCanUnwind(v: V) -> Bool { asm(&v).can_throw as Bool }

    // ---- globals ----
    fn LLVMGetGlobalParent(v: V) -> M { v.glob().module }
    fn LLVMIsDeclaration(v: V) -> Bool { module::is_decl(v) as Bool }
    fn LLVMGetLinkage(v: V) -> c_int { v.glob().linkage as c_int }
    fn LLVMSetLinkage(mut v: V, l: c_int) {
        // The ones LLVM no longer has fall back as it does.
        let l = match l { 4 => 3, 10 | 11 | 13 => 0, 15 | 16 => 9, l => l as u8 };
        let g = v.glob_mut();
        g.linkage = l;
        if matches!(l, 8 | 9) {
            g.visibility = 0;
            g.dll = 0;
        }
        implied_local(v);
    }
    fn LLVMGetSection(v: V) -> *const c_char {
        if v.glob().section.is_empty() { std::ptr::null() } else { v.glob().section.ptr().cast() }
    }
    fn LLVMSetSection(mut v: V, s: *const c_char) { v.glob_mut().section = Name::new(cstr(s)); }
    fn LLVMGetVisibility(v: V) -> c_int { v.glob().visibility as c_int }
    fn LLVMSetVisibility(mut v: V, x: c_int) {
        v.glob_mut().visibility = x as u8;
        implied_local(v);
    }
    fn LLVMGetDLLStorageClass(v: V) -> c_int { v.glob().dll as c_int }
    fn LLVMSetDLLStorageClass(mut v: V, x: c_int) { v.glob_mut().dll = x as u8; }
    fn LLVMGetUnnamedAddress(v: V) -> c_int { v.glob().unnamed as c_int }
    fn LLVMSetUnnamedAddress(mut v: V, x: c_int) { v.glob_mut().unnamed = x as u8; }
    fn LLVMHasUnnamedAddr(v: V) -> Bool { (v.glob().unnamed == 2) as Bool }
    fn LLVMSetUnnamedAddr(mut v: V, on: Bool) { v.glob_mut().unnamed = if on != 0 { 2 } else { 0 }; }
    fn LLVMGlobalGetValueType(v: V) -> T { v.glob().ty }
    fn LLVMGetAlignment(v: V) -> c_uint { v.align_bytes() as c_uint }
    fn LLVMSetAlignment(mut v: V, n: c_uint) { v.set_align(n as u64); }

    fn LLVMAddGlobal(m: M, t: T, name: *const c_char) -> V { module::add_global(m, cstr(name), t, 0) }
    fn LLVMAddGlobalInAddressSpace(m: M, t: T, name: *const c_char, space: c_uint) -> V { module::add_global(m, cstr(name), t, space) }
    fn LLVMGetNamedGlobal(m: M, name: *const c_char) -> V { named(m, cstr(name), vk::GLOBAL) }
    fn LLVMGetNamedGlobalWithLength(m: M, name: *const c_char, len: usize) -> V { named(m, bytes(name, len), vk::GLOBAL) }
    fn LLVMGetFirstGlobal(m: M) -> V { m.globals.first }
    fn LLVMGetLastGlobal(m: M) -> V { m.globals.last }
    fn LLVMGetNextGlobal(v: V) -> V { next_in(v) }
    fn LLVMGetPreviousGlobal(v: V) -> V { v.prev }
    fn LLVMDeleteGlobal(v: V) { module::erase_global(v); }
    fn LLVMGetInitializer(v: V) -> V { if v.nops > 0 { v.operand(0) } else { V::NULL } }
    fn LLVMSetInitializer(v: V, x: V) {
        match (v.nops, x.is_null()) {
            (0, true) => {}
            (0, false) => v.push_op(x),
            (_, true) => v.drop_ops(),
            _ => v.set_op(0, x),
        }
    }
    fn LLVMIsThreadLocal(v: V) -> Bool { (v.glob().tls != 0) as Bool }
    fn LLVMSetThreadLocal(mut v: V, on: Bool) { v.glob_mut().tls = (on != 0) as u8; }
    fn LLVMIsGlobalConstant(v: V) -> Bool { v.glob().constant as Bool }
    fn LLVMSetGlobalConstant(mut v: V, on: Bool) { v.glob_mut().constant = on != 0; }
    fn LLVMGetThreadLocalMode(v: V) -> c_int { v.glob().tls as c_int }
    fn LLVMSetThreadLocalMode(mut v: V, x: c_int) { v.glob_mut().tls = x as u8; }
    fn LLVMIsExternallyInitialized(v: V) -> Bool { v.glob().ext_init as Bool }
    fn LLVMSetExternallyInitialized(mut v: V, on: Bool) { v.glob_mut().ext_init = on != 0; }

    fn LLVMAddAlias2(m: M, t: T, space: c_uint, target: V, name: *const c_char) -> V {
        module::add_alias(m, vk::ALIAS, cstr(name), t, space, target)
    }
    fn LLVMGetNamedGlobalAlias(m: M, name: *const c_char, len: usize) -> V { named(m, bytes(name, len), vk::ALIAS) }
    fn LLVMGetFirstGlobalAlias(m: M) -> V { m.aliases.first }
    fn LLVMGetLastGlobalAlias(m: M) -> V { m.aliases.last }
    fn LLVMGetNextGlobalAlias(v: V) -> V { v.next }
    fn LLVMGetPreviousGlobalAlias(v: V) -> V { v.prev }
    fn LLVMAliasGetAliasee(v: V) -> V { v.operand(0) }
    fn LLVMAliasSetAliasee(v: V, x: V) { v.set_op(0, x); }

    fn LLVMAddGlobalIFunc(m: M, name: *const c_char, len: usize, t: T, space: c_uint, r: V) -> V {
        module::add_alias(m, vk::IFUNC, bytes(name, len), t, space, r)
    }
    fn LLVMGetNamedGlobalIFunc(m: M, name: *const c_char, len: usize) -> V { named(m, bytes(name, len), vk::IFUNC) }
    fn LLVMGetFirstGlobalIFunc(m: M) -> V { m.ifuncs.first }
    fn LLVMGetLastGlobalIFunc(m: M) -> V { m.ifuncs.last }
    fn LLVMGetNextGlobalIFunc(v: V) -> V { v.next }
    fn LLVMGetPreviousGlobalIFunc(v: V) -> V { v.prev }
    fn LLVMGetGlobalIFuncResolver(v: V) -> V { v.operand(0) }
    fn LLVMSetGlobalIFuncResolver(v: V, r: V) { v.set_op(0, r); }
    fn LLVMEraseGlobalIFunc(v: V) { module::erase_global(v); }
    fn LLVMRemoveGlobalIFunc(v: V) { module::unlink_global(v); }

    // ---- functions ----
    fn LLVMAddFunction(m: M, name: *const c_char, t: T) -> V { module::add_function(m, cstr(name), t) }
    fn LLVMGetOrInsertFunction(m: M, name: *const c_char, len: usize, t: T) -> V {
        let f = m.symtab.get(bytes(name, len));
        if f.is_null() { module::add_function(m, bytes(name, len), t) } else { f }
    }
    fn LLVMGetNamedFunction(m: M, name: *const c_char) -> V { named(m, cstr(name), vk::FUNC) }
    fn LLVMGetNamedFunctionWithLength(m: M, name: *const c_char, len: usize) -> V { named(m, bytes(name, len), vk::FUNC) }
    fn LLVMGetFirstFunction(m: M) -> V {
        finish::symbols(m);
        m.funcs.first
    }
    fn LLVMGetLastFunction(m: M) -> V {
        finish::symbols(m);
        m.funcs.last
    }
    fn LLVMGetNextFunction(f: V) -> V { f.next }
    fn LLVMGetPreviousFunction(f: V) -> V { f.prev }
    fn LLVMDeleteFunction(f: V) { module::erase_global(f); }
    fn LLVMHasPersonalityFn(f: V) -> Bool { !func_op(f, 0).is_null() as Bool }
    fn LLVMGetPersonalityFn(f: V) -> V { func_op(f, 0) }
    fn LLVMSetPersonalityFn(f: V, x: V) { set_func_op(f, 0, x); }
    fn LLVMGetPrefixData(f: V) -> V { func_op(f, 1) }
    fn LLVMHasPrefixData(f: V) -> Bool { !func_op(f, 1).is_null() as Bool }
    fn LLVMSetPrefixData(f: V, x: V) { set_func_op(f, 1, x); }
    fn LLVMGetPrologueData(f: V) -> V { func_op(f, 2) }
    fn LLVMHasPrologueData(f: V) -> Bool { !func_op(f, 2).is_null() as Bool }
    fn LLVMSetPrologueData(f: V, x: V) { set_func_op(f, 2, x); }

    fn LLVMLookupIntrinsicID(name: *const c_char, len: usize) -> c_uint { intrin::find(bytes(name, len)).map_or(0, |i| i.id) }
    fn LLVMGetIntrinsicID(f: V) -> c_uint { if f.kind == vk::FUNC { f.glob().intrinsic } else { 0 } }
    fn LLVMGetIntrinsicDeclaration(m: M, id: c_uint, over: *const T, n: usize) -> V { intrinsic_decl(m, id, list(over, n)) }
    fn LLVMIntrinsicGetType(c: C, id: c_uint, over: *const T, n: usize) -> T {
        intrin::get(id).and_then(|i| i.ty(c, list(over, n))).unwrap_or(T::NULL)
    }
    fn LLVMIntrinsicGetName(id: c_uint, len: *mut usize) -> *const c_char {
        let n = intrin::get(id).map_or(c"", |i| &i.name);
        put(len, n.count_bytes());
        n.as_ptr()
    }
    fn LLVMIntrinsicCopyOverloadedName(id: c_uint, over: *const T, n: usize, len: *mut usize) -> *mut c_char {
        let s = intrin::get(id).map_or(Vec::new(), |i| i.full_name(list(over, n)));
        put(len, s.len());
        message(s)
    }
    fn LLVMIntrinsicCopyOverloadedName2(_m: M, id: c_uint, over: *const T, n: usize, len: *mut usize) -> *mut c_char {
        LLVMIntrinsicCopyOverloadedName(id, over, n, len)
    }
    fn LLVMIntrinsicIsOverloaded(id: c_uint) -> Bool { intrin::get(id).is_some_and(|i| i.overloaded) as Bool }
    fn LLVMGetFunctionCallConv(f: V) -> c_uint { f.glob().cc }
    fn LLVMSetFunctionCallConv(mut f: V, cc: c_uint) { f.glob_mut().cc = cc; }
    fn LLVMGetGC(f: V) -> *const c_char { if f.glob().gc.is_empty() { std::ptr::null() } else { f.glob().gc.ptr().cast() } }
    fn LLVMSetGC(mut f: V, name: *const c_char) { f.glob_mut().gc = Name::new(cstr(name)); }

    fn LLVMCountParams(f: V) -> c_uint { f.glob().args.len() as c_uint }
    fn LLVMGetParams(f: V, out: *mut V) { put_all(out, f.glob().args.iter().copied()); }
    fn LLVMGetParam(f: V, i: c_uint) -> V { f.glob().args[i as usize] }
    fn LLVMGetParamParent(a: V) -> V { a.parent }
    fn LLVMGetFirstParam(f: V) -> V { f.glob().args.first().copied().unwrap_or(V::NULL) }
    fn LLVMGetLastParam(f: V) -> V { f.glob().args.last().copied().unwrap_or(V::NULL) }
    fn LLVMGetNextParam(a: V) -> V { a.parent.glob().args.get(a.num as usize + 1).copied().unwrap_or(V::NULL) }
    fn LLVMGetPreviousParam(a: V) -> V { if a.num == 0 { V::NULL } else { a.parent.glob().args[a.num as usize - 1] } }

    // ---- blocks ----
    fn LLVMBasicBlockAsValue(b: V) -> V { b }
    fn LLVMValueIsBasicBlock(v: V) -> Bool { (v.kind == vk::BLOCK) as Bool }
    fn LLVMValueAsBasicBlock(v: V) -> V { v }
    fn LLVMGetBasicBlockName(b: V) -> *const c_char { b.name.ptr().cast() }
    fn LLVMGetBasicBlockParent(b: V) -> V { b.parent }
    fn LLVMGetBasicBlockTerminator(b: V) -> V { b.terminator() }
    fn LLVMCountBasicBlocks(f: V) -> c_uint { finished(f).blocks().count() as c_uint }
    fn LLVMGetBasicBlocks(f: V, out: *mut V) { put_all(out, finished(f).blocks()); }
    fn LLVMGetFirstBasicBlock(f: V) -> V { finished(f).glob().first }
    fn LLVMGetLastBasicBlock(f: V) -> V { finished(f).glob().last }
    fn LLVMGetNextBasicBlock(b: V) -> V { b.next }
    fn LLVMGetPreviousBasicBlock(b: V) -> V { b.prev }
    fn LLVMGetEntryBasicBlock(f: V) -> V { finished(f).glob().first }
    fn LLVMAppendExistingBasicBlock(f: V, b: V) { b.insert_block(f, V::NULL); }
    fn LLVMCreateBasicBlockInContext(c: C, name: *const c_char) -> V { new_block(c, cstr(name)) }
    fn LLVMAppendBasicBlockInContext(c: C, f: V, name: *const c_char) -> V {
        let b = new_block(c, cstr(name));
        b.insert_block(f, V::NULL);
        b
    }
    fn LLVMAppendBasicBlock(f: V, name: *const c_char) -> V { LLVMAppendBasicBlockInContext(f.ctx(), f, name) }
    fn LLVMInsertBasicBlockInContext(c: C, at: V, name: *const c_char) -> V {
        let b = new_block(c, cstr(name));
        b.insert_block(at.parent, at);
        b
    }
    fn LLVMInsertBasicBlock(at: V, name: *const c_char) -> V { LLVMInsertBasicBlockInContext(at.ctx(), at, name) }
    fn LLVMDeleteBasicBlock(b: V) { b.erase_block(); }
    fn LLVMRemoveBasicBlockFromParent(b: V) { b.unlink_block(); }
    fn LLVMMoveBasicBlockBefore(b: V, at: V) { move_block(b, at.parent, at); }
    fn LLVMMoveBasicBlockAfter(b: V, at: V) { move_block(b, at.parent, at.next); }
    fn LLVMGetFirstInstruction(b: V) -> V { b.first_inst() }
    fn LLVMGetLastInstruction(b: V) -> V { b.last_inst() }
}

fn move_block(b: V, f: V, at: V) {
    if b != at {
        b.unlink_block();
        b.insert_block(f, at);
    }
}

fn arbitrary(t: T, w: &[u64]) -> V {
    int_wide(t, &big::fit(w.to_vec(), t.scalar().n as u32))
}
fn int_text(t: T, s: &[u8], radix: u8) -> V {
    match big::parse(s, radix as u32, t.scalar().n as u32) {
        Some(w) => int_wide(t, &w),
        None => error::fatal(&format!("Invalid integer constant: {}", text(s))),
    }
}
fn raw_data(v: V, len: *mut usize) -> *const c_char {
    match &v.x {
        X::Data(d) => {
            put(len, d.len());
            d.as_ptr().cast()
        }
        _ => {
            put(len, 0);
            c"".as_ptr()
        }
    }
}
fn literal(c: C, vals: &[V], packed: Bool) -> V {
    let t: Vec<T> = vals.iter().map(|v| v.ty).collect();
    strukt(c.strukt(&t, packed != 0), vals)
}
pub fn shuffle_mask(mask: V) -> Vec<i32> {
    (0..mask.ty.n).map(|i| element(mask, i).filter(|e| !is_undef(*e)).map_or(-1, |e| e.bits() as i32)).collect()
}
pub fn shuffle_type(vec: T, mask: T) -> T {
    let (e, n) = (vec.subs[0], mask.n as u32);
    if vec.kind == tk::SVEC { vec.ctx.scalable(e, n) } else { vec.ctx.vec(e, n) }
}
fn asm(v: &V) -> &Asm {
    match &v.x {
        X::Asm(a) => a,
        _ => error::fatal("not an inline asm value"),
    }
}
pub fn inline_asm(t: T, s: &[u8], k: &[u8], side_effects: bool, align_stack: bool, intel: bool, can_throw: bool) -> V {
    let mut c = t.ctx;
    let p = c.ptr(0);
    let mut v = c.new_value(vk::ASM, p);
    v.x = X::Asm(Box::new(Asm { fty: t, text: Name::new(s), constraints: Name::new(k), side_effects, align_stack, intel, can_throw }));
    v
}
fn named(m: M, name: &[u8], kind: u8) -> V {
    let find = || m.symtab.get(name).some().filter(|v| v.kind == kind).unwrap_or(V::NULL);
    let v = find();
    if v.is_null() || !matches!(v.glob().linkage, 8 | 9) {
        return v;
    }
    // Passes that wait may remove a private symbol.
    finish::symbols(m);
    find()
}
fn implied_local(mut v: V) {
    let g = v.glob_mut();
    if matches!(g.linkage, 8 | 9) || g.visibility != 0 && g.linkage != 12 {
        g.dso_local = true;
    }
}
pub fn func_op(f: V, i: u32) -> V {
    if f.nops > i { f.operand(i) } else { V::NULL }
}
pub fn set_func_op(f: V, i: u32, x: V) {
    while f.nops < 3 {
        f.push_op(V::NULL);
    }
    f.set_op(i, x);
}
pub fn intrinsic_decl(m: M, id: u32, over: &[T]) -> V {
    let Some(i) = intrin::get(id) else { return V::NULL };
    let name = i.full_name(over);
    let old = m.symtab.get(&name);
    if !old.is_null() {
        return old;
    }
    match i.ty(m.ctx, over) {
        Some(t) => module::add_function(m, &name, t),
        None => error::fatal(&format!("{}: wrong overload types", text(&name))),
    }
}
