# crates/loops: scalar evolution, classic loop passes

**State**: everything below works.

```rust
let mut l = LoopOpt::default();                       // scratch: one per thread, reused
l.run(&ctx, &mut f, &target, Phase::Tiny) -> bool;    // before inlining: only unrolls loops of a few constant turns; nothing else changes
l.run(&ctx, &mut f, &target, Phase::Canon) -> bool;   // before nest: rotate, LICM + promotion + sinking, unswitch, counters (32 to 64 bits, known
                                                      // tests, closed forms, dead loops), fills/copies/bit counts, tiny unrolling, range checks
l.run(&ctx, &mut f, &target, Phase::Unroll) -> bool;  // after nest: full unrolling, values carried between iterations, runtime unrolling
l.run(&ctx, &mut f, &target, Phase::Final) -> bool;   // last before legal/x64: counters and addresses chosen again (LSR). Dead code removed
```
Run `opt` between them. They leave valid SSA and no unreachable block, but empty blocks, one-input phis and dead code.
A loop left with one iteration or a few says so in the branch weight of its latch (`sub`): do not vectorize or unroll it again. `Phase::Unroll` reads the
same weight, profile counts and `Freq`: nothing under 8 expected turns, nothing in cold blocks.

## Analysis (`zeus_loops::scev`, names re-exported at the crate root)
```rust
let an = Analyses::new(&f);                     // cfg, dom, loops; `an.preheader(l)`, `an.latch(l)`, `an.exits(l)`
let cx = Cx { ctx, f: &f, an: &an };            // Copy, passed to every call
let mut se = Scev::default(); se.reset(&f);     // reset after any change of the function
let e: Ex = se.of(cx, v);                       // int of 64 bits or less, or pointer. Never fails: worst case is Unknown(v)
```
- **Expressions** are ids of hash-consed nodes (`se.node(e)`): `Const k`, `Unknown Val`, `Sym`, `Sum` = k + Σ coef × term, `Prod`, `UDiv`, the four
  min/max, `Trunc/ZExt/SExt`, `Rec {start, +, step}<header>`. Sums are flat and sorted, invariants go into the start of the innermost Rec:
  `a[i][j]` is `{{a,+,n*4}<i>,+,4}<j>`. Past 60 nodes, the value itself is the leaf.
- **Same value**: `se.same(a, b)`, not `==` (flags are part of a node). `se.const_distance(a, b)`, or `se.sub(cx, a, b)`.
- **Flags** `NUW`/`NSW`: the exact mathematical value fits. `NW`: a pointer that never wraps around the address space. True as long as the value read is not poison.
- `se.trip(cx, l) -> &Trip`: `exact` (back edge taken this many times; add 1 for iterations), `max` (constant bound), one entry per exit.
- `se.range(cx, e)`, `se.range_at(cx, e, block)` (uses the conditions that dominate `block`), `se.known(cx, pred, a, b, block) -> Option<bool>`,
  `se.known_in_loop(cx, pred, a, b, l)` (at every iteration).
- `se.access(cx, ptr) -> Access { base, strides: [(header, stride)] }`, innermost loop first. `se.split_base(base)` gives (object, constant, rest).
- `se.invariant(cx, e, l)`; `se.at_exit(cx, e, l)`: value after the loop. `se.show(e)` for debugging.
- `se.expand(ctx, &mut f, &an, e, ty, at) -> Val` before the instruction `at`; ask `se.can_expand(cx, e, at)` first; `se.cost(e)`.
- `form::run(&mut f, &mut an) -> bool`: every loop gets a preheader, one latch, exits of its own (`form::dedicated`).

## Tests and measures
- `crates/loops/tests/`: `go.sh ["-real" | "-canon -unroll -final"]` small programs (builds first), `random.sh SEED COUNT [passes]` random ones, `big.py [--perf] regex...`
  the C programs of corpus/programs.txt. Try both pass lists: `-real` is the compiler's order, the other hides nothing behind `opt`.
- Compile time, SQLite after SROA, one thread: 663 M instructions, 323 M cycles. Measured 118 ms at 2.75 GHz (loaded machine); 63 ms if at 5.1 GHz.
- Not done: strlen/memchr loops, splitting a sum in several when unrolling, checks whose counter moves by a variable step, irreducible cycles.

## State and next steps (2026-12-30, 0:40)

**New in the night of 2026-12-30** (each has its `.ll` in `tests/perf/`, figures at the end of `perf.md`)
- LSR: a value read after the loop comes from the counter's next value (`at_end`), or from 0 when the counter ends there: the one before needed a register and a copy at each
  turn. A test on `k + variable step` reads the next value too, the counter starts one step early (`NEXT`, `steps_there`). What the starts have in common is computed once
  (`Scev::share`). An index scaled by more than 8 costs what it costs, a shift or a multiplication.
- `after_step`, last of all: `x > 1` where `x >> 1` is at hand is `(x >> 1) != 0`, the same for divisions and with signs, if the old value ends there.
- `widen_tests` also when the counter was already wide and only the test reads its low part; a bound too long to compute again is extended as it is.
- `lsr::fold_offsets`, after LSR and only where it changed something: offsets of offsets, when the inner one has one reader. Nothing else folds them: no `combine` runs after
  `Phase::Final`. `next - step` stays: the old counter need not live on for what is read after the loop.
- `unroll::runtime`: sums by row (`Cost::again`: inside another loop, and what is carried starts again at each of its turns) get two copies even if their chain is what limits them.
  Sparse product, one / two / four copies: ms-hpccg 1 / 1.07 / 0.91 on fast cores and 1 / 1.20 / 1.19 on small ones, ms-minife 1 / 0.99 / 1.00 and 1 / 1.00 / 1.17. `fmuladd` counts 4 cycles in a
  chain (1 before: every `s += a * b` of clang's).
- `unroll::cost`: a chain of products and sums with constants, low bits kept (`leaps`: congruential generators), is shared by the copies, as `opt` makes one step of several.
- `unroll::callers`, in `Phase::Tiny`: a loop of up to 16 turns that calls what a constant table says is unrolled whole, with the loop it holds. The inliner sees direct calls.

**New at 23:00** (with the agent of nest; each has its `.ll` in `tests/perf/`)
- `widen_tests`: an unsigned test may follow a counter widened by its sign, both sides extended the same way. Before, the test stayed on a `trunc` that no
  vectorizer reads: tuned-nussinov 0.30 of clang -O3 to 1.33, minigmg +11 %.
- `web.rs`: numbers that move under a condition (`a[n++] = x` with an `int n`) live in 64 bits. Only for a merge of two sides of an `if`: taking real counters or steps
  that double broke vectors in atax, oopack, minigmg and oscar.
- `still.rs`: what is only true of all phis at once. `run`: those that keep their first value (Whetstone's integers, 0.86 to 0.95). `positive`: numbers that stay
  positive around all the loops, so that `%` and `/` are unsigned (linpack's generator, 0.72 to 0.91).
- `unroll::small`: a loop of up to 32 turns that reads a table of pointers inside another loop goes before the vectorizers (`reads_table`); LICM runs again after it, and
  after full unrolling in `Phase::Unroll`: Shootout's matrix 0.70 to 2.4.
- `unroll::runtime`: loops with one or two branches inside, when the count is a constant of 64 or more. The jump back costs 0.7 cycles more behind a branch (measured). With
  counts nobody knows, bubblesort was mispredicted five times more (-22 %), huffbench ran 9 % more instructions; puzzle won 23 %: no way found to tell them apart.
- For `ipo` (not done here): `cost::unrolled` believes in full unrolling up to 4000 units; 1000 is what `Limits::LATE` allows. Stanford's three matrix products 0.44, 0.65,
  0.73 to 1.28, 1.58, 1.22, rs-skia +3 %, eigen +2 %, ms-minife -4 %.
- For `opt` (not done here): the float half of `remainder_of_positive_state.ll`.
- LSR wrote addresses whose base was an integer, and phis of pointers that read one (6 files of the bench, `zeus --verify`): `as_address`, `value`. No wrong result was
  seen, x64 makes no difference. All the bitcode of the bench (1 650 files) now passes `--verify`.

Checked: c-testsuite, torture, unit, `tests/ll` and the 341 programs at -O1 and -O3, `check.py` with both pass orders, 110 random programs (`random.sh`), `PICK=1` of nest's
fuzzer (1 150), `cargo test`, the gate.

**Evening before**


**New in the evening**: `unroll::nested` removes at once two short loops when the count of the inner one depends on the outer one (`for i in 0..5 { for j in
i + 1..5 {} }`), up to 300 instructions left, 600 when they are inside another loop. `weigh` no longer counts reads and writes at known places of
local variables. `indvars::Outside` follows the instructions made since it was filled (`grow`, `note`), and a dead loop something still reads stays.
`Phase::Canon` runs LICM again after unswitching, and a call that only reads memory leaves a loop that writes nothing even if it may not return (Olden's
treeadd: 0.03 of clang's speed, now 1.00).
`i - n` for a 32-bit counter that starts at n is exact (`Scev::less_start`), and the `trunc` that replaces a widened counter says that it loses nothing
(`nsw` or `nuw`), which `scev` reads: `z[i - n]` becomes a plain 64-bit address (stb_image_write's PNG filters: vectors, stb-image 0.87 to 0.96).
Loops are copied the last one first (`small`, `nested`, both users of `Fork`), and `unswitch::escaping_too` records what each copy newly reads.
Checked: c-testsuite, torture, kernels with both pass orders, 240 random programs, the gate, LLVM's unit tests. Not run again: `big.py`.

**Works**: all five groups of passes. Last full round, on the sources as they are: 2974 small programs and 266 whole ones right with both pass orders, 552
random ones right, `bench/zeus-gate` green, `cargo test -p zeus-loops` green. The widened counters carry nsw/nuw (nest's request).

**Open bugs in this crate**: none known. Over the target: compile time (118 ms measured on SQLite for 100 agreed, on a core at 2.75 GHz; 323 M cycles).
Seen elsewhere: `poly-heat-3d` (corpus/programs.txt) spends 4.2 s in the vectorize stage and makes 391 KB, at 0.55 of clang's speed; `poly-adi` and
`poly-floyd-warshall` at about 0.7 (bench of 14:50, loaded machine, older tree: measure again first). Wrong results of `opt` alone reported to its agent, not
checked since: Whetstone (corpus `ss-whetstone`) and `zeus-fuzz gen ir 30076`. `target/loops/red/w.min.ll` is NOT a valid case.

**Next, by value**
1. Measure compile time and speed again on a quiet machine: every figure here was taken at a load of 50 to 100. `big.py --perf` was run before the last two
   changes (far offsets in LSR, flags of widened counters); at 1.05 of the cycles of `opt -O2` without vectorizers, over 44 programs.
2. `ss-sh-heapsort` (1.17), `ss-st-bubblesort` (1.19), `ss-sh-lists` (1.16), `coremark` (1.24), `ss-sh-matrix` (2.09: mostly inlining with constant sizes, so
   see it with the whole compiler): cycles against LLVM in target/loops/perf-final.log. Look at the hot loops with `perf annotate`.
3. Split a sum in several when unrolling (`unroll.rs`, `fork.rs`): only for integers, and floats with `reassoc`; the chain is what limits such loops.
4. LSR: count registers for real.
5. strlen/memchr loops: the call needs a symbol the module already declares, as `Ctx` is read-only.
6. Compile time: `Cfg`, `Dom` and `Loops` are recomputed after each pass that changes the control flow (12 %); building expressions is 7 %.

**Traps**
- Phis have one entry per *edge*: a switch can come twice from the same block. Use `an.cfg.preds`, which lists edges.
- After blocks are added, `an` is stale: `an.loops.contains(l, b)` panics on a new block. Compare with `an.loops.of.len()`.
- A value removed or forwarded in a pass has no block, so it looks like a constant ("defined out of the loop"): apply `fwd` to the operands before deciding.
- Dead code can sit where it does not dominate anything: do not deduce dominance from "used outside".
- The displacement of a Gep is an i32: check before the cast. Subtracting pointers gives a number (`Node::ptr` counts them).
- **Any new instruction can be a new reader of another loop**: by expansion, or because `simplify` looked through an operand (`0 - (0 - x)` is x). Lists of what
  leaves a loop, made before, are then wrong. Two bugs of the same family on one evening.
- An expression can name a value of another loop: what is written for one loop may be a new reader of the other (`Outside::grow`).
- `Scev` is kept between passes while they answer "nothing changed": a pass that changes something must return true.
- Flags of an expression hold while the value read is not poison; prove those of a *new* instruction from ranges, as `exact_sum` does.
- `opt` hides bugs: always check `-canon -unroll -final` as well as `-real`. Two LSR bugs only showed there.
- A binary older than the sources passes every test: the scripts refuse it. When `LOOPOPT` is set, they do not look.
- Time is worthless on a loaded machine: compare `instructions:u`. `perf record` may fail when others use it: `-m 32 -e cpu_core/cycles/u`.

**Commands** (from the root; `. outils/env.sh` for LLVM's tools)
- `CARGO_TARGET_DIR=target/loops cargo test -p zeus-loops`: seconds. `crates/loops/tests/go.sh "-real"`: small programs, seconds once cached in target/loops/check.
- `crates/loops/tools/round.sh [seed]` (tools/ was tidied at the very end: only the syntax was checked): everything, before a delivery; then `cargo build --profile fast -p zeus` and `JOBS=3 bench/zeus-gate target/loops/fast/zeus`.
- Wrong program: add `-fuel=N` (passes left to run) and `-only=function` to `loopopt` until one is left; `crates/loops/tools/wrong.sh` with llvm-reduce;
  for LSR, count the calls of `rewrite` in a private copy and stop at the N-th.
- `loopopt FILE.ll -trips -quiet`: iteration count of each loop and exit. `-time -noverify`: time by pass. `crates/loops/tools/sizes.py`: which pass makes the code grow.

**00:20** (2026-12-30, licm.rs): a place is also valid when it was just written or read on the way to the loop (`touched`): `s[i] = 0; for (j..) if (..) s[i] ^= ..` with a local `s` stays in a
register (ss-reedsolomon 0.85 to 0.96).

**00:45**: `ahead.rs` (Final): `while (a[i] < x) i++;` needs the old i when it stops, so it lived beside the next one, with two copies and a jump a turn (8 instructions for 5). The
variable now starts one step behind and is stepped first, but loads at the top reach one step further from the old value: waiting for the addition delays the test by a
cycle, 2 % of quicksort. `form::separate`: a loop with several ways back, one of which leaves a variable alone, is two loops, as in LLVM; only when the long way calls (serde_json's
strings), quicksort loses 3 % otherwise. Unrolling a loop of unknown length: not when counting its turns takes more than four operations (`counting`; ms-yacr2 +8 %, lodepng +5 %,
ms-bc +3 %). All programs together: 0.2 % fewer instructions, the same time (1.141).

