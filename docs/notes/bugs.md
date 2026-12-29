# Bugs found by the tests, sorted by owner

Kept by the test agent. Each owner takes the open rows of its crate, puts the `.ll` in `tests/ll/` with the fix; the test agent retests on a fresh
build and moves the row down. Files are in `tests/fuzz/`.

- One file, with what the pass changed: `bench/zeus-bisect tests/fuzz/FILE.ll`
- All of them, one line each: `ls tests/fuzz/*.ll | xargs -n1 -P4 bench/zeus-bisect --brief`

The crate comes from the first bad pass: the IR after it goes through `clang -O0`. Wrong there: that pass. Right there: `x64`, or `legal` when what
`crates/legal`'s example makes of it is wrong with clang. "?" when clang is already wrong on the IR before the pass.

## Open (binary of 15:07)

| Crate | File | Command | Expected / obtained | Cause |
|---|---|---|---|---|
| **nest** | merged-store-alignment.ll | `zeus -O2` | 7 / SIGSEGV | Scalar stores merged into a vector take the largest alignment of the group (16) instead of that of the first one (offset 8, aligned on 8): `movaps` faults |
| **nest** | slow-vectorize.ll | `zeus -O2 --time` | 1 s / more than 20 s in `vectorize` for a 170 KB file | time in `system::System::feasible`, `Deps::pair_ok`, `sched::Estimator::region`, `lower::Data::end` (reallocations): a limit is missing |
| **opt** | crash-dce-index.ll | `zeus -O1` | compiles / panic `dce.rs:11`, index 4294967295 | an operand is the "no value" mark after inlining; first seen in csmith 1541638450 |
| **x64** | wrong-yarpgen-1539774381.min.ll | `zeus -O1` | exit 0 / SIGSEGV | `%rbx` is popped and pushed again inside a loop nest although its value is live across the inner loop (`popq` at init+0x32d, then `addq $0x484, %rbx`). The regions where a register is saved follow its uses, not its live range |
| **x64** | i1-from-another-compiler.ll | see the file | 0 0 / fffffffffffffffa 6 | an `i1` returned without `zeroext` has undefined upper bits; Zeus uses all of `%al`. Received parameters are right |

## Fixed, retested with the binary of 15:07

| Crate | File | Cause |
|---|---|---|
| x64 | i1-constant-store.ll | `store i1 true` wrote 0xff. 25 of the 42 wrong programs of the first run |
| x64 | compare-before-its-and.ll | with two comparisons of one `and`, the first test came before the `and`. Seven yarpgen programs (`j % 2 == 0` in nested loops) |
| x64 | i1-not-masked.ll | -O0: `ashr` and `add` on `i1` left dirty bits |
| x64 | (wasm3-coremark, `op_i32_EqualToZero_r`) | `%rbx` used to break a cycle of argument copies, not saved |
| opt | crash-forward-wide-store.ll | `fold.rs:89`: narrow load after a wider constant store |
| ir | (csmith 1539774290) | `func.rs:699`, index 4294967295 |
| x64 | (eight `wrong-ir-…` at -O0) | not looked into one by one: right again with the fixes above |
