# Where the work stands (2026-12-30, 03:00)

Zeus compiles C, C++, Rust and Crystal programs from end to end, as a compiler of LLVM IR (`zeus`), as a compiler driver (`zeus cc`, `zeus c++`), as a linker that takes bitcode (`zeus ld`) and as a
drop-in `libLLVM.so` (C API, `docs/notes/capi.md`). The details are in `docs/notes/`, one page per crate; `docs/notes/perf.md` tells what made what faster, and `docs/notes/bugs.md` every bug with its test.

## What works

| Check | Result |
|---|---|
| `bench/zeus-gate` (before each publication): SQLite, Lua, zlib, zstd in five configurations, c-testsuite | all right |
| `tests/ll`: one small file per bug ever found | 172 of 172, at -O0, -O1, -O3, whole program, `-march=native` (one needs more stack than there is at -O0, with clang too) |
| c-testsuite; gcc's torture; LLVM's unit tests | 220 of 220; 1644 of 1647, 1743 of 1744, nothing wrong, the others refused by name |
| The 341 programs of the bench, -O1, -O3 | right |
| `tests/driver/run`: what a compiler driver must know (shared libraries, TLS, exceptions across libraries, static, sanitizers...) next to clang | 79 of 83; the others are known and written in their folder |
| Real projects, built by `zeus cc`, with their own tests | zlib, lz4, libpng, libjpeg-turbo, libsodium, serde_json: all pass. More are being tried |
| Crystal 1.22.3, not modified, on Zeus's library | same output as with LLVM, debug and release |
| Random programs | see `docs/notes/bugs.md`. Since 02:20 our generator of IR writes what it left out before: in half an hour it found two kinds of wrong results and a crash, all in the compiler since the first day, all fixed |

## Speed: 341 programs, times `clang -O3`, 02:25, loaded machine

| Family | One file at a time |
|---|---|
| Integer code (C) | 1.02 |
| C++ | 1.03 |
| Rust | 1.04 |
| Floating-point loops | 1.43 |
| Vectors | 1.22 |
| All | **1.155** |

- Whole program (`--exe`, 324 programs, 01:05): 1.256; clang's LTO 1.055. Rust through the linker with Zeus's allocator (02:50): 1.18; clang's LTO 1.07.
- 63 programs are still slower than clang by more than 2 %, 182 faster. Worst: ss-dry 0.78, ss-salsa20 0.83, ss-st-bubblesort 0.87, ms-em3d 0.87, ss-sh-sieve 0.87, rs-regex 0.90, ss-sh-hash 0.90,
  ms-yacr2 0.90, ss-mandel-text 0.91. Ten of them lose in x64: `llc` on Zeus's own IR is level with clang or faster (table in `perf.md`).
- One processor (Lion Cove) was measured. On its small cores the mean is lower, 1.05: they remember fewer jumps.

## Compile time

SQLite at -O3, loaded machine: about 2.1 s on one thread, 0.5 s on all cores; clang -O3 18 s. Over the bench, 6.2 times faster than clang one file at a time. `--time-passes` and `target/loops/areas.sh`
say where the time goes: it is flat now, `combine` 13 %.

## Refused by name, or not done

- `asm goto` (`callbr`): the Linux kernel. No other project tried needs it.
- Constrained floating point (`-frounding-math`, `FENV_ACCESS`), scalable vectors, AMX, i256 to float.
- `-fstack-protector` has no effect yet, and that is said nowhere: being done. `stackrealign`, `preserve_none`, `preserve_most`, `ms_abi`: being done.
- Debug information is dropped. Then AArch64. `-S` (use `objdump -d`).
- Profiles: `--instrument` and `--profile` exist, a pass through `zeus cc -fprofile-generate` was never tried.

## Next, by value

1. The open rows of `docs/notes/bugs.md`. Wrong code first.
2. x64: the ten programs above, compare with a spilled value, lz4, salsa20 (registers).
3. More real projects with their tests, and their own benchmarks.
4. Teach the generators exceptions, structures by value, several files in whole-program mode.
5. Debug information (line tables first).

## Traps that cost time

- **Sources move while others edit.** `bench/publish FILES` commits these files only, tested over the last commit; `FROM=folder` takes them from a copy already checked.
- **Finding the crate at fault**: `bench/zeus-bisect FILE.ll` gives the pass. By hand: `--passes=N` (the copies for AVX2 count as a pass), then the IR after it (`--emit-ll`) through `clang -O0`: right means legal or
  x64, wrong means that pass. `llc -O2` on Zeus's IR tells whose loss a slow program is.
- **A reduction can go astray**: calls that do not match their function, uninitialized memory. Forbid `llvm-reduce` to touch the arguments, and check that clang -O0 and -O2 agree on the result.
- **A test must fail before the fix.** Run it with the last published binary: twice tonight it passed there and proved nothing.
- **Tests that are never used**: `zeus-check --suite ll` says `NOT USED` for a file that clang refuses.
- **Timings on a loaded machine lie**: alternate the versions in the same run, compare pairs, cores 0-7 only. The place of the code in memory alone moves a short loop by 13 %.
- LLVM has bugs too: `longjmp` through a buffer on the stack (gcc's pr64242) crashes because of LLVM itself; `-O0 -flto` with an ifunc crashes clang 23.
