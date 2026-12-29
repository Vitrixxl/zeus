#include <stdatomic.h>
#include <stdarg.h>
#include <string.h>
typedef int v4 __attribute__((vector_size(16)));
__thread int tl; int common_[4]; extern int weak_ __attribute__((weak));
static void *tab[2]; struct S { char a; long b[3]; struct { short c; double d; } e; } s = {1, {2, 3}, {4, 5.5}};
const char *const names[] = {"a", "bc", "def"}; long *p = &s.b[2]; int (*fp)(const char *, ...) = 0;
int al(int x) { return x + 1; } int al2(int) __attribute__((alias("al")));
__attribute__((constructor)) static void init(void) { tl = 3; }
v4 vec(v4 a, v4 b) { return __builtin_shufflevector(a * b, a, 0, 5, 2, 7) + (v4){1, 2, 3, 4}; }
int sw(long x) { switch (x) { case 1: return 5; case -7: return 6; case 1000000000000: return 7; default: return al2(x); } }
int va(int n, ...) { va_list l; va_start(l, n); int t = 0; while (n--) t += va_arg(l, int); va_end(l); return t; }
int at(_Atomic int *a, int *b) { atomic_fetch_add(a, 2); return atomic_compare_exchange_strong(a, b, 7) + atomic_load(a); }
int go(int i) { static void *l[] = {&&a, &&b}; tab[0] = &&b; goto *l[i]; a: return 1; b: return 2; }
unsigned as(unsigned x) { __asm__ volatile("bswap %0" : "+r"(x) : : "cc"); return x; }
struct S by(struct S x, int n) { char buf[n]; memset(buf, 0, n); memcpy(&x, buf, n); x.e.d += (double)(long double)n; return x; }
double fl(double x, float y) { return x > y ? __builtin_sqrt(x) : -x / y + (int)x; }
__int128 wide(__int128 a, unsigned char c) { return a * c - ((__int128)5 << 70); }
