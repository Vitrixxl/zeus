# ll: text reader, printer, verifier

**State**: printer and `zeus_ir::lower` usable now. Reader and verifier are being written (this file says when they work).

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
- Intrinsics: `intrinsic_kind(name)` once per declaration, `intrinsic(...) -> Lowered`, then `lower_expects(f)` once per function.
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
