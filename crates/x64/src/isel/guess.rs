//! Choices that are better guessed. A `cmov` waits for its condition: in a loop where the next turn starts from what was chosen, and where the condition
//! comes from memory (a binary search), each turn waits for the load of the one before. A jump lets the processor go on with its guess,
//! and start loads early even when half of the guesses are wrong. (The rule comes from LLVM's `X86CmovConversion`, more careful.)
use super::*;

/// Cycles lost by a jump taken for the other one.
const WRONG: u32 = 14;
/// Less than this many cycles gained in two turns is nothing: the borrow of a long subtraction, one bit of random digits, had 2 (ms-pifft, 19 % slower).
const GAIN: u32 = 4;
/// Loops longer than this have other worries.
const MOST: usize = 400;

/// When a value is ready, in cycles from the start of the loop: with choices made by `cmov`, and by jumps that are guessed.
type When = (u32, u32);

impl Isel<'_> {
    /// Finds these choices in the whole function, before anything is selected: see `Scratch::guess`.
    pub(super) fn find_guesses(&mut self) {
        self.s.guess.clear();
        if self.s.off & 4096 != 0 {
            return;
        }
        self.find_objects();
        let f = self.f;
        let n = self.loops.loops.len();
        let mut inner = vec![true; n];
        for l in &self.loops.loops {
            if l.parent != NONE {
                inner[l.parent as usize] = false;
            }
        }
        // Selects of the loop, one group after the other, and its blocks.
        let mut blocks: Vec<Vec<Block>> = vec![Vec::new(); n];
        let mut any = vec![false; n];
        for &b in &self.s.cfg.rpo {
            let l = self.loops.of[b.ix()];
            if l == NONE || !inner[l as usize] {
                continue;
            }
            blocks[l as usize].push(b);
            any[l as usize] |= f.block_insts(b).any(|v| self.is_cmov(v));
        }
        let mut when: Vec<When> = Vec::new();
        for l in 0..n {
            if any[l] && blocks[l].iter().map(|&b| f.block_insts(b).count()).sum::<usize>() <= MOST {
                if when.is_empty() {
                    when.resize(f.insts.len(), (0, 0));
                }
                self.guess_in(&blocks[l], l as u32, &mut when);
            }
        }
        self.s.guess.sort_unstable();
    }

    /// `c ? &a : &b` that is kept, passed or compared, not read through: which object it is says what comes next (True and False of an interpreter: the
    /// instruction after the next jump). With a `cmov` all of that waits for c. If c cannot be guessed, neither can what depends on it: the mistake is only
    /// made earlier. A table to read from is another matter: random bits often choose it.
    fn find_objects(&mut self) {
        let f = self.f;
        let place = |v: Val| (f.op(v) == Op::SymAddr).then(|| (f.inst(v).a, f.inst(v).sym_off()));
        let mut found: Vec<Val> = Vec::new();
        for &b in &self.s.cfg.rpo {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                if i.op == Op::Select
                    && i.ty == Ty::PTR
                    && self.s.uses[v.ix()] > 0
                    && let (Some(x), Some(y)) = (place(i.vb()), place(i.vc()))
                    && x.0 != y.0
                {
                    found.push(v);
                }
            }
        }
        if found.is_empty() {
            return;
        }
        for &b in &self.s.cfg.rpo {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                match i.op {
                    Op::Load | Op::Gep | Op::MemSet | Op::CmpXchg | Op::AtomicRmw => found.retain(|&x| x != i.va()),
                    Op::Store => found.retain(|&x| x != i.vb()),
                    Op::MemCpy | Op::MemMove => found.retain(|&x| x != i.va() && x != i.vb()),
                    _ => {}
                }
            }
        }
        self.s.guess.append(&mut found);
    }

    /// Will this be a `cmov`, on a comparison?
    fn is_cmov(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        i.op == Op::Select && !i.ty.is_vec() && (i.ty.is_int() || i.ty == Ty::PTR) && i.ty != Ty::I1 && i.ty.bits() <= 64 && self.s.uses[v.ix()] > 0
            && matches!(self.f.op(self.origin(i.va())), Op::ICmp | Op::FCmp)
            && !(self.f.op(i.vb()) == Op::IConst && self.f.op(i.vc()) == Op::IConst)
    }

    fn guess_in(&mut self, blocks: &[Block], l: u32, when: &mut [When]) {
        let f = self.f;
        let head = self.loops.loops[l as usize].header;
        let inside = |v: Val| !f.block_of(v).is_none() && self.loops.of[f.block_of(v).ix()] == l;
        let mut ends = [(0, 0); 2];
        for turn in 0..2 {
            // All the phis of the head read what the turn before left.
            let mut phis: Vec<(Val, When)> = Vec::new();
            for &b in blocks {
                for v in f.block_insts(b) {
                    let i = f.inst(v);
                    if i.op == Op::Phi {
                        let mut t = (0, 0);
                        if b != head || turn > 0 {
                            for (x, _) in f.phi_pairs(v).filter(|p| inside(p.0)) {
                                let w = when[x.ix()];
                                t = (t.0.max(w.0), t.1.max(w.1));
                            }
                        }
                        phis.push((v, t));
                        continue;
                    }
                    for (v, t) in phis.drain(..) {
                        when[v.ix()] = t;
                    }
                    let guessed = self.is_cmov(v);
                    let mut t = (0, 0);
                    let mut k = 0;
                    f.each_operand(v, |o| {
                        if inside(o) {
                            let w = when[o.ix()];
                            t = (t.0.max(w.0), if guessed && k == 0 { t.1 } else { t.1.max(w.1) });
                        }
                        k += 1;
                    });
                    let n = latency(i);
                    when[v.ix()] = (t.0 + n, t.1 + n);
                    ends[turn] = (ends[turn].0.max(t.0 + n), ends[turn].1.max(t.1 + n));
                }
            }
        }
        // What jumps would save in one turn and in two, if they were always right. If it does not grow with the turns, the processor already does several
        // turns at once and gains nothing.
        let (d0, d1) = (ends[0].0 - ends[0].1, ends[1].0 - ends[1].1);
        if d1 <= d0 || d1 < GAIN || 2 * (d1 - d0) < ends[1].0 - ends[0].0 || 8 * d1 < ends[1].0 {
            return;
        }
        let from = self.s.guess.len();
        let mut guesses = 0;
        for &b in blocks {
            // Choices on one condition go together, or not at all.
            let mut group: Vec<Val> = Vec::new();
            let mut good = true;
            let mut v = f.first(b);
            loop {
                let same = v.is_some() && self.is_cmov(v);
                if !group.is_empty() && !(same && f.inst(v).va() == f.inst(group[0]).va()) {
                    if good {
                        self.s.guess.append(&mut group);
                        guesses += 1;
                    }
                    group.clear();
                    good = true;
                }
                if v.is_none() {
                    break;
                }
                if same {
                    let i = f.inst(v);
                    let at = |x: Val| if inside(x) { when[x.ix()] } else { (0, 0) };
                    let (c, t, e) = (at(self.origin(i.va())).0, at(i.vb()).1, at(i.vc()).1);
                    let value = t.max(e);
                    // An address that is only loaded from: the way down a tree, where every other guess is wrong.
                    let place = self.s.uses[v.ix()] == 1 && f.op(f.next(v)) == Op::Load && f.inst(f.next(v)).va() == v;
                    good &= c >= value && 4 * (c - value) >= WRONG && !place;
                    group.push(v);
                }
                v = f.next(v);
            }
        }
        // A turn pays for all its guesses, a quarter of them wrong. (LLVM weighs them one by one: twelve for one chain in the Paeth filter of PNG.)
        // What a guess can win above all is the time of a load that misses the caches. In small tables there is none: half of them are wrong.
        let near = blocks.iter().all(|&b| f.block_insts(b).all(|v| f.op(v) != Op::Load || self.is_small(f.inst(v).va())));
        if (if near { 2 } else { 4 }) * (d1 - d0) < guesses * WRONG {
            self.s.guess.truncate(from);
        }
    }
}

impl Isel<'_> {
    /// Is it an address in an object that the first cache surely holds?
    fn is_small(&self, mut p: Val) -> bool {
        const FIRST: u64 = 16 << 10;
        loop {
            let i = self.f.inst(p);
            return match i.op {
                Op::Gep | Op::Freeze => {
                    p = i.va();
                    continue;
                }
                Op::Alloca => !i.flags.has(Fl::DYNAMIC) && i.a as u64 <= FIRST,
                Op::SymAddr => matches!(self.ctx.sym(Sym(i.a)).kind, SymKind::Data { size, init, .. } if init != Init::Extern && size <= FIRST),
                _ => false,
            };
        }
    }
}

/// Cycles from the operands to the result.
fn latency(i: &Inst) -> u32 {
    use Op::*;
    match i.op {
        Load => 5,
        Trunc | BitCast | PtrToInt | IntToPtr | Freeze | ExtractValue => 0,
        Gep if i.vb().is_none() => 0,
        Mul => 3,
        FCmp => 3,
        FAdd | FSub | FMul | SiToFp | UiToFp | FpToSi | FpToUi | FpExt | FpTrunc => 4,
        FDiv | UDiv | SDiv | URem | SRem => 14,
        _ => 1,
    }
}
