//! Scalar optimizations, one function at a time. See `docs/notes/opt.md` for the public API.
pub mod alias;
pub mod automaton;
pub mod bits;
mod borrow;
mod lanes;
mod chains;
mod leaves;
pub mod clean;
pub mod combine;
pub mod compact;
pub mod dce;
pub mod dse;
pub mod flow;
pub mod fold;
pub mod fwd;
pub mod libc;
pub mod linear;
pub mod memory;
pub mod merge;
mod ordering;
pub mod simplify;
pub mod sink;
mod soft;
pub mod sroa;
pub mod ssa;
pub mod tailrec;
pub mod thread;

use zeus_ir::*;

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub enum Phase {
    /// Before inlining: raw code from a front end.
    Early,
    /// After inlining, after the loop passes: everything.
    Main,
    /// Last: also makes lookup tables, drops the assumptions.
    Late,
}

/// A constant to add to the module as a private variable. The k-th one of a function is `Sym(PENDING | k)` in its code.
#[derive(Clone, Debug, PartialEq)]
pub struct Pending {
    pub bytes: Vec<u8>,
    /// Places that hold the address of a symbol, plus an offset.
    pub addresses: Vec<(u64, Sym, i64)>,
    /// log2
    pub align: u8,
}
pub const PENDING: u32 = 1 << 30;

/// The buffers of the passes: keep one per thread, for any function.
#[derive(Default)]
pub struct Opt {
    borrow: borrow::Borrow,
    sroa: sroa::Sroa,
    clean: clean::Clean,
    combine: combine::Combine,
    compact: compact::Compact,
    threader: thread::Threader,
    flow: flow::Flow,
    dse: dse::Dse,
    sink: sink::Sink,
    merge: merge::Merge,
    linear: linear::Linear,
    chains: chains::Chains,
    automaton: automaton::Automaton,
    uses: Vec<u32>,
    stack: Vec<Val>,
    cfg: Cfg,
    dom: Dom,
    /// Fill `times`.
    pub timing: bool,
    /// Steps to run before doing nothing any more, to find the one that breaks a program. `None`: all of them.
    pub budget: Option<u64>,
    /// Print the function before and after the last of them.
    pub report: bool,
    /// Print the function after each step.
    pub trace: bool,
    /// Seconds spent in each step.
    pub times: Vec<(&'static str, f64)>,
}

impl Opt {
    fn step<T: Default>(&mut self, name: &'static str, ctx: &Ctx, f: &mut Func, g: impl FnOnce(&mut Self, &mut Func) -> T) -> T {
        if let Some(n) = &mut self.budget {
            if *n == 0 {
                return T::default();
            }
            *n -= 1;
            if *n == 0 && self.report {
                let before = print_func(ctx, f);
                let r = g(self, f);
                eprintln!("last step: {name}\n{before}\n---- becomes\n{}", print_func(ctx, f));
                return r;
            }
        }
        if cfg!(debug_assertions) && !self.trace {
            let before = f.clone();
            let r = g(self, f);
            if let Err(e) = verify_func(ctx, f) {
                panic!("{name}: {e}\n{}\nwas\n{}", print_func(ctx, f), print_func(ctx, &before));
            }
            return r;
        }
        if self.trace {
            let r = g(self, f);
            eprintln!("---- after {name}\n{}", print_func(ctx, f));
            return r;
        }
        if !self.timing {
            return g(self, f);
        }
        let t = std::time::Instant::now();
        let r = g(self, f);
        let t = t.elapsed().as_secs_f64();
        match self.times.iter_mut().find(|x| x.0 == name) {
            Some(x) => x.1 += t,
            None => self.times.push((name, t)),
        }
        r
    }

    /// See `combine::Combine::log`.
    pub fn log(&mut self) -> Vec<(u32, u32)> {
        std::mem::take(&mut self.combine.log)
    }

    /// Returns the constants to add with [`add_pending`]: only [`Phase::Late`] makes some.
    pub fn run(&mut self, ctx: &Ctx, f: &mut Func, phase: Phase) -> Vec<Pending> {
        if f.layout.is_empty() || f.attrs.has(FnAttr::OPTNONE) {
            return Vec::new();
        }
        self.step("clean", ctx, f, |o, f| o.clean.run(f));
        self.step("sroa", ctx, f, |o, f| o.split_allocas(ctx, f));
        self.step("dce", ctx, f, |o, f| dce::dce(ctx, f, &mut o.uses, &mut o.stack));
        self.step("compact", ctx, f, |o, f| o.compact.run(f));
        if phase == Phase::Late {
            self.step("leaves", ctx, f, |_, f| leaves::peel(ctx, f));
        }
        let opt = combine::Options { last: phase == Phase::Late, partial: phase != Phase::Early };
        self.step("combine", ctx, f, |o, f| o.combine.run_many(ctx, f, opt, 3, &mut o.clean));
        if phase == Phase::Early && self.step("tailrec", ctx, f, |_, f| tailrec::run(ctx, f)) {
            self.step("combine", ctx, f, |o, f| o.combine.run_many(ctx, f, opt, 1, &mut o.clean));
        }
        if phase != Phase::Early {
            self.step("dse", ctx, f, |o, f| o.dead_stores(ctx, f, phase == Phase::Late));
        }
        let last = phase == Phase::Late;
        if last && self.step("automaton", ctx, f, |o, f| o.automaton.run(ctx, f)) {
            self.step("clean", ctx, f, |o, f| o.clean.run(f));
            self.step("combine", ctx, f, |o, f| o.combine.run_many(ctx, f, opt, 2, &mut o.clean));
        }
        for round in 0..2 {
            // A second time only when the first one opened something.
            if round == 1 && self.combine.changes < 3 {
                break;
            }
            let mut changed = self.step("ordering", ctx, f, |_, f| ordering::run(f));
            changed |= self.step("thread", ctx, f, |o, f| o.threader.run(ctx, f));
            changed |= self.step("flow", ctx, f, |o, f| o.flow.run(ctx, f, last));
            if !changed {
                break;
            }
            self.step("clean", ctx, f, |o, f| o.clean.run(f));
            self.step("combine", ctx, f, |o, f| o.combine.run_many(ctx, f, opt, 2, &mut o.clean));
        }
        if last && self.step("linear", ctx, f, |o, f| o.linear.run(ctx, f, &mut o.flow.tables)) {
            self.step("combine", ctx, f, |o, f| o.combine.run_many(ctx, f, opt, 1, &mut o.clean));
        }
        if last {
            self.step("lanes", ctx, f, |_, f| lanes::run(f));
            self.step("chains", ctx, f, |o, f| o.chains.run(f));
        }
        self.step("dce", ctx, f, |o, f| dce::dce(ctx, f, &mut o.uses, &mut o.stack));
        self.step("clean", ctx, f, |o, f| o.clean.run(f));
        if phase != Phase::Early {
            self.step("sink", ctx, f, |o, f| o.sink.run(f));
        }
        if last {
            self.step("returns", ctx, f, |_, f| leaves::returns(f));
        }
        self.flow.take_tables()
    }

    fn dead_stores(&mut self, ctx: &Ctx, f: &mut Func, last: bool) -> bool {
        // The combiner has just run: what it knows of the pointers still holds, only the blocks may have been merged since.
        self.cfg.compute(f);
        let changed = self.dse.run(ctx, f, &self.cfg, &self.combine.alias, &self.combine.libs);
        tailrec::mark(ctx, f, &self.cfg, &self.combine.alias);
        // After the others had their say: a wide store hides the fields from them.
        changed | (last && self.merge.run(ctx, f, &self.combine.alias))
    }

    fn split_allocas(&mut self, ctx: &Ctx, f: &mut Func) -> bool {
        if !f.block_insts(f.entry()).any(|v| f.op(v) == Op::Alloca) {
            return false;
        }
        self.cfg.compute(f);
        let borrowed = self.borrow.run(ctx, f, &self.cfg);
        self.dom.compute(&self.cfg);
        self.sroa.run(ctx, f, &self.cfg, &self.dom) | borrowed
    }
}

/// Adds the constants of function `m.funcs[func]` to the module, and puts their names in its code.
pub fn add_pending(m: &mut Module, func: usize, tables: Vec<Pending>) {
    if tables.is_empty() {
        return;
    }
    let base = m.ctx.name(m.funcs[func].sym).to_vec();
    let mut syms = Vec::with_capacity(tables.len());
    for (k, t) in tables.into_iter().enumerate() {
        let name = [b".Lswitch.", &base[..], b".", k.to_string().as_bytes()].concat();
        let name = m.ctx.str(&name);
        let off = m.ctx.data.len();
        let size = t.bytes.len() as u64;
        m.ctx.data.extend_from_slice(&t.bytes);
        let first = m.ctx.relocs.len() as u32;
        // Their address is in memory now.
        for &(_, s, _) in &t.addresses {
            if let Some(s) = m.ctx.syms.get_mut(s.0 as usize) {
                s.unescaped = false;
            }
        }
        m.ctx.relocs.extend(t.addresses.iter().map(|&(at, sym, addend)| DataReloc { at, sym, addend, kind: DataRelocKind::Abs64 }));
        let init = Init::Bytes { off, relocs: (first, m.ctx.relocs.len() as u32) };
        let mut s = Symbol::new(name, SymKind::Data { size, init, constant: true });
        s.linkage = Linkage::Private;
        s.unnamed_addr = true;
        s.dso_local = true;
        s.align = t.align;
        syms.push(m.ctx.add_sym(s));
    }
    bind_pending(&mut m.funcs[func], &syms);
}

/// Replaces `Sym(PENDING | k)` by `syms[k]`.
pub fn bind_pending(f: &mut Func, syms: &[Sym]) {
    for i in &mut f.insts {
        if i.op == Op::SymAddr && i.a & PENDING != 0 && i.a >> 31 == 0 {
            i.a = syms[(i.a & !PENDING) as usize].0;
        }
    }
    f.rebuild_consts();
}
