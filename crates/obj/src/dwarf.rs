//! Debug information (DWARF 4): the lines, the functions, and which part of a function was copied from another. What debuggers, profilers and the
//! backtraces of Rust need to say where they are. No variables, no types.
use crate::{Code, RelKind};
use std::sync::Arc;
use zeus_ir::util::Map;
use zeus_ir::{Debug, SrcFile, SrcFunc, SrcUnit};

/// What a relocation points to.
#[derive(Copy, Clone)]
pub(crate) enum Ref {
    /// The start of a function, by its index.
    Code(usize),
    Section(usize),
}
const ABBREV: usize = 0;
const INFO: usize = 1;
const LINE: usize = 2;
const RANGES: usize = 3;
const STR: usize = 4;
pub(crate) const NAMES: [&[u8]; 5] = [b".debug_abbrev", b".debug_info", b".debug_line", b".debug_ranges", b".debug_str"];
pub(crate) const STRINGS: usize = STR;

#[derive(Default)]
pub(crate) struct Section {
    pub bytes: Vec<u8>,
    pub fixes: Vec<(u64, RelKind, Ref, i64)>,
}

impl Section {
    fn u8(&mut self, x: u8) {
        self.bytes.push(x);
    }
    fn u16(&mut self, x: u16) {
        self.bytes.extend_from_slice(&x.to_le_bytes());
    }
    fn u32(&mut self, x: u32) {
        self.bytes.extend_from_slice(&x.to_le_bytes());
    }
    fn u64(&mut self, x: u64) {
        self.bytes.extend_from_slice(&x.to_le_bytes());
    }
    fn uleb(&mut self, mut x: u64) {
        while x >= 0x80 {
            self.u8(x as u8 | 0x80);
            x >>= 7;
        }
        self.u8(x as u8);
    }
    fn sleb(&mut self, mut x: i64) {
        loop {
            let b = x as u8 & 0x7f;
            x >>= 7;
            if x == 0 && b & 0x40 == 0 || x == -1 && b & 0x40 != 0 {
                return self.u8(b);
            }
            self.u8(b | 0x80);
        }
    }
    fn text(&mut self, s: &[u8]) {
        self.bytes.extend(s.iter().copied().filter(|&b| b != 0));
        self.u8(0);
    }
    /// 32 bits: an offset in a section.
    fn offset(&mut self, section: usize, at: usize) {
        self.fixes.push((self.bytes.len() as u64, RelKind::Abs32, Ref::Section(section), at as i64));
        self.u32(0);
    }
    /// 64 bits: a place in the code.
    fn address(&mut self, code: usize, at: u32) {
        self.fixes.push((self.bytes.len() as u64, RelKind::Abs64, Ref::Code(code), at as i64));
        self.u64(0);
    }
    /// Fills the 32 bits at `at` with the number of bytes after them.
    fn close(&mut self, at: usize) {
        let n = (self.bytes.len() - at - 4) as u32;
        self.bytes[at..at + 4].copy_from_slice(&n.to_le_bytes());
    }
}

/// Kinds of entries: (tag, has children, attributes and their forms).
type Kind = (u8, bool, &'static [(u16, u8)]);
const ADDR: u8 = 0x01;
const DATA2: u8 = 0x05;
const DATA4: u8 = 0x06;
const DATA1: u8 = 0x0b;
const STRP: u8 = 0x0e;
const UDATA: u8 = 0x0f;
const REF4: u8 = 0x13;
const SEC_OFFSET: u8 = 0x17;
const FUNC: [(u16, u8); 4] = [(0x03, STRP), (0x6e, STRP), (0x3a, UDATA), (0x3b, UDATA)];
/// Unit; function; function with others copied in it; function that was copied; copy, in one piece or several, without or with others in it.
#[rustfmt::skip]
const KINDS: [Kind; 8] = [
    (0x11, true, &[(0x25, STRP), (0x13, DATA2), (0x03, STRP), (0x1b, STRP), (0x10, SEC_OFFSET), (0x11, ADDR), (0x55, SEC_OFFSET)]),
    (0x2e, false, &[FUNC[0], FUNC[1], FUNC[2], FUNC[3], (0x11, ADDR), (0x12, DATA4)]),
    (0x2e, true, &[FUNC[0], FUNC[1], FUNC[2], FUNC[3], (0x11, ADDR), (0x12, DATA4)]),
    (0x2e, false, &[FUNC[0], FUNC[1], FUNC[2], FUNC[3], (0x20, DATA1)]),
    (0x1d, false, &[(0x31, REF4), (0x58, UDATA), (0x59, UDATA), (0x57, UDATA), (0x11, ADDR), (0x12, DATA4)]),
    (0x1d, true, &[(0x31, REF4), (0x58, UDATA), (0x59, UDATA), (0x57, UDATA), (0x11, ADDR), (0x12, DATA4)]),
    (0x1d, false, &[(0x31, REF4), (0x58, UDATA), (0x59, UDATA), (0x57, UDATA), (0x55, SEC_OFFSET)]),
    (0x1d, true, &[(0x31, REF4), (0x58, UDATA), (0x59, UDATA), (0x57, UDATA), (0x55, SEC_OFFSET)]),
];

#[derive(Default)]
struct Writer {
    out: [Section; 5],
    strings: Map<Box<[u8]>, u32>,
}

/// The files of a unit, numbered from 1, and its folders.
struct Files<'a> {
    unit: &'a SrcFile,
    list: Vec<&'a Arc<SrcFile>>,
    number: Map<&'a SrcFile, u32>,
}

impl<'a> Files<'a> {
    fn number(&mut self, f: &'a Arc<SrcFile>) -> u32 {
        *self.number.entry(f).or_insert_with(|| {
            self.list.push(f);
            self.list.len() as u32
        })
    }
}

/// The sections, or `None` when nothing was compiled with `-g`.
pub(crate) fn build(codes: &[Code]) -> Option<[Section; 5]> {
    let mut units: Vec<(&Arc<SrcUnit>, Vec<usize>)> = Vec::new();
    let mut unit_of: Map<&SrcUnit, usize> = Map::default();
    for (i, c) in codes.iter().enumerate() {
        let Some(d) = &c.debug else { continue };
        let u = &d.scopes[0].func.unit;
        let n = *unit_of.entry(u).or_insert_with(|| {
            units.push((u, Vec::new()));
            units.len() - 1
        });
        units[n].1.push(i);
    }
    if units.is_empty() {
        return None;
    }
    let mut w = Writer::default();
    for (n, k) in KINDS.iter().enumerate() {
        let a = &mut w.out[ABBREV];
        a.uleb(n as u64 + 1);
        a.uleb(k.0 as u64);
        a.u8(k.1 as u8);
        for &(name, form) in k.2 {
            a.uleb(name as u64);
            a.uleb(form as u64);
        }
        a.u16(0);
    }
    w.out[ABBREV].u8(0);
    for (u, list) in &units {
        w.unit(codes, u, list);
    }
    Some(w.out)
}

impl Writer {
    fn string(&mut self, s: &[u8]) -> usize {
        if let Some(&at) = self.strings.get(s) {
            return at as usize;
        }
        let at = self.out[STR].bytes.len() as u32;
        self.out[STR].text(s);
        self.strings.insert(s.into(), at);
        at as usize
    }
    fn strp(&mut self, s: &[u8]) {
        let at = self.string(s);
        self.out[INFO].offset(STR, at);
    }

    fn unit(&mut self, codes: &[Code], u: &SrcUnit, list: &[usize]) {
        let mut files = Files { unit: &u.file, list: Vec::new(), number: Map::default() };
        files.number(&u.file);
        let start = self.out[INFO].bytes.len();
        let i = &mut self.out[INFO];
        i.u32(0);
        i.u16(4);
        i.offset(ABBREV, 0);
        i.u8(8);
        i.uleb(1);
        self.strp(b"Zeus");
        self.out[INFO].u16(u.language);
        self.strp(&u.file.name);
        self.strp(&u.file.dir);
        let (line, ranges) = (self.out[LINE].bytes.len(), self.out[RANGES].bytes.len());
        let i = &mut self.out[INFO];
        i.offset(LINE, line);
        i.u64(0);
        i.offset(RANGES, ranges);
        for &c in list {
            let r = &mut self.out[RANGES];
            r.address(c, 0);
            r.address(c, codes[c].bytes.len() as u32);
        }
        self.out[RANGES].u64(0);
        self.out[RANGES].u64(0);

        // Functions that were copied somewhere, before the copies that name them.
        let mut origin: Map<&SrcFunc, u32> = Map::default();
        let trees: Vec<Tree> = list.iter().map(|&c| Tree::new(&codes[c])).collect();
        for (&c, t) in list.iter().zip(&trees) {
            let d = codes[c].debug.as_ref().unwrap();
            for (s, _) in t.spans.iter().enumerate().skip(1).filter(|s| !s.1.is_empty()) {
                let f = &*d.scopes[s].func;
                if !origin.contains_key(f) {
                    origin.insert(f, (self.out[INFO].bytes.len() - start) as u32);
                    self.out[INFO].uleb(4);
                    self.func(f, &mut files);
                    self.out[INFO].u8(1);
                }
            }
        }
        for (&c, t) in list.iter().zip(&trees) {
            let d = codes[c].debug.as_ref().unwrap();
            let inside = !t.inner[0].is_empty();
            self.out[INFO].uleb(2 + inside as u64);
            self.func(&d.scopes[0].func, &mut files);
            self.out[INFO].address(c, 0);
            self.out[INFO].u32(codes[c].bytes.len() as u32);
            if inside {
                self.copies(c, d, t, 0, &origin, &mut files);
                self.out[INFO].u8(0);
            }
        }
        self.out[INFO].u8(0);
        self.out[INFO].close(start);
        self.lines(codes, list, files);
    }

    fn func<'a>(&mut self, f: &'a SrcFunc, files: &mut Files<'a>) {
        self.strp(&f.name);
        self.strp(if f.linkage.is_empty() { &f.name } else { &f.linkage });
        let n = files.number(&f.file);
        self.out[INFO].uleb(n as u64);
        self.out[INFO].uleb(f.line as u64);
    }

    /// The functions copied right into scope `s`, and those in them.
    fn copies<'a>(&mut self, code: usize, d: &'a Debug, t: &Tree, s: usize, origin: &Map<&SrcFunc, u32>, files: &mut Files<'a>) {
        for &x in &t.inner[s] {
            let (spans, scope) = (&t.spans[x as usize], &d.scopes[x as usize]);
            let inside = !t.inner[x as usize].is_empty();
            let whole = spans.len() == 1;
            let at = scope.call.checked_sub(1).map(|p| d.places[p as usize]).unwrap_or_default();
            let file = if scope.call == 0 { 0 } else { files.number(&d.files[at.file as usize]) };
            let i = &mut self.out[INFO];
            i.uleb(5 + inside as u64 + 2 * !whole as u64);
            i.u32(origin[&*scope.func]);
            i.uleb(file as u64);
            i.uleb(at.line as u64);
            i.uleb(at.column as u64);
            if whole {
                i.address(code, spans[0].0);
                i.u32(spans[0].1 - spans[0].0);
            } else {
                let r = self.out[RANGES].bytes.len();
                self.out[INFO].offset(RANGES, r);
                let r = &mut self.out[RANGES];
                // From the start of the function.
                r.u64(u64::MAX);
                r.address(code, 0);
                for &(a, b) in spans {
                    r.u64(a as u64);
                    r.u64(b as u64);
                }
                r.u64(0);
                r.u64(0);
            }
            if inside {
                self.copies(code, d, t, x as usize, origin, files);
                self.out[INFO].u8(0);
            }
        }
    }

    fn lines<'a>(&mut self, codes: &'a [Code], list: &[usize], mut files: Files<'a>) {
        const BASE: i64 = -5;
        const RANGE: i64 = 14;
        const FIRST: u8 = 13;
        let mut p = Section::default();
        for &c in list {
            let d = codes[c].debug.as_ref().unwrap();
            // extended: set the address
            p.bytes.extend_from_slice(&[0, 9, 2]);
            p.address(c, 0);
            let own = &d.scopes[0].func;
            let (mut at, mut file, mut line, mut column) = (0u32, 1u32, 1i64, 0u16);
            let mut row = |p: &mut Section, off: u32, f: u32, l: u32, col: u16| {
                if f != file {
                    p.u8(4);
                    p.uleb(f as u64);
                    file = f;
                }
                if col != column {
                    p.u8(5);
                    p.uleb(col as u64);
                    column = col;
                }
                let (step, go) = (l as i64 - line, (off - at) as i64);
                (line, at) = (l as i64, off);
                let near = (BASE..BASE + RANGE).contains(&step);
                let code = (step - BASE) + RANGE * go + FIRST as i64;
                if near && code <= 255 {
                    return p.u8(code as u8);
                }
                if go != 0 {
                    p.u8(2);
                    p.uleb(go as u64);
                }
                if near {
                    p.u8(((step - BASE) + FIRST as i64) as u8);
                } else {
                    p.u8(3);
                    p.sleb(step);
                    p.u8(1);
                }
            };
            if codes[c].rows.first().is_none_or(|r| r.0 != 0) {
                row(&mut p, 0, files.number(&own.file), own.line, 0);
            }
            for &(off, n) in &codes[c].rows {
                let x = &d.places[n as usize - 1];
                row(&mut p, off, files.number(&d.files[x.file as usize]), x.line, x.column);
            }
            let end = codes[c].bytes.len() as u32 - at;
            p.u8(2);
            p.uleb(end as u64);
            p.bytes.extend_from_slice(&[0, 1, 1]);
        }
        let l = &mut self.out[LINE];
        let start = l.bytes.len();
        l.u32(0);
        l.u16(4);
        let header = l.bytes.len();
        l.u32(0);
        l.bytes.extend_from_slice(&[1, 1, 1, BASE as i8 as u8, RANGE as u8, FIRST, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 1]);
        let mut dirs: Vec<&[u8]> = Vec::new();
        let dir_of: Vec<usize> = files
            .list
            .iter()
            .map(|f| {
                if f.name.first() == Some(&b'/') || f.dir.is_empty() || f.dir == files.unit.dir {
                    return 0;
                }
                1 + dirs.iter().position(|d| *d == &*f.dir).unwrap_or_else(|| {
                    dirs.push(&f.dir);
                    dirs.len() - 1
                })
            })
            .collect();
        dirs.iter().for_each(|d| l.text(d));
        l.u8(0);
        for (f, dir) in files.list.iter().zip(dir_of) {
            l.text(if f.name.is_empty() { b"?" } else { &f.name });
            l.uleb(dir as u64);
            l.u16(0);
        }
        l.u8(0);
        l.close(header);
        let base = l.bytes.len() as u64;
        l.bytes.extend_from_slice(&p.bytes);
        l.fixes.extend(p.fixes.into_iter().map(|(at, k, r, add)| (at + base, k, r, add)));
        l.close(start);
    }
}

/// The functions copied into one, as a tree.
struct Tree {
    /// By scope: its pieces of code, in order.
    spans: Vec<Vec<(u32, u32)>>,
    /// By scope: those right inside.
    inner: Vec<Vec<u32>>,
}

impl Tree {
    fn new(c: &Code) -> Tree {
        let d = c.debug.as_ref().unwrap();
        let n = d.scopes.len();
        let mut t = Tree { spans: vec![Vec::new(); n], inner: vec![Vec::new(); n] };
        let around = |s: usize| if d.scopes[s].call == 0 { 0 } else { d.places[d.scopes[s].call as usize - 1].scope as usize };
        for (k, &(off, p)) in c.rows.iter().enumerate() {
            let end = c.rows.get(k + 1).map_or(c.bytes.len() as u32, |r| r.0);
            let mut s = d.places[p as usize - 1].scope as usize;
            // (Never more turns than there are scopes, even if the file was broken.)
            for _ in 0..n {
                if s == 0 {
                    break;
                }
                if t.spans[s].is_empty() {
                    t.inner[around(s)].push(s as u32);
                }
                match t.spans[s].last_mut() {
                    Some(l) if l.1 == off => l.1 = end,
                    Some(l) if l.1 > off => {}
                    _ => t.spans[s].push((off, end)),
                }
                s = around(s);
            }
        }
        t
    }
}
