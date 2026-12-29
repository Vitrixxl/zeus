//! Core.h: instruction builders.
use super::instructions::Bundle;
use super::*;
use crate::attrs::{self, AttrVal};
use crate::consts::*;
use crate::fold;
use crate::layout::DataLayout;
use crate::module;
use std::sync::OnceLock;

/// LLVMBuilderRef.
pub struct Builder {
    ctx: C,
    block: V,
    /// Where new instructions go: before this one, or at the end of the block.
    at: V,
    /// Before the debug records of `at` too.
    head: bool,
    loc: Md,
    fpmath: Md,
}

handle!(B, Builder);

fn default_layout() -> &'static DataLayout {
    static D: OnceLock<DataLayout> = OnceLock::new();
    D.get_or_init(|| DataLayout::parse(b"").unwrap())
}

impl B {
    fn module(self) -> M {
        self.block.some().map_or(M::NULL, |b| b.module())
    }
    fn layout(self) -> &'static DataLayout {
        self.module().some().map_or_else(default_layout, |m| m.layout())
    }
    fn insert(self, mut i: V, name: *const c_char) -> V {
        if !self.block.is_null() {
            i.insert_inst_at(self.block, self.at, self.head);
        }
        i.set_name(cstr(name));
        self.locate(i);
        if !self.fpmath.is_null() && i.ty.scalar().is_float() {
            i.set_metadata(3, self.fpmath);
        }
        i
    }
    fn locate(self, mut i: V) {
        if !self.loc.is_null() {
            i.set_metadata(0, self.loc);
        }
    }
    fn new(self, o: u8, t: T, ops: &[V], name: *const c_char) -> V {
        self.insert(inst(o, t, ops), name)
    }
    fn void(self, o: u8, ops: &[V]) -> V {
        self.new(o, self.ctx.types.void, ops, std::ptr::null())
    }
    fn bin(self, o: u8, a: V, b: V, flags: u32, name: *const c_char) -> V {
        if let Some(v) = fold::build_bin(o, a, b, flags) {
            return v;
        }
        let mut i = inst(o, a.ty, &[a, b]);
        i.flags = flags;
        self.insert(i, name)
    }
    fn cast(self, o: u8, v: V, t: T, name: *const c_char) -> V {
        if v.ty == t {
            return v;
        }
        fold::build_cast(o, v, t).unwrap_or_else(|| self.new(o, t, &[v], name))
    }
    fn gep(self, t: T, p: V, idx: &[V], flags: u32, name: *const c_char) -> V {
        if let Some(v) = fold::gep(t, p, idx, flags) {
            return v;
        }
        let mut ops = Vec::with_capacity(idx.len() + 1);
        ops.push(p);
        ops.extend_from_slice(idx);
        let mut i = inst(op::GEP, fold::gep_type(p, idx), &ops);
        i.flags = flags;
        i.x = X::Ty(t);
        self.insert(i, name)
    }
    /// A call, an invoke or a callbr. `dests`: its successors.
    fn call(self, o: u8, t: T, f: V, args: &[V], dests: &[V], bundles: &[*mut Bundle], name: *const c_char) -> V {
        let mut ops = args.to_vec();
        let mut bs = Vec::new();
        for &b in bundles {
            // SAFETY: a bundle of the caller.
            let b = unsafe { &*b };
            let at = ops.len() as u32;
            ops.extend_from_slice(&b.args);
            bs.push((b.tag.bytes().into(), at, ops.len() as u32));
        }
        ops.extend_from_slice(dests);
        ops.push(f);
        let mut i = inst(o, t.ret(), &ops);
        let indirect = if o == op::CALLBR { dests.len() as u32 - 1 } else { 0 };
        i.x = X::Call(Box::new(Call { fty: Some(t), bundles: bs, indirect, ..Default::default() }));
        self.insert(i, name)
    }
    fn call_fn(self, f: V, args: &[V], name: *const c_char) -> V {
        self.call(op::CALL, f.glob().ty, f, args, &[], &[], name)
    }
    fn alloca(self, t: T, n: V, name: *const c_char) -> V {
        let d = self.layout();
        let mut i = inst(op::ALLOCA, self.ctx.ptr(d.alloca_space), &[n]);
        i.x = X::Ty(t);
        i.set_align(d.pref_align(t) as u64);
        self.insert(i, name)
    }
    fn intrinsic(self, name: &[u8], over: &[T], args: &[V], aligns: &[c_uint]) -> V {
        let id = crate::intrin::find(name).unwrap().id;
        let f = values::intrinsic_decl(self.module(), id, over);
        let mut i = self.call_fn(f, args, std::ptr::null());
        for (k, &a) in aligns.iter().enumerate().filter(|a| *a.1 != 0) {
            i.call_mut().attrs.add(k as u32 + 1, self.ctx.attr(attrs::kind_id(b"align"), AttrVal::Int(a as u64)));
        }
        i
    }
    /// A function of libc, declared when the module does not have it.
    fn libc(self, name: &[u8], t: T) -> V {
        let m = self.module();
        m.symtab.get(name).some().unwrap_or_else(|| module::add_function(m, name, t))
    }
    fn malloc(self, t: T, n: V, name: *const c_char) -> V {
        let i32t = self.ctx.int(32);
        let mut size = fold::expr_cast(op::PTRTOINT, fold::expr_gep(t, null(self.ctx.ptr(0)), &[int(i32t, 1)], 0), i32t);
        if let Some(n) = n.some() {
            let n = self.int_cast(n, i32t, false, std::ptr::null());
            if n != int(i32t, 1) {
                size = if size == int(i32t, 1) { n } else { self.bin(op::MUL, n, size, 0, c"mallocsize".as_ptr()) };
            }
        }
        let mut f = self.libc(b"malloc", self.ctx.func(self.ctx.ptr(0), &[i32t], false));
        let c = self.call(op::CALL, self.ctx.func(self.ctx.ptr(0), &[i32t], false), f, &[size], &[], &[], name);
        LLVMSetTail(c);
        if f.kind == vk::FUNC {
            f.glob_mut().attrs.add(0, self.ctx.enum_attr("noalias"));
        }
        c
    }
    fn int_cast(self, v: V, t: T, signed: bool, name: *const c_char) -> V {
        let (a, b) = (v.ty.scalar().n, t.scalar().n);
        let o = if a > b { op::TRUNC } else if signed { op::SEXT } else { op::ZEXT };
        self.cast(o, v, t, name)
    }
    fn select_bits(self, v: V, t: T, o: u8, name: *const c_char) -> V {
        let same = v.ty.scalar().bits() == t.scalar().bits();
        self.cast(if same { op::BITCAST } else { o }, v, t, name)
    }
    fn mem_align(self, mut i: V, t: T) -> V {
        i.set_align(self.layout().align(t) as u64);
        i
    }
    fn string(self, s: *const c_char, name: *const c_char) -> V {
        let v = string(self.ctx, cstr(s), true);
        let mut g = module::add_global(self.module(), cstr(name), v.ty, 0);
        g.push_op(v);
        g.set_align(1);
        let x = g.glob_mut();
        x.linkage = 9;
        x.dso_local = true;
        x.constant = true;
        x.unnamed = 2;
        g
    }
    fn icmp(self, pred: u8, a: V, b: V, name: *const c_char) -> V {
        if let Some(v) = fold::icmp(pred, a, b) {
            return v;
        }
        let mut i = inst(op::ICMP, a.ty.with_scalar(self.ctx.int(1)), &[a, b]);
        i.pred = pred;
        self.insert(i, name)
    }
    fn atomic(self, mut i: V, order: c_int, scope: u32) -> V {
        i.order = order as u8;
        i.scope = scope as u8;
        i
    }
    fn cmpxchg(self, p: V, a: V, b: V, ok: c_int, fail: c_int, scope: u32) -> V {
        let c = self.ctx;
        let i = inst(op::CMPXCHG, c.strukt(&[a.ty, c.int(1)], false), &[p, a, b]);
        let mut i = self.atomic(i, ok, scope);
        i.order2 = fail as u8;
        i.set_align(self.layout().store_size(b.ty));
        self.insert(i, std::ptr::null())
    }
    fn rmw(self, o: c_int, p: V, v: V, order: c_int, scope: u32) -> V {
        let mut i = self.atomic(inst(op::ATOMICRMW, v.ty, &[p, v]), order, scope);
        i.pred = o as u8;
        i.set_align(self.layout().store_size(v.ty));
        self.insert(i, std::ptr::null())
    }
}

#[allow(non_snake_case)]
fn LLVMSetTail(mut c: V) {
    c.flags |= 1 << fl::TAIL_SHIFT;
}

macro_rules! bins {
    ($($name:ident $op:ident $flags:expr;)*) => {
        $(#[unsafe(no_mangle)] pub extern "C" fn $name(b: B, x: V, y: V, name: *const c_char) -> V { b.bin(op::$op, x, y, $flags, name) })*
    };
}
bins! {
    LLVMBuildAdd ADD 0; LLVMBuildNSWAdd ADD fl::NSW; LLVMBuildNUWAdd ADD fl::NUW; LLVMBuildFAdd FADD 0;
    LLVMBuildSub SUB 0; LLVMBuildNSWSub SUB fl::NSW; LLVMBuildNUWSub SUB fl::NUW; LLVMBuildFSub FSUB 0;
    LLVMBuildMul MUL 0; LLVMBuildNSWMul MUL fl::NSW; LLVMBuildNUWMul MUL fl::NUW; LLVMBuildFMul FMUL 0;
    LLVMBuildUDiv UDIV 0; LLVMBuildExactUDiv UDIV fl::EXACT; LLVMBuildSDiv SDIV 0; LLVMBuildExactSDiv SDIV fl::EXACT;
    LLVMBuildFDiv FDIV 0; LLVMBuildURem UREM 0; LLVMBuildSRem SREM 0; LLVMBuildFRem FREM 0;
    LLVMBuildShl SHL 0; LLVMBuildLShr LSHR 0; LLVMBuildAShr ASHR 0; LLVMBuildAnd AND 0; LLVMBuildOr OR 0; LLVMBuildXor XOR 0;
}

macro_rules! casts {
    ($($name:ident $op:ident;)*) => {
        $(#[unsafe(no_mangle)] pub extern "C" fn $name(b: B, v: V, t: T, name: *const c_char) -> V { b.cast(op::$op, v, t, name) })*
    };
}
casts! {
    LLVMBuildTrunc TRUNC; LLVMBuildZExt ZEXT; LLVMBuildSExt SEXT; LLVMBuildFPToUI FPTOUI; LLVMBuildFPToSI FPTOSI;
    LLVMBuildUIToFP UITOFP; LLVMBuildSIToFP SITOFP; LLVMBuildFPTrunc FPTRUNC; LLVMBuildFPExt FPEXT; LLVMBuildPtrToInt PTRTOINT;
    LLVMBuildIntToPtr INTTOPTR; LLVMBuildBitCast BITCAST; LLVMBuildAddrSpaceCast ADDRSPACECAST;
}

capi! {
    // ---- the builder ----
    fn LLVMCreateBuilderInContext(c: C) -> B {
        B(Box::into_raw(Box::new(Builder { ctx: c, block: V::NULL, at: V::NULL, head: false, loc: Md::NULL, fpmath: Md::NULL })))
    }
    fn LLVMCreateBuilder() -> B { LLVMCreateBuilderInContext(core::global_context()) }
    fn LLVMDisposeBuilder(b: B) { drop(unsafe { Box::from_raw(b.0) }); }
    fn LLVMGetBuilderContext(b: B) -> C { b.ctx }
    fn LLVMPositionBuilder(mut b: B, block: V, at: V) {
        b.block = block;
        b.at = at;
        b.head = false;
        // As LLVM, new instructions get the location of the one they are put before.
        if let Some(i) = at.some()
            && let Some(l) = i.metadata(0).some()
        {
            b.loc = l;
        }
    }
    fn LLVMPositionBuilderBeforeDbgRecords(mut b: B, block: V, at: V) {
        LLVMPositionBuilder(b, block, at);
        b.head = !at.is_null();
    }
    fn LLVMPositionBuilderBefore(b: B, at: V) { LLVMPositionBuilder(b, at.parent, at); }
    fn LLVMPositionBuilderBeforeInstrAndDbgRecords(b: B, at: V) { LLVMPositionBuilderBeforeDbgRecords(b, at.parent, at); }
    fn LLVMPositionBuilderAtEnd(b: B, block: V) { LLVMPositionBuilder(b, block, V::NULL); }
    fn LLVMGetInsertBlock(b: B) -> V { b.block }
    fn LLVMClearInsertionPosition(b: B) { LLVMPositionBuilder(b, V::NULL, V::NULL); }
    fn LLVMInsertIntoBuilder(b: B, i: V) {
        if !b.block.is_null() {
            i.insert_inst_at(b.block, b.at, b.head);
        }
        i.set_name(b"");
    }
    fn LLVMInsertIntoBuilderWithName(b: B, i: V, name: *const c_char) { b.insert(i, name); }
    fn LLVMGetCurrentDebugLocation2(b: B) -> Md { b.loc }
    fn LLVMSetCurrentDebugLocation2(mut b: B, loc: Md) { b.loc = loc; }
    fn LLVMSetInstDebugLocation(b: B, i: V) { b.locate(i); }
    fn LLVMAddMetadataToInst(b: B, i: V) { b.locate(i); }
    fn LLVMBuilderGetDefaultFPMathTag(b: B) -> Md { b.fpmath }
    fn LLVMBuilderSetDefaultFPMathTag(mut b: B, m: Md) { b.fpmath = m; }
    fn LLVMSetCurrentDebugLocation(mut b: B, l: V) { b.loc = if l.is_null() { Md::NULL } else { core::node_of(l) }; }
    fn LLVMGetCurrentDebugLocation(b: B) -> V { if b.loc.is_null() { V::NULL } else { b.ctx.md_as_value(b.loc) } }
    fn LLVMInsertExistingBasicBlockAfterInsertBlock(b: B, block: V) {
        block.insert_block(b.block.parent, b.block.next);
    }

    // ---- terminators ----
    fn LLVMBuildRetVoid(b: B) -> V { b.void(op::RET, &[]) }
    fn LLVMBuildRet(b: B, v: V) -> V { if v.is_null() { b.void(op::RET, &[]) } else { b.void(op::RET, &[v]) } }
    fn LLVMBuildAggregateRet(b: B, vals: *const V, n: c_uint) -> V {
        let t = b.block.parent.glob().ty.ret();
        let mut v = poison(t);
        for (i, &x) in list(vals, n as usize).iter().enumerate() {
            v = LLVMBuildInsertValue(b, v, x, i as c_uint, c"mrv".as_ptr());
        }
        b.void(op::RET, &[v])
    }
    fn LLVMBuildBr(b: B, to: V) -> V { b.void(op::BR, &[to]) }
    fn LLVMBuildCondBr(b: B, c: V, t: V, f: V) -> V { b.void(op::CONDBR, &[c, t, f]) }
    fn LLVMBuildSwitch(b: B, v: V, default: V, n: c_uint) -> V {
        let mut i = inst(op::SWITCH, b.ctx.types.void, &[v, default]);
        i.x = X::Cases(Vec::with_capacity(n as usize));
        b.insert(i, std::ptr::null())
    }
    fn LLVMBuildIndirectBr(b: B, a: V, _n: c_uint) -> V { b.void(op::INDIRECTBR, &[a]) }
    fn LLVMBuildUnreachable(b: B) -> V { b.void(op::UNREACHABLE, &[]) }
    fn LLVMBuildResume(b: B, v: V) -> V { b.void(op::RESUME, &[v]) }
    fn LLVMBuildInvoke2(b: B, t: T, f: V, args: *const V, n: c_uint, then: V, catch: V, name: *const c_char) -> V {
        b.call(op::INVOKE, t, f, list(args, n as usize), &[then, catch], &[], name)
    }
    fn LLVMBuildInvokeWithOperandBundles(b: B, t: T, f: V, args: *const V, n: c_uint, then: V, catch: V, bundles: *const *mut Bundle, nb: c_uint, name: *const c_char) -> V {
        b.call(op::INVOKE, t, f, list(args, n as usize), &[then, catch], list(bundles, nb as usize), name)
    }
    fn LLVMBuildCallBr(b: B, t: T, f: V, default: V, dests: *const V, nd: c_uint, args: *const V, n: c_uint, bundles: *const *mut Bundle, nb: c_uint, name: *const c_char) -> V {
        let mut d = vec![default];
        d.extend_from_slice(list(dests, nd as usize));
        b.call(op::CALLBR, t, f, list(args, n as usize), &d, list(bundles, nb as usize), name)
    }

    // ---- exceptions ----
    fn LLVMBuildLandingPad(b: B, t: T, personality: V, _n: c_uint, name: *const c_char) -> V {
        if !personality.is_null()
            && let Some(f) = b.block.parent.some()
        {
            values::set_func_op(f, 0, personality);
        }
        b.new(op::LANDINGPAD, t, &[], name)
    }
    fn LLVMBuildCleanupRet(b: B, pad: V, to: V) -> V {
        if to.is_null() { b.void(op::CLEANUPRET, &[pad]) } else { b.void(op::CLEANUPRET, &[pad, to]) }
    }
    fn LLVMBuildCatchRet(b: B, pad: V, to: V) -> V { b.void(op::CATCHRET, &[pad, to]) }
    fn LLVMBuildCatchPad(b: B, parent: V, args: *const V, n: c_uint, name: *const c_char) -> V { b.pad(op::CATCHPAD, parent, args, n, name) }
    fn LLVMBuildCleanupPad(b: B, parent: V, args: *const V, n: c_uint, name: *const c_char) -> V { b.pad(op::CLEANUPPAD, parent, args, n, name) }
    fn LLVMBuildCatchSwitch(b: B, parent: V, unwind: V, _n: c_uint, name: *const c_char) -> V {
        let parent = parent.some().unwrap_or_else(|| null(b.ctx.simple(tk::TOKEN)));
        let ops = if unwind.is_null() { vec![parent] } else { vec![parent, unwind] };
        let mut i = inst(op::CATCHSWITCH, b.ctx.simple(tk::TOKEN), &ops);
        i.num = !unwind.is_null() as u32;
        b.insert(i, name)
    }

    // ---- arithmetic ----
    fn LLVMBuildBinOp(b: B, o: c_int, x: V, y: V, name: *const c_char) -> V { b.bin(o as u8, x, y, 0, name) }
    fn LLVMBuildNeg(b: B, v: V, name: *const c_char) -> V { b.bin(op::SUB, null(v.ty), v, 0, name) }
    fn LLVMBuildNSWNeg(b: B, v: V, name: *const c_char) -> V { b.bin(op::SUB, null(v.ty), v, fl::NSW, name) }
    fn LLVMBuildNUWNeg(b: B, v: V, name: *const c_char) -> V {
        let mut r = b.bin(op::SUB, null(v.ty), v, 0, name);
        if r.is_inst() {
            r.set(fl::NUW, true);
        }
        r
    }
    fn LLVMBuildFNeg(b: B, v: V, name: *const c_char) -> V { fold::fneg(v).unwrap_or_else(|| b.new(op::FNEG, v.ty, &[v], name)) }
    fn LLVMBuildNot(b: B, v: V, name: *const c_char) -> V { b.bin(op::XOR, v, all_ones(v.ty), 0, name) }

    // ---- memory ----
    fn LLVMBuildMalloc(b: B, t: T, name: *const c_char) -> V { b.malloc(t, V::NULL, name) }
    fn LLVMBuildArrayMalloc(b: B, t: T, n: V, name: *const c_char) -> V { b.malloc(t, n, name) }
    fn LLVMBuildFree(b: B, p: V) -> V {
        let c = b.ctx;
        let t = c.func(c.types.void, &[c.ptr(0)], false);
        let r = b.call(op::CALL, t, b.libc(b"free", t), &[p], &[], &[], std::ptr::null());
        LLVMSetTail(r);
        r
    }
    fn LLVMBuildMemSet(b: B, p: V, v: V, n: V, align: c_uint) -> V {
        b.intrinsic(b"llvm.memset", &[p.ty, n.ty], &[p, v, n, int(b.ctx.int(1), 0)], &[align])
    }
    fn LLVMBuildMemCpy(b: B, d: V, da: c_uint, s: V, sa: c_uint, n: V) -> V {
        b.intrinsic(b"llvm.memcpy", &[d.ty, s.ty, n.ty], &[d, s, n, int(b.ctx.int(1), 0)], &[da, sa])
    }
    fn LLVMBuildMemMove(b: B, d: V, da: c_uint, s: V, sa: c_uint, n: V) -> V {
        b.intrinsic(b"llvm.memmove", &[d.ty, s.ty, n.ty], &[d, s, n, int(b.ctx.int(1), 0)], &[da, sa])
    }
    fn LLVMBuildAlloca(b: B, t: T, name: *const c_char) -> V { b.alloca(t, int(b.ctx.int(32), 1), name) }
    fn LLVMBuildArrayAlloca(b: B, t: T, n: V, name: *const c_char) -> V { b.alloca(t, n, name) }
    fn LLVMBuildLoad2(b: B, t: T, p: V, name: *const c_char) -> V { b.insert(b.mem_align(inst(op::LOAD, t, &[p]), t), name) }
    fn LLVMBuildStore(b: B, v: V, p: V) -> V {
        b.insert(b.mem_align(inst(op::STORE, b.ctx.types.void, &[v, p]), v.ty), std::ptr::null())
    }
    fn LLVMBuildGEP2(b: B, t: T, p: V, idx: *const V, n: c_uint, name: *const c_char) -> V { b.gep(t, p, list(idx, n as usize), 0, name) }
    fn LLVMBuildInBoundsGEP2(b: B, t: T, p: V, idx: *const V, n: c_uint, name: *const c_char) -> V {
        b.gep(t, p, list(idx, n as usize), fl::INBOUNDS | fl::NUSW, name)
    }
    fn LLVMBuildGEPWithNoWrapFlags(b: B, t: T, p: V, idx: *const V, n: c_uint, name: *const c_char, f: c_uint) -> V {
        b.gep(t, p, list(idx, n as usize), values::to_gep_flags(f), name)
    }
    fn LLVMBuildStructGEP2(b: B, t: T, p: V, i: c_uint, name: *const c_char) -> V {
        let i32t = b.ctx.int(32);
        b.gep(t, p, &[int(i32t, 0), int(i32t, i as u64)], fl::INBOUNDS | fl::NUSW | fl::NUW, name)
    }
    fn LLVMBuildGlobalString(b: B, s: *const c_char, name: *const c_char) -> V { b.string(s, name) }
    fn LLVMBuildGlobalStringPtr(b: B, s: *const c_char, name: *const c_char) -> V { b.string(s, name) }
    fn LLVMBuildFence(b: B, order: c_int, single: Bool, name: *const c_char) -> V {
        b.insert(b.atomic(inst(op::FENCE, b.ctx.types.void, &[]), order, (single == 0) as u32), name)
    }
    fn LLVMBuildFenceSyncScope(b: B, order: c_int, scope: c_uint, name: *const c_char) -> V {
        b.insert(b.atomic(inst(op::FENCE, b.ctx.types.void, &[]), order, scope), name)
    }
    fn LLVMBuildAtomicRMW(b: B, o: c_int, p: V, v: V, order: c_int, single: Bool) -> V { b.rmw(o, p, v, order, (single == 0) as u32) }
    fn LLVMBuildAtomicRMWSyncScope(b: B, o: c_int, p: V, v: V, order: c_int, scope: c_uint) -> V { b.rmw(o, p, v, order, scope) }
    fn LLVMBuildAtomicCmpXchg(b: B, p: V, x: V, y: V, ok: c_int, no: c_int, single: Bool) -> V { b.cmpxchg(p, x, y, ok, no, (single == 0) as u32) }
    fn LLVMBuildAtomicCmpXchgSyncScope(b: B, p: V, x: V, y: V, ok: c_int, no: c_int, scope: c_uint) -> V { b.cmpxchg(p, x, y, ok, no, scope) }

    // ---- conversions ----
    fn LLVMBuildZExtOrBitCast(b: B, v: V, t: T, name: *const c_char) -> V { b.select_bits(v, t, op::ZEXT, name) }
    fn LLVMBuildSExtOrBitCast(b: B, v: V, t: T, name: *const c_char) -> V { b.select_bits(v, t, op::SEXT, name) }
    fn LLVMBuildTruncOrBitCast(b: B, v: V, t: T, name: *const c_char) -> V { b.select_bits(v, t, op::TRUNC, name) }
    fn LLVMBuildCast(b: B, o: c_int, v: V, t: T, name: *const c_char) -> V { b.cast(o as u8, v, t, name) }
    fn LLVMBuildPointerCast(b: B, v: V, t: T, name: *const c_char) -> V {
        let o = match (v.ty.scalar().is_ptr(), t.scalar().is_int()) {
            (true, true) => op::PTRTOINT,
            (true, false) => op::ADDRSPACECAST,
            _ => op::INTTOPTR,
        };
        b.cast(o, v, t, name)
    }
    fn LLVMBuildIntCast2(b: B, v: V, t: T, signed: Bool, name: *const c_char) -> V { b.int_cast(v, t, signed != 0, name) }
    fn LLVMBuildIntCast(b: B, v: V, t: T, name: *const c_char) -> V { b.int_cast(v, t, true, name) }
    fn LLVMBuildFPCast(b: B, v: V, t: T, name: *const c_char) -> V {
        let (x, y) = (v.ty.scalar().bits(), t.scalar().bits());
        b.cast(if x > y { op::FPTRUNC } else { op::FPEXT }, v, t, name)
    }

    // ---- comparisons and the rest ----
    fn LLVMBuildICmp(b: B, pred: c_int, x: V, y: V, name: *const c_char) -> V { b.icmp(pred as u8, x, y, name) }
    fn LLVMBuildFCmp(b: B, pred: c_int, x: V, y: V, name: *const c_char) -> V {
        if let Some(v) = fold::fcmp(pred as u8, x, y) {
            return v;
        }
        let mut i = inst(op::FCMP, x.ty.with_scalar(b.ctx.int(1)), &[x, y]);
        i.pred = pred as u8;
        b.insert(i, name)
    }
    fn LLVMBuildPhi(b: B, t: T, name: *const c_char) -> V {
        let mut i = inst(op::PHI, t, &[]);
        i.x = X::Phi(Vec::new());
        b.insert(i, name)
    }
    fn LLVMBuildCall2(b: B, t: T, f: V, args: *const V, n: c_uint, name: *const c_char) -> V {
        b.call(op::CALL, t, f, list(args, n as usize), &[], &[], name)
    }
    fn LLVMBuildCallWithOperandBundles(b: B, t: T, f: V, args: *const V, n: c_uint, bundles: *const *mut Bundle, nb: c_uint, name: *const c_char) -> V {
        b.call(op::CALL, t, f, list(args, n as usize), &[], list(bundles, nb as usize), name)
    }
    fn LLVMBuildSelect(b: B, c: V, t: V, f: V, name: *const c_char) -> V {
        fold::select(c, t, f).unwrap_or_else(|| b.new(op::SELECT, t.ty, &[c, t, f], name))
    }
    fn LLVMBuildVAArg(b: B, l: V, t: T, name: *const c_char) -> V { b.new(op::VAARG, t, &[l], name) }
    fn LLVMBuildExtractElement(b: B, v: V, i: V, name: *const c_char) -> V {
        fold::extract_elt(v, i).unwrap_or_else(|| b.new(op::EXTRACTELT, v.ty.scalar(), &[v, i], name))
    }
    fn LLVMBuildInsertElement(b: B, v: V, e: V, i: V, name: *const c_char) -> V {
        fold::insert_elt(v, e, i).unwrap_or_else(|| b.new(op::INSERTELT, v.ty, &[v, e, i], name))
    }
    fn LLVMBuildShuffleVector(b: B, x: V, y: V, mask: V, name: *const c_char) -> V {
        let m = values::shuffle_mask(mask);
        if let Some(v) = fold::shuffle(x, y, &m) {
            return v;
        }
        let mut i = inst(op::SHUFFLE, values::shuffle_type(x.ty, mask.ty), &[x, y]);
        i.x = X::Mask(m.into());
        b.insert(i, name)
    }
    fn LLVMBuildExtractValue(b: B, v: V, i: c_uint, name: *const c_char) -> V {
        if let Some(r) = fold::extract_value(v, &[i]) {
            return r;
        }
        let mut r = inst(op::EXTRACTVALUE, v.ty.field(i as u64), &[v]);
        r.x = X::Idx([i].into());
        b.insert(r, name)
    }
    fn LLVMBuildInsertValue(b: B, v: V, e: V, i: c_uint, name: *const c_char) -> V {
        if let Some(r) = fold::insert_value(v, e, &[i]) {
            return r;
        }
        let mut r = inst(op::INSERTVALUE, v.ty, &[v, e]);
        r.x = X::Idx([i].into());
        b.insert(r, name)
    }
    fn LLVMBuildFreeze(b: B, v: V, name: *const c_char) -> V { b.new(op::FREEZE, v.ty, &[v], name) }
    fn LLVMBuildIsNull(b: B, v: V, name: *const c_char) -> V { b.icmp(32, v, null(v.ty), name) }
    fn LLVMBuildIsNotNull(b: B, v: V, name: *const c_char) -> V { b.icmp(33, v, null(v.ty), name) }
    fn LLVMBuildPtrDiff2(b: B, t: T, x: V, y: V, name: *const c_char) -> V {
        let i = b.ctx.int(b.layout().index_bits(0));
        let none = std::ptr::null();
        let (x, y) = (b.cast(op::PTRTOADDR, x, i, none), b.cast(op::PTRTOADDR, y, i, none));
        let size = b.layout().size(t);
        if size == 1 {
            return b.bin(op::SUB, x, y, 0, name);
        }
        let d = b.bin(op::SUB, x, y, 0, none);
        b.bin(op::SDIV, d, int(i, size), fl::EXACT, name)
    }
}

impl B {
    fn pad(self, o: u8, parent: V, args: *const V, n: c_uint, name: *const c_char) -> V {
        let token = self.ctx.simple(tk::TOKEN);
        let mut ops = list(args, n as usize).to_vec();
        ops.push(parent.some().unwrap_or_else(|| null(token)));
        self.new(o, token, &ops, name)
    }
}
