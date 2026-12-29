// Values that cross iterations through memory: distances of one and more, other stores in between, overlapping sizes, conditions.
#include <stdio.h>
#include <string.h>
#define N __attribute__((noinline))
static int a[80], b[80]; static double x[80];
N void sums(int *p, int n) { for (int i = 1; i < n; i++) p[i] += p[i - 1]; }
N void sums_down(int *p, int n) { for (int i = n - 2; i >= 0; i--) p[i] = p[i] * 3 + p[i + 1]; }
N void fib(int *p, int n) { for (int i = 2; i < n; i++) p[i] = p[i - 1] + p[i - 2]; }
N void between(int *p, int n) { for (int i = 1; i < n; i++) { p[i] = p[i - 1] + 1; p[i - 1] = 5; } }
N void before(int *p, int n) { for (int i = 1; i < n; i++) { p[i - 1] = i; p[i] = p[i - 1] * 2; } }
N void twice(int *p, int n) { for (int i = 1; i < n; i++) { int t = p[i - 1]; p[i] = t + 1; p[i] = t + i; } }
N void maybe(int *p, int *q, int n) { for (int i = 1; i < n; i++) { p[i] = p[i - 1] + 1; q[i] = 7; } }
N void cond(int *p, int n) { for (int i = 1; i < n; i++) if (p[i] & 1) p[i] = p[i - 1] + 1; }
N void bytes(char *p, int n) { for (int i = 1; i < n; i++) { p[4 * i] = (char)(p[4 * i - 4] + 1); p[4 * i - 3] = 2; *(short *)(void *)(p + 4 * i + 2) = 3; } }
N void wide(char *p, int n) { for (int i = 1; i < n; i++) { *(int *)(void *)(p + 4 * i) = *(int *)(void *)(p + 4 * i - 4) + 1; p[4 * i + 1] = 9; } }
N void smooth(double *p, int n) { for (int i = 1; i < n - 1; i++) p[i] = (p[i - 1] + p[i] + p[i + 1]) / 3; }
N int leave(int *p, int n) { int i; for (i = 1; i < n; i++) { if (p[i] == 13) break; p[i] = p[i - 1] ^ i; } return i; }
static void show(const char *s, int n) { unsigned h = 0; for (int i = 0; i < 80; i++) h = h * 31 + (unsigned)a[i] * 7 + (unsigned)b[i] + (unsigned)(int)(x[i] * 100); printf("%s %d: %u\n", s, n, h); for (int i = 0; i < 80; i++) { a[i] = (i * 31) % 17 - 4; b[i] = i; x[i] = (i * 7) % 5; } }
#define T(e) do { e; show(#e, n); } while (0)
int main(void) {
  show("start", 0);
  for (int n = -1; n < 20; n++) {
    T(sums(a, n)); T(sums_down(a, n)); T(fib(a, n)); T(between(a, n)); T(before(a, n)); T(twice(a, n)); T(maybe(a, b, n)); T(maybe(a, a, n));
    T(maybe(a, a - (n > 3), n)); T(cond(a, n)); T(bytes((char *)a, n)); T(wide((char *)a, n)); T(smooth(x, n)); printf("%d ", leave(a, n)); show("leave", n);
  }
  return 0;
}
