//! Constants: interned per context, so that equal ones have the same address.
use crate::big::{self, Sem};
use crate::graph::*;
use crate::types::*;
use zeus_ir::util::mix;

/// Open-addressing set of the constants with operands or data. The hash of each is in its `num`.
#[derive(Default)]
pub struct Interner {
    slots: Vec<V>,
    used: usize,
}

const DEAD: V = V(8 as *mut Value);

impl Interner {
    fn find(&self, hash: u32, eq: impl Fn(V) -> bool) -> Option<V> {
        if self.slots.is_empty() {
            return None;
        }
        let mask = self.slots.len() - 1;
        let mut i = hash as usize & mask;
        loop {
            let v = self.slots[i];
            if v.is_null() {
                return None;
            }
            if v != DEAD && v.num == hash && eq(v) {
                return Some(v);
            }
            i = (i + 1) & mask;
        }
    }
    fn insert(&mut self, v: V) {
        if self.used * 4 >= self.slots.len() * 3 {
            let old = std::mem::take(&mut self.slots);
            let live: Vec<V> = old.into_iter().filter(|v| !v.is_null() && *v != DEAD).collect();
            self.slots = vec![V::NULL; (live.len() * 4).next_power_of_two().max(256)];
            self.used = 0;
            live.into_iter().for_each(|v| self.place(v));
        }
        self.place(v);
    }
    fn place(&mut self, v: V) {
        let mask = self.slots.len() - 1;
        let mut i = v.num as usize & mask;
        while !self.slots[i].is_null() {
            i = (i + 1) & mask;
        }
        self.slots[i] = v;
        self.used += 1;
    }
    fn remove(&mut self, v: V) {
        let mask = self.slots.len() - 1;
        let mut i = v.num as usize & mask;
        while !self.slots[i].is_null() {
            if self.slots[i] == v {
                self.slots[i] = DEAD;
                return;
            }
            i = (i + 1) & mask;
        }
    }
}

/// What tells a constant from another.
#[derive(Copy, Clone)]
pub struct Key<'a> {
    pub kind: u8,
    pub op: u8,
    pub flags: u32,
    pub ty: T,
    pub ops: &'a [V],
    pub data: KeyData<'a>,
}

#[derive(Copy, Clone)]
pub enum KeyData<'a> {
    None,
    Bits(u64),
    Wide(&'a [u64]),
    Bytes(&'a [u8]),
    Ty(T),
    InRange(T, i64, i64),
    Mask(&'a [i32]),
}

impl Key<'_> {
    fn hash(&self) -> u32 {
        let mut h = mix(self.kind as u64 | (self.op as u64) << 8 | (self.flags as u64) << 16, self.ty.0 as u64);
        for o in self.ops {
            h = mix(h, o.0 as u64);
        }
        match self.data {
            KeyData::None => {}
            KeyData::Bits(b) => h = mix(h, b),
            KeyData::Wide(w) => w.iter().for_each(|&w| h = mix(h, w)),
            KeyData::Bytes(b) => {
                let mut c = b.chunks_exact(8);
                for w in &mut c {
                    h = mix(h, u64::from_le_bytes(w.try_into().unwrap())).rotate_left(23);
                }
                c.remainder().iter().for_each(|&b| h = mix(h, b as u64));
            }
            KeyData::Ty(t) => h = mix(h, t.0 as u64),
            KeyData::InRange(t, a, b) => h = mix(mix(mix(h, t.0 as u64), a as u64), b as u64),
            KeyData::Mask(m) => m.iter().for_each(|&w| h = mix(h, w as u64)),
        }
        (h ^ h >> 32) as u32
    }
    fn is(&self, v: V) -> bool {
        self.kind == v.kind
            && self.op == v.op
            && self.ty == v.ty
            && self.flags == v.flags & !fl::IN_METADATA
            && self.ops.len() == v.nops as usize
            && v.operands().eq(self.ops.iter().copied())
            && match (self.data, &v.x) {
                (KeyData::None, _) => true,
                (KeyData::Bits(a), X::Bits(b)) => a == *b,
                (KeyData::Wide(a), X::Wide(b)) => *a == **b,
                (KeyData::Bytes(a), X::Data(b)) => *a == **b,
                (KeyData::Ty(a), X::Ty(b)) => a == *b,
                (KeyData::InRange(a, b, c), X::InRange(x, y, z)) => (a, b, c) == (*x, *y, *z),
                (KeyData::Mask(a), X::Mask(b)) => *a == **b,
                _ => false,
            }
    }
    /// The constant with that content.
    pub fn get(&self) -> V {
        let mut c = self.ty.ctx;
        let hash = self.hash();
        if let Some(v) = c.consts.find(hash, |v| self.is(v)) {
            return v;
        }
        let mut v = c.new_value(self.kind, self.ty);
        v.op = self.op;
        v.flags = self.flags;
        v.num = hash;
        v.x = match self.data {
            KeyData::None => X::None,
            KeyData::Bits(b) => X::Bits(b),
            KeyData::Wide(b) => X::Wide(b.into()),
            KeyData::Bytes(b) => X::Data(b.into()),
            KeyData::Ty(t) => X::Ty(t),
            KeyData::InRange(t, a, b) => X::InRange(t, a, b),
            KeyData::Mask(m) => X::Mask(m.into()),
        };
        v.init_ops(self.ops);
        c.consts.insert(v);
        v
    }
    fn of<'a>(v: &'a Value, ops: &'a [V]) -> Key<'a> {
        let data = match &v.x {
            X::Bits(b) => KeyData::Bits(*b),
            X::Wide(b) => KeyData::Wide(b),
            X::Data(b) => KeyData::Bytes(b),
            X::Ty(t) => KeyData::Ty(*t),
            X::InRange(t, a, b) => KeyData::InRange(*t, *a, *b),
            X::Mask(m) => KeyData::Mask(m),
            _ => KeyData::None,
        };
        Key { kind: v.kind, op: v.op, flags: v.flags & !fl::IN_METADATA, ty: v.ty, ops, data }
    }
}

fn key(kind: u8, ty: T, ops: &[V], data: KeyData) -> V {
    Key { kind, op: 0, flags: 0, ty, ops, data }.get()
}

/// Changes an operand of an interned constant: it keeps its address unless another one with the new content exists.
pub fn change_operand(mut c: V, i: u32, new: V) {
    let mut ops: Vec<V> = c.operands().collect();
    let old = ops[i as usize];
    ops.iter_mut().filter(|o| **o == old).for_each(|o| *o = new);
    let mut ctx = c.ctx();
    ctx.consts.remove(c);
    let k = Key::of(&c, &ops);
    let hash = k.hash();
    if let Some(same) = ctx.consts.find(hash, |v| k.is(v)) {
        c.replace_all_uses(same);
        c.free();
        return;
    }
    for (n, &o) in ops.iter().enumerate() {
        c.use_at(n as u32).set(o);
    }
    c.num = hash;
    ctx.consts.insert(c);
}

/// Frees the constants that use a global about to go. What still uses them reads poison.
pub fn drop_users(g: V) {
    while let Some(u) = g.uses().find(|u| u.user.is_interned()) {
        let c = u.user;
        drop_users(c);
        let p = poison(c.ty);
        c.replace_all_uses(p);
        c.ctx().consts.remove(c);
        c.free();
    }
}

pub fn sem(t: T) -> Option<Sem> {
    Some(match t.kind {
        tk::HALF => big::HALF,
        tk::BFLOAT => big::BFLOAT,
        tk::FLOAT => big::SINGLE,
        tk::DOUBLE => big::DOUBLE,
        tk::F80 => big::X87,
        tk::F128 => big::QUAD,
        _ => return None,
    })
}

pub fn mask(v: u64, bits: u32) -> u64 {
    if bits >= 64 { v } else { v & ((1 << bits) - 1) }
}

/// An integer (or byte) constant of a type of 64 bits or less, or its splat.
pub fn int(ty: T, v: u64) -> V {
    if ty.is_vec() {
        return splat(ty, int(ty.subs[0], v));
    }
    let bits = ty.n as u32;
    if bits > 64 {
        return int_wide(ty, &big::fit(vec![v], bits));
    }
    let v = mask(v, bits);
    let mut c = ty.ctx;
    if let Some(&k) = c.ints.get(&(ty, v)) {
        return k;
    }
    let mut k = c.new_value(if ty.kind == tk::BYTE { vk::BYTE } else { vk::INT }, ty);
    k.x = X::Bits(v);
    c.ints.insert((ty, v), k);
    k
}
pub fn int_wide(ty: T, w: &[u64]) -> V {
    let bits = ty.n as u32;
    if ty.is_vec() {
        return splat(ty, int_wide(ty.subs[0], w));
    }
    if bits <= 64 {
        return int(ty, w.first().copied().unwrap_or(0));
    }
    let w = big::fit(w.to_vec(), bits);
    key(if ty.kind == tk::BYTE { vk::BYTE } else { vk::INT }, ty, &[], KeyData::Wide(&w))
}
/// Sign-extends a 64-bit value to the type.
pub fn sint(ty: T, v: i64) -> V {
    let s = ty.scalar();
    if s.n <= 64 {
        return int(ty, v as u64);
    }
    let w = big::extend(&[v as u64], 64, s.n as u32, true);
    if ty.is_vec() { splat(ty, int_wide(s, &w)) } else { int_wide(ty, &w) }
}
/// The words of an integer or float constant.
pub fn wide(v: V) -> Vec<u64> {
    match &v.x {
        X::Bits(b) => vec![*b],
        X::Wide(w) => w.to_vec(),
        _ => vec![0; big::words(v.ty.bits())],
    }
}
pub fn fp(ty: T, bits: u128) -> V {
    if ty.is_vec() {
        return splat(ty, fp(ty.subs[0], bits));
    }
    if ty.bits() <= 64 {
        return key(vk::FP, ty, &[], KeyData::Bits(bits as u64));
    }
    key(vk::FP, ty, &[], KeyData::Wide(&[bits as u64, (bits >> 64) as u64]))
}
pub fn fp_bits(v: V) -> u128 {
    match &v.x {
        X::Bits(b) => *b as u128,
        X::Wide(w) => w[0] as u128 | (w[1] as u128) << 64,
        _ => 0,
    }
}
/// A double rounded to the type.
pub fn real(ty: T, d: f64) -> V {
    let s = ty.scalar();
    match sem(s) {
        Some(m) => fp(ty, m.from_f64(d)),
        // ppc_fp128: the high double, then zero.
        None => fp(ty, d.to_bits() as u128),
    }
}
pub fn undef(ty: T) -> V {
    key(vk::UNDEF, ty, &[], KeyData::None)
}
pub fn poison(ty: T) -> V {
    key(vk::POISON, ty, &[], KeyData::None)
}
pub fn null(ty: T) -> V {
    match ty.kind {
        tk::INT | tk::BYTE => int(ty, 0),
        tk::PTR => key(vk::NULL, ty, &[], KeyData::None),
        tk::TOKEN => key(vk::TOKEN_NONE, ty, &[], KeyData::None),
        tk::TARGET => key(vk::TARGET_NONE, ty, &[], KeyData::None),
        _ if ty.is_float() => fp(ty, 0),
        _ => key(vk::ZERO, ty, &[], KeyData::None),
    }
}
pub fn all_ones(ty: T) -> V {
    let s = ty.scalar();
    if s.is_float() {
        return fp(ty, if s.bits() >= 128 { u128::MAX } else { (1 << s.bits()) - 1 });
    }
    let v = int_wide(s, &vec![u64::MAX; big::words(s.n as u32)]);
    if ty.is_vec() { splat(ty, v) } else { v }
}

pub fn is_undef(v: V) -> bool {
    matches!(v.kind, vk::UNDEF | vk::POISON)
}
/// All bits zero (not -0.0).
pub fn is_null(v: V) -> bool {
    match v.kind {
        vk::ZERO | vk::NULL | vk::TOKEN_NONE | vk::TARGET_NONE => true,
        vk::INT | vk::BYTE | vk::FP => match &v.x {
            X::Bits(b) => *b == 0,
            X::Wide(w) => w.iter().all(|w| *w == 0),
            _ => true,
        },
        _ => false,
    }
}
pub fn is_all_ones(v: V) -> bool {
    v.is_const() && !v.ty.is_agg() && (v.ty.scalar().is_int()) && v == all_ones(v.ty)
}

/// Bytes of an element that a packed constant can hold, 0 when it cannot.
fn packed_size(t: T) -> usize {
    match t.kind {
        tk::INT | tk::BYTE if matches!(t.n, 8 | 16 | 32 | 64) => t.n as usize / 8,
        tk::HALF | tk::BFLOAT => 2,
        tk::FLOAT => 4,
        tk::DOUBLE => 8,
        _ => 0,
    }
}
/// Zero, undef and poison of every element become one constant for the whole; plain numbers are packed.
fn uniform(ty: T, vals: &[V], pack: u8) -> Option<V> {
    let first = *vals.first()?;
    let same = vals.iter().all(|&v| v == first);
    if same && first.kind == vk::POISON {
        return Some(poison(ty));
    }
    if same && first.kind == vk::UNDEF {
        return Some(undef(ty));
    }
    if same && is_null(first) {
        return Some(null(ty));
    }
    let size = packed_size(first.ty);
    if size != 0 && vals.iter().all(|v| matches!(v.kind, vk::INT | vk::FP | vk::BYTE)) {
        let mut b = Vec::with_capacity(size * vals.len());
        vals.iter().for_each(|v| b.extend_from_slice(&v.bits().to_le_bytes()[..size]));
        return Some(key(pack, ty, &[], KeyData::Bytes(&b)));
    }
    None
}
pub fn array(elem: T, vals: &[V]) -> V {
    let ty = elem.ctx.array(elem, vals.len() as u64);
    if vals.is_empty() {
        return null(ty);
    }
    uniform(ty, vals, vk::DATA_ARRAY).unwrap_or_else(|| key(vk::ARRAY, ty, vals, KeyData::None))
}
pub fn vector(vals: &[V]) -> V {
    let ty = vals[0].ctx().vec(vals[0].ty, vals.len() as u32);
    uniform(ty, vals, vk::DATA_VECTOR).unwrap_or_else(|| key(vk::VECTOR, ty, vals, KeyData::None))
}
pub fn strukt(ty: T, vals: &[V]) -> V {
    if vals.iter().all(|&v| is_null(v)) {
        return null(ty);
    }
    if vals.iter().all(|v| v.kind == vk::POISON) {
        return poison(ty);
    }
    if vals.iter().all(|v| v.kind == vk::UNDEF) {
        return undef(ty);
    }
    key(vk::STRUCT, ty, vals, KeyData::None)
}
/// An array of plain numbers from their bytes.
pub fn data(elem: T, bytes: &[u8]) -> V {
    let ty = elem.ctx.array(elem, (bytes.len() / packed_size(elem).max(1)) as u64);
    if bytes.iter().all(|&b| b == 0) {
        return null(ty);
    }
    key(vk::DATA_ARRAY, ty, &[], KeyData::Bytes(bytes))
}
pub fn string(c: C, s: &[u8], nul: bool) -> V {
    let mut b = s.to_vec();
    if nul {
        b.push(0);
    }
    data(c.int(8), &b)
}
pub fn splat(ty: T, v: V) -> V {
    if ty.kind == tk::SVEC {
        if is_null(v) {
            return null(ty);
        }
        if v.kind == vk::POISON {
            return poison(ty);
        }
        if v.kind == vk::UNDEF {
            return undef(ty);
        }
        // shufflevector (insertelement poison, v, 0), poison, zeroinitializer
        let one = key_expr(op::INSERTELT, ty, &[poison(ty), v, int(ty.ctx.int(64), 0)], 0, KeyData::None);
        let zeros = vec![0i32; ty.n as usize];
        return key_expr(op::SHUFFLE, ty, &[one, poison(ty)], 0, KeyData::Mask(&zeros));
    }
    vector(&vec![v; ty.n as usize])
}
pub fn key_expr(op: u8, ty: T, ops: &[V], flags: u32, data: KeyData) -> V {
    Key { kind: vk::EXPR, op, flags, ty, ops, data }.get()
}
/// The aggregate made of these fields: a struct, an array or a vector.
pub fn aggregate(ty: T, vals: &[V]) -> V {
    match ty.kind {
        tk::STRUCT => strukt(ty, vals),
        tk::ARRAY => array(ty.subs[0], vals),
        _ => vector(vals),
    }
}
/// Field `i` of a constant aggregate or vector, when it can be told.
pub fn element(v: V, i: u64) -> Option<V> {
    let t = v.ty;
    if t.kind == tk::SVEC {
        return match v.kind {
            vk::ZERO => Some(null(t.subs[0])),
            vk::UNDEF => Some(undef(t.subs[0])),
            vk::POISON => Some(poison(t.subs[0])),
            _ => None,
        };
    }
    if !(t.is_agg() || t.is_vec()) || i >= t.nfields() {
        return None;
    }
    let f = t.field(i);
    match v.kind {
        vk::ZERO => Some(null(f)),
        vk::UNDEF => Some(undef(f)),
        vk::POISON => Some(poison(f)),
        vk::ARRAY | vk::STRUCT | vk::VECTOR => Some(v.operand(i as u32)),
        vk::DATA_ARRAY | vk::DATA_VECTOR => {
            let X::Data(d) = &v.x else { return None };
            let n = packed_size(f);
            let mut w = [0; 8];
            w[..n].copy_from_slice(&d[i as usize * n..][..n]);
            let w = u64::from_le_bytes(w);
            Some(if f.is_float() { fp(f, w as u128) } else { int(f, w) })
        }
        _ => None,
    }
}
/// The value every element of a fixed vector has.
pub fn splat_value(v: V) -> Option<V> {
    if !v.ty.is_vec() || !v.is_const() || v.kind == vk::EXPR {
        return None;
    }
    let first = element(v, 0)?;
    if matches!(v.kind, vk::ZERO | vk::UNDEF | vk::POISON) {
        return Some(first);
    }
    (1..v.ty.n).all(|i| element(v, i) == Some(first)).then_some(first)
}
/// The same constant on other operands, simplified again.
pub fn rebuild(v: V, ops: &[V]) -> V {
    if v.kind == vk::EXPR {
        return Key::of(&v, ops).get();
    }
    match v.kind {
        vk::ARRAY | vk::STRUCT | vk::VECTOR => aggregate(v.ty, ops),
        _ => Key::of(&v, ops).get(),
    }
}
/// Address of a block, for an indirectbr.
pub fn block_address(f: V, b: V) -> V {
    key(vk::BLOCKADDR, f.ty, &[f, b], KeyData::None)
}
