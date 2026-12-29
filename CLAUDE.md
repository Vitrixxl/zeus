# Zeus

An equivalent of LLVM written from scratch in Rust: it takes LLVM IR and makes object files. Read `docs/STATE.md` first (where the work stands
and what comes next), then `docs/ir.md` (architecture, rules of the IR and of the code) and `docs/notes/<crate>.md` for the crate you touch.

## What the user wants, in this order

1. Programs **faster than `clang -O3`'s**, above all.
2. Much shorter compile times.
3. Usable by the languages that exist, without changing them: LLVM IR and bitcode in, LLVM's C API, a drop-in linker.

A wrong result is worse than a slow program: correctness comes before both.

## Load on the computer

The user stopped the first run because it took too much of this PC. The work goes on **at night**. In the day: reading, writing, one build or one
gate at a time under `nice -n 19`, no team of agents, no sweep, no benchmark, unless the user asks for it.
At night, spread the work: `ssh archlinux`, `ssh workstation`, `ssh workstation2` (12 cores each, fish shell: wrap commands in `sh -c`; only write in
`~/.cache/zeus-*`). Before and after a run, look at `uptime` on each machine, and leave no process behind.

## Before handing anything over

- `cargo build --profile fast -p zeus && bench/zeus-gate`: SQLite, Lua, zlib, zstd in five configurations and c-testsuite, in under a minute.
- `bench/publish < message` is the only way to commit: it freezes the sources, builds and checks that copy, and pushes only if everything is right.
- Every bug gets the smallest `.ll` that shows it in `tests/ll/`, and its row in `docs/notes/bugs.md`.
- Never recognize a benchmark. The list of programs in `corpus/programs.txt` is fixed. Report bad numbers like the good ones.

## Decisions already made

- One binary gives the same results on every processor: the AVX2 copies chosen at run time use no FMA. FMA only with `-march`.
- Executables carry Zeus's memory allocator, unless they bring their own or `--no-alloc` is given.
- x86-64 Linux only, no debug information, for now.
- No dependency besides `std`; LLVM is only used in tests, as the reference.
