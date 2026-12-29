//! Core.h: contexts, modules and types.
use super::error::*;
use super::*;
use crate::consts;
use crate::meta::*;
use crate::module;
use std::sync::OnceLock;

pub fn global_context() -> C {
    static G: OnceLock<C> = OnceLock::new();
    *G.get_or_init(Context::create)
}

capi! {
    // ---- contexts ----
    fn LLVMContextCreate() -> C { Context::create() }
    fn LLVMGetGlobalContext() -> C { global_context() }
    fn LLVMContextDispose(c: C) { Context::dispose(c); }
    fn LLVMContextSetDiagnosticHandler(mut c: C, h: Option<extern "C" fn(*mut Diagnostic, *mut c_void)>, ctx: *mut c_void) {
        c.diag = h;
        c.diag_ctx = ctx;
    }
    fn LLVMContextGetDiagnosticHandler(c: C) -> Option<extern "C" fn(*mut Diagnostic, *mut c_void)> { c.diag }
    fn LLVMContextGetDiagnosticContext(c: C) -> *mut c_void { c.diag_ctx }
    /// Never called: no compilation here is long enough to have to yield.
    fn LLVMContextSetYieldCallback(_c: C, _f: *mut c_void, _p: *mut c_void) {}
    fn LLVMContextShouldDiscardValueNames(c: C) -> Bool { c.discard_names as Bool }
    fn LLVMContextSetDiscardValueNames(mut c: C, on: Bool) { c.discard_names = on != 0; }
    fn LLVMGetMDKindIDInContext(c: C, name: *const c_char, len: c_uint) -> c_uint { c.md_kind(bytes(name, len as usize)) }
    fn LLVMGetMDKindID(name: *const c_char, len: c_uint) -> c_uint { global_context().md_kind(bytes(name, len as usize)) }
    fn LLVMGetSyncScopeID(mut c: C, name: *const c_char, len: usize) -> c_uint {
        let n = bytes(name, len);
        if let Some(i) = c.scopes.iter().position(|s| s == n) {
            return i as c_uint;
        }
        c.scopes.push(n.to_vec());
        c.scopes.len() as c_uint - 1
    }

    // ---- modules ----
    fn LLVMModuleCreateWithName(id: *const c_char) -> M { module::create(global_context(), cstr(id)) }
    fn LLVMModuleCreateWithNameInContext(id: *const c_char, c: C) -> M { module::create(c, cstr(id)) }
    fn LLVMCloneModule(m: M) -> M { module::clone(m) }
    fn LLVMDisposeModule(m: M) { module::dispose(m); }
    fn LLVMIsNewDbgInfoFormat(_m: M) -> Bool { 1 }
    fn LLVMSetIsNewDbgInfoFormat(_m: M, _on: Bool) {}
    fn LLVMGetModuleIdentifier(m: M, len: *mut usize) -> *const c_char { name_out(&m.id, len) }
    fn LLVMSetModuleIdentifier(mut m: M, id: *const c_char, len: usize) { m.id = Name::new(bytes(id, len)); }
    fn LLVMGetSourceFileName(m: M, len: *mut usize) -> *const c_char { name_out(&m.source, len) }
    fn LLVMSetSourceFileName(mut m: M, name: *const c_char, len: usize) { m.source = Name::new(bytes(name, len)); }
    fn LLVMGetDataLayoutStr(m: M) -> *const c_char { m.layout.ptr().cast() }
    fn LLVMGetDataLayout(m: M) -> *const c_char { m.layout.ptr().cast() }
    fn LLVMSetDataLayout(mut m: M, s: *const c_char) {
        match crate::layout::DataLayout::parse(cstr(s)) {
            Ok(d) => {
                m.layout = Name::new(cstr(s));
                m.dl = Some(Box::new(d));
            }
            Err(e) => fatal(&e),
        }
    }
    fn LLVMGetTarget(m: M) -> *const c_char { m.triple.ptr().cast() }
    fn LLVMSetTarget(mut m: M, s: *const c_char) { m.triple = Name::new(cstr(s)); }
    fn LLVMGetModuleContext(m: M) -> C { m.ctx }
    fn LLVMGetTypeByName(m: M, name: *const c_char) -> T { LLVMGetTypeByName2(m.ctx, name) }
    fn LLVMGetTypeByName2(c: C, name: *const c_char) -> T { c.types.named.get(cstr(name)).copied().unwrap_or(T::NULL) }

    fn LLVMDumpModule(m: M) {
        crate::pipeline::finish(m);
        eprint!("{}", text(&crate::print::module(m, true)));
    }
    fn LLVMPrintModuleToString(m: M) -> *mut c_char {
        crate::pipeline::finish(m);
        message(crate::print::module(m, false))
    }
    /// True on failure.
    fn LLVMPrintModuleToFile(m: M, file: *const c_char, err: *mut *mut c_char) -> Bool {
        crate::pipeline::finish(m);
        match io::write_file(cstr(file), &crate::print::module(m, false)) {
            Ok(()) => 0,
            Err(e) => {
                put(err, message(e));
                1
            }
        }
    }

    fn LLVMGetModuleInlineAsm(mut m: M, len: *mut usize) -> *const c_char {
        m.scratch = Name::new(&m.asm.iter().flat_map(|a| &a.1).copied().collect::<Vec<u8>>());
        name_out(&m.scratch, len)
    }
    fn LLVMSetModuleInlineAsm(m: M, s: *const c_char) { set_asm(m, cstr(s)); }
    fn LLVMSetModuleInlineAsm2(m: M, s: *const c_char, len: usize) { set_asm(m, bytes(s, len)); }
    fn LLVMAppendModuleInlineAsm(m: M, s: *const c_char, len: usize) { m.append_asm(b"", bytes(s, len)); }

    // ---- module flags ----
    fn LLVMGetModuleFlag(m: M, key: *const c_char, len: usize) -> Md {
        let k = bytes(key, len);
        flags(m).into_iter().find(|f| f.1 == k).map_or(Md::NULL, |f| f.2)
    }
    fn LLVMAddModuleFlag(m: M, how: c_uint, key: *const c_char, len: usize, val: Md) {
        let c = m.ctx;
        let how = c.md_val(consts::int(c.int(32), how as u64 + 1));
        let mut n = module::named_md(m, b"llvm.module.flags");
        n.ops.push(c.md_node(&[how, c.md_str(bytes(key, len)), val]));
    }
    fn LLVMCopyModuleFlagsMetadata(m: M, len: *mut usize) -> *mut FlagEntry {
        let l = flags(m);
        put(len, l.len());
        // SAFETY: room for all of them.
        let p = unsafe { malloc((l.len() * size_of::<FlagEntry>()).max(1)) }.cast::<FlagEntry>();
        put_all(p, l.into_iter().map(|(how, key, val)| FlagEntry {
            how: how as c_uint - 1,
            key: key.as_ptr().cast(),
            len: key.len(),
            val,
        }));
        p
    }
    fn LLVMDisposeModuleFlagsMetadata(e: *mut FlagEntry) { unsafe { free(e.cast()) } }
    fn LLVMModuleFlagEntriesGetFlagBehavior(e: *mut FlagEntry, i: c_uint) -> c_uint { unsafe { (*e.add(i as usize)).how } }
    fn LLVMModuleFlagEntriesGetKey(e: *mut FlagEntry, i: c_uint, len: *mut usize) -> *const c_char {
        let e = unsafe { &*e.add(i as usize) };
        put(len, e.len);
        e.key
    }
    fn LLVMModuleFlagEntriesGetMetadata(e: *mut FlagEntry, i: c_uint) -> Md { unsafe { (*e.add(i as usize)).val } }

    // ---- types ----
    fn LLVMGetTypeKind(t: T) -> c_int { t.kind as c_int }
    fn LLVMTypeIsSized(t: T) -> Bool { t.is_sized() as Bool }
    fn LLVMGetTypeContext(t: T) -> C { t.ctx }
    fn LLVMDumpType(t: T) { eprint!("{}", text(&crate::print::type_text(t))); }
    fn LLVMPrintTypeToString(t: T) -> *mut c_char { message(crate::print::type_text(t)) }

    fn LLVMByteTypeInContext(c: C, n: c_uint) -> T { c.byte(n) }
    fn LLVMGetByteTypeWidth(t: T) -> c_uint { t.n as c_uint }
    fn LLVMInt1TypeInContext(c: C) -> T { c.int(1) }
    fn LLVMInt8TypeInContext(c: C) -> T { c.int(8) }
    fn LLVMInt16TypeInContext(c: C) -> T { c.int(16) }
    fn LLVMInt32TypeInContext(c: C) -> T { c.int(32) }
    fn LLVMInt64TypeInContext(c: C) -> T { c.int(64) }
    fn LLVMInt128TypeInContext(c: C) -> T { c.int(128) }
    fn LLVMIntTypeInContext(c: C, n: c_uint) -> T { c.int(n) }
    fn LLVMInt1Type() -> T { global_context().int(1) }
    fn LLVMInt8Type() -> T { global_context().int(8) }
    fn LLVMInt16Type() -> T { global_context().int(16) }
    fn LLVMInt32Type() -> T { global_context().int(32) }
    fn LLVMInt64Type() -> T { global_context().int(64) }
    fn LLVMInt128Type() -> T { global_context().int(128) }
    fn LLVMIntType(n: c_uint) -> T { global_context().int(n) }
    fn LLVMGetIntTypeWidth(t: T) -> c_uint { t.n as c_uint }

    fn LLVMHalfTypeInContext(c: C) -> T { c.simple(tk::HALF) }
    fn LLVMBFloatTypeInContext(c: C) -> T { c.simple(tk::BFLOAT) }
    fn LLVMFloatTypeInContext(c: C) -> T { c.simple(tk::FLOAT) }
    fn LLVMDoubleTypeInContext(c: C) -> T { c.simple(tk::DOUBLE) }
    fn LLVMX86FP80TypeInContext(c: C) -> T { c.simple(tk::F80) }
    fn LLVMFP128TypeInContext(c: C) -> T { c.simple(tk::F128) }
    fn LLVMPPCFP128TypeInContext(c: C) -> T { c.simple(tk::PPC128) }
    fn LLVMHalfType() -> T { global_context().simple(tk::HALF) }
    fn LLVMBFloatType() -> T { global_context().simple(tk::BFLOAT) }
    fn LLVMFloatType() -> T { global_context().simple(tk::FLOAT) }
    fn LLVMDoubleType() -> T { global_context().simple(tk::DOUBLE) }
    fn LLVMX86FP80Type() -> T { global_context().simple(tk::F80) }
    fn LLVMFP128Type() -> T { global_context().simple(tk::F128) }
    fn LLVMPPCFP128Type() -> T { global_context().simple(tk::PPC128) }
    fn LLVMVoidTypeInContext(c: C) -> T { c.simple(tk::VOID) }
    fn LLVMLabelTypeInContext(c: C) -> T { c.simple(tk::LABEL) }
    fn LLVMX86AMXTypeInContext(c: C) -> T { c.simple(tk::AMX) }
    fn LLVMTokenTypeInContext(c: C) -> T { c.simple(tk::TOKEN) }
    fn LLVMMetadataTypeInContext(c: C) -> T { c.simple(tk::METADATA) }
    fn LLVMVoidType() -> T { global_context().simple(tk::VOID) }
    fn LLVMLabelType() -> T { global_context().simple(tk::LABEL) }
    fn LLVMX86AMXType() -> T { global_context().simple(tk::AMX) }

    fn LLVMFunctionType(ret: T, params: *const T, n: c_uint, vararg: Bool) -> T {
        ret.ctx.func(ret, list(params, n as usize), vararg != 0)
    }
    fn LLVMIsFunctionVarArg(t: T) -> Bool { t.flag as Bool }
    fn LLVMGetReturnType(t: T) -> T { t.ret() }
    fn LLVMCountParamTypes(t: T) -> c_uint { t.params().len() as c_uint }
    fn LLVMGetParamTypes(t: T, out: *mut T) { put_all(out, t.params().iter().copied()); }

    fn LLVMStructTypeInContext(c: C, e: *const T, n: c_uint, packed: Bool) -> T { c.strukt(list(e, n as usize), packed != 0) }
    fn LLVMStructType(e: *const T, n: c_uint, packed: Bool) -> T { global_context().strukt(list(e, n as usize), packed != 0) }
    fn LLVMStructCreateNamed(c: C, name: *const c_char) -> T { c.named(cstr(name)) }
    fn LLVMGetStructName(t: T) -> *const c_char {
        if t.name.is_empty() { std::ptr::null() } else { t.name.ptr().cast() }
    }
    fn LLVMStructSetBody(mut t: T, e: *const T, n: c_uint, packed: Bool) {
        t.subs = list(e, n as usize).to_vec();
        t.flag = packed != 0;
        t.has_body = true;
    }
    fn LLVMCountStructElementTypes(t: T) -> c_uint { t.subs.len() as c_uint }
    fn LLVMGetStructElementTypes(t: T, out: *mut T) { put_all(out, t.subs.iter().copied()); }
    fn LLVMStructGetTypeAtIndex(t: T, i: c_uint) -> T { t.subs.get(i as usize).copied().unwrap_or(T::NULL) }
    fn LLVMIsPackedStruct(t: T) -> Bool { t.flag as Bool }
    fn LLVMIsOpaqueStruct(t: T) -> Bool { !t.has_body as Bool }
    fn LLVMIsLiteralStruct(t: T) -> Bool { !t.identified as Bool }
    fn LLVMGetElementType(t: T) -> T { t.elem() }
    fn LLVMGetSubtypes(t: T, out: *mut T) { put_all(out, t.subs.iter().copied()); }
    fn LLVMGetNumContainedTypes(t: T) -> c_uint { t.subs.len() as c_uint }
    fn LLVMArrayType(e: T, n: c_uint) -> T { e.ctx.array(e, n as u64) }
    fn LLVMArrayType2(e: T, n: u64) -> T { e.ctx.array(e, n) }
    fn LLVMGetArrayLength(t: T) -> c_uint { t.n as c_uint }
    fn LLVMGetArrayLength2(t: T) -> u64 { t.n }
    fn LLVMPointerType(e: T, space: c_uint) -> T { e.ctx.ptr(space) }
    fn LLVMPointerTypeIsOpaque(_t: T) -> Bool { 1 }
    fn LLVMPointerTypeInContext(c: C, space: c_uint) -> T { c.ptr(space) }
    fn LLVMGetPointerAddressSpace(t: T) -> c_uint { t.scalar().n as c_uint }
    fn LLVMVectorType(e: T, n: c_uint) -> T { e.ctx.vec(e, n) }
    fn LLVMScalableVectorType(e: T, n: c_uint) -> T { e.ctx.scalable(e, n) }
    fn LLVMGetVectorSize(t: T) -> c_uint { t.n as c_uint }

    fn LLVMTargetExtTypeInContext(c: C, name: *const c_char, types: *const T, nt: c_uint, ints: *const c_uint, ni: c_uint) -> T {
        c.target(cstr(name), list(types, nt as usize), list(ints, ni as usize))
    }
    fn LLVMGetTargetExtTypeName(t: T) -> *const c_char { t.name.ptr().cast() }
    fn LLVMGetTargetExtTypeNumTypeParams(t: T) -> c_uint { t.subs.len() as c_uint }
    fn LLVMGetTargetExtTypeTypeParam(t: T, i: c_uint) -> T { t.subs[i as usize] }
    fn LLVMGetTargetExtTypeNumIntParams(t: T) -> c_uint { t.ints.len() as c_uint }
    fn LLVMGetTargetExtTypeIntParam(t: T, i: c_uint) -> c_uint { t.ints[i as usize] }

    // ---- comdats ----
    fn LLVMGetOrInsertComdat(m: M, name: *const c_char) -> Cd { module::comdat(m, cstr(name)) }
    fn LLVMGetComdat(v: V) -> Cd { v.glob().comdat }
    fn LLVMSetComdat(mut v: V, c: Cd) { v.glob_mut().comdat = c; }
    fn LLVMGetComdatSelectionKind(c: Cd) -> c_uint { c.kind }
    fn LLVMSetComdatSelectionKind(mut c: Cd, k: c_uint) { c.kind = k; }

    // ---- module providers ----
    fn LLVMCreateModuleProviderForExistingModule(m: M) -> M { m }
    fn LLVMDisposeModuleProvider(m: M) { module::dispose(m); }

    // ---- linking ----
    /// True on failure; the source module is gone in both cases.
    fn LLVMLinkModules2(dst: M, src: M) -> Bool {
        let c = dst.ctx;
        match module::link(dst, src) {
            Ok(()) => 0,
            Err(e) => {
                if c.modules.contains(&src) {
                    module::dispose(src);
                }
                diagnose(c, 0, &e);
                1
            }
        }
    }
}

#[repr(C)]
pub struct FlagEntry {
    how: c_uint,
    key: *const c_char,
    len: usize,
    val: Md,
}

fn flags(m: M) -> Vec<(u64, &'static [u8], Md)> {
    module::get_named_md(m, b"llvm.module.flags").map_or(Vec::new(), |n| n.ops.iter().filter_map(|&f| module::flag(f)).collect())
}

fn set_asm(mut m: M, s: &[u8]) {
    m.asm.clear();
    m.append_asm(b"", s);
}

/// The node an old-style metadata argument stands for.
pub fn node_of(v: V) -> Md {
    let X::Md(m) = v.x else { return Md::NULL };
    if m.is_node() { m } else { m.ctx.md_node(&[m]) }
}
