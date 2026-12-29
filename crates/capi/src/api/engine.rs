//! ExecutionEngine.h: MCJIT (the interpreter's functions make the same engine).
use super::target::Machine;
use super::*;
use crate::jit::{self, Image};
use crate::pipeline;
use std::sync::OnceLock;
use zeus_ir::util::Map;

/// LLVMExecutionEngineRef.
pub struct Engine {
    /// Modules, and whether their code is made.
    modules: Vec<(M, bool)>,
    /// Code, which stays when its module is taken back.
    images: Vec<Image>,
    /// Made by LLVMCreateInterpreterForModule: the same, but it says it has no target machine.
    interpreter: bool,
    /// Addresses given by LLVMAddGlobalMapping.
    mapped: Map<Vec<u8>, usize>,
    machine: Machine,
    memory: *mut Memory,
    error: Option<String>,
}

/// LLVMGenericValueRef.
#[derive(Clone, Copy)]
pub struct Generic {
    bits: u64,
    width: u32,
}

/// LLVMMCJITMemoryManagerRef.
#[derive(Clone, Copy)]
pub struct Memory {
    opaque: *mut c_void,
    code: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char) -> *mut u8,
    data: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char, Bool) -> *mut u8,
    finalize: extern "C" fn(*mut c_void, *mut *mut c_char) -> Bool,
    destroy: Option<extern "C" fn(*mut c_void)>,
}
impl Memory {
    pub fn new(
        opaque: *mut c_void,
        code: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char) -> *mut u8,
        data: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char, Bool) -> *mut u8,
        finalize: extern "C" fn(*mut c_void, *mut *mut c_char) -> Bool,
        destroy: Option<extern "C" fn(*mut c_void)>,
    ) -> Memory {
        Memory { opaque, code, data, finalize, destroy }
    }
    /// The same functions on another object.
    pub fn with(self, opaque: *mut c_void) -> Memory {
        Memory { opaque, ..self }
    }
    pub fn destroy(&self) {
        if let Some(d) = self.destroy {
            d(self.opaque);
        }
    }
    pub fn place(&self, code: bool, ro: bool, size: usize, align: u32, id: u32, name: &str) -> *mut u8 {
        let n = Name::new(name.as_bytes());
        if code {
            (self.code)(self.opaque, size, align, id, n.ptr().cast())
        } else {
            (self.data)(self.opaque, size, align, id, n.ptr().cast(), ro as Bool)
        }
    }
    pub fn finish(&self) -> Result<(), String> {
        let mut e: *mut c_char = std::ptr::null_mut();
        if (self.finalize)(self.opaque, &mut e) == 0 { Ok(()) } else { Err(text(cstr(e))) }
    }
}

/// LLVMMCJITCompilerOptions.
#[repr(C)]
pub struct CompilerOptions {
    level: c_uint,
    model: c_int,
    no_frame_pointer_elim: Bool,
    fast_isel: Bool,
    memory: *mut Memory,
}
fn default_options() -> CompilerOptions {
    CompilerOptions { level: 2, model: 1, no_frame_pointer_elim: 0, fast_isel: 0, memory: std::ptr::null_mut() }
}

fn create(m: M, level: c_uint, memory: *mut Memory) -> *mut Engine {
    let mut machine = Machine::host();
    machine.options.level = level as c_int;
    machine.options.reloc = 2;
    Box::into_raw(Box::new(Engine { modules: vec![(m, false)], images: Vec::new(), interpreter: false, mapped: Map::default(), machine, memory, error: None }))
}

impl Engine {
    /// Compiles and links what is not yet.
    fn finish(&mut self) -> Result<(), String> {
        let start = self.images.len();
        for i in 0..self.modules.len() {
            if std::mem::replace(&mut self.modules[i].1, true) {
                continue;
            }
            let obj = pipeline::emit(self.modules[i].0, &self.machine, false)?;
            let img = if self.memory.is_null() {
                Image::place(obj, None)?
            } else {
                // SAFETY: the manager lives as long as the engine that owns it.
                let mem = unsafe { *self.memory };
                Image::place(obj, Some(&mut |c, r, s, a, i, n| mem.place(c, r, s, a, i, n)))?
            };
            self.images.push(img);
        }
        if start == self.images.len() {
            return Ok(());
        }
        // Addresses of all first: they may refer to each other.
        let known: Map<Vec<u8>, usize> = self.images[start..].iter().rev().flat_map(|i| i.exports().map(|s| (s.0.name.clone(), s.1))).collect();
        for i in start..self.images.len() {
            let (old, new) = self.images.split_at_mut(i);
            let find = |n: &[u8]| {
                let made = || old.iter().flat_map(|i| i.exports()).find(|s| s.0.name == n).map(|s| s.1);
                self.mapped.get(n).copied().or_else(|| known.get(n).copied()).or_else(made).or_else(|| jit::process(n))
            };
            new[0].link(&mut { find }).map_err(|e| match e.strip_prefix("Symbols not found: [ ").and_then(|s| s.strip_suffix(" ]")) {
                Some(n) => format!("Program used external function '{n}' which could not be resolved!"),
                None => e,
            })?;
        }
        if !self.memory.is_null() {
            unsafe { (*self.memory).finish()? };
        }
        Ok(())
    }
    /// A symbol of a compiled module, or one the program gave.
    fn find(&self, name: &[u8]) -> Option<usize> {
        if let Some(&a) = self.mapped.get(name) {
            return Some(a);
        }
        self.images.iter().flat_map(|i| i.exports()).find(|s| s.0.name == name).map(|s| s.1)
    }
    fn address(&mut self, name: &[u8]) -> usize {
        if let Err(e) = self.finish() {
            error::fatal(&e);
        }
        self.find(name).or_else(|| jit::process(name)).unwrap_or(0)
    }
    /// Constructors or destructors of every module.
    fn run_all(&mut self, array: &str) {
        if let Err(e) = self.finish() {
            error::fatal(&e);
        }
        let l: Vec<usize> = self.images.iter().flat_map(|i| i.functions(array)).collect();
        for f in l {
            let _ = jit::call(f, &[], &[], false);
        }
    }
}

fn generic(bits: u64, width: u32) -> *mut Generic {
    Box::into_raw(Box::new(Generic { bits, width }))
}

fn engine(e: *mut Engine) -> &'static mut Engine {
    // SAFETY: made by `create`, disposed by its owner.
    unsafe { &mut *e }
}

/// The module must be for the machine we run on.
fn check(m: M, err: *mut *mut c_char) -> bool {
    if m.triple.is_empty() {
        return true;
    }
    match target::check_triple(m.triple.bytes()) {
        Ok(()) => true,
        Err(e) => {
            put(err, message(e));
            false
        }
    }
}

capi! {
    fn LLVMLinkInMCJIT() {}
    fn LLVMLinkInInterpreter() {}

    // ---- generic values ----
    fn LLVMCreateGenericValueOfInt(t: T, n: u64, _signed: Bool) -> *mut Generic { generic(crate::consts::mask(n, t.n as u32), t.n as u32) }
    fn LLVMCreateGenericValueOfPointer(p: *mut c_void) -> *mut Generic { generic(p as u64, 64) }
    fn LLVMCreateGenericValueOfFloat(t: T, d: f64) -> *mut Generic {
        if t.kind == tk::FLOAT { generic((d as f32).to_bits() as u64, 32) } else { generic(d.to_bits(), 64) }
    }
    fn LLVMGenericValueIntWidth(g: *mut Generic) -> c_uint { unsafe { (*g).width } }
    fn LLVMGenericValueToInt(g: *mut Generic, signed: Bool) -> u64 {
        let g = unsafe { *g };
        if signed != 0 && (1..=64).contains(&g.width) { zeus_ir::sext(g.bits, g.width) as u64 } else { g.bits }
    }
    fn LLVMGenericValueToPointer(g: *mut Generic) -> *mut c_void { unsafe { (*g).bits as *mut c_void } }
    fn LLVMGenericValueToFloat(t: T, g: *mut Generic) -> f64 {
        let b = unsafe { (*g).bits };
        if t.kind == tk::FLOAT { f32::from_bits(b as u32) as f64 } else { f64::from_bits(b) }
    }
    fn LLVMDisposeGenericValue(g: *mut Generic) { drop(unsafe { Box::from_raw(g) }); }

    // ---- engines ----
    fn LLVMCreateExecutionEngineForModule(out: *mut *mut Engine, m: M, err: *mut *mut c_char) -> Bool { LLVMCreateJITCompilerForModule(out, m, 2, err) }
    fn LLVMCreateInterpreterForModule(out: *mut *mut Engine, m: M, err: *mut *mut c_char) -> Bool {
        let bad = LLVMCreateJITCompilerForModule(out, m, 0, err);
        if bad == 0 {
            engine(unsafe { *out }).interpreter = true;
        }
        bad
    }
    fn LLVMCreateJITCompilerForModule(out: *mut *mut Engine, m: M, level: c_uint, err: *mut *mut c_char) -> Bool {
        if !check(m, err) {
            return 1;
        }
        put(out, create(m, level, std::ptr::null_mut()));
        0
    }
    fn LLVMInitializeMCJITCompilerOptions(o: *mut CompilerOptions, size: usize) {
        let d = default_options();
        // SAFETY: the caller's structure, maybe of another version: only the size it gave is written.
        unsafe { std::ptr::copy_nonoverlapping((&raw const d).cast::<u8>(), o.cast(), size.min(size_of::<CompilerOptions>())) };
    }
    fn LLVMCreateMCJITCompilerForModule(out: *mut *mut Engine, m: M, o: *mut CompilerOptions, size: usize, err: *mut *mut c_char) -> Bool {
        let mut d = default_options();
        if size > size_of::<CompilerOptions>() {
            put(err, message("Refusing to use options struct that is larger than my own; assuming LLVM library mismatch."));
            return 1;
        }
        if !o.is_null() {
            unsafe { std::ptr::copy_nonoverlapping(o.cast::<u8>(), (&raw mut d).cast(), size) };
        }
        if !check(m, err) {
            return 1;
        }
        put(out, create(m, d.level, d.memory));
        0
    }
    fn LLVMDisposeExecutionEngine(e: *mut Engine) {
        let e = unsafe { Box::from_raw(e) };
        let mem = e.memory;
        drop(e.images);
        e.modules.into_iter().for_each(|m| crate::module::dispose(m.0));
        if !mem.is_null() {
            LLVMDisposeMCJITMemoryManager(mem);
        }
    }
    fn LLVMRunStaticConstructors(e: *mut Engine) { engine(e).run_all(".init_array"); }
    fn LLVMRunStaticDestructors(e: *mut Engine) { engine(e).run_all(".fini_array"); }
    fn LLVMRunFunctionAsMain(e: *mut Engine, f: V, argc: c_uint, argv: *const *const c_char, envp: *const *const c_char) -> c_int {
        let a = engine(e).address(f.name.bytes());
        // `argv` ends with a null pointer in C.
        let mut v = list(argv, argc as usize).to_vec();
        v.push(std::ptr::null());
        jit::call(a, &[argc as u64, v.as_ptr() as u64, envp as u64], &[], false).unwrap_or(0) as c_int
    }
    fn LLVMRunFunction(e: *mut Engine, f: V, n: c_uint, args: *const *mut Generic) -> *mut Generic {
        let a = engine(e).address(f.name.bytes());
        let (mut ints, mut floats) = (Vec::new(), Vec::new());
        for (&g, p) in list(args, n as usize).iter().zip(f.glob().ty.params()) {
            let g = unsafe { *g };
            if p.is_float() { floats.push(g.bits) } else { ints.push(g.bits) }
        }
        let r = f.glob().ty.ret();
        match jit::call(a, &ints, &floats, r.is_float()) {
            Ok(b) => match r.kind {
                tk::INT => generic(crate::consts::mask(b, r.n as u32), r.n as u32),
                tk::VOID => generic(0, 0),
                _ => generic(b, r.bits().max(64)),
            },
            Err(e) => error::fatal(&e),
        }
    }
    fn LLVMFreeMachineCodeForFunction(_e: *mut Engine, _f: V) {}
    fn LLVMAddModule(e: *mut Engine, m: M) { engine(e).modules.push((m, false)); }
    fn LLVMRemoveModule(e: *mut Engine, m: M, out: *mut M, _err: *mut *mut c_char) -> Bool {
        engine(e).modules.retain(|x| x.0 != m);
        put(out, m);
        0
    }
    /// True when there is none.
    fn LLVMFindFunction(e: *mut Engine, name: *const c_char, out: *mut V) -> Bool {
        let f = engine(e).modules.iter().map(|m| m.0.symtab.get(cstr(name))).find(|f| !f.is_null() && f.kind == vk::FUNC);
        if let Some(f) = f {
            put(out, f);
        }
        f.is_none() as Bool
    }
    fn LLVMRecompileAndRelinkFunction(_e: *mut Engine, _f: V) -> *mut c_void { std::ptr::null_mut() }
    fn LLVMGetExecutionEngineTargetData(_e: *mut Engine) -> *const crate::layout::DataLayout {
        static D: OnceLock<crate::layout::DataLayout> = OnceLock::new();
        D.get_or_init(|| crate::layout::DataLayout::parse(crate::layout::X86_64.as_bytes()).unwrap())
    }
    fn LLVMGetExecutionEngineTargetMachine(e: *mut Engine) -> *mut Machine {
        if engine(e).interpreter { std::ptr::null_mut() } else { &mut engine(e).machine }
    }
    fn LLVMAddGlobalMapping(e: *mut Engine, g: V, p: *mut c_void) { engine(e).mapped.insert(g.name.bytes().to_vec(), p as usize); }
    fn LLVMGetPointerToGlobal(e: *mut Engine, g: V) -> *mut c_void { engine(e).address(g.name.bytes()) as *mut c_void }
    fn LLVMGetGlobalValueAddress(e: *mut Engine, name: *const c_char) -> u64 { engine(e).address(cstr(name)) as u64 }
    fn LLVMGetFunctionAddress(e: *mut Engine, name: *const c_char) -> u64 { engine(e).address(cstr(name)) as u64 }
    fn LLVMExecutionEngineGetErrMsg(e: *mut Engine, out: *mut *mut c_char) -> Bool {
        match engine(e).error.take() {
            Some(s) => {
                put(out, message(s));
                1
            }
            None => 0,
        }
    }

    // ---- memory managers and listeners ----
    fn LLVMCreateSimpleMCJITMemoryManager(
        opaque: *mut c_void,
        code: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char) -> *mut u8,
        data: extern "C" fn(*mut c_void, usize, c_uint, c_uint, *const c_char, Bool) -> *mut u8,
        finalize: extern "C" fn(*mut c_void, *mut *mut c_char) -> Bool,
        destroy: Option<extern "C" fn(*mut c_void)>,
    ) -> *mut Memory {
        Box::into_raw(Box::new(Memory::new(opaque, code, data, finalize, destroy)))
    }
    fn LLVMDisposeMCJITMemoryManager(m: *mut Memory) {
        unsafe { Box::from_raw(m) }.destroy();
    }
    // Not built in, as LLVM answers without these options.
    fn LLVMCreateGDBRegistrationListener() -> *mut c_void { std::ptr::null_mut() }
    fn LLVMCreateIntelJITEventListener() -> *mut c_void { std::ptr::null_mut() }
    fn LLVMCreateOProfileJITEventListener() -> *mut c_void { std::ptr::null_mut() }
    fn LLVMCreatePerfJITEventListener() -> *mut c_void { std::ptr::null_mut() }
}
