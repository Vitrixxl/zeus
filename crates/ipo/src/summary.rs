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
    /// Parameters that make it cheaper when something is known of them.
    pub(crate) useful: cost::Useful,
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
/// A global, a stack slot, fresh memory.
pub(crate) const LOCAL: u64 = 1 << 62;
/// Parameters followed one by one.
pub(crate) const TRACKED: u32 = 62;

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
        if s.never.is_some() {
            return s;
        }
        s.freq = Freq::new(ctx, f, cfg, loops).block;
        s.rpo.clone_from(&cfg.rpo);
        (s.size, s.useful) = cost::body(ctx, f, &cfg.rpo);
        let noalias = |p: &Param| p.attrs.has(ParamAttr::NOALIAS) && !p.attrs.any(ParamAttr::BYVAL);
        if sig.param_attrs.iter().filter(|p| noalias(p)).count() > 0 && s.size < cost::HUGE {
            let mut o = Origins::default();
            o.run(ctx, f, &cfg.rpo);
            s.captured = o.captured;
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
        Some("marked noinline")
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

/// Where the pointers of a function come from: a set of parameters, [`LOCAL`] and [`UNKNOWN`].
#[derive(Default)]
pub(crate) struct Origins {
    pub of: Vec<u64>,
    /// Origins that are stored, passed or returned: their address may be read back from somewhere.
    pub captured: u64,
}

impl Origins {
    pub fn run(&mut self, ctx: &Ctx, f: &Func, rpo: &[Block]) {
        self.of.clear();
        self.of.resize(f.insts.len(), 0);
        self.captured = 0;
        for (n, i) in f.insts.iter().enumerate() {
            self.of[n] = match i.op {
                Op::Param if i.a < TRACKED => 1 << i.a,
                Op::Param => UNKNOWN,
                Op::SymAddr => LOCAL,
                Op::BlockAddr | Op::AggConst => UNKNOWN,
                _ => 0,
            };
        }
        // Loops may need a few rounds; sets only grow.
        let mut round = 0;
        loop {
            let mut changed = false;
            for &b in rpo {
                for v in f.block_insts(b) {
                    let i = f.inst(v);
                    let o = match i.op {
                        Op::Alloca => LOCAL,
                        Op::Phi | Op::Select | Op::Gep | Op::Freeze | Op::PtrToInt | Op::IntToPtr | Op::BitCast | Op::Add | Op::Sub
                        | Op::And | Op::Or | Op::Trunc | Op::ZExt | Op::SExt | Op::InsertValue | Op::ExtractValue | Op::InsertElt
                        | Op::ExtractElt | Op::Shuffle | Op::Xor | Op::Mul | Op::Shl | Op::LShr | Op::AShr => {
                            let mut o = 0;
                            f.each_operand(v, |x| o |= self.of[x.ix()]);
                            if i.op == Op::Gep {
                                // The index of a pointer is not where it points from.
                                o = self.of[i.va().ix()];
                            }
                            if i.op == Op::IntToPtr && o == 0 { UNKNOWN } else { o }
                        }
                        Op::Call | Op::Invoke => {
                            let fresh = i.call_attrs().has(FnAttr::ALLOC)
                                || ctx.get_sig(SigId(i.c)).ret_attr.attrs.has(ParamAttr::NOALIAS);
                            if fresh { LOCAL } else { UNKNOWN }
                        }
                        Op::ICmp | Op::FCmp => 0,
                        _ if i.ty.is_void() => 0,
                        _ => UNKNOWN,
                    };
                    if o & !self.of[v.ix()] != 0 {
                        self.of[v.ix()] |= o;
                        changed = true;
                    }
                }
            }
            round += 1;
            if !changed {
                break;
            }
            if round == 8 {
                self.of.iter_mut().for_each(|o| *o |= UNKNOWN);
                self.captured = !0;
                return;
            }
        }
        // Captures need the final sets.
        self.captured = 0;
        for &b in rpo {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                match i.op {
                    Op::Store => self.captured |= self.of[i.va().ix()],
                    Op::Ret if i.va().is_some() => self.captured |= self.of[i.va().ix()],
                    Op::CmpXchg => self.captured |= self.of[i.vc().ix()],
                    Op::AtomicRmw => self.captured |= self.of[i.vb().ix()],
                    Op::Call | Op::Invoke => self.call(ctx, f, v),
                    Op::Asm => f.args(v).iter().for_each(|a| self.captured |= self.of[a.ix()]),
                    Op::Intrin if !Intrinsic::from(i.sub).is_pure() => {
                        if !matches!(
                            Intrinsic::from(i.sub),
                            Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::Assume | Intrinsic::Prefetch | Intrinsic::MaskedLoad
                        ) {
                            f.args(v).iter().for_each(|a| self.captured |= self.of[a.ix()]);
                        }
                    }
                    _ => {}
                }
            }
        }
    }
    fn call(&mut self, ctx: &Ctx, f: &Func, v: Val) {
        let sig = ctx.get_sig(SigId(f.inst(v).c));
        for (k, a) in f.args(v).iter().enumerate() {
            if !sig.attr(k).attrs.any(ParamAttr::NOCAPTURE | ParamAttr::BYVAL) {
                self.captured |= self.of[a.ix()];
            }
        }
    }
}
