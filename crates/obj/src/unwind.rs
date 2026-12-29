//! `.eh_frame` and `.gcc_except_table`.
use crate::asm::Reg;
use crate::code::*;

pub fn uleb(out: &mut Vec<u8>, mut v: u64) {
    while v >= 0x80 {
        out.push(v as u8 | 0x80);
        v >>= 7;
    }
    out.push(v as u8);
}
pub fn sleb(out: &mut Vec<u8>, mut v: i64) {
    loop {
        let b = v as u8 & 0x7f;
        v >>= 7;
        if v == 0 && b & 0x40 == 0 || v == -1 && b & 0x40 != 0 {
            return out.push(b);
        }
        out.push(b | 0x80);
    }
}

/// DWARF's number of a register.
fn dwarf(r: Reg) -> u8 {
    match r.0 {
        0..=7 => [0, 2, 1, 3, 7, 6, 4, 5][r.0 as usize],
        8..=15 => r.0,
        n => n - 16 + 17,
    }
}

/// PC-relative 4 bytes, and the same through a pointer.
pub const PCREL: u8 = 0x1b;
pub const INDIRECT: u8 = 0x9b;

/// Appends a CIE, with a personality or not. Returns the offset of its field for the personality, 4 bytes to relocate to a pointer
/// to the function.
pub fn cie(out: &mut Vec<u8>, personality: bool) -> Option<usize> {
    let start = out.len();
    out.extend_from_slice(&[0; 8]);
    out.push(1);
    out.extend_from_slice(if personality { b"zPLR\0" } else { b"zR\0" });
    out.extend_from_slice(&[1, 0x78, 16]);
    let mut at = None;
    if personality {
        out.extend_from_slice(&[7, INDIRECT, 0, 0, 0, 0, PCREL, PCREL]);
        at = Some(out.len() - 6);
    } else {
        out.extend_from_slice(&[1, PCREL]);
    }
    // CFA = rsp + 8, return address at CFA - 8.
    out.extend_from_slice(&[0x0c, 7, 8, 0x90, 1]);
    close(out, start);
    at
}

/// Pads a record and writes its length.
fn close(out: &mut Vec<u8>, start: usize) {
    let end = (out.len() - start).next_multiple_of(8) + start;
    out.resize(end, 0);
    let len = (end - start - 4) as u32;
    out[start..start + 4].copy_from_slice(&len.to_le_bytes());
}

/// Appends the FDE of a function. `cie`: offset of its CIE. Returns the offsets of the fields to relocate: PC-relative address of
/// the function, and of its exception table when it has one.
pub fn fde(out: &mut Vec<u8>, cie: usize, code: &Code, lsda: bool) -> (usize, usize) {
    let start = out.len();
    out.extend_from_slice(&[0; 4]);
    out.extend_from_slice(&((start + 4 - cie) as u32).to_le_bytes());
    let func = out.len();
    out.extend_from_slice(&[0; 4]);
    out.extend_from_slice(&(code.bytes.len() as u32).to_le_bytes());
    out.push(if lsda { 4 } else { 0 });
    let table = out.len();
    if lsda {
        out.extend_from_slice(&[0; 4]);
    }
    let mut pc = 0;
    for &(at, c) in &code.cfi {
        // Nothing can be observed past the last instruction.
        if at as usize >= code.bytes.len() {
            break;
        }
        let d = at - pc;
        pc = at;
        match d {
            0 => {}
            1..=0x3f => out.push(0x40 | d as u8),
            0x40..=0xff => out.extend_from_slice(&[2, d as u8]),
            0x100..=0xffff => {
                out.push(3);
                out.extend_from_slice(&(d as u16).to_le_bytes());
            }
            _ => {
                out.push(4);
                out.extend_from_slice(&d.to_le_bytes());
            }
        }
        match c {
            Cfi::DefCfa(r, n) => {
                out.extend_from_slice(&[0x0c, dwarf(r)]);
                uleb(out, n as u64);
            }
            Cfi::CfaOffset(n) => {
                out.push(0x0e);
                uleb(out, n as u64);
            }
            Cfi::CfaReg(r) => out.extend_from_slice(&[0x0d, dwarf(r)]),
            Cfi::Save(r, n) => {
                out.push(0x80 | dwarf(r));
                uleb(out, (-n / 8) as u64);
            }
            Cfi::Restore(r) => out.push(0xc0 | dwarf(r)),
            Cfi::Remember => out.push(0x0a),
            Cfi::Recall => out.push(0x0b),
        }
    }
    close(out, start);
    (func, table)
}

/// Appends the exception table of a function (aligned to 4 by the caller). Returns the fields to relocate: 4 bytes, PC-relative
/// address of a pointer to the type info; a catch-all has none.
pub fn lsda(out: &mut Vec<u8>, code: &Code, eh: &Eh) -> Vec<(usize, zeus_ir::Sym)> {
    // Filters: from word index to byte offset.
    let mut filter_at = Vec::with_capacity(eh.filters.len());
    let mut filters = Vec::new();
    for &f in &eh.filters {
        filter_at.push(filters.len() as i64);
        uleb(&mut filters, f as u64);
    }
    // One chain per landing pad, first clause first.
    let mut actions = Vec::new();
    let mut first = Vec::with_capacity(eh.pads.len());
    for pad in &eh.pads {
        first.push(actions.len() as u64 + 1);
        for (i, &t) in pad.iter().enumerate() {
            let t = if t < 0 { -1 - filter_at[(-t - 1) as usize] } else { t as i64 };
            sleb(&mut actions, t);
            // The next record is right after this byte.
            actions.push((i + 1 < pad.len()) as u8);
        }
    }
    let mut sites = Vec::new();
    for s in &code.sites {
        uleb(&mut sites, s.start as u64);
        uleb(&mut sites, (s.end - s.start) as u64);
        uleb(&mut sites, s.pad as u64);
        uleb(&mut sites, if s.action == 0 { 0 } else { first[s.action as usize - 1] });
    }
    let types = !eh.types.is_empty() || !filters.is_empty();
    out.extend_from_slice(&[0xff, if types { INDIRECT } else { 0xff }]);
    let mut tail = vec![1];
    uleb(&mut tail, sites.len() as u64);
    tail.extend_from_slice(&sites);
    tail.extend_from_slice(&actions);
    let mut fields = Vec::new();
    if !types {
        out.extend_from_slice(&tail);
        return fields;
    }
    // The type table ends where this offset says, aligned to 4: the size of the offset changes the padding, which goes before the
    // types.
    let size = tail.len() + 4 * eh.types.len();
    let mut len = 0;
    let pad = loop {
        let mut field = Vec::new();
        let after = out.len() + len;
        let pad = (after + tail.len()).next_multiple_of(4) - after - tail.len();
        uleb(&mut field, (size + pad) as u64);
        if field.len() <= len {
            // Longer forms of the same number are fine if a smaller padding made it shrink.
            while field.len() < len {
                *field.last_mut().unwrap() |= 0x80;
                field.push(0);
            }
            out.extend_from_slice(&field);
            break pad;
        }
        len = field.len();
    };
    out.extend_from_slice(&tail);
    out.resize(out.len() + pad, 0);
    for t in eh.types.iter().rev() {
        if let Some(s) = t {
            fields.push((out.len(), *s));
        }
        out.extend_from_slice(&[0; 4]);
    }
    out.extend_from_slice(&filters);
    fields
}
