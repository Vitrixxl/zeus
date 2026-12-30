# Measuring and testing Zeus

All tools build themselves (`bench/runner`, its own workspace), use LLVM 23.1.7 from `outils/` as reference, and take the newest of
`target/{release,fast}/zeus` and `target/coord/{release,fast}/zeus`, or `ZEUS=path` (better while others build). Each has `--help`.

| Command | What for | Time |
|---|---|---|
| `bench/zeus-check` | wrong code: 3 600 small tests (c-testsuite, gcc torture, LLVM's unit tests, `tests/ll`) at each level | 15 to 30 s a level |
| `bench/zeus-check --suite programs --config zeus` | same, on the programs of the corpus | 1 min |
| `bench/zeus-bench` | speed of Zeus next to `clang -O3`, default subset | under 1 min |
| `bench/zeus-bench --all` | everything (293 programs) | 5 to 10 min, 20 the first time |
| `bench/zeus-bench --only 'poly-*,sqlite' --config O3,native,zeus,zeus-native --details` | a choice; families: int float vec cpp rust | |
| `bench/zeus-bench --config 'O3,zeus,zeus:-O3 --no-x'` | Zeus with other options; `label=command {in} {out}` for any compiler | |
| `bench/zeus-bench --compare a.json b.json` | two results: is the new version faster? | |
| `bench/zeus-bisect sqlite` or `bench/zeus-bisect x.c` | which file, pass and function break a program, with the IR before and after, and the crate at fault. `--brief`: one line | seconds |
| `bench/zeus-hot sqlite zeus` | where a program spends its time: counters, functions, hottest instructions | seconds |
| `bench/zeus-fuzz --time 60` | random programs here (csmith, yarpgen, our own IR generator, llvm-stress) | |
| `bench/zeus-fuzz one ir 1234` / `reduce x.ll` | replay a seed / shrink a failing file | |
| `bench/zeus-small --time 100 --jobs 12` | small functions at random, against answers it works out itself; shrinks what is wrong | 5,000 to 9,000 functions a second |
| `bench/fuzz/start 600` | the same on the three other machines (8 processes each, 4 when they are busy, lowest priority); failures come back shrunk to `tests/fuzz/`. Sorted in `bugs.md` | |

**How a speed is measured.** All configurations start from the same bitcode. User-mode cycles, on a fast core with its own L2 that no
other run of these tools can take (locks in `/tmp/zeus-core-*`). Configurations take turns, one run each, until every median is known within
0.4 % or the time is up. `~` marks a ratio uncertain by more than 1 %: do not conclude from it, use `--precise`. Output is compared with
`clang -O0`'s; a wrong program has no speed.

**Cores**: on this machine only 0-7 are fast. 12 and 13 announce 6.3 GHz but are slow cores (`/sys/devices/cpu_atom/cpus` = 8-19;
the same loop takes 0.37 s on core 2, 0.60 s on core 12). `docs/ir.md` says otherwise.

**Traps**
- Compile time is user cycles on one core (counted at 5 GHz) plus kernel time, link left out (LTO: link included).
- Rust programs: the crates are compiled by each configuration, the standard library stays as rustc ships it.
- `native` strips the processor from the bitcode's attributes; code the sources choose by `#ifdef __AVX2__` stays SSE2.
- `pgo` and `max` train on the measured input: an upper bound.
- A `stress` program of the fuzzer is only compiled, never run: its behaviour is undefined.
- The machine is shared: random tests run only on the other machines, `zeus-check` uses 6 processes, no `zeus-bench --all` while
  others work. Under load the medians hold (user cycles), the last percent does not.

**FMA.** A program built for a processor with FMA may give other last digits than `clang -O0`. For `-march=…` and for Zeus above `-O1` (it
picks AVX2 versions when the program runs), an output is also accepted when it equals clang's own with `-march=native`, or when only
the last printed digit or a relative 1e-6 differs; `zeus-bench` lists what was accepted this way and why. Whole numbers must be equal.

# What LLVM 23.1.7 leaves on the table

Measured on 2026-12-29 (Core Ultra 7 255HX, fast cores), 293 programs, `bench/results/llvm-reference.json`. The machine was
loaded: 30 % of the medians are uncertain by more than 1 %, so read families, not single percents.

Speed relative to `clang -O3` (geometric means; `ss-matmul_f64_4x4` left out, LTO deletes its loop):

| Family | programs | -O2 | -march=native | LTO | PGO | all three |
|---|---|---|---|---|---|---|
| int | 105 | 0.989 | 1.011 | 1.031 | 1.027 | 1.088 |
| float | 78 | 0.987 | 0.987 | 1.035 | 1.007 | 1.037 |
| vec | 42 | 1.000 | 1.083 | 1.040 | 0.998 | 1.180 |
| C++ | 50 | 0.978 | 1.076 | 1.035 | 1.075 | 1.182 |
| Rust | 17 | 0.981 | 1.006 | 1.070 | 1.022 | 1.074 |
| **all** | 292 | 0.987 | 1.026 | 1.036 | 1.025 | **1.102** |
| code size | | 0.88 | 1.17 | 0.91 | 0.88 | 0.93 |

Compile cost next to `-O3` (5 programs, configurations alternated): `-O2` 0.94, `-march=native` 1.04. `compile_s` in that JSON file was taken
at different loads: do not use it.

LLVM's own switches are worth 10 % together. Loops transformed by hand are worth far more: 24 PolyBench kernels (`corpus/polytuned`,
`bench/zeus-bench --only tuned,'poly-*' --config O3`). **No fast-math needed**: with SSE2, 22 of the 24 give the same bits as the plain loops,
because additions keep their order (checked with `POLY_BITS=1`). Only symm and syr2k add their terms in another order.

| 24 kernels, kernel time only | speed / -O3 |
|---|---|
| `-O3 -march=native` | **0.82** |
| `-O3 -floop-interchange` | 1.08 |
| `-O3 -march=native -ffast-math` | 1.01 |
| by hand, SSE2 only | **3.14** |
| by hand, AVX2 and FMA | **5.28** |

(Best of 7 runs of each kernel, PolyBench's own timer, on a loaded machine: two measurements an hour apart gave 3.07 and 3.14, 5.03 and 5.28;
a single kernel moves by up to 30 %. Whole programs, initialization included: 2.4 and 3.6.)

## Priorities, largest first, with the cause seen in perf

| # | What to do | Where, speed / -O3 | Cause |
|---|---|---|---|
| 1 | Interchange, then tile and keep a block of the result in registers (unroll-and-jam), B packed | 2mm 3.7 to 12, 3mm 3.6 to 9.9, doitgen 3.9 to 9.1, trmm 4.6 to 8.7, covariance 4.1 to 9.7, correlation 4.3 to 7.4, symm 3.7 to 7.9, syrk/syr2k 2.7 to 6.2, gemm 2.4 to 6.4, lu 3.9 to 6.2, cholesky 2.6 to 4 (SSE2 to AVX2) | `C[i][j] += A[i][k]*B[k][j]`: one scalar add at a time, and the store of `C[i][j]` stays in the loop |
| 2 | Unroll-and-jam the outer loop around a strict sum; fuse loops over the same matrix; interchange the transposed one | mvt 8.8 to 13, bicg 4.7 to 6.4, gemver 4.8 to 5.9, atax 1.1 to 2.1, gramschmidt 4.1 to 4.8 | one chain of additions, 2 to 3 cycles each. Four rows at once = four chains, same rounding, no fast-math |
| 3 | **Never fuse a multiply into a loop-carried sum** | native / -O3: doitgen 0.43, 3mm 0.43, 2mm 0.46, cholesky 0.54, lu 0.68, neural 0.57, fp-convert 0.56, tsvc-looprerolling 0.63 | an FMA in the chain takes 4 cycles where `addsd` takes 2 or 3. Fuse only outside the critical chain, or with several accumulators |
| 4 | Vectorize recurrences across the other loop | adi 4, seidel 2.5 to 2.8, nussinov 4.7 to 8, deriche 2 | the inner loop depends on itself, the outer one does not (seidel: four rows in flight, two columns apart) |
| 5 | Versions for newer processors chosen at run time, first `roundsd`, `popcnt`, 256-bit division and compares | perlin 2.5, revertbits 3.6, matmul_4x4 2.5, tsvc-searching 2.2, dt 2.0, puzzle 2.0, bitcount 1.4, gsm 1.4, heat-3d 1.4 | SSE2 has no `floor`: perlin calls libm for each one; the others: twice the width |
| 6 | Whole program by default (`--exe`) | dry 3.5, enc-pc1 1.8, spectral-norm 1.5, wasmi 1.7, crystalmk 1.2 | enc-pc1 and dry are one file: LTO wins only by knowing nobody else sees the globals, which then live in registers. wasmi: small functions of another crate |
| 7 | No wide load over narrow stores just made | ms-08-main 5.0 with LTO | 57 % of the time on one `movapd 0x18(%rsp)`: 16 bytes loaded across two 8-byte stores, no store forwarding |
| 8 | Inline and lay out by hotness, call the likely target directly | methcall 1.5 to 3.1, awfy-json 1.5, bounce 1.4, ks 1.35, tinyxml2 1.3, js-json 1.2, sqlite 1.15 (PGO) | `toggle_value` is two instructions behind an indirect call; ks: the hot loop is entered in its middle |
| 9 | Do not vectorize table lookups | ecbdes **0.39** with native | DES tables through `vpgatherqq`, with moves between register files around it |
| 10 | Keep branches the processor predicts | st-bubblesort 0.56 with native | same work, four times the mispredictions (1.2 M against 0.3 M) |
| 11 | Tile stencils in time | fdtd-2d 2 to 3.3, jacobi-2d 1.7 to 1.9, heat-3d 0.9 to 1.3 | data larger than L2, one step per pass over it. Grows with the data |

What the loop vectorizer gives up on, in 66 500 refusals over 1 137 files: an unknown trip count or several exits (26 %), a call in the loop
(22 %), a value used after the loop that is no reduction it knows (17 %), control flow it cannot turn into selects (6 %). Reordering
floats is only 1.6 %. Integer programs are dominated by neither: their time is in branches, loads and calls (rows 6, 7, 8).

# State and next steps

Work stopped on 2026-12-29 at 15:35, by the user's decision (load of the computer). Nothing of ours runs any more, here or on the other machines.

## What works

- `corpus/`: 293 programs plus 48 hand-transformed kernels, every recipe tried. `zeus-check`: 3 611 small tests, usable on any configuration.
- `zeus-bench` default run: 52 s with the load of that afternoon. First numbers for Zeus (binary of 15:11, 60 programs, one run, many ratios marked `~`):
  speed / `clang -O3` 1.02 in all; float 1.45, vec 1.04, int 0.94, C++ 0.92, Rust 0.84. Compiles 5 times faster. **No wrong output.**
  Weakest: tramp3d 0.64, rs-skia 0.68, rs-nbody 0.70, coremark 0.78, himeno 0.79, map-tree 0.79, tsvc-packing 0.81.
- `zeus-bisect` names the file, the pass and the crate; `zeus-hot`, `zeus-fuzz`, `bench/fuzz/start` (three other machines) work.
- `bench/runner` builds without a warning.

## In the middle of

1. **Configuration `zeus-ld`: done** (2026-12-30). Zeus in place of the linker, as people use it: each bitcode file gets a name in `.o`, `clang --ld-path=DIR/zeus-ld` calls the binary, lld
   finishes. It compiles Rust's std and links Zeus's memory allocator in, which `lto` does not: `zeus-ld-plain` is without the allocator, `zeus-ld-native` for this processor. Its compile time is
   the whole link. `zeus-wp` (`--exe`) hides `__rustc::__rust_dealloc`, which Rust's native std calls: no Rust program links with it. `zeus-check` does not know `zeus-ld`: it uses plain objects.
2. **`zeus-bisect PROGRAM --config zeus-wp`** runs `--exe` on one file at a time and stops on undefined symbols. When the command has `{ins}`: give it all the
   files, skip the search of the file, and let `by_clang` compile the single `.ll` of the whole program. For `zeus-ld`, `ZEUS_KEEP=1` keeps `zeus.o`,
   which holds the IR when `zeus=--emit-ll` is given.
3. **One `zeus-bench --all` on a quiet machine**, kept as `bench/results/<date>-reference.json`. Not done: the load never went down.

## Next, by value

1. The three points above: whole program is the mode people get, and nothing measures it on Rust today.
2. Retest `bugs.md` on a fresh build, sort the two yarpgen cases nobody looked at, then `bench/fuzz/start 3600` at night.
3. Redo `llvm-reference.json` quietly: 30 % of its medians are uncertain, and its `compile_s` is not usable.
4. Teach the fuzzer what it still never writes: exceptions (`invoke`), `musttail`, structures by value, atomics, whole-program mode with several files. (Since 2026-12-30 `irgen.rs` writes arrays
   received by address, that may be the same as any other; local arrays; bytes read and written as another type; pointers that walk through an array; calls through constant tables.)
   `irgen.rs` is the place; C++ and Rust are only tested by the corpus.
5. PGO: Zeus has `--instrument` and `--profile`; add a configuration that trains, like `pgo`. Use `train` inputs that differ from the measured ones.

## Traps

- Copy the binary before a long test (`cp … /tmp/zeus-1521; ZEUS=…`): others rebuild it meanwhile. `cp` onto a running binary fails with
  "Text file busy" and leaves the old one: look at the result.
- Cores 12 and 13 are slow ones. Processor time changes with the load, user cycles hardly do.
- `clang -march=native` does nothing on bitcode whose functions name their processor: strip those attributes (`unpinned`).
- `llc`, `clang -O1` or a deliberately broken script in place of Zeus is the way to test the tools themselves.
- A "wrong" program may be at fault: undefined behaviour (`__builtin_clz(0)` from csmith), uninitialized values (TSVC with too few iterations), FMA. The
  fuzzer asks clang -O1 and -O3 first, which is not a proof.
- A reduction can slide to another bug: the kind of message must stay the same, see `compile` in `fuzz.rs`.
- `zeus --verify` finds in a second what bisection takes a minute to find. Always first.
- `--emit-ll` must come after `-c` on the command line.
- Hand-written "same result" kernels must be checked bit by bit (`POLY_BITS=1`): the first `gemm` here added its terms in another order.
- To stop the random tests, kill `fuzz`, `llvm-reduce` and `zeus` on each machine: ending the local script leaves them running.

**Tests that did not count** (2026-12-30): `zeus-check --suite ll` skipped without a word the tests on which clang -O0 and -O3 disagree or that it refuses: twelve of ours. It now lists them (`NOT USED`)
and fails. A test may say what it wants when clang cannot: `; wanted: 40`, `; wanted: exit 42`.
Worse, found at 05:40: two checks at once ran each other's executables, and wrote for good, in `.no` files, that a dozen good tests were unusable. Names now carry the process.
Two builds that share one `CARGO_TARGET_DIR` can take each other's binary: one directory each.


**Random programs, objects** (`irgen.rs::relay`, 2026-12-30, 04:00): objects of 4 to 48 bytes copied from variable to variable, by memcpy or in pieces, through pointers that come out of calls or of memory,
some variables dying on the way. The bug of `opt_lifetime_through_unknown_pointer.ll`, there for weeks, shows in 90 seconds with it.

**Intel's intrinsics** (`bench/fuzz/intrinsics.py`, 2026-12-30, 04:35): the 1,010 functions of `immintrin.h` up to AVX2, SHA and AES included, one by one (`each`), then random chains of 20 to 160 of them
(`chains N`), against clang -O0; `--sse` without AVX; `reduce` shortens a wrong one. Results that are not numbers are replaced by 7: which bits they have is nobody's promise. State: none refused, none wrong,
2,997 chains of 3,000 right; three stopped the compiler (`nest_lanes_from_one_insert.ll`). The first run had 30 refused (rounding, dot products, string comparisons, half floats, SHA).

**Small functions** (`bench/zeus-small`, `bench/runner/src/small.rs`, 2026-12-30, 05:10): functions of 1 to 12 operations, 400 in a module: integers of 1 to 128 bits, vectors, floats, extensions, overflow
tests, loads and stores at random places of two buffers that may be one, tables, branches, short loops. The answers are not asked of clang: the tool executes each function on 24 inputs itself, with what is
poison and what a NaN may be, so it can put `nsw`, `exact` or `disjoint` where they are true, and compare every byte that is certain. Checked against `clang -O0` and `-O2`: 104,000 functions, no difference.
A wrong one is made smaller at once (each simpler function has its own answers) and written as a program for `tests/ll`. In its first half hour, on compilers that csmith, yarpgen and `irgen` had been testing
for days: seven wrong results and one refusal. `--seed K --batches 1` replays a batch, `--seed K --show` prints it, `"clang -O2"` as a configuration tests the tool.
**Run it before each delivery.** What it does not write yet: calls, structures, exceptions, atomics, `memcpy`.
