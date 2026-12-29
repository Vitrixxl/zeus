//! Core.h: metadata.
use super::*;
use crate::meta::*;
use crate::module;

/// What metadata seen as a value has for operands.
fn md_of(v: V) -> Md {
    if let X::Md(m) = v.x { m } else { Md::NULL }
}
fn shown(c: C, m: Md) -> V {
    match m.some() {
        None => V::NULL,
        Some(m) => m.val().filter(|v| v.is_const()).unwrap_or_else(|| c.md_as_value(m)),
    }
}
pub fn operand_count(v: V) -> usize {
    let m = md_of(v);
    if m.val().is_some() { 1 } else { m.ops().len() }
}
pub fn operand(v: V, i: usize) -> V {
    let m = md_of(v);
    m.val().unwrap_or_else(|| shown(v.ctx(), m.ops().get(i).copied().unwrap_or(Md::NULL)))
}
fn node(c: C, vals: &[V]) -> V {
    let ops: Vec<Md> = vals.iter().map(|&v| if v.is_null() { Md::NULL } else { c.md_val(v) }).collect();
    // A local value cannot be in a node: it stays alone.
    if let [m] = ops[..]
        && !m.is_null()
        && m.kind() == mk::LOCAL
    {
        return c.md_as_value(m);
    }
    c.md_as_value(c.md_node(&ops))
}

#[repr(C)]
pub struct Entry {
    kind: c_uint,
    md: Md,
}
fn entries(v: V, debug: bool, n: *mut usize) -> *mut Entry {
    let mut l: Vec<_> = v.mds.as_ref().map_or(Vec::new(), |m| m.iter().filter(|m| debug || m.0 != 0).copied().collect());
    l.sort_by_key(|m| m.0);
    put(n, l.len());
    // SAFETY: room for all of them.
    let p = unsafe { malloc((l.len() * size_of::<Entry>()).max(1)) }.cast::<Entry>();
    put_all(p, l.into_iter().map(|(kind, md)| Entry { kind, md }));
    p
}

capi! {
    fn LLVMMDStringInContext2(c: C, s: *const c_char, len: usize) -> Md { c.md_str(bytes(s, len)) }
    fn LLVMMDNodeInContext2(c: C, m: *const Md, n: usize) -> Md { c.md_node(list(m, n)) }
    fn LLVMMetadataAsValue(c: C, m: Md) -> V { c.md_as_value(m) }
    fn LLVMValueAsMetadata(v: V) -> Md { v.ctx().md_val(v) }
    fn LLVMGetMDString(v: V, len: *mut c_uint) -> *const c_char {
        match &md_of(v).x {
            MX::Str(s) => name_out(s, len),
            _ => {
                put(len, 0);
                std::ptr::null()
            }
        }
    }
    fn LLVMGetMDNodeNumOperands(v: V) -> c_uint { operand_count(v) as c_uint }
    fn LLVMGetMDNodeOperands(v: V, out: *mut V) { put_all(out, (0..operand_count(v)).map(|i| operand(v, i))); }
    fn LLVMReplaceMDNodeOperandWith(v: V, i: c_uint, m: Md) { md_of(v).set_op(i as usize, m); }
    fn LLVMMDStringInContext(c: C, s: *const c_char, len: c_uint) -> V { c.md_as_value(c.md_str(bytes(s, len as usize))) }
    fn LLVMMDString(s: *const c_char, len: c_uint) -> V { LLVMMDStringInContext(core::global_context(), s, len) }
    fn LLVMMDNodeInContext(c: C, vals: *const V, n: c_uint) -> V { node(c, list(vals, n as usize)) }
    fn LLVMMDNode(vals: *const V, n: c_uint) -> V { node(core::global_context(), list(vals, n as usize)) }

    fn LLVMHasMetadata(v: V) -> c_int { v.mds.is_some() as c_int }
    fn LLVMGetMetadata(v: V, kind: c_uint) -> V {
        let m = v.metadata(kind);
        if m.is_null() { V::NULL } else { v.ctx().md_as_value(m) }
    }
    fn LLVMSetMetadata(mut v: V, kind: c_uint, m: V) {
        v.set_metadata(kind, if m.is_null() { Md::NULL } else { core::node_of(m) });
    }
    fn LLVMInstructionGetAllMetadataOtherThanDebugLoc(v: V, n: *mut usize) -> *mut Entry { entries(v, false, n) }
    fn LLVMGlobalCopyAllMetadata(v: V, n: *mut usize) -> *mut Entry { entries(v, true, n) }
    fn LLVMDisposeValueMetadataEntries(e: *mut Entry) { unsafe { free(e.cast()) } }
    fn LLVMValueMetadataEntriesGetKind(e: *mut Entry, i: c_uint) -> c_uint { unsafe { (*e.add(i as usize)).kind } }
    fn LLVMValueMetadataEntriesGetMetadata(e: *mut Entry, i: c_uint) -> Md { unsafe { (*e.add(i as usize)).md } }
    fn LLVMGlobalSetMetadata(mut v: V, kind: c_uint, m: Md) { v.set_metadata(kind, m); }
    fn LLVMGlobalAddMetadata(mut v: V, kind: c_uint, m: Md) { v.mds.get_or_insert_default().push((kind, m)); }
    fn LLVMGlobalEraseMetadata(mut v: V, kind: c_uint) {
        while !v.metadata(kind).is_null() {
            v.set_metadata(kind, Md::NULL);
        }
    }
    fn LLVMGlobalClearMetadata(mut v: V) { v.mds = None; }
    fn LLVMGlobalAddDebugInfo(mut v: V, m: Md) { v.mds.get_or_insert_default().push((0, m)); }

    // ---- named metadata ----
    fn LLVMGetFirstNamedMetadata(m: M) -> NamedMd { m.named_md.first().copied().unwrap_or(NamedMd::NULL) }
    fn LLVMGetLastNamedMetadata(m: M) -> NamedMd { m.named_md.last().copied().unwrap_or(NamedMd::NULL) }
    fn LLVMGetNextNamedMetadata(n: NamedMd) -> NamedMd { beside(n, 1) }
    fn LLVMGetPreviousNamedMetadata(n: NamedMd) -> NamedMd { beside(n, -1) }
    fn LLVMGetNamedMetadata(m: M, name: *const c_char, len: usize) -> NamedMd {
        module::get_named_md(m, bytes(name, len)).unwrap_or(NamedMd::NULL)
    }
    fn LLVMGetOrInsertNamedMetadata(m: M, name: *const c_char, len: usize) -> NamedMd { module::named_md(m, bytes(name, len)) }
    fn LLVMGetNamedMetadataName(n: NamedMd, len: *mut usize) -> *const c_char { name_out(&n.name, len) }
    fn LLVMGetNamedMetadataNumOperands(m: M, name: *const c_char) -> c_uint {
        module::get_named_md(m, cstr(name)).map_or(0, |n| n.ops.len() as c_uint)
    }
    fn LLVMGetNamedMetadataOperands(m: M, name: *const c_char, out: *mut V) {
        if let Some(n) = module::get_named_md(m, cstr(name)) {
            put_all(out, n.ops.iter().map(|&o| m.ctx.md_as_value(o)));
        }
    }
    fn LLVMAddNamedMetadataOperand(m: M, name: *const c_char, v: V) {
        let mut n = module::named_md(m, cstr(name));
        if !v.is_null() {
            n.ops.push(core::node_of(v));
        }
    }
}

fn beside(n: NamedMd, by: isize) -> NamedMd {
    let l = &n.module.named_md;
    let i = l.iter().position(|&x| x == n).unwrap_or(usize::MAX - 1);
    l.get(i.wrapping_add_signed(by)).copied().unwrap_or(NamedMd::NULL)
}
