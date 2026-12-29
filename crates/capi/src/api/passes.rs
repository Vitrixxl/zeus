//! Transforms/PassBuilder.h, Analysis.h and the pass managers of Core.h.
use super::error::*;
use super::target::Machine;
use super::*;
use crate::pipeline;
use crate::verify;

/// LLVMPassBuilderOptionsRef: accepted and ignored, except checking after the passes.
#[derive(Default)]
pub struct Options {
    verify: bool,
}

/// LLVMPassManagerRef: no pass can be added any more since LLVM 17's C API, so running one does nothing.
pub struct Manager;

fn run(m: M, f: V, passes: *const c_char, o: *const Options) -> Error {
    let r = pipeline::request(m, f, &text(cstr(passes)));
    // SAFETY: null or an object of LLVMCreatePassBuilderOptions.
    if r.is_ok() && !o.is_null() && unsafe { (*o).verify } {
        return result(verify::module(m));
    }
    result(r)
}

/// Setters for things Zeus decides by itself.
macro_rules! ignored {
    ($($n:ident)*) => { $(#[unsafe(no_mangle)] pub extern "C" fn $n(_o: *mut Options, _v: c_int) {})* };
}
ignored! {
    LLVMPassBuilderOptionsSetDebugLogging LLVMPassBuilderOptionsSetLoopInterleaving LLVMPassBuilderOptionsSetLoopVectorization
    LLVMPassBuilderOptionsSetSLPVectorization LLVMPassBuilderOptionsSetLoopUnrolling
    LLVMPassBuilderOptionsSetForgetAllSCEVInLoopUnroll LLVMPassBuilderOptionsSetLicmMssaOptCap
    LLVMPassBuilderOptionsSetLicmMssaNoAccForPromotionCap LLVMPassBuilderOptionsSetCallGraphProfile
    LLVMPassBuilderOptionsSetMergeFunctions LLVMPassBuilderOptionsSetInlinerThreshold
}

/// LLVMVerifierFailureAction: abort, print, or only return.
fn verdict(r: Result<(), String>, action: c_int, out: *mut *mut c_char) -> Bool {
    let bad = r.is_err();
    let s = r.err().unwrap_or_default();
    if bad && action != 2 {
        eprint!("{s}");
    }
    if bad && action == 0 {
        fatal("Broken module found, compilation aborted!");
    }
    put(out, message(s));
    bad as Bool
}

capi! {
    fn LLVMRunPasses(m: M, passes: *const c_char, _t: *mut Machine, o: *mut Options) -> Error { run(m, V::NULL, passes, o) }
    fn LLVMRunPassesOnFunction(f: V, passes: *const c_char, _t: *mut Machine, o: *mut Options) -> Error {
        run(f.glob().module, f, passes, o)
    }
    fn LLVMCreatePassBuilderOptions() -> *mut Options { Box::into_raw(Box::default()) }
    fn LLVMDisposePassBuilderOptions(o: *mut Options) { drop(unsafe { Box::from_raw(o) }); }
    fn LLVMPassBuilderOptionsSetVerifyEach(o: *mut Options, on: Bool) { unsafe { (*o).verify = on != 0 } }
    fn LLVMPassBuilderOptionsSetAAPipeline(_o: *mut Options, _s: *const c_char) {}

    fn LLVMVerifyModule(m: M, action: c_int, out: *mut *mut c_char) -> Bool { verdict(verify::module(m), action, out) }
    fn LLVMVerifyFunction(f: V, action: c_int) -> Bool { verdict(verify::function(f), action, std::ptr::null_mut()) }
    fn LLVMViewFunctionCFG(_f: V) {}
    fn LLVMViewFunctionCFGOnly(_f: V) {}

    fn LLVMCreatePassManager() -> *mut Manager { Box::into_raw(Box::new(Manager)) }
    fn LLVMCreateFunctionPassManagerForModule(_m: M) -> *mut Manager { LLVMCreatePassManager() }
    fn LLVMCreateFunctionPassManager(_m: M) -> *mut Manager { LLVMCreatePassManager() }
    fn LLVMRunPassManager(_p: *mut Manager, _m: M) -> Bool { 0 }
    fn LLVMInitializeFunctionPassManager(_p: *mut Manager) -> Bool { 0 }
    fn LLVMRunFunctionPassManager(_p: *mut Manager, _f: V) -> Bool { 0 }
    fn LLVMFinalizeFunctionPassManager(_p: *mut Manager) -> Bool { 0 }
    fn LLVMDisposePassManager(p: *mut Manager) { drop(unsafe { Box::from_raw(p) }); }
}
