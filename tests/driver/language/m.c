#include <stdio.h>
#include <stdarg.h>
#include <complex.h>
#include <stdatomic.h>
#include <string.h>
static int interp(const char *c) { static const void *t[] = { &&inc, &&dbl, &&end }; int a = 1; goto *t[(int)*c++]; inc: a++; goto *t[(int)*c++]; dbl: a *= 2; goto *t[(int)*c++]; end: return a; }
static long vs(int n, ...) { va_list a, b; va_start(a, n); va_copy(b, a); long s = 0; for (int i = 0; i < n; i++) s += i & 1 ? (long)va_arg(a, double) : va_arg(a, int); for (int i = 0; i < 1; i++) s += va_arg(b, int); va_end(a); va_end(b); return s; }
struct big { long a[5]; }; struct mix { double d; int i; }; struct fl { float a, b, c; };
static struct big mb(int x) { struct big b = {{x, x + 1, x + 2, x + 3, x + 4}}; return b; }
__attribute__((noinline)) struct mix mm(struct mix m, struct fl f, struct big b) { m.d += f.a + f.c; m.i += b.a[4]; return m; }
__attribute__((noinline)) int vla(int n) { int a[n][n]; for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) a[i][j] = i * j; int s = 0; for (int i = 0; i < n; i++) s += a[i][n - 1]; return s; }
typedef int v4 __attribute__((vector_size(16))); typedef float v8f __attribute__((vector_size(32)));
__attribute__((noinline)) v8f v8(v8f a, v8f b) { return a * b + a; }
__int128 big; _Atomic long al; atomic_flag fl;
struct bf { unsigned a : 3; int b : 5; unsigned long long c : 40; } __attribute__((packed));
int nested(int n) { int r = 0; switch (n) { case 1 ... 5: r = 1; break; case -3: r = 2; break; default: r = 3; } return r; }
int main(void) { char p[] = {0, 1, 1, 0, 2}; printf("%d %ld\n", interp(p), vs(4, 1, 2.0, 3, 4.0)); struct mix m = {1.5, 2}; struct fl f = {1, 2, 3}; m = mm(m, f, mb(3)); printf("%.1f %d %d\n", m.d, m.i, vla(9));
 double complex z = 1 + 2 * I; z = z * z / (2 - I); printf("%.3f %.3f %.3f\n", creal(z), cimag(z), cabs(z)); v4 v = {1, 2, 3, 4}; v = v * v + 1; printf("%d %d\n", v[0], v[3]); v8f a = {1, 2, 3, 4, 5, 6, 7, 8}; a = v8(a, a); printf("%.0f %.0f\n", a[0], a[7]);
 big = (__int128)1 << 100; big /= 3; printf("%llx %llx\n", (unsigned long long)(big >> 64), (unsigned long long)big); atomic_fetch_add(&al, 5); long e = 5; printf("%d %ld\n", atomic_compare_exchange_strong(&al, &e, 9), al);
 struct bf b = {5, -3, 0x123456789aull}; b.b--; b.c += 1; printf("%d %d %llx %d\n", b.a, b.b, (unsigned long long)b.c, (int)sizeof b); long double x = 1.0L / 3; printf("%.18Lf %d %d %d\n", x * x, nested(3), nested(-3), nested(9)); _Float16 h = 1.5f; h = h * h; printf("%f\n", (double)h); __float128 q = 2; q = q / 3; printf("%.6f\n", (double)q); printf("%d %d\n", atomic_flag_test_and_set(&fl), atomic_flag_test_and_set(&fl)); return 0; }
