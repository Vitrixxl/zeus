// Indexed loops as Rust writes them: checks inside, ranges of every kind, failures at the exact iteration.
#![no_std]
#![no_main]
#![allow(clippy::all)]
extern "C" { fn printf(f: *const u8, ...) -> i32; fn exit(c: i32) -> !; }
static mut WHERE: i32 = 0;
#[panic_handler]
fn panic(_: &core::panic::PanicInfo) -> ! { unsafe { printf(b"panic after %d\n\0".as_ptr(), WHERE); exit(0) } }
#[inline(never)] fn sum(a: &[i32], n: usize) -> i64 { let mut s = 0i64; for i in 0..n { s += a[i] as i64; } s }
#[inline(never)] fn dot(a: &[f64], b: &[f64]) -> f64 { let mut s = 0.0; for i in 0..a.len().min(b.len()) { s += a[i] * b[i]; } s }
#[inline(never)] fn axpy(d: &mut [i32], a: &[i32], b: &[i32], k: i32) { for i in 0..d.len() { d[i] = a[i].wrapping_mul(k).wrapping_add(b[i]); } }
#[inline(never)] fn prefix(a: &mut [i32]) { for i in 1..a.len() { a[i] = a[i].wrapping_add(a[i - 1]); } }
#[inline(never)] fn rev(a: &mut [i32]) { let n = a.len(); for i in 0..n / 2 { a.swap(i, n - 1 - i); } }
#[inline(never)] fn matmul(a: &[i32], b: &[i32], c: &mut [i32], n: usize) { for i in 0..n { for j in 0..n { let mut s = 0i32; for k in 0..n { s = s.wrapping_add(a[i * n + k].wrapping_mul(b[k * n + j])); } c[i * n + j] = s; } } }
#[inline(never)] fn sort(a: &mut [i32]) { for i in 1..a.len() { let x = a[i]; let mut j = i; while j > 0 && a[j - 1] > x { a[j] = a[j - 1]; j -= 1; } a[j] = x; } }
#[inline(never)] fn count(s: &[u8], c: u8) -> u32 { let mut n = 0; let mut i = 0; while i < s.len() { if s[i] == c { n += 1; } i += 1; } n }
#[inline(never)] fn find(s: &[u8], c: u8, n: usize) -> usize { let mut i = 0; while i <= n { if s[i] == c { return i; } i += 1; } 999 }
#[inline(never)] fn checked(a: &[i32], n: u8) -> i32 { let mut t: i32 = 0; for i in 0..=n { t = t.checked_add(a[i as usize]).unwrap(); } t }
#[inline(never)] fn steps(a: &mut [i32], k: usize) { for i in (0..a.len()).step_by(k) { a[i] ^= i as i32; } }
#[inline(never)] fn down(a: &mut [i32], n: usize) { for i in (0..n).rev() { a[i] = a[i] * 2 + i as i32; } }
#[inline(never)] fn windows(a: &[i32], w: usize) -> i32 { let mut best = i32::MIN; for i in 0..a.len() - w { let mut s = 0; for j in i..i + w { s += a[j]; } if s > best { best = s; } } best }
#[inline(never)] fn stencil(a: &[f64], b: &mut [f64], w: usize, h: usize) { for y in 1..h - 1 { for x in 1..w - 1 { b[y * w + x] = 0.25 * (a[y * w + x - 1] + a[y * w + x + 1] + a[(y - 1) * w + x] + a[(y + 1) * w + x]); } } }
#[inline(never)] fn hash(s: &[u8]) -> u32 { let mut h: u32 = 0x811c9dc5; for i in 0..s.len() { h = (h ^ s[i] as u32).wrapping_mul(0x01000193); } h }
fn h(a: &[i32]) -> u32 { let mut r = 0u32; for &x in a { r = r.wrapping_mul(31).wrapping_add(x as u32); } r }
#[no_mangle]
pub extern "C" fn main(argc: i32, _argv: *const *const u8) -> i32 {
    let mut a = [0i32; 64]; let mut b = [0i32; 64]; let mut c = [0i32; 64]; let mut x = [0f64; 64]; let mut y = [0f64; 64]; let mut s = [0u8; 64];
    let p = |t: i32, v: i64, k: u32| unsafe { WHERE = t; printf(b"%d %lld %u\n\0".as_ptr(), t, v, k); };
    for n in 0..24usize {
        for i in 0..64 { a[i] = (i as i32 * 37) % 23 - 5; b[i] = 50 - i as i32; c[i] = 0; x[i] = i as f64 * 0.5; y[i] = 7.0 - i as f64; s[i] = (i * 11 % 13) as u8; }
        let t = n as i32 * 100;
        p(t, sum(&a[..n], n), 0); p(t + 1, dot(&x[..n], &y[..n + 3]) as i64, 0);
        axpy(&mut c[..n], &a, &b, 3); p(t + 2, 0, h(&c)); prefix(&mut a[..n]); p(t + 3, 0, h(&a)); rev(&mut a[..n]); p(t + 4, 0, h(&a));
        if n < 9 { matmul(&a, &b, &mut c, n); p(t + 5, 0, h(&c)); }
        sort(&mut a[..n]); p(t + 6, 0, h(&a)); p(t + 7, count(&s[..n], 4) as i64, hash(&s[..n])); p(t + 8, find(&s, 12, n) as i64, 0);
        p(t + 9, checked(&b, n as u8) as i64, 0); steps(&mut b[..n], 1 + n % 5); p(t + 10, 0, h(&b)); down(&mut b, n); p(t + 11, 0, h(&b));
        p(t + 12, windows(&a[..n + 5], 1 + n % 4) as i64, 0);
        if n > 1 && n <= 8 { stencil(&x, &mut y, 8, n); p(t + 13, (y[9] * 16.0 + y[20]) as i64, 0); }
    }
    // One failure per run, chosen here: each must happen after the same prints.
    match argc { 1 => { p(9000, sum(&a[..40], 41), 0) } _ => { p(9001, find(&s[..5], 200, 7) as i64, 0) } }
    0
}
