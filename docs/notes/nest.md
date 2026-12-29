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

## State and next steps (2026-12-29, 20:10; nothing of nest is running)

**Files.** `lift` (CFG to a tree of loops, counts, predicates) → `leaf` (innermost loops) or `order` + `system` (dependences, legality of a schedule),
`sched` (estimate and choice of the schedule), `weave` (writes a nest). Both write through `emit::Gen` (values by node and copy). Around: `poly`, `facts`,
`mem`, `dep`, `cost`, `narrow` (lane widths, saturation), `mesh` (interleaving), `slp`, `version` (AVX2 copies), `search` (off).

**Works**
- Innermost loops: unknown counts, interleaving, tail loop, run-time overlap checks, sums/minima/maxima, pmaddwd/psadbw sums, value of the iteration before,
  last index where a condition held, if-conversion, structures of 2 to 4 fields, reversed and strided accesses, narrower lanes, saturating additions.
- Nests: interchange, unroll-and-jam (also of loops around imperfect bodies), lanes from an outer loop, cutting an innermost loop into independent parts, places
  kept in registers, one overlap test before the whole nest. Triangular bounds. Never reorders float sums without `reassoc`.
- SLP, AVX2 copies chosen at run time.
- Measured on the whole of Zeus at default flags against `clang -O3` (14:58): PolyBench 1.96, `clang -march=native` 0.95; TSVC 1.04. Later, on `tools/leaf.c` at 1024
  elements: 1.97 (sum8 10x, sad 8x, dot16 5x).

**Checked** on 2026-12-29 around 20:10, all on the sources as they are: `tests/ll` and `tests/fuzz` (79 of 79 at -O1 and -O3), `zeus-gate` all right,
`check.sh leaf.c` and `slp.c`, `poly.sh` 60 of 60, `cargo test`, `fuzz.py 0 3000` then `3000 900`: 0 wrong (before the changes of the evening too). Against the build of
the day, `same.sh` finds 14 outputs of 3 316 changed: 12 because remainders are now counted right (as many lanes, less code,
instructions run within 0.7 %), 2 in lame because only three levels are widened (59 estimated cycles before, 63 now, 274 without).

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
- Slower than clang -O3 (whole Zeus): floyd-warshall 0.72, adi 0.74, nussinov 0.88 (14:58; adi now gets lanes, not measured since). TSVC s293 0.23, s332 0.39, s291 0.40, s161 0.50, s277 0.53, s257 and s116 0.62,
  s341/s342 0.74 (15:50). `histo` in leaf.c gives 960 to 3 700 cycles from one run to the next, with clang too: not understood.
- Code size: 2.4 times clang's on PolyBench (14:58).
- Compile time that is left: a function with many vectorized loops costs a rebuild of its graph for each (400 loops: 0.1 s); the AVX2 copies plan every nest a second and a
  third time (`version::candidates`); `slp::schedule` compares all pairs of accesses again for each tree (stb_image with `-march=x86-64-v3`: 4.5 million, 0.1 s).

**In the middle of**: `search.rs`. Set `SEARCH` to true in `lib.rs` to go on. It must not lose on short searches: let the original loop do the first 16 to 32
iterations, then vectors. Then fuzz it (the generator only makes few early exits), and let `version::candidates` see it.

**Next, by value**
1. Never slower: the list above. s161/s277: masked stores against a branch that predicts well. s291, s293: peel one iteration. floyd: split the loop where `path[i][k]` is written.
2. Code size: no jam nor AVX2 copy for nests that run little; fewer remainder loops; `loops` must not unroll the scalar remainders.
3. Jam of loops whose inner count depends on the outer counter (cholesky, lu, ludcmp, trisolv: common part together, the ends one by one).
4. Tiling for the caches and packing for large matrix products (nothing done yet; all measures are on MEDIUM sizes).
5. Masked last turn with AVX2 for short loops: at 40 elements the gain over clang is about 1.1, against 2 at 1024.
6. Fusion, prefetching, non-temporal stores: nothing done, nothing measured.
7. For `legal`/`x64`, seen by comparing with llc on the same IR: pavgb, pmuldq for products of widened i32, pmovzx from memory (avg 0.33, sumsq 0.28, mixiv 0.48, widen 0.60).

**Traps**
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

**Commands** (all in `crates/nest/tools`, outputs in `target/nest`; build with `CARGO_TARGET_DIR=target/nest cargo build -p zeus-nest --example nestopt`)
- `check.sh leaf.c` / `check.sh slp.c`: results against the scalar version, bit for bit. `run.sh leaf.c && time.sh leaf.c 1024`: cycles against clang; `REAL=1` on both: whole Zeus against llc on the same IR.
- `poly.sh [kernel...]`: PolyBench results; `poly.sh -t`: cycles. `loops.sh 'tsvc-*-flt'` with `ZEUS=...`: cycles by function of any program of the bench.
- `same.sh OLD NEW`: two builds of `nestopt` on all the programs of the bench, what changes in the IR. For work on compile time: nothing should.
- `fuzz.py <seed> <count> <jobs>`, `-k seed` (keep the files), `-l seed...`. `corpus.sh -n 0/8`: every program of the bench, IR verified after each step.
- `nestopt -v` says why a loop is refused, `ZEUS_NEST_DUMP=1` prints the lifted nest, the schedules tried and the pairs that forbid them.
