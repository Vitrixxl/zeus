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
- (legal) `Ctx::runtime` and `Ctx::legal_sigs`, filled by `zeus_legal::libcalls`; intrinsics `UMulWide`, `SMulWide`, `X86Pmuludq128/256`,
  `X86Pmuldq128/256` (named `zeus.*`: unknown to LLVM, only made by legal).
- (legal) ICmp with `Fl::EXACT`: only made by legal, `icmp slt x, 0` where the lanes of x are 0 or -1. Any pass may ignore or drop the flag.
- Printer: integers over 128 bits (they came out as 0) are now printed as `u0x...` (bc).
- `Func::reserve_consts(n)`: room for interned constants (bc).
- `Ctx::find_sig(&Sig)`: looks a signature up without interning it (bc).
- `Func::take` and `Func::restart`: build many functions in the same buffers, each moved out at its size (bc). **A new field of `Func`
  goes in `take` too** (it does not compile without).
- Printer: a phi with one entry for a predecessor that has several edges here is printed with one entry per edge, as LLVM wants (loops).
- (ll) New intrinsics **x64 has to emit**: `X86Stmxcsr`, `X86Ldmxcsr` (box2d), `X86Rdtscp` ({i64, i32}), `X86Rcpps/ss`, `X86Rsqrtps/ss` (tiny-skia).
- (ll) `lower/x86.rs`: shifts by an immediate or a register, pavg, psign, phadd, hadd, comi, ptest, maskload... as ordinary operations;
  `llvm.modf` TruncF + FSub + Copysign, `cttz.elts` and `extract.last.active` plain scalar code, a switch over 64 bits comparisons: all in `lower`.
- `lower::Attrs` refuses `null_pointer_is_valid` (`-fno-delete-null-pointer-checks`): it was ignored, and passes suppose the opposite (bc).
- (ipo) `Symbol::unescaped`: no pointer loaded, received or returned by a call leads to this variable. **For `opt::alias`**: such a pointer
  never overlaps with it, and a call to a declared function with NORECURSE (no call back) does not touch it.
- `print` and `verify` accept `SymAddr` of a symbol number with bit 30 set: tables `opt` makes before the module has them (opt).
- `Ctx::holes` (with `add_hole` and `sort_holes` for readers, `holes_of`, `defined_part`): the bytes of constants that the program leaves undefined, Rust's
  `MaybeUninit` above all. `Ctx::data` still holds zeros there. Only a hint: whoever makes a new constant out of an old one may forget it, but must never
  give one symbol the holes of another. `fold::load` answers `undef`, a copy stops at the last byte that has a value (opt).
