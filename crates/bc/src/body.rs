//! Function bodies: from records with relative value numbers to instructions.
use crate::bits::{Cursor, Entry, R, Rec, Shape, Sub, Word, bad, signed, truncated};
use crate::init::{Global, Item, Space};
use crate::md::MdBlock;
use crate::module::{Bundle, Shared, Sigs, Todo, signature};
use crate::table::{Const, Consts, CstKind, bin_op, cast_op, fast_math, gep_flags, is_data};
use crate::tbaa::Tbaa;
use zeus_ir::lower::{At, Cst, IntrinKind, Lowered};
use zeus_ir::util::Map;
use zeus_ir::*;

/// Entries of the value table from there on are not values yet.
const LAZY: u32 = 1 << 31;
/// Not even seen: a value defined further on, that nothing has named so far.
const UNSET: u32 = u32::MAX;

/// Reads bodies one after the other, on one thread.
pub struct Worker<'s, 'a, 'i> {
    pub sh: &'s Shared<'a, 'i>,
    pub ctx: &'s Ctx,
    f: Func,
    /// `Val` by value id: those of the module, the parameters, the constants, then the instructions. Constants are made at their
    /// first use.
    vals: Vec<u32>,
    /// Entries of the module that were made for this function.
    touched: Vec<u32>,
    /// Id of the next instruction that has a result.
    next: u32,
    consts: Consts,
    /// Id of the first of `consts`.
    first: u32,
    cur: Block,
    nblocks: u32,
    /// Number of instructions when the current record started.
    pub(crate) mark: usize,
    /// Bits left in the function: no valid id is further than that.
    room: usize,
    copies: bool,
    expects: bool,
    no_builtins: bool,
    ret: Ty,
    /// Value of each instruction record, for the metadata that comes after.
    pub(crate) insts: Vec<Val>,
    /// Records that made several loads or stores, in order: number of the record, first value, and one past the last.
    pub(crate) many: Vec<(u32, u32, u32)>,
    /// Phi inputs that take instructions: place in `extra`, predecessor, value id.
    phis: Vec<(u32, Block, u32)>,
    /// Edges that went away with an invoke: from, to.
    cut: Vec<(Block, Block)>,
    /// Switches on more than 64 bits: block, value, default, cases.
    wide: Vec<(Block, Val, Block, Vec<(Val, Block)>)>,
    bundle: Option<u32>,
    args: Vec<Val>,
    path: Vec<u32>,
    cases: Vec<(u64, Block)>,
    sigs: Sigs,
    /// Signatures the context does not have, numbered after its own in the order this thread meets them.
    pub new_sigs: Vec<Sig>,
    known_sigs: Map<Sig, SigId>,
    /// Where they are used in this function.
    late: Vec<Late>,
    pairs: Map<Ty, Ty>,
    pub(crate) md: MdBlock<'i>,
    pub(crate) aliases: lower::AliasTable,
    pub tbaa: Tbaa,
    pub(crate) recs: [Rec; 2],
    pub(crate) places: crate::debug::Reader,
    /// The subprogram of this function.
    pub(crate) own_places: Option<u32>,
}

/// A body, and what must be set once all are known.
pub struct Body {
    pub f: Func,
    /// Signatures are numbers of the worker's, when they are not below those of the context.
    pub late: Vec<Late>,
    /// Blocks whose address is a constant of this function.
    pub addrs: Vec<(Sym, Block)>,
}

/// What waits for the context to be writable again.
#[derive(Copy, Clone)]
pub enum Late {
    /// A signature, in `c` of a call.
    Call(Val),
    /// A signature, in one of [`Func::asms`].
    Asm(u32),
    /// The type of an alloca of that many elements: `c` holds the type of one.
    Array(Val, u64),
}

fn space<'x>(sh: &'x Shared, ctx: &'x Ctx, first: u32, local: &'x Consts) -> Space<'x> {
    Space { work: &sh.work, types: &ctx.types, globals: &sh.globals, module: &sh.consts, first, local }
}

impl<'s, 'a, 'i> Worker<'s, 'a, 'i> {
    pub fn new(sh: &'s Shared<'a, 'i>, ctx: &'s Ctx, any: SigId) -> Worker<'s, 'a, 'i> {
        Worker {
            sh,
            ctx,
            f: {
                let mut f = Func::new(ctx, Sym(0), any);
                f.take();
                f
            },
            vals: vec![LAZY; sh.globals.len() + sh.consts.list.len()],
            touched: Vec::new(),
            next: 0,
            consts: Consts::default(),
            first: 0,
            cur: Block(0),
            nblocks: 0,
            mark: 0,
            room: 0,
            copies: false,
            expects: false,
            no_builtins: false,
            ret: Ty::VOID,
            insts: Vec::new(),
            many: Vec::new(),
            phis: Vec::new(),
            cut: Vec::new(),
            wide: Vec::new(),
            bundle: None,
            args: Vec::new(),
            path: Vec::new(),
            cases: Vec::new(),
            sigs: Sigs::default(),
            new_sigs: Vec::new(),
            known_sigs: Map::default(),
            late: Vec::new(),
            pairs: Map::default(),
            md: MdBlock::default(),
            aliases: Default::default(),
            tbaa: Tbaa::new(sh.md.len()),
            recs: Default::default(),
            places: Default::default(),
            own_places: None,
        }
    }

    pub fn read(&mut self, t: &Todo, rec: &mut Rec) -> R<Body> {
        let nmod = self.sh.globals.len() + self.sh.consts.list.len();
        if !self.f.insts.is_empty() || !self.f.blocks.is_empty() {
            // What is left of a function that could not be read.
            self.f.take();
        }
        self.f.restart(self.ctx, t.sym, t.sig);
        let f = &mut self.f;
        f.personality = t.personality;
        self.no_builtins = false;
        if let Some(l) = self.sh.attrs.get(t.attrs)? {
            if let Some(why) = l.refused {
                return bad(format!("{why} is not supported"));
            }
            f.attrs = l.func.f;
            if l.func.no_builtins {
                f.attrs.set(FnAttr::NOBUILTIN);
                self.no_builtins = true;
            }
        }
        self.ret = self.ctx.get_sig(t.sig).ret;
        for &id in &self.touched {
            self.vals[id as usize] = LAZY;
        }
        self.touched.clear();
        self.vals.truncate(nmod);
        self.vals.extend(0..self.f.nparams);
        self.next = self.vals.len() as u32;
        self.first = u32::MAX;
        (self.cur, self.nblocks) = (Block(0), 0);
        (self.copies, self.expects, self.bundle) = (false, false, None);
        self.consts.clear();
        self.insts.clear();
        self.many.clear();
        self.phis.clear();
        self.cut.clear();
        self.wide.clear();
        self.md.clear();
        self.md.first = self.sh.md.len();
        self.aliases.clear();
        self.tbaa.next_func();

        self.late.clear();
        self.no_places();
        self.records(t.sub, rec)?;
        self.finish_places()?;

        if self.cur.0 != self.nblocks || self.nblocks == 0 {
            return bad("bitcode: a block without terminator");
        }
        if self.next as usize != self.vals.len() {
            return bad("bitcode: use of a value that is never defined");
        }
        self.late_phis()?;
        for &(from, to) in &self.cut {
            self.f.remove_phi_pred(to, from, false);
        }
        for (from, on, default, cases) in self.wide.drain(..) {
            lower::wide_switch(&mut self.f, from, on, default, &cases);
        }
        if self.expects {
            lower::lower_expects(&mut self.f);
        } else if self.copies {
            lower::forward_copies(&mut self.f);
        }
        let addrs = block_addresses(self.sh, &self.consts)?;
        Ok(Body { f: self.f.take(), late: std::mem::take(&mut self.late), addrs })
    }

    fn records(&mut self, sub: Sub, rec: &mut Rec) -> R<()> {
        let sh = self.sh;
        let mut cur = Cursor::new(sh.data, 0);
        let mut block = cur.enter(sub, sh.info);
        loop {
            // The usual records come from a single word. Anything unusual about one leaves it to the general way.
            let (id, mut w) = cur.word(&block);
            let shape = if id < 32 { sh.shapes[id] } else { Shape::Other };
            if shape != Shape::Other && self.cur.0 < self.nblocks && self.bundle.is_none() {
                self.mark = self.f.insts.len();
                if self.usual(shape, &mut w, &mut cur)? {
                    cur.take(w);
                    if cur.pos > sub.end {
                        return truncated();
                    }
                    continue;
                }
            }
            let code = match cur.next(&mut block, rec)? {
                Entry::Record(code) => code,
                Entry::End => return Ok(()),
                Entry::Block(s) => {
                    let c = &mut Cursor::new(sh.data, 0);
                    match s.id {
                        11 => {
                            let had = self.consts.list.len();
                            if had == 0 {
                                self.first = self.next;
                            }
                            // They come right after the parameters, before any instruction.
                            if self.first + had as u32 != self.next || self.next as usize != self.vals.len() {
                                return truncated();
                            }
                            self.consts.read(c, s, sh.info, rec, &sh.tys, &self.ctx.types)?;
                            // Some functions and variables come on top.
                            self.f.reserve_consts(self.consts.list.len() + 8);
                            self.vals.resize(self.vals.len() + self.consts.list.len() - had, LAZY);
                            self.next = self.vals.len() as u32;
                        }
                        15 => self.md.index(c, s, sh.info, rec)?,
                        16 => self.attachments(c, s, rec)?,
                        _ => {}
                    }
                    cur.pos = s.end;
                    continue;
                }
            };
            self.room = sub.end - cur.pos;
            if !matches!(code, 33 | 35) {
                self.mark = self.f.insts.len();
            }
            self.record(code, &rec.v)?;
        }
    }

    // ---- values ----

    /// The value with that id, already defined.
    #[inline(always)]
    fn known(&mut self, id: u32) -> R<Val> {
        let v = self.vals[id as usize];
        if v < LAZY { Ok(Val(v)) } else { self.constant(id) }
    }
    /// Makes a constant, or the instructions it takes, right here.
    #[inline(never)]
    fn constant(&mut self, id: u32) -> R<Val> {
        let s = space(self.sh, self.ctx, self.first, &self.consts);
        let (v, fixed) = build(&s, &mut self.f, At::End(self.cur), id, 0)?;
        if fixed {
            // Can be used again anywhere in the function.
            self.vals[id as usize] = v.0;
            if (id as usize) < self.sh.globals.len() + self.sh.consts.list.len() {
                self.touched.push(id);
            }
        } else if self.cur.0 >= self.nblocks {
            return bad("bitcode: an instruction out of any block");
        }
        Ok(v)
    }
    /// A value defined further on: a place is kept for it.
    #[inline(never)]
    fn forward(&mut self, id: u32, ty: Ty) -> R<Val> {
        let at = id as usize;
        if at >= self.vals.len() {
            if (id - self.next) as usize > self.room {
                return bad("bitcode: use of a value that is never defined");
            }
            self.vals.resize(at + 1, UNSET);
        }
        if self.vals[at] == UNSET {
            if !is_data(&self.ctx.types, ty) {
                return bad("bitcode: invalid type of a value");
            }
            self.vals[at] = self.f.detached(Inst { ty, ..Inst::NOP }).0;
        }
        let v = Val(self.vals[at]);
        if self.f.ty(v) != ty { bad("bitcode: a value used with two types") } else { Ok(v) }
    }
    /// An operand written with its type when it is defined further on.
    #[inline(always)]
    fn pair(&mut self, r: &[u64], at: &mut usize) -> R<(Val, Ty)> {
        let Some(&x) = r.get(*at) else { return short() };
        *at += 1;
        let id = self.next.wrapping_sub(x as u32);
        if id < self.next {
            let v = self.known(id)?;
            return Ok((v, self.f.ty(v)));
        }
        let Some(&t) = r.get(*at) else { return short() };
        *at += 1;
        let ty = self.sh.tys.get(t)?;
        Ok((self.forward(id, ty)?, ty))
    }
    /// An operand whose type is known from elsewhere.
    #[inline(always)]
    fn value(&mut self, x: u64, ty: Ty) -> R<Val> {
        self.by_id(self.next.wrapping_sub(x as u32), ty)
    }
    #[inline(always)]
    fn by_id(&mut self, id: u32, ty: Ty) -> R<Val> {
        if id < self.next {
            let v = self.known(id)?;
            return if self.f.ty(v) == ty { Ok(v) } else { mismatch() };
        }
        self.forward(id, ty)
    }
    #[inline(always)]
    fn pop(&mut self, r: &[u64], at: &mut usize, ty: Ty) -> R<Val> {
        let Some(&x) = r.get(*at) else { return short() };
        *at += 1;
        self.value(x, ty)
    }
    #[inline(always)]
    fn block(&self, n: u64) -> R<Block> {
        // Nothing jumps to the entry.
        if n == 0 || n >= self.nblocks as u64 { bad("bitcode: invalid block number") } else { Ok(Block(n as u32)) }
    }

    /// `v` is the next numbered value.
    #[inline(always)]
    fn define(&mut self, v: Val) -> R<Val> {
        let at = self.next as usize;
        self.next += 1;
        if at == self.vals.len() {
            self.vals.push(v.0);
            return Ok(v);
        }
        self.bind(at, v)
    }
    /// The same when something may already refer to it.
    #[inline(never)]
    fn bind(&mut self, at: usize, v: Val) -> R<Val> {
        let p = std::mem::replace(&mut self.vals[at], v.0);
        if p == UNSET {
            return Ok(v);
        }
        let p = Val(p);
        self.vals[at] = p.0;
        if self.f.ty(p) != self.f.ty(v) {
            return mismatch();
        }
        let f = &mut self.f;
        if v.ix() >= self.mark && v.ix() + 1 == f.insts.len() && !f.block_of(v).is_none() {
            // The instruction itself moves to the place that was kept.
            let b = f.block_of(v);
            f.unlink(v);
            f.links.pop();
            f.insts[p.ix()] = f.insts.pop().unwrap();
            f.place_last(b, p);
        } else {
            f.insts[p.ix()] = lower::copy(f.ty(v), v);
            f.place_last(self.cur, p);
            self.copies = true;
        }
        Ok(p)
    }

    // ---- instructions ----

    /// [`Func::push`] in the current block, always inlined: the instruction is then written in place, field by field, instead of
    /// being copied from the stack before its parts have reached it.
    #[inline(always)]
    fn push(&mut self, i: Inst) -> Val {
        let f = &mut self.f;
        let v = Val(f.insts.len() as u32);
        f.insts.push(i);
        let b = &mut f.blocks[self.cur.ix()];
        let last = std::mem::replace(&mut b.last, v);
        if last.is_none() {
            b.first = v;
        } else {
            f.links[last.ix()].next = v;
        }
        f.links.push(Link { prev: last, next: Val::NONE, block: self.cur });
        v
    }
    /// Adds an instruction without result.
    #[inline(always)]
    fn put(&mut self, i: Inst) {
        let v = self.push(i);
        self.insts.push(v);
    }
    /// Adds an instruction with a result.
    #[inline(always)]
    fn set(&mut self, i: Inst) -> R<()> {
        let v = self.push(i);
        let v = self.define(v)?;
        self.insts.push(v);
        Ok(())
    }
    /// The same, unless it only stands for another value.
    #[inline(always)]
    fn set_or_copy(&mut self, i: Inst) -> R<()> {
        match lower::copy_of(&i) {
            None => self.set(i),
            Some(v) => {
                self.define(v)?;
                self.insts.push(Val::NONE);
                Ok(())
            }
        }
    }
    /// Adds a terminator.
    #[inline(always)]
    fn end(&mut self, i: Inst) {
        self.put(i);
        self.cur.0 += 1;
    }

    /// A record of a known shape. False, with nothing done, if it must be read the general way.
    #[inline(always)]
    fn usual(&mut self, shape: Shape, w: &mut Word, cur: &mut Cursor) -> R<bool> {
        // An operand already defined: the only kind these abbreviations are made for.
        macro_rules! old {
            ($($rel:ident),*) => {
                if !w.fits() $(|| self.next.wrapping_sub($rel as u32) >= self.next)* {
                    return Ok(false);
                }
                $(let $rel = self.known(self.next - $rel as u32)?;)*
            };
        }
        match shape {
            Shape::Load(t) => {
                let (p, ty, align, volatile) = (w.vbr6(), w.fixed(t), w.vbr4(), w.fixed(1));
                old!(p);
                let ty = self.sh.tys.data(ty)?;
                let mem = Mem::plain(self.align(align, ty)?);
                self.load(p, self.f.ty(p), ty, mem, volatile)?;
            }
            Shape::Store => {
                let (p, v, align, volatile) = (w.vbr6(), w.vbr6(), w.vbr4(), w.fixed(1));
                old!(p, v);
                let ty = self.f.ty(v);
                let mem = Mem::plain(self.align(align, ty)?);
                self.store(p, self.f.ty(p), v, ty, mem, volatile)?;
            }
            Shape::Gep(n, t) => {
                let (flags, ty, count) = (w.fixed(n), w.fixed(t), w.vbr6());
                if !w.fits() || count == 0 || count > 16 {
                    return Ok(false);
                }
                let start = cur.pos;
                cur.take(*w);
                *w = Word::default();
                let mut ids = [0u32; 16];
                let ids = &mut ids[..count as usize];
                let mut ok = true;
                for id in ids.iter_mut() {
                    *id = self.next.wrapping_sub(cur.vbr6() as u32);
                    ok &= *id < self.next;
                }
                if !ok {
                    cur.pos = start;
                    return Ok(false);
                }
                let elem = self.sh.tys.data(ty)?;
                let base = self.known(ids[0])?;
                let mut idx = std::mem::take(&mut self.args);
                idx.clear();
                for &id in &ids[1..] {
                    idx.push(self.known(id)?);
                }
                self.gep(elem, base, idx, flags)?;
            }
            Shape::Br => {
                let to = w.vbr6();
                old!();
                let to = self.block(to)?;
                self.end(Inst::br(to));
            }
            Shape::CondBr => {
                let (t, f, c) = (w.vbr6(), w.vbr6(), w.vbr6());
                old!(c);
                let (t, f) = (self.block(t)?, self.block(f)?);
                if self.f.ty(c) != Ty::I1 {
                    return mismatch();
                }
                self.end(Inst::cond_br(c, t, f));
            }
            Shape::Cmp(n) => {
                let (a, b, p) = (w.vbr6(), w.vbr6(), w.fixed(n));
                old!(a, b);
                self.compare(a, b, p, 0)?;
            }
            Shape::Cast(t, n) => {
                let (a, ty, op) = (w.vbr6(), w.fixed(t), w.fixed(n));
                old!(a);
                let i = cast(&mut self.f, At::End(self.cur), op, a, self.sh.tys.get(ty)?, 0)?;
                self.set_or_copy(i)?;
            }
            Shape::Bin(n) => {
                let (a, b, op) = (w.vbr6(), w.vbr6(), w.fixed(n));
                old!(a, b);
                self.binary(op, a, b, 0)?;
            }
            Shape::BinFlags(n, m) => {
                let (a, b, op, flags) = (w.vbr6(), w.vbr6(), w.fixed(n), w.fixed(m));
                old!(a, b);
                self.binary(op, a, b, flags)?;
            }
            Shape::RetVoid if self.ret.is_void() => self.end(Inst::ret(Val::NONE)),
            Shape::Ret => {
                let v = w.vbr6();
                old!(v);
                if self.f.ty(v) != self.ret {
                    return mismatch();
                }
                self.end(Inst::ret(v));
            }
            Shape::Unreachable => self.end(Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0)),
            Shape::RetVoid | Shape::Other => return Ok(false),
        }
        Ok(true)
    }
    #[inline(always)]
    fn gep(&mut self, elem: Ty, base: Val, idx: Vec<Val>, flags: u64) -> R<()> {
        if !self.f.ty(base).scalar().is_ptr() {
            return mismatch();
        }
        if self.f.ty(base).is_ptr()
            && let Some((var, scale, disp)) = self.one_step(elem, &idx)?
            && (disp != 0 || !var.is_none())
        {
            self.args = idx;
            return self.set(Inst::gep(base, var, scale, disp).with(gep_flags(flags)));
        }
        let i = lower::gep(&self.ctx.types, &mut self.f, At::End(self.cur), elem, base, &idx, gep_flags(flags))?;
        self.args = idx;
        self.set_or_copy(i)
    }
    /// The address computations that take one instruction: constants and one 64-bit index at most. Same result as [`lower::gep`],
    /// which does all the others.
    #[inline(always)]
    fn one_step(&self, elem: Ty, idx: &[Val]) -> R<Option<(Val, u16, i32)>> {
        let types = &self.ctx.types;
        let (mut ty, mut disp, mut var, mut scale) = (elem, 0i64, Val::NONE, 0);
        for (n, &v) in idx.iter().enumerate() {
            let i = self.f.inst(v);
            if i.op == Op::IConst {
                let k = sext(i.imm(), i.ty.bits());
                if n == 0 {
                    disp = if k == 0 { 0 } else { k.wrapping_mul(types.size(ty) as i64) };
                    continue;
                }
                if !ty.is_agg() {
                    return Ok(None);
                }
                if k < 0 || k as u64 >= types.fields(ty) {
                    // Allowed in an array; a mistake in a struct.
                    return Ok(None);
                }
                let (t, off) = types.field(ty, k as u64);
                (ty, disp) = (t, disp.wrapping_add(off as i64));
            } else {
                if !var.is_none() || i.ty != Ty::I64 {
                    return Ok(None);
                }
                if n > 0 {
                    match ty.is_agg().then(|| types.def(ty)) {
                        Some(&TypeDef::Array { elem, .. }) => ty = elem,
                        _ => return Ok(None),
                    }
                }
                let size = types.size(ty);
                if size == 0 || size > u16::MAX as u64 {
                    return Ok(None);
                }
                (var, scale) = (v, size as u16);
            }
        }
        Ok(i32::try_from(disp).ok().map(|d| (var, scale, d)))
    }
    #[inline(always)]
    fn compare(&mut self, a: Val, b: Val, p: u64, flags: u64) -> R<()> {
        let ty = self.f.ty(a);
        if self.f.ty(b) != ty {
            return mismatch();
        }
        let s = ty.scalar();
        let mut i = Inst::bin(Op::ICmp, Ty::I1, a, b);
        match p {
            32..=41 if s.is_int_or_ptr() => i.sub = p as u16 - 32,
            0..=15 if s.is_float() => {
                i.op = Op::FCmp;
                i.sub = p as u16;
                i.flags = fast_math(flags);
            }
            _ => return bad("bitcode: invalid comparison"),
        }
        if ty.is_vec() {
            i.ty = ty.with_scalar(Ty::I1);
        }
        self.set(i)
    }
    #[inline(always)]
    fn binary(&mut self, op: u64, a: Val, b: Val, flags: u64) -> R<()> {
        let ty = self.f.ty(a);
        if self.f.ty(b) != ty {
            return mismatch();
        }
        let s = ty.scalar();
        match bin_op(op, s.is_float(), flags) {
            Some((op, fl)) if s.is_float() || s.is_int() => self.set(Inst::bin(op, ty, a, b).with(fl)),
            _ => bad("bitcode: invalid operation"),
        }
    }

    fn record(&mut self, code: u32, r: &[u64]) -> R<()> {
        if self.cur.0 >= self.nblocks && !matches!(code, 1 | 33 | 35 | 60..=66) {
            return bad("bitcode: an instruction out of any block");
        }
        if self.bundle.is_some() && !matches!(code, 34 | 5 | 13 | 55) {
            return bad("bitcode: operand bundles without a call");
        }
        let at = &mut 0;
        match code {
            // LOAD: [pointer, type, align, volatile]
            20 => {
                let (p, pt) = self.pair(r, at)?;
                let &[ty, align, volatile] = &r[*at..] else { return short() };
                let ty = self.sh.tys.data(ty)?;
                let mem = Mem::plain(self.align(align, ty)?);
                self.load(p, pt, ty, mem, volatile)
            }
            // STORE: [pointer, value, align, volatile]
            44 => {
                let (p, pt) = self.pair(r, at)?;
                let (v, ty) = self.pair(r, at)?;
                let &[align, volatile] = &r[*at..] else { return short() };
                let mem = Mem::plain(self.align(align, ty)?);
                self.store(p, pt, v, ty, mem, volatile)
            }
            // GEP: [flags, type, operands]
            43 => {
                let &[flags, ty, ..] = r else { return short() };
                *at = 2;
                let elem = self.sh.tys.data(ty)?;
                let (base, _) = self.pair(r, at)?;
                let mut idx = std::mem::take(&mut self.args);
                idx.clear();
                while *at < r.len() {
                    idx.push(self.pair(r, at)?.0);
                }
                self.gep(elem, base, idx, flags)
            }
            // BR: [block], or [if true, if false, condition]
            11 => {
                match *r {
                    [to] => {
                        let to = self.block(to)?;
                        self.end(Inst::br(to));
                    }
                    [t, f, c] => {
                        let (t, f) = (self.block(t)?, self.block(f)?);
                        let c = self.value(c, Ty::I1)?;
                        self.end(Inst::cond_br(c, t, f));
                    }
                    _ => return short(),
                }
                Ok(())
            }
            34 => self.call(r),
            // CMP2: [left, right, predicate, fast-math or samesign]
            28 | 9 => {
                let (a, ty) = self.pair(r, at)?;
                let b = self.pop(r, at, ty)?;
                let Some(&p) = r.get(*at) else { return short() };
                self.compare(a, b, p, r.get(*at + 1).copied().unwrap_or(0))
            }
            // CAST: [value, type, operation, flags]
            3 => {
                let (a, _) = self.pair(r, at)?;
                let (Some(&to), Some(&op)) = (r.get(*at), r.get(*at + 1)) else { return short() };
                let to = self.sh.tys.get(to)?;
                let i = cast(&mut self.f, At::End(self.cur), op, a, to, r.get(*at + 2).copied().unwrap_or(0))?;
                self.set_or_copy(i)
            }
            // BINOP: [left, right, operation, flags]
            2 => {
                let (a, ty) = self.pair(r, at)?;
                let b = self.pop(r, at, ty)?;
                let Some(&op) = r.get(*at) else { return short() };
                self.binary(op, a, b, r.get(*at + 1).copied().unwrap_or(0))
            }
            // PHI: [type, (value, block)..., fast-math]
            16 => self.phi(r),
            // ALLOCA: [type, type of the count, count, flags and align, space]
            19 => self.alloca(r),
            // RET
            10 => {
                let mut v = Val::NONE;
                if !r.is_empty() {
                    let ty;
                    (v, ty) = self.pair(r, at)?;
                    if ty != self.ret {
                        return mismatch();
                    }
                } else if !self.ret.is_void() {
                    return mismatch();
                }
                self.end(Inst::ret(v));
                Ok(())
            }
            15 => {
                self.end(Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
                Ok(())
            }
            _ => self.rare(code, r),
        }
    }

    #[inline(never)]
    fn rare(&mut self, code: u32, r: &[u64]) -> R<()> {
        let at = &mut 0;
        let types = &self.ctx.types;
        match code {
            // DECLAREBLOCKS
            1 => {
                let n = r.first().copied().unwrap_or(0);
                // A terminator takes some bits at least.
                if n == 0 || n > self.room as u64 || self.nblocks != 0 {
                    return truncated();
                }
                self.nblocks = n as u32;
                self.f.blocks.resize(n as usize, BlockData { first: Val::NONE, last: Val::NONE });
                self.f.layout.extend((0..n as u32).map(Block));
                Ok(())
            }
            // Positions in the source, debug records, and the list of functions that take the address of blocks here.
            33 => self.debug_loc(None),
            35 => self.debug_loc(Some(r)),
            60..=66 => Ok(()),
            // VSELECT: [if true, if false, condition, fast-math]
            29 => {
                let (a, ty) = self.pair(r, at)?;
                let b = self.pop(r, at, ty)?;
                let (c, ct) = self.pair(r, at)?;
                if ct.scalar() != Ty::I1 || (ct.is_vec() && ct.lanes() != ty.lanes()) || !is_data(types, ty) {
                    return mismatch();
                }
                let fast = if ty.scalar().is_float() { fast_math(r.get(*at).copied().unwrap_or(0)) } else { Fl::NONE };
                self.set(Inst::select(ty, c, a, b).with(fast))
            }
            // SWITCH: [type, value, default, (value id, block)...]
            12 => {
                let &[ty, x, default, ref list @ ..] = r else { return short() };
                if list.len() % 2 != 0 || ty >> 16 == 0x4b5 {
                    return truncated();
                }
                let ty = self.sh.tys.get(ty)?;
                if !ty.is_int() {
                    return mismatch();
                }
                let on = self.value(x, ty)?;
                let default = self.block(default)?;
                if ty.bits() > 64 {
                    // Turned into comparisons once the phis are known.
                    let mut cases = Vec::with_capacity(list.len() / 2);
                    for c in list.chunks_exact(2) {
                        cases.push((self.by_id(c[0] as u32, ty)?, self.block(c[1])?));
                    }
                    self.wide.push((self.cur, on, default, cases));
                    self.end(Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
                    return Ok(());
                }
                let mut cases = std::mem::take(&mut self.cases);
                cases.clear();
                for c in list.chunks_exact(2) {
                    let s = space(self.sh, self.ctx, self.first, &self.consts);
                    let v = match s.get(c[0] as u32) {
                        Some(Item::Cst(k, _)) if k.ty == ty && k.kind == CstKind::Bits => k.imm(),
                        Some(Item::Cst(k, _)) if k.ty == ty && k.kind == CstKind::Null => 0,
                        _ => return bad("bitcode: invalid switch"),
                    };
                    cases.push((v, self.block(c[1])?));
                }
                let i = self.f.switch(on, default, &cases);
                self.cases = cases;
                self.end(i);
                Ok(())
            }
            // INDIRECTBR: [type, address, blocks...]
            31 => {
                let &[_, x, ref list @ ..] = r else { return short() };
                let v = self.value(x, Ty::PTR)?;
                let off = self.f.extra.len() as u32;
                for &b in list {
                    let b = self.block(b)?;
                    self.f.extra.push(b.0);
                }
                self.end(Inst::new(Op::IndirectBr, Ty::VOID, v.0, list.len() as u32, off));
                Ok(())
            }
            5 | 13 => self.invoke(r),
            // UNOP: [value, operation, fast-math]
            56 => {
                let (a, ty) = self.pair(r, at)?;
                if r.get(*at) != Some(&0) || !ty.scalar().is_float() {
                    return bad("bitcode: invalid operation");
                }
                self.set(Inst::un(Op::FNeg, ty, a).with(fast_math(r.get(*at + 1).copied().unwrap_or(0))))
            }
            58 => {
                let (a, ty) = self.pair(r, at)?;
                self.set(Inst::un(Op::Freeze, ty, a))
            }
            // EXTRACTVAL: [aggregate, path...]; INSERTVAL: [aggregate, value, path...]
            26 | 27 => {
                let (a, _) = self.pair(r, at)?;
                let v = if code == 27 { Some(self.pair(r, at)?) } else { None };
                self.path.clear();
                self.path.extend(r[*at..].iter().map(|&i| i.min(u32::MAX as u64) as u32));
                let (f, end) = (&mut self.f, At::End(self.cur));
                let i = match v {
                    None => lower::extract_path(types, f, end, a, &self.path)?,
                    Some((v, ty)) => {
                        if lower::path_type(types, f.ty(a), &self.path)? != ty {
                            return mismatch();
                        }
                        lower::insert_path(types, f, end, a, v, &self.path)?
                    }
                };
                self.set(i)
            }
            // EXTRACTELT: [vector, index]
            6 => {
                let ((v, ty), (i, it)) = (self.pair(r, at)?, self.pair(r, at)?);
                if !ty.is_vec() || !it.is_int() {
                    return mismatch();
                }
                self.set(Inst::new(Op::ExtractElt, ty.scalar(), v.0, i.0, 0))
            }
            // INSERTELT: [vector, value, index]
            7 => {
                let (v, ty) = self.pair(r, at)?;
                let x = self.pop(r, at, ty.scalar())?;
                let (i, it) = self.pair(r, at)?;
                if !ty.is_vec() || !it.is_int() {
                    return mismatch();
                }
                self.set(Inst::new(Op::InsertElt, ty, v.0, x.0, i.0))
            }
            // SHUFFLEVEC: [vector, vector, mask]
            8 => {
                let (a, ty) = self.pair(r, at)?;
                let b = self.pop(r, at, ty)?;
                let Some(&m) = r.get(*at) else { return short() };
                let s = space(self.sh, self.ctx, self.first, &self.consts);
                let i = shuffle(&s, &mut self.f, a, b, ty, self.next.wrapping_sub(m as u32))?;
                self.set(i)
            }
            // LOADATOMIC: [pointer, type, align, volatile, ordering, scope]
            41 => {
                let (p, pt) = self.pair(r, at)?;
                let &[ty, align, volatile, order, scope] = &r[*at..] else { return short() };
                let ty = self.sh.tys.data(ty)?;
                let mem = self.atomic(align, ty, order, 0, scope)?;
                self.load(p, pt, ty, mem, volatile)
            }
            // STOREATOMIC: [pointer, value, align, volatile, ordering, scope]
            45 => {
                let (p, pt) = self.pair(r, at)?;
                let (v, ty) = self.pair(r, at)?;
                let &[align, volatile, order, scope] = &r[*at..] else { return short() };
                let mem = self.atomic(align, ty, order, 0, scope)?;
                self.store(p, pt, v, ty, mem, volatile)
            }
            // CMPXCHG: [pointer, expected, new, volatile, ordering, scope, ordering on failure, weak, align]
            46 => {
                let (p, pt) = self.pair(r, at)?;
                let (e, ty) = self.pair(r, at)?;
                let n = self.pop(r, at, ty)?;
                let &[volatile, order, scope, fail, weak, ref align @ ..] = &r[*at..] else { return short() };
                if !pt.is_ptr() || !ty.is_int_or_ptr() {
                    return mismatch();
                }
                let mem = self.atomic(align.first().copied().unwrap_or(0), ty, order, fail, scope)?;
                let mut flags = if volatile != 0 { Fl::VOLATILE } else { Fl::NONE };
                if weak != 0 {
                    flags |= Fl::WEAK;
                }
                let pair = match self.pairs.get(&ty) {
                    Some(&t) => t,
                    None => {
                        let def = TypeDef::Struct { fields: [ty, Ty::I1].into(), packed: false };
                        let Some(t) = types.find(&def) else { return bad("bitcode: missing type of a cmpxchg") };
                        self.pairs.insert(ty, t);
                        t
                    }
                };
                self.set(Inst { sub: mem.pack(), flags, ..Inst::new(Op::CmpXchg, pair, p.0, e.0, n.0) })
            }
            // ATOMICRMW: [pointer, value, operation, volatile, ordering, scope, align]
            59 => {
                let (p, pt) = self.pair(r, at)?;
                let (v, ty) = self.pair(r, at)?;
                let &[op, volatile, order, scope, ref align @ ..] = &r[*at..] else { return short() };
                if !pt.is_ptr() || !(ty.is_int_or_ptr() || ty.is_float()) {
                    return bad(format!("atomicrmw on {ty:?} is not supported"));
                }
                if op as usize >= Rmw::ALL.len() {
                    return bad("this operation of atomicrmw (fmaximum, fminimum or elementwise) is not supported");
                }
                let mem = self.atomic(align.first().copied().unwrap_or(0), ty, order, 0, scope)?;
                let flags = if volatile != 0 { Fl::VOLATILE } else { Fl::NONE };
                self.set(Inst { sub: mem.pack(), flags, ..Inst::new(Op::AtomicRmw, ty, p.0, v.0, op as u32) })
            }
            // FENCE: [ordering, scope]
            36 => {
                let &[order, scope] = r else { return short() };
                let mem = self.atomic(1, Ty::I8, order, 0, scope)?;
                self.put(Inst { sub: mem.pack(), ..Inst::new(Op::Fence, Ty::VOID, 0, 0, 0) });
                Ok(())
            }
            // LANDINGPAD: [type, cleanup, number, (kind, value)...]
            47 => {
                let &[ty, cleanup, n, ..] = r else { return short() };
                let ty = self.sh.tys.get(ty)?;
                let fields: &[Ty] = &[Ty::PTR, Ty::I32];
                if !(ty.is_agg() && matches!(types.def(ty), TypeDef::Struct { fields: f, .. } if **f == *fields)) {
                    return bad("a landing pad of another type than { ptr, i32 } is not supported");
                }
                if self.f.personality.is_none() {
                    return bad("bitcode: a landing pad in a function without personality");
                }
                *at = 3;
                let mut pads = std::mem::take(&mut self.path);
                pads.clear();
                while *at < r.len() {
                    let kind = r[*at];
                    *at += 1;
                    let (v, _) = self.pair(r, at)?;
                    if kind > 1 || !self.f.op(v).is_const() {
                        return bad("bitcode: invalid landing pad");
                    }
                    pads.extend([kind as u32, v.0]);
                }
                if pads.len() as u64 != n.saturating_mul(2) {
                    return short();
                }
                let off = self.f.add_extra(&pads);
                self.path = pads;
                let flags = if cleanup != 0 { Fl::CLEANUP } else { Fl::NONE };
                self.set(Inst::new(Op::LandingPad, ty, off, n as u32, 0).with(flags))
            }
            39 => {
                let (v, _) = self.pair(r, at)?;
                self.end(Inst::new(Op::Resume, Ty::VOID, v.0, 0, 0));
                Ok(())
            }
            // VAARG: [type of the list, list, type]
            23 => {
                let &[_, x, ty] = r else { return short() };
                let (p, ty) = (self.value(x, Ty::PTR)?, self.sh.tys.get(ty)?);
                if !is_data(types, ty) {
                    return mismatch();
                }
                self.set(Inst::un(Op::VaArg, ty, p))
            }
            // OPERAND_BUNDLE: [tag, values...]: comes before its call.
            55 => {
                let Some(&tag) = r.first() else { return short() };
                match self.sh.bundles.get(tag as usize) {
                    Some(Bundle::Hint) => {}
                    Some(&Bundle::Refused(n)) => self.bundle = Some(n),
                    None => return truncated(),
                }
                Ok(())
            }
            57 => bad("callbr (asm goto) is not supported"),
            48..=52 => bad("Windows exception handling is not supported"),
            4 | 30 | 24 | 37 | 38 | 40 | 42 => bad("bitcode of LLVM 16 or older is not supported"),
            _ => bad(format!("bitcode: unknown instruction code {code}")),
        }
    }

    /// log2 of an alignment written as 1 + log2, or that of the type.
    #[inline(always)]
    fn align(&self, n: u64, ty: Ty) -> R<u8> {
        match n {
            1..=33 => Ok(n as u8 - 1),
            0 => Ok(self.ctx.types.align(ty).trailing_zeros() as u8),
            _ => bad("bitcode: invalid alignment"),
        }
    }
    fn atomic(&self, align: u64, ty: Ty, order: u64, fail: u64, scope: u64) -> R<Mem> {
        let order_of = |n| match n {
            0 => Order::NotAtomic,
            1 => Order::Unordered,
            2 => Order::Monotonic,
            3 => Order::Acquire,
            4 => Order::Release,
            5 => Order::AcqRel,
            _ => Order::SeqCst,
        };
        let single = match self.sh.scopes.get(scope as usize) {
            Some(&Some(s)) => s,
            Some(None) => return bad("this synchronization scope is not supported"),
            // Files without the names only use the first two.
            None if self.sh.scopes.is_empty() && scope < 2 => scope == 0,
            None => return truncated(),
        };
        if order == 0 {
            return bad("bitcode: atomic access without ordering");
        }
        // Without one, an atomic access is aligned on its size.
        let align = if align == 0 { ty.store_bytes().max(1).ilog2() as u8 } else { self.align(align, ty)? };
        Ok(Mem { align, order: order_of(order), fail: order_of(fail), single })
    }
    /// `ty` can be loaded: [`TypeTable::data`] tells. The instruction is made where it goes: were its address ever taken, it
    /// would first be put together on the stack, then read back at once, which stalls.
    #[inline(always)]
    fn load(&mut self, p: Val, pt: Ty, ty: Ty, mem: Mem, volatile: u64) -> R<()> {
        if !pt.is_ptr() {
            return mismatch();
        }
        if ty.is_agg() {
            return self.load_agg(p, ty, mem, volatile);
        }
        self.set(Inst::load(ty, p, mem).with(Fl((volatile != 0) as u8 * Fl::VOLATILE.0)))
    }
    #[inline(always)]
    fn store(&mut self, p: Val, pt: Ty, v: Val, ty: Ty, mem: Mem, volatile: u64) -> R<()> {
        if !pt.is_ptr() {
            return mismatch();
        }
        if ty.is_agg() {
            return self.store_agg(p, v, mem, volatile);
        }
        self.put(Inst::store(v, p, mem).with(Fl((volatile != 0) as u8 * Fl::VOLATILE.0)));
        Ok(())
    }
    #[inline(never)]
    fn load_agg(&mut self, p: Val, ty: Ty, mem: Mem, volatile: u64) -> R<()> {
        let i = Inst::load(ty, p, mem).with(if volatile != 0 { Fl::VOLATILE } else { Fl::NONE });
        let first = self.f.insts.len() as u32;
        let v = lower::load_agg(&self.ctx.types, &mut self.f, At::End(self.cur), ty, p, i)?;
        self.many.push((self.insts.len() as u32, first, self.f.insts.len() as u32));
        self.define(v)?;
        self.insts.push(Val::NONE);
        Ok(())
    }
    #[inline(never)]
    fn store_agg(&mut self, p: Val, v: Val, mem: Mem, volatile: u64) -> R<()> {
        let i = Inst::store(v, p, mem).with(if volatile != 0 { Fl::VOLATILE } else { Fl::NONE });
        let first = self.f.insts.len() as u32;
        if self.is_kept(v) {
            return bad("an aggregate stored before it is computed is not supported");
        }
        lower::store_agg(&self.ctx.types, &mut self.f, At::End(self.cur), v, p, i)?;
        self.many.push((self.insts.len() as u32, first, self.f.insts.len() as u32));
        self.insts.push(Val::NONE);
        Ok(())
    }
    /// Is this the place of a value defined further on?
    fn is_kept(&self, v: Val) -> bool {
        self.f.op(v) == Op::Nop
    }

    fn alloca(&mut self, r: &[u64]) -> R<()> {
        let &[ty, count_ty, count, how, ref space @ ..] = r else { return short() };
        if how & 1 << 6 == 0 {
            return bad("bitcode of LLVM 16 or older is not supported");
        }
        if how & (1 << 5 | 1 << 7) != 0 || space.first().is_some_and(|&s| s != 0) {
            return bad("an alloca with inalloca, swifterror or an address space is not supported");
        }
        let (ty, count_ty) = (self.sh.tys.get(ty)?, self.sh.tys.get(count_ty)?);
        let types = &self.ctx.types;
        if !is_data(types, ty) || !count_ty.is_int() || count_ty.bits() > 64 {
            return mismatch();
        }
        // An absolute id, unlike all the others.
        let n = self.by_id(count as u32, count_ty)?;
        let align = self.align(how & 31 | (how >> 8 & 7) << 5, ty)?;
        let size = types.size(ty);
        let mut i = Inst { sub: align as u16, ..Inst::new(Op::Alloca, Ty::PTR, 0, Val::NONE.0, ty.0) };
        let fixed = self.f.as_iconst(n).and_then(|n| n.checked_mul(size));
        match fixed {
            Some(bytes) if bytes <= u32::MAX as u64 && self.cur.0 == 0 => {
                (i.a, i.b) = (bytes as u32, 0);
            }
            _ => {
                let at = At::End(self.cur);
                let n = match (self.f.as_iconst(n), count_ty.bits()) {
                    (Some(k), _) => self.f.iconst(Ty::I64, k),
                    (None, 64) => n,
                    _ => lower::emit(&mut self.f, at, Inst::un(Op::ZExt, Ty::I64, n)),
                };
                let bytes = match (fixed, size) {
                    (Some(k), _) => self.f.iconst(Ty::I64, k),
                    (None, 1) => n,
                    _ => {
                        let k = self.f.iconst(Ty::I64, size);
                        lower::emit(&mut self.f, at, Inst::bin(Op::Mul, Ty::I64, n, k))
                    }
                };
                (i.b, i.flags) = (bytes.0, Fl::DYNAMIC);
            }
        }
        self.set(i)?;
        if let Some(n) = self.f.as_iconst(n).filter(|&n| n != 1 && !i.flags.has(Fl::DYNAMIC)) {
            self.late.push(Late::Array(*self.insts.last().unwrap(), n));
        }
        Ok(())
    }

    fn phi(&mut self, r: &[u64]) -> R<()> {
        let Some((&ty, list)) = r.split_first() else { return short() };
        let ty = self.sh.tys.get(ty)?;
        if !is_data(&self.ctx.types, ty) || (list.len() % 2 != 0 && !ty.scalar().is_float()) {
            return mismatch();
        }
        // Instructions made for the operands must not sit between phis: none is made here.
        let mut pairs = std::mem::take(&mut self.path);
        pairs.clear();
        let late = self.phis.len();
        for p in list.chunks_exact(2) {
            let id = self.next.wrapping_sub(signed(p[0]) as u32);
            let from = if p[1] == 0 { Block(0) } else { self.block(p[1])? };
            let v = if id < self.next && self.vals[id as usize] >= LAZY && !self.is_plain(id)? {
                if space(self.sh, self.ctx, self.first, &self.consts).ty(id) != Some(ty) {
                    return mismatch();
                }
                self.phis.push((pairs.len() as u32, from, id));
                Val::NONE
            } else {
                self.by_id(id, ty)?
            };
            pairs.extend([v.0, from.0]);
        }
        let off = self.f.add_extra(&pairs);
        for p in &mut self.phis[late..] {
            p.0 += off;
        }
        self.path = pairs;
        self.set(Inst::new(Op::Phi, ty, off, (list.len() / 2) as u32, 0))
    }
    /// Can this constant be made without instructions?
    fn is_plain(&self, id: u32) -> R<bool> {
        plain(&space(self.sh, self.ctx, self.first, &self.consts), id, 0)
    }
    /// Computes the phi inputs that take instructions, at the end of the block they come from.
    fn late_phis(&mut self) -> R<()> {
        let mut done: Map<(Block, u32), Val> = Map::default();
        for (at, from, id) in std::mem::take(&mut self.phis) {
            let v = match done.get(&(from, id)) {
                Some(&v) => v,
                None => {
                    let s = space(self.sh, self.ctx, self.first, &self.consts);
                    let before = At::Before(self.f.term(from));
                    let v = build(&s, &mut self.f, before, id, 0)?.0;
                    done.insert((from, id), v);
                    v
                }
            };
            self.f.extra[at as usize] = v.0;
        }
        Ok(())
    }

    // ---- calls ----

    /// CALL: [attributes, convention and flags, fast-math, function type, callee, arguments...]
    fn call(&mut self, r: &[u64]) -> R<()> {
        let &[attrs, how, ..] = r else { return short() };
        let mut at = 2;
        let mut fast = Fl::NONE;
        if how >> 17 & 1 != 0 {
            fast = fast_math(r.get(at).copied().unwrap_or(0));
            at += 1;
        }
        let mut flags = Fl::NONE;
        if how >> 14 & 1 != 0 {
            flags |= Fl::MUSTTAIL;
        } else if how >> 16 & 1 != 0 {
            flags |= Fl::NOTAIL;
        } else if how & 1 != 0 {
            flags |= Fl::TAIL;
        }
        let explicit = how >> 15 & 1 != 0;
        self.any_call(r, at, attrs, how >> 1 & 0x3ff, explicit, fast, flags, None)
    }
    /// INVOKE: [attributes, convention and flags, normal block, unwind block, function type, callee, arguments...]
    fn invoke(&mut self, r: &[u64]) -> R<()> {
        let &[attrs, how, normal, unwind, ..] = r else { return short() };
        let to = [self.block(normal)?, self.block(unwind)?];
        self.any_call(r, 4, attrs, how & 0x3ff, how >> 13 & 1 != 0, Fl::NONE, Fl::NONE, Some(to))?;
        self.cur.0 += 1;
        Ok(())
    }

    #[allow(clippy::too_many_arguments)]
    fn any_call(
        &mut self, r: &[u64], mut at: usize, attrs: u64, cc: u64, explicit: bool, fast: Fl, flags: Fl, to: Option<[Block; 2]>,
    ) -> R<()> {
        let (sh, ctx) = (self.sh, self.ctx);
        let (Some(&fty), true) = (r.get(at), explicit) else { return bad("bitcode: call without its type") };
        at += 1;
        let fty = sh.tys.get(fty)?;
        let def = if fty.is_agg() { ctx.types.def(fty) } else { &TypeDef::Opaque };
        let &TypeDef::Func { ret, ref params, vararg } = def else { return bad("bitcode: call without its type") };
        let list = sh.attrs.get(attrs)?;

        // The callee: a function, an intrinsic, assembly or an address.
        let Some(&x) = r.get(at) else { return short() };
        let id = self.next.wrapping_sub(x as u32);
        let mut intrinsic = None;
        let mut asm = None;
        let mut callee = Val::NONE;
        let known = if id < self.next && self.vals[id as usize] >= LAZY {
            space(sh, ctx, self.first, &self.consts).get(id)
        } else {
            None
        };
        match known {
            Some(Item::Global(Global::Intrinsic(n))) => {
                let (kind, name) = &sh.intrinsics[n as usize];
                match kind {
                    Some(IntrinKind::Asm(k)) => asm = Some(zeus_ir::asm_intrinsics::asm(*k)),
                    Some(k) => intrinsic = Some((*k, name)),
                    None => return bad(format!("the intrinsic {name} is not supported")),
                }
                at += 1;
            }
            Some(Item::Cst(c, t)) if c.kind == CstKind::Asm => {
                if t.asm_ty[c.a as usize] != fty {
                    return mismatch();
                }
                let a = t.asms[c.a as usize].clone();
                if a.can_unwind {
                    return bad("inline assembly that can unwind is not supported");
                }
                asm = Some(a);
                at += 1;
            }
            _ => {
                let ty;
                (callee, ty) = self.pair(r, &mut at)?;
                if !ty.is_ptr() {
                    return mismatch();
                }
            }
        }
        if let Some(n) = self.bundle.take()
            && !matches!(intrinsic, Some((IntrinKind::Known(Intrinsic::Assume) | IntrinKind::Drop, _)))
        {
            return bad(format!("the operand bundle {:?} is not supported", sh.bundle_names[n as usize]));
        }

        let mut args = std::mem::take(&mut self.args);
        args.clear();
        let mut scopes = 0;
        if r.len() < at + params.len() {
            return short();
        }
        for (&x, &ty) in r[at..].iter().zip(params.iter()) {
            if ty == Ty::METADATA {
                if matches!(intrinsic, Some((IntrinKind::Known(Intrinsic::NoAliasScope), _))) {
                    scopes = self.scopes(self.next.wrapping_sub(x as u32), true)?;
                } else if matches!(intrinsic, Some((IntrinKind::Register, _))) {
                    scopes = self.register(self.next.wrapping_sub(x as u32))?;
                } else if matches!(intrinsic, Some((IntrinKind::Strict(_), _))) {
                    scopes |= self.strict_text(self.next.wrapping_sub(x as u32));
                } else if intrinsic.is_none() {
                    return bad("metadata given to a function is not supported");
                }
                continue;
            }
            args.push(self.value(x, ty)?);
        }
        at += params.len();
        if !vararg && at != r.len() {
            return short();
        }
        while at < r.len() {
            args.push(self.pair(r, &mut at)?.0);
        }

        if let Some((kind, name)) = intrinsic {
            let param = |n: usize| list.and_then(|l| l.params.get(n)).map_or(0, |p| p.align);
            self.expects |= matches!(kind, IntrinKind::ExpectProb | IntrinKind::Known(Intrinsic::Expect));
            let end = At::End(self.cur);
            let done = lower::intrinsic(&mut self.f, end, kind, ret, &args, [param(0), param(1)], fast, scopes);
            self.args = args;
            match done {
                Err(e) => return bad(format!("{name}: {e}")),
                Ok(Lowered::Inst(i)) if ret.is_void() => self.put(i),
                Ok(Lowered::Inst(i)) => self.set_or_copy(i)?,
                Ok(Lowered::Same(v)) => {
                    if self.f.ty(v) != ret {
                        return mismatch();
                    }
                    self.define(v)?;
                    self.insts.push(Val::NONE);
                }
                Ok(Lowered::None) => self.insts.push(Val::NONE),
            }
            self.after_simple(to);
            return Ok(());
        }

        let mut sub = list.map_or(FnAttr::NONE, |l| l.func.f);
        // What the callee promises goes on the call (as `lower::finish_func` does), except NOBUILTIN: the call may say otherwise.
        let promised = self.promised(callee);
        sub |= promised.without(FnAttr::NOBUILTIN);
        if self.no_builtins || (promised.has(FnAttr::NOBUILTIN) && !list.is_some_and(|l| l.func.builtin)) {
            sub.set(FnAttr::NOBUILTIN);
        }
        if let Some(l) = list
            && let Some(why) = l.refused
        {
            return bad(format!("{why} is not supported"));
        }
        let sig = self.sig(fty, attrs, cc)?;
        let off = self.f.extra.len() as u32;
        let mut i = Inst { sub: sub.0 as u16, flags, ..Inst::new(Op::Call, ret, off, args.len() as u32, sig.0) };
        if let Some(mut a) = asm {
            a.sig = sig;
            // One per argument.
            let elem = |n| list.and_then(|l| l.elems.get(n)).copied().unwrap_or(Ty::VOID);
            a.elem_types = (0..args.len()).map(elem).collect();
            self.f.asms.push(a);
            (i.op, i.flags, i.c) = (Op::Asm, Fl::NONE, self.f.asms.len() as u32 - 1);
            self.f.add_extra_vals(&args);
        } else {
            self.f.extra.push(callee.0);
            self.f.add_extra_vals(&args);
            if let Some([n, u]) = to {
                self.f.add_extra(&[n.0, u.0]);
                i.op = Op::Invoke;
            }
        }
        self.args = args;
        if ret.is_void() { self.put(i) } else { self.set(i)? }
        let new = sig.0 as usize >= self.ctx.sigs.len();
        if i.op == Op::Asm {
            if new {
                self.late.push(Late::Asm(i.c));
            }
            self.after_simple(to);
        } else if new {
            self.late.push(Late::Call(*self.insts.last().unwrap()));
        }
        Ok(())
    }
    /// Attributes of the function an address is.
    fn promised(&self, callee: Val) -> FnAttr {
        if callee.is_none() {
            return FnAttr::NONE;
        }
        let i = self.f.inst(callee);
        match i.op {
            Op::SymAddr if i.sym_off() == 0 => match self.ctx.sym(Sym(i.a)).kind {
                SymKind::Func { attrs, .. } => attrs,
                _ => FnAttr::NONE,
            },
            _ => FnAttr::NONE,
        }
    }
    /// The number of a signature: that of the context, or the one it will have if this is the only thread.
    fn sig(&mut self, fty: Ty, attrs: u64, cc: u64) -> R<SigId> {
        if let Some(&s) = self.sigs.get(&(fty, attrs, cc)) {
            return Ok(s);
        }
        let s = signature(&self.ctx.types, fty, self.sh.attrs.get(attrs)?, cc)?;
        let id = match self.ctx.find_sig(&s).or_else(|| self.known_sigs.get(&s).copied()) {
            Some(id) => id,
            None => {
                let id = SigId((self.ctx.sigs.len() + self.new_sigs.len()) as u32);
                self.known_sigs.insert(s.clone(), id);
                self.new_sigs.push(s);
                id
            }
        };
        self.sigs.insert((fty, attrs, cc), id);
        Ok(id)
    }
    /// An invoke of something that never unwinds: goes on to the normal block.
    fn after_simple(&mut self, to: Option<[Block; 2]>) {
        if let Some([normal, unwind]) = to {
            self.f.push(self.cur, Inst::br(normal));
            self.cut.push((self.cur, unwind));
        }
    }
    pub(crate) fn func(&mut self) -> &mut Func {
        &mut self.f
    }
    /// A constant integer, by value id.
    pub(crate) fn number(&self, id: u32) -> Option<u64> {
        let s = space(self.sh, self.ctx, self.first, &self.consts);
        match s.eval(id) {
            Ok(Some(Cst::Num(n))) => Some(n as u64),
            _ => None,
        }
    }
}

#[cold]
#[inline(never)]
fn short<T>() -> R<T> {
    bad("bitcode: invalid number of fields in an instruction")
}
#[cold]
#[inline(never)]
fn mismatch<T>() -> R<T> {
    bad("bitcode: an instruction whose operands have the wrong type")
}

/// The blocks whose address is among these constants.
pub fn block_addresses(sh: &Shared, consts: &Consts) -> R<Vec<(Sym, Block)>> {
    let mut out = Vec::new();
    for c in consts.list.iter().filter(|c| c.kind == CstKind::BlockAddr) {
        match sh.globals.get(c.a as usize) {
            Some(&Global::Sym(s)) => out.push((s, Block(c.b))),
            _ => return bad("bitcode: invalid blockaddress"),
        }
    }
    Ok(out)
}

/// A conversion, not added yet; what comes before it, if anything, is. One to the same type is a copy.
fn cast(f: &mut Func, at: At, op: u64, a: Val, to: Ty, flags: u64) -> R<Inst> {
    let from = f.ty(a);
    let Some(mut op) = cast_op(op) else { return bad("bitcode: invalid conversion") };
    let (x, y) = (from.scalar(), to.scalar());
    let (xb, yb) = (x.bits(), y.bits());
    use Op::*;
    let ok = match op {
        Trunc => x.is_int() && y.is_int() && xb > yb,
        ZExt | SExt => x.is_int() && y.is_int() && xb < yb,
        FpToUi | FpToSi => x.is_float() && y.is_int(),
        UiToFp | SiToFp => x.is_int() && y.is_float(),
        FpTrunc => x.is_float() && y.is_float() && xb > yb,
        FpExt => x.is_float() && y.is_float() && xb < yb,
        PtrToInt => x.is_ptr() && y.is_int(),
        IntToPtr => x.is_int() && y.is_ptr(),
        _ => from.bits() == to.bits() && from.bits() != 0,
    };
    if !ok || (op != BitCast && from.lanes() != to.lanes()) || (op != BitCast && from.is_vec() != to.is_vec()) {
        return bad("bitcode: invalid conversion");
    }
    if op == BitCast {
        if from == to {
            return Ok(lower::copy(to, a));
        }
        // The "byte" types of LLVM 23 are integers here: a bitcast to or from a pointer is another conversion then.
        match (x.is_ptr(), y.is_ptr()) {
            (false, false) => {}
            _ if from.lanes() != to.lanes() || from.is_vec() != to.is_vec() => return bad("bitcode: invalid conversion"),
            (true, false) if y.is_int() => op = PtrToInt,
            (false, true) if x.is_int() => op = IntToPtr,
            _ => return bad("bitcode: invalid conversion"),
        }
    }
    match op {
        PtrToInt => return Ok(lower::ptr_to_int(f, at, a, to)),
        IntToPtr => return Ok(lower::int_to_ptr(f, at, a, to)),
        _ => {}
    }
    let fl = match op {
        // nuw and nsw have the same bits.
        Trunc => Fl(flags as u8 & 3),
        ZExt | UiToFp if flags & 1 != 0 => Fl::NNEG,
        _ => Fl::NONE,
    };
    Ok(Inst::un(op, to, a).with(fl))
}

/// Lanes chosen by a constant mask.
fn mask(s: &Space, id: u32) -> R<Vec<u32>> {
    let Some(Item::Cst(c, t)) = s.get(id) else { return bad("bitcode: the mask of a shuffle is not a constant") };
    if !c.ty.is_vec() || c.ty.scalar() != Ty::I32 {
        return bad("bitcode: invalid shuffle mask");
    }
    let n = c.ty.lanes() as usize;
    match c.kind {
        CstKind::Null => Ok(vec![0; n]),
        CstKind::Undef | CstKind::Poison => Ok(vec![u32::MAX; n]),
        CstKind::Bytes => Ok(t.bytes_of(&c).chunks_exact(4).map(|b| u32::from_le_bytes(b.try_into().unwrap())).collect()),
        CstKind::Agg => t.ids_of(&c).iter().map(|&i| lane(s, i)).collect(),
        _ => bad("bitcode: invalid shuffle mask"),
    }
}
fn lane(s: &Space, id: u32) -> R<u32> {
    match s.eval(id)? {
        Some(Cst::Num(n)) => Ok(n as u32),
        Some(Cst::Undef | Cst::Poison) => Ok(u32::MAX),
        _ => bad("bitcode: invalid shuffle mask"),
    }
}
fn shuffle(s: &Space, f: &mut Func, a: Val, b: Val, ty: Ty, id: u32) -> R<Inst> {
    let m = mask(s, id)?;
    if !ty.is_vec() || m.iter().any(|&l| l != u32::MAX && l >= 2 * ty.lanes()) {
        return bad("bitcode: invalid shuffle");
    }
    let Some(to) = Ty::vec(m.len() as u32, ty.scalar()) else { return bad("bitcode: invalid shuffle") };
    let off = f.add_extra(&m);
    Ok(Inst::new(Op::Shuffle, to, a.0, b.0, off))
}

/// The simple values: no symbol, no expression.
#[inline(always)]
fn simple(f: &mut Func, c: &Const, t: &Consts, types: &Types) -> Option<Val> {
    Some(match c.kind {
        CstKind::Bits if c.ty.is_float() => f.fconst(c.ty, c.imm()),
        CstKind::Bits => f.iconst(c.ty, c.imm()),
        CstKind::Null => f.zero(c.ty),
        CstKind::Undef => f.undef(c.ty),
        CstKind::Poison => f.poison(c.ty),
        CstKind::Bytes if !c.ty.is_agg() => f.wconst(c.ty, t.bytes_of(c)),
        CstKind::Bytes => {
            // An array of integers or floats of 1 to 8 bytes.
            let elt = types.field(c.ty, 0).0;
            let vals: Vec<Val> =
                t.bytes_of(c).chunks_exact(elt.store_bytes() as usize).map(|b| f.wconst(elt, b)).collect();
            if vals.iter().all(|&v| f.as_iconst(v) == Some(0)) { f.zero(c.ty) } else { f.agg_const(c.ty, &vals) }
        }
        _ => return None,
    })
}

/// Can this constant be made without instructions?
fn plain(s: &Space, id: u32, depth: u32) -> R<bool> {
    s.work.step(depth)?;
    let (c, t) = match s.get(id) {
        Some(Item::Cst(c, t)) => (c, t),
        _ => return Ok(true),
    };
    Ok(match c.kind {
        CstKind::Null | CstKind::Undef | CstKind::Poison | CstKind::Bits | CstKind::Bytes => true,
        CstKind::Agg => {
            for &i in t.ids_of(&c) {
                if !plain(s, i, depth + 1)? {
                    return Ok(false);
                }
            }
            true
        }
        _ => match s.eval(id)? {
            None => false,
            Some(Cst::Addr { plus: Some(_), minus: None, .. } | Cst::Block { .. }) => c.ty.is_ptr(),
            Some(Cst::Addr { .. }) => false,
            Some(_) => true,
        },
    })
}

/// The value of a constant. True when it took no instruction, else they are at `at`.
fn build(s: &Space, f: &mut Func, at: At, id: u32, depth: u32) -> R<(Val, bool)> {
    s.work.step(depth)?;
    let (c, t) = match s.get(id) {
        Some(Item::Global(Global::Sym(sym))) => return Ok((f.sym_addr(sym, 0), true)),
        Some(Item::Global(_)) => return bad("the address of an intrinsic or of a special variable is not supported"),
        Some(Item::Cst(c, t)) => (c, t),
        None => return bad("bitcode: invalid constant reference"),
    };
    if let Some(v) = simple(f, &c, t, s.types) {
        return Ok((v, true));
    }
    let ty = c.ty;
    let sub = |f: &mut Func, id: u32, ty: Option<Ty>| -> R<(Val, bool)> {
        let v = build(s, f, at, id, depth + 1)?;
        if ty.is_some_and(|t| f.ty(v.0) != t) { bad("bitcode: a constant whose operands have the wrong type") } else { Ok(v) }
    };
    match c.kind {
        CstKind::Agg => {
            let mut vals = Vec::with_capacity(c.b as usize);
            let mut fixed = true;
            for (i, &id) in t.ids_of(&c).iter().enumerate() {
                let (v, p) = sub(f, id, Some(s.types.field(ty, i as u64).0))?;
                vals.push(v);
                fixed &= p;
            }
            return Ok((lower::aggregate(f, at, ty, &vals), fixed));
        }
        CstKind::Asm => return bad("bitcode: assembly used as a value"),
        CstKind::Refused => return bad(t.refused[c.a as usize].clone()),
        _ => {}
    }
    if let Some(k) = s.eval(id)? {
        return Ok(match k.constant(f, ty) {
            Some(v) => (v, true),
            None => (k.value(f, at, ty)?, false),
        });
    }
    let i = match c.kind {
        CstKind::Cast if c.op == Op::FNeg => Inst::un(Op::FNeg, ty, sub(f, c.a, Some(ty))?.0),
        CstKind::Cast => {
            let from = Ty(c.b);
            let v = sub(f, c.a, Some(from))?.0;
            // Back to the file's numbers, for the same checks as an instruction.
            let n = (0..14).find(|&n| cast_op(n) == Some(c.op)).unwrap();
            cast(f, at, n, v, ty, 0)?
        }
        CstKind::Bin => {
            let (a, _) = sub(f, c.a, None)?;
            let (b, _) = sub(f, c.b, Some(f.ty(a)))?;
            let of = f.ty(a);
            let ok = if matches!(c.op, Op::ICmp | Op::FCmp) { ty == of.with_scalar(Ty::I1) } else { of == ty };
            if !ok || of.is_agg() || c.op.is_float_bin() != ty.scalar().is_float() {
                return bad("bitcode: a constant whose operands have the wrong type");
            }
            Inst { sub: c.sub, ..Inst::bin(c.op, ty, a, b) }.with(c.flags)
        }
        CstKind::Gep => {
            let ids = t.ids_of(&c);
            let base = sub(f, ids[0], None)?.0;
            let mut idx = Vec::with_capacity(ids.len());
            for &i in &ids[1..] {
                idx.push(sub(f, i, None)?.0);
            }
            if !f.ty(base).scalar().is_ptr() {
                return bad("bitcode: a constant whose operands have the wrong type");
            }
            lower::gep(s.types, f, at, Ty(c.c), base, &idx, c.flags)?
        }
        CstKind::Many => {
            let ids = t.ids_of(&c);
            let a = sub(f, ids[0], None)?.0;
            match c.op {
                Op::Shuffle => {
                    let of = f.ty(a);
                    let b = sub(f, ids[1], Some(of))?.0;
                    shuffle(s, f, a, b, of, ids[2])?
                }
                Op::ExtractElt => {
                    let i = sub(f, ids[1], None)?.0;
                    if !f.ty(a).is_vec() || !f.ty(i).is_int() || f.ty(a).scalar() != ty {
                        return bad("bitcode: a constant whose operands have the wrong type");
                    }
                    Inst::new(Op::ExtractElt, ty, a.0, i.0, 0)
                }
                Op::InsertElt => {
                    let x = sub(f, ids[1], Some(ty.scalar()))?.0;
                    let i = sub(f, ids[2], None)?.0;
                    if !ty.is_vec() || !f.ty(i).is_int() || f.ty(a) != ty {
                        return bad("bitcode: a constant whose operands have the wrong type");
                    }
                    Inst::new(Op::InsertElt, ty, a.0, x.0, i.0)
                }
                _ => {
                    let x = sub(f, ids[1], Some(ty))?.0;
                    let y = sub(f, ids[2], Some(ty))?.0;
                    if f.ty(a) != Ty::I1 {
                        return bad("a constant select on a vector is not supported");
                    }
                    Inst::select(ty, a, x, y)
                }
            }
        }
        _ => return bad("this constant expression is not supported"),
    };
    if i.ty != ty {
        return bad("bitcode: a constant whose operands have the wrong type");
    }
    Ok((lower::copy_of(&i).unwrap_or_else(|| lower::emit(f, at, i)), false))
}
