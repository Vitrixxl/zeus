//! Rewrites what x86-64 has no register or no instruction for: see `docs/notes/legal.md` for what is left after it.
//!
//! A value of an illegal type becomes a list of pieces of legal types. Blocks are visited in reverse postorder, so that the
//! pieces of an operand are there before its uses; phis get their inputs at the end.
mod call;
mod carry;
mod copies;
mod emit;
mod float;
mod halves;
mod int;
mod jumps;
mod mask;
mod math;
mod mem;
pub mod needs;
mod newer;
mod rt;
mod shape;
mod shorts;
mod strings;
mod vec;
mod vops;

use shape::Caps;
use zeus_ir::{util::Map, *};

type Res<T = ()> = Result<T, String>;

/// Declares the runtime functions and the signatures that functions may need. Call it once, before the first [`run`], after
/// the last pass that adds signatures; calling it again only adds what is missing.
pub fn libcalls(ctx: &mut Ctx) {
    rt::libcalls(ctx);
}
/// [`libcalls`], and what lets the program use instructions newer than those it is compiled for, when the processor it runs on has them
/// (`newer.rs`): may add a function to the module. Once, after everything else.
pub fn prepare(m: &mut Module, target: &Target) {
    rt::libcalls(&mut m.ctx);
    newer::prepare(m, target);
    copies::prepare(m);
    rt::libcalls(&mut m.ctx);
}

/// Rewrites a function. True if something changed.
pub fn run(ctx: &Ctx, f: &mut Func, target: &Target) -> Res<bool> {
    let caps = Caps::new(target.feat | ctx.sym(f.sym).feat);
    let sig = legal_sig(ctx, f.sig, caps)?;
    f.guess_places();
    let halved = halves::run(f);
    if sig == f.sig && !needs::any(ctx, f, caps) && !newer::any(ctx, f, caps) && !carry::any(f) && !jumps::any(f) && !shorts::any(f, caps) {
        return Ok(halved);
    }
    let mut l = Lg {
        ctx,
        c: caps,
        at: Val::NONE,
        parts: Vec::new(),
        pool: Vec::new(),
        fwd: Vec::new(),
        forwarded: false,
        phis: Vec::new(),
        stale: Vec::new(),
        clamps: Vec::new(),
        splats: Map::default(),
        halved: (Block::NONE, Vec::new()),
        sret: Val::NONE,
        ret: ctx.get_sig(f.sig).ret,
        f,
    };
    l.function(sig)?;
    Ok(true)
}

fn legal_sig(ctx: &Ctx, s: SigId, caps: Caps) -> Res<SigId> {
    match ctx.legal_sigs.get(s.0 as usize) {
        Some(l) => Ok(l[caps.abi()]),
        None => Err("zeus_legal::libcalls was not called after the last new signature".into()),
    }
}

const UNSET: (u32, u32) = (u32::MAX, 0);

pub(crate) struct Lg<'a> {
    ctx: &'a Ctx,
    c: Caps,
    f: &'a mut Func,
    /// New instructions go before this one.
    at: Val,
    /// By value of the original function: its pieces, a range of `pool`.
    parts: Vec<(u32, u32)>,
    pool: Vec<Val>,
    /// By value of the original function: what replaces it, or NONE.
    fwd: Vec<Val>,
    forwarded: bool,
    /// Phis cut into pieces: the original one, still there, and the new ones.
    phis: Vec<(Val, Vec<Val>)>,
    /// What may have no reader left.
    stale: Vec<Val>,
    clamps: Vec<shorts::Clamp>,
    splats: Map<(Ty, u64), Val>,
    /// Halves of 256-bit vectors taken in this block: vector, which one, the half.
    halved: (Block, Vec<(Val, u32, Val)>),
    /// Where the result goes when it does not fit in registers.
    sret: Val,
    /// Result type of the function, before.
    ret: Ty,
}

impl Lg<'_> {
    fn function(&mut self, sig: SigId) -> Res {
        // Fresh values are appended while blocks change: number the original ones first.
        let params = self.params(sig);
        self.gather_jumps();
        self.by_hand();
        self.find_clamps();
        self.long_products();
        self.parts = vec![UNSET; self.f.insts.len()];
        self.fwd = vec![Val::NONE; self.f.insts.len()];
        let count = self.f.insts.len() as u32;
        self.at = self.f.first(self.f.entry());
        self.bind_params(params);
        let cfg = Cfg::new(self.f);
        let mut order = cfg.rpo.clone();
        order.extend(self.f.layout.iter().filter(|b| !cfg.reachable(**b)));
        for b in order {
            let mut v = self.f.first(b);
            while v.is_some() {
                let next = self.f.next(v);
                // What was made here, parameters put together, is legal already.
                if v.0 < count {
                    self.at = v;
                    let had = self.f.insts.len();
                    self.inst(v)?;
                    self.f.place_new(had, v);
                }
                v = next;
            }
        }
        self.finish_phis()?;
        if self.forwarded {
            for n in 0..self.f.insts.len() as u32 {
                let v = Val(n);
                if self.f.block_of(v).is_none() {
                    continue;
                }
                let fwd = &self.fwd;
                self.f.map_operands(v, |o| resolve(fwd, o));
            }
        }
        self.sweep();
        if !self.f.counts.is_empty() {
            self.f.counts.resize(self.f.blocks.len(), 0);
        }
        Ok(())
    }

    // ---- values and their pieces ----

    /// The value that stands for `v` now.
    fn res(&self, v: Val) -> Val {
        resolve(&self.fwd, v)
    }
    fn piece_types(&self, ty: Ty) -> Vec<Ty> {
        let mut out = Vec::new();
        shape::pieces(&self.ctx.types, self.c, ty, &mut out);
        out
    }
    /// The pieces of a value. Those of a mask may be `<n x i1>`: see `canon`.
    fn get(&mut self, v: Val) -> Vec<Val> {
        let v = self.res(v);
        if let Some(&(at, n)) = self.parts.get(v.ix())
            && at != u32::MAX
        {
            return self.pool[at as usize..(at + n) as usize].to_vec();
        }
        let i = *self.f.inst(v);
        if i.op.is_const() && (i.op == Op::AggConst || !shape::legal(self.c, i.ty)) {
            return self.const_pieces(v);
        }
        if shape::legal(self.c, i.ty) || self.is_mask_ty(i.ty) {
            return vec![v];
        }
        // Defined in code that never runs.
        self.piece_types(i.ty).into_iter().map(|t| self.f.poison(t)).collect()
    }
    /// The only piece of a scalar of 64 bits or less.
    fn one(&mut self, v: Val) -> Val {
        self.get(v)[0]
    }
    /// The pieces, with exactly the types of `piece_types`.
    fn canon(&mut self, v: Val) -> Res<Vec<Val>> {
        let ty = self.f.ty(v);
        if self.is_mask_ty(ty) {
            return self.mask_lanes(v, shape::mask_lane(ty.lanes()));
        }
        if ty.is_agg() { self.canon_agg(v) } else { Ok(self.get(v)) }
    }
    /// Gives a value its pieces, and removes the instruction it came from.
    fn set(&mut self, v: Val, pieces: &[Val]) {
        self.parts[v.ix()] = (self.pool.len() as u32, pieces.len() as u32);
        self.pool.extend_from_slice(pieces);
        self.drop_inst(v);
    }
    /// `v` keeps its place and its instruction, but is read through pieces.
    fn set_keep(&mut self, v: Val, pieces: &[Val]) {
        self.parts[v.ix()] = (self.pool.len() as u32, pieces.len() as u32);
        self.pool.extend_from_slice(pieces);
    }
    /// Another value of the same (legal) type replaces this one.
    fn replace(&mut self, v: Val, by: Val) {
        debug_assert!(v != by);
        debug_assert_eq!(self.f.ty(v), self.f.ty(by));
        self.fwd[v.ix()] = by;
        self.forwarded = true;
        self.drop_inst(v);
    }
    /// Sets the pieces of an illegal value, or replaces a legal one.
    fn done(&mut self, v: Val, pieces: &[Val]) {
        if shape::legal(self.c, self.f.ty(v)) { self.replace(v, pieces[0]) } else { self.set(v, pieces) }
    }
    fn drop_inst(&mut self, v: Val) {
        if !self.f.block_of(v).is_none() {
            let ty = self.f.ty(v);
            self.f.unlink(v);
            // The type is still asked for.
            self.f.insts[v.ix()] = Inst { ty, ..Inst::NOP };
        }
    }

    fn const_pieces(&mut self, v: Val) -> Vec<Val> {
        let i = *self.f.inst(v);
        match i.op {
            Op::AggConst if i.ty.is_vec() => {
                let lanes = self.f.extra_vals(i.a, i.b).to_vec();
                let lanes: Vec<Val> = lanes.into_iter().map(|l| self.one(l)).collect();
                self.build(i.ty.scalar(), &lanes)
            }
            Op::AggConst => {
                let fields = self.f.extra_vals(i.a, i.b).to_vec();
                fields.into_iter().flat_map(|x| if self.is_mask_ty(self.f.ty(x)) { self.const_pieces(x) } else { self.get(x) }).collect()
            }
            Op::Undef => self.piece_types(i.ty).into_iter().map(|t| self.f.undef(t)).collect(),
            Op::Poison => self.piece_types(i.ty).into_iter().map(|t| self.f.poison(t)).collect(),
            Op::Zero => self.piece_types(i.ty).into_iter().map(|t| self.f.zero(t)).collect(),
            _ => {
                let bytes = self.f.const_bytes(v).unwrap_or_default();
                let mut out = Vec::new();
                self.bytes_to_pieces(i.ty, &bytes, 0, &mut out);
                out
            }
        }
    }
    /// Reads the constant pieces of a scalar or vector from its memory image, at some bit.
    fn bytes_to_pieces(&mut self, ty: Ty, bytes: &[u8], bit: u32, out: &mut Vec<Val>) {
        let get = |at: u32, n: u32| -> u64 {
            (0..n).filter(|i| bytes.get((at + i) as usize / 8).is_some_and(|b| b >> ((at + i) % 8) & 1 != 0)).fold(0, |x, i| x | 1 << i)
        };
        if ty.is_vec() {
            let (n, e) = (ty.lanes(), ty.scalar());
            let b = e.bits();
            let store = match shape::lanes(ty) {
                shape::Lanes::Split => {
                    (0..n).for_each(|i| self.bytes_to_pieces(e, bytes, bit + i * b, out));
                    return;
                }
                shape::Lanes::Packed(t) => t,
                shape::Lanes::Mask => shape::mask_lane(n),
            };
            let mask = shape::lanes(ty) == shape::Lanes::Mask;
            let mut at = 0;
            for t in self.piece_types(ty) {
                let w = store.bits() as usize / 8;
                let mut image = vec![0; t.store_bytes() as usize];
                for (k, c) in image.chunks_exact_mut(w).enumerate() {
                    // Lanes that do not exist repeat the others: a splat stays one, a divisor is not zero.
                    let i = (at + k as u32) % n;
                    let x = get(bit + i * b, b);
                    let x = if mask && x != 0 { u64::MAX } else { x };
                    c.copy_from_slice(&x.to_le_bytes()[..w]);
                }
                at += t.lanes();
                out.push(self.f.wconst(t, &image));
            }
            return;
        }
        let b = ty.bits();
        for (k, t) in self.piece_types(ty).into_iter().enumerate() {
            let v = if t.bits() > 64 {
                let image: Vec<u8> = (0..t.store_bytes()).map(|i| get(bit + 8 * i, 8) as u8).collect();
                self.f.wconst(t, &image)
            } else {
                let at = k as u32 * 64;
                let x = get(bit + at, (b - at).min(64));
                if t.is_float() { self.f.fconst(t, x) } else { self.f.iconst(t, x) }
            };
            out.push(v);
        }
    }

    // ---- phis ----

    fn phi(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let pieces: Vec<Val> = self
            .piece_types(i.ty)
            .into_iter()
            .map(|t| {
                // The inputs are written at the end; their blocks may still change name until then.
                let pairs: Vec<u32> = self.f.extra[i.a as usize..(i.a + 2 * i.b) as usize].to_vec();
                let a = self.f.add_extra(&pairs);
                self.f.insert_before(v, Inst { a, ty: t, ..i })
            })
            .collect();
        self.set_keep(v, &pieces);
        if shape::legal(self.c, i.ty) {
            // Only an input was not: users of a legal value read it by its number.
            self.fwd[v.ix()] = pieces[0];
            self.forwarded = true;
        }
        self.phis.push((v, pieces));
    }
    fn finish_phis(&mut self) -> Res {
        for (v, pieces) in std::mem::take(&mut self.phis) {
            let inputs: Vec<(Val, Block)> = self.f.phi_pairs(v).collect();
            for (n, (x, from)) in inputs.into_iter().enumerate() {
                self.at = self.f.term(from);
                let r = self.res(x);
                if r == self.at && self.f.op(r) == Op::Invoke {
                    // Its result only exists on the way to the normal destination.
                    self.edge(r);
                }
                let x = self.canon(x)?;
                for (p, x) in pieces.iter().zip(x) {
                    let a = self.f.inst(*p).a as usize + 2 * n;
                    self.f.extra[a] = x.0;
                }
            }
            self.drop_inst(v);
        }
        Ok(())
    }

    // ---- one instruction ----

    fn inst(&mut self, v: Val) -> Res {
        if self.forwarded && self.f.op(v) != Op::Phi {
            let fwd = &self.fwd;
            self.f.map_operands(v, |o| resolve(fwd, o));
        }
        if self.count_bits(v) || self.short_product(v) || !needs::inst(self.ctx, self.f, self.c, v, Some(&self.parts)) {
            return Ok(());
        }
        let i = *self.f.inst(v);
        use Op::*;
        match i.op {
            Phi => self.phi(v),
            Load => self.load(v)?,
            Store => self.store(v)?,
            Call | Invoke => self.call(v)?,
            Ret => self.ret(v)?,
            Resume => self.resume(v)?,
            Intrin => self.intrinsic(v)?,
            CmpXchg => self.cmpxchg(v)?,
            AtomicRmw => self.atomic_rmw(v)?,
            Switch => self.switch(v),
            ExtractValue => {
                let agg = self.canon_agg(i.va())?;
                let (at, n) = self.field_pieces(self.f.ty(i.va()), i.b);
                let p = agg[at..at + n].to_vec();
                self.done(v, &p);
            }
            InsertValue => {
                let mut agg = self.canon_agg(i.va())?;
                let (at, n) = self.field_pieces(i.ty, i.c);
                let x = self.canon(i.vb())?;
                agg.splice(at..at + n, x);
                self.set(v, &agg);
            }
            Select if !self.f.ty(i.va()).is_vec() => {
                let (a, b) = (self.canon(i.vb())?, self.canon(i.vc())?);
                let p: Vec<Val> = a.iter().zip(&b).map(|(&a, &b)| self.select(i.va(), a, b)).collect();
                self.done(v, &p);
            }
            Freeze => {
                let p: Vec<Val> = self.canon(i.va())?.into_iter().map(|x| self.emit(Inst::un(Freeze, self.f.ty(x), x))).collect();
                self.done(v, &p);
            }
            _ if i.ty.is_vec() || self.vector_input(&i) => self.vector(v)?,
            _ => self.scalar(v)?,
        }
        Ok(())
    }
    fn vector_input(&self, i: &Inst) -> bool {
        matches!(i.op, Op::ExtractElt | Op::BitCast | Op::Shuffle | Op::ICmp | Op::FCmp) && self.f.ty(i.va()).is_vec()
    }

    /// Where the pieces of a field are in those of the aggregate.
    fn field_pieces(&self, ty: Ty, field: u32) -> (usize, usize) {
        let at = (0..field).map(|i| self.piece_types(self.ctx.types.field(ty, i as u64).0).len()).sum();
        (at, self.piece_types(self.ctx.types.field(ty, field as u64).0).len())
    }
    /// The pieces of an aggregate, reading them out of an instruction that makes several results.
    fn canon_agg(&mut self, v: Val) -> Res<Vec<Val>> {
        let v = self.res(v);
        let i = *self.f.inst(v);
        let unset = self.parts.get(v.ix()).is_none_or(|p| p.0 == u32::MAX);
        if i.op == Op::InsertValue && unset {
            // A chain left alone because it only made the result of the function.
            let mut p = self.canon_agg(i.va())?;
            let (at, n) = self.field_pieces(i.ty, i.c);
            let x = self.canon(i.vb())?;
            p.splice(at..at + n, x);
            return Ok(p);
        }
        let known = i.op.is_const() || self.parts.get(v.ix()).is_some_and(|p| p.0 != u32::MAX);
        if known || !matches!(i.op, Op::Call | Op::Invoke | Op::Asm | Op::Intrin | Op::CmpXchg | Op::LandingPad) {
            return Ok(self.get(v));
        }
        let mut out = Vec::new();
        for k in 0..self.ctx.types.fields(i.ty) {
            let t = self.ctx.types.field(i.ty, k).0;
            if !shape::legal(self.c, t) {
                return Err(format!("{:?} with a result of type {t:?}", i.op));
            }
            out.push(self.emit(Inst::new(Op::ExtractValue, t, v.0, k as u32, 0)));
        }
        Ok(out)
    }

    /// Splits the block before `at`: it continues in a new one, and phis know. Returns the new block; the old one has no
    /// terminator any more.
    fn split(&mut self, at: Val) -> (Block, Block) {
        let old = self.f.block_of(at);
        self.halved.0 = Block::NONE;
        let new = self.f.split_block(at);
        let pos = self.f.layout.iter().position(|&b| b == old).unwrap();
        self.f.layout.insert(pos + 1, new);
        let term = self.f.term(new);
        let mut succs = Vec::new();
        self.f.each_succ(term, |s| succs.push(s));
        for s in succs {
            self.f.rename_phi_pred(s, old, new);
        }
        if let Some(&n) = self.f.counts.get(old.ix()) {
            self.f.set_count(new, n);
        }
        (old, new)
    }
    /// A new block right after another one.
    fn block_after(&mut self, b: Block) -> Block {
        let new = self.f.new_block();
        let pos = self.f.layout.iter().position(|&x| x == b).unwrap();
        self.f.layout.insert(pos + 1, new);
        new
    }
    fn unsupported<T>(&self, v: Val, why: &str) -> Res<T> {
        Err(format!("{why}: {}", print_inst(self.ctx, self.f, v)))
    }
}

fn resolve(fwd: &[Val], mut v: Val) -> Val {
    while let Some(&n) = fwd.get(v.ix())
        && n.is_some()
    {
        v = n;
    }
    v
}
