//! Constants outside of code: addresses, and the initial bytes of variables.
use crate::bits::{R, bad};
use crate::table::{Const, Consts, CstKind, pack};
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use zeus_ir::lower::{Cst, Data};
use zeus_ir::*;

/// What a value id of the module names.
#[derive(Copy, Clone, Debug)]
pub enum Global {
    Sym(Sym),
    /// Index in [`crate::module::Shared::intrinsics`].
    Intrinsic(u32),
    /// Read into a field of the context (llvm.used...).
    Special,
}

/// Steps spent on constant expressions, by all threads together. Subexpressions are shared: without a limit on the whole, a small
/// file could take forever. The sum does not depend on the order things are read in.
pub struct Work {
    done: AtomicU64,
    limit: u64,
}

impl Work {
    pub fn new(bytes: usize) -> Work {
        Work { done: AtomicU64::new(0), limit: if cfg!(test) { 1 << 20 } else { (30 << 20) + 64 * bytes as u64 } }
    }
    /// One step more, `depth` calls down.
    #[inline]
    pub fn step(&self, depth: u32) -> R<()> {
        if depth > 250 || self.done.fetch_add(1, Relaxed) > self.limit {
            return bad("bitcode: constant expressions too complex");
        }
        Ok(())
    }
}

/// Constants by value id: those of the module, then those of one function.
#[derive(Copy, Clone)]
pub struct Space<'s> {
    pub work: &'s Work,
    pub types: &'s Types,
    pub globals: &'s [Global],
    pub module: &'s Consts,
    /// Id of the first constant of the function, `u32::MAX` out of one.
    pub first: u32,
    pub local: &'s Consts,
}

pub enum Item<'s> {
    Global(Global),
    /// With the tables it refers to.
    Cst(Const, &'s Consts),
}

impl<'s> Space<'s> {
    pub fn get(&self, id: u32) -> Option<Item<'s>> {
        let n = self.globals.len();
        if let Some(&g) = self.globals.get(id as usize) {
            return Some(Item::Global(g));
        }
        if let Some(&c) = self.module.list.get(id as usize - n) {
            return Some(Item::Cst(c, self.module));
        }
        let c = *self.local.list.get(id.checked_sub(self.first)? as usize)?;
        Some(Item::Cst(c, self.local))
    }
    pub fn ty(&self, id: u32) -> Option<Ty> {
        Some(match self.get(id)? {
            Item::Global(_) => Ty::PTR,
            Item::Cst(c, _) => c.ty,
        })
    }

    pub fn is_null(&self, id: u32) -> bool {
        matches!(self.get(id), Some(Item::Cst(c, _)) if matches!(c.kind, CstKind::Null | CstKind::Undef | CstKind::Poison))
    }
    /// Value ids of the fields of a constant of that type; none for a null one.
    pub fn elements(&self, id: u32, ty: Ty) -> Option<&'s [u32]> {
        match self.get(id)? {
            Item::Cst(c, t) if c.ty == ty && c.kind == CstKind::Agg => Some(t.ids_of(&c)),
            Item::Cst(c, _) if c.ty == ty && c.kind == CstKind::Null => Some(&[]),
            _ => None,
        }
    }

    /// The value of a scalar constant made of symbols and numbers; `None` when it takes instructions to compute it.
    pub fn eval(&self, id: u32) -> R<Option<Cst>> {
        self.eval_in(id, 0)
    }
    fn eval_in(&self, id: u32, depth: u32) -> R<Option<Cst>> {
        self.work.step(depth)?;
        let Some(item) = self.get(id) else { return bad("bitcode: invalid constant reference") };
        let (c, t) = match item {
            Item::Global(Global::Sym(s)) => return Ok(Some(Cst::sym(s))),
            Item::Global(_) => return Ok(None),
            Item::Cst(c, t) => (c, t),
        };
        if c.ty.is_agg() || c.ty.is_vec() || c.ty.bits() == 0 || c.ty.bits() > 128 {
            return Ok(None);
        }
        let bits = c.ty.bits();
        let sub = |id| self.eval_in(id, depth + 1);
        Ok(match c.kind {
            CstKind::Null => Some(Cst::Num(0)),
            CstKind::Undef => Some(Cst::Undef),
            CstKind::Poison => Some(Cst::Poison),
            CstKind::Bits => Some(Cst::Num(c.imm() as u128)),
            CstKind::Bytes => Some(Cst::Num(t.bytes_of(&c).iter().rev().fold(0, |v, &b| v << 8 | b as u128))),
            CstKind::Same => sub(c.a)?,
            CstKind::BlockAddr => match self.get(c.a) {
                Some(Item::Global(Global::Sym(func))) => Some(Cst::Block { func, block: Block(c.b) }),
                _ => return bad("bitcode: invalid blockaddress"),
            },
            CstKind::Cast => {
                let from = Ty(c.b);
                if from.is_vec() || from.is_agg() || from.bits() > 128 || from.bits() == 0 {
                    return Ok(None);
                }
                let v = sub(c.a)?;
                match (c.op, v) {
                    (_, Some(Cst::Undef | Cst::Poison)) => v,
                    // Dropping high bits is left to whoever uses the value.
                    (Op::Trunc, _) => v,
                    (Op::PtrToInt | Op::IntToPtr | Op::BitCast, v) if bits <= from.bits() => v,
                    (Op::PtrToInt | Op::IntToPtr | Op::ZExt, Some(Cst::Num(n))) => Some(Cst::Num(low(n, from.bits()))),
                    (Op::SExt, Some(Cst::Num(n))) => {
                        let up = 128 - from.bits();
                        Some(Cst::Num((((n << up) as i128) >> up) as u128))
                    }
                    _ => None,
                }
            }
            CstKind::Bin => {
                let (Some(a), Some(b)) = (sub(c.a)?, sub(c.b)?) else { return Ok(None) };
                match c.op {
                    Op::Add => a.add(b),
                    Op::Sub => a.sub(b),
                    Op::Xor => a.xor(b, bits),
                    op => match (a, b) {
                        (Cst::Num(a), Cst::Num(b)) => int_op(op, low(a, bits), low(b, bits), bits).map(Cst::Num),
                        _ => None,
                    },
                }
            }
            CstKind::Gep => {
                let ids = t.ids_of(&c);
                let Some(base) = sub(ids[0])? else { return Ok(None) };
                let mut idx = Vec::with_capacity(ids.len() - 1);
                for &i in &ids[1..] {
                    let Some(ty) = self.ty(i) else { return bad("bitcode: invalid constant reference") };
                    let v = sub(i)?;
                    let (true, Some(v)) = (ty.is_int(), v.and_then(|v| v.as_i64(ty.bits()))) else { return Ok(None) };
                    idx.push(v);
                }
                let off = lower::const_offset(self.types, Ty(c.c), &idx)?;
                base.add(Cst::Num(off as u64 as u128))
            }
            _ => None,
        })
    }
}

fn low(v: u128, bits: u32) -> u128 {
    v & (u128::MAX >> (128 - bits))
}

fn int_op(op: Op, a: u128, b: u128, bits: u32) -> Option<u128> {
    Some(match op {
        Op::Mul => a.wrapping_mul(b),
        Op::And => a & b,
        Op::Or => a | b,
        Op::Shl if b < bits as u128 => a << b,
        Op::LShr if b < bits as u128 => a >> b,
        _ => return None,
    })
}

/// Writes a constant of type `ty` at byte `at` of a variable. What is not written is zero.
pub fn write(space: &Space, ctx: &mut Ctx, data: &Data, this: Sym, id: u32, ty: Ty, at: u64) -> R<()> {
    // The place was made for that type.
    if space.ty(id) != Some(ty) {
        return bad("bitcode: initializer of another type");
    }
    match space.get(id) {
        Some(Item::Cst(c, t)) => match c.kind {
            CstKind::Null => return Ok(()),
            CstKind::Undef | CstKind::Poison => {
                ctx.add_hole(this, at, space.types.size(ty));
                return Ok(());
            }
            CstKind::Bits => {
                data.bytes(ctx, at, &c.imm().to_le_bytes()[..ty.store_bytes() as usize]);
                return Ok(());
            }
            CstKind::Bytes => {
                data.bytes(ctx, at, t.bytes_of(&c));
                return Ok(());
            }
            CstKind::Agg if ty.is_vec() => {
                let (elt, ids) = (ty.scalar(), t.ids_of(&c));
                if elt.bits() % 8 == 0 {
                    for (i, &id) in ids.iter().enumerate() {
                        write(space, ctx, data, this, id, elt, at + i as u64 * (elt.bits() / 8) as u64)?;
                    }
                } else {
                    data.bytes(ctx, at, &packed(space, elt, ids)?);
                }
                return Ok(());
            }
            CstKind::Agg => {
                for (i, &id) in t.ids_of(&c).iter().enumerate() {
                    let (f, off) = space.types.field(ty, i as u64);
                    // Skipping empty fields bounds the work by the size of the variable.
                    if space.types.size(f) != 0 {
                        write(space, ctx, data, this, id, f, at + off)?;
                    }
                }
                return Ok(());
            }
            CstKind::Refused => return bad(t.refused[c.a as usize].clone()),
            _ => {}
        },
        _ => {}
    }
    match space.eval(id)? {
        Some(c) => Ok(data.scalar(ctx, this, at, ty, c)?),
        None => bad("an initializer that is neither a number nor an address plus an offset is not supported"),
    }
}

/// Bytes of a vector whose elements are not a whole number of bytes. Undefined elements are zeros.
fn packed(space: &Space, elt: Ty, ids: &[u32]) -> R<Vec<u8>> {
    let mut words: Vec<[u64; 2]> = Vec::with_capacity(ids.len());
    for &id in ids {
        words.push(match space.eval(id)? {
            _ if space.ty(id) != Some(elt) => return bad("bitcode: vector element of another type"),
            Some(Cst::Num(n)) => [n as u64, (n >> 64) as u64],
            Some(Cst::Undef | Cst::Poison) => [0; 2],
            _ => return bad("a constant vector of expressions is not supported here"),
        });
    }
    let mut out = Vec::new();
    pack(&mut out, elt.bits(), words.iter().map(|w| &w[..]));
    Ok(out)
}
