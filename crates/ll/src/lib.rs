//! Reader of LLVM's text form (.ll, LLVM 23).
//!
//! Three passes. The first finds where each top-level thing starts and gives symbols their numbers; types, attribute
//! groups and metadata are then read when something needs them. The second reads what is known of each symbol, and the
//! third initializers and function bodies, which can by then refer to anything.
mod body;
mod lex;
mod num;
mod value;

use lex::{K, Lex, Names, find, key, unescape};
use zeus_ir::lower::{self, Attrs, Cst, Data, IntrinKind, MdOp, SigBuilder, TbaaReader};
use zeus_ir::*;

/// Reads a module. Errors start with the line they are about.
pub fn read(text: &[u8]) -> Result<Module, String> {
    if text.len() >= u32::MAX as usize {
        return Err("text of 4 GB or more".into());
    }
    let mut r = Reader::new(text);
    match r.module() {
        Ok(()) => Ok(r.m),
        Err(e) => {
            let at = r.l.start.min(text.len());
            let line = 1 + text[..at].iter().filter(|&&b| b == b'\n').count();
            Err(format!("line {line}: {}", e.0))
        }
    }
}

/// Small, so that results stay in registers.
struct Error(Box<String>);
type R<T = ()> = Result<T, Error>;

impl From<String> for Error {
    fn from(s: String) -> Error {
        Error(Box::new(s))
    }
}
impl From<&str> for Error {
    fn from(s: &str) -> Error {
        Error(Box::new(s.into()))
    }
}

/// Defines each keyword as its [`key`].
macro_rules! words {
    ($($n:ident $s:literal),* $(,)?) => { $(const $n: u64 = key($s.as_bytes());)* };
}
use words;

words! {
    TYPE "type", OPAQUE "opaque", SOURCE_FILENAME "source_filename", TARGET "target", DATALAYOUT "datalayout",
    TRIPLE "triple", MODULE "module", ASM "asm", DEFINE "define", DECLARE "declare", ATTRIBUTES "attributes", COMDAT "comdat",
    USELISTORDER "uselistorder", USELISTORDER_BB "uselistorder_bb", ANY "any", EXACTMATCH "exactmatch", LARGEST "largest",
    NODEDUPLICATE "nodeduplicate", SAMESIZE "samesize", PREFIX "prefix", PROLOGUE "prologue", PERSONALITY "personality",
    PRIVATE "private", INTERNAL "internal", AVAILABLE_EXTERNALLY "available_externally", LINKONCE "linkonce", WEAK "weak",
    COMMON "common", APPENDING "appending", EXTERN_WEAK "extern_weak", LINKONCE_ODR "linkonce_odr", WEAK_ODR "weak_odr",
    EXTERNAL "external", DSO_LOCAL "dso_local", DSO_PREEMPTABLE "dso_preemptable", DEFAULT "default", HIDDEN "hidden",
    PROTECTED "protected", DLLIMPORT "dllimport", DLLEXPORT "dllexport", THREAD_LOCAL "thread_local",
    LOCALDYNAMIC "localdynamic", INITIALEXEC "initialexec", LOCALEXEC "localexec", UNNAMED_ADDR "unnamed_addr",
    LOCAL_UNNAMED_ADDR "local_unnamed_addr", ADDRSPACE "addrspace", EXTERNALLY_INITIALIZED "externally_initialized",
    GLOBAL "global", CONSTANT "constant", ALIAS "alias", IFUNC "ifunc", SECTION "section", PARTITION "partition", ALIGN "align",
    CODE_MODEL "code_model", GC "gc", DISTINCT "distinct", NULL "null",
    CCC "ccc", FASTCC "fastcc", COLDCC "coldcc", TAILCC "tailcc", PRESERVE_MOSTCC "preserve_mostcc", PRESERVE_NONECC "preserve_nonecc",
    X86_REGCALLCC "x86_regcallcc",
    PRESERVE_ALLCC "preserve_allcc", WIN64CC "win64cc", X86_64_SYSVCC "x86_64_sysvcc", CC "cc",
}

/// What a name after `@` stands for.
#[derive(Copy, Clone)]
enum Glob {
    Sym(Sym),
    /// `None`: unknown, refused if used.
    Intrin(Option<IntrinKind>),
    /// llvm.global_ctors and the like.
    Special,
}

/// A top-level statement about a global name, by position.
#[derive(Copy, Clone)]
struct Stmt {
    /// Just after `define`, `declare` or `@name =`.
    at: u32,
    name: (u32, u32),
    kind: StmtKind,
}
#[derive(Copy, Clone, PartialEq)]
enum StmtKind {
    Global,
    Declare,
    /// Body: just after its opening brace, and where its closing one was found.
    Define { body: u32, end: u32 },
}

/// A type definition: where it is, then what it is.
#[derive(Copy, Clone)]
enum TypeSlot {
    At(u32),
    Busy,
    Done(Ty),
}

struct Reader<'a> {
    l: Lex<'a>,
    m: Module,
    type_names: Names,
    type_slots: Vec<TypeSlot>,
    glob_names: Names,
    globs: Vec<Glob>,
    stmts: Vec<Stmt>,
    comdat_names: Names,
    /// Attribute groups by number: position, then content.
    groups: Vec<(u32, Option<Box<Attrs>>)>,
    /// Position of each metadata node, 0 when it is not there.
    md: Vec<u32>,
    module_flags: u32,
    sigs: SigBuilder,
    tbaa: TbaaReader,
    /// Block addresses met: they get their block at the end. A placeholder is an index in there.
    block_refs: Vec<BlockRef>,
    /// Label of every block, function after function, when some block has its address taken.
    labels: Vec<(u32, u32, Block)>,
    /// Part of `labels` of each function.
    label_range: Vec<(u32, u32)>,
    b: body::State,
}

struct BlockRef {
    func: Sym,
    name: (u32, u32),
    /// Where it was, for an error.
    at: u32,
}

/// The beginning of a function: what `define` and `declare` share.
struct Head {
    sym: Symbol,
    sig: SigId,
    attrs: Attrs,
    personality: Option<Sym>,
    prof: u32,
}

const NONE: u32 = u32::MAX;

impl<'a> Reader<'a> {
    fn new(s: &'a [u8]) -> Reader<'a> {
        Reader {
            l: Lex::new(s, 0),
            m: Module::default(),
            type_names: Names::new(),
            type_slots: Vec::new(),
            glob_names: Names::new(),
            globs: Vec::new(),
            stmts: Vec::new(),
            comdat_names: Names::new(),
            groups: Vec::new(),
            md: Vec::new(),
            module_flags: 0,
            sigs: SigBuilder::default(),
            tbaa: TbaaReader::default(),
            block_refs: Vec::new(),
            labels: Vec::new(),
            label_range: Vec::new(),
            b: body::State::new(),
        }
    }

    // ---- tokens ----

    #[inline]
    fn next(&mut self) {
        self.l.next();
    }
    /// The current token becomes the first one at or after `at`.
    fn goto(&mut self, at: usize) {
        self.l.at = at;
        self.l.next();
    }
    #[inline]
    fn is(&self, p: u8) -> bool {
        self.l.p == p
    }
    #[inline]
    fn eat(&mut self, p: u8) -> bool {
        let yes = self.l.p == p;
        if yes {
            self.next();
        }
        yes
    }
    #[inline]
    fn expect(&mut self, p: u8) -> R {
        if self.eat(p) { Ok(()) } else { self.unexpected(&format!("'{}'", p as char)) }
    }
    #[cold]
    fn unexpected<T>(&self, want: &str) -> R<T> {
        let got = String::from_utf8_lossy(&self.l.s[self.l.a..self.l.b.min(self.l.a + 60)]);
        Err(match self.l.k {
            K::Eof => format!("expected {want}, found the end of the text"),
            _ => format!("expected {want}, found '{got}'"),
        }
        .into())
    }
    /// [`key`] of the current word, 0 when it is not one.
    #[inline]
    fn word(&self) -> u64 {
        if self.l.k == K::Word { self.l.key() } else { 0 }
    }
    #[inline]
    fn eat_word(&mut self, w: u64) -> bool {
        let yes = self.word() == w;
        if yes {
            self.next();
        }
        yes
    }
    fn expect_word(&mut self, w: u64, name: &str) -> R {
        if self.eat_word(w) { Ok(()) } else { self.unexpected(name) }
    }
    fn show(&self, r: (u32, u32)) -> String {
        String::from_utf8_lossy(&self.l.s[r.0 as usize..r.1 as usize]).into_owned()
    }
    fn range(&self) -> (u32, u32) {
        (self.l.a as u32, self.l.b as u32)
    }
    /// A plain number.
    fn number(&mut self) -> R<u64> {
        match num::int(self.l.text(), 64) {
            Some(n) if self.l.k == K::Num => {
                self.next();
                Ok(n as u64)
            }
            _ => self.unexpected("a number"),
        }
    }
    fn string(&mut self) -> R<Vec<u8>> {
        if self.l.k != K::Str {
            return self.unexpected("a string");
        }
        let mut out = Vec::new();
        unescape(self.l.text(), &mut out);
        self.next();
        Ok(out)
    }
    /// Skips a bracketed group, starting on its opening bracket.
    fn skip_group(&mut self) -> R {
        let mut depth = 0;
        loop {
            match self.l.p {
                b'(' | b'[' | b'{' | b'<' => depth += 1,
                b')' | b']' | b'}' | b'>' => depth -= 1,
                _ if self.l.k == K::Eof => return self.unexpected("a closing bracket"),
                _ => {}
            }
            self.next();
            if depth == 0 {
                return Ok(());
            }
        }
    }
    /// Skips what follows an attribute name: `(...)` if there is something.
    fn skip_args(&mut self) -> R {
        if self.is(b'(') { self.skip_group() } else { Ok(()) }
    }
    /// Skips a metadata value: `!1`, `!{...}`, `!DILocation(...)`, `!"..."`, `distinct !...`
    fn skip_md(&mut self) -> R {
        self.eat_word(DISTINCT);
        match self.l.k {
            K::MetaNum => self.next(),
            K::MetaName => {
                self.next();
                self.skip_args()?;
            }
            _ if self.is(b'!') => {
                self.next();
                if self.l.k == K::Str {
                    self.next();
                } else {
                    self.skip_group()?;
                }
            }
            _ => return self.unexpected("metadata"),
        }
        Ok(())
    }

    // ---- the first pass ----

    fn index(&mut self) -> R {
        let s = self.l.s;
        loop {
            match self.l.k {
                K::Eof => return Ok(()),
                K::Local => {
                    let r = self.range();
                    self.next();
                    self.expect(b'=')?;
                    self.expect_word(TYPE, "'type'")?;
                    let slot = self.type_names.get(s, r.0 as usize, r.1 as usize);
                    if *slot != NONE {
                        return Err(format!("type %{} defined twice", self.show(r)).into());
                    }
                    *slot = self.type_slots.len() as u32;
                    self.type_slots.push(TypeSlot::At(self.l.start as u32));
                    if self.is(b'{') || self.is(b'<') || self.is(b'[') {
                        self.skip_group()?;
                    } else {
                        self.next();
                        self.skip_args()?;
                    }
                }
                K::Global => {
                    let name = self.range();
                    self.next();
                    self.expect(b'=')?;
                    self.stmt(name, self.l.start as u32, StmtKind::Global)?;
                    self.skip_statement();
                }
                K::Comdat => {
                    let (a, b) = (self.l.a, self.l.b);
                    self.next();
                    self.expect(b'=')?;
                    self.expect_word(COMDAT, "'comdat'")?;
                    let kind = match self.word() {
                        ANY => ComdatKind::Any,
                        EXACTMATCH => ComdatKind::ExactMatch,
                        LARGEST => ComdatKind::Largest,
                        NODEDUPLICATE => ComdatKind::NoDeduplicate,
                        SAMESIZE => ComdatKind::SameSize,
                        _ => return self.unexpected("a kind of comdat"),
                    };
                    self.next();
                    let name = self.name((a as u32, b as u32));
                    self.m.ctx.comdats.push((name, kind));
                    *self.comdat_names.get(s, a, b) = self.m.ctx.comdats.len() as u32;
                }
                K::MetaNum => {
                    let n = num::int(self.l.text(), 32).unwrap_or(0) as usize;
                    self.next();
                    self.expect(b'=')?;
                    if n > s.len() {
                        return Err("absurd metadata number".into());
                    }
                    if n >= self.md.len() {
                        self.md.resize((n + 1).max(2 * self.md.len()), 0);
                    }
                    self.md[n] = self.l.start as u32;
                    self.skip_md_line()?;
                }
                K::MetaName => {
                    let flags = self.l.text() == b"llvm.module.flags";
                    self.next();
                    self.expect(b'=')?;
                    if flags {
                        self.module_flags = self.l.start as u32;
                    }
                    self.skip_md_line()?;
                }
                K::Word => match self.l.key() {
                    DEFINE => {
                        let at = self.l.at as u32;
                        while self.l.k != K::Global {
                            if self.l.k == K::Eof {
                                return self.unexpected("a function name");
                            }
                            self.next();
                        }
                        let name = self.range();
                        self.next();
                        self.skip_args()?;
                        while !self.is(b'{') {
                            match self.word() {
                                PREFIX | PROLOGUE => {
                                    self.next();
                                    // A type, then a value.
                                    for _ in 0..2 {
                                        if self.is(b'{') || self.is(b'<') || self.is(b'[') {
                                            self.skip_group()?;
                                        } else {
                                            self.next();
                                            self.skip_args()?;
                                        }
                                    }
                                }
                                _ if self.is(b'(') => self.skip_group()?,
                                _ if self.l.k == K::Eof => return self.unexpected("a function body"),
                                _ => self.next(),
                            }
                        }
                        let body = self.l.at;
                        let end = self.body_end(body)?;
                        self.stmt(name, at, StmtKind::Define { body: body as u32, end: end as u32 })?;
                        self.goto(end + 1);
                    }
                    DECLARE => {
                        let at = self.l.at as u32;
                        while self.l.k != K::Global {
                            if self.l.k == K::Eof {
                                return self.unexpected("a function name");
                            }
                            self.next();
                        }
                        self.stmt(self.range(), at, StmtKind::Declare)?;
                        self.skip_statement();
                    }
                    ATTRIBUTES => {
                        self.next();
                        if self.l.k != K::AttrNum {
                            return self.unexpected("'#'");
                        }
                        let n = num::int(self.l.text(), 24).unwrap_or(0) as usize;
                        self.next();
                        self.expect(b'=')?;
                        if n >= self.groups.len() {
                            self.groups.resize_with(n + 1, || (0, None));
                        }
                        self.groups[n].0 = self.l.start as u32;
                        self.skip_group()?;
                    }
                    SOURCE_FILENAME => {
                        self.next();
                        self.expect(b'=')?;
                        let n = self.string()?;
                        self.m.ctx.source_name = self.m.ctx.str(&n);
                    }
                    TARGET => {
                        self.next();
                        let what = self.word();
                        self.next();
                        self.expect(b'=')?;
                        let v = self.string()?;
                        match what {
                            TRIPLE => self.m.ctx.triple = self.m.ctx.str(&v),
                            DATALAYOUT => {
                                // The sizes of types are built in: only the usual 64-bit little-endian ones.
                                if v.split(|&b| b == b'-').any(|p| p == b"E" || p.starts_with(b"p:32")) {
                                    return Err(format!(
                                        "data layout \"{}\" is not supported",
                                        String::from_utf8_lossy(&v)
                                    )
                                    .into());
                                }
                            }
                            _ => return self.unexpected("'triple' or 'datalayout'"),
                        }
                    }
                    MODULE => {
                        self.next();
                        self.expect_word(ASM, "'asm'")?;
                        // `(target_features: "...")`: what the assembler accepts, and we accept everything.
                        self.skip_args()?;
                        loop {
                            let v = self.string()?;
                            self.m.ctx.module_asm.extend_from_slice(&v);
                            self.m.ctx.module_asm.push(b'\n');
                            if self.l.k != K::Str {
                                break;
                            }
                        }
                    }
                    USELISTORDER | USELISTORDER_BB => self.skip_statement(),
                    _ => return self.unexpected("a top-level entity"),
                },
                // `^0 = module: ...`: ThinLTO's summary.
                K::Punct if self.is(b'^') => self.skip_statement(),
                _ => return self.unexpected("a top-level entity"),
            }
        }
    }
    /// A metadata node ends its line, except in text written by hand.
    fn skip_md_line(&mut self) -> R {
        let s = self.l.s;
        let e = find(s, self.l.start, b'\n');
        if matches!(s[self.l.start..e].trim_ascii_end().last(), Some(b'}' | b')')) {
            self.goto(e);
            return Ok(());
        }
        self.skip_md()
    }
    /// To the end of the line, and of the next ones while they look like the same statement.
    fn skip_statement(&mut self) {
        let s = self.l.s;
        let mut e = self.l.at;
        loop {
            e = find(s, e, b'\n');
            match s.get(e + 1) {
                Some(b' ' | b'\t' | b']' | b'}' | b')' | b'>') => e += 1,
                _ => break,
            }
        }
        self.goto(e);
    }
    /// The closing brace of a function whose body starts at `at`.
    fn body_end(&mut self, at: usize) -> R<usize> {
        let s = self.l.s;
        let mut e = find(s, at, b'\n');
        if s[at..e].iter().all(|b| b.is_ascii_whitespace()) || s[at..e].trim_ascii_start().starts_with(b";") {
            while e < s.len() {
                if s.get(e + 1) == Some(&b'}') {
                    return Ok(e + 1);
                }
                e = find(s, e + 1, b'\n');
            }
            return Err("function without a closing brace at the start of a line".into());
        }
        // Written on one line.
        let mut depth = 1;
        self.goto(at);
        loop {
            match self.l.p {
                b'{' => depth += 1,
                b'}' => depth -= 1,
                _ if self.l.k == K::Eof => return self.unexpected("'}'"),
                _ => {}
            }
            if depth == 0 {
                return Ok(self.l.a);
            }
            self.next();
        }
    }
    fn stmt(&mut self, name: (u32, u32), at: u32, kind: StmtKind) -> R {
        let slot = self.glob_names.get(self.l.s, name.0 as usize, name.1 as usize);
        if *slot != NONE {
            return Err(format!("@{} defined twice", self.show(name)).into());
        }
        *slot = self.stmts.len() as u32;
        self.stmts.push(Stmt { at, name, kind });
        Ok(())
    }

    // ---- symbols ----

    fn module(&mut self) -> R {
        self.index()?;
        let stmts = std::mem::take(&mut self.stmts);
        // Numbers first: what comes next refers to any of them.
        let mut next = 0;
        for st in &stmts {
            let text = &self.l.s[st.name.0 as usize..st.name.1 as usize];
            let g = if text.starts_with(b"llvm.") && st.kind != StmtKind::Global {
                Glob::Intrin(lower::intrinsic_kind(text))
            } else if text.starts_with(b"llvm.") && is_special(text) {
                Glob::Special
            } else {
                next += 1;
                Glob::Sym(Sym(next - 1))
            };
            self.globs.push(g);
        }
        let mut inits: Vec<(Sym, u32, Ty)> = Vec::new();
        for (st, g) in stmts.iter().zip(self.globs.clone()) {
            let Glob::Sym(id) = g else {
                if let (Glob::Intrin(_), StmtKind::Define { .. }) = (g, st.kind) {
                    return Err(format!("definition of the intrinsic {}", self.show(st.name)).into());
                }
                continue;
            };
            self.goto(st.at as usize);
            let sym = if st.kind == StmtKind::Global {
                self.global(id, st.name, &mut inits)?
            } else {
                let h = self.head(false, st.kind == StmtKind::Declare)?;
                let body = (st.kind != StmtKind::Declare).then(|| {
                    self.m.funcs.push(Func::new(&self.m.ctx, id, h.sig));
                    self.m.funcs.len() as u32 - 1
                });
                if let (Some(why), Some(_)) = (h.attrs.refused, body) {
                    return Err(format!("function {}: {why} is not supported", self.show(st.name)).into());
                }
                Symbol { kind: SymKind::Func { sig: h.sig, body, attrs: h.attrs.f }, ..h.sym }
            };
            let got = self.m.ctx.add_sym(sym);
            debug_assert_eq!(got, id);
        }
        for (st, g) in stmts.iter().zip(self.globs.clone()) {
            if matches!(g, Glob::Special) {
                self.goto(st.at as usize);
                self.special(st.name)?;
            }
        }
        for (sym, at, ty) in inits {
            self.goto(at as usize);
            self.init(sym, ty)?;
        }
        self.flags()?;
        for st in &stmts {
            if let StmtKind::Define { body, end } = st.kind {
                self.function(st.at, body, end)?;
            }
        }
        self.resolve_blocks()?;
        lower::finish(&mut self.m)?;
        Ok(())
    }

    /// A name in the string table: unescaped, without the `\01` that only LLVM cares about.
    fn name(&mut self, r: (u32, u32)) -> Str {
        let text = &self.l.s[r.0 as usize..r.1 as usize];
        if self.numbered(r) {
            // `@0` has no name: give it one nobody else has.
            return self.m.ctx.str(format!("__unnamed_{}", String::from_utf8_lossy(text)).as_bytes());
        }
        if !text.contains(&b'\\') {
            return self.m.ctx.str(text);
        }
        let mut n = Vec::new();
        unescape(text, &mut n);
        self.m.ctx.str(n.strip_prefix(b"\x01").unwrap_or(&n))
    }
    /// Is this name just a number (without quotes)?
    #[inline]
    fn numbered(&self, r: (u32, u32)) -> bool {
        let a = r.0 as usize;
        r.0 < r.1 && self.l.s[a].is_ascii_digit() && (a == 0 || self.l.s[a - 1] != b'"')
    }
    /// What the current `@name` is.
    fn glob(&mut self) -> R<Glob> {
        let slot = self.glob_names.get(self.l.s, self.l.a, self.l.b);
        let i = *slot;
        if i == NONE {
            // Intrinsics need no declaration.
            if self.l.text().starts_with(b"llvm.") {
                *slot = self.globs.len() as u32;
                let g = Glob::Intrin(lower::intrinsic_kind(self.l.text()));
                self.globs.push(g);
                return Ok(g);
            }
            return Err(format!("undefined name @{}", self.show(self.range())).into());
        }
        Ok(self.globs[i as usize])
    }
    /// The symbol of the current `@name`, which becomes the previous token.
    fn sym(&mut self) -> R<Sym> {
        if self.l.k != K::Global {
            return self.unexpected("a global name");
        }
        let Glob::Sym(s) = self.glob()? else {
            return Err(format!("address of the intrinsic {}", self.show(self.range())).into());
        };
        self.next();
        Ok(s)
    }

    /// Linkage, visibility and the like, in front of a symbol. True if the text says `external` or `extern_weak`.
    fn linkage(&mut self, s: &mut Symbol) -> bool {
        let mut external = false;
        loop {
            match self.word() {
                PRIVATE => s.linkage = Linkage::Private,
                INTERNAL => s.linkage = Linkage::Internal,
                AVAILABLE_EXTERNALLY => s.linkage = Linkage::AvailableExternally,
                LINKONCE => s.linkage = Linkage::LinkOnce,
                LINKONCE_ODR => s.linkage = Linkage::LinkOnceOdr,
                WEAK => s.linkage = Linkage::Weak,
                WEAK_ODR => s.linkage = Linkage::WeakOdr,
                COMMON => s.linkage = Linkage::Common,
                APPENDING => s.linkage = Linkage::Appending,
                EXTERN_WEAK => (s.linkage, external) = (Linkage::ExternWeak, true),
                EXTERNAL => external = true,
                DSO_LOCAL => s.dso_local = true,
                HIDDEN => s.visibility = Visibility::Hidden,
                PROTECTED => s.visibility = Visibility::Protected,
                DSO_PREEMPTABLE | DEFAULT | DLLIMPORT | DLLEXPORT => {}
                _ => break,
            }
            self.next();
        }
        // LLVM leaves out what goes without saying.
        s.dso_local |= s.linkage.is_local() || s.visibility != Visibility::Default && s.linkage != Linkage::ExternWeak;
        external
    }
    /// `comdat` or `comdat($name)`, on the word itself.
    fn comdat(&mut self, own: (u32, u32)) -> R<u32> {
        self.next();
        let mut r = own;
        if self.eat(b'(') {
            r = self.range();
            self.next();
            self.expect(b')')?;
        }
        match *self.comdat_names.get(self.l.s, r.0 as usize, r.1 as usize) {
            NONE => Err(format!("undefined comdat ${}", self.show(r)).into()),
            c => Ok(c),
        }
    }
    /// The number after `align`, as a log2.
    fn align(&mut self) -> R<u8> {
        let paren = self.eat(b'(');
        self.eat(b'=');
        let n = self.number()?;
        if paren {
            self.expect(b')')?;
        }
        if !n.is_power_of_two() || n > 1 << 32 {
            return Err("alignment that is not a power of two".into());
        }
        Ok(n.trailing_zeros() as u8)
    }

    /// A variable, an alias or an ifunc, from what follows `@name =`. Initializers wait in `inits`.
    fn global(&mut self, id: Sym, name: (u32, u32), inits: &mut Vec<(Sym, u32, Ty)>) -> R<Symbol> {
        let kind = SymKind::Data { size: 0, init: Init::Extern, constant: false };
        let mut s = Symbol::new(self.name(name), kind);
        let external = self.linkage(&mut s);
        let mut constant = None;
        while constant.is_none() {
            let w = self.word();
            if w == 0 {
                return self.unexpected("'global' or 'constant'");
            }
            self.next();
            match w {
                THREAD_LOCAL => {
                    s.tls = Tls::GeneralDynamic;
                    if self.eat(b'(') {
                        s.tls = match self.word() {
                            LOCALDYNAMIC => Tls::LocalDynamic,
                            INITIALEXEC => Tls::InitialExec,
                            LOCALEXEC => Tls::LocalExec,
                            _ => return self.unexpected("a TLS model"),
                        };
                        self.next();
                        self.expect(b')')?;
                    }
                }
                UNNAMED_ADDR => s.unnamed_addr = true,
                LOCAL_UNNAMED_ADDR => {}
                EXTERNALLY_INITIALIZED => return Err("externally_initialized is not supported".into()),
                ADDRSPACE => self.address_space()?,
                GLOBAL => constant = Some(false),
                CONSTANT => constant = Some(true),
                ALIAS | IFUNC => {
                    self.ty()?;
                    self.expect(b',')?;
                    let c = if matches!(self.l.k, K::Global) || self.word() != value::PTR {
                        self.cst(Ty::PTR)?
                    } else {
                        self.next();
                        self.cst(Ty::PTR)?
                    };
                    s.kind = match c {
                        Cst::Addr { plus: Some(target), minus: None, off: 0 } if w == IFUNC => {
                            SymKind::IFunc { resolver: target }
                        }
                        Cst::Addr { plus: Some(target), minus: None, off } if w == ALIAS => {
                            SymKind::Alias { target, offset: off }
                        }
                        _ => return Err("alias of something else than a symbol".into()),
                    };
                    while self.eat(b',') {
                        self.expect_word(PARTITION, "'partition'")?;
                        self.string()?;
                    }
                    return Ok(s);
                }
                _ => return Err("unknown keyword before a global variable".into()),
            }
        }
        let ty = self.ty()?;
        let types = &self.m.ctx.types;
        s.align = types.align(ty).trailing_zeros() as u8;
        let size = types.size(ty);
        s.kind =
            SymKind::Data { size, init: if external { Init::Extern } else { Init::Zero }, constant: constant.unwrap() };
        if !external {
            inits.push((id, self.l.start as u32, ty));
            self.skip_value()?;
        }
        while self.eat(b',') {
            match self.word() {
                SECTION => {
                    self.next();
                    let v = self.string()?;
                    s.section = self.m.ctx.str(&v);
                }
                COMDAT => s.comdat = self.comdat(name)?,
                ALIGN => {
                    self.next();
                    s.align = self.align()?;
                }
                PARTITION | CODE_MODEL => {
                    self.next();
                    self.string()?;
                }
                _ if self.l.k == K::MetaName => {
                    if matches!(self.l.text(), b"associated" | b"exclude") {
                        return Err(format!("!{} on a variable is not supported", self.show(self.range())).into());
                    }
                    self.next();
                    self.skip_md()?;
                }
                // no_sanitize_address and the like
                _ if self.l.k == K::Word => self.next(),
                _ => return self.unexpected("a property of a variable"),
            }
        }
        Ok(s)
    }
    /// Steps over a constant, on its first token.
    fn skip_value(&mut self) -> R {
        if self.is(b'{') || self.is(b'<') || self.is(b'[') {
            return self.skip_group();
        }
        let word = matches!(self.l.k, K::Word | K::Num);
        self.next();
        // `blockaddress(...)`, `getelementptr inbounds (...)`, `dso_local_equivalent @f`, `+nan(0x1)`
        while word && self.l.k == K::Word {
            self.next();
        }
        if word && self.l.k == K::Global {
            self.next();
        }
        // `inrange(-16, 8) (...)` has two of them.
        while self.is(b'(') {
            self.skip_group()?;
        }
        Ok(())
    }

    /// The beginning of a function, from its linkage to its body. With `names`, parameters are declared to the body.
    /// A declaration (`declare`) ends with its line.
    fn head(&mut self, names: bool, declare: bool) -> R<Head> {
        let mut s = Symbol::new(Str::default(), SymKind::Alias { target: Sym(0), offset: 0 });
        while self.l.k == K::MetaName {
            self.next();
            self.skip_md()?;
        }
        self.linkage(&mut s);
        let cc = self.cc()?;
        let mut ret_attr = Attrs::default();
        self.param_attrs(&mut ret_attr)?;
        let ret = self.ty()?;
        if self.l.k != K::Global {
            return self.unexpected("a function name");
        }
        let name = self.range();
        if !names {
            s.name = self.name(name);
        }
        self.next();
        self.sigs.clear();
        (self.sigs.ret, self.sigs.cc, self.sigs.ret_attr) = (ret, cc, ret_attr.p);
        self.expect(b'(')?;
        let mut a = Attrs { refused: ret_attr.refused, ..Attrs::default() };
        while !self.eat(b')') {
            if self.l.k == K::Dots {
                self.next();
                self.sigs.vararg = true;
                continue;
            }
            let t = self.ty()?;
            let mut p = Attrs::default();
            self.param_attrs(&mut p)?;
            a.refused = a.refused.or(p.refused);
            let i = self.sigs.params.len() as u32;
            self.sigs.params.push(t);
            self.sigs.attrs.push(p.p);
            let named = self.l.k == K::Local;
            if names {
                self.declare_param(i, named)?;
            }
            if named {
                self.next();
            }
            if !self.is(b')') {
                self.expect(b',')?;
            }
        }
        let sig = self.sigs.intern(&mut self.m.ctx);
        let mut h = Head { sym: s, sig, attrs: a, personality: None, prof: NONE };
        while !(declare && self.l.new_line()) {
            match self.word() {
                UNNAMED_ADDR => h.sym.unnamed_addr = true,
                LOCAL_UNNAMED_ADDR => {}
                ADDRSPACE => {
                    self.next();
                    self.address_space()?;
                    continue;
                }
                SECTION => {
                    self.next();
                    let v = self.string()?;
                    h.sym.section = self.m.ctx.str(&v);
                    continue;
                }
                PARTITION => {
                    self.next();
                    self.string()?;
                    continue;
                }
                COMDAT => {
                    h.sym.comdat = self.comdat(name)?;
                    continue;
                }
                ALIGN => {
                    self.next();
                    h.sym.align = self.align()?;
                    continue;
                }
                GC => return Err("functions with a garbage collector are not supported".into()),
                PROLOGUE => return Err("prologue data is not supported".into()),
                PREFIX => {
                    self.next();
                    let ty = self.ty()?;
                    h.sym.prefix = self.prefix(ty)?;
                    continue;
                }
                PERSONALITY => {
                    self.next();
                    self.ty()?;
                    h.personality = Some(self.sym()?);
                    continue;
                }
                0 if self.l.k == K::MetaName => {
                    let prof = self.l.text() == b"prof";
                    self.next();
                    if prof && self.l.k == K::MetaNum {
                        h.prof = num::int(self.l.text(), 32).unwrap_or(NONE as u128) as u32;
                    }
                    self.skip_md()?;
                    continue;
                }
                _ => {
                    let at = self.l.a;
                    self.fn_attrs(&mut h.attrs, declare)?;
                    if self.l.a == at {
                        break;
                    }
                    continue;
                }
            }
            self.next();
        }
        h.attrs.f |= FnAttr(ret_attr.f.0 & FnAttr::ALLOC.0);
        h.sym.feat = h.attrs.feat;
        Ok(h)
    }
    fn cc(&mut self) -> R<CallConv> {
        let cc = match self.word() {
            CCC | X86_64_SYSVCC => CallConv::C,
            FASTCC => CallConv::Fast,
            COLDCC => CallConv::Cold,
            TAILCC => CallConv::Tail,
            PRESERVE_MOSTCC => CallConv::PreserveMost,
            PRESERVE_ALLCC => CallConv::PreserveAll,
            WIN64CC => CallConv::Win64,
            PRESERVE_NONECC => CallConv::PreserveNone,
            X86_REGCALLCC => CallConv::RegCall,
            CC => {
                self.next();
                return Ok(match self.number()? {
                    0 | 78 => CallConv::C,
                    8 => CallConv::Fast,
                    9 => CallConv::Cold,
                    14 => CallConv::PreserveMost,
                    15 => CallConv::PreserveAll,
                    18 => CallConv::Tail,
                    21 => CallConv::PreserveNone,
                    79 => CallConv::Win64,
                    92 => CallConv::RegCall,
                    _ => CallConv::Other,
                });
            }
            // swiftcc, x86_vectorcallcc, ghccc...
            0 => return Ok(CallConv::C),
            _ if self.l.text().ends_with(b"cc") => CallConv::Other,
            _ => return Ok(CallConv::C),
        };
        self.next();
        Ok(cc)
    }
    fn prefix(&mut self, ty: Ty) -> R<Str> {
        let ctx = &mut self.m.ctx;
        let d = Data::begin(ctx, ctx.types.size(ty))?;
        let (start, relocs) = (ctx.data.len() - ctx.types.size(ty) as usize, ctx.relocs.len());
        self.init_part(&d, Sym(NONE), 0, ty)?;
        let ctx = &mut self.m.ctx;
        if ctx.relocs.len() > relocs {
            return Err("address in prefix data".into());
        }
        let bytes = ctx.data.split_off(start);
        Ok(ctx.str(&bytes))
    }

    /// The initializer of a variable.
    fn init(&mut self, sym: Sym, ty: Ty) -> R {
        let ctx = &mut self.m.ctx;
        let d = Data::begin(ctx, ctx.types.size(ty))?;
        self.init_part(&d, sym, 0, ty)?;
        let init = d.end(&mut self.m.ctx);
        if let SymKind::Data { init: i, .. } = &mut self.m.ctx.syms[sym.0 as usize].kind {
            *i = init;
        }
        Ok(())
    }
    /// llvm.global_ctors, llvm.global_dtors, llvm.used, llvm.compiler.used. Others in this family only talk to LLVM.
    fn special(&mut self, name: (u32, u32)) -> R {
        let name = self.show(name);
        let used = name.ends_with("used");
        if !used && !name.starts_with("llvm.global_") || name == "llvm.global.annotations" {
            return Ok(());
        }
        while self.word() != GLOBAL && self.word() != CONSTANT {
            if self.l.k == K::Eof {
                return self.unexpected("'global'");
            }
            self.next();
        }
        self.next();
        self.ty()?;
        if !self.eat(b'[') {
            return Ok(());
        }
        while !self.eat(b']') {
            self.ty()?;
            if used {
                if let Cst::Addr { plus: Some(s), .. } = self.cst(Ty::PTR)? {
                    self.m.ctx.syms[s.0 as usize].used = true;
                }
            } else {
                self.expect(b'{')?;
                self.ty()?;
                let prio = self.number()? as u32;
                self.expect(b',')?;
                self.ty()?;
                let f = self.cst(Ty::PTR)?;
                let mut data = Cst::Num(0);
                if self.eat(b',') {
                    self.ty()?;
                    data = self.cst(Ty::PTR)?;
                }
                self.expect(b'}')?;
                let data = if let Cst::Addr { plus, .. } = data { plus } else { None };
                if let Cst::Addr { plus: Some(f), .. } = f {
                    let c = &mut self.m.ctx;
                    if name.ends_with("ctors") { &mut c.ctors } else { &mut c.dtors }.push((prio, f, data));
                }
            }
            if !self.is(b']') {
                self.expect(b',')?;
            }
        }
        Ok(())
    }

    // ---- metadata ----

    fn md_lex(&self, node: u32) -> Option<Lex<'a>> {
        match self.md.get(node as usize) {
            Some(&at) if at > 0 => Some(Lex::new(self.l.s, at as usize)),
            _ => None,
        }
    }
    /// The nodes a node lists.
    fn md_nodes(&self, node: u32) -> Vec<u32> {
        let ops = md_ops(self.l.s, &self.md, node);
        ops.iter().filter_map(|o| if let MdOp::Node(n) = o { Some(*n) } else { None }).collect()
    }
    /// `!{!"name", i32 1, ...}`: the name and the numbers.
    fn md_numbers(&self, node: u32) -> Option<(&'a [u8], Vec<u64>)> {
        let mut l = self.md_lex(node)?;
        let (mut name, mut nums) = (None, Vec::new());
        while l.k != K::Eof && l.p != b'}' {
            match l.k {
                K::Str if name.is_none() => name = Some(l.text()),
                K::Num => nums.push(num::int(l.text(), 64)? as u64),
                _ => {}
            }
            l.next();
        }
        Some((name?, nums))
    }
    fn flags(&mut self) -> R {
        if self.module_flags == 0 {
            return Ok(());
        }
        let mut l = Lex::new(self.l.s, self.module_flags as usize);
        while l.k != K::Eof && l.p != b'}' {
            if l.k == K::MetaNum
                && let Some((name, nums)) = self.md_numbers(num::int(l.text(), 32).unwrap_or(0) as u32)
            {
                let v = nums.get(1).copied().unwrap_or(0);
                match name {
                    b"PIC Level" => self.m.ctx.pic = v as u8,
                    b"PIE Level" => self.m.ctx.pie = v as u8,
                    b"Code Model" if v > 1 => return Err("only the small code model is supported".into()),
                    b"kcfi" => return Err("KCFI is not supported".into()),
                    _ => {}
                }
            }
            l.next();
        }
        Ok(())
    }

    // ---- the end ----

    /// Gives every `blockaddress` its block, now that all functions are read.
    fn resolve_blocks(&mut self) -> R {
        if self.block_refs.is_empty() {
            return Ok(());
        }
        let mut blocks = Vec::new();
        for r in &self.block_refs {
            self.l.start = r.at as usize;
            let SymKind::Func { body: Some(body), .. } = self.m.ctx.sym(r.func).kind else {
                return Err("blockaddress in a function that has no body here".into());
            };
            let (a, b) = self.label_range[body as usize];
            let text = |a: u32, b: u32| &self.l.s[a as usize..b as usize];
            let label = self.labels[a as usize..b as usize].iter().find(|l| text(l.0, l.1) == text(r.name.0, r.name.1));
            let Some(&(_, _, block)) = label else {
                return Err(format!("undefined block %{}", self.show(r.name)).into());
            };
            let taken = &mut self.m.funcs[body as usize].addr_taken;
            if !taken.contains(&block) {
                taken.push(block);
            }
            blocks.push(block);
        }
        self.m.ctx.sort_holes();
        for r in &mut self.m.ctx.relocs {
            if r.kind == DataRelocKind::Block64 {
                r.addend = blocks[r.addend as usize].0 as i64;
            }
        }
        for f in &mut self.m.funcs {
            let mut any = false;
            for i in f.insts.iter_mut().filter(|i| i.op == Op::BlockAddr) {
                i.b = blocks[i.b as usize].0;
                any = true;
            }
            if any {
                f.rebuild_consts();
            }
        }
        Ok(())
    }
}

/// Variables LLVM treats apart.
fn is_special(name: &[u8]) -> bool {
    matches!(name, b"llvm.global_ctors" | b"llvm.global_dtors" | b"llvm.used" | b"llvm.compiler.used" | b"llvm.global.annotations")
}

/// The operands of a metadata node.
fn md_ops<'a>(s: &'a [u8], at: &[u32], node: u32) -> Vec<MdOp<'a>> {
    let mut out = Vec::new();
    let Some(&at) = at.get(node as usize).filter(|&&a| a > 0) else { return out };
    let mut l = Lex::new(s, at as usize);
    if l.k == K::Word && l.key() == DISTINCT {
        l.next();
    }
    if l.p != b'!' {
        return vec![MdOp::Other];
    }
    l.next();
    if l.p != b'{' {
        return vec![MdOp::Other];
    }
    l.next();
    while l.p != b'}' && l.k != K::Eof {
        // One operand, up to a comma of this level.
        let mut op = MdOp::Other;
        let mut depth = 0;
        while l.k != K::Eof && (depth > 0 || l.p != b',' && l.p != b'}') {
            match l.k {
                K::MetaNum if depth == 0 => op = MdOp::Node(num::int(l.text(), 32).unwrap_or(0) as u32),
                K::Str if depth == 0 => op = MdOp::Str(l.text()),
                K::Num if depth == 0 => op = num::int(l.text(), 64).map_or(MdOp::Other, |n| MdOp::Int(n as u64)),
                _ => {}
            }
            match l.p {
                b'(' | b'{' | b'[' | b'<' => depth += 1,
                b')' | b'}' | b']' | b'>' => depth -= 1,
                _ => {}
            }
            l.next();
        }
        out.push(op);
        if l.p == b',' {
            l.next();
        }
    }
    out
}

#[cfg(test)]
mod tests;
