//! Core.h: attributes of functions and calls.
use super::*;
use crate::attrs::{self, AttrList, AttrVal, STRING};

/// The attributes of a function or of a call.
fn of(v: V) -> &'static mut AttrList {
    let mut v = v;
    let l: *mut AttrList = if v.kind == vk::INST { &mut v.call_mut().attrs } else { &mut v.glob_mut().attrs };
    // SAFETY: used within one statement while the value is alive.
    unsafe { &mut *l }
}

capi! {
    fn LLVMGetEnumAttributeKindForName(name: *const c_char, len: usize) -> c_uint { attrs::kind_id(bytes(name, len)) }
    fn LLVMGetLastEnumAttributeKind() -> c_uint { attrs::kinds().len() as c_uint }
    fn LLVMCreateEnumAttribute(c: C, kind: c_uint, val: u64) -> A {
        match attrs::kinds()[kind as usize].1 {
            b'i' => c.attr(kind, AttrVal::Int(val)),
            b't' => c.attr(kind, AttrVal::Ty(T::NULL)),
            _ => c.attr(kind, AttrVal::None),
        }
    }
    fn LLVMGetEnumAttributeKind(a: A) -> c_uint { a.kind }
    fn LLVMGetEnumAttributeValue(a: A) -> u64 { if let AttrVal::Int(n) = a.val { n } else { 0 } }
    fn LLVMCreateTypeAttribute(c: C, kind: c_uint, t: T) -> A { c.attr(kind, AttrVal::Ty(t)) }
    fn LLVMGetTypeAttributeValue(a: A) -> T { if let AttrVal::Ty(t) = a.val { t } else { T::NULL } }
    fn LLVMCreateConstantRangeAttribute(c: C, kind: c_uint, bits: c_uint, lo: *const u64, hi: *const u64) -> A {
        let n = bits.div_ceil(64) as usize;
        c.attr(kind, AttrVal::Range(bits, list(lo, n).into(), list(hi, n).into()))
    }
    fn LLVMCreateDenormalFPEnvAttribute(c: C, out: c_uint, inp: c_uint, fout: c_uint, fin: c_uint) -> A {
        let v = out << 2 | inp | (fout << 2 | fin) << 4;
        c.attr(attrs::kind_id(b"denormal_fpenv"), AttrVal::Int(v as u64))
    }
    fn LLVMCreateStringAttribute(c: C, k: *const c_char, kl: c_uint, v: *const c_char, vl: c_uint) -> A {
        c.attr(STRING, AttrVal::Str(bytes(k, kl as usize).into(), bytes(v, vl as usize).into()))
    }
    fn LLVMGetStringAttributeKind(a: A, len: *mut c_uint) -> *const c_char { name_out(&a.text.0, len) }
    fn LLVMGetStringAttributeValue(a: A, len: *mut c_uint) -> *const c_char { name_out(&a.text.1, len) }
    fn LLVMIsEnumAttribute(a: A) -> Bool { matches!(a.val, AttrVal::None | AttrVal::Int(_)) as Bool }
    fn LLVMIsStringAttribute(a: A) -> Bool { (a.kind == STRING) as Bool }
    fn LLVMIsTypeAttribute(a: A) -> Bool { matches!(a.val, AttrVal::Ty(_)) as Bool }

    fn LLVMAddAttributeAtIndex(f: V, i: c_uint, a: A) { of(f).add(i, a); }
    fn LLVMGetAttributeCountAtIndex(f: V, i: c_uint) -> c_uint { of(f).at(i).len() as c_uint }
    fn LLVMGetAttributesAtIndex(f: V, i: c_uint, out: *mut A) { put_all(out, of(f).at(i).iter().copied()); }
    fn LLVMGetEnumAttributeAtIndex(f: V, i: c_uint, kind: c_uint) -> A { of(f).get(i, kind) }
    fn LLVMGetStringAttributeAtIndex(f: V, i: c_uint, k: *const c_char, len: c_uint) -> A {
        of(f).get_str(i, bytes(k, len as usize))
    }
    fn LLVMRemoveEnumAttributeAtIndex(f: V, i: c_uint, kind: c_uint) { of(f).remove(i, kind); }
    fn LLVMRemoveStringAttributeAtIndex(f: V, i: c_uint, k: *const c_char, len: c_uint) {
        of(f).remove_str(i, bytes(k, len as usize));
    }
    fn LLVMAddTargetDependentFunctionAttr(f: V, k: *const c_char, v: *const c_char) {
        of(f).add(attrs::FN, f.ctx().attr(STRING, AttrVal::Str(cstr(k).into(), cstr(v).into())));
    }
    fn LLVMSetParamAlignment(a: V, align: c_uint) {
        of(a.parent).add(a.num + 1, a.ctx().attr(attrs::kind_id(b"align"), AttrVal::Int(align as u64)));
    }

    fn LLVMAddCallSiteAttribute(c: V, i: c_uint, a: A) { of(c).add(i, a); }
    fn LLVMGetCallSiteAttributeCount(c: V, i: c_uint) -> c_uint { of(c).at(i).len() as c_uint }
    fn LLVMGetCallSiteAttributes(c: V, i: c_uint, out: *mut A) { put_all(out, of(c).at(i).iter().copied()); }
    fn LLVMGetCallSiteEnumAttribute(c: V, i: c_uint, kind: c_uint) -> A { of(c).get(i, kind) }
    fn LLVMGetCallSiteStringAttribute(c: V, i: c_uint, k: *const c_char, len: c_uint) -> A {
        of(c).get_str(i, bytes(k, len as usize))
    }
    fn LLVMRemoveCallSiteEnumAttribute(c: V, i: c_uint, kind: c_uint) { of(c).remove(i, kind); }
    fn LLVMRemoveCallSiteStringAttribute(c: V, i: c_uint, k: *const c_char, len: c_uint) {
        of(c).remove_str(i, bytes(k, len as usize));
    }
    fn LLVMSetInstrParamAlignment(c: V, i: c_uint, align: c_uint) {
        of(c).add(i, c.ctx().attr(attrs::kind_id(b"align"), AttrVal::Int(align as u64)));
    }
}
