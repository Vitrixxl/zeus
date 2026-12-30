# Zeus: architecture and rules

Zeus is a compiler back end that takes LLVM IR from existing languages and makes **faster programs than LLVM -O3**, in much
less compile time. In this order: correct, fast output, fast compiler.

## Pipeline

```
.bc / .ll / LLVM-C API ─→ ir ─→ ipo + opt + loops + nest ─→ legal ─→ x64 ─→ obj (.o) ─→ system linker
```

| Crate | Role | Entry point |
|---|---|---|
| `ir` | types, functions, CFG analyses, printer (as valid LLVM text), verifier | `Module`, `print`, `verify` |
| `ll`, `bc` | readers | `read(&[u8]) -> Result<Module, String>` |
| `opt` | scalar passes and shared folding/analysis | `run(&Ctx, &mut Func, …)` |
| `ipo` | inliner, attributes, globals, profile, parallel pass runner | `run(&mut Module, …)` |
| `loops` | scalar evolution, classic loop passes | `run(&Ctx, &mut Func, …)` |
| `nest` | dependences, interchange, tiling, vectorizers, CPU multi-versioning | same |
| `legal` | rewrites types and operations x86-64 lacks | `run(&Ctx, &mut Func, &Target)` |
| `x64` | instruction selection, register allocation | `compile(&Ctx, &Func, &Target) -> Result<Code, String>` |
| `obj` | encoder, ELF writer, unwind tables | `Asm`, `Object` |
| `capi` | `libzeus.so` with LLVM-C's symbols | |
| `driver` | commands `zeus`, `zeus-ld`, `zeus-cc` | |

`Target` (features: SSE2 baseline up to AVX2/BMI/FMA; PIC or not) lives in `ir`.

## IR rules

LLVM's semantics (undefined behaviour, poison, undef, memory model, fast-math), with these differences:

- **Values** are indices in `Func::insts`. Parameters come first. Constants belong to no block and are usable anywhere.
  Interned ones (all but WConst and AggConst) are equal if and only if their `Val` is equal.
- **GEPs are flat**: `base + index * scale + disp`, i64 index. Readers turn multi-index GEPs into sums and chains.
- **Constant expressions** do not exist: symbol + offset is `SymAddr`; anything else becomes instructions at the point of use.
- **Global initializers** are bytes plus relocations in `Ctx`. No type is kept.
- **Aggregates**: ExtractValue/InsertValue go one level deep. A Call returning an aggregate is read by ExtractValue.
- **Allocas** only know their size in bytes. Static ones are in the entry block.
- **Blocks**: `layout` lists the live ones, entry first; the entry has no predecessor. Each ends with its one terminator. Phis are
  first. Unreachable blocks are allowed between passes, not after one that changes the CFG.
- **Metadata** kept: TBAA and alias scopes (`Func::alias`), branch weights (`CondBr.sub`, `counts`). With `-g`, where each instruction comes from (`Func::debug`, `docs/notes/debug.md`): never read by a pass to decide anything. The rest is dropped.
- **Ctx is read-only** while functions compile in parallel. A pass never needs a new type (scalars and vectors encode themselves).
- No use lists. Count uses with `use_counts`, replace by keeping a `Vec<Val>` forwarding table and rewriting operands in
  one forward sweep.
- Anything not supported is an `Err` that names it. Never a wrong result, never a silent drop that changes behaviour.

## Rules for the code

- Linear passes over flat arrays. No allocation per instruction, no quadratic walk without a small explicit limit. Scratch buffers are reused.
- Same output whatever the number of threads: never iterate over a hash map to produce something.
- No dependency besides `std`. Comments in English, short, on the why.
- Never recognize a benchmark or a test program: only general transformations, each correct on its own.
- Every bug found gets the smallest `.ll` that shows it in `tests/ll/`, with its expected output or property.

## Reference tools

`. outils/env.sh` puts clang, opt, llc, lli, llvm-mc, llvm-objdump, perf and hyperfine (LLVM 23.1.7) on the PATH. They are for tests and
benchmarks only: Zeus never calls them.

Time single-thread runs with `taskset -c 2` (cores 0-7 and 12-13 are fast, the others slow). Do not start two timings at once.
