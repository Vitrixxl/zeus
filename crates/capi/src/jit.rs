//! Loads x86-64 ELF objects in memory and links them there: what MCJIT and ORC share.
use std::ffi::{c_int, c_void};
use zeus_ir::util::Map;

unsafe extern "C" {
    fn mmap(addr: *mut c_void, len: usize, prot: c_int, flags: c_int, fd: c_int, off: i64) -> *mut c_void;
    fn mprotect(addr: *mut c_void, len: usize, prot: c_int) -> c_int;
    fn munmap(addr: *mut c_void, len: usize) -> c_int;
    fn __register_frame(p: *const u8);
    fn __deregister_frame(p: *const u8);
}

const PAGE: usize = 4096;

/// Where a section goes, when the program wants to choose: (code, read-only, size, alignment, number, name) -> address.
pub type Placer<'a> = &'a mut dyn FnMut(bool, bool, usize, u32, u32, &str) -> *mut u8;

/// Memory of an image, by protection.
struct Region {
    at: *mut u8,
    len: usize,
}
impl Region {
    /// In the low 2 GB, so that 32-bit addresses and distances always fit between images.
    fn new(len: usize) -> Result<Region, String> {
        const RW: c_int = 3;
        const PRIVATE_ANON: c_int = 0x22;
        const LOW: c_int = 0x40;
        let len = len.next_multiple_of(PAGE).max(PAGE);
        // SAFETY: a fresh anonymous mapping.
        let mut p = unsafe { mmap(std::ptr::null_mut(), len, RW, PRIVATE_ANON | LOW, -1, 0) };
        if p as isize == -1 {
            p = unsafe { mmap(std::ptr::null_mut(), len, RW, PRIVATE_ANON, -1, 0) };
        }
        if p as isize == -1 { Err("cannot allocate memory for code".into()) } else { Ok(Region { at: p.cast(), len }) }
    }
}
impl Drop for Region {
    fn drop(&mut self) {
        // SAFETY: mapped by `new`; whoever removes code from a JIT no longer runs it.
        unsafe { munmap(self.at.cast(), self.len) };
    }
}

struct Section {
    name: String,
    kind: u32,
    flags: u64,
    /// Bytes in the file.
    file: (usize, usize),
    size: usize,
    align: u32,
    link: u32,
    info: u32,
    /// Address once placed, 0 if it takes no memory.
    addr: usize,
}

#[derive(Clone)]
pub struct Symbol {
    pub name: Vec<u8>,
    section: u16,
    value: u64,
    size: u64,
    kind: u8,
    bind: u8,
}
impl Symbol {
    pub fn is_defined(&self) -> bool {
        self.section != 0
    }
    pub fn is_local(&self) -> bool {
        self.bind == 0
    }
    pub fn is_weak(&self) -> bool {
        self.bind == 2
    }
    pub fn is_func(&self) -> bool {
        matches!(self.kind, 2 | 10)
    }
}

/// An object, placed in memory but maybe not linked yet.
pub struct Image {
    sections: Vec<Section>,
    symbols: Vec<Symbol>,
    addrs: Vec<usize>,
    regions: Vec<Region>,
    data: Vec<u8>,
    /// Address slots: one per symbol that needs one, then stubs that jump through them.
    got: Map<u32, usize>,
    got_at: usize,
    stubs: Map<u32, usize>,
    stubs_at: usize,
    /// Unwind tables, known to the unwinder once `linked`.
    frames: Vec<usize>,
    linked: bool,
    protect: Vec<(usize, usize, c_int)>,
    tls: Option<Box<TlsImage>>,
    tls_slots: Map<u32, usize>,
    /// Address of the first of them.
    tls_at: usize,
}

const ALLOC: u64 = 2;
const WRITE: u64 = 1;
const EXEC: u64 = 4;
const TLS: u64 = 0x400;
const NOBITS: u32 = 8;
const COMMON: u16 = 0xfff2;
const ABS: u16 = 0xfff1;

struct Reader<'a>(&'a [u8]);
impl<'a> Reader<'a> {
    fn bytes(&self, at: usize, n: usize) -> Result<&'a [u8], String> {
        self.0.get(at..at.saturating_add(n)).ok_or_else(|| "truncated object file".into())
    }
    fn u16(&self, at: usize) -> Result<u16, String> {
        Ok(u16::from_le_bytes(self.bytes(at, 2)?.try_into().unwrap()))
    }
    fn u32(&self, at: usize) -> Result<u32, String> {
        Ok(u32::from_le_bytes(self.bytes(at, 4)?.try_into().unwrap()))
    }
    fn u64(&self, at: usize) -> Result<u64, String> {
        Ok(u64::from_le_bytes(self.bytes(at, 8)?.try_into().unwrap()))
    }
    fn str(&self, at: usize) -> Result<&'a [u8], String> {
        let s = self.0.get(at..).ok_or("truncated object file")?;
        Ok(&s[..s.iter().position(|&c| c == 0).ok_or("truncated object file")?])
    }
}

/// Sections and symbols of an object, without loading it.
fn parse(data: &[u8]) -> Result<(Vec<Section>, Vec<Symbol>), String> {
    let r = Reader(data);
    if r.bytes(0, 7)? != b"\x7fELF\x02\x01\x01" || r.u16(16)? != 1 || r.u16(18)? != 62 {
        return Err("The file was not recognized as a valid object file".into());
    }
    let (shoff, shnum, shstr) = (r.u64(40)? as usize, r.u16(60)? as usize, r.u16(62)? as usize);
    let name_at = r.u64(shoff + shstr * 64 + 24)? as usize;
    let mut sections = Vec::with_capacity(shnum);
    for i in 0..shnum {
        let h = shoff + i * 64;
        let (kind, size) = (r.u32(h + 4)?, r.u64(h + 32)? as usize);
        let off = r.u64(h + 24)? as usize;
        if kind != NOBITS && kind != 0 {
            r.bytes(off, size)?;
        }
        sections.push(Section {
            name: String::from_utf8_lossy(r.str(name_at + r.u32(h)? as usize)?).into_owned(),
            kind,
            flags: r.u64(h + 8)?,
            file: (off, if kind == NOBITS { 0 } else { size }),
            size,
            align: (r.u64(h + 48)? as u32).max(1),
            link: r.u32(h + 40)?,
            info: r.u32(h + 44)?,
            addr: 0,
        });
    }
    let mut symbols = Vec::new();
    if let Some(s) = sections.iter().find(|s| s.kind == 2) {
        let names = sections.get(s.link as usize).ok_or("bad symbol table")?.file.0;
        for i in 0..s.size / 24 {
            let at = s.file.0 + i * 24;
            let info = r.bytes(at + 4, 1)?[0];
            symbols.push(Symbol {
                name: r.str(names + r.u32(at)? as usize)?.to_vec(),
                section: r.u16(at + 6)?,
                value: r.u64(at + 8)?,
                size: r.u64(at + 16)?,
                kind: info & 15,
                bind: info >> 4,
            });
        }
    }
    Ok((sections, symbols))
}

/// Global symbols an object defines.
pub fn defined(data: &[u8]) -> Result<Vec<Symbol>, String> {
    Ok(parse(data)?.1.into_iter().filter(|s| s.is_defined() && !s.is_local() && !s.name.is_empty()).collect())
}

struct Reloc {
    section: usize,
    at: u64,
    kind: u32,
    sym: u32,
    add: i64,
}

impl Image {
    /// Reads an object and gives every section and symbol its address.
    pub fn place(data: Vec<u8>, placer: Option<Placer>) -> Result<Image, String> {
        let (mut sections, symbols) = parse(&data)?;
        let mut img = Image {
            sections: Vec::new(),
            addrs: vec![0; symbols.len()],
            symbols: Vec::new(),
            regions: Vec::new(),
            data,
            got: Map::default(),
            got_at: 0,
            stubs: Map::default(),
            stubs_at: 0,
            frames: Vec::new(),
            linked: false,
            protect: Vec::new(),
            tls: None,
            tls_slots: Map::default(),
            tls_at: 0,
        };
        // How much room addresses, stubs and common symbols take at most.
        let (mut want_got, mut want_stubs) = (std::collections::BTreeSet::new(), std::collections::BTreeSet::new());
        let mut slots = 0;
        for r in relocs(&sections, &img.data)? {
            match r.kind {
                9 | 41 | 42 => _ = want_got.insert(r.sym),
                2 | 4 if symbols.get(r.sym as usize).is_some_and(|s| !s.is_defined()) => _ = want_stubs.insert(r.sym),
                19 => slots += 1,
                _ => {}
            }
        }
        want_got.extend(want_stubs.iter().copied());
        let got_size = want_got.len() * 8 + slots * 16;
        let stub_size = want_stubs.len() * 8;
        let mut commons = Vec::new();
        let mut common_size = 0usize;
        for (i, s) in symbols.iter().enumerate().filter(|s| s.1.section == COMMON) {
            common_size = common_size.next_multiple_of(s.value.max(1) as usize);
            commons.push((i, common_size));
            common_size += s.size as usize;
        }
        // Code, read-only data, data: a group of pages each.
        let group = |s: &Section| if s.flags & EXEC != 0 { 0 } else if s.flags & WRITE == 0 { 1 } else { 2 };
        let placed = |s: &Section| s.flags & ALLOC != 0 && s.flags & TLS == 0;
        let common_at;
        match placer {
            Some(place) => {
                for (i, s) in sections.iter_mut().enumerate().filter(|s| placed(s.1) && s.1.size > 0) {
                    s.addr = place(s.flags & EXEC != 0, s.flags & WRITE == 0, s.size, s.align, i as u32, &s.name) as usize;
                }
                let mut extra = |code: bool, size: usize, name: &str| {
                    if size == 0 { 0 } else { place(code, false, size, 16, u32::MAX, name) as usize }
                };
                img.got_at = extra(false, got_size, ".got");
                img.stubs_at = extra(true, stub_size, ".plt");
                common_at = extra(false, common_size, ".common");
            }
            None => {
                let mut size = 0;
                let mut starts = [0; 4];
                let mut offs = vec![0; sections.len()];
                let mut extra = [0; 3];
                for g in 0..3 {
                    size = usize::next_multiple_of(size, PAGE);
                    starts[g] = size;
                    for (i, s) in sections.iter().enumerate().filter(|s| placed(s.1) && group(s.1) == g) {
                        size = size.next_multiple_of(s.align as usize);
                        offs[i] = size;
                        // An end marker follows unwind tables.
                        size += s.size + if s.name == ".eh_frame" { 8 } else { 0 };
                    }
                    size = size.next_multiple_of(if g == 2 { 64 } else { 16 });
                    extra[g] = size;
                    size += [stub_size, got_size, common_size][g];
                }
                starts[3] = size;
                let r = Region::new(size)?;
                let base = r.at as usize;
                for (s, off) in sections.iter_mut().zip(offs).filter(|s| placed(&s.0)) {
                    s.addr = base + off;
                }
                (img.stubs_at, img.got_at) = (base + extra[0], base + extra[1]);
                common_at = base + extra[2];
                // Read and execute, read only; data stays writable.
                img.protect = vec![(base + starts[0], starts[1] - starts[0], 5), (base + starts[1], starts[2] - starts[1], 1)];
                img.regions.push(r);
            }
        }
        img.tls_at = img.got_at + want_got.len() * 8;
        for (i, off) in commons {
            img.addrs[i] = common_at + off;
        }
        for s in sections.iter().filter(|s| s.addr != 0) {
            // SAFETY: the section was given `size` bytes there.
            unsafe { std::ptr::copy_nonoverlapping(img.data[s.file.0..].as_ptr(), s.addr as *mut u8, s.file.1) };
            if s.name == ".eh_frame" && s.size > 0 {
                img.frames.push(s.addr);
            }
        }
        for (i, s) in symbols.iter().enumerate() {
            if s.section == ABS {
                img.addrs[i] = s.value as usize;
            } else if s.is_defined() && s.section < 0xff00 {
                let sec = sections.get(s.section as usize).ok_or("bad symbol")?;
                img.addrs[i] = sec.addr + s.value as usize;
            }
        }
        img.tls = TlsImage::new(&sections, &img.data);
        (img.sections, img.symbols) = (sections, symbols);
        Ok(img)
    }
    /// Addresses of the symbols other objects can use, resolvers of ifuncs left to `link`.
    pub fn exports(&self) -> impl Iterator<Item = (&Symbol, usize)> {
        self.symbols.iter().zip(self.addrs.iter().copied()).filter(|(s, _)| s.is_defined() && !s.is_local() && !s.name.is_empty())
    }
    /// Names that must come from elsewhere, and whether they may be missing.
    pub fn imports(&self) -> impl Iterator<Item = (&[u8], bool)> {
        self.symbols.iter().filter(|s| !s.is_defined() && !s.name.is_empty()).map(|s| (&s.name[..], s.is_weak()))
    }

    /// Fills in every address. `find` gives that of a symbol from elsewhere.
    pub fn link(&mut self, find: &mut dyn FnMut(&[u8]) -> Option<usize>) -> Result<(), String> {
        let base = self.sections.iter().map(|s| s.addr).find(|&a| a != 0).unwrap_or(0);
        for i in 1..self.symbols.len() {
            let s = &self.symbols[i];
            if s.is_defined() || s.name.is_empty() {
                continue;
            }
            self.addrs[i] = match find(&s.name) {
                _ if s.name == b"_GLOBAL_OFFSET_TABLE_" => base,
                _ if s.name == b"__tls_get_addr" => jit_tls_get_addr as *const () as usize,
                Some(a) => a,
                None if s.is_weak() => 0,
                None => return Err(format!("Symbols not found: [ {} ]", String::from_utf8_lossy(&s.name))),
            };
        }
        for r in relocs(&self.sections, &self.data)? {
            self.apply(&r, base)?;
        }
        for &(at, len, prot) in &self.protect {
            // SAFETY: whole pages of our own mapping.
            if len > 0 && unsafe { mprotect(at as *mut c_void, len, prot) } != 0 {
                return Err("cannot make code executable".into());
            }
        }
        // SAFETY: unwind tables of code that stays until the image is dropped.
        self.frames.iter().for_each(|&f| unsafe { __register_frame(f as *const u8) });
        self.linked = true;
        Ok(())
    }
    fn slot(&mut self, sym: u32) -> usize {
        let n = self.got.len();
        let at = *self.got.entry(sym).or_insert(self.got_at + n * 8);
        // SAFETY: `place` counted one slot per symbol that needs one.
        unsafe { (at as *mut usize).write(self.addrs[sym as usize]) };
        at
    }
    /// `jmp *slot(%rip)`: reaches any address.
    fn stub(&mut self, sym: u32) -> usize {
        if let Some(&s) = self.stubs.get(&sym) {
            return s;
        }
        let slot = self.slot(sym);
        let at = self.stubs_at + self.stubs.len() * 8;
        let mut code = [0xff, 0x25, 0, 0, 0, 0, 0xcc, 0xcc];
        code[2..6].copy_from_slice(&((slot as i64 - at as i64 - 6) as i32).to_le_bytes());
        // SAFETY: as above.
        unsafe { (at as *mut [u8; 8]).write(code) };
        self.stubs.insert(sym, at);
        at
    }
    fn apply(&mut self, r: &Reloc, base: usize) -> Result<(), String> {
        let sec = &self.sections[r.section];
        if sec.addr == 0 {
            return Ok(());
        }
        let (p, size) = (sec.addr + r.at as usize, sec.size);
        let n = if matches!(r.kind, 1 | 24 | 25) { 8 } else if matches!(r.kind, 12 | 13) { 2 } else { 4 };
        if r.at as usize + n > size {
            return Err("relocation out of its section".into());
        }
        let sym = self.symbols[r.sym as usize].clone();
        let (s, local) = (self.addrs[r.sym as usize] as i64, sym.is_defined());
        let ifunc = sym.kind == 10 && local;
        let s = if ifunc {
            // SAFETY: a resolver takes nothing and returns the address.
            let f: extern "C" fn() -> usize = unsafe { std::mem::transmute(s as usize) };
            f() as i64
        } else {
            s
        };
        let pc = p as i64;
        let near = |v: i64| i32::try_from(v).is_ok();
        let v = match r.kind {
            0 => return Ok(()),
            1 => s + r.add,
            24 => s + r.add - pc,
            // PC32 and PLT32: through a stub when it is too far.
            2 | 4 if near(s + r.add - pc) && (local || s != 0) => s + r.add - pc,
            2 | 4 if !local => self.stub(r.sym) as i64 + r.add - pc,
            10 | 11 => s + r.add,
            // Distance to _GLOBAL_OFFSET_TABLE_
            26 => s + r.add - pc,
            9 | 41 | 42 => self.slot(r.sym) as i64 + r.add - pc,
            25 => s + r.add - base as i64,
            // TLSGD
            19 => {
                let Some(tls) = &self.tls else { return Err("thread-local variable of another module in a JIT".into()) };
                let off = tls.offset(sym.section, sym.value, r.sym)?;
                let id = &**tls as *const TlsImage as usize;
                let k = self.tls_slots.len();
                let at = *self.tls_slots.entry(r.sym).or_insert(self.tls_at + k * 16);
                // SAFETY: `place` counted two words per such relocation.
                unsafe { (at as *mut [usize; 2]).write([id, off]) };
                at as i64 + r.add - pc
            }
            k => {
                let n = String::from_utf8_lossy(&sym.name);
                return Err(format!("relocation {k} against '{n}' cannot be used in memory"));
            }
        };
        let fits = match (n, r.kind) {
            (8, _) => true,
            (_, 10) => u32::try_from(v).is_ok(),
            _ => near(v),
        };
        if !fits {
            let n = String::from_utf8_lossy(&sym.name);
            return Err(format!("'{n}' is too far for relocation {}: compile position-independent code", r.kind));
        }
        // SAFETY: inside the section, checked above.
        unsafe {
            if n == 8 { (p as *mut i64).write_unaligned(v) } else { (p as *mut i32).write_unaligned(v as i32) }
        }
        Ok(())
    }
    /// Constructors (or destructors) in the order they run.
    pub fn functions(&self, array: &str) -> Vec<usize> {
        let mut l: Vec<&Section> =
            self.sections.iter().filter(|s| s.name == array || s.name.starts_with(&format!("{array}."))).collect();
        // `.init_array.00101` before `.init_array`.
        l.sort_by_key(|s| s.name.rsplit('.').next().and_then(|n| n.parse::<u32>().ok()).unwrap_or(u32::MAX));
        let mut out = Vec::new();
        for s in l {
            for i in 0..s.size / 8 {
                // SAFETY: a placed and linked section of pointers.
                out.push(unsafe { (s.addr as *const usize).add(i).read() });
            }
        }
        if array == ".fini_array" {
            out.reverse();
        }
        out.retain(|&f| f != 0 && f != usize::MAX);
        out
    }
}

impl Drop for Image {
    fn drop(&mut self) {
        if self.linked {
            // SAFETY: registered by `link`.
            self.frames.iter().for_each(|&f| unsafe { __deregister_frame(f as *const u8) });
        }
    }
}

fn relocs(sections: &[Section], data: &[u8]) -> Result<Vec<Reloc>, String> {
    let r = Reader(data);
    let mut out = Vec::new();
    for s in sections.iter().filter(|s| s.kind == 4) {
        let Some(to) = sections.get(s.info as usize) else { continue };
        if to.flags & ALLOC == 0 {
            continue;
        }
        for i in 0..s.size / 24 {
            let at = s.file.0 + i * 24;
            let info = r.u64(at + 8)?;
            out.push(Reloc {
                section: s.info as usize,
                at: r.u64(at)?,
                kind: info as u32,
                sym: (info >> 32) as u32,
                add: r.u64(at + 16)? as i64,
            });
        }
    }
    Ok(out)
}

// ---- thread-local variables ----

/// Initial contents of an image's thread-local variables; each thread makes its copy at the first access.
struct TlsImage {
    init: Vec<u8>,
    align: usize,
    /// Offset of each section in the block.
    at: Vec<(u16, usize)>,
}
impl TlsImage {
    fn new(sections: &[Section], data: &[u8]) -> Option<Box<TlsImage>> {
        let mut t = TlsImage { init: Vec::new(), align: 1, at: Vec::new() };
        for (i, s) in sections.iter().enumerate().filter(|s| s.1.flags & TLS != 0) {
            let a = s.align as usize;
            t.align = t.align.max(a);
            t.init.resize(t.init.len().next_multiple_of(a), 0);
            t.at.push((i as u16, t.init.len()));
            t.init.extend_from_slice(&data[s.file.0..][..s.file.1]);
            t.init.resize(t.at.last().unwrap().1 + s.size, 0);
        }
        (!t.at.is_empty()).then(|| Box::new(t))
    }
    fn offset(&self, section: u16, value: u64, _sym: u32) -> Result<usize, String> {
        let s = self.at.iter().find(|s| s.0 == section).ok_or("thread-local variable of another module in a JIT")?;
        Ok(s.1 + value as usize)
    }
}
thread_local! {
    static BLOCKS: std::cell::RefCell<Vec<(usize, Vec<u128>)>> = const { std::cell::RefCell::new(Vec::new()) };
}
/// What code from a JIT calls instead of the loader's function: the loader does not know our images.
extern "C" fn jit_tls_get_addr(slot: *const [usize; 2]) -> *mut u8 {
    // SAFETY: a slot written by `apply`; its image lives as long as the code that calls this.
    let [id, off] = unsafe { *slot };
    BLOCKS.with_borrow_mut(|b| {
        let i = b.iter().position(|b| b.0 == id).unwrap_or_else(|| {
            let t = unsafe { &*(id as *const TlsImage) };
            // Room to align the start.
            let mut v = vec![0u128; (t.init.len() + t.align).div_ceil(16)];
            let at = aligned(&mut v, t.align);
            unsafe { std::ptr::copy_nonoverlapping(t.init.as_ptr(), at, t.init.len()) };
            b.push((id, v));
            b.len() - 1
        });
        let align = unsafe { (*(id as *const TlsImage)).align };
        unsafe { aligned(&mut b[i].1, align).add(off) }
    })
}
fn aligned(v: &mut [u128], align: usize) -> *mut u8 {
    let p = v.as_mut_ptr() as usize;
    p.next_multiple_of(align) as *mut u8
}

/// Calls a function with integers and floats: the convention keeps them apart, so one shape does for all.
pub fn call(f: usize, ints: &[u64], floats: &[u64], float: bool) -> Result<u64, String> {
    if ints.len() > 6 || floats.len() > 8 {
        return Err("too many arguments".into());
    }
    let i = |n: usize| ints.get(n).copied().unwrap_or(0);
    let d = |n: usize| f64::from_bits(floats.get(n).copied().unwrap_or(0));
    macro_rules! go {
        ($r:ty) => {{
            type F = extern "C" fn(u64, u64, u64, u64, u64, u64, f64, f64, f64, f64, f64, f64, f64, f64) -> $r;
            // SAFETY: the address of compiled code; unused registers are ignored.
            let f: F = unsafe { std::mem::transmute(f) };
            f(i(0), i(1), i(2), i(3), i(4), i(5), d(0), d(1), d(2), d(3), d(4), d(5), d(6), d(7))
        }};
    }
    Ok(if float { go!(f64).to_bits() } else { go!(u64) })
}

/// Address of a symbol of the process.
pub fn process(name: &[u8]) -> Option<usize> {
    let a = crate::api::error::process_symbol(name);
    (a != 0).then_some(a)
}

