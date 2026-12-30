# Zeus on real projects

Well-known projects built with Zeus in place of clang 23.1.7, without changing their sources, then judged by **their own tests**. Night of 2026-12-30.

## Does it work?

"Same" is the same count as clang, and the same failures when there are any. Whole program at -O2 unless said.

| Project | Its tests, with clang | With Zeus |
|---|---|---|
| CPython 3.13.5 (-O2, -O3 by file, and trained by a profile) | 40 838 run, success | same |
| Perl 5.40.2 | about 1 186 000, pass | same |
| PHP 8.4.8 | 13 432 of 13 445, 7 of the others expected to fail | 13 433: one that fails now and then |
| Lua 5.4.7, QuickJS 2025-09-13 | pass | same |
| NumPy 2.3.5, with its AVX2 variants | 46 610, 6 failures and 160 errors (tools not installed here) | same, less the 1 406 tests of its AVX-512 variants |
| PostgreSQL 17.5, with `contrib` | 222 of 222, 13 of 13, all | same |
| SQLite 3.50.1 | 0 errors in 329 150 | same |
| Redis 7.4.2 | pass, but for two tests that wait for a delay | same: one fails 3 times in 14 with clang, 3 in 12 with Zeus |
| Git 2.49 | 20 312 of 20 312 | same |
| curl 8.14.1, without TLS | 1 411 of 1 411 | same |
| OpenSSL 3.5.0 | 4 453, one failure (a kernel module is missing) | same |
| FFmpeg 7.1.1, without nasm nor outside samples | 1 540 of 1 540 | same |
| GMP 6.3, libsodium 1.0.20, libpng 1.6.48, libjpeg-turbo 3.1 | 199, 80, 32, 662: all | same |
| zlib, zstd 1.5.7, lz4 1.10, brotli 1.1 | pass | same |
| abseil 20250512 | 216 of 218: one does not compile, one is too slow | 217: the one that does not compile |
| nlohmann/json 3.12, {fmt} 11.2, Catch2 3.8.1 | 83, 21, 84 547 assertions: all | same |
| ruff 0.12 (Rust) | 4 516 of 4 516 | same |
| ripgrep, regex, rayon, tokio, serde_json (Rust) | 1 086, 71, 428, 1 197 and one failure, 234 | same |

Shared libraries, symbol versions, TLS, coroutines, C++ modules, signals, linker scripts, profiles...: `tests/driver/run`, 143 builds in 10 s, all like clang.

## Are the programs faster?

Zeus -O3 against clang -O3, user cycles on a reserved core, pairs in turn. More than 1: Zeus is faster. Lines marked * come from an older binary of the same night.

| Program | Speed | Instructions |
|---|---|---|
| Lua | **1.223** | 0.82 |
| QuickJS | **1.110** | 0.91 |
| Redis server, 8 commands | **1.100** (1.055 to 1.129) | 0.81 to 0.90 |
| PHP, its two benchmarks, with and without opcache | **1.069** (1.031 to 1.087) | 0.90 to 0.95 |
| CPython, 28 of pyperformance | **1.058** (0.950 to 1.301) | 0.88 to 1.09 |
| SQLite speedtest1 | **1.057** | 0.95 |
| CPython trained by its profile, both * | **1.045** (0.933 to 1.159) | 0.88 to 1.09 |
| ruff on CPython's library, against rustc with LLVM | **1.025**: 0.978 usual rules, 1.097 all rules, 1.005 format | |
| zstd -d, -16, -3 | 1.092, 1.000, 0.965 | 1.00, 0.97, 1.07 |
| lz4 -9, -d, -1 | 1.092, 0.998, 0.966 | 0.87, 0.99, 0.97 |
| OpenSSL without assembly, 13 algorithms | 1.000 (**0.859 chacha20**, 0.919 ed25519, to 1.199 md5) | |

## Are the builds shorter?

Real time, other work going on: good for the order of size, not for the last digit.

| Build | clang | Zeus |
|---|---|---|
| SQLite, one file | 10.9 s | 1.1 s |
| QuickJS, `-j3` | 9.5 s | 1.5 to 2.0 s |
| Redis, `-j6` | 14.8 s | 13.6 s |
| PHP, `-j8` | 211 s | 197 s |
| ruff, `cargo build --release`, against rustc and lld | 256 and 260 s | 181 and 244 s |
| **CPython, `-j6`** | **11.7 s** | 13.2 to 16.0 s |
| **OpenSSL, `-j6`** | 154 s (-O2), 176 s (-O3) | **360 s** whole program (-O2), 108 s by file (-O3) |

The slow ones make many programs from the same objects: the whole program is compiled again at each link. OpenSSL has 125 tests with `libcrypto.a` inside, 0.7 s each
(4.1 s of work; `clang -flto`: 15.5 s). **For such a project, use `-fno-lto`.**

## What will it refuse?

Always by name, at compile or link time. First, what will stop the most people:

| Refused | Who meets it | Instead |
|---|---|---|
| Variables and types in the debug information (`-g` gives files, lines, functions, inlined ones too) | who prints a variable in a debugger | clang for debug builds |
| Other processors, 32 bits, Windows, macOS | cross-compilation | |
| AVX-512 in a function chosen at run time, `target("avx512f")` | simdjson, simdutf, so Node.js; Highway; xxHash's dispatcher | their option that leaves it out (`SIMDJSON_IMPLEMENTATION_ICELAKE=0`) |
| `-fsanitize=address`, `thread`, `memory` (`undefined` works) | test builds | clang for them |
| `asm goto`, code without SSE | the Linux kernel, other systems | |
| AMX, AVX-NE-CONVERT and other extensions of the last years | a few libraries of machine learning | |

`-mavx512f` is refused at once, so that projects that ask first do without it. `-march=native` on a processor with AVX-512 gives AVX2.

**What AVX-512 would take.** simdjson, simdutf, Highway's sort and xxHash together: 52 x86 intrinsics and a general one, `llvm.masked.compressstore`. The rest of their functions is
ordinary code on 512 bits, which Zeus already cuts in halves of 256: with those 53 taken out, all of it compiles. Of the 52, 25 are the wide form of an operation that Zeus knows
(shifts, `pshufb`, packs, sums of products, min, max), 4 are `vpternlog` (half of the calls written), 9 permute, 5 compress or expand, 7 test masks or classes of numbers, 2 are apart.
It would be right, but **slower than the AVX2 variant** these libraries choose without it: a permutation of 64 bytes is one instruction there, dozens here.

## How to use it

```sh
export CC=…/zeus-clang CXX=…/zeus-clang++ AR=llvm-ar NM=llvm-nm RANLIB=llvm-ranlib     # links to the `zeus` binary; then the usual build
RUSTFLAGS="-Clinker-plugin-lto -Clinker=clang -Clink-arg=--ld-path=…/zeus-ld" cargo build --release
```
- The name matters: with `zeus-cc`, CPython's `--enable-optimizations` trains nothing and says nothing. For a trained build, also `LLVM_PROFDATA=…/zeus-profdata`.
- `-fno-lto` makes real objects, for gcc's linker, `nm`, `objcopy` or `ld -r`.
- Under `make -j`, a link only takes the threads that make lends.
- Zeus's memory allocator is left out of a program that may open a library with `RTLD_DEEPBIND`. A shared library that does so itself is not seen: then `--no-alloc`.

## What it found

| Wrong programs, silent, all fixed | Seen in |
|---|---|
| a copy read from a variable whose life was over: `T x = *f();` | abseil |
| the end of a loop compared at a counter not stepped yet | rayon |
| a `catch` cut out of its function: never ended | {fmt} |
| our allocator in the program and `RTLD_DEEPBIND`: 3 129 tests stopped | PHP |
| a comparison that must raise nothing for a NaN raised "invalid"; a vector operation only there for its exceptions was removed | NumPy |
| C++ `inline static`, `operator new`, `malloc` not shared with the libraries | feature programs |
| `--wrap` ignored; two `static` of one name in the text of the assembly (`clang -flto` is wrong there too) | feature programs |
| `--target=aarch64-linux-gnu` gave an x86-64 object | feature programs |

Also fixed: two crashes of the compiler (CPython, PostgreSQL), profiles lost without a word, and what was refused: AVX2's gathers, `insertps`, MMX, 32-bit addresses, `.symver`,
`stackrealign`, `FLT_ROUNDS`, strict floating point, SHA and 60 other intrinsics.

## Doing it again

Scripts in `target/real/scripts`, not in git: `remote-build` puts Zeus on the three machines, `q HOST 'PROJECT CONFIG'...` queues builds and their tests (`c` clang, `z` Zeus, `z3` -O3, `zo` by
file, `zpgo` trained), `st` shows where they are. Speed: `ab.py`, `pybench.py`, `phpbench.py`, `redisbench.py`, `sslbench.py`, `ruffbench.py` in `target/real/work/speed`, with a core and a
number of seconds.

- Start the tests with `setsid env --default-signal`: with signals ignored, those of CPython and Lua fail.
- A test that fails with both compilers proves nothing: 293 of ripgrep's only meant that they did not find `rg`. Read why before counting it as "same".
- As many tests must run: NumPy ran 3 519 fewer and passed, because a full `/tmp` had made its configuration give up AVX2. The two faults above were behind it.
- GMP wants `-std=gnu17` with clang 23, abseil `ninja -k 0`.
