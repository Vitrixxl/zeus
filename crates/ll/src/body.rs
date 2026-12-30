//! Function bodies.
use super::*;
use zeus_ir::lower::{AliasTable, At, Lowered};

words! {
    ADD "add", SUB "sub", MUL "mul", UDIV "udiv", SDIV "sdiv", UREM "urem", SREM "srem", SHL "shl", LSHR "lshr",
    ASHR "ashr", AND "and", OR "or", XOR "xor", FADD "fadd", FSUB "fsub", FMUL "fmul", FDIV "fdiv", FREM "frem",
    FNEG "fneg", ICMP "icmp", FCMP "fcmp", SELECT "select", FREEZE "freeze", TRUNC "trunc", ZEXT "zext", SEXT "sext",
    FPTOUI "fptoui", FPTOSI "fptosi", UITOFP "uitofp", SITOFP "sitofp", FPTRUNC "fptrunc", FPEXT "fpext",
    PTRTOINT "ptrtoint", PTRTOADDR "ptrtoaddr", INTTOPTR "inttoptr", BITCAST "bitcast", ALLOCA "alloca", LOAD "load",
    STORE "store", GETELEMENTPTR "getelementptr", FENCE "fence", CMPXCHG "cmpxchg", ATOMICRMW "atomicrmw",
    EXTRACTVALUE "extractvalue", INSERTVALUE "insertvalue", EXTRACTELEMENT "extractelement",
    INSERTELEMENT "insertelement", SHUFFLEVECTOR "shufflevector", PHI "phi", CALL "call", TAIL "tail",
    MUSTTAIL "musttail", NOTAIL "notail", INVOKE "invoke", VA_ARG "va_arg", LANDINGPAD "landingpad", BR "br",
    SWITCH "switch", INDIRECTBR "indirectbr", RET "ret", UNREACHABLE "unreachable", RESUME "resume",
    NUW "nuw", NSW "nsw", EXACT "exact", DISJOINT "disjoint", NNEG "nneg", SAMESIGN "samesign", INBOUNDS "inbounds",
    NUSW "nusw", INRANGE "inrange", VOLATILE "volatile", ATOMIC "atomic", SYNCSCOPE "syncscope", INALLOCA "inalloca",
    SWIFTERROR "swifterror", CLEANUP "cleanup", CATCH "catch", FILTER "filter", TO "to", UNWIND "unwind", LABEL "label",
    FAST "fast", NNAN "nnan", NINF "ninf", NSZ "nsz", ARCP "arcp", CONTRACT "contract", AFN "afn", REASSOC "reassoc",
    UNDEF "undef", POISON "poison", ZEROINITIALIZER "zeroinitializer", SPLAT "splat", SIDEEFFECT "sideeffect",
    ALIGNSTACK "alignstack", INTELDIALECT "inteldialect",
    UNORDERED "unordered", MONOTONIC "monotonic", ACQUIRE "acquire", RELEASE "release", ACQ_REL "acq_rel",
    SEQ_CST "seq_cst", TBAA "tbaa", ALIAS_SCOPE "alias.scope", MD_NOALIAS "noalias", PROF "prof",
    INVARIANT_LOAD "invariant.load", NONTEMPORAL "nontemporal", WEAK "weak",
}

/// In a name's slot: this bit and a Block, or a Val.
const BLOCK: u32 = 1 << 31;

/// Order of [`Rmw`].
const RMW: [&[u8]; 19] = [
    b"xchg", b"add", b"sub", b"and", b"nand", b"or", b"xor", b"max", b"min", b"umax", b"umin", b"fadd", b"fsub", b"fmax",
    b"fmin", b"uinc_wrap", b"udec_wrap", b"usub_cond", b"usub_sat",
];
const IPRED: [&[u8]; 10] = [b"eq", b"ne", b"ugt", b"uge", b"ult", b"ule", b"sgt", b"sge", b"slt", b"sle"];
const FPRED: [&[u8]; 16] = [
    b"false", b"oeq", b"ogt", b"oge", b"olt", b"ole", b"one", b"ord", b"uno", b"ueq", b"ugt", b"uge", b"ult", b"ule",
    b"une", b"true",
];

/// The function being read.
pub(crate) struct State {
    pub f: Func,
    /// Where the instructions a constant needs go.
    pub at: At,
    cur: Block,
    /// Functions read so far.
    index: usize,
    names: Names,
    /// Numbered values and blocks.
    nums: Vec<u32>,
    next: u32,
    /// Values used and not defined yet.
    pending: u32,
    copies: bool,
    expects: bool,
    /// Every call in here is NOBUILTIN.
    no_builtins: bool,
    alias: AliasTable,
    args: Vec<u32>,
    vals: Vec<Val>,
    /// Instructions that a constant of a phi takes, and the block to put them in.
    phi_code: Vec<(Block, Block)>,
    /// Unwind edges of dropped intrinsics: (to, from).
    lost: Vec<(Block, Block)>,
    /// Switches on more than 64 bits, done at the end: (block, value, default, cases).
    #[allow(clippy::type_complexity)]
    wide: Vec<(Block, Val, Block, Vec<(Val, Block)>)>,
}

impl State {
    pub fn new() -> State {
        let mut c = Ctx::default();
        let s = c.sig(Sig::default());
        State {
            f: Func::new(&c, Sym(0), s),
            at: At::End(Block::NONE),
            cur: Block::NONE,
            index: 0,
            names: Names::new(),
            nums: Vec::new(),
            next: 0,
            pending: 0,
            copies: false,
            expects: false,
            no_builtins: false,
            alias: AliasTable::default(),
            args: Vec::new(),
            vals: Vec::new(),
            phi_code: Vec::new(),
            lost: Vec::new(),
            wide: Vec::new(),
        }
    }
}

/// What follows the operands: `, align 8, !tbaa !4`. Metadata nodes, or NONE.
#[derive(Copy, Clone)]
struct Tail {
    align: Option<u8>,
    tbaa: u32,
    scopes: u32,
    noalias: u32,
    prof: u32,
    flags: Fl,
}

impl Reader<'_> {
    /// Reads the next function: its head at `at`, its body from `body` to its closing brace at `end`.
    pub(crate) fn function(&mut self, at: u32, body: u32, end: u32) -> R {
        let b = &mut self.b;
        b.names.clear();
        b.nums.clear();
        b.alias.clear();
        (b.next, b.pending, b.copies, b.expects) = (0, 0, false, false);
        std::mem::swap(&mut b.f, &mut self.m.funcs[b.index]);
        self.goto(at as usize);
        let head = self.head(true, false)?;
        self.b.no_builtins = head.attrs.no_builtins;
        let f = &mut self.b.f;
        f.attrs = head.attrs.f;
        if head.attrs.no_builtins {
            f.attrs.set(FnAttr::NOBUILTIN);
        }
        f.personality = head.personality;
        let size = (end - body) as usize;
        f.insts.reserve(size / 40);
        f.links.reserve(size / 40);
        if head.prof != NONE
            && let Some((b"function_entry_count", n)) = self.md_numbers(head.prof)
        {
            self.b.f.entry_count = n.first().copied();
        }
        let first_label = self.labels.len() as u32;
        self.b.cur = Block::NONE;
        self.goto(body as usize);
        loop {
            match self.l.k {
                K::Label => {
                    let r = self.range();
                    self.start_block(Some(r))?;
                    self.next();
                }
                K::Punct if self.is(b'}') => break,
                // Debug records: one per line.
                K::Punct if self.is(b'#') => {
                    let e = find(self.l.s, self.l.at, b'\n');
                    self.goto(e);
                }
                K::Eof => return self.unexpected("'}'"),
                K::Word if matches!(self.l.key(), USELISTORDER | USELISTORDER_BB) => self.skip_statement(),
                _ => {
                    if self.b.cur.is_none() {
                        self.start_block(None)?;
                    }
                    self.inst()?;
                }
            }
        }
        if self.l.a != end as usize {
            return Err("this brace closes the function, but the next lines look like a part of it".into());
        }
        if !self.b.cur.is_none() || self.b.f.layout.is_empty() {
            return Err("the function ends without a terminator".into());
        }
        self.label_range.push((first_label, self.labels.len() as u32));
        self.finish_function()?;
        let b = &mut self.b;
        std::mem::swap(&mut b.f, &mut self.m.funcs[b.index]);
        b.index += 1;
        Ok(())
    }
    fn finish_function(&mut self) -> R {
        if self.b.pending > 0 {
            let f = &self.b.f;
            let r = self.find_name(|n| n & BLOCK == 0 && n >= f.nparams && f.op(Val(n)) == Op::Nop);
            return Err(format!("undefined value %{r}").into());
        }
        let placed = self.b.f.layout.len() + self.b.phi_code.len();
        if placed != self.b.f.blocks.len() {
            let f = &self.b.f;
            let r = self.find_name(|n| n & BLOCK != 0 && f.blocks[(n & !BLOCK) as usize].first.is_none());
            return Err(format!("undefined block %{r}").into());
        }
        let b = &mut self.b;
        for (code, pred) in b.phi_code.drain(..) {
            let term = b.f.term(pred);
            while b.f.first(code).is_some() {
                b.f.move_before(term, b.f.first(code));
            }
        }
        for (to, from) in b.lost.drain(..) {
            b.f.remove_phi_pred(to, from, false);
        }
        for (from, on, default, cases) in b.wide.drain(..) {
            lower::wide_switch(&mut b.f, from, on, default, &cases);
        }
        if b.expects {
            lower::lower_expects(&mut b.f);
        }
        if b.copies {
            lower::forward_copies(&mut b.f);
        }
        Ok(())
    }

    // ---- names ----

    fn slot(&mut self, r: (u32, u32)) -> R<&mut u32> {
        let s = self.l.s;
        let (a, e) = (r.0 as usize, r.1 as usize);
        if self.numbered(r) {
            let n = num::int(&s[a..e], 30).unwrap_or(u32::MAX as u128) as usize;
            return self.num_slot(n);
        }
        Ok(self.b.names.get(s, a, e))
    }
    #[inline]
    fn num_slot(&mut self, n: usize) -> R<&mut u32> {
        if n > self.l.s.len() {
            return Err("absurd number of a value".into());
        }
        if n >= self.b.nums.len() {
            self.b.nums.resize(n + 1, NONE);
        }
        Ok(&mut self.b.nums[n])
    }
    /// The name, as written, of a slot that fits.
    fn find_name(&self, fits: impl Fn(u32) -> bool) -> String {
        if let Some(n) = self.b.nums.iter().position(|&n| n != NONE && fits(n)) {
            return n.to_string();
        }
        let r = self.b.names.iter().find(|n| n.2 != NONE && fits(n.2)).unwrap_or_default();
        self.show((r.0, r.1))
    }
    /// The value named by the current token, which may be defined later.
    #[inline]
    pub(crate) fn local(&mut self, ty: Ty) -> R<Val> {
        let r = self.range();
        let slot = self.slot(r)?;
        let mut n = *slot;
        if n == NONE {
            n = self.b.f.insts.len() as u32;
            *self.slot(r)? = n;
            self.b.f.detached(Inst::new(Op::Nop, ty, 0, 0, 0));
            self.b.pending += 1;
        } else if n & BLOCK != 0 {
            return Err(format!("%{} is a block", self.show(r)).into());
        } else if self.b.f.ty(Val(n)) != ty {
            return Err(format!("%{} has type {:?}, not {ty:?}", self.show(r), self.b.f.ty(Val(n))).into());
        }
        self.next();
        Ok(Val(n))
    }
    /// Parameter `i`, named by the current token or numbered.
    pub(crate) fn declare_param(&mut self, i: u32, named: bool) -> R {
        let r = self.range();
        if named && !self.numbered(r) {
            *self.slot(r)? = i;
        } else {
            let n = if named { num::int(self.l.text(), 30).unwrap_or(0) as u32 } else { self.b.next };
            *self.num_slot(n as usize)? = i;
            self.b.next = n + 1;
        }
        Ok(())
    }
    /// `%name` where a block is wanted.
    fn block(&mut self) -> R<Block> {
        if self.l.k != K::Local {
            return self.unexpected("a block");
        }
        let r = self.range();
        let slot = self.slot(r)?;
        let mut n = *slot;
        if n == NONE {
            n = self.b.f.blocks.len() as u32 | BLOCK;
            *self.slot(r)? = n;
            self.b.f.new_block();
        } else if n & BLOCK == 0 {
            return Err(format!("%{} is not a block", self.show(r)).into());
        }
        self.next();
        Ok(Block(n & !BLOCK))
    }
    fn label(&mut self) -> R<Block> {
        self.expect_word(LABEL, "'label'")?;
        self.block()
    }
    fn start_block(&mut self, name: Option<(u32, u32)>) -> R {
        if !self.b.cur.is_none() {
            return Err("the block before this one has no terminator".into());
        }
        let new = self.b.f.blocks.len() as u32 | BLOCK;
        let slot = match name {
            Some(r) => {
                if self.numbered(r) {
                    self.b.next = num::int(self.l.text(), 30).unwrap_or(0) as u32 + 1;
                }
                self.slot(r)?
            }
            None => {
                self.b.next += 1;
                self.num_slot(self.b.next as usize - 1)?
            }
        };
        if *slot == NONE {
            *slot = new;
            self.b.f.new_block();
            self.b.cur = Block(new & !BLOCK);
        } else {
            let b = Block(*slot & !BLOCK);
            if *slot & BLOCK == 0 || self.b.f.first(b).is_some() {
                return Err("block name already in use".into());
            }
            self.b.cur = b;
        }
        self.b.f.layout.push(self.b.cur);
        self.b.at = At::End(self.b.cur);
        if let Some(r) = name {
            self.labels.push((r.0, r.1, self.b.cur));
        }
        Ok(())
    }
    /// Adds an instruction under that name, or under the next number.
    #[inline]
    fn define(&mut self, name: Option<(u32, u32)>, i: Inst) -> R {
        let new = self.b.f.insts.len() as u32;
        let slot = self.result_slot(name)?;
        let v = *slot;
        if v == NONE {
            *slot = new;
            self.b.f.push(self.b.cur, i);
            return Ok(());
        }
        self.define_known(v, i)
    }
    fn result_slot(&mut self, name: Option<(u32, u32)>) -> R<&mut u32> {
        match name {
            Some(r) => {
                if self.numbered(r) {
                    let n = num::int(&self.l.s[r.0 as usize..r.1 as usize], 30).unwrap_or(0) as u32;
                    self.b.next = n + 1;
                    return self.num_slot(n as usize);
                }
                Ok(self.b.names.get(self.l.s, r.0 as usize, r.1 as usize))
            }
            None => {
                self.b.next += 1;
                self.num_slot(self.b.next as usize - 1)
            }
        }
    }
    /// The instruction for a value that was used before.
    fn define_known(&mut self, v: u32, i: Inst) -> R {
        let f = &mut self.b.f;
        if v & BLOCK != 0 || v < f.nparams || f.op(Val(v)) != Op::Nop {
            return Err("name defined twice".into());
        }
        if f.ty(Val(v)) != i.ty {
            return Err(format!("this value has type {:?}, but it was used as {:?}", i.ty, f.ty(Val(v))).into());
        }
        *f.inst_mut(Val(v)) = i;
        f.place_last(self.b.cur, Val(v));
        self.b.pending -= 1;
        Ok(())
    }
    /// The name stands for a value that already exists.
    fn define_same(&mut self, name: Option<(u32, u32)>, x: Val) -> R {
        let slot = self.result_slot(name)?;
        let v = *slot;
        if v == NONE {
            *slot = x.0;
            return Ok(());
        }
        self.b.copies = true;
        self.define_known(v, lower::copy(self.b.f.ty(x), x))
    }

    // ---- instructions ----

    fn inst(&mut self) -> R {
        let mut name = None;
        if self.l.k == K::Local {
            name = Some(self.range());
            self.next();
            self.expect(b'=')?;
        }
        let w = self.word();
        let what = self.range();
        self.next();
        let out = match w {
            LOAD => self.load()?,
            STORE => self.store()?,
            GETELEMENTPTR => self.gep()?,
            CALL => self.call(Fl::NONE)?,
            TAIL | MUSTTAIL | NOTAIL => {
                self.expect_word(CALL, "'call'")?;
                self.call(match w {
                    TAIL => Fl::TAIL,
                    MUSTTAIL => Fl::MUSTTAIL,
                    _ => Fl::NOTAIL,
                })?
            }
            BR => {
                if self.word() == LABEL {
                    let i = Inst::br(self.label()?);
                    self.tail(false)?;
                    Lowered::Inst(i)
                } else {
                    let (t, c) = self.typed()?;
                    if t != Ty::I1 {
                        return Err("br on something else than an i1".into());
                    }
                    self.expect(b',')?;
                    let a = self.label()?;
                    self.expect(b',')?;
                    let b = self.label()?;
                    let mut i = Inst::cond_br(c, a, b);
                    let t = self.tail(false)?;
                    if t.prof != NONE
                        && let Some((b"branch_weights", n)) = self.md_numbers(t.prof)
                        && let [x, y] = n[..]
                    {
                        i.sub = lower::probability(x, y);
                    }
                    Lowered::Inst(i)
                }
            }
            ADD => self.bin(Op::Add)?,
            SUB => self.bin(Op::Sub)?,
            MUL => self.bin(Op::Mul)?,
            UDIV => self.bin(Op::UDiv)?,
            SDIV => self.bin(Op::SDiv)?,
            UREM => self.bin(Op::URem)?,
            SREM => self.bin(Op::SRem)?,
            SHL => self.bin(Op::Shl)?,
            LSHR => self.bin(Op::LShr)?,
            ASHR => self.bin(Op::AShr)?,
            AND => self.bin(Op::And)?,
            OR => self.bin(Op::Or)?,
            XOR => self.bin(Op::Xor)?,
            FADD => self.fbin(Op::FAdd)?,
            FSUB => self.fbin(Op::FSub)?,
            FMUL => self.fbin(Op::FMul)?,
            FDIV => self.fbin(Op::FDiv)?,
            FREM => self.fbin(Op::FRem)?,
            FNEG => {
                let fl = self.fast();
                let (t, v) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::un(Op::FNeg, t, v).with(fl))
            }
            FREEZE => {
                let (t, v) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::un(Op::Freeze, t, v))
            }
            ICMP => {
                self.eat_word(SAMESIGN);
                self.cmp(Op::ICmp, &IPRED, Fl::NONE)?
            }
            FCMP => {
                let fl = self.fast();
                self.cmp(Op::FCmp, &FPRED, fl)?
            }
            SELECT => {
                self.fast();
                let (_, c) = self.typed()?;
                self.expect(b',')?;
                let (t, a) = self.typed()?;
                self.expect(b',')?;
                let (_, b) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::select(t, c, a, b))
            }
            TRUNC => self.cast(Op::Trunc)?,
            ZEXT => self.cast(Op::ZExt)?,
            SEXT => self.cast(Op::SExt)?,
            FPTOUI => self.cast(Op::FpToUi)?,
            FPTOSI => self.cast(Op::FpToSi)?,
            UITOFP => self.cast(Op::UiToFp)?,
            SITOFP => self.cast(Op::SiToFp)?,
            FPTRUNC => self.cast(Op::FpTrunc)?,
            FPEXT => self.cast(Op::FpExt)?,
            PTRTOINT | PTRTOADDR => self.cast(Op::PtrToInt)?,
            INTTOPTR => self.cast(Op::IntToPtr)?,
            BITCAST => self.cast(Op::BitCast)?,
            PHI => self.phi()?,
            ALLOCA => self.alloca()?,
            RET => {
                let t = self.ty()?;
                let v = if t.is_void() { Val::NONE } else { self.value(t)? };
                self.tail(false)?;
                Lowered::Inst(Inst::ret(v))
            }
            UNREACHABLE => {
                self.tail(false)?;
                Lowered::Inst(Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0))
            }
            SWITCH => self.switch()?,
            INDIRECTBR => {
                let (_, v) = self.typed()?;
                self.expect(b',')?;
                self.expect(b'[')?;
                let mut to = Vec::new();
                while !self.eat(b']') {
                    to.push(self.label()?.0);
                    self.eat(b',');
                }
                self.tail(false)?;
                let c = self.b.f.add_extra(&to);
                Lowered::Inst(Inst::new(Op::IndirectBr, Ty::VOID, v.0, to.len() as u32, c))
            }
            EXTRACTVALUE => {
                let (_, v) = self.typed()?;
                let path = self.path()?;
                Lowered::Inst(lower::extract_path(&self.m.ctx.types, &mut self.b.f, self.b.at, v, &path)?)
            }
            INSERTVALUE => {
                let (_, v) = self.typed()?;
                self.expect(b',')?;
                let (t, x) = self.typed()?;
                let path = self.path()?;
                if lower::path_type(&self.m.ctx.types, self.b.f.ty(v), &path)? != t {
                    return Err("insertvalue of the wrong type".into());
                }
                Lowered::Inst(lower::insert_path(&self.m.ctx.types, &mut self.b.f, self.b.at, v, x, &path)?)
            }
            EXTRACTELEMENT => {
                let (t, v) = self.typed()?;
                self.expect(b',')?;
                let (_, i) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::new(Op::ExtractElt, t.scalar(), v.0, i.0, 0))
            }
            INSERTELEMENT => {
                let (t, v) = self.typed()?;
                self.expect(b',')?;
                let (_, x) = self.typed()?;
                self.expect(b',')?;
                let (_, i) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::new(Op::InsertElt, t, v.0, x.0, i.0))
            }
            SHUFFLEVECTOR => self.shuffle()?,
            ATOMICRMW => self.atomic_rmw()?,
            CMPXCHG => self.cmpxchg()?,
            FENCE => {
                let single = self.scope()?;
                let order = self.order()?;
                self.tail(false)?;
                let i = Inst::new(Op::Fence, Ty::VOID, 0, 0, 0);
                Lowered::Inst(Inst { sub: Mem { order, single, ..Mem::plain(0) }.pack(), ..i })
            }
            INVOKE => {
                let fast = self.fast();
                self.call_like(fast, Fl::NONE, true)?
            }
            LANDINGPAD => {
                let ty = self.ty()?;
                let fl = if self.eat_word(CLEANUP) { Fl::CLEANUP } else { Fl::NONE };
                let mut clauses = Vec::new();
                while matches!(self.word(), CATCH | FILTER) {
                    let filter = self.word() == FILTER;
                    self.next();
                    let (_, v) = self.typed()?;
                    clauses.extend([filter as u32, v.0]);
                }
                self.tail(false)?;
                let a = self.b.f.add_extra(&clauses);
                Lowered::Inst(Inst::new(Op::LandingPad, ty, a, clauses.len() as u32 / 2, 0).with(fl))
            }
            RESUME => {
                let (_, v) = self.typed()?;
                self.tail(false)?;
                Lowered::Inst(Inst::new(Op::Resume, Ty::VOID, v.0, 0, 0))
            }
            VA_ARG => {
                let (_, v) = self.typed()?;
                self.expect(b',')?;
                let t = self.ty()?;
                self.tail(false)?;
                Lowered::Inst(Inst::un(Op::VaArg, t, v))
            }
            0 => return self.unexpected("an instruction"),
            _ => return Err(format!("instruction '{}' is not supported", self.show(what)).into()),
        };
        match out {
            Lowered::Inst(i) => {
                if i.ty.is_void() {
                    if name.is_some() {
                        return Err("name on an instruction without a result".into());
                    }
                    self.b.f.push(self.b.cur, i);
                } else {
                    self.define(name, i)?;
                }
                if i.op.is_term() {
                    self.b.cur = Block::NONE;
                }
            }
            Lowered::Same(v) => self.define_same(name, v)?,
            Lowered::None => {}
        }
        Ok(())
    }

    fn fast(&mut self) -> Fl {
        let mut f = Fl::NONE;
        loop {
            f.set(match self.word() {
                FAST => Fl(127),
                NNAN => Fl::NNAN,
                NINF => Fl::NINF,
                NSZ => Fl::NSZ,
                ARCP => Fl::ARCP,
                CONTRACT => Fl::CONTRACT,
                AFN => Fl::AFN,
                REASSOC => Fl::REASSOC,
                _ => return f,
            });
            self.next();
        }
    }
    /// What follows the operands. `comma`: a first comma has been read.
    #[inline]
    fn tail(&mut self, mut comma: bool) -> R<Tail> {
        let mut t = Tail { align: None, tbaa: NONE, scopes: NONE, noalias: NONE, prof: NONE, flags: Fl::NONE };
        while comma || self.eat(b',') {
            comma = false;
            if self.l.k == K::Word {
                match self.l.key() {
                    ALIGN => {
                        self.next();
                        t.align = Some(self.align()?);
                    }
                    ADDRSPACE => {
                        self.next();
                        self.address_space()?;
                    }
                    _ => return self.unexpected("'align' or metadata"),
                }
                continue;
            }
            if self.l.k != K::MetaName {
                return self.unexpected("metadata");
            }
            let w = self.l.key();
            self.next();
            if self.l.k == K::MetaNum {
                let n = num::int(self.l.text(), 32).unwrap_or(NONE as u128) as u32;
                match w {
                    TBAA => t.tbaa = n,
                    ALIAS_SCOPE => t.scopes = n,
                    MD_NOALIAS => t.noalias = n,
                    PROF => t.prof = n,
                    INVARIANT_LOAD => t.flags.set(Fl::INVARIANT),
                    NONTEMPORAL => t.flags.set(Fl::NONTEMPORAL),
                    _ => {}
                }
                self.next();
            } else {
                if w == INVARIANT_LOAD {
                    t.flags.set(Fl::INVARIANT);
                }
                self.skip_md()?;
            }
        }
        Ok(t)
    }

    #[inline]
    fn bin(&mut self, op: Op) -> R<Lowered> {
        let mut fl = Fl::NONE;
        loop {
            fl.set(match self.word() {
                NUW => Fl::NUW,
                NSW => Fl::NSW,
                EXACT => Fl::EXACT,
                DISJOINT => Fl::DISJOINT,
                _ => break,
            });
            self.next();
        }
        self.operands(op, fl)
    }
    fn fbin(&mut self, op: Op) -> R<Lowered> {
        let fl = self.fast();
        self.operands(op, fl)
    }
    #[inline]
    fn operands(&mut self, op: Op, fl: Fl) -> R<Lowered> {
        let (t, a) = self.typed()?;
        self.expect(b',')?;
        let b = self.value(t)?;
        self.tail(false)?;
        Ok(Lowered::Inst(Inst::bin(op, t, a, b).with(fl)))
    }
    fn cmp(&mut self, op: Op, preds: &[&[u8]], fl: Fl) -> R<Lowered> {
        let Some(p) = preds.iter().position(|p| *p == self.l.text()) else { return self.unexpected("a comparison") };
        self.next();
        let (t, a) = self.typed()?;
        self.expect(b',')?;
        let b = self.value(t)?;
        self.tail(false)?;
        Ok(Lowered::Inst(Inst { sub: p as u16, ..Inst::bin(op, t.with_scalar(Ty::I1), a, b).with(fl) }))
    }
    fn cast(&mut self, op: Op) -> R<Lowered> {
        let mut fl = Fl::NONE;
        loop {
            // Fast-math flags share their bits with these: left out.
            self.fast();
            fl.set(match self.word() {
                NUW => Fl::NUW,
                NSW => Fl::NSW,
                NNEG => Fl::NNEG,
                _ => break,
            });
            self.next();
        }
        let (from, v) = self.typed()?;
        self.expect_word(TO, "'to'")?;
        let to = self.ty()?;
        self.tail(false)?;
        if to.is_agg() || from.is_agg() {
            return Err("conversion of an aggregate".into());
        }
        let (f, at) = (&mut self.b.f, self.b.at);
        Ok(match op {
            Op::BitCast if from == to => Lowered::Same(v),
            Op::PtrToInt => Lowered::Inst(lower::ptr_to_int(f, at, v, to)),
            Op::IntToPtr => Lowered::Inst(lower::int_to_ptr(f, at, v, to)),
            _ => Lowered::Inst(Inst::un(op, to, v).with(fl)),
        })
    }
    /// The indices of extractvalue and insertvalue, then the end of the instruction.
    fn path(&mut self) -> R<Vec<u32>> {
        let mut p = Vec::new();
        while self.eat(b',') {
            if self.l.k == K::MetaName {
                self.tail(true)?;
                break;
            }
            p.push(self.number()? as u32);
        }
        Ok(p)
    }

    // ---- memory ----

    fn scope(&mut self) -> R<bool> {
        if !self.eat_word(SYNCSCOPE) {
            return Ok(false);
        }
        self.expect(b'(')?;
        let single = self.string()? == b"singlethread";
        self.expect(b')')?;
        Ok(single)
    }
    fn order(&mut self) -> R<Order> {
        let o = match self.word() {
            UNORDERED => Order::Unordered,
            MONOTONIC => Order::Monotonic,
            ACQUIRE => Order::Acquire,
            RELEASE => Order::Release,
            ACQ_REL => Order::AcqRel,
            SEQ_CST => Order::SeqCst,
            _ => return self.unexpected("a memory ordering"),
        };
        self.next();
        Ok(o)
    }
    /// `c` of a Load or a Store.
    fn alias_info(&mut self, t: &Tail) -> u32 {
        if t.tbaa == NONE && t.scopes == NONE && t.noalias == NONE {
            return 0;
        }
        let mut a = Alias::default();
        if t.tbaa != NONE {
            let (s, md) = (self.l.s, &self.md);
            a.tbaa = self.tbaa.tag(&mut self.m.ctx, t.tbaa, &|n| md_ops(s, md, n));
        }
        if t.scopes != NONE {
            a.scopes = self.scope_mask(t.scopes, true);
        }
        if t.noalias != NONE {
            a.noalias = self.scope_mask(t.noalias, false);
        }
        self.b.alias.add(&mut self.b.f, a)
    }
    fn scope_mask(&mut self, list: u32, member: bool) -> u64 {
        let l = self.md_nodes(list);
        let (t, f) = (&mut self.b.alias, &mut self.b.f);
        if member { t.scope_mask(f, &l) } else { t.noalias_mask(f, &l) }
    }
    /// The flags in front, then what follows the operands: fills `sub`, `flags` and `c`.
    fn access(&mut self, atomic: bool, volatile: bool, ty: Ty, i: Inst) -> R<Inst> {
        let single = self.scope()?;
        let order = if atomic { self.order()? } else { Order::NotAtomic };
        let t = self.tail(false)?;
        let align = t.align.unwrap_or(self.m.ctx.types.align(ty).trailing_zeros() as u8);
        let mut fl = t.flags;
        if volatile {
            fl.set(Fl::VOLATILE);
        }
        let c = self.alias_info(&t);
        Ok(Inst { sub: Mem { align, order, fail: Order::NotAtomic, single }.pack(), c, ..i }.with(fl))
    }
    fn load(&mut self) -> R<Lowered> {
        let atomic = self.eat_word(ATOMIC);
        let volatile = self.eat_word(VOLATILE);
        let ty = self.ty()?;
        self.expect(b',')?;
        let (_, p) = self.typed()?;
        let i = self.access(atomic, volatile, ty, Inst::new(Op::Load, ty, p.0, 0, 0))?;
        if ty.is_agg() {
            return Ok(Lowered::Same(lower::load_agg(&self.m.ctx.types, &mut self.b.f, self.b.at, ty, p, i)?));
        }
        Ok(Lowered::Inst(i))
    }
    fn store(&mut self) -> R<Lowered> {
        let atomic = self.eat_word(ATOMIC);
        let volatile = self.eat_word(VOLATILE);
        let (ty, v) = self.typed()?;
        self.expect(b',')?;
        let (_, p) = self.typed()?;
        let i = self.access(atomic, volatile, ty, Inst::new(Op::Store, Ty::VOID, v.0, p.0, 0))?;
        if ty.is_agg() {
            lower::store_agg(&self.m.ctx.types, &mut self.b.f, self.b.at, v, p, i)?;
            return Ok(Lowered::None);
        }
        Ok(Lowered::Inst(i))
    }
    fn gep(&mut self) -> R<Lowered> {
        let mut fl = Fl::NONE;
        loop {
            match self.word() {
                INBOUNDS => fl.set(Fl::INBOUNDS),
                NUW => fl.set(Fl::NUW),
                NUSW => {}
                INRANGE => {
                    self.next();
                    self.skip_args()?;
                    continue;
                }
                _ => break,
            }
            self.next();
        }
        let elem = self.ty()?;
        self.expect(b',')?;
        let (_, base) = self.typed()?;
        let mut idx = std::mem::take(&mut self.b.vals);
        idx.clear();
        while self.eat(b',') {
            if self.l.k == K::MetaName {
                self.tail(true)?;
                break;
            }
            idx.push(self.typed()?.1);
        }
        let i = lower::gep(&self.m.ctx.types, &mut self.b.f, self.b.at, elem, base, &idx, fl)?;
        self.b.vals = idx;
        Ok(match lower::copy_of(&i) {
            Some(v) => Lowered::Same(v),
            None => Lowered::Inst(i),
        })
    }
    fn alloca(&mut self) -> R<Lowered> {
        if self.word() == INALLOCA {
            return Err("inalloca is not supported".into());
        }
        if self.eat_word(SWIFTERROR) {
            return Err("swifterror is not supported".into());
        }
        let ty = self.ty()?;
        let mut count = None;
        let mut comma = self.eat(b',');
        if comma && self.l.k == K::Word && self.word() != ALIGN && self.word() != ADDRSPACE {
            count = Some(self.typed()?.1);
            comma = false;
        }
        let t = self.tail(comma)?;
        let types = &mut self.m.ctx.types;
        let size = types.size(ty);
        let align = t.align.unwrap_or(types.align(ty).max(if ty.is_agg() { 8 } else { 1 }).trailing_zeros() as u8);
        let f = &mut self.b.f;
        let n = match count {
            None => Some(1),
            Some(n) => f.as_iconst(n),
        };
        let i = Inst { sub: align as u16, ..Inst::new(Op::Alloca, Ty::PTR, 0, 0, 0) };
        if let Some(total) = n.and_then(|n| size.checked_mul(n))
            && total <= u32::MAX as u64
        {
            // A static one is only in the entry block.
            if self.b.cur == f.layout[0] {
                let hint = if n == Some(1) { ty } else { types.array(ty, n.unwrap()) };
                return Ok(Lowered::Inst(Inst { a: total as u32, c: hint.0, ..i }));
            }
            let b = f.iconst(Ty::I64, total);
            return Ok(Lowered::Inst(Inst { b: b.0, c: ty.0, ..i }.with(Fl::DYNAMIC)));
        }
        let Some(mut n) = count else { return Err("alloca of 4 GB or more".into()) };
        let at = self.b.at;
        let bits = f.ty(n).bits();
        if bits != 64 {
            n = lower::emit(f, at, Inst::un(if bits < 64 { Op::ZExt } else { Op::Trunc }, Ty::I64, n));
        }
        if size != 1 {
            let k = f.iconst(Ty::I64, size);
            n = lower::emit(f, at, Inst::bin(Op::Mul, Ty::I64, n, k));
        }
        Ok(Lowered::Inst(Inst { b: n.0, c: ty.0, ..i }.with(Fl::DYNAMIC)))
    }
    fn atomic_rmw(&mut self) -> R<Lowered> {
        let volatile = self.eat_word(VOLATILE);
        let Some(op) = RMW.iter().position(|n| *n == self.l.text()) else {
            return Err(format!("atomicrmw {} is not supported", self.show(self.range())).into());
        };
        self.next();
        let (_, p) = self.typed()?;
        self.expect(b',')?;
        let (ty, v) = self.typed()?;
        let i = self.access(true, volatile, ty, Inst::new(Op::AtomicRmw, ty, p.0, v.0, 0))?;
        Ok(Lowered::Inst(Inst { c: op as u32, ..i }))
    }
    fn cmpxchg(&mut self) -> R<Lowered> {
        let mut fl = if self.eat_word(WEAK) { Fl::WEAK } else { Fl::NONE };
        if self.eat_word(VOLATILE) {
            fl.set(Fl::VOLATILE);
        }
        let (_, p) = self.typed()?;
        self.expect(b',')?;
        let (ty, old) = self.typed()?;
        self.expect(b',')?;
        let (_, new) = self.typed()?;
        let single = self.scope()?;
        let (order, fail) = (self.order()?, self.order()?);
        let t = self.tail(false)?;
        let types = &mut self.m.ctx.types;
        let align = t.align.unwrap_or(types.align(ty).trailing_zeros() as u8);
        let ret = types.strukt(&[ty, Ty::I1], false);
        let i = Inst::new(Op::CmpXchg, ret, p.0, old.0, new.0).with(fl);
        Ok(Lowered::Inst(Inst { sub: Mem { align, order, fail, single }.pack(), ..i }))
    }

    // ---- control flow and vectors ----

    fn phi(&mut self) -> R<Lowered> {
        self.fast();
        let ty = self.ty()?;
        let mut pairs: Vec<u32> = std::mem::take(&mut self.b.args);
        pairs.clear();
        loop {
            self.expect(b'[')?;
            // Only a constant expression or an aggregate can take instructions: aside for now.
            let mut code = None;
            if self.l.k == K::Punct || self.l.k == K::Word && self.l.s.get(self.l.at) == Some(&b' ') {
                let b = self.b.f.new_block();
                code = Some(b);
                self.b.at = At::End(b);
            }
            let mut v = self.value(ty)?;
            self.b.at = At::End(self.b.cur);
            self.expect(b',')?;
            let from = self.block()?;
            self.expect(b']')?;
            if let Some(b) = code {
                // Several edges from one block hold the same value: also the same number.
                if self.b.f.first(b).is_some()
                    && let Some(p) = pairs.chunks_exact(2).find(|p| p[1] == from.0)
                {
                    v = Val(p[0]);
                }
                self.b.phi_code.push((b, from));
            }
            pairs.extend([v.0, from.0]);
            if !self.eat(b',') {
                break;
            }
            if self.l.k == K::MetaName {
                self.tail(true)?;
                break;
            }
        }
        let a = self.b.f.add_extra(&pairs);
        let i = Inst::new(Op::Phi, ty, a, pairs.len() as u32 / 2, 0);
        self.b.args = pairs;
        Ok(Lowered::Inst(i))
    }
    fn switch(&mut self) -> R<Lowered> {
        let (ty, v) = self.typed()?;
        self.expect(b',')?;
        let default = self.label()?;
        self.expect(b'[')?;
        if ty.bits() > 64 {
            let mut cases = Vec::new();
            while !self.eat(b']') {
                let (_, k) = self.typed()?;
                self.expect(b',')?;
                cases.push((k, self.label()?));
            }
            self.tail(false)?;
            self.b.wide.push((self.b.cur, v, default, cases));
            return Ok(Lowered::Inst(Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0)));
        }
        let mut words = vec![default.0];
        while !self.eat(b']') {
            self.ty()?;
            let Cst::Num(n) = self.cst(ty)? else { return self.unexpected("a number") };
            self.expect(b',')?;
            let to = self.label()?;
            words.extend([n as u32, (n >> 32) as u32, to.0]);
        }
        self.tail(false)?;
        let c = self.b.f.add_extra(&words);
        Ok(Lowered::Inst(Inst::new(Op::Switch, Ty::VOID, v.0, words.len() as u32 / 3, c)))
    }
    fn shuffle(&mut self) -> R<Lowered> {
        let (t, a) = self.typed()?;
        self.expect(b',')?;
        let (_, b) = self.typed()?;
        self.expect(b',')?;
        let n = self.ty()?.lanes();
        let mut mask = vec![u32::MAX; n as usize];
        match self.word() {
            UNDEF | POISON => self.next(),
            ZEROINITIALIZER => {
                mask.fill(0);
                self.next();
            }
            SPLAT => {
                self.next();
                self.expect(b'(')?;
                self.ty()?;
                mask.fill(self.number()? as u32);
                self.expect(b')')?;
            }
            _ => {
                self.expect(b'<')?;
                for (i, m) in mask.iter_mut().enumerate() {
                    if i > 0 {
                        self.expect(b',')?;
                    }
                    self.ty()?;
                    match self.cst(Ty::I32)? {
                        Cst::Num(n) if n < 2 * t.lanes() as u128 => *m = n as u32,
                        Cst::Num(_) => return Err("shufflevector mask out of range".into()),
                        _ => {}
                    }
                }
                self.expect(b'>')?;
            }
        }
        self.tail(false)?;
        let Some(ty) = Ty::vec(n, t.scalar()) else { return Err("shufflevector of something else than vectors".into()) };
        let c = self.b.f.add_extra(&mask);
        Ok(Lowered::Inst(Inst::new(Op::Shuffle, ty, a.0, b.0, c)))
    }

    // ---- calls ----

    fn call(&mut self, tail: Fl) -> R<Lowered> {
        let fast = self.fast();
        self.call_like(fast, tail, false)
    }
    fn call_like(&mut self, fast: Fl, tail: Fl, invoke: bool) -> R<Lowered> {
        let cc = self.cc()?;
        let mut ret_attr = Attrs::default();
        self.param_attrs(&mut ret_attr)?;
        if self.eat_word(ADDRSPACE) {
            self.address_space()?;
        }
        let t = self.ty()?;
        self.sigs.clear();
        (self.sigs.ret, self.sigs.cc, self.sigs.ret_attr) = (t, cc, ret_attr.p);
        let mut fixed = false;
        if t.is_agg()
            && let TypeDef::Func { ret, params, vararg } = self.m.ctx.types.def(t)
        {
            (self.sigs.ret, self.sigs.vararg, fixed) = (*ret, *vararg, true);
            self.sigs.params.extend_from_slice(params);
        }
        let ret = self.sigs.ret;
        // The callee.
        let name = self.range();
        let (mut intrin, mut asm, mut callee) = (None, None, Val::NONE);
        if self.l.k == K::Global {
            match self.glob()? {
                Glob::Sym(s) => callee = self.b.f.sym_addr(s, 0),
                Glob::Intrin(Some(IntrinKind::Asm(k))) => asm = Some(asm_intrinsics::asm(k)),
                Glob::Intrin(Some(k)) => intrin = Some(k),
                _ => return Err(format!("intrinsic {} is not supported", self.show(name)).into()),
            }
            self.next();
        } else if self.eat_word(ASM) {
            asm = Some(self.inline_asm()?);
        } else {
            callee = self.value(Ty::PTR)?;
        }
        // Arguments.
        let mut args = std::mem::take(&mut self.b.args);
        args.clear();
        args.push(callee.0);
        let (mut md, mut align, mut elems) = (NONE, [0u8; 2], Vec::new());
        let mut strict = 0;
        self.expect(b'(')?;
        while !self.eat(b')') {
            if args.len() > 1 || md != NONE {
                self.expect(b',')?;
            }
            let ty = self.ty()?;
            if ty == Ty::METADATA {
                let from = self.l.a;
                md = self.metadata_arg()?;
                // `metadata !"round.dynamic"`
                let text = self.l.s[from..self.l.a].split(|&c| c == b'"').nth(1);
                strict |= text.map_or(0, lower::strict_text);
                continue;
            }
            let mut a = Attrs::default();
            if self.l.k == K::Word {
                self.param_attrs(&mut a)?;
            }
            if let Some(why) = a.refused {
                return Err(format!("{why} is not supported").into());
            }
            let v = self.value(ty)?;
            if let Some(x) = align.get_mut(args.len() - 1) {
                *x = a.p.align;
            }
            if asm.is_some() {
                elems.push(a.elem);
            }
            args.push(v.0);
            if !fixed {
                self.sigs.params.push(ty);
            }
            self.sigs.attrs.push(a.p);
        }
        let mut a = Attrs::default();
        self.fn_attrs(&mut a, true)?;
        if self.is(b'[') {
            self.bundles(intrin == Some(IntrinKind::Known(Intrinsic::Assume)))?;
        }
        let mut targets = None;
        if invoke {
            self.expect_word(TO, "'to'")?;
            let to = self.label()?;
            self.expect_word(UNWIND, "'unwind'")?;
            targets = Some((to, self.label()?));
        }
        self.tail(false)?;
        let mut sub = a.f.0 as u16 | (ret_attr.f.0 & FnAttr::ALLOC.0) as u16;
        let n = args.len() as u32 - 1;
        let out = if let Some(kind) = intrin {
            // A scope declaration: the scopes its node lists.
            let mask = match kind {
                IntrinKind::Known(Intrinsic::NoAliasScope) if md != NONE => self.scope_mask(md, false),
                IntrinKind::Register => self.md_numbers(md).map_or(0, |n| lower::register(n.0)),
                IntrinKind::Strict(_) => strict,
                _ => 0,
            };
            self.b.expects |= matches!(kind, IntrinKind::Known(Intrinsic::Expect) | IntrinKind::ExpectProb);
            let vals: Vec<Val> = args[1..].iter().map(|&v| Val(v)).collect();
            let at = self.b.at;
            let out = lower::intrinsic(&mut self.b.f, at, kind, ret, &vals, align, fast, mask)?;
            if let Some((to, unwind)) = targets {
                // An intrinsic does not unwind: a plain jump, with its result before it.
                if !matches!(out, Lowered::None) && !ret.is_void() {
                    return Err(format!("invoke of {} is not supported", self.show(name)).into());
                }
                if let Lowered::Inst(i) = out {
                    self.b.f.push(self.b.cur, i);
                }
                self.b.lost.push((unwind, self.b.cur));
                self.b.args = args;
                return Ok(Lowered::Inst(Inst::br(to)));
            }
            out
        } else if let Some(mut asm) = asm {
            if invoke {
                return Err("invoke of inline assembly is not supported".into());
            }
            asm.sig = self.sigs.intern(&mut self.m.ctx);
            asm.elem_types = elems.into();
            let f = &mut self.b.f;
            let at = f.add_extra(&args[1..]);
            let c = f.asms.iter().position(|x| *x == asm).unwrap_or_else(|| {
                f.asms.push(asm);
                f.asms.len() - 1
            });
            Lowered::Inst(Inst { sub, ..Inst::new(Op::Asm, ret, at, n, c as u32) })
        } else {
            let sig = self.sigs.intern(&mut self.m.ctx);
            let callee_attrs = match self.b.f.inst(callee) {
                i if i.op == Op::SymAddr => match self.m.ctx.sym(Sym(i.a)).kind {
                    SymKind::Func { attrs, .. } => attrs,
                    _ => FnAttr::NONE,
                },
                _ => FnAttr::NONE,
            };
            // `builtin` on the call wins, as in `new` expressions of C++.
            if a.builtin {
                sub &= !FnAttr::NOBUILTIN.0 as u16;
            } else if callee_attrs.has(FnAttr::NOBUILTIN) || self.b.no_builtins {
                sub |= FnAttr::NOBUILTIN.0 as u16;
            }
            let op = if let Some((to, unwind)) = targets {
                args.extend([to.0, unwind.0]);
                Op::Invoke
            } else {
                Op::Call
            };
            let at = self.b.f.add_extra(&args);
            Lowered::Inst(Inst { sub, ..Inst::new(op, ret, at, n, sig.0) }.with(tail))
        };
        self.b.args = args;
        Ok(out)
    }
    /// Skips a metadata argument; returns the number of its node, or a number no node has.
    fn metadata_arg(&mut self) -> R<u32> {
        let mut n = NONE - 1;
        if self.l.k == K::MetaNum {
            n = num::int(self.l.text(), 32).unwrap_or(n as u128) as u32;
            self.next();
        } else if self.l.k == K::MetaName || self.is(b'!') {
            self.skip_md()?;
        } else {
            // `metadata ptr %x`
            self.ty()?;
            self.skip_value()?;
        }
        Ok(n)
    }
    fn inline_asm(&mut self) -> R<InlineAsm> {
        let mut a = InlineAsm {
            template: Box::default(),
            constraints: Box::default(),
            side_effect: false,
            align_stack: false,
            intel: false,
            can_unwind: false,
            sig: SigId(0),
            elem_types: Box::default(),
        };
        loop {
            match self.word() {
                SIDEEFFECT => a.side_effect = true,
                ALIGNSTACK => a.align_stack = true,
                INTELDIALECT => a.intel = true,
                UNWIND => a.can_unwind = true,
                _ => break,
            }
            self.next();
        }
        a.template = self.string()?.into();
        self.expect(b',')?;
        a.constraints = self.string()?.into();
        Ok(a)
    }
    /// Operand bundles. Those of an assumption are only facts.
    fn bundles(&mut self, assume: bool) -> R {
        let mut l = self.l;
        l.next();
        if !assume && l.k == K::Str {
            return Err(format!("operand bundle \"{}\" is not supported", String::from_utf8_lossy(l.text())).into());
        }
        self.skip_group()
    }
}
