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

**rs-nbody: done** (nest, 21:00): 0.74 to 1.08, 588 to 414 instructions per step. Two causes: a vector made for one tree was taken apart and built again for the next one, and
nothing started a vector from divisions and square roots (`independent_divisions.ll`).

**Vectors, evening of 2026-12-29** (nest; other crates as of c702a34; speed next to clang -O3 before / after, one program at a time):

| Program | Before | After | What did it |
|---|---|---|---|
| rs-nbody | 0.74 | 1.08 | divisions side by side, vectors used again |
| awfy-nbody | 0.87 | 1.14 | the same, and terms of ordered sums |
| rs-skia | 0.65 | 0.91 | vectors used again (0.77), then bytes four apart read as 32-bit integers |
| ss-matmul_f64_4x4 | 0.61 | 1.04 | vectors used again |
| tsvc-lineardependence-flt | 0.97 | 1.10 | `a[i] * a[i + 1]`: two overlapping loads |
| tsvc-expansion-dbl | 1.18 | 1.29 | loops that wait for a store are interleaved |
| tsvc-crossingthresholds-flt | 0.86 | 1.07 | first iterations taken out (`peel.rs`) |
| ss-oourafft, ss-st-oscar | 0.98, 0.81 | 1.08, 0.90 | vectors used again |
| ms-tramp3d-v4, ss-pi, lodepng | | the same | looked at for losses: none left |

**Seen on the way, for others:** `far_row_in_one_object.ll` (loops). tsvc-packing 0.77, s277, nussinov 0.93: clang repeats the scalar loop twice, Zeus does not (loops).
`trunc <n x i32>` of values already masked to 16 bits still gets a `pslld` and a `psrad` before `packssdw` (legal: tiny-skia's `load_dst_tail`). Doubles repeated on two lanes
by `pshufd` after a `movaps`, where `unpcklpd` or `movddup` does it (x64).

**Losses of the quiet reference, night of 2026-12-29** (nest and loops; the other crates as of ace992b; speed next to clang -O3, one program at a time):

| Program | Before | After | Cause, and its `.ll` in tests/perf |
|---|---|---|---|
| tunedn-, tuned-, poly-nussinov | 0.23, 0.30, 0.90 | 1.04, 1.33, 1.00 | an unsigned test left on 32 bits: no vector (`unsigned_test_of_wide_counter`) |
| ss-sh-matrix, ss-shpp-matrix | 0.71, 0.77 | 2.37, 1.09 | a loop over a table of rows (`table_of_rows`) |
| ms-irsmk | 0.71 | 1.03 | 28 places to compare, 54 loads kept at once (`many_streams`) |
| tsvc-packing-flt, -dbl | 0.77, 0.76 | 1.23, 1.14 | an index that moves under a condition, a jump behind a branch (`conditional_index`) |
| tsvc-searching-flt | 0.77 | 1.53 | a search of known length (`tests/ll/nest_long_search`) |
| ss-adobe-loop_unroll | 0.71 | 0.94 | a common factor in a sum (`common_factor`) |
| ss-linpack-pc | 0.72 | 0.91 | a state that stays positive (`remainder_of_positive_state`) |
| ss-whetstone | 0.86 | 0.95 | a state that comes back (`state_that_comes_back`) |
| tunedn-adi, tuned-adi | 0.86, 0.88 | the same | lanes stored one by one and read as a vector: 1.2 million loads that wait |
| ss-salsa20 | 0.84 | the same | 16 numbers alive for 15 registers (x64); clang has no vector either |
| ss-st-floatmm, intmm, realmm | 0.44, 0.65, 0.73 | the same | the inliner: 1.28, 1.58, 1.22 with `MOST` at 1000 in `ipo::cost::unrolled`. ms-minife loses 4 % with it |

Also: ms-minigmg 1.13 to 1.25, poly-ludcmp 2.0 to 2.5, awfy-nbody 1.07 to 1.26, ms-nbench 0.93 to 0.98, ms-consumer-lame 1.11 to 1.15. Before and after run in turns on one core: 258 of
the 341 programs changed, 3.1 % faster in geometric mean; vectors and floats 106, 2.5 %. Slower, all under 2 % on a loaded machine: poly-trisolv, box2d-joints, ms-miniamr.
poly-symm is twice as large for the same speed.

**Jumps that nobody can predict, and what a call costs** (x64, legal, `opt::flow`; night of 2026-12-29). Speed next to clang -O3, one program at a time, other crates as of
98dad22:

| Program | Before | After | Cause, and its `.ll` in tests/perf |
|---|---|---|---|
| ss-perlin | 0.41 | 1.47 | opt threaded a choice before it was one, x64 jumped for `c ? x : -x` (`choice_by_a_hash`), then `floor` |
| ms-xsbench | 0.67 | 1.07 | not its search: `floor`, 20 instructions in a row with SSE2. `roundsd` when the processor has it (`tests/ll/x64_newer_instructions`) |
| ms-comd | 1.05 | 1.23 | `floor` |
| ss-shpp-moments | 0.94 | 1.06 | a heap of numbers: a jump, not `cmov` (`search_in_a_big_table`) |
| awfy-cd | 0.82 | 0.92 | the same, down a tree. Left: 3 % on the same IR through llc |
| rs-wasmi | 0.85 | 0.94 | a value alive across one call (`pointer_across_one_call`) |
| ms-yacr2 | 0.81 | 0.86 | a counter in its slot (`counter_around_a_busy_loop`), counters that start a step lower. Left: 23 % more instructions than clang |
| ms-telecomm-adpcm | 0.96 | 1.01 | both bounds compared at once (`clamp_in_the_next_turn`) |
| ss-bg-recursive | 1.15 | 1.21 | `ret` instead of a jump to `ret` (`cheap_return_first`) |
| rs-sort | 0.95 | 0.94 | same mispredictions as clang, nothing found |

Not in x64, each with its cause: ss-st-bubblesort 0.66 and ss-reedsolomon 0.84, a load that the turn before already has, behind an `if` (`load_carried_past_a_swap`: `loops/carry.rs`
or the PRE of combine); ss-sh-random 0.87, a signed remainder that is never negative (`remainder_never_negative`: ranges of phis in opt); ms-telecomm-gsm 0.81, products of two shorts
added in 64 bits (`product_of_shorts_in_a_sum`: combine).

**Second list of the night** (x64 and legal, 2026-12-30). Cycles against clang -O3: lower is better. One program at a time, HEAD (46c1949) and this in the same run; machine at a load of 20 to 30, so 1 % means nothing.

| Program | Before | After | Instructions | Cause, and its `.ll` in tests/perf |
|---|---|---|---|---|
| rs-wasmi | 1.02 | 0.94 | -5.2 % | `br_table` and `match`: the load is in the jump, the table's address stays in a register, no phi of addresses (`tests/ll/x64_computed_goto`) |
| js-richards, js-deltablue, js-json | 1.05, 1.07, 1.03 | 1.04, 1.03, 1.01 | -5 to -7 % | the same in quickjs: as many instructions as clang, still 2 to 5 % slower |
| rs-sort | 1.06 | 0.99 | -12.3 % | the same comparison twice (`same_comparison_twice`) |
| stb-image | 1.05 | 1.01 | -7.5 % | products of values that fit in 16 bits, packs (`product_of_two_shorts`) |
| tinyxml2, rs-json, sqlite, sort-stable | 1.06, 1.08, 0.97, 0.95 | 1.01, 1.03, 0.96, 0.91 | -0.6 to -3.5 % | `memcpy` and `memcmp` of a few bytes (`copy_of_a_few_bytes`) |
| rs-markdown, md4c, coremark, zlib | 1.09, 1.00, 1.02, 1.07 | 1.07, 0.96, 0.99, 1.06 | -1.7 to -3.3 % | what is only read after the loop (`read_after_the_loop`), one step for a counter and its low half (`counter_and_its_low_half`) |
| rs-skia | 1.06 | 1.04 | -5.0 % | packs. Left: spilled vectors |
| ms-security-rijndael, ms-automotive-bitcount | 1.05, 1.06 | 1.04, 0.98 | -15.7, -3.1 % | the address of a table made again before each use (`tables_of_one_static`) |
| map-tree | 1.04 | 1.00 | +2.0 % | small `memcmp` in the program instead of the C library |
| ms-enc-3des | 0.94 | 0.97 | -15.2 % | **slower**: 22 % fewer micro-operations and 2 % more cycles, not understood |
| ms-pathfinder | 0.94 | 0.95 | +1.9 % | a zero made before the first of several `return 0`, not after (`zero_already_there`) |

All 341 programs: 0.7 % fewer instructions, 0.35 % fewer cycles; 73 execute less, 6 more (2 % at most). The 56 real programs (C++ and Rust libraries, interpreters, compressors): 2.2 % and
1.5 %. Default subset 1.092 to 1.103 times clang's speed. Compile speed 5.83 to 5.75 on a loaded machine; in instructions,
SQLite -1.4 %, tramp3d -0.4 %, syn +0.4 %, quickjs +1.2 %. **Carries** (`carry_chain`) are 2 to 3 times shorter and change nothing in the corpus, which has no big numbers in a hot
loop. ms-consumer-jpeg and ms-mpeg2dec: nothing from this list.

**himeno, 0.69 to 0.71.** What is left is not in x64: given clang's IR, its code is as fast as clang's. Two causes, both on the way to one counter for 19 arrays: `lsr` finds the good
form and refuses it (`rows_one_counter`), `combine` loses `nsw` when it moves a constant out (`index_plus_constant_nsw`). With both corrected (`target/x64/coord/himeno.patch`, to be
taken by the owners): 0.92, 54 % fewer instructions.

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

**ms-tramp3d, 0.65 to 0.94** (21:20). clang puts the small functors in the loops over the grid, Zeus called them at each cell. Three causes in the inliner, see
`ipo.md`: it did not count the work that would leave the loop, it did not see that arguments read in an object just inlined do not change, and it
weighed loops of three turns before they were unrolled.

**Run of 21:20** (default subset, load 17, 670fa62 / with this): all 1.042 / 1.049, C++ 0.944 / 0.977, integers 0.966 / 0.964, Rust 0.904 / 0.906, float 1.384 / 1.383,
vectors 1.057 / 1.059. For memory, the first evening's start: 1.020.

**stb-image, 0.87 to 0.96** (21:25): the PNG filters read `z[i - n]` with 32-bit indices; `i - n` stayed in 32 bits, extended at each turn, and no loop became
vectors (`index_minus_width.ll`). Left: `stbi_zlib_compress`, 147 M cycles against 135.

**To take up again**: not looked at yet, worst first (20:00): ms-tramp3d 0.63, rs-skia 0.65, himeno 0.67, tsvc-packing 0.77, coremark 0.77, map-tree 0.84,
rs-wasmi 0.85, rs-chess 0.85, stb-image 0.87, rs-json 0.88, rs-deflate 0.88, llama2 0.88, rs-regex 0.89, js-richards 0.89. `bench/zeus-hot PROGRAM O3` then `… zeus` shows both hot loops.

**Second reference, 23:36** (`bench/results/2026-12-29-evening.json`, all 341 programs, one agent still working: config `new`), against 22:33: all 1.068 / **1.110**, integers 0.950 / 0.991,
C++ 0.992 / 1.006, Rust 0.959 / 0.997, float 1.328 / 1.373, vectors 1.040 / 1.080. 104 programs slower than clang by more than 2 %, 149 faster. Compile speed 5.0 times clang's, 5.5 with the
inliner's old limit, 6.5 at 22:33 (loaded machine: to be measured again). Not in it yet: `heap.rs` and constant tables read by `loops/brute.rs`.
Worst left: ss-lowercase, ss-perlin 0.41, ss-st-bubblesort 0.66, ms-xsbench 0.67 (jumps nobody can predict: x64 agent), ms-automotive-susan 0.75, ms-telecomm-gsm 0.81, ms-yacr2 0.81,
awfy-cd 0.82, ss-reedsolomon 0.84, ms-perimeter 0.84, rs-wasmi 0.85.

**Third run on all programs, 00:03** (two agents starting to work; 63f9c6f / with the x64 agent's work and mine): all 1.105 / 1.134, of which 2 points are ss-lowercase alone (0.001 to 0.99: clang
keeps nothing of that program, now neither do we). Integers 0.992 / 0.996, C++ 1.009 / 1.015, Rust 0.996 / 1.009, float 1.379 / 1.404. Won: ss-perlin 0.41 to 1.47, ms-xsbench 0.67 to 1.08, ms-comd 1.04
to 1.23, rs-wasmi 0.85 to 0.96, awfy-cd 0.82 to 0.92, rs-collections 0.93 to 0.97. Lost: ss-himenobmtxpa 0.69 to 0.63 (half of a change, the other half is in `lsr.rs`, not published yet:
0.92 with both), ms-em3d 0.95 to 0.91 and ss-st-bubblesort 0.66 to 0.62 (fewer loads, more waiting: not understood).
Unrolling a loop that only searches: with four copies the B-tree search of rs-collections loses 5 %, with one em3d loses 27 %. Two when nothing says how long it is.

**Vectors and loops, night of 2026-12-30** (nest and loops; cycles of one program at a time, against clang -O3 in the same run; machine at a load of 10 to 25):

| Program | Before | After | What did it | `tests/perf/` |
|---|---|---|---|---|
| ms-automotive-susan | 0.75 | 1.03 | a table read lane by lane must gain 40 % on paper; no more lanes than the count is likely to have; LSR: values read after the loop come from the next counter | short_loop_around_a_table.ll |
| ms-telecomm-gsm | 0.81 | 1.12 | sums of 16-bit products by `pmaddwd`, in 64 bits too | long_sum_of_short_products.ll |
| ms-automotive-bitcount | 0.88 | 0.99 | a loop over a constant table of functions is unrolled before inlining | calls_through_a_table.ll |
| tuned-adi, tunedn-adi | 0.88, 0.88 | 1.03, 1.07 | the test of a loop left on a `trunc` is widened, so vectors take the loop: nothing waits for eight lanes written one by one; LSR counts what a scale of 4000 costs | columns_into_a_row.ll |
| box2d-joints, -smash, -pyramid, -tumbler | 1.01, 0.99, 0.97, 0.94 | 1.07, 1.00, 0.99, 0.98 | SLP starts from vectors written lane by lane | vector_built_lane_by_lane.ll |
| llama2 | 0.88 | 0.93 | a maximum whose choice was a branch: `nsz` is only on the comparison | maximum_from_a_branch.ll |
| ss-fftbench | 0.95 | 0.97 | `while (l >>= 1)` was read as `l > 1`: 11 instructions to 8 | shift_until_zero.ll |
| ss-sh-sieve | 0.86 | 0.87 | clang's four instructions now; what is left is 4.0 M mispredictions against 1.1, on the same branch taken the same way: where the code lies | test_after_a_variable_step.ll |

Not won, with what is known: **ms-security-rijndael 0.90** and part of ms-consumer-jpeg are x64's: the address of a static table is computed again before each of its uses, twice
in a row each time (`tables_of_one_static.ll`: 72 `lea` where clang has 1, 275 instructions against 176). **ms-minife 0.91**: the time is not in the solver
but in the assembly of the elements (27 M cycles against 22), spread thin; four copies of the row product, as clang does, give 0.7 %, and cost ms-hpccg 11 %. **ms-power 0.96**:
22 % more instructions, mostly copies between registers. **tunedn-jacobi-2d, heat-3d 0.95**: the loads of the second copy of a loop are not folded, a store
stands in between. Three other orders were tried (each copy whole; all the stores last): 13 % fewer instructions, the same time, and TSVC's s3251 (loads that
straddle the store just before) and s132 (loads 4 KB after it) lose half their speed. Not kept. heat-3d copies a constant before each `vfmadd213`: x64.
**ms-crystalmk loses 2 to 3 %** (0.97 to 0.95) with fewer instructions and the same inner loop: not understood.

**Compile time, 01:00**: `opt` no longer runs again behind `loops canon` and `nest` when they changed nothing (most functions have no loop): 5 to 8 % fewer instructions on SQLite, tramp3d, QuickJS, syn; same code
to a few bytes. `zeus --time-passes --threads=1` gives the time of each pass and of each step of `opt`; `target/loops/ct.sh OLD NEW` compared two builds on twelve files. SQLite at -O3, loaded
machine: 2.20 s on one thread, 0.82 s on four, 0.49 s on all; clang -O3 18.2 s. Largest on one thread: `combine` 760 ms in all, `thread` 150, `loops canon` 160, generating code 350.
Tried: unrolling by two the loops that contain a branch, now that the previous turn's load is kept: ss-st-puzzle +9 %, ss-st-bubblesort -6 %, nothing elsewhere. Still off.

**Whole program** (`zeus-wp`, 01:05, 324 programs, Rust left out; times clang -O3): the mode people get with Zeus as the linker, next to clang's.

| | Zeus, file by file | Zeus, whole program | clang's LTO |
|---|---|---|---|
| int | 1.012 | 1.114 | 1.034 |
| C++ | 1.017 | 1.019 | 1.033 |
| float | 1.410 | 1.474 | 1.034 |
| vec | 1.217 | 1.687 | 1.249 |
| tuned | 1.200 | 1.201 | 1.002 |
| all | 1.153 | 1.256 | 1.055 |

A small part of int and vec is a few programs that whole-program mode empties (ss-dry, tsvc-symbolics, matmul_f64_4x4 the other way: clang's LTO empties that one). ms-tramp3d was the bad one, 0.51:
`!tbaa` lost by `ipo/args.rs` when a pointer becomes the value it points to (0.97 now).

**Branches and their addresses** (01:30). ss-st-bubblesort 0.62 to 0.74: the end of a loop's turn, when it is short, is repeated instead of jumped to (`Fin::repeat_latches`). The processor guesses from the last
jumps *taken*: one less per turn, and it sees further back. ss-sh-sieve 0.87: the same code as clang's but for the place of two instructions; moving it by 1 to 16 bytes changes the mispredictions from
1.2 to 7.8 M (fast cores) and 1.0 to 9.8 M (small ones), the time by 13 and 33 %. Two different jumps look the same in the processor's memory of the last jumps when their addresses and targets differ
by the same bits.

**Fourth list, night of 2026-12-30, 1:45** (nest and loops; one program at a time against clang -O3 in the same run, load 10 to 35):

| Program | Before | After | What did it | `tests/perf/` |
|---|---|---|---|---|
| ms-consumer-jpeg | 0.89 | 0.95 | a count down to zero in 32 bits, and two values carried from turn to turn: the chroma is made by vectors | two_values_carried.ll |
| ss-linpack-pc | 0.91 | 1.03 | `x = 3125 * x % 65536` done by several copies from the same x: the unroller counted the whole wait for each | random_numbers_two_at_a_time.ll |
| ss-adobe-loop_unroll | 0.94 | 1.09 | the vectors of one sum are added together, then across once, not each one across | sum_of_fourteen.ll |

`half.sh` of that night (Zeus's IR through `llc`, `opt -O3`'s through Zeus's back end) says where the others lose: **ss-mandel-text 0.91** is x64's alone (0.995 with `llc`); **ms-power 0.95** loses as much
either way, and neither the allocator, nor SLP, nor the errno tests of its square roots (`sqrt_of_a_sum_of_squares.ll`: 12 % of the instructions, no time) explain it; **ms-crystalmk 0.95** both halves, its loop is a sum in
strict order that clang writes twice; **ss-st-oscar 0.93** both halves, 1.2 million cycles in all, not looked at further.
On the fast cores it is not only prediction: in a short loop a taken jump costs about 1.7 cycles (`perf stat` says "frontend bound" on bubblesort, 20.0 M taken jumps against 11.2, fewer mispredictions
than clang). So loops with a branch inside are copied by two again, now that the end of the turn is repeated: bubblesort 0.74 to 0.87, puzzle 0.95 to 1.04, huffbench -1 %, nothing else moves.
On small cores the processor remembers fewer jumps: a sparse row of 27 products is mispredicted at its end each time (ms-amgmk 12.8 M against 0.25, 0.73 of clang's speed there; ms-minife), clang's loop by
four is not. `target/loops/misses.py` (small cores) and `misses_p.py` (fast ones) count mispredictions and taken jumps for all programs.

**02:00, all 341 programs, before and after the batches of the three of us (same run):** 1.146 to 1.153; int 1.012 to 1.023, C++ 1.019 to 1.030, Rust 1.020 to 1.039, float 1.410 to 1.411, vec 1.218 to 1.217.

**Which half loses, 2:15** (`half.sh`: times clang -O3 with Zeus, with Zeus's IR through `llc -O2`, with `opt -O3`'s IR through Zeus's back end; one program at a time, fast core):

| Program | Zeus | IR of Zeus, `llc` | IR of LLVM, back end of Zeus |
|---|---|---|---|
| ms-em3d | 0.87 | 1.13 | 0.99 |
| ms-08-main | 0.92 | 1.08 | 0.98 |
| ss-mandel-text | 0.91 | 1.00 | 0.91 |
| ms-yacr2 | 0.89 | 0.97 | 0.92 |
| ms-minife | 0.93 | 0.98 | 0.92 |
| ms-crystalmk | 0.95 | 0.99 | 0.95 |
| ms-automotive-basicmath | 0.95 | 0.99 | 0.97 |
| zlib | 0.95 | 0.99 | 0.97 |
| ss-himenobmtxpa | 0.95 | 0.98 | 0.90 |
| ms-tramp3d-v4 | 0.96 | 0.99 | 0.99 |
| ss-fftbench | 0.97 | 0.97 | 0.98 |
| ss-sh-random | 0.86 | 0.87 | 0.97 |

The worst of the list are x64's, but for ss-sh-random: its private `last` starts at 42 and only receives remainders, so it is never negative; with that known (whole-program mode makes it local) it is at
1.08. `ipo` could mark such variables, `loops/still.rs` would use it (`private_number_never_negative.ll`).
The bench keeps programs by what the compiler *file* holds: a script that calls another binary must change when that binary does.

**A private number never negative** (`Symbol::range`, 02:20): `ipo/globals.rs::ranges` finds what an integer variable that only this module sees can hold, from its first value and all its stores, supposing
the same of the others until nothing moves. `static long last = 42; last = (last * IA + IC) % IM` stays in 0..IM: unsigned remainders. ss-sh-random 0.86 to 1.08.

**Compile time, 02:30**: 11 % went into `Cfg::compute` and `Dom::compute`, called by every pass. Each thread keeps the last graph and its dominators: when no edge has changed since (55 to 65 % of the
calls), they are copied. -3.5 to -5 % of all instructions, same code to the byte. Tried and worse: a table of all pairs of `!tbaa` tags; the common operations first in `dce::removable_call`.
`target/loops/areas.sh BINARY PROGRAM` says where the instructions of a compilation go.

**Registers around inner loops** (x64, 2026-12-30, 2:30; `limits_around_a_copy_loop.ll`). LZ4, zlib and brotli did not lack `cmp N(%rsp), %r`: they reloaded limits that had no reason to leave their register.
`LZ4_decompress_safe` read or wrote its stack 24 times per hundred instructions, 0.3 now. Weighted accesses to slots over 2,474 functions: 7.5 % fewer. Against 4ff4954, 23 programs: cycles
1.031 to 1.020 of clang's; js-richards 2.2 % fewer instructions and 2.5 % fewer cycles, lodepng 2.0 %, zstd-19 2.1 %, lz4 1.9 %. Lost: zlib +2 % instructions (`inflate_fast`; its cycles are the same), coremark +1 %.

**Loads that wait for stores, loop ends that wait for jumps** (x64, 2026-12-30, 2:50; `tests/ll/x64_copy_of_fresh_fields.ll`, `search_with_two_ways_out.ll`). These programs had as many instructions as
clang's, or fewer, and took longer: it was their back end (`llc` on our IR did better). Cycles against clang's (lower is better), 0392b4a and with this, one run:

| Program | Before | After | |
|---|---|---|---|
| ss-ray | 0.99 | 0.73 | a structure returned, then copied |
| ms-08-main | 1.09 | 0.81 | the same |
| ms-em3d | 1.15 | 0.90 | the end of a loop of 7 instructions |
| js-richards, js-storage, js-json, js-deltablue, js-nbody | 1.05, 0.98, 1.02, 1.02, 1.01 | 0.98, 0.90, 0.96, 0.98, 0.96 | the 16-byte values of JavaScript, written in two halves: what was "not explained" above. And the registers around inner loops |
| ss-mandel-text | 1.10 | 1.01 | `2 * x` is `x + x`: a cycle less on the chain that goes from turn to turn |
| rs-syn, ss-st-puzzle | 1.08, 0.98 | 1.02, 0.94 | copies; the end of a short loop |

Slower: ms-mpeg2dec 0.81 to 0.85, ss-sphereflake 0.95 to 0.99 (a phi kept in memory pays for jumps to the blocks that store it, which the spiller's costs do not count). rs-markdown takes 235 or 250 M
cycles from one build to the next, whatever is changed. Tried: copying by words and not by halves: ms-voronoi +6 %.

**Rust through the linker** (`zeus-ld`, 02:50; the mode of `cargo` with `-Clinker-plugin-lto`; times clang -O3 of the program alone, same std): 1.140 to 1.182 with Zeus's memory allocator, 1.045 to 1.077
without; clang's LTO 1.071. rs-spectral 1.05 to 1.80: a function has 64 alias scopes, and `main` had spent them on the parts of std that came in first; `Func::tidy_scopes` gives back those that keep no two
accesses apart any more, when a body would not find room. And `posix_memalign` with an alignment of 8 is `malloc` (`combine/calls.rs`): Rust's allocator chose between the two at each allocation.
Left there: rs-chess 0.91, rs-lz4 0.93, rs-regex 0.94, rs-collections 0.95, rs-sha2 0.95 (1.02 file by file).

**ss-dry 0.78 to 1.47** (small core; 03:00): an access at a constant distance inside an object (`gep inbounds`) cannot be in a variable too small to hold it (`alias.rs::before`): `p->field` no longer
hides that `static int` or a global of 4 bytes is constant in a loop. And two stores of 32-bit constants side by side are one of 64 bits, even when that number takes a register (`merge.rs`).
Tried: functions and hot loops aligned to 32 bytes instead of 16: 1.155 before and after, some 5 % up and some 5 % down. Left at 16.

**Real programs with their own benchmarks** (2026-12-30, 03:35; lz4, zstd). `lz4 -d` was 0.88 times clang and `lz4 -1` 0.94. Three causes, none of them seen by the 341 programs:
- XXH32: four numbers multiplied side by side, each turn waiting for the one before. `slp.rs` made vectors of them (fewer operations), but a vector multiplication gives its result three times later
  than a scalar one. `Slp::waits` compares the cycles of the chain from phi to phi with the work of the turn. 272 M cycles instead of 360; clang 274.
- `Cx::once` said yes for a value read by an operand that stays: `icmp (zext x), 15` became a test of its own on another width, computed twice. Decompression: 9 % fewer instructions.
- `switch (c ? 7 : 0)` was not a branch.
- What was left is x64's (`llc` on our IR is level with clang): 4 to 5 % of both directions of lz4.
zstd: level 3 1.03, level 16 1.15, decompression 1.11.

**Keys compared in trees** (awfy-cd, C++'s and Rust's `cmp`): what compares gives -1, 0 or 1 and its caller reads the sign. `Cx::into_select` does the operation with a constant on the two arms, `!(x == y)`
joins with other tests (`test_of`): six instructions less at each level of a search. **`for _ in 0..n` of Rust**: a boolean that went through a number (`trunc (zext b ^ 1)`), and a choice the branch of the
loop has settled (`known_on_edge`): the loop is a `memset` now. A load moved out of a loop next to the same one: the phi between them no longer looks like a first turn to peel (`licm.rs::earlier`).

**Rust's checks** (03:45; rs-lz4 0.93 to 1.02): `x < x + k` is a comparison with a constant; not 0 then not 1 is more than 1 (`learn_cmp`); what a branch has settled is a number on its edge
(`Cx::settled`): together they make `copy` small enough to go in line, and the position in the output, a field of a local, lives in a register. `x * x + 0` is `x * x`.
Tried: no copy of a loop without its counted tests when it goes on only while two bytes are equal (`fork.rs`): rs-lz4 +0.6 %, ss-spirit -2.1 %. Left.

**A fast path must stay small** (ss-salsa20 0.83 to 1.07): `if (ptr == 0) refill();` in a function called in a loop. Its long and rare callee, called from there only, was put in line: too long then to go
into the loop itself. `Shared::cg.again` (a call between a block and a jump back to it) makes `defers` true for these too. Not in a loop: left as it was, 3 % of compile time and 1 to 3 % of code for nothing.
**Lanes of a vector just loaded** (`opt/lanes.rs`): integers and pointers taken from it in the same block are loads of their own. CPython's `sor`: two pointers pushed one by one, read together, 13 cycles
of waiting each time: -4 %. `ld_blocks.store_forward` counts these.
**Who loses, optimizer or x64?** `target/loops/who.sh` in the working folder: `llc` behind our IR next to clang and Zeus. CPython's interpreter loop: 7 to 12 % lost in x64 in some benchmarks.

**Hashes: what is ready is added first** (`opt/chains.rs`, 2026-12-30, 04:10). A sum of four terms or more, or of exclusive ors, is redone when its last term arrives late: `((k + x) + h) + rot(e)`. The
number of operations is the same, what the next round waits for is not. OpenSSL's MD5, cycles per byte: 6.28 to 5.04 (clang 6.04); ms-security-sha 1.17 to 1.45 times clang, ms-enc-md5 1.15 to 1.25,
rijndael 0.97 to 1.03. rs-sha2 lost 3 %, not explained (`llvm-mca` promises a gain). `(x & y) ^ (~x & z)` is `((y ^ z) & x) ^ z` (`logic.rs::merge_by_mask`): SHA-512 5.25 to 4.94 (clang 5.02).
Tried: `Maj(a, b, c) = ((a ^ b) & (b ^ c)) ^ b`, which has an operation less per round: nothing gained, too many values alive. Left out.
OpenSSL without assembly, clang / `llc` on our IR / Zeus, cycles per byte: chacha20 4.81 / 5.01 / 5.89, SHA-3 6.57 / 6.54 / 7.07: registers, in x64.
