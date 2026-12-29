//! Orc.h, LLJIT.h, OrcEE.h: symbols compiled when something looks them up, one thread.
use super::engine::Memory;
use super::error::*;
use super::io::{self, Buffer};
use super::target::Machine;
use super::*;
use crate::jit::{self, Image};
use crate::pipeline;
use std::collections::BTreeMap;
use zeus_ir::util::Map;

/// LLVMOrcSymbolStringPoolEntryRef.
pub struct Entry {
    name: Name,
    refs: usize,
}
handle!(Str, Entry);

/// LLVMJITSymbolFlags: generic, target.
#[repr(C)]
#[derive(Clone, Copy, Default)]
pub struct Flags(u8, u8);
#[repr(C)]
#[derive(Clone, Copy)]
pub struct FlagsPair {
    name: Str,
    flags: Flags,
}
#[repr(C)]
#[derive(Clone, Copy)]
pub struct Evaluated {
    addr: u64,
    flags: Flags,
}
#[repr(C)]
#[derive(Clone, Copy)]
pub struct SymPair {
    name: Str,
    sym: Evaluated,
}
#[repr(C)]
#[derive(Clone, Copy)]
pub struct AliasPair {
    name: Str,
    target: Str,
    flags: Flags,
}
#[repr(C)]
#[derive(Clone, Copy)]
pub struct SearchElement {
    dylib: Jd,
    flags: c_int,
}
#[repr(C)]
#[derive(Clone, Copy)]
pub struct LookupElement {
    name: Str,
    /// 0 required, 1 may be missing.
    flags: c_int,
}

/// LLVMOrcExecutionSessionRef.
pub struct Session {
    dylibs: Vec<Jd>,
    pool: Map<Vec<u8>, Str>,
    report: Option<extern "C" fn(*mut c_void, Error)>,
    report_ctx: *mut c_void,
    machine: Machine,
    layer: Layer,
    ir_transform: Option<IrTransform>,
    obj_transform: Option<ObjTransform>,
}
handle!(Es, Session);
type IrTransform = (extern "C" fn(*mut c_void, *mut *mut Tsm, *mut Responsibility) -> Error, *mut c_void);
type ObjTransform = (extern "C" fn(*mut c_void, *mut *mut Buffer) -> Error, *mut c_void);

/// LLVMOrcJITDylibRef.
pub struct Dylib {
    name: Name,
    session: Es,
    defs: BTreeMap<Vec<u8>, Def>,
    units: Vec<Option<Unit>>,
    images: Vec<(Tracker, Image, Option<Memory>)>,
    trackers: Vec<Tracker>,
    generators: Vec<*mut Generator>,
    /// Symbols of the process are visible.
    process: bool,
}
handle!(Jd, Dylib);

#[derive(Clone, Copy)]
struct Def {
    unit: usize,
    addr: Option<usize>,
    flags: Flags,
}

/// LLVMOrcResourceTrackerRef.
pub struct TrackerData {
    dylib: Jd,
}
handle!(Tracker, TrackerData);

struct Unit {
    tracker: Tracker,
    what: What,
}
enum What {
    Ir(*mut Tsm),
    Object(Vec<u8>),
    Custom(Box<Custom>),
    Reexport(Jd, Vec<(Vec<u8>, Vec<u8>)>),
}

/// LLVMOrcMaterializationUnitRef.
pub enum Mu {
    Custom(Box<Custom>, Vec<FlagsPair>),
    Absolute(Vec<SymPair>),
    Reexport(Jd, Vec<AliasPair>),
}
pub struct Custom {
    name: Vec<u8>,
    ctx: *mut c_void,
    init: Str,
    materialize: extern "C" fn(*mut c_void, *mut Responsibility),
    destroy: Option<extern "C" fn(*mut c_void)>,
}

/// LLVMOrcMaterializationResponsibilityRef: what a unit must define.
pub struct Responsibility {
    dylib: Jd,
    tracker: Tracker,
    syms: Vec<(Vec<u8>, Flags)>,
    init: Str,
    failed: bool,
}

/// LLVMOrcDefinitionGeneratorRef.
pub enum Generator {
    Custom(TryGenerate, *mut c_void, Option<extern "C" fn(*mut c_void)>),
    /// A library opened by the loader (or the process), and which names to accept.
    Library(*mut c_void, Option<Predicate>, *mut c_void),
    /// Objects of an archive, by the symbols they define.
    Archive(Map<Vec<u8>, usize>, Vec<Vec<u8>>),
}
type Predicate = extern "C" fn(*mut c_void, Str) -> c_int;
type TryGenerate =
    extern "C" fn(*mut Generator, *mut c_void, *mut *mut c_void, c_int, Jd, c_int, *mut LookupElement, usize) -> Error;

/// LLVMOrcThreadSafeContextRef and LLVMOrcThreadSafeModuleRef.
pub struct Tsc {
    ctx: C,
    refs: usize,
}
pub struct Tsm {
    m: M,
    ctx: *mut Tsc,
}

/// LLVMOrcObjectLayerRef: how objects find memory.
#[derive(Clone, Copy, Default)]
pub struct Layer {
    memory: Option<Callbacks>,
}
#[derive(Clone, Copy)]
struct Callbacks {
    memory: Memory,
    ctx: *mut c_void,
    create: extern "C" fn(*mut c_void) -> *mut c_void,
    terminate: Option<extern "C" fn(*mut c_void)>,
}

/// LLVMOrcLLJITBuilderRef and LLVMOrcLLJITRef.
#[derive(Default)]
pub struct Builder {
    machine: Option<Machine>,
    layer: Option<(extern "C" fn(*mut c_void, Es, *const c_char) -> *mut Layer, *mut c_void)>,
}
pub struct Jit {
    session: Es,
    main: Jd,
}

unsafe extern "C" {
    fn dlopen(file: *const c_char, flags: c_int) -> *mut c_void;
    fn dlsym(handle: *mut c_void, name: *const c_char) -> *mut c_void;
}

impl Es {
    fn intern(mut self, name: &[u8]) -> Str {
        if let Some(&s) = self.pool.get(name) {
            let mut s = s;
            s.refs += 1;
            return s;
        }
        let s = Str(Box::into_raw(Box::new(Entry { name: Name::new(name), refs: 1 })));
        self.pool.insert(name.to_vec(), s);
        s
    }
    fn dylib(mut self, name: &[u8]) -> Jd {
        let mut j = Jd(Box::into_raw(Box::new(Dylib {
            name: Name::new(name),
            session: self,
            defs: BTreeMap::new(),
            units: Vec::new(),
            images: Vec::new(),
            trackers: Vec::new(),
            generators: Vec::new(),
            process: false,
        })));
        let t = j.tracker();
        j.trackers.push(t);
        self.dylibs.push(j);
        j
    }
    fn create(machine: Machine) -> Es {
        Es(Box::into_raw(Box::new(Session {
            dylibs: Vec::new(),
            pool: Map::default(),
            report: None,
            report_ctx: std::ptr::null_mut(),
            machine,
            layer: Layer::default(),
            ir_transform: None,
            obj_transform: None,
        })))
    }
    fn dispose(mut self) {
        for j in std::mem::take(&mut self.dylibs) {
            j.clear();
            j.trackers.iter().for_each(|t| drop(unsafe { Box::from_raw(t.0) }));
            j.generators.iter().for_each(|&g| LLVMOrcDisposeDefinitionGenerator(g));
            drop(unsafe { Box::from_raw(j.0) });
        }
        if let Some(c) = &self.layer.memory
            && let Some(t) = c.terminate
        {
            t(c.ctx);
        }
        self.pool.values().for_each(|s| drop(unsafe { Box::from_raw(s.0) }));
        drop(unsafe { Box::from_raw(self.0) });
    }
}

fn duplicate(unit: &[u8], name: &[u8]) -> String {
    format!("In {}, duplicate definition of symbol '{}'", text(unit), text(name))
}

impl Jd {
    fn tracker(self) -> Tracker {
        Tracker(Box::into_raw(Box::new(TrackerData { dylib: self })))
    }
    fn add_unit(mut self, tracker: Tracker, name: &[u8], what: What, syms: Vec<(Vec<u8>, Flags)>) -> Result<(), String> {
        const WEAK: u8 = 2;
        for (n, f) in &syms {
            if f.0 & WEAK == 0 && self.defs.get(n).is_some_and(|d| d.flags.0 & WEAK == 0) {
                return Err(duplicate(name, n));
            }
        }
        let unit = self.units.len();
        self.units.push(Some(Unit { tracker, what }));
        for (n, flags) in syms {
            if self.defs.contains_key(&n) && flags.0 & WEAK != 0 {
                continue;
            }
            self.defs.insert(n, Def { unit, addr: None, flags });
        }
        Ok(())
    }
    fn add_module(self, tracker: Tracker, m: *mut Tsm) -> Result<(), String> {
        let module = unsafe { (*m).m };
        let mut syms = Vec::new();
        for g in [module.funcs, module.globals, module.aliases, module.ifuncs].iter().flat_map(|l| l.iter()) {
            let l = g.glob().linkage;
            if crate::module::is_decl(g) || matches!(l, 1 | 7 | 8 | 9) || g.name.is_empty() {
                continue;
            }
            let weak = matches!(l, 2..=6 | 14) as u8;
            syms.push((g.name.bytes().to_vec(), Flags(1 | weak << 1 | ((g.kind == vk::FUNC) as u8) << 2, 0)));
        }
        let r = self.add_unit(tracker, module.id.bytes(), What::Ir(m), syms);
        if r.is_err() {
            LLVMOrcDisposeThreadSafeModule(m);
        }
        r
    }
    fn add_object(self, tracker: Tracker, name: &[u8], obj: Vec<u8>) -> Result<(), String> {
        let syms = jit::defined(&obj)?;
        let syms = syms.iter().map(|s| (s.name.clone(), Flags(1 | (s.is_weak() as u8) << 1 | (s.is_func() as u8) << 2, 0))).collect();
        self.add_unit(tracker, name, What::Object(obj), syms)
    }
    fn add_buffer(self, tracker: Tracker, b: *mut Buffer) -> Result<(), String> {
        let b = io::take_buffer(b);
        self.add_object(tracker, b.name.bytes(), b.bytes().to_vec())
    }
    /// The address of a symbol, compiled now if it must be. `None`: nobody defines it.
    fn lookup(mut self, name: &[u8]) -> Result<Option<Def>, String> {
        if !self.defs.contains_key(name) && !self.generate(name)? {
            if self.process
                && let Some(a) = jit::process(name)
            {
                return Ok(Some(Def { unit: usize::MAX, addr: Some(a), flags: Flags(1, 0) }));
            }
            return Ok(None);
        }
        let d = self.defs[name];
        if d.addr.is_some() {
            return Ok(Some(d));
        }
        let Some(u) = self.units.get_mut(d.unit).and_then(Option::take) else {
            return Err(format!("Failed to materialize symbols: {{ ({}, {{ {} }}) }}", text(self.name.bytes()), text(name)));
        };
        self.materialize(d.unit, u)?;
        match self.defs.get(name) {
            Some(d) if d.addr.is_some() => Ok(Some(*d)),
            _ => Err(format!("Failed to materialize symbols: {{ ({}, {{ {} }}) }}", text(self.name.bytes()), text(name))),
        }
    }
    /// Asks the generators; true if one defined it.
    fn generate(self, name: &[u8]) -> Result<bool, String> {
        for &g in &self.generators.clone() {
            // SAFETY: generators belong to the dylib they were added to.
            match unsafe { &mut *g } {
                Generator::Custom(f, ctx, _) => {
                    let mut l = LookupElement { name: self.session.intern(name), flags: 0 };
                    let mut state = std::ptr::null_mut();
                    if let Some(e) = take(f(g, *ctx, &mut state, 0, self, 0, &mut l, 1)) {
                        return Err(e);
                    }
                }
                Generator::Library(h, pred, ctx) => {
                    let n = Name::new(name);
                    let mut a = unsafe { dlsym(*h, n.ptr().cast()) } as usize;
                    if a == 0 && h.is_null() {
                        a = process_symbol(name);
                    }
                    if a != 0 && pred.is_none_or(|p| p(*ctx, self.session.intern(name)) != 0) {
                        let mut j = self;
                        j.defs.insert(name.to_vec(), Def { unit: usize::MAX, addr: Some(a), flags: Flags(1, 0) });
                    }
                }
                Generator::Archive(index, members) => {
                    if let Some(&i) = index.get(name) {
                        let obj = std::mem::take(&mut members[i]);
                        if !obj.is_empty() {
                            self.add_object(self.trackers[0], b"<archive>", obj)?;
                        }
                    }
                }
            }
            if self.defs.contains_key(name) {
                return Ok(true);
            }
        }
        Ok(false)
    }
    fn responsibility(self, tracker: Tracker, unit: usize, init: Str) -> Box<Responsibility> {
        let syms = self.defs.iter().filter(|d| d.1.unit == unit).map(|(n, d)| (n.clone(), d.flags)).collect();
        Box::new(Responsibility { dylib: self, tracker, syms, init, failed: false })
    }
    fn materialize(mut self, index: usize, u: Unit) -> Result<(), String> {
        match u.what {
            What::Ir(m) => {
                let r = self.responsibility(u.tracker, index, Str::NULL);
                self.emit_module(u.tracker, m, Box::into_raw(r))
            }
            What::Object(o) => self.load(u.tracker, o),
            What::Custom(c) => {
                let r = self.responsibility(u.tracker, index, c.init);
                (c.materialize)(c.ctx, Box::into_raw(r));
                Ok(())
            }
            What::Reexport(from, l) => {
                for (name, target) in l {
                    let d = from.lookup(&target)?.ok_or_else(|| missing_symbol(&target))?;
                    if let Some(x) = self.defs.get_mut(&name) {
                        x.addr = d.addr;
                    }
                }
                Ok(())
            }
        }
    }
    /// Compiles a module (and frees it) after the transformation asked for.
    fn emit_module(self, tracker: Tracker, m: *mut Tsm, r: *mut Responsibility) -> Result<(), String> {
        let mut m = m;
        let s = self.session;
        if let Some((f, ctx)) = s.ir_transform {
            let e = take(f(ctx, &mut m, r));
            if let Some(e) = e {
                LLVMOrcDisposeThreadSafeModule(m);
                drop(unsafe { Box::from_raw(r) });
                return Err(e);
            }
        }
        drop(unsafe { Box::from_raw(r) });
        let obj = pipeline::emit(unsafe { (*m).m }, &s.machine, false);
        LLVMOrcDisposeThreadSafeModule(m);
        self.load(tracker, obj?)
    }
    fn load(mut self, tracker: Tracker, obj: Vec<u8>) -> Result<(), String> {
        let s = self.session;
        let mut obj = obj;
        if let Some((f, ctx)) = s.obj_transform {
            let mut b = Buffer::new(obj, b"<jit>");
            if let Some(e) = take(f(ctx, &mut b)) {
                return Err(e);
            }
            obj = io::take_buffer(b).bytes().to_vec();
        }
        let memory = s.layer.memory.map(|c| c.memory.with((c.create)(c.ctx)));
        let mut img = match &memory {
            Some(mem) => Image::place(obj, Some(&mut |c, r, s, a, i, n| mem.place(c, r, s, a, i, n)))?,
            None => Image::place(obj, None)?,
        };
        // Addresses first: modules may refer to each other.
        for (sym, a) in img.exports() {
            let entry = self.defs.entry(sym.name.clone()).or_insert(Def { unit: usize::MAX, addr: None, flags: Flags(1, 0) });
            entry.addr.get_or_insert(a);
        }
        let mut err = None;
        let r = img.link(&mut |n| match self.lookup(n) {
            Ok(d) => d.and_then(|d| d.addr),
            Err(e) => {
                err.get_or_insert(e);
                None
            }
        });
        if let Some(e) = err {
            return Err(e);
        }
        r?;
        if let Some(m) = &memory {
            m.finish()?;
        }
        self.images.push((tracker, img, memory));
        Ok(())
    }
    /// Forgets what a tracker holds.
    fn remove(mut self, t: Tracker) {
        let mut gone = Vec::new();
        for (i, u) in self.units.iter_mut().enumerate() {
            if u.as_ref().is_some_and(|u| u.tracker == t) {
                gone.push(i);
                dispose_unit(u.take().unwrap());
            }
        }
        let mut names = Vec::new();
        self.images.retain(|(x, img, mem)| {
            if *x == t {
                names.extend(img.exports().map(|s| s.0.name.clone()));
                mem.iter().for_each(Memory::destroy);
            }
            *x != t
        });
        self.defs.retain(|n, d| !gone.contains(&d.unit) && !names.contains(n));
    }
    fn clear(mut self) {
        self.units.iter_mut().filter_map(Option::take).for_each(dispose_unit);
        for (_, img, mem) in std::mem::take(&mut self.images) {
            drop(img);
            mem.iter().for_each(Memory::destroy);
        }
        self.defs.clear();
    }
}

fn dispose_unit(u: Unit) {
    match u.what {
        What::Ir(m) => LLVMOrcDisposeThreadSafeModule(m),
        What::Custom(c) => {
            if let Some(d) = c.destroy {
                d(c.ctx);
            }
        }
        _ => {}
    }
}
fn missing_symbol(n: &[u8]) -> String {
    format!("Symbols not found: [ {} ]", text(n))
}
fn responsibility<'a>(r: *mut Responsibility) -> &'a mut Responsibility {
    // SAFETY: made by `materialize`, owned by the client until it disposes it.
    unsafe { &mut *r }
}
fn jit<'a>(j: *mut Jit) -> &'a mut Jit {
    unsafe { &mut *j }
}

/// Members of an archive that are objects.
fn archive(data: &[u8]) -> Result<Vec<Vec<u8>>, String> {
    let mut at = 8;
    let mut out = Vec::new();
    if !data.starts_with(b"!<arch>\n") {
        return Err("not an archive".into());
    }
    while let Some(h) = data.get(at..at + 60) {
        let size: usize = text(&h[48..58]).trim().parse().map_err(|_| "malformed archive")?;
        let body = data.get(at + 60..at + 60 + size).ok_or("truncated archive")?;
        if body.starts_with(b"\x7fELF") {
            out.push(body.to_vec());
        }
        at += 60 + size.next_multiple_of(2);
    }
    Ok(out)
}

capi! {
    // ---- session, names ----
    fn LLVMOrcExecutionSessionSetErrorReporter(mut s: Es, f: Option<extern "C" fn(*mut c_void, Error)>, ctx: *mut c_void) {
        s.report = f;
        s.report_ctx = ctx;
    }
    fn LLVMOrcExecutionSessionGetSymbolStringPool(s: Es) -> Es { s }
    fn LLVMOrcSymbolStringPoolClearDeadEntries(mut s: Es) {
        s.pool.retain(|_, e| {
            let dead = e.refs == 0;
            if dead {
                drop(unsafe { Box::from_raw(e.0) });
            }
            !dead
        });
    }
    fn LLVMOrcExecutionSessionIntern(s: Es, name: *const c_char) -> Str { s.intern(cstr(name)) }
    fn LLVMOrcRetainSymbolStringPoolEntry(mut e: Str) { e.refs += 1; }
    fn LLVMOrcReleaseSymbolStringPoolEntry(mut e: Str) { e.refs = e.refs.saturating_sub(1); }
    fn LLVMOrcSymbolStringPoolEntryStr(e: Str) -> *const c_char { e.name.ptr().cast() }
    fn LLVMOrcExecutionSessionLookup(
        s: Es, _kind: c_int, order: *mut SearchElement, no: usize, syms: *mut LookupElement, ns: usize,
        done: extern "C" fn(Error, *mut SymPair, usize, *mut c_void), ctx: *mut c_void,
    ) {
        let _ = s;
        let mut out = Vec::new();
        for l in list(syms, ns) {
            let mut found = None;
            for e in list(order, no) {
                match e.dylib.lookup(l.name.name.bytes()) {
                    Ok(Some(d)) => {
                        found = Some(d);
                        break;
                    }
                    Ok(None) => {}
                    Err(e) => return done(fail(e), std::ptr::null_mut(), 0, ctx),
                }
            }
            match found {
                Some(d) => out.push(SymPair { name: l.name, sym: Evaluated { addr: d.addr.unwrap_or(0) as u64, flags: d.flags } }),
                None if l.flags == 1 => {}
                None => return done(fail(missing_symbol(l.name.name.bytes())), std::ptr::null_mut(), 0, ctx),
            }
        }
        done(std::ptr::null_mut(), out.as_mut_ptr(), out.len(), ctx);
    }
    fn LLVMOrcLookupStateContinueLookup(_s: *mut c_void, e: Error) { LLVMConsumeError(e); }

    // ---- dylibs and trackers ----
    fn LLVMOrcExecutionSessionCreateBareJITDylib(s: Es, name: *const c_char) -> Jd { s.dylib(cstr(name)) }
    fn LLVMOrcExecutionSessionCreateJITDylib(s: Es, out: *mut Jd, name: *const c_char) -> Error {
        put(out, s.dylib(cstr(name)));
        std::ptr::null_mut()
    }
    fn LLVMOrcExecutionSessionGetJITDylibByName(s: Es, name: *const c_char) -> Jd {
        s.dylibs.iter().copied().find(|j| j.name.bytes() == cstr(name)).unwrap_or(Jd::NULL)
    }
    fn LLVMOrcJITDylibCreateResourceTracker(mut j: Jd) -> Tracker {
        let t = j.tracker();
        j.trackers.push(t);
        t
    }
    fn LLVMOrcJITDylibGetDefaultResourceTracker(j: Jd) -> Tracker { j.trackers[0] }
    fn LLVMOrcReleaseResourceTracker(_t: Tracker) {}
    fn LLVMOrcResourceTrackerTransferTo(from: Tracker, to: Tracker) {
        let mut j = from.dylib;
        j.units.iter_mut().flatten().filter(|u| u.tracker == from).for_each(|u| u.tracker = to);
        j.images.iter_mut().filter(|i| i.0 == from).for_each(|i| i.0 = to);
    }
    fn LLVMOrcResourceTrackerRemove(t: Tracker) -> Error {
        t.dylib.remove(t);
        std::ptr::null_mut()
    }
    fn LLVMOrcJITDylibClear(j: Jd) -> Error {
        j.clear();
        std::ptr::null_mut()
    }
    fn LLVMOrcJITDylibAddGenerator(mut j: Jd, g: *mut Generator) { j.generators.push(g); }
    fn LLVMOrcJITDylibDefine(mut j: Jd, mu: *mut Mu) -> Error {
        let t = j.trackers[0];
        let mu = unsafe { Box::from_raw(mu) };
        result(match *mu {
            Mu::Custom(c, syms) => {
                let syms = syms.iter().map(|s| (s.name.name.bytes().to_vec(), s.flags)).collect();
                let name = c.name.clone();
                j.add_unit(t, &name, What::Custom(c), syms)
            }
            Mu::Reexport(from, l) => {
                let syms = l.iter().map(|a| (a.name.name.bytes().to_vec(), a.flags)).collect();
                let l = l.iter().map(|a| (a.name.name.bytes().to_vec(), a.target.name.bytes().to_vec())).collect();
                j.add_unit(t, b"<Reexports>", What::Reexport(from, l), syms)
            }
            Mu::Absolute(l) => match l.iter().find(|s| j.defs.contains_key(s.name.name.bytes())) {
                Some(s) => Err(duplicate(b"<Absolute Symbols>", s.name.name.bytes())),
                None => {
                    for s in l {
                        let d = Def { unit: usize::MAX, addr: Some(s.sym.addr as usize), flags: s.sym.flags };
                        j.defs.insert(s.name.name.bytes().to_vec(), d);
                    }
                    Ok(())
                }
            },
        })
    }

    // ---- units ----
    fn LLVMOrcCreateCustomMaterializationUnit(
        name: *const c_char, ctx: *mut c_void, syms: *mut FlagsPair, n: usize, init: Str,
        materialize: extern "C" fn(*mut c_void, *mut Responsibility), _discard: *mut c_void, destroy: Option<extern "C" fn(*mut c_void)>,
    ) -> *mut Mu {
        Box::into_raw(Box::new(Mu::Custom(Box::new(Custom { name: cstr(name).to_vec(), ctx, init, materialize, destroy }), list(syms, n).to_vec())))
    }
    fn LLVMOrcDisposeMaterializationUnit(mu: *mut Mu) {
        if let Mu::Custom(c, ..) = *unsafe { Box::from_raw(mu) }
            && let Some(d) = c.destroy
        {
            d(c.ctx);
        }
    }
    fn LLVMOrcAbsoluteSymbols(syms: *mut SymPair, n: usize) -> *mut Mu { Box::into_raw(Box::new(Mu::Absolute(list(syms, n).to_vec()))) }
    /// Compiled at the first lookup rather than at the first call.
    fn LLVMOrcLazyReexports(_l: *mut c_void, _s: *mut c_void, from: Jd, l: *mut AliasPair, n: usize) -> *mut Mu {
        Box::into_raw(Box::new(Mu::Reexport(from, list(l, n).to_vec())))
    }

    fn LLVMOrcDisposeMaterializationResponsibility(r: *mut Responsibility) { drop(unsafe { Box::from_raw(r) }); }
    fn LLVMOrcMaterializationResponsibilityGetTargetDylib(r: *mut Responsibility) -> Jd { responsibility(r).dylib }
    fn LLVMOrcMaterializationResponsibilityGetExecutionSession(r: *mut Responsibility) -> Es { responsibility(r).dylib.session }
    fn LLVMOrcMaterializationResponsibilityGetSymbols(r: *mut Responsibility, n: *mut usize) -> *mut FlagsPair {
        let r = responsibility(r);
        put(n, r.syms.len());
        let p = unsafe { malloc((r.syms.len() * size_of::<FlagsPair>()).max(1)) }.cast::<FlagsPair>();
        put_all(p, r.syms.iter().map(|s| FlagsPair { name: r.dylib.session.intern(&s.0), flags: s.1 }));
        p
    }
    fn LLVMOrcDisposeCSymbolFlagsMap(p: *mut FlagsPair) { unsafe { free(p.cast()) } }
    fn LLVMOrcMaterializationResponsibilityGetInitializerSymbol(r: *mut Responsibility) -> Str { responsibility(r).init }
    fn LLVMOrcMaterializationResponsibilityGetRequestedSymbols(r: *mut Responsibility, n: *mut usize) -> *mut Str {
        let r = responsibility(r);
        put(n, r.syms.len());
        let p = unsafe { malloc((r.syms.len() * size_of::<Str>()).max(1)) }.cast::<Str>();
        put_all(p, r.syms.iter().map(|s| r.dylib.session.intern(&s.0)));
        p
    }
    fn LLVMOrcDisposeSymbols(p: *mut Str) { unsafe { free(p.cast()) } }
    fn LLVMOrcMaterializationResponsibilityNotifyResolved(r: *mut Responsibility, l: *mut SymPair, n: usize) -> Error {
        let r = responsibility(r);
        for s in list(l, n) {
            if let Some(d) = r.dylib.defs.get_mut(s.name.name.bytes()) {
                d.addr = Some(s.sym.addr as usize);
            }
        }
        std::ptr::null_mut()
    }
    fn LLVMOrcMaterializationResponsibilityNotifyEmitted(_r: *mut Responsibility, _g: *mut c_void, _n: usize) -> Error { std::ptr::null_mut() }
    fn LLVMOrcMaterializationResponsibilityDefineMaterializing(r: *mut Responsibility, l: *mut FlagsPair, n: usize) -> Error {
        let r = responsibility(r);
        for s in list(l, n) {
            let name = s.name.name.bytes().to_vec();
            r.dylib.defs.entry(name.clone()).or_insert(Def { unit: usize::MAX, addr: None, flags: s.flags });
            r.syms.push((name, s.flags));
        }
        std::ptr::null_mut()
    }
    fn LLVMOrcMaterializationResponsibilityFailMaterialization(r: *mut Responsibility) { responsibility(r).failed = true; }
    fn LLVMOrcMaterializationResponsibilityReplace(r: *mut Responsibility, mu: *mut Mu) -> Error {
        let r = responsibility(r);
        for s in &r.syms {
            r.dylib.defs.remove(&s.0);
        }
        LLVMOrcJITDylibDefine(r.dylib, mu)
    }
    fn LLVMOrcMaterializationResponsibilityDelegate(r: *mut Responsibility, l: *mut Str, n: usize, out: *mut *mut Responsibility) -> Error {
        let r = responsibility(r);
        let names: Vec<&[u8]> = list(l, n).iter().map(|s| s.name.bytes()).collect();
        let (given, kept) = std::mem::take(&mut r.syms).into_iter().partition(|s| names.contains(&&s.0[..]));
        r.syms = kept;
        put(out, Box::into_raw(Box::new(Responsibility { dylib: r.dylib, tracker: r.tracker, syms: given, init: Str::NULL, failed: false })));
        std::ptr::null_mut()
    }

    // ---- generators ----
    fn LLVMOrcCreateCustomCAPIDefinitionGenerator(f: TryGenerate, ctx: *mut c_void, dispose: Option<extern "C" fn(*mut c_void)>) -> *mut Generator {
        Box::into_raw(Box::new(Generator::Custom(f, ctx, dispose)))
    }
    fn LLVMOrcDisposeDefinitionGenerator(g: *mut Generator) {
        if let Generator::Custom(_, ctx, Some(d)) = *unsafe { Box::from_raw(g) } {
            d(ctx);
        }
    }
    fn LLVMOrcCreateDynamicLibrarySearchGeneratorForProcess(out: *mut *mut Generator, _prefix: c_char, p: Option<Predicate>, ctx: *mut c_void) -> Error {
        put(out, Box::into_raw(Box::new(Generator::Library(std::ptr::null_mut(), p, ctx))));
        std::ptr::null_mut()
    }
    fn LLVMOrcCreateDynamicLibrarySearchGeneratorForPath(out: *mut *mut Generator, file: *const c_char, _prefix: c_char, p: Option<Predicate>, ctx: *mut c_void) -> Error {
        const NOW: c_int = 2;
        let h = unsafe { dlopen(file, NOW) };
        if h.is_null() {
            return fail(format!("{}: cannot open shared object file", text(cstr(file))));
        }
        put(out, Box::into_raw(Box::new(Generator::Library(h, p, ctx))));
        std::ptr::null_mut()
    }
    fn LLVMOrcCreateStaticLibrarySearchGeneratorForPath(out: *mut *mut Generator, _layer: *mut Layer, file: *const c_char) -> Error {
        let r = std::fs::read(text(cstr(file))).map_err(|e| io::os_error(&e)).and_then(|d| {
            let members = archive(&d)?;
            let mut index = Map::default();
            for (i, o) in members.iter().enumerate() {
                for s in jit::defined(o)? {
                    index.entry(s.name).or_insert(i);
                }
            }
            Ok(Generator::Archive(index, members))
        });
        match r {
            Ok(g) => {
                put(out, Box::into_raw(Box::new(g)));
                std::ptr::null_mut()
            }
            Err(e) => fail(e),
        }
    }

    // ---- modules shared with the JIT ----
    fn LLVMOrcCreateNewThreadSafeContext() -> *mut Tsc { LLVMOrcCreateNewThreadSafeContextFromLLVMContext(Context::create()) }
    fn LLVMOrcCreateNewThreadSafeContextFromLLVMContext(c: C) -> *mut Tsc { Box::into_raw(Box::new(Tsc { ctx: c, refs: 1 })) }
    fn LLVMOrcThreadSafeContextGetContext(t: *mut Tsc) -> C { unsafe { (*t).ctx } }
    fn LLVMOrcDisposeThreadSafeContext(t: *mut Tsc) {
        let c = unsafe { &mut *t };
        c.refs -= 1;
        if c.refs == 0 {
            Context::dispose(c.ctx);
            drop(unsafe { Box::from_raw(t) });
        }
    }
    fn LLVMOrcCreateNewThreadSafeModule(m: M, t: *mut Tsc) -> *mut Tsm {
        unsafe { (*t).refs += 1 };
        Box::into_raw(Box::new(Tsm { m, ctx: t }))
    }
    fn LLVMOrcDisposeThreadSafeModule(m: *mut Tsm) {
        if m.is_null() {
            return;
        }
        let m = unsafe { Box::from_raw(m) };
        crate::module::dispose(m.m);
        LLVMOrcDisposeThreadSafeContext(m.ctx);
    }
    fn LLVMOrcThreadSafeModuleWithModuleDo(m: *mut Tsm, f: extern "C" fn(*mut c_void, M) -> Error, ctx: *mut c_void) -> Error {
        f(ctx, unsafe { (*m).m })
    }

    // ---- target machine builders ----
    fn LLVMOrcJITTargetMachineBuilderDetectHost(out: *mut *mut Machine) -> Error {
        put(out, Box::into_raw(Box::new(Machine::host())));
        std::ptr::null_mut()
    }
    /// Takes the target machine.
    fn LLVMOrcJITTargetMachineBuilderCreateFromTargetMachine(t: *mut Machine) -> *mut Machine { t }
    fn LLVMOrcDisposeJITTargetMachineBuilder(t: *mut Machine) { drop(unsafe { Box::from_raw(t) }); }
    fn LLVMOrcJITTargetMachineBuilderGetTargetTriple(t: *mut Machine) -> *mut c_char { message(unsafe { (*t).triple.as_bytes() }) }
    fn LLVMOrcJITTargetMachineBuilderSetTargetTriple(t: *mut Machine, s: *const c_char) {
        unsafe { (*t).triple = crate::layout::Name2::new(cstr(s)).unwrap_or_default() };
    }

    // ---- layers ----
    fn LLVMOrcObjectLayerAddObjectFile(_l: *mut Layer, j: Jd, b: *mut Buffer) -> Error {
        result(j.add_buffer(j.trackers[0], b))
    }
    fn LLVMOrcObjectLayerAddObjectFileWithRT(_l: *mut Layer, t: Tracker, b: *mut Buffer) -> Error {
        result(t.dylib.add_buffer(t, b))
    }
    fn LLVMOrcObjectLayerEmit(_l: *mut Layer, r: *mut Responsibility, b: *mut Buffer) {
        let r = unsafe { Box::from_raw(r) };
        let e = r.dylib.load(r.tracker, io::take_buffer(b).bytes().to_vec());
        report(r.dylib.session, e);
    }
    fn LLVMOrcDisposeObjectLayer(l: *mut Layer) { drop(unsafe { Box::from_raw(l) }); }
    fn LLVMOrcIRTransformLayerEmit(s: Es, r: *mut Responsibility, m: *mut Tsm) {
        let (j, t) = (responsibility(r).dylib, responsibility(r).tracker);
        report(s, j.emit_module(t, m, r));
    }
    fn LLVMOrcIRTransformLayerSetTransform(mut s: Es, f: extern "C" fn(*mut c_void, *mut *mut Tsm, *mut Responsibility) -> Error, ctx: *mut c_void) {
        s.ir_transform = Some((f, ctx));
    }
    fn LLVMOrcObjectTransformLayerSetTransform(mut s: Es, f: extern "C" fn(*mut c_void, *mut *mut Buffer) -> Error, ctx: *mut c_void) {
        s.obj_transform = Some((f, ctx));
    }
    fn LLVMOrcCreateObjectLinkingLayerWithInProcessMemoryManager(out: *mut *mut Layer, _s: Es) -> Error {
        put(out, layer(None));
        std::ptr::null_mut()
    }
    fn LLVMOrcCreateRTDyldObjectLinkingLayerWithSectionMemoryManager(_s: Es) -> *mut Layer { layer(None) }
    fn LLVMOrcCreateRTDyldObjectLinkingLayerWithSectionMemoryManagerReserveAlloc(_s: Es, _on: Bool) -> *mut Layer { layer(None) }
    fn LLVMOrcCreateRTDyldObjectLinkingLayerWithMCJITMemoryManagerLikeCallbacks(
        _s: Es, ctx: *mut c_void, create: extern "C" fn(*mut c_void) -> *mut c_void, terminate: Option<extern "C" fn(*mut c_void)>,
        code: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char) -> *mut u8,
        data: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char, Bool) -> *mut u8,
        finalize: extern "C" fn(*mut c_void, *mut *mut c_char) -> Bool, destroy: Option<extern "C" fn(*mut c_void)>,
    ) -> *mut Layer {
        let memory = Memory::new(std::ptr::null_mut(), code, data, finalize, destroy);
        layer(Some(Callbacks { memory, ctx, create, terminate }))
    }
    fn LLVMOrcRTDyldObjectLinkingLayerRegisterJITEventListener(_l: *mut Layer, _e: *mut c_void) {}

    // Lazy compilation happens at lookup: these are only handles.
    fn LLVMOrcCreateLocalIndirectStubsManager(_t: *const c_char) -> *mut c_void { Box::into_raw(Box::new(0u8)).cast() }
    fn LLVMOrcDisposeIndirectStubsManager(p: *mut c_void) { drop(unsafe { Box::from_raw(p.cast::<u8>()) }); }
    fn LLVMOrcCreateLocalLazyCallThroughManager(_t: *const c_char, _s: Es, _err: u64, out: *mut *mut c_void) -> Error {
        put(out, Box::into_raw(Box::new(0u8)).cast());
        std::ptr::null_mut()
    }
    fn LLVMOrcDisposeLazyCallThroughManager(p: *mut c_void) { drop(unsafe { Box::from_raw(p.cast::<u8>()) }); }

    fn LLVMOrcCreateDumpObjects(dir: *const c_char, id: *const c_char) -> *mut (String, String) {
        Box::into_raw(Box::new((text(cstr(dir)), text(cstr(id)))))
    }
    fn LLVMOrcDisposeDumpObjects(d: *mut (String, String)) { drop(unsafe { Box::from_raw(d) }); }
    fn LLVMOrcDumpObjects_CallOperator(d: *mut (String, String), b: *mut *mut Buffer) -> Error {
        let (d, b) = unsafe { (&*d, &**b) };
        let id = if d.1.is_empty() { text(b.name.bytes()) } else { d.1.clone() };
        let dir = if d.0.is_empty() { "." } else { &d.0 };
        for n in 1.. {
            let p = if n == 1 { format!("{dir}/{id}.o") } else { format!("{dir}/{id}.{n}.o") };
            if !std::path::Path::new(&p).exists() {
                return result(io::write_file(p.as_bytes(), b.bytes()));
            }
        }
        std::ptr::null_mut()
    }

    // ---- LLJIT ----
    fn LLVMOrcCreateLLJITBuilder() -> *mut Builder { Box::into_raw(Box::default()) }
    fn LLVMOrcDisposeLLJITBuilder(b: *mut Builder) { drop(unsafe { Box::from_raw(b) }); }
    fn LLVMOrcLLJITBuilderSetJITTargetMachineBuilder(b: *mut Builder, t: *mut Machine) { unsafe { (*b).machine = Some(*Box::from_raw(t)) } }
    fn LLVMOrcLLJITBuilderSetObjectLinkingLayerCreator(b: *mut Builder, f: extern "C" fn(*mut c_void, Es, *const c_char) -> *mut Layer, ctx: *mut c_void) {
        unsafe { (*b).layer = Some((f, ctx)) }
    }
    /// Takes the builder, which may be null.
    fn LLVMOrcCreateLLJIT(out: *mut *mut Jit, b: *mut Builder) -> Error {
        let b = if b.is_null() { Builder::default() } else { *unsafe { Box::from_raw(b) } };
        let mut machine = b.machine.unwrap_or_else(Machine::host);
        // Position-independent: the process may be anywhere.
        machine.options.reloc = 2;
        if let Err(e) = target::check_triple(machine.triple.as_bytes()) {
            return fail(e);
        }
        let mut session = Es::create(machine);
        if let Some((f, ctx)) = b.layer {
            let l = f(ctx, session, session.machine.triple.as_ptr());
            session.layer = *unsafe { Box::from_raw(l) };
        }
        let mut main = session.dylib(b"main");
        main.process = true;
        put(out, Box::into_raw(Box::new(Jit { session, main })));
        std::ptr::null_mut()
    }
    fn LLVMOrcDisposeLLJIT(j: *mut Jit) -> Error {
        let j = unsafe { Box::from_raw(j) };
        j.session.dispose();
        std::ptr::null_mut()
    }
    fn LLVMOrcLLJITGetExecutionSession(j: *mut Jit) -> Es { jit(j).session }
    fn LLVMOrcLLJITGetMainJITDylib(j: *mut Jit) -> Jd { jit(j).main }
    fn LLVMOrcLLJITGetTripleString(j: *mut Jit) -> *const c_char { jit(j).session.machine.triple.as_ptr() }
    fn LLVMOrcLLJITGetGlobalPrefix(_j: *mut Jit) -> c_char { 0 }
    fn LLVMOrcLLJITMangleAndIntern(j: *mut Jit, name: *const c_char) -> Str { jit(j).session.intern(cstr(name)) }
    fn LLVMOrcLLJITAddObjectFile(_j: *mut Jit, d: Jd, b: *mut Buffer) -> Error {
        result(d.add_buffer(d.trackers[0], b))
    }
    fn LLVMOrcLLJITAddObjectFileWithRT(_j: *mut Jit, t: Tracker, b: *mut Buffer) -> Error {
        result(t.dylib.add_buffer(t, b))
    }
    fn LLVMOrcLLJITAddLLVMIRModule(_j: *mut Jit, d: Jd, m: *mut Tsm) -> Error { result(d.add_module(d.trackers[0], m)) }
    fn LLVMOrcLLJITAddLLVMIRModuleWithRT(_j: *mut Jit, t: Tracker, m: *mut Tsm) -> Error { result(t.dylib.add_module(t, m)) }
    fn LLVMOrcLLJITLookup(j: *mut Jit, out: *mut u64, name: *const c_char) -> Error {
        put(out, 0);
        match jit(j).main.lookup(cstr(name)) {
            Ok(Some(d)) => {
                put(out, d.addr.unwrap_or(0) as u64);
                std::ptr::null_mut()
            }
            Ok(None) => fail(missing_symbol(cstr(name))),
            Err(e) => fail(e),
        }
    }
    fn LLVMOrcLLJITGetObjLinkingLayer(j: *mut Jit) -> *mut Layer {
        let s = jit(j).session;
        &raw mut unsafe { &mut *s.0 }.layer
    }
    fn LLVMOrcLLJITGetObjTransformLayer(j: *mut Jit) -> Es { jit(j).session }
    fn LLVMOrcLLJITGetIRTransformLayer(j: *mut Jit) -> Es { jit(j).session }
    fn LLVMOrcLLJITGetDataLayoutStr(_j: *mut Jit) -> *const c_char {
        c"e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128".as_ptr()
    }
    fn LLVMOrcLLJITEnableDebugSupport(_j: *mut Jit) -> Error { std::ptr::null_mut() }
}

fn layer(memory: Option<Callbacks>) -> *mut Layer {
    Box::into_raw(Box::new(Layer { memory }))
}
fn report(s: Es, r: Result<(), String>) {
    if let Err(e) = r {
        match s.report {
            Some(f) => f(s.report_ctx, fail(e)),
            None => eprintln!("JIT session error: {e}"),
        }
    }
}
