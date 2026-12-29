//! Scalar optimizations, one function at a time. See `docs/notes/opt.md` for the public API.
pub mod alias;
pub mod bits;
pub mod dce;
pub mod fold;
pub mod fwd;
pub mod libc;
pub mod simplify;
mod soft;
