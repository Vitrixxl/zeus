# crates/bc: reader of LLVM bitcode (LLVM 17 to 23)

```rust
pub fn is_bitcode(data: &[u8]) -> bool;                                  // 'BC' C0 DE, or the 0x0B17C0DE wrapper
pub fn read(data: &[u8]) -> Result<Module, String>;                      // the only module of a file, on one thread
pub fn read_with(data: &[u8], threads: usize) -> Result<Module, String>; // same result, to the last number, whatever `threads`

let file = File::open(data)?;       // finds the modules, decodes nothing
file.len();                         // several after `llvm-cat -b`, or for split thin LTO units
file.read(i, threads)?;             // -> Module
file.symbols(i)?;                   // -> Vec<SymbolInfo>, 1.4 ms for SQLite: no body, constant nor metadata is read
```
`SymbolInfo { name, linkage, visibility, defined, func, tls, common: Option<(size, align)>, comdat, asm }`: same list as `llvm-nm`
without the local ones. `asm`: made visible by module-level assembly.

**State: complete.** Gives the same IR as `zeus_ll` on the `llvm-dis` text, and programs that behave the same (gcc torture,
c-testsuite, LLVM's unit tests, Rust from LLVM 17 to 23). `sqlite3.pre.bc` (2.8 MB): 55 M cycles on one thread. Measured on a loaded machine
(3.1 GHz): 17.7 ms, and 9.8 ms with 8 threads. Again when it is quiet: `taskset -c 2 .../examples/bc time FILE 1` (release).

## Inside
- `bits` container and abbreviations, `table` types, attributes, constants, `md` metadata (indexed, decoded on demand, debug info
  never), `module` symbols and initializers, `body` functions, `tbaa` attachments, `lib` threads and merge.
- Bodies only need `&Ctx`. New signatures, TBAA descriptors and array types get their final number in `merge`, in function order.
- `Worker::usual` reads the abbreviations LLVM always writes from one 64-bit word; all else goes through `record`. Both must agree.
- An `Inst` whose address is taken is built on the stack, then copied at once: that stalls. Keep rare paths in other functions.

## Refused, by name (`Err`)
callbr (asm goto), asm that unwinds, Windows EH, bundles that change a call (deopt, funclet, kcfi, gc...; those of `assume` are
dropped), address spaces, scalable vectors, AMX, ppc_fp128, target types, differences of two block addresses in data, prologue
data, GC strategies, inalloca/preallocated/swifterror allocas, `externally_initialized`, unknown intrinsics, LLVM 16 or older,
bitcode over 4 GiB, over 256 MiB of initialized data in a small file, and what `lower::Attrs` refuses. Dropped silently, as it
changes nothing in a correct program: stack protector, CET, debug info, `!range` and other hints, use-list orders.

## Tests
- `cargo test -p zeus-bc`: under a second, no LLVM needed; files in `tests/bc/`.
- `cargo build -p zeus-bc --example bc --profile fast`, then `crates/bc/tests/roundtrip.py FILES` (`-s`: against `ll`).
- `bc fuzz FILE SECONDS SEED` in a debug build: damaged input must give an `Err`, never a panic, a hang or much memory.

**For x64**, `LongJmp`: read the frame, code and stack pointers into registers before writing any: LLVM 23 itself gets it wrong when
the buffer is in the frame (gcc torture `pr64242`).
