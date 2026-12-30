# Bugs found by the tests, sorted by owner

Kept by the test agent. Each owner takes the open rows of its crate, puts the `.ll` in `tests/ll/` with the fix; the test agent retests on a fresh
build and moves the row down. Files are in `tests/fuzz/`.

- One file, with what the pass changed: `bench/zeus-bisect tests/fuzz/FILE.ll`
- All of them, one line each: `ls tests/fuzz/*.ll | xargs -n1 -P4 bench/zeus-bisect --brief`

The crate comes from `--verify` when a pass leaves invalid IR, else from the first bad pass: the IR after it goes through `clang -O0`. Wrong there: that pass. Right there: `x64`, or `legal` when what
`crates/legal`'s example makes of it is wrong with clang. "?" when clang is already wrong on the IR before the pass.

**The counts of random programs written before 2026-12-30 01:30 are about three times too high**: the first seed came from the clock alone, and the three machines, started together, tested nearly
the same programs. The seed now depends on the machine. Whole-program mode (`zeus-wp`) is in the default configurations since then.
Last run (commit ace992b, 22:28 to 23:15 on 2026-12-29): 84 100 programs in 45 minutes on the three machines; 25 failures of nine kinds, and 32 programs
refused for one same reason. All fixed but the link of `link-yarpgen-1567475081`. Before: c702a34 at 20:26, 13 700 programs, 9 bugs; 15:21, 3 400 programs, 11.

## Open

Nothing known on 2026-12-30 at 02:15.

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
| ipo | `ipo_errno_is_visible.ll` (sqrt, strtol) | functions that may set errno were said to write only through their arguments: `errno = 0; sqrt(-1); return errno;` gave 0 when the address of errno was asked for once. In a module that names `__errno_location` they may now write any memory. Left out: a module that never names it but receives a pointer to errno. Found by the x64 agent |
| ipo | wrong-ipo-promoted-wide-vector (`ipo_wide_vector_argument.ll`) | `args.rs` passed the vector a pointer leads to: 256 bits go in two registers for baseline code, in one for a callee with AVX. Found by the nest agent while looking for others like its own |
| opt | wrong-ir-1560106757, 1560354372 (`opt_fcmp_uno_int.ll`) | `fcmp uno (uitofp x), y` taken for false whatever y is: `x / 0.0` is a NaN for x = 0 |
| opt | crash-csmith-1559935210 (`opt_dead_cycle_two_heads.ll`), crash-csmith-1560351500 | a cycle with two heads cut off by a constant branch is still visited, with values of blocks already removed: panic in `Dom::dominates` |
| opt | (state machine 9 of `automatonfuzz.py`) | `ssa::Repair` asked the type of a value after its block was removed: `void poison`. The type is now recorded with the copy |
| loops | crash-yarpgen-1560106996 (`loops_unroll_reader_made.ll`) | the first loops were copied first; an operation made simpler in the copy of a later one could read a value of theirs that nobody read before. The last loop goes first now, and `escaping_too` tells the earlier ones |
| loops | crash-yarpgen-1559933886, 1560105606, 1560351561 (`loops_lsr_address_as_number.ll`) | LSR added a pointer to a number where the program reads an address as a number |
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
| nest | `nest_counter_around_zero.ll` (csmith 1567465715) | an 8-bit counter from -26 to 22 goes around zero: nest counted 22 - 230 turns, the loop never ended. Published from c702a34 to ace992b |
| x64 | `x64_index_zext_of_constant.ll` (ir 1567435922) | an index that is the `zext` of a constant, left by the last pass: `i1 true` read as -1 |
| x64 | `x64_divide_near_powers.ll` (same program) | `urem i32 x, -1` was `x - (q << 32) + q` on 32 bits, where a shift by 32 does nothing |
| opt | `opt_load_two_headed_cycle.ll` (csmith 1567466065) | a cycle with two entries, one of which goes away: a load ignored what the other block brings. Invalid IR; a wrong value was possible |
| opt | `opt_wide_constant_load.ll` (csmith 1567463650, 1567432980) | an integer of more than 128 bits read from a constant: stopped |
| loops | `loops_address_from_null.ll` (yarpgen 1567428576, 1567465241) | LSR: `trunc i64 to ptr` for a counter read as an address built on null |
| opt | `opt_table_of_itself.ll` (yarpgen 1567442336) | `linear` replaced a value by itself: the compilation never ended |
| legal | `x64_vector_of_addresses.ll` | `ptrtoint`, `freeze` or `ret` of a constant vector of addresses: refused |
| ipo | `ipo_heap_block_around_a_loop.ll` | found by reading: a small heap block whose address goes to the next turn of a loop was put on the stack, all turns sharing one place. In every version before |
| nest | `link-yarpgen-1567475081.min.ll` | `__zeus_v3` in `.bss`, out of reach behind arrays of more than 2 GB: now in `.data` |
| opt | `opt_part_of_a_wide_register.ll` (irgen 2180466443) | `sroa::insert` kept the rest of a 256-bit register with a mask computed on 128 bits: all of the old value was erased when a fill or a copy ends in the middle of the register (at -O3 it could also crash in `fold.rs`). Parts are now 16 bytes at most, on the lanes; and `insert` goes by bytes past 16. In every version before, found the first minute whole-program mode was tested at random |
| ipo | `ipo_spec_byval.ll` (random C) | wrong result: a function made for its constant arguments (`spec.rs`) took the address given to a `byval` parameter for the parameter: it wrote in the global, not in its copy |
| ipo | `ipo_split_global_alignment.ll` (random C, whole program) | crash of the program: a piece of a global array cut in pieces started at byte 22, and held a store of 16 bytes at 32, `align 16`. `pieces` now starts each one where what its accesses count on still holds |
| nest | no small test yet (yarpgen 1489794336, whole program) | wrong result: four turns at a time, in lanes of two: a variable written at each turn got the value of the third, not of the fourth (`weave.rs::region`) |
| opt | `opt_strcat_then_load.ll` (PostgreSQL) | the compiler panicked: `strcat` written out as `strlen` and a copy, then a load asked what these new instructions do to a variable that had escaped (`alias.rs::captured_before`) |
| opt | `opt_lifetime_through_unknown_pointer.ll` (abseil's tests) | **wrong result from -O1 on, in plain C++, since the first weeks**: `T v = *get();` with `std::optional<T>` of more than 8 bytes, then a copy of `v`. `lifetime.end(a)` was taken not to touch what a pointer of unknown origin leads to: `memcpy(c, b)` became `memcpy(c, p)` after the end of `a`, and `p` was `a`. `mod_ref` now asks `relate` |
| x64 | `x64_next_counter_too_early.ll` (rayon-core's tests) | **wrong result at every level, published from 4ff4954 (02:02) to bfc9ea5 (03:10).** A load folded in the comparison of a loop's end reads at the new value of the counter, and the step was put after the comparison because it also reads the old one. `steps_after_compare` now looks for the new value in the comparison |
| ipo, nest | `tests/driver/cold-catch` ({fmt}'s tests) | **endless program, C++ at -O2, in every version before.** The code of a catch, cold and large, was cut out to `main.cold` with its `llvm.eh.typeid.for`: that number only means something in the function that has the landing pad. `Intrinsic::is_bound`: what speaks of its function stays there |
| opt, legal | `opt_intrinsic_without_argument.ll` (CPython) | compiler crash on `FLT_ROUNDS == 1`: `icmp_intrin` looked at the first argument of an intrinsic that has none; then `llvm.get.rounding` was refused |
| driver | `tests/driver/cxx-shared`, `own-new`, `own-malloc` | **wrong result, in every version before, with shared libraries.** A name that the program and a shared library both define was made local to the program: C++ `inline` and template variables existed twice, the program's own `operator new` or `malloc` was not the library's. They stay visible; an inline function whose address nothing looks at stays local |
| driver, obj, ir | `tests/driver/*`, `obj_older_version_of_a_function.ll`, `ir_read_register.ll` | refused or left out: `.symver` on a function defined elsewhere, `register long sp asm("rsp")`, ifunc at -O0, `-fno-lto -c`, sanitizers and coverage (linked but never instrumented), linker scripts such as `libc.so` |
| opt | `opt_call_known_to_be_pure_at_last.ll` (irgen 132747122, 2695575218, 3443141347) | **wrong result, in every version before, from -O1.** A call through a table of functions, or a virtual one, becomes a call to a function that touches no memory while `combine` walks: `visit_call` then wrote over its link in the chain of memory versions, and the loads after it missed what was written before it |
| opt | `opt_part_of_an_aligned_slot.ll` (irgen 132743342) | killed by a signal: `sroa` gave a part of a slot, starting 13 bytes in, a slot of its own; what was aligned in it was not any more. The part keeps its distance from an aligned address |
| nest, ipo | `nest_static_array_lent_to_a_copy.ll` (irgen 3956612192) | **wrong result, in every version before, at -O2 and more, on any computer with AVX2.** The copy of a hot loop is a function that receives addresses; those of static arrays kept `Symbol::unescaped`, so in the copy an argument and the array it names could not overlap. `Ctx::lend` takes the mark off; `ipo/split.rs` had the same hole, found by reading. `--passes` left the copies out, so no bisection could see it: they count as a pass now |
| loops | `loops_two_loops_peeled.ll` (csmith 1340016625, whole program) | **wrong result, in every version before.** Two loops in a row whose first turn is copied, the second first: there `(a ^ k) ^ k` becomes `a`, a value inside the first loop that nothing read out of it before. Leaving from the copy of the first loop's first turn, it had no value. `escaping_too` now looks at what the copied values became, not only at the operands of new instructions |
| opt | `opt_wide_constants.ll` (csmith 1340001785, irgen 1340014782 and 3956598607) | compiler crash: `fold::int` on more than 128 bits, and `same_bytes` with a 64-bit constant of type i128. `fold::lane` answers nothing past 128 bits: it shifted by more than the word |
| nest | `nest_load_under_a_guard.ll` (yarpgen 1575674016) | a load that no loop changes, under a condition, stays where it stands, but what is computed from it went above both loops (invalid IR). `Gen::sink`: what reads a value made deeper than it varies stays as deep. Also for a load taken out of the inner loop only, and for what an inner loop ends with |
| nest | `nest_slp_term_read_twice.ll` (coordinator, `-march=x86-64-v2`; plain -O3 too) | a sum whose terms are also read by something else in it, `x + min(x, 0)`: SLP made the minimums a vector, counted the additions of the sum as its own, and removed `x` while it was still a term. Same in the sums of short products (`a*b + a`). What the new code will read is in `Slp::wanted`, and terms are renewed after each tree. nest's fuzzer never wrote such sums, and ran only AVX2: now five levels, one of them the code of AVX2 copies as an old processor runs it |
| x64 | crash-yarpgen-1543028806.ll (`x64_made_in_its_slot.ll`) | -O0: a value computed in its slot has no instruction that defines it, so it was never given to `color`, and its reload on an edge was dropped without a word. Never published |
| x64 | `x64_table_of_a_dead_switch.ll` (irgen, `x64-table-without-edge.ll`) | -O0: a `switch` that nothing reaches, in a loop: its block goes away, but the address of its jump table was already out of the loop and still wanted the table: stopped |
| x64 | csmith 2431890600 (`x64_extended_in_place.ll`) | `*p = sext(low half of *p) | 1` was done in memory, `or qword [p], 1`: the extension was looked through without asking whether it had all the bytes stored. There since the first day |
| x64 | zeus-small (`x64_sum_and_carry_of_a_carry.ll`) | -O0: `c + 255`, c a carry, is how a carry is put back in the flags: removed, while its sum was read. `carry.rs` now asks that nobody wants the sum nor another flag |
| x64 | zeus-small (`x64_float_equality_compared_in_memory.ll`) | -O0: `(x == y) < false` stored as a byte: refused |
| opt | zeus-small (`opt_wide_compare_with_the_last_number.ll`) | `x <= -1` on more than 64 bits was not seen to be always true, and the rules after it take every comparison for a strict one |
| opt | zeus-small (`opt_automaton_with_another_phi.ll`) | a phi made before the loop was taken for the state of the switch. 2026-12-29 |
| opt | zeus-small (`opt_phis_with_poison_around_a_loop.ll`) | phis that hold "one value or nothing" became that value even through a phi that holds it as it was one turn before. Now such a phi counts as a value of its own (`copies`). There since the first day |
| loops | zeus-small (`loops_copy_forward_read_after.ll`) | a loop that copies an array over itself became a memmove placed before it, but what it had read was still used after |
| loops | zeus-small (`loops_counter_plus_the_smallest_number.ll`) | strength reduction: -2^63 was both a distance and the mark of "the counter after its step" |
| nest | zeus-small (`nest_address_after_the_loop.ll`, `-march=native`) | an address used after a loop, made of something computed at each turn: given as if it only depended on the counter |
| nest | intrinsics chain 20906 (`nest_lanes_from_one_insert.ll`) | the lanes of a vector were looked for in a shuffle, whose third field is no constant: stopped |
| driver | PHP 8.4.8 (`tests/driver/dlopen-deepbind`) | with our allocator in the program, a library opened with `RTLD_DEEPBIND` frees with the C library's `free` what `strdup` got from our `malloc`: stopped, 3 129 tests of PHP. No allocator now when a `dlopen` may be given that flag |
| driver, ir | NumPy 2.3.5 (`tests/driver/{avx512-asked,gather,insertps}`) | refused only when linking: `-mavx512f` (now at once, so projects do without), the gathers of AVX2 and `insertps` (now there) |
| opt | csmith 2177162695 (`opt_load_after_a_dead_block.ll`) | where the value of a load comes from was asked to a block found dead earlier in the same walk: stopped |
| x64 | NumPy, `np.log(NaN)` (`tests/driver/quiet-comparisons`) | strict floating point: `x < y` raised "invalid" for a quiet NaN (`vcmpltps` for `vcmplt_oqps`), and a vector operation whose result nobody reads went away with its exception |
| nest | zeus-small (`nest_late_store_and_another_pointer.ll`) | loops done several turns at a time: a store always at the same place waits for the last turn; one through another pointer did not make it come out, as if the two had been found apart. The same for values kept from a load. `Weave::settle` now asks `Deps::may_meet` |

## Not bugs

- irgen 2431899538, -O0: the sign of 0.0 / 0.0, read back as an integer. The generator now writes one NaN only (`sure`).
- csmith 1559934060 and 1560355955, "exit -4 instead of 0" at -O0: clang found undefined behaviour (null address) and ended `main` with `unreachable`. The
  fuzzer no longer takes a program that prints nothing.
- gcc's torture 941014-2, now and then "wrong" at -O3: it prints what `malloc` left in memory (MemorySanitizer agrees).
- csmith 1542200980, wrong with `lzcnt`: the program calls `__builtin_clz(0)`. The fuzzer no longer uses csmith's `--builtins`.
- PolyBench `durbin` and `gramschmidt`, linpack's residual: last digits changed by FMA. The two kernels are now compiled without contraction.
