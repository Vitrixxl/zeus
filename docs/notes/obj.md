# crates/obj: public API

One `Asm` per thread, reused: `Asm::new(vex)`, set `a.vex` per function (true when it may use AVX), emit, `a.finish(sym) -> Code`.

```rust
use zeus_obj::*;                       // Reg (RAX.., XMM0.., hardware numbers; 16 + n = xmm/ymm n), Mem, Rm, Size, Cc, Alu...
let l = a.labels(nblocks);                                          // Label(l.0 + block index)
a.push(RBP); a.cfi(Cfi::CfaOffset(16)); a.cfi(Cfi::Save(RBP, -16)); // CFI: state from here on; Remember/Recall around a ret
a.alu(Alu::Add, Size::Q, RAX, Mem::new(RDI, RSI, 4, 8));            // d op= reg or memory; alu_mr, alu_i for the rest
a.load(Size::D, RAX, Mem::sym(sym, 4)); a.load(Size::Q, RAX, Mem::got(sym));
a.v(V::Addpd, true, XMM1, XMM2, a.constant(&bytes));                // V: table in vec.rs; `true`: ymm. Without vex, d == s1
a.jcc(Cc::B, label); a.bind(label); a.align_to(5, 15);              // jumps are always written short, finish() sizes them
let from = a.here(); a.call(sym); a.call_site(from, Some((pad_label, action)));   // None: may throw, no landing pad here
```

- Vector operand shapes: `v` (d, s1, rm), `vi` + immediate, `v2` (d, rm: moves, conversions, ucomis), `v2i`, `v_store`, `v_store_i`
  (extractions), `v_shift_i`, `v_blend`, `v_gather`, `v_mask_store`. `V::row()`, `mem_bytes(y)`, `unaligned_ok(vex)`, `exists(feat, y)`.
- Encodings are the shortest for the instruction asked. The encoder swaps commutative VEX operands to save a byte, turns
  `and r64, imm >= 0` into 32 bits and `test r, small imm` into 8 bits (same flags). It never uses `xor r, r` unless you call `zero`.
- `mov` (B, W, D copy 32 bits) vs `mov_part`; `movzx(d, from, rm)`; `lock()` before an atomic; `fixed(Fixed::Cqo)` for operand-less ones.
- `Mem` kinds: Sym (rip), Abs (32-bit absolute, with base/index, non-PIC), Got, GotTpOff, TpOff, DtpOff, Const, Table, Label; `seg(Seg::Fs)`.
  Const and Table with a base or an index become absolute (non-PIC). GOT loads, tests, ALU and indirect calls are linker-relaxable.
- TLS: `tls_general_dynamic(sym)` (address in rax, a call), `tls_local_dynamic`, or `mov rax, fs:0` + `Mem::of(MemKind::TpOff, ..)`.
- Runtime functions need no `Sym`: `a.call_name(b"memcpy")`, or `RelTarget::Name(a.name(..))` with `call_to`, `jmp_to`, `jcc_to`.
- Jump tables: `a.jump_table(TableKind::Rel32, labels)` returns the `Mem` to `lea`; entry = target - table.
- Exceptions: set `a.personality` (from `Func`); `a.eh.landing_pad(f, inst)?` gives the `action` of the invokes that lead there;
  `a.eh.type_id(Some(sym))` is the value of `llvm.eh.typeid.for`. Selector in edx, exception in rax at the landing pad.
- `a.uwtable = true` when the function has UWTABLE or is not NOUNWIND; CFI is still needed then even without call sites.
- `a.export_block(block, label)` for blocks of `Func::addr_taken`.
- x87: `x87.rs`, `a.x87_m(X87m::Fld80, mem)`, `a.x87(X87::Faddp, i)`.

Inline assembly (`inline.rs`): `inline::assemble(&mut a, &ctx, &template, intel, &args)?`; `args: &[inline::Arg]` are what registers or
memory you gave to each constraint, in LLVM's order: `Reg(r, size)`, `Vec(r, ymm)`, `St(i)`, `Mem(m, size)`, `Imm(v)`, `Sym(sym, off)`, `Label(l)`.
Constraint parsing and register choice belong to x64. AT&T and Intel, numeric labels, `.pushsection`, data directives;
comments as LLVM takes them: `#`, `//` and `/* */`.

Object: `write_object(&ctx, &target, &Options { function_sections, data_sections }, &codes, &[]) -> Result<Vec<u8>, String>`.
**`Ctx::module_asm` is assembled by `write_object` itself**: nothing to do in the driver but to stop refusing it. (The last argument is for
other assembly, parsed by `inline::module(&ctx, text) -> Result<AsmUnit, String>`.)
