# crates/legal: public API and what x64 receives

```rust
zeus_legal::libcalls(&mut ctx);                            // sequential, once, after the last pass that adds symbols or signatures
zeus_legal::run(&ctx, &mut f, &target) -> Result<bool, String>;   // parallel. true if it changed something. One scan when nothing to do
```
Features used: `target.feat | ctx.sym(f.sym).feat`. `run` drops `counts` never, keeps `alias` indices, leaves dead code possible.

## After it
- **Scalars**: i1, i8, i16, i32, i64, ptr, f32, f64, x86_fp80. fp128 is a 16-byte blob (load, store, phi, select, call, bitcast with
  `<2 x i64>`). No i128, i24..., half or bfloat, but for F16C: `fpext` from and `fptrunc` to `half`, `<4 x half>`, `<8 x half>`, themselves only
  bitcast from/to i16, `<4 x i16>`, `<8 x i16>`.
- **Vectors**: 128 bits; 256 with AVX (float lanes) or AVX2 (all). AVX without AVX2: integer 256 never appears.
- **Narrow vectors** (16, 32, 64 bits: `<2 x float>`, `<4 x i16>`, `<8 x i8>`, `<2 x i32>`...) live in the low part of an xmm, the rest is garbage. Only as
  result of Load, of a Shuffle taking consecutive lanes of one 128-bit vector from lane 0, of FpTrunc/FpToSi `<2 x double>`; only as operand
  of Store, SExt/ZExt/FpExt/SiToFp, and of a Shuffle that widens them (lane i to lane i, the others undefined).
- **`<n x i1>`**: results of ICmp/FCmp, And/Or/Xor/Freeze of those (same lane width); operands of Select, SExt and masked
  load/store only (reductions and bitcasts go through X86Movmsk*, X86Pmovmskb*). The user always has the lane width of the producer. `icmp slt x, 0` with `Fl::EXACT` is how legal says that the lanes of x are 0 or -1: use x
  itself as the mask (on any lane type, i64 on SSE2 included).
- `ptrtoint` and `inttoptr` between `<n x ptr>` and `<n x i64>` stay (nothing to do in the machine).
- `select (icmp slt x, 0), a, b` without the flag also comes often: with SSE4.1, blendv only looks at the sign bit, so x is the mask there too.
- **Indices** of ExtractElt/InsertElt are constant. ExtractElt can take any lane of a 256-bit vector.
- **Shuffle**: any mask when operands and result have one legal type; also the low or high half of a 256-bit vector as 128 bits, and two 128-bit
  vectors side by side as 256. Undefined lanes are `u32::MAX`; b is Poison or Undef when unused.
- Vectors with symbols (`AggConst` of vector type) are gone: they became InsertElt.
- **Vector operations left**: Add, Sub, And, Or, Xor (all lanes); Mul i16, i32 (SSE4.1); Shl/LShr/AShr by a constant or shuffled splat on i16, i32, i64
  (no AShr i64), by lane with AVX2 on i32, i64 (no AShr i64); ICmp all predicates on i8, i16, i32, i64 (SSE2: i64 never; SSE4.1: Eq/Ne only until SSE4.2);
  FCmp all; Select; SExt/ZExt with SSE4.1, up to 256 with AVX2; FAdd..FDiv, FNeg; SiToFp/FpToSi i32 <-> float, double; FpExt/FpTrunc. Trunc never: it is a Shuffle.
  Intrinsics: Fabs, Copysign, Sqrt, Fma and FMulAdd (FMA; FMulAdd is split without), Floor/Ceil/TruncF/Rint/NearbyInt/RoundEven (SSE4.1), Abs (SSSE3), SMin/SMax/UMin/UMax where
  one instruction exists, SAddSat/UAddSat/SSubSat/USubSat i8 and i16, all X86*, MaskedLoad/Store (AVX: 32/64-bit lanes), MaskedGather (AVX2).
- **PMULUDQ**: `X86Pmuludq128/256`, `X86Pmuldq128/256` (new, i64 lanes in and out). Reductions are gone, but for And/Or of a mask.
- **Scalar intrinsics left**: what `x64.md` lists, on i8..i64; Fabs, Sqrt, Copysign, FNeg on f32, f64, f80. MinNum etc. become FCmp + Select: `select (olt a, b), a, b` is minss.
- **64x64 -> 128 multiplication**: `UMulO i64` is not used for it; `UMulWide`/`SMulWide` (new): `(i64, i64) -> {i64 low, i64 high}`. Carries: `X86Addcarry64`,
  `X86Subborrow64` `(i8 carry in, a, b) -> {i8 carry out, i64}`; the carry in is the previous one's result, or 0.
- **Aggregates**: only results of Call/Invoke/Asm, overflow and wide intrinsics, CmpXchg, LandingPad, read by ExtractValue (one level: call results are flat),
  and the operand of Ret, a chain of InsertValue on Poison (or constant) in the same block.
- **Signatures**: `SigId`s in calls, and `f.sig`, are the legal ones: flat parameters, one register each, placed by the usual rules with
  **no special case for i128**: legal orders the arguments, with undefined i64 fillers, so that they end where the ABI wants. half and bfloat are
  the low bits of an f32. Return: each field takes the next free register of its class (rax, rdx, rcx; xmm0..xmm3; st0, st1). What does not fit
  becomes a hidden first pointer (SRET). (More than two float or double results: LLVM uses x87, legal the pointer. No language does it.)
- **Runtime calls** are plain `Call`s of `Ctx::runtime` symbols, NOUNWIND.
- 128-bit atomics are inline assembly (`lock cmpxchg16b`).

## Errors seen while testing, not legal's (for x64)
- `unwind destination without a landing pad` (all C++ with exceptions at -O0): the IR has the LandingPad first in the block after legal.
- built-in-setjmp.c, pr84521.c: killed by signal 11.
