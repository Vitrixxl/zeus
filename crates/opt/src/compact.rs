//! Renumbers a function: what was removed leaves no hole, and instructions are stored in the order of the code. Every table
//! indexed by value or by block gets smaller, every walk goes straight through memory.
use zeus_ir::*;

const NONE: u32 = u32::MAX;

#[derive(Default)]
pub struct Compact {
    vals: Vec<u32>,
    blocks: Vec<u32>,
    consts: Vec<Val>,
    insts: Vec<Inst>,
    links: Vec<Link>,
    extra: Vec<u32>,
    data: Vec<BlockData>,
}

impl Compact {
    /// Does it when it is worth it. Values and blocks change their numbers. Blocks whose address is taken cannot: nothing is
    /// done for the functions that have some.
    pub fn run(&mut self, f: &mut Func) -> bool {
        if !f.addr_taken.is_empty() || f.insts.len() < 64 {
            return false;
        }
        self.vals.clear();
        self.vals.resize(f.insts.len(), NONE);
        self.consts.clear();
        let mut n = f.nparams;
        for p in 0..n {
            self.vals[p as usize] = p;
        }
        for &b in &f.layout {
            let mut v = f.first(b);
            while v.is_some() {
                self.vals[v.ix()] = n;
                n += 1;
                let (vals, consts) = (&mut self.vals, &mut self.consts);
                f.each_operand(v, |o| {
                    if vals[o.ix()] == NONE && f.op(o).is_const() {
                        // Numbered after the instructions.
                        vals[o.ix()] = 0;
                        consts.push(o);
                    }
                });
                v = f.next(v);
            }
        }
        // Constants made of constants.
        let mut k = 0;
        while k < self.consts.len() {
            let c = self.consts[k];
            if f.op(c) == Op::AggConst {
                let (vals, consts) = (&mut self.vals, &mut self.consts);
                f.each_operand(c, |o| {
                    if vals[o.ix()] == NONE {
                        vals[o.ix()] = 0;
                        consts.push(o);
                    }
                });
            }
            self.vals[c.ix()] = n + k as u32;
            k += 1;
        }
        let total = n as usize + self.consts.len();
        if total * 4 > f.insts.len() * 3 && f.layout.len() * 4 > f.blocks.len() * 3 {
            return false;
        }
        self.blocks.clear();
        self.blocks.resize(f.blocks.len(), NONE);
        for (k, b) in f.layout.iter().enumerate() {
            self.blocks[b.ix()] = k as u32;
        }
        self.insts.clear();
        self.links.clear();
        self.extra.clear();
        self.data.clear();
        self.insts.reserve(total + total / 4);
        self.links.reserve(total + total / 4);
        self.insts.extend_from_slice(&f.insts[..f.nparams as usize]);
        let nowhere = Link { prev: Val::NONE, next: Val::NONE, block: Block::NONE };
        self.links.resize(f.nparams as usize, nowhere);
        for (k, &b) in f.layout.iter().enumerate() {
            let first = Val(self.insts.len() as u32);
            let mut v = f.first(b);
            while v.is_some() {
                let i = self.copy(f, v);
                let at = self.insts.len() as u32;
                self.insts.push(i);
                self.links.push(Link { prev: Val(at.wrapping_sub(1)), next: Val(at + 1), block: Block(k as u32) });
                v = f.next(v);
            }
            let last = self.insts.len() - 1;
            self.links[first.ix()].prev = Val::NONE;
            self.links[last].next = Val::NONE;
            self.data.push(BlockData { first, last: Val(last as u32) });
        }
        for k in 0..self.consts.len() {
            let i = self.copy(f, self.consts[k]);
            self.insts.push(i);
            self.links.push(nowhere);
        }
        if !f.counts.is_empty() {
            f.counts = f.layout.iter().map(|b| f.counts.get(b.ix()).copied().unwrap_or(0)).collect();
        }
        std::mem::swap(&mut f.insts, &mut self.insts);
        std::mem::swap(&mut f.links, &mut self.links);
        std::mem::swap(&mut f.extra, &mut self.extra);
        std::mem::swap(&mut f.blocks, &mut self.data);
        if let Some(d) = &mut f.debug {
            **d = d.renumbered(|v| Some(Val(self.vals[v.ix()])).filter(|n| n.0 != NONE));
        }
        for (k, b) in f.layout.iter_mut().enumerate() {
            *b = Block(k as u32);
        }
        f.rebuild_consts();
        true
    }

    fn copy(&mut self, f: &Func, v: Val) -> Inst {
        let mut i = *f.inst(v);
        let at = self.extra.len() as u32;
        let (vals, blocks) = (&self.vals, &self.blocks);
        let val = |w: u32| if w == NONE { NONE } else { vals[w as usize] };
        let old = |a: u32, n: u32| &f.extra[a as usize..(a + n) as usize];
        use Op::*;
        match i.op {
            Nop | Param | IConst | FConst | Zero | Undef | Poison | SymAddr | BlockAddr | Fence | Unreachable => {}
            WConst => {
                self.extra.extend_from_slice(old(i.a, i.b));
                i.a = at;
            }
            AggConst | Asm | Intrin => {
                self.extra.extend(old(i.a, i.b).iter().map(|&w| val(w)));
                i.a = at;
            }
            Call => {
                self.extra.extend(old(i.a, i.b + 1).iter().map(|&w| val(w)));
                i.a = at;
            }
            Invoke => {
                self.extra.extend(old(i.a, i.b + 1).iter().map(|&w| val(w)));
                self.extra.extend(old(i.a + i.b + 1, 2).iter().map(|&b| blocks[b as usize]));
                i.a = at;
            }
            Phi => {
                self.extra.extend(old(i.a, 2 * i.b).chunks_exact(2).flat_map(|p| [val(p[0]), blocks[p[1] as usize]]));
                i.a = at;
            }
            LandingPad => {
                self.extra.extend(old(i.a, 2 * i.b).chunks_exact(2).flat_map(|p| [p[0], val(p[1])]));
                i.a = at;
            }
            Shuffle => {
                self.extra.extend_from_slice(old(i.c, i.ty.lanes()));
                (i.a, i.b, i.c) = (val(i.a), val(i.b), at);
            }
            Br => i.a = blocks[i.a as usize],
            CondBr => (i.a, i.b, i.c) = (val(i.a), blocks[i.b as usize], blocks[i.c as usize]),
            Switch => {
                self.extra.push(blocks[f.extra[i.c as usize] as usize]);
                self.extra.extend(old(i.c + 1, 3 * i.b).chunks_exact(3).flat_map(|c| [c[0], c[1], blocks[c[2] as usize]]));
                (i.a, i.c) = (val(i.a), at);
            }
            IndirectBr => {
                self.extra.extend(old(i.c, i.b).iter().map(|&b| blocks[b as usize]));
                (i.a, i.c) = (val(i.a), at);
            }
            Add | Sub | Mul | UDiv | SDiv | URem | SRem | Shl | LShr | AShr | And | Or | Xor | FAdd | FSub | FMul | FDiv
            | FRem | ICmp | FCmp | Store | AtomicRmw | InsertValue | ExtractElt | Gep => {
                (i.a, i.b) = (val(i.a), val(i.b));
            }
            Select | CmpXchg | MemCpy | MemMove | MemSet | InsertElt => {
                (i.a, i.b, i.c) = (val(i.a), val(i.b), val(i.c));
            }
            Alloca => {
                if i.flags.has(Fl::DYNAMIC) {
                    i.b = val(i.b);
                }
            }
            FNeg | Freeze | Trunc | ZExt | SExt | FpToUi | FpToSi | UiToFp | SiToFp | FpTrunc | FpExt | PtrToInt | IntToPtr
            | BitCast | Load | ExtractValue | VaArg | Ret | Resume => i.a = val(i.a),
        }
        i
    }
}
