# crates/nest: vectorizers, loop nests, CPU versions

```rust
let mut n = Nest::default();                         // scratch: one per thread, reused for any function
n.run(&ctx, &mut f, &target) -> bool;                // loop nests, loop vectorizer, then SLP. Parallel, one function at a time
n.loops(&ctx, &mut f, &target) -> bool;              // only the loops
n.slp(&ctx, &mut f, &target) -> bool;                // only straight-line code

// Sequential module step, before `run`: each hot loop nest that gains from AVX2 is copied into a new function compiled for
// x86-64-v3 (`Symbol::feat`), called when the CPU has it. Appends to `m.funcs`; returns the indices of the functions it made
// and the ones it changed. Does nothing when `target` already has AVX2, or with `Options::multiversion` off.
multiversion(&mut m, &target) -> Changed { new: Range<usize>, touched: Vec<usize> }
```

**Where to call it**: after inlining and the scalar passes (`Phase::Main`), on SSA without leftover allocas:
`multiversion` (sequential) → in parallel `run` → `opt` again (it leaves dead and foldable code) → `legal` → `x64`.
A function is compiled for `target.feat | ctx.sym(f.sym).feat`: everyone after this pass must use that sum.

**What it wants**: loops as clang and rustc make them, rotated (`do while` behind a guard) or not. No LCSSA or preheader needed. Full unrolling of
tiny loops should come before (SLP takes over), partial unrolling after, never before.

**What it leaves**: valid SSA, no unreachable block, `counts` cleared if blocks were made. Vectors of any power of two of lanes, sometimes
wider than a register (`<16 x i32>` out of 16 bytes: `legal` splits them) or of 64 bits (`<2 x float>`), `<n x i1>` masks,
`llvm.vector.reduce.*`, `llvm.masked.load/store` (AVX2 only), `Shuffle`s, `X86Pmaddwd*` and `X86Psadbw*`. The second versions have AVX2 and BMI2 but
not FMA (`version::EXTRA`): same results on every computer. The latch of a scalar loop left behind a vector loop carries branch weights that say it is short.

**CPU flag**: `multiversion` adds one hidden linkonce byte `__zeus_v3`, set by a constructor (priority 0, `cpuid` + `xgetbv` in inline asm, no
libc). Until it ran, or in freestanding code that runs no constructors, the baseline code runs.

## State and next steps (2026-12-29, 23:15; nothing of nest is running)

**Files.** `lift` (CFG to a tree of loops, counts, predicates) → `leaf` (innermost loops) or `order` + `system` (dependences, legality of a schedule),
`sched` (estimate and choice of the schedule), `weave` (writes a nest). Both write through `emit::Gen` (values by node and copy). Around: `poly`, `facts`,
`mem`, `dep`, `cost`, `narrow` (lane widths, saturation), `mesh` (interleaving), `peel` (first iterations taken out), `slp`, `version` (AVX2 copies), `search` (off).

**Works**
- Innermost loops: unknown counts, interleaving, tail loop, run-time overlap checks, sums/minima/maxima, pmaddwd/psadbw sums, value of the iteration before,
  last index where a condition held, if-conversion, structures of 2 to 4 fields, reversed and strided accesses, narrower lanes, saturating additions.
- Nests: interchange, unroll-and-jam (also of loops around imperfect bodies), lanes from an outer loop, cutting an innermost loop into independent parts, places
  kept in registers, one overlap test before the whole nest. Triangular bounds. Never reorders float sums without `reassoc`.
- SLP. A tree starts from stores, sums, phis, and since the evening of 2026-12-29 from divisions and square roots, and from the terms of sums that keep their
  order. Vectors made for an earlier tree are used as they are (`Kind::Taken`), overlapping loads are read twice rather than shuffled (`Again`), bytes at a regular
  distance are parts of wide integers (`Every`; only if everything between them can be read: `Slp::readable`).
  A common factor leaves integer sums first (`Slp::factor`). Since the night of 2026-12-30 also from vectors written lane by lane (`Slp::inserts`: clang passes two floats as
  `<2 x float>`), and sums of 16-bit products are made by `pmaddwd` (`Slp::dots`; in 64 bits, the opposite of what it gives is widened: two products can make 2^31).
  The vectors of one sum are added together, the widest folded in two until they meet the others, and across once at the end.
- AVX2 copies chosen at run time. Each one must save something that can be seen (`version::Weights`: block frequencies, planned costs), and the first version of a loop that has
  one is on an unlikely path: no jam, no unrolling. On the bench 5 000 copies became 4 500, code 1.088 to 1.053 times clang's (geometric mean of 341 programs; without any
  copy it would be 0.91). Only 500 copies take more than 0.1 % of the time of their program, but no rule tells them from the others beforehand. Tried and too strict: 2 % of the function
  (gemm, doitgen lose 5 %: three loops of 1.3 % each), 25 half operations per entry (enc-pc1 loses 15 % for a loop that saves 9), any minimum per call (lodepng loses 17 %: one loop for each
  kind of pixels, each on a path taken once in twenty). A processor without AVX2 loses 0.5 % on average.
- A count that goes down to zero in few bits (`c = n - 2; c != 0; c--`), proven by `n != 2` (`Facts::moved`); a guard right in front of a header is known in the loop.
- Searches (`search.rs`), only when the loop may go on for 512 iterations or more, a number known in the code (`lib.rs`, `LONG_SEARCH`).
- A loop entered from several places gets the block it lacks (`one_way_in`).
- Loops whose first iterations alone are in the way (`last = i`, `a[i] = a[0]`): `peel.rs`, kept only if vectors then take the loop.
- Measured on the whole of Zeus at default flags against `clang -O3` (14:58): PolyBench 1.96, `clang -march=native` 0.95; TSVC 1.04. Later, on `tools/leaf.c` at 1024
  elements: 1.97 (sum8 10x, sad 8x, dot16 5x).

**Checked** on 2026-12-30 at 0:40: `tests/ll`, c-testsuite, torture, unit and the 341 programs at -O1 and -O3 (only 941014-2, which reads uninitialized memory), `zeus-gate`,
`check.sh leaf.c` and `slp.c`, `poly.sh` 60 of 60, `cargo test`. Fuzz, on new seeds: `STRAIGHT=1` (now with vectors written lane by lane) 2 000 programs, general mode and `PICK=1` 670 each,
`LATE=1` and `FIND=1` 420 each: 0 wrong; `random.sh` 320 with both pass orders. `zeus --verify` on all the bitcode of the bench: no invalid IR. Compile time: +0.2 % of the instructions on SQLite and tramp3d.

**Compile time.** The slow part is `sched::choose`: each order of the loops times each pair of widened loops times each way to take lanes. Costs are kept by
piece of code, widths and lanes (`Open::pack`), dependence answers by pair and distances (`order::pack`), so most of what is tried is a lookup.
Explicit limits, all far above what the 1532 files of the bench need (`nestopt -v` prints what each nest uses):

| Limit | Value | Bench needs | Past it |
|---|---|---|---|
| `sched::MAX_SPENT`: nodes looked at for one nest | 40 000 | 25 000, but heat-3d | no loop is widened any more, what was found stands |
| `order::MAX_SOLVED`: systems solved for one nest | 2 000 | 700 | nothing more is legal |
| `sched::MAX_BAND`: levels exchanged or widened, from an innermost loop outwards | 3 | 3 (lame's layer3 would like 4) | outer loops stay as they are |
| two loops widened together | powers of two, or the whole loop | same | not tried |
| `order::MAX_DEPTH`: loops one inside the other | 8 | 5 | the inner nests are tried alone |
| `MAX_REBUILT`, `MAX_CHANGES` (`lib.rs`): graph found again after each change | 30 M instructions + 200 times the function | far below | loops left over stay scalar: past some 700 vectorized loops in one function |

**Open bugs**
- None known in nest.
- Slower than clang -O3 (whole Zeus, 2026-12-30 at 0:40): see the end of `perf.md`; ss-st-oscar 0.9. TSVC: s257 (LICM: `tests/perf/far_row_in_one_object.ll`), s293, s291 (stores that cross cache lines after `peel`: taking
  out as many iterations as it takes to align the store would do it). s277 was said to be a question of alignment: aligning loops to 32 or
  64 bytes changes nothing on six programs, it is the jump after the branch (`loops`, `unroll::factor`). `histo` in leaf.c gives 960 to 3 700 cycles from one run
  to the next, with clang too: not understood.
- Code size: 2.5 times clang's on PolyBench (geometric mean of 30, `size` of the objects). Tried: leaving the baseline copy of a nest that has an AVX2 one to the plain
  vectorizer gives 2.3, and slows processors without AVX2: not kept. Full unrolling of vector loops up to 200 instructions (`loops`, `Limits::LATE`) is 10 KB of
  doitgen's 31. Loops on cold and dead paths get no second version nor jam (`lib.rs`, `SELDOM`); at 1/32 instead of 1/2000 lodepng lost 13 %.
- Compile time that is left: a function with many vectorized loops costs a rebuild of its graph for each (400 loops: 0.1 s); the AVX2 copies plan every nest a second and a
  third time (`version::candidates`); `slp::schedule` compares all pairs of accesses again for each tree (stb_image with `-march=x86-64-v3`: 4.5 million, 0.1 s).

**Searches of unknown length stay scalar.** Done everywhere, on 60 programs: stb-image +2 %, md4c -4 % and 30 % more code, rs-markdown -2.4 %, lua-json -1.7 %. Real
searches are short.

**Next, by value**
1. Never slower: the list above.
2. SLP: stores of interleaved fields (tiny-skia's `store_8888`); lanes stored one by one, then read as a vector, cost a wait the model ignores (adi's were won by making the
   first loop vectors, no rule knows about it).
3. Jam of loops whose inner count depends on the outer counter (cholesky, lu, ludcmp, trisolv: common part together, the ends one by one).
4. Tiling for the caches and packing for large matrix products (nothing done yet; all measures are on MEDIUM sizes).
5. Masked last turn with AVX2 for short loops: at 40 elements the gain over clang is about 1.1, against 2 at 1024.
6. Fusion, prefetching, non-temporal stores: nothing done, nothing measured.
7. For `legal`/`x64`, seen by comparing with llc on the same IR: pavgb, pmuldq for products of widened i32, pmovzx from memory (avg 0.33, sumsq 0.28, mixiv 0.48, widen 0.60).

**Traps**
- With a known short count, what matters is the whole loop: the sums across and the iterations left over (`Leaf::whole`), not the cost of one turn. A vector of
  pointers or indices that is only taken apart again must be read lane by lane (end of `Leaf::mark`).
- Loads first, operations when something asks for them: past a dozen loads, they all go to the stack (`stage`, `in_order`).
- The number of turns nobody knows is often under 16: the fewest lanes within a fifth of the best win, from 4 on (`Leaf::plan`), and a table read lane by lane must gain 40 %
  (`SINGLE_GAIN`). A column read lane by lane needs neither: coremark and oourafft lost with that rule on all single loads.
- A tree changes the operands of what is not in it yet: a list of values made before `finish` is stale after it (`dots` keeps the extensions and reads them again).
  And a root made lane by lane (`Slp::loose`) still wants its scalars.
- Where a value goes is not only a matter of what it varies with: a load under a condition stays there, and all that reads it (`Gen::level_at`, `Gen::sink`).
- `MAX_NODES` of slp.rs cuts a tree anywhere: at 96, the order of two loads was worth 4 % on n-body; 192 gave 18 % on awfy-nbody.
- The scalar cost of a loop with conditions is what *runs*: each instruction counts for how often its block does (`Leaf::share`). The wait for a store that a load straddles
  is per turn, whatever the number of vectors in it: interleaving pays for it (`leaf::waits`, measured: 21, 10, 5, 3 cycles for a store 0, 1, 2, 3 turns before).
- A vector of 256 bits is not passed the same way by baseline and AVX2 code: nothing wider than 128 bits may go in or out of a second version.
- Two divisions paired for a small estimated gain lose: the first one waits for what the second one needs (`slp::DOUBT`).
- An alignment, a TBAA tag or an alias scope is only true of *its* address and *when it runs*. A vector that starts elsewhere (`Gen::group_align`), two stores made one
  (`leaf::either_source`), a load made without its condition: work out again what holds. `movaps` faults on the first lie, a wrong tag gives silent wrong results.
- `weave` and `sched` must agree on what a remainder does: `sched::lanes_along` says for both how many iterations its turns need, code around inner loops (`edge`) included.
- A value may only be hoisted out of a loop that surely runs: `Trip::nonzero`, `LoopN::pred`. What `Gen` makes for the current level under a test must be forgotten after it (`mark`/`forget`, `split`/`rejoin`).
- A count or an address can depend on something read in the nest: look at `LoopN::depends`, `Nest::poly_nodes`, not only at the counters.
- `Pair`/`first_hit` only speak of a later iteration of the first access; to move an access, use `dep::apart`.
- `region` returns `IMPOSSIBLE` for what cannot be written: never compare two of these.
- Phis at an exit: that block may be the header of another loop (`split_edge` first).
- Zeus's own scalar passes and LLVM's give very different loops: always test behind Zeus's (what the tools below do).
- Fuzz references need the sanitizers *and* a plain -O0 that agrees, or out-of-bounds reads look like bugs.

**Measuring under load**: two builds are only comparable when they run in turns on the same core, best of several rounds. A sweep whose old figures came from a quieter hour showed
30 programs "slower" that were not. And look at cycles too: a filter on instructions hides what only costs time.

**Commands** (all in `crates/nest/tools`, outputs in `target/nest`; build with `CARGO_TARGET_DIR=target/nest cargo build -p zeus-nest --example nestopt`)
- `check.sh leaf.c` / `check.sh slp.c`: results against the scalar version, bit for bit. `run.sh leaf.c && time.sh leaf.c 1024`: cycles against clang; `REAL=1` on both: whole Zeus against llc on the same IR.
- `poly.sh [kernel...]`: PolyBench results; `poly.sh -t`: cycles. `loops.sh 'tsvc-*-flt'` with `ZEUS=...`: cycles by function of any program of the bench.
- `same.sh OLD NEW`: two builds of `nestopt` on all the programs of the bench, what changes in the IR. For work on compile time: nothing should.
- `fuzz.py <seed> <count> <jobs>`, `-k seed` (keep the files), `-l seed...`. `STRAIGHT=1`: straight-line code for SLP; `LATE=1`: loops for `peel.rs`; `FIND=1`: `search.rs`;
  `PICK=1`: indices that move under conditions (`loops`). One mode, one set of files: they can run side by side. `corpus.sh -n 0/8`: every program of the bench, IR verified after each step.
- `OLD=... NEW=... pair.sh PATTERNS`: two builds of zeus in turns, in cycles, for a loaded machine.
- `nestopt -v` says why a loop is refused, `ZEUS_NEST_DUMP=1` prints the lifted nest, the schedules tried and the pairs that forbid them.
