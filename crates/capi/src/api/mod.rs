//! The exported functions, one file per group of LLVM-C's headers.
pub mod attributes;
pub mod build;
pub mod core;
pub mod debuginfo;
pub mod engine;
pub mod error;
pub mod instructions;
pub mod io;
pub mod metadata;
pub mod object;
pub mod orc;
pub mod passes;
pub mod target;
pub mod values;

pub use crate::graph::*;
pub use crate::types::*;
pub use std::ffi::{c_char, c_int, c_uint, c_void};

pub type Bool = c_int;

/// Declares functions with LLVM-C's names and calling convention.
macro_rules! capi {
    ($($(#[$m:meta])* fn $name:ident($($args:tt)*) $(-> $r:ty)? $b:block)*) => {
        $($(#[$m])* #[unsafe(no_mangle)] pub extern "C" fn $name($($args)*) $(-> $r)? $b)*
    };
}
pub(crate) use capi;

unsafe extern "C" {
    pub fn malloc(n: usize) -> *mut c_void;
    pub fn free(p: *mut c_void);
    pub fn strlen(p: *const c_char) -> usize;
}

/// The bytes of a C string; none for a null pointer.
pub fn cstr<'a>(p: *const c_char) -> &'a [u8] {
    // SAFETY: the caller gives a NUL-terminated string.
    if p.is_null() { &[] } else { bytes(p, unsafe { strlen(p) }) }
}
pub fn bytes<'a>(p: *const c_char, n: usize) -> &'a [u8] {
    list(p.cast(), n)
}
/// An array argument.
pub fn list<'a, X>(p: *const X, n: usize) -> &'a [X] {
    // SAFETY: the caller gives `n` elements.
    if n == 0 { &[] } else { unsafe { std::slice::from_raw_parts(p, n) } }
}
/// Writes to an optional output argument.
pub fn put<X>(p: *mut X, x: X) {
    if !p.is_null() {
        // SAFETY: a place given by the caller.
        unsafe { p.write(x) }
    }
}
pub fn put_all<X>(p: *mut X, xs: impl IntoIterator<Item = X>) {
    for (i, x) in xs.into_iter().enumerate() {
        // SAFETY: the caller made room for all of them.
        unsafe { p.add(i).write(x) }
    }
}
/// A copy the caller frees with LLVMDisposeMessage, or `free`.
pub fn message(s: impl AsRef<[u8]>) -> *mut c_char {
    let s = s.as_ref();
    // SAFETY: room for the bytes and a NUL.
    unsafe {
        let p = malloc(s.len() + 1).cast::<u8>();
        std::ptr::copy_nonoverlapping(s.as_ptr(), p, s.len());
        p.add(s.len()).write(0);
        p.cast()
    }
}
/// A borrowed name with its length.
pub fn name_out<L: TryFrom<usize>>(n: &Name, len: *mut L) -> *const c_char {
    if let Ok(l) = L::try_from(n.bytes().len()) {
        put(len, l);
    }
    n.ptr().cast()
}
pub fn text(s: &[u8]) -> String {
    String::from_utf8_lossy(s).into_owned()
}
