//! Just enough of ELF64 to know which symbols an object or a shared library defines and needs, and to find the bitcode that
//! rustc and `clang -fembed-bitcode` put in a section.

#[derive(Default, Debug)]
pub struct Info<'a> {
    pub defined: Vec<Def<'a>>,
    pub undefined: Vec<&'a [u8]>,
    /// Contents of `.llvmbc`.
    pub bitcode: Option<&'a [u8]>,
    pub shared: bool,
    /// Sections whose name is a C identifier: `__start_x` and `__stop_x` can name them.
    pub ident_sections: bool,
}

#[derive(Debug, Clone, Copy)]
pub struct Def<'a> {
    pub name: &'a [u8],
    pub weak: bool,
    pub common: bool,
}

fn u16_at(b: &[u8], at: usize) -> Option<usize> {
    Some(u16::from_le_bytes(b.get(at..at + 2)?.try_into().ok()?) as usize)
}
fn u32_at(b: &[u8], at: usize) -> Option<usize> {
    Some(u32::from_le_bytes(b.get(at..at + 4)?.try_into().ok()?) as usize)
}
fn u64_at(b: &[u8], at: usize) -> Option<usize> {
    Some(u64::from_le_bytes(b.get(at..at.checked_add(8)?)?.try_into().ok()?) as usize)
}
fn cstr(b: &[u8], at: usize) -> Option<&[u8]> {
    let s = b.get(at..)?;
    s.get(..s.iter().position(|&c| c == 0)?)
}

struct Section<'a> {
    name: &'a [u8],
    kind: usize,
    data: &'a [u8],
    link: usize,
    /// First non-local symbol of a symbol table.
    info: usize,
}

const SYMTAB: usize = 2;
const NOBITS: usize = 8;
const DYNSYM: usize = 11;

pub fn is_elf(b: &[u8]) -> bool {
    b.starts_with(b"\x7fELF\x02\x01")
}

/// `None` when the file is not a well-formed little-endian ELF64.
pub fn read(b: &[u8]) -> Option<Info<'_>> {
    if !is_elf(b) {
        return None;
    }
    let shared = u16_at(b, 16)? == 3;
    let (at, size, mut count, mut names) = (u64_at(b, 40)?, u16_at(b, 58)?, u16_at(b, 60)?, u16_at(b, 62)?);
    let mut info = Info { shared, ..Info::default() };
    if at == 0 {
        return Some(info);
    }
    // Past 65280 sections, the real numbers are in the first header.
    if count == 0 {
        count = u64_at(b, at + 32)?;
    }
    if names == 0xffff {
        names = u32_at(b, at + 40)?;
    }
    let header = |i: usize| b.get(at.checked_add(i.checked_mul(size)?)?..)?.get(..64);
    let body = |h: &'_ [u8]| -> Option<&[u8]> {
        if u32_at(h, 4)? == NOBITS {
            return Some(&[]);
        }
        let off = u64_at(h, 24)?;
        b.get(off..off.checked_add(u64_at(h, 32)?)?)
    };
    let strings = body(header(names)?)?;
    let mut sections = Vec::with_capacity(count.min(b.len() / 64));
    for i in 0..count {
        let h = header(i)?;
        sections.push(Section {
            name: cstr(strings, u32_at(h, 0)?).unwrap_or_default(),
            kind: u32_at(h, 4)?,
            data: body(h)?,
            link: u32_at(h, 40)?,
            info: u32_at(h, 44)?,
        });
    }
    let table = if shared { DYNSYM } else { SYMTAB };
    for s in &sections {
        if s.name == b".llvmbc" && !s.data.is_empty() {
            info.bitcode = Some(s.data);
        }
        let ident = |c: &u8| c.is_ascii_alphanumeric() || *c == b'_';
        info.ident_sections |= !s.name.is_empty() && s.name.iter().all(ident);
        if s.kind != table {
            continue;
        }
        let strings = sections.get(s.link)?.data;
        for sym in s.data.chunks_exact(24).skip(s.info.max(1)) {
            let name = cstr(strings, u32_at(sym, 0)?)?;
            if name.is_empty() {
                continue;
            }
            match u16_at(sym, 6)? {
                0 => info.undefined.push(name),
                index => {
                    info.defined.push(Def { name, weak: sym[4] >> 4 == 2, common: index == 0xfff2 });
                }
            }
        }
    }
    Some(info)
}
