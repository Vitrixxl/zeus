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
