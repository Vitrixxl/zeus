//! LLVM's C API on top of Zeus: the same symbols, numbers and ownership rules as `libLLVM.so.23.1`, so that a language that
//! makes its code through LLVM-C links with Zeus instead, without a change.
//!
//! The C API edits a graph of objects in any order; [`graph`] is that graph. It becomes a `zeus_ir::Module` ([`lower`]) when
//! code is made, and comes back from one ([`raise`]) when bitcode is read.
#![allow(dangerous_implicit_autorefs, clippy::not_unsafe_ptr_arg_deref, clippy::missing_safety_doc)]
mod api;
mod asm;
mod attrs;
mod big;
mod bitcode;
mod consts;
mod fold;
mod graph;
mod intrin;
mod jit;
mod layout;
mod lower;
mod meta;
mod module;
mod parse;
mod pipeline;
mod print;
mod raise;
mod stubs;
mod types;
mod verify;
