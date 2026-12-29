//! Object.h: what is in an x86-64 ELF object.
use super::io::Buffer;
use super::*;
use crate::asm::{Elf, reloc_name};
use std::ffi::CString;

/// LLVMBinaryRef and LLVMObjectFileRef.
pub struct Binary {
    data: Vec<u8>,
    /// LLVMBinaryType.
    kind: c_int,
    sections: Vec<Section>,
    symbols: Vec<Symbol>,
}
struct Section {
    name: CString,
    addr: u64,
    size: u64,
    /// Where its bytes are; none in a `.bss`.
    off: Option<usize>,
    relocs: Vec<Reloc>,
}
struct Symbol {
    name: CString,
    section: usize,
    value: u64,
    size: u64,
}
#[derive(Clone, Copy)]
struct Reloc {
    at: u64,
    kind: usize,
    sym: usize,
}

/// A place among the sections, the symbols or the relocations of a section.
pub struct At {
    of: *const Binary,
    section: usize,
    i: usize,
}
impl At {
    fn binary(&self) -> &Binary {
        // SAFETY: the binary outlives its iterators.
        unsafe { &*self.of }
    }
}
fn at<'a>(p: *mut At) -> &'a mut At {
    unsafe { &mut *p }
}
fn new(of: *const Binary, section: usize, i: usize) -> *mut At {
    Box::into_raw(Box::new(At { of, section, i }))
}
fn free_at(p: *mut At) {
    if !p.is_null() {
        drop(unsafe { Box::from_raw(p) });
    }
}
fn c(s: &str) -> CString {
    CString::new(s).unwrap_or_default()
}

fn open(data: &[u8]) -> Result<Binary, String> {
    let ir = zeus_bc::is_bitcode(data);
    if !ir && !data.starts_with(b"\x7fELF\x02\x01") {
        return Err("The file was not recognized as a valid object file".into());
    }
    if ir {
        return Ok(Binary { data: data.to_vec(), kind: 3, sections: Vec::new(), symbols: Vec::new() });
    }
    let (e, sections, symbols) = Elf::read(data);
    let mut out: Vec<Section> = sections
        .iter()
        .map(|s| Section {
            name: c(s.name),
            addr: s.addr as u64,
            size: s.size as u64,
            off: (s.kind != 8).then_some(s.off),
            relocs: Vec::new(),
        })
        .collect();
    for s in sections.iter().filter(|s| s.kind == 4) {
        if let Some(to) = out.get_mut(s.info) {
            to.relocs = e.relocs(s).into_iter().map(|r| Reloc { at: r.0 as u64, kind: r.1, sym: r.2 }).collect();
        }
    }
    let symbols = symbols
        .iter()
        .map(|s| Symbol {
            // Section symbols are named after their section.
            name: c(if s.kind == 3 { sections.get(s.section).map_or("", |x| x.name) } else { s.name }),
            section: s.section,
            value: s.value as u64,
            size: s.size as u64,
        })
        .collect();
    Ok(Binary { data: data.to_vec(), kind: 8, sections: out, symbols })
}

capi! {
    fn LLVMCreateBinary(b: *mut Buffer, _c: C, err: *mut *mut c_char) -> *mut Binary {
        match open(unsafe { (*b).bytes() }) {
            Ok(b) => Box::into_raw(Box::new(b)),
            Err(e) => {
                put(err, message(e));
                std::ptr::null_mut()
            }
        }
    }
    fn LLVMDisposeBinary(b: *mut Binary) { if !b.is_null() { drop(unsafe { Box::from_raw(b) }); } }
    fn LLVMBinaryCopyMemoryBuffer(b: *mut Binary) -> *mut Buffer { Buffer::new(unsafe { (*b).data.clone() }, b"") }
    fn LLVMBinaryGetType(b: *mut Binary) -> c_int { unsafe { (*b).kind } }
    /// Takes the buffer.
    fn LLVMCreateObjectFile(b: *mut Buffer) -> *mut Binary {
        let b = io::take_buffer(b);
        open(b.bytes()).map_or(std::ptr::null_mut(), |b| Box::into_raw(Box::new(b)))
    }
    fn LLVMDisposeObjectFile(b: *mut Binary) { LLVMDisposeBinary(b); }

    // ---- sections: the first one of a file is not one ----
    fn LLVMObjectFileCopySectionIterator(b: *mut Binary) -> *mut At {
        if unsafe { (*b).sections.is_empty() } { std::ptr::null_mut() } else { new(b, 1, 0) }
    }
    fn LLVMGetSections(b: *mut Binary) -> *mut At { new(b, 1, 0) }
    fn LLVMObjectFileIsSectionIteratorAtEnd(b: *mut Binary, s: *mut At) -> Bool { unsafe { (at(s).section >= (&(*b).sections).len()) as Bool } }
    fn LLVMIsSectionIteratorAtEnd(b: *mut Binary, s: *mut At) -> Bool { LLVMObjectFileIsSectionIteratorAtEnd(b, s) }
    fn LLVMDisposeSectionIterator(s: *mut At) { free_at(s); }
    fn LLVMMoveToNextSection(s: *mut At) { at(s).section += 1; }
    fn LLVMMoveToContainingSection(s: *mut At, y: *mut At) {
        let (s, y) = (at(s), at(y));
        let n = y.binary().symbols[y.i].section;
        s.section = if n == 0 || n >= s.binary().sections.len() { s.binary().sections.len() } else { n };
    }
    fn LLVMGetSectionName(s: *mut At) -> *const c_char { section(s).map_or(std::ptr::null(), |x| x.name.as_ptr()) }
    fn LLVMGetSectionSize(s: *mut At) -> u64 { section(s).map_or(0, |x| x.size) }
    fn LLVMGetSectionAddress(s: *mut At) -> u64 { section(s).map_or(0, |x| x.addr) }
    fn LLVMGetSectionContents(s: *mut At) -> *const c_char {
        let d = &at(s).binary().data;
        section(s).and_then(|x| x.off).and_then(|o| d.get(o..)).map_or(std::ptr::null(), |b| b.as_ptr().cast())
    }
    fn LLVMGetSectionContainsSymbol(s: *mut At, y: *mut At) -> Bool {
        (at(y).binary().symbols[at(y).i].section == at(s).section) as Bool
    }

    // ---- symbols ----
    fn LLVMObjectFileCopySymbolIterator(b: *mut Binary) -> *mut At {
        if unsafe { (*b).symbols.is_empty() } { std::ptr::null_mut() } else { new(b, 0, 1) }
    }
    fn LLVMGetSymbols(b: *mut Binary) -> *mut At { new(b, 0, 1) }
    fn LLVMObjectFileIsSymbolIteratorAtEnd(b: *mut Binary, y: *mut At) -> Bool { unsafe { (at(y).i >= (&(*b).symbols).len()) as Bool } }
    fn LLVMIsSymbolIteratorAtEnd(b: *mut Binary, y: *mut At) -> Bool { LLVMObjectFileIsSymbolIteratorAtEnd(b, y) }
    fn LLVMDisposeSymbolIterator(y: *mut At) { free_at(y); }
    fn LLVMMoveToNextSymbol(y: *mut At) { at(y).i += 1; }
    fn LLVMGetSymbolName(y: *mut At) -> *const c_char { at(y).binary().symbols[at(y).i].name.as_ptr() }
    fn LLVMGetSymbolAddress(y: *mut At) -> u64 {
        let (b, s) = (at(y).binary(), &at(y).binary().symbols[at(y).i]);
        s.value + b.sections.get(s.section).map_or(0, |x| x.addr)
    }
    fn LLVMGetSymbolSize(y: *mut At) -> u64 { at(y).binary().symbols[at(y).i].size }

    // ---- relocations ----
    fn LLVMGetRelocations(s: *mut At) -> *mut At { new(at(s).of, at(s).section, 0) }
    fn LLVMDisposeRelocationIterator(r: *mut At) { free_at(r); }
    fn LLVMIsRelocationIteratorAtEnd(s: *mut At, r: *mut At) -> Bool { section(s).is_none_or(|x| at(r).i >= x.relocs.len()) as Bool }
    fn LLVMMoveToNextRelocation(r: *mut At) { at(r).i += 1; }
    fn LLVMGetRelocationOffset(r: *mut At) -> u64 { reloc(r).at }
    fn LLVMGetRelocationSymbol(r: *mut At) -> *mut At { new(at(r).of, 0, reloc(r).sym) }
    fn LLVMGetRelocationType(r: *mut At) -> u64 { reloc(r).kind as u64 }
    fn LLVMGetRelocationTypeName(r: *mut At) -> *const c_char { message(reloc_name(reloc(r).kind).unwrap_or("Unknown")) }
    fn LLVMGetRelocationValueString(_r: *mut At) -> *const c_char { message("") }
}

fn section<'a>(s: *mut At) -> Option<&'a Section> {
    let s = at(s);
    s.binary().sections.get(s.section)
}
fn reloc(r: *mut At) -> Reloc {
    let r = at(r);
    r.binary().sections[r.section].relocs[r.i]
}
