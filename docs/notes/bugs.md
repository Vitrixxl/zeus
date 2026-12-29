# Bugs found by the tests, sorted by owner

Kept by the test agent. Each owner takes the open rows of its crate, puts the `.ll` in `tests/ll/` with the fix; the test agent retests on a fresh
build and moves the row down. Files are in `tests/fuzz/`.

- One file, with what the pass changed: `bench/zeus-bisect tests/fuzz/FILE.ll`
- All of them, one line each: `ls tests/fuzz/*.ll | xargs -n1 -P4 bench/zeus-bisect --brief`

The crate comes from `--verify` when a pass leaves invalid IR, else from the first bad pass: the IR after it goes through `clang -O0`. Wrong there: that pass. Right there: `x64`, or `legal` when what
`crates/legal`'s example makes of it is wrong with clang. "?" when clang is already wrong on the IR before the pass.

Last run (binary of 15:21, stopped with everything else at 15:35 on 2026-12-29): about 3 400 programs on three machines, 11 failures, all from
yarpgen. csmith and our own generator (`ir`) found nothing more.

## Open (binary of 15:21; nothing was retested on later builds)

| Crate | File | Command | Expected / obtained | Cause |
|---|---|---|---|---|
| **nest** | merged-store-alignment.ll | `zeus -O2` | 7 / SIGSEGV | Scalar stores merged into a vector take the largest alignment of the group (16) instead of that of the first one (offset 8, aligned on 8): `movaps` faults |
| **nest** | slow-vectorize.ll | `zeus -O2 --time` | 1 s / more than 20 s in `vectorize`, for 170 KB | time in `system::System::feasible`, `Deps::pair_ok`, `sched::Estimator::region`, `lower::Data::end` (reallocations): a limit is missing. 7 of 344 yarpgen programs pass 40 s |
| **opt** | phi-with-poison.ll, phi-with-poison-2.ll | `zeus -O1 --verify` | valid / "not computed on every path" | `phi [poison, A], [%0, B]` is replaced by `%0` where `%0` does not dominate it: wrong programs from -O1 on (yarpgen 1542977226) |
| **opt** | crash-dce-index.ll | `zeus -O1` | compiles / panic `dce.rs:11`, index 4294967295 | an operand is the "no value" mark, after inlining |
| **x64** | wrong-yarpgen-1542225561.min.ll | `zeus -O1` | 15856269925208596958 / 6929475527639052618 | not known: one 900 KB function, `test`; `--verify` finds nothing and clang is right on the IR after the first bad pass (`opt early`) |
| not sorted | wrong-yarpgen-1542998351.min.ll (function alone: `.func.ll`, 22 KB), wrong-yarpgen-1542998661.min.ll | `zeus -O1` | 7079561877201290017 / 17446619122087175958 ; 5456562537676904193 / 1532245228377628675 | brought back when work stopped, never looked at. First try `zeus -O1 --verify`: phi-with-poison may explain both |
| **nest** ? | crash-yarpgen-1542976766.ll, 1542998611, 1543028806, 1542978331 | `zeus -O2 --time` | compiles / 40 s limit reached (the first one: 24 s alone) | probably slow-vectorize again. 1542978331 has no note: its cause was not recorded |
| **x64** | i1-from-another-compiler.ll | see the file | 0 0 / fffffffffffffffa 6 | an `i1` returned without `zeroext` has undefined upper bits; Zeus uses all of `%al`. Received parameters are right. Same as `x64-i1-result.ll` in `capi.md` |

## Fixed, retested with the binary of 15:21

| Crate | File | Cause |
|---|---|---|
| x64 | i1-constant-store.ll | `store i1 true` wrote 0xff. 25 of the 42 wrong programs of the first run |
| x64 | compare-before-its-and.ll | with two comparisons of one `and`, the first test came before the `and`. Seven yarpgen programs (`j % 2 == 0` in nested loops) |
| x64 | i1-not-masked.ll | -O0: `ashr` and `add` on `i1` left dirty bits |
| x64 | saved-register-in-loop.ll | `%rbx` popped and pushed again inside a loop nest where its value was live (yarpgen 1539774381, 1542225601) |
| x64 | (wasm3-coremark) | `%rbx` used to break a cycle of argument copies, not saved |
| x64 | (ir 1541416968) | `store i48` left the upper bytes wrong |
| nest | crash-cost-ilog.ll | `cost.rs:201`: cost of an extension with a result narrower than its operand |
| opt | crash-forward-wide-store.ll | `fold.rs:89`: narrow load after a wider constant store |
| ? | (csmith 1539774290) | panic `func.rs:699`, index 4294967295 |
| x64 | (eight `wrong-ir-…` at -O0) | not looked into one by one: right again with the fixes above |

## Not bugs

- csmith 1542200980, wrong with `lzcnt`: the program calls `__builtin_clz(0)`. The fuzzer no longer uses csmith's `--builtins`.
- PolyBench `durbin` and `gramschmidt`, linpack's residual: last digits changed by FMA. The two kernels are now compiled without contraction.
