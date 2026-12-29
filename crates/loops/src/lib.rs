//! Loop analysis and optimizations. API: `docs/notes/loops.md`.
mod an;
mod brute;
mod expr;
mod range;
pub mod scev;

pub use an::{Analyses, Cx, NO_LOOP};
pub use range::Range;
pub use scev::{Access, Base, Ek, Ex, Exit, Nw, Scev, Trip};
