# crates/bc: reader of LLVM bitcode

```rust
pub fn is_bitcode(data: &[u8]) -> bool;                                  // 'BC' C0 DE, or the 0x0B17C0DE wrapper
pub fn read(data: &[u8]) -> Result<Module, String>;                      // the only module of a file, on one thread
pub fn read_with(data: &[u8], threads: usize) -> Result<Module, String>; // same result whatever `threads`

let file = File::open(data)?;                 // finds the modules and string tables, decodes nothing (microseconds)
file.len();                                   // number of modules (llvm-cat -b, thin LTO split units: several)
file.read(i, threads)?;                       // -> Module
file.symbols(i)?;                             // -> Vec<SymbolInfo>: what a linker needs, bodies and constants not read
```

`SymbolInfo { name, linkage, visibility, defined, func, tls, common: Option<(size, align)>, comdat: Option<name>, .. }`.

## Status

In progress. Same lowering as `ll` (GEPs flat, constant expressions, intrinsics): shared code goes in `crates/ir/src/lower.rs`.
