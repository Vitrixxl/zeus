# `-g`: lines and functions

What debuggers, profilers and Rust's backtraces need to say *where*: file, line, column, function, and the functions inlined there. **Neither variables nor types.**

Checked against clang: `tests/driver/debug-lines` (each address of a stack through `addr2line`, C++ with inlining and templates, whole program and `-fno-lto`) and
`tests/driver/debug-rust` (the trace of a panic, 18 functions, the same lines and columns as rustc). `llvm-dwarfdump --verify` finds no error.

## The one rule

**The code is the same with and without `-g`, to the byte.** No pass may look at `Func::debug` to decide anything. Shown on 58 files at -O0 to -O3 (SQLite, QuickJS, zstd, {fmt}, Lua...)
and, without `-g`, on 407 objects of the benchmarks against the build before. Cost without `-g`: 1.0006 in instructions, nothing in cycles. With it: 4 % more time than without (SQLite: 1.2 s;
clang -g: 13 s), and an object 1.8 times as big (clang: 3.2 times, it also describes variables).

## Where the places go

| Crate | What it does |
|---|---|
| `ir/debug.rs` | `Func::debug`: by value, 0 or a place (line, column, file, scope). A scope is the function itself, or one copied into it and the place of that call. `None` without `-g` |
| `bc/debug.rs` | reads the locations of instructions and what they name, only that, when `File::debug` is set |
| `ipo` | `inlined` when a function is copied into another, `renumbered` when values change numbers (`copy.rs`, `split.rs`, `opt/compact.rs`, `legal/call.rs`) |
| `loops`, `nest` | a copied instruction has the place of the first one: `next_place(from)`, right before the new one is made |
| `legal` | what replaces an instruction has its place (`place_new`). First, `guess_places`: a value without one takes that of what reads it |
| `x64` | `MInst::place`, set by `Isel::emit`, read by `emit.rs` only. 0: as what comes before |
| `obj/dwarf.rs` | DWARF 4: a unit for each one of the source, a sequence of lines for each function, `DW_TAG_inlined_subroutine` for the copies |

**Writing a pass**: a new value needs nothing. If it stands for an old one and is far from it (another block, a loop made again), call `next_place` or `same_place`.
At -O2, 5 % of SQLite's instructions have no place of their own (14 % of lz4hc's, all vectors and copied loops) and take that of their neighbour.

## Not there

Variables, types, `.ll` files (their `!dbg` is skipped), the description of prologues (`break f` in gdb stops at the second line it finds, as it does for other compilers).
