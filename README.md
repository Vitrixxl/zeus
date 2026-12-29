# Zeus

An optimizing compiler back end written from scratch in Rust. It takes LLVM IR, so the languages that already target LLVM can use it as
they are, and it aims for two things, in this order:

1. **faster programs than `clang -O3`**: loop nests restructured for the caches, code for several processors in one binary, the whole
   program optimized at once, profiles, a faster memory allocator;
2. **much shorter compile times**.

> **Status: young.** Zeus compiles C, C++ and Rust programs from end to end and passes 1644 of the 1647 torture tests of gcc, but random tests
> still find bugs: do not build anything that matters with it. x86-64 Linux only, no debug information. See `docs/STATE.md`.

## Use (planned)

| From | How |
|---|---|
| C, C++ | `zeus cc` and `zeus c++` in place of `clang` and `clang++` |
| Rust | `-Clinker-plugin-lto` with `zeus-ld` as linker; the standard library is optimized with the program |
| Any language that emits LLVM IR | `zeus -O3 program.bc -o program.o`, or `zeus-ld` as linker for bitcode objects |
| Compilers built on LLVM's C API | link with `libzeus.so`, which exports the same functions |

## Build

```sh
cargo build --release      # no dependency besides Rust
cargo test
```

Tests against LLVM and benchmarks need reference tools and programs, which are downloaded in the project and installed nowhere:

```sh
outils/fetch.sh && . outils/env.sh    # LLVM 23, perf
corpus/fetch.sh                       # SQLite, Lua, zstd, PolyBench...
```

## Layout

`docs/ir.md` holds the architecture, the rules of the intermediate representation and those of the code. `docs/notes/` has one page of
API per crate.

| Folder | Content |
|---|---|
| `crates/ir` | types, functions, control-flow analyses, printer, verifier |
| `crates/ll`, `crates/bc` | readers of LLVM text and bitcode |
| `crates/opt`, `crates/ipo` | optimizations of one function, of the whole program |
| `crates/loops`, `crates/nest` | loops; loop nests and vectorization |
| `crates/legal`, `crates/x64`, `crates/obj` | code generation, x86-64 encoder, ELF objects |
| `crates/rt` | memory allocator linked into the programs |
| `crates/capi` | LLVM's C API |
| `crates/driver` | the `zeus` command, linker and compiler wrappers |
| `bench`, `corpus`, `tests` | measurements, real programs, regressions |
