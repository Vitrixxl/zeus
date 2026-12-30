# Where the work stands (2026-12-30, 06:00)

Zeus compiles C, C++, Rust and Crystal programs from end to end, as a compiler of LLVM IR (`zeus`), as a compiler driver (`zeus cc`, `zeus c++`), as a linker that takes bitcode (`zeus ld`) and as a
drop-in `libLLVM.so` (C API, `docs/notes/capi.md`). The details are in `docs/notes/`, one page per crate; `docs/notes/perf.md` tells what made what faster, and `docs/notes/bugs.md` every bug with its test.

## What works

| Check | Result |
|---|---|
| `bench/zeus-gate` (before each publication): SQLite, Lua, zlib, zstd in five configurations, c-testsuite | all right |
| `tests/ll` and `tests/fuzz`: one small file per bug ever found | 210 of 210, at -O0, -O1, -O3, whole program, `-march=native` (one needs more stack than there is at -O0, with clang too) |
| c-testsuite; gcc's torture; LLVM's unit tests | 220 of 220; 1644 of 1647, 1743 of 1744, nothing wrong, the others refused by name |
| The 341 programs of the bench, -O1, -O3 | right |
| `tests/driver/run`: what a compiler driver must know (shared libraries, TLS, exceptions across libraries, static, sanitizers...) next to clang | 149 of 149 |
| Real projects, built by `zeus cc` and `zeus c++`, with their own tests: CPython 3.13, Git, Perl, PHP, PostgreSQL 17.5, FFmpeg, OpenSSL, SQLite, Redis, curl, NumPy, abseil, GMP, tokio, ripgrep, serde_json and thirty others | the same results as with clang: table in `docs/notes/real.md` |
| Intel's intrinsics up to AVX2, SHA and AES (1,010) | none refused, none wrong; 3,000 random chains |
| Crystal 1.22.3, not modified, on Zeus's library | same output as with LLVM, debug and release |
| Random programs | csmith, yarpgen, `irgen`: 59,000 programs in the last hour (7,500 of them unusable), one wrong result and one crash, fixed. `bench/zeus-small`, new: 5,000 to 9,000 small functions a second against answers of its own; eight wrong results in its first hour, fixed, then none in 700,000 functions |

## Speed: 341 programs, times `clang -O3`, 05:40, two agents at work on the machine

| Family | One file at a time |
|---|---|
| Integer code (C) | 1.04 |
| C++ | 1.04 |
| Rust | 1.06 |
| Floating-point loops | 1.43 |
| Vectors | 1.22 |
| All | **1.165** |

- 190 programs are faster than clang's by more than 2 %, 43 slower. Worst: ss-st-bubblesort 0.87, ss-sh-sieve 0.87, ss-sh-hash 0.88, ss-himenobmtxpa 0.91, ss-st-oscar 0.92, ss-huffbench 0.92, rs-regex 0.92, ss-shpp-ary2 0.93.
- Whole program (`--exe`, 324 programs, 01:05): 1.256; clang's LTO 1.055. Rust through the linker with Zeus's allocator (02:50): 1.18; clang's LTO 1.07.
- Real programs (`docs/notes/real.md`): PHP 1.07, CPython 1.06, Lua 1.22, QuickJS 1.11, Redis 1.10, zstd 1.03 to 1.16, SQLite 1.06, OpenSSL without assembly 1.00.
- One processor (Lion Cove) was measured. On its small cores the mean is lower, 1.05: they remember fewer jumps.

## Compile time

SQLite at -O3, loaded machine: about 2.1 s on one thread, 0.5 s on all cores; clang -O3 18 s. Over the bench, 6.2 times faster than clang one file at a time. `--time-passes` and `target/loops/areas.sh`
say where the time goes: it is flat now, `combine` 13 %.

## Refused by name, or not done

- `-g` gives files, lines and functions, inlined ones too (gdb's `bt`, `addr2line`, `perf`, Rust's backtraces, as with clang), not variables nor types: `docs/notes/debug.md`.
- Other processors than x86-64: refused by name.
- AVX-512, also in functions that ask for it and are chosen at run time (simdjson, simdutf, Highway): 53 intrinsics are missing, the list is in `real.md`.
- `asm goto` (`callbr`): the Linux kernel. No other project tried needs it. Scalable vectors, AMX, i256 to float.
- `-S` (use `objdump -d`).

## Next, by value

1. Wrong code first: `bench/fuzz/start small 3600` every night, and teach it exceptions, structures by value, atomics, whole programs.
2. Debug information: variables and types.
3. The programs still behind clang (list above); most lose a few percent in several places.
4. Compile time of projects with many executables: whole program is done again for each one (`-fno-lto` avoids it).
5. AArch64.

## Traps that cost time

- **Sources move while others edit.** `bench/publish FILES` commits these files only, tested over the last commit; `FROM=folder` takes them from a copy already checked.
- **Finding the crate at fault**: `bench/zeus-bisect FILE.ll` gives the pass. By hand: `--passes=N` (the copies for AVX2 count as a pass), then the IR after it (`--emit-ll`) through `clang -O0`: right means legal or
  x64, wrong means that pass. `llc -O2` on Zeus's IR tells whose loss a slow program is.
- **A reduction can go astray**: calls that do not match their function, uninitialized memory. Forbid `llvm-reduce` to touch the arguments, and check that clang -O0 and -O2 agree on the result.
- **A test must fail before the fix.** Run it with the last published binary: twice tonight it passed there and proved nothing.
- **Tests that are never used**: `zeus-check --suite ll` says `NOT USED` for a file that clang refuses.
- **Timings on a loaded machine lie**: alternate the versions in the same run, compare pairs, cores 0-7 only. The place of the code in memory alone moves a short loop by 13 %.
- LLVM has bugs too: `longjmp` through a buffer on the stack (gcc's pr64242) crashes because of LLVM itself; `-O0 -flto` with an ifunc crashes clang 23.
