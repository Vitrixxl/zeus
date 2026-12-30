//! Instruction selection: from SSA to machine IR, one block at a time, backwards. A value is only computed if something that
//! was already selected asked for it in a register: folding an operand into its user makes the original disappear by itself.
mod asm;
mod call;
mod cmp;
mod exits;
mod fp;
mod guard;
mod guess;
mod int;
mod intrin;
mod mem;
mod shuffle;
mod term;
mod vector;
mod x87;

use crate::mir::*;
use zeus_ir::util::Map;
use zeus_ir::*;
use zeus_obj::{Asm, Cc, MemKind, Size, V};

pub(crate) const NONE: u32 = u32::MAX;

/// A block being made.
#[derive(Copy, Clone)]
struct Tmp {
    /// Its instructions in `code`.
    code: (u32, u32),
    term: Term,
    succs: (u32, u32),
    phis: (u32, u32),
    freq: f32,
    lp: u32,
    header: bool,
    ir: u32,
    live_in: Mask,
    pad: Option<u32>,
}

/// Conditions that take more than one flag test.
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub(crate) enum Cond {
    Cc(Cc),
    /// E and not P
    Oeq,
    /// NE or P
    Une,
    Const(bool),
}
impl Cond {
    fn inverse(self) -> Cond {
        match self {
            Cond::Cc(c) => Cond::Cc(c.inverse()),
            Cond::Oeq => Cond::Une,
            Cond::Une => Cond::Oeq,
            Cond::Const(b) => Cond::Const(!b),
        }
    }
}

#[derive(Default)]
pub struct Scratch {
    uses: Vec<u32>,
    vmap: Vec<R>,
    pos: Vec<u32>,
    epoch: Vec<u32>,
    done: Vec<bool>,
    seq: Vec<MInst>,
    rev: Vec<MInst>,
    code: Vec<MInst>,
    blocks: Vec<Tmp>,
    /// Machine block of each IR block.
    mb: Vec<u32>,
    /// Phis (that something uses) of each IR block, by its number: range in `phi_vals`.
    phi_at: Vec<(u32, u32)>,
    phi_vals: Vec<Val>,
    phi_regs: Vec<R>,
    fields: Map<(u32, u32), R>,
    consts: Map<(u32, u32, u32), R>,
    /// Constants made at the end of a block for the loops after it: (next one, instruction), and the first one by block.
    hoisted: Vec<(u32, MInst)>,
    hoist_at: Vec<u32>,
    syms: Map<SymRef, u32>,
    pool: Map<Vec<u8>, u32>,
    alloca: Vec<i32>,
    /// Counters whose register holds their value less one step, and the step.
    shifted: Vec<(Val, i32)>,
    /// Selects that become jumps, sorted: see `guess.rs`.
    guess: Vec<Val>,
    /// Places of x86_fp80 values: by value (or aggregate) and field.
    x87: Map<(u32, u32), i32>,
    /// Optimizations turned off, to find a bug: 1 loads read in place, 2 read-modify-write, 4 indices in addresses, 8 late steps,
    /// 16 offsets in addresses, 32 constants before loops, 64 known bits, 128 tail calls, 256 split conditions,
    /// 512 flags left by an instruction above (`reuse.rs`), 1024 order of sums (`chain.rs`),
    /// 2048 float choices without a jump, 4096 choices that are better guessed (`guess.rs`), 8192 counters that start a step lower,
    /// 16384 comparisons added through the carry, 32768 values computed on the way out of loops,
    /// 65536 one register for several uses of a constant.
    pub off: u32,
    pub cfg: Cfg,
}

pub(crate) struct Isel<'a> {
    ctx: &'a Ctx,
    f: &'a Func,
    feat: Feat,
    pic: bool,
    exe: bool,
    m: &'a mut MFunc,
    s: &'a mut Scratch,
    a: &'a mut Asm,
    dom: &'a Dom,
    loops: &'a Loops,
    freq: &'a Freq,
    /// Machine block being filled, IR block it comes from, instruction being selected.
    cur: u32,
    blk: Block,
    at: Val,
    /// Slot of the pointer to the result (SRET), returned in rax.
    sret: R,
    /// Where the register save area is, and what va_start must write.
    va: Option<VaInfo>,
    sig: &'a Sig,
    /// The flags of the operation being selected will be read: no lea.
    want_flags: bool,
    /// End of the current block, while the rest of a switch is built.
    root_seq: Vec<MInst>,
    hub: Option<term::Hub>,
    /// Loop counters stepped in the current block.
    steps: Vec<Step>,
    /// One of them is being computed: the others may not be yet.
    stepping: bool,
    /// On the way from the current block to the next one: see `exits.rs`.
    edge: bool,
    /// Counters read after their loop, by the current block: their registers, and what makes them at its top.
    gone: Vec<(Val, R, MInst)>,
    shared: Vec<Shared>,
}

/// `next = phi + by`, computed in the block that jumps back to the phi.
#[derive(Copy, Clone)]
struct Step {
    phi: Val,
    next: Val,
    /// `None` when it is computed from the phi in another way.
    by: Option<i64>,
    /// The instruction right before which it is computed: its first use, so that the old value dies as early as possible.
    at: Val,
}

/// A constant that several instructions read: see [`Isel::share`].
struct Shared {
    key: (u32, u32),
    /// The block it is in, what makes it, and where that is at the soonest in `rev`.
    cur: u32,
    made: MInst,
    at: usize,
}

#[derive(Copy, Clone)]
struct VaInfo {
    save: i32,
    gp: u32,
    fp: u32,
    stack: i32,
}

type Res<T = ()> = Result<T, String>;

/// Class and log2 of the size of the register a type lives in.
pub(crate) fn class_of(ty: Ty) -> (bool, u8) {
    match ty.kind() {
        Kind::Int(n) if n <= 32 => (false, 2),
        Kind::Int(_) | Kind::Ptr => (false, 3),
        Kind::F32 | Kind::F16 | Kind::BF16 => (true, 2),
        Kind::F64 => (true, 3),
        Kind::Vec { .. } if ty.bits() > 128 => (true, 5),
        _ => (true, 4),
    }
}

/// Operand size of integer arithmetic on a type: never less than 32 bits.
fn wide(ty: Ty) -> Size {
    if ty.bits() > 32 { Size::Q } else { Size::D }
}
/// Its size in memory, or that of a comparison.
fn exact(ty: Ty) -> Size {
    match ty.bits() {
        0..=8 => Size::B,
        9..=16 => Size::W,
        17..=32 => Size::D,
        _ => Size::Q,
    }
}

#[allow(clippy::too_many_arguments)]
pub fn run(
    ctx: &Ctx,
    f: &Func,
    target: &Target,
    m: &mut MFunc,
    s: &mut Scratch,
    a: &mut Asm,
    dom: &Dom,
    loops: &Loops,
    freq: &Freq,
) -> Res {
    m.clear();
    let n = f.insts.len();
    let feat = target.feat | ctx.sym(f.sym).feat;
    m.vex = feat.has(Feat::AVX);
    m.realign = f.attrs.has(FnAttr::REALIGN) && !f.attrs.has(FnAttr::NAKED);
    m.frame_pointer = f.attrs.has(FnAttr::FRAMEPOINTER) || m.realign;
    s.uses.clear();
    s.uses.resize(n, 0);
    s.vmap.clear();
    s.vmap.resize(n, R::NONE);
    s.pos.clear();
    s.pos.resize(n, 0);
    s.epoch.clear();
    s.epoch.resize(n, 0);
    s.done.clear();
    s.done.resize(n, false);
    s.code.clear();
    s.blocks.clear();
    s.mb.clear();
    s.mb.resize(f.blocks.len(), NONE);
    s.phi_at.clear();
    s.phi_at.resize(f.blocks.len(), (0, 0));
    s.phi_vals.clear();
    s.phi_regs.clear();
    s.fields.clear();
    s.consts.clear();
    s.hoisted.clear();
    s.hoist_at.clear();
    s.hoist_at.resize(f.blocks.len(), NONE);
    s.syms.clear();
    s.pool.clear();
    s.x87.clear();
    s.shifted.clear();
    s.alloca.clear();
    s.alloca.resize(n, 0);
    s.seq.clear();
    s.rev.clear();
    let sig = ctx.get_sig(f.sig);
    let mut i = Isel {
        ctx,
        f,
        feat,
        pic: target.pic,
        exe: target.exe,
        m,
        s,
        a,
        dom,
        loops,
        freq,
        cur: 0,
        blk: f.entry(),
        at: Val::NONE,
        sret: R::NONE,
        va: None,
        sig,
        want_flags: false,
        root_seq: Vec::new(),
        hub: None,
        steps: Vec::new(),
        stepping: false,
        edge: false,
        gone: Vec::new(),
        shared: Vec::new(),
    };
    i.prepare()?;
    i.find_guesses();
    let rpo = std::mem::take(&mut i.s.cfg.rpo);
    let mut err = Ok(());
    for &b in rpo.iter().rev() {
        err = i.block(b);
        if err.is_err() {
            break;
        }
    }
    i.s.cfg.rpo = rpo;
    err
}

impl<'a> Isel<'a> {
    // ---- what the function holds ----

    fn prepare(&mut self) -> Res {
        let f = self.f;
        let (mut pos, mut epoch) = (0u32, 0u32);
        let guarded = guard::locals(self.ctx, f, &self.s.cfg.rpo);
        // A block per IR block, the entry first.
        for k in 0..self.s.cfg.rpo.len() {
            let b = self.s.cfg.rpo[k];
            self.s.mb[b.ix()] = k as u32;
            let l = self.loops.of[b.ix()];
            self.s.blocks.push(Tmp {
                code: (0, 0),
                term: Term::End,
                succs: (0, 0),
                phis: (0, 0),
                freq: self.freq.of(b).max(1e-6),
                lp: l,
                header: l != NONE && self.loops.loops[l as usize].header == b,
                ir: b.0,
                live_in: 0,
                pad: None,
            });
            let mut v = f.first(b);
            while v.is_some() {
                let i = f.inst(v);
                f.each_operand(v, |o| self.s.uses[o.ix()] += 1);
                pos += 1;
                self.s.pos[v.ix()] = pos;
                self.s.epoch[v.ix()] = epoch;
                epoch += self.writes(i) as u32;
                match i.op {
                    Op::Alloca if !i.flags.has(Fl::DYNAMIC) => {
                        if guarded.is_none() {
                            self.place_local(v)?;
                        }
                    }
                    Op::Alloca => self.m.dynamic = true,
                    _ => {}
                }
                v = f.next(v);
            }
            epoch += 1;
        }
        if let Some(mut all) = guarded {
            all.sort_by_key(|l| l.1);
            for (v, _) in all {
                self.place_local(v)?;
            }
            let at = self.m.alloca_size.next_multiple_of(8);
            self.m.guard = Some(at as i32);
            self.m.alloca_size = at + 8;
            // For `__stack_chk_fail`: an aligned stack, nothing under it.
            self.m.calls_any = true;
        }
        self.m.alloca_size = self.m.alloca_size.next_multiple_of(16);
        for k in 0..self.s.cfg.rpo.len() {
            let b = self.s.cfg.rpo[k];
            let start = self.s.phi_vals.len() as u32;
            let mut v = f.first(b);
            while v.is_some() && f.op(v) == Op::Phi {
                if self.s.uses[v.ix()] > 0 && f.ty(v) != Ty::F80 {
                    self.s.phi_vals.push(v);
                }
                v = f.next(v);
            }
            self.s.phi_at[b.ix()] = (start, self.s.phi_vals.len() as u32);
        }
        for l in &self.loops.loops {
            self.m.loops.push(MLoop { parent: l.parent });
        }
        self.arguments()
    }

    /// Can this instruction write memory a load may read?
    fn writes(&self, i: &Inst) -> bool {
        match i.op {
            Op::Store | Op::CmpXchg | Op::AtomicRmw | Op::Fence | Op::MemCpy | Op::MemMove | Op::MemSet | Op::Asm
            | Op::VaArg | Op::Invoke => true,
            Op::Call => !i.call_attrs().any(FnAttr::READNONE | FnAttr::READONLY),
            Op::Intrin => {
                let k = Intrinsic::from(i.sub);
                k.effect() == Effect::Effect
                    && !matches!(
                        k,
                        Intrinsic::Assume | Intrinsic::Prefetch | Intrinsic::NoAliasScope | Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd
                    )
            }
            Op::Load => i.mem().order > Order::Monotonic || i.flags.has(Fl::VOLATILE),
            _ => false,
        }
    }

    // ---- blocks ----

    fn block(&mut self, b: Block) -> Res {
        self.blk = b;
        self.cur = self.s.mb[b.ix()];
        self.s.rev.clear();
        let t = self.f.term(b);
        if t.is_none() || !self.f.op(t).is_term() {
            return Err("x64: block without terminator".into());
        }
        self.at = t;
        self.shared.clear();
        self.find_steps(t);
        self.terminator(t)?;
        self.steps_after_compare(t);
        self.flush();
        self.sunk_steps(t)?;
        // Constants wanted by the loops this block leads to: above the comparison of the terminator.
        let mut k = self.s.hoist_at[b.ix()];
        while k != NONE {
            let (next, i) = self.s.hoisted[k as usize];
            self.s.rev.push(MInst { place: 0, ..i });
            k = next;
        }
        let mut v = self.f.prev(t);
        while v.is_some() {
            let i = self.f.inst(v);
            if i.op == Op::Phi {
                if i.ty == Ty::F80 {
                    self.at = v;
                    self.x87_phi(v)?;
                    self.flush();
                }
            } else if !self.s.done[v.ix()] && (self.s.vmap[v.ix()].is_some() || self.must(v, i)) {
                self.at = v;
                self.inst(v)?;
                self.flush();
                // What crosses a call needs a register that is saved, or is made again.
                if matches!(i.op, Op::Call | Op::Asm | Op::Intrin | Op::MemCpy | Op::MemMove | Op::MemSet) {
                    self.shared.clear();
                }
            }
            if !self.steps.is_empty() {
                self.sunk_steps(v)?;
            }
            v = self.f.prev(v);
        }
        for (_, _, i) in std::mem::take(&mut self.gone) {
            self.s.rev.push(i);
        }
        if b == self.f.entry() {
            self.at = t;
            let had = self.s.rev.len();
            self.entry()?;
            self.flush();
            // The arguments come from nowhere in the source.
            self.s.rev[had..].iter_mut().for_each(|i| i.place = 0);
        }
        // The registers of the phis, in order.
        let (p0, p1) = self.s.phi_at[b.ix()];
        let start = self.m.phis.len() as u32;
        for k in p0..p1 {
            let v = self.s.phi_vals[k as usize];
            let r = self.vreg_of(v);
            self.m.phis.push(r);
        }
        let head = self.cur as usize;
        self.s.blocks[head].phis = (start, self.m.phis.len() as u32);
        self.close(head);
        Ok(())
    }
    /// Finds the counters of the loop this block closes, and how late each step can be done.
    fn find_steps(&mut self, t: Val) {
        self.steps.clear();
        if self.s.off & 8 != 0 {
            return;
        }
        let b = self.blk;
        for k in 0..self.s.cfg.succs(b).len() {
            let h = self.s.cfg.succs(b)[k];
            if self.s.cfg.order[h.ix()] > self.s.cfg.order[b.ix()] {
                continue;
            }
            let (p0, p1) = self.s.phi_at[h.ix()];
            for q in p0..p1.min(p0 + 16) {
                let phi = self.s.phi_vals[q as usize];
                let Some(next) = self.f.phi_from(phi, b) else { continue };
                let i = self.f.inst(next);
                if self.f.block_of(next) != b || self.steps.iter().any(|s| s.next == next) {
                    continue;
                }
                let by = match i.op {
                    Op::Add if i.va() == phi => self.f.as_sconst(i.vb()),
                    Op::Gep if i.va() == phi && i.vb().is_none() => Some(i.disp() as i64),
                    _ => None,
                };
                // Something else computed from the old value (`p = p->next`): it only needs to come last.
                let plain = i.op.is_int_bin() && !i.op.is_div() || i.op == Op::Gep || i.op == Op::Load && i.va() == phi && !i.ty.is_float() && !i.ty.is_vec();
                if by.is_none() && !(plain && (i.va() == phi || i.vb() == phi)) {
                    continue;
                }
                // First use after it; a comparison that only the branch reads happens at the branch.
                let mut at = self.f.next(next);
                let mut n = 0;
                while at.is_some() && at != t && n < 100 {
                    let k = self.f.inst(at);
                    let mut hit = false;
                    self.f.each_operand(at, |o| hit |= o == next || o.0 < next.0.max(at.0) && self.origin(o) == next);
                    if hit && !(k.op == Op::ICmp && self.single(at) && self.f.inst(t).op == Op::CondBr && self.f.inst(t).va() == at) {
                        break;
                    }
                    at = self.f.next(at);
                    n += 1;
                }
                if n >= 100 || at.is_none() {
                    continue;
                }
                if i.op == Op::Load {
                    if i.flags.has(Fl::VOLATILE) || i.mem().order != Order::NotAtomic {
                        continue;
                    }
                    let old = std::mem::replace(&mut self.at, at);
                    let ok = self.moves_here(next);
                    self.at = old;
                    if !ok {
                        continue;
                    }
                }
                self.steps.push(Step { phi, next, by, at });
            }
        }
    }
    /// Computes the steps that were waiting for `v`, right before it.
    fn sunk_steps(&mut self, v: Val) -> Res {
        for k in 0..self.steps.len() {
            let s = self.steps[k];
            if s.at == v && !self.s.done[s.next.ix()] && self.s.vmap[s.next.ix()].is_some() {
                self.s.done[s.next.ix()] = true;
                self.at = v;
                self.stepping = true;
                let r = self.inst(s.next);
                self.stepping = false;
                r?;
                self.flush();
            }
        }
        Ok(())
    }
    /// When the branch compares the old value of a counter, the step goes between the comparison and the jump: a lea leaves the
    /// flags alone, and both values share a register.
    fn steps_after_compare(&mut self, t: Val) {
        if self.steps.is_empty() || !matches!(self.s.blocks[self.cur as usize].term, Term::If(_)) || self.f.op(t) != Op::CondBr {
            return;
        }
        let c = self.f.inst(t).va();
        let k = self.f.inst(c);
        if k.op != Op::ICmp || !self.single(c) || !self.s.seq.last().is_some_and(|i| i.op.flags().has(OFl::SETS)) {
            return;
        }
        let (x, y) = (self.origin(k.va()), self.origin(k.vb()));
        for n in 0..self.steps.len() {
            let s = self.steps[n];
            let ty = self.f.ty(s.next);
            let Some(by) = s.by.and_then(|b| i32::try_from(b).ok()) else { continue };
            let reads = |v: Val| x == v || y == v;
            if s.at != t || !reads(s.phi) || reads(s.next) || self.s.done[s.next.ix()] || self.s.vmap[s.next.ix()].is_none() || ty.bits() < 32 {
                continue;
            }
            let (d, a) = (self.vreg_of(s.next), self.vreg_of(s.phi));
            // The comparison may read memory at the new value already (see `stepped`): the step comes before it then.
            if self.s.seq.iter().any(|i| [i.a, i.b, i.base, i.idx].contains(&d)) {
                continue;
            }
            self.s.done[s.next.ix()] = true;
            if self.shifts(&s) {
                // The phi holds its value less the step: what the step makes is what is compared, right before the jump, and the next phi.
                let c = self.s.seq.pop().unwrap();
                self.emit(MInst::new(O::ADD, wide(ty)).d(d).a(a).i(by));
                let new = |r: R| if r == a { d } else { r };
                self.emit(MInst { a: new(c.a), b: new(c.b), ..c });
                self.s.shifted.push((s.phi, by));
                continue;
            }
            self.emit(MInst::new(O::LEA, wide(ty)).d(d).mem(Addr::base(a, by)));
        }
    }
    /// Does nobody but the comparison and the step read this counter, or addresses of its loop, that can add the step to what they add already? It can then start
    /// one step lower: `add; cmp; jcc`, the last two in one operation, and not `cmp; lea; jcc`.
    fn shifts(&self, s: &Step) -> bool {
        let h = self.f.block_of(s.phi);
        let ty = self.f.ty(s.phi);
        self.s.off & 8192 == 0
            && ty.is_int()
            && (self.s.uses[s.phi.ix()] == 2 || self.only_addresses(s))
            && self.s.uses[s.next.ix()] == 1
            && self.s.cfg.preds(h).len() == 2
            // (One way in, one way back.)
            && self.s.cfg.preds(h).iter().all(|&p| (p == self.blk) != (self.s.cfg.order[p.ix()] < self.s.cfg.order[h.ix()]))
            && self.s.cfg.preds(h)[0] != self.s.cfg.preds(h)[1]
            && s.by.is_some_and(|b| b != i32::MIN as i64)
            && self.s.seq.last().is_some_and(|c| c.op == O::CMP && c.size() == wide(ty) && !c.has(MFl::MEM) && (c.a.is_v() || c.b.is_v()))
    }
    /// Is every reader of this counter its step, its comparison, or an address of its loop that is still to be selected?
    fn only_addresses(&self, s: &Step) -> bool {
        let l = self.loops.of[self.f.block_of(s.phi).ix()];
        if l == NONE || self.f.ty(s.phi) != Ty::I64 || !s.by.is_some_and(|b| b.unsigned_abs() < 1 << 20) {
            return false;
        }
        let blocks = &self.loops.loops[l as usize].blocks;
        if blocks.len() > 6 {
            return false;
        }
        let (mut known, mut seen) = (2, 0);
        for &b in blocks {
            if self.s.cfg.order[b.ix()] > self.s.cfg.order[self.blk.ix()] {
                return false;
            }
            let mut v = self.f.first(b);
            while v.is_some() {
                let i = self.f.inst(v);
                if i.op == Op::Gep && i.vb() == s.phi && i.va() != s.phi && matches!(i.sub, 1 | 2 | 4 | 8) {
                    known += 1;
                }
                seen += 1;
                v = self.f.next(v);
            }
        }
        seen < 60 && known == self.s.uses[s.phi.ix()]
    }
    /// If `v` is a counter that started a step lower (`shifts`): what to add to its register to get it.
    fn lowered(&self, v: Val) -> Option<i32> {
        self.s.shifted.iter().find(|s| s.0 == v).map(|s| s.1)
    }
    /// If `v` is a counter already stepped here: its new value, and what to add to get the old one.
    fn stepped(&self, v: Val) -> Option<(Val, i64)> {
        if self.stepping {
            return None;
        }
        if let Some(x) = self.past(v) {
            return Some(x);
        }
        let s = self.steps.iter().find(|s| s.phi == v)?;
        let by = s.by?;
        (self.s.pos[self.at.ix()] >= self.s.pos[s.at.ix()] && self.at != s.next).then_some((s.next, -by))
    }
    /// The instructions collected so far, in reverse, become those of a block.
    fn close(&mut self, b: usize) {
        let start = self.s.code.len() as u32;
        if self.s.rev.is_empty() {
            self.s.code.push(MInst::new(O::NOP, Size::D));
        }
        self.s.code.extend(self.s.rev.drain(..).rev());
        self.s.blocks[b].code = (start, self.s.code.len() as u32);
    }
    fn flush(&mut self) {
        let s = &mut *self.s;
        s.rev.extend(s.seq.drain(..).rev());
    }
    /// A new block as hot as `freq` in the loop of the current one.
    fn new_block(&mut self, freq: f32) -> u32 {
        let t = self.s.blocks[self.cur as usize];
        self.s.blocks.push(Tmp { ir: NONE, header: false, phis: (0, 0), live_in: 0, pad: None, term: Term::End, succs: (0, 0), code: (0, 0), freq, lp: t.lp });
        self.s.blocks.len() as u32 - 1
    }
    /// Cuts the current block here: what is already selected (`seq` included) moves to a new block, which is returned. The
    /// current one goes on with what comes before, without an end yet: [`Isel::end`].
    fn cut(&mut self) -> u32 {
        self.flush();
        let cur = self.cur as usize;
        let n = self.new_block(self.s.blocks[cur].freq) as usize;
        self.s.blocks[n].term = self.s.blocks[cur].term;
        self.s.blocks[n].succs = self.s.blocks[cur].succs;
        let (a, b) = self.s.blocks[n].succs;
        for e in &mut self.m.edges[a as usize..b as usize] {
            e.from = n as u32;
        }
        self.close(n);
        self.s.blocks[cur].term = Term::End;
        self.s.blocks[cur].succs = (0, 0);
        n as u32
    }
    /// Gives an end to block `b`: edges (target, probability, phi inputs).
    fn end(&mut self, b: u32, term: Term, to: &[(u32, f32, u32)]) {
        let start = self.m.edges.len() as u32;
        self.m.edges.extend(to.iter().map(|&(to, prob, args)| Edge { from: b, to, prob, args }));
        self.s.blocks[b as usize].term = term;
        self.s.blocks[b as usize].succs = (start, start + to.len() as u32);
    }
    /// A block made of `seq` alone.
    fn fill(&mut self, b: u32) {
        let start = self.s.code.len() as u32;
        if self.s.seq.is_empty() {
            self.s.code.push(MInst::new(O::NOP, Size::D));
        }
        let s = &mut *self.s;
        s.code.append(&mut s.seq);
        s.blocks[b as usize].code = (start, s.code.len() as u32);
    }
    /// Inputs of the phis of `to` when coming from `from`.
    fn phi_args(&mut self, from: Block, to: Block) -> Res<u32> {
        self.x87_phi_args(from, to)?;
        let (p0, p1) = self.s.phi_at[to.ix()];
        let mut args = Vec::with_capacity((p1 - p0) as usize);
        for k in p0..p1 {
            let p = self.s.phi_vals[k as usize];
            let v = self.f.phi_from(p, from).ok_or("x64: phi without an entry for a predecessor")?;
            let mut r = self.phi_input(v)?;
            // One that starts a step lower: see `shifts`. (On the way back, that is what the step has made.)
            if let Some(&(_, by)) = self.s.shifted.iter().find(|s| s.0 == p)
                && self.s.cfg.order[from.ix()] < self.s.cfg.order[to.ix()]
            {
                let sz = wide(self.f.ty(p));
                if let Some(k) = self.f.as_iconst(v) {
                    let k = k.wrapping_sub(by as i64 as u64);
                    self.m.remat.push(MInst::movi(R::NONE, if sz == Size::D { k as u32 as u64 } else { k }));
                    r = R::remat(self.m.remat.len() as u32 - 1);
                } else if r.is_some() {
                    let d = self.gpr(sz);
                    self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr::base(r, by.wrapping_neg())));
                    r = d;
                }
            }
            args.push(r);
        }
        let start = self.m.args.len() as u32;
        self.m.args.extend_from_slice(&args);
        Ok(start)
    }
    fn phi_input(&mut self, v: Val) -> Res<R> {
        let i = *self.f.inst(v);
        Ok(match i.op {
            Op::Undef | Op::Poison if i.ty != Ty::I1 => R::NONE,
            op if op.is_const() => {
                // Made on the edge. (`seq` only serves to build the instruction.)
                let n = self.s.seq.len();
                let r = self.materialize(v)?;
                if self.s.seq.len() == n + 1 {
                    let i = self.s.seq.pop().unwrap();
                    self.m.remat.push(i);
                    R::remat(self.m.remat.len() as u32 - 1)
                } else {
                    r
                }
            }
            Op::Alloca if !i.flags.has(Fl::DYNAMIC) && i.sub <= 4 => {
                let i = MInst::new(O::LEA, Size::Q).mem(Addr::base(R::FRAME, self.s.alloca[v.ix()]));
                self.m.remat.push(i);
                R::remat(self.m.remat.len() as u32 - 1)
            }
            Op::Gep if i.vb().is_none() && self.in_frame(v).is_some() => {
                let i = MInst::new(O::LEA, Size::Q).mem(Addr::base(R::FRAME, self.in_frame(v).unwrap()));
                self.m.remat.push(i);
                R::remat(self.m.remat.len() as u32 - 1)
            }
            Op::Add | Op::Or | Op::Gep if self.left_behind(v) => self.here(v)?,
            _ => self.reg(v)?,
        })
    }

    // ---- emitting ----

    #[inline]
    fn emit(&mut self, i: MInst) {
        let place = self.f.debug.as_ref().map_or(0, |d| d.at(self.at));
        self.s.seq.push(MInst { place, ..i });
    }
    /// A copy as the result of an operation of this size: a 32-bit one leaves nothing in the top half, as `bits` says.
    fn copy_low(&mut self, d: R, a: R, sz: Size) {
        self.emit(if sz == Size::D { MInst::new(O::MOVZX, Size::D).d(d).b(a) } else { MInst::copy(d, a) });
    }
    fn new_reg(&mut self, ty: Ty) -> R {
        let (x, s) = class_of(ty);
        self.m.ymm |= s == 5;
        self.m.vreg(x, s)
    }
    fn gpr(&mut self, sz: Size) -> R {
        self.m.vreg(false, if sz == Size::Q { 3 } else { 2 })
    }
    fn xmm(&mut self) -> R {
        self.m.vreg(true, 4)
    }
    /// The register of an instruction's result, asked for or not.
    fn vreg_of(&mut self, v: Val) -> R {
        let r = self.s.vmap[v.ix()];
        if r.is_some() {
            return r;
        }
        let ty = self.f.ty(v);
        // A mask is as wide as what was compared.
        let ty = if self.is_mask(ty) { self.mask_type(v).unwrap_or(ty) } else { ty };
        let r = self.new_reg(ty);
        self.s.vmap[v.ix()] = r;
        r
    }
    /// Another name of the same register contents, whatever the bits above its type.
    fn same(&self, v: Val) -> Option<Val> {
        let i = self.f.inst(v);
        match i.op {
            Op::Freeze if self.freezes_undef(v) => None,
            Op::Freeze | Op::PtrToInt | Op::IntToPtr => {
                let s = i.va();
                let k = self.f.ty(s);
                (!k.is_agg() && k.bits() >= i.ty.bits() || i.op == Op::Freeze && !k.is_agg()).then_some(s)
            }
            Op::BitCast => {
                let k = self.f.ty(i.va());
                let mask = |t: Ty| t.is_vec() && t.scalar() == Ty::I1;
                (class_of(k).0 == class_of(i.ty).0 && !mask(k) && !mask(i.ty) && k != Ty::F80 && i.ty != Ty::F80).then_some(i.va())
            }
            // An i1 is 0 or 1 in its register.
            Op::Trunc if !i.ty.is_vec() && (i.ty != Ty::I1 || self.bits(i.va(), 0) <= 1) => Some(i.va()),
            Op::ZExt if !i.ty.is_vec() => {
                let s = i.va();
                (self.bits(s, 0) <= self.f.ty(s).bits()).then_some(s)
            }
            Op::Shuffle => self.low_part(v),
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::Expect | Intrinsic::LaunderInvariant | Intrinsic::StripInvariant => Some(self.f.args(v)[0]),
                _ => None,
            },
            _ => None,
        }
    }
    /// Is it a freeze of nothing? All its users must see one value, although each use of an undefined constant takes any register.
    fn freezes_undef(&self, v: Val) -> bool {
        let i = self.f.inst(v);
        i.op == Op::Freeze && !i.ty.is_agg() && !self.is_mask(i.ty) && i.ty != Ty::F80 && matches!(self.f.op(self.origin(i.va())), Op::Undef | Op::Poison)
    }
    /// Follows [`Isel::same`].
    fn origin(&self, mut v: Val) -> Val {
        while let Some(s) = self.same(v) {
            v = s;
        }
        v
    }
    /// The register that holds a value: asks for it if it is an instruction, makes it if it is a constant.
    fn reg(&mut self, v: Val) -> Res<R> {
        let v = self.origin(v);
        let i = self.f.inst(v);
        if i.op.is_const() {
            return self.const_reg(v);
        }
        if i.ty == Ty::F80 {
            return Err("x64: x86_fp80 value in a register".into());
        }
        if i.op == Op::Phi
            && let Some(r) = self.past_reg(v)?
        {
            return Ok(r);
        }
        if let Some(by) = self.lowered(v) {
            let sz = wide(i.ty);
            let (d, a) = (self.gpr(sz), self.vreg_of(v));
            self.emit(MInst::new(O::LEA, sz).d(d).mem(Addr::base(a, by)));
            return Ok(d);
        }
        if i.op == Op::Alloca && !i.flags.has(Fl::DYNAMIC) && i.sub <= 4 {
            let d = self.m.vreg(false, 3);
            let i = MInst::new(O::LEA, Size::Q).d(d).mem(Addr::base(R::FRAME, self.s.alloca[v.ix()]));
            self.remat(d, i);
            self.emit(i);
            return Ok(d);
        }
        Ok(self.vreg_of(v))
    }
    /// Marks a register as one that `i` can compute again anywhere.
    fn remat(&mut self, d: R, i: MInst) {
        self.m.remat.push(i);
        self.m.vregs[d.v()].remat = self.m.remat.len() as u32;
    }

    // ---- constants ----

    /// A constant in a register. In a loop, it is made once before the loop: the allocator makes it again nearer if registers
    /// are scarce.
    fn const_reg(&mut self, v: Val) -> Res<R> {
        let i = self.f.inst(v);
        if matches!(i.op, Op::Undef | Op::Poison) && i.ty != Ty::I1 {
            let d = self.new_reg(i.ty);
            self.emit(MInst::new(O::UNDEF, Size::D).d(d));
            return Ok(d);
        }
        if i.op == Op::SymAddr {
            let (s, off) = (Sym(i.a), i.sym_off());
            if self.ctx.sym(s).tls == Tls::No && off != 0 && !(self.is_near(s) && off as i32 as i64 == off) {
                // The address itself is shared, its offset is not.
                let base = self.hoist((s.0, NONE), |this| this.symbol(s, 0))?;
                return self.add_offset(base, off);
            }
            if self.ctx.sym(s).tls == Tls::No && off == 0 {
                // (The same key as the base of an address in it.)
                return self.hoist((s.0, NONE), |this| this.symbol(s, 0));
            }
        }
        self.hoist((v.0, 0), |this| this.materialize(v))
    }
    /// Makes a constant before the loops around, once.
    fn hoist(&mut self, key: (u32, u32), make: impl FnOnce(&mut Self) -> Res<R>) -> Res<R> {
        let home = self.home();
        if home.is_none() {
            return self.share(key, make);
        }
        let key = (key.0, key.1, home.0);
        if let Some(&r) = self.s.consts.get(&key) {
            return Ok(r);
        }
        let n = self.s.seq.len();
        let r = make(self)?;
        // Only what is a single instruction moves (the others would have to be hoisted in order).
        if self.s.seq.len() == n + 1 {
            let i = self.s.seq.pop().unwrap();
            self.s.hoisted.push((self.s.hoist_at[home.ix()], i));
            self.s.hoist_at[home.ix()] = self.s.hoisted.len() as u32 - 1;
            self.s.consts.insert(key, r);
        }
        Ok(r)
    }
    /// Out of loops: one register for all the uses of a constant between two calls, made right above the first of them. (Blocks are selected from the end: each new
    /// use takes the instruction with it.)
    fn share(&mut self, key: (u32, u32), make: impl FnOnce(&mut Self) -> Res<R>) -> Res<R> {
        /// Farther than this, a register is worth more than an instruction.
        const FAR: usize = 48;
        let op = self.f.op(self.at);
        let plain = op.is_int_bin() || matches!(op, Op::Load | Op::Store | Op::Gep | Op::FAdd | Op::FSub | Op::FMul | Op::FDiv | Op::FNeg | Op::ZExt | Op::SExt | Op::Trunc);
        if !plain || self.edge || self.s.off & 65536 != 0 {
            return make(self);
        }
        if let Some(k) = self.shared.iter().position(|s| s.key == key && s.cur == self.cur) {
            let Shared { made: i, at, .. } = self.shared[k];
            if self.s.seq.iter().any(|x| x.d == i.d) {
                return Ok(i.d);
            }
            let end = self.s.rev.len();
            if end - at.min(end) <= FAR
                && let Some(n) = (at..end).find(|&n| self.s.rev[n].d == i.d)
            {
                self.s.rev[n] = MInst::new(O::NOP, Size::D);
                self.shared[k].at = end;
                self.emit(i);
                return Ok(i.d);
            }
            self.shared.swap_remove(k);
        }
        let n = self.s.seq.len();
        let r = make(self)?;
        if self.s.seq.len() == n + 1 && self.s.seq[n].d == r {
            self.shared.push(Shared { key, cur: self.cur, made: self.s.seq[n], at: self.s.rev.len() });
        }
        Ok(r)
    }
    /// The block right before the outermost loop around the current block.
    fn home(&self) -> Block {
        if self.s.off & 32 != 0 {
            return Block::NONE;
        }
        let mut l = self.loops.of[self.blk.ix()];
        if l == NONE {
            return Block::NONE;
        }
        while self.loops.loops[l as usize].parent != NONE {
            l = self.loops.loops[l as usize].parent;
        }
        let h = self.loops.loops[l as usize].header;
        let d = self.dom.idom[h.ix()];
        // A block that ends with a call that may throw has nothing after it; one inside another cycle gains nothing.
        if d == h || self.f.op(self.f.term(d)) == Op::Invoke { Block::NONE } else { d }
    }
    /// Emits what makes a constant, in one instruction whenever possible.
    fn materialize(&mut self, v: Val) -> Res<R> {
        let i = *self.f.inst(v);
        let d = match i.op {
            Op::IConst => {
                let d = self.new_reg(i.ty);
                let i = MInst::movi(d, i.imm());
                self.remat(d, i);
                self.emit(i);
                d
            }
            // An i1 is 0 or 1 in its register, even when nobody knows which.
            Op::Undef | Op::Poison if i.ty == Ty::I1 => {
                let d = self.new_reg(i.ty);
                let i = MInst::movi(d, 0);
                self.remat(d, i);
                self.emit(i);
                d
            }
            Op::Zero if class_of(i.ty).0 => self.vzero(i.ty),
            Op::FConst if i.imm() == 0 => self.vzero(i.ty),
            Op::FConst => {
                let a = self.pool(&i.imm().to_le_bytes()[..i.ty.store_bytes() as usize]);
                self.load_xmm(i.ty, a)
            }
            Op::SymAddr => return self.symbol(Sym(i.a), i.sym_off()),
            Op::BlockAddr => {
                if Sym(i.a) != self.f.sym {
                    return Err("x64: address of a block of another function".into());
                }
                let n = self.symref(MemKind::Label, i.b);
                let d = self.m.vreg(false, 3);
                let i = MInst::new(O::LEA, Size::Q).d(d).mem(Addr::sym(n, 0));
                self.remat(d, i);
                self.emit(i);
                d
            }
            Op::WConst | Op::AggConst if i.ty.is_vec() || i.ty == Ty::F128 => self.vector_const(v)?,
            Op::Undef | Op::Poison => {
                let d = self.new_reg(i.ty);
                self.emit(MInst::new(O::UNDEF, Size::D).d(d));
                d
            }
            _ => return Err(format!("x64: constant {:?} of type {:?}", i.op, i.ty)),
        };
        Ok(d)
    }
    fn vzero(&mut self, ty: Ty) -> R {
        let d = self.new_reg(ty);
        let i = MInst::new(O::VZERO, Size::D).d(d);
        self.remat(d, i);
        self.emit(i);
        d
    }
    /// Loads a value of a vector-register type from an address that never changes.
    fn load_xmm(&mut self, ty: Ty, a: Addr) -> R {
        let d = self.new_reg(ty);
        let i = self.load_op(ty, true).d(d).mem(a);
        self.remat(d, i);
        self.emit(i);
        d
    }
    fn symref(&mut self, kind: MemKind, id: u32) -> u32 {
        let k = SymRef { kind, id };
        let next = self.m.syms.len() as u32;
        let n = *self.s.syms.entry(k).or_insert(next);
        if n == next {
            self.m.syms.push(k);
        }
        n
    }
    /// The address of constant bytes in the pool.
    fn pool(&mut self, bytes: &[u8]) -> Addr {
        let id = match self.s.pool.get(bytes) {
            Some(&n) => n,
            None => {
                let off = self.m.const_bytes.len() as u32;
                self.m.const_bytes.extend_from_slice(bytes);
                self.m.consts.push((off, bytes.len() as u32));
                let n = self.m.consts.len() as u32 - 1;
                self.s.pool.insert(bytes.to_vec(), n);
                n
            }
        };
        let n = self.symref(MemKind::Const, id);
        Addr::sym(n, 0)
    }
    /// Is the symbol in the object being linked for sure, so that `[rip + symbol]` works?
    fn is_near(&self, s: Sym) -> bool {
        let y = self.ctx.sym(s);
        if y.linkage == Linkage::ExternWeak {
            return false;
        }
        y.dso_local || y.linkage.is_local() || y.visibility != Visibility::Default || !self.pic || self.exe && !y.is_decl()
    }
    /// The address of a symbol, not thread-local.
    fn symbol(&mut self, s: Sym, off: i64) -> Res<R> {
        if self.ctx.sym(s).tls != Tls::No {
            return self.tls_address(s, off);
        }
        let d = self.m.vreg(false, 3);
        if self.is_near(s) && off as i32 as i64 == off {
            let n = self.symref(MemKind::Sym, s.0);
            let i = MInst::new(O::LEA, Size::Q).d(d).mem(Addr::sym(n, off as i32));
            self.remat(d, i);
            self.emit(i);
            return Ok(d);
        }
        let n = self.symref(MemKind::Got, s.0);
        let i = MInst::new(O::LD, Size::Q).d(d).mem(Addr::sym(n, 0));
        self.remat(d, i);
        self.emit(i);
        self.add_offset(d, off)
    }
    fn add_offset(&mut self, a: R, off: i64) -> Res<R> {
        if off == 0 {
            return Ok(a);
        }
        let d = self.m.vreg(false, 3);
        if off as i32 as i64 == off {
            self.emit(MInst::new(O::ADD, Size::Q).d(d).a(a).i(off as i32));
        } else {
            let t = self.m.vreg(false, 3);
            self.emit(MInst::movi(t, off as u64));
            self.emit(MInst::new(O::ADD, Size::Q).d(d).a(a).b(t));
        }
        Ok(d)
    }

    // ---- facts ----

    /// The constant second operand of an integer operation or comparison (any other instruction: `None`).
    fn rhs(&self, i: &Inst) -> Option<u64> {
        if i.op.is_int_bin() || i.op == Op::ICmp { self.f.as_iconst(i.vb()) } else { None }
    }
    /// The bytes of a constant without symbols; undefined lanes are zero.
    fn const_bytes(&self, v: Val) -> Option<Vec<u8>> {
        let i = self.f.inst(v);
        if i.op != Op::AggConst || !i.ty.is_vec() {
            return self.f.const_bytes(v);
        }
        let bits = i.ty.scalar().bits() as usize;
        let mut out = vec![0u8; i.ty.store_bytes() as usize];
        for (k, &l) in self.f.extra_vals(i.a, i.b).iter().enumerate() {
            let b = match self.f.op(l) {
                Op::Undef | Op::Poison => continue,
                _ => self.f.const_bytes(l)?,
            };
            if bits < 8 {
                out[k / 8] |= (b[0] & 1) << (k % 8);
            } else {
                out[k * bits / 8..(k + 1) * bits / 8].copy_from_slice(&b[..bits / 8]);
            }
        }
        Some(out)
    }
    /// A constant as the bytes it has in memory or in a register: an i1 is 0 or 1 there, the others are sign-extended.
    fn stored_const(&self, v: Val) -> Option<i64> {
        if self.f.ty(v) == Ty::I1 { self.f.as_iconst(v).map(|c| c as i64) } else { self.f.as_sconst(v) }
    }
    fn rhs_signed(&self, i: &Inst) -> Option<i64> {
        if i.op.is_int_bin() || i.op == Op::ICmp { self.f.as_sconst(i.vb()) } else { None }
    }

    /// How many low bits of the register of a value can be set: everything above is known to be zero.
    fn bits(&self, v: Val, depth: u32) -> u32 {
        let i = self.f.inst(v);
        let n = i.ty.bits();
        if n > 64 || i.ty.is_vec() || i.ty.is_float() {
            return 64;
        }
        // 32-bit instructions clear the top half; narrow types are computed on 32 bits.
        let whole = if n <= 32 { 32 } else { 64 };
        if self.s.off & 64 != 0 && i.op != Op::IConst {
            return if matches!(i.op, Op::ICmp | Op::FCmp) || n == 1 { 1 } else { 64 };
        }
        if depth > 5 {
            return if self.clears(i) { whole } else { 64 };
        }
        let go = |v: Val| self.bits(v, depth + 1);
        let len = |c: u64| 64 - c.leading_zeros();
        match i.op {
            Op::IConst => len(i.imm()),
            Op::ICmp | Op::FCmp => 1,
            Op::Param => {
                if n == 1 || n < 32 && self.comes_extended(i.a as usize) { n } else { 64 }
            }
            // An i1 is a byte 0 or 1 in memory.
            Op::Load => n,
            Op::And => go(i.va()).min(go(i.vb())).min(whole),
            Op::Or | Op::Xor => match self.f.as_iconst(i.vb()) {
                Some(c) => go(i.va()).max(len(c)).min(whole),
                None => go(i.va()).max(go(i.vb())).min(whole),
            },
            Op::Add if n >= 32 => (go(i.va()).max(go(i.vb())) + 1).min(whole),
            Op::Mul if n >= 32 => (go(i.va()).saturating_add(go(i.vb()))).min(whole),
            Op::Shl if n >= 32 => match self.f.as_iconst(i.vb()) {
                Some(c) if c < 64 => (go(i.va()) + c as u32).min(whole),
                _ => whole,
            },
            Op::LShr => match self.f.as_iconst(i.vb()) {
                Some(c) => go(i.va()).min(n).saturating_sub(c as u32),
                None => n.min(go(i.va())),
            },
            Op::UDiv => n.min(go(i.va())),
            Op::URem => n.min(go(i.va())).min(go(i.vb())),
            Op::ZExt => {
                let s = self.f.ty(i.va()).bits();
                go(i.va()).min(s)
            }
            Op::Trunc if n == 1 => 1,
            Op::Trunc => go(i.va()),
            Op::Freeze => go(i.va()),
            Op::Select if self.select_wraps(i) => whole,
            Op::Select => go(i.vb()).max(go(i.vc())).min(whole),
            Op::Phi => {
                if n == 1 {
                    return 1;
                }
                if i.b > 8 || depth > 3 {
                    return 64;
                }
                self.f.phi_pairs(v).map(|p| if p.0 == v { 0 } else { self.phi_arg_bits(p.0, v, depth + 2) }).max().unwrap_or(0)
            }
            Op::Intrin => match Intrinsic::from(i.sub) {
                Intrinsic::Ctpop | Intrinsic::Ctlz | Intrinsic::Cttz => 7.min(whole),
                Intrinsic::Expect => go(self.f.args(v)[0]),
                Intrinsic::UMin => go(self.f.args(v)[0]).min(go(self.f.args(v)[1])).min(whole),
                _ if n == 1 => 1,
                _ if n == 32 => 32,
                _ => 64,
            },
            Op::Call | Op::Invoke | Op::ExtractValue | Op::Asm | Op::CmpXchg | Op::AtomicRmw if n == 1 => 1,
            Op::ExtractValue if self.f.op(i.va()) == Op::Intrin && n == 32 => 32,
            // (A carry: set in a register that was cleared.)
            Op::ExtractValue if n == 8 && i.b == 0 && self.f.op(i.va()) == Op::Intrin && self.is_carry_op(i.va()) => 1,
            Op::ExtractElt if n < 32 => n,
            // Between two integers it is only another name: see `same`.
            Op::BitCast if self.f.ty(i.va()).is_int() => go(i.va()),
            _ => if self.clears(i) { whole } else { 64 },
        }
    }
    /// `_addcarry_u64` and the like, which legal also makes of wide sums.
    pub(super) fn is_carry_op(&self, v: Val) -> bool {
        use Intrinsic::*;
        matches!(Intrinsic::from(self.f.inst(v).sub), X86Addcarry32 | X86Addcarry64 | X86Subborrow32 | X86Subborrow64)
    }
    /// Is this a choice between two narrow constants that `select` makes with an addition that carries out of the type
    /// (`c ? 3 : 255` on 8 bits is 255 + 4 * c)?
    fn select_wraps(&self, i: &Inst) -> bool {
        let n = i.ty.bits();
        match (self.f.as_iconst(i.vb()), self.f.as_iconst(i.vc())) {
            (Some(x), Some(y)) if n > 1 && n < 32 => (sext(trunc(x.wrapping_sub(y), n), n) > 0) != (x > y),
            _ => false,
        }
    }
    /// The same for an input of phi `p`: what comes from adding a constant to the phi itself stays a 32-bit result.
    fn phi_arg_bits(&self, v: Val, p: Val, depth: u32) -> u32 {
        let i = self.f.inst(v);
        if i.ty.bits() >= 32 && self.clears(i) && (i.va() == p || i.vb() == p) {
            return if i.ty.bits() == 32 { 32 } else { 64 };
        }
        self.bits(v, depth)
    }
    /// Is the result made by an instruction that clears bits 32 to 63 (for a type of 32 bits)?
    fn clears(&self, i: &Inst) -> bool {
        i.op.is_int_bin() || matches!(i.op, Op::Load | Op::Select | Op::SExt | Op::FpToSi | Op::FpToUi | Op::ICmp | Op::FCmp | Op::ExtractElt)
            || i.op == Op::BitCast
    }

    /// Does something other than `user` still need this value in a register?
    fn single(&self, v: Val) -> bool {
        self.s.uses[v.ix()] == 1
    }

    // ---- one instruction ----

    /// Has an effect of its own.
    fn must(&self, v: Val, i: &Inst) -> bool {
        // Fields and x87 values are not asked for through `vmap`.
        if i.ty == Ty::F80 && i.op != Op::ExtractValue && self.s.uses[v.ix()] > 0 {
            return true;
        }
        match i.op {
            Op::Store | Op::Fence | Op::CmpXchg | Op::AtomicRmw | Op::MemCpy | Op::MemMove | Op::MemSet | Op::Call | Op::Asm
            | Op::VaArg | Op::Invoke | Op::LandingPad => true,
            Op::Load => i.flags.has(Fl::VOLATILE) || i.mem().order > Order::Monotonic,
            Op::Intrin => Intrinsic::from(i.sub).effect() == Effect::Effect,
            Op::Alloca => i.flags.has(Fl::DYNAMIC),
            _ => false,
        }
    }

    fn inst(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        if i.ty == Ty::F80 {
            return self.x87_inst(v);
        }
        match i.op {
            Op::Nop | Op::Param => {}
            op if op.is_int_bin() && i.ty.is_vec() => self.vec_bin(v)?,
            op if op.is_int_bin() => self.int_bin(v)?,
            op if op.is_float_bin() => self.float_bin(v)?,
            Op::FNeg => self.fneg(v)?,
            Op::ICmp | Op::FCmp if i.ty.is_vec() => self.vec_cmp(v)?,
            Op::ICmp | Op::FCmp => {
                let d = self.vreg_of(v);
                self.set_bool(v, d)?;
            }
            Op::Select => self.select(v)?,
            Op::Freeze if self.freezes_undef(v) => {
                let d = self.vreg_of(v);
                self.emit(if class_of(i.ty).0 { MInst::new(O::VZERO, Size::D).d(d) } else { MInst::movi(d, 0) });
            }
            Op::Freeze | Op::PtrToInt | Op::IntToPtr => self.copy_of(v)?,
            Op::Trunc => self.trunc(v)?,
            Op::ZExt | Op::SExt => self.extend(v)?,
            Op::FpToUi | Op::FpToSi | Op::UiToFp | Op::SiToFp | Op::FpTrunc | Op::FpExt => self.convert(v)?,
            Op::BitCast => self.bitcast(v)?,
            Op::Alloca => self.alloca(v)?,
            Op::Load => self.load(v)?,
            Op::Store => self.store(v)?,
            Op::Gep => self.gep(v)?,
            Op::Fence => {
                if i.mem().order == Order::SeqCst && !i.mem().single {
                    self.emit(MInst::new(O::FIXED, Size::D).i(zeus_obj::Fixed::Mfence as i32));
                }
            }
            Op::CmpXchg => self.cmpxchg(v)?,
            Op::AtomicRmw => self.atomic_rmw(v)?,
            Op::MemCpy | Op::MemMove => self.memcpy(v)?,
            Op::MemSet => self.memset(v)?,
            Op::ExtractValue => {
                // Tells the producer which register wants the field.
                let d = self.vreg_of(v);
                let from = self.origin_agg(i.va());
                if self.f.op(from).is_const() || self.f.op(from) == Op::InsertValue {
                    return Err("x64: extractvalue of a made aggregate".into());
                }
                // (Any register: it only says that the instruction is needed.)
                self.s.vmap[from.ix()] = R::FS;
                if let Some(&first) = self.s.fields.get(&(from.0, i.b)) {
                    self.emit(MInst::copy(d, first));
                } else {
                    self.s.fields.insert((from.0, i.b), d);
                }
            }
            Op::InsertValue => {}
            Op::ExtractElt => self.extract_elt(v)?,
            Op::InsertElt => self.insert_elt(v)?,
            Op::Shuffle => self.shuffle(v)?,
            Op::Call => self.call(v)?,
            Op::Asm => self.inline_asm(v)?,
            Op::Intrin => self.intrinsic(v)?,
            Op::LandingPad => self.landing_pad(v)?,
            Op::VaArg => return Err("x64: va_arg must be expanded by the front end".into()),
            _ => return Err(format!("x64: unexpected {:?}", i.op)),
        }
        Ok(())
    }
    fn origin_agg(&self, mut v: Val) -> Val {
        while self.f.op(v) == Op::Freeze {
            v = self.f.inst(v).va();
        }
        v
    }
    /// The register asked for a field of an aggregate result, if any.
    fn field(&mut self, v: Val, n: u32) -> Option<R> {
        self.s.fields.get(&(v.0, n)).copied()
    }
    /// A value that was asked for although it is another name of a register (its users saw it before that was known).
    fn copy_of(&mut self, v: Val) -> Res {
        let d = self.vreg_of(v);
        let a = self.reg(self.f.inst(v).va())?;
        self.emit(MInst::copy(d, a));
        Ok(())
    }
    /// Vector instruction with its usual shape.
    fn v3(&mut self, op: V, d: R, a: R, b: impl Into<Src>) {
        self.emit(MInst::new(O::v(Shape::V3, op), Size::Q).d(d).a(a).src(b));
    }
    fn v2(&mut self, op: V, d: R, b: impl Into<Src>) {
        self.emit(MInst::new(O::v(Shape::V2, op), Size::Q).d(d).src(b));
    }
}

/// Puts the blocks in their final order and builds the arrays of the [`MFunc`].
pub fn finish(m: &mut MFunc, s: &mut Scratch, order: &[u32]) {
    let mut place = vec![NONE; s.blocks.len()];
    for (k, &b) in order.iter().enumerate() {
        place[b as usize] = k as u32;
    }
    m.insts.reserve(s.code.len());
    // Edges are regrouped by source, in the new order.
    let edges = std::mem::take(&mut m.edges);
    let mut renum = vec![NONE; edges.len()];
    for &b in order {
        let t = &s.blocks[b as usize];
        let first = m.insts.len() as u32;
        m.insts.extend_from_slice(&s.code[t.code.0 as usize..t.code.1 as usize]);
        let start = m.edges.len() as u32;
        for e in t.succs.0..t.succs.1 {
            renum[e as usize] = m.edges.len() as u32;
            let x = edges[e as usize];
            m.edges.push(Edge { from: place[x.from as usize], to: place[x.to as usize], ..x });
        }
        m.blocks.push(MBlock {
            first,
            end: m.insts.len() as u32,
            succs: (start, m.edges.len() as u32),
            preds: (0, 0),
            phis: t.phis,
            term: t.term,
            freq: t.freq,
            lp: t.lp,
            header: t.header,
            live_in: t.live_in,
            pad: t.pad,
            ir: t.ir,
        });
    }
    for t in &mut m.tables {
        t.iter_mut().for_each(|e| *e = renum[*e as usize]);
        // Its jump was in a block that nothing reaches. Its address may still be asked for: it went out of a loop.
        if t.contains(&NONE) {
            t.clear();
        }
    }
    for c in &mut m.calls {
        if c.unwind != NONE {
            c.unwind = renum[c.unwind as usize];
        }
    }
    let mut count = vec![0u32; m.blocks.len() + 1];
    for e in &m.edges {
        count[e.to as usize + 1] += 1;
    }
    for b in 0..m.blocks.len() {
        count[b + 1] += count[b];
        m.blocks[b].preds = (count[b], count[b]);
    }
    m.preds.resize(m.edges.len(), 0);
    for (n, e) in m.edges.iter().enumerate() {
        let p = &mut m.blocks[e.to as usize].preds;
        m.preds[p.1 as usize] = n as u32;
        p.1 += 1;
    }
}

impl Scratch {
    /// Blocks and edges, for the layout.
    pub fn graph(&self) -> impl Iterator<Item = (f32, Term, (u32, u32))> + '_ {
        self.blocks.iter().map(|b| (b.freq, b.term, b.succs))
    }
}
