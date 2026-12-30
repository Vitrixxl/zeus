//! From bitcode to an object: which passes run, in what order.
use zeus_ir::{Ctx, Feat, Func, Linkage, Module, Target};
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
    pub profile: Option<String>,
    pub instrument: bool,
    /// Link Zeus's memory allocator in.
    pub alloc: bool,
    /// Options given through a linker, parsed late.
    pub extra: Vec<String>,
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
            profile: None,
            instrument: false,
            alloc: false,
            extra: Vec::new(),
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
            "--profile" => self.profile = Some(text()?),
            "--instrument" => self.instrument = true,
            "--alloc" => self.alloc = true,
            "--no-alloc" => self.alloc = false,
            _ => return Err(format!("unknown option {a}")),
        }
        Ok(())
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
pub struct Symbol {
    pub name: Vec<u8>,
    pub defined: bool,
    /// Another definition may win.
    pub weak: bool,
}

pub use zeus_bc::is_bitcode;

pub fn symbols(bitcode: &[u8]) -> Result<Vec<Symbol>, String> {
    let file = zeus_bc::File::open(bitcode)?;
    let mut out = Vec::new();
    for i in 0..file.len() {
        out.extend(file.symbols(i)?.into_iter().map(|s| Symbol {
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

/// Compiles modules as one program. `visible` tells which symbols must stay, `native` which ones an object made elsewhere
/// defines and wins over ours.
pub fn whole_program(
    inputs: &[(&str, &[u8])],
    options: &Options,
    visible: &dyn Fn(&[u8]) -> bool,
    native: &dyn Fn(&[u8]) -> bool,
) -> Result<Vec<u8>, String> {
    let mut o = options.clone();
    for e in &options.extra {
        o.option(e)?;
    }
    let target = o.target()?;
    let threads = match o.threads {
        0 => std::thread::available_parallelism().map_or(1, |n| n.get()),
        n => n,
    };
    let now = Instant::now();
    let mut clock = Clock { on: o.time, start: now, last: now };

    let mut modules = read(inputs, threads)?;
    clock.step("read");
    let mut m = if modules.len() == 1 { modules.pop().unwrap() } else { zeus_ipo::link(modules, threads, native)? };
    clock.step("link modules");
    if o.instrument {
        zeus_ipo::profile::instrument(&mut m, "zeus.prof");
    } else if let Some(p) = &o.profile {
        let data = std::fs::read(p).map_err(|e| format!("{p}: {e}"))?;
        zeus_ipo::profile::apply(&mut m, &zeus_ipo::profile::Profile::read(&data)?);
    }
    zeus_ipo::internalize(&mut m, visible);

    let guard = Guard { o: &o, runs: AtomicU64::new(0), failure: Mutex::new(None), times: Mutex::default() };
    if o.level > 0 {
        optimize(&mut m, &o, &target, threads, &guard, &mut clock)?;
    } else {
        zeus_ipo::drop_copies(&mut m);
    }
    if o.emit == Emit::Ll {
        return Ok(zeus_ir::print(&m).into_bytes());
    }
    emit(&mut m, &o, &target, threads, &mut clock)
}

fn read(inputs: &[(&str, &[u8])], threads: usize) -> Result<Vec<Module>, String> {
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
                    *results[i].lock().unwrap() = read_one(data, inner).map_err(|e| format!("{name}: {e}"));
                }
            });
        }
    });
    let mut out = Vec::new();
    for r in results {
        out.extend(r.into_inner().unwrap()?);
    }
    Ok(out)
}

fn read_one(data: &[u8], threads: usize) -> Result<Vec<Module>, String> {
    if !is_bitcode(data) {
        return Ok(vec![zeus_ll::read(data)?]);
    }
    let file = zeus_bc::File::open(data)?;
    (0..file.len()).map(|i| file.read(i, threads)).collect()
}

fn optimize(
    m: &mut Module,
    o: &Options,
    target: &Target,
    threads: usize,
    guard: &Guard,
    clock: &mut Clock,
) -> Result<(), String> {
    let ipo = zeus_ipo::Options { level: o.level, threads, whole: o.whole, ..Default::default() };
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

    if o.level > 1 {
        if guard.on_module("copies for AVX2") {
            zeus_nest::multiversion(m, target);
        }
        zeus_ipo::for_each_func(m, threads, |ctx, f, s: &mut Scratch| {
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
    if o.alloc {
        add_allocator(m, &ipo, threads)?;
        clock.step("allocator");
    }
    let pending = zeus_ipo::map_funcs(m, threads, |ctx, f, s: &mut Scratch| {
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
    zeus_ipo::for_each_func(m, threads, |ctx, f, s: &mut Scratch| {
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
