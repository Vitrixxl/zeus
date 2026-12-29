# crates/loops: scalar evolution, classic loop passes

**State**: `scev` (analysis and `expand`) is usable now. The passes and the loop form are being written.

```rust
let mut l = LoopOpt::default();                                // scratch: one per thread, reused
l.run(&ctx, &mut f, &target, Phase::Canon) -> bool;            // before nest: rotate, LICM, unswitch, indvars, idioms, delete, full unroll
l.run(&ctx, &mut f, &target, Phase::Unroll) -> bool;           // after nest: peel, runtime unroll
l.run(&ctx, &mut f, &target, Phase::Final) -> bool;            // last before legal/x64: LSR (addressing modes, counters)
```
Run `opt` (`Phase::Main`) between them. They leave valid SSA, no unreachable block, dead code possible.

## Analysis (`zeus_loops::scev`, names re-exported at the crate root)
```rust
let an = Analyses::new(&f);                     // cfg, dom, loops; `an.preheader(l)`, `an.latch(l)`, `an.exits(l)`
let cx = Cx { ctx, f: &f, an: &an };            // Copy, passed to every call
let mut se = Scev::default(); se.reset(&f);     // reset after any change of the function
let e: Ex = se.of(cx, v);                       // int of 64 bits or less, or pointer. Never fails: worst case is Unknown(v)
```
- **Expressions** are ids of hash-consed nodes (`se.node(e)`): `Const k`, `Unknown Val`, `Sym` (address of a symbol), `Sum` = k + Σ coef × term,
  `Prod`, `UDiv`, `UMin/UMax/SMin/SMax`, `Trunc/ZExt/SExt`, `Rec {start, +, step}<header>`. Sums are flat and sorted, coefficients are
  folded into them, invariants go into the start of the innermost Rec: `a[i][j]` is `{{a,+,n*4}<i>,+,4}<j>`.
- **Same value**: `se.same(a, b)`, not `==` (flags are part of a node). `se.sub(cx, a, b)` then `se.as_const` gives a distance.
- **Flags**: `NUW`/`NSW`: the exact mathematical value fits. `NW`: a pointer that never wraps around the address space.
- `se.trip(cx, l) -> &Trip`: `exact` (back edge taken this many times; add 1 for iterations), `max` (constant bound), one entry per exit.
- `se.range(cx, e)`, `se.range_at(cx, e, block)` (uses the conditions that dominate `block`), `se.known(cx, pred, a, b, block) -> Option<bool>`,
  `se.known_in_loop(cx, pred, a, b, l)` (at every iteration).
- `se.access(cx, ptr) -> Access { base, strides: [(header, stride)] }`, innermost loop first. `se.split_base(base)` gives (object, constant, rest).
- `se.invariant(cx, e, l)`; `se.at_exit(cx, e, l)`: value after the loop.
- `se.expand(ctx, &mut f, &an, e, ty, at) -> Val` before the instruction `at`; `se.can_expand(cx, e, at)`, `se.cost(e)`.

## Loop form
`simplify::run(&mut f, &mut an) -> bool`: every loop gets a preheader, one latch, exits of its own. `lcssa::run`: values used outside go through phis there.
