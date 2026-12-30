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
| `borrow` | A local copy of a constant that is only read (`let t = TABLE; t[i]`, a string given to `strcmp`) is the constant. Runs right before `sroa`. |
| `sroa` | `sroa::run(ctx, f, &mut scratch) -> bool`: splits allocas and builds SSA. Call it again after unrolling or inlining. |
| `combine` | the simplifier + GVN + load forwarding walk. |

Rules for callers: a `Val` keeps its meaning over these passes only if it is still used; hold no `Val` across `run`.

## State and next steps (stopped on 2026-12-29 at 15:35, by decision)

**Works.** `Opt::run` = clean, SROA, compact (renumbers), combine (simplification + GVN + facts + load forwarding and PRE), tail recursion (Early) or
dead stores, then threading, control flow and combine again, sinking. `Late` adds switch tables and the merging of stores. `cargo check` is clean.
- Quality (dynamic instructions, LLVM's code generator for all, 10 programs): 0.996 of LLVM's own function passes on the same code; 1.045 of the
  whole `opt -O2`, whose rest is inlining, unrolling and vectorizing (coremark 1.44, the others 0.95 to 1.17).
- SQLite (14:40): Zeus's IR through LLVM 925 M instructions, clang -O3 991, Zeus alone 1095: the gap is in legal + x64, not in the IR.
  Monocypher alone went from 1299 to 1192 M (clang 1191) when byte loads were joined.
- Compile time: 1500 M instructions, about 780 M cycles for `Phase::Main` on SQLite (from 1656 / 828). **Never timed on a quiet machine**: the
  150 ms goal is likely met at 5 GHz, not proven. By step (M instructions): combine 467 + 272 + 104, sroa 208, thread 98, flow 79.

**What was tested, and when.** Last full `bench/zeus-gate`: green at 15:21, *before* `merge.rs` and the joining of byte loads. Since then only our own
tests: `memfuzz.py` 1660 programs right, `tests/ll`, `combine::check`, 10 programs with the right output. The gate of 15:29 failed because it caught
crates/nest in the middle of an edit; the next one was stopped. `diff.py` was last run whole at 14:35. **So: run the gate and `diff.py` first.**

**New in the evening** (2026-12-29, 20:20): `flow::two_loads`, `c ? *p : *q` is one load of a chosen address (`std::map` goes down without a jump: map-tree 0.84
to 0.93, awfy-cd +3 %; ms-network-patricia loses 3 %, its branches being predictable). `fold::inst` keeps the wrapped number when `nsw` overflows, as LLVM;
`fold::strict` is the model by the letter, for the tests.

**Later in the evening** (23:00): `borrow.rs` and the undefined bytes of constants (`Ctx::holes`, see `ir.md`). Against clang -O3, before / after: Dhrystone 0.13 / 0.78,
rs-chess 0.86 / 0.94 (it filled 2 KB for each position), rs-deflate 0.89 / 0.94 (a table of 256 bytes copied to read one). `combine::high_product` (Late): `trunc(ext(x) * ext(y) >> 16)` is `pmulhuw`
(printing floats in rs-json: a third fewer instructions there). `logic::same_bytes`: bytes taken apart and put back in
order are the value itself (`<[u8; 4]>::try_from(..).unwrap()`: rs-lz4 0.76 to 0.95). `linear::reversals`: reversed bits, however written (ss-revertbits 0.64 to 0.91). `ordering.rs`: a jump on `ucmp`/`scmp` (Rust's `match a.cmp(&b)`) is two jumps on the comparison (rs-collections: 18 % fewer
instructions, clang does not do it). PRE knows that the next turn's a[i] is this one's a[i + 1] (`moves_with`). A phi that starts positive and that a positive number keeps so is positive
(`phi::supposing`). `leaves.rs` (Late): `peel`, the first test of a
recursive function is made before it calls itself too, so that the leaves of a tree cost no call (rs-trees 0.92 to 1.08, ss-bg-recursive 1.21 to 1.46, awfy-storage 0.98 to 1.08); `returns`, a
call before a jump to a lone `ret` gets its own `ret` and becomes a jump. Left in Dhrystone: a loop that ends
after its first turn, known only by reading two constant strings; `loops/brute.rs` runs loops at compile time but reads no memory.

**Choices before threading** (night): `flow::choices`, called at the start of `thread`. `if (c) x = a; else x = b;` with nothing to compute is a `select` *before* threading looks at
it. Otherwise, when the next test depends on c (`h < 8 ? x : y`, then `h < 4 ? ...`), threading copies what follows for each way and leaves jumps that nobody can
predict (ss-perlin, `tests/perf/choice_by_a_hash.ll`). LLVM has the same order (SimplifyCFG, then JumpThreading). Lost by it: rs-lz4 2.6 % (3 % more instructions).

**Two passes of `Phase::Late`** (20:45), each with its own random test in `crates/opt/tests`:
- `automaton.rs`: `for (;;) switch (state)` where the cases say the next state. The short code from the end of a case to the switch is copied for each known state
  and jumps straight to its case (LLVM: DFAJumpThreading). At most 40 instructions a copy, 400 in all. `automatonfuzz.py ZEUS SEED N`. Loops get several
  heads after it: nothing that needs natural loops may come later but LSR, which skips them.
- `linear.rs`: rows of shifts, exclusive ors and choices on one bit are linear over GF(2). When all but the bits that only move depend on 8 bits, one read in
  a table replaces them: any CRC written bit by bit, a table per byte. LLVM only knows loops of a precise shape. `linearfuzz.py ZEUS SEED N`.

**Open bugs.** None known.
- *loops*: `trunc i64 to ptr` after "loops final" on monocypher (14:43). torture 941014-2.c reads uninitialized memory: not a bug.

**In the middle of.** Nothing half-written. `Symbol::unescaped` is used by `Alias` since 15:16 (unit test, gate green), its gain on SQLite not measured.

**Next, by value.**
1. The checks above, then measure on a quiet machine: compile time (`steps.sh`), SQLite (`attribute.sh`).
2. lz4 is 5 % above LLVM's function passes, 2 % of it since `sink.rs` (2149 to 2190 M): moving a value down makes its operands live longer; count
   them. zlib's longest_match and monocypher (3 %) looked like noise of LLVM's register allocator, not proven.
3. Results of calls through copies (`f(sret tmp); memcpy(dest, tmp)`), copies for read-only arguments: C++ and Rust.
4. Combine only what changed after threading: walks 2 and 3 redo whole functions for 1 % of changes. SROA is the next cost.
5. Missing from the brief: PRE of expressions (only loads), tail merging beyond one store, malloc + memset to calloc, select back to branch.

**Traps learnt.**
- A value replaced during a walk is still named by instructions not visited yet, and walks around loops look at those: `replace` keeps its type and
  renames its address. Forgetting that hid stores (Whetstone).
- During threading a value has two versions: conclude nothing from its operands. In SROA a phi has no entry until all are known.
- `flow` keeps `preds` by hand: every edge added or removed must go through it (debug builds check it after each step).
- LLVM's `norecurse` does not mean "never calls back": `Alias::quiet` lists the library functions that never do.
- A test that never failed proves nothing: `combine::check` first missed a wrong rule put back on purpose. Break the code to try a new test.
- `perf` on this processor: pin to one kind of core, or its counts are extrapolated.
- Other agents edit their crates while you build: before suspecting a pass, look at the dates of the files (`ls -lat crates/*/src`).

**Commands** (`export CARGO_TARGET_DIR=target/opt`; scripts in `crates/opt/tests`, all on `examples/opt.rs`: our passes alone)
```
cargo build -p zeus-opt --example opt                   # debug: IR verified after each step
cargo build --profile fast -p zeus-opt --example opt    # for count.py, cost.sh, steps.sh
diff.py -x target/opt/debug/examples/opt c ieee torture unit reg     # 2800 programs against clang
memfuzz.py -n 200 -s SEED          # random programs around memory; failures go through ASan/UBSan first
locate.py FILE FUNCTION            # the step that breaks a function, before and after
ll.sh tests/ll/opt_*.ll            # opt_tail_recursion.ll says WRONG (139/42): the reference overflows its stack, expected
corpus.sh 0 12                     # a twelfth of 5472 real bitcode files
cargo test -p zeus-opt             # ZEUS_CHECK=25 ZEUS_SEED=n for more random expressions
count.py -g 2 lz4 zlib sqlite      # instructions against LLVM; by_function.py lz4 F2 Z2 then says where
bench/zeus-gate target/opt/fast/zeus ; bench/zeus-check --suite c-testsuite,torture,ll
```

**Switches that choose a field** (`flow.rs`, 2026-12-30): three ways or more that each only read a field of the same object, then meet (`share_load`): the offset is chosen, and read once. The blocks are
then empty, and the switch becomes a table, or a number that holds all the answers when they are small (`bitmap(.., packed)`, at the last run only: earlier it would hide constants from jump threading).
Other switches may lead to the same blocks. A switch on `undef` goes to its first case. ms-perimeter 0.87 to 0.94: 2.0 M mispredictions to 0.5.
