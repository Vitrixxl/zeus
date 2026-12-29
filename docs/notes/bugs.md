# Bugs found by the tests, sorted by owner

Kept by the test agent. Each owner takes the open rows of its crate, puts the `.ll` in `tests/ll/` with the fix; the test agent retests on a fresh
build and moves the row down. Files are in `tests/fuzz/`.

- One file, with what the pass changed: `bench/zeus-bisect tests/fuzz/FILE.ll`
- All of them, one line each: `ls tests/fuzz/*.ll | xargs -n1 -P4 bench/zeus-bisect --brief`

The crate comes from `--verify` when a pass leaves invalid IR, else from the first bad pass: the IR after it goes through `clang -O0`. Wrong there: that pass. Right there: `x64`, or `legal` when what
`crates/legal`'s example makes of it is wrong with clang. "?" when clang is already wrong on the IR before the pass.

Last run (binary of 15:21, stopped with everything else at 15:35 on 2026-12-29): about 3 400 programs on three machines, 11 failures, all from
yarpgen. csmith and our own generator (`ir`) found nothing more.

## Open

| Crate | File | Cause |
|---|---|---|
| ipo | wrong-ipo-promoted-wide-vector.min.ll | `args.rs` passes the vector a pointer leads to, without a look at `Symbol::feat`: 256 bits go in two registers for baseline code, in one for a callee with AVX. Prints 10 instead of 36. Same mistake as `nest_version_wide_vector_argument.ll`, found while looking for others |

Nothing else known on 2026-12-29 at 20:20. (Slowness is in `perf.md`, what is refused by name in each crate's page.)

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

## Fixed on 2026-12-29 in the evening, tests in `tests/ll/`

| Crate | File | Cause |
|---|---|---|
| nest | merged-store-alignment.ll (`nest_group_store_align.ll`, `nest_group_load_align.ll`) | the vectors of a group of fields took the alignment of the access they are made with, not of the place where each one starts: `movaps` fault |
| nest | (found by reading) `nest_if_arms_align.ll`, `nest_sure_load_align.ll` | same lie by other ways: two stores on both sides of an `if` made one, and a load made without its condition, kept an alignment only true under it |
| nest | (same) `nest_if_arms_tbaa.ll` | that merged store also kept the TBAA tag of one side: no overlap check with loads of the other type, **silent wrong result** |
| nest | (same, no program reaches it: unit test in `sched.rs`) | the turns left at the end of a widened loop could hold fewer iterations than the lanes of the code around an inner loop: iterations written twice or too far |
| nest | slow-vectorize.ll, crash-yarpgen-1542976766, 1542998611, 1543028806, 1542978331 (`nest_deep_search.ll`) | one cause for the five: up to 1.7 million cost estimates for one nest, the same ones again and again. 1542978331: 242 nests of 6 or 7 loops around one access, no big one. Now 0.1 to 1 s in `vectorize`, with limits listed in `nest.md` |
| nest | wrong-yarpgen-1560355196 (`nest_version_wide_vector_argument.ll`) | the AVX2 copy of a loop received (or gave back) a vector of 256 bits: baseline code passes it in two registers, AVX2 code expects one. Such a loop gets no copy |
| ipo, driver | `ipo_available_externally.ll` | functions the module only has as a copy to inline were written in the object, at every level: "duplicate symbol" at link for C++ programs of several files (ms-hpccg, ms-minife, ms-pennant). **On the first day these failed links were taken for a fault of the test tool** ("22 links refused, harness"); only ten were |
| opt | phi-with-poison.ll, phi-with-poison-2.ll, wrong-yarpgen-1542998351.min.ll (`opt_phi_of_poison.ll`) | `phi [poison, A], [%0, B]` replaced by `%0` where it does not dominate. Fixed in the afternoon, retested |
| loops | crash-dce-index.ll (`loops_reader_made_later.ll`) | the readers of the values a loop leaves were listed once; a counter made for another loop was a new one, and the first loop was removed under it |
| ir | `asm-without-sideeffect.ll` of `capi.md` (`ir_asm_without_sideeffect.ll`) | assembly without `sideeffect` was deleted when its result was unused, although the call did not say memory(none) |
| ir | (not wrong, slow) `freq.rs`, test `after_constant_loops` | what follows a loop of 3 turns was taken for 8 times rarer than what precedes it, and 40 times more frequent after 1000 turns: hot loops were left alone as cold |
| opt | (undefined behaviour) 4 programs of LLVM's `UnitTests`: 2003-05-26-Shorts, 2003-07-06-IntOverflow, 2003-07-09-LoadShorts, 2003-07-09-SignedArgs | a constant `add nsw` that overflows gave poison, then garbage. Now the wrapped number, as LLVM does: they were red on the first day and nobody had written it |
| x64 | wrong-yarpgen-1542998661.min.ll, wrong-yarpgen-1542225561.min.ll (`x64_select_narrow_carry.ll`) | one cause for both: `c ? i8 3 : i8 -1` is made as `255 + 4 * c`, 0x103, and the `zext` after it was dropped because `bits` promised 8 bits |
| x64 | i1-from-another-compiler.ll, `x64-i1-result.ll` of `capi.md` (`x64_i1_upper_bits.ll`) | an `i1` without `zeroext` received as a result, or as a parameter on the stack, was used whole. Now masked to bit 0 |
| x64 | `x64-pop-rcx.ll` of `capi.md` (`x64_pop_third_result.ll`) | the epilogue's `pop rcx` destroyed the third part of a result: `pop rsi`, which never holds one |
| x64 | `naked` functions (`x64_naked.ll`) | compiled as their body alone; refused by name if they need a frame |
| obj | `//` in assembly (`obj_slash_comments.ll`) | not taken as a comment; `/*/` also ended the comment it starts |
| x64 | (found by reading) `x64_extended_stack_arguments.ll` | a narrow argument on the stack ignored `zeroext` and `signext`: a seventh argument `unsigned char` 200 arrived as -56 |
| x64 | (same) `x64_signext_arguments.ll` | constant `signext` argument of a tail call zero-extended; `signext i1` never extended |
| x64 | (same) `x64_select_compared_constant.ll` | `x == 5 ? 5 : y` read x, with what a narrow x has above its type, where the `zext` counted on 5 |
| x64 | (same) `x64_copy_keeps_top.ll`, `x64_freeze_undef.ll` | -O0: 32-bit operations done as a plain copy left the top half; `freeze undef` was a different value for each user, and an undefined `i1` more than one bit |

## Not bugs

- gcc's torture 941014-2, now and then "wrong" at -O3: it prints what `malloc` left in memory (MemorySanitizer agrees).
- csmith 1542200980, wrong with `lzcnt`: the program calls `__builtin_clz(0)`. The fuzzer no longer uses csmith's `--builtins`.
- PolyBench `durbin` and `gramschmidt`, linpack's residual: last digits changed by FMA. The two kernels are now compiled without contraction.
