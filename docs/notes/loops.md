# crates/loops: scalar evolution, classic loop passes

**State**: everything below works.

```rust
let mut l = LoopOpt::default();                       // scratch: one per thread, reused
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
- Compile time, SQLite after SROA, one thread: 700 M instructions (canon 415, unroll 94, final 188), 75 to 95 ms on the loaded machine. Flat profile.
- Not done: strlen/memchr loops, splitting a sum in several when unrolling, checks whose counter moves by a variable step, irreducible cycles.
