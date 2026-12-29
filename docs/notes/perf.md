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
| **opt** (likely): if-conversion | tree_descent_select.ll | `cond ? n->right : n->left`: one load from a chosen address, result picked by `cmov`; the only jumps are the test for null at the start and the loop | a jump for each side: 5 jumps, no `cmov`. The way down a tree is a coin toss: 4.1 M mispredictions against 1.0 M, with 5 % fewer instructions | map-tree (326 M cycles against 258 M: 0.79), any `std::map`/`set` |
| **loops** (likely): full unroll | triangular_nest_unroll.ll | unrolls a nest whose inner count depends on the outer counter (`for i in 0..5 { for j in i+1..5 }`): no loop left, the array lives in registers, then vectorized two by two | both loops stay, each access goes to the stack: 951 M instructions against 725 M | rs-nbody (273 M cycles against 190 M: 0.70) |

**To take up again**: not looked at yet, worst first (ratios of the 15:21 build): rs-skia 0.65, ms-tramp3d 0.66, rs-chess 0.85, rs-wasmi 0.85, rs-json 0.87,
rs-regex 0.88, rs-collections 0.88, rs-deflate 0.88, rs-markdown 0.90, lulesh 0.91. `bench/zeus-hot PROGRAM O3` then `… zeus` shows both hot loops.
