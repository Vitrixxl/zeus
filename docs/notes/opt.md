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
- `run` = clean, SROA, compact (renumbers values and blocks), combine (with load PRE), tail recursion (Early) or dead stores, then threading, control
  flow and combine again. `Phase::Late` makes the lookup tables.
- `Opt::trace = true` prints the function after each step, `Opt::budget = Some(n)` stops after n steps; debug builds verify the IR after each step.
- `run` never leaves unreachable blocks. Facts assume the function is well-formed: call `clean::cfg` first after a pass that is not.
- Being added: merging of stores and of byte loads, call results through copies; then compile time (still too slow).

## Tests (`crates/opt/tests`, all on `examples/opt.rs`, our passes alone)
- `diff.py c ieee torture unit reg`: 2800 programs. `memfuzz.py`: random programs around memory (unknown indices, loops, pointers to locals), each
  failure being checked with ASan/UBSan first. `locate.py FILE FUNCTION`: the step that breaks a function, before and after.
- `cargo test -p zeus-opt combine::check`: random expressions through every algebraic rule, poison included; more with `ZEUS_CHECK=25 ZEUS_SEED=n`.
- `count.py [-g 0|2] program...`: dynamic instructions against `opt -O2`.

## Reports
- 15:05. Whetstone: a replaced value lost its type, so a store of it, seen around a loop, looked 0 bytes long and overlapped nothing
  (`opt_rotate_cells_in_loop.ll`). ir30076: `fcmp oeq (uitofp x), -1.5` was true (`opt_fcmp_int_below_range.ll`). QuickJS and Rust's phis without entry: three
  causes in `flow`, all in chains of tests made into switches (`opt_flow_chain_*.ll`, `opt_flow_forget_default.ll`).
- Found by the new tests: `(p | z) ^ (q | z)` (`opt_xor_of_ors.ll`), a pointer through two phis in SROA (`opt_sroa_pointer_through_two_phis.ll`).
- Ordered atomics in `Alias::mod_ref`: fixed at 13:56, own bytes included (`alias_ordered_own_bytes.ll`). Workarounds can go.
- Shuffles made by `nest` are only merged when the result is one instruction for sure.
- *nest*: `zeus -O3 --verify` on QuickJS and c-testsuite 00176.c panics in lift.rs:1297 (index u32::MAX: probably `Val::NONE`, a Gep without index).
- *loops*: `crash-dce-index.ll` is not ours: "loops canon" leaves `lshr %v9, 12` where it removed %v9 (func_8, `--passes=7 --emit-ll`).
- *loops*: `trunc i64 to ptr` after "loops final" on monocypher's main (seen at 14:43).
- torture 941014-2.c reads uninitialized `malloc` memory: its output changes from run to run, not a bug.
- **SQLite, where the extra instructions come from** (speedtest1 --size 8 --testset main, 14:40, M instructions): clang -O3 991; Zeus's final IR through
  LLVM's code generator **925**; Zeus alone 1095. The IR is 7 % *below* clang; the code generator (legal + x64) adds 18 % on the same IR.
  To redo it: compile `zeus -O3 --exe --emit-ll` with `clang -O3 -Xclang -disable-llvm-passes`.
