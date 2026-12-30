//! `goto *table[op]` at the end of each piece of an interpreter. The pieces were joined: one jump, behind a phi of addresses that each piece has loaded. One phi of
//! numbers and one load right before the jump say the same: x64 jumps through the table in one instruction, its address stays in a register, and the number of
//! the operation, that few pieces read, is the register that chose the jump and not a value of its own to carry everywhere.
use crate::Lg;
use zeus_ir::*;

/// A table: address, size of an entry, displacement.
type Table = (Val, u16, i32);

pub fn any(f: &Func) -> bool {
    f.layout.iter().any(|&b| {
        let t = f.term(b);
        t.is_some() && f.op(t) == Op::IndirectBr && f.op(f.inst(t).va()) == Op::Phi
    })
}

impl Lg<'_> {
    pub fn gather_jumps(&mut self) {
        let jumps: Vec<Val> = self.f.layout.iter().map(|&b| self.f.term(b)).filter(|&t| t.is_some() && self.f.op(t) == Op::IndirectBr).collect();
        if jumps.is_empty() {
            return;
        }
        let uses = self.f.use_counts();
        let mut names: Vec<(Val, Val)> = Vec::new();
        for t in jumps {
            let (b, p) = (self.f.block_of(t), self.f.inst(t).va());
            if self.f.op(p) != Op::Phi || self.f.block_of(p) != b {
                continue;
            }
            let mut table = None;
            if !self.from_table(p, &uses, &mut table, 0) {
                continue;
            }
            let (base, scale, disp) = table.unwrap();
            let n = self.numbers(p, &mut names);
            self.at = t;
            let a = self.emit(Inst::gep(base, n, scale, disp));
            let load = self.loaded_like(p, a);
            self.f.inst_mut(t).a = load.0;
            self.stale.push(p);
        }
        if !names.is_empty() {
            for v in 0..self.f.insts.len() as u32 {
                let v = Val(v);
                if !self.f.block_of(v).is_none() {
                    self.f.map_operands(v, |o| names.iter().find(|n| n.0 == o).map_or(o, |n| n.1));
                }
            }
        }
    }

    /// Is `v` a load from one constant table, or a phi of such loads that nobody else reads?
    fn from_table(&self, v: Val, uses: &[u32], table: &mut Option<Table>, depth: u32) -> bool {
        let i = self.f.inst(v);
        if uses[v.ix()] != 1 || depth > 4 {
            return false;
        }
        match i.op {
            Op::Phi => self.f.phi_pairs(v).all(|(x, _)| self.from_table(x, uses, table, depth + 1)),
            Op::Load if i.ty == Ty::PTR && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic => {
                let a = self.f.inst(i.va());
                if a.op != Op::Gep || a.vb().is_none() || self.f.ty(a.vb()) != Ty::I64 {
                    return false;
                }
                let s = self.f.inst(a.va());
                // (Nothing can have changed it since.)
                let fixed = s.op == Op::SymAddr && s.sym_off() == 0 && matches!(self.ctx.sym(Sym(s.a)).kind, SymKind::Data { constant: true, .. });
                let t = (a.va(), a.sub, a.disp());
                fixed && *table.get_or_insert(t) == t
            }
            _ => false,
        }
    }
    /// The number of the entry that `v` was loaded from: for a phi, a phi of numbers. The other phis of its block that say the same are this one.
    fn numbers(&mut self, v: Val, names: &mut Vec<(Val, Val)>) -> Val {
        if self.f.op(v) == Op::Load {
            let a = self.f.inst(v).va();
            self.stale.push(v);
            return self.f.inst(a).vb();
        }
        let pairs: Vec<(Val, Block)> = self.f.phi_pairs(v).collect();
        let rows: Vec<(Val, Block)> = pairs.iter().map(|&(x, b)| (self.numbers(x, names), b)).collect();
        let b = self.f.block_of(v);
        let phi = self.f.phi(Ty::I64, &rows);
        let n = self.f.insert_before(self.f.first(b), phi);
        let root = |l: &Self, mut x: Val| {
            x = names.iter().find(|n| n.0 == x).map_or(x, |n| n.1);
            while matches!(l.f.op(x), Op::ZExt | Op::Trunc) && l.f.ty(l.f.inst(x).va()).is_int() {
                // (A cut loses nothing here: what is cut is one of our numbers, wider than what it stands for.)
                if l.f.op(x) == Op::Trunc && !names.iter().any(|n| n.1 == x) {
                    break;
                }
                x = l.f.inst(x).va();
            }
            x
        };
        let mut q = self.f.next(n);
        let mut same = Vec::new();
        while self.f.op(q) == Op::Phi {
            let ty = self.f.ty(q);
            if q != v
                && matches!(ty, Ty::I8 | Ty::I16 | Ty::I32 | Ty::I64)
                && rows.iter().all(|&(x, p)| self.f.phi_from(q, p).is_some_and(|y| y == x || root(self, y) == root(self, x)))
            {
                same.push((q, ty));
            }
            q = self.f.next(q);
        }
        self.at = self.f.first_non_phi(b);
        for (q, ty) in same {
            let x = self.cast(Op::Trunc, n, ty);
            names.push((q, x));
            self.stale.push(q);
        }
        n
    }
    /// A load as those that `v` is made of, from another address.
    fn loaded_like(&mut self, mut v: Val, a: Val) -> Val {
        while self.f.op(v) == Op::Phi {
            v = self.f.phi_pairs(v).next().unwrap().0;
        }
        let i = *self.f.inst(v);
        self.emit(Inst { a: a.0, ..i })
    }
}
