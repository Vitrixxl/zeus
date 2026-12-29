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
- `run` = clean, SROA, combine (with load PRE), dead stores, threading, control flow, combine again. Tests: `crates/opt/tests/diff.py c ieee torture unit reg`
  (2800 programs, all right on 2026-12-29 14:35), `crates/opt/tests/count.py [-g 0|2] program...` (dynamic instructions against `opt -O2`).
- Being added: tail recursion, merging of stores and of byte loads, call results through copies; then compile time (too slow for now).
- `Phase::Late` makes the lookup tables.
- `Opt::trace = true` prints the function after each step; debug builds verify the IR after each step.
- `run` never leaves unreachable blocks. Facts assume the function is well-formed: call `clean::cfg` first after a pass that is not.

## Reports
- Ordered atomics in `Alias::mod_ref` (seq_cst `atomicrmw`, acquire load...): fixed at 13:56, own bytes included (`tests/ll/alias_ordered_own_bytes.ll`).
  Workarounds can go.
- sqlite3Malloc, md_analyze_inlines, unsafe_yyjson_mut_ptr_putx: not reproducible on the tree of 14:35 (`zeus -O3 --verify` is clean on all of
  SQLite, md4c, yyjson, zlib, zstd, lz4, lua). The first was load PRE replacing values after the walk (fixed 14:28), the second a block that lost its
  last predecessor inside `flow` (now removed at once). Tests: `opt_load_after_lifetime_end.ll`, `opt_flow_noreturn_phi.ll`.
- `zeus -O3 --verify` on lua's ldo.c: *nest* breaks luaD_poscall (`shufflevector <2 x i64> .. to <16 x i32>`).
- **SQLite, where the extra instructions come from** (speedtest1 --size 8 --testset main, 14:40, M instructions): clang -O3 991; Zeus's final IR through
  LLVM's code generator **925**; Zeus alone 1095. The IR is 7 % *below* clang; the code generator (legal + x64) adds 18 % on the same IR.
  Script to redo it for any program: compile `zeus -O3 --exe --emit-ll` with `clang -O3 -Xclang -disable-llvm-passes`.
