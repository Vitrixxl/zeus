# crates/legal: public API and what x64 receives

```rust
zeus_legal::prepare(&mut m, &target);                             // sequential, once, after the last pass that adds symbols or signatures
zeus_legal::run(&ctx, &mut f, &target) -> Result<bool, String>;   // parallel; true if it changed something; one scan when nothing to do
zeus_legal::needs::check(&ctx, &f, &target)?;                     // tests: is what follows true of this function?
```
Features used: `target.feat | ctx.sym(f.sym).feat`. Dead code may be left. Tests: `cargo test -p zeus-legal` (10 300 functions, 4 levels of features).

## After it
- **Scalars**: i1, i8, i16, i32, i64, ptr, f32, f64, x86_fp80. fp128 is a 16-byte blob (load, store, phi, select, call, bitcast with `<2 x i64>`).
  half only with F16C: `fpext` from and `fptrunc` to `half`, `<4 x half>`, `<8 x half>`, themselves only bitcast from/to i16, `<4 x i16>`, `<8 x i16>`.
- **Vectors**: 128 bits; 256 with AVX (float lanes) or AVX2 (all). No `AggConst` vector. `ptrtoint`/`inttoptr` between `<n x ptr>` and `<n x i64>` are copies.
- **Narrow vectors** (16, 32, 64 bits) live in the low part of an xmm, the rest is garbage. Results of Load, of a Shuffle taking the first lanes of a
  128-bit vector, of FpTrunc/FpToSi `<2 x double>`. Operands of Store, SExt/ZExt/FpExt/SiToFp, and of a Shuffle that widens them (lane i to lane i).
- **`<n x i1>`**: results of ICmp/FCmp, And/Or/Xor/Freeze of those; operands of Select, SExt, masked load/store. User and producer have the same lane
  width. `icmp slt x, 0` with `Fl::EXACT`: the lanes of x are 0 or -1, use x itself as the mask. Without the flag it also comes often: blendv only needs its sign.
- **Indices** of ExtractElt/InsertElt are constant, in 256-bit vectors too.
- **Shuffle**: any mask when operands and result have one legal type; the low or high half of a 256-bit vector; two 128-bit ones side by side.
- **Vector operations left**: Add, Sub, And, Or, Xor; Mul i16, i32 (SSE4.1); shifts of i16, i32, i64 (no AShr i64) by a constant or shuffled splat, by lane with
  AVX2 on i32, i64; ICmp on i8, i16, i32, i64 (i64: Eq/Ne with SSE4.1, all with SSE4.2); FCmp; Select; SExt/ZExt with SSE4.1; FAdd..FDiv, FNeg; SiToFp/FpToSi
  i32 <-> float, double; FpExt/FpTrunc. Never Trunc (it is a Shuffle or a pack). Fabs, Copysign, Sqrt, Fma and FMulAdd (FMA), Floor/Ceil/TruncF/Rint/NearbyInt/RoundEven
  (SSE4.1), Abs (SSSE3), min/max where one instruction exists, saturating add/sub i8 and i16, X86*, MaskedLoad/Store (AVX, 32/64-bit lanes).
- **Scalar intrinsics left**: what `x64.md` lists on i8..i64; Fabs, Sqrt, FNeg on f32, f64, f80; Copysign, LRint, roundings (SSE4.1), Fma/FMulAdd (FMA) on f32, f64.
  MinNum and others became FCmp + Select: `select (olt a, b), a, b` is minss.
- **New intrinsics**: `UMulWide`/`SMulWide` `(i64, i64) -> {i64 low, i64 high}`; `X86Pmuludq*`, `X86Pmuldq*` (i64 lanes in and out). Carry chains: `X86Addcarry64`,
  `X86Subborrow64` `(i8 carry, a, b) -> {i8 carry, i64}`, the carry being 0 or the one of the previous.
- **Aggregates**: only results of Call/Invoke/Asm, overflow and wide intrinsics, CmpXchg, LandingPad, read by ExtractValue; and the operand of Ret and Resume,
  an InsertValue chain on Poison or a constant.
- **Signatures** (calls and `f.sig`) are flat, one register per parameter, by the usual rules, nothing special for i128: legal orders the arguments, with
  undefined i64 fillers, so that they end where the ABI wants. half and bfloat are the low bits of an f32. What does not fit in the return registers becomes a
  hidden first pointer (SRET).
- 128-bit atomics are inline assembly (`lock cmpxchg16b`).
- **`sqrt` and `sqrtf` that may set errno** (a call to the declared function, without `nobuiltin`, not for size): `Sqrt`, then `fcmp uno r, r` and the call, marked
  `nobuiltin`, in a block of its own (`call.rs`, `tests/ll/x64_sqrt_errno.ll`). New blocks appear: nothing computed from the CFG before legal holds after it.
- **i64 vector multiplications** are one `pmuludq` when both factors fit in 32 bits, seen through casts, masks and shuffles (`vops.rs`: `zero32`, `even32`).

- **Instructions that the processor may not have** (`newer.rs`). `floor`, `ceil`, `trunc`, `rint`, `round_even` and `ctpop` without SSE4.1 or POPCNT become: read the byte
  `__zeus_v2`, one instruction if it is set, the long way otherwise (`tests/ll/x64_newer_instructions.ll`). The jump is always right. Both ways give the same bits. The
  short one carries `Fl::EXACT`: x64 then emits `roundsd`, `popcnt` whatever the features are. `prepare` adds the byte and the constructor that fills it with
  `cpuid`, only to modules that need it (priority 0: before any other constructor). `libcalls` alone leaves everything as before.

- **Sums of several words**: `X86Addcarry64`, `X86Subborrow64`, one after the other. A third term that is 0 or 1 is the carry in (`int::add_bit`, `most`); carries written by hand, `(s < x) | (r < s)`, are
  found before anything else (`carry.rs`, 32 and 64 bits). What nobody reads any more is swept at the end (`stale`): a load read twice is not folded by x64.
- **Products of 32-bit lanes that fit in 16 bits** are `pmaddwd` with zeros above one factor, or `pmullw` + `pmulhuw` (`shorts.rs`, by the range of the lanes); `trunc(min(max(x)))` is one `pack`. With SSE4.1
  too: `pmulld` is twice as slow. A sum in 64 bits of products of shorts extends the factors to 64 bits (`long_products`).
- **`goto *table[op]`**: one phi of numbers and one load before the `indirectbr`, not a phi of addresses (`jumps.rs`).
- **`trunc(i) + c`, i a 64-bit counter that steps by c**: the low half of the next i, not a second step (`halves.rs`). Here and not in opt: the unroller of the last loop pass looks for
  counters as they were (dijkstra 4 % more instructions when it was done before). Not for a value that only a phi reads: `x64/isel/exits.rs` computes it on the way there.
- **Copies, moves and comparisons of variable size** call `__zeus_copy` and `__zeus_compare` (`copies.rs`): hidden, one for the program, in assembly. They keep every general register but rax (and r11
  for the comparison). Up to 128 and 64 bytes; longer ones go on to the C library. Not in a program that defines `memcpy` or `memcmp` itself, nor for size. `memset` was not done: 1 to 2 % of rs-regex only.

## For x64: right after legal with llc, wrong or refused through the whole of Zeus
`. outils/env.sh; ZEUS=<path> cargo test -p zeus-legal --test differential` also runs every function through Zeus at -O0 and compares.
- `tests/ll/x64_narrowed_shift_count.ll`: `lshr (and i64 x, 0xffffffff), 48` becomes `shrl $48`, which shifts by 16. Same for i65 and i96 shifts.
- Refused: `icmp uge x, 0` ("constant comparison"); shifts of `<16 x i16>` by a Shuffle splat ("by lane").
