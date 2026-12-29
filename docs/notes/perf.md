# Why programs built by Zeus are slower than clang -O3's

## Integer and scalar C

Stopped after the first step (2026-12-29, 15:50): **no cause found yet**, only which half of Zeus loses the time. Zeus built at 15:32, loaded machine,
`~` = uncertain by more than 1 %. Speed / `clang -O3`, higher is faster:

| Program | zeus | zl: Zeus's IR, `llc -O2` | lz: `opt -O3`, Zeus's back end | Look first in |
|---|---|---|---|---|
| coremark | 0.778 | 0.745 | 0.959 | opt, loops, nest, ipo |
| himeno | ~0.862 | ~1.112 | 1.047 | both halves are good alone: what x64 does with Zeus's own IR |
| stb-image | 0.888 | 0.914 | 0.963 | opt, loops, nest, ipo; then x64 |
| js-richards | 0.901 | ~1.043 | ~0.920 | x64 |
| ms-comd | ~0.904 | ~1.002 | ~0.831 | x64 |
| llama2 | ~0.883 | llc fails on Zeus's IR (reason not looked at) | ~0.970 | |
| blake3-portable | 0.917 | 1.020 | 0.995 | what x64 does with Zeus's own IR |
| ms-fhourstones | ~0.920 | ~0.911 | ~1.021 | opt, loops, nest, ipo |
| monocypher | 0.978 | 1.033 | 0.956 | x64 |
| blake3-sse2 | 0.989 | 0.981 | 0.942 | |

Not measured this way: zlib, lua-richards, box2d-tumbler, sqlite, zstd.

To do it again: `zeus-bench --only P --config 'O3,zeus,zl=<script> {in} {out},lz=<script> {in} {out}'`, with one script for each half:
- zl: `zeus -O3 --emit-ll $1 -o $2.ll && llc -O2 -relocation-model=pic -function-sections -filetype=obj $2.ll -o $2`
- lz: `opt -O3 $1 -o $2.bc && zeus -O0 -c $2.bc -o $2`

Then `perf` on coremark (`zl` against O3: same back end, so every difference is in the IR), and on js-richards and ms-comd (`lz` against O3: same IR,
so every difference is x64's).

## Rust and C++

Stopped at the user's request after the first two programs (2026-12-29, 15:40; Zeus built at 15:31). **Two causes, both checked on their small `.ll`**
(`clang -O3 -c` against `zeus -O3 -c`, then `objdump`). The crate is the likely owner: the test by swapping the back end was not done.
No fix was made, and the baseline of all C++ and Rust programs was cut before it gave a result.

| Crate | `.ll` in tests/perf/ | What clang does | What Zeus does | Slows |
|---|---|---|---|---|
| **opt**: if-conversion. **Done in the evening**, map-tree 0.84 to 0.93 | tree_descent_select.ll | `cond ? n->right : n->left`: one load from a chosen address, result picked by `cmov`; the only jumps are the test for null at the start and the loop | a jump for each side: 5 jumps, no `cmov`. The way down a tree is a coin toss: 4.1 M mispredictions against 1.0 M, with 5 % fewer instructions | map-tree (326 M cycles against 258 M: 0.79), any `std::map`/`set` |
| **loops**: full unroll. **Done in the evening**, rs-nbody 0.70 to 0.74 only: see below | triangular_nest_unroll.ll | unrolls a nest whose inner count depends on the outer counter (`for i in 0..5 { for j in i+1..5 }`): no loop left, the array lives in registers, then vectorized two by two | both loops stay, each access goes to the stack: 951 M instructions against 725 M | rs-nbody (273 M cycles against 190 M: 0.70) |

**rs-nbody, what is left**: no loop remains on either side, but clang computes two pairs of bodies at once (`sqrtpd`, `divpd`),
and nest's SLP only joins x and y of one body, one `sqrtsd` and one `divsd` per pair. Owner: **nest** (SLP across two independent chains).

**Run of 20:00** (default subset, 4 at a time, load 8; before the evening's changes / after, against clang -O3): all 1.019 / 1.020; float 1.384 / 1.385, vectors
1.029 / 1.028, integers 0.957 / 0.951, C++ 0.926 / 0.935, Rust 0.841 / 0.843. The right frequencies (`freq.rs`) gave lulesh +11 % and ms-comd +2 %, and took
3 % from ms-health and md4c, not looked at. Far more instructions than clang, so the first to look at: himeno 2.7 times, rs-skia 1.9, tramp3d 1.6,
coremark 1.4, rs-collections 1.4, rs-deflate 1.3.

**After the work of 20:20**: map-tree 0.93, ms-treeadd 1.00 (0.03 before: nobody had measured it), ms-hpccg 1.00, ms-minife 0.93, ms-pennant 0.94 (did
not link before). In `lower_bound` x64 still compares twice, for the `seta` and for the `cmova`, with a load in between that changes no flag.
The default subset of 60 programs hid the last four: use `--all` for the reference.

**coremark, 0.77 to 0.99** (20:45). Three causes: a checksum bit by bit (14 % of the time) that clang reads in a table (`linear.rs`); a state machine that
went back to its switch at each character (`automaton.rs`); the rest is `matrix_test`, 10 % slower, not looked at.

**Run of 20:40** (default subset, load 15, c702a34 / with these two passes *and the unfinished work of the x64 agent*): all 1.029 / 1.036, integers 0.958 / 0.977, C++
0.942 / 0.947, Rust 0.844 / 0.850, float 1.417 / 1.409, vectors 1.032 / 1.035. Compile speed 6.1 / 5.7 times clang's. Lost: ms-comd 5 %, llama2 2 %.

**rs-skia (0.65), first look**: 1.86 times clang's instructions. The pipeline's stages are the hot functions on both sides; Zeus stores and reloads the groups of
vectors between them where clang keeps them in registers (`evenly_spaced_2_stop_gradient`, `load_dst_tail`, `source_over_rgba`). Start from inlining and SROA of the
by-reference arguments.

**To take up again**: not looked at yet, worst first (20:00): ms-tramp3d 0.63, rs-skia 0.65, himeno 0.67, tsvc-packing 0.77, coremark 0.77, map-tree 0.84,
rs-wasmi 0.85, rs-chess 0.85, stb-image 0.87, rs-json 0.88, rs-deflate 0.88, llama2 0.88, rs-regex 0.89, js-richards 0.89. `bench/zeus-hot PROGRAM O3` then `… zeus` shows both hot loops.
