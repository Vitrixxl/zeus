//! Signatures: parameters, calls, results.
use crate::{Lg, Res, legal_sig, needs, rt, shape};
use zeus_ir::*;

/// Parameters to put together again: a stand-in for the old value, its type, the new parameters.
pub type Bound = Vec<(Val, Ty, Vec<Val>)>;

impl Lg<'_> {
    fn abi_types(&self, ty: Ty) -> Vec<Ty> {
        let mut out = Vec::new();
        shape::abi_pieces(&self.ctx.types, self.c, ty, &mut out);
        out
    }
    /// Is the result returned through a hidden pointer?
    fn demoted(&self, ret: Ty) -> bool {
        !rt::fits(&self.abi_types(ret))
    }

    /// The arguments of a signature in pieces, the hidden pointer first.
    fn pieces_of(&self, sig: SigId, demoted: bool) -> Vec<rt::Piece> {
        let s = self.ctx.get_sig(sig);
        let mut list = Vec::new();
        if demoted {
            rt::add_pieces(&self.ctx.types, self.c, Ty::PTR, Param::default(), &mut list);
        }
        for (k, &t) in s.params.iter().enumerate() {
            rt::add_pieces(&self.ctx.types, self.c, t, s.attr(k), &mut list);
        }
        list
    }

    /// Gives the function its legal signature, renumbering values if it has more or fewer parameters.
    pub fn params(&mut self, sig: SigId) -> Bound {
        if sig == self.f.sig {
            return Vec::new();
        }
        let demoted = self.demoted(self.ret);
        let old = self.ctx.get_sig(self.f.sig).params.clone();
        let new = &self.ctx.get_sig(sig).params;
        let shift = new.len() as u32;
        let total = shift + self.f.insts.len() as u32 - old.len() as u32;
        let mut insts: Vec<Inst> = new.iter().zip(0..).map(|(&t, i)| Inst::new(Op::Param, t, i, 0, 0)).collect();
        let nowhere = Link { prev: Val::NONE, next: Val::NONE, block: Block::NONE };
        let mut links = vec![nowhere; new.len()];
        let mut map = Vec::with_capacity(old.len());
        let mut bound = Vec::new();
        let list = self.pieces_of(self.f.sig, demoted);
        // Where each piece went.
        let mut place: Vec<Val> = (0..list.len() as u32).map(Val).collect();
        for (i, k) in rt::arrange(&list, self.ctx.get_sig(self.f.sig).cc).into_iter().flatten().enumerate() {
            if let Some(k) = k {
                place[k] = Val(i as u32);
            }
        }
        let mut at = demoted as usize;
        for &t in &old {
            let types = self.abi_types(t);
            let mine = &place[at..at + types.len()];
            if types == [t] {
                map.push(mine[0]);
            } else {
                let stand_in = Val(total + bound.len() as u32);
                map.push(stand_in);
                bound.push((stand_in, t, mine.to_vec()));
            }
            at += types.len();
        }
        let n = old.len();
        let to = |v: Val| if v.is_none() { v } else if v.ix() < n { map[v.ix()] } else { Val(v.0 - n as u32 + shift) };
        insts.extend_from_slice(&self.f.insts[n..]);
        links.extend(self.f.links[n..].iter().map(|l| Link { prev: to(l.prev), next: to(l.next), block: l.block }));
        insts.extend(bound.iter().map(|b| Inst { ty: b.1, ..Inst::NOP }));
        links.resize(insts.len(), nowhere);
        self.f.insts = insts;
        self.f.links = links;
        if let Some(d) = &mut self.f.debug {
            **d = d.renumbered(|v| (v.ix() >= n).then(|| to(v)));
        }
        for b in &mut self.f.blocks {
            (b.first, b.last) = (to(b.first), to(b.last));
        }
        for v in shift..total {
            self.f.map_operands(Val(v), to);
        }
        self.f.rebuild_consts();
        self.f.nparams = shift;
        self.f.sig = sig;
        if demoted {
            self.sret = Val(0);
        }
        bound
    }
    pub fn bind_params(&mut self, bound: Bound) {
        for (v, ty, vals) in bound {
            let p = self.from_abi(ty, &mut &vals[..]);
            self.set_keep(v, &p);
        }
    }

    /// From registers to pieces.
    fn from_abi(&mut self, ty: Ty, vals: &mut &[Val]) -> Vec<Val> {
        let mut take = |n: usize| {
            let (a, b) = vals.split_at(n);
            *vals = b;
            a.to_vec()
        };
        match ty.kind() {
            Kind::F16 | Kind::BF16 => {
                let v = take(1)[0];
                let v = self.bitcast(v, Ty::I32);
                vec![self.cast(Op::Trunc, v, Ty::I16)]
            }
            Kind::Agg(_) => {
                (0..self.ctx.types.fields(ty)).flat_map(|i| self.from_abi(self.ctx.types.field(ty, i).0, vals)).collect()
            }
            Kind::Vec { lanes: 1, elt } => self.from_abi(elt, vals),
            Kind::Vec { elt: Ty::I1, .. } => {
                // Only the low bit of each lane is promised.
                let abi = take(self.abi_types(ty).len());
                let p = self.from_ymm(abi, ty);
                p.into_iter()
                    .map(|x| {
                        let b = self.and_imm(x, 1);
                        self.neg(b)
                    })
                    .collect()
            }
            _ => {
                let abi = take(self.abi_types(ty).len());
                self.from_ymm(abi, ty)
            }
        }
    }
    /// AVX without AVX2: integers come in ymm registers.
    fn from_ymm(&mut self, abi: Vec<Val>, ty: Ty) -> Vec<Val> {
        let types = self.piece_types(ty);
        if abi.len() == types.len() {
            return abi;
        }
        let mut out = Vec::new();
        for v in self.halves(&abi) {
            out.push(self.bitcast(v, types[0]));
        }
        out.truncate(types.len());
        out
    }
    /// From pieces to registers.
    fn to_abi(&mut self, ty: Ty, p: &mut &[Val], out: &mut Vec<Val>) {
        match ty.kind() {
            Kind::F16 | Kind::BF16 => {
                let v = self.cast(Op::ZExt, p[0], Ty::I32);
                *p = &p[1..];
                out.push(self.bitcast(v, Ty::F32));
            }
            Kind::Agg(_) => (0..self.ctx.types.fields(ty)).for_each(|i| self.to_abi(self.ctx.types.field(ty, i).0, p, out)),
            Kind::Vec { lanes: 1, elt } => self.to_abi(elt, p, out),
            _ => {
                let (mine, rest) = p.split_at(self.piece_types(ty).len());
                *p = rest;
                let types = self.abi_types(ty);
                if types.len() == mine.len() {
                    return out.extend_from_slice(mine);
                }
                let mut mine = mine.iter();
                for t in types {
                    let v = *mine.next().unwrap();
                    if t.bits() == 256 {
                        let half = Ty::vec(4, Ty::F32).unwrap();
                        let lo = self.bitcast(v, half);
                        let hi = mine.next().map_or(self.f.poison(half), |&h| h);
                        let hi = self.bitcast(hi, half);
                        out.push(self.shuffle(lo, hi, t, &[0, 1, 2, 3, 4, 5, 6, 7]));
                    } else {
                        out.push(v);
                    }
                }
            }
        }
    }

    /// `sqrt(x)`: the instruction, then the library for what gives no number, which may have to say so in `errno`.
    fn root(&mut self, v: Val) {
        let i = *self.f.inst(v);
        let x = self.f.args(v)[0];
        let r = self.intrin(Intrinsic::Sqrt, i.ty, &[x]);
        let bad = self.emit(Inst { sub: FPred::Uno as u16, ..Inst::bin(Op::FCmp, Ty::I1, r, r) });
        let (before, after) = self.split(v);
        let slow = self.block_after(before);
        // (Once in 65536: as rare as a weight can say.)
        self.f.push(before, Inst { sub: 1, ..Inst::cond_br(bad, slow, after) });
        let call = Inst { sub: i.sub | FnAttr::NOBUILTIN.0 as u16, ..i };
        let c = self.f.push(slow, call);
        self.f.push(slow, Inst::br(after));
        self.f.set_count(slow, 0);
        self.at = v;
        let phi = self.f.phi(i.ty, &[(r, before), (c, slow)]);
        let phi = self.emit(phi);
        self.replace(v, phi);
    }

    pub fn call(&mut self, v: Val) -> Res {
        if needs::root(self.ctx, self.f, v) {
            self.root(v);
            return Ok(());
        }
        let i = *self.f.inst(v);
        let old = SigId(i.c);
        let new = legal_sig(self.ctx, old, self.c)?;
        let args = self.f.args(v).to_vec();
        let callee = self.f.callee(v);
        let mut vals = Vec::with_capacity(args.len() + 4);
        let slot = self.demoted(i.ty).then(|| {
            let bytes = self.ctx.types.size(i.ty) as u32;
            self.stack(bytes, self.ctx.types.align(i.ty).trailing_zeros() as u8)
        });
        vals.extend(slot);
        let fixed = self.ctx.get_sig(old).params.len();
        for (k, &a) in args.iter().enumerate() {
            let ty = self.ty(a);
            let mut p = self.canon(a)?;
            let attrs = self.ctx.get_sig(old).attr(k).attrs;
            if ty.is_int() && ty.bits() < 64 && !shape::legal(self.c, ty) && attrs.any(ParamAttr::ZEXT | ParamAttr::SEXT) {
                p = self.normalize(&p, ty.bits(), attrs.has(ParamAttr::SEXT));
            }
            let at = vals.len();
            self.to_abi(ty, &mut &p[..], &mut vals);
            if k >= fixed && vals.len() != at + 1 && ty != Ty::I128 {
                return self.unsupported(v, &format!("variable argument of type {ty:?}"));
            }
        }
        let mut list = self.pieces_of(old, slot.is_some());
        let first_variable = list.len();
        for (k, &a) in args.iter().enumerate().skip(fixed) {
            rt::add_pieces(&self.ctx.types, self.c, self.ty(a), self.ctx.get_sig(old).attr(k), &mut list);
        }
        if let Some(order) = rt::arrange(&list, self.ctx.get_sig(old).cc) {
            let s = self.ctx.get_sig(old);
            if s.vararg && (order.iter().take(first_variable).enumerate().any(|(i, k)| *k != Some(i)) || s.param_attrs.iter().skip(fixed).any(|a| a.attrs.has(ParamAttr::BYVAL))) {
                return self.unsupported(v, "variable arguments around an i128");
            }
            vals = order.into_iter().map(|k| k.map_or_else(|| self.f.undef(Ty::I64), |k| vals[k])).collect();
        }
        let n = vals.len() as u32;
        let a = self.f.add_extra_vals(&[callee]);
        self.f.add_extra_vals(&vals);
        if i.op == Op::Invoke {
            let to = self.f.invoke_targets(v);
            self.f.add_extra(&[to[0].0, to[1].0]);
        }
        let ret = self.ctx.get_sig(new).ret;
        let call = Inst { a, b: n, c: new.0, ty: ret, ..i };
        if ret == i.ty {
            self.f.insts[v.ix()] = call;
            return Ok(());
        }
        let c = self.emit(call);
        self.after(v, c);
        let types = self.abi_types(i.ty);
        let p = match slot {
            Some(s) => self.load_value(i.ty, s, 0, Inst::load(Ty::VOID, s, Mem::plain(self.ctx.types.align(i.ty).trailing_zeros() as u8)))?,
            None => {
                let vals: Vec<Val> = if types.len() == 1 { vec![c] } else { types.iter().zip(0..).map(|(&t, k)| self.field(t, c, k)).collect() };
                self.from_abi(i.ty, &mut &vals[..])
            }
        };
        self.set(v, &p);
        Ok(())
    }
    /// Continues right after `c`, which was put before `v`: on the normal edge for an Invoke.
    fn after(&mut self, v: Val, c: Val) {
        if self.f.op(c) != Op::Invoke {
            self.at = self.f.next(v);
            return;
        }
        self.drop_inst(v);
        self.edge(c);
    }
    /// Puts a block on the normal edge of an Invoke, and continues there.
    pub fn edge(&mut self, c: Val) {
        let from = self.f.block_of(c);
        let [to, _] = self.f.invoke_targets(c);
        let edge = self.block_after(from);
        let at = (self.f.inst(c).a + 1 + self.f.inst(c).b) as usize;
        self.f.extra[at] = edge.0;
        self.at = self.f.push(edge, Inst::br(to));
        self.f.rename_phi_pred(to, from, edge);
    }

    /// Calls a runtime function: arguments and result are pieces.
    pub fn runtime(&mut self, which: usize, args: &[Val]) -> Res<Vec<Val>> {
        let &(sym, sig) = self.ctx.runtime.get(which).ok_or("zeus_legal::libcalls was not called")?;
        let new = legal_sig(self.ctx, sig, self.c)?;
        let s = self.ctx.get_sig(sig);
        let mut rest = args;
        let mut vals = Vec::new();
        for &t in s.params.iter() {
            self.to_abi(t, &mut rest, &mut vals);
        }
        debug_assert!(rt::arrange(&self.pieces_of(sig, false), CallConv::C).is_none(), "a runtime function with too many arguments");
        let callee = self.f.sym_addr(sym, 0);
        let a = self.f.add_extra_vals(&[callee]);
        self.f.add_extra_vals(&vals);
        let ret = self.ctx.get_sig(new).ret;
        let attrs = FnAttr::NOUNWIND | FnAttr::WILLRETURN;
        let c = self.emit(Inst { sub: attrs.0 as u16, ..Inst::new(Op::Call, ret, a, vals.len() as u32, new.0) });
        let types = self.abi_types(s.ret);
        let vals: Vec<Val> = match types.len() {
            0 => return Ok(Vec::new()),
            1 => vec![c],
            _ => types.iter().zip(0..).map(|(&t, k)| self.field(t, c, k)).collect(),
        };
        Ok(self.from_abi(s.ret, &mut &vals[..]))
    }
    pub fn rt(&mut self, r: rt::Rt, args: &[Val]) -> Res<Vec<Val>> {
        self.runtime(rt::other(r), args)
    }

    /// An aggregate out of its fields.
    pub fn aggregate(&mut self, ty: Ty, vals: &[Val]) -> Val {
        let mut agg = self.f.poison(ty);
        for (k, x) in vals.iter().enumerate() {
            agg = self.emit(Inst::new(Op::InsertValue, ty, agg.0, x.0, k as u32));
        }
        agg
    }
    pub fn ret(&mut self, v: Val) -> Res {
        let x = self.f.inst(v).va();
        let p = if self.ret.is_agg() { self.canon_agg(x)? } else { self.canon(x)? };
        let new = self.ctx.get_sig(self.f.sig).ret;
        let r = if self.sret.is_some() {
            let align = self.ctx.types.align(self.ret).trailing_zeros() as u8;
            self.store_value(self.ret, &p, self.sret, 0, Inst::store(Val::NONE, self.sret, Mem::plain(align)))?;
            Val::NONE
        } else {
            let mut vals = Vec::new();
            self.to_abi(self.ret, &mut &p[..], &mut vals);
            match vals.len() {
                0 => Val::NONE,
                1 if !new.is_agg() => vals[0],
                _ => self.aggregate(new, &vals),
            }
        };
        self.f.insts[v.ix()].a = r.0;
        Ok(())
    }
    pub fn resume(&mut self, v: Val) -> Res {
        let x = self.f.inst(v).va();
        let ty = self.ty(x);
        let p = self.canon_agg(x)?;
        self.f.insts[v.ix()].a = self.aggregate(ty, &p).0;
        Ok(())
    }
    pub fn switch(&mut self, v: Val) {
        // Case values are zero-extended.
        let x = self.f.inst(v).va();
        let bits = self.ty(x).bits();
        let p = self.get(x);
        self.f.insts[v.ix()].a = self.normalize(&p, bits, false)[0].0;
    }
}
