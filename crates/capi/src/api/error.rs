//! Error.h, ErrorHandling.h, Support.h, diagnostics and messages.
use super::*;
use std::sync::Mutex;
use std::sync::atomic::{AtomicPtr, Ordering};

/// LLVMErrorRef; null is success.
pub type Error = *mut String;

pub fn fail(s: impl Into<String>) -> Error {
    Box::into_raw(Box::new(s.into()))
}
pub fn result(r: Result<(), String>) -> Error {
    r.map_or_else(fail, |()| std::ptr::null_mut())
}
pub fn take(e: Error) -> Option<String> {
    // SAFETY: made by `fail`, consumed once.
    if e.is_null() { None } else { Some(*unsafe { Box::from_raw(e) }) }
}

pub struct Diagnostic {
    pub text: String,
    /// LLVMDiagnosticSeverity.
    pub severity: c_int,
}

/// Tells the context's handler, or stderr, as LLVM does.
pub fn diagnose(c: C, severity: c_int, text: &str) {
    match c.diag {
        Some(h) => {
            let mut d = Diagnostic { text: text.into(), severity };
            h(&mut d, c.diag_ctx);
        }
        None => eprintln!("{}: {text}", ["error", "warning", "remark", "note"][severity as usize & 3]),
    }
}

static FATAL: AtomicPtr<c_void> = AtomicPtr::new(std::ptr::null_mut());

/// What LLVM does with an error it cannot return.
pub fn fatal(s: &str) -> ! {
    let h = FATAL.load(Ordering::Relaxed);
    if !h.is_null() {
        // SAFETY: set by LLVMInstallFatalErrorHandler.
        let h: extern "C" fn(*const c_char) = unsafe { std::mem::transmute(h) };
        h(message(s));
    }
    eprintln!("LLVM ERROR: {s}");
    std::process::abort()
}

/// The end of every function of LLVM-C that Zeus does not have.
#[cold]
pub fn missing(name: &str) -> ! {
    eprintln!("zeus: {name} is not implemented");
    std::process::abort()
}

/// Addresses given by LLVMAddSymbol, looked up before those of the process.
pub static SYMBOLS: Mutex<Vec<(Vec<u8>, usize)>> = Mutex::new(Vec::new());

unsafe extern "C" {
    fn dlopen(file: *const c_char, flags: c_int) -> *mut c_void;
    fn dlsym(handle: *mut c_void, name: *const c_char) -> *mut c_void;
}
/// The address of a symbol of this process.
pub fn process_symbol(name: &[u8]) -> usize {
    if let Some(s) = SYMBOLS.lock().unwrap().iter().rev().find(|s| s.0 == name) {
        return s.1;
    }
    let n = Name::new(name);
    // SAFETY: a NUL-terminated name; the null handle means the whole process.
    unsafe { dlsym(std::ptr::null_mut(), n.ptr().cast()) as usize }
}

capi! {
    fn LLVMGetErrorTypeId(_e: Error) -> *const c_void { string_error_id() }
    fn LLVMConsumeError(e: Error) { drop(take(e)); }
    fn LLVMCantFail(e: Error) {
        if let Some(s) = take(e) {
            fatal(&format!("LLVMCantFail called on failure value: {s}"));
        }
    }
    fn LLVMGetErrorMessage(e: Error) -> *mut c_char { message(take(e).unwrap_or_default()) }
    fn LLVMDisposeErrorMessage(m: *mut c_char) { unsafe { free(m.cast()) } }
    fn LLVMGetStringErrorTypeId() -> *const c_void { string_error_id() }
    fn LLVMCreateStringError(m: *const c_char) -> Error { fail(text(cstr(m))) }

    fn LLVMInstallFatalErrorHandler(h: *mut c_void) { FATAL.store(h, Ordering::Relaxed); }
    fn LLVMResetFatalErrorHandler() { FATAL.store(std::ptr::null_mut(), Ordering::Relaxed); }
    fn LLVMEnablePrettyStackTrace() {}

    /// True on failure.
    fn LLVMLoadLibraryPermanently(file: *const c_char) -> Bool {
        const NOW_GLOBAL: c_int = 0x102;
        // SAFETY: loading is what was asked.
        unsafe { dlopen(file, NOW_GLOBAL).is_null() as Bool }
    }
    fn LLVMParseCommandLineOptions(_argc: c_int, _argv: *const *const c_char, _overview: *const c_char) {}
    fn LLVMSearchForAddressOfSymbol(name: *const c_char) -> *mut c_void { process_symbol(cstr(name)) as *mut c_void }
    fn LLVMAddSymbol(name: *const c_char, value: *mut c_void) {
        SYMBOLS.lock().unwrap().push((cstr(name).to_vec(), value as usize));
    }

    fn LLVMCreateMessage(m: *const c_char) -> *mut c_char { message(cstr(m)) }
    fn LLVMDisposeMessage(m: *mut c_char) { unsafe { free(m.cast()) } }

    fn LLVMGetDiagInfoDescription(d: *mut Diagnostic) -> *mut c_char { message(unsafe { &(*d).text }) }
    fn LLVMGetDiagInfoSeverity(d: *mut Diagnostic) -> c_int { unsafe { (*d).severity } }

    fn LLVMShutdown() {}
    fn LLVMGetVersion(major: *mut c_uint, minor: *mut c_uint, patch: *mut c_uint) {
        put(major, 23);
        put(minor, 1);
        put(patch, 7);
    }
    fn LLVMStartMultithreaded() -> Bool { 1 }
    fn LLVMStopMultithreaded() {}
    fn LLVMIsMultithreaded() -> Bool { 1 }
}

fn string_error_id() -> *const c_void {
    static ID: u8 = 0;
    (&raw const ID).cast()
}
