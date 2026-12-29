# crates/opt: public API (for ipo, loops, nest, driver)

Everything works on one `Func`, with a read-only `Ctx`. Scratch buffers live in `Opt`: keep one per thread.

```rust
let mut o = Opt::default();                         // scratch, reusable for any function
o.run(ctx, &mut f, Phase::Early);                   // before inlining: cfg cleanup, SROA, combine
o.run(ctx, &mut f, Phase::Main);                    // after inlining / after loop passes: everything
let tables = o.run(ctx, &mut f, Phase::Late);       // last: also makes lookup tables, drops assumes
```
`run` returns `Vec<Pending>`: constants to add as private globals. `f` names the k-th one by `Sym(PENDING | k)` until the caller
adds them and calls `bind_pending(&mut f, &[Sym])`. Only `Phase::Late` makes some.

Shared parts:

| Module | What |
|---|---|
| `fold` | `fold::inst(ctx, f, &Inst) -> Option<Val>`: constant result when all operands are constants (every op and pure intrinsic, vectors, i128). `fold::bin/cast/icmp/fcmp` on raw `u128` bits of one lane. `fold::load(ctx, f, ty, ptr) -> Option<Val>`: load from a constant global. |
| `simplify` | `simplify(ctx, f, Inst) -> Option<Val>`: an existing value or a constant equal to this instruction, never a new instruction. `emit(ctx, f, at, Inst) -> Val`: simplify, or insert before `at`. |
| `bits` | `Bits { zero, one, lo, hi, slo, shi }`: known bits and ranges of ints and pointers up to 64 bits, by lane for vectors. `bits::known(ctx, f, v) -> Bits` on demand (depth limit), `bits::transfer` for one step from operand facts. |
| `alias` | `Alias::new(ctx, f)`: base object, offset and escape facts of every pointer, one linear pass. `loc(f, v)` of a load/store, `may_alias(ctx, f, &Loc, &Loc)`, `mod_ref(ctx, f, inst, &Loc) -> ModRef` for anything (calls included), `call_mod_ref`. `grow(f)` after adding instructions. |
| `fwd` | `Fwd`: `set(old, new)`, `get(v)`, `apply(&mut f)` rewrites all operands in one sweep. |
| `dce` | `dce(f, &mut uses)`: removes everything not needed (dead phi cycles too), leaves exact use counts. |
| `clean` | `clean::cfg(f)`: folds constant branches, removes unreachable blocks, merges straight lines, skips empty blocks. Phis stay right. |
| `sroa` | `sroa::run(ctx, f, &mut scratch) -> bool`: splits allocas and builds SSA. Call it again after unrolling or inlining. |
| `combine` | the simplifier + GVN + load forwarding walk. |

Rules for callers: a `Val` keeps its meaning over these passes only if it is still used; hold no `Val` across `run`.

## State
- Works, tested on c-testsuite, gcc torture and llvm-test-suite single files (`crates/opt/tests/diff.py c torture unit reg`): `run` with clean + SROA + combine.
  Being added: memory passes (dead stores, load PRE), control flow (threading, selects, switches, tables).
- Fixed: `Alias::mod_ref` on ordered atomics (seq_cst `atomicrmw`, acquire load...) now also reports the access to its own bytes, even in an
  object that never escaped (`tests/ll/alias_ordered_own_bytes.ll`). Workarounds can go.
- `run` never leaves unreachable blocks. Facts assume the function is well-formed: call `clean::cfg` first after a pass that is not.
- `Opt::trace = true` prints the function after each step; `cargo run -p zeus-opt --example opt -- in.bc out.ll` runs it alone.
