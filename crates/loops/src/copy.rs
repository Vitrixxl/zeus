//! Copies of instructions and blocks.
use zeus_ir::{Alias, Block, Func, Inst, Intrinsic, Op, Val};

/// What stands for each value and block in the copy being made. Reused between copies.
#[derive(Default)]
pub struct Copier {
    vals: Vec<Val>,
    blocks: Vec<Block>,
    touched: Vec<Val>,
    touched_blocks: Vec<Block>,
    /// Alias entries already made without the scopes of `dropped`.
    alias: Vec<(u32, u32)>,
    dropped: u64,
}

impl Copier {
    /// Starts a new copy: everything stands for itself. `dropped`: alias scopes the copy cannot keep, as they are declared inside
    /// (see [`scopes_declared`]).
    pub fn start(&mut self, f: &Func, dropped: u64) {
        for v in self.touched.drain(..) {
            self.vals[v.ix()] = Val::NONE;
        }
        for b in self.touched_blocks.drain(..) {
            self.blocks[b.ix()] = Block::NONE;
        }
        if self.vals.len() < f.insts.len() {
            self.vals.resize(f.insts.len(), Val::NONE);
        }
        if self.blocks.len() < f.blocks.len() {
            self.blocks.resize(f.blocks.len(), Block::NONE);
        }
        self.alias.clear();
        self.dropped = dropped;
    }
    pub fn set(&mut self, v: Val, to: Val) {
        if v.ix() >= self.vals.len() {
            self.vals.resize(v.ix() + 1, Val::NONE);
        }
        self.vals[v.ix()] = to;
        self.touched.push(v);
    }
    pub fn set_block(&mut self, b: Block, to: Block) {
        if b.ix() >= self.blocks.len() {
            self.blocks.resize(b.ix() + 1, Block::NONE);
        }
        self.blocks[b.ix()] = to;
        self.touched_blocks.push(b);
    }
    #[inline]
    pub fn get(&self, v: Val) -> Val {
        match self.vals.get(v.ix()) {
            Some(&n) if n.is_some() => n,
            _ => v,
        }
    }
    #[inline]
    pub fn block(&self, b: Block) -> Block {
        match self.blocks.get(b.ix()) {
            Some(&n) if !n.is_none() => n,
            _ => b,
        }
    }
    /// A copy of an instruction with its operands and targets replaced, sharing nothing with it that can change.
    pub fn inst(&mut self, f: &mut Func, v: Val) -> Inst {
        let mut i = *f.inst(v);
        // The runs of `extra` that hold operands or blocks.
        let own = |f: &mut Func, at: u32, n: u32| {
            let new = f.extra.len() as u32;
            f.extra.extend_from_within(at as usize..(at + n) as usize);
            new
        };
        match i.op {
            Op::Asm | Op::Intrin => i.a = own(f, i.a, i.b),
            Op::Call => i.a = own(f, i.a, i.b + 1),
            Op::Invoke => i.a = own(f, i.a, i.b + 3),
            Op::Phi | Op::LandingPad => i.a = own(f, i.a, 2 * i.b),
            Op::Switch => i.c = own(f, i.c, 1 + 3 * i.b),
            Op::IndirectBr => i.c = own(f, i.c, i.b),
            Op::Load | Op::Store if i.c != 0 && self.dropped != 0 => i.c = self.alias_without(f, i.c),
            _ => {}
        }
        // Through a scratch slot, as the helpers work on placed instructions.
        let t = f.detached(i);
        f.map_operands(t, |o| self.get(o));
        if i.op == Op::Phi {
            for p in f.extra[i.a as usize..(i.a + 2 * i.b) as usize].as_chunks_mut::<2>().0 {
                p[1] = self.block(Block(p[1])).0;
            }
        }
        if i.op.is_term() {
            f.map_succs(t, |b| self.block(b));
        }
        let i = *f.inst(t);
        f.insts.pop();
        f.links.pop();
        f.next_place(v);
        i
    }
    fn alias_without(&mut self, f: &mut Func, c: u32) -> u32 {
        if let Some(&(_, n)) = self.alias.iter().find(|a| a.0 == c) {
            return n;
        }
        let a = f.alias[c as usize - 1];
        let b = Alias { scopes: a.scopes & !self.dropped, noalias: a.noalias & !self.dropped, ..a };
        let n = if a == b {
            c
        } else {
            f.alias.push(b);
            f.alias.len() as u32
        };
        self.alias.push((c, n));
        n
    }
    /// Copies blocks (their order gives that of the copies, not put in the layout). Every value and block of the original then
    /// stands for its copy. Values already set (header phis, say) keep what they were set to, and are not copied.
    pub fn blocks(&mut self, f: &mut Func, blocks: &[Block]) -> Vec<Block> {
        let new: Vec<Block> = blocks
            .iter()
            .map(|&b| {
                let n = f.new_block();
                if let Some(&c) = f.counts.get(b.ix()) {
                    f.set_count(n, c);
                }
                self.set_block(b, n);
                n
            })
            .collect();
        // First the instructions as they are, so that uses that come before (in phis) know their copy.
        let mut made: Vec<(Val, Val)> = Vec::new();
        for (&b, &n) in blocks.iter().zip(&new) {
            let mut v = f.first(b);
            while v.is_some() {
                let i = *f.inst(v);
                let skip = self.get(v) != v
                    || i.op == Op::Intrin && i.sub == Intrinsic::NoAliasScope as u16 && self.dropped != 0;
                if !skip {
                    let c = f.push(n, i);
                    self.set(v, c);
                    made.push((v, c));
                }
                v = f.next(v);
            }
        }
        for (v, c) in made {
            let i = self.inst(f, v);
            *f.inst_mut(c) = i;
            f.same_place(v, c);
        }
        new
    }
}

/// The alias scopes declared by instructions of these blocks.
pub fn scopes_declared(f: &Func, blocks: &[Block]) -> u64 {
    if f.nscopes == 0 {
        return 0;
    }
    let mut m = 0;
    for &b in blocks {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            if i.op == Op::Intrin && i.sub == Intrinsic::NoAliasScope as u16 {
                m |= f.args(v).first().and_then(|&a| f.as_iconst(a)).unwrap_or(u64::MAX);
            }
        }
    }
    m
}
