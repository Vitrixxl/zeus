//! Target.h and TargetMachine.h. One target: x86-64, ELF, System V.
use super::error::*;
use super::io::Buffer;
use super::*;
use crate::layout::{DataLayout, X86_64};
use crate::pipeline;
use std::ffi::CStr;
use zeus_ir::Feat;

/// LLVMTargetRef.
pub struct Target {
    name: &'static CStr,
    description: &'static CStr,
}
static X86: Target = Target { name: c"x86-64", description: c"64-bit X86: EM64T and AMD64" };
/// Known by name as in LLVM, but Zeus makes no 32-bit code.
static X86_32: Target = Target { name: c"x86", description: c"32-bit X86: Pentium-Pro and above" };

/// LLVMTargetMachineOptionsRef, and what a target machine is made with.
#[derive(Clone)]
pub struct Options {
    pub cpu: Name2,
    pub features: Name2,
    pub abi: Name2,
    /// 0 to 3.
    pub level: c_int,
    /// LLVMRelocMode.
    pub reloc: c_int,
    /// LLVMCodeModel.
    pub model: c_int,
}
type Name2 = crate::layout::Name2;
fn own(p: *const c_char) -> Name2 {
    Name2::new(cstr(p)).unwrap_or_default()
}
impl Default for Options {
    fn default() -> Options {
        Options { cpu: Name2::default(), features: Name2::default(), abi: Name2::default(), level: 2, reloc: 0, model: 0 }
    }
}

/// LLVMTargetMachineRef.
#[derive(Clone)]
pub struct Machine {
    pub triple: Name2,
    pub options: Options,
}

impl Machine {
    pub fn host() -> Machine {
        Machine { triple: Name2::new(TRIPLE).unwrap(), options: Options { cpu: Name2::new(host_cpu()).unwrap(), ..Default::default() } }
    }
    pub fn target(&self) -> zeus_ir::Target {
        let cpu = self.options.cpu.to_str().unwrap_or("");
        let base = if cpu == "native" { Feat::native() } else { zeus_ir::lower::cpu_features(cpu.as_bytes()) };
        // 0 (default) is PIC on Linux x86-64 for LLVM's machines too, except when the code is static.
        zeus_ir::Target { feat: base.parse(self.options.features.to_str().unwrap_or("")), pic: self.options.reloc == 2, exe: false }
    }
}

const TRIPLE: &str = "x86_64-pc-linux-gnu";

/// Only what Zeus can make code for; the message is LLVM's.
pub fn check_triple(t: &[u8]) -> Result<(), String> {
    let s = text(t);
    let mut parts = s.split('-');
    let arch = parts.next().unwrap_or("");
    let elf = !["darwin", "macos", "windows", "win32", "wasi", "cygwin", "mingw32", "ios", "uefi"].iter().any(|o| s.contains(o));
    if matches!(arch, "x86_64" | "amd64" | "x86_64h") && elf {
        return Ok(());
    }
    Err(format!("No available targets are compatible with triple \"{s}\""))
}

fn normalize(t: &str) -> String {
    let p: Vec<&str> = t.split('-').collect();
    let vendor = |s: &str| matches!(s, "pc" | "apple" | "unknown" | "scei" | "sie" | "nvidia" | "ibm" | "suse" | "amd" | "redhat" | "mesa");
    match p[..] {
        [a] => a.into(),
        [a, b] if vendor(b) => format!("{a}-{b}-unknown"),
        [a, b] => format!("{a}-unknown-{b}"),
        [a, b, c] if !vendor(b) && !vendor(c) => format!("{a}-unknown-{b}-{c}"),
        _ => t.into(),
    }
}

/// Name LLVM gives to the processor we run on.
pub fn host_cpu() -> String {
    use std::arch::x86_64::*;
    let v = __cpuid(0);
    let l = __cpuid(1);
    let family = (l.eax >> 8 & 15) + if l.eax >> 8 & 15 == 15 { l.eax >> 20 & 255 } else { 0 };
    let model = (l.eax >> 4 & 15) | (l.eax >> 16 & 15) << 4;
    let f = Feat::native();
    let generic = if f.has(Feat::V3) { "x86-64-v3" } else if f.has(Feat::V2) { "x86-64-v2" } else { "x86-64" };
    let intel = v.ebx == u32::from_le_bytes(*b"Genu");
    let n = match (intel, family, model) {
        (true, 6, 0x3c | 0x3f | 0x45 | 0x46) => "haswell",
        (true, 6, 0x3d | 0x47 | 0x4f | 0x56) => "broadwell",
        (true, 6, 0x4e | 0x5e | 0x8e | 0x9e | 0xa5 | 0xa6) => "skylake",
        (true, 6, 0x97 | 0x9a) => "alderlake",
        (true, 6, 0xb7 | 0xba | 0xbf) => "raptorlake",
        (true, 6, 0xaa | 0xac) => "meteorlake",
        (true, 6, 0xc5) => "arrowlake",
        (true, 6, 0xc6) => "arrowlake-s",
        (true, 6, 0xbd) => "lunarlake",
        (false, 0x17, 0x30..) => "znver2",
        (false, 0x17, _) => "znver1",
        (false, 0x19, 0x10..=0x1f | 0x60..=0xaf) => "znver4",
        (false, 0x19, _) => "znver3",
        (false, 0x1a, _) => "znver5",
        _ => generic,
    };
    n.into()
}

/// Declares the empty initializers of a back end.
macro_rules! init {
    ($($n:ident)*) => { $(#[unsafe(no_mangle)] pub extern "C" fn $n() {})* };
}
init! {
    LLVMInitializeX86TargetInfo LLVMInitializeX86Target LLVMInitializeX86TargetMC LLVMInitializeX86AsmPrinter
    LLVMInitializeX86AsmParser LLVMInitializeX86Disassembler
}

fn emit(t: *const Machine, m: M, kind: c_int) -> Result<Vec<u8>, String> {
    pipeline::emit(m, unsafe { &*t }, kind == 0)
}

fn dl(t: *const DataLayout) -> &'static DataLayout {
    unsafe { &*t }
}

capi! {
    // ---- data layouts ----
    fn LLVMGetModuleDataLayout(m: M) -> *const DataLayout { m.layout() }
    fn LLVMSetModuleDataLayout(m: M, d: *const DataLayout) { core::LLVMSetDataLayout(m, dl(d).text.as_ptr()); }
    fn LLVMCreateTargetData(s: *const c_char) -> *mut DataLayout {
        match DataLayout::parse(cstr(s)) {
            Ok(d) => Box::into_raw(Box::new(d)),
            Err(e) => fatal(&e),
        }
    }
    fn LLVMDisposeTargetData(d: *mut DataLayout) { drop(unsafe { Box::from_raw(d) }); }
    fn LLVMAddTargetLibraryInfo(_i: *mut c_void, _pm: *mut c_void) {}
    fn LLVMCopyStringRepOfTargetData(d: *const DataLayout) -> *mut c_char { message(dl(d).text.as_bytes()) }
    fn LLVMByteOrder(d: *const DataLayout) -> c_int { !dl(d).big as c_int }
    fn LLVMPointerSize(d: *const DataLayout) -> c_uint { dl(d).pointer_bits(0).div_ceil(8) }
    fn LLVMPointerSizeForAS(d: *const DataLayout, space: c_uint) -> c_uint { dl(d).pointer_bits(space).div_ceil(8) }
    fn LLVMIntPtrType(d: *const DataLayout) -> T { core::global_context().int(dl(d).pointer_bits(0)) }
    fn LLVMIntPtrTypeForAS(d: *const DataLayout, space: c_uint) -> T { core::global_context().int(dl(d).pointer_bits(space)) }
    fn LLVMIntPtrTypeInContext(c: C, d: *const DataLayout) -> T { c.int(dl(d).pointer_bits(0)) }
    fn LLVMIntPtrTypeForASInContext(c: C, d: *const DataLayout, space: c_uint) -> T { c.int(dl(d).pointer_bits(space)) }
    fn LLVMSizeOfTypeInBits(d: *const DataLayout, t: T) -> u64 { dl(d).bits(t) }
    fn LLVMStoreSizeOfType(d: *const DataLayout, t: T) -> u64 { dl(d).store_size(t) }
    fn LLVMABISizeOfType(d: *const DataLayout, t: T) -> u64 { dl(d).size(t) }
    fn LLVMABIAlignmentOfType(d: *const DataLayout, t: T) -> c_uint { dl(d).align(t) }
    fn LLVMCallFrameAlignmentOfType(d: *const DataLayout, t: T) -> c_uint { dl(d).align(t) }
    fn LLVMPreferredAlignmentOfType(d: *const DataLayout, t: T) -> c_uint { dl(d).pref_align(t) }
    fn LLVMPreferredAlignmentOfGlobal(d: *const DataLayout, g: V) -> c_uint { dl(d).global_align(g) }
    fn LLVMElementAtOffset(d: *const DataLayout, t: T, off: u64) -> c_uint {
        dl(d).struct_layout(t).1.iter().rposition(|&o| o <= off).unwrap_or(0) as c_uint
    }
    fn LLVMOffsetOfElement(d: *const DataLayout, t: T, i: c_uint) -> u64 { dl(d).struct_layout(t).1[i as usize] }

    // ---- targets ----
    fn LLVMGetFirstTarget() -> *const Target { &X86 }
    fn LLVMGetNextTarget(t: *const Target) -> *const Target { if std::ptr::eq(t, &X86) { &X86_32 } else { std::ptr::null() } }
    fn LLVMGetTargetFromName(name: *const c_char) -> *const Target {
        [&X86, &X86_32].into_iter().find(|t| t.name.to_bytes() == cstr(name)).map_or(std::ptr::null(), |t| t)
    }
    fn LLVMGetTargetFromTriple(t: *const c_char, out: *mut *const Target, err: *mut *mut c_char) -> Bool {
        match check_triple(cstr(t)) {
            Ok(()) => {
                put(out, &raw const X86);
                0
            }
            Err(e) => {
                put(out, std::ptr::null());
                put(err, message(e));
                1
            }
        }
    }
    fn LLVMGetTargetName(t: *const Target) -> *const c_char { unsafe { (*t).name.as_ptr() } }
    fn LLVMGetTargetDescription(t: *const Target) -> *const c_char { unsafe { (*t).description.as_ptr() } }
    fn LLVMTargetHasJIT(_t: *const Target) -> Bool { 1 }
    fn LLVMTargetHasTargetMachine(_t: *const Target) -> Bool { 1 }
    fn LLVMTargetHasAsmBackend(_t: *const Target) -> Bool { 1 }

    // ---- target machines ----
    fn LLVMCreateTargetMachineOptions() -> *mut Options { Box::into_raw(Box::default()) }
    fn LLVMDisposeTargetMachineOptions(o: *mut Options) { drop(unsafe { Box::from_raw(o) }); }
    fn LLVMTargetMachineOptionsSetCPU(o: *mut Options, s: *const c_char) { unsafe { (*o).cpu = own(s) } }
    fn LLVMTargetMachineOptionsSetFeatures(o: *mut Options, s: *const c_char) { unsafe { (*o).features = own(s) } }
    fn LLVMTargetMachineOptionsSetABI(o: *mut Options, s: *const c_char) { unsafe { (*o).abi = own(s) } }
    fn LLVMTargetMachineOptionsSetCodeGenOptLevel(o: *mut Options, l: c_int) { unsafe { (*o).level = l } }
    fn LLVMTargetMachineOptionsSetRelocMode(o: *mut Options, r: c_int) { unsafe { (*o).reloc = r } }
    fn LLVMTargetMachineOptionsSetCodeModel(o: *mut Options, m: c_int) { unsafe { (*o).model = m } }
    fn LLVMCreateTargetMachineWithOptions(_t: *const Target, triple: *const c_char, o: *mut Options) -> *mut Machine {
        Box::into_raw(Box::new(Machine { triple: own(triple), options: unsafe { (*o).clone() } }))
    }
    fn LLVMCreateTargetMachine(_t: *const Target, triple: *const c_char, cpu: *const c_char, features: *const c_char, level: c_int, reloc: c_int, model: c_int) -> *mut Machine {
        let options = Options { cpu: own(cpu), features: own(features), abi: Name2::default(), level, reloc, model };
        Box::into_raw(Box::new(Machine { triple: own(triple), options }))
    }
    fn LLVMDisposeTargetMachine(t: *mut Machine) { if !t.is_null() { drop(unsafe { Box::from_raw(t) }); } }
    fn LLVMGetTargetMachineTarget(_t: *mut Machine) -> *const Target { &X86 }
    fn LLVMGetTargetMachineTriple(t: *mut Machine) -> *mut c_char { message(unsafe { (*t).triple.as_bytes() }) }
    fn LLVMGetTargetMachineCPU(t: *mut Machine) -> *mut c_char { message(unsafe { (*t).options.cpu.as_bytes() }) }
    fn LLVMGetTargetMachineFeatureString(t: *mut Machine) -> *mut c_char { message(unsafe { (*t).options.features.as_bytes() }) }
    fn LLVMCreateTargetDataLayout(_t: *mut Machine) -> *mut DataLayout {
        Box::into_raw(Box::new(DataLayout::parse(X86_64.as_bytes()).unwrap()))
    }
    // Choices between LLVM's own selectors: nothing to choose here.
    fn LLVMSetTargetMachineAsmVerbosity(_t: *mut Machine, _on: Bool) {}
    fn LLVMSetTargetMachineFastISel(_t: *mut Machine, _on: Bool) {}
    fn LLVMSetTargetMachineGlobalISel(_t: *mut Machine, _on: Bool) {}
    fn LLVMSetTargetMachineGlobalISelAbort(_t: *mut Machine, _mode: c_int) {}
    fn LLVMSetTargetMachineMachineOutliner(_t: *mut Machine, _on: Bool) {}
    fn LLVMTargetMachineEmitToFile(t: *mut Machine, m: M, file: *const c_char, kind: c_int, err: *mut *mut c_char) -> Bool {
        match emit(t, m, kind).and_then(|d| io::write_file(cstr(file), &d)) {
            Ok(()) => 0,
            Err(e) => {
                put(err, message(e));
                1
            }
        }
    }
    fn LLVMTargetMachineEmitToMemoryBuffer(t: *mut Machine, m: M, kind: c_int, err: *mut *mut c_char, out: *mut *mut Buffer) -> Bool {
        match emit(t, m, kind) {
            Ok(d) => {
                put(out, Buffer::new(d, b""));
                0
            }
            Err(e) => {
                put(err, message(e));
                1
            }
        }
    }
    fn LLVMGetDefaultTargetTriple() -> *mut c_char { message(TRIPLE) }
    fn LLVMNormalizeTargetTriple(t: *const c_char) -> *mut c_char { message(normalize(&text(cstr(t)))) }
    fn LLVMGetHostCPUName() -> *mut c_char { message(host_cpu()) }
    fn LLVMGetHostCPUFeatures() -> *mut c_char {
        let l: Vec<String> = Feat::native().names().map(|n| format!("+{n}")).collect();
        message(l.join(","))
    }
    fn LLVMAddAnalysisPasses(_t: *mut Machine, _pm: *mut c_void) {}
}
