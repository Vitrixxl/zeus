//! An object as assembly text: sections, labels, bytes and relocations. Any assembler makes an equivalent object of it, so
//! a compiler that goes through `as` works; it is not made to be read.
use std::fmt::Write;

pub struct Elf<'a>(&'a [u8]);

impl<'a> Elf<'a> {
    fn n(&self, at: usize, len: usize) -> usize {
        self.0.get(at..at + len).map_or(0, |b| b.iter().rev().fold(0, |v, &b| v << 8 | b as usize))
    }
    fn str(&self, at: usize) -> &'a str {
        let r = self.0.get(at..).unwrap_or(&[]);
        std::str::from_utf8(&r[..r.iter().position(|&c| c == 0).unwrap_or(0)]).unwrap_or("?")
    }
    /// Sections and symbols of an x86-64 object.
    pub fn read(o: &'a [u8]) -> (Elf<'a>, Vec<Section<'a>>, Vec<Symbol<'a>>) {
        let e = Elf(o);
        let (shoff, shnum, shstr) = (e.n(40, 8), e.n(60, 2), e.n(62, 2));
        let names = e.n(shoff + 64 * shstr + 24, 8);
        let sections: Vec<Section> = (0..shnum)
            .map(|i| {
                let h = shoff + 64 * i;
                Section {
                    name: e.str(names + e.n(h, 4)),
                    kind: e.n(h + 4, 4),
                    flags: e.n(h + 8, 8),
                    addr: e.n(h + 16, 8),
                    off: e.n(h + 24, 8),
                    size: e.n(h + 32, 8),
                    link: e.n(h + 40, 4),
                    info: e.n(h + 44, 4),
                    align: e.n(h + 48, 8),
                    entry: e.n(h + 56, 8),
                }
            })
            .collect();
        let mut symbols = Vec::new();
        if let Some(t) = sections.iter().find(|s| s.kind == 2) {
            let strings = sections.get(t.link).map_or(0, |s| s.off);
            symbols = (0..t.size / 24)
                .map(|i| {
                    let at = t.off + 24 * i;
                    Symbol {
                        name: e.str(strings + e.n(at, 4)),
                        kind: e.n(at + 4, 1) & 15,
                        bind: e.n(at + 4, 1) >> 4,
                        vis: e.n(at + 5, 1) & 3,
                        section: e.n(at + 6, 2),
                        value: e.n(at + 8, 8),
                        size: e.n(at + 16, 8),
                    }
                })
                .collect();
        }
        (e, sections, symbols)
    }
    /// (offset, type, symbol, addend) of each relocation of a section of relocations.
    pub fn relocs(&self, s: &Section) -> Vec<(usize, usize, usize, i64)> {
        let at = |i: usize| s.off + 24 * i;
        (0..s.size / 24).map(|i| (self.n(at(i), 8), self.n(at(i) + 8, 4), self.n(at(i) + 12, 4), self.n(at(i) + 16, 8) as i64)).collect()
    }
}

pub struct Section<'a> {
    pub name: &'a str,
    pub kind: usize,
    pub flags: usize,
    pub addr: usize,
    pub off: usize,
    pub size: usize,
    pub link: usize,
    pub info: usize,
    pub align: usize,
    pub entry: usize,
}

pub struct Symbol<'a> {
    pub name: &'a str,
    pub kind: usize,
    pub bind: usize,
    pub vis: usize,
    pub section: usize,
    pub value: usize,
    pub size: usize,
}

/// How the assembler names a relocation of data or code. Those relative to the place get it from `.reloc`.
pub fn reloc_name(k: usize) -> Option<&'static str> {
    Some(match k {
        1 => "R_X86_64_64",
        2 => "R_X86_64_PC32",
        4 => "R_X86_64_PLT32",
        9 => "R_X86_64_GOTPCREL",
        10 => "R_X86_64_32",
        11 => "R_X86_64_32S",
        19 => "R_X86_64_TLSGD",
        20 => "R_X86_64_TLSLD",
        21 => "R_X86_64_DTPOFF32",
        22 => "R_X86_64_GOTTPOFF",
        23 => "R_X86_64_TPOFF32",
        24 => "R_X86_64_PC64",
        41 => "R_X86_64_GOTPCRELX",
        42 => "R_X86_64_REX_GOTPCRELX",
        _ => return None,
    })
}

fn quoted(s: &str) -> String {
    let plain = !s.is_empty()
        && !s.as_bytes()[0].is_ascii_digit()
        && s.bytes().all(|c| c.is_ascii_alphanumeric() || matches!(c, b'_' | b'.' | b'$'));
    if plain { s.into() } else { format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\"")) }
}

pub fn from_object(o: &[u8]) -> Result<Vec<u8>, String> {
    let (e, sections, symbols) = Elf::read(o);
    // Local symbols may share a name, section symbols have none.
    let label = |i: usize| -> String {
        let s = &symbols[i];
        if s.kind == 3 { format!(".Lsection{}", s.section) } else if s.bind == 0 && s.name.is_empty() { format!(".Lsym{i}") } else { quoted(s.name) }
    };
    let mut out = String::with_capacity(o.len() * 5);
    for s in symbols.iter().filter(|s| s.kind == 4) {
        let _ = writeln!(out, "\t.file\t{}", format_args!("\"{}\"", s.name));
    }
    // Groups: name of the symbol each section goes with.
    let mut group = vec![String::new(); sections.len()];
    for s in sections.iter().filter(|s| s.kind == 17) {
        for i in 1..s.size / 4 {
            if let Some(g) = group.get_mut(e.n(s.off + 4 * i, 4)) {
                *g = label(s.info);
            }
        }
    }
    let mut relocs: Vec<Vec<(usize, usize, usize, i64)>> = vec![Vec::new(); sections.len()];
    for s in sections.iter().filter(|s| s.kind == 4) {
        relocs[s.info].extend(e.relocs(s));
    }
    for (i, s) in sections.iter().enumerate() {
        // Tables the assembler makes itself.
        if !matches!(s.kind, 1 | 7 | 8 | 14 | 15 | 16 | 0x7000_0001) || matches!(s.name, ".symtab" | ".strtab" | ".shstrtab") {
            continue;
        }
        let mut f = String::new();
        for (bit, c) in [(2, 'a'), (1, 'w'), (4, 'x'), (0x10, 'M'), (0x20, 'S'), (0x80, 'o'), (0x200, 'G'), (0x400, 'T'), (0x20_0000, 'R')] {
            if s.flags & bit != 0 {
                f.push(c);
            }
        }
        let kind = match s.kind {
            7 => "@note",
            8 => "@nobits",
            14 => "@init_array",
            15 => "@fini_array",
            16 => "@preinit_array",
            0x7000_0001 => "@unwind",
            _ => "@progbits",
        };
        let _ = write!(out, "\t.section\t{},\"{f}\",{kind}", quoted(s.name));
        if s.flags & 0x10 != 0 {
            let _ = write!(out, ",{}", s.entry);
        }
        if s.flags & 0x200 != 0 {
            let _ = write!(out, ",{},comdat", group[i]);
        }
        let _ = writeln!(out, "\n\t.balign\t{}\n.Lsection{i}:", s.align.max(1));
        let mut labels: Vec<usize> =
            (0..symbols.len()).filter(|&n| symbols[n].section == i && !matches!(symbols[n].kind, 3 | 4)).collect();
        labels.sort_by_key(|&n| symbols[n].value);
        let mut labels = labels.into_iter().peekable();
        let mut rel = std::mem::take(&mut relocs[i]);
        rel.sort_by_key(|r| r.0);
        let mut rel = rel.into_iter().peekable();
        let mut at = 0;
        while at < s.size || labels.peek().is_some() {
            while let Some(&n) = labels.peek().filter(|&&n| symbols[n].value <= at) {
                labels.next();
                attributes(&mut out, &symbols[n], &label(n));
                let _ = writeln!(out, "{}:", label(n));
            }
            if at >= s.size {
                break;
            }
            let mut end = (at + 16).min(s.size);
            if let Some(&n) = labels.peek() {
                end = end.min(symbols[n].value);
            }
            while let Some(r) = rel.next_if(|r| r.0 < end) {
                let name = reloc_name(r.1).ok_or_else(|| format!("relocation {} in assembly", r.1))?;
                let _ = writeln!(out, "\t.reloc\t.+{}, {name}, {}{:+}", r.0 - at, label(r.2), r.3);
            }
            if s.kind == 8 {
                let end = labels.peek().map_or(s.size, |&n| symbols[n].value).min(s.size);
                let _ = writeln!(out, "\t.zero\t{}", end - at);
                at = end;
                continue;
            }
            out.push_str("\t.byte\t");
            for k in at..end {
                let _ = write!(out, "{}{}", if k > at { "," } else { "" }, o[s.off + k]);
            }
            out.push('\n');
            at = end;
        }
        for n in (0..symbols.len()).filter(|&n| symbols[n].section == i && symbols[n].size > 0) {
            let _ = writeln!(out, "\t.size\t{}, {}", label(n), symbols[n].size);
        }
    }
    for (n, s) in symbols.iter().enumerate().skip(1) {
        match s.section {
            // Undefined ones only need a line when they are weak or have a visibility.
            0 if s.bind == 2 || s.vis != 0 => attributes(&mut out, s, &label(n)),
            0xfff2 => {
                let _ = writeln!(out, "\t.comm\t{},{},{}", label(n), s.size, s.value);
            }
            0xfff1 if s.kind != 4 => {
                attributes(&mut out, s, &label(n));
                let _ = writeln!(out, "\t.set\t{}, {}", label(n), s.value);
            }
            _ => {}
        }
    }
    Ok(out.into_bytes())
}

fn attributes(out: &mut String, s: &Symbol, name: &str) {
    match s.bind {
        1 => _ = writeln!(out, "\t.globl\t{name}"),
        2 => _ = writeln!(out, "\t.weak\t{name}"),
        _ => {}
    }
    if let Some(v) = [None, Some("internal"), Some("hidden"), Some("protected")][s.vis] {
        let _ = writeln!(out, "\t.{v}\t{name}");
    }
    let kind = match s.kind {
        1 => "object",
        2 => "function",
        6 => "tls_object",
        10 => "gnu_indirect_function",
        _ => return,
    };
    let _ = writeln!(out, "\t.type\t{name},@{kind}");
}
