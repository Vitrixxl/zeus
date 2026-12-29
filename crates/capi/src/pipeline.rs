//! From the graph to code: the one place that knows the other crates.
use crate::api::target::Machine;
use crate::graph::*;

/// What LLVMRunPasses asked for: 0 nothing, else 1 + the optimization level (1 to 3).
pub type Pending = u8;

/// Does the optimizations that wait, for someone who looks at the module.
pub fn finish(_m: M) {}

pub fn request(_m: M, _f: V, _passes: &str) -> Result<(), String> {
    Ok(())
}

pub fn emit(_m: M, _t: &Machine, _asm: bool) -> Result<Vec<u8>, String> {
    Err("no code generator yet".into())
}
