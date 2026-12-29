//! Constant folding, with the same reach as LLVM's IRBuilder, so that the same calls give the same IR.
use crate::big;
use crate::consts::*;
use crate::graph::*;
use crate::types::*;

fn is_int(v: V) -> bool {
    v.kind == vk::INT
}

/// Folds elementwise when both are vectors whose elements can be told.
fn by_element(ty: T, a: V, b: V, f: impl Fn(V, V) -> Option<V>) -> Option<V> {
    if ty.kind != tk::VEC {
        return None;
    }
    if let (Some(x), Some(y)) = (splat_value(a), splat_value(b)) {
        return Some(splat(ty.with_scalar(f(x, y)?.ty), f(x, y)?));
    }
    let r: Option<Vec<V>> = (0..ty.n).map(|i| f(element(a, i)?, element(b, i)?)).collect();
    Some(vector(&r?))
}

/// The value `x` for which `y op x` is `y`.
fn identity(op: u8, ty: T, rhs: bool) -> Option<V> {
    Some(match op {
        op::ADD | op::OR | op::XOR => null(ty),
        op::MUL => int(ty, 1),
        op::AND => all_ones(ty),
        op::SUB | op::SHL | op::LSHR | op::ASHR if rhs => null(ty),
        op::UDIV | op::SDIV if rhs => int(ty, 1),
        op::FADD => real(ty, -0.0),
        op::FMUL => real(ty, 1.0),
        op::FSUB if rhs => real(ty, 0.0),
        op::FDIV if rhs => real(ty, 1.0),
        _ => return None,
    })
}
fn commutative(o: u8) -> bool {
    matches!(o, op::ADD | op::MUL | op::AND | op::OR | op::XOR | op::FADD | op::FMUL)
}

/// Folds an operation on two constants to a plain constant.
pub fn binary(o: u8, a: V, b: V) -> Option<V> {
    let ty = a.ty;
    if ty.kind != tk::SVEC {
        if identity(o, ty, true) == Some(b) {
            return Some(a);
        }
        if commutative(o) && identity(o, ty, false) == Some(a) {
            return Some(b);
        }
    }
    if a.kind == vk::POISON || b.kind == vk::POISON {
        return Some(poison(ty));
    }
    // Fixed vectors go by element.
    if ty.kind != tk::VEC && (is_undef(a) || is_undef(b)) {
        let both = is_undef(a) && is_undef(b);
        return Some(match o {
            op::XOR if both => null(ty),
            op::ADD | op::SUB | op::XOR => undef(ty),
            op::AND if both => a,
            op::AND => null(ty),
            op::MUL if both => a,
            op::MUL => {
                let c = if is_undef(a) { b } else { a };
                // An odd factor can still give any value.
                if is_int(c) && c.bits() & 1 != 0 { undef(ty) } else { null(ty) }
            }
            op::SDIV | op::UDIV | op::SREM | op::UREM => {
                if is_undef(b) || is_null(b) { poison(ty) } else { null(ty) }
            }
            op::OR if both => a,
            op::OR => all_ones(ty),
            op::LSHR | op::ASHR | op::SHL => {
                if is_undef(b) { poison(ty) } else { null(ty) }
            }
            op::FSUB if a == real(ty, -0.0) => b,
            _ if both => undef(ty),
            _ => {
                let m = sem(ty.scalar())?;
                fp(ty, m.nan(false, 0))
            }
        });
    }
    if is_null(b) && matches!(o, op::UDIV | op::SDIV | op::UREM | op::SREM) {
        return Some(poison(ty));
    }
    if is_null(b) && matches!(o, op::MUL | op::AND) && !a.has(0) && b.kind == vk::INT {
        return Some(b);
    }
    if is_null(a) && matches!(o, op::MUL | op::AND) && a.kind == vk::INT {
        return Some(a);
    }
    if a.kind == vk::INT && is_null(a) && matches!(o, op::UDIV | op::SDIV | op::UREM | op::SREM | op::SHL | op::LSHR | op::ASHR)
        && b.kind != vk::INT
    {
        return Some(a);
    }
    if b.kind == vk::INT && matches!(o, op::UREM | op::SREM) && b == int(ty, 1) {
        return Some(null(ty));
    }
    if o == op::OR && ty.is_int() && (is_all_ones(a) || is_all_ones(b)) {
        return Some(all_ones(ty));
    }
    if o == op::AND && (aligned(a, b) || aligned(b, a)) {
        return Some(null(ty));
    }
    if is_int(a) && is_int(b) {
        let bits = ty.n as u32;
        if bits <= 64 {
            return int_op(o, a.bits(), b.bits(), bits).map(|r| r.map_or_else(|| poison(ty), |v| int(ty, v)));
        }
        return wide_op(o, &wide(a), &wide(b), bits).map(|r| r.map_or_else(|| poison(ty), |v| int_wide(ty, &v)));
    }
    if a.kind == vk::FP && b.kind == vk::FP {
        return float_op(o, a, b);
    }
    if ty.is_vec() {
        return by_element(ty, a, b, |x, y| binary(o, x, y));
    }
    if a.kind == vk::EXPR && a.op == o && matches!(o, op::ADD | op::XOR) {
        // (x + c1) + c2
        let t = expr_bin(o, a.operand(1), b, 0);
        if t.kind != vk::EXPR || t.op != o {
            return Some(expr_bin(o, a.operand(0), t, 0));
        }
    }
    if b.kind == vk::EXPR && a.kind != vk::EXPR && commutative(o) {
        return Some(match binary(o, b, a) {
            Some(v) => v,
            None if matches!(o, op::ADD | op::XOR) => key_expr(o, ty, &[b, a], 0, KeyData::None),
            None => return None,
        });
    }
    if ty.is_int() && ty.n == 1 {
        return match o {
            op::ADD | op::SUB => Some(expr_bin(op::XOR, a, b, 0)),
            // The other operand can only be 0 for a shift, 1 for a division.
            op::SHL | op::LSHR | op::ASHR | op::UDIV | op::SDIV => Some(a),
            op::UREM | op::SREM => Some(int(ty, 0)),
            _ => None,
        };
    }
    None
}

/// Does this mask only keep bits of the address of a variable that its alignment makes zero?
fn aligned(p: V, mask: V) -> bool {
    if mask.kind != vk::INT || p.kind != vk::EXPR || p.op != op::PTRTOINT || p.operand(0).kind != vk::GLOBAL {
        return false;
    }
    let g = p.operand(0);
    let align = g.align_bytes().max(g.glob().module.layout().align(g.glob().ty) as u64);
    big::active(&wide(mask)) <= 64 && mask.bits() < align
}

/// `None`: cannot fold; `Some(None)`: poison.
fn int_op(o: u8, a: u64, b: u64, bits: u32) -> Option<Option<u64>> {
    let (sa, sb) = (zeus_ir::sext(a, bits), zeus_ir::sext(b, bits));
    let shift = |f: &dyn Fn(u32) -> u64| if b >= bits as u64 { None } else { Some(f(b as u32)) };
    Some(match o {
        op::ADD => Some(a.wrapping_add(b)),
        op::SUB => Some(a.wrapping_sub(b)),
        op::MUL => Some(a.wrapping_mul(b)),
        op::UDIV => Some(a / b),
        op::UREM => Some(a % b),
        // The one overflow is undefined.
        op::SDIV if sb == -1 && a == 1 << (bits - 1) => None,
        op::SREM if sb == -1 && a == 1 << (bits - 1) && bits > 1 => None,
        op::SDIV => Some(sa.wrapping_div(sb) as u64),
        op::SREM => Some(sa.wrapping_rem(sb) as u64),
        op::AND => Some(a & b),
        op::OR => Some(a | b),
        op::XOR => Some(a ^ b),
        op::SHL => shift(&|n| a << n),
        op::LSHR => shift(&|n| a >> n),
        op::ASHR => shift(&|n| (sa >> n) as u64),
        _ => return None,
    })
}
fn wide_op(o: u8, a: &[u64], b: &[u64], bits: u32) -> Option<Option<Vec<u64>>> {
    let zip = |f: fn(u64, u64) -> u64| Some(a.iter().zip(b).map(|(&x, &y)| f(x, y)).collect());
    let shift = |f: &dyn Fn(u32) -> Vec<u64>| if big::active(b) > 32 || b[0] >= bits as u64 { None } else { Some(f(b[0] as u32)) };
    let signed = |rem: bool| {
        let (na, nb) = (big::is_neg(a, bits), big::is_neg(b, bits));
        let abs = |x: &[u64], n| if n { big::neg(x, bits) } else { x.to_vec() };
        let (q, r) = big::divrem(&abs(a, na), &abs(b, nb));
        let (v, neg) = if rem { (r, na) } else { (q, na != nb) };
        let v = big::fit(v, bits);
        if neg { big::neg(&v, bits) } else { v }
    };
    Some(match o {
        op::ADD => Some(big::add(a, b, bits)),
        op::SUB => Some(big::sub(a, b, bits)),
        op::MUL => Some(big::mul(a, b, bits)),
        op::UDIV => Some(big::fit(big::divrem(a, b).0, bits)),
        op::UREM => Some(big::fit(big::divrem(a, b).1, bits)),
        op::SDIV | op::SREM => Some(signed(o == op::SREM)),
        op::AND => zip(|x, y| x & y),
        op::OR => zip(|x, y| x | y),
        op::XOR => zip(|x, y| x ^ y),
        op::SHL => shift(&|n| big::fit(big::shl(a, n), bits)),
        op::LSHR => shift(&|n| big::shr(a, n)),
        op::ASHR => shift(&|n| big::fit(big::shr(&big::extend(a, bits, 2 * bits, true), n), bits)),
        _ => return None,
    })
}
fn float_op(o: u8, a: V, b: V) -> Option<V> {
    let m = sem(a.ty)?;
    if m.bits > 64 {
        return None;
    }
    // Binary64 is precise enough for the narrower formats to round only once.
    let (x, y) = (m.to_f64(fp_bits(a)), m.to_f64(fp_bits(b)));
    let r = match o {
        op::FADD => x + y,
        op::FSUB => x - y,
        op::FMUL => x * y,
        op::FDIV => x / y,
        op::FREM => x % y,
        _ => return None,
    };
    if r.is_nan() {
        // The first NaN operand, made quiet, or the default one.
        let pick = [(a, x), (b, y)].into_iter().find(|p| p.1.is_nan());
        return Some(match pick {
            Some((v, _)) => {
                let (s, n) = m.unpack(fp_bits(v));
                let big::Num::Nan(p, _) = n else { return None };
                fp(a.ty, m.nan(s, p))
            }
            None => fp(a.ty, m.nan(false, 0)),
        });
    }
    Some(fp(a.ty, m.from_f64(r)))
}

/// Folded, or a constant expression: only for add, sub and xor.
pub fn expr_bin(o: u8, a: V, b: V, flags: u32) -> V {
    binary(o, a, b).unwrap_or_else(|| key_expr(o, a.ty, &[a, b], flags, KeyData::None))
}

/// What a builder makes of an operation on constants: a constant, or nothing when it takes an instruction.
pub fn build_bin(o: u8, a: V, b: V, flags: u32) -> Option<V> {
    if !a.is_const() || !b.is_const() {
        return None;
    }
    if matches!(o, op::ADD | op::SUB | op::XOR) { Some(expr_bin(o, a, b, flags)) } else { binary(o, a, b) }
}

pub fn fneg(a: V) -> Option<V> {
    match a.kind {
        vk::FP => {
            let m = sem(a.ty)?;
            Some(fp(a.ty, fp_bits(a) ^ 1 << (m.bits - 1)))
        }
        vk::UNDEF | vk::POISON => Some(a),
        _ if a.is_const() && a.ty.kind == tk::VEC => by_element(a.ty, a, a, |x, _| fneg(x)),
        _ => None,
    }
}

/// Folds a cast of a constant to a plain constant.
pub fn cast(o: u8, a: V, ty: T) -> Option<V> {
    if a.kind == vk::POISON {
        return Some(poison(ty));
    }
    if a.kind == vk::UNDEF {
        return Some(if matches!(o, op::ZEXT | op::SEXT | op::UITOFP | op::SITOFP) { null(ty) } else { undef(ty) });
    }
    if o == op::BITCAST && a.ty == ty {
        return Some(a);
    }
    if is_null(a) && o != op::ADDRSPACECAST && ty.kind != tk::AMX {
        return Some(null(ty));
    }
    if a.kind == vk::EXPR && op::is_cast(a.op) {
        let src = a.operand(0);
        match (a.op, o) {
            (op::PTRTOINT, op::TRUNC) => return Some(expr_cast(op::PTRTOINT, src, ty)),
            (op::TRUNC, op::TRUNC) => return Some(expr_cast(op::TRUNC, src, ty)),
            (op::BITCAST, op::BITCAST) => return Some(expr_cast(op::BITCAST, src, ty)),
            (op::ADDRSPACECAST, op::ADDRSPACECAST) => return Some(expr_cast(op::ADDRSPACECAST, src, ty)),
            _ => {}
        }
    }
    if a.ty.kind == tk::VEC && ty.kind == tk::VEC && a.ty.n == ty.n && a.kind != vk::EXPR {
        let e = ty.subs[0];
        if let Some(s) = splat_value(a) {
            return Some(splat(ty, cast_elt(o, s, e)?));
        }
        let r: Option<Vec<V>> = (0..ty.n).map(|i| cast_elt(o, element(a, i)?, e)).collect();
        return Some(vector(&r?));
    }
    let from = a.ty.bits();
    let to = ty.bits();
    match (o, a.kind) {
        (op::TRUNC | op::ZEXT, vk::INT) => Some(int_wide(ty, &big::extend(&wide(a), from, to, false))),
        (op::SEXT, vk::INT) => Some(int_wide(ty, &big::extend(&wide(a), from, to, true))),
        (op::FPTRUNC | op::FPEXT, vk::FP) => Some(fp(ty, sem(a.ty)?.convert(fp_bits(a), sem(ty)?))),
        (op::UITOFP | op::SITOFP, vk::INT) => Some(fp(ty, sem(ty)?.from_int(&wide(a), from, o == op::SITOFP))),
        (op::FPTOUI | op::FPTOSI, vk::FP) => Some(match sem(a.ty)?.to_int(fp_bits(a), to, o == op::FPTOSI) {
            Some(w) => int_wide(ty, &w),
            None => poison(ty),
        }),
        (op::BITCAST, vk::INT) if ty.is_float() && sem(ty).is_some() => {
            let w = wide(a);
            Some(fp(ty, w[0] as u128 | (w.get(1).copied().unwrap_or(0) as u128) << 64))
        }
        (op::BITCAST, vk::FP) if ty.is_int() => {
            let b = fp_bits(a);
            Some(int_wide(ty, &[b as u64, (b >> 64) as u64]))
        }
        _ => None,
    }
}
fn cast_elt(o: u8, a: V, ty: T) -> Option<V> {
    build_cast(o, a, ty)
}
pub fn expr_cast(o: u8, a: V, ty: T) -> V {
    cast(o, a, ty).unwrap_or_else(|| key_expr(o, ty, &[a], 0, KeyData::None))
}
pub fn build_cast(o: u8, a: V, ty: T) -> Option<V> {
    if !a.is_const() {
        return None;
    }
    if matches!(o, op::TRUNC | op::PTRTOINT | op::PTRTOADDR | op::INTTOPTR | op::BITCAST | op::ADDRSPACECAST) {
        Some(expr_cast(o, a, ty))
    } else {
        cast(o, a, ty)
    }
}

pub fn icmp(pred: u8, a: V, b: V) -> Option<V> {
    if !a.is_const() || !b.is_const() {
        return None;
    }
    let ty = a.ty.with_scalar(a.ctx().int(1));
    if a.kind == vk::POISON || b.kind == vk::POISON {
        return Some(poison(ty));
    }
    if is_undef(a) || is_undef(b) {
        // Free to be equal or different; an order can be made false.
        let eq = matches!(pred, 32 | 33);
        return Some(if eq || is_undef(a) && is_undef(b) { undef(ty) } else { int(ty, matches!(pred, 35 | 37 | 39 | 41) as u64) });
    }
    let p = zeus_ir::IPred::from(pred as u16 - 32);
    if is_int(a) && is_int(b) {
        let bits = a.ty.n as u32;
        let r = if bits <= 64 {
            p.eval(a.bits(), b.bits(), bits)
        } else {
            let (mut x, mut y) = (wide(a), wide(b));
            if p.is_signed() {
                // Flipping the sign bits orders signed numbers as unsigned ones.
                let top = (bits as usize - 1) / 64;
                x[top] ^= 1 << ((bits - 1) % 64);
                y[top] ^= 1 << ((bits - 1) % 64);
            }
            let o = big::cmp(&x, &y);
            use zeus_ir::IPred::*;
            match p {
                Eq => o.is_eq(),
                Ne => o.is_ne(),
                Ugt | Sgt => o.is_gt(),
                Uge | Sge => o.is_ge(),
                Ult | Slt => o.is_lt(),
                Ule | Sle => o.is_le(),
            }
        };
        return Some(int(ty, r as u64));
    }
    if a.ty.is_vec() {
        return by_element(a.ty, a, b, |x, y| icmp(pred, x, y));
    }
    if a.ty.is_int() && a.ty.n == 1 && pred <= 33 {
        let not = |v: V| expr_bin(op::XOR, v, all_ones(v.ty), 0);
        return Some(match pred {
            33 => expr_bin(op::XOR, a, b, 0),
            _ if a.kind == vk::EXPR => expr_bin(op::XOR, a, not(b), 0),
            _ => expr_bin(op::XOR, not(a), b, 0),
        });
    }
    // Nothing is below zero.
    let zero = |v: V| matches!(v.kind, vk::INT | vk::NULL) && is_null(v);
    if zero(b) && matches!(pred, 35 | 36) {
        return Some(int(ty, (pred == 35) as u64));
    }
    if zero(a) && matches!(pred, 34 | 37) {
        return Some(int(ty, (pred == 37) as u64));
    }
    let eq = |r: bool| match pred {
        32 | 35 | 37 | 39 | 41 if r => Some(int(ty, 1)),
        33 | 34 | 36 | 38 | 40 if r => Some(int(ty, 0)),
        32 if !r => Some(int(ty, 0)),
        33 if !r => Some(int(ty, 1)),
        _ => None,
    };
    if a == b {
        return eq(true);
    }
    // The address of something defined is not null.
    let solid = |v: V| matches!(v.kind, vk::GLOBAL | vk::FUNC) && v.glob().linkage != 12 && v.ty.n == 0;
    // Two variables or functions that this module defines or names strongly are apart.
    let own = |v: V| {
        matches!(v.kind, vk::GLOBAL | vk::FUNC) && {
            let g = v.glob();
            let empty = v.kind == vk::GLOBAL && (!g.ty.is_sized() || g.module.layout().size(g.ty) == 0);
            !matches!(g.linkage, 2 | 5 | 12 | 14) && g.unnamed != 2 && !empty
        }
    };
    if own(a) && own(b) && pred <= 33 {
        return eq(false);
    }
    if a.kind == vk::NULL && solid(b) || b.kind == vk::NULL && solid(a) {
        return match pred {
            32 | 33 => eq(false),
            // Null is below any other address.
            34 | 35 => Some(int(ty, (b.kind == vk::NULL) as u64)),
            36 | 37 => Some(int(ty, (a.kind == vk::NULL) as u64)),
            _ => None,
        };
    }
    None
}

pub fn fcmp(pred: u8, a: V, b: V) -> Option<V> {
    if !a.is_const() || !b.is_const() {
        return None;
    }
    let ty = a.ty.with_scalar(a.ctx().int(1));
    match pred {
        0 => return Some(null(ty)),
        15 => return Some(all_ones(ty)),
        _ => {}
    }
    if a.kind == vk::POISON || b.kind == vk::POISON {
        return Some(poison(ty));
    }
    if is_undef(a) || is_undef(b) {
        return Some(int(ty, (pred >= 8) as u64));
    }
    if a.kind == vk::FP && b.kind == vk::FP {
        let m = sem(a.ty)?;
        if m.bits > 64 {
            return None;
        }
        let r = zeus_ir::FPred::from(pred as u16).eval(m.to_f64(fp_bits(a)), m.to_f64(fp_bits(b)));
        return Some(int(ty, r as u64));
    }
    by_element(a.ty, a, b, |x, y| fcmp(pred, x, y))
}

pub fn select(c: V, t: V, f: V) -> Option<V> {
    if !c.is_const() || !t.is_const() || !f.is_const() {
        return None;
    }
    if is_null(c) {
        return Some(f);
    }
    if is_all_ones(c) {
        return Some(t);
    }
    if c.kind == vk::POISON {
        return Some(poison(t.ty));
    }
    if c.kind == vk::UNDEF {
        return Some(if is_undef(t) { t } else { f });
    }
    if t == f {
        return Some(t);
    }
    if c.ty.kind == tk::VEC && c.kind != vk::EXPR {
        let r: Option<Vec<V>> = (0..c.ty.n).map(|i| select(element(c, i)?, element(t, i)?, element(f, i)?)).collect();
        return Some(vector(&r?));
    }
    if t.kind == vk::POISON {
        return Some(f);
    }
    if f.kind == vk::POISON {
        return Some(t);
    }
    None
}

pub fn extract_value(a: V, idx: &[u32]) -> Option<V> {
    if !a.is_const() {
        return None;
    }
    idx.iter().try_fold(a, |a, &i| element(a, i as u64))
}
pub fn insert_value(a: V, v: V, idx: &[u32]) -> Option<V> {
    let Some((&i, rest)) = idx.split_first() else { return Some(v) };
    if !a.is_const() || !v.is_const() || a.kind == vk::EXPR {
        return None;
    }
    let mut vals: Vec<V> = (0..a.ty.nfields()).map(|n| element(a, n)).collect::<Option<_>>()?;
    vals[i as usize] = insert_value(vals[i as usize], v, rest)?;
    Some(aggregate(a.ty, &vals))
}

pub fn extract_elt(a: V, i: V) -> Option<V> {
    if !a.is_const() || !i.is_const() {
        return None;
    }
    let e = a.ty.subs[0];
    if a.kind == vk::POISON || is_undef(i) {
        return Some(poison(e));
    }
    if a.kind == vk::UNDEF {
        return Some(undef(e));
    }
    if is_int(i) {
        if a.ty.kind == tk::VEC && i.bits() >= a.ty.n {
            return Some(poison(e));
        }
        if let Some(v) = element(a, i.bits()) {
            return Some(v);
        }
        if a.kind == vk::EXPR && a.op == op::INSERTELT && a.operand(2).bits() == i.bits() {
            return Some(a.operand(1));
        }
    }
    None
}
pub fn insert_elt(a: V, v: V, i: V) -> Option<V> {
    if !a.is_const() || !i.is_const() || !v.is_const() {
        return None;
    }
    if is_undef(i) {
        return Some(poison(a.ty));
    }
    if is_null(a) && is_null(v) {
        return Some(a);
    }
    if a.ty.kind != tk::VEC || !is_int(i) || a.kind == vk::EXPR {
        return None;
    }
    if i.bits() >= a.ty.n {
        return Some(poison(a.ty));
    }
    let mut vals: Vec<V> = (0..a.ty.n).map(|n| element(a, n)).collect::<Option<_>>()?;
    vals[i.bits() as usize] = v;
    Some(vector(&vals))
}
pub fn shuffle(a: V, b: V, mask: &[i32]) -> Option<V> {
    if !a.is_const() || !b.is_const() {
        return None;
    }
    let ty = a.ty;
    let e = ty.subs[0];
    let res = if ty.kind == tk::SVEC { e.ctx.scalable(e, mask.len() as u32) } else { e.ctx.vec(e, mask.len() as u32) };
    if mask.iter().all(|&m| m < 0) {
        return Some(poison(res));
    }
    if ty.kind == tk::SVEC {
        return None;
    }
    if mask.iter().all(|&m| m == 0)
        && let Some(v) = element(a, 0)
    {
        return Some(splat(res, v));
    }
    let n = ty.n as i32;
    let r: Option<Vec<V>> = mask
        .iter()
        .map(|&m| match m {
            ..0 => Some(undef(e)),
            m if m < n => element(a, m as u64),
            m => element(b, (m - n) as u64),
        })
        .collect();
    Some(vector(&r?))
}

/// Address computation on a constant base with constant indices.
pub fn gep(elem: T, base: V, idx: &[V], flags: u32) -> Option<V> {
    if !base.is_const() || idx.iter().any(|i| !i.is_const()) {
        return None;
    }
    Some(expr_gep(elem, base, idx, flags))
}
pub fn expr_gep(elem: T, base: V, idx: &[V], flags: u32) -> V {
    let ty = gep_type(base, idx);
    if idx.is_empty() {
        return base;
    }
    if is_undef(base) {
        return if base.kind == vk::UNDEF { undef(ty) } else { poison(ty) };
    }
    if idx.iter().all(|&i| is_null(i) || is_undef(i)) {
        return if ty.is_vec() && !base.ty.is_vec() { splat(ty, base) } else { base };
    }
    // The first struct index is written as i32, vectors of indices as they are.
    let mut ops = Vec::with_capacity(idx.len() + 1);
    ops.push(base);
    ops.extend_from_slice(idx);
    let flags = if flags & fl::INBOUNDS != 0 { flags | fl::NUSW } else { flags };
    key_expr(op::GEP, ty, &ops, flags, KeyData::Ty(elem))
}
/// Pointer, or vector of pointers when the base or an index is a vector.
pub fn gep_type(base: V, idx: &[V]) -> T {
    if base.ty.is_vec() {
        return base.ty;
    }
    match idx.iter().find(|i| i.ty.is_vec()) {
        Some(i) => i.ty.with_scalar(base.ty),
        None => base.ty,
    }
}
