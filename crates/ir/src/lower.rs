//! From LLVM's constructs to Zeus's flat ones: what both readers (text and bitcode) share. Nothing here knows a syntax.
use crate::{util::Map, *};

mod x86;
pub use x86::X86;

/// Where instructions go.
#[derive(Copy, Clone, Debug)]
pub enum At {
    /// After what the block holds so far.
    End(Block),
    Before(Val),
}

/// Adds an instruction there.
#[inline]
pub fn emit(f: &mut Func, at: At, i: Inst) -> Val {
    match at {
        At::End(b) => f.push(b, i),
        At::Before(v) => f.insert_before(v, i),
    }
}

/// An instruction that only stands for another value, as [`gep`] returns for a null offset.
#[inline]
pub fn copy_of(i: &Inst) -> Option<Val> {
    (i.op == Op::Gep && i.vb().is_none() && i.disp() == 0 || i.op == Op::BitCast && i.sub == COPY).then_some(i.va())
}
const COPY: u16 = 1;

/// `v` under another number: for a value that was referred to before it was known to be `v`. Readers remove them with
/// [`forward_copies`].
pub fn copy(ty: Ty, v: Val) -> Inst {
    Inst { sub: COPY, ..Inst::un(Op::BitCast, ty, v) }
}

/// Replaces the uses of every copy by what it stands for, and removes them.
pub fn forward_copies(f: &mut Func) {
    let mut to: Vec<Val> = Vec::new();
    for v in 0..f.insts.len() {
        if let Some(x) = copy_of(&f.insts[v]) {
            if to.is_empty() {
                to = (0..f.insts.len() as u32).map(Val).collect();
            }
            to[v] = x;
        }
    }
    if to.is_empty() {
        return;
    }
    for v in 0..to.len() {
        // Chains; a cycle can only be in unreachable code.
        let mut x = to[v];
        for _ in 0..to.len() {
            let n = to[x.ix()];
            if n == x {
                break;
            }
            x = n;
        }
        to[v] = if to[x.ix()] == x { x } else { f.poison(f.ty(Val(v as u32))) };
    }
    for v in 0..to.len() {
        let val = Val(v as u32);
        if to[v] != val && !f.block_of(val).is_none() {
            f.remove(val);
        } else {
            f.map_operands(val, |o| to.get(o.ix()).copied().unwrap_or(o));
        }
    }
}

// ---- constants ----

/// A scalar constant, possibly made of symbols. Arithmetic wraps: a narrower type simply drops the high bits.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Cst {
    Undef,
    Poison,
    /// An integer, an absolute pointer, or the bits of a float. Types over 128 bits: that number, never a negative one.
    Num(u128),
    /// `plus - minus + off`; not both `None`.
    Addr { plus: Option<Sym>, minus: Option<Sym>, off: i64 },
    Block { func: Sym, block: Block },
}

impl Cst {
    pub const fn sym(s: Sym) -> Cst {
        Cst::Addr { plus: Some(s), minus: None, off: 0 }
    }
    fn addr(plus: Option<Sym>, minus: Option<Sym>, off: i64) -> Cst {
        match (plus, minus) {
            (None, None) => Cst::Num(off as u64 as u128),
            (a, b) if a == b => Cst::Num(off as u64 as u128),
            _ => Cst::Addr { plus, minus, off },
        }
    }
    fn parts(self) -> Option<(Option<Sym>, Option<Sym>, i64)> {
        match self {
            Cst::Num(n) => Some((None, None, n as i64)),
            Cst::Addr { plus, minus, off } => Some((plus, minus, off)),
            _ => None,
        }
    }
    /// The number, sign-extended from `bits`.
    pub fn as_i64(self, bits: u32) -> Option<i64> {
        match self {
            Cst::Num(n) if (1..=64).contains(&bits) => Some(sext(n as u64, bits)),
            Cst::Num(n) => Some(n as i64),
            _ => None,
        }
    }
    /// `None` when the result is not of the form `plus - minus + off`.
    pub fn add(self, o: Cst) -> Option<Cst> {
        match (self, o) {
            (Cst::Poison, _) | (_, Cst::Poison) => return Some(Cst::Poison),
            (Cst::Undef, _) | (_, Cst::Undef) => return Some(Cst::Undef),
            (Cst::Num(a), Cst::Num(b)) => return Some(Cst::Num(a.wrapping_add(b))),
            _ => {}
        }
        let ((p, m, x), (q, n, y)) = (self.parts()?, o.parts()?);
        // Opposite symbols cancel out.
        let (p, n) = if p == n { (None, None) } else { (p, n) };
        let (q, m) = if q == m { (None, None) } else { (q, m) };
        if p.is_some() && q.is_some() || m.is_some() && n.is_some() {
            return None;
        }
        Some(Cst::addr(p.or(q), m.or(n), x.wrapping_add(y)))
    }
    pub fn neg(self) -> Option<Cst> {
        match self {
            Cst::Num(n) => Some(Cst::Num(n.wrapping_neg())),
            Cst::Addr { plus, minus, off } => Some(Cst::addr(minus, plus, off.wrapping_neg())),
            Cst::Block { .. } => None,
            c => Some(c),
        }
    }
    pub fn sub(self, o: Cst) -> Option<Cst> {
        if self == o && !matches!(self, Cst::Undef | Cst::Poison) {
            return Some(Cst::Num(0));
        }
        self.add(o.neg()?)
    }
    /// Exclusive or, in an integer type of `bits` bits.
    pub fn xor(self, o: Cst, bits: u32) -> Option<Cst> {
        let ones = u128::MAX >> (128 - bits);
        match (self, o) {
            (Cst::Num(a), Cst::Num(b)) => Some(Cst::Num(a ^ b)),
            // ~x is -x - 1.
            (x, Cst::Num(b)) | (Cst::Num(b), x) if b & ones == ones => x.neg()?.add(Cst::Num(u128::MAX)),
            (x, Cst::Num(b)) | (Cst::Num(b), x) if b & ones == 0 => Some(x),
            _ => None,
        }
    }
    /// The interned constant of that type, or `None` when it takes instructions.
    pub fn constant(self, f: &mut Func, ty: Ty) -> Option<Val> {
        Some(match self {
            Cst::Undef => f.undef(ty),
            Cst::Poison => f.poison(ty),
            Cst::Num(n) if ty.bits() <= 64 => {
                let n = trunc(n as u64, ty.bits());
                if ty.is_float() { f.fconst(ty, n) } else { f.iconst(ty, n) }
            }
            Cst::Num(n) => {
                let mut b = (n & (u128::MAX >> (128 - ty.bits().min(128)))).to_le_bytes().to_vec();
                b.resize(ty.store_bytes() as usize, 0);
                f.wconst(ty, &b)
            }
            Cst::Addr { plus: Some(s), minus: None, off } if ty.is_ptr() => f.sym_addr(s, off),
            Cst::Block { func, block } if ty.is_ptr() => f.block_addr(func, block),
            _ => return None,
        })
    }
    /// A value of that type, with instructions there when it takes some.
    pub fn value(self, f: &mut Func, at: At, ty: Ty) -> Result<Val, String> {
        if let Some(v) = self.constant(f, ty) {
            return Ok(v);
        }
        if !ty.is_int_or_ptr() || ty.bits() > 64 {
            return Err(format!("address in a constant of type {ty:?}"));
        }
        let int = |f: &mut Func, p: Val| emit(f, at, Inst::un(Op::PtrToInt, Ty::I64, p));
        let v = match self {
            Cst::Addr { plus, minus, off } => {
                let a = match plus {
                    Some(s) => {
                        let p = f.sym_addr(s, off);
                        int(f, p)
                    }
                    None => f.iconst(Ty::I64, off as u64),
                };
                match minus {
                    Some(m) => {
                        let m = f.sym_addr(m, 0);
                        let m = int(f, m);
                        emit(f, at, Inst::bin(Op::Sub, Ty::I64, a, m))
                    }
                    None => a,
                }
            }
            Cst::Block { func, block } => {
                let p = f.block_addr(func, block);
                int(f, p)
            }
            _ => unreachable!(),
        };
        Ok(match ty.bits() {
            _ if ty.is_ptr() => emit(f, at, Inst::un(Op::IntToPtr, ty, v)),
            64 => v,
            _ => emit(f, at, Inst::un(Op::Trunc, ty, v)),
        })
    }
}

/// A vector or aggregate out of its fields. A constant when they all are, else instructions there.
pub fn aggregate(f: &mut Func, at: At, ty: Ty, fields: &[Val]) -> Val {
    let all = |f: &Func, t: fn(&Inst) -> bool| fields.iter().all(|&v| t(f.inst(v)));
    if !all(f, |i| i.op.is_const()) {
        let mut v = f.poison(ty);
        for (n, &x) in fields.iter().enumerate() {
            v = if ty.is_vec() {
                let n = f.iconst(Ty::I64, n as u64);
                emit(f, at, Inst::new(Op::InsertElt, ty, v.0, x.0, n.0))
            } else {
                emit(f, at, Inst::new(Op::InsertValue, ty, v.0, x.0, n as u32))
            };
        }
        return v;
    }
    if all(f, |i| i.op == Op::Zero || matches!(i.op, Op::IConst | Op::FConst) && i.imm() == 0) {
        return f.zero(ty);
    }
    if all(f, |i| i.op == Op::Poison) {
        return f.poison(ty);
    }
    if all(f, |i| i.op == Op::Undef) {
        return f.undef(ty);
    }
    if !ty.is_vec() || !all(f, |i| matches!(i.op, Op::IConst | Op::FConst | Op::WConst | Op::Zero)) {
        return f.agg_const(ty, fields);
    }
    let bits = ty.scalar().bits() as usize;
    let mut out = vec![0u8; ty.store_bytes() as usize];
    for (n, &x) in fields.iter().enumerate() {
        let b = f.const_bytes(x).unwrap();
        if bits % 8 == 0 {
            out[n * bits / 8..][..bits / 8].copy_from_slice(&b);
        } else {
            for i in 0..bits {
                out[(n * bits + i) / 8] |= (b[i / 8] >> (i % 8) & 1) << ((n * bits + i) % 8);
            }
        }
    }
    f.wconst(ty, &out)
}

// ---- pointers ----

/// Byte offset of constant GEP indices.
pub fn const_offset(types: &Types, elem: Ty, idx: &[i64]) -> Result<i64, String> {
    let mut off = 0i64;
    let mut ty = elem;
    for (n, &i) in idx.iter().enumerate() {
        if n == 0 {
            off = off.wrapping_add(i.wrapping_mul(types.size(ty) as i64));
        } else {
            let (t, o) = step(types, ty, i)?;
            off = off.wrapping_add(o);
            ty = t;
        }
    }
    Ok(off)
}

/// Type and offset of field `i`, which may be out of an array.
fn step(types: &Types, ty: Ty, i: i64) -> Result<(Ty, i64), String> {
    if ty.is_agg()
        && let TypeDef::Struct { fields, .. } = types.def(ty)
    {
        if i < 0 || i as usize >= fields.len() {
            return Err("getelementptr: no such field".into());
        }
        let (t, o) = types.field(ty, i as u64);
        return Ok((t, o as i64));
    }
    let e = indexed(types, ty)?;
    Ok((e, i.wrapping_mul(types.size(e) as i64)))
}

/// Element type of an array or a vector.
fn indexed(types: &Types, ty: Ty) -> Result<Ty, String> {
    if ty.is_vec() {
        return Ok(ty.scalar());
    }
    match ty.is_agg().then(|| types.def(ty)) {
        Some(TypeDef::Array { elem, .. }) => Ok(*elem),
        _ => Err("getelementptr: index into a scalar".into()),
    }
}

/// Flattens `getelementptr elem, base, idx...`. `flags`: INBOUNDS and NUW (nusw alone gives none). Returns the last
/// instruction, not added yet; the ones it needs are added there. See [`copy_of`] when all indices are 0.
pub fn gep(types: &Types, f: &mut Func, at: At, elem: Ty, base: Val, idx: &[Val], flags: Fl) -> Result<Inst, String> {
    if f.ty(base).is_vec() || idx.iter().any(|&i| f.ty(i).is_vec()) {
        return vector_gep(types, f, at, elem, base, idx);
    }
    let (mut base, mut ty) = (base, elem);
    // The last variable part, not added yet: (index, scale), then the constant.
    let mut var: Option<(Val, u64)> = None;
    let mut disp = 0i64;
    for (n, &i) in idx.iter().enumerate() {
        if let Some(k) = f.as_sconst(i) {
            let (t, o) = if n == 0 { (ty, k.wrapping_mul(types.size(ty) as i64)) } else { step(types, ty, k)? };
            (ty, disp) = (t, disp.wrapping_add(o));
            continue;
        }
        if !f.ty(i).is_int() {
            return Err("getelementptr: bad index".into());
        }
        if n > 0 {
            ty = indexed(types, ty)?;
        }
        let scale = types.size(ty);
        if scale == 0 {
            continue;
        }
        // Constants read since the last variable stay with it: LLVM promises that point is in bounds too.
        if let Some(v) = var.replace((i, scale)) {
            let g = flat(f, at, base, Some(v), std::mem::take(&mut disp), flags);
            base = emit(f, at, g);
        }
    }
    Ok(flat(f, at, base, var, disp, flags))
}

/// `base + index * scale + disp`, with more instructions when it does not fit in one.
fn flat(f: &mut Func, at: At, mut base: Val, var: Option<(Val, u64)>, disp: i64, flags: Fl) -> Inst {
    let d = match i32::try_from(disp) {
        Ok(d) => d,
        Err(_) => {
            // Added last on its own, or first when there is an index too: that point is not known to be in bounds.
            let k = f.iconst(Ty::I64, disp as u64);
            if var.is_none() {
                return Inst::gep(base, k, 1, 0).with(flags);
            }
            base = emit(f, at, Inst::gep(base, k, 1, 0).with(flags.without(Fl::INBOUNDS)));
            0
        }
    };
    let Some((mut i, mut scale)) = var else { return Inst::offset(base, d).with(flags) };
    i = to_i64(f, at, i);
    if scale > u16::MAX as u64 {
        let k = f.iconst(Ty::I64, scale);
        let mut m = Fl::NONE;
        if flags.has(Fl::INBOUNDS) {
            m.set(Fl::NSW);
        }
        if flags.has(Fl::NUW) {
            m.set(Fl::NUW);
        }
        i = emit(f, at, Inst::bin(Op::Mul, Ty::I64, i, k).with(m));
        scale = 1;
    }
    Inst::gep(base, i, scale as u16, d).with(flags)
}

/// Sign-extends or truncates an index, or a vector of them.
fn to_i64(f: &mut Func, at: At, i: Val) -> Val {
    let ty = f.ty(i);
    if let Some(k) = f.as_sconst(i) {
        return f.iconst(Ty::I64, k as u64);
    }
    match ty.scalar().bits() {
        64 => i,
        n => emit(f, at, Inst::un(if n < 64 { Op::SExt } else { Op::Trunc }, ty.with_scalar(Ty::I64), i)),
    }
}

/// Our Gep is scalar: vectors of pointers go through integers.
fn vector_gep(types: &Types, f: &mut Func, at: At, elem: Ty, base: Val, idx: &[Val]) -> Result<Inst, String> {
    let lanes = std::iter::once(&base).chain(idx).map(|&v| f.ty(v)).find(|t| t.is_vec()).unwrap().lanes();
    let vec = |t| Ty::vec(lanes, t).unwrap();
    let splat = |f: &mut Func, v: Val| -> Val {
        if f.ty(v).is_vec() {
            return v;
        }
        let t = vec(f.ty(v));
        if f.op(v).is_const() {
            return aggregate(f, at, t, &vec![v; lanes as usize]);
        }
        let (z, p) = (f.iconst(Ty::I64, 0), f.poison(t));
        let one = emit(f, at, Inst::new(Op::InsertElt, t, p.0, v.0, z.0));
        let mask = f.add_extra(&vec![0; lanes as usize]);
        emit(f, at, Inst::new(Op::Shuffle, t, one.0, p.0, mask))
    };
    let b = splat(f, base);
    let mut sum = emit(f, at, Inst::un(Op::PtrToInt, vec(Ty::I64), b));
    let mut ty = elem;
    for (n, &i) in idx.iter().enumerate() {
        // Struct fields are the same constant in every lane.
        let same = match f.inst(i).op {
            Op::IConst => f.as_sconst(i),
            Op::Zero => Some(0),
            Op::WConst => {
                let (b, w) = (f.const_bytes(i).unwrap(), f.ty(i).scalar().store_bytes() as usize);
                let mut x = [0; 8];
                x[..w.min(8)].copy_from_slice(&b[..w.min(8)]);
                b.chunks(w).all(|c| c == &b[..w]).then(|| sext(u64::from_le_bytes(x), 8 * w.min(8) as u32))
            }
            _ => None,
        };
        let step_const = match same {
            Some(k) if n == 0 => Some((ty, k.wrapping_mul(types.size(ty) as i64))),
            Some(k) => Some(step(types, ty, k)?),
            None => None,
        };
        let add = if let Some((t, o)) = step_const {
            ty = t;
            if o == 0 {
                continue;
            }
            let k = f.iconst(Ty::I64, o as u64);
            splat(f, k)
        } else {
            if n > 0 {
                ty = indexed(types, ty)?;
            }
            let i = splat(f, i);
            let i = to_i64_vec(f, at, i);
            let k = f.iconst(Ty::I64, types.size(ty));
            let k = splat(f, k);
            emit(f, at, Inst::bin(Op::Mul, vec(Ty::I64), i, k))
        };
        sum = emit(f, at, Inst::bin(Op::Add, vec(Ty::I64), sum, add));
    }
    Ok(Inst::un(Op::IntToPtr, vec(Ty::PTR), sum))
}
fn to_i64_vec(f: &mut Func, at: At, i: Val) -> Val {
    let ty = f.ty(i);
    match ty.scalar().bits() {
        64 => i,
        n => emit(f, at, Inst::un(if n < 64 { Op::SExt } else { Op::Trunc }, ty.with_scalar(Ty::I64), i)),
    }
}

/// `ptrtoint v to ty` (or a vector of them), where our PtrToInt only makes i64. The last instruction is not added yet.
pub fn ptr_to_int(f: &mut Func, at: At, v: Val, ty: Ty) -> Inst {
    let wide = ty.with_scalar(Ty::I64);
    let i = Inst::un(Op::PtrToInt, wide, v);
    if ty == wide {
        return i;
    }
    let x = emit(f, at, i);
    Inst::un(if ty.scalar().bits() < 64 { Op::Trunc } else { Op::ZExt }, ty, x)
}
/// `inttoptr v to ty`, where our IntToPtr only takes i64.
pub fn int_to_ptr(f: &mut Func, at: At, mut v: Val, ty: Ty) -> Inst {
    let from = f.ty(v);
    let bits = from.scalar().bits();
    if bits != 64 {
        v = emit(f, at, Inst::un(if bits < 64 { Op::ZExt } else { Op::Trunc }, from.with_scalar(Ty::I64), v));
    }
    Inst::un(Op::IntToPtr, ty, v)
}

// ---- aggregates ----

/// Type of a field behind a path of indices.
pub fn path_type(types: &Types, mut ty: Ty, path: &[u32]) -> Result<Ty, String> {
    for &i in path {
        if !ty.is_agg() || i as u64 >= types.fields(ty) {
            return Err("no such field in this aggregate".into());
        }
        ty = types.field(ty, i as u64).0;
    }
    Ok(ty)
}

/// `extractvalue agg, path...`: the last of a chain, not added yet.
pub fn extract_path(types: &Types, f: &mut Func, at: At, agg: Val, path: &[u32]) -> Result<Inst, String> {
    let ty = path_type(types, f.ty(agg), path)?;
    let (Some((&last, up)), mut v) = (path.split_last(), agg) else { return Err("extractvalue without index".into()) };
    for &i in up {
        let t = types.field(f.ty(v), i as u64).0;
        v = emit(f, at, Inst::new(Op::ExtractValue, t, v.0, i, 0));
    }
    Ok(Inst::new(Op::ExtractValue, ty, v.0, last, 0))
}

/// `insertvalue agg, val, path...`: the last of a chain, not added yet.
pub fn insert_path(types: &Types, f: &mut Func, at: At, agg: Val, val: Val, path: &[u32]) -> Result<Inst, String> {
    path_type(types, f.ty(agg), path)?;
    let Some((&i, rest)) = path.split_first() else { return Err("insertvalue without index".into()) };
    let ty = f.ty(agg);
    let mut val = val;
    if !rest.is_empty() {
        let t = types.field(ty, i as u64).0;
        let inner = match f.op(agg) {
            Op::Poison => f.poison(t),
            Op::Undef => f.undef(t),
            _ => emit(f, at, Inst::new(Op::ExtractValue, t, agg.0, i, 0)),
        };
        let n = insert_path(types, f, at, inner, val, rest)?;
        val = emit(f, at, n);
    }
    Ok(Inst::new(Op::InsertValue, ty, agg.0, val.0, i))
}

/// Above this many scalars, loads and stores of aggregates are refused.
const MAX_LEAVES: u64 = 4096;

fn count_leaves(types: &Types, ty: Ty) -> u64 {
    if !ty.is_agg() {
        return 1;
    }
    match types.def(ty) {
        TypeDef::Array { elem, len } => len.saturating_mul(count_leaves(types, *elem)),
        TypeDef::Struct { fields, .. } => fields.iter().map(|&t| count_leaves(types, t)).fold(0, u64::saturating_add),
        _ => u64::MAX,
    }
}

fn field_mem(mem: Mem, off: u64) -> Mem {
    Mem { align: if off == 0 { mem.align } else { mem.align.min(off.trailing_zeros() as u8) }, ..mem }
}

/// A load of an aggregate, as one load per scalar. `like`: a Load with the flags, `sub` and `c` wanted.
pub fn load_agg(types: &Types, f: &mut Func, at: At, ty: Ty, ptr: Val, like: Inst) -> Result<Val, String> {
    if count_leaves(types, ty) > MAX_LEAVES || like.mem().order != Order::NotAtomic {
        return Err("load of a huge or atomic aggregate".into());
    }
    Ok(load_part(types, f, at, ty, ptr, 0, &like))
}
fn load_part(types: &Types, f: &mut Func, at: At, ty: Ty, ptr: Val, off: u64, like: &Inst) -> Val {
    if !ty.is_agg() {
        let p = if off == 0 { ptr } else { emit(f, at, Inst::offset(ptr, off as i32).with(Fl::INBOUNDS)) };
        return emit(f, at, Inst { ty, a: p.0, sub: field_mem(like.mem(), off).pack(), ..*like });
    }
    let mut v = f.poison(ty);
    for i in 0..types.fields(ty) {
        let (t, o) = types.field(ty, i);
        let x = load_part(types, f, at, t, ptr, off + o, like);
        v = emit(f, at, Inst::new(Op::InsertValue, ty, v.0, x.0, i as u32));
    }
    v
}

/// A store of an aggregate, as one store per scalar (or a MemSet for zeros). `like`: a Store with the flags, `sub` and `c`
/// wanted.
pub fn store_agg(types: &Types, f: &mut Func, at: At, val: Val, ptr: Val, like: Inst) -> Result<(), String> {
    let ty = f.ty(val);
    if like.mem().order != Order::NotAtomic {
        return Err("atomic store of an aggregate".into());
    }
    let volatile = like.flags.has(Fl::VOLATILE);
    if f.op(val) == Op::Zero && count_leaves(types, ty) > 2 && !volatile {
        let (z, n) = (f.iconst(Ty::I8, 0), f.iconst(Ty::I64, types.size(ty)));
        let i = Inst::new(Op::MemSet, Ty::VOID, ptr.0, z.0, n.0);
        emit(f, at, Inst { sub: like.mem().align as u16, ..i });
        return Ok(());
    }
    if count_leaves(types, ty) > MAX_LEAVES {
        return Err("store of a huge aggregate".into());
    }
    store_part(types, f, at, val, ptr, 0, &like);
    Ok(())
}
fn store_part(types: &Types, f: &mut Func, at: At, val: Val, ptr: Val, off: u64, like: &Inst) {
    let ty = f.ty(val);
    if !ty.is_agg() {
        if matches!(f.op(val), Op::Undef | Op::Poison) && !like.flags.has(Fl::VOLATILE) {
            return;
        }
        let p = if off == 0 { ptr } else { emit(f, at, Inst::offset(ptr, off as i32).with(Fl::INBOUNDS)) };
        emit(f, at, Inst { a: val.0, b: p.0, sub: field_mem(like.mem(), off).pack(), ..*like });
        return;
    }
    for i in 0..types.fields(ty) {
        let (t, o) = types.field(ty, i);
        let x = match f.op(val) {
            Op::Zero => f.zero(t),
            Op::Undef | Op::Poison => f.undef(t),
            Op::AggConst => f.extra_vals(f.inst(val).a, f.inst(val).b)[i as usize],
            _ => emit(f, at, Inst::new(Op::ExtractValue, t, val.0, i as u32, 0)),
        };
        store_part(types, f, at, x, ptr, off + o, like);
    }
}

// ---- initializers ----

/// Writes the initial bytes of one variable at the end of [`Ctx::data`].
///
/// ```ignore
/// let d = Data::begin(ctx, size)?;
/// d.scalar(ctx, sym, offset, ty, cst)?;   // every scalar that is not zero nor undefined, in any order
/// let init = d.end(ctx);
/// ```
pub struct Data {
    start: usize,
    size: usize,
    relocs: usize,
}

impl Data {
    pub fn begin(ctx: &mut Ctx, size: u64) -> Result<Data, String> {
        if size > 1 << 36 {
            return Err(format!("initializer of {size} bytes"));
        }
        let start = ctx.data.len();
        ctx.data.resize(start + size as usize, 0);
        Ok(Data { start, size: size as usize, relocs: ctx.relocs.len() })
    }
    #[inline]
    pub fn bytes(&self, ctx: &mut Ctx, at: u64, b: &[u8]) {
        ctx.data[self.start + at as usize..][..b.len()].copy_from_slice(b);
    }
    /// A scalar of type `ty` at offset `at` of the variable `this`.
    pub fn scalar(&self, ctx: &mut Ctx, this: Sym, at: u64, ty: Ty, c: Cst) -> Result<(), String> {
        let n = ty.store_bytes() as usize;
        let mut reloc = |sym, addend, kind| {
            ctx.relocs.push(DataReloc { at, sym, addend, kind });
            Ok(())
        };
        match c {
            Cst::Undef | Cst::Poison => ctx.add_hole(this, at, n as u64),
            Cst::Num(v) => {
                let v = if ty.bits() < 128 { v & ((1 << ty.bits()) - 1) } else { v };
                self.bytes(ctx, at, &v.to_le_bytes()[..n.min(16)]);
            }
            Cst::Addr { plus: Some(sym), minus: None, off } if n == 8 => return reloc(sym, off, DataRelocKind::Abs64),
            Cst::Addr { plus: Some(sym), minus: None, off } if n == 4 => return reloc(sym, off, DataRelocKind::Abs32),
            // Relative to this variable: made relative to the field itself.
            Cst::Addr { plus: Some(sym), minus: Some(m), off } if m == this && (n == 4 || n == 8) => {
                let kind = if n == 4 { DataRelocKind::Rel32 } else { DataRelocKind::Rel64 };
                return reloc(sym, off.wrapping_add(at as i64), kind);
            }
            Cst::Block { func, block } if n == 8 => return reloc(func, block.0 as i64, DataRelocKind::Block64),
            _ => return Err(format!("initializer of type {ty:?} no relocation can express")),
        }
        Ok(())
    }
    pub fn end(self, ctx: &mut Ctx) -> Init {
        let relocs = &mut ctx.relocs[self.relocs..];
        if relocs.is_empty() && ctx.data[self.start..].iter().all(|&b| b == 0) {
            ctx.data.truncate(self.start);
            return Init::Zero;
        }
        if !relocs.is_sorted_by_key(|r| r.at) {
            relocs.sort_by_key(|r| r.at);
        }
        debug_assert_eq!(ctx.data.len(), self.start + self.size);
        Init::Bytes { off: self.start, relocs: (self.relocs as u32, ctx.relocs.len() as u32) }
    }
}

// ---- intrinsics ----

/// What to do with a call to an intrinsic: look it up once per declaration.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum IntrinKind {
    Known(Intrinsic),
    MemCpy { inline: bool },
    MemMove,
    MemSet { inline: bool },
    /// No effect and no result we care about.
    Drop,
    /// Stands for its first argument.
    First,
    /// Always true.
    True,
    ExpectProb,
    /// `ptr + sext(*(i32*)(ptr + offset))`
    LoadRelative,
    /// Subvector of fixed vectors.
    VecExtract,
    VecInsert,
    /// Number of false lanes before the first true one.
    CttzElts,
    /// (vector, mask, value if there is none): the last lane whose mask is true.
    LastActive,
    /// {fraction, integral part}
    Modf,
    /// A register by its name, read or written: what the metadata says comes as `mask`, see [`register`].
    Register,
    /// `llvm.experimental.constrained.*`: code that sets the rounding mode or looks at the exceptions raised.
    Strict(Strict),
    /// To read as inline assembly: [`crate::asm_intrinsics`].
    Asm(u16),
    /// An x86 instruction that ordinary operations describe.
    X86(X86),
}

/// `None` for an intrinsic Zeus does not know: refuse it, by name, if it is called.
pub fn intrinsic_kind(name: &[u8]) -> Option<IntrinKind> {
    use IntrinKind::*;
    let is = |p: &str| name.strip_prefix(p.as_bytes()).is_some_and(|r| r.is_empty() || r[0] == b'.');
    const DROP: [&str; 13] = [
        "llvm.dbg.declare",
        "llvm.dbg.value",
        "llvm.dbg.assign",
        "llvm.dbg.label",
        "llvm.donothing",
        "llvm.sideeffect",
        "llvm.var.annotation",
        "llvm.codeview.annotation",
        "llvm.pseudoprobe",
        "llvm.invariant.start",
        "llvm.invariant.end",
        "llvm.fake.use",
        "llvm.clear_cache",
    ];
    Some(if is("llvm.memcpy.element") || is("llvm.memmove.element") || is("llvm.memset.element") || is("llvm.memset.pattern") {
        return None;
    } else if is("llvm.memcpy.inline") || is("llvm.memcpy") {
        MemCpy { inline: is("llvm.memcpy.inline") }
    } else if is("llvm.memset.inline") || is("llvm.memset") {
        MemSet { inline: is("llvm.memset.inline") }
    } else if is("llvm.memmove") {
        MemMove
    } else if DROP.iter().any(|d| is(d)) {
        Drop
    } else if is("llvm.expect.with.probability") {
        ExpectProb
    } else if is("llvm.ssa.copy") || is("llvm.annotation") || is("llvm.ptr.annotation") {
        First
    } else if is("llvm.type.test") || is("llvm.public.type.test") || is("llvm.allow.runtime.check") || is("llvm.allow.ubsan.check") {
        True
    } else if is("llvm.load.relative") {
        LoadRelative
    } else if is("llvm.vector.extract") {
        VecExtract
    } else if is("llvm.vector.insert") {
        VecInsert
    } else if is("llvm.experimental.cttz.elts") {
        CttzElts
    } else if is("llvm.experimental.vector.extract.last.active") {
        LastActive
    } else if is("llvm.modf") {
        Modf
    } else if is("llvm.read_register") || is("llvm.read_volatile_register") || is("llvm.write_register") {
        Register
    } else if let Some(n) = name.strip_prefix(b"llvm.experimental.constrained.") {
        let n = n.split(|&c| c == b'.').next().unwrap_or_default();
        Strict(match n {
            b"fadd" => self::Strict::Op(Op::FAdd),
            b"fsub" => self::Strict::Op(Op::FSub),
            b"fmul" => self::Strict::Op(Op::FMul),
            b"fdiv" => self::Strict::Op(Op::FDiv),
            b"frem" => self::Strict::Op(Op::FRem),
            b"fptosi" => self::Strict::Op(Op::FpToSi),
            b"fptoui" => self::Strict::Op(Op::FpToUi),
            b"sitofp" => self::Strict::Op(Op::SiToFp),
            b"uitofp" => self::Strict::Op(Op::UiToFp),
            b"fptrunc" => self::Strict::Op(Op::FpTrunc),
            b"fpext" => self::Strict::Op(Op::FpExt),
            b"fcmp" => self::Strict::Compare { signals: false },
            b"fcmps" => self::Strict::Compare { signals: true },
            _ => self::Strict::Known(Intrinsic::find(&[b"llvm.", n].concat())?),
        })
    } else if let Some(k) = name.strip_prefix(b"llvm.x86.").and_then(|n| x86::kind(std::str::from_utf8(n).ok()?)) {
        X86(k)
    } else if let Some(n) = Intrinsic::find(name) {
        Known(n)
    } else {
        IntrinKind::Asm(crate::asm_intrinsics::find(name)?)
    })
}

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Strict {
    Op(Op),
    /// `signals`: also raises "invalid" for a quiet NaN, as `<` does in C.
    Compare { signals: bool },
    Known(Intrinsic),
}

/// What a text given to `llvm.experimental.constrained.*` says, to be combined with the others of the call: the predicate of a comparison plus one, or
/// [`WATCHED`] when the rounding mode may be another than the usual one, or when somebody looks at what is raised.
pub fn strict_text(name: &[u8]) -> u64 {
    const NAMES: [&[u8]; 16] =
        [b"false", b"oeq", b"ogt", b"oge", b"olt", b"ole", b"one", b"ord", b"uno", b"ueq", b"ugt", b"uge", b"ult", b"ule", b"une", b"true"];
    match name {
        b"round.tonearest" | b"fpexcept.ignore" => 0,
        _ => NAMES.iter().position(|n| *n == name).map_or(WATCHED, |i| i as u64 + 1),
    }
}
pub const WATCHED: u64 = 1 << 8;

/// The registers that `register long sp asm("rsp")` can name: only those that the code generator does not use for anything else.
pub fn register(name: &[u8]) -> u64 {
    match name {
        b"rsp" | b"esp" | b"sp" => 1,
        b"rbp" | b"ebp" | b"bp" => 2,
        _ => 0,
    }
}

/// A call to an intrinsic, once lowered.
#[derive(Copy, Clone, Debug)]
pub enum Lowered {
    /// To add there.
    Inst(Inst),
    /// Only stands for that value.
    Same(Val),
    /// Nothing left.
    None,
}

/// The lanes of a mask, or of a vector compared with 0, as the low bits of an i32 or an i64.
fn lane_bits(f: &mut Func, at: At, mut v: Val) -> Result<Val, String> {
    let t = f.ty(v);
    if !t.is_vec() || t.lanes() > 64 {
        return Err("mask of more than 64 lanes".into());
    }
    if t.scalar() != Ty::I1 {
        let z = f.zero(t);
        v = emit(f, at, Inst { ty: t.with_scalar(Ty::I1), ..Inst::icmp(IPred::Ne, v, z) });
    }
    let wide = if t.lanes() < 32 { Ty::I32 } else { Ty::I64 };
    let v = emit(f, at, Inst::un(Op::BitCast, Ty::int(t.lanes()), v));
    Ok(if t.lanes() == 64 { v } else { emit(f, at, Inst::un(Op::ZExt, wide, v)) })
}

/// Lowers a call. `align`: log2 of the "align" attributes of the first two arguments; `fast`: fast-math flags. Arguments that
/// are metadata are left out. `nscopes_mask`: for llvm.experimental.noalias.scope.decl, the scopes declared.
#[allow(clippy::too_many_arguments)]
pub fn intrinsic(
    f: &mut Func,
    at: At,
    kind: IntrinKind,
    ret: Ty,
    args: &[Val],
    align: [u8; 2],
    fast: Fl,
    nscopes_mask: u64,
) -> Result<Lowered, String> {
    let need = |n: usize| if args.len() < n { Err("intrinsic called with too few arguments".to_string()) } else { Ok(()) };
    let known = |f: &mut Func, n: Intrinsic, args: &[Val], flags: Fl| {
        let a = f.add_extra_vals(args);
        Lowered::Inst(Inst { sub: n as u16, flags, ..Inst::new(Op::Intrin, ret, a, args.len() as u32, 0) })
    };
    let kind = match kind {
        IntrinKind::Known(n) => n,
        IntrinKind::Strict(which) => {
            // The plain operation between barriers: those for what it reads, and one for what it makes.
            let watched = nscopes_mask & WATCHED != 0;
            let barrier = |f: &mut Func, v: Val| {
                if !watched {
                    return v;
                }
                let a = f.add_extra_vals(&[v]);
                emit(f, at, Inst { sub: Intrinsic::FpBarrier as u16, ..Inst::new(Op::Intrin, f.ty(v), a, 1, 0) })
            };
            need(1)?;
            let mut a: Vec<Val> = args.to_vec();
            let t = f.ty(a[0]);
            for x in &mut a {
                *x = barrier(f, *x);
            }
            let v = match which {
                Strict::Op(op) if args.len() > 1 => emit(f, at, Inst::bin(op, ret, a[0], a[1])),
                Strict::Op(Op::FpToUi) if ret == Ty::I64 && matches!(t, Ty::F32 | Ty::F64) => {
                    // From 2^63 on, half of the range is taken off first: the usual way converts both, and raises for the wrong one.
                    let limit = f.fconst(t, if t == Ty::F32 { (2f32.powi(63)).to_bits() as u64 } else { 2f64.powi(63).to_bits() });
                    let small = emit(f, at, Inst { sub: FPred::Olt as u16, ..Inst::new(Op::FCmp, Ty::I1, a[0].0, limit.0, 0) });
                    let (zero, none, top) = (f.zero(t), f.iconst(Ty::I64, 0), f.iconst(Ty::I64, 1 << 63));
                    let less = emit(f, at, Inst::select(t, small, zero, limit));
                    let more = emit(f, at, Inst::select(Ty::I64, small, none, top));
                    let x = emit(f, at, Inst::bin(Op::FSub, t, a[0], less));
                    let n = emit(f, at, Inst::un(Op::FpToSi, Ty::I64, x));
                    emit(f, at, Inst::bin(Op::Xor, Ty::I64, n, more))
                }
                Strict::Op(op) => emit(f, at, Inst::un(op, ret, a[0])),
                Strict::Known(n) => {
                    let x = f.add_extra_vals(&a);
                    emit(f, at, Inst { sub: n as u16, ..Inst::new(Op::Intrin, ret, x, a.len() as u32, 0) })
                }
                Strict::Compare { signals } => {
                    need(2)?;
                    let compare = |p: FPred, a: &[Val]| Inst { sub: p as u16, ..Inst::new(Op::FCmp, ret, a[0].0, a[1].0, 0) };
                    let p = FPred::from((nscopes_mask as u16 & 255).checked_sub(1).ok_or("without its predicate")?);
                    if signals && watched {
                        // An unordered pair becomes a NaN, which raises "invalid" when made an integer; 0.0 raises nothing.
                        let u = emit(f, at, compare(FPred::Uno, &a));
                        let t = if t.is_vec() { t.with_scalar(Ty::F64) } else { Ty::F64 };
                        let nan = f.fconst(Ty::F64, f64::NAN.to_bits());
                        let nan = if t.is_vec() { f.agg_const(t, &vec![nan; t.lanes() as usize]) } else { nan };
                        let zero = f.zero(t);
                        let x = emit(f, at, Inst::select(t, u, nan, zero));
                        let x = barrier(f, x);
                        let n = emit(f, at, Inst::un(Op::FpToSi, t.with_scalar(Ty::I32), x));
                        barrier(f, n);
                    }
                    emit(f, at, compare(p, &a))
                }
            };
            if !watched || f.ty(v).scalar() == Ty::I1 {
                // What a comparison raises, it raises however it is made; it only must not move.
                return Ok(Lowered::Same(v));
            }
            let a = f.add_extra_vals(&[v]);
            return Ok(Lowered::Inst(Inst { sub: Intrinsic::FpBarrier as u16, ..Inst::new(Op::Intrin, ret, a, 1, 0) }));
        }
        IntrinKind::Register => {
            if nscopes_mask == 1 && ret.is_void() && args.len() == 1 && f.ty(args[0]) == Ty::I64 {
                let p = emit(f, at, Inst::un(Op::IntToPtr, Ty::PTR, args[0]));
                return Ok(known(f, Intrinsic::StackRestore, &[p], Fl::NONE));
            }
            let (which, args) = match nscopes_mask {
                1 => (Intrinsic::StackSave, vec![]),
                2 => (Intrinsic::FrameAddress, vec![f.iconst(Ty::I32, 0)]),
                _ => return Err("a register that is neither rsp nor rbp".into()),
            };
            if !ret.is_int() || ret.bits() > 64 {
                return Err("written, or read as something else than an integer".into());
            }
            let a = f.add_extra_vals(&args);
            let p = emit(f, at, Inst { sub: which as u16, ..Inst::new(Op::Intrin, Ty::PTR, a, args.len() as u32, 0) });
            return Ok(Lowered::Inst(Inst::un(Op::PtrToInt, ret, p)));
        }
        IntrinKind::MemCpy { .. } | IntrinKind::MemMove | IntrinKind::MemSet { .. } => {
            need(3)?;
            let len = match f.as_iconst(args[2]) {
                Some(0) => return Ok(Lowered::None),
                Some(k) => f.iconst(Ty::I64, k),
                None if f.ty(args[2]) == Ty::I64 => args[2],
                None => emit(f, at, Inst::un(Op::ZExt, Ty::I64, args[2])),
            };
            let mut flags = Fl::NONE;
            // Old bitcode has the alignment before the volatile flag: that one is always last.
            if args.len() > 3 && f.as_iconst(*args.last().unwrap()) != Some(0) {
                flags.set(Fl::VOLATILE);
            }
            let (op, inline, second) = match kind {
                IntrinKind::MemCpy { inline } => (Op::MemCpy, inline, align[1]),
                IntrinKind::MemSet { inline } => (Op::MemSet, inline, 0),
                _ => (Op::MemMove, false, align[1]),
            };
            if inline {
                flags.set(Fl::INLINE);
            }
            let i = Inst::new(op, Ty::VOID, args[0].0, args[1].0, len.0).with(flags);
            return Ok(Lowered::Inst(Inst { sub: align[0] as u16 | (second as u16) << 8, ..i }));
        }
        IntrinKind::Asm(_) => return Err("not read as assembly".into()),
        IntrinKind::Drop if ret.is_void() => return Ok(Lowered::None),
        IntrinKind::Drop => return Ok(Lowered::Same(f.undef(ret))),
        IntrinKind::First => {
            need(1)?;
            return Ok(Lowered::Same(args[0]));
        }
        IntrinKind::True => return Ok(Lowered::Same(f.iconst(Ty::I1, 1))),
        IntrinKind::ExpectProb => {
            // The probability, in 1/65536, stays as a third argument for `lower_expects`.
            need(3)?;
            let p = f64::from_bits(f.inst(args[2]).imm()).clamp(0.0, 1.0);
            let p = f.iconst(Ty::I32, (p * 65536.0) as u64);
            return Ok(known(f, Intrinsic::Expect, &[args[0], args[1], p], Fl::NONE));
        }
        IntrinKind::LoadRelative => {
            need(2)?;
            let off = to_i64(f, at, args[1]);
            let p = emit(f, at, Inst::gep(args[0], off, 1, 0));
            let x = emit(f, at, Inst::load(Ty::I32, p, Mem::plain(2)));
            let x = emit(f, at, Inst::un(Op::SExt, Ty::I64, x));
            return Ok(Lowered::Inst(Inst::gep(args[0], x, 1, 0)));
        }
        IntrinKind::CttzElts => {
            need(2)?;
            let n = f.ty(args[0]).lanes();
            let bits = lane_bits(f, at, args[0])?;
            let wide = f.ty(bits);
            // A bit past the last lane: what to count up to when all are false.
            let (x, safe) = if n < wide.bits() {
                let end = f.iconst(wide, 1 << n);
                (emit(f, at, Inst::bin(Op::Or, wide, bits, end)), 1)
            } else {
                (bits, 0)
            };
            let safe = f.iconst(Ty::I1, safe);
            let a = f.add_extra_vals(&[x, safe]);
            let c = emit(f, at, Inst { sub: Intrinsic::Cttz as u16, ..Inst::new(Op::Intrin, wide, a, 2, 0) });
            return Ok(match ret.bits().cmp(&wide.bits()) {
                std::cmp::Ordering::Equal => Lowered::Same(c),
                std::cmp::Ordering::Less => Lowered::Inst(Inst::un(Op::Trunc, ret, c)),
                std::cmp::Ordering::Greater => Lowered::Inst(Inst::un(Op::ZExt, ret, c)),
            });
        }
        IntrinKind::LastActive => {
            need(3)?;
            let bits = lane_bits(f, at, args[1])?;
            let wide = f.ty(bits);
            // Lane 0 when none is active: any will do, but it must exist.
            let (zero, one, top, yes) =
                (f.iconst(wide, 0), f.iconst(wide, 1), f.iconst(wide, wide.bits() as u64 - 1), f.iconst(Ty::I1, 1));
            let x = emit(f, at, Inst::bin(Op::Or, wide, bits, one));
            let a = f.add_extra_vals(&[x, yes]);
            let c = emit(f, at, Inst { sub: Intrinsic::Ctlz as u16, ..Inst::new(Op::Intrin, wide, a, 2, 0) });
            let lane = emit(f, at, Inst::bin(Op::Xor, wide, c, top));
            let x = emit(f, at, Inst::new(Op::ExtractElt, ret, args[0].0, lane.0, 0));
            let any = emit(f, at, Inst::icmp(IPred::Ne, bits, zero));
            return Ok(Lowered::Inst(Inst::select(ret, any, x, args[2])));
        }
        IntrinKind::X86(k) => {
            return Ok(match x86::lower(f, at, k, ret, args)? {
                Some(v) => Lowered::Same(v),
                None => Lowered::None,
            });
        }
        IntrinKind::Modf => {
            need(1)?;
            let (x, t) = (args[0], f.ty(args[0]));
            let call = |f: &mut Func, n: Intrinsic, args: &[Val]| {
                let a = f.add_extra_vals(args);
                let i = Inst::new(Op::Intrin, t, a, args.len() as u32, 0).with(fast);
                emit(f, at, Inst { sub: n as u16, ..i })
            };
            let whole = call(f, Intrinsic::TruncF, &[x]);
            let rest = emit(f, at, Inst::bin(Op::FSub, t, x, whole).with(fast));
            // Nothing is left of an infinity; the sign is always that of x.
            let same = Inst::bin(Op::FCmp, t.with_scalar(Ty::I1), x, whole);
            let same = emit(f, at, Inst { sub: FPred::Oeq as u16, ..same });
            let zero = f.zero(t);
            let rest = emit(f, at, Inst::select(t, same, zero, rest));
            let rest = call(f, Intrinsic::Copysign, &[rest, x]);
            let v = f.poison(ret);
            let v = emit(f, at, Inst::new(Op::InsertValue, ret, v.0, rest.0, 0));
            return Ok(Lowered::Inst(Inst::new(Op::InsertValue, ret, v.0, whole.0, 1)));
        }
        IntrinKind::VecExtract | IntrinKind::VecInsert => {
            let insert = kind == IntrinKind::VecInsert;
            need(2 + insert as usize)?;
            let from = f.as_iconst(args[1 + insert as usize]).ok_or("subvector at a variable index")? as u32;
            let (big, n) = (f.ty(args[0]), ret.lanes());
            if !big.is_vec() || !ret.is_vec() {
                return Err("subvector of something else than fixed vectors".into());
            }
            let p = f.poison(big);
            if !insert {
                let mask: Vec<u32> = (from..from + n).collect();
                let c = f.add_extra(&mask);
                return Ok(Lowered::Inst(Inst::new(Op::Shuffle, ret, args[0].0, p.0, c)));
            }
            // Widened first: both inputs of a shuffle have the same type.
            let small = f.ty(args[1]);
            let mask: Vec<u32> = (0..n).map(|i| if i < small.lanes() { i } else { u32::MAX }).collect();
            let (c, q) = (f.add_extra(&mask), f.poison(small));
            let wide = emit(f, at, Inst::new(Op::Shuffle, ret, args[1].0, q.0, c));
            let mask: Vec<u32> =
                (0..n).map(|i| if (from..from + small.lanes()).contains(&i) { n + i - from } else { i }).collect();
            let c = f.add_extra(&mask);
            return Ok(Lowered::Inst(Inst::new(Op::Shuffle, ret, args[0].0, wide.0, c)));
        }
    };
    use Intrinsic::*;
    Ok(match kind {
        // A fact already known.
        Assume if args.first().is_some_and(|&a| f.as_iconst(a).is_some_and(|k| k != 0) || f.op(a) == Op::Undef) => {
            Lowered::None
        }
        Expect if args.len() < 2 || f.ty(args[0]) != ret => return Err("bad call to llvm.expect".into()),
        // Before LLVM 22, the size came first.
        LifetimeStart | LifetimeEnd => {
            need(1)?;
            known(f, kind, &args[args.len() - 1..], Fl::NONE)
        }
        TypeTest => Lowered::Same(f.iconst(Ty::I1, 1)),
        NoAliasScope if nscopes_mask == 0 => Lowered::None,
        NoAliasScope => {
            let m = f.iconst(Ty::I64, nscopes_mask);
            known(f, kind, &[m], Fl::NONE)
        }
        // Older forms have the alignment as an i32 after the pointer.
        MaskedLoad | MaskedGather if args.len() == 4 => known(f, kind, &[args[0], args[2], args[3]], Fl::NONE),
        MaskedStore | MaskedScatter if args.len() == 4 => known(f, kind, &[args[0], args[1], args[3]], Fl::NONE),
        Pdep | Pext if ret != Ty::I32 && ret != Ty::I64 => return Err(format!("{} on {ret:?}", kind.name())),
        _ => known(f, kind, args, fast),
    })
}

/// Probability of the first of two branch weights, as CondBr's `sub` wants it.
pub fn probability(taken: u64, other: u64) -> u16 {
    let sum = taken as u128 + other as u128;
    if sum == 0 { 0 } else { ((taken as u128 * 65536 + sum / 2) / sum).clamp(1, 65535) as u16 }
}

/// Probability LLVM gives to what `__builtin_expect` announces.
const LIKELY: u32 = 65503;

/// Turns the `llvm.expect` calls into the probability of the branches they feed, and into their value.
pub fn lower_expects(f: &mut Func) {
    let is_expect = |f: &Func, v: Val| f.op(v) == Op::Intrin && f.inst(v).sub == Intrinsic::Expect as u16;
    for n in 0..f.layout.len() {
        let t = f.term(f.layout[n]);
        if f.op(t) != Op::CondBr || f.inst(t).sub != 0 {
            continue;
        }
        // The value a chain of operations takes when the expected one comes: down to the call, then back up.
        let mut chain: Vec<Val> = Vec::new();
        let mut v = f.inst(t).va();
        while chain.len() < 8 && !is_expect(f, v) {
            let i = *f.inst(v);
            let ok = match i.op {
                Op::ICmp | Op::Xor | Op::And => f.as_iconst(i.vb()).is_some(),
                Op::ZExt | Op::SExt | Op::Trunc => true,
                _ => false,
            };
            if !ok {
                break;
            }
            chain.push(v);
            v = i.va();
        }
        if !is_expect(f, v) || f.ty(v).bits() > 64 {
            continue;
        }
        let args = f.args(v);
        let (Some(mut x), p) = (f.as_iconst(args[1]), args.get(2).and_then(|&p| f.as_iconst(p)).unwrap_or(LIKELY as u64))
        else {
            continue;
        };
        let mut bits = f.ty(v).bits();
        for &c in chain.iter().rev() {
            let i = *f.inst(c);
            if bits > 64 || f.ty(c).bits() > 64 {
                bits = 0;
                break;
            }
            let k = f.as_iconst(i.vb()).unwrap_or(0);
            x = match i.op {
                Op::ICmp => i.ipred().eval(x, k, bits) as u64,
                Op::Xor => x ^ k,
                Op::And => x & k,
                Op::SExt => sext(x, bits) as u64,
                _ => x,
            };
            bits = f.ty(c).bits();
            x = trunc(x, bits);
        }
        if bits == 1 {
            let p = if x != 0 { p } else { 65536 - p };
            f.inst_mut(t).sub = p.clamp(1, 65535) as u16;
        }
    }
    for n in 0..f.insts.len() {
        let v = Val(n as u32);
        if is_expect(f, v) && !f.block_of(v).is_none() {
            let x = f.args(v)[0];
            *f.inst_mut(v) = copy(f.ty(v), x);
        }
    }
    forward_copies(f);
}

/// A switch on an integer of more than 64 bits, as a chain of comparisons. `b` ends with an instruction to replace, and the
/// phis of the targets are complete, with an entry for `b` per edge.
pub fn wide_switch(f: &mut Func, b: Block, on: Val, default: Block, cases: &[(Val, Block)]) {
    let old = f.term(b);
    f.remove(old);
    // The blocks that now jump to each target, in order.
    let mut edges: Vec<(Block, Block)> = Vec::new();
    let mut cur = b;
    for (n, &(k, to)) in cases.iter().enumerate() {
        let c = f.push(cur, Inst::icmp(IPred::Eq, on, k));
        let next = if n + 1 == cases.len() { default } else { f.add_block() };
        f.push(cur, Inst::cond_br(c, to, next));
        edges.push((to, cur));
        if n + 1 == cases.len() {
            edges.push((default, cur));
        }
        cur = next;
    }
    if cases.is_empty() {
        f.push(b, Inst::br(default));
        edges.push((default, b));
    }
    let mut done: Vec<Block> = Vec::new();
    for &(to, _) in &edges {
        if done.contains(&to) {
            continue;
        }
        done.push(to);
        let mut v = f.first(to);
        while v.is_some() && f.op(v) == Op::Phi {
            if let Some(x) = f.phi_from(v, b) {
                let mut pairs: Vec<(Val, Block)> = f.phi_pairs(v).filter(|p| p.1 != b).collect();
                pairs.extend(edges.iter().filter(|e| e.0 == to).map(|e| (x, e.1)));
                *f.inst_mut(v) = f.phi(f.ty(v), &pairs);
            }
            v = f.next(v);
        }
    }
}

// ---- attributes ----

/// The attributes of a function, a call, a return value or a parameter, being read. [`FnAttr`] and [`ParamAttr`] are both
/// filled: what makes no sense at a place never appears there.
#[derive(Clone, Default, Debug)]
pub struct Attrs {
    pub f: FnAttr,
    pub p: Param,
    pub feat: Feat,
    /// `builtin` on a call: overrides `nobuiltin` on the function.
    pub builtin: bool,
    /// "no-builtins": no call in this function may be treated as a libc function, and none may be made up.
    pub no_builtins: bool,
    /// `elementtype(T)`.
    pub elem: Ty,
    /// Why this function or parameter cannot be compiled, when it has a body or is called.
    pub refused: Option<&'static str>,
}

/// Which memory an attribute `memory(...)` allows to read (1) or write (2), by place: LLVM's numbering.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub struct Memory {
    pub arg: u8,
    pub inaccessible: u8,
    pub errno: u8,
    pub other: u8,
}

impl Memory {
    /// From the integer bitcode holds: 2 bits per place.
    pub fn from_bits(b: u64) -> Memory {
        let at = |n: u32| (b >> (2 * n) & 3) as u8;
        // Target-specific places come after: nothing in x86-64 user code has some. Counted with `other`.
        Memory { arg: at(0), inaccessible: at(1), errno: at(2), other: at(3) | at(4) | at(5) }
    }
    pub fn attrs(self) -> FnAttr {
        let Memory { arg, inaccessible, errno, other } = self;
        let mut a = FnAttr::NONE;
        let seen = arg | errno | other;
        // Hidden state still orders calls: only a function that touches nothing at all is READNONE.
        if seen | inaccessible == 0 {
            return FnAttr::READNONE;
        }
        if (seen | inaccessible) & 2 == 0 {
            a.set(FnAttr::READONLY);
        }
        if (seen | inaccessible) & 1 == 0 {
            a.set(FnAttr::WRITEONLY);
        }
        if errno | other == 0 {
            a.set(FnAttr::ARGMEMONLY);
        }
        a
    }
}

impl Attrs {
    /// An attribute without argument, by LLVM's name. Unknown ones are ignored: they are only hints.
    pub fn flag(&mut self, name: &[u8]) {
        use FnAttr as F;
        use ParamAttr as P;
        match name {
            b"nounwind" => self.f.set(F::NOUNWIND),
            b"noreturn" => self.f.set(F::NORETURN),
            b"willreturn" => self.f.set(F::WILLRETURN),
            b"returns_twice" => self.f.set(F::RETURNS_TWICE),
            b"noinline" => self.f.set(F::NOINLINE),
            b"alwaysinline" => self.f.set(F::ALWAYSINLINE),
            b"cold" => self.f.set(F::COLD),
            b"hot" => self.f.set(F::HOT),
            b"nobuiltin" => self.f.set(F::NOBUILTIN),
            b"builtin" => self.builtin = true,
            b"inlinehint" => self.f.set(F::INLINEHINT),
            b"optsize" => self.f.set(F::OPTSIZE),
            b"minsize" => self.f.set(F::MINSIZE | F::OPTSIZE),
            b"optnone" => self.f.set(F::OPTNONE),
            b"naked" => self.f.set(F::NAKED),
            b"uwtable" => self.f.set(F::UWTABLE),
            b"noredzone" => self.f.set(F::NOREDZONE),
            b"ssp" => self.f.set(F::SSP),
            b"sspstrong" => self.f.set(F::SSPSTRONG),
            b"sspreq" => self.f.set(F::SSPREQ),
            b"norecurse" => self.f.set(F::NORECURSE),
            b"strictfp" => self.f.set(F::STRICTFP),
            b"mustprogress" => self.f.set(F::MUSTPROGRESS),
            // On a pointer parameter too.
            b"readnone" => {
                self.f.set(F::READNONE);
                self.p.attrs.set(P::READNONE);
            }
            b"readonly" => {
                self.f.set(F::READONLY);
                self.p.attrs.set(P::READONLY);
            }
            b"writeonly" => {
                self.f.set(F::WRITEONLY);
                self.p.attrs.set(P::WRITEONLY);
            }
            b"argmemonly" | b"inaccessiblememonly" | b"inaccessiblemem_or_argmemonly" => self.f.set(F::ARGMEMONLY),
            b"zeroext" => self.p.attrs.set(P::ZEXT),
            b"signext" => self.p.attrs.set(P::SEXT),
            b"inreg" => self.p.attrs.set(P::INREG),
            b"nest" => self.p.attrs.set(P::NEST),
            // Fresh memory, when it is on a return value.
            b"noalias" => {
                self.f.set(F::ALLOC);
                self.p.attrs.set(P::NOALIAS);
            }
            b"nonnull" => self.p.attrs.set(P::NONNULL),
            b"nocapture" => self.p.attrs.set(P::NOCAPTURE),
            b"returned" => self.p.attrs.set(P::RETURNED),
            b"noundef" => self.p.attrs.set(P::NOUNDEF),
            b"swiftself" => self.p.attrs.set(P::SWIFTSELF),
            b"swifterror" => self.p.attrs.set(P::SWIFTERROR),
            b"nofree" => self.p.attrs.set(P::NOFREE),
            b"swiftasync" => self.refused = Some("swiftasync"),
            b"noimplicitfloat" => self.refused = Some("noimplicitfloat (code that may not use vector registers)"),
            // Address 0 can be read there: every pass supposes the opposite.
            b"null_pointer_is_valid" => self.refused = Some("null_pointer_is_valid (-fno-delete-null-pointer-checks)"),
            b"presplitcoroutine" => self.refused = Some("coroutines"),
            b"safestack" => self.refused = Some("safestack"),
            b"shadowcallstack" => self.refused = Some("shadowcallstack"),
            b"sanitize_address" => self.refused = Some("sanitize_address"),
            b"sanitize_thread" => self.refused = Some("sanitize_thread"),
            b"sanitize_memory" => self.refused = Some("sanitize_memory"),
            b"sanitize_hwaddress" => self.refused = Some("sanitize_hwaddress"),
            b"sanitize_memtag" => self.refused = Some("sanitize_memtag"),
            _ => {}
        }
    }
    /// An attribute with a number.
    pub fn int(&mut self, name: &[u8], v: u64) {
        match name {
            b"align" if v > 0 => self.p.align = v.trailing_zeros() as u8,
            // Also a stack alignment: only more than the ABI gives is a problem.
            b"alignstack" if v > 16 => self.refused = Some("alignstack over 16"),
            // byval and sret keep the size of their type.
            b"dereferenceable" if !self.p.attrs.has(ParamAttr::BYVAL) => {
                self.p.size = self.p.size.max(v.min(u32::MAX as u64) as u32)
            }
            b"memory" => self.f.set(Memory::from_bits(v).attrs()),
            // 4 bits for what other places than the return value keep, 4 bits for the return value: address (3, or 1 for a mere
            // comparison with null), provenance (12, or 4 to read only).
            b"captures" if v & 0xee == 0 => self.p.attrs.set(ParamAttr::NOCAPTURE),
            b"uwtable" => self.f.set(FnAttr::UWTABLE),
            _ => {}
        }
    }
    /// An attribute with a type of that size and alignment.
    pub fn typed(&mut self, name: &[u8], ty: Ty, size: u64, align: u32) {
        match name {
            b"byval" => {
                self.p.attrs.set(ParamAttr::BYVAL);
                self.p.size = size as u32;
                if size > u32::MAX as u64 {
                    self.refused = Some("huge byval");
                }
                // LLVM's rule without "align": that of the type, 8 at least.
                if self.p.align == 0 {
                    self.p.align = align.max(8).trailing_zeros() as u8;
                }
            }
            b"sret" => {
                self.p.attrs.set(ParamAttr::SRET);
                self.p.size = self.p.size.max(size.min(u32::MAX as u64) as u32);
            }
            b"elementtype" => self.elem = ty,
            b"inalloca" => self.refused = Some("inalloca"),
            b"preallocated" => self.refused = Some("preallocated"),
            _ => {}
        }
    }
    /// `"key"="value"`.
    pub fn string(&mut self, key: &[u8], val: &[u8]) {
        match key {
            b"target-cpu" => self.feat |= cpu_features(val),
            b"target-features" => {
                let list = std::str::from_utf8(val).unwrap_or("");
                self.feat = self.feat.parse(list);
                if list.split(',').any(|f| f == "+soft-float" || f == "-sse2" || f == "-sse") {
                    self.refused = Some("code without SSE2");
                }
            }
            b"frame-pointer" if val != b"none" && val != b"reserved" => self.f.set(FnAttr::FRAMEPOINTER),
            b"probe-stack" if val == b"inline-asm" => self.f.set(FnAttr::PROBESTACK),
            b"no-builtins" => self.no_builtins = true,
            b"stackrealign" => self.f.set(FnAttr::REALIGN),
            b"split-stack" => self.refused = Some("split-stack"),
            b"use-soft-float" if val == b"true" => self.refused = Some("use-soft-float"),
            b"fentry-call" if val == b"true" => self.refused = Some("fentry-call"),
            b"instrument-function-entry" | b"instrument-function-entry-inlined" => {
                self.refused = Some("instrument-function-entry")
            }
            b"function-instrument" if val == b"xray-always" => self.refused = Some("xray"),
            b"patchable-function-entry" | b"patchable-function-prefix" if val != b"0" => {
                self.refused = Some("patchable-function-entry")
            }
            _ => {}
        }
    }
}

/// Features of an x86-64 processor, by LLVM's name. An unknown one gives the baseline, which runs everywhere.
pub fn cpu_features(name: &[u8]) -> Feat {
    let (v2, v3) = (Feat::V2, Feat::V3);
    let sandybridge = v2 | Feat::AVX | Feat::PCLMUL;
    let zen = v3 | Feat::PCLMUL | Feat::AES | Feat::ADX | Feat::SHA;
    match name {
        b"x86-64-v2" => v2,
        b"x86-64-v3" | b"x86-64-v4" => v3,
        b"core2" | b"penryn" => Feat::SSE3 | Feat::SSSE3 | Feat::CX16 | if name == b"penryn" { Feat::SSE41 } else { Feat::NONE },
        b"nehalem" | b"corei7" => v2,
        b"westmere" => v2 | Feat::PCLMUL,
        b"silvermont" | b"slm" => v2 | Feat::PCLMUL | Feat::MOVBE,
        b"goldmont" | b"goldmont-plus" | b"tremont" => v2 | Feat::PCLMUL | Feat::MOVBE | Feat::AES | Feat::SHA,
        b"sandybridge" | b"corei7-avx" => sandybridge,
        b"ivybridge" | b"core-avx-i" => sandybridge | Feat::F16C,
        b"haswell" | b"core-avx2" => v3 | Feat::PCLMUL,
        b"broadwell" => v3 | Feat::PCLMUL | Feat::ADX,
        b"skylake" | b"skylake-avx512" | b"skx" | b"cascadelake" | b"cooperlake" | b"cannonlake" => {
            v3 | Feat::PCLMUL | Feat::ADX | Feat::AES
        }
        b"icelake-client" | b"icelake-server" | b"tigerlake" | b"rocketlake" => zen,
        b"alderlake" | b"raptorlake" | b"meteorlake" | b"arrowlake" | b"arrowlake-s" | b"lunarlake" | b"pantherlake"
        | b"sapphirerapids" | b"emeraldrapids" | b"graniterapids" | b"gracemont" | b"sierraforest" => zen | Feat::AVXVNNI,
        b"znver1" | b"znver2" | b"znver3" | b"znver4" => zen,
        b"znver5" => zen | Feat::AVXVNNI,
        _ => Feat::NONE,
    }
}

// ---- alias information ----

/// Alias information of a function being read: the same one is stored once.
#[derive(Default)]
pub struct AliasTable {
    seen: Map<Alias, u32>,
    /// Bit of each scope, by whatever number identifies its metadata node.
    scopes: Map<u32, u8>,
}

impl AliasTable {
    /// For another function.
    pub fn clear(&mut self) {
        self.seen.clear();
        self.scopes.clear();
    }
    /// What goes in `c` of a Load or a Store.
    pub fn add(&mut self, f: &mut Func, a: Alias) -> u32 {
        if a == Alias::default() {
            return 0;
        }
        *self.seen.entry(a).or_insert_with(|| {
            f.alias.push(a);
            f.alias.len() as u32
        })
    }
    fn bit(&mut self, f: &mut Func, scope: u32) -> Option<u64> {
        if let Some(&b) = self.scopes.get(&scope) {
            return Some(1 << b);
        }
        if f.nscopes == 64 {
            return None;
        }
        self.scopes.insert(scope, f.nscopes);
        f.nscopes += 1;
        Some(1 << (f.nscopes - 1))
    }
    /// The mask of a !alias.scope list: 0 (unknown) if one of them has no bit, as the access could then be in more.
    pub fn scope_mask(&mut self, f: &mut Func, list: &[u32]) -> u64 {
        list.iter().map(|&s| self.bit(f, s)).try_fold(0, |m, b| Some(m | b?)).unwrap_or(0)
    }
    /// The mask of a !noalias list, or of a scope declaration: leaving one out is always safe.
    pub fn noalias_mask(&mut self, f: &mut Func, list: &[u32]) -> u64 {
        list.iter().filter_map(|&s| self.bit(f, s)).fold(0, |m, b| m | b)
    }
}

/// An operand of a metadata node.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum MdOp<'a> {
    Node(u32),
    Str(&'a [u8]),
    Int(u64),
    Other,
}

/// TBAA descriptors being read. Nodes are named by any number that is unique in the module.
#[derive(Default)]
pub struct TbaaReader {
    types: Map<u32, u32>,
    tags: Map<u32, u32>,
}

impl TbaaReader {
    /// What [`Alias::tbaa`] holds for a `!tbaa` node; 0 if it makes no sense. `ops` gives the operands of a node.
    pub fn tag<'a>(&mut self, ctx: &mut Ctx, node: u32, ops: &dyn Fn(u32) -> Vec<MdOp<'a>>) -> u32 {
        if let Some(&t) = self.tags.get(&node) {
            return t;
        }
        let o = ops(node);
        let tag = match o[..] {
            // Struct-path tag: base, access, offset, and with the newer format the size; then "constant".
            [MdOp::Node(b), MdOp::Node(a), MdOp::Int(offset), ..] => {
                let sized = matches!(ops(b)[..], [MdOp::Node(_), MdOp::Int(_), ..]);
                let constant = matches!(o.get(3 + sized as usize), Some(MdOp::Int(n)) if n & 1 != 0);
                let (base, access) = (self.ty(ctx, b, ops, 0), self.ty(ctx, a, ops, 0));
                base.zip(access).map(|(base, access)| TbaaTag { base, access, offset, constant })
            }
            // Scalar tag of old: the type itself.
            [MdOp::Str(_), MdOp::Node(_), ..] => {
                let constant = matches!(o.get(2), Some(MdOp::Int(1)));
                self.ty(ctx, node, ops, 0).map(|t| TbaaTag { base: t, access: t, offset: 0, constant })
            }
            _ => None,
        };
        let id = tag.map_or(0, |t| {
            ctx.tbaa_tags.push(t);
            ctx.tbaa_tags.len() as u32
        });
        self.tags.insert(node, id);
        id
    }
    fn ty<'a>(&mut self, ctx: &mut Ctx, node: u32, ops: &dyn Fn(u32) -> Vec<MdOp<'a>>, depth: u32) -> Option<u32> {
        if let Some(&t) = self.types.get(&node) {
            return Some(t);
        }
        // A cycle, or nonsense.
        if depth > 200 {
            return None;
        }
        let o = ops(node);
        let mut members: Vec<(u64, u32)> = Vec::new();
        match o[..] {
            // Newer format: parent, size, name, then (type, offset, size) of each member.
            [MdOp::Node(parent), MdOp::Int(_), _, ref m @ ..] => {
                for c in m.chunks_exact(3) {
                    if let [MdOp::Node(t), MdOp::Int(off), _] = *c {
                        members.push((off, self.ty(ctx, t, ops, depth + 1)?));
                    }
                }
                if members.is_empty() {
                    members.push((0, self.ty(ctx, parent, ops, depth + 1)?));
                }
            }
            // name, then (type, offset) of each member. One without offset is at 0.
            [MdOp::Str(_), ref m @ ..] => {
                for c in m.chunks(2) {
                    match *c {
                        [MdOp::Node(t)] => members.push((0, self.ty(ctx, t, ops, depth + 1)?)),
                        [MdOp::Node(t), MdOp::Int(off)] => members.push((off, self.ty(ctx, t, ops, depth + 1)?)),
                        _ => {}
                    }
                }
            }
            // A root: "!{}" or "distinct !{self}".
            _ => {}
        }
        if !members.is_sorted_by_key(|m| m.0) {
            members.sort_by_key(|m| m.0);
        }
        let name = match o[..] {
            [MdOp::Str(n), ..] | [_, _, MdOp::Str(n), ..] => ctx.str(n),
            _ => Str::default(),
        };
        ctx.tbaa_names.push(name);
        ctx.tbaa_types.push(TbaaType { members: members.into() });
        let id = ctx.tbaa_types.len() as u32 - 1;
        self.types.insert(node, id);
        Some(id)
    }
}

// ---- signatures ----

/// A signature being put together, without allocation when it is already known.
#[derive(Default)]
pub struct SigBuilder {
    pub ret: Ty,
    pub params: Vec<Ty>,
    pub vararg: bool,
    pub cc: CallConv,
    pub ret_attr: Param,
    /// By argument. Trailing defaults are dropped by [`SigBuilder::intern`].
    pub attrs: Vec<Param>,
    known: Map<u64, Vec<SigId>>,
}

impl SigBuilder {
    pub fn clear(&mut self) {
        self.params.clear();
        self.attrs.clear();
        (self.ret, self.vararg, self.cc, self.ret_attr) = (Ty::VOID, false, CallConv::C, Param::default());
    }
    pub fn intern(&mut self, ctx: &mut Ctx) -> SigId {
        while self.attrs.last().is_some_and(|a| *a == Param::default()) {
            self.attrs.pop();
        }
        let p = |a: &Param| a.attrs.0 as u64 | (a.align as u64) << 24 | (a.size as u64) << 32;
        let mut h = util::mix(self.ret.0 as u64, self.vararg as u64 | (self.cc as u64) << 1);
        h = util::mix(h, p(&self.ret_attr));
        h = self.params.iter().fold(h, |h, t| util::mix(h, t.0 as u64));
        h = self.attrs.iter().fold(util::mix(h, 77), |h, a| util::mix(h, p(a)));
        let same = |s: &Sig| {
            *s.params == *self.params
                && *s.param_attrs == *self.attrs
                && (s.ret, s.vararg, s.cc, s.ret_attr) == (self.ret, self.vararg, self.cc, self.ret_attr)
        };
        let list = self.known.entry(h).or_default();
        if let Some(&id) = list.iter().find(|&&id| same(ctx.get_sig(id))) {
            return id;
        }
        let id = ctx.sig(Sig {
            ret: self.ret,
            params: (*self.params).into(),
            vararg: self.vararg,
            cc: self.cc,
            ret_attr: self.ret_attr,
            param_attrs: (*self.attrs).into(),
        });
        list.push(id);
        id
    }
}

// ---- the end ----

/// The last step of a reader, once every function and symbol is known. See the two halves.
pub fn finish(m: &mut Module) -> Result<(), String> {
    for f in &mut m.funcs {
        finish_func(&m.ctx, f);
    }
    finish_symbols(&m.ctx)
}

/// Direct calls get what their callee promises. Needs every function symbol, not their bodies.
pub fn finish_func(ctx: &Ctx, f: &mut Func) {
    for n in 0..f.insts.len() {
        let i = f.insts[n];
        if !matches!(i.op, Op::Call | Op::Invoke) {
            continue;
        }
        if let Some(s) = f.callee_sym(Val(n as u32))
            && let SymKind::Func { attrs, .. } = ctx.sym(s).kind
        {
            // NOBUILTIN depends on the call itself: the readers have settled it.
            f.insts[n].sub |= attrs.without(FnAttr::NOBUILTIN).0 as u16;
        }
    }
}

/// Refuses what no later step could compile right.
pub fn finish_symbols(ctx: &Ctx) -> Result<(), String> {
    for s in &ctx.syms {
        if let SymKind::Alias { target, .. } = s.kind
            && ctx.sym(target).is_decl()
        {
            let n = |s| String::from_utf8_lossy(ctx.bytes(s)).into_owned();
            return Err(format!("alias {} of {}, which is not defined here", n(s.name), n(ctx.sym(target).name)));
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn func(ctx: &mut Ctx, params: &[Ty]) -> (Func, Block) {
        let sig = ctx.sig(Sig { params: params.into(), ..Default::default() });
        let mut f = Func::new(ctx, Sym(0), sig);
        let b = f.add_block();
        (f, b)
    }

    #[test]
    fn geps() {
        let mut ctx = Ctx::default();
        let s = ctx.types.strukt(&[Ty::I32, Ty::I64, Ty::I32], false);
        let a = ctx.types.array(s, 10);
        let (mut f, b) = func(&mut ctx, &[Ty::PTR, Ty::I64, Ty::I32]);
        let at = At::End(b);
        let (zero, two) = (f.iconst(Ty::I64, 0), f.iconst(Ty::I32, 2));
        let g = gep(&ctx.types, &mut f, at, a, Val(0), &[zero, Val(1), two], Fl::INBOUNDS).unwrap();
        assert_eq!((g.vb(), g.sub, g.disp(), g.flags), (Val(1), 24, 16, Fl::INBOUNDS));
        assert!(f.first(b).is_none());
        // Two variables: the constant between them stays with the first; the i32 index is extended.
        let g = gep(&ctx.types, &mut f, at, a, Val(0), &[Val(1), Val(2), two], Fl::NONE).unwrap();
        assert_eq!((g.sub, g.disp(), f.block_insts(b).count()), (24, 16, 2));
        assert_eq!(f.op(g.vb()), Op::SExt);
        assert_eq!(f.inst(g.va()).sub, 240);
        let g = gep(&ctx.types, &mut f, at, a, Val(0), &[zero, zero], Fl::NONE).unwrap();
        assert_eq!(copy_of(&g), Some(Val(0)));
        // Too large for the displacement and for the scale.
        let big = f.iconst(Ty::I64, 1 << 33);
        let g = gep(&ctx.types, &mut f, at, Ty::I8, Val(0), &[big], Fl::NONE).unwrap();
        assert_eq!((g.vb(), g.sub), (big, 1));
        let huge = ctx.types.array(Ty::I64, 9000);
        let g = gep(&ctx.types, &mut f, at, huge, Val(0), &[Val(1)], Fl::INBOUNDS).unwrap();
        assert_eq!((f.op(g.vb()), f.inst(g.vb()).flags, g.sub), (Op::Mul, Fl::NSW, 1));
        assert_eq!(const_offset(&ctx.types, a, &[1, -1, 1]), Ok(240 - 24 + 8));
    }

    #[test]
    fn constants() {
        let (a, b) = (Cst::sym(Sym(1)), Cst::sym(Sym(2)));
        let d = a.add(Cst::Num(5)).unwrap().sub(b).unwrap();
        assert_eq!(d, Cst::Addr { plus: Some(Sym(1)), minus: Some(Sym(2)), off: 5 });
        assert_eq!(d.add(b), Some(Cst::Addr { plus: Some(Sym(1)), minus: None, off: 5 }));
        assert_eq!(d.sub(d), Some(Cst::Num(0)));
        assert_eq!(a.add(b), None);
        assert_eq!(a.xor(Cst::Num(u64::MAX as u128), 64), Some(Cst::Addr { plus: None, minus: Some(Sym(1)), off: -1 }));
        let mut ctx = Ctx::default();
        let (mut f, at) = func(&mut ctx, &[]);
        let v = d.value(&mut f, At::End(at), Ty::I32).unwrap();
        assert_eq!((f.op(v), f.block_insts(at).count()), (Op::Trunc, 4));
        let one = f.iconst(Ty::int(4), 1);
        let z = f.iconst(Ty::int(4), 0);
        let v = aggregate(&mut f, At::End(at), Ty::vec(3, Ty::int(4)).unwrap(), &[one, z, one]);
        assert_eq!(f.const_bytes(v), Some(vec![1, 1]));
    }

    #[test]
    fn data_relocations() {
        let mut ctx = Ctx::default();
        let d = Data::begin(&mut ctx, 16).unwrap();
        d.scalar(&mut ctx, Sym(0), 12, Ty::I32, Cst::Addr { plus: Some(Sym(1)), minus: Some(Sym(0)), off: 0 }).unwrap();
        d.scalar(&mut ctx, Sym(0), 0, Ty::PTR, Cst::sym(Sym(2))).unwrap();
        assert!(d.scalar(&mut ctx, Sym(0), 8, Ty::I16, Cst::sym(Sym(2))).is_err());
        assert_eq!(d.end(&mut ctx), Init::Bytes { off: 0, relocs: (0, 2) });
        assert_eq!((ctx.relocs[0].at, ctx.relocs[1].addend, ctx.relocs[1].kind), (0, 12, DataRelocKind::Rel32));
        let d = Data::begin(&mut ctx, 4).unwrap();
        d.scalar(&mut ctx, Sym(0), 0, Ty::I32, Cst::Num(0)).unwrap();
        assert_eq!((d.end(&mut ctx), ctx.data.len()), (Init::Zero, 16));
    }

    #[test]
    fn expect_through_a_chain() {
        let mut ctx = Ctx::default();
        let (mut f, b) = func(&mut ctx, &[Ty::I1]);
        let (t, e) = (f.add_block(), f.add_block());
        let x = f.push(b, Inst::un(Op::ZExt, Ty::I64, Val(0)));
        let z = f.iconst(Ty::I64, 0);
        let Ok(Lowered::Inst(i)) =
            intrinsic(&mut f, At::End(b), IntrinKind::Known(Intrinsic::Expect), Ty::I64, &[x, z], [0; 2], Fl::NONE, 0)
        else {
            panic!()
        };
        let v = f.push(b, i);
        let c = f.push(b, Inst::icmp(IPred::Ne, v, z));
        f.push(b, Inst::cond_br(c, t, e));
        f.push(t, Inst::ret(Val::NONE));
        f.push(e, Inst::ret(Val::NONE));
        lower_expects(&mut f);
        assert_eq!(f.inst(f.term(b)).sub as u32, 65536 - LIKELY);
        assert_eq!((f.inst(c).va(), f.block_insts(b).count()), (x, 3));
    }

    #[test]
    fn attributes() {
        assert_eq!(Memory::from_bits(0).attrs(), FnAttr::READNONE);
        assert_eq!(Memory::from_bits(0b1100).attrs(), FnAttr::ARGMEMONLY);
        assert_eq!(Memory::from_bits(0b01010101).attrs(), FnAttr::READONLY);
        assert_eq!(Memory::from_bits(0b100000).attrs(), FnAttr::WRITEONLY);
        let mut a = Attrs::default();
        a.int(b"captures", 0);
        a.typed(b"byval", Ty::VOID, 24, 4);
        a.string(b"target-cpu", b"haswell");
        assert_eq!((a.p.align, a.p.size), (3, 24));
        assert!(a.feat.has(Feat::V3) && a.p.attrs.has(ParamAttr::NOCAPTURE));
    }
}
