# Changes to crates/ir after the contract was written
- `Feat::names()`: LLVM's names of the features set (ll).
- `print.rs`: printer (ll).
- `Pdep`/`Pext` are named `llvm.pdep`/`llvm.pext` since LLVM 23; `find` still knows the old x86 names (ll).
- (ipo) `freq.rs`: `Freq` (block frequencies and edge probabilities, guessed or from a profile), `constant_trips`, `weight`.
- (ipo) `Types::all()`: every interned type, for the module linker.
- (ipo) `Ctx::tbaa_names`: name of each `tbaa_types` entry, same length or empty. **Readers: please fill it** (the string of the type
  node, `"int"`, `"S"`...). Without it `ipo::link` cannot match `int` of a.c with `int` of b.c and must suppose they overlap.
- `Types::find(&TypeDef)`: looks a type up without interning it (bc).
- `lower::finish` split in `finish_func` (can run in parallel) and `finish_symbols`; same effect (bc).
- `Func::phi_pairs_of(&Inst)`: pairs of a phi that is not placed (opt).
