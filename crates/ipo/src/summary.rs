//! What callers need to know about a finished function to decide whether to inline it, and to do it.
use crate::cost;
use zeus_ir::*;

/// Things in a body that inlining must take care of, or that forbid it.
#[derive(Default, Clone)]
pub struct Summary {
    /// Why it can never be inlined.
    pub never: Option<&'static str>,
    /// Cost of its whole body, in the units of [`cost`].
    pub size: u32,
    /// What unrolling its short loops will add to that.
    pub unrolled: u32,
    /// Cost of what one call runs of it: more than `size` with loops, less with branches.
    pub work: f32,
    /// The part of it that only depends on some parameters: see [`cost::repeated`].
    pub(crate) repeated: Vec<(u64, f32)>,
    /// Parameters that make it cheaper when something is known of them.
    pub(crate) useful: cost::Useful,
    /// Instructions a copy of it adds, those that cost nothing included.
    pub insts: u32,
    /// Bytes of its static allocas.
    pub stack: u32,
    pub blocks: u32,
    /// Allocates on the stack as it runs.
    pub dynamic_stack: bool,
    pub calls_itself: bool,
    pub has_resume: bool,
    pub returns_twice: bool,
    /// Runs of each block per call.
    pub freq: Vec<f32>,
    pub rpo: Vec<Block>,
    /// For the parameters marked noalias: what each load and store may point to (see [`origins`]); sorted by value.
    pub origins: Vec<(Val, u64)>,
    /// Parameters whose address may be found in memory.
    pub captured: u64,
    /// Functions it calls that may not be finished when its callers are compiled.
    pub uncertain: Vec<u32>,
}

/// An origin that is neither a parameter nor an object made by the function itself.
pub(crate) const UNKNOWN: u64 = 1 << 63;
/// A variable of the program, memory allocated by the function, one of its stack slots (or a byval copy).
pub(crate) const GLOBAL: u64 = 1 << 62;
pub(crate) const FRESH: u64 = 1 << 61;
pub(crate) const STACK: u64 = 1 << 60;
/// Parameters followed one by one.
pub(crate) const TRACKED: u32 = 60;
pub(crate) const PARAMS: u64 = STACK - 1;

/// The one reason that is only a wish: the body can still be copied.
pub(crate) const NOINLINE: &str = "marked noinline";

impl Summary {
    pub fn new(ctx: &Ctx, f: &Func) -> Summary {
        let cfg = Cfg::new(f);
        let loops = Loops::new(&cfg, &Dom::new(&cfg));
        Summary::with(ctx, f, &cfg, &loops)
    }
    pub fn with(ctx: &Ctx, f: &Func, cfg: &Cfg, loops: &Loops) -> Summary {
        let mut s = Summary { blocks: cfg.rpo.len() as u32, ..Default::default() };
        let sig = ctx.get_sig(f.sig);
        s.never = never(ctx, f, sig);
        for &b in &cfg.rpo {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                s.insts += 1;
                match i.op {
                    Op::Alloca if i.flags.has(Fl::DYNAMIC) => s.dynamic_stack = true,
                    Op::Alloca => s.stack = s.stack.saturating_add(i.a),
                    Op::Resume => s.has_resume = true,
                    Op::Call | Op::Invoke => {
                        s.calls_itself |= f.callee_sym(v) == Some(f.sym);
                        s.returns_twice |= i.call_attrs().has(FnAttr::RETURNS_TWICE);
                        if i.flags.has(Fl::MUSTTAIL) {
                            s.never = Some("musttail call");
                        }
                    }
                    Op::Asm => {
                        let a = &f.asms[i.c as usize];
                        if a.can_unwind {
                            s.never = Some("assembly that unwinds");
                        }
                        // A label defined in it may only appear once in the output.
                        if a.template.windows(2).any(|w| w[0].is_ascii_alphanumeric() && w[1] == b':') && !local_labels(&a.template) {
                            s.never = Some("assembly with a label");
                        }
                    }
                    Op::Intrin => {
                        use Intrinsic::*;
                        match Intrinsic::from(i.sub) {
                            VaStart => s.never = Some("variadic function"),
                            FrameAddress | ReturnAddress | AddressOfReturnAddress => s.never = Some("looks at its own frame"),
                            SetJmp => s.never = Some("setjmp"),
                            _ => {}
                        }
                    }
                    Op::VaArg if sig.vararg => s.never = Some("variadic function"),
                    Op::IndirectBr => s.never = Some("indirect branch"),
                    _ => {}
                }
            }
        }
        if s.never.is_some_and(|n| n != NOINLINE) {
            return s;
        }
        s.freq = Freq::new(ctx, f, cfg, loops).block;
        s.rpo.clone_from(&cfg.rpo);
        let damp = cost::damping(f, loops);
        let freq = &s.freq;
        let often = |b: Block| match loops.of[b.ix()] {
            u32::MAX => freq[b.ix()],
            l => freq[b.ix()] * damp[l as usize],
        };
        (s.size, s.work, s.useful) = cost::body(ctx, f, &cfg.rpo, often);
        if s.size < cost::HUGE {
            s.repeated = cost::repeated(ctx, f, &cfg.rpo, often);
        }
        s.unrolled = cost::unrolled(ctx, f, &cfg.rpo, loops, s.size) - s.size;
        let noalias = |p: &Param| p.attrs.has(ParamAttr::NOALIAS) && !p.attrs.any(ParamAttr::BYVAL);
        if sig.param_attrs.iter().filter(|p| noalias(p)).count() > 0 && s.size < cost::HUGE {
            let mut o = Origins::default();
            o.run(ctx, f, &cfg.rpo);
            s.captured = o.captured | o.returned;
            for v in 0..f.insts.len() as u32 {
                let i = f.inst(Val(v));
                let p = match i.op {
                    Op::Load => i.va(),
                    Op::Store => i.vb(),
                    _ => continue,
                };
                if !f.block_of(Val(v)).is_none() {
                    s.origins.push((Val(v), o.of[p.ix()]));
                }
            }
        }
        s
    }
}

/// `1:` and the like are made to be repeated.
fn local_labels(t: &[u8]) -> bool {
    t.split(|&c| matches!(c, b'\n' | b';')).all(|line| {
        let line = line.trim_ascii_start();
        let n = line.iter().take_while(|c| c.is_ascii_alphanumeric() || matches!(c, b'_' | b'.' | b'$')).count();
        line.get(n) != Some(&b':') || line[..n].iter().all(|c| c.is_ascii_digit())
    })
}

fn never(ctx: &Ctx, f: &Func, sig: &Sig) -> Option<&'static str> {
    let sym = ctx.sym(f.sym);
    if f.attrs.any(FnAttr::NOINLINE | FnAttr::OPTNONE | FnAttr::NAKED) {
        Some(NOINLINE)
    } else if sym.linkage.is_interposable() {
        Some("may be replaced")
    } else if !f.addr_taken.is_empty() {
        Some("address of a block taken")
    } else if sig.vararg {
        Some("variadic function")
    } else if sym.prefix.len != 0 {
        Some("prefix data")
    } else if sig.param_attrs.iter().any(|p| p.attrs.any(ParamAttr::SWIFTERROR | ParamAttr::NEST)) {
        Some("special parameter")
    } else {
        None
    }
}

/// Where the pointers of a function come from: a set of parameters, [`GLOBAL`], [`FRESH`], [`STACK`] and [`UNKNOWN`].
#[derive(Default)]
pub(crate) struct Origins {
    /// By value.
    pub of: Vec<u64>,
    /// What may be found in memory, or known to another function, from some point on.
    pub captured: u64,
    /// What the function may return.
    pub returned: u64,
    phis: Vec<Val>,
}

impl Origins {
    pub fn run(&mut self, ctx: &Ctx, f: &Func, rpo: &[Block]) {
        self.run_with(ctx, f, rpo, &mut |v, k| ctx.get_sig(SigId(f.inst(v).c)).attr(k).attrs);
    }
    /// `param` gives the attributes of an argument of a call: the caller may know more than what is written on it.
    pub fn run_with(&mut self, ctx: &Ctx, f: &Func, rpo: &[Block], param: &mut impl FnMut(Val, usize) -> ParamAttr) {
        let sig = ctx.get_sig(f.sig);
        self.of.clear();
        self.of.resize(f.insts.len(), 0);
        for (n, i) in f.insts.iter().enumerate() {
            self.of[n] = match i.op {
                Op::Param if sig.attr(i.a as usize).attrs.has(ParamAttr::BYVAL) => STACK,
                Op::Param if i.a < TRACKED => 1 << i.a,
                Op::Param => UNKNOWN,
                Op::SymAddr => GLOBAL,
                Op::BlockAddr | Op::AggConst => UNKNOWN,
                _ => 0,
            };
        }
        // In reverse postorder, only phis meet values that come later. Sets only grow: start again as long as one of them does.
        let mut phis = std::mem::take(&mut self.phis);
        phis.clear();
        for round in 0.. {
            let mut changed = false;
            for &b in rpo {
                for v in f.block_insts(b) {
                    let i = f.inst(v);
                    if round == 0 && i.op == Op::Phi && !i.ty.is_float() {
                        phis.push(v);
                    }
                    let o = self.origin(ctx, f, v, param);
                    if o & !self.of[v.ix()] != 0 {
                        self.of[v.ix()] |= o;
                        changed = true;
                    }
                }
            }
            if !changed || !phis.iter().any(|&v| self.origin(ctx, f, v, param) & !self.of[v.ix()] != 0) {
                break;
            }
            if round == 8 {
                self.of.iter_mut().for_each(|o| *o |= UNKNOWN);
                (self.captured, self.returned) = (!0, !0);
                self.phis = phis;
                return;
            }
        }
        self.phis = phis;
        (self.captured, self.returned) = (0, 0);
        for &b in rpo {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                match i.op {
                    Op::Store => self.captured |= self.of[i.va().ix()],
                    Op::Ret if i.va().is_some() => self.returned |= self.of[i.va().ix()],
                    Op::CmpXchg => self.captured |= self.of[i.vc().ix()],
                    Op::AtomicRmw => self.captured |= self.of[i.vb().ix()],
                    Op::Call | Op::Invoke => {
                        for (k, a) in f.args(v).iter().enumerate() {
                            let o = self.of[a.ix()];
                            if o != 0 && !param(v, k).any(ParamAttr::NOCAPTURE | ParamAttr::BYVAL | ParamAttr::RETURNED) {
                                self.captured |= o;
                            }
                        }
                    }
                    Op::Asm => f.args(v).iter().for_each(|a| self.captured |= self.of[a.ix()]),
                    Op::Resume => self.captured |= self.of[i.va().ix()],
                    Op::Intrin if !Intrinsic::from(i.sub).is_pure() => {
                        use Intrinsic::*;
                        if !matches!(
                            Intrinsic::from(i.sub),
                            LifetimeStart | LifetimeEnd | Assume | Prefetch | MaskedLoad | VaStart | VaEnd | VaCopy
                        ) {
                            f.args(v).iter().for_each(|a| self.captured |= self.of[a.ix()]);
                        }
                    }
                    _ => {}
                }
            }
        }
    }
    fn origin(&self, ctx: &Ctx, f: &Func, v: Val, param: &mut impl FnMut(Val, usize) -> ParamAttr) -> u64 {
        let i = f.inst(v);
        match i.op {
            Op::Alloca => STACK,
            // The index of a pointer is not where it points from.
            Op::Gep => self.of[i.va().ix()],
            Op::ICmp | Op::FCmp | Op::Nop => 0,
            Op::Call | Op::Invoke => {
                if i.ty.is_void() {
                    return 0;
                }
                let fresh = i.call_attrs().has(FnAttr::ALLOC) || ctx.get_sig(SigId(i.c)).ret_attr.attrs.has(ParamAttr::NOALIAS);
                if fresh {
                    return FRESH;
                }
                let back = f.args(v).iter().enumerate().find(|(k, _)| param(v, *k).has(ParamAttr::RETURNED));
                back.map_or(UNKNOWN, |(_, a)| self.of[a.ix()])
            }
            op if op == Op::Phi || op == Op::Select || op.is_pure() => {
                let mut o = 0;
                f.each_operand(v, |x| o |= self.of[x.ix()]);
                // An address out of nowhere.
                if i.op == Op::IntToPtr { o | UNKNOWN } else { o }
            }
            _ if i.ty.is_void() => 0,
            _ => UNKNOWN,
        }
    }
}
