# crates/ipo: API (everything that sees more than one function)

```rust
// Parallel runner. S is the caller's scratch: one per thread, reused, must not influence the output.
for_each_func::<S>(&mut Module, threads, |&Ctx, &mut Func, &mut S|)            // largest first, work stealing
map_funcs::<S, R>(&mut Module, threads, |&Ctx, &mut Func, &mut S| -> R) -> Vec<R> // results in the order of m.funcs
// Inlines finished callees into each function, then runs `simplify` on it; callees before callers, in parallel.
bottom_up::<S>(&mut Module, &Options, |&Ctx, &mut Func, &mut S|) -> InlineStats
// The whole middle end. The driver gives three function pipelines:
run::<S>(&mut Module, &Options, &Pipelines { early, simplify, late }) -> Result<Stats, String>
//   early: SROA + cleanup on raw front-end code; simplify: after inlining; late: loops, vectorizers, final cleanup
// Link-time
link(Vec<Module>, threads) -> Result<Module, String>       // N modules into one
internalize(&mut Module, |name: &[u8]| -> bool)            // true: stays visible; the rest becomes Internal
// Module passes, each usable alone (all take &mut Module, &Options and return true if something changed)
libc::annotate  attrs::infer  globals::run  args::run (constants through calls, dead/promoted arguments)
merge::run (identical functions)  spec::run (clones for constants)  split::run (cold code, early exits)  order::run
remove_dead(&mut Module)                                   // functions and variables nothing reaches
// Function passes (inside a pipeline)
heap::run(&Ctx, &mut Func) -> bool                         // small non-escaping malloc/new to alloca
// Profile
profile::instrument(&mut Module, path) ; Profile::read(&[u8]) ; profile::apply(&mut Module, &Profile) -> Applied
```

- **Block frequency** lives in `zeus_ir::Freq` (so that x64 can use it): `Freq::new(&Ctx, &Func, &Cfg, &Loops)`,
  `.of(b)`: runs of `b` per call of the function, `.prob(&Cfg, b, i)`: probability of the i-th edge of `cfg.succs(b)`.
- **What is known of a callee is on the call**: `libc::annotate` and `attrs::infer` update the symbol, its signature, and each direct call
  (`sub` and `SigId`). Function passes only need `call_attrs()` and `ctx.get_sig(call.c).attr(i)`, never the callee.
- `malloc` and co. are `ALLOC` + `ARGMEMONLY` (= no memory the program can see).
- Instrumenting and reading back must happen at the same point (right after reading the module, before any pass).
- A removed symbol becomes an unused external declaration: the object writer must not emit symbols nothing refers to.
- Lifetime intrinsics take one argument, the pointer (LLVM 22+ form).
