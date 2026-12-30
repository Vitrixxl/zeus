//! A small assembler for inline and module-level assembly, in AT&T and Intel syntax, over the encoder.
//!
//! It knows the instructions that C headers, Rust's libraries and the usual hand-written functions use, and the usual
//! directives. Anything else is an error that names it.
use crate::asm::*;
use crate::code::*;
use crate::object::*;
use crate::vec::{V, VFl};
use crate::{names, x87::*};
use std::sync::OnceLock;
use zeus_ir::{Ctx, Sym, util::Map};

/// What an operand of an inline assembly statement became.
#[derive(Copy, Clone, Debug, PartialEq)]
pub enum Arg {
    /// Integer register, printed with this size unless a modifier says otherwise.
    Reg(Reg, Size),
    /// Vector register; true for ymm.
    Vec(Reg, bool),
    /// x87 stack register.
    St(u8),
    /// The size only matters for the modifier `z` and for Intel syntax.
    Mem(Mem, Option<Size>),
    Imm(i64),
    /// Address of a symbol plus an offset ("i" or "s" constraint).
    Sym(Sym, i64),
    /// A block (asm goto).
    Label(Label),
}

type Res<T = ()> = Result<T, String>;

/// Assembles `template` (LLVM's: `$0`, `${0:k}`, `$$`) at the end of a function. `args`: the operands in LLVM's order, outputs first.
pub fn assemble(a: &mut Asm, ctx: &Ctx, template: &[u8], intel: bool, args: &[Arg]) -> Res {
    let text = substitute(template, intel, args)?;
    let mut s = Asmr::new(ctx, args, intel);
    s.func = true;
    s.secs[0].asm = std::mem::take(a);
    let r = s.read(&text).and_then(|_| s.finish_inline());
    *a = std::mem::take(&mut s.secs[0].asm);
    r
}

/// Assembles module-level text.
pub fn module(ctx: &Ctx, text: &[u8]) -> Res<AsmUnit> {
    let mut s = Asmr::new(ctx, &[], false);
    s.read(text)?;
    s.finish_module()
}

// ---- templates ----

const OPEN: u8 = 1;
const CLOSE: u8 = 2;

/// Replaces operands: registers and numbers by their text, the others by a mark that the operand parser knows.
fn substitute(t: &[u8], intel: bool, args: &[Arg]) -> Res<Vec<u8>> {
    let mut out = Vec::with_capacity(t.len() + 16);
    let mut i = 0;
    // Inside `$( att $| intel $)`: which one we are in.
    let mut variant: Option<u32> = None;
    while i < t.len() {
        let keep = variant.is_none_or(|v| v == intel as u32);
        if t[i] != b'$' {
            if keep {
                out.push(t[i]);
            }
            i += 1;
            continue;
        }
        i += 1;
        match t.get(i) {
            Some(b'$') => {
                i += 1;
                if keep {
                    out.push(b'$');
                }
            }
            Some(b'(') => (variant, i) = (Some(0), i + 1),
            Some(b'|') => (variant, i) = (variant.map(|v| v + 1), i + 1),
            Some(b')') => (variant, i) = (None, i + 1),
            _ => {
                let brace = t.get(i) == Some(&b'{');
                i += brace as usize;
                let from = i;
                while t.get(i).is_some_and(|c| c.is_ascii_digit()) {
                    i += 1;
                }
                let n: Option<usize> = std::str::from_utf8(&t[from..i]).unwrap().parse().ok();
                let mut modifier: &[u8] = b"";
                if brace {
                    if t.get(i) == Some(&b':') {
                        let from = i + 1;
                        while t.get(i).is_some_and(|c| *c != b'}') {
                            i += 1;
                        }
                        modifier = &t[from..i];
                    }
                    if t.get(i) != Some(&b'}') {
                        return Err("inline assembly: operand without '}'".into());
                    }
                    i += 1;
                }
                if !keep {
                    continue;
                }
                match (n, modifier) {
                    (None, b"uid") => out.extend_from_slice(b"0"),
                    (None, b"private") => out.extend_from_slice(b".L"),
                    (None, b"comment") => out.push(b'#'),
                    (Some(n), _) if n < args.len() => operand(&mut out, intel, n, args[n], modifier.first().copied())?,
                    _ => return Err("inline assembly: bad operand reference".into()),
                }
            }
        }
    }
    Ok(out)
}
fn reg_text(out: &mut Vec<u8>, intel: bool, r: Reg, sz: Size) {
    if !intel {
        out.push(b'%');
    }
    out.extend_from_slice(names::GPR[sz as usize][r.0 as usize].as_bytes());
}
fn operand(out: &mut Vec<u8>, intel: bool, n: usize, a: Arg, m: Option<u8>) -> Res {
    let bad = || Err(format!("inline assembly: modifier '{}' on operand {n}", m.unwrap_or(b' ') as char));
    let mark = |out: &mut Vec<u8>, m: u8| out.extend_from_slice(&[OPEN, n as u8, m, CLOSE]);
    match a {
        Arg::Reg(r, sz) => {
            let sz = match m {
                Some(b'b') => Size::B,
                Some(b'w') => Size::W,
                Some(b'k') => Size::D,
                Some(b'q' | b'V' | b'a' | b'A') => Size::Q,
                Some(b'z') => {
                    out.push(b"bwlq"[sz as usize]);
                    return Ok(());
                }
                Some(b'h') => {
                    if r.0 >= 4 {
                        return Err(format!("inline assembly: {r:?} has no high byte"));
                    }
                    if !intel {
                        out.push(b'%');
                    }
                    out.extend_from_slice(["ah", "ch", "dh", "bh"][r.0 as usize].as_bytes());
                    return Ok(());
                }
                None | Some(b'c' | b'P' | b'n' | b'p') => sz,
                _ => return bad(),
            };
            match m {
                Some(b'V') => out.extend_from_slice(names::GPR[3][r.0 as usize].as_bytes()),
                Some(b'a') => {
                    out.push(if intel { b'[' } else { b'(' });
                    reg_text(out, intel, r, sz);
                    out.push(if intel { b']' } else { b')' });
                }
                Some(b'A') => {
                    if !intel {
                        out.push(b'*');
                    }
                    reg_text(out, intel, r, sz);
                }
                _ => reg_text(out, intel, r, sz),
            }
        }
        Arg::Vec(r, y) => {
            let y = match m {
                None => y,
                Some(b'x') => false,
                Some(b't') => true,
                _ => return bad(),
            };
            out.extend_from_slice(format!("{}{}mm{}", if intel { "" } else { "%" }, if y { "y" } else { "x" }, r.hw()).as_bytes());
        }
        Arg::St(i) => out.extend_from_slice(format!("{}st({i})", if intel { "" } else { "%" }).as_bytes()),
        Arg::Imm(v) => {
            let v = if m == Some(b'n') { v.wrapping_neg() } else { v };
            if !intel && !matches!(m, Some(b'c' | b'P' | b'n' | b'a' | b'p')) {
                out.push(b'$');
            }
            out.extend_from_slice(v.to_string().as_bytes());
        }
        Arg::Mem(_, sz) if m == Some(b'z') => match sz {
            Some(s) => out.push(b"bwlq"[s as usize]),
            None => return bad(),
        },
        Arg::Mem(..) => {
            if m == Some(b'A') && !intel {
                out.push(b'*');
            }
            mark(out, m.unwrap_or(b' '));
        }
        Arg::Sym(..) | Arg::Label(_) => {
            // An immediate, unless used as an address or a jump target.
            if !intel && matches!(a, Arg::Sym(..)) && !matches!(m, Some(b'c' | b'P' | b'a' | b'p' | b'l')) {
                out.push(b'$');
            }
            mark(out, m.unwrap_or(b' '));
        }
    }
    Ok(())
}

// ---- expressions ----

/// A label of this text, by number; a name; a symbol of the module.
#[derive(Clone, PartialEq, Debug)]
enum Ref {
    Lab(u32),
    Name(Vec<u8>),
    Sym(Sym),
}

/// `plus - minus + off`, with a relocation modifier (`@GOTPCREL`...).
#[derive(Clone, Default, Debug, PartialEq)]
struct Ex {
    plus: Option<Ref>,
    minus: Option<Ref>,
    off: i64,
    at: Option<String>,
}
impl Ex {
    fn num(v: i64) -> Ex {
        Ex { off: v, ..Ex::default() }
    }
    fn constant(&self) -> Option<i64> {
        (self.plus.is_none() && self.minus.is_none()).then_some(self.off)
    }
}

#[derive(Clone, Debug)]
enum O {
    R(Reg, Size),
    V(Reg, bool),
    /// An MMX register.
    Mm(u8),
    St(u8),
    Seg(u8),
    /// Control (true) or debug register.
    Cr(bool, u8),
    Imm(Ex),
    M(Mem, Option<Size>),
    /// Target of a jump or call.
    To(Ex),
}

struct Lab {
    name: Vec<u8>,
    /// Section it is in, once placed.
    at: Option<usize>,
    /// Its number in the encoder of each section that names it.
    of: Vec<(usize, Label)>,
    export: Option<Vec<u8>>,
}

#[derive(Default)]
struct SymInfo {
    lab: Option<u32>,
    set: Option<Ex>,
    common: Option<(u64, u64)>,
    bind: Option<u8>,
    vis: u8,
    kind: u8,
    size: Option<Ex>,
}

#[derive(Default)]
struct Sect {
    head: AsmSection,
    asm: Asm,
}

struct Asmr<'a> {
    ctx: &'a Ctx,
    args: &'a [Arg],
    intel: bool,
    /// Registers have no `%` in AT&T syntax (`.intel_syntax noprefix` never has).
    func: bool,
    /// The address just read has a ymm index.
    wide_index: bool,
    /// Sizes of the registers of the current instruction's address: 32 bits, 64 bits.
    address: [bool; 2],
    /// Intel: `ymmword ptr`.
    wide_mem: bool,
    /// First reading: only where labels are.
    dry: bool,
    /// Section of each named label, from the first reading: one can be used before it is placed.
    known: Map<Vec<u8>, usize>,
    secs: Vec<Sect>,
    cur: usize,
    prev: usize,
    stack: Vec<(usize, usize)>,
    labs: Vec<Lab>,
    /// Numeric labels: last one placed, next one if already named.
    nums: Map<u32, (Option<u32>, Option<u32>)>,
    syms: Map<Vec<u8>, SymInfo>,
    order: Vec<Vec<u8>>,
}

/// A statement being read.
struct P<'t> {
    s: &'t [u8],
    i: usize,
}
impl<'t> P<'t> {
    fn new(s: &'t [u8]) -> P<'t> {
        P { s, i: 0 }
    }
    fn ws(&mut self) {
        while self.s.get(self.i).is_some_and(|c| c.is_ascii_whitespace()) {
            self.i += 1;
        }
    }
    fn peek(&mut self) -> u8 {
        self.ws();
        self.s.get(self.i).copied().unwrap_or(0)
    }
    fn eat(&mut self, c: u8) -> bool {
        let r = self.peek() == c;
        self.i += r as usize;
        r
    }
    fn end(&mut self) -> bool {
        self.ws();
        self.i >= self.s.len()
    }
    fn is_name(c: u8, first: bool) -> bool {
        c.is_ascii_alphabetic() || c == b'_' || c == b'.' || c >= 0x80 || !first && (c.is_ascii_digit() || c == b'$')
    }
    fn word(&mut self) -> &'t [u8] {
        self.ws();
        let from = self.i;
        while self.s.get(self.i).is_some_and(|&c| Self::is_name(c, self.i == from)) {
            self.i += 1;
        }
        &self.s[from..self.i]
    }
    /// A name, quoted or not.
    fn name(&mut self) -> Vec<u8> {
        if self.peek() == b'"' { self.string().unwrap_or_default() } else { self.word().to_vec() }
    }
    fn string(&mut self) -> Res<Vec<u8>> {
        if !self.eat(b'"') {
            return Err("assembly: string expected".into());
        }
        let mut out = Vec::new();
        loop {
            let c = *self.s.get(self.i).ok_or("assembly: string without end")?;
            self.i += 1;
            match c {
                b'"' => return Ok(out),
                b'\\' => {
                    let c = *self.s.get(self.i).ok_or("assembly: string without end")?;
                    self.i += 1;
                    match c {
                        b'n' => out.push(b'\n'),
                        b't' => out.push(b'\t'),
                        b'r' => out.push(b'\r'),
                        b'b' => out.push(8),
                        b'f' => out.push(12),
                        b'0'..=b'7' => {
                            let mut v = (c - b'0') as u32;
                            for _ in 0..2 {
                                match self.s.get(self.i) {
                                    Some(&d @ b'0'..=b'7') => (v, self.i) = (v * 8 + (d - b'0') as u32, self.i + 1),
                                    _ => break,
                                }
                            }
                            out.push(v as u8);
                        }
                        b'x' => {
                            let mut v = 0;
                            while let Some(d) = self.s.get(self.i).and_then(|&d| (d as char).to_digit(16)) {
                                (v, self.i) = (v * 16 + d, self.i + 1);
                            }
                            out.push(v as u8);
                        }
                        c => out.push(c),
                    }
                }
                c => out.push(c),
            }
        }
    }
    fn number(&mut self) -> Res<i64> {
        let from = self.i;
        while self.s.get(self.i).is_some_and(|c| c.is_ascii_alphanumeric()) {
            self.i += 1;
        }
        let t = std::str::from_utf8(&self.s[from..self.i]).unwrap().to_ascii_lowercase();
        let u = t.trim_end_matches(['u', 'l']);
        let v = if let Some(h) = u.strip_prefix("0x") {
            u64::from_str_radix(h, 16)
        } else if let Some(b) = u.strip_prefix("0b").filter(|b| b.bytes().all(|c| matches!(c, b'0' | b'1'))) {
            u64::from_str_radix(b, 2)
        } else if let Some(h) = t.strip_suffix('h') {
            u64::from_str_radix(h, 16)
        } else if u.len() > 1 && u.starts_with('0') {
            u64::from_str_radix(&u[1..], 8)
        } else {
            u.parse()
        };
        v.map(|v| v as i64).map_err(|_| format!("assembly: bad number '{t}'"))
    }
}

/// Register names, without `%`.
fn register(n: &[u8]) -> Option<O> {
    static MAP: OnceLock<Map<&'static str, O>> = OnceLock::new();
    let map = MAP.get_or_init(|| {
        let mut m: Map<&'static str, O> = Map::default();
        for (s, row) in [Size::B, Size::W, Size::D, Size::Q].into_iter().zip(&names::GPR) {
            for (r, n) in row.iter().enumerate() {
                m.insert(n, O::R(Reg(r as u8), s));
            }
        }
        for (r, n) in ["ah", "ch", "dh", "bh"].into_iter().enumerate() {
            m.insert(n, O::R(Reg(36 + r as u8), Size::B));
        }
        for (r, n) in ["es", "cs", "ss", "ds", "fs", "gs"].into_iter().enumerate() {
            m.insert(n, O::Seg(r as u8));
        }
        m
    });
    let n = std::str::from_utf8(n).ok()?.to_ascii_lowercase();
    if let Some(r) = map.get(n.as_str()) {
        return Some(r.clone());
    }
    let num = |p: &str, max: u8| n.strip_prefix(p).and_then(|k| k.parse::<u8>().ok()).filter(|&k| k < max);
    if let Some(k) = num("xmm", 16) {
        return Some(O::V(Reg::xmm(k), false));
    }
    if let Some(k) = num("ymm", 16) {
        return Some(O::V(Reg::xmm(k), true));
    }
    if let Some(k) = num("mm", 8) {
        return Some(O::Mm(k));
    }
    if let Some(k) = num("cr", 16) {
        return Some(O::Cr(true, k));
    }
    num("dr", 16).or_else(|| num("db", 16)).map(|k| O::Cr(false, k))
}

fn text(s: &[u8]) -> String {
    String::from_utf8_lossy(s).into_owned()
}

impl<'a> Asmr<'a> {
    fn new(ctx: &'a Ctx, args: &'a [Arg], intel: bool) -> Self {
        let head = AsmSection { name: b".text".as_slice().into(), kind: PROGBITS, flags: A | X, ..Default::default() };
        Asmr {
            ctx,
            args,
            intel,
            func: false,
            wide_index: false,
            address: [false; 2],
            wide_mem: false,
            dry: false,
            known: Map::default(),
            secs: vec![Sect { head, asm: Asm::new(false) }],
            cur: 0,
            prev: 0,
            stack: Vec::new(),
            labs: Vec::new(),
            nums: Map::default(),
            syms: Map::default(),
            order: Vec::new(),
        }
    }
    fn a(&mut self) -> &mut Asm {
        &mut self.secs[self.cur].asm
    }

    // ---- statements ----

    fn read(&mut self, text: &[u8]) -> Res {
        // With one section there is nothing to learn first.
        if text.windows(8).any(|w| w == b".section" || w == b".pushsec") || text.windows(5).any(|w| matches!(w, b".data" | b".text")) || text.windows(4).any(|w| w == b".bss") {
            self.dry = true;
            self.run(text)?;
            self.dry = false;
            self.secs.truncate(1);
            (self.cur, self.prev) = (0, 0);
            self.stack.clear();
        }
        self.run(text)
    }
    fn run(&mut self, text: &[u8]) -> Res {
        let mut i = 0;
        let mut line = Vec::new();
        while i <= text.len() {
            let c = text.get(i).copied().unwrap_or(b'\n');
            match c {
                b'"' => {
                    let from = i;
                    i += 1;
                    while i < text.len() && text[i] != b'"' {
                        i += 1 + (text[i] == b'\\') as usize;
                    }
                    line.extend_from_slice(&text[from..(i + 1).min(text.len())]);
                }
                // The mark of an operand: its number can be any byte.
                OPEN => {
                    line.extend_from_slice(&text[i..i + 4]);
                    i += 3;
                }
                b'/' if text.get(i + 1) == Some(&b'*') => {
                    i += 2;
                    while i < text.len() && !(text[i] == b'*' && text.get(i + 1) == Some(&b'/')) {
                        i += 1;
                    }
                    i += 1;
                    line.push(b' ');
                }
                // (LLVM takes `//` like `#`, in both syntaxes: up to the end of the line, `;` included.)
                b'\n' | b';' | b'#' | b'/' if c != b'/' || text.get(i + 1) == Some(&b'/') => {
                    let is_repeat = {
                        let mut p = P::new(&line);
                        p.word() == b".rept"
                    };
                    if matches!(c, b'#' | b'/') {
                        while text.get(i).is_some_and(|c| *c != b'\n') {
                            i += 1;
                        }
                    }
                    if is_repeat {
                        let mut p = P::new(&line);
                        p.word();
                        let n = if self.dry { 1 } else { self.constant(&mut p)? };
                        let rest = &text[(i + 1).min(text.len())..];
                        let end = rest.windows(5).position(|w| w == b".endr").ok_or("assembly: .rept without .endr")?;
                        let body = rest[..end].to_vec();
                        line.clear();
                        for _ in 0..n {
                            self.run(&body)?;
                        }
                        i += 1 + end + 5;
                        continue;
                    }
                    let l = std::mem::take(&mut line);
                    self.statement(&l).map_err(|e| {
                        let l: String = l.iter().map(|&c| if c < 32 { ' ' } else { c as char }).collect();
                        format!("{e} in \"{}\"", l.trim())
                    })?;
                }
                c => line.push(c),
            }
            i += 1;
        }
        Ok(())
    }
    fn statement(&mut self, line: &[u8]) -> Res {
        let mut p = P::new(line);
        // Labels.
        loop {
            p.ws();
            let from = p.i;
            let digits = p.peek().is_ascii_digit();
            let n = if digits {
                while p.s.get(p.i).is_some_and(|c| c.is_ascii_digit()) {
                    p.i += 1;
                }
                p.s[from..p.i].to_vec()
            } else {
                p.name()
            };
            if !n.is_empty() && p.eat(b':') {
                if self.dry {
                    self.known.insert(n, self.cur);
                } else if digits {
                    let k = text(&n).parse().unwrap();
                    let (_, next) = self.nums.get(&k).copied().unwrap_or_default();
                    let l = next.unwrap_or_else(|| self.new_lab(&n));
                    self.nums.insert(k, (Some(l), None));
                    self.place(l)?;
                } else {
                    let l = self.named_lab(&n);
                    self.place(l)?;
                }
                continue;
            }
            p.i = from;
            break;
        }
        if p.end() {
            return Ok(());
        }
        if self.dry {
            let d = text(p.word());
            let moves = matches!(&d[..], ".text" | ".data" | ".bss" | ".section" | ".pushsection" | ".popsection" | ".previous");
            return if moves { self.directive(&d, &mut p) } else { Ok(()) };
        }
        if p.peek() == b'{' {
            // {vex}, {vex2}, {vex3}, {disp32}: what we do anyway, or do not have to.
            let end = p.s[p.i..].iter().position(|c| *c == b'}').ok_or("assembly: '}' expected")?;
            p.i += end + 1;
        }
        let from = p.i;
        let word = p.word().to_vec();
        if word.is_empty() {
            return Err("assembly: statement not understood".into());
        }
        if p.peek() == b'=' && p.s.get(p.i + 1) != Some(&b'=') {
            p.i += 1;
            let e = self.expr(&mut p)?;
            self.sym(&word).set = Some(e);
            return Ok(());
        }
        if word[0] == b'.' {
            return self.directive(&text(&word), &mut p);
        }
        p.i = from;
        self.instruction(&mut p)
    }

    // ---- labels and symbols ----

    fn new_lab(&mut self, name: &[u8]) -> u32 {
        self.labs.push(Lab { name: name.to_vec(), at: None, of: Vec::new(), export: None });
        self.labs.len() as u32 - 1
    }
    fn sym(&mut self, name: &[u8]) -> &mut SymInfo {
        if !self.syms.contains_key(name) {
            self.order.push(name.to_vec());
        }
        self.syms.entry(name.to_vec()).or_default()
    }
    fn named_lab(&mut self, name: &[u8]) -> u32 {
        if let Some(l) = self.sym(name).lab {
            return l;
        }
        let l = self.new_lab(name);
        self.sym(name).lab = Some(l);
        l
    }
    /// Is this label in the current section, as far as is known?
    fn near(&self, l: u32) -> bool {
        let l = &self.labs[l as usize];
        l.at.or_else(|| self.known.get(&l.name).copied()).is_none_or(|s| s == self.cur)
    }
    /// The label's number in the current section's encoder.
    fn lab_here(&mut self, l: u32) -> Label {
        let cur = self.cur;
        if let Some(x) = self.labs[l as usize].of.iter().find(|x| x.0 == cur) {
            return x.1;
        }
        let x = self.a().label();
        self.labs[l as usize].of.push((cur, x));
        x
    }
    fn place(&mut self, l: u32) -> Res {
        if self.labs[l as usize].at.is_some() {
            return Err(format!("assembly: label {} defined twice", text(&self.labs[l as usize].name)));
        }
        let x = self.lab_here(l);
        self.a().bind(x);
        self.labs[l as usize].at = Some(self.cur);
        Ok(())
    }
    /// A name for this label that relocations of any section can use.
    fn export(&mut self, l: u32) -> Vec<u8> {
        if let Some(n) = &self.labs[l as usize].export {
            return n.clone();
        }
        let n = &self.labs[l as usize].name;
        let n = if n.is_empty() || n[0].is_ascii_digit() || n.starts_with(b".L") {
            // Made unique for the function when it ends.
            let k = self.secs[0].asm.unique();
            format!("\0{k}").into_bytes()
        } else {
            n.clone()
        };
        self.labs[l as usize].export = Some(n.clone());
        n
    }
    fn target(&mut self, r: &Ref) -> RelTarget {
        match r {
            Ref::Sym(s) => RelTarget::Sym(*s),
            Ref::Name(n) => RelTarget::Name(self.a().name(n)),
            Ref::Lab(l) => {
                let n = self.export(*l);
                RelTarget::Name(self.a().name(&n))
            }
        }
    }
    /// The symbol of that name in the module.
    fn module_sym(&self, r: &Ref) -> Res<Sym> {
        let n = match r {
            Ref::Sym(s) => return Ok(*s),
            Ref::Name(n) => n,
            Ref::Lab(l) => &self.labs[*l as usize].name,
        };
        let i = self.ctx.syms.iter().position(|s| self.ctx.bytes(s.name) == &n[..]);
        i.map(|i| Sym(i as u32)).ok_or(format!("assembly: {} is not declared in the module", text(n)))
    }

    // ---- expressions ----

    fn expr(&mut self, p: &mut P) -> Res<Ex> {
        self.expr_at(p, 0)
    }
    fn constant(&mut self, p: &mut P) -> Res<i64> {
        self.expr(p)?.constant().ok_or("assembly: constant expected".into())
    }
    fn expr_at(&mut self, p: &mut P, level: u8) -> Res<Ex> {
        let mut a = self.primary(p)?;
        loop {
            let c = p.peek();
            let two = p.s.get(p.i + 1).copied().unwrap_or(0);
            let (prec, len) = match c {
                b'+' | b'-' => (2, 1),
                b'*' | b'/' | b'%' if !(c == b'%' && two.is_ascii_alphabetic()) => (3, 1),
                b'<' | b'>' if two == c => (3, 2),
                b'&' | b'|' | b'^' => (1, 1),
                _ => return Ok(a),
            };
            if prec <= level {
                return Ok(a);
            }
            p.i += len;
            let b = self.expr_at(p, prec)?;
            if matches!(c, b'+' | b'-') {
                let (mut plus, mut minus) = (b.plus, b.minus);
                if c == b'-' {
                    std::mem::swap(&mut plus, &mut minus);
                }
                if a.plus.is_some() && a.plus == minus {
                    (a.plus, minus) = (None, None);
                }
                if a.minus.is_some() && a.minus == plus {
                    (a.minus, plus) = (None, None);
                }
                if a.plus.is_some() && plus.is_some() || a.minus.is_some() && minus.is_some() {
                    return Err("assembly: expression with too many symbols".into());
                }
                a.plus = a.plus.or(plus);
                a.minus = a.minus.or(minus);
                a.at = a.at.or(b.at);
                a.off = if c == b'+' { a.off.wrapping_add(b.off) } else { a.off.wrapping_sub(b.off) };
                continue;
            }
            let (Some(x), Some(y)) = (a.constant(), b.constant()) else { return Err("assembly: arithmetic on symbols".into()) };
            a.off = match c {
                b'*' => x.wrapping_mul(y),
                b'/' | b'%' if y == 0 => return Err("assembly: division by zero".into()),
                b'/' => x.wrapping_div(y),
                b'%' => x.wrapping_rem(y),
                b'<' => x.wrapping_shl(y as u32),
                b'>' => ((x as u64).wrapping_shr(y as u32)) as i64,
                b'&' => x & y,
                b'|' => x | y,
                _ => x ^ y,
            };
        }
    }
    fn primary(&mut self, p: &mut P) -> Res<Ex> {
        let c = p.peek();
        match c {
            b'(' => {
                p.i += 1;
                let e = self.expr(p)?;
                if !p.eat(b')') {
                    return Err("assembly: ')' expected".into());
                }
                return Ok(e);
            }
            b'-' | b'~' | b'+' | b'!' => {
                p.i += 1;
                let e = self.expr_at(p, 4)?;
                if c == b'+' {
                    return Ok(e);
                }
                if c == b'-' && e.minus.is_none() && e.plus.is_some() {
                    return Ok(Ex { plus: None, minus: e.plus, off: -e.off, at: None });
                }
                let v = e.constant().ok_or("assembly: constant expected")?;
                return Ok(Ex::num(match c {
                    b'-' => v.wrapping_neg(),
                    b'~' => !v,
                    _ => (v == 0) as i64,
                }));
            }
            b'\'' => {
                let v = p.s.get(p.i + 1).copied().ok_or("assembly: character expected")?;
                p.i += 2 + (p.s.get(p.i + 2) == Some(&b'\'')) as usize;
                return Ok(Ex::num(v as i64));
            }
            b'0'..=b'9' => {
                // 1b, 1f: numeric labels.
                let from = p.i;
                while p.s.get(p.i).is_some_and(|c| c.is_ascii_digit()) {
                    p.i += 1;
                }
                let next = p.s.get(p.i).copied().unwrap_or(0);
                let after = p.s.get(p.i + 1).copied().unwrap_or(0);
                if matches!(next, b'b' | b'f') && !after.is_ascii_alphanumeric() {
                    let k: u32 = text(&p.s[from..p.i]).parse().map_err(|_| "assembly: bad label")?;
                    let name = p.s[from..p.i].to_vec();
                    p.i += 1;
                    let (last, ahead) = self.nums.get(&k).copied().unwrap_or_default();
                    let l = if next == b'b' {
                        last.ok_or(format!("assembly: no label {k} before"))?
                    } else {
                        let l = ahead.unwrap_or_else(|| self.new_lab(&name));
                        self.nums.insert(k, (last, Some(l)));
                        l
                    };
                    return Ok(Ex { plus: Some(Ref::Lab(l)), ..Ex::default() });
                }
                p.i = from;
                return Ok(Ex::num(p.number()?));
            }
            OPEN => {
                let a = self.args[p.s[p.i + 1] as usize];
                p.i += 4;
                return match a {
                    Arg::Sym(s, off) => Ok(Ex { plus: Some(Ref::Sym(s)), off, at: self.modifier(p), ..Ex::default() }),
                    Arg::Label(l) => {
                        // A label of the function around: known in its encoder only.
                        let k = self.new_lab(b"");
                        self.labs[k as usize].of.push((0, l));
                        self.labs[k as usize].at = Some(0);
                        Ok(Ex { plus: Some(Ref::Lab(k)), ..Ex::default() })
                    }
                    _ => Err("assembly: memory operand in an expression".into()),
                };
            }
            _ => {}
        }
        let n = p.name();
        if n.is_empty() {
            return Err("assembly: expression expected".into());
        }
        if n == b"." {
            let l = self.new_lab(b"");
            self.place(l)?;
            return Ok(Ex { plus: Some(Ref::Lab(l)), ..Ex::default() });
        }
        if let Some(e) = self.syms.get(&n).and_then(|s| s.set.clone())
            && e.constant().is_some()
        {
            return Ok(e);
        }
        let at = self.modifier(p);
        let local = n.starts_with(b".L") || self.syms.get(&n).is_some_and(|s| s.lab.is_some_and(|l| self.labs[l as usize].at == Some(self.cur)) && s.bind.is_none());
        let r = if local { Ref::Lab(self.named_lab(&n)) } else { Ref::Name(n) };
        Ok(Ex { plus: Some(r), at, ..Ex::default() })
    }
    fn modifier(&mut self, p: &mut P) -> Option<String> {
        if p.s.get(p.i) != Some(&b'@') {
            return None;
        }
        p.i += 1;
        Some(text(p.word()).to_ascii_uppercase())
    }

    // ---- data ----

    fn data(&mut self, e: Ex, size: u8) -> Res {
        if let Some(v) = e.constant() {
            self.a().raw(&v.to_le_bytes()[..size as usize]);
            return Ok(());
        }
        let wrong = || Err("assembly: value that no relocation can hold".to_string());
        let kind = |abs: bool| match (size, abs) {
            (1, true) => RelKind::Abs8,
            (2, true) => RelKind::Abs16,
            (4, true) => RelKind::Abs32,
            (_, true) => RelKind::Abs64,
            (1, _) => RelKind::Pc8,
            (2, _) => RelKind::Pc16,
            (4, _) => RelKind::Pc32,
            _ => RelKind::Pc64,
        };
        let Some(plus) = e.plus else { return wrong() };
        let Some(minus) = e.minus else {
            let k = match e.at.as_deref() {
                None => kind(true),
                Some("GOTPCREL") if size == 4 => RelKind::GotPcRel,
                Some("PLT") if size == 4 => RelKind::Plt32,
                Some("TPOFF") => if size == 8 { RelKind::TpOff64 } else { RelKind::TpOff32 },
                Some("DTPOFF") => if size == 8 { RelKind::DtpOff64 } else { RelKind::DtpOff32 },
                Some(m) => return Err(format!("assembly: @{m} in data")),
            };
            let t = self.target(&plus);
            self.a().reloc(k, t, e.off);
            return Ok(());
        };
        // Global labels too: a distance does not depend on who replaces them.
        let as_label = |s: &Self, r: Ref| match &r {
            Ref::Name(n) => s.syms.get(n).and_then(|x| x.lab).filter(|&l| s.labs[l as usize].at.is_some()).map_or(r, Ref::Lab),
            _ => r,
        };
        let (plus, minus) = (as_label(self, plus), as_label(self, minus));
        let Ref::Lab(m) = minus else { return wrong() };
        let cur = self.cur;
        let here = self.labs[m as usize].at == Some(cur);
        let near = here && matches!(plus, Ref::Lab(l) if self.near(l));
        if let (Ref::Lab(l), true) = (&plus, near) {
            let (x, y) = (self.lab_here(*l), self.lab_here(m));
            self.a().difference(x, y, size, e.off);
            return Ok(());
        }
        if self.labs[m as usize].at != Some(cur) {
            // Two places of another section: known when the object is written.
            let n = self.export(m);
            let n = self.a().name(&n);
            let t = self.target(&plus);
            self.a().reloc_minus(n);
            self.a().reloc(kind(true), t, e.off);
            return Ok(());
        }
        // Relative to a label of this section.
        let y = self.lab_here(m);
        let t = self.target(&plus);
        self.a().reloc_from(kind(false), t, e.off, y);
        Ok(())
    }

    fn directive(&mut self, d: &str, p: &mut P) -> Res {
        let size = match d {
            ".byte" => 1,
            ".short" | ".value" | ".2byte" | ".word" | ".hword" => 2,
            ".long" | ".int" | ".4byte" => 4,
            ".quad" | ".8byte" => 8,
            _ => 0,
        };
        if size != 0 {
            while !p.end() {
                let e = self.expr(p)?;
                self.data(e, size)?;
                if !p.eat(b',') {
                    break;
                }
            }
            return self.done(p);
        }
        let global = |s: &mut Self, p: &mut P, f: fn(&mut SymInfo)| {
            loop {
                let n = p.name();
                f(s.sym(&n));
                if !p.eat(b',') {
                    return s.done(p);
                }
            }
        };
        match d {
            ".ascii" | ".asciz" | ".string" => {
                while !p.end() {
                    let s = p.string()?;
                    self.a().raw(&s);
                    if d != ".ascii" {
                        self.a().u8(0);
                    }
                    if !p.eat(b',') {
                        break;
                    }
                }
            }
            ".octa" => {
                let v = self.constant(p)?;
                self.a().raw(&(v as i128).to_le_bytes());
            }
            ".skip" | ".space" | ".zero" | ".fill" => {
                let n = self.constant(p)?;
                let (mut width, mut with) = (1, 0);
                if p.eat(b',') {
                    with = self.constant(p)?;
                    if d == ".fill" {
                        width = with as usize;
                        with = if p.eat(b',') { self.constant(p)? } else { 0 };
                    }
                }
                if !(0..1 << 28).contains(&n) || width > 8 {
                    return Err("assembly: bad size".into());
                }
                for _ in 0..n {
                    self.a().raw(&with.to_le_bytes()[..width]);
                }
            }
            ".align" | ".balign" | ".p2align" => {
                let n = self.constant(p)?;
                let log2 = if d == ".p2align" { n } else if n > 0 && n & (n - 1) == 0 { n.trailing_zeros() as i64 } else { return Err("assembly: bad alignment".into()) };
                let mut max = u64::MAX;
                if p.eat(b',') {
                    if p.peek() != b',' && !p.end() {
                        self.constant(p)?;
                    }
                    if p.eat(b',') {
                        max = self.constant(p)? as u64;
                    }
                }
                if !(0..=12).contains(&log2) {
                    return Err("assembly: bad alignment".into());
                }
                let code = self.secs[self.cur].head.flags & X != 0;
                self.a().align_any(log2 as u8, max.min(u16::MAX as u64) as u16, code);
            }
            ".globl" | ".global" => return global(self, p, |s| s.bind = Some(1)),
            ".weak" => return global(self, p, |s| s.bind = Some(2)),
            ".local" => return global(self, p, |s| s.bind = Some(0)),
            ".internal" => return global(self, p, |s| s.vis = 1),
            ".hidden" => return global(self, p, |s| s.vis = 2),
            ".protected" => return global(self, p, |s| s.vis = 3),
            ".type" => {
                let n = p.name();
                p.eat(b',');
                if !matches!(p.peek(), b'"') {
                    p.i += matches!(p.peek(), b'@' | b'%') as usize;
                }
                let k = p.name();
                self.sym(&n).kind = match &k[..] {
                    b"function" | b"STT_FUNC" => 2,
                    b"object" | b"STT_OBJECT" => 1,
                    b"tls_object" | b"STT_TLS" => 6,
                    b"gnu_indirect_function" => 10,
                    b"notype" | b"STT_NOTYPE" => 0,
                    _ => return Err(format!("assembly: .type {}", text(&k))),
                };
            }
            ".size" => {
                let n = p.name();
                p.eat(b',');
                let e = self.expr(p)?;
                self.sym(&n).size = Some(e);
            }
            ".set" | ".equ" | ".equiv" => {
                let n = p.name();
                p.eat(b',');
                let e = self.expr(p)?;
                self.sym(&n).set = Some(e);
            }
            ".symver" => {
                // A second name for the symbol.
                let n = p.name();
                p.eat(b',');
                p.ws();
                let from = p.i;
                while p.s.get(p.i).is_some_and(|c| !c.is_ascii_whitespace() && *c != b',') {
                    p.i += 1;
                }
                let v = p.s[from..p.i].to_vec();
                p.i = p.s.len();
                let r = if self.syms.get(&n).is_some_and(|s| s.lab.is_some()) { Ref::Lab(self.named_lab(&n)) } else { Ref::Name(n) };
                let s = self.sym(&v);
                s.set = Some(Ex { plus: Some(r), ..Ex::default() });
                s.bind = Some(1);
            }
            ".comm" | ".lcomm" => {
                let n = p.name();
                p.eat(b',');
                let size = self.constant(p)? as u64;
                let align = if p.eat(b',') { self.constant(p)? as u64 } else { 1 };
                let s = self.sym(&n);
                s.common = Some((size, align));
                s.bind = s.bind.or(Some((d == ".comm") as u8));
            }
            ".text" | ".data" | ".bss" => {
                let (kind, flags) = section_kind(d.as_bytes(), if d == ".text" { A | X } else { A | W });
                self.section(AsmSection { name: d.as_bytes().into(), kind, flags, ..Default::default() }, false);
            }
            ".section" | ".pushsection" => {
                let head = self.section_head(p)?;
                self.section(head, d == ".pushsection");
            }
            ".popsection" => (self.cur, self.prev) = self.stack.pop().ok_or("assembly: .popsection without .pushsection")?,
            ".previous" => std::mem::swap(&mut self.cur, &mut self.prev),
            ".intel_syntax" => {
                self.intel = true;
                p.i = p.s.len();
            }
            ".att_syntax" => {
                self.intel = false;
                p.i = p.s.len();
            }
            // Nothing to do, or only for debuggers and unwinders.
            ".file" | ".loc" | ".ident" | ".code64" | ".addrsig" | ".addrsig_sym" | ".arch" | ".cv_loc" | ".end" => p.i = p.s.len(),
            _ if d.starts_with(".cfi_") => return self.cfi(&d[5..], p),
            _ => return Err(format!("assembly: directive {d} is not supported")),
        }
        self.done(p)
    }
    fn done(&mut self, p: &mut P) -> Res {
        if p.end() { Ok(()) } else { Err("assembly: something left at the end".into()) }
    }
    fn section_head(&mut self, p: &mut P) -> Res<AsmSection> {
        let name = if p.peek() == b'"' {
            p.string()?
        } else {
            let from = p.i;
            while p.s.get(p.i).is_some_and(|c| !c.is_ascii_whitespace() && *c != b',') {
                p.i += 1;
            }
            p.s[from..p.i].to_vec()
        };
        let base = match &name[..] {
            n if n.starts_with(b".text") => A | X,
            n if n.starts_with(b".rodata") => A,
            n if n.starts_with(b".data") || n.starts_with(b".bss") => A | W,
            _ => 0,
        };
        let (mut kind, mut flags) = section_kind(&name, base);
        let (mut entsize, mut group) = (0, Vec::new());
        if p.eat(b',') {
            flags = 0;
            let (mut merge, mut grouped) = (false, false);
            for c in p.string()? {
                flags |= match c {
                    b'a' => A,
                    b'w' => W,
                    b'x' => X,
                    b'M' => M,
                    b'S' => S,
                    b'G' => G,
                    b'T' => T,
                    b'R' => 0x20_0000,
                    b'?' => 0,
                    b'e' => 0x8000_0000,
                    _ => return Err(format!("assembly: section flag '{}'", c as char)),
                };
                merge |= c == b'M';
                grouped |= c == b'G';
            }
            if p.eat(b',') {
                if p.peek() == b'"' {
                    p.string()?;
                } else {
                    p.i += matches!(p.peek(), b'@' | b'%') as usize;
                    kind = match p.word() {
                        b"progbits" => PROGBITS,
                        b"nobits" => NOBITS,
                        b"note" => NOTE,
                        b"init_array" => INIT_ARRAY,
                        b"fini_array" => FINI_ARRAY,
                        b"preinit_array" => PREINIT_ARRAY,
                        b"unwind" => 0x7000_0001,
                        w => return Err(format!("assembly: section type {}", text(w))),
                    };
                }
                if merge && p.eat(b',') {
                    entsize = self.constant(p)? as u64;
                }
                if grouped && p.eat(b',') {
                    group = p.name();
                    if p.eat(b',') {
                        p.word();
                    }
                }
            }
        }
        flags &= !G;
        Ok(AsmSection { name: name.into(), kind, flags, entsize, group: group.into(), ..Default::default() })
    }
    fn section(&mut self, head: AsmSection, push: bool) {
        if push {
            self.stack.push((self.cur, self.prev));
        }
        self.prev = self.cur;
        // In a function, `.text` is where the function is.
        let same = |s: &Sect| s.head.name == head.name && s.head.group == head.group;
        self.cur = self.secs.iter().position(same).unwrap_or_else(|| {
            self.secs.push(Sect { head, asm: Asm::new(false) });
            self.secs.len() - 1
        });
    }
    /// Unwind directives of inline assembly describe the function around; those of whole functions written in assembly are not
    /// kept: nothing unwinds through them.
    fn cfi(&mut self, d: &str, p: &mut P) -> Res {
        if !self.func || self.cur != 0 {
            p.i = p.s.len();
            return Ok(());
        }
        let reg = |s: &mut Self, p: &mut P| -> Res<Reg> {
            p.eat(b'%');
            if p.peek().is_ascii_digit() {
                let n = s.constant(p)? as usize;
                let map = [RAX, RDX, RCX, RBX, RSI, RDI, RBP, RSP];
                return Ok(map.get(n).copied().unwrap_or(Reg(n as u8)));
            }
            match register(p.word()) {
                Some(O::R(r, _)) => Ok(r),
                _ => Err("assembly: register expected".into()),
            }
        };
        let c = match d {
            "def_cfa" => {
                let r = reg(self, p)?;
                p.eat(b',');
                Cfi::DefCfa(r, self.constant(p)? as i32)
            }
            "def_cfa_offset" => Cfi::CfaOffset(self.constant(p)? as i32),
            "def_cfa_register" => Cfi::CfaReg(reg(self, p)?),
            "offset" => {
                let r = reg(self, p)?;
                p.eat(b',');
                Cfi::Save(r, self.constant(p)? as i32)
            }
            "restore" => Cfi::Restore(reg(self, p)?),
            "remember_state" => Cfi::Remember,
            "restore_state" => Cfi::Recall,
            _ => return Err(format!("assembly: directive .cfi_{d} is not supported here")),
        };
        self.a().cfi(c);
        self.done(p)
    }

    // ---- operands ----

    /// A memory operand from its parts.
    fn mem(&mut self, e: Ex, base: Reg, index: Reg, scale: u8, rip: bool, seg: Seg) -> Res<Mem> {
        let mut m = Mem::new(base, index, scale, 0).seg(seg);
        m.disp = i32::try_from(e.off).or_else(|_| if e.off as u32 as i64 == e.off { Ok(e.off as i32) } else { Err("assembly: displacement too large") })?;
        let Some(r) = e.plus else {
            if e.minus.is_some() {
                return Err("assembly: address not understood".into());
            }
            if rip {
                m.kind = MemKind::Rip;
            }
            return Ok(m);
        };
        if e.minus.is_some() {
            return Err("assembly: address not understood".into());
        }
        if let Some(at) = e.at.as_deref() {
            m.kind = match at {
                "GOTPCREL" | "GOTPCREL_NORELAX" => {
                    if let Ref::Name(n) = &r {
                        m.sym = self.a().name(n);
                        m.kind = MemKind::NameGot;
                        return Ok(m);
                    }
                    MemKind::Got
                }
                "GOTTPOFF" => MemKind::GotTpOff,
                "TPOFF" => MemKind::TpOff,
                "DTPOFF" => MemKind::DtpOff,
                "TLSGD" => MemKind::TlsGd,
                "TLSLD" => MemKind::TlsLd,
                "PLT" => return Err("assembly: @PLT in an address".into()),
                _ => return Err(format!("assembly: @{at} is not supported")),
            };
            m.sym = self.module_sym(&r)?.0;
            return Ok(m);
        }
        match r {
            Ref::Sym(s) => (m.kind, m.sym) = (if rip { MemKind::Sym } else { MemKind::Abs }, s.0),
            Ref::Lab(l) if rip && self.near(l) => (m.kind, m.sym) = (MemKind::Label, self.lab_here(l).0),
            r => {
                let RelTarget::Name(n) = self.target(&r) else { unreachable!() };
                (m.kind, m.sym) = (if rip { MemKind::Name } else { MemKind::NameAbs }, n);
            }
        }
        Ok(m)
    }
    /// The memory operand of the statement marked here, if there is one.
    fn marked(&mut self, p: &mut P) -> Option<(Mem, Option<Size>, u8)> {
        if p.peek() != OPEN {
            return None;
        }
        match self.args[p.s[p.i + 1] as usize] {
            Arg::Mem(m, s) => {
                let modifier = p.s[p.i + 2];
                p.i += 4;
                Some((if modifier == b'H' { m.offset(8) } else { m }, s, modifier))
            }
            _ => None,
        }
    }
    fn segment(n: u8) -> Res<Seg> {
        match n {
            4 => Ok(Seg::Fs),
            5 => Ok(Seg::Gs),
            // The others have no effect in 64-bit mode.
            _ => Ok(Seg::None),
        }
    }
    fn att_register(&mut self, p: &mut P) -> Res<O> {
        p.i += 1;
        let n = p.word();
        if n == b"st" {
            if p.eat(b'(') {
                let k = self.constant(p)?;
                p.eat(b')');
                return Ok(O::St(k as u8));
            }
            return Ok(O::St(0));
        }
        if n == b"rip" {
            return Ok(O::Imm(Ex { at: Some("rip".into()), ..Ex::default() }));
        }
        register(n).ok_or(format!("assembly: register %{} is not supported", text(n)))
    }
    /// Whether a register of this size can be in an address, which takes note of it.
    fn addresses(&mut self, z: Size) -> bool {
        match z {
            Size::D => self.address[0] = true,
            Size::Q => self.address[1] = true,
            _ => return false,
        }
        true
    }
    fn att_operand(&mut self, p: &mut P, jump: bool) -> Res<O> {
        let star = p.eat(b'*');
        let mut seg = Seg::None;
        let mut size = None;
        match p.peek() {
            b'$' => {
                p.i += 1;
                return Ok(O::Imm(self.expr(p)?));
            }
            b'%' => {
                let r = self.att_register(p)?;
                match r {
                    O::Seg(s) if p.eat(b':') => seg = Self::segment(s)?,
                    r => return Ok(r),
                }
            }
            _ => {}
        }
        let mut e = Ex::default();
        let mut whole: Option<Mem> = None;
        // The mark of an operand may have numbers before (`8+%0`, `8%0`) and after.
        if p.peek() != b'(' || Self::is_expression(p) {
            if let Some((m, s, _)) = self.marked(p) {
                (whole, size) = (Some(m), s);
            } else {
                e = self.expr_before_mark(p)?;
                if let Some((m, s, _)) = self.marked(p) {
                    (whole, size) = (Some(m), s);
                }
            }
        }
        if let Some(m) = whole {
            if matches!(p.peek(), b'+' | b'-') {
                e.off += self.constant(p)?;
            }
            let off = e.constant().ok_or("assembly: symbol added to a memory operand")?;
            let m = m.offset(off as i32);
            return Ok(O::M(if seg == Seg::None { m } else { m.seg(seg) }, size));
        }
        if !p.eat(b'(') {
            if jump && !star {
                return Ok(O::To(e));
            }
            return Ok(O::M(self.mem(e, Reg::NONE, Reg::NONE, 1, false, seg)?, None));
        }
        let (mut base, mut index, mut scale, mut rip) = (Reg::NONE, Reg::NONE, 1, false);
        if p.peek() == b'%' {
            match self.att_register(p)? {
                O::R(r, z) if self.addresses(z) => base = r,
                O::Imm(_) => rip = true,
                _ => return Err("assembly: bad base register".into()),
            }
        }
        if p.eat(b',') {
            if p.peek() == b'%' {
                match self.att_register(p)? {
                    O::R(r, z) if self.addresses(z) => index = r,
                    O::V(r, y) => {
                        index = r;
                        self.wide_index |= y;
                    }
                    _ => return Err("assembly: bad index register".into()),
                }
            }
            if p.eat(b',') {
                scale = self.constant(p)? as u8;
            }
        }
        if !p.eat(b')') || !matches!(scale, 1 | 2 | 4 | 8) {
            return Err("assembly: address not understood".into());
        }
        Ok(O::M(self.mem(e, base, index, scale, rip, seg)?, None))
    }
    /// Does the parenthesis start an expression rather than a base register?
    fn is_expression(p: &mut P) -> bool {
        let mut q = P { s: p.s, i: p.i + 1 };
        !matches!(q.peek(), b'%' | b',')
    }
    /// `8+` or `8` right before the mark of a memory operand, or any expression.
    fn expr_before_mark(&mut self, p: &mut P) -> Res<Ex> {
        let from = p.i;
        let mut q = P { s: p.s, i: p.i };
        let minus = q.eat(b'-');
        if q.peek().is_ascii_digit()
            && let Ok(v) = q.number()
        {
            q.eat(b'+');
            if q.peek() == OPEN && matches!(self.args[q.s[q.i + 1] as usize], Arg::Mem(..)) {
                p.i = q.i;
                return Ok(Ex::num(if minus { -v } else { v }));
            }
        }
        p.i = from;
        self.expr(p)
    }

    fn intel_operand(&mut self, p: &mut P, jump: bool) -> Res<O> {
        let mut size = None;
        let mut sized = false;
        let mut seg = Seg::None;
        let mut offset = false;
        // Size and segment first.
        loop {
            let from = p.i;
            let w = p.word().to_ascii_lowercase();
            let s = match &w[..] {
                b"byte" => Some(Size::B),
                b"word" => Some(Size::W),
                b"dword" => Some(Size::D),
                b"qword" => Some(Size::Q),
                b"xmmword" | b"ymmword" | b"oword" | b"tbyte" | b"xword" | b"mmword" => None,
                b"ptr" if sized => continue,
                b"offset" => {
                    offset = true;
                    continue;
                }
                b"short" if jump => continue,
                _ => {
                    if let Some(O::Seg(s)) = register(&w)
                        && p.eat(b':')
                    {
                        seg = Self::segment(s)?;
                        continue;
                    }
                    p.i = from;
                    break;
                }
            };
            let next = {
                let mut q = P { s: p.s, i: p.i };
                q.word().to_ascii_lowercase()
            };
            if next != b"ptr" {
                p.i = from;
                break;
            }
            self.wide_mem |= w == b"ymmword";
            (size, sized) = (s, true);
        }
        if let Some((m, s, _)) = self.marked(p) {
            let m = if seg == Seg::None { m } else { m.seg(seg) };
            let off = if matches!(p.peek(), b'+' | b'-') { self.constant(p)? } else { 0 };
            return Ok(O::M(m.offset(off as i32), size.or(s)));
        }
        let from = p.i;
        let w = p.word();
        if !w.is_empty() {
            if w.eq_ignore_ascii_case(b"st") {
                if p.eat(b'(') {
                    let k = self.constant(p)?;
                    p.eat(b')');
                    return Ok(O::St(k as u8));
                }
                return Ok(O::St(0));
            }
            if let Some(r) = register(w) {
                return Ok(r);
            }
        }
        p.i = from;
        let mut e = Ex::default();
        let mut address = sized || seg != Seg::None;
        if p.peek() != b'[' {
            e = self.expr(p)?;
        }
        let (mut base, mut index, mut scale, mut rip) = (Reg::NONE, Reg::NONE, 1u8, false);
        while p.eat(b'[') {
            address = true;
            // Terms of a sum: registers, register * scale, numbers, symbols.
            let mut minus = false;
            while !p.eat(b']') {
                if let Some((m, s, _)) = self.marked(p) {
                    if !p.eat(b']') || base.is_some() || e.plus.is_some() {
                        return Err("assembly: address not understood".into());
                    }
                    return Ok(O::M(m.offset(e.off as i32), size.or(s)));
                }
                let from = p.i;
                let reg = match register(p.word()) {
                    Some(O::R(r, z)) if self.addresses(z) => Some(r),
                    Some(O::V(r, y)) => {
                        self.wide_index |= y;
                        Some(r)
                    }
                    _ => {
                        p.i = from;
                        if p.word().eq_ignore_ascii_case(b"rip") {
                            rip = true;
                            if !matches!(p.peek(), b']' | b'+' | b'-') {
                                return Err("assembly: address not understood".into());
                            }
                            minus = p.peek() == b'-';
                            p.i += matches!(p.peek(), b'+' | b'-') as usize;
                            continue;
                        }
                        p.i = from;
                        None
                    }
                };
                if let Some(r) = reg {
                    if p.eat(b'*') {
                        if index.is_some() {
                            return Err("assembly: two index registers".into());
                        }
                        (index, scale) = (r, self.constant_term(p)?);
                    } else if base.is_none() && !r.is_xmm() {
                        base = r;
                    } else if index.is_none() {
                        index = r;
                    } else {
                        return Err("assembly: too many registers in an address".into());
                    }
                } else {
                    // 4*rax
                    let from = p.i;
                    let mut scaled = None;
                    if p.peek().is_ascii_digit()
                        && let Ok(k) = p.number()
                        && p.eat(b'*')
                    {
                        scaled = match register(p.word()) {
                            Some(O::R(r, z)) if self.addresses(z) => Some((r, k)),
                            Some(O::V(r, y)) => {
                                self.wide_index |= y;
                                Some((r, k))
                            }
                            _ => None,
                        };
                    }
                    if let Some((r, k)) = scaled {
                        if index.is_some() {
                            return Err("assembly: two index registers".into());
                        }
                        (index, scale) = (r, k as u8);
                    } else {
                        p.i = from;
                        let t = self.expr_at(p, 2)?;
                        e.off += if minus { -t.off } else { t.off };
                        e.at = e.at.or(t.at);
                        if t.plus.is_some() {
                            if e.plus.is_some() || minus {
                                return Err("assembly: address not understood".into());
                            }
                            e.plus = t.plus;
                        }
                    }
                }
                minus = p.eat(b'-');
                if !minus && !p.eat(b'+') && p.peek() != b']' {
                    return Err("assembly: address not understood".into());
                }
            }
        }
        if !address {
            if jump && !offset {
                return Ok(O::To(e));
            }
            if e.constant().is_none() && !offset {
                return Ok(O::M(self.mem(e, Reg::NONE, Reg::NONE, 1, false, seg)?, None));
            }
            return Ok(O::Imm(e));
        }
        if index == RSP && scale == 1 {
            std::mem::swap(&mut base, &mut index);
        }
        if !matches!(scale, 1 | 2 | 4 | 8) {
            return Err("assembly: bad scale".into());
        }
        Ok(O::M(self.mem(e, base, index, scale, rip, seg)?, size))
    }
    fn constant_term(&mut self, p: &mut P) -> Res<u8> {
        let e = self.primary(p)?;
        e.constant().map(|v| v as u8).ok_or("assembly: bad scale".into())
    }

    // ---- instructions ----

    fn instruction(&mut self, p: &mut P) -> Res {
        loop {
            let name = text(p.word()).to_ascii_lowercase();
            let prefix: &[u8] = match &name[..] {
                "lock" => &[0xf0],
                "rep" | "repe" | "repz" | "xrelease" => &[0xf3],
                "repne" | "repnz" | "bnd" | "xacquire" => &[0xf2],
                "data16" | "data32" => &[0x66],
                "addr32" => &[0x67],
                "notrack" => &[0x3e],
                "rex64" => &[0x48],
                "cs" if p.end() || p.peek().is_ascii_alphabetic() => &[0x2e],
                "ds" if p.end() || p.peek().is_ascii_alphabetic() => &[0x3e],
                "" => return Err("assembly: instruction expected".into()),
                _ => {
                    let jump = name.starts_with('j') || name.starts_with("call") || name.starts_with("loop") || name.starts_with("xbegin");
                    let mut ops = Vec::new();
                    (self.wide_index, self.wide_mem, self.address) = (false, false, [false; 2]);
                    while !p.end() {
                        ops.push(if self.intel { self.intel_operand(p, jump)? } else { self.att_operand(p, jump)? });
                        if !p.eat(b',') {
                            break;
                        }
                    }
                    self.done(p)?;
                    if !self.intel {
                        ops.reverse();
                    }
                    match self.address {
                        [true, true] => return Err("assembly: registers of 32 and 64 bits in one address".into()),
                        // The address is computed on 32 bits.
                        [true, false] => self.a().raw(&[0x67]),
                        _ => {}
                    }
                    return self.encode(&name, &ops);
                }
            };
            self.a().raw(prefix);
            if p.end() {
                return Ok(());
            }
        }
    }
    fn encode(&mut self, name: &str, ops: &[O]) -> Res {
        let vex = self.a().vex;
        let r = self.encode_any(name, ops);
        self.a().vex = vex;
        if r? { Ok(()) } else { Err(format!("assembly: instruction '{name}' is not supported (or not with these operands)")) }
    }
    fn encode_any(&mut self, name: &str, ops: &[O]) -> Res<bool> {
        if ops.iter().any(|o| matches!(o, O::Mm(_))) {
            return self.mmx(name, ops);
        }
        // Vector names win over sized integer ones when a vector register is there.
        let vector = ops.iter().any(|o| matches!(o, O::V(..)));
        // `movd %rax, %xmm0`: the old name of `movq` between register files.
        let name = match name {
            "movd" if vector && ops.iter().any(|o| matches!(o, O::R(_, Size::Q))) => "movq",
            "vmovd" if vector && ops.iter().any(|o| matches!(o, O::R(_, Size::Q))) => "vmovq",
            n => n,
        };
        if vector && self.vector(name, ops, None)? {
            return Ok(true);
        }
        if name == "femms" && ops.is_empty() {
            self.a().raw(&[0x0f, 0x0e]);
            return Ok(true);
        }
        if self.integer(name, ops, None)? || self.x87(name, ops)? {
            return Ok(true);
        }
        // cvttss2si (%rax), %eax
        if !vector && self.vector(name, ops, None)? {
            return Ok(true);
        }
        let Some((short, last)) = name.split_at_checked(name.len() - 1) else { return Ok(false) };
        let size = match last {
            "b" => Size::B,
            "w" => Size::W,
            "l" => Size::D,
            "q" => Size::Q,
            _ => return Ok(false),
        };
        if self.vector(short, ops, Some(size))? {
            return Ok(true);
        }
        self.integer(short, ops, Some(size))
    }

    fn cc(s: &str) -> Option<Cc> {
        Some(match s {
            "o" => Cc::O,
            "no" => Cc::No,
            "b" | "c" | "nae" => Cc::B,
            "ae" | "nb" | "nc" => Cc::Ae,
            "e" | "z" => Cc::E,
            "ne" | "nz" => Cc::Ne,
            "be" | "na" => Cc::Be,
            "a" | "nbe" => Cc::A,
            "s" => Cc::S,
            "ns" => Cc::Ns,
            "p" | "pe" => Cc::P,
            "np" | "po" => Cc::Np,
            "l" | "nge" => Cc::L,
            "ge" | "nl" => Cc::Ge,
            "le" | "ng" => Cc::Le,
            "g" | "nle" => Cc::G,
            _ => return None,
        })
    }

    /// `false`: no such instruction, or not with these operands.
    fn integer(&mut self, name: &str, ops: &[O], suffix: Option<Size>) -> Res<bool> {
        let size = suffix
            .or_else(|| ops.iter().find_map(|o| if let O::R(_, s) = o { Some(*s) } else { None }))
            .or_else(|| ops.iter().find_map(|o| if let O::M(_, s) = o { *s } else { None }));
        let sized = || size.ok_or(format!("assembly: size of '{name}' unknown"));
        let rm = |o: &O| match o {
            O::R(r, _) => Some(Rm::R(*r)),
            O::M(m, _) => Some(Rm::M(*m)),
            _ => None,
        };
        let imm = |o: &O| match o {
            O::Imm(e) => e.constant(),
            _ => None,
        };
        // A number that this size holds, as the encoder wants it.
        let imm32 = |v: i64, s: Size| -> Res<i32> {
            let ok = match s {
                Size::B => (-128..256).contains(&v),
                Size::W => (-32768..65536).contains(&v),
                Size::D => (-(1i64 << 31)..1 << 32).contains(&v),
                Size::Q => v as i32 as i64 == v,
            };
            if ok { Ok(if s == Size::B { v as i8 as i32 } else { v as i32 }) } else { Err(format!("assembly: {v} is too large")) }
        };

        // Without operands.
        if ops.is_empty() || ops.iter().all(|o| matches!(o, O::M(..) | O::R(RAX, _))) {
            let string = |n: &str| -> Option<(u8, Size)> {
                let (b, l) = n.split_at_checked(n.len().checked_sub(1)?)?;
                let op = match b {
                    "movs" => 0xa4,
                    "cmps" => 0xa6,
                    "stos" => 0xaa,
                    "lods" => 0xac,
                    "scas" => 0xae,
                    _ => return None,
                };
                let s = match l {
                    "b" => Size::B,
                    "w" => Size::W,
                    "l" | "d" => Size::D,
                    "q" => Size::Q,
                    _ => return None,
                };
                Some((op, s))
            };
            if suffix.is_none()
                && let Some((op, s)) = string(name)
            {
                self.a().string_op(s, op);
                return Ok(true);
            }
        }
        if ops.is_empty() {
            use Fixed::*;
            let f = match name {
                "ud2" => Ud2,
                "int3" => Int3,
                "ret" | "retn" => Ret,
                "leave" => Leave,
                "cpuid" => Cpuid,
                "rdtsc" => Rdtsc,
                "rdtscp" => Rdtscp,
                "pause" => Pause,
                "mfence" => Mfence,
                "lfence" => Lfence,
                "sfence" => Sfence,
                "syscall" => Syscall,
                "hlt" => Hlt,
                "cld" => Cld,
                "std" => Std,
                "xgetbv" => Xgetbv,
                "emms" => Emms,
                "vzeroupper" => Vzeroupper,
                "vzeroall" => Vzeroall,
                "endbr64" => Endbr64,
                "clc" => Clc,
                "stc" => Stc,
                "cmc" => Cmc,
                "sahf" => Sahf,
                "lahf" => Lahf,
                "pushf" | "pushfq" => Pushf,
                "popf" | "popfq" => Popf,
                "rdpmc" => Rdpmc,
                "xend" => Xend,
                "xtest" => Xtest,
                "cli" => Cli,
                "sti" => Sti,
                "wbinvd" => Wbinvd,
                "invd" => Invd,
                "swapgs" => Swapgs,
                "cbw" | "cbtw" => Cbw,
                "cwde" | "cwtl" => Cwde,
                "cdqe" | "cltq" => Cdqe,
                "cwd" | "cwtd" => Cwd,
                "cdq" | "cltd" => Cdq,
                "cqo" | "cqto" => Cqo,
                "nop" => {
                    self.a().u8(0x90);
                    return Ok(true);
                }
                _ => {
                    let bytes: &[u8] = match name {
                        "rdmsr" => &[0x0f, 0x32],
                        "wrmsr" => &[0x0f, 0x30],
                        "sysretq" | "sysretl" => &[0x48, 0x0f, 0x07],
                        "iretq" => &[0x48, 0xcf],
                        "xsetbv" => &[0x0f, 0x01, 0xd1],
                        "monitor" => &[0x0f, 0x01, 0xc8],
                        "mwait" => &[0x0f, 0x01, 0xc9],
                        "serialize" => &[0x0f, 0x01, 0xe8],
                        "monitorx" => &[0x0f, 0x01, 0xfa],
                        "mwaitx" => &[0x0f, 0x01, 0xfb],
                        "clzero" => &[0x0f, 0x01, 0xfc],
                        "rdpru" => &[0x0f, 0x01, 0xfd],
                        "rdpkru" => &[0x0f, 0x01, 0xee],
                        "wrpkru" => &[0x0f, 0x01, 0xef],
                        "wbnoinvd" => &[0xf3, 0x0f, 0x09],
                        "xsusldtrk" => &[0xf2, 0x0f, 0x01, 0xe8],
                        "xresldtrk" => &[0xf2, 0x0f, 0x01, 0xe9],
                        "vmcall" => &[0x0f, 0x01, 0xc1],
                        "vmmcall" => &[0x0f, 0x01, 0xd9],
                        "xlatb" | "xlat" => &[0xd7],
                        "lretq" => &[0x48, 0xcb],
                        "clts" => &[0x0f, 0x06],
                        _ => return Ok(false),
                    };
                    self.a().raw(bytes);
                    return Ok(true);
                }
            };
            if suffix.is_some() && !matches!(f, Ret | Leave | Pushf | Popf | Syscall) {
                return Ok(false);
            }
            self.a().fixed(f);
            return Ok(true);
        }

        // Two-operand arithmetic.
        let alu = match name {
            "add" => Some(Alu::Add),
            "or" => Some(Alu::Or),
            "adc" => Some(Alu::Adc),
            "sbb" => Some(Alu::Sbb),
            "and" => Some(Alu::And),
            "sub" => Some(Alu::Sub),
            "xor" => Some(Alu::Xor),
            "cmp" => Some(Alu::Cmp),
            _ => None,
        };
        if let Some(op) = alu {
            let [d, s] = ops else { return Ok(false) };
            let sz = sized()?;
            match (d, s) {
                (O::R(d, _), O::R(..) | O::M(..)) => self.a().alu(op, sz, *d, rm(s).unwrap()),
                (O::M(d, _), O::R(s, _)) => self.a().alu_mr(op, sz, *d, *s),
                (_, O::Imm(e)) if rm(d).is_some() => {
                    if let Some(v) = e.constant() {
                        // The encoder may narrow `and`: the same result, but not what was written.
                        let v = imm32(v, sz)?;
                        self.a().alu_exact(op, sz, rm(d).unwrap(), v);
                    } else {
                        let t = self.target(e.plus.as_ref().ok_or("assembly: bad immediate")?);
                        self.a().alu_reloc(op, sz, rm(d).unwrap(), t, e.off);
                    }
                }
                _ => return Ok(false),
            }
            return Ok(true);
        }
        let shift = match name {
            "rol" => Some(Shift::Rol),
            "ror" => Some(Shift::Ror),
            "rcl" => Some(Shift::Rcl),
            "rcr" => Some(Shift::Rcr),
            "shl" | "sal" => Some(Shift::Shl),
            "shr" => Some(Shift::Shr),
            "sar" => Some(Shift::Sar),
            _ => None,
        };
        if let Some(op) = shift {
            let Some(d) = rm(&ops[0]) else { return Ok(false) };
            // The count is cl: its size says nothing.
            let own = match &ops[0] {
                O::R(_, s) => Some(*s),
                O::M(_, s) => *s,
                _ => None,
            };
            let sz = suffix.or(own).ok_or(format!("assembly: size of '{name}' unknown"))?;
            match ops.get(1) {
                None => self.a().shift_i(op, sz, d, 1),
                Some(O::R(RCX, Size::B)) => self.a().shift_cl(op, sz, d),
                Some(o) => {
                    let Some(v) = imm(o) else { return Ok(false) };
                    self.a().shift_i(op, sz, d, v as u8);
                }
            }
            return Ok(true);
        }
        let un = match name {
            "not" => Some(Un::Not),
            "neg" => Some(Un::Neg),
            "mul" => Some(Un::Mul),
            "imul" if ops.len() == 1 => Some(Un::Imul),
            "div" => Some(Un::Div),
            "idiv" => Some(Un::Idiv),
            "inc" => Some(Un::Inc),
            "dec" => Some(Un::Dec),
            _ => None,
        };
        if let Some(op) = un {
            let ([o], Some(d)) = (ops, rm(&ops[0])) else { return Ok(false) };
            _ = o;
            let sz = sized()?;
            self.a().un(op, sz, d);
            return Ok(true);
        }
        for (prefix, len) in [("set", 3), ("cmov", 4), ("j", 1)] {
            let Some(cc) = name.strip_prefix(prefix).and_then(Self::cc) else { continue };
            _ = len;
            match (prefix, ops) {
                ("set", [o]) => {
                    let Some(d) = rm(o) else { return Ok(false) };
                    self.a().setcc(cc, d);
                }
                ("cmov", [O::R(d, _), s]) => {
                    let Some(s) = rm(s) else { return Ok(false) };
                    let sz = sized()?;
                    self.a().cmov(cc, sz, *d, s);
                }
                ("j", [O::To(e)]) => self.jump(Some(cc), e.clone())?,
                _ => return Ok(false),
            }
            return Ok(true);
        }

        // movz and movs with both sizes in the name.
        if let Some(rest) = name.strip_prefix("movz").or(name.strip_prefix("movs")) {
            let signed = name.starts_with("movs");
            let of = |c: u8| match c {
                b'b' => Some(Size::B),
                b'w' => Some(Size::W),
                b'l' => Some(Size::D),
                b'q' => Some(Size::Q),
                _ => None,
            };
            let b = rest.as_bytes();
            let sizes = match (b, ops) {
                (&[f, t], _) if of(f).is_some() && of(t).is_some() && suffix.is_none() => (of(f), of(t)),
                (b"x" | b"xd", [O::R(_, t), O::R(_, f)]) => (Some(*f), Some(*t)),
                (b"x" | b"xd", [O::R(_, t), O::M(_, f)]) => (f.or(if b.len() == 2 { Some(Size::D) } else { None }), Some(*t)),
                (&[f], [O::R(_, t), _]) if suffix.is_none() => (of(f), Some(*t)),
                _ => (None, None),
            };
            if let ((Some(f), Some(t)), [O::R(d, _), s]) = (sizes, ops)
                && let Some(s) = rm(s)
            {
                if signed {
                    if f == Size::D && t != Size::Q {
                        return Ok(false);
                    }
                    self.a().movsx(t, *d, f, s);
                } else {
                    self.a().movzx_to(t, *d, f, s);
                }
                return Ok(true);
            }
        }

        match (name, ops) {
            ("mov" | "movabs", [d, s]) => self.mov(name == "movabs", d, s, size)?,
            ("lea", [O::R(d, s), O::M(m, _)]) => self.a().lea(*s, *d, *m),
            ("test", [d, s]) => {
                let sz = sized()?;
                match (d, s) {
                    (_, O::R(s, _)) if rm(d).is_some() => self.a().test(sz, rm(d).unwrap(), *s),
                    (O::R(d, _), O::M(m, _)) => self.a().test(sz, *m, *d),
                    (_, O::Imm(_)) if rm(d).is_some() => {
                        let Some(v) = imm(s) else { return Ok(false) };
                        let v = imm32(v, sz)?;
                        self.a().test_exact(sz, rm(d).unwrap(), v);
                    }
                    _ => return Ok(false),
                }
            }
            ("imul", [O::R(d, sz), s]) if rm(s).is_some() => self.a().imul(*sz, *d, rm(s).unwrap()),
            ("imul", [O::R(d, sz), i]) if imm(i).is_some() => self.a().imul_i(*sz, *d, *d, imm32(imm(i).unwrap(), *sz)?),
            ("imul", [O::R(d, sz), s, i]) => {
                let (Some(s), Some(v)) = (rm(s), imm(i)) else { return Ok(false) };
                self.a().imul_i(*sz, *d, s, imm32(v, *sz)?);
            }
            ("xchg", [O::R(a, sz), O::R(b, _)]) => {
                // The one-byte form that assemblers pick.
                if *sz != Size::B && (*a == RAX || *b == RAX) && !(*sz == Size::D && a == b) {
                    let r = if *a == RAX { *b } else { *a };
                    let rex = 0x40 | ((*sz == Size::Q) as u8) << 3 | r.0 >> 3;
                    if *sz == Size::W {
                        self.a().u8(0x66);
                    }
                    if rex != 0x40 {
                        self.a().u8(rex);
                    }
                    self.a().u8(0x90 | r.0 & 7);
                } else {
                    let (a, b) = (*a, *b);
                    self.a().xchg(*sz, b, a);
                }
            }
            ("xchg", [O::M(m, _), O::R(r, sz)] | [O::R(r, sz), O::M(m, _)]) => self.a().xchg(*sz, *m, *r),
            ("xadd", [d, O::R(r, sz)]) if rm(d).is_some() => self.a().xadd(*sz, rm(d).unwrap(), *r),
            ("cmpxchg", [d, O::R(r, sz)]) if rm(d).is_some() => self.a().cmpxchg(*sz, rm(d).unwrap(), *r),
            ("cmpxchg8b", [O::M(m, _)]) => self.a().cmpxchg_pair(false, *m),
            ("cmpxchg16b", [O::M(m, _)]) => self.a().cmpxchg_pair(true, *m),
            ("bswap", [O::R(r, sz)]) => self.a().bswap(*sz, *r),
            ("shld" | "shrd", [d, O::R(r, sz), n]) if rm(d).is_some() => {
                let left = name == "shld";
                match n {
                    O::R(RCX, Size::B) => self.a().shift_double(left, *sz, rm(d).unwrap(), *r, None),
                    _ => match imm(n) {
                        Some(v) => self.a().shift_double(left, *sz, rm(d).unwrap(), *r, Some(v as u8)),
                        None => return Ok(false),
                    },
                }
            }
            ("bt" | "bts" | "btr" | "btc", [d, n]) if rm(d).is_some() => {
                let op = match name {
                    "bt" => BitTest::Bt,
                    "bts" => BitTest::Bts,
                    "btr" => BitTest::Btr,
                    _ => BitTest::Btc,
                };
                let sz = sized()?;
                match n {
                    O::R(r, _) => self.a().bt(op, sz, rm(d).unwrap(), *r),
                    _ => match imm(n) {
                        Some(v) => self.a().bt_i(op, sz, rm(d).unwrap(), v as u8),
                        None => return Ok(false),
                    },
                }
            }
            ("bsf" | "bsr" | "tzcnt" | "lzcnt" | "popcnt", [O::R(d, sz), s]) if rm(s).is_some() => {
                let op = match name {
                    "bsf" => BitScan::Bsf,
                    "bsr" => BitScan::Bsr,
                    "tzcnt" => BitScan::Tzcnt,
                    "lzcnt" => BitScan::Lzcnt,
                    _ => BitScan::Popcnt,
                };
                self.a().scan(op, *sz, *d, rm(s).unwrap());
            }
            ("movbe", [O::R(d, sz), O::M(m, _)]) => self.a().movbe_load(*sz, *d, *m),
            ("movbe", [O::M(m, _), O::R(s, sz)]) => self.a().movbe_store(*sz, *m, *s),
            ("crc32", [O::R(d, dz), s]) if rm(s).is_some() => {
                let s_size = suffix.or(match s {
                    O::R(_, z) => Some(*z),
                    O::M(_, z) => *z,
                    _ => None,
                });
                let sz = s_size.ok_or("assembly: size of 'crc32' unknown")?;
                _ = dz;
                self.a().crc32(sz, *d, rm(s).unwrap());
            }
            ("andn" | "pdep" | "pext" | "mulx", [O::R(d, sz), O::R(s1, _), s]) if rm(s).is_some() => {
                let op = match name {
                    "andn" => Bmi::Andn,
                    "pdep" => Bmi::Pdep,
                    "pext" => Bmi::Pext,
                    _ => Bmi::Mulx,
                };
                self.a().bmi(op, *sz, *d, *s1, rm(s).unwrap());
            }
            ("bzhi" | "bextr" | "shlx" | "shrx" | "sarx", [O::R(d, sz), s, O::R(c, _)]) if rm(s).is_some() => {
                let op = match name {
                    "bzhi" => Bmi::Bzhi,
                    "bextr" => Bmi::Bextr,
                    "shlx" => Bmi::Shlx,
                    "shrx" => Bmi::Shrx,
                    _ => Bmi::Sarx,
                };
                self.a().bmi(op, *sz, *d, *c, rm(s).unwrap());
            }
            ("blsr" | "blsmsk" | "blsi" | "adcx" | "adox", [O::R(d, sz), s]) if rm(s).is_some() => {
                let op = match name {
                    "blsr" => Bmi::Blsr,
                    "blsmsk" => Bmi::Blsmsk,
                    "blsi" => Bmi::Blsi,
                    "adcx" => Bmi::Adcx,
                    _ => Bmi::Adox,
                };
                self.a().bmi(op, *sz, *d, RAX, rm(s).unwrap());
            }
            ("rorx", [O::R(d, sz), s, n]) => {
                let (Some(s), Some(n)) = (rm(s), imm(n)) else { return Ok(false) };
                self.a().rorx(*sz, *d, s, n as u8);
            }
            ("push", [O::R(r, _)]) => self.a().push(*r),
            ("pop", [O::R(r, _)]) => self.a().pop(*r),
            ("push", [O::M(m, _)]) => self.a().push_m(*m),
            ("pop", [O::M(m, _)]) => self.a().pop_m(*m),
            ("push", [O::Imm(e)]) => match e.constant() {
                Some(v) => self.a().push_i(imm32(v, Size::Q)?),
                None => {
                    let t = self.target(e.plus.as_ref().ok_or("assembly: bad immediate")?);
                    self.a().u8(0x68);
                    self.a().reloc(RelKind::Abs32S, t, e.off);
                }
            },
            ("jmp", [O::To(e)]) => self.jump(None, e.clone())?,
            ("call", [O::To(e)]) => {
                match e.plus.clone() {
                    Some(Ref::Lab(l)) if e.minus.is_none() => {
                        let t = self.target(&Ref::Lab(l));
                        self.a().u8(0xe8);
                        self.a().reloc(RelKind::Plt32, t, e.off - 4);
                    }
                    Some(r) if e.minus.is_none() => {
                        let t = self.target(&r);
                        self.a().u8(0xe8);
                        self.a().reloc(RelKind::Plt32, t, e.off - 4);
                    }
                    _ => return Err("assembly: call to a number".into()),
                }
            }
            // Where to go if the transaction fails.
            ("xbegin", [O::To(e)]) => {
                let r = e.plus.clone().filter(|_| e.minus.is_none()).ok_or("assembly: xbegin to a number")?;
                let t = self.target(&r);
                self.a().raw(&[0xc7, 0xf8]);
                self.a().reloc(RelKind::Plt32, t, e.off - 4);
            }
            ("jmp", [o]) if rm(o).is_some() => self.a().jmp_rm(rm(o).unwrap()),
            ("call", [o]) if rm(o).is_some() => self.a().call_rm(rm(o).unwrap()),
            ("jrcxz" | "loop" | "loope" | "loopne" | "jecxz", [O::To(e)]) => {
                let Some(Ref::Lab(l)) = e.plus else { return Ok(false) };
                let op: &[u8] = match name {
                    "loopne" => &[0xe0],
                    "loope" => &[0xe1],
                    "loop" => &[0xe2],
                    "jrcxz" => &[0xe3],
                    _ => &[0x67, 0xe3],
                };
                let end = self.new_lab(b"");
                let (x, y) = (self.lab_here(l), self.lab_here(end));
                self.a().raw(op);
                self.a().difference(x, y, 1, e.off);
                self.place(end)?;
            }
            ("ret", [o]) => {
                let Some(v) = imm(o) else { return Ok(false) };
                self.a().ret_i(v as u16);
            }
            ("int", [o]) => {
                let Some(v) = imm(o) else { return Ok(false) };
                if v == 3 {
                    self.a().u8(0xcc);
                } else {
                    self.a().raw(&[0xcd, v as u8]);
                }
            }
            ("nop", [o]) if rm(o).is_some() => {
                let sz = size.unwrap_or(Size::D);
                self.a().wide_n(sz, 1, 0x1f, 0, rm(o).unwrap());
            }
            ("in" | "out", [d, s]) => {
                let (port, reg) = if name == "in" { (s, d) } else { (d, s) };
                let O::R(RAX, sz) = reg else { return Ok(false) };
                let base = if name == "in" { 0xe4 } else { 0xe6 } | (*sz != Size::B) as u8;
                if *sz == Size::W {
                    self.a().u8(0x66);
                }
                match port {
                    O::R(RDX, Size::W) => self.a().u8(base | 8),
                    _ => match imm(port) {
                        Some(v) => self.a().raw(&[base, v as u8]),
                        None => return Ok(false),
                    },
                }
            }
            ("prefetchnta" | "prefetcht0" | "prefetcht1" | "prefetcht2" | "prefetchw" | "prefetchwt1", [O::M(m, _)]) => {
                let k = match name {
                    "prefetchnta" => Prefetch::Nta,
                    "prefetcht0" => Prefetch::T0,
                    "prefetcht1" => Prefetch::T1,
                    "prefetcht2" => Prefetch::T2,
                    "prefetchw" => Prefetch::W,
                    _ => Prefetch::Wt1,
                };
                self.a().prefetch(k, *m);
            }
            ("ldmxcsr" | "stmxcsr" | "vldmxcsr" | "vstmxcsr", [O::M(m, _)]) => {
                self.a().vex = name.starts_with('v');
                self.a().mxcsr(name.ends_with("ldmxcsr"), *m);
            }
            ("rdrand" | "rdseed", [O::R(r, sz)]) => self.a().wide_n(*sz, 1, 0xc7, if name == "rdrand" { 6 } else { 7 }, Rm::R(*r)),
            ("rdfsbase" | "rdgsbase" | "wrfsbase" | "wrgsbase", [O::R(r, sz)]) => {
                let n = match name {
                    "rdfsbase" => 0,
                    "rdgsbase" => 1,
                    "wrfsbase" => 2,
                    _ => 3,
                };
                self.a().enc(opc(0xf3, 1, 0xae), *sz == Size::Q, false, n, Rm::R(*r), 0);
            }
            // Waiting for a write: an address, or how deep to sleep.
            ("umonitor", [O::R(r, Size::Q)]) => self.a().enc(opc(0xf3, 1, 0xae), false, false, 6, Rm::R(*r), 0),
            ("umwait", [O::R(r, Size::D)]) => self.a().enc(opc(0xf2, 1, 0xae), false, false, 6, Rm::R(*r), 0),
            ("tpause", [O::R(r, Size::D)]) => self.a().enc(opc(0x66, 1, 0xae), false, false, 6, Rm::R(*r), 0),
            ("ptwrite", [O::R(r, sz)]) => self.a().enc(opc(0xf3, 1, 0xae), *sz == Size::Q, false, 4, Rm::R(*r), 0),
            ("movdiri", [O::M(m, _), O::R(r, sz)]) => self.a().enc(opc(0, 2, 0xf9), *sz == Size::Q, false, r.0, Rm::M(*m), 0),
            ("movdir64b", [O::R(r, Size::Q), O::M(m, _)]) => self.a().enc(opc(0x66, 2, 0xf8), false, false, r.0, Rm::M(*m), 0),
            ("rdpid", [O::R(r, _)]) => self.a().enc(opc(0xf3, 1, 0xc7), false, false, 7, Rm::R(*r), 0),
            ("mov_cr", _) => return Ok(false),
            (_, [O::M(m, _)]) => {
                // Memory only: (prefix, opcode after 0f, extension, 64-bit).
                let (pp, op, n, w) = match name {
                    "clflush" => (0, 0xae, 7, false),
                    "clflushopt" => (0x66, 0xae, 7, false),
                    "clwb" => (0x66, 0xae, 6, false),
                    "cldemote" => (0, 0x1c, 0, false),
                    "fxsave" => (0, 0xae, 0, false),
                    "fxsave64" | "fxsaveq" => (0, 0xae, 0, true),
                    "fxrstor" => (0, 0xae, 1, false),
                    "fxrstor64" | "fxrstorq" => (0, 0xae, 1, true),
                    "xsave" => (0, 0xae, 4, false),
                    "xsave64" => (0, 0xae, 4, true),
                    "xrstor" => (0, 0xae, 5, false),
                    "xrstor64" => (0, 0xae, 5, true),
                    "xsaveopt" => (0, 0xae, 6, false),
                    "xsaveopt64" => (0, 0xae, 6, true),
                    "xsavec" => (0, 0xc7, 4, false),
                    "xsavec64" => (0, 0xc7, 4, true),
                    "sgdt" => (0, 0x01, 0, false),
                    "sidt" => (0, 0x01, 1, false),
                    "lgdt" => (0, 0x01, 2, false),
                    "lidt" => (0, 0x01, 3, false),
                    "invlpg" => (0, 0x01, 7, false),
                    _ => return Ok(false),
                };
                self.a().enc(opc(pp, 1, op), w, false, n, Rm::M(*m), 0);
            }
            _ => return Ok(false),
        }
        Ok(true)
    }
    fn jump(&mut self, cc: Option<Cc>, e: Ex) -> Res {
        match e.plus {
            Some(Ref::Lab(l)) if e.minus.is_none() && e.off == 0 && self.near(l) => {
                let l = self.lab_here(l);
                match cc {
                    Some(cc) => self.a().jcc(cc, l),
                    None => self.a().jmp(l),
                }
            }
            Some(r) if e.minus.is_none() => {
                let t = self.target(&r);
                match cc {
                    Some(cc) => self.a().raw(&[0x0f, 0x80 | cc as u8]),
                    None => self.a().u8(0xe9),
                }
                self.a().reloc(RelKind::Plt32, t, e.off - 4);
            }
            _ => return Err("assembly: jump to a number".into()),
        }
        Ok(())
    }
    fn mov(&mut self, abs: bool, d: &O, s: &O, size: Option<Size>) -> Res {
        let wrong = || Err("assembly: operands of 'mov'".to_string());
        let sz = || size.ok_or("assembly: size of 'mov' unknown");
        match (d, s) {
            (O::R(d, z), O::R(s, _)) => self.a().mov_part(*z, *d, *s),
            (O::R(d, z), O::M(m, _)) => self.a().load(*z, *d, *m),
            (O::M(m, _), O::R(s, z)) => self.a().store(*z, *m, *s),
            (O::R(d, z), O::Imm(e)) => {
                let (d, z) = (*d, *z);
                let rex = |w: bool| 0x40 | (w as u8) << 3 | (d.0 & 15) >> 3;
                let wide = abs || z == Size::Q && e.constant().is_some_and(|v| v as i32 as i64 != v);
                let bare = z == Size::B && (4..8).contains(&d.0);
                if z == Size::Q && !wide {
                    self.a().raw(&[rex(true), 0xc7, 0xc0 | d.0 & 7]);
                } else {
                    if z == Size::W {
                        self.a().u8(0x66);
                    }
                    if rex(z == Size::Q) != 0x40 || bare {
                        self.a().u8(rex(z == Size::Q));
                    }
                    self.a().u8(if z == Size::B { 0xb0 } else { 0xb8 } | d.0 & 7);
                }
                match e.constant() {
                    Some(v) => {
                        let n = if wide { 8 } else { z.bytes().min(4) as usize };
                        self.a().raw(&v.to_le_bytes()[..n]);
                    }
                    None => {
                        let t = self.target(e.plus.as_ref().ok_or("assembly: bad immediate")?);
                        let k = match (wide, z) {
                            (true, _) => RelKind::Abs64,
                            (_, Size::Q) => RelKind::Abs32S,
                            (_, Size::D) => RelKind::Abs32,
                            _ => return wrong(),
                        };
                        self.a().reloc(k, t, e.off);
                    }
                }
            }
            (O::M(m, _), O::Imm(e)) => {
                let sz = sz()?;
                match e.constant() {
                    Some(v) => self.a().store_i(sz, *m, v as i32),
                    None => {
                        let t = self.target(e.plus.as_ref().ok_or("assembly: bad immediate")?);
                        self.a().store_reloc(sz, *m, t, e.off);
                    }
                }
            }
            (O::R(d, z), O::Seg(s)) => self.a().wide_n(if *z == Size::Q { Size::D } else { *z }, 0, 0x8c, *s, Rm::R(*d)),
            (O::M(m, _), O::Seg(s)) => self.a().wide_n(Size::D, 0, 0x8c, *s, Rm::M(*m)),
            (O::Seg(d), O::R(s, _)) => self.a().wide_n(Size::D, 0, 0x8e, *d, Rm::R(*s)),
            (O::Seg(d), O::M(m, _)) => self.a().wide_n(Size::D, 0, 0x8e, *d, Rm::M(*m)),
            (O::R(d, _), O::Cr(c, n)) => self.a().enc(opc(0, 1, if *c { 0x20 } else { 0x21 }), false, false, *n, Rm::R(*d), 0),
            (O::Cr(c, n), O::R(s, _)) => self.a().enc(opc(0, 1, if *c { 0x22 } else { 0x23 }), false, false, *n, Rm::R(*s), 0),
            _ => return wrong(),
        }
        Ok(())
    }

    fn x87(&mut self, name: &str, ops: &[O]) -> Res<bool> {
        if !name.starts_with('f') && name != "wait" {
            return Ok(false);
        }
        let intel = self.intel;
        // The forms that first wait for pending exceptions.
        let (name, wait) = match name {
            "fstcw" => ("fnstcw", true),
            "fstsw" => ("fnstsw", true),
            "fstenv" => ("fnstenv", true),
            "fsave" => ("fnsave", true),
            "fucompi" => ("fucomip", false),
            "fcompi" => ("fcomip", false),
            "finit" => ("fninit", true),
            "fclex" => ("fnclex", true),
            "fwait" | "wait" => {
                self.a().u8(0x9b);
                return Ok(true);
            }
            n => (n, false),
        };
        if wait {
            self.a().u8(0x9b);
        }
        let named = |row: (&str, &str, u8, u8)| if intel { row.1 == name } else { row.0 == name };
        match ops {
            [] | [O::R(RAX, Size::W)] => {
                if let Some(&op) = X87z::ALL.iter().find(|x| named(x.row())) {
                    self.a().x87_z(op);
                    return Ok(true);
                }
                // `fxch`, `faddp`... : st(1).
                let Some(&op) = X87::ALL.iter().find(|x| named(x.row()) && (x.row().2 == 0xde || matches!(x, X87::Fxch | X87::Fucom | X87::Fucomp | X87::Fcom | X87::Fcomp))) else {
                    return Ok(false);
                };
                self.a().x87(op, 1);
                return Ok(true);
            }
            [O::M(m, sz)] => {
                let bits = sz.map(|s| s.bytes() * 8);
                // In Intel syntax the size tells which one; without a size it is 80 bits, or there is only one.
                let all: Vec<X87m> = X87m::ALL.iter().copied().filter(|x| named(x.row()) || !intel && x.row().1 == name && x.row().0.len() == name.len() + 1 && x.row().0.ends_with('s')).collect();
                let pick = if all.len() == 1 || !intel {
                    all.first().copied()
                } else {
                    all.into_iter().find(|x| {
                        let n = format!("{x:?}");
                        bits.map_or(n.ends_with("80"), |b| n.ends_with(&b.to_string()))
                    })
                };
                let Some(op) = pick else { return Ok(false) };
                self.a().x87_m(op, *m);
                return Ok(true);
            }
            [O::St(i)] => {
                let Some(&op) = X87::ALL.iter().find(|x| named(x.row())) else { return Ok(false) };
                self.a().x87(op, *i);
                return Ok(true);
            }
            [O::St(d), O::St(s)] => {
                let to_i = |x: &X87| matches!(x.row().2, 0xdc | 0xde);
                let found = X87::ALL.iter().find(|x| named(x.row()) && to_i(x) == (*d != 0 || name.ends_with('p') && x.row().2 == 0xde));
                let Some(&op) = found else { return Ok(false) };
                self.a().x87(op, if to_i(&op) { *d } else { *s });
                return Ok(true);
            }
            _ => {}
        }
        Ok(false)
    }

    /// Instructions of the MMX registers: those of SSE2 without their 0x66 prefix, on half the bytes. Only older hand-written code has some.
    fn mmx(&mut self, name: &str, ops: &[O]) -> Res<bool> {
        // (name, opcode after 0f): register, register or memory.
        const PLAIN: &[(&str, u8)] = &[
            ("punpcklbw", 0x60), ("punpcklwd", 0x61), ("punpckldq", 0x62), ("packsswb", 0x63), ("pcmpgtb", 0x64), ("pcmpgtw", 0x65),
            ("pcmpgtd", 0x66), ("packuswb", 0x67), ("punpckhbw", 0x68), ("punpckhwd", 0x69), ("punpckhdq", 0x6a), ("packssdw", 0x6b),
            ("movq", 0x6f), ("pcmpeqb", 0x74), ("pcmpeqw", 0x75), ("pcmpeqd", 0x76), ("psrlw", 0xd1), ("psrld", 0xd2), ("psrlq", 0xd3),
            ("paddq", 0xd4), ("pmullw", 0xd5), ("psubusb", 0xd8), ("psubusw", 0xd9), ("pminub", 0xda), ("pand", 0xdb), ("paddusb", 0xdc),
            ("paddusw", 0xdd), ("pmaxub", 0xde), ("pandn", 0xdf), ("pavgb", 0xe0), ("psraw", 0xe1), ("psrad", 0xe2), ("pavgw", 0xe3),
            ("pmulhuw", 0xe4), ("pmulhw", 0xe5), ("psubsb", 0xe8), ("psubsw", 0xe9), ("pminsw", 0xea), ("por", 0xeb), ("paddsb", 0xec),
            ("paddsw", 0xed), ("pmaxsw", 0xee), ("pxor", 0xef), ("psllw", 0xf1), ("pslld", 0xf2), ("psllq", 0xf3), ("pmuludq", 0xf4),
            ("pmaddwd", 0xf5), ("psadbw", 0xf6), ("psubb", 0xf8), ("psubw", 0xf9), ("psubd", 0xfa), ("psubq", 0xfb), ("paddb", 0xfc),
            ("paddw", 0xfd), ("paddd", 0xfe),
        ];
        // The same after 0f 38.
        const SSSE3: &[(&str, u8)] = &[
            ("pshufb", 0x00), ("phaddw", 0x01), ("phaddd", 0x02), ("phaddsw", 0x03), ("pmaddubsw", 0x04), ("phsubw", 0x05), ("phsubd", 0x06),
            ("phsubsw", 0x07), ("psignb", 0x08), ("psignw", 0x09), ("psignd", 0x0a), ("pmulhrsw", 0x0b), ("pabsb", 0x1c), ("pabsw", 0x1d),
            ("pabsd", 0x1e),
        ];
        // 3DNow!: 0f 0f, and the operation in the last byte.
        const NOW: &[(&str, u8)] = &[
            ("pi2fw", 0x0c), ("pi2fd", 0x0d), ("pf2iw", 0x1c), ("pf2id", 0x1d), ("pfnacc", 0x8a), ("pfpnacc", 0x8e), ("pfcmpge", 0x90),
            ("pfmin", 0x94), ("pfrcp", 0x96), ("pfrsqrt", 0x97), ("pfsub", 0x9a), ("pfadd", 0x9e), ("pfcmpgt", 0xa0), ("pfmax", 0xa4),
            ("pfrcpit1", 0xa6), ("pfrsqit1", 0xa7), ("pfsubr", 0xaa), ("pfacc", 0xae), ("pfcmpeq", 0xb0), ("pfmul", 0xb4), ("pfrcpit2", 0xb6),
            ("pmulhrw", 0xb7), ("pswapd", 0xbb), ("pavgusb", 0xbf),
        ];
        let find = |t: &[(&str, u8)]| t.iter().find(|x| x.0 == name).map(|x| x.1);
        let rm = |o: &O| match o {
            O::Mm(k) => Some(Rm::R(Reg(*k))),
            O::M(m, _) => Some(Rm::M(*m)),
            _ => None,
        };
        let byte = |o: &O| if let O::Imm(e) = o { e.constant().map(|v| v as u8) } else { None };
        // (opcode, 64 bits, register field, the other operand, last byte)
        let (o, w, reg, rm, tail) = match (name, ops) {
            // Between register files. The assembler also takes `movd` for 64 bits.
            ("movd" | "movq", [O::Mm(d), O::R(s, z)]) => (opc(0, 1, 0x6e), *z == Size::Q, *d, Rm::R(*s), None),
            ("movd" | "movq", [O::R(d, z), O::Mm(s)]) => (opc(0, 1, 0x7e), *z == Size::Q, *s, Rm::R(*d), None),
            ("movd", [O::Mm(d), O::M(m, _)]) => (opc(0, 1, 0x6e), false, *d, Rm::M(*m), None),
            ("movd", [O::M(m, _), O::Mm(s)]) => (opc(0, 1, 0x7e), false, *s, Rm::M(*m), None),
            ("movq", [O::M(m, _), O::Mm(s)]) => (opc(0, 1, 0x7f), false, *s, Rm::M(*m), None),
            ("movntq", [O::M(m, _), O::Mm(s)]) => (opc(0, 1, 0xe7), false, *s, Rm::M(*m), None),
            ("movq2dq", [O::V(d, _), O::Mm(s)]) => (opc(0xf3, 1, 0xd6), false, d.0, Rm::R(Reg(*s)), None),
            ("movdq2q", [O::Mm(d), O::V(s, _)]) => (opc(0xf2, 1, 0xd6), false, *d, Rm::R(*s), None),
            ("cvtpi2ps" | "cvtpi2pd", [O::V(d, _), O::Mm(s)]) => (opc(if name.ends_with('d') { 0x66 } else { 0 }, 1, 0x2a), false, d.0, Rm::R(Reg(*s)), None),
            ("cvtps2pi" | "cvttps2pi" | "cvtpd2pi" | "cvttpd2pi", [O::Mm(d), s]) => {
                let s = match s {
                    O::V(r, _) => Rm::R(*r),
                    O::M(m, _) => Rm::M(*m),
                    _ => return Ok(false),
                };
                let op = if name.starts_with("cvtt") { 0x2c } else { 0x2d };
                (opc(if name.contains("pd") { 0x66 } else { 0 }, 1, op), false, *d, s, None)
            }
            ("pmovmskb", [O::R(d, _), O::Mm(s)]) => (opc(0, 1, 0xd7), false, d.0, Rm::R(Reg(*s)), None),
            ("maskmovq", [O::Mm(d), O::Mm(s)]) => (opc(0, 1, 0xf7), false, *d, Rm::R(Reg(*s)), None),
            ("pinsrw", [O::Mm(d), s, i]) => {
                let s = match s {
                    O::R(r, _) => Rm::R(*r),
                    O::M(m, _) => Rm::M(*m),
                    _ => return Ok(false),
                };
                (opc(0, 1, 0xc4), false, *d, s, byte(i))
            }
            ("pextrw", [O::R(d, _), O::Mm(s), i]) => (opc(0, 1, 0xc5), false, d.0, Rm::R(Reg(*s)), byte(i)),
            ("pshufw" | "palignr", [O::Mm(d), s, i]) => {
                let Some(s) = rm(s) else { return Ok(false) };
                (if name == "pshufw" { opc(0, 1, 0x70) } else { opc(0, 3, 0x0f) }, false, *d, s, byte(i))
            }
            // Shifts by a number.
            (_, [O::Mm(d), O::Imm(_)]) => {
                let (op, n) = match name {
                    "psrlw" => (0x71, 2),
                    "psraw" => (0x71, 4),
                    "psllw" => (0x71, 6),
                    "psrld" => (0x72, 2),
                    "psrad" => (0x72, 4),
                    "pslld" => (0x72, 6),
                    "psrlq" => (0x73, 2),
                    "psllq" => (0x73, 6),
                    _ => return Ok(false),
                };
                (opc(0, 1, op), false, n, Rm::R(Reg(*d)), byte(&ops[1]))
            }
            (_, [O::Mm(d), s]) => {
                let (o, last) = match (find(PLAIN), find(SSSE3), find(NOW)) {
                    (Some(op), ..) => (opc(0, 1, op), None),
                    (_, Some(op), _) => (opc(0, 2, op), None),
                    (.., Some(op)) => (opc(0, 1, 0x0f), Some(op)),
                    _ => return Ok(false),
                };
                let Some(s) = rm(s) else { return Ok(false) };
                (o, false, *d, s, last)
            }
            _ => return Ok(false),
        };
        // A number was wanted, and is not one.
        if tail.is_none() && ops.iter().any(|o| matches!(o, O::Imm(_))) {
            return Err("assembly: constant expected".into());
        }
        self.a().enc(o, w, false, reg, rm, tail.is_some() as u8);
        if let Some(b) = tail {
            self.a().u8(b);
        }
        Ok(true)
    }

    /// Vector instructions, from the table: the row whose operands fit.
    fn vector(&mut self, name: &str, ops: &[O], suffix: Option<Size>) -> Res<bool> {
        static ROWS: OnceLock<Map<&'static str, Vec<V>>> = OnceLock::new();
        let rows = ROWS.get_or_init(|| {
            let mut m: Map<&'static str, Vec<V>> = Map::default();
            for &v in V::ALL {
                m.entry(v.row().name).or_default().push(v);
            }
            m
        });
        // The one instruction whose AVX form has a bit (W) that the other has not.
        if let ("vgf2p8affineqb" | "vgf2p8affineinvqb", [O::V(d, y), O::V(a, _), b, O::Imm(e)]) = (name, ops) {
            let b = match b {
                O::V(r, _) => Rm::R(*r),
                O::M(m, _) => Rm::M(*m),
                _ => return Ok(false),
            };
            let k = e.constant().ok_or("assembly: constant expected")?;
            let op = if name == "vgf2p8affineqb" { 0xce } else { 0xcf };
            self.a().enc_vex(opc(0x66, 3, op), true, *y, d.0, a.0, b, 1);
            self.a().u8(k as u8);
            return Ok(true);
        }
        let mut name = name;
        // cmpltps and the like: the predicate is in the name.
        const PREDS: [&str; 8] = ["eq", "lt", "le", "unord", "neq", "nlt", "nle", "ord"];
        let mut pred = None;
        let owned;
        let (head, body) = if let Some(b) = name.strip_prefix("vcmp") { ("vcmp", b) } else { ("cmp", name.strip_prefix("cmp").unwrap_or("")) };
        if body.len() > 2 {
            let (p, t) = body.split_at(body.len() - 2);
            if let (Some(k), "ps" | "pd" | "ss" | "sd") = (PREDS.iter().position(|x| *x == p), t) {
                pred = Some(O::Imm(Ex::num(k as i64)));
                owned = format!("{head}{t}");
                name = &owned;
            }
        }
        let mut ops = ops.to_vec();
        ops.extend(pred);
        // `vcvtpd2psx` and `...y`: the size of the memory operand.
        let mut long;
        let mut try_names = vec![name];
        if name.ends_with(['x', 'y']) {
            try_names.push(&name[..name.len() - 1]);
        }
        for n in try_names {
            long = n.len() < name.len() && name.ends_with('y') || self.wide_mem;
            let (vex, list) = match rows.get(n) {
                Some(l) => (n.starts_with('v'), l),
                None => match n.strip_prefix('v').and_then(|n| rows.get(n)) {
                    Some(l) => (true, l),
                    None => continue,
                },
            };
            for &v in list {
                if self.vector_row(v, vex, &ops, suffix, long)? {
                    return Ok(true);
                }
            }
        }
        Ok(false)
    }
    fn vector_row(&mut self, v: V, vex: bool, ops: &[O], suffix: Option<Size>, long: bool) -> Res<bool> {
        let row = v.row();
        let f = row.flags;
        if f.has(VFl::N) && !vex || f.has(VFl::L) && vex {
            return Ok(false);
        }
        let y = long || ops.iter().any(|o| matches!(o, O::V(_, true)));
        let mut ops = ops.to_vec();
        // Implicit xmm0.
        if (f.has(VFl::B) && !vex || v == V::Sha256rnds2) && ops.len() == 3 && matches!(ops[2], O::V(XMM0, _)) {
            ops.pop();
        }
        let imm = if f.has(VFl::I) {
            match ops.pop() {
                Some(O::Imm(e)) => match e.constant() {
                    Some(k) => k as u8,
                    None => return Err("assembly: constant expected".into()),
                },
                _ => return Ok(false),
            }
        } else {
            0
        };
        let wide = f.has(VFl::W1);
        let gpr = |s: Size| if wide { s == Size::Q } else { s != Size::Q || !f.any(VFl::GM) && !matches!(row.map, 1 if row.pp != 0x66) };
        let any_gpr = matches!(v, V::Pmovmskb | V::Movmskps | V::Movmskpd | V::Pextrw2 | V::Pextrw | V::Pextrb | V::Extractps | V::Pinsrb | V::Pinsrw);
        // The operand that can be in memory.
        let as_rm = |o: &O| -> Option<Rm> {
            match o {
                O::M(_, _) if f.has(VFl::RO) => None,
                O::M(m, s) => {
                    // The two widths of cvtsi2sd: by suffix or size.
                    if f.has(VFl::GM) && row.name.starts_with("cvtsi2") && (suffix.or(*s) == Some(Size::Q)) != wide {
                        return None;
                    }
                    Some(Rm::M(*m))
                }
                O::V(r, _) if !f.has(VFl::GM) && !f.has(VFl::MO) => Some(Rm::R(*r)),
                O::R(r, s) if f.has(VFl::GM) && (any_gpr || gpr(*s)) => Some(Rm::R(*r)),
                _ => None,
            }
        };
        let as_reg = |o: &O| match o {
            O::V(r, _) if !f.has(VFl::GR) => Some(*r),
            O::R(r, s) if f.has(VFl::GR) && (any_gpr || (*s == Size::Q) == wide) => Some(*r),
            _ => None,
        };
        let vreg = |o: &O| if let O::V(r, _) = o { Some(*r) } else { None };
        self.a().vex = vex;
        if f.has(VFl::SH) {
            return Ok(match &ops[..] {
                [O::V(d, _), O::V(s, _)] if vex => {
                    self.a().v_shift_i(v, y, *d, *s, imm);
                    true
                }
                [O::V(d, _)] if !vex => {
                    self.a().v_shift_i(v, y, *d, *d, imm);
                    true
                }
                _ => false,
            });
        }
        if f.has(VFl::GA) {
            let [O::V(d, _), O::M(m, _), O::V(k, _)] = &ops[..] else { return Ok(false) };
            let y = y || self.wide_index;
            self.a().v_gather(v, y, *d, *m, *k);
            return Ok(true);
        }
        if f.has(VFl::B) {
            return Ok(match &ops[..] {
                [O::V(d, _), O::V(s, _), rm, O::V(k, _)] if vex => match as_rm(rm) {
                    Some(rm) => {
                        self.a().v_blend(v, y, *d, *s, rm, *k);
                        true
                    }
                    None => false,
                },
                [O::V(d, _), rm] if !vex => match as_rm(rm) {
                    Some(rm) => {
                        self.a().v_blend(v, y, *d, *d, rm, XMM0);
                        true
                    }
                    None => false,
                },
                _ => false,
            });
        }
        match &ops[..] {
            [O::M(m, _), O::V(k, _), O::V(s, _)] if f.has(VFl::MM) => {
                self.a().v_mask_store(v, y, *m, *k, *s);
                Ok(true)
            }
            [d, s] => {
                // Stores: to memory, or to an integer register.
                let store = row.store.1 != 0 && !f.has(VFl::MM) && vreg(s).is_some();
                let to_rm = match d {
                    O::M(m, _) => Some(Rm::M(*m)),
                    O::R(r, z) if f.has(VFl::GM) && (any_gpr || gpr(*z)) => Some(Rm::R(*r)),
                    O::V(r, _) if f.has(VFl::ST) && f.has(VFl::HS) => Some(Rm::R(*r)),
                    _ => None,
                };
                // For pextrw to a register, the short form.
                if v == V::Pextrw && matches!(d, O::R(..)) {
                    return Ok(false);
                }
                if let (true, Some(d)) = (store, to_rm) {
                    let s = vreg(s).unwrap();
                    if f.has(VFl::I) { self.a().v_store_i(v, y, d, s, imm) } else { self.a().v_store(v, y, d, s) }
                    return Ok(true);
                }
                if f.has(VFl::ST) {
                    return Ok(false);
                }
                let (Some(d), Some(s)) = (as_reg(d), as_rm(s)) else { return Ok(false) };
                if f.has(VFl::I) { self.a().v2i(v, y, d, s, imm) } else { self.a().v2(v, y, d, s) }
                Ok(true)
            }
            [d, s1, s] if vex && !f.has(VFl::ST) => {
                let (Some(d), Some(s1), Some(s)) = (as_reg(d), vreg(s1), as_rm(s)) else { return Ok(false) };
                if f.has(VFl::I) { self.a().vi(v, y, d, s1, s, imm) } else { self.a().v(v, y, d, s1, s) }
                Ok(true)
            }
            _ => Ok(false),
        }
    }

    // ---- the end ----

    /// Labels are all placed, in the section of those that jump there.
    fn check_labels(&self) -> Res {
        for l in &self.labs {
            let name = || text(if l.name.is_empty() { b"." } else { &l.name });
            match l.at {
                None if !l.of.is_empty() || l.export.is_some() => return Err(format!("assembly: label {} is not defined", name())),
                Some(s) if l.of.iter().any(|x| x.0 != s) => return Err(format!("assembly: label {} is in another section", name())),
                _ => {}
            }
        }
        Ok(())
    }
    /// Gives their names to the labels that need one outside of the encoder.
    fn name_labels(&mut self) {
        for i in 0..self.order.len() {
            let n = self.order[i].clone();
            let s = &self.syms[&n];
            if let Some(l) = s.lab
                && self.labs[l as usize].at.is_some()
                && !(n.starts_with(b".L") && s.bind.is_none())
            {
                self.export(l);
            }
        }
        for l in &self.labs {
            if let (Some(n), Some(at)) = (&l.export, l.at) {
                let x = l.of.iter().find(|x| x.0 == at).unwrap().1;
                let a = &mut self.secs[at].asm;
                let k = a.name(n);
                a.export_name(k, x);
            }
        }
    }
    /// What each symbol is, but for the place of labels: those found in `at`.
    fn symbols(&mut self, unit: &mut AsmUnit, at: &Map<Vec<u8>, (u32, u32)>) -> Res {
        let index = |unit: &mut AsmUnit, n: &[u8]| -> u32 {
            match unit.names.iter().position(|x| **x == *n) {
                Some(i) => i as u32,
                None => {
                    unit.names.push(n.into());
                    unit.symbols.push(AsmSymbol { place: AsmPlace::Undefined, bind: 0, vis: 0, kind: 0, size: 0 });
                    unit.names.len() as u32 - 1
                }
            }
        };
        let mut sorted: Vec<_> = at.iter().collect();
        sorted.sort();
        for (n, &(sec, off)) in sorted {
            let i = index(unit, n);
            unit.symbols[i as usize].place = AsmPlace::At(sec, off as u64);
        }
        for n in std::mem::take(&mut self.order) {
            let s = &self.syms[&n];
            let offset = |r: &Option<Ref>| match r {
                Some(Ref::Lab(l)) => self.labs[*l as usize].export.as_ref().and_then(|n| at.get(n)).map(|x| x.1 as i64),
                Some(Ref::Name(n)) => at.get(n).map(|x| x.1 as i64),
                _ => None,
            };
            if s.lab.is_none() && s.set.is_none() && s.common.is_none() && s.bind.is_none() && s.vis == 0 && s.kind == 0 {
                continue;
            }
            if n.starts_with(b".L") && s.bind.is_none() && s.set.is_none() {
                continue;
            }
            let size = match &s.size {
                None => 0,
                Some(e) => match (e.constant(), offset(&e.plus), offset(&e.minus)) {
                    (Some(v), ..) => v,
                    (_, Some(a), Some(b)) => a - b + e.off,
                    _ => 0,
                },
            } as u64;
            let mut place = None;
            if let Some(e) = &s.set {
                place = Some(match (&e.plus, &e.minus) {
                    (None, None) => AsmPlace::Absolute(e.off as u64),
                    (Some(r), None) => {
                        let t = match r {
                            Ref::Lab(l) => self.labs[*l as usize].export.clone().ok_or("assembly: .set to an unknown label")?,
                            Ref::Name(n) => n.clone(),
                            Ref::Sym(s) => self.ctx.name(*s).to_vec(),
                        };
                        AsmPlace::Same(index(unit, &t), e.off)
                    }
                    (Some(_), Some(_)) => match (offset(&e.plus), offset(&e.minus)) {
                        (Some(a), Some(b)) => AsmPlace::Absolute((a - b + e.off) as u64),
                        _ => return Err(format!("assembly: value of {}", text(&n))),
                    },
                    _ => return Err(format!("assembly: value of {}", text(&n))),
                });
            } else if let Some((size, align)) = s.common {
                place = Some(AsmPlace::Common(size, align));
            }
            let (bind, vis, kind) = (s.bind, s.vis, s.kind);
            let i = index(unit, &n) as usize;
            let x = &mut unit.symbols[i];
            x.place = place.unwrap_or(x.place);
            x.bind = bind.unwrap_or(0);
            (x.vis, x.kind, x.size) = (vis, kind, size);
        }
        Ok(())
    }
    /// Labels whose names are needed only to compute sizes and values.
    fn export_used(&mut self) {
        let mut l = Vec::new();
        for s in self.syms.values() {
            for e in s.size.iter().chain(&s.set) {
                for r in e.plus.iter().chain(&e.minus) {
                    if let Ref::Lab(x) = r {
                        l.push(*x);
                    }
                }
            }
        }
        l.sort();
        l.into_iter().for_each(|l| _ = self.export(l));
    }
    fn sections(&mut self, from: usize) -> Res<(AsmUnit, Map<Vec<u8>, (u32, u32)>)> {
        let mut unit = AsmUnit::default();
        let mut at: Map<Vec<u8>, (u32, u32)> = Map::default();
        for s in &mut self.secs[from..] {
            let mut c = s.asm.finish_raw(Sym(0))?;
            let n = unit.sections.len() as u32;
            for &(name, off) in &c.labels {
                at.insert(c.names[name as usize].to_vec(), (n, off));
            }
            for r in &mut c.relocs {
                if let RelTarget::Name(k) = &mut r.target {
                    let name = &c.names[*k as usize];
                    *k = unit.names.iter().position(|x| x == name).unwrap_or_else(|| {
                        unit.names.push(name.clone());
                        unit.symbols.push(AsmSymbol { place: AsmPlace::Undefined, bind: 0, vis: 0, kind: 0, size: 0 });
                        unit.names.len() - 1
                    }) as u32;
                }
            }
            unit.sections.push(AsmSection { bytes: c.bytes, relocs: c.relocs, align: c.align, ..s.head.clone() });
        }
        Ok((unit, at))
    }
    fn finish_module(mut self) -> Res<AsmUnit> {
        self.export_used();
        self.check_labels()?;
        self.name_labels();
        let (mut unit, at) = self.sections(0)?;
        self.symbols(&mut unit, &at)?;
        Ok(unit)
    }
    fn finish_inline(&mut self) -> Res {
        if self.cur != 0 && self.stack.is_empty() && self.secs.len() > 1 {
            return Err("inline assembly leaves the function in another section".into());
        }
        self.check_labels()?;
        let named = self.syms.iter().any(|(n, s)| !n.starts_with(b".L") && (s.lab.is_some() || s.bind.is_some() || s.set.is_some() || s.common.is_some() || s.vis != 0));
        let exported = self.labs.iter().any(|l| l.export.is_some());
        if self.secs.len() == 1 && !named && !exported {
            return Ok(());
        }
        // `.set` and `.size` on labels of the function would need its final layout.
        self.name_labels();
        let (mut unit, at) = self.sections(1)?;
        for s in self.syms.values_mut() {
            s.size = None;
        }
        self.symbols(&mut unit, &at)?;
        self.secs[0].asm.units.push(unit);
        Ok(())
    }
}
