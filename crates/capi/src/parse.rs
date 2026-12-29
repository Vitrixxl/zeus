//! LLVM's assembly text to the graph, names, types and metadata included: reading then printing gives what LLVM would print.
//!
//! Two passes: the first finds the top-level items, so that anything may be used before it is defined.
use crate::attrs::{self, AttrList, AttrVal, FN, STRING};
use crate::consts::*;
use crate::fold;
use crate::graph::*;
use crate::meta::*;
use crate::module;
use crate::types::*;
use zeus_ir::util::Map;

type R<X> = Result<X, String>;

struct Parser<'a> {
    s: &'a [u8],
    at: usize,
    c: C,
    m: M,
    types: Map<&'a [u8], T>,
    /// Unnamed globals by number.
    numbered: Vec<V>,
    groups: Map<u32, Vec<A>>,
    /// Where each metadata node starts, and the node once made.
    mds: Map<u32, (usize, Md)>,
    // The function being read.
    func: V,
    locals: Map<&'a [u8], V>,
    local_nums: Map<u32, V>,
    next_num: u32,
    /// Placeholders of values used before their definition, with where that was.
    waiting: Map<V, usize>,
    /// Of the constant GEP being read.
    in_range: Option<(i64, i64)>,
    /// Blocks whose address was taken before their function was read.
    early: Vec<(V, Id<'a>, V)>,
    /// Personality, prefix and prologue of functions: values, read once every global exists.
    late: Vec<(V, usize)>,
}

/// Reads a module. `name`: the buffer's, for messages.
pub fn read(c: C, text: &[u8], name: &[u8]) -> R<M> {
    let m = module::create(c, name);
    let mut p = Parser {
        s: text,
        at: 0,
        c,
        m,
        types: Map::default(),
        numbered: Vec::new(),
        groups: Map::default(),
        mds: Map::default(),
        func: V::NULL,
        locals: Map::default(),
        local_nums: Map::default(),
        next_num: 0,
        waiting: Map::default(),
        late: Vec::new(),
        early: Vec::new(),
        in_range: None,
    };
    p.module().map(|()| m).map_err(|e| {
        let e = p.located(&e, name);
        module::dispose(m);
        e
    })
}

fn is_name(c: u8) -> bool {
    c.is_ascii_alphanumeric() || matches!(c, b'-' | b'$' | b'.' | b'_')
}

/// The target, which comes after the data layout that depends on it.
fn triple_of(s: &[u8]) -> &[u8] {
    const T: &[u8] = b"target triple = \"";
    let Some(at) = s.windows(T.len()).take(1 << 16).position(|w| w == T) else { return b"" };
    let r = &s[at + T.len()..];
    &r[..r.iter().position(|&c| c == b'"').unwrap_or(0)]
}

/// A top-level item to come back to.
enum Item {
    Global(V, usize),
    Body(V, usize),
    Named(usize),
}

impl<'a> Parser<'a> {
    fn located(&self, msg: &str, name: &[u8]) -> String {
        let at = self.at.min(self.s.len());
        let start = self.s[..at].iter().rposition(|&c| c == b'\n').map_or(0, |p| p + 1);
        let end = self.s[at..].iter().position(|&c| c == b'\n').map_or(self.s.len(), |p| at + p);
        let line = self.s[..at].iter().filter(|&&c| c == b'\n').count() + 1;
        let text = String::from_utf8_lossy(&self.s[start..end]).into_owned();
        let n = if name.is_empty() { "<string>".into() } else { String::from_utf8_lossy(name) };
        format!("{n}:{line}:{}: error: {msg}\n{text}\n{:w$}^\n", at - start + 1, "", w = at - start)
    }

    // ---- characters ----

    #[inline]
    fn ws(&mut self) {
        while let Some(&c) = self.s.get(self.at) {
            match c {
                b' ' | b'\n' | b'\t' | b'\r' | 0 => self.at += 1,
                b';' => {
                    let rest = &self.s[self.at..];
                    self.at += rest.iter().position(|&c| c == b'\n').unwrap_or(rest.len());
                }
                _ => break,
            }
        }
    }
    #[inline]
    fn peek(&mut self) -> u8 {
        self.ws();
        self.s.get(self.at).copied().unwrap_or(0)
    }
    fn eat(&mut self, c: u8) -> bool {
        let ok = self.peek() == c;
        self.at += ok as usize;
        ok
    }
    fn expect(&mut self, c: u8) -> R<()> {
        if self.eat(c) { Ok(()) } else { Err(format!("expected '{}' here", c as char)) }
    }
    /// The word here and where it ends, without moving at all.
    fn look_end(&mut self) -> (&'a [u8], usize) {
        let back = self.at;
        self.ws();
        let start = std::mem::replace(&mut self.at, back);
        let r = &self.s[start..];
        let n = r.iter().position(|&c| !is_name(c)).unwrap_or(r.len());
        (&r[..n], start + n)
    }
    fn look(&mut self) -> &'a [u8] {
        self.look_end().0
    }
    fn word(&mut self) -> &'a [u8] {
        let (w, end) = self.look_end();
        self.at = end;
        w
    }
    fn kw(&mut self, w: &str) -> bool {
        let (x, end) = self.look_end();
        let ok = x == w.as_bytes();
        if ok {
            self.at = end;
        }
        ok
    }
    /// The first of these words that is here.
    fn one_of(&mut self, l: &[&str]) -> Option<usize> {
        let (w, end) = self.look_end();
        let i = l.iter().position(|x| x.as_bytes() == w)?;
        self.at = end;
        Some(i)
    }
    fn uint(&mut self) -> R<u64> {
        self.ws();
        let start = self.at;
        while self.s.get(self.at).is_some_and(u8::is_ascii_digit) {
            self.at += 1;
        }
        std::str::from_utf8(&self.s[start..self.at]).unwrap().parse().map_err(|_| "expected integer".into())
    }
    fn paren_uint(&mut self) -> R<u64> {
        self.expect(b'(')?;
        let n = self.uint()?;
        self.expect(b')')?;
        Ok(n)
    }
    fn string(&mut self) -> R<Vec<u8>> {
        if self.peek() != b'"' {
            return Err("expected string constant".into());
        }
        self.at += 1;
        let r = &self.s[self.at..];
        let n = r.iter().position(|&c| c == b'"').ok_or("end of file in string constant")?;
        self.at += n + 1;
        Ok(unescape(&r[..n]))
    }
    /// What follows `%`, `@`, `$` or `!`: a number, a name or a quoted name.
    fn name(&mut self) -> R<Id<'a>> {
        let r = &self.s[self.at..];
        match r.first() {
            Some(b'"') => {
                let n = r[1..].iter().position(|&c| c == b'"').ok_or("end of file in quoted name")?;
                self.at += n + 2;
                Ok(Id::Name(self.interned(&r[1..1 + n])))
            }
            Some(c) if c.is_ascii_digit() => Ok(Id::Num(self.uint()? as u32)),
            _ => {
                // Metadata names may hold escapes.
                let n = r.iter().position(|&c| !is_name(c) && c != b'\\').unwrap_or(r.len());
                if n == 0 {
                    return Err("expected a name".into());
                }
                self.at += n;
                Ok(Id::Name(self.interned(&r[..n])))
            }
        }
    }
    /// A name with its escapes undone, that lives as long as the text.
    fn interned(&self, s: &'a [u8]) -> &'a [u8] {
        if !s.contains(&b'\\') {
            return s;
        }
        // Rare: kept by the context as a metadata string would be.
        let m = self.c.md_str(&unescape(s));
        let p: *const [u8] = m.str().unwrap();
        // SAFETY: strings of a context are never moved while it lives, and the parser does not outlive it.
        unsafe { &*p }
    }

    // ---- types ----

    fn ty(&mut self) -> R<T> {
        let c = self.c;
        let mut t = match self.peek() {
            b'%' => {
                self.at += 1;
                let start = self.at;
                self.name()?;
                self.named_type(start, self.at)
            }
            b'{' => {
                self.at += 1;
                let f = self.fields(b'}')?;
                c.strukt(&f, false)
            }
            b'[' => {
                self.at += 1;
                let n = self.uint()?;
                self.x()?;
                let e = self.ty()?;
                self.expect(b']')?;
                c.array(e, n)
            }
            b'<' => {
                self.at += 1;
                if self.eat(b'{') {
                    let f = self.fields(b'}')?;
                    self.expect(b'>')?;
                    c.strukt(&f, true)
                } else {
                    let scalable = self.kw("vscale");
                    if scalable {
                        self.x()?;
                    }
                    let n = self.uint()? as u32;
                    self.x()?;
                    let e = self.ty()?;
                    self.expect(b'>')?;
                    if scalable { c.scalable(e, n) } else { c.vec(e, n) }
                }
            }
            _ => {
                let start = self.at;
                let w = self.word();
                match w {
                    b"void" => c.simple(tk::VOID),
                    b"ptr" => {
                        let space = if self.kw("addrspace") { self.paren_uint()? as u32 } else { 0 };
                        c.ptr(space)
                    }
                    b"half" => c.simple(tk::HALF),
                    b"bfloat" => c.simple(tk::BFLOAT),
                    b"float" => c.simple(tk::FLOAT),
                    b"double" => c.simple(tk::DOUBLE),
                    b"x86_fp80" => c.simple(tk::F80),
                    b"fp128" => c.simple(tk::F128),
                    b"ppc_fp128" => c.simple(tk::PPC128),
                    b"label" => c.simple(tk::LABEL),
                    b"metadata" => c.simple(tk::METADATA),
                    b"token" => c.simple(tk::TOKEN),
                    b"x86_amx" => c.simple(tk::AMX),
                    b"opaque" => return Err("invalid use of opaque".into()),
                    b"target" => {
                        self.expect(b'(')?;
                        let name = self.string()?;
                        let (mut types, mut ints) = (Vec::new(), Vec::new());
                        while self.eat(b',') {
                            if self.peek().is_ascii_digit() { ints.push(self.uint()? as u32) } else { types.push(self.ty()?) }
                        }
                        self.expect(b')')?;
                        c.target(&name, &types, &ints)
                    }
                    _ => {
                        let bits = w.get(1..).and_then(|d| std::str::from_utf8(d).ok()).and_then(|d| d.parse::<u32>().ok());
                        match (w.first(), bits) {
                            (Some(b'i'), Some(n)) => c.int(n),
                            (Some(b'b'), Some(n)) => c.byte(n),
                            _ => {
                                self.at = start;
                                return Err("expected type".into());
                            }
                        }
                    }
                }
            }
        };
        loop {
            // Stays right after the type: the end of the line may matter.
            let back = self.at;
            if !self.eat(b'(') {
                self.at = back;
                break;
            }
            let mut params = Vec::new();
            let mut vararg = false;
            while !self.eat(b')') {
                if self.s[self.at..].starts_with(b"...") {
                    self.at += 3;
                    vararg = true;
                } else {
                    params.push(self.ty()?);
                }
                self.eat(b',');
            }
            t = c.func(t, &params, vararg);
        }
        Ok(t)
    }
    fn x(&mut self) -> R<()> {
        if self.kw("x") { Ok(()) } else { Err("expected 'x' after element count".into()) }
    }
    fn fields(&mut self, end: u8) -> R<Vec<T>> {
        let mut f = Vec::new();
        while !self.eat(end) {
            f.push(self.ty()?);
            if !self.eat(b',') {
                self.expect(end)?;
                break;
            }
        }
        Ok(f)
    }
    /// The struct of that name, opaque until its definition is read.
    fn named_type(&mut self, start: usize, end: usize) -> T {
        let key = &self.s[start..end];
        if let Some(&t) = self.types.get(key) {
            return t;
        }
        let name = if key[0].is_ascii_digit() { &[][..] } else { key.strip_prefix(b"\"").map_or(key, |k| &k[..k.len() - 1]) };
        let t = self.c.named(&unescape(name));
        self.types.insert(key, t);
        t
    }

    // ---- top level ----

    /// Skips a function's body, from after its `{`.
    fn skip_body(&mut self) -> R<()> {
        let mut depth = 1;
        while depth > 0 {
            match self.s.get(self.at) {
                None => return Err("expected '}' at end of function".into()),
                Some(b'"') => {
                    let r = &self.s[self.at + 1..];
                    self.at += 1 + r.iter().position(|&c| c == b'"').ok_or("end of file in string constant")?;
                }
                Some(b';') => {
                    self.ws();
                    continue;
                }
                Some(b'{') => depth += 1,
                Some(b'}') => depth -= 1,
                _ => {}
            }
            self.at += 1;
        }
        Ok(())
    }
    fn skip_line(&mut self) {
        let r = &self.s[self.at..];
        self.at += r.iter().position(|&c| c == b'\n').unwrap_or(r.len());
    }
    /// Skips what is between `{` or `(` and what closes it.
    fn skip_group(&mut self) -> R<()> {
        let mut depth = 0;
        loop {
            match self.s.get(self.at) {
                None => return Err("unexpected end of file".into()),
                Some(b'"') => {
                    let r = &self.s[self.at + 1..];
                    self.at += 1 + r.iter().position(|&c| c == b'"').ok_or("end of file in string constant")?;
                }
                Some(b'{' | b'(') => depth += 1,
                Some(b'}' | b')') => {
                    depth -= 1;
                    if depth == 0 {
                        self.at += 1;
                        return Ok(());
                    }
                }
                _ => {}
            }
            self.at += 1;
        }
    }

    fn module(&mut self) -> R<()> {
        self.index()?;
        self.at = 0;
        let mut items = Vec::new();
        loop {
            match self.peek() {
                0 if self.at >= self.s.len() => break,
                b'%' => {
                    self.at += 1;
                    let start = self.at;
                    self.name()?;
                    let mut t = self.named_type(start, self.at);
                    self.expect(b'=')?;
                    self.word();
                    if self.kw("opaque") {
                        continue;
                    }
                    let body = self.ty()?;
                    t.subs = body.subs.clone();
                    t.flag = body.flag;
                    t.has_body = true;
                }
                b'@' => items.push(self.global_head()?),
                b'$' => {
                    self.at += 1;
                    let Id::Name(n) = self.name()? else { return Err("expected comdat variable".into()) };
                    self.expect(b'=')?;
                    self.word();
                    let k = self.one_of(&["any", "exactmatch", "largest", "nodeduplicate", "samesize"]);
                    module::comdat(self.m, n).kind = k.ok_or("unknown selection kind")? as u32;
                }
                b'!' => {
                    self.at += 1;
                    let start = self.at;
                    let id = self.name()?;
                    self.expect(b'=')?;
                    if let Id::Name(_) = id {
                        items.push(Item::Named(start));
                    }
                    self.skip_node()?;
                }
                _ => {
                    let start = self.at;
                    match self.word() {
                        b"source_filename" => {
                            self.expect(b'=')?;
                            self.m.source = Name::new(&self.string()?);
                        }
                        b"target" => {
                            let w = self.word();
                            self.expect(b'=')?;
                            let v = self.string()?;
                            if w == b"triple" {
                                self.m.triple = Name::new(&v);
                            } else {
                                let v = crate::layout::upgrade(&v, triple_of(self.s));
                                self.m.dl = Some(Box::new(crate::layout::DataLayout::parse(&v)?));
                                self.m.layout = Name::new(&v);
                            }
                        }
                        b"module" => {
                            if !self.kw("asm") {
                                return Err("expected 'module asm'".into());
                            }
                            let target = if self.peek() == b'(' { self.paren_text()? } else { String::new() };
                            while self.peek() == b'"' {
                                let mut l = self.string()?;
                                l.push(b'\n');
                                self.m.append_asm(target.as_bytes(), &l);
                            }
                        }
                        b"declare" => {
                            let f = self.func_head(true)?;
                            items.push(Item::Body(f, usize::MAX));
                        }
                        b"define" => {
                            let f = self.func_head(false)?;
                            let at = self.at;
                            self.skip_body()?;
                            items.push(Item::Body(f, at));
                        }
                        b"attributes" => {
                            self.ws();
                            self.at += 1;
                            self.uint()?;
                            self.expect(b'=')?;
                            self.ws();
                            self.skip_group()?;
                        }
                        b"uselistorder" | b"uselistorder_bb" => self.skip_line(),
                        _ => {
                            self.at = start;
                            // A summary for link-time optimization.
                            if self.s[self.at] == b'^' {
                                self.skip_line();
                                continue;
                            }
                            return Err("expected top-level entity".into());
                        }
                    }
                }
            }
        }
        for i in items {
            match i {
                Item::Global(g, at) => self.global_rest(g, at)?,
                Item::Body(f, at) => self.func_rest(f, at)?,
                Item::Named(at) => {
                    self.at = at;
                    let Id::Name(n) = self.name()? else { unreachable!() };
                    let mut to = module::named_md(self.m, n);
                    self.expect(b'=')?;
                    self.expect(b'!')?;
                    self.expect(b'{')?;
                    while !self.eat(b'}') {
                        to.ops.push(self.md_node()?);
                        self.eat(b',');
                    }
                }
            }
        }
        Ok(())
    }
    /// Finds attribute groups and metadata nodes, which come last and are used everywhere.
    fn index(&mut self) -> R<()> {
        let s = self.s;
        let mut from = 0;
        while from < s.len() {
            let end = s[from..].iter().position(|&c| c == b'\n').map_or(s.len(), |p| from + p);
            match s[from] {
                b'!' if s.get(from + 1).is_some_and(u8::is_ascii_digit) => {
                    self.at = from + 1;
                    let n = self.uint()? as u32;
                    if self.eat(b'=') {
                        self.mds.insert(n, (self.at, Md::NULL));
                    }
                }
                b'a' if s[from..].starts_with(b"attributes #") => {
                    self.at = from + 12;
                    let n = self.uint()? as u32;
                    self.expect(b'=')?;
                    self.expect(b'{')?;
                    let mut l = AttrList::default();
                    while !self.eat(b'}') {
                        self.attribute(&mut l, FN)?;
                    }
                    self.groups.insert(n, l.func);
                }
                _ => {}
            }
            from = end + 1;
        }
        Ok(())
    }
    fn skip_node(&mut self) -> R<()> {
        self.kw("distinct");
        self.expect(b'!')?;
        self.word();
        self.skip_group()
    }

    fn linkage(&mut self) -> u8 {
        const L: [&str; 12] = [
            "private", "internal", "external", "available_externally", "linkonce", "linkonce_odr", "weak", "weak_odr", "appending",
            "extern_weak", "common", "external",
        ];
        const N: [u8; 12] = [9, 8, 0, 1, 2, 3, 5, 6, 7, 12, 14, 0];
        self.one_of(&L).map_or(0, |i| N[i])
    }
    /// Linkage, visibility and the rest, in the order they are written.
    fn props(&mut self, mut g: V) -> R<()> {
        loop {
            if let Some(i) = self.one_of(&["dso_local", "dso_preemptable"]) {
                g.glob_mut().dso_local = i == 0;
            } else if let Some(i) = self.one_of(&["default", "hidden", "protected"]) {
                g.glob_mut().visibility = i as u8;
            } else if let Some(i) = self.one_of(&["dllimport", "dllexport"]) {
                g.glob_mut().dll = i as u8 + 1;
            } else if let Some(i) = self.one_of(&["local_unnamed_addr", "unnamed_addr"]) {
                g.glob_mut().unnamed = i as u8 + 1;
            } else if self.kw("thread_local") {
                g.glob_mut().tls = 1;
                if self.eat(b'(') {
                    let i = self.one_of(&["localdynamic", "initialexec", "localexec"]).ok_or("expected localdynamic, initialexec or localexec")?;
                    g.glob_mut().tls = i as u8 + 2;
                    self.expect(b')')?;
                }
            } else {
                break;
            }
        }
        let x = g.glob_mut();
        if x.linkage != 12 && x.visibility != 0 || matches!(x.linkage, 8 | 9) {
            x.dso_local = true;
        }
        Ok(())
    }
    fn global_id(&mut self) -> R<Id<'a>> {
        self.expect(b'@')?;
        self.name()
    }
    fn global_head(&mut self) -> R<Item> {
        let id = self.global_id()?;
        self.expect(b'=')?;
        let name = if let Id::Name(n) = id { n } else { b"" };
        let linkage = self.linkage();
        // The kind of global comes after its properties: read them on a stand-in, then again.
        let start = self.at;
        let mut kind = vk::GLOBAL;
        let mut space = 0;
        loop {
            match self.look() {
                b"alias" => kind = vk::ALIAS,
                b"ifunc" => kind = vk::IFUNC,
                b"global" | b"constant" => {}
                b"addrspace" => {
                    self.word();
                    space = self.paren_uint()? as u32;
                    continue;
                }
                b"" if self.peek() == b'(' => {
                    self.skip_group()?;
                    continue;
                }
                b"" => return Err("expected 'global' or 'constant'".into()),
                _ => {
                    self.word();
                    continue;
                }
            }
            break;
        }
        let constant = self.word() == b"constant";
        let t = self.ty()?;
        let after = self.at;
        let mut g = if kind == vk::GLOBAL {
            module::add_global(self.m, name, t, space)
        } else {
            module::add_alias(self.m, kind, name, t, space, V::NULL)
        };
        self.at = start;
        g.glob_mut().linkage = linkage;
        g.glob_mut().constant = constant;
        self.props(g)?;
        while !matches!(self.look(), b"global" | b"constant" | b"alias" | b"ifunc") {
            if self.kw("externally_initialized") {
                g.glob_mut().ext_init = true;
            } else if self.kw("addrspace") {
                self.paren_uint()?;
            } else {
                return Err("expected 'global' or 'constant'".into());
            }
        }
        self.at = after;
        if let Id::Num(_) = id {
            self.numbered.push(g);
        }
        // To the end of the item: the next line that starts one.
        while self.at < self.s.len() {
            self.skip_line();
            let next = self.s.get(self.at + 1).copied().unwrap_or(b'\n');
            if !matches!(next, b' ' | b'\t' | b'"') {
                break;
            }
            self.at += 1;
        }
        Ok(Item::Global(g, after))
    }
    fn global_rest(&mut self, mut g: V, at: usize) -> R<()> {
        self.at = at;
        let t = g.glob().ty;
        if g.kind != vk::GLOBAL {
            self.expect(b',')?;
            // An expression has its own type.
            let v = if self.starts_expr() { self.value(self.c.ptr(0))? } else { self.typed()? };
            g.set_op(0, v);
        } else {
            let more = matches!(self.peek(), b',' | b'@' | b'!' | b'#' | 0)
                || matches!(self.look(), b"define" | b"declare" | b"attributes" | b"target" | b"source_filename" | b"module" | b"uselistorder");
            let next_item = self.s[at..self.at].contains(&b'\n');
            if !next_item && (!more || self.peek() == b'@') {
                let v = self.value(t)?;
                g.push_op(v);
            }
        }
        loop {
            // An item ends where the next one starts: at the start of a line.
            let here = self.at;
            self.ws();
            if self.s[here..self.at].contains(&b'\n') {
                return Ok(());
            }
            if self.eat(b'#') {
                let n = self.uint()? as u32;
                g.glob_mut().attrs.func = self.groups.get(&n).cloned().unwrap_or_default();
                continue;
            }
            if !self.eat(b',') {
                return Ok(());
            }
            match self.peek() {
                b'!' => self.attachment(g)?,
                _ => match self.word() {
                    b"section" => g.glob_mut().section = Name::new(&self.string()?),
                    b"partition" => g.glob_mut().partition = Name::new(&self.string()?),
                    b"code_model" => _ = self.string()?,
                    b"align" => g.set_align(self.uint()?),
                    b"comdat" => self.comdat(g)?,
                    b"no_sanitize_address" | b"no_sanitize_hwaddress" | b"sanitize_memtag" | b"sanitize_address_dyninit" => {}
                    _ => return Err("unknown global variable property!".into()),
                },
            }
        }
    }
    fn comdat(&mut self, mut g: V) -> R<()> {
        let c = if self.eat(b'(') {
            self.expect(b'$')?;
            let Id::Name(n) = self.name()? else { return Err("expected comdat name".into()) };
            self.expect(b')')?;
            module::comdat(self.m, n)
        } else {
            module::comdat(self.m, g.name.bytes())
        };
        g.glob_mut().comdat = c;
        Ok(())
    }
    /// `!kind !node`
    fn attachment(&mut self, mut v: V) -> R<()> {
        self.expect(b'!')?;
        let Id::Name(k) = self.name()? else { return Err("expected metadata after comma".into()) };
        let k = self.c.md_kind(k);
        let m = self.md_node()?;
        if v.is_global() {
            v.mds.get_or_insert_default().push((k, m));
        } else {
            v.set_metadata(k, m);
        }
        Ok(())
    }

    fn cc(&mut self) -> R<u32> {
        let w = self.look();
        if w.starts_with(b"cc") && w.len() > 2 && w[2..].iter().all(u8::is_ascii_digit) {
            self.word();
            return std::str::from_utf8(&w[2..]).unwrap().parse().map_err(|_| "bad calling convention".into());
        }
        if self.kw("ccc") {
            return Ok(0);
        }
        if self.kw("cc") {
            return Ok(self.uint()? as u32);
        }
        match crate::print::cc_number(w) {
            Some(n) => {
                self.word();
                Ok(n)
            }
            None => Ok(0),
        }
    }
    fn func_head(&mut self, decl: bool) -> R<V> {
        // Attachments of a declaration come first.
        let mut mds = Vec::new();
        while self.peek() == b'!' {
            mds.push(self.at);
            self.at += 1;
            self.name()?;
            self.ws();
            self.at += 1;
            self.name()?;
        }
        let linkage = self.linkage();
        let props = self.at;
        while self.one_of(&["dso_local", "dso_preemptable", "default", "hidden", "protected", "dllimport", "dllexport"]).is_some() {}
        let cc = self.cc()?;
        let mut l = AttrList::default();
        while !self.at_type() {
            self.attribute(&mut l, 0)?;
        }
        let ret = self.ty()?;
        let id = self.global_id()?;
        self.expect(b'(')?;
        let (mut params, mut names, mut vararg) = (Vec::new(), Vec::new(), false);
        while !self.eat(b')') {
            self.ws();
            if self.s[self.at..].starts_with(b"...") {
                self.at += 3;
                vararg = true;
                continue;
            }
            params.push(self.ty()?);
            while !matches!(self.peek(), b',' | b')' | b'%') {
                self.attribute(&mut l, params.len() as u32)?;
            }
            names.push(if self.eat(b'%') { Some(self.name()?) } else { None });
            self.eat(b',');
        }
        let name = if let Id::Name(n) = id { n } else { b"" };
        let mut f = module::add_function(self.m, name, self.c.func(ret, &params, vararg));
        if let Id::Num(_) = id {
            self.numbered.push(f);
        }
        let after = self.at;
        f.glob_mut().linkage = linkage;
        self.at = props;
        self.props(f)?;
        self.at = after;
        for (a, n) in f.glob().args.clone().iter().zip(names) {
            if let Some(Id::Name(n)) = n {
                a.set_name(n);
            }
        }
        f.glob_mut().cc = cc;
        let mut late = Vec::new();
        loop {
            match self.peek() {
                b'{' if !decl => {
                    self.at += 1;
                    break;
                }
                b'#' => {
                    self.at += 1;
                    let n = self.uint()? as u32;
                    for &a in self.groups.get(&n).ok_or("use of undefined attribute group")? {
                        l.add(FN, a);
                    }
                }
                b'!' if !decl => {
                    late.push(self.at);
                    self.at += 1;
                    self.name()?;
                    self.ws();
                    self.at += 1;
                    self.name()?;
                }
                _ => {
                    // The next item of a declaration, or an attribute.
                    let start = self.at;
                    match self.word() {
                        b"unnamed_addr" => f.glob_mut().unnamed = 2,
                        b"local_unnamed_addr" => f.glob_mut().unnamed = 1,
                        b"addrspace" => {
                            let n = self.paren_uint()? as u32;
                            f.ty = self.c.ptr(n);
                        }
                        b"section" => f.glob_mut().section = Name::new(&self.string()?),
                        b"partition" => f.glob_mut().partition = Name::new(&self.string()?),
                        b"comdat" => self.comdat(f)?,
                        b"align" => f.set_align(self.uint()?),
                        b"gc" => f.glob_mut().gc = Name::new(&self.string()?),
                        b"prefix" | b"prologue" | b"personality" => {
                            late.push(start);
                            self.skip_typed()?;
                        }
                        b"define" | b"declare" | b"attributes" | b"source_filename" | b"target" | b"module" | b"uselistorder"
                        | b"" if decl => {
                            self.at = start;
                            break;
                        }
                        _ => {
                            self.at = start;
                            self.attribute(&mut l, FN)?;
                        }
                    }
                }
            }
        }
        // Intrinsics have the attributes of this version, whatever the file says.
        let known = crate::intrin::get(f.glob().intrinsic).filter(|i| i.mismatch(f).is_none());
        f.glob_mut().attrs = known.map_or(l, |i| i.attrs(self.c));
        let end = self.at;
        mds.extend(late);
        for at in mds {
            self.at = at;
            if self.peek() == b'!' {
                // Nodes can be made at any time.
                self.attachment(f)?;
            } else {
                self.late.push((f, at));
            }
        }
        self.at = end;
        Ok(f)
    }
    fn skip_typed(&mut self) -> R<()> {
        self.ty()?;
        match self.peek() {
            b'@' => {
                self.at += 1;
                self.name()?;
            }
            b'{' | b'(' | b'[' | b'<' => self.skip_group()?,
            _ => {
                self.word();
                if self.peek() == b'(' {
                    self.skip_group()?;
                }
            }
        }
        Ok(())
    }
}

#[derive(Copy, Clone, PartialEq)]
enum Id<'a> {
    Name(&'a [u8]),
    Num(u32),
}

fn unescape(s: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(s.len());
    let mut i = 0;
    let hex = |c: Option<&u8>| c.and_then(|&c| (c as char).to_digit(16));
    while i < s.len() {
        if s[i] == b'\\' {
            if s.get(i + 1) == Some(&b'\\') {
                out.push(b'\\');
                i += 2;
                continue;
            }
            if let (Some(a), Some(b)) = (hex(s.get(i + 1)), hex(s.get(i + 2))) {
                out.push((a * 16 + b) as u8);
                i += 3;
                continue;
            }
        }
        out.push(s[i]);
        i += 1;
    }
    out
}

// ---- attributes ----

impl Parser<'_> {
    fn at_type(&mut self) -> bool {
        let c = self.peek();
        if matches!(c, b'%' | b'{' | b'[' | b'<') {
            return true;
        }
        let w = self.look();
        matches!(
            w,
            b"void" | b"ptr" | b"half" | b"bfloat" | b"float" | b"double" | b"x86_fp80" | b"fp128" | b"ppc_fp128" | b"label"
                | b"metadata" | b"token" | b"x86_amx" | b"target"
        ) || matches!(w.first(), Some(b'i' | b'b')) && w.len() > 1 && w[1..].iter().all(u8::is_ascii_digit)
    }
    fn attribute(&mut self, l: &mut AttrList, idx: u32) -> R<()> {
        let c = self.c;
        if self.peek() == b'"' {
            let k = self.string()?;
            let v = if self.eat(b'=') { self.string()? } else { Vec::new() };
            l.add(idx, c.attr(STRING, AttrVal::Str(k.into(), v.into())));
            return Ok(());
        }
        let start = self.at;
        let w = self.word();
        // The spelling of older files.
        if w == b"nocapture" {
            l.add(idx, c.attr(attrs::kind_id(b"captures"), AttrVal::Int(0)));
            return Ok(());
        }
        let kind = attrs::kind_id(w);
        if kind == 0 {
            self.at = start;
            return Err("unterminated attribute group or unknown attribute".into());
        }
        let val = match attrs::kinds()[kind as usize].1 {
            b'e' => AttrVal::None,
            b't' => {
                if self.eat(b'(') {
                    let t = self.ty()?;
                    self.expect(b')')?;
                    AttrVal::Ty(t)
                } else {
                    AttrVal::Ty(T::NULL)
                }
            }
            b'r' => {
                self.expect(b'(')?;
                let bits = self.ty()?.n as u32;
                let lo = self.number(bits)?;
                self.expect(b',')?;
                let hi = self.number(bits)?;
                self.expect(b')')?;
                AttrVal::Range(bits, lo.into(), hi.into())
            }
            b'l' => {
                // initializes((0, 8)): only a hint.
                AttrVal::Text(self.paren_text()?.into_bytes().into())
            }
            _ => AttrVal::Int(self.attr_number(w)?),
        };
        l.add(idx, c.attr(kind, val));
        Ok(())
    }
    /// A signed number as words of an integer of that width.
    fn number(&mut self, bits: u32) -> R<Vec<u64>> {
        self.ws();
        let start = self.at;
        self.at += (self.peek() == b'-') as usize;
        while self.s.get(self.at).is_some_and(u8::is_ascii_digit) {
            self.at += 1;
        }
        crate::big::parse(&self.s[start..self.at], 10, bits).filter(|_| self.at > start).ok_or("expected integer".into())
    }
    /// Text up to the closing parenthesis, from after the opening one.
    fn paren_text(&mut self) -> R<String> {
        self.ws();
        let start = self.at + 1;
        self.skip_group()?;
        Ok(String::from_utf8_lossy(&self.s[start..self.at - 1]).into_owned())
    }
    fn attr_number(&mut self, w: &[u8]) -> R<u64> {
        Ok(match w {
            b"align" | b"alignstack" => {
                if self.eat(b'=') || self.peek().is_ascii_digit() { self.uint()? } else { self.paren_uint()? }
            }
            b"uwtable" => {
                if self.peek() != b'(' {
                    2
                } else if self.paren_text()? == "sync" {
                    1
                } else {
                    2
                }
            }
            b"dead_on_return" if self.peek() != b'(' => u64::MAX,
            b"vscale_range" | b"allocsize" => {
                let t = self.paren_text()?;
                let mut n = t.split(',').map(|x| x.trim().parse::<u64>().map_err(|_| "expected integer".to_string()));
                let a = n.next().unwrap()?;
                let b = n.next().transpose()?;
                a << 32 | b.unwrap_or(if w == b"allocsize" { u32::MAX as u64 } else { a })
            }
            b"memory" => attrs::parse_memory(&self.paren_text()?)?,
            b"captures" => attrs::parse_captures(&self.paren_text()?)?,
            b"nofpclass" => attrs::parse_fpclass(&self.paren_text()?)?,
            b"allockind" => attrs::parse_allockind(self.paren_text()?.trim_matches('"'))?,
            b"denormal_fpenv" => attrs::parse_denormal(&self.paren_text()?)?,
            _ => self.paren_uint()?,
        })
    }
}

// ---- values ----

const EXPRS: [(&str, u8); 13] = [
    ("getelementptr", op::GEP),
    ("ptrtoint", op::PTRTOINT),
    ("ptrtoaddr", op::PTRTOADDR),
    ("inttoptr", op::INTTOPTR),
    ("bitcast", op::BITCAST),
    ("trunc", op::TRUNC),
    ("addrspacecast", op::ADDRSPACECAST),
    ("add", op::ADD),
    ("sub", op::SUB),
    ("xor", op::XOR),
    ("extractelement", op::EXTRACTELT),
    ("insertelement", op::INSERTELT),
    ("shufflevector", op::SHUFFLE),
];

impl<'a> Parser<'a> {
    fn starts_expr(&mut self) -> bool {
        let w = self.look();
        EXPRS.iter().any(|e| e.0.as_bytes() == w)
    }
    fn typed(&mut self) -> R<V> {
        let t = self.ty()?;
        self.value(t)
    }
    fn global(&mut self) -> R<V> {
        self.at += 1;
        let start = self.at;
        let v = match self.name()? {
            Id::Name(n) => self.m.symtab.get(n),
            Id::Num(n) => self.numbered.get(n as usize).copied().unwrap_or(V::NULL),
        };
        if v.is_null() {
            let n = String::from_utf8_lossy(&self.s[start..self.at]).into_owned();
            self.at = start;
            return Err(format!("use of undefined value '@{n}'"));
        }
        Ok(v)
    }
    /// A local value, or a placeholder when it comes later.
    fn local(&mut self, t: T) -> R<V> {
        let start = self.at;
        self.at += 1;
        let id = self.name()?;
        let known = match id {
            Id::Name(n) => self.locals.get(n),
            Id::Num(n) => self.local_nums.get(&n),
        };
        if let Some(&v) = known {
            if v.ty != t {
                let mut p = crate::print::Printer::new(self.c);
                p.ty(v.ty);
                let n = String::from_utf8_lossy(&self.s[start..self.at]).into_owned();
                self.at = start;
                return Err(format!("'{n}' defined with type '{}' but expected '{}'", String::from_utf8_lossy(&p.out), type_name(t)));
            }
            return Ok(v);
        }
        let v = if t.kind == tk::LABEL {
            new_block(self.c, b"")
        } else {
            let mut c = self.c;
            c.new_value(vk::ARG, t)
        };
        self.waiting.insert(v, start);
        self.bind(id, v);
        Ok(v)
    }
    fn bind(&mut self, id: Id<'a>, v: V) {
        match id {
            Id::Name(n) => self.locals.insert(n, v),
            Id::Num(n) => self.local_nums.insert(n, v),
        };
    }
    fn elements(&mut self, end: u8) -> R<Vec<V>> {
        let mut l = Vec::new();
        while !self.eat(end) {
            l.push(self.typed()?);
            if !self.eat(b',') {
                self.expect(end)?;
                break;
            }
        }
        Ok(l)
    }
    /// A value of a known type.
    fn value(&mut self, t: T) -> R<V> {
        if t.kind == tk::METADATA {
            let m = self.md()?;
            return Ok(self.c.md_as_value(m));
        }
        match self.peek() {
            b'%' => return self.local(t),
            b'@' => return self.global(),
            b'[' => {
                self.at += 1;
                let l = self.elements(b']')?;
                return Ok(array(t.elem(), &l));
            }
            b'{' => {
                self.at += 1;
                let l = self.elements(b'}')?;
                return Ok(strukt(t, &l));
            }
            b'<' => {
                self.at += 1;
                if self.eat(b'{') {
                    let l = self.elements(b'}')?;
                    self.expect(b'>')?;
                    return Ok(strukt(t, &l));
                }
                return Ok(vector(&self.elements(b'>')?));
            }
            b'c' if self.s.get(self.at + 1) == Some(&b'"') => {
                self.at += 1;
                let s = self.string()?;
                return Ok(data(t.elem(), &s));
            }
            b'-' | b'0'..=b'9' | b'+' => return self.numeral(t),
            _ => {}
        }
        let start = self.at;
        let w = self.look();
        if w.starts_with(b"f0x") {
            return self.numeral(t);
        }
        self.word();
        let v = match w {
            b"true" => int(t, 1),
            b"false" => int(t, 0),
            b"null" | b"zeroinitializer" | b"none" => null(t),
            b"undef" => undef(t),
            b"poison" => poison(t),
            b"splat" => {
                self.expect(b'(')?;
                let v = self.typed()?;
                self.expect(b')')?;
                splat(t, v)
            }
            b"blockaddress" => {
                self.expect(b'(')?;
                self.ws();
                let f = self.global()?;
                self.expect(b',')?;
                self.ws();
                let b = self.block_of(f)?;
                self.expect(b')')?;
                block_address(f, b)
            }
            b"dso_local_equivalent" | b"no_cfi" => {
                self.ws();
                self.global()?
            }
            _ => match EXPRS.iter().find(|e| e.0.as_bytes() == w) {
                Some(e) => self.expr(e.1, t)?,
                None => {
                    self.at = start;
                    return Err("expected value token".into());
                }
            },
        };
        Ok(v)
    }
    fn block_of(&mut self, f: V) -> R<V> {
        let label = self.c.types.label;
        if f == self.func {
            return self.local(label);
        }
        self.at += 1;
        let id = self.name()?;
        if f.glob().first.is_null() {
            if let Some(e) = self.early.iter().find(|e| e.0 == f && e.1 == id) {
                return Ok(e.2);
            }
            let b = new_block(self.c, b"");
            self.early.push((f, id, b));
            return Ok(b);
        }
        let r = match id {
            Id::Name(n) => f.glob().symtab.get(n),
            Id::Num(n) => {
                let mut k = f.glob().args.iter().filter(|a| a.name.is_empty()).count() as u32;
                let mut found = V::NULL;
                'all: for b in f.blocks() {
                    if b.name.is_empty() {
                        if k == n {
                            found = b;
                            break 'all;
                        }
                        k += 1;
                    }
                    k += b.insts().filter(|i| i.name.is_empty() && !i.ty.is_void()).count() as u32;
                }
                found
            }
        };
        if r.is_null() { Err("referenced value is not a basic block".into()) } else { Ok(r) }
    }
    fn numeral(&mut self, t: T) -> R<V> {
        self.ws();
        let start = self.at;
        let r = &self.s[start..];
        let n = r.iter().position(|&c| !(c.is_ascii_alphanumeric() || matches!(c, b'+' | b'-' | b'.'))).unwrap_or(r.len());
        let text = std::str::from_utf8(&r[..n]).map_err(|_| "bad number")?;
        self.at += n;
        if t.is_int() || t.kind == tk::BYTE {
            let bits = t.n as u32;
            // u0x and s0x: hexadecimal integers.
            let w = crate::big::parse(text.as_bytes(), 10, bits);
            return w.map(|w| int_wide(t, &w)).ok_or_else(|| "integer constant must have integer type".into());
        }
        if !t.is_float() {
            self.at = start;
            return Err("integer constant must have integer type".into());
        }
        let hex = |s: &str| u128::from_str_radix(s, 16).map_err(|_| "bad hexadecimal constant".to_string());
        let (neg, rest) = match text.as_bytes()[0] {
            b'-' => (true, &text[1..]),
            b'+' => (false, &text[1..]),
            _ => (false, text),
        };
        let Some(m) = sem(t) else {
            let h = text.trim_start_matches("f0x").trim_start_matches("0xM");
            return Ok(fp(t, hex(h)?));
        };
        let bits = if let Some(h) = text.strip_prefix("f0x") {
            hex(h)?
        } else if rest == "nan" || rest == "snan" {
            // +nan(0x12)
            let p = self.paren_text()?;
            let p = hex(p.trim_start_matches("0x"))?;
            let q = m.nan(neg, p);
            if rest == "snan" { q ^ (q & !m.nan(neg, 0) | (m.nan(neg, 0) ^ m.inf(neg))) ^ p } else { q }
        } else if rest == "qnan" {
            m.nan(neg, 0)
        } else if let Some(h) = text.strip_prefix("0x") {
            // Older forms: a letter for the format, else the bits of a double.
            match h.as_bytes()[0] {
                b'H' | b'R' => hex(&h[1..])?,
                b'K' => hex(&h[1..])?,
                b'L' => {
                    let v = hex(&h[1..])?;
                    v << 64 | v >> 64
                }
                _ => m.from_f64(f64::from_bits(hex(h)? as u64)),
            }
        } else {
            m.parse(text).ok_or("bad floating point constant")?
        };
        Ok(fp(t, bits))
    }
    fn wrap_flags(&mut self) -> u32 {
        const N: [&str; 9] = ["inbounds", "nusw", "nuw", "nsw", "exact", "disjoint", "nneg", "samesign", "inrange"];
        const F: [u32; 9] = [
            fl::INBOUNDS | fl::NUSW, fl::NUSW, fl::NUW, fl::NSW, fl::EXACT, fl::DISJOINT, fl::NNEG, fl::SAMESIGN, 0,
        ];
        let mut f = 0;
        while let Some(i) = self.one_of(&N) {
            f |= F[i];
            if N[i] == "inrange" {
                let t = self.paren_text().unwrap_or_default();
                let mut n = t.split(',').map(|n| n.trim().parse().unwrap_or(0));
                self.in_range = Some((n.next().unwrap_or(0), n.next().unwrap_or(0)));
            }
        }
        f
    }
    fn expr(&mut self, o: u8, t: T) -> R<V> {
        let flags = self.wrap_flags();
        self.expect(b'(')?;
        let r = match o {
            op::GEP => {
                let e = self.ty()?;
                self.expect(b',')?;
                let range = self.in_range.take();
                let l = self.elements(b')')?;
                let v = fold::expr_gep(e, l[0], &l[1..], flags);
                return Ok(match range {
                    Some((a, b)) if v.kind == vk::EXPR && v.op == op::GEP => key_expr(op::GEP, v.ty, &l, v.flags, KeyData::InRange(e, a, b)),
                    _ => v,
                });
            }
            op::ADD | op::SUB | op::XOR => {
                let l = self.elements(b')')?;
                return Ok(fold::expr_bin(o, l[0], l[1], flags));
            }
            op::EXTRACTELT => {
                let l = self.elements(b')')?;
                return Ok(crate::api::values::LLVMConstExtractElement(l[0], l[1]));
            }
            op::INSERTELT => {
                let l = self.elements(b')')?;
                return Ok(crate::api::values::LLVMConstInsertElement(l[0], l[1], l[2]));
            }
            op::SHUFFLE => {
                let l = self.elements(b')')?;
                return Ok(crate::api::values::LLVMConstShuffleVector(l[0], l[1], l[2]));
            }
            _ => {
                let v = self.typed()?;
                if !self.kw("to") {
                    return Err("expected 'to' in constantexpr cast".into());
                }
                let d = self.ty()?;
                fold::expr_cast(o, v, d)
            }
        };
        let _ = t;
        self.expect(b')')?;
        Ok(r)
    }

    // ---- metadata ----

    /// Metadata as an operand: a node, a string, or a typed value.
    fn md(&mut self) -> R<Md> {
        if self.peek() != b'!' {
            if self.kw("null") {
                return Ok(Md::NULL);
            }
            let v = self.typed()?;
            return Ok(self.c.md_val(v));
        }
        if self.s.get(self.at + 1) == Some(&b'"') {
            self.at += 1;
            let s = self.string()?;
            return Ok(self.c.md_str(&s));
        }
        self.md_node()
    }
    /// `!12`, `!{...}` or `!DILocation(...)`
    fn md_node(&mut self) -> R<Md> {
        self.ws();
        let distinct = self.kw("distinct");
        self.expect(b'!')?;
        if self.s.get(self.at).is_some_and(u8::is_ascii_digit) {
            let n = self.uint()? as u32;
            return self.numbered_node(n);
        }
        self.node_body(distinct, Md::NULL)
    }
    fn numbered_node(&mut self, n: u32) -> R<Md> {
        let Some(&(at, m)) = self.mds.get(&n) else { return Err(format!("use of undefined metadata '!{n}'")) };
        if !m.is_null() {
            return Ok(m);
        }
        let back = std::mem::replace(&mut self.at, at);
        self.ws();
        let distinct = self.kw("distinct");
        self.expect(b'!')?;
        // Stands for it while its operands are read: they may lead back here.
        let hole = self.c.md_temp(&[]);
        self.mds.insert(n, (at, hole));
        let m = self.node_body(distinct, hole)?;
        self.mds.insert(n, (at, m));
        if m != hole {
            hole.replace_in_nodes(m);
        }
        self.at = back;
        Ok(m)
    }
    fn node_body(&mut self, distinct: bool, _hole: Md) -> R<Md> {
        if self.eat(b'{') {
            let mut ops = Vec::new();
            while !self.eat(b'}') {
                ops.push(self.md()?);
                if !self.eat(b',') {
                    self.expect(b'}')?;
                    break;
                }
            }
            return Ok(if distinct { self.c.md_distinct(&ops) } else { self.c.md_node(&ops) });
        }
        let start = self.at;
        let w = String::from_utf8_lossy(self.word()).into_owned();
        let Some(kind) = (5..40).find(|&k| crate::api::debuginfo::node_name(k) == w) else {
            self.at = start;
            return Err("expected metadata type".into());
        };
        self.expect(b'(')?;
        let mut fields = Vec::new();
        while !self.eat(b')') {
            self.ws();
            let at = self.at;
            let k = self.word();
            let key: &'static str = if self.eat(b':') { crate::api::debuginfo::field_name(k).ok_or("invalid field")? } else {
                self.at = at;
                ""
            };
            let v = match self.peek() {
                b'!' => F::Md(self.md()?),
                b'"' => F::Str(self.string()?),
                b'n' if self.kw("null") => F::Md(Md::NULL),
                c if c.is_ascii_digit() && key != "value" && key != "count" => F::UInt(self.uint()?),
                _ => {
                    // Flags, enumerations, numbers with a sign, typed constants.
                    self.ws();
                    let from = self.at;
                    if self.at_type() {
                        let v = self.typed()?;
                        F::Md(self.c.md_val(v))
                    } else {
                        while !matches!(self.s.get(self.at), None | Some(b',' | b')')) {
                            self.at += 1;
                        }
                        F::Raw(String::from_utf8_lossy(&self.s[from..self.at]).trim().into())
                    }
                }
            };
            fields.push((key, v));
            if !self.eat(b',') {
                self.expect(b')')?;
                break;
            }
        }
        let tag = fields.iter().find(|f| f.0 == "tag").and_then(|f| if let F::Raw(s) = &f.1 { crate::api::debuginfo::tag_number(s) } else { None });
        Ok(self.c.md_di(Di { kind, tag: tag.unwrap_or(0), fields }, distinct))
    }
}

fn type_name(t: T) -> String {
    let mut p = crate::print::Printer::new(t.ctx);
    p.ty(t);
    String::from_utf8_lossy(&p.out).into_owned()
}

// ---- functions ----

const ORDERS: [&str; 6] = ["unordered", "monotonic", "acquire", "release", "acq_rel", "seq_cst"];
const ORDER_NUMBERS: [u8; 6] = [1, 2, 4, 5, 6, 7];

impl<'a> Parser<'a> {
    fn func_rest(&mut self, f: V, at: usize) -> R<()> {
        self.func = f;
        for (g, at) in std::mem::take(&mut self.late) {
            self.at = at;
            let k = self.one_of(&["personality", "prefix", "prologue"]).unwrap();
            let v = self.typed()?;
            crate::api::values::set_func_op(g, k as u32, v);
        }
        if at == usize::MAX {
            return Ok(());
        }
        self.at = at;
        self.locals.clear();
        self.local_nums.clear();
        self.waiting.clear();
        self.next_num = 0;
        for &a in &f.glob().args {
            let id = self.id_of(a);
            self.bind(id, a);
        }
        for (_, id, b) in self.early.extract_if(.., |e| e.0 == f).collect::<Vec<_>>() {
            self.waiting.insert(b, at);
            self.bind(id, b);
        }
        let mut block = V::NULL;
        while !self.eat(b'}') {
            // A label, or an instruction of an unnamed first block.
            if let Some(id) = self.label()? {
                block = self.start_block(Some(id))?;
                continue;
            }
            if block.is_null() || !block.terminator().is_null() {
                block = self.start_block(None)?;
            }
            if self.peek() == b'#' {
                self.at += 1;
                let r = self.record()?;
                block.add_record(r);
                continue;
            }
            self.instruction(block)?;
        }
        if let Some((_, &at)) = self.waiting.iter().min_by_key(|w| w.1) {
            self.at = at;
            let r = &self.s[at..];
            let n = r[1..].iter().position(|&c| !is_name(c)).map_or(r.len(), |p| p + 1);
            return Err(format!("use of undefined value '{}'", String::from_utf8_lossy(&r[..n])));
        }
        Ok(())
    }
    /// A debug record, after its `#`.
    fn record(&mut self) -> R<Record> {
        const K: [&str; 5] = ["dbg_label", "dbg_declare", "dbg_value", "dbg_assign", "dbg_declare_value"];
        let kind = self.one_of(&K).ok_or("expected debug record type")? as i32;
        self.expect(b'(')?;
        let mut l = Vec::new();
        while !self.eat(b')') {
            l.push(self.md()?);
            self.eat(b',');
        }
        let mut r = Record { kind, ..Default::default() };
        match (kind, &l[..]) {
            (0, &[var, loc]) => (r.var, r.loc) = (var, loc),
            (3, &[val, var, expr, id, addr, addr_expr, loc]) => {
                (r.val, r.var, r.expr, r.loc) = (val, var, expr, loc);
                r.assign = Some(Box::new((id, addr, addr_expr)));
            }
            (1 | 2 | 4, &[val, var, expr, loc]) => (r.val, r.var, r.expr, r.loc) = (val, var, expr, loc),
            _ => return Err("wrong number of operands of a debug record".into()),
        }
        Ok(r)
    }
    /// The name of a value, or its number.
    fn id_of(&mut self, v: V) -> Id<'a> {
        if v.name.is_empty() {
            self.next_num += 1;
            return Id::Num(self.next_num - 1);
        }
        let n: *const [u8] = v.name.bytes();
        // SAFETY: names of arguments stay while the function is read.
        Id::Name(unsafe { &*n })
    }
    fn label(&mut self) -> R<Option<Id<'a>>> {
        self.ws();
        let start = self.at;
        let id = match self.s.get(self.at) {
            Some(b'"') => {
                let id = self.name()?;
                if self.s.get(self.at) == Some(&b':') { Some(id) } else { None }
            }
            _ => {
                let w = self.look();
                if self.s.get(self.at + w.len()) == Some(&b':') {
                    self.at += w.len();
                    let num = w.iter().all(u8::is_ascii_digit);
                    Some(if num { Id::Num(std::str::from_utf8(w).unwrap().parse().unwrap_or(0)) } else { Id::Name(w) })
                } else {
                    None
                }
            }
        };
        if id.is_some() { self.at += 1 } else { self.at = start }
        Ok(id)
    }
    fn start_block(&mut self, id: Option<Id<'a>>) -> R<V> {
        let id = id.unwrap_or(Id::Num(self.next_num));
        if let Id::Num(n) = id {
            self.next_num = n + 1;
        }
        let known = match id {
            Id::Name(n) => self.locals.get(n),
            Id::Num(n) => self.local_nums.get(&n),
        }
        .copied();
        let b = match known {
            Some(b) if self.waiting.remove(&b).is_some() => b,
            Some(_) => return Err("unable to create block: name already used".into()),
            None => {
                let b = new_block(self.c, b"");
                self.bind(id, b);
                b
            }
        };
        b.insert_block(self.func, V::NULL);
        if let Id::Name(n) = id {
            b.set_name(n);
        }
        Ok(b)
    }
    /// Gives a result its name; what waited for it uses it.
    fn define(&mut self, id: Id<'a>, v: V) -> R<()> {
        if let Id::Num(n) = id {
            if n < self.next_num {
                return Err(format!("instruction expected to be numbered '%{}' or greater", self.next_num));
            }
            self.next_num = n + 1;
        }
        let known = match id {
            Id::Name(n) => self.locals.get(n),
            Id::Num(n) => self.local_nums.get(&n),
        }
        .copied();
        if let Some(p) = known {
            if self.waiting.remove(&p).is_none() {
                let n = if let Id::Name(n) = id { String::from_utf8_lossy(n).into_owned() } else { String::new() };
                return Err(format!("multiple definition of local value named '{n}'"));
            }
            if p.ty != v.ty {
                return Err(format!("instruction forward referenced with type '{}'", type_name(p.ty)));
            }
            p.replace_all_uses(v);
            p.free();
        }
        self.bind(id, v);
        if let Id::Name(n) = id {
            v.set_name(n);
        }
        Ok(())
    }
    fn block_ref(&mut self) -> R<V> {
        if !self.kw("label") {
            return Err("expected a basic block".into());
        }
        self.ws();
        self.local(self.c.types.label)
    }
    fn comma(&mut self) -> R<()> {
        self.expect(b',')
    }
    fn fast(&mut self) -> u32 {
        const N: [&str; 8] = ["reassoc", "nnan", "ninf", "nsz", "arcp", "contract", "afn", "fast"];
        let mut f = 0;
        while let Some(i) = self.one_of(&N) {
            f |= if i == 7 { fl::FMF } else { 1 << i };
        }
        f
    }
    fn instruction(&mut self, block: V) -> R<()> {
        let id = if self.peek() == b'%' {
            self.at += 1;
            let id = self.name()?;
            self.expect(b'=')?;
            Some(id)
        } else {
            None
        };
        self.ws();
        let start = self.at;
        let mut i = self.operation().map_err(|e| {
            if e.is_empty() {
                self.at = start;
                return "expected instruction opcode".to_string();
            }
            e
        })?;
        // Alignment and attachments.
        while self.eat(b',') {
            if self.peek() == b'!' {
                self.attachment(i)?;
            } else if self.kw("align") {
                i.set_align(self.uint()?);
            } else if self.kw("addrspace") {
                let n = self.paren_uint()?;
                i.ty = self.c.ptr(n as u32);
            } else {
                return Err("expected metadata after comma".into());
            }
        }
        if i.align == 0 {
            // Text may leave alignments out.
            let l = self.m.layout();
            let mut n = 0;
            match i.op {
                op::LOAD => n = l.align(i.ty) as u64,
                op::STORE => n = l.align(i.operand(0).ty) as u64,
                op::ALLOCA => n = l.pref_align(i.elem_ty()) as u64,
                op::ATOMICRMW | op::CMPXCHG => n = l.store_size(i.operand(1).ty),
                _ => {}
            }
            i.set_align(n);
        }
        i.insert_inst(block, V::NULL);
        match id {
            Some(id) if !i.ty.is_void() => self.define(id, i),
            Some(_) => Err("instructions returning void cannot have a name".into()),
            None if !i.ty.is_void() => {
                let n = Id::Num(self.next_num);
                self.define(n, i)
            }
            None => Ok(()),
        }
    }
    fn sync(&mut self, i: &mut V) -> R<()> {
        if self.kw("syncscope") {
            self.expect(b'(')?;
            let s = self.string()?;
            self.expect(b')')?;
            i.scope = crate::api::core::LLVMGetSyncScopeID(self.c, s.as_ptr().cast(), s.len()) as u8;
        }
        i.order = ORDER_NUMBERS[self.one_of(&ORDERS).ok_or("expected ordering on atomic instruction")?];
        Ok(())
    }
    fn operation(&mut self) -> R<V> {
        let c = self.c;
        let void = c.types.void;
        let w = self.word();
        Ok(match w {
            b"ret" => {
                if self.kw("void") {
                    inst(op::RET, void, &[])
                } else {
                    let v = self.typed()?;
                    inst(op::RET, void, &[v])
                }
            }
            b"br" => {
                if self.look() == b"label" {
                    let b = self.block_ref()?;
                    inst(op::BR, void, &[b])
                } else {
                    let v = self.typed()?;
                    self.comma()?;
                    let t = self.block_ref()?;
                    self.comma()?;
                    let f = self.block_ref()?;
                    inst(op::CONDBR, void, &[v, t, f])
                }
            }
            b"switch" => {
                let v = self.typed()?;
                self.comma()?;
                let d = self.block_ref()?;
                self.expect(b'[')?;
                let (mut ops, mut cases) = (vec![v, d], Vec::new());
                while !self.eat(b']') {
                    cases.push(self.typed()?);
                    self.comma()?;
                    ops.push(self.block_ref()?);
                }
                let mut i = inst(op::SWITCH, void, &ops);
                i.x = X::Cases(cases);
                i
            }
            b"indirectbr" => {
                let mut ops = vec![self.typed()?];
                self.comma()?;
                self.expect(b'[')?;
                while !self.eat(b']') {
                    ops.push(self.block_ref()?);
                    self.eat(b',');
                }
                inst(op::INDIRECTBR, void, &ops)
            }
            b"unreachable" => inst(op::UNREACHABLE, void, &[]),
            b"resume" => {
                let v = self.typed()?;
                inst(op::RESUME, void, &[v])
            }
            b"fneg" => {
                let f = self.fast();
                let v = self.typed()?;
                let mut i = inst(op::FNEG, v.ty, &[v]);
                i.flags = f;
                i
            }
            b"icmp" | b"fcmp" => {
                let flags = if w == b"icmp" { self.wrap_flags() } else { self.fast() };
                let p = crate::print::predicate(w == b"icmp", self.word()).ok_or("expected comparison predicate")?;
                let a = self.typed()?;
                self.comma()?;
                let b = self.value(a.ty)?;
                let mut i = inst(if w == b"icmp" { op::ICMP } else { op::FCMP }, a.ty.with_scalar(c.int(1)), &[a, b]);
                i.pred = p;
                i.flags = flags;
                i
            }
            b"phi" => {
                let flags = self.fast();
                let t = self.ty()?;
                let (mut vals, mut blocks) = (Vec::new(), Vec::new());
                while self.peek() == b'[' {
                    self.at += 1;
                    vals.push(self.value(t)?);
                    self.comma()?;
                    self.ws();
                    blocks.push(self.local(c.types.label)?);
                    self.expect(b']')?;
                    // The comma may be that of an attachment.
                    let back = self.at;
                    if !self.eat(b',') || self.peek() != b'[' {
                        self.at = back;
                        break;
                    }
                }
                let mut i = inst(op::PHI, t, &vals);
                i.x = X::Phi(blocks);
                i.flags = flags;
                i
            }
            b"select" => {
                let f = self.fast();
                let x = self.typed()?;
                self.comma()?;
                let a = self.typed()?;
                self.comma()?;
                let b = self.typed()?;
                let mut i = inst(op::SELECT, a.ty, &[x, a, b]);
                i.flags = f;
                i
            }
            b"freeze" => {
                let v = self.typed()?;
                inst(op::FREEZE, v.ty, &[v])
            }
            b"call" => self.call(op::CALL, 0)?,
            b"tail" | b"musttail" | b"notail" => {
                if !self.kw("call") {
                    return Err("expected 'tail call'".into());
                }
                self.call(op::CALL, match w { b"tail" => 1, b"musttail" => 2, _ => 3 })?
            }
            b"invoke" => self.call(op::INVOKE, 0)?,
            b"callbr" => self.call(op::CALLBR, 0)?,
            b"alloca" => {
                let mut flags = 0;
                while let Some(k) = self.one_of(&["inalloca", "swifterror"]) {
                    flags |= [fl::INALLOCA, fl::SWIFTERROR][k];
                }
                let t = self.ty()?;
                let mut n = int(c.int(32), 1);
                let back = self.at;
                if self.eat(b',') && self.at_type() {
                    n = self.typed()?;
                } else {
                    self.at = back;
                }
                let mut i = inst(op::ALLOCA, c.ptr(self.m.layout().alloca_space), &[n]);
                i.x = X::Ty(t);
                i.flags = flags;
                i
            }
            b"load" | b"store" => {
                let atomic = self.kw("atomic");
                let vol = self.kw("volatile");
                let mut i = if w == b"load" {
                    let t = self.ty()?;
                    self.comma()?;
                    let p = self.typed()?;
                    inst(op::LOAD, t, &[p])
                } else {
                    let v = self.typed()?;
                    self.comma()?;
                    let p = self.typed()?;
                    inst(op::STORE, void, &[v, p])
                };
                i.set(fl::VOLATILE, vol);
                if atomic {
                    self.sync(&mut i)?;
                }
                i
            }
            b"fence" => {
                let mut i = inst(op::FENCE, void, &[]);
                self.sync(&mut i)?;
                i
            }
            b"cmpxchg" => {
                let weak = self.kw("weak");
                let vol = self.kw("volatile");
                let p = self.typed()?;
                self.comma()?;
                let a = self.typed()?;
                self.comma()?;
                let b = self.typed()?;
                let mut i = inst(op::CMPXCHG, c.strukt(&[a.ty, c.int(1)], false), &[p, a, b]);
                i.set(fl::WEAK, weak);
                i.set(fl::VOLATILE, vol);
                self.sync(&mut i)?;
                i.order2 = ORDER_NUMBERS[self.one_of(&ORDERS).ok_or("expected ordering on atomic instruction")?];
                i
            }
            b"atomicrmw" => {
                let vol = self.kw("volatile");
                let elementwise = self.kw("elementwise");
                let o = crate::print::rmw_number(self.word()).ok_or("expected binary operation in atomicrmw")?;
                let p = self.typed()?;
                self.comma()?;
                let v = self.typed()?;
                let mut i = inst(op::ATOMICRMW, v.ty, &[p, v]);
                i.pred = o;
                i.set(fl::VOLATILE, vol);
                i.set(fl::ELEMENTWISE, elementwise);
                self.sync(&mut i)?;
                i
            }
            b"getelementptr" => {
                let flags = self.wrap_flags();
                let t = self.ty()?;
                self.comma()?;
                let mut ops = vec![self.typed()?];
                loop {
                    let back = self.at;
                    if !self.eat(b',') || self.peek() == b'!' {
                        self.at = back;
                        break;
                    }
                    ops.push(self.typed()?);
                }
                let mut i = inst(op::GEP, fold::gep_type(ops[0], &ops[1..]), &ops);
                i.x = X::Ty(t);
                i.flags = flags;
                i
            }
            b"va_arg" => {
                let p = self.typed()?;
                self.comma()?;
                let t = self.ty()?;
                inst(op::VAARG, t, &[p])
            }
            b"extractelement" => {
                let v = self.typed()?;
                self.comma()?;
                let i = self.typed()?;
                inst(op::EXTRACTELT, v.ty.scalar(), &[v, i])
            }
            b"insertelement" => {
                let v = self.typed()?;
                self.comma()?;
                let e = self.typed()?;
                self.comma()?;
                let i = self.typed()?;
                inst(op::INSERTELT, v.ty, &[v, e, i])
            }
            b"shufflevector" => {
                let a = self.typed()?;
                self.comma()?;
                let b = self.typed()?;
                self.comma()?;
                let mt = self.ty()?;
                let m = if mt.kind == tk::SVEC {
                    self.word();
                    vec![0; mt.n as usize]
                } else {
                    crate::api::values::shuffle_mask(self.value(mt)?)
                };
                let mut i = inst(op::SHUFFLE, crate::api::values::shuffle_type(a.ty, mt), &[a, b]);
                i.x = X::Mask(m.into());
                i
            }
            b"extractvalue" | b"insertvalue" => {
                let v = self.typed()?;
                self.comma()?;
                let mut ops = vec![v];
                if w == b"insertvalue" {
                    ops.push(self.typed()?);
                    self.comma()?;
                }
                let mut idx = vec![self.uint()? as u32];
                loop {
                    let back = self.at;
                    if !self.eat(b',') || !self.peek().is_ascii_digit() {
                        self.at = back;
                        break;
                    }
                    idx.push(self.uint()? as u32);
                }
                let mut t = v.ty;
                for &n in &idx {
                    if !t.is_agg() || n as u64 >= t.nfields() {
                        return Err("invalid indices for extractvalue".into());
                    }
                    t = t.field(n as u64);
                }
                let extract = w == b"extractvalue";
                let mut i = inst(if extract { op::EXTRACTVALUE } else { op::INSERTVALUE }, if extract { t } else { v.ty }, &ops);
                i.x = X::Idx(idx.into());
                i
            }
            b"landingpad" => {
                let t = self.ty()?;
                let cleanup = self.kw("cleanup");
                let mut ops = Vec::new();
                while self.one_of(&["catch", "filter"]).is_some() {
                    ops.push(self.typed()?);
                }
                let mut i = inst(op::LANDINGPAD, t, &ops);
                i.set(fl::CLEANUP, cleanup);
                i
            }
            b"catchswitch" | b"catchpad" | b"cleanuppad" => {
                let token = c.simple(tk::TOKEN);
                self.kw("within");
                let parent = self.value(token)?;
                self.expect(b'[')?;
                let mut l = Vec::new();
                while !self.eat(b']') {
                    l.push(if w == b"catchswitch" { self.block_ref()? } else { self.typed()? });
                    self.eat(b',');
                }
                if w != b"catchswitch" {
                    l.push(parent);
                    return Ok(inst(if w == b"catchpad" { op::CATCHPAD } else { op::CLEANUPPAD }, token, &l));
                }
                self.kw("unwind");
                let mut ops = vec![parent];
                let to_caller = self.kw("to");
                if to_caller {
                    self.kw("caller");
                } else {
                    ops.push(self.block_ref()?);
                }
                ops.extend(l);
                let mut i = inst(op::CATCHSWITCH, token, &ops);
                i.num = !to_caller as u32;
                i
            }
            b"catchret" => {
                self.kw("from");
                let p = self.value(c.simple(tk::TOKEN))?;
                self.kw("to");
                let b = self.block_ref()?;
                inst(op::CATCHRET, void, &[p, b])
            }
            b"cleanupret" => {
                self.kw("from");
                let p = self.value(c.simple(tk::TOKEN))?;
                self.kw("unwind");
                if self.kw("to") {
                    self.kw("caller");
                    inst(op::CLEANUPRET, void, &[p])
                } else {
                    let b = self.block_ref()?;
                    inst(op::CLEANUPRET, void, &[p, b])
                }
            }
            _ => {
                let Some(o) = op::number(w) else { return Err(String::new()) };
                if op::is_cast(o) {
                    let flags = self.wrap_flags() | self.fast();
                    let v = self.typed()?;
                    if !self.kw("to") {
                        return Err("expected 'to' after cast value".into());
                    }
                    let t = self.ty()?;
                    let mut i = inst(o, t, &[v]);
                    i.flags = flags;
                    i
                } else if op::is_bin(o) {
                    let flags = if op::is_float_bin(o) { self.fast() } else { self.wrap_flags() };
                    let a = self.typed()?;
                    self.comma()?;
                    let b = self.value(a.ty)?;
                    let mut i = inst(o, a.ty, &[a, b]);
                    i.flags = flags;
                    i
                } else {
                    return Err(String::new());
                }
            }
        })
    }
    fn call(&mut self, o: u8, tail: u32) -> R<V> {
        let c = self.c;
        let flags = self.fast();
        let cc = self.cc()?;
        let mut l = AttrList::default();
        while !self.at_type() {
            if self.kw("addrspace") {
                self.paren_uint()?;
                continue;
            }
            self.attribute(&mut l, 0)?;
        }
        let t = self.ty()?;
        let callee = if self.kw("asm") {
            const A: [&str; 4] = ["sideeffect", "alignstack", "inteldialect", "unwind"];
            let mut on = [false; 4];
            while let Some(k) = self.one_of(&A) {
                on[k] = true;
            }
            let text = self.string()?;
            self.comma()?;
            Err((text, self.string()?, on))
        } else {
            Ok(self.value(c.ptr(0))?)
        };
        self.expect(b'(')?;
        let mut args = Vec::new();
        while !self.eat(b')') {
            self.ws();
            if self.s[self.at..].starts_with(b"...") {
                self.at += 3;
                continue;
            }
            let t = self.ty()?;
            if t.kind != tk::METADATA {
                while self.starts_attribute() {
                    self.attribute(&mut l, args.len() as u32 + 1)?;
                }
            }
            args.push(self.value(t)?);
            self.eat(b',');
        }
        let fty = if t.kind == tk::FUNC { t } else { c.func(t, &args.iter().map(|a| a.ty).collect::<Vec<_>>(), false) };
        loop {
            if self.eat(b'#') {
                let n = self.uint()? as u32;
                l.func = self.groups.get(&n).cloned().ok_or("use of undefined attribute group")?;
            } else if self.starts_attribute() {
                self.attribute(&mut l, FN)?;
            } else {
                break;
            }
        }
        let mut bundles = Vec::new();
        if self.peek() == b'[' {
            self.at += 1;
            while !self.eat(b']') {
                let tag = self.string()?;
                self.expect(b'(')?;
                let from = args.len() as u32;
                args.extend(self.elements(b')')?);
                bundles.push((tag.into(), from, args.len() as u32));
                self.eat(b',');
            }
        }
        let mut indirect = 0;
        if o != op::CALL {
            if !self.kw("to") {
                return Err("expected 'to' in invoke".into());
            }
            args.push(self.block_ref()?);
            if o == op::INVOKE {
                if !self.kw("unwind") {
                    return Err("expected 'unwind' in invoke".into());
                }
                args.push(self.block_ref()?);
            } else {
                self.expect(b'[')?;
                while !self.eat(b']') {
                    args.push(self.block_ref()?);
                    indirect += 1;
                    self.eat(b',');
                }
            }
        }
        let callee = callee.unwrap_or_else(|(text, k, on)| crate::api::values::inline_asm(fty, &text, &k, on[0], on[1], on[2], on[3]));
        args.push(callee);
        let mut i = inst(o, fty.ret(), &args);
        i.flags = flags | tail << fl::TAIL_SHIFT;
        i.x = X::Call(Box::new(Call { fty: Some(fty), attrs: l, cc, bundles, indirect }));
        Ok(i)
    }
    fn starts_attribute(&mut self) -> bool {
        if self.peek() == b'"' {
            return true;
        }
        let w = self.look();
        !w.is_empty() && (w == b"nocapture" || attrs::kind_id(w) != 0)
    }
}
