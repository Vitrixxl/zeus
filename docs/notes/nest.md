# crates/nest: vectorizers, loop nests, CPU versions

```rust
let mut n = Nest::default();                         // scratch: one per thread, reused for any function
n.run(&ctx, &mut f, &target) -> bool;                // loop nests, loop vectorizer, then SLP. Parallel, one function at a time
n.loops(&ctx, &mut f, &target) -> bool;              // only the loops
n.slp(&ctx, &mut f, &target) -> bool;                // only straight-line code

// Sequential module step, before `run`: each hot loop nest that gains from AVX2 is copied into a new function compiled for
// x86-64-v3 (`Symbol::feat`), called when the CPU has it. Appends to `m.funcs`; returns the indices of the functions it made
// and the ones it changed. Does nothing when `target` already has AVX2, or with `Options::multiversion` off.
multiversion(&mut m, &target) -> Changed { new: Range<usize>, touched: Vec<usize> }
```

**Where to call it**: after inlining and the scalar passes (`Phase::Main`), on SSA without leftover allocas:
`multiversion` (sequential) → in parallel `run` → `opt` again (it leaves dead and foldable code) → `legal` → `x64`.
A function is compiled for `target.feat | ctx.sym(f.sym).feat`: everyone after this pass must use that sum.

**What it wants**: loops as clang and rustc make them, rotated (`do while` behind a guard) or not. No LCSSA or preheader needed. Full unrolling of
tiny loops should come before (SLP takes over), partial unrolling after, never before.

**What it leaves**: valid SSA, no unreachable block, `counts` cleared if blocks were made. Vectors of 128 or 256 bits (never wider than the
features allow), also 64-bit ones (`<2 x float>`), `<n x i1>` masks, `llvm.vector.reduce.*`, `llvm.masked.load/store` (AVX2 only), and whole
`Shuffle`s. No scalable vectors.

**CPU flag**: `multiversion` adds one hidden linkonce byte `__zeus_v3`, set by a constructor (priority 0, `cpuid` + `xgetbv` in inline asm, no
libc). Until it ran, or in freestanding code that runs no constructors, the baseline code runs.
