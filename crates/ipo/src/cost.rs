//! What code costs, and what is left of a function once its arguments are known. In fifths of a simple machine instruction.
use zeus_ir::util::BitSet;
use zeus_ir::*;

pub(crate) const INST: u32 = 5;
/// Past this, nobody looks at the details.
pub(crate) const HUGE: u32 = 200_000;
const CALL: u32 = 25;

/// Cost of one instruction where nothing is known.
pub(crate) fn unit(ctx: &Ctx, f: &Func, v: Val) -> u32 {
    let i = f.inst(v);
    let wide = |t: Ty| if t.is_vec() || t.bits() > 64 { t.bits().div_ceil(128).max(1) } else { 1 };
    match i.op {
        Op::Nop | Op::Phi | Op::BitCast | Op::PtrToInt | Op::IntToPtr | Op::Trunc | Op::Freeze | Op::ExtractValue | Op::InsertValue
        | Op::Unreachable | Op::Br | Op::Ret | Op::LandingPad | Op::Resume => 0,
        Op::Alloca => if i.flags.has(Fl::DYNAMIC) { 4 * INST } else { 0 },
        // Part of the address of a load or a store, most of the time.
        Op::Gep => if matches!(i.sub, 0 | 1 | 2 | 4 | 8) { 0 } else { INST },
        Op::ZExt if i.ty == Ty::I64 && f.ty(i.va()) == Ty::I32 => 0,
        // A widening of a loaded value is part of the load.
        Op::ZExt | Op::SExt if f.op(i.va()) == Op::Load => 0,
        Op::UDiv | Op::SDiv | Op::URem | Op::SRem => {
            if f.op(i.vb()) == Op::IConst { 2 * INST } else { 4 * INST }
        }
        Op::FRem => CALL + 2 * INST,
        Op::FDiv => 3 * INST * wide(i.ty),
        Op::Call | Op::Invoke => {
            let args = i.b * INST;
            // Copying a byval argument is on the caller.
            let copies: u32 = (ctx.get_sig(SigId(i.c)).param_attrs.iter())
                .map(|p| if p.attrs.has(ParamAttr::BYVAL) { (p.size / 8).min(8) * 2 * INST } else { 0 })
                .sum();
            CALL + INST + args + copies
        }
        Op::Asm => if f.asms[i.c as usize].template.is_empty() { 0 } else { INST },
        Op::Intrin => {
            use Intrinsic::*;
            match Intrinsic::from(i.sub) {
                Assume | Expect | LifetimeStart | LifetimeEnd | IsConstant | ObjectSize | LaunderInvariant | StripInvariant | TypeTest
                | NoAliasScope | EhTypeid | ThreadLocalAddress => 0,
                Sin | Cos | Tan | Asin | Acos | Atan | Atan2 | Sinh | Cosh | Tanh | Pow | Powi | Exp | Exp2 | Exp10 | Log | Log2 | Log10
                | Ldexp | Frexp | SinCos => CALL + 2 * INST,
                _ => INST * wide(i.ty),
            }
        }
        Op::MemCpy | Op::MemMove | Op::MemSet => match f.as_iconst(i.vc()) {
            Some(n) if n <= 128 => ((n as u32).div_ceil(16) * if i.op == Op::MemSet { 1 } else { 2 }).max(1) * INST,
            _ => CALL + 4 * INST,
        },
        Op::Switch => {
            // A jump table, or a few comparisons.
            let n = i.b;
            if n <= 3 { 2 * INST * n } else { (4 * INST + n * 2).min(3 * INST * n) }
        }
        Op::IndirectBr | Op::VaArg => 3 * INST,
        Op::Load => INST * wide(i.ty),
        Op::Store => INST * wide(f.ty(i.va())),
        Op::Fence | Op::CmpXchg | Op::AtomicRmw => 4 * INST,
        Op::ICmp | Op::FCmp => INST * wide(f.ty(i.va())),
        _ => INST * wide(i.ty),
    }
}

/// Cost of a call itself: what inlining saves in any case.
pub(crate) fn call_overhead(ctx: &Ctx, f: &Func, call: Val) -> u32 {
    unit(ctx, f, call)
}

/// What is known of the parameters that can make a body cheaper.
#[derive(Default, Clone, Copy)]
pub(crate) struct Useful {
    /// Something folds when these are constants.
    pub constant: u64,
    /// Loads and stores go away when these point to a stack slot of the caller.
    pub slot: u64,
}

/// How much of the frequency of each loop to believe when weighing a call against its callee: a lone loop of unknown length may as
/// well stop at once, but loops in loops are there to work.
pub(crate) fn damping(f: &Func, loops: &Loops) -> Vec<f32> {
    let mut out: Vec<f32> = Vec::with_capacity(loops.loops.len());
    for (l, lp) in loops.loops.iter().enumerate() {
        let outer = if lp.parent == u32::MAX { 1.0 } else { out[lp.parent as usize] };
        let known = constant_trips(f, loops, l as u32).is_some_and(|t| t.0 <= 64);
        out.push(if known || outer != 1.0 { outer } else { 1.0 / 8.0 });
    }
    out
}

/// Size of a body, what one call runs of it (loops included), and the parameters worth a closer look.
pub(crate) fn body(ctx: &Ctx, f: &Func, rpo: &[Block], freq: impl Fn(Block) -> f32) -> (u32, f32, Useful) {
    let mut size = 0u32;
    let mut work = 0f32;
    let mut useful = Useful::default();
    let bit = |v: Val| if f.op(v) == Op::Param && f.inst(v).a < 64 { 1u64 << f.inst(v).a } else { 0 };
    for &b in rpo {
        let before = size;
        for v in f.block_insts(b) {
            size = size.saturating_add(unit(ctx, f, v));
            let i = f.inst(v);
            match i.op {
                Op::Load | Op::Gep => useful.slot |= bit(i.va()),
                Op::Store => useful.slot |= bit(i.vb()),
                Op::MemCpy | Op::MemMove => useful.slot |= bit(i.va()) | bit(i.vb()),
                Op::MemSet => useful.slot |= bit(i.va()),
                Op::Phi | Op::Ret => continue,
                Op::Call | Op::Invoke => {
                    useful.constant |= bit(f.callee(v));
                    continue;
                }
                _ => {}
            }
            f.each_operand(v, |o| useful.constant |= bit(o));
        }
        work += (size - before) as f32 * freq(b);
    }
    (size, work, useful)
}

/// The work of one call that only depends on some parameters, loads included: (parameters, work). In a loop where these do not change, it is
/// done again at each call, and once when the body is there.
pub(crate) fn repeated(ctx: &Ctx, f: &Func, rpo: &[Block], freq: impl Fn(Block) -> f32) -> Vec<(u64, f32)> {
    /// Depends on something else.
    const VARIES: u64 = 1 << 63;
    const MOST: usize = 12;
    let mut from = vec![0u64; f.insts.len()];
    for (v, i) in f.insts.iter().enumerate().filter(|x| x.1.op == Op::Param) {
        from[v] = if i.a < 63 { 1 << i.a } else { VARIES };
    }
    let mut out: Vec<(u64, f32)> = Vec::new();
    for &b in rpo {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            let same = i.op.is_pure()
                || i.op == Op::Load && !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic
                || i.op == Op::Intrin && Intrinsic::from(i.sub).is_pure();
            let mut m = if same { 0 } else { VARIES };
            f.each_operand(v, |o| m |= from[o.ix()]);
            from[v.ix()] = m;
            if m & VARIES != 0 || m == 0 {
                continue;
            }
            let w = unit(ctx, f, v) as f32 * freq(b);
            match out.iter().position(|x| x.0 == m) {
                Some(k) => out[k].1 += w,
                None if out.len() < MOST => out.push((m, w)),
                None => {}
            }
        }
    }
    out.retain(|x| x.1 > 0.0);
    out
}

/// What `loops` really unrolls whole, about. Past that, up to the limit of [`unrolled`], it depends on what is found in the loop.
pub(crate) const UNROLLED: u32 = 1000;

/// Loops that run a small constant number of times end up unrolled: what a body costs then, when that stays reasonable.
pub(crate) fn unrolled(ctx: &Ctx, f: &Func, rpo: &[Block], loops: &Loops, size: u32) -> u32 {
    const MOST: u64 = 4000;
    if loops.loops.is_empty() {
        return size;
    }
    let mut times: Vec<u64> = Vec::with_capacity(loops.loops.len());
    for (l, lp) in loops.loops.iter().enumerate() {
        let outer = if lp.parent == u32::MAX { 1 } else { times[lp.parent as usize] };
        // Around a loop that stays, nothing gets unrolled either.
        times.push(constant_trips(f, loops, l as u32).map_or(0, |t| outer * t.0).min(MOST));
    }
    let mut total = 0u64;
    for &b in rpo {
        let n = match loops.of[b.ix()] {
            u32::MAX => 1,
            l => times[l as usize].max(1),
        };
        total += n * f.block_insts(b).map(|v| unit(ctx, f, v) as u64).sum::<u64>();
    }
    if total <= MOST { size.max(total as u32) } else { size }
}

/// A value the simulation knows something of.
#[derive(Copy, Clone, PartialEq, Debug, Default)]
pub(crate) enum Known {
    #[default]
    Nothing,
    /// Of 64 bits at most, zero-extended; null too.
    Int(u64),
    Addr(Sym, i64),
    /// A stack slot of the caller given as this argument, plus an offset if it is constant.
    Slot(u8, i64),
    NonNull,
}

/// Runs through a function with what is known of its arguments, without changing anything.
#[derive(Default)]
pub(crate) struct Sim {
    known: Vec<Known>,
    live: BitSet,
    /// By argument: what its memory accesses cost, while they can still vanish.
    slots: Vec<Option<u32>>,
}

/// What [`Sim::run`] found.
#[derive(Default, Debug, Clone, Copy)]
pub(crate) struct Residue {
    /// What is left to run. Stops growing once past the limit.
    pub cost: u32,
    /// Something to add to what one accepts to pay: indirect calls that become direct.
    pub bonus: u32,
    /// No branch left.
    pub straight: bool,
}

enum Step {
    Costs,
    Free(Known),
}

impl Sim {
    pub fn run(&mut self, ctx: &Ctx, g: &Func, rpo: &[Block], args: &[Known], limit: u32) -> Residue {
        self.known.clear();
        self.known.resize(g.insts.len(), Known::Nothing);
        self.live.reset(g.blocks.len());
        self.slots.clear();
        for (k, &a) in args.iter().enumerate() {
            self.known[k] = a;
            self.slots.push(matches!(a, Known::Slot(..)).then_some(0));
        }
        let mut r = Residue { straight: true, ..Default::default() };
        self.live.add(rpo[0].ix());
        for &b in rpo {
            if !self.live.has(b.ix()) {
                continue;
            }
            for v in g.block_insts(b) {
                let i = g.inst(v);
                match i.op {
                    Op::Phi => {
                        self.known[v.ix()] = self.phi(g, v);
                        continue;
                    }
                    Op::CondBr => {
                        if let Known::Int(c) = self.get(g, i.va()) {
                            self.live.add(if c != 0 { i.b } else { i.c } as usize);
                        } else {
                            r.cost += INST;
                            r.straight = false;
                            self.live.add(i.b as usize);
                            self.live.add(i.c as usize);
                        }
                        continue;
                    }
                    Op::Switch => {
                        if let Known::Int(c) = self.get(g, i.va()) {
                            let to = g.switch_cases(v).find(|k| k.0 == c).map_or(g.switch_default(v), |k| k.1);
                            self.live.add(to.ix());
                        } else {
                            r.cost += unit(ctx, g, v);
                            r.straight = false;
                            g.each_succ(v, |s| _ = self.live.add(s.ix()));
                        }
                        continue;
                    }
                    _ => {}
                }
                match self.step(ctx, g, v) {
                    Step::Free(k) => self.known[v.ix()] = k,
                    Step::Costs => {
                        let mut c = self.bulk(ctx, g, v).unwrap_or_else(|| unit(ctx, g, v));
                        if matches!(i.op, Op::Call | Op::Invoke)
                            && g.op(g.callee(v)) != Op::SymAddr
                            && matches!(self.get(g, g.callee(v)), Known::Addr(..))
                        {
                            // It can now be inlined in turn, and no longer goes through a pointer.
                            r.bonus += 3 * CALL;
                        }
                        c += self.escapes(g, v);
                        r.cost = r.cost.saturating_add(c);
                    }
                }
                if i.op.is_term() {
                    g.each_succ(v, |s| _ = self.live.add(s.ix()));
                }
            }
            if r.cost > limit.saturating_add(r.bonus) {
                return r;
            }
        }
        r
    }

    /// Copies, fills and comparisons of memory whose size is known here: a few loads instead of a call. `s.starts_with(b"- ")` is a test of
    /// two bytes.
    fn bulk(&self, ctx: &Ctx, g: &Func, v: Val) -> Option<u32> {
        let i = g.inst(v);
        let size = |v: Val| if let Known::Int(n) = self.get(g, v) { Some(n) } else { None };
        match i.op {
            Op::MemCpy | Op::MemMove | Op::MemSet => {
                let n = size(i.vc()).filter(|&n| n <= 128)? as u32;
                Some((n.div_ceil(16) * if i.op == Op::MemSet { 1 } else { 2 }) * INST)
            }
            Op::Call if i.b >= 3 && !i.call_attrs().has(FnAttr::NOBUILTIN) => {
                let s = g.callee_sym(v)?;
                let args = g.args(v);
                if !ctx.sym(s).is_decl() || !matches!(ctx.name(s), b"memcmp" | b"bcmp") || args.len() != 3 {
                    return None;
                }
                match size(args[2])? {
                    0 => Some(0),
                    n if n <= 8 && n.is_power_of_two() => Some(2 * INST),
                    n if n <= 16 => Some(5 * INST),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn get(&self, g: &Func, v: Val) -> Known {
        let i = g.inst(v);
        match i.op {
            Op::IConst => Known::Int(i.imm()),
            Op::SymAddr => Known::Addr(Sym(i.a), i.sym_off()),
            Op::Alloca => Known::NonNull,
            _ => self.known[v.ix()],
        }
    }
    fn phi(&self, g: &Func, v: Val) -> Known {
        let mut all = None;
        for (x, from) in g.phi_pairs(v) {
            if !self.live.has(from.ix()) {
                continue;
            }
            let k = self.get(g, x);
            match all {
                None => all = Some(k),
                Some(a) if a == k => {}
                Some(_) => return Known::Nothing,
            }
        }
        // An input that comes from later in the function is still unknown, so a loop variable ends up unknown.
        all.unwrap_or(Known::Nothing)
    }
    /// A pointer to a slot used for anything but loads and stores: the slot stays in memory, its accesses count again.
    fn escapes(&mut self, g: &Func, v: Val) -> u32 {
        let (known, slots) = (&self.known, &mut self.slots);
        let mut back = 0;
        g.each_operand(v, |o| {
            if let Known::Slot(k, _) = known[o.ix()] {
                back += slots[k as usize].take().unwrap_or(0);
            }
        });
        back
    }
    fn access(&mut self, ptr: Known, cost: u32) -> bool {
        if let Known::Slot(k, _) = ptr
            && let Some(c) = &mut self.slots[k as usize]
        {
            *c += cost;
            return true;
        }
        false
    }

    fn step(&mut self, ctx: &Ctx, g: &Func, v: Val) -> Step {
        use Known::*;
        let i = g.inst(v);
        let bits = if i.ty.is_int_or_ptr() { i.ty.bits() } else { 0 };
        match i.op {
            op if op.is_int_bin() && bits != 0 && bits <= 64 => {
                let (a, b) = (self.get(g, i.va()), self.get(g, i.vb()));
                match (a, b) {
                    (Int(a), Int(b)) => int_bin(op, a, b, bits).map_or(Step::Costs, |r| Step::Free(Int(r))),
                    (Int(0), _) if matches!(op, Op::Mul | Op::And | Op::Shl | Op::LShr | Op::AShr | Op::UDiv | Op::SDiv) => Step::Free(Int(0)),
                    (_, Int(0)) if matches!(op, Op::Mul | Op::And) => Step::Free(Int(0)),
                    (k, Int(0)) if matches!(op, Op::Add | Op::Sub | Op::Or | Op::Xor | Op::Shl | Op::LShr | Op::AShr) => Step::Free(k),
                    (Int(0), k) if matches!(op, Op::Add | Op::Or | Op::Xor) => Step::Free(k),
                    (k, Int(1)) if matches!(op, Op::Mul | Op::UDiv | Op::SDiv) => Step::Free(k),
                    // Dividing by a known power of two.
                    _ => Step::Costs,
                }
            }
            Op::ICmp if !g.ty(i.va()).is_vec() => {
                let bits = g.ty(i.va()).bits();
                let (a, b) = (self.get(g, i.va()), self.get(g, i.vb()));
                let equal = |yes: bool| match i.ipred() {
                    IPred::Eq => Step::Free(Int(yes as u64)),
                    IPred::Ne => Step::Free(Int(!yes as u64)),
                    _ => Step::Costs,
                };
                match (a, b) {
                    (Int(a), Int(b)) if bits <= 64 => Step::Free(Int(i.ipred().eval(a, b, bits) as u64)),
                    (Slot(..) | NonNull, Int(0)) | (Int(0), Slot(..) | NonNull) => equal(false),
                    (Addr(s, 0), Int(0)) | (Int(0), Addr(s, 0)) if ctx.sym(s).linkage != Linkage::ExternWeak => equal(false),
                    (Addr(s, x), Addr(t, y)) if s == t => equal(x == y),
                    _ => Step::Costs,
                }
            }
            Op::FCmp | Op::FAdd | Op::FSub | Op::FMul | Op::FDiv | Op::FNeg if self.floats(g, v) => Step::Free(Nothing),
            Op::Select => match self.get(g, i.va()) {
                Int(c) => Step::Free(self.get(g, if c != 0 { i.vb() } else { i.vc() })),
                _ => {
                    let (a, b) = (self.get(g, i.vb()), self.get(g, i.vc()));
                    if a == b && a != Nothing { Step::Free(a) } else { Step::Costs }
                }
            },
            Op::Trunc | Op::ZExt | Op::SExt if bits != 0 && bits <= 64 => match self.get(g, i.va()) {
                Int(a) => {
                    let from = g.ty(i.va()).bits();
                    let a = if i.op == Op::SExt { sext(a, from) as u64 } else { a };
                    Step::Free(Int(trunc(a, bits)))
                }
                _ => Step::Costs,
            },
            Op::PtrToInt | Op::IntToPtr | Op::BitCast | Op::Freeze => Step::Free(match self.get(g, i.va()) {
                Int(a) if bits != 0 && bits <= 64 => Int(trunc(a, bits)),
                k @ (Addr(..) | Slot(..) | NonNull) if i.op == Op::Freeze => k,
                Slot(k, _) => {
                    self.slots[k as usize] = None;
                    Nothing
                }
                _ => Nothing,
            }),
            Op::SiToFp | Op::UiToFp | Op::FpExt | Op::FpTrunc | Op::FpToSi | Op::FpToUi => {
                if matches!(self.get(g, i.va()), Int(_)) || g.op(i.va()) == Op::FConst { Step::Free(Nothing) } else { Step::Costs }
            }
            Op::Gep => {
                let index = if i.vb().is_none() { Int(0) } else { self.get(g, i.vb()) };
                let off = match index {
                    Int(x) => Some((x as i64).wrapping_mul(i.sub as i64).wrapping_add(i.disp() as i64)),
                    _ => None,
                };
                Step::Free(match (self.get(g, i.va()), off) {
                    (Addr(s, o), Some(d)) => Addr(s, o.wrapping_add(d)),
                    (Slot(k, o), Some(d)) => Slot(k, o.wrapping_add(d)),
                    (Slot(k, _), None) => {
                        // Indexed by a variable: it stays in memory.
                        return if self.slots[k as usize].is_none() { Step::Free(NonNull) } else {
                            self.known[v.ix()] = NonNull;
                            Step::Costs
                        };
                    }
                    (NonNull, _) if i.flags.has(Fl::INBOUNDS) => NonNull,
                    (Int(a), Some(d)) => Int(a.wrapping_add(d as u64)),
                    _ => Nothing,
                })
            }
            Op::Load if !i.flags.has(Fl::VOLATILE) => {
                let p = self.get(g, i.va());
                if let Addr(s, off) = p
                    && let Some(k) = constant_load(ctx, s, off, i.ty)
                {
                    return Step::Free(k);
                }
                if self.access(p, unit(ctx, g, v)) { Step::Free(Nothing) } else { Step::Costs }
            }
            Op::Store if !i.flags.has(Fl::VOLATILE) => {
                let (x, p) = (self.known[i.va().ix()], self.known[i.vb().ix()]);
                if matches!(x, Slot(..)) {
                    return Step::Costs;
                }
                if self.access(p, unit(ctx, g, v)) { Step::Free(Nothing) } else { Step::Costs }
            }
            Op::Intrin => {
                let what = Intrinsic::from(i.sub);
                if matches!(what, Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::Assume) {
                    return Step::Free(Nothing);
                }
                let all = g.args(v).iter().all(|&a| matches!(self.get(g, a), Int(_)));
                if what == Intrinsic::IsConstant && all {
                    return Step::Free(Int(1));
                }
                if all && what.is_pure() && i.b > 0 { Step::Free(Nothing) } else { Step::Costs }
            }
            _ => Step::Costs,
        }
    }
    fn floats(&self, g: &Func, v: Val) -> bool {
        let mut all = true;
        g.each_operand(v, |o| all &= g.op(o) == Op::FConst);
        all
    }
}

pub(crate) fn int_bin(op: Op, a: u64, b: u64, bits: u32) -> Option<u64> {
    let (sa, sb) = (sext(a, bits), sext(b, bits));
    let shift = b < bits as u64;
    let r = match op {
        Op::Add => a.wrapping_add(b),
        Op::Sub => a.wrapping_sub(b),
        Op::Mul => a.wrapping_mul(b),
        Op::UDiv if b != 0 => a / b,
        Op::URem if b != 0 => a % b,
        Op::SDiv if sb != 0 && sb != -1 => (sa / sb) as u64,
        Op::SRem if sb != 0 && sb != -1 => (sa % sb) as u64,
        Op::Shl if shift => a << b,
        Op::LShr if shift => a >> b,
        Op::AShr if shift => (sa >> b) as u64,
        Op::And => a & b,
        Op::Or => a | b,
        Op::Xor => a ^ b,
        _ => return None,
    };
    Some(trunc(r, bits))
}

/// A load from a variable that never changes.
pub(crate) fn constant_load(ctx: &Ctx, s: Sym, off: i64, ty: Ty) -> Option<Known> {
    let y = ctx.sym(s);
    let SymKind::Data { size, init, constant: true } = y.kind else { return None };
    if y.linkage.is_interposable() || init == Init::Extern {
        return None;
    }
    let n = ty.store_bytes() as u64;
    let off = u64::try_from(off).ok()?;
    if !ty.is_int_or_ptr() || ty.bits() > 64 || off.checked_add(n)? > size {
        return None;
    }
    let relocs = ctx.init_relocs(s);
    let at = relocs.partition_point(|r| r.at + 8 <= off);
    if let Some(r) = relocs.get(at)
        && r.at < off + n
    {
        return (r.at == off && n == 8 && r.kind == DataRelocKind::Abs64).then_some(Known::Addr(r.sym, r.addend));
    }
    let Some(bytes) = ctx.init_bytes(s) else { return Some(Known::Int(0)) };
    let mut w = [0; 8];
    w[..n as usize].copy_from_slice(&bytes[off as usize..(off + n) as usize]);
    Some(Known::Int(trunc(u64::from_le_bytes(w), ty.bits())))
}
