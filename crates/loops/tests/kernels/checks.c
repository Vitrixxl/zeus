// Loops with range checks, as a safe language makes them: failure must happen at the same iteration, after the same writes.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>
static jmp_buf out;
static int failed_at = -1;
__attribute__((noinline, cold, noreturn)) static void fail(size_t i, size_t n) { failed_at = (int)(i * 1000 + n); longjmp(out, 1); }
typedef struct { int *p; size_t n; } S;
__attribute__((noinline)) long sum(S a, size_t n) { long s = 0; for (size_t i = 0; i < n; i++) { if (i >= a.n) fail(i, a.n); s += a.p[i]; } return s; }
__attribute__((noinline)) void add(S d, S a, S b, size_t n) {
  for (size_t i = 0; i < n; i++) { if (i >= a.n) fail(i, a.n); if (i >= b.n) fail(i, b.n + 100); if (i >= d.n) fail(i, d.n + 200); d.p[i] = a.p[i] + b.p[i]; }
}
__attribute__((noinline)) int find(S a, size_t n, int x) { for (size_t i = 0; i < n; i++) { if (i >= a.n) fail(i, a.n); if (a.p[i] == x) return (int)i; } return -1; }
__attribute__((noinline)) void down(S a, int n) { for (int i = n - 1; i >= 0; i--) { if ((size_t)i >= a.n) fail((size_t)i, a.n); a.p[i] ^= i; } }
__attribute__((noinline)) void step(S a, unsigned n) { for (unsigned i = 0; i < n; i += 3) { if (i >= a.n) fail(i, a.n); a.p[i] += 7; } }
__attribute__((noinline)) int calls(S a, size_t n, int (*f)(int)) { int t = 0; for (size_t i = 1; i <= n; i++) { if (i >= a.n) fail(i, a.n); t += f(a.p[i]); if (t > 5000) break; } return t; }
static int twice(int x) { return 2 * x; }
static int d[64], a[64], b[64];
static void reset(void) { for (int i = 0; i < 64; i++) { a[i] = i * 3 + 1; b[i] = 100 - i; d[i] = 0; } failed_at = -1; }
static unsigned hash(void) { unsigned h = 0; for (int i = 0; i < 64; i++) h = h * 31 + (unsigned)(d[i] + 7 * a[i]); return h; }
#define TRY(name, e) do { volatile long r = -999; reset(); if (!setjmp(out)) r = (long)(e); printf(name " %d %d: %ld fail %d hash %u\n", (int)n, (int)m, r, failed_at, hash()); } while (0)
int main(void) {
  for (volatile int vn = 0; vn < 20; vn += 1 + (vn > 4) * 3) for (volatile int vm = 0; vm < 22; vm += 1 + (vm > 3) * 4) {
    size_t n = (size_t)vn, m = (size_t)vm;
    S A = {a, m}, B = {b, m + 1}, D = {d, 13};
    TRY("sum", sum(A, n)); TRY("add", (add(D, A, B, n), 0)); TRY("find", find(A, n, 22)); TRY("down", (down(A, (int)n), 0));
    TRY("step", (step(A, (unsigned)n), 0)); TRY("calls", calls(A, n, twice));
  }
  S A = {a, 64}; size_t n = 64, m = 64;
  TRY("sum", sum(A, n)); TRY("find", find(A, n, 1000)); TRY("calls", calls(A, 63, twice)); TRY("down", (down(A, -5), 0)); TRY("step", (step(A, 64), 0));
  return 0;
}
