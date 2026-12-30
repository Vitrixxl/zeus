//! `-fstack-protector`: a secret word under the saved registers, checked before the function returns. Which functions have one, and where their locals go: arrays right
//! under it, everything else lower, so that a write past the end of an array meets it first. The same choices as LLVM (StackProtector.cpp). `emit` writes the
//! instructions.
use super::*;

/// How close to the secret word a local goes.
#[derive(Copy, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Near {
    Plain,
    /// An array under 8 bytes.
    Small,
    /// 8 bytes or more.
    Large,
}

/// The size from which an array of characters is one to protect.
const BUFFER: u64 = 8;

/// Is there an array in this type that wants protection? `strong`: of anything, not only of characters.
fn array(types: &Types, ty: Ty, strong: bool) -> Near {
    if !ty.is_agg() {
        return Near::Plain;
    }
    match types.def(ty) {
        TypeDef::Array { elem, .. } if *elem == Ty::I8 || strong => {
            if types.size(ty) >= BUFFER {
                Near::Large
            } else if strong {
                Near::Small
            } else {
                Near::Plain
            }
        }
        TypeDef::Struct { fields, .. } => fields.iter().map(|&f| array(types, f, strong)).max().unwrap_or(Near::Plain),
        _ => Near::Plain,
    }
}

/// None: no protection here. Otherwise, how near each local goes, in the order of the function.
pub(super) fn locals(ctx: &Ctx, f: &Func, rpo: &[Block]) -> Option<Vec<(Val, Near)>> {
    if !f.attrs.any(FnAttr::SSP | FnAttr::SSPSTRONG | FnAttr::SSPREQ) || f.attrs.has(FnAttr::NAKED) {
        return None;
    }
    let strong = f.attrs.any(FnAttr::SSPSTRONG | FnAttr::SSPREQ);
    // Looked at on the way out: nothing to protect in a function that never returns.
    let returns = rpo.iter().any(|&b| f.op(f.term(b)) == Op::Ret);
    if !returns {
        return None;
    }
    let mut need = f.attrs.has(FnAttr::SSPREQ);
    let mut out = Vec::new();
    for &b in rpo {
        let mut v = f.first(b);
        while v.is_some() {
            let i = f.inst(v);
            if i.op == Op::Alloca {
                if i.flags.has(Fl::DYNAMIC) {
                    // Under everything else: what runs over it meets the word like the rest.
                    need = true;
                } else {
                    let hint = Ty(i.c);
                    let near = if !hint.is_void() && ctx.types.size(hint) == i.a as u64 {
                        array(&ctx.types, hint, strong)
                    } else if i.a as u64 >= BUFFER {
                        // `alloca T, n`, or a type that is not known any more.
                        Near::Large
                    } else if strong {
                        Near::Small
                    } else {
                        Near::Plain
                    };
                    need |= near != Near::Plain;
                    out.push((v, near));
                }
            }
            v = f.next(v);
        }
    }
    (need || strong && leaves(f, rpo)).then_some(out)
}

impl Isel<'_> {
    /// Gives a local its place, above those that have one.
    pub(super) fn place_local(&mut self, v: Val) -> Res {
        let i = self.f.inst(v);
        // More than 16: room to align by hand.
        let align = 1u32 << i.sub;
        let size = if align > 16 { i.a + align } else { i.a };
        let at = self.m.alloca_size.next_multiple_of(align.min(16));
        self.s.alloca[v.ix()] = at as i32;
        self.m.alloca_size = at.checked_add(size).filter(|&n| n < 1 << 30).ok_or("x64: frame too big")?;
        Ok(())
    }
}

/// Does the address of a local go where it can be written through by someone else, or past its end?
fn leaves(f: &Func, rpo: &[Block]) -> bool {
    // What each value may point to: a local of so many bytes, at an offset if it is known.
    let mut to: Vec<Option<(u32, Option<i64>)>> = vec![None; f.insts.len()];
    let mut changed = true;
    let mut rounds = 0;
    while std::mem::take(&mut changed) && rounds < 8 {
        rounds += 1;
        for &b in rpo {
            let mut v = f.first(b);
            while v.is_some() {
                let i = f.inst(v);
                let mut mine = None;
                let from = |o: Val| if f.op(o).is_const() { None } else { to[o.ix()] };
                match i.op {
                    Op::Alloca => mine = Some((if i.flags.has(Fl::DYNAMIC) { 0 } else { i.a }, Some(0))),
                    Op::Gep => mine = from(i.va()).map(|(n, at)| (n, at.filter(|_| i.vb().is_none()).map(|a| a + i.disp() as i64))),
                    Op::Phi => f.phi_pairs(v).for_each(|(o, _)| mine = mine.or(from(o).map(|(n, _)| (n, None)))),
                    Op::Select => mine = from(i.vb()).or(from(i.vc())).map(|(n, _)| (n, None)),
                    Op::Freeze => mine = from(i.va()),
                    Op::Store if from(i.va()).is_some() => return true,
                    Op::Load | Op::Store => {
                        let (p, ty) = if i.op == Op::Load { (i.va(), i.ty) } else { (i.vb(), f.ty(i.va())) };
                        if let Some((n, Some(at))) = from(p)
                            && (at < 0 || at + ty.store_bytes() as i64 > n as i64)
                        {
                            return true;
                        }
                    }
                    Op::Ret | Op::AtomicRmw => {}
                    Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) => {}
                    _ => {
                        // A call, a block copy, a comparison, a conversion to a number...
                        let mut out = false;
                        f.each_operand(v, |o| out |= from(o).is_some());
                        if out {
                            return true;
                        }
                    }
                }
                if mine.is_some() && to[v.ix()].is_none() {
                    to[v.ix()] = mine;
                    changed = true;
                }
                v = f.next(v);
            }
        }
    }
    false
}
