// Functions called with a stack that is not aligned (force_align_arg_pointer): locals of 16 and 32 bytes, arguments on the stack, va_list, alloca, saved registers,
// a tail call, an exception that goes through. Each function gives the same number at each alignment.
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <initializer_list>
#include <cstdlib>
#include <cstring>
#include <alloca.h>
#define A __attribute__((force_align_arg_pointer, noinline))
#define KEEP(p) __asm__ volatile("" : : "r"(p) : "memory")
static long bad;
static void check(const void *p, int n) { bad |= (uintptr_t)p & (n - 1); }
__attribute__((noinline)) int plain(long x) { _Alignas(16) char b[16]; KEEP(b); check(b, 16); return (int)x; }
extern "C" {
A long small(long a, long b, long c, long d, long e, long f, long g, long h) { _Alignas(16) char x[16]; memset(x, 1, 16); KEEP(x); check(x, 16); plain(a); return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h - 204; }
A long wide(long a, long b, long c, long d, long e, long f, long g, long h) { _Alignas(32) char x[40]; _Alignas(64) char y[3]; KEEP(x); KEEP(y); check(x, 32); check(y, 64); return small(a, b, c, d, e, f, g, h); }
A long moving(long n, long b, long c, long d, long e, long f, long g, long h) { char *p = (char *)alloca(n * 10 + 3); _Alignas(16) long y[2] = {b, c}; memset(p, 2, n * 10 + 3); KEEP(p); KEEP(y); check(p, 16); check(y, 16); long s = plain(n); for (int i = 0; i < 3; i++) { char *q = (char *)alloca(17); KEEP(q); check(q, 16); s += q != p; } return s + y[0] + y[1] + d + e + f + g + h - 39; }
A long many(long n, ...) { va_list v; va_start(v, n); double d = 0; long s = 0; for (long i = 0; i < n + 6; i++) s += va_arg(v, long); _Alignas(16) char x[16]; KEEP(x); check(x, 16); va_end(v); return s + (long)d; }
A long regs(long a, long b, long c, long d, long e, long f, long g, long h) { long x[6] = {a, b, c, d, e, f}, s = 0; for (int i = 0; i < 6; i++) { long y = x[i] * 3; plain(y); s += y + x[5 - i] * plain(i); } return s + g + h - 63 - 35 - 15; }
A long tail(long a, long b, long c, long d, long e, long f, long g, long h) { _Alignas(16) char x[16]; KEEP(x); check(x, 16); return small(a, b, c, d, e, f, g, h); }
A long thrower(long a, long, long, long, long, long, long, long) { _Alignas(16) char x[16]; KEEP(x); check(x, 16); if (a) throw (int)a; return 0; }
A long through(long a, long b, long c, long d, long e, long f, long g, long h) { long r = 0; _Alignas(16) long x[2] = {g, h}; KEEP(x); try { r = thrower(a, b, c, d, e, f, g, h); } catch (int v) { r = v - 1 + x[0] - 7 + x[1] - 8 + b - 2; } check(x, 16); return r; }
A long none(long a, long b, long c, long d, long e, long f, long g, long h) { return a + b + c + d + e + f + g + h - 36; }
}
// call.s: f(1, 2, ..., 8) with rsp `off` bytes under a multiple of 16; w: what the saved registers hold, before and after.
extern "C" long call_at(void *f, long off, long *w);
int main() {
  struct { const char *name; void *f; } t[] = {{"small", (void *)small}, {"wide", (void *)wide}, {"moving", (void *)moving}, {"many", (void *)many}, {"regs", (void *)regs}, {"tail", (void *)tail}, {"through", (void *)through}, {"none", (void *)none}};
  for (auto &x : t)
    for (long off : {0, 8, 1, 4, 15}) {
      long w[5] = {11, 12, 13, 14, 15}, r = call_at(x.f, off, w);
      if (x.f == (void *)many) r += off < 0;
      long lost = 0;
      for (int i = 0; i < 5; i++) lost |= w[i] ^ (11 + i);
      if (bad | lost) printf("%s at %ld: misaligned %ld, registers lost %ld\n", x.name, off, bad, lost);
      printf("%s %ld\n", x.name, r);
      bad = 0;
    }
  return 0;
}
