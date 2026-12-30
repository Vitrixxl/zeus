#include <stdio.h>
#include <stdarg.h>
#include <stdlib.h>
#include <alloca.h>
#include <string.h>
__attribute__((target_clones("avx2", "default"))) int tc(int *a, int n) { int s = 0; for (int i = 0; i < n; i++) s += a[i] * a[i]; return s; }
__attribute__((target("avx2"))) static int av(void) { return 2; } __attribute__((target("default"))) static int dflt(void) { return 1; }
__attribute__((noinline)) int tail2(int n, long a, long b, long c, long d, long e, long f, long g) { if (!n) return a + b + g; __attribute__((musttail)) return tail2(n - 1, a + 1, b, c, d, e, f, g + 1); }
__attribute__((noinline)) void *ret(void) { return __builtin_extract_return_addr(__builtin_return_address(0)); } __attribute__((noinline)) int al(int n) { char *p = alloca(n); memset(p, 1, n); int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; }
__attribute__((noinline)) __int128 v128(int n, ...) { va_list a; va_start(a, n); __int128 r = 0; long double l = 0; while (n--) { r += va_arg(a, __int128); l += va_arg(a, long double); } va_end(a); return r + (int)l; }
_Complex long double cl(_Complex long double a) { return a * a; } struct e {}; struct u { union { double d; long l; } x; char c; }; __attribute__((noinline)) struct u us(struct u a, struct e z) { a.c++; a.x.d *= 2; return a; }
__attribute__((noinline)) int ov(int a, int b) { int r; if (__builtin_add_overflow(a, b, &r)) return -1; unsigned char c; if (__builtin_mul_overflow(a, b, &c)) return -2; return c; }
int main(void) { int a[100]; for (int i = 0; i < 100; i++) a[i] = i; printf("%d %d\n", tc(a, 100), __builtin_cpu_supports("sse2") ? dflt() : av());
 printf("%d %d %d %lld\n", tail2(10000000, 1, 2, 3, 4, 5, 6, 7), ret() != 0, al(3000), (long long)v128(2, (__int128)5, 1.5L, (__int128)6, 2.5L)); _Complex long double c = cl(3.0L + 1.0iL); struct u u = {{1.5}, 'a'}; u = us(u, (struct e){}); printf("%Lf %Lf %f %c %d %d %d\n", __real__ c, __imag__ c, u.x.d, u.c, ov(2147483647, 1), ov(100, 100), ov(10, 10)); return 0; }
