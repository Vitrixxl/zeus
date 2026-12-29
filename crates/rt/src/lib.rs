//! Code linked into the programs Zeus makes, as bitcode.

/// A memory allocator: `malloc` and its family.
pub const ALLOC: &[u8] = include_bytes!(concat!(env!("OUT_DIR"), "/alloc.bc"));
