//! Zeus's intermediate representation: LLVM IR's semantics in a compact, allocation-light form made to compile fast.
//!
//! See `docs/ir.md` for the rules every pass and every reader relies on.
mod cfg;
mod debug;
mod freq;
mod func;
mod intrinsic;
pub mod asm_intrinsics;
pub mod lower;
mod module;
mod print;
mod target;
mod ty;
pub mod util;
mod verify;

pub use cfg::*;
pub use debug::*;
pub use freq::*;
pub use func::*;
pub use intrinsic::*;
pub use module::*;
pub use print::*;
pub use target::*;
pub use ty::*;
pub use verify::*;
