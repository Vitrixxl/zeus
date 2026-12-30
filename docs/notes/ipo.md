# crates/ipo: API (everything that sees more than one function)

**State**: everything below works, on the whole corpus with LLVM as code generator.

```rust
link(Vec<Module>, threads, native: &dyn Fn(&[u8]) -> bool) -> Result<Module, String>   // N modules into one
internalize(&mut Module, |name: &[u8]| -> bool)                 // true: stays visible; the rest becomes Internal
run::<S>(&mut Module, &Options, &Pipelines { early, simplify, late }) -> Result<Stats, String>    // the whole middle end
//   early: SROA + cleanup on raw front-end code; simplify: after inlining into the function; late: loops, final cleanup
inline_only::<S>(&mut Module, &Options, names: &[&[u8]], |&Ctx, &mut Func, &mut S|) -> InlineStats
//   inlines only these functions, where the code is not cold, then runs the closure on the functions that changed
for_each_func::<S> / map_funcs::<S, R>(&mut Module, threads, |&Ctx, &mut Func, &mut S| -> R)   // S: scratch, one per thread
bottom_up::<S>(&mut Module, &Options, simplify) -> InlineStats  // callees before callers, in parallel, same output for any `threads`
// Module passes, each usable alone. True if something changed.
libc::annotate(m, whole, threads)  attrs::infer(m, &opts)  globals::{run, merge_constants}  args::run  merge::run(m, &opts, last)  spec::run  split::run
order::run  remove_dead(m)  refresh(m, threads)  heap::run(&Ctx, &mut Func)  compact(&Ctx, &mut Func)
// Profile, right after reading or linking the modules, both times at the same point
profile::instrument(&mut m, "zeus.prof")   profile::apply(&mut m, &profile::Profile::read(&bytes)?) -> Applied
```

- **`drop_copies(m)`**: at the end of the optimizer, `available_externally` functions become declarations. The driver does it at every level.
- **`Options.whole`**: set it when the module is the whole executable (all code but shared libraries). It lets main's variables become locals
  and math functions be pure when nothing can read errno. Wrong for a `.o`, a shared library, or if some objects were not bitcode. **The driver does not set it yet.**
- **`native`** (call `link` even for one module): our weak/linkonce definitions of these names become `available_externally` (ODR) or declarations.
- **A symbol with a body** takes nothing from the libc table: `link` also takes back what the table had put on the direct calls to it.
- **Block frequency** is `zeus_ir::Freq::new(&Ctx, &Func, &Cfg, &Loops)`: `.of(b)` runs of `b` per call, `.prob(&Cfg, b, i)` of the i-th edge.
- **What is known of a callee is on the call** (`sub` and `SigId`) after `attrs::infer`. `ALLOC` + `ARGMEMONLY`: allocates, touches nothing visible.
  A pass that gives a function an address it got as an argument must drop its `ARGMEMONLY`, on the calls too.
- **Alias scopes**: inlining turns `noalias` parameters into scopes, each declared by a `NoAliasScope` where the body starts.
- **A removed symbol** becomes an unused external declaration: the object writer must not emit symbols nothing refers to.
- **What a call does again and again** (`cost::repeated`, `steady_value`, `Slotted` in `bottom.rs`): the work of a body that only depends on arguments that do not
  change in the loop around the call would leave that loop once inlined. When it is 10 % of the body or more, the call may cost up to 4 times the
  limit instead of 2.6. Arguments are followed through addresses and loads, stack slots included when they are written elsewhere.
- **Loops of a few turns are unrolled in `simplify`** (`loops::Phase::Tiny`, called by the driver), before a function is weighed: its real size is then known,
  and what is copied is smaller. tramp3d compiles in half the time.
- **What is known of addresses must survive** what this crate does to private functions. `merge::run` runs twice: before inlining, functions that are the same `!tbaa` included; at the very end
  (`last`), those that only differ there. `args` gives the `!tbaa` of the reads it replaces to the read it makes in the caller. Without the second, whole-program tramp3d was twice slower.
- **Growth**: a caller copies in at most 3 times its own instructions (3000 if small), then small bodies only; see the constants of `bottom.rs`.
- **`Stats.times`**: (step, elapsed ms, ms spent in the three function pipelines over all threads).
- **Order**: `run` leaves `m.funcs` in the order to emit them, cold ones last. `X.rest`, `X.cold` and `X.specN` are pieces and copies of X.
- **Debugging**: `cargo run -p zeus-ipo --example ipo -- -whole -internalize -run a.ll b.ll > out.ll` (or any passes, in order); it
  verifies after each pass. `NOOPT=1` turns the function passes off, `TIME=1` prints times.

**Night of 2026-12-29** (23:45): `heap.rs` also removes blocks of any size that are written and never read, twice, as one is often only read to fill the other
(ss-lowercase: 0.01, clang keeps nothing of it; not measured again). Addresses that go around a loop through a phi are followed now: see `bugs.md`. `cost::unrolled` counts a loop as unrolled up
to 1,000 units, what `loops` really does, not 4,000: the small matrix products are inlined again (ss-st-floatmm 0.43 to 1.26, intmm 0.68 to 1.59, realmm 0.72 to
1.16, rs-skia +5 %; ms-minife loses 4 %).
The simulation of a call counts `memcmp`, copies and fills whose size becomes known at their real cost, a few loads (`Sim::bulk`): `starts_with(b"- ")` is inlined.
