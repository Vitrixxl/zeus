//! Everything that looks at more than one function. See `docs/notes/ipo.md`.
mod calls;
mod copy;
mod dead;
pub mod libc;
mod link;
mod par;

pub use calls::{CallGraph, Site, refresh};
pub use dead::remove_dead;
pub use link::{internalize, link, link_native};
pub use par::{for_each_func, map_funcs, threads};
