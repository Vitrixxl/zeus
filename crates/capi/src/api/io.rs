//! Memory buffers, BitReader.h, IRReader.h and BitWriter.h.
use super::error::*;
use super::*;

/// LLVMMemoryBufferRef.
pub struct Buffer {
    data: Data,
    pub name: Name,
}
enum Data {
    /// With a NUL after the last byte.
    Own(Vec<u8>),
    /// Memory of the caller.
    Borrowed(*const u8, usize),
}
impl Buffer {
    pub fn new(mut data: Vec<u8>, name: &[u8]) -> *mut Buffer {
        data.push(0);
        Box::into_raw(Box::new(Buffer { data: Data::Own(data), name: Name::new(name) }))
    }
    pub fn bytes(&self) -> &[u8] {
        match &self.data {
            Data::Own(v) => &v[..v.len() - 1],
            Data::Borrowed(p, n) => list(*p, *n),
        }
    }
}
/// A buffer whose ownership the function takes.
pub fn take_buffer(b: *mut Buffer) -> Box<Buffer> {
    unsafe { Box::from_raw(b) }
}

fn path(p: &[u8]) -> std::path::PathBuf {
    use std::os::unix::ffi::OsStrExt;
    std::ffi::OsStr::from_bytes(p).into()
}
/// "-" is the standard output.
pub fn write_file(p: &[u8], data: &[u8]) -> Result<(), String> {
    use std::io::Write;
    let r = if p == b"-" { std::io::stdout().write_all(data) } else { std::fs::write(path(p), data) };
    r.map_err(|e| os_error(&e))
}
/// As strerror words it.
pub fn os_error(e: &std::io::Error) -> String {
    let s = e.to_string();
    s.split(" (os error").next().unwrap_or(&s).to_string()
}
fn write_fd(fd: c_int, close: bool, data: &[u8]) -> c_int {
    use std::io::Write;
    use std::os::fd::FromRawFd;
    // SAFETY: a descriptor of the caller, kept open unless it said otherwise.
    let mut f = std::mem::ManuallyDrop::new(unsafe { std::fs::File::from_raw_fd(fd) });
    let r = f.write_all(data);
    if close {
        drop(std::mem::ManuallyDrop::into_inner(f));
    }
    if r.is_ok() { 0 } else { -1 }
}

/// Text or bitcode, told by the first bytes.
fn parse(c: C, b: &Buffer) -> Result<M, String> {
    crate::raise::read(c, b.bytes(), b.name.bytes())
}
/// Old functions return the message, new ones tell the context.
fn parse_to(c: C, b: &Buffer, out: *mut M, err: Option<*mut *mut c_char>) -> Bool {
    match parse(c, b) {
        Ok(m) => {
            put(out, m);
            0
        }
        Err(e) => {
            put(out, M::NULL);
            match err {
                Some(p) => put(p, message(e)),
                None => diagnose(c, 0, &e),
            }
            1
        }
    }
}

/// What LLVMWriteBitcode* write. What has no bitcode form here is written as text, which LLVM's readers accept too.
fn bitcode(m: M) -> Vec<u8> {
    crate::finish::module(m);
    crate::bitwrite::write(m).unwrap_or_else(|_| crate::print::module(m, false))
}

capi! {
    // ---- memory buffers ----
    fn LLVMCreateMemoryBufferWithContentsOfFile(p: *const c_char, out: *mut *mut Buffer, err: *mut *mut c_char) -> Bool {
        match std::fs::read(path(cstr(p))) {
            Ok(d) => {
                put(out, Buffer::new(d, cstr(p)));
                0
            }
            Err(e) => {
                put(err, message(os_error(&e)));
                1
            }
        }
    }
    fn LLVMCreateMemoryBufferWithSTDIN(out: *mut *mut Buffer, err: *mut *mut c_char) -> Bool {
        let mut d = Vec::new();
        match std::io::Read::read_to_end(&mut std::io::stdin(), &mut d) {
            Ok(_) => {
                put(out, Buffer::new(d, b"<stdin>"));
                0
            }
            Err(e) => {
                put(err, message(os_error(&e)));
                1
            }
        }
    }
    fn LLVMCreateMemoryBufferWithMemoryRange(p: *const c_char, n: usize, name: *const c_char, _nul: Bool) -> *mut Buffer {
        Box::into_raw(Box::new(Buffer { data: Data::Borrowed(p.cast(), n), name: Name::new(cstr(name)) }))
    }
    fn LLVMCreateMemoryBufferWithMemoryRangeCopy(p: *const c_char, n: usize, name: *const c_char) -> *mut Buffer {
        Buffer::new(bytes(p, n).to_vec(), cstr(name))
    }
    fn LLVMGetBufferStart(b: *mut Buffer) -> *const c_char { unsafe { (*b).bytes().as_ptr().cast() } }
    fn LLVMGetBufferSize(b: *mut Buffer) -> usize { unsafe { (*b).bytes().len() } }
    fn LLVMDisposeMemoryBuffer(b: *mut Buffer) { if !b.is_null() { drop(take_buffer(b)); } }

    // ---- readers ----
    /// Takes the buffer.
    fn LLVMParseIRInContext(c: C, b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool {
        parse_to(c, &take_buffer(b), out, Some(err))
    }
    fn LLVMParseIRInContext2(c: C, b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool {
        parse_to(c, unsafe { &*b }, out, Some(err))
    }
    fn LLVMParseBitcode(b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool {
        parse_to(core::global_context(), unsafe { &*b }, out, Some(err))
    }
    fn LLVMParseBitcode2(b: *mut Buffer, out: *mut M) -> Bool { parse_to(core::global_context(), unsafe { &*b }, out, None) }
    fn LLVMParseBitcodeInContext(c: C, b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool {
        parse_to(c, unsafe { &*b }, out, Some(err))
    }
    fn LLVMParseBitcodeInContext2(c: C, b: *mut Buffer, out: *mut M) -> Bool { parse_to(c, unsafe { &*b }, out, None) }
    /// Takes the buffer when it succeeds.
    fn LLVMGetBitcodeModuleInContext(c: C, b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool { lazy(c, b, out, Some(err)) }
    fn LLVMGetBitcodeModuleInContext2(c: C, b: *mut Buffer, out: *mut M) -> Bool { lazy(c, b, out, None) }
    fn LLVMGetBitcodeModule(b: *mut Buffer, out: *mut M, err: *mut *mut c_char) -> Bool { lazy(core::global_context(), b, out, Some(err)) }
    fn LLVMGetBitcodeModule2(b: *mut Buffer, out: *mut M) -> Bool { lazy(core::global_context(), b, out, None) }

    // ---- writers ----
    fn LLVMWriteBitcodeToFile(m: M, p: *const c_char) -> c_int { if write_file(cstr(p), &bitcode(m)).is_ok() { 0 } else { -1 } }
    fn LLVMWriteBitcodeToFD(m: M, fd: c_int, close: c_int, _unbuffered: c_int) -> c_int { write_fd(fd, close != 0, &bitcode(m)) }
    fn LLVMWriteBitcodeToFileHandle(m: M, fd: c_int) -> c_int { write_fd(fd, true, &bitcode(m)) }
    fn LLVMWriteBitcodeToMemoryBuffer(m: M) -> *mut Buffer { Buffer::new(bitcode(m), b"") }
}

fn lazy(c: C, b: *mut Buffer, out: *mut M, err: Option<*mut *mut c_char>) -> Bool {
    let r = parse_to(c, unsafe { &*b }, out, err);
    if r == 0 {
        drop(take_buffer(b));
    }
    r
}
