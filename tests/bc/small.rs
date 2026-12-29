// Read by the tests of crates/bc in the bitcode of LLVM 17 to 23: rustc --crate-type lib -C panic=abort -O --emit llvm-bc
#![no_std]
use core::sync::atomic::{AtomicU32, Ordering::*};
pub static HITS: AtomicU32 = AtomicU32::new(3);
pub static NAMES: [&str; 3] = ["zero", "one", "many"];
pub enum Shape { Dot, Circle(f64), Rect { w: f32, h: f32 } }
#[no_mangle] pub fn area(s: &Shape) -> f64 { match *s { Shape::Dot => 0.0, Shape::Circle(r) => 3.25 * r * r, Shape::Rect { w, h } => (w * h) as f64 } }
#[no_mangle] pub fn wide(x: u128) -> u32 { match x { 0 => 1, 5 => 2, 0x1_0000_0000_0000_0000_0000 => 3, _ => x.leading_zeros() } }
#[no_mangle] pub fn sum(v: &[i32]) -> i32 { v.iter().fold(0, |a, &b| a.wrapping_add(b)) }
#[no_mangle] pub fn checked(a: i32, b: i32) -> Option<i32> { a.checked_mul(b)?.checked_sub(100) }
#[no_mangle] pub fn hit(n: usize) -> &'static str { HITS.fetch_add(n as u32, SeqCst); NAMES[n % 3] }
#[no_mangle] pub fn swap(a: &mut [u64; 2], b: &mut [u64; 2]) { core::mem::swap(a, b) }
