//! Checksums made bit by bit. Shifts, exclusive ors and choices on one bit are linear over GF(2): each bit of the result is the exclusive or of
//! some bits of what goes in. So what eight steps do to a byte is one read in a table of 256:
//! `crc = crc >> 1 ^ (crc & 1 ? POLY : 0)`, eight times, is `crc >> 8 ^ table[crc & 255]`.
use crate::{Pending, fwd::Fwd, simplify::emit};
use std::collections::HashMap;
use zeus_ir::*;

/// Linear operations in a row that make a value worth a look: about four steps of a checksum.
const LONG: u16 = 16;
/// The same for reversed bits: three exchanges of neighbours, each a shift, a mask and an `or`.
const MIRROR: u16 = 9;
/// Instructions a table must save.
const WORTH: usize = 24;
/// Instructions looked at behind one value, values looked at in a function.
const CONE: usize = 512;
const ROOTS: usize = 16;

/// The exclusive or of some bits of the inputs, and of a constant.
#[derive(Copy, Clone, Default, PartialEq, Eq)]
struct Bit {
    of: u128,
    one: bool,
}

impl Bit {
    fn plus(self, o: Bit) -> Bit {
        Bit { of: self.of ^ o.of, one: self.one ^ o.one }
    }
    fn known(self) -> Option<bool> {
        (self.of == 0).then_some(self.one)
    }
}

/// A value that goes in: its bits are numbered from `base`.
struct Input {
    v: Val,
    base: u32,
}

/// How to compute a value from its inputs.
#[derive(Default)]
struct Plan {
    /// (input, shift to the left, bits of the input that are only moved)
    moved: Vec<(Val, i32, u64)>,
    /// (input, first bit, bits from there that choose the entry)
    index: Vec<(Val, u32, u64)>,
    /// What each bit of the index does to the result.
    does: [u64; 8],
    constant: u64,
}

#[derive(Default)]
pub struct Linear {
    /// By value: how many linear operations in a row lead to it.
    depth: Vec<u16>,
    fwd: Fwd,
}

fn narrow(f: &Func, v: Val) -> bool {
    let t = f.ty(v);
    t.is_int() && !t.is_vec() && t.bits() <= 64
}

/// Could this be linear? The values decide, in [`Look::compute`].
fn may_be_linear(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    use Op::*;
    let konst = |v: Val| f.op(v) == IConst;
    narrow(f, v)
        && match i.op {
            Xor => true,
            And | Or => konst(i.vb()) || konst(i.va()) || i.flags.has(Fl::DISJOINT),
            Shl | LShr | AShr | Mul => konst(i.vb()),
            Sub => f.as_iconst(i.va()) == Some(0),
            ZExt | SExt | Trunc | ICmp => narrow(f, i.va()),
            Select => true,
            Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::Bswap => true,
                Intrinsic::Fshl | Intrinsic::Fshr => konst(f.args(v)[2]),
                _ => false,
            },
            _ => false,
        }
}

impl Linear {
    /// True if something changed: what is not used any more stays.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, tables: &mut Vec<Pending>) -> bool {
        self.depth.clear();
        self.depth.resize(f.insts.len(), 0);
        let mut deepest = 0;
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if may_be_linear(f, v) {
                    let mut d = 0;
                    f.each_operand(v, |o| d = d.max(self.depth[o.ix()]));
                    self.depth[v.ix()] = d.saturating_add(1);
                    deepest = deepest.max(d);
                }
            }
        }
        let mirrors = deepest + 1 >= MIRROR && self.reversals(ctx, f);
        if deepest < LONG {
            return mirrors;
        }
        // Where such rows end.
        let mut roots: Vec<Val> = Vec::new();
        for &b in &f.layout {
            for v in f.block_insts(b) {
                if self.depth[v.ix()] == 0 {
                    f.each_operand(v, |o| {
                        if self.depth[o.ix()] >= LONG && !roots.contains(&o) && roots.len() < ROOTS {
                            roots.push(o);
                        }
                    });
                }
            }
        }
        let mut made: Vec<Val> = Vec::new();
        let before = made.len();
        for root in roots {
            // From what goes in to the end, a table at a time.
            for _ in 0..16 {
                let root = self.fwd.get(root);
                if made.contains(&root) {
                    break;
                }
                let Some((v, plan)) = self.find(f, root, &made) else { break };
                let at = f.next(v);
                let new = plan.write(ctx, f, v, at, tables);
                made.push(new);
                self.depth.resize(f.insts.len(), 0);
                // Already what the bits say: `emit` found it again.
                if new != v {
                    self.fwd.set(v, new);
                    self.fwd.apply(f);
                }
            }
        }
        self.fwd.reset();
        mirrors || made.len() > before
    }

    /// The bits of a number in the other order, however it was written: bswap and three exchanges, that `BitReverse` stands for.
    fn reversals(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        let mut roots: Vec<Val> = Vec::new();
        for &b in &f.layout {
            for v in f.block_insts(b) {
                let d = self.depth[v.ix()];
                // The end of the row: nobody goes on from there with another `or`.
                let long = (MIRROR..LONG * 4).contains(&d) && f.op(v) == Op::Or && matches!(f.ty(v).bits(), 16 | 32 | 64);
                if f.op(v) == Op::Or {
                    f.each_operand(v, |o| roots.retain(|&r| r != o));
                }
                if long && roots.len() < ROOTS {
                    roots.push(v);
                }
            }
        }
        let mut any = false;
        for v in roots {
            let Some(x) = self.reversed(f, v) else { continue };
            let args = f.add_extra_vals(&[x]);
            let at = f.next(v);
            let new = emit(ctx, f, at, Inst { sub: Intrinsic::BitReverse as u16, ..Inst::new(Op::Intrin, f.ty(v), args, 1, 0) });
            self.depth.resize(f.insts.len(), 0);
            self.fwd.reset();
            self.fwd.set(v, new);
            self.fwd.apply(f);
            any = true;
        }
        self.fwd.reset();
        any
    }
    /// The value whose bits `v` has in the other order.
    fn reversed(&self, f: &Func, v: Val) -> Option<Val> {
        let mut look = Look { f, depth: &self.depth, made: &[], order: Vec::new(), place: HashMap::new(), bits: Vec::new(), inputs: Vec::new(), next: 0 };
        look.collect(v)?;
        if look.order.len() > 128 {
            return None;
        }
        for k in 0..look.order.len() {
            let b = look.compute(look.order[k])?;
            look.bits.push(b);
        }
        let bits = look.bits.last()?;
        let [i] = &look.inputs[..] else { return None };
        let n = bits.len() as u32;
        let ok = f.ty(i.v) == f.ty(v) && (0..n).all(|k| bits[k as usize] == Bit { of: 1 << (i.base + n - 1 - k), one: false });
        ok.then_some(i.v)
    }

    /// The last value on the way to `root` that one table can give, if it saves enough.
    fn find(&self, f: &Func, root: Val, made: &[Val]) -> Option<(Val, Plan)> {
        let mut look = Look { f, depth: &self.depth, made, order: Vec::new(), place: HashMap::new(), bits: Vec::new(), inputs: Vec::new(), next: 0 };
        look.collect(root)?;
        let mut plans: Vec<Option<Plan>> = Vec::with_capacity(look.order.len());
        for k in 0..look.order.len() {
            let v = look.order[k];
            let bits = look.compute(v)?;
            let plan = look.plan(&bits);
            look.bits.push(bits);
            let stop = plan.is_none();
            plans.push(plan);
            if stop {
                // All that comes from further back must go through the value the table gives.
                let cut = (0..k).rev().filter(|&c| self.depth[look.order[c].ix()] >= LONG).take(64).find(|&c| look.only_way(v, c))?;
                return look.saves(cut).then(|| (look.order[cut], plans[cut].take().unwrap()));
            }
        }
        let last = plans.len() - 1;
        look.saves(last).then(|| (root, plans[last].take().unwrap()))
    }
}

/// What leads to one value.
struct Look<'a> {
    f: &'a Func,
    depth: &'a [u16],
    made: &'a [Val],
    /// Operands first.
    order: Vec<Val>,
    place: HashMap<Val, usize>,
    bits: Vec<Vec<Bit>>,
    inputs: Vec<Input>,
    /// First free number for the bits of an input.
    next: u32,
}

impl Look<'_> {
    fn inside(&self, v: Val) -> bool {
        self.depth.get(v.ix()).is_some_and(|&d| d > 0) && !self.made.contains(&v)
    }
    fn collect(&mut self, root: Val) -> Option<()> {
        if !self.inside(root) {
            return None;
        }
        let mut stack = vec![(root, false)];
        while let Some((v, ready)) = stack.pop() {
            if self.place.contains_key(&v) {
                continue;
            }
            if ready {
                self.place.insert(v, self.order.len());
                self.order.push(v);
                continue;
            }
            if self.order.len() + stack.len() > 4 * CONE || self.order.len() > CONE {
                return None;
            }
            stack.push((v, true));
            self.f.each_operand(v, |o| {
                if self.inside(o) && !self.place.contains_key(&o) {
                    stack.push((o, false));
                }
            });
        }
        Some(())
    }
    /// The bits of an operand.
    fn operand(&mut self, v: Val) -> Option<Vec<Bit>> {
        if let Some(&k) = self.place.get(&v) {
            return self.bits.get(k).cloned();
        }
        let n = self.f.ty(v).bits();
        if let Some(k) = self.f.as_iconst(v) {
            return Some((0..n).map(|i| Bit { of: 0, one: k >> i & 1 != 0 }).collect());
        }
        self.input(v)
    }
    fn input(&mut self, v: Val) -> Option<Vec<Bit>> {
        let n = self.f.ty(v).bits();
        let base = match self.inputs.iter().find(|i| i.v == v) {
            Some(i) => i.base,
            None => {
                if self.next + n > 128 || self.f.op(v).is_const() {
                    return None;
                }
                self.inputs.push(Input { v, base: self.next });
                self.next += n;
                self.next - n
            }
        };
        Some((base..base + n).map(|i| Bit { of: 1 << i, one: false }).collect())
    }
    /// The bits of a value of `order`, whose operands are done. What turns out not to be linear is an input like another.
    fn compute(&mut self, v: Val) -> Option<Vec<Bit>> {
        match self.linear(v) {
            Some(b) => Some(b),
            None => self.input(v),
        }
    }
    fn linear(&mut self, v: Val) -> Option<Vec<Bit>> {
        let i = *self.f.inst(v);
        let n = i.ty.bits() as usize;
        let zero = Bit::default();
        use Op::*;
        if i.op == Intrin {
            let args = self.f.args(v).to_vec();
            let a = self.operand(args[0])?;
            if i.sub == Intrinsic::Bswap as u16 {
                return Some((0..n).map(|k| a[n - 8 - k / 8 * 8 + k % 8]).collect());
            }
            // The high (left) or the low (right) half of a:b, moved.
            let b = self.operand(args[1])?;
            let s = self.f.as_iconst(args[2])? as usize % n;
            let s = if i.sub == Intrinsic::Fshl as u16 { n - s } else { s };
            return Some((0..n).map(|k| if k + s < n { b[k + s] } else { a[k + s - n] }).collect());
        }
        let a = self.operand(i.va())?;
        // Only its lowest bit is not a known zero.
        let single = |a: &[Bit]| a[1..].iter().all(|&b| b == zero);
        Some(match i.op {
            Xor => a.iter().zip(self.operand(i.vb())?).map(|(x, y)| x.plus(y)).collect(),
            And | Or => {
                let keep = i.op == And;
                let mut out = Vec::with_capacity(n);
                for (x, y) in a.into_iter().zip(self.operand(i.vb())?) {
                    out.push(match (x.known(), y.known()) {
                        (Some(k), _) => if k == keep { y } else { x },
                        (_, Some(k)) => if k == keep { x } else { y },
                        _ if !keep && i.flags.has(Fl::DISJOINT) => x.plus(y),
                        _ if x == y => x,
                        _ => return None,
                    });
                }
                out
            }
            Shl | LShr | AShr => {
                let s = self.f.as_iconst(i.vb())? as usize;
                if s >= n {
                    return None;
                }
                let top = if i.op == AShr { a[n - 1] } else { zero };
                match i.op {
                    Shl => (0..n).map(|k| if k < s { zero } else { a[k - s] }).collect(),
                    _ => (0..n).map(|k| if k + s < n { a[k + s] } else { top }).collect(),
                }
            }
            // One bit times a constant, or spread over the whole value.
            Mul if single(&a) => {
                let k = self.f.as_iconst(i.vb())?;
                (0..n).map(|b| if k >> b & 1 != 0 { a[0] } else { zero }).collect()
            }
            Sub => {
                let b = self.operand(i.vb())?;
                if !single(&b) {
                    return None;
                }
                vec![b[0]; n]
            }
            ZExt => (0..n).map(|k| a.get(k).copied().unwrap_or(zero)).collect(),
            SExt => (0..n).map(|k| a.get(k).copied().unwrap_or(a[a.len() - 1])).collect(),
            Trunc => a[..n].to_vec(),
            ICmp => {
                let b = self.operand(i.vb())?;
                match i.ipred() {
                    p @ (IPred::Eq | IPred::Ne) => {
                        // They differ by one bit at most.
                        let mut differ = a.iter().zip(&b).map(|(x, y)| x.plus(*y)).filter(|&d| d != zero);
                        let d = differ.next().unwrap_or(zero);
                        if differ.next().is_some() {
                            return None;
                        }
                        vec![Bit { one: d.one ^ (p == IPred::Eq), ..d }]
                    }
                    IPred::Slt if b.iter().all(|&x| x == zero) => vec![a[a.len() - 1]],
                    IPred::Sgt if b.iter().all(|x| x.known() == Some(true)) => {
                        let s = a[a.len() - 1];
                        vec![Bit { one: !s.one, ..s }]
                    }
                    _ => return None,
                }
            }
            Select => {
                let (x, y) = (self.operand(i.vb())?, self.operand(i.vc())?);
                let c = a[0];
                let mut out = Vec::with_capacity(n);
                for (x, y) in x.into_iter().zip(y) {
                    out.push(match (x.plus(y).known(), c.known()) {
                        (Some(false), _) | (_, Some(false)) => y,
                        (_, Some(true)) => x,
                        (Some(true), _) => y.plus(c),
                        _ => return None,
                    });
                }
                out
            }
            _ => return None,
        })
    }

    /// Bits that only move, and one table for the others. `None` when that is not enough.
    fn plan(&self, bits: &[Bit]) -> Option<Plan> {
        let mut p = Plan::default();
        let mut set = 0u8;
        for (k, b) in bits.iter().enumerate() {
            p.constant |= (b.one as u64) << k;
        }
        for (n, i) in self.inputs.iter().enumerate() {
            let end = self.inputs.get(n + 1).map_or(self.next, |j| j.base);
            let mut cols = [0u64; 64];
            let cols = &mut cols[..(end - i.base) as usize];
            let mut used = 0u64;
            for (k, b) in bits.iter().enumerate() {
                let mut mine = b.of >> i.base & (u128::MAX >> (128 - cols.len()));
                used |= mine as u64;
                while mine != 0 {
                    cols[mine.trailing_zeros() as usize] |= 1 << k;
                    mine &= mine - 1;
                }
            }
            if used == 0 {
                continue;
            }
            // The shift most of the bits that are only moved agree on.
            let shift = |b: usize| cols[b].trailing_zeros() as i32 - b as i32;
            let single = |b: usize| cols[b].count_ones() == 1;
            let with = |s: i32| (0..cols.len()).filter(|&b| single(b) && shift(b) == s).fold(0u64, |m, b| m | 1 << b);
            let best = (0..cols.len()).filter(|&b| single(b)).map(|b| with(shift(b))).max_by_key(|m| m.count_ones()).unwrap_or(0);
            let span = |m: u64| if m == 0 { 0 } else { 64 - m.leading_zeros() - m.trailing_zeros() };
            // One or two bits of a table can look like a move by chance.
            let moved = if used != best && best.count_ones() < 3 && span(used) <= 8 { 0 } else { best };
            if moved != 0 {
                p.moved.push((i.v, shift(moved.trailing_zeros() as usize), moved));
            }
            let rest = used & !moved;
            if rest == 0 {
                continue;
            }
            if span(rest) > 8 {
                return None;
            }
            let lo = rest.trailing_zeros();
            for b in 0..8 {
                if rest >> lo >> b & 1 != 0 {
                    let c = cols[(lo + b) as usize];
                    if set >> b & 1 != 0 && p.does[b as usize] != c {
                        return None;
                    }
                    set |= 1 << b;
                    p.does[b as usize] = c;
                }
            }
            p.index.push((i.v, lo, rest >> lo));
        }
        Some(p)
    }

    /// Does `v` only depend on what comes before `cut` through it, but for a few operations?
    fn only_way(&self, v: Val, cut: usize) -> bool {
        let mut seen = vec![v];
        let mut k = 0;
        while k < seen.len() {
            let mut ok = true;
            self.f.each_operand(seen[k], |o| {
                if let Some(&at) = self.place.get(&o)
                    && at != cut
                    && !seen.contains(&o)
                {
                    ok &= self.depth[o.ix()] < 4 || at > cut;
                    seen.push(o);
                }
            });
            if !ok || seen.len() > 64 {
                return false;
            }
            k += 1;
        }
        true
    }
    /// Does enough go away with the value at `k`?
    fn saves(&self, k: usize) -> bool {
        let mut left = self.f.use_counts();
        left[self.order[k].ix()] = 0;
        let mut gone = 0;
        for &v in self.order[..=k].iter().rev() {
            if left[v.ix()] == 0 {
                gone += 1;
                self.f.each_operand(v, |o| left[o.ix()] = left[o.ix()].saturating_sub(1));
            }
        }
        gone >= WORTH
    }
}

impl Plan {
    /// Writes it before `at`, in place of `v`.
    fn write(self, ctx: &Ctx, f: &mut Func, v: Val, at: Val, tables: &mut Vec<Pending>) -> Val {
        let ty = f.ty(v);
        let mut sum = Val::NONE;
        let mut add = |f: &mut Func, x: Val| sum = if sum.is_none() { x } else { emit(ctx, f, at, Inst::bin(Op::Xor, ty, sum, x)) };
        let resize = |f: &mut Func, x: Val, to: Ty| {
            let (a, b) = (f.ty(x).bits(), to.bits());
            match a.cmp(&b) {
                std::cmp::Ordering::Equal => x,
                std::cmp::Ordering::Less => emit(ctx, f, at, Inst::un(Op::ZExt, to, x)),
                std::cmp::Ordering::Greater => emit(ctx, f, at, Inst::un(Op::Trunc, to, x)),
            }
        };
        let bin = |f: &mut Func, op: Op, x: Val, k: u64| {
            let t = f.ty(x);
            let k = f.iconst(t, k);
            emit(ctx, f, at, Inst::bin(op, t, x, k))
        };
        for &(x, by, mask) in &self.moved {
            let from = f.ty(x);
            let wide = if from.bits() > ty.bits() { from } else { ty };
            // What the shift would bring in besides the bits wanted.
            let all = u64::MAX >> (64 - from.bits());
            let lands = |m: u64| if by >= 0 { m << by } else { m >> -by } & (u64::MAX >> (64 - ty.bits()));
            let mut y = resize(f, x, wide);
            if lands(all & !mask) != 0 {
                y = bin(f, Op::And, y, mask);
            }
            if by != 0 {
                y = bin(f, if by > 0 { Op::Shl } else { Op::LShr }, y, by.unsigned_abs() as u64);
            }
            let y = resize(f, y, ty);
            add(f, y);
        }
        if self.index.is_empty() {
            let k = f.iconst(ty, self.constant);
            add(f, k);
            return sum;
        }
        let mut at_entry = Val::NONE;
        let whole = self.index.iter().all(|i| i.2 == 0xff);
        let small = if whole { Ty::I8 } else { Ty::I32 };
        for &(x, lo, mask) in &self.index {
            let y = if lo > 0 { bin(f, Op::LShr, x, lo as u64) } else { x };
            let mut y = resize(f, y, small);
            if !whole {
                y = bin(f, Op::And, y, mask);
            }
            at_entry = if at_entry.is_none() { y } else { emit(ctx, f, at, Inst::bin(Op::Xor, small, at_entry, y)) };
        }
        let bits = 8 - self.index.iter().fold(0u64, |m, i| m | i.2).leading_zeros().saturating_sub(56);
        let bytes = (ty.bits() as usize).div_ceil(8).next_power_of_two();
        let mut t = Pending { bytes: Vec::with_capacity(bytes << bits), addresses: Vec::new(), align: bytes.trailing_zeros() as u8 };
        for n in 0..1u32 << bits {
            let w = (0..8).filter(|b| n >> b & 1 != 0).fold(self.constant, |w, b| w ^ self.does[b]);
            t.bytes.extend_from_slice(&w.to_le_bytes()[..bytes]);
        }
        let known = tables.iter().position(|o| *o == t).unwrap_or(tables.len());
        if known == tables.len() {
            tables.push(t);
        }
        let s = f.sym_addr(Sym(crate::PENDING | known as u32), 0);
        let n = resize(f, at_entry, Ty::I64);
        let p = emit(ctx, f, at, Inst::gep(s, n, bytes as u16, 0).with(Fl::INBOUNDS));
        let l = Inst::load(Ty::int(8 * bytes as u32), p, Mem::plain(bytes.trailing_zeros() as u8)).with(Fl::INVARIANT);
        let l = f.insert_before(at, l);
        let l = resize(f, l, ty);
        add(f, l);
        sum
    }
}
