# Plan of the work, in small teams

Written on 2026-12-29 at 19:45. The first plan was a whole night with one agent per crate. The user chose instead: go on now, **with fewer agents**. This page
says who does what, what must be green, and how to stop. When a step is done, change its line here.

## Rules of load

- This PC: the coordinator and two agents at most, five processes each, `nice -n 19`, one `CARGO_TARGET_DIR` per agent. Look at `uptime` first: above 20,
  start nothing more.
- Random programs and long suites go to `archlinux`, `workstation`, `workstation2`, four to eight processes each at the lowest priority. The user's own
  computations (theia, qemu) run there too: they come first. Only write in `~/.cache/zeus-*`.
- A speed is only measured when nothing else of ours runs, on cores 0-7. Until then compare instructions, not time.

## Steps, in order

| # | What | Who | Where | State |
|---|---|---|---|---|
| 1 | Wrong code: yarpgen 1542998661 and 1542225561, `i1` without `zeroext`, `pop rcx`, `naked`, `//` in assembly | agent x64 | this PC | done, 19:50, and four more found by reading |
| 2 | `merged-store-alignment.ll` (crash), limits on the time of `vectorize`, checks of nest that were never run | agent nest | this PC | done, 20:10: 19 s to 0.35 s, and a silent wrong result found by reading |
| 3 | `crash-dce-index.ll` (loops), assembly deleted though it may write memory (ir) | coordinator | this PC | done, 19:45 |
| 4 | Loops whose inner count depends on the outer counter, unrolled whole (rs-nbody 0.70) | coordinator | this PC | done, 20:00: 0.74 only, the rest is vectors. Block frequencies after loops were wrong: fixed |
| 5 | Two loads and a jump into one load and a `cmov` (map-tree 0.79, every `std::map`) | coordinator | this PC | done, 20:15: 0.93 |
| 6 | Everything of 1 to 5 together: gate, torture, unit, then an hour of random programs | coordinator | the three machines | suites done, nothing wrong, 341 of 341 programs link and are right. Ten minutes of random programs: 13 700, nine bugs, all fixed. The hour is still to do |
| 7 | Quiet reference: `zeus-bench --all`, kept in `bench/results/2026-12-29-reference.json` | coordinator | this PC, cores 2-7 | done, 22:33, 341 programs, nothing else running: 1.068 (`new` in the file; `old` is 77beb8d, 1.061). 115 programs slower than clang by more than 2 %, 139 faster |
| 8 | Integer code: coremark (IR), js-richards and ms-comd (x64), himeno and blake3 (what x64 makes of Zeus's own IR) | coordinator, agent x64; agent nest on rs-nbody and "never slower" | this PC | coremark done, 0.77 to 0.99. The agents are at work since 20:22 |
| 9 | C++ and Rust: rs-skia 0.65, tramp3d 0.66, then the list at the end of `docs/notes/perf.md` | coordinator, agent nest | this PC | tramp3d 0.94, rs-skia 0.90, rs-nbody 1.09. Next: rs-wasmi, rs-chess, stb-image, rs-regex |

Steps 8 and 9 start from the numbers of step 7, not from those of the first day, which were taken on a loaded machine.

## Before publishing

1. The bug's own `.ll` in `tests/ll/` failed before the fix and passes after it.
2. `bench/zeus-check --suite ll,c-testsuite` has nothing wrong but the open rows of `docs/notes/bugs.md`.
3. `bench/publish < message` is green. It tests a frozen copy of *everybody's* files: publish when no agent is in the middle of an edit.

A change made for speed also needs: fewer instructions on its own program, no more on the others of `bench/zeus-gate`.

## Stopping

1. Cancel the delegated tasks, or let them end their turn.
2. On this PC and on each of the three machines: `pgrep -af 'zeus|/fuzz|yarpgen|csmith|llvm-reduce|loopopt|zllc|nestopt'`, then kill what is ours by its number. Ending
   the local script of `bench/fuzz/start` leaves the remote processes running.
3. `uptime` everywhere, and the state written in the table above, with the bad numbers like the good ones.
