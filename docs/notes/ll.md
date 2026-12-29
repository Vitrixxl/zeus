# ll: text reader, printer, verifier

**State**: works. 5 600 modules of the corpus read, verified, printed and accepted by llvm-as; c-testsuite, gcc-torture, SQLite, Lua, zlib,
zstd and Rust programs run the same after a round trip.

## Reader (`zeus_ll::read(&[u8]) -> Result<Module, String>`), verifier (`zeus_ir::{verify, verify_func}`)
- Quick use: `cargo run -p zeus-ll --example ll -- in.ll out.ll` reads, verifies, prints. `-b in.ll` measures.
- Refused, by name: `callbr` (asm goto), differences of block addresses in data, constant expressions on vectors, scalable vectors, operand
  bundles (but on assume), swifterror/swiftasync/inalloca, sanitizers, coroutines, `noimplicitfloat`, prologue data, `!associated`/`!exclude`,
  code models over small, address spaces but 0, sha/rdrand/xsave/AVX-512 intrinsics.
- Tests: `crates/ll/tests/round-trip{,-many,-rust}.sh` (source to run, against clang), `x86.c`; `ZEUS_FUZZ=1000000 cargo test -p zeus-ll damaged`.
- Run `verify_func(ctx, f)` after your pass in tests: links, phis against predecessors, dominance, types, ranges.

## Printer (`zeus_ir`)
- `print(&Module) -> String`: LLVM 23 text for llvm-as/clang/opt/llc/lli. Give it to LLVM to check a pass: `clang -O1 out.ll`.
- `print_func(&Ctx, &Func) -> String`, `print_inst(&Ctx, &Func, Val) -> String` (messages).
- `intrinsic_name(&Types, Intrinsic, ret, args) -> String`: full name with type suffixes.
- Value n is `%vn`, block n is `%bn`. Gep with index and displacement becomes two (`%vn.i` first), without `inbounds`.

## Lowering shared by the readers (`zeus_ir::lower`, no syntax in there)
- Constants: `Cst` (`Num`, `Addr { plus - minus + off }`, `Block`...) with `add/sub/xor`; `.constant(f, ty)`, or `.value(f, at, ty)`
  which adds instructions when needed. `aggregate(f, at, ty, fields)`. `const_offset(types, elem, idx)` for constant GEPs.
- Initializers: `Data::begin / scalar / bytes / end -> Init`.
- `gep(types, f, at, elem, base, idx, flags) -> Inst` (last one, not added; `copy_of(&inst)` tells when it is just its base),
  `extract_path`, `insert_path`, `load_agg`, `store_agg` (loads and stores never have an aggregate type).
- Intrinsics: `intrinsic_kind(name)` once per declaration, `intrinsic(...) -> Lowered`, then `lower_expects(f)` once per function. Most of
  SSE to AVX2 that has no `Intrinsic` becomes ordinary operations there (`lower/x86.rs`). `wide_switch` for i128 and more.
- Attributes: `Attrs::{flag, int, typed, string}` by LLVM's names; `Memory::from_bits`; `cpu_features`; `.refused` says why not.
- `AliasTable` (scopes to bits), `TbaaReader` (both formats), `SigBuilder` (signature without allocation), `probability`.
- A value used before it is known: `copy(ty, v)`, then `forward_copies(f)`. `finish(&mut Module)` at the very end.

## Conventions for what the IR leaves open
- `Intrin` lifetime markers: args `(ptr)`. Printed only when the pointer is an Alloca (LLVM's rule).
- `Intrin` NoAliasScope: args `(i64 constant: mask of the scopes declared here)`. A copy of code holding one (unrolling, inlining
  twice) must drop the scopes of the copied accesses or give them fresh bits.
- `Intrin` masked load/store/gather/scatter: alignment 1 is assumed.
- `NOBUILTIN` on a function also means: make up no libc call in it ("no-builtins"; it may be memcpy itself).
- Dropped without a word: `!range`, `range(...)`, debug info, stack protectors, `cf-protection`.
