//! Sums of several terms, and exclusive ors: what is ready first is added first, what comes last is added last, `((k + x) + h) + rot(e)` and not
//! `((h + rot(e)) + x) + k`. The same number of operations; but what waits for the last term is only one of them, not three: in a hash each round waits for the
//! one before.
use zeus_ir::*;

/// Terms of a sum looked at.
const TERMS: usize = 16;
/// When what comes from the turn before is supposed to be there: after all that this turn can read by itself.
const LATE: u32 = 60;

#[derive(Default)]
pub struct Chains {
    /// By value: when it is ready, in cycles from the start of its block.
    ready: Vec<u32>,
    uses: Vec<u32>,
    /// The last instruction seen that uses it.
    user: Vec<Val>,
}

fn latency(i: &Inst) -> u32 {
    match i.op {
        Op::Load => 5,
        Op::Mul => 3,
        Op::UDiv | Op::SDiv | Op::URem | Op::SRem => 20,
        Op::ZExt | Op::Trunc | Op::BitCast | Op::Freeze | Op::PtrToInt | Op::IntToPtr | Op::Gep => 0,
        Op::Call | Op::Invoke | Op::Asm => LATE,
        op if op.is_float_bin() || op.is_cast() => 4,
        _ => 1,
    }
}

impl Chains {
    /// True if something changed. The sums nothing uses any more are left to the next cleaning.
    pub fn run(&mut self, f: &mut Func) -> bool {
        let n = f.insts.len();
        self.uses.clear();
        self.uses.resize(n, 0);
        self.user.clear();
        self.user.resize(n, Val::NONE);
        let mut any = false;
        for k in 0..f.layout.len() {
            for v in f.block_insts(f.layout[k]) {
                f.each_operand(v, |o| {
                    self.uses[o.ix()] += 1;
                    self.user[o.ix()] = v;
                });
                // A sum of a sum.
                let i = f.inst(v);
                any |= matches!(i.op, Op::Add | Op::Xor) && (f.op(i.va()) == i.op || f.op(i.vb()) == i.op);
            }
        }
        if !any {
            return false;
        }
        self.ready.clear();
        self.ready.resize(n, 0);
        let mut changed = false;
        for k in 0..f.layout.len() {
            let b = f.layout[k];
            let mut v = f.first(b);
            while v.is_some() {
                let next = f.next(v);
                let i = *f.inst(v);
                if i.op == Op::Phi {
                    self.ready[v.ix()] = LATE;
                    v = next;
                    continue;
                }
                self.ready[v.ix()] = self.when(f, v, b);
                if matches!(i.op, Op::Add | Op::Xor) && matches!(i.ty, Ty::I32 | Ty::I64) && !self.inner(f, v, b, i.op) {
                    changed |= self.sum(f, v, b);
                }
                v = next;
            }
        }
        changed
    }

    fn when(&self, f: &Func, v: Val, b: Block) -> u32 {
        let mut t = 0;
        f.each_operand(v, |o| t = t.max(self.at(f, o, b)));
        t + latency(f.inst(v))
    }
    /// When an operand used in `b` is ready.
    fn at(&self, f: &Func, v: Val, b: Block) -> u32 {
        if f.op(v) == Op::Phi {
            LATE
        } else if f.op(v).is_const() || f.block_of(v) != b {
            0
        } else {
            self.ready.get(v.ix()).copied().unwrap_or(0)
        }
    }
    /// Is `v` a part of a larger sum of the same block, and nothing else?
    fn inner(&self, f: &Func, v: Val, b: Block, op: Op) -> bool {
        self.uses.get(v.ix()) == Some(&1) && {
            let u = self.user[v.ix()];
            f.op(u) == op && f.block_of(u) == b && f.ty(u) == f.ty(v)
        }
    }

    fn sum(&mut self, f: &mut Func, root: Val, b: Block) -> bool {
        let i = *f.inst(root);
        let mut terms: Vec<Val> = Vec::new();
        let mut todo = vec![i.va(), i.vb()];
        let mut fixed = Val::NONE;
        while let Some(x) = todo.pop() {
            let j = *f.inst(x);
            if j.op == i.op && f.block_of(x) == b && self.inner(f, x, b, i.op) {
                todo.extend([j.va(), j.vb()]);
            } else if j.op.is_const() && fixed.is_none() {
                fixed = x;
            } else {
                terms.push(x);
            }
            if terms.len() + todo.len() > TERMS {
                return false;
            }
        }
        if terms.len() < 3 {
            return false;
        }
        // In the order they came, when it makes no difference.
        terms.reverse();
        terms.sort_by_key(|&x| self.at(f, x, b));
        let mut t = self.at(f, terms[0], b).max(self.at(f, terms[1], b)) + 1 + fixed.is_some() as u32;
        for &x in &terms[2..] {
            t = t.max(self.at(f, x, b)) + 1;
        }
        if t >= self.ready[root.ix()] {
            return false;
        }
        let mut sum = terms[0];
        let mut put = |cx: &mut Chains, f: &mut Func, x: Val, y: Val| {
            let v = f.insert_before(root, Inst::bin(i.op, i.ty, x, y));
            cx.ready.resize(f.insts.len(), 0);
            cx.ready[v.ix()] = cx.when(f, v, b);
            v
        };
        let last = terms.len() - 1;
        for (k, &x) in terms.iter().enumerate().skip(1) {
            if k == last {
                break;
            }
            sum = put(self, f, sum, x);
            if k == 1 && fixed.is_some() {
                sum = put(self, f, sum, fixed);
            }
        }
        *f.inst_mut(root) = Inst::bin(i.op, i.ty, sum, terms[last]);
        self.ready[root.ix()] = self.when(f, root, b);
        true
    }
}
