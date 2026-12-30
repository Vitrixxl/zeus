# crates/capi: LLVM's C API on top of Zeus

`libzeus.so` has every function of `llvm-c/*.h` (LLVM 23.1), with the same numbers and ownership rules. A language that only uses
LLVM-C needs no source change, not even a new build.

## How a language switches

```sh
crates/capi/lier.sh release out/          # out/libLLVM.so.23.1: soname libLLVM.so.23.1, symbols versioned LLVM_23.1
LD_LIBRARY_PATH=out crystal build x.cr    # a compiler already linked with LLVM's library
cc compiler.o -Lout -lLLVM                # or link with it (libLLVM.so and libLLVM-23.so are there too)
```
A program that uses LLVM's C++ API (rustc, clang, c3c, ldc) cannot: those symbols are not there.

## Bugs found for the other crates (each with its test in crates/capi/tests/ll)

| Crate | What | Seen with |
|---|---|---|
| x64 | the epilogue frees 8 bytes with `pop rcx` when rcx holds the third part of a result (`x64-pop-rcx.ll`) | Crystal |
| legal or x64 | the caller of a plain `i1` function must mask the result: LLVM leaves garbage above bit 0 without `zeroext`, and tests with `testb $1` (`x64-i1-result.ll`, function `use`) | Crystal objects mixed with LLVM's |
| x64 | `naked` functions are refused. Crystal's `Fiber::swapcontext` is one: only `asm` then `ret`, no prologue | Crystal, every program |
| obj (inline.rs) | `//` starts a comment in AT&T assembly for LLVM | Crystal, same function |
| ll and bc | `asm` without `sideeffect` is deleted when its result is unused. LLVM only does that if the call is also `memory(none)`: `InlineAsm::side_effect` must be true for any other call (`asm-without-sideeffect.ll`) | Crystal `--release`, same function |

**All five are fixed in the real crates since 2026-12-29, 20:00** (tests in `tests/ll/`), and Crystal runs without a
patch since 2026-12-30. The first results had been obtained with a private copy of the other crates patched like this:

- `x64/src/emit.rs`: the `if n == 8 && ret { pop(RCX) }` shortcut switched off;
- `x64/src/lib.rs`: the refusal of `FnAttr::NAKED` switched off (enough for a body that is only `asm` then `ret`, not a real fix);
- `obj/src/inline.rs`: in the scanner, `//` skips to the end of the line, like `#`;
- `ll/src/body.rs`: `side_effect: true` always for `asm` (too strong: calls marked `memory(none)` should keep `false`).

Two costs per module that matter to compilers making hundreds of small ones (Crystal makes 506 for a hello world, about 0.2 ms each is fixed):
`ipo::par::threads()` asks the system each time (`available_parallelism` reads the cgroup files: keep the answer in a `OnceLock`), and
`driver/src/pipeline.rs::read` starts a thread even for one file.

## State and next steps (stopped on 2026-12-29, 15:33, on request)

`cargo check -p zeus-capi` passes on the real workspace. No edit is half made, but **the bitcode writer is new and on by default**: see "In the middle of".

### Coverage per header

"Implemented" means the function does not abort. Some do nothing on purpose: the 109 initializers of other back ends, the tuning options of
`PassBuilder.h`, the legacy pass managers, JIT event listeners. Names that abort print their own name first. The table comes from
`python3 crates/capi/gen/stubs.py --coverage` (without the option it writes `src/stubs.rs` again).

| Header | Implemented | Declared | Abort when called |
|---|---|---|---|
| Analysis.h | 4 | 4 |  |
| BitReader.h | 8 | 8 |  |
| BitWriter.h | 4 | 4 |  |
| Comdat.h | 5 | 5 |  |
| Core.h | 781 | 781 |  |
| DebugInfo.h | 100 | 100 |  |
| Disassembler.h | 0 | 6 | LLVMCreateDisasm, LLVMCreateDisasmCPU, LLVMCreateDisasmCPUFeatures, LLVMDisasmDispose, LLVMDisasmInstruction, LLVMSetDisasmOptions |
| Error.h | 7 | 7 |  |
| ErrorHandling.h | 3 | 3 |  |
| ExecutionEngine.h | 38 | 38 |  |
| IRReader.h | 2 | 2 |  |
| LLJIT.h | 20 | 20 |  |
| LLJITUtils.h | 1 | 1 |  |
| Linker.h | 1 | 1 |  |
| Object.h | 36 | 37 | LLVMMachOUniversalBinaryCopyObjectForArch |
| Orc.h | 68 | 68 |  |
| OrcEE.h | 5 | 5 |  |
| Remarks.h | 0 | 24 | LLVMRemarkArgGetDebugLoc, LLVMRemarkArgGetKey, LLVMRemarkArgGetValue, LLVMRemarkDebugLocGetSourceColumn, LLVMRemarkDebugLocGetSourceFilePath, LLVMRemarkDebugLocGetSourceLine and 18 more |
| Support.h | 4 | 4 |  |
| Target.h | 22 | 22 |  |
| TargetMachine.h | 37 | 37 |  |
| Transforms/PassBuilder.h | 17 | 17 |  |
| blake3.h | 0 | 9 | llvm_blake3_hasher_finalize, llvm_blake3_hasher_finalize_seek, llvm_blake3_hasher_init, llvm_blake3_hasher_init_derive_key, llvm_blake3_hasher_init_derive_key_raw, llvm_blake3_hasher_init_keyed and 3 more |
| lto.h | 0 | 79 | lto_api_version, lto_codegen_add_module, lto_codegen_add_must_preserve_symbol, lto_codegen_compile, lto_codegen_compile_optimized, lto_codegen_compile_to_file and 73 more |
| all | 1163 | 1282 | 119 |

### Limits a user can meet

- x86-64 ELF only; other targets exist by name but make no code.
- Debug information is kept, printed and written back, but objects have no DWARF. Asking for optimizations and then printing drops it.
- `LLVMRunPasses` only takes note; the work happens when code is made, or when someone looks at the module (`src/finish.rs`). Any pipeline is mapped to
  a level (0 to 3), pass by pass requests included. After it, named struct types and the types of variables come back flattened.
- `LLVMGetBitcodeModule2` and the lazy readers read everything at once.
- `llvm.experimental.stackmap` is refused. `LLVMDiscardValueNames` is accepted and ignored.
- A program that uses LLVM's C++ API cannot switch (rustc, clang, c3c, ldc).

### Tried for real

The same binary, built against LLVM 23.1, run with each library:

| What | Result | With the bitcode writer? |
|---|---|---|
| 14 C programs of `tests/c` (`cmp.sh`) | same output, real crates too | only `basics` since |
| Lua, C++, `lgc.c -g`, SQLite (16.5 MB) read and printed again (`text.sh`) | same bytes, from `.ll` and `.bc` | reading is not concerned |
| LLVM's own `llvm/test/Bindings/llvm-c` (`lit.sh`) | 22 of 23; `functions.ll` wants the `; Materializable` comment of lazy reading | not run again |
| Test suite of inkwell 0.11 (Rust, llvm-sys) | 181 of 183: one wants `stackmap`, one wants a linked function to change address | not run again |
| inkwell's Kaleidoscope and JIT examples | same results; optimized IR differs in form, as expected | not run again |
| LLVM's ORC C examples | same, except section names given to a custom memory manager | not run again |
| Crystal 1.22.3, unmodified Arch package, two programs (`target/crystal/run.sh a b`: hashes, exceptions, fibers, JSON, SHA-256), debug and `--release` | same output, with the real crates of f288e37 and nothing patched (2026-12-30, 00:55) | yes |
| Output of `finish.rs` for the Lua, C++ and Crystal modules at O2 and O3 | all 16 accepted by `opt -passes=verify`; the C++ one runs right | not concerned |
| 16 threads with a context each | same objects | not concerned |
| Up to 200 rounds of create, optimize, emit, JIT, dispose; 20 to 50 with LeakSanitizer | nothing grows | not run again |

Times, on a machine loaded by other work, so only orders of magnitude: SQLite `-O2` through the C API, one core, 25 s with LLVM and 5 s with Zeus;
`-O0`, 2.2 s and 1.1 s; Crystal debug build, code making for 506 modules, about 2.5 s and 0.8 s (one run); library 155 MB and 9.9 MB.

Crystal, 2026-12-30, loaded machine, LLVM's library / Zeus's: `--release` build of the first program 7.8 s / 2.5 s, of the second 7.4 s / 1.3 s (debug 1.9 / 1.3 and 1.5 / 1.3); the first
one then runs in 49 ms / 11 ms; executables of 1.69 MB / 0.96 MB.

### In the middle of

`src/bitwrite.rs`, a real bitcode writer (before it, `LLVMWriteBitcode*` wrote text, which it still does for whatever returns `Err`). It is checked by
`tests/bitcode.sh`: Zeus writes, LLVM's `llvm-dis` reads, and the text must be that of the original.

- Same text: Lua's `lapi`, `lstrlib`, `lvm` (O0 and O2), and four small files.
- `ex0.ll`, `ex2.ll` (C++): the `target_features` of `module asm` were cut at commas. Changed to return `Err`, so text, **after** the last run: not
  retested. To do: record 19 (`key NUL value`) for each `key: "value"`.
- `lgcg.ll` (debug information) falls back to text; the reason is not known yet: print the `Err` in `api/io.rs::bitcode`.
- Never tried: exceptions, bundles, function-local metadata, `lld -flto`, Zeus reading its own files.
- If in doubt, one line switches it off: in `api/io.rs::bitcode`, call `crate::print::module(m, false)` again.

### Next, by value

1. Run everything again with the bitcode writer on (`cmp.sh`, `lit.sh`, inkwell, Crystal), then finish the points above.
2. The four fixes in x64, obj, ll and bc, then Crystal with the real crates, and more of its own specs.
3. Give the driver an entry that takes a `zeus_ir::Module`, and lower the graph to it directly. Today the graph is printed as short text and read
   again: about 5 % of the time at `-O2`, about 40 % at `-O0`.
4. DWARF, once a crate can write it: the nodes are all in the graph.
5. `Disassembler.h`, then `stackmap`, then `lto.h` if a linker plugin is wanted. `Remarks.h` and `blake3.h` have no known user among languages.
6. More compilers that only use LLVM-C. Odin does, but its package was built for LLVM 22.

### How to run the tests

From the root of the workspace; the reference LLVM must be in `outils/llvm`. `CARGO_TARGET_DIR` chooses where things are built.

```sh
. outils/env.sh
export CARGO_TARGET_DIR=$PWD/target/capi
cargo test -p zeus-capi                              # numbers: big integers, exact decimal floats
crates/capi/lier.sh dev $PWD/target/capi/out         # the drop-in library (about a minute); `release` for timings
unset CARGO_TARGET_DIR
crates/capi/tests/cmp.sh $PWD/target/capi/out        # all of tests/c, or give the files
crates/capi/tests/text.sh $PWD/target/capi/out file.ll file.bc...
crates/capi/tests/bitcode.sh $PWD/target/capi/out file.ll...
crates/capi/tests/lit.sh $PWD/target/capi/out <copy of llvm/test/Bindings/llvm-c>
```
Always give the library's directory as an absolute path. For any other program: `LD_LIBRARY_PATH=$PWD/target/capi/out program`. Crystal keeps old
objects when the bitcode has not changed: empty `CRYSTAL_CACHE_DIR` before each comparison.
