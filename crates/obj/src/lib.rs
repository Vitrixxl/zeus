//! The ground under the code generators: x86-64 encoder, assembler for inline assembly, ELF writer, unwind tables.
pub mod asm;
pub mod code;
mod dwarf;
pub mod inline;
pub mod names;
pub mod object;
pub mod unwind;
pub mod vec;
pub mod x87;

pub use asm::*;
pub use code::*;
pub use object::{Options, write_object};
pub use vec::V;
pub use x87::*;
