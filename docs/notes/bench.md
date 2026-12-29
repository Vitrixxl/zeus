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
