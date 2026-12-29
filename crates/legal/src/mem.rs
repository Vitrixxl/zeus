//! Loads and stores of values in pieces, 128-bit atomics.
use crate::{Lg, Res, rt, shape};
use shape::Lanes;
use zeus_ir::*;

/// Alignment (log2) of `off` bytes past an address aligned to `align`.
fn align_at(align: u8, off: u64) -> u8 {
    if off == 0 { align } else { align.min(off.trailing_zeros() as u8) }
}

impl Lg<'_> {
    /// One access of a legal type, or of a narrow vector. `like`: the original one.
    fn load_piece(&mut self, ty: Ty, p: Val, off: u64, like: Inst) -> Val {
        let p = self.offset(p, off as i64);
        let m = like.mem();
        let m = Mem { align: align_at(m.align, off), ..m };
        self.emit(Inst { a: p.0, sub: m.pack(), ty, ..like })
    }
    fn store_piece(&mut self, x: Val, p: Val, off: u64, like: Inst) {
        let p = self.offset(p, off as i64);
        let m = like.mem();
        let m = Mem { align: align_at(m.align, off), ..m };
        self.emit(Inst { a: x.0, b: p.0, sub: m.pack(), ty: Ty::VOID, ..like });
    }

    /// Reads a value of any type. `like`: a Load, for its flags.
    pub fn load_value(&mut self, ty: Ty, p: Val, off: u64, like: Inst) -> Res<Vec<Val>> {
        if shape::legal(self.c, ty) {
            return Ok(vec![self.load_piece(ty, p, off, like)]);
        }
        match ty.kind() {
            Kind::Int(_) => Ok(self.load_int(ty.store_bytes(), p, off, like)),
            Kind::F16 | Kind::BF16 => Ok(vec![self.load_piece(Ty::I16, p, off, like)]),
            Kind::Agg(_) => {
                let mut out = Vec::new();
                for i in 0..self.ctx.types.fields(ty) {
                    let (t, o) = self.ctx.types.field(ty, i);
                    out.extend(self.load_value(t, p, off + o, like)?);
                }
                Ok(out)
            }
            Kind::Vec { lanes: n, elt } => match shape::lanes(ty) {
                Lanes::Packed(t) if t.bits() == elt.bits() => Ok(self.load_vector(t, n, p, off, like)),
                Lanes::Split if elt.bits() % 64 == 0 || n == 1 => {
                    let mut out = Vec::new();
                    for i in 0..n {
                        out.extend(self.load_value(elt, p, off + (i * elt.bits() / 8) as u64, like)?);
                    }
                    Ok(out)
                }
                Lanes::Mask | Lanes::Packed(_) => {
                    let int = self.load_int(ty.store_bytes(), p, off, like);
                    self.bits_to_lanes(ty, &int)
                }
                _ => Err(format!("load of {ty:?}")),
            },
            _ => Err(format!("load of {ty:?}")),
        }
    }
    /// `bytes` bytes as 64-bit limbs, the last one of the smallest type that holds the rest.
    fn load_int(&mut self, bytes: u32, p: Val, off: u64, like: Inst) -> Vec<Val> {
        let mut out = Vec::new();
        let mut at = 0;
        while at < bytes {
            let left = (bytes - at).min(8);
            let ty = if bytes > 8 { Ty::I64 } else { shape::std_int(left * 8).unwrap() };
            let mut acc = Val::NONE;
            let mut done = 0;
            while done < left {
                let k = 1 << (left - done).ilog2();
                let x = self.load_piece(Ty::int(k * 8), p, off + (at + done) as u64, like);
                let x = self.cast(Op::ZExt, x, ty);
                let x = self.shift(Op::Shl, x, done * 8);
                acc = if acc.is_none() { x } else { self.bin(Op::Or, acc, x) };
                done += k;
            }
            out.push(acc);
            at += left;
        }
        out
    }
    fn load_vector(&mut self, elt: Ty, n: u32, p: Val, off: u64, like: Inst) -> Vec<Val> {
        let mut types = Vec::new();
        shape::layout(self.c, elt, n, &mut types);
        let w = elt.bits() / 8;
        let mut at = 0;
        types
            .into_iter()
            .map(|t| {
                let k = (n - at).min(t.lanes());
                let off = off + (at * w) as u64;
                at += k;
                if k == t.lanes() {
                    return self.load_piece(t, p, off, like);
                }
                // The end: nothing past it may be read. Powers of two, largest first.
                let mut acc = Val::NONE;
                let (mut done, bytes) = (0, k * w);
                while done < bytes {
                    let s = 1 << (bytes - done).ilog2().min(4);
                    if s == 16 {
                        // First half of a ymm.
                        let half = Ty::vec(16 / w, elt).unwrap();
                        let x = self.load_piece(half, p, off, like);
                        let hi = self.poison(half);
                        acc = self.shuffle(x, hi, t, &(0..t.lanes()).collect::<Vec<_>>());
                    } else if acc.is_none() && s >= 2 * w {
                        let narrow = self.load_piece(Ty::vec(s / w, elt).unwrap(), p, off, like);
                        acc = self.widen(narrow, t);
                    } else {
                        let e = if s == w { elt } else { Ty::int(s * 8) };
                        let whole = Ty::vec(t.bits() / e.bits(), e).unwrap();
                        let x = self.load_piece(e, p, off + done as u64, like);
                        let v = if acc.is_none() { self.poison(whole) } else { self.bitcast(acc, whole) };
                        let v = self.insert(v, x, done / s);
                        acc = self.bitcast(v, t);
                    }
                    done += s;
                }
                acc
            })
            .collect()
    }

    /// Writes a value of any type. `like`: a Store, for its flags.
    pub fn store_value(&mut self, ty: Ty, x: &[Val], p: Val, off: u64, like: Inst) -> Res {
        if shape::legal(self.c, ty) {
            self.store_piece(x[0], p, off, like);
            return Ok(());
        }
        match ty.kind() {
            Kind::Int(b) => {
                // Bits past the end of the type are written as zeros, as LLVM does.
                let x = self.normalize(x, b, false);
                self.store_int(&x, ty.store_bytes(), p, off, like);
            }
            Kind::F16 | Kind::BF16 => self.store_piece(x[0], p, off, like),
            Kind::Agg(_) => {
                let mut x = x;
                for i in 0..self.ctx.types.fields(ty) {
                    let (t, o) = self.ctx.types.field(ty, i);
                    let (mine, rest) = x.split_at(self.piece_types(t).len());
                    self.store_value(t, mine, p, off + o, like)?;
                    x = rest;
                }
            }
            Kind::Vec { lanes: n, elt } => match shape::lanes(ty) {
                Lanes::Packed(t) if t.bits() == elt.bits() => self.store_vector(t, n, x, p, off, like),
                Lanes::Split if elt.bits() % 64 == 0 || n == 1 => {
                    let k = x.len() / n as usize;
                    for i in 0..n {
                        let mine = &x[i as usize * k..][..k];
                        self.store_value(elt, mine, p, off + (i * elt.bits() / 8) as u64, like)?;
                    }
                }
                Lanes::Mask | Lanes::Packed(_) => {
                    let int = self.lanes_to_bits(ty, x)?;
                    let int = self.normalize(&int, ty.bits(), false);
                    self.store_int(&int, ty.store_bytes(), p, off, like);
                }
                _ => return Err(format!("store of {ty:?}")),
            },
            _ => return Err(format!("store of {ty:?}")),
        }
        Ok(())
    }
    fn store_int(&mut self, x: &[Val], bytes: u32, p: Val, off: u64, like: Inst) {
        for (&x, at) in x.iter().zip((0..bytes).step_by(8)) {
            let left = (bytes - at).min(8);
            let mut done = 0;
            while done < left {
                let k = 1 << (left - done).ilog2();
                let y = self.shift(Op::LShr, x, done * 8);
                let y = self.cast(Op::Trunc, y, Ty::int(k * 8));
                self.store_piece(y, p, off + (at + done) as u64, like);
                done += k;
            }
        }
    }
    fn store_vector(&mut self, elt: Ty, n: u32, x: &[Val], p: Val, off: u64, like: Inst) {
        let w = elt.bits() / 8;
        let mut at = 0;
        for &v in x {
            let t = self.ty(v);
            let k = (n - at).min(t.lanes());
            let off = off + (at * w) as u64;
            at += k;
            if k == t.lanes() {
                self.store_piece(v, p, off, like);
                continue;
            }
            let bytes = k * w;
            if bytes < 16 {
                self.store_vector_tail(v, bytes, p, off, like);
                continue;
            }
            // Part of a ymm.
            let (lo, hi) = (self.half(v, 0), self.half(v, 1));
            self.store_piece(lo, p, off, like);
            self.store_vector_tail(hi, bytes - 16, p, off + 16, like);
        }
    }
    /// The first `bytes` bytes (less than 16) of a 128-bit vector.
    fn store_vector_tail(&mut self, v: Val, bytes: u32, p: Val, off: u64, like: Inst) {
        let elt = self.ty(v).scalar();
        let w = elt.bits() / 8;
        let mut done = 0;
        while done < bytes {
            let s = 1 << (bytes - done).ilog2();
            let x = if done == 0 && s >= 4 && s >= 2 * w {
                self.narrow(v, s / w)
            } else {
                let e = if s == w { elt } else { Ty::int(s * 8) };
                let whole = self.bitcast(v, Ty::vec(128 / e.bits(), e).unwrap());
                self.extract(whole, done / s)
            };
            self.store_piece(x, p, off + done as u64, like);
            done += s;
        }
    }

    pub fn load(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if i.mem().order > Order::NotAtomic && self.piece_types(i.ty).len() > 1 {
            let p = self.atomic_load(v)?;
            self.set(v, &p);
            return Ok(());
        }
        let p = self.load_value(i.ty, i.va(), 0, i)?;
        self.done(v, &p);
        Ok(())
    }
    pub fn store(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let ty = self.ty(i.va());
        let x = self.canon(i.va())?;
        if i.mem().order > Order::NotAtomic && x.len() > 1 {
            self.rmw_loop(v, i.vb(), &x, Rmw::Xchg)?;
        } else {
            self.store_value(ty, &x, i.vb(), 0, i)?;
        }
        self.drop_inst(v);
        Ok(())
    }

    // ---- 16 bytes at once ----

    /// `lock cmpxchg16b`: low and high half found there, and whether the exchange was made.
    fn cmpxchg16b(&mut self, v: Val, p: Val, old: &[Val], new: &[Val]) -> Res<(Val, Val, Val)> {
        if !self.c.feat.has(Feat::CX16) {
            return self.unsupported(v, "128-bit atomic without cmpxchg16b (target feature cx16)");
        }
        let (_, sig) = *self.ctx.runtime.get(rt::ASM_CMPXCHG16B).ok_or("zeus_legal::libcalls was not called")?;
        let ret = self.ctx.get_sig(sig).ret;
        let asm = InlineAsm {
            template: b"lock cmpxchg16b $3".as_slice().into(),
            constraints: b"={ax},={dx},={@ccz},=*m,{bx},{cx},{ax},{dx},~{memory},~{dirflag},~{fpsr},~{flags}".as_slice().into(),
            side_effect: true,
            align_stack: false,
            intel: false,
            can_unwind: false,
            sig,
            elem_types: [Ty::I128, Ty::VOID, Ty::VOID, Ty::VOID, Ty::VOID].into(),
        };
        let n = self.f.asms.iter().position(|a| *a == asm).unwrap_or_else(|| {
            self.f.asms.push(asm);
            self.f.asms.len() - 1
        });
        let a = self.f.add_extra_vals(&[p, new[0], new[1], old[0], old[1]]);
        let sub = FnAttr::NOUNWIND.0 as u16;
        let r = self.emit(Inst { sub, ..Inst::new(Op::Asm, ret, a, 5, n as u32) });
        let (lo, hi, ok) = (self.field(Ty::I64, r, 0), self.field(Ty::I64, r, 1), self.field(Ty::I8, r, 2));
        let ok = self.icmp0(IPred::Ne, ok);
        Ok((lo, hi, ok))
    }
    fn atomic_load(&mut self, v: Val) -> Res<Vec<Val>> {
        let i = *self.f.inst(v);
        if i.ty.bits() != 128 || !i.ty.is_int() {
            return self.unsupported(v, "atomic load");
        }
        if self.c.avx {
            // Every processor with AVX reads 16 aligned bytes at once.
            let t = Ty::vec(2, Ty::I64).unwrap();
            let x = self.emit(Inst { sub: Mem::plain(4).pack(), ty: t, flags: i.flags | Fl::VOLATILE, ..i });
            return Ok(vec![self.extract(x, 0), self.extract(x, 1)]);
        }
        let z = self.int(Ty::I64, 0);
        let (lo, hi, _) = self.cmpxchg16b(v, i.va(), &[z, z], &[z, z])?;
        Ok(vec![lo, hi])
    }
    pub fn cmpxchg(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if self.ty(i.vb()) != Ty::I128 {
            return self.unsupported(v, "atomic exchange");
        }
        let (old, new) = (self.get(i.vb()), self.get(i.vc()));
        let (lo, hi, ok) = self.cmpxchg16b(v, i.va(), &old, &new)?;
        self.set(v, &[lo, hi, ok]);
        Ok(())
    }
    pub fn atomic_rmw(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if i.ty != Ty::I128 {
            return self.unsupported(v, "atomic operation");
        }
        let x = self.get(i.vb());
        let p = self.rmw_loop(v, i.va(), &x, Rmw::from(i.c as u16))?;
        self.set(v, &p);
        Ok(())
    }
    /// Tries until nobody else wrote in between. Returns what was there.
    fn rmw_loop(&mut self, v: Val, p: Val, x: &[Val], op: Rmw) -> Res<Vec<Val>> {
        if self.ty(x[0]) != Ty::I64 || x.len() != 2 {
            return self.unsupported(v, "atomic operation");
        }
        // Any first guess will do, even one half older than the other.
        let guess = Inst::load(Ty::I64, p, Mem::plain(3)).with(Fl::VOLATILE);
        let first = [self.load_piece(Ty::I64, p, 0, guess), self.load_piece(Ty::I64, p, 8, guess)];
        let (before, after) = self.split(v);
        let again = self.block_after(before);
        self.f.push(before, Inst::br(again));
        let end = self.f.push(again, Inst::br(after));
        self.at = end;
        let old: Vec<Val> = first
            .iter()
            .map(|&g| {
                let phi = self.f.phi(Ty::I64, &[(g, before), (g, again)]);
                self.emit(phi)
            })
            .collect();
        let new = self.rmw_value(v, op, &old, x)?;
        let (lo, hi, ok) = self.cmpxchg16b(v, p, &old, &new)?;
        for (phi, seen) in old.iter().zip([lo, hi]) {
            let a = self.f.inst(*phi).a as usize;
            self.f.extra[a + 2] = seen.0;
        }
        self.f.insts[end.ix()] = Inst::cond_br(ok, after, again);
        self.at = v;
        Ok(vec![lo, hi])
    }
    fn rmw_value(&mut self, v: Val, op: Rmw, old: &[Val], x: &[Val]) -> Res<Vec<Val>> {
        let pick = |l: &mut Self, p: IPred| {
            let c = l.wide_icmp(p, old, x);
            old.iter().zip(x).map(|(&a, &b)| l.select(c, a, b)).collect()
        };
        Ok(match op {
            Rmw::Xchg => x.to_vec(),
            Rmw::Add => self.wide_bin(Op::Add, 128, old, x)?,
            Rmw::Sub => self.wide_bin(Op::Sub, 128, old, x)?,
            Rmw::And => self.wide_bin(Op::And, 128, old, x)?,
            Rmw::Or => self.wide_bin(Op::Or, 128, old, x)?,
            Rmw::Xor => self.wide_bin(Op::Xor, 128, old, x)?,
            Rmw::Nand => {
                let r = self.wide_bin(Op::And, 128, old, x)?;
                r.into_iter().map(|r| self.not(r)).collect()
            }
            Rmw::Max => pick(self, IPred::Sgt),
            Rmw::Min => pick(self, IPred::Slt),
            Rmw::UMax => pick(self, IPred::Ugt),
            Rmw::UMin => pick(self, IPred::Ult),
            _ => return self.unsupported(v, "atomic operation"),
        })
    }
}
