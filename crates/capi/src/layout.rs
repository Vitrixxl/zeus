//! Data layout strings: sizes, alignments, struct offsets.
use crate::graph::*;
use crate::types::*;

/// What the x86-64 System V back end lays data out with.
pub const X86_64: &str = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128";

/// Adds what newer versions expect of x86 layouts, as LLVM does when it reads an older file.
pub fn upgrade(s: &[u8], triple: &[u8]) -> Vec<u8> {
    let mut s = String::from_utf8_lossy(s).into_owned();
    let t = String::from_utf8_lossy(triple);
    if !(t.starts_with("x86_64") || t.starts_with('i') && t.get(2..4) == Some("86")) {
        return s.into_bytes();
    }
    const SPACES: &str = "-p270:32:32-p271:32:32-p272:64:64";
    if !s.contains(SPACES) && (s.starts_with("e-m:") || s.starts_with("E-m:")) && s.len() > 5 {
        let at = if s[5..].starts_with("-p:32:32") { 13 } else { 5 };
        if s[at..].starts_with('-') {
            s.insert_str(at, SPACES);
        }
    }
    if !s.contains("-i128:128") && s.starts_with('e') {
        // Before the first specification that is not about mangling, pointers or integers.
        let mut at = 1;
        for part in s[1..].split_inclusive('-').skip(1).map(|p| p.trim_end_matches('-')) {
            if !part.starts_with(['m', 'p', 'i']) {
                break;
            }
            at += 1 + part.len();
        }
        s.insert_str(at, "-i128:128");
    }
    s.into_bytes()
}

#[derive(Clone)]
pub struct DataLayout {
    pub text: Name2,
    pub big: bool,
    /// (space, bits, ABI alignment, preferred alignment, index bits), in bytes for the alignments.
    ptrs: Vec<(u32, u32, u32, u32, u32)>,
    /// (bits, ABI alignment, preferred alignment), sorted by width.
    ints: Vec<(u32, u32, u32)>,
    floats: Vec<(u32, u32, u32)>,
    vecs: Vec<(u32, u32, u32)>,
    agg: (u32, u32),
    pub alloca_space: u32,
    pub global_space: u32,
    pub program_space: u32,
    /// `_` before symbols on Mach-O and 32-bit COFF.
    pub prefix: u8,
}

/// A clonable NUL-terminated string.
pub type Name2 = std::ffi::CString;

fn set(v: &mut Vec<(u32, u32, u32)>, bits: u32, abi: u32, pref: u32) {
    match v.binary_search_by_key(&bits, |x| x.0) {
        Ok(i) => v[i] = (bits, abi, pref),
        Err(i) => v.insert(i, (bits, abi, pref)),
    }
}

impl DataLayout {
    pub fn parse(s: &[u8]) -> Result<DataLayout, String> {
        let text = std::str::from_utf8(s).map_err(|_| "Malformed data layout".to_string())?;
        let mut d = DataLayout {
            text: Name2::new(text).unwrap_or_default(),
            big: false,
            ptrs: vec![(0, 64, 8, 8, 64)],
            ints: vec![(8, 1, 1), (16, 2, 2), (32, 4, 4), (64, 4, 8)],
            floats: vec![(16, 2, 2), (32, 4, 4), (64, 8, 8), (128, 16, 16)],
            vecs: vec![(64, 8, 8), (128, 16, 16)],
            agg: (1, 8),
            alloca_space: 0,
            global_space: 0,
            program_space: 0,
            prefix: 0,
        };
        if text.is_empty() {
            return Ok(d);
        }
        for spec in text.split('-') {
            if spec.is_empty() {
                return Err("empty specification is not allowed".into());
            }
            let bad = || format!("malformed specification '{spec}' in data layout");
            let num = |s: &str| s.parse::<u32>().map_err(|_| bad());
            let (k, rest) = spec.split_at(1);
            let mut parts = rest.split(':');
            let head = parts.next().unwrap_or("");
            let rest: Vec<&str> = parts.collect();
            // Alignments are given in bits.
            let al = |i: usize| -> Result<Option<u32>, String> { rest.get(i).map(|s| num(s).map(|b| b / 8)).transpose() };
            match k {
                "e" => d.big = false,
                "E" => d.big = true,
                "p" => {
                    let head = head.trim_start_matches(['u', 'e']);
                    let space = if head.is_empty() { 0 } else { num(head)? };
                    let bits = num(rest.first().ok_or_else(bad)?)?;
                    let abi = al(1)?.ok_or_else(bad)?;
                    let pref = al(2)?.unwrap_or(abi);
                    let index = rest.get(3).map(|s| num(s)).transpose()?.unwrap_or(bits);
                    d.ptrs.retain(|p| p.0 != space);
                    d.ptrs.push((space, bits, abi, pref, index));
                }
                "i" | "f" | "v" => {
                    let bits = num(head)?;
                    let abi = al(0)?.ok_or_else(bad)?;
                    let pref = al(1)?.unwrap_or(abi);
                    let v = match k {
                        "i" => &mut d.ints,
                        "f" => &mut d.floats,
                        _ => &mut d.vecs,
                    };
                    set(v, bits, abi.max(1), pref.max(abi).max(1));
                }
                "a" => {
                    let abi = al(0)?.ok_or_else(bad)?;
                    d.agg = (abi.max(1), al(1)?.unwrap_or(abi).max(1));
                }
                "A" => d.alloca_space = num(head)?,
                "G" => d.global_space = num(head)?,
                "P" => d.program_space = num(head)?,
                "m" => {
                    d.prefix = match rest.first() {
                        Some(&"o") | Some(&"x") => b'_',
                        Some(&("e" | "l" | "w" | "m" | "a")) => 0,
                        _ => return Err(bad()),
                    }
                }
                "n" | "S" | "F" => {}
                _ => return Err(format!("unknown specifier '{k}' in data layout")),
            }
        }
        Ok(d)
    }
    fn ptr(&self, space: u32) -> (u32, u32, u32, u32, u32) {
        *self.ptrs.iter().find(|p| p.0 == space).unwrap_or_else(|| self.ptrs.iter().find(|p| p.0 == 0).unwrap())
    }
    pub fn pointer_bits(&self, space: u32) -> u32 {
        self.ptr(space).1
    }
    pub fn index_bits(&self, space: u32) -> u32 {
        self.ptr(space).4
    }
    pub fn bits(&self, t: T) -> u64 {
        match t.kind {
            tk::INT | tk::BYTE => t.n,
            tk::PTR => self.ptr(t.n as u32).1 as u64,
            tk::LABEL => self.ptr(0).1 as u64,
            tk::VEC | tk::SVEC => self.bits(t.subs[0]) * t.n,
            tk::ARRAY => self.size(t.subs[0]) * t.n * 8,
            tk::STRUCT => self.struct_layout(t).0 * 8,
            tk::AMX => 8192,
            tk::TARGET => 0,
            _ => t.bits() as u64,
        }
    }
    pub fn store_size(&self, t: T) -> u64 {
        self.bits(t).div_ceil(8)
    }
    /// Distance between two elements of an array.
    pub fn size(&self, t: T) -> u64 {
        self.store_size(t).next_multiple_of(self.align(t) as u64)
    }
    pub fn align(&self, t: T) -> u32 {
        self.align_of(t, false)
    }
    pub fn pref_align(&self, t: T) -> u32 {
        self.align_of(t, true)
    }
    fn align_of(&self, t: T, pref: bool) -> u32 {
        let pick = |x: (u32, u32, u32)| if pref { x.2 } else { x.1 };
        match t.kind {
            tk::INT | tk::BYTE => {
                // The smallest type at least that wide, else the widest one.
                let b = t.n as u32;
                pick(*self.ints.iter().find(|x| x.0 >= b).unwrap_or(self.ints.last().unwrap()))
            }
            tk::PTR | tk::LABEL => {
                let p = self.ptr(if t.kind == tk::PTR { t.n as u32 } else { 0 });
                if pref { p.3 } else { p.2 }
            }
            tk::ARRAY => self.align_of(t.subs[0], pref),
            tk::STRUCT => {
                if t.flag && !pref {
                    return 1;
                }
                let own = if t.flag { 1 } else { t.subs.iter().map(|&f| self.align(f)).max().unwrap_or(1) };
                own.max(if pref { self.agg.1 } else { self.agg.0 })
            }
            tk::VEC | tk::SVEC => {
                let b = self.bits(t);
                match self.vecs.iter().find(|x| x.0 as u64 == b) {
                    Some(&x) => pick(x),
                    None => (self.store_size(t).max(1)).next_power_of_two() as u32,
                }
            }
            tk::AMX => 64,
            _ => {
                let b = t.bits();
                match self.floats.iter().find(|x| x.0 == b) {
                    Some(&x) => pick(x),
                    None => (b.div_ceil(8).max(1)).next_power_of_two(),
                }
            }
        }
    }
    /// Size and offset of each field.
    pub fn struct_layout(&self, t: T) -> (u64, Vec<u64>) {
        let (mut at, mut align, mut offs) = (0u64, 1u64, Vec::with_capacity(t.subs.len()));
        for &f in &t.subs {
            let a = if t.flag { 1 } else { self.align(f) as u64 };
            align = align.max(a);
            at = at.next_multiple_of(a);
            offs.push(at);
            at += self.size(f);
        }
        (at.next_multiple_of(align), offs)
    }
    /// Offset of a field of an aggregate or vector.
    pub fn offset(&self, t: T, i: u64) -> u64 {
        match t.kind {
            tk::STRUCT => self.struct_layout(t).1[i as usize],
            _ => i.wrapping_mul(self.size(t.subs[0])),
        }
    }
    /// Alignment LLVM gives a variable it chooses the alignment of.
    pub fn global_align(&self, g: V) -> u32 {
        let explicit = g.align_bytes() as u32;
        let t = g.glob().ty;
        let mut a = self.pref_align(t);
        if explicit != 0 {
            if explicit >= a {
                a = explicit;
            } else {
                a = explicit.max(self.align(t));
            }
        }
        // Large initialized data is aligned more.
        if g.nops > 0 && explicit == 0 && a < 16 && self.bits(t) > 128 {
            a = 16;
        }
        a
    }
}

impl M {
    pub fn layout(mut self) -> &'static DataLayout {
        if self.dl.is_none() {
            self.dl = DataLayout::parse(self.layout.bytes()).ok().map(Box::new);
        }
        let p: *const DataLayout = self.dl.as_deref().expect("data layout");
        // SAFETY: lives in the module until the layout string changes; callers use it within one call.
        unsafe { &*p }
    }
}
