# Measuring and testing Zeus

All tools build themselves (`bench/runner`, its own workspace), use LLVM 23.1.7 from `outils/` as reference, and take the newest of
`target/release/zeus` and `target/fast/zeus`, or `ZEUS=path`. Each has `--help`.

| Command | What for | Time |
|---|---|---|
| `bench/zeus-check` | wrong code: 3 600 small tests (c-testsuite, gcc torture, LLVM's unit tests, `tests/ll`) at each level | 15 s a level |
| `bench/zeus-check --suite programs --config zeus` | same, on the programs of the corpus | 1 min |
| `bench/zeus-bench` | speed of Zeus next to `clang -O3`, default subset | under 1 min |
| `bench/zeus-bench --all` | everything (~290 programs) | 5 min |
| `bench/zeus-bench --only 'poly-*,sqlite' --config O3,native,zeus,zeus-native --details` | a choice; families: int float vec cpp rust | |
| `bench/zeus-bench --config 'O3,zeus,zeus:-O3 --no-x'` | Zeus with other options; `label=command {in} {out}` for any compiler | |
| `bench/zeus-bench --compare a.json b.json` | two results: is the new version faster? | |
| `bench/zeus-bisect sqlite` or `bench/zeus-bisect x.c` | which file, pass and function break a program, with the IR before and after | seconds |
| `bench/zeus-fuzz --time 60` | random programs here (csmith, yarpgen, our own IR generator, llvm-stress) | |
| `bench/zeus-fuzz one ir 1234` / `reduce x.ll` | replay a seed / shrink a failing file | |
| `bench/fuzz/start 600` | the same on every machine (8 processes each, lowest priority), failures come back to `tests/fuzz/` | |

**How a speed is measured.** All configurations start from the same bitcode. User-mode cycles, on a fast core with its own L2 that no
other run of these tools can take (locks in `/tmp/zeus-core-*`). Configurations take turns, one run each, until every median is known within
0.4 % or the time is up. `~` marks a ratio uncertain by more than 1 %: do not conclude from it, use `--precise`. Output is compared with
`clang -O0`'s; a wrong program has no speed.

**Cores**: on this machine only 0-7 are fast. 12 and 13 announce 6.3 GHz but are slow cores (`/sys/devices/cpu_atom/cpus` = 8-19;
the same loop takes 0.37 s on core 2, 0.60 s on core 12). `docs/ir.md` says otherwise.

**Traps**
- Compile time is processor time on one core, link left out (LTO: link included).
- Rust programs: the crates are compiled by each configuration, the standard library stays as rustc ships it.
- `native` strips the processor from the bitcode's attributes; code the sources choose by `#ifdef __AVX2__` stays SSE2.
- `pgo` and `max` train on the measured input: an upper bound.
- A `stress` program of the fuzzer is only compiled, never run: its behaviour is undefined.
