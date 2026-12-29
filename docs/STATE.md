# Where the work stands (2026-12-29, 15:45)

First day of work, one afternoon with ten agents. Zeus compiles C, C++ and Rust from end to end. The details are in `docs/notes/`, one page per crate with a
section "State and next steps".

## What works

| Check | Result |
|---|---|
| `bench/zeus-gate`: SQLite, Lua, zlib, zstd at -O1, -O3, whole program with and without the allocator, x86-64-v3 | all right |
| c-testsuite, at every level | 220 of 220 |
| gcc's torture tests at -O3 | 1644 of 1647, nothing wrong, 3 refused by name (asm goto, an initializer) |
| C++ exceptions, Rust with threads and panics, with rustc's std or std compiled by Zeus | right |
| Random programs (csmith, yarpgen, own generators) | still find bugs: see `docs/notes/bugs.md` |

`zeus cc`, `zeus c++` and `zeus ld` stand in for clang and the linker. As rustc's linker with `-Clinker-plugin-lto`, Zeus also optimizes the standard library.

## Speed: `bench/zeus-bench --config O3,zeus`, 60 programs, build of 15:21, loaded machine

Ratio to `clang -O3`, more than 1 is faster.

| Family | Per file | Whole program | clang -flto |
|---|---|---|---|
| Floating-point loops | 1.42 | 1.52 | 1.03 |
| Vectors, hand-written or not | 1.03 | 0.97 (5 programs) | 1.03 |
| Integer code | 0.94 | 0.95 | 1.01 |
| C++ | 0.92 | 0.92 | 1.03 |
| Rust | 0.83 | not measured | 1.07 |
| All | **1.02** | 1.08 (46 programs) | 1.03 |
| Compile speed | **6.1 times** | 6.2 times | 1.1 |

Worst: rs-skia 0.65, tramp3d 0.66, rs-nbody 0.70, coremark 0.77, tsvc-packing 0.77, map-tree 0.79, himeno 0.80, fhourstones 0.84.
The machine was at a load of 35 to 40: most rows are uncertain by more than 1 %. **Measure again on a quiet machine before concluding.**
SQLite at -O3 compiled in 2.9 s with 4 threads on a loaded machine (clang -O2: 8.4 s on one core, quiet). The goal is 1 s.

## Next, by value

1. The open rows of `docs/notes/bugs.md`. Wrong code first.
2. A quiet reference run of `zeus-bench --all`, kept in `bench/results/`.
3. Integer code, C++ and Rust up to clang: 14 to 26 % more instructions than LLVM. Method: hot functions with perf (`bench/zeus-hot`), both assemblies
   side by side, a cause, a small `.ll` in `tests/perf/`, one line in `docs/notes/perf.md`, then the owner of the crate fixes it. To tell the optimizer from
   the code generator: `--emit-ll`, then `llc -O2` on that IR against Zeus's own code. This had just been started.
4. Never slower than clang on loops: syrk, syr2k, himeno, trisolv, packing. When the cost model is unsure, keep the plain version.
5. Code size (2 to 3 times clang's on loops, 1.35 times on integer code).
6. Whole-program Rust in the benchmark (`zeus ld`), profiles (`-fprofile-generate`, `-fprofile-use`: written, not tried with the whole chain), `-S`.
7. LLVM's C API with a real compiler on top (`docs/notes/capi.md`).
8. Debug information (line tables first), then AArch64.

## How the work was organized

One agent per crate, all in this folder, each with its own `CARGO_TARGET_DIR=target/<crate>`, writing its API in `docs/notes/<crate>.md`; one agent for tests and
benchmarks, who also sorts the bugs by crate; a coordinator who owns `crates/driver` and `crates/rt`, runs the whole chain, forwards bugs and publishes.
It works, but ten agents testing at once load the computer several times over: five processes at most each, `nice -n 19`, sweeps on the other machines.

## Traps that cost time

- **Sources move while others edit.** A red result may be somebody's half-finished edit: rebuild before accusing. `bench/publish` tests a frozen copy.
- **Finding the crate at fault**: `--passes=N` gives the pass that triggers a bug, not always the culprit. Compile the IR after it with LLVM
  (`--emit-ll`, `clang -O0`): right means legal or x64 (`crates/legal/examples/legal` tells which), wrong means that pass.
- **Isolating a function** with `llvm-extract` destroys block addresses (computed gotos): always keep a control where LLVM compiles the same function.
- **Test cases must be deterministic**: a reduced program that prints garbage or uninitialized data proves nothing. Check that its reference output does not change.
- **Timings on a loaded machine lie**, by a factor of 2 on programs limited by memory. Alternate the versions and compare pairs; cores 0-7 only.
- LLVM has bugs too: `longjmp` through a buffer on the stack (gcc's pr64242) crashes because of LLVM itself.
- The allocator must be linked after the main optimizations: until then `malloc` is the libc's, which the optimizer knows.
