//! `let t = TABLE; t[i]`: a local variable that starts as a copy of a constant and is only read is that constant.
//!
//! The copy need not come before every read: what a read finds before it is undefined, and the constant's bytes will do.
use crate::{alias::arg_attrs, fwd::Fwd};
use zeus_ir::*;

struct Local {
    var: Val,
    /// The constant it is a copy of.
    from: Option<(Sym, i64)>,
    /// To delete: the copies (the same one several times after a loop is unrolled) and the lifetime marks.
    marks: Vec<Val>,
    /// Reads whose alignment is the variable's.
    reads: Vec<Val>,
    /// The alignment (log2) promised to those that receive its address.
    align: u8,
    ok: bool,
}

#[derive(Default)]
pub struct Borrow {
    /// By value: 1 + index of its variable.
    of: Vec<u32>,
    fwd: Fwd,
}

impl Borrow {
    /// Returns true if something changed. No unreachable block must remain.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, cfg: &Cfg) -> bool {
        let source = |f: &Func, i: &Inst| -> Option<(Sym, i64)> {
            let s = f.inst(i.vb());
            let y = ctx.syms.get(s.a as usize).filter(|_| s.op == Op::SymAddr)?;
            let n = f.as_iconst(i.vc())?;
            let to = f.inst(i.va());
            let whole = to.op == Op::Alloca && !to.flags.has(Fl::DYNAMIC) && n == to.a as u64;
            match y.kind {
                SymKind::Data { size, constant: true, .. }
                    if whole && !i.flags.has(Fl::VOLATILE) && y.tls == Tls::No && y.linkage != Linkage::ExternWeak =>
                {
                    let end = s.sym_off().checked_add(n as i64)?;
                    (s.sym_off() >= 0 && end as u64 <= size).then_some((Sym(s.a), s.sym_off()))
                }
                _ => None,
            }
        };
        let mut all: Vec<Local> = Vec::new();
        self.of.clear();
        self.of.resize(f.insts.len(), 0);
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                let i = f.inst(v);
                if i.op == Op::MemCpy && self.of[i.a as usize] == 0 && source(f, i).is_some() {
                    all.push(Local { var: i.va(), from: None, marks: Vec::new(), reads: Vec::new(), align: 0, ok: true });
                    self.of[i.a as usize] = all.len() as u32;
                }
                v = f.next(v);
            }
        }
        if all.is_empty() {
            return false;
        }
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() {
                self.scan(ctx, f, v, &mut all, &source);
                v = f.next(v);
            }
        }
        // Phis read some pointers before the scan saw them: around loops.
        for &b in &cfg.rpo {
            let mut v = f.first(b);
            while v.is_some() && f.op(v) == Op::Phi {
                f.each_operand(v, |o| self.lose(&mut all, o));
                v = f.next(v);
            }
        }
        self.fwd.reset();
        for l in all.iter().filter(|l| l.ok) {
            let Some((s, off)) = l.from else { continue };
            let at = |a: u8| if off == 0 { a } else { a.min(off.trailing_zeros() as u8) };
            let align = at(ctx.sym(s).align);
            if align < l.align {
                continue;
            }
            for &r in &l.reads {
                let i = f.inst_mut(r);
                if i.op == Op::Load {
                    let mut m = i.mem();
                    m.align = m.align.min(align);
                    i.sub = m.pack();
                } else {
                    i.sub = i.sub & 255 | (i.sub >> 8).min(align as u16) << 8;
                }
            }
            for &m in &l.marks {
                f.remove(m);
            }
            let p = f.sym_addr(s, off);
            self.fwd.set(l.var, p);
        }
        if self.fwd.is_empty() {
            return false;
        }
        self.fwd.apply(f);
        true
    }

    fn lose(&self, all: &mut [Local], v: Val) {
        if let Some(&k) = self.of.get(v.ix()).filter(|&&k| k != 0) {
            all[k as usize - 1].ok = false;
        }
    }

    fn scan(&mut self, ctx: &Ctx, f: &Func, v: Val, all: &mut [Local], source: &impl Fn(&Func, &Inst) -> Option<(Sym, i64)>) {
        let i = f.inst(v);
        let of = |s: &Self, o: Val| s.of[o.ix()] as usize;
        match i.op {
            Op::Alloca | Op::Phi => {}
            Op::Gep if of(self, i.va()) != 0 => self.of[v.ix()] = self.of[i.a as usize],
            Op::Load if of(self, i.va()) != 0 => {
                let l = &mut all[of(self, i.va()) - 1];
                l.ok &= !i.flags.has(Fl::VOLATILE) && i.mem().order == Order::NotAtomic;
                l.reads.push(v);
            }
            Op::MemCpy | Op::MemMove => {
                if of(self, i.va()) != 0 {
                    let l = &mut all[of(self, i.va()) - 1];
                    let s = source(f, i);
                    l.ok &= s.is_some() && i.va() == l.var && l.from.is_none_or(|f| Some(f) == s);
                    l.from = s;
                    l.marks.push(v);
                }
                if of(self, i.vb()) != 0 {
                    let l = &mut all[of(self, i.vb()) - 1];
                    l.ok &= !i.flags.has(Fl::VOLATILE);
                    l.reads.push(v);
                }
            }
            Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) => {
                let p = *f.args(v).last().unwrap();
                if of(self, p) != 0 {
                    all[of(self, p) - 1].marks.push(v);
                }
            }
            // Someone else reads it, and keeps nothing.
            Op::Call | Op::Invoke => {
                let args = f.args(v);
                for (k, &o) in args.iter().enumerate() {
                    if of(self, o) != 0 {
                        let a = arg_attrs(ctx, f, v, k);
                        let l = &mut all[of(self, o) - 1];
                        l.ok &= a.has(ParamAttr::NOCAPTURE) && a.any(ParamAttr::READONLY | ParamAttr::READNONE) && !a.has(ParamAttr::RETURNED);
                        l.align = l.align.max(arg_align(ctx, f, v, k));
                    }
                }
                f.each_operand(v, |o| {
                    if !args.contains(&o) {
                        self.lose(all, o);
                    }
                });
            }
            _ => f.each_operand(v, |o| self.lose(all, o)),
        }
    }
}

/// The alignment (log2) that a call, or the function it names, promises for argument `k`.
fn arg_align(ctx: &Ctx, f: &Func, v: Val, k: usize) -> u8 {
    let own = ctx.get_sig(SigId(f.inst(v).c)).attr(k).align;
    match f.callee_sym(v).and_then(|s| ctx.syms.get(s.0 as usize)) {
        Some(Symbol { kind: SymKind::Func { sig, .. }, .. }) => own.max(ctx.get_sig(*sig).attr(k).align),
        _ => own,
    }
}
