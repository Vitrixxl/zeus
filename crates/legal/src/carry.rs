//! Carries written by hand: `s = x + y; r = s + c; next = (s < x) | (r < s)` with c 0 or 1, and the same with borrows (every bignum, `carrying_add` of Rust,
//! `__builtin_addcll`). One addition with a carry in and a carry out says it all.
use crate::Lg;
use zeus_ir::*;

/// x + y, or x - y, and where it overflows.
type Sum = (Val, Val, Val);

/// Is there something for `Lg::by_hand` in the function?
pub fn any(f: &Func) -> bool {
    f.layout.iter().any(|&b| f.block_insts(b).any(|v| both(f, v).is_some()))
}

/// `v` says that one of two things overflowed.
fn both(f: &Func, v: Val) -> Option<(Val, Val)> {
    let i = f.inst(v);
    if !matches!(i.op, Op::Or | Op::Add | Op::Xor) || !i.ty.is_int() {
        return None;
    }
    let bit = |mut x: Val| {
        if i.ty != Ty::I1 {
            let k = f.inst(x);
            if k.op != Op::ZExt || f.ty(k.va()) != Ty::I1 {
                return None;
            }
            x = k.va();
        }
        let k = f.inst(x);
        let ok = k.op == Op::ICmp && matches!(k.ipred(), IPred::Ult | IPred::Ugt) || k.op == Op::ExtractValue && k.b == 1 && f.op(k.va()) == Op::Intrin;
        ok.then_some(x)
    };
    Some((bit(i.va())?, bit(i.vb())?))
}

/// The sums whose overflow `c` says: s, x, y with s = x + y, or s = x - y.
fn sums(f: &Func, c: Val, sub: bool) -> Vec<Sum> {
    let i = f.inst(c);
    let mut out = Vec::new();
    if i.op == Op::ExtractValue {
        let r = i.va();
        if Intrinsic::from(f.inst(r).sub) == if sub { Intrinsic::USubO } else { Intrinsic::UAddO } {
            // The result has to be read by someone, near here.
            let mut s = f.next(r);
            for _ in 0..8 {
                if s.is_none() {
                    break;
                }
                let k = f.inst(s);
                if k.op == Op::ExtractValue && k.va() == r && k.b == 0 {
                    let a = f.args(r);
                    out.push((s, a[0], a[1]));
                }
                s = f.next(s);
            }
        }
        return out;
    }
    // a < b
    let (a, b) = if i.ipred() == IPred::Ult { (i.va(), i.vb()) } else { (i.vb(), i.va()) };
    if sub {
        // The difference itself is not named here: the caller looks for it.
        out.push((Val::NONE, a, b));
        return out;
    }
    let k = f.inst(a);
    if k.op == Op::Add && (k.va() == b || k.vb() == b) {
        out.push((a, k.va(), k.vb()));
    }
    out
}

impl Lg<'_> {
    /// Finds them all, before anything else is changed.
    pub fn by_hand(&mut self) {
        let mut found = Vec::new();
        for &b in &self.f.layout {
            found.extend(self.f.block_insts(b).filter(|&v| both(self.f, v).is_some()));
        }
        for v in found {
            let Some((p, q)) = both(self.f, v) else { continue };
            if !(self.one_sum(v, p, q, false) || self.one_sum(v, q, p, false) || self.one_sum(v, p, q, true)) {
                self.one_sum(v, q, p, true);
            }
        }
    }

    /// `v` = c1 | c2, where c1 is about s = x + y and c2 about r = s + w.
    fn one_sum(&mut self, v: Val, c1: Val, c2: Val, sub: bool) -> bool {
        for (r, a, b) in sums(self.f, c2, sub) {
            for (s, w) in [(a, b), (b, a)] {
                if sub && s == b {
                    continue;
                }
                for (t, x, y) in sums(self.f, c1, sub) {
                    if t.is_some() && t != s {
                        continue;
                    }
                    let ty = self.f.ty(s);
                    if !matches!(ty, Ty::I32 | Ty::I64) {
                        continue;
                    }
                    // Differences: the instructions that compute them.
                    let is_diff = |f: &Func, d: Val, x: Val, y: Val| {
                        let k = f.inst(d);
                        k.op == Op::Sub && k.va() == x && k.vb() == y
                    };
                    if t.is_none() && !is_diff(self.f, s, x, y) {
                        continue;
                    }
                    let r = if r.is_some() {
                        r
                    } else {
                        // s - w, in the block of its comparison; if nobody computes it, only the borrow is wanted.
                        self.f.block_insts(self.f.block_of(c2)).find(|&d| is_diff(self.f, d, s, w)).unwrap_or(Val::NONE)
                    };
                    // Which one is the carry?
                    let one = |l: &Self, x: Val| l.most(x, &mut Vec::new(), 8) <= 1;
                    let (x, y, c) = if one(self, w) {
                        (x, y, w)
                    } else if one(self, y) {
                        (x, w, y)
                    } else if !sub && one(self, x) {
                        (y, w, x)
                    } else {
                        continue;
                    };
                    self.merge(v, r, x, y, c, sub);
                    return true;
                }
            }
        }
        false
    }

    fn merge(&mut self, v: Val, r: Val, x: Val, y: Val, c: Val, sub: bool) {
        use Intrinsic::*;
        let ty = self.f.ty(x);
        // The first of the two in the code: r may come after v when only c2 is needed.
        let same = r.is_some() && self.f.block_of(r) == self.f.block_of(v);
        let mut at = if r.is_some() { r } else { v };
        if same {
            let mut k = self.f.next(v);
            while k.is_some() {
                if k == r {
                    at = v;
                }
                k = self.f.next(k);
            }
        }
        self.at = at;
        let k = match (sub, ty == Ty::I64) {
            (false, true) => X86Addcarry64,
            (false, false) => X86Addcarry32,
            (true, true) => X86Subborrow64,
            (true, false) => X86Subborrow32,
        };
        let pair = self.ctx.types.find(&TypeDef::Struct { fields: [Ty::I8, ty].into(), packed: false }).unwrap();
        let c = if self.f.op(c) == Op::ZExt && self.f.ty(self.f.inst(c).va()) == Ty::I1 {
            let b = self.f.inst(c).va();
            self.cast(Op::ZExt, b, Ty::I8)
        } else {
            self.cast(Op::Trunc, c, Ty::I8)
        };
        let sum = self.intrin(k, pair, &[c, x, y]);
        let out = self.field(Ty::I8, sum, 0);
        for o in [r, v].into_iter().filter(|o| o.is_some()) {
            let i = *self.f.inst(o);
            self.stale.extend([i.va(), i.vb()].iter().filter(|x| x.is_some()));
        }
        let to = self.f.ty(v);
        if r.is_some() {
            *self.f.inst_mut(r) = Inst::new(Op::ExtractValue, ty, sum.0, 1, 0);
        }
        *self.f.inst_mut(v) = if to == Ty::I8 { Inst::un(Op::Freeze, to, out) } else { Inst::un(if to == Ty::I1 { Op::Trunc } else { Op::ZExt }, to, out) };
    }

    /// Removes what nobody reads any more, from these on. (A load read twice does not go in the instruction that reads it.)
    pub fn sweep(&mut self) {
        let mut todo = std::mem::take(&mut self.stale);
        if todo.is_empty() {
            return;
        }
        let mut uses = self.f.use_counts();
        while let Some(v) = todo.pop() {
            let i = *self.f.inst(v);
            let pure = matches!(i.op, Op::Add | Op::Sub | Op::Mul | Op::Or | Op::Xor | Op::ICmp | Op::ZExt | Op::SExt | Op::Trunc | Op::ExtractValue | Op::Phi | Op::Gep)
                || i.op == Op::Load && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic
                || i.op == Op::Intrin
                    && matches!(
                        Intrinsic::from(i.sub),
                        Intrinsic::UAddO | Intrinsic::USubO | Intrinsic::X86Addcarry64 | Intrinsic::X86Subborrow64 | Intrinsic::X86Addcarry32 | Intrinsic::X86Subborrow32
                    );
            if !pure || uses[v.ix()] != 0 || self.f.block_of(v).is_none() {
                continue;
            }
            self.f.each_operand(v, |o| {
                uses[o.ix()] -= 1;
                todo.push(o);
            });
            self.drop_inst(v);
        }
    }
}
