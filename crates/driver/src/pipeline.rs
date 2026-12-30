//! From bitcode to an object: which passes run, in what order.
use crate::{jobs, words};
use zeus_ir::util::Set;
use zeus_ir::{Ctx, Feat, Func, Linkage, Module, Op, Sym, SymKind, Target, Val, Visibility};
use zeus_loops::{self as loops, LoopOpt};
use zeus_nest::Nest;
use zeus_opt::{self as opt, Opt};
use std::sync::Mutex;
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use std::time::Instant;

#[derive(Copy, Clone, PartialEq, Eq, Debug, Default)]
pub enum Emit {
    #[default]
    Object,
    Asm,
    Ll,
}

#[derive(Clone, Debug)]
pub struct Options {
    pub level: u8,
    pub emit: Emit,
    pub cpu: Option<String>,
    pub attrs: String,
    pub pic: bool,
    pub exe: bool,
    /// Nothing else is in the executable but shared libraries: no object compiled elsewhere can call us or see our variables.
    pub whole: bool,
    pub threads: usize,
    pub time: bool,
    pub time_passes: bool,
    pub verify: bool,
    pub max_passes: Option<u64>,
    pub only_func: Option<String>,
    pub profile: Vec<String>,
    pub instrument: bool,
    /// Where the program with counters writes its profile, unless $ZEUS_PROFILE says otherwise.
    pub profile_to: String,
    /// Link Zeus's memory allocator in.
    pub alloc: bool,
    /// Asked by name: also in a program that may open a library with RTLD_DEEPBIND.
    pub alloc_anyway: bool,
    /// Leave out where the code comes from, even if the bitcode says it.
    pub strip: bool,
    /// Options given through a linker, parsed late.
    pub extra: Vec<String>,
    /// Names of the linker's `--wrap`.
    pub wrap: Vec<String>,
}

impl Default for Options {
    fn default() -> Options {
        Options {
            level: 3,
            emit: Emit::Object,
            cpu: None,
            attrs: String::new(),
            pic: true,
            exe: false,
            whole: false,
            threads: 0,
            time: false,
            time_passes: false,
            verify: false,
            max_passes: None,
            only_func: None,
            profile: Vec::new(),
            instrument: false,
            profile_to: "zeus.prof".into(),
            alloc: false,
            alloc_anyway: false,
            strip: false,
            extra: Vec::new(),
            wrap: Vec::new(),
        }
    }
}

impl Options {
    pub fn option(&mut self, a: &str) -> Result<(), String> {
        let (name, value) = a.split_once('=').map_or((a, None), |(n, v)| (n, Some(v)));
        let number = || value.and_then(|v| v.parse::<u64>().ok()).ok_or_else(|| format!("{name}: expected a number"));
        let text = || value.map(String::from).ok_or_else(|| format!("{name}: missing value"));
        match name {
            "-O0" => self.level = 0,
            "-O1" => self.level = 1,
            "-O2" => self.level = 2,
            "-O3" | "-O" => self.level = 3,
            "-c" | "-filetype" => self.emit = if value == Some("asm") { Emit::Asm } else { Emit::Object },
            "-S" => self.emit = Emit::Asm,
            "--emit-ll" => self.emit = Emit::Ll,
            "-march" | "-mcpu" => self.cpu = Some(text()?),
            "-mattr" => self.attrs = text()?,
            "-fno-pic" => self.pic = false,
            "-fPIC" | "-fPIE" => self.pic = true,
            "--threads" => self.threads = number()? as usize,
            "--time" => self.time = true,
            "--time-passes" => self.time_passes = true,
            "--verify" => self.verify = true,
            "--passes" => {
                self.max_passes = Some(number()?);
                self.threads = 1;
            }
            "--only-func" => self.only_func = Some(text()?),
            "--profile" => self.profile.push(text()?),
            "--instrument" => {
                self.instrument = true;
                if let Some(v) = value {
                    self.profile_to = v.into();
                }
            }
            "--alloc" => (self.alloc, self.alloc_anyway) = (true, true),
            "--no-alloc" => self.alloc = false,
            _ => return Err(format!("unknown option {a}")),
        }
        Ok(())
    }
    /// Threads to run now.
    fn threads(&self) -> usize {
        match self.threads {
            0 => jobs::threads(std::thread::available_parallelism().map_or(1, |n| n.get())),
            n => n,
        }
    }
    pub fn target(&self) -> Result<Target, String> {
        let feat = match self.cpu.as_deref().unwrap_or("x86-64") {
            "x86-64" | "generic" | "x86-64-v1" => Feat::NONE,
            "x86-64-v2" => Feat::V2,
            "x86-64-v3" | "x86-64-v4" | "haswell" | "skylake" | "alderlake" | "znver3" | "znver4" | "znver5" => Feat::V3,
            "native" => Feat::native(),
            c => return Err(format!("unknown processor {c} (known: x86-64, x86-64-v2, x86-64-v3, native)")),
        };
        Ok(Target { feat: feat.parse(&self.attrs), pic: self.pic, exe: self.exe })
    }
}

/// A symbol of a bitcode file, for the linker.
pub struct Named {
    pub name: Vec<u8>,
    pub defined: bool,
    /// Another definition may win.
    pub weak: bool,
}

pub use zeus_bc::is_bitcode;

pub fn symbols(bitcode: &[u8]) -> Result<Vec<Named>, String> {
    let file = zeus_bc::File::open(bitcode)?;
    let mut out = Vec::new();
    for i in 0..file.len() {
        out.extend(file.symbols(i)?.into_iter().map(|s| Named {
            weak: s.linkage.is_weak() || s.linkage == Linkage::Common,
            defined: s.defined && s.linkage != Linkage::AvailableExternally,
            name: s.name.to_vec(),
        }));
    }
    Ok(out)
}

/// Prints how long each step took, when asked.
struct Clock {
    on: bool,
    start: Instant,
    last: Instant,
}

impl Clock {
    /// How much there is to do from here on.
    fn size(&self, m: &Module, what: &str) {
        if self.on {
            let n: usize = m.funcs.iter().map(|f| f.insts.len()).sum();
            eprintln!("{:>9} functions, {n} instructions {what}", m.funcs.len());
        }
    }
    fn step(&mut self, name: &str) {
        if self.on {
            let now = Instant::now();
            eprintln!("{:>9.2} ms  {name}", (now - self.last).as_secs_f64() * 1e3);
            self.last = now;
        }
    }
}

/// What each thread keeps from one function to the next.
#[derive(Default)]
struct Scratch {
    opt: Opt,
    loops: LoopOpt,
    nest: Nest,
    code: zeus_x64::Scratch,
}

/// Counts pass runs, checks the IR after each if asked, and skips what `--passes` and `--only-func` rule out.
struct Guard<'a> {
    o: &'a Options,
    runs: AtomicU64,
    failure: Mutex<Option<String>>,
    /// With `--time-passes`: for each pass, how often it ran and for how long; then the steps of `opt`.
    times: Mutex<Vec<(String, u64, f64)>>,
}

impl Drop for Guard<'_> {
    fn drop(&mut self) {
        let mut t = std::mem::take(&mut *self.times.lock().unwrap());
        t.sort_by(|a, b| b.2.total_cmp(&a.2));
        for (name, n, s) in t {
            eprintln!("{:9.2} ms {n:8}  {name}", s * 1e3);
        }
    }
}

impl Guard<'_> {
    fn pass(&self, ctx: &Ctx, f: &mut Func, name: &str, run: impl FnOnce(&mut Func)) {
        if self.o.time_passes {
            let t = Instant::now();
            run(f);
            return self.add(name, 1, t.elapsed().as_secs_f64());
        }
        if self.o.max_passes.is_none() && self.o.only_func.is_none() && !self.o.verify {
            return run(f);
        }
        if let Some(only) = &self.o.only_func
            && !String::from_utf8_lossy(ctx.name(f.sym)).contains(only.as_str())
        {
            return;
        }
        let n = self.runs.fetch_add(1, Relaxed) + 1;
        if let Some(max) = self.o.max_passes {
            if n > max {
                return;
            }
            if n == max {
                eprintln!("last pass: {name} on {}", String::from_utf8_lossy(ctx.name(f.sym)));
            }
        }
        run(f);
        // Until the driver adds the tables this pass asks for, their names lead nowhere: the next pass checks.
        if self.o.verify
            && name != "opt late"
            && let Err(e) = zeus_ir::verify_func(ctx, f)
        {
            let mut first = self.failure.lock().unwrap();
            first.get_or_insert_with(|| {
                format!("invalid IR after {name} (pass {n}) in {}: {e}", String::from_utf8_lossy(ctx.name(f.sym)))
            });
        }
    }
    /// The same for a pass over the module: whether to run it.
    fn on_module(&self, name: &str) -> bool {
        if self.o.max_passes.is_none() {
            return self.o.only_func.is_none();
        }
        let (n, max) = (self.runs.fetch_add(1, Relaxed) + 1, self.o.max_passes.unwrap());
        if n == max {
            eprintln!("last pass: {name}");
        }
        n <= max
    }
    fn add(&self, name: &str, n: u64, s: f64) {
        let mut l = self.times.lock().unwrap();
        match l.iter_mut().find(|x| x.0 == name) {
            Some(x) => (x.1, x.2) = (x.1 + n, x.2 + s),
            None => l.push((name.into(), n, s)),
        }
    }
    /// Runs `opt`, and counts each of its steps apart when asked.
    fn opt(&self, ctx: &Ctx, f: &mut Func, o: &mut Opt, phase: opt::Phase) -> Vec<opt::Pending> {
        o.timing = self.o.time_passes;
        let r = o.run(ctx, f, phase);
        for (name, s) in o.times.drain(..) {
            self.add(&format!("    {phase:?}: {name}"), 1, s);
        }
        r
    }
    fn check(&self) -> Result<(), String> {
        self.failure.lock().unwrap().take().map_or(Ok(()), Err)
    }
}

/// How the rest of a program sees the symbols of the modules compiled together.
pub struct Seen<'a> {
    /// Must stay visible.
    pub visible: &'a dyn Fn(&[u8]) -> bool,
    /// Defined by an object made elsewhere, which wins over ours.
    pub native: &'a dyn Fn(&[u8]) -> bool,
    /// Also defined by a shared library: it must use ours.
    pub shared: &'a dyn Fn(&[u8]) -> bool,
}

/// The definitions a shared library has too, and that must be one with it: a variable has one value, `malloc` one heap, a function one
/// address. Only an inline function of C++ whose address nothing looks at can exist twice: both copies do the same.
fn shared_with(m: &Module, shared: &dyn Fn(&[u8]) -> bool) -> Set<Vec<u8>> {
    let ctx = &m.ctx;
    let mut both = vec![false; ctx.syms.len()];
    let mut inline = 0;
    for (b, s) in both.iter_mut().zip(&ctx.syms) {
        *b = !s.linkage.is_local() && !s.is_decl() && s.visibility != Visibility::Hidden && shared(ctx.bytes(s.name));
        inline += (*b && twice(s)) as usize;
    }
    let mut seen = vec![false; ctx.syms.len()];
    if inline > 0 {
        fn values(f: &Func, v: Val, seen: &mut [bool]) {
            let i = f.inst(v);
            match i.op {
                Op::SymAddr => seen[i.a as usize] = true,
                Op::AggConst => f.extra_vals(i.a, i.b).iter().for_each(|&x| values(f, x, seen)),
                _ => {}
            }
        }
        for f in &m.funcs {
            for &b in &f.layout {
                for v in f.block_insts(b) {
                    let mut callee = matches!(f.op(v), Op::Call | Op::Invoke) && f.callee_sym(v).is_some();
                    // The function called is the first operand.
                    f.each_operand(v, |o| {
                        if !std::mem::take(&mut callee) {
                            values(f, o, &mut seen);
                        }
                    });
                }
            }
        }
        for (i, s) in ctx.syms.iter().enumerate() {
            match s.kind {
                // What a table of virtual functions holds is called, never compared.
                SymKind::Data { .. } if !ctx.bytes(s.name).starts_with(b"_ZTV") => {
                    ctx.init_relocs(Sym(i as u32)).iter().for_each(|r| seen[r.sym.0 as usize] = true);
                }
                SymKind::Alias { target, .. } => seen[target.0 as usize] = true,
                _ => {}
            }
        }
    }
    let one = |i: &usize| both[*i] && (seen[*i] || !twice(&ctx.syms[*i]));
    (0..both.len()).filter(one).map(|i| ctx.bytes(ctx.syms[i].name).to_vec()).collect()
}

/// An inline function: every definition of it is the same.
fn twice(s: &zeus_ir::Symbol) -> bool {
    matches!(s.kind, SymKind::Func { .. }) && matches!(s.linkage, Linkage::LinkOnceOdr | Linkage::WeakOdr)
}

/// The linker's `--wrap=x`, for what never reaches the linker as an undefined symbol: `x` means `__wrap_x` in the modules that do not
/// define it, and `__real_x` means `x`. When `x` is not one of ours, the linker does the second half.
fn wrap(modules: &mut [Module], names: &[String]) {
    for name in names.iter().map(String::as_bytes) {
        let (wrapper, real) = ([b"__wrap_", name].concat(), [b"__real_", name].concat());
        let is = |m: &Module, s: &zeus_ir::Symbol, n: &[u8]| !s.linkage.is_local() && m.ctx.bytes(s.name) == n;
        let ours = modules.iter().any(|m| m.ctx.syms.iter().any(|s| !s.is_decl() && is(m, s, name)));
        for m in modules.iter_mut() {
            let find = |n: &[u8]| m.ctx.syms.iter().position(|s| s.is_decl() && is(m, s, n));
            let (uses, calls_real) = (find(name), find(&real).filter(|_| ours));
            for (at, to) in [(uses, &wrapper[..]), (calls_real, name)] {
                if let Some(i) = at {
                    m.ctx.syms[i].name = m.ctx.str(to);
                }
            }
        }
    }
}

/// Compiles modules as one program.
pub fn whole_program(inputs: &[(&str, &[u8])], options: &Options, seen: &Seen) -> Result<Vec<u8>, String> {
    let now = Instant::now();
    let modules = read(inputs, options)?.into_iter().flatten().collect();
    compile(modules, now, options, seen)
}

/// The same once they are read, which began at `start`.
pub fn compile(mut modules: Vec<Module>, start: Instant, options: &Options, seen: &Seen) -> Result<Vec<u8>, String> {
    let mut o = options.clone();
    for e in &options.extra {
        o.option(e)?;
    }
    let target = o.target()?;
    let _loan = jobs::Loan;
    let threads = || o.threads();
    let mut clock = Clock { on: o.time, start, last: start };
    words::rename_locals(&mut modules);
    if !o.wrap.is_empty() {
        wrap(&mut modules, &o.wrap);
        // Two names of one module may have become the same: only the merge puts them together.
        modules.push(Module::default());
    }
    clock.step("read");
    let mut m = if modules.len() == 1 { modules.pop().unwrap() } else { zeus_ipo::link(modules, threads(), seen.native)? };
    clock.step("link modules");
    clock.size(&m, "read");
    let mut spoken = Set::default();
    words::of(&m, &mut spoken);
    if !spoken.is_empty() {
        for i in 0..m.ctx.syms.len() {
            let s = &m.ctx.syms[i];
            let used = s.used || !s.is_decl() && spoken.contains(m.ctx.bytes(s.name));
            m.ctx.syms[i].used = used;
        }
    }
    if o.instrument {
        zeus_ipo::profile::instrument(&mut m, &o.profile_to);
    } else if !o.profile.is_empty() {
        let mut data = Vec::new();
        for p in &o.profile {
            data.extend(std::fs::read(p).map_err(|e| format!("{p}: {e}"))?);
        }
        zeus_ipo::profile::apply(&mut m, &zeus_ipo::profile::Profile::read(&data)?);
    }
    let shared = shared_with(&m, seen.shared);
    zeus_ipo::internalize(&mut m, |n| (seen.visible)(n) || shared.contains(n));

    let guard = Guard { o: &o, runs: AtomicU64::new(0), failure: Mutex::new(None), times: Mutex::default() };
    if o.level > 0 {
        if zeus_ipo::remove_dead(&mut m) {
            clock.step("remove what nothing reaches");
        }
        clock.size(&m, "reached");
        optimize(&mut m, &o, &target, &threads, &guard, &mut clock)?;
    } else {
        zeus_ipo::inline_always(&mut m, &zeus_ipo::Options { level: 0, threads: threads(), ..Default::default() });
        zeus_ipo::drop_copies(&mut m);
    }
    if o.emit == Emit::Ll {
        return Ok(zeus_ir::print(&m).into_bytes());
    }
    emit(&mut m, &o, &target, threads(), &mut clock)
}

/// The modules of each file.
pub fn read(inputs: &[(&str, &[u8])], options: &Options) -> Result<Vec<Vec<Module>>, String> {
    let mut o = options.clone();
    for e in &options.extra {
        o.option(e)?;
    }
    let threads = o.threads();
    let next = AtomicU64::new(0);
    let results: Vec<Mutex<Result<Vec<Module>, String>>> = inputs.iter().map(|_| Mutex::new(Ok(vec![]))).collect();
    // Many small files: one thread each. A few big ones: threads inside.
    let outer = threads.min(inputs.len());
    let inner = (threads / outer.max(1)).max(1);
    std::thread::scope(|s| {
        for _ in 0..outer {
            s.spawn(|| {
                loop {
                    let i = next.fetch_add(1, Relaxed) as usize;
                    let Some(&(name, data)) = inputs.get(i) else { break };
                    *results[i].lock().unwrap() = read_one(data, inner, !options.strip).map_err(|e| format!("{name}: {e}"));
                }
            });
        }
    });
    results.into_iter().map(|r| r.into_inner().unwrap()).collect()
}

fn read_one(data: &[u8], threads: usize, debug: bool) -> Result<Vec<Module>, String> {
    if !is_bitcode(data) {
        return Ok(vec![for_x86(zeus_ll::read(data)?)?]);
    }
    let mut file = zeus_bc::File::open(data)?;
    file.debug = debug;
    (0..file.len()).map(|i| for_x86(file.read(i, threads)?)).collect()
}

/// Refuses code for another processor, whose data layout may well be like ours: a cross-compilation would seem to succeed.
fn for_x86(m: Module) -> Result<Module, String> {
    let triple = m.ctx.bytes(m.ctx.triple);
    let arch = triple.split(|&c| c == b'-').next().unwrap_or_default();
    if matches!(arch, b"" | b"x86_64" | b"x86_64h" | b"amd64") {
        return Ok(m);
    }
    Err(format!("the target {} is not supported: only x86_64", String::from_utf8_lossy(triple)))
}

fn optimize(
    m: &mut Module,
    o: &Options,
    target: &Target,
    threads: &dyn Fn() -> usize,
    guard: &Guard,
    clock: &mut Clock,
) -> Result<(), String> {
    let ipo = zeus_ipo::Options { level: o.level, threads: threads(), whole: o.whole, ..Default::default() };
    let early = |ctx: &Ctx, f: &mut Func, s: &mut Scratch| {
        guard.pass(ctx, f, "opt early", |f| {
            guard.opt(ctx, f, &mut s.opt, opt::Phase::Early);
        });
    };
    let simplify = |ctx: &Ctx, f: &mut Func, s: &mut Scratch| {
        guard.pass(ctx, f, "opt", |f| {
            guard.opt(ctx, f, &mut s.opt, opt::Phase::Main);
        });
        let mut shorter = false;
        guard.pass(ctx, f, "loops tiny", |f| shorter = s.loops.run(ctx, f, target, loops::Phase::Tiny));
        if shorter {
            guard.pass(ctx, f, "opt after tiny loops", |f| {
                guard.opt(ctx, f, &mut s.opt, opt::Phase::Main);
            });
        }
    };
    let late = |ctx: &Ctx, f: &mut Func, s: &mut Scratch| {
        // Where nothing changed, the last run of `opt` still holds: most functions have no loop.
        let mut changed = false;
        guard.pass(ctx, f, "loops canon", |f| changed = s.loops.run(ctx, f, target, loops::Phase::Canon));
        if changed {
            guard.pass(ctx, f, "opt after loops", |f| {
                guard.opt(ctx, f, &mut s.opt, opt::Phase::Main);
            });
        }
    };
    zeus_ipo::run(m, &ipo, &zeus_ipo::Pipelines { early: &early, simplify: &simplify, late: &late })?;
    guard.check()?;
    // Nothing is inlined after this.
    zeus_ipo::drop_copies(m);
    clock.step("optimize");
    clock.size(m, "left to compile");

    if o.level > 1 {
        if guard.on_module("copies for AVX2") {
            zeus_nest::multiversion(m, target);
        }
        zeus_ipo::for_each_func(m, threads(), |ctx, f, s: &mut Scratch| {
            let mut changed = false;
            guard.pass(ctx, f, "nest", |f| changed = s.nest.run(ctx, f, target));
            if changed {
                guard.pass(ctx, f, "opt after nest", |f| {
                    guard.opt(ctx, f, &mut s.opt, opt::Phase::Main);
                });
            }
        });
        guard.check()?;
        clock.step("vectorize");
    }
    if o.alloc && (o.alloc_anyway || !may_open_deep(m)) {
        add_allocator(m, &ipo, threads())?;
        clock.step("allocator");
    }
    let pending = zeus_ipo::map_funcs(m, threads(), |ctx, f, s: &mut Scratch| {
        if o.level > 1 {
            guard.pass(ctx, f, "loops unroll", |f| {
                s.loops.run(ctx, f, target, loops::Phase::Unroll);
            });
        }
        let mut tables = Vec::new();
        guard.pass(ctx, f, "opt late", |f| tables = guard.opt(ctx, f, &mut s.opt, opt::Phase::Late));
        tables
    });
    guard.check()?;
    for (i, tables) in pending.into_iter().enumerate() {
        opt::add_pending(m, i, tables);
    }
    // Once the tables are real symbols: the loop passes look them up.
    zeus_ipo::for_each_func(m, threads(), |ctx, f, s: &mut Scratch| {
        guard.pass(ctx, f, "loops final", |f| {
            s.loops.run(ctx, f, target, loops::Phase::Final);
        });
    });
    guard.check()?;
    clock.step("late optimizations");
    Ok(())
}

/// What the C library's allocator exports: ours replaces all of it, or a block could be freed by the other one.
pub const ALLOCATOR: &[&[u8]] = &[
    b"malloc", b"free", b"calloc", b"realloc", b"reallocarray", b"aligned_alloc", b"memalign", b"posix_memalign", b"valloc",
    b"pvalloc", b"malloc_usable_size", b"cfree",
];

/// Whether the program may open a library with RTLD_DEEPBIND. That library takes `free` from the C library, but gets blocks from the
/// program's `malloc`: `strdup`, which is in the C library, calls it. Only the C library's own allocator goes with that.
fn may_open_deep(m: &Module) -> bool {
    const RTLD_DEEPBIND: u64 = 8;
    let Some(dlopen) = m.ctx.syms.iter().position(|s| m.ctx.bytes(s.name) == b"dlopen").map(|s| Sym(s as u32)) else { return false };
    let in_code = |f: &Func, v: Val| {
        let call = matches!(f.inst(v).op, Op::Call | Op::Invoke) && f.callee_sym(v) == Some(dlopen);
        let mut named = 0;
        f.each_operand(v, |x| named += (f.inst(x).op == Op::SymAddr && f.inst(x).a == dlopen.0) as u32);
        // More than the call: its address goes somewhere, and we do not see what it is given.
        named > call as u32 || call && f.args(v).get(1).is_none_or(|&x| opt::bits::known(&m.ctx, f, x).zero & RTLD_DEEPBIND == 0)
    };
    m.ctx.relocs.iter().any(|r| r.sym == dlopen)
        || m.funcs.iter().any(|f| f.layout.iter().any(|&b| f.block_insts(b).any(|v| in_code(f, v))))
}

/// Links the allocator in, once the optimizer has made the most of knowing what `malloc` means, then puts its fast paths at
/// the calls that run often.
fn add_allocator(m: &mut Module, ipo: &zeus_ipo::Options, threads: usize) -> Result<(), String> {
    let mut rt = zeus_bc::read(zeus_rt::ALLOC)?;
    zeus_ipo::internalize(&mut rt, |n| ALLOCATOR.contains(&n));
    let opt_run = |phase| move |ctx: &Ctx, f: &mut Func, s: &mut Scratch| drop(s.opt.run(ctx, f, phase));
    let nothing = |_: &Ctx, _: &mut Func, _: &mut Scratch| {};
    zeus_ipo::run(
        &mut rt,
        ipo,
        &zeus_ipo::Pipelines { early: &opt_run(opt::Phase::Early), simplify: &opt_run(opt::Phase::Main), late: &nothing },
    )?;
    let program = std::mem::take(m);
    *m = zeus_ipo::link(vec![program, rt], threads, &|_| false)?;
    zeus_ipo::inline_only(m, ipo, &[b"malloc", b"free", b"calloc", b"realloc"], opt_run(opt::Phase::Main));
    Ok(())
}

fn emit(m: &mut Module, o: &Options, target: &Target, threads: usize, clock: &mut Clock) -> Result<Vec<u8>, String> {
    zeus_legal::prepare(m, target);
    let codes = zeus_ipo::map_funcs(m, threads, |ctx, f, s: &mut Scratch| {
        zeus_legal::run(ctx, f, target)
            .and_then(|_| zeus_x64::compile(ctx, f, target, &mut s.code))
            .map_err(|e| format!("{}: {e}", String::from_utf8_lossy(ctx.name(f.sym))))
    });
    let codes = codes.into_iter().collect::<Result<Vec<_>, _>>()?;
    clock.step("generate code");
    let options = zeus_obj::Options { function_sections: true, data_sections: true, ..Default::default() };
    let object = zeus_obj::write_object(&m.ctx, target, &options, &codes, &[])?;
    clock.step("write object");
    if clock.on {
        eprintln!("{:>9.2} ms  total", clock.start.elapsed().as_secs_f64() * 1e3);
    }
    if o.emit == Emit::Asm {
        return Err("-S: not supported yet; disassemble the object with objdump -d".into());
    }
    Ok(object)
}
