//! Which objects pointers come from, and which instructions touch the same memory.
use crate::poly::{Atom, Poly, Polys};
use zeus_ir::{Ctx, Fl, FnAttr, Func, Intrinsic, Op, Order, ParamAttr, SymKind, Val, util::BitSet};

/// The pointer an address is computed from, going through GEPs.
pub fn root(f: &Func, mut p: Val) -> Val {
    for _ in 0..64 {
        let i = f.inst(p);
        if i.op != Op::Gep {
            break;
        }
        p = i.va();
    }
    p
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
enum Object {
    /// Memory made by this function.
    Local,
    Global,
    /// A `noalias` parameter.
    Restrict,
    Param,
    Unknown,
}

fn object(ctx: &Ctx, f: &Func, r: Val) -> Object {
    let i = f.inst(r);
    match i.op {
        Op::Alloca => Object::Local,
        Op::SymAddr if matches!(ctx.syms[i.a as usize].kind, SymKind::Data { .. } | SymKind::Func { .. }) => Object::Global,
        Op::Param if ctx.get_sig(f.sig).attr(i.a as usize).attrs.any(ParamAttr::NOALIAS | ParamAttr::BYVAL) => Object::Restrict,
        Op::Param => Object::Param,
        Op::Call if i.call_attrs().has(FnAttr::ALLOC) || ctx.get_sig(zeus_ir::SigId(i.c)).ret_attr.attrs.has(ParamAttr::NOALIAS) => {
            Object::Local
        }
        _ => Object::Unknown,
    }
}

/// Bytes read or written by a Load or a Store, its pointer, and whether it writes.
pub fn access(f: &Func, v: Val) -> Option<(Val, u32, bool)> {
    let i = f.inst(v);
    match i.op {
        Op::Load => Some((i.va(), i.ty.store_bytes(), false)),
        Op::Store => Some((i.vb(), f.ty(i.va()).store_bytes(), true)),
        _ => None,
    }
}

/// A Load or a Store like any other: neither volatile nor atomic, of a type with a plain memory layout.
pub fn is_simple(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Load => !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic,
        Op::Store => !i.flags.any(Fl::VOLATILE | Fl::NONTEMPORAL) && i.mem().order == Order::NotAtomic,
        _ => false,
    }
}

/// What an instruction does besides computing.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Touch {
    Nothing,
    Read,
    Write,
    /// Everything stays on its side: volatile, atomic, may not return, unknown.
    Barrier,
}

pub fn touch(f: &Func, v: Val) -> Touch {
    let i = f.inst(v);
    match i.op {
        Op::Load if is_simple(f, v) => Touch::Read,
        Op::Store if is_simple(f, v) => Touch::Write,
        Op::Call => {
            let a = i.call_attrs();
            if !a.has(FnAttr::NOUNWIND | FnAttr::WILLRETURN) {
                Touch::Barrier
            } else if a.has(FnAttr::READNONE) {
                Touch::Nothing
            } else if a.has(FnAttr::READONLY) {
                Touch::Read
            } else {
                Touch::Write
            }
        }
        Op::Intrin => match Intrinsic::from(i.sub) {
            n if n.is_pure() => Touch::Nothing,
            Intrinsic::Assume | Intrinsic::NoAliasScope => Touch::Nothing,
            Intrinsic::MaskedLoad | Intrinsic::MaskedGather => Touch::Read,
            Intrinsic::MaskedStore | Intrinsic::MaskedScatter | Intrinsic::Prefetch => Touch::Write,
            _ => Touch::Barrier,
        },
        Op::MemCpy | Op::MemMove | Op::MemSet if !i.flags.has(Fl::VOLATILE) => Touch::Write,
        Op::Alloca if !i.flags.has(Fl::DYNAMIC) => Touch::Nothing,
        Op::Phi | Op::Nop => Touch::Nothing,
        op if op.is_pure() => Touch::Nothing,
        _ => Touch::Barrier,
    }
}

/// Alias facts of one function.
#[derive(Default)]
pub struct Mem {
    /// Locals whose address goes somewhere we cannot follow.
    escaped: BitSet,
    ready: bool,
}

impl Mem {
    pub fn clear(&mut self) {
        self.ready = false;
    }
    fn prepare(&mut self, f: &Func) {
        self.ready = true;
        self.escaped.reset(f.insts.len());
        for &b in &f.layout {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                match i.op {
                    Op::Load | Op::Gep | Op::ICmp | Op::MemCpy | Op::MemMove | Op::MemSet => {}
                    Op::Store => self.escape(f, i.va()),
                    Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) => {}
                    _ => f.each_operand(v, |o| self.escape(f, o)),
                }
            }
        }
    }
    fn escape(&mut self, f: &Func, v: Val) {
        if f.ty(v).is_ptr() {
            self.escaped.add(root(f, v).ix());
        }
    }
    /// Are two pointers known to come from different objects?
    pub fn distinct(&mut self, ctx: &Ctx, f: &Func, p: Val, q: Val) -> bool {
        let (p, q) = (root(f, p), root(f, q));
        if p == q {
            return false;
        }
        use Object::*;
        match (object(ctx, f, p), object(ctx, f, q)) {
            (Global, Global) => f.inst(p).a != f.inst(q).a,
            (Local | Restrict, Local | Global | Restrict | Param) | (Global | Param, Local | Restrict) => true,
            (Local, Unknown) => self.private(f, p),
            (Unknown, Local) => self.private(f, q),
            _ => false,
        }
    }
    /// Memory made by this function that nothing else can reach.
    pub fn is_private(&mut self, f: &Func, r: Val) -> bool {
        matches!(f.op(r), Op::Alloca) && self.private(f, r)
    }
    /// A local nobody else can reach. (Values made after the last count are not known: say no.)
    fn private(&mut self, f: &Func, r: Val) -> bool {
        if !self.ready {
            self.prepare(f);
        }
        r.ix() < self.escaped.words.len() * 64 && !self.escaped.has(r.ix())
    }
    /// Can two Loads or Stores of the same run of straight code overlap?
    pub fn may_overlap(&mut self, ctx: &Ctx, f: &Func, polys: &mut Polys, x: Val, y: Val) -> bool {
        let (Some((p, n, _)), Some((q, m, _))) = (access(f, x), access(f, y)) else { return true };
        if let Some(d) = polys.get(f, p).distance(&polys.get(f, q)) {
            return d < m as i64 && -d < n as i64;
        }
        !self.distinct(ctx, f, p, q) && f.alias_info_may_overlap(ctx, x, y)
    }
}

/// The only pointer among the atoms of an address, when the rest is offsets.
pub fn base_atom(f: &Func, polys: &Polys, p: &Poly) -> Option<u32> {
    let mut base = None;
    for &(m, c) in &p.terms {
        if m[1] != 0 {
            continue;
        }
        let ptr = match polys.kind(m[0]) {
            Atom::Sym(_) => true,
            Atom::Val(v, _) => f.ty(v).is_ptr(),
            Atom::Iv(_) => false,
        };
        if ptr && (c != 1 || base.replace(m[0]).is_some()) {
            return None;
        }
    }
    base
}
