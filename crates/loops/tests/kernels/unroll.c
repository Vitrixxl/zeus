// Short and odd loops: exact counts, early ways out, first iterations that are special, nested short loops.
#include <stdio.h>
#define N __attribute__((noinline))
static int g[64]; static double x[64], y[64]; static volatile int sink;
N int three(int *p) { int s = 1; for (int i = 0; i < 3; i++) s = s * p[i] + i; return s; }
N int stop(int *p, int k) { int i; for (i = 0; i < 6; i++) { if (p[i] == k) break; sink = i; } return i * 10 + (i < 6 ? p[i] : -1); }
N void mat(double *a, double *b, double *c) { for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) { double t = 0; for (int k = 0; k < 4; k++) t += a[i * 4 + k] * b[k * 4 + j]; c[i * 4 + j] = t; } }
N int prev(int *p, int n) { int last = -7, s = 0; for (int i = 0; i < n; i++) { s = s * 3 + p[i] - last; last = 5; } return s; }
N int chain(int *p, int n) { int a = 1, b = 2, s = 0; for (int i = 0; i < n; i++) { s = s * 3 + p[i] * a; a = b; b = 9; } return s; }
N int first(int *p, int n) { int s = 0; for (int i = 0; i < n; i++) { if (i == 0) s += 100; else s -= p[i - 1]; if (i < 2) sink = i; s ^= p[i]; } return s; }
N void scale(double *a, const double *b, int n) { for (int i = 0; i < n; i++) a[i] = b[i] * 3.0 + 1.0; }
N void stride(int *a, int n, int k) { for (int i = 0; i < n; i++) a[i * k] ^= i; }
N int until(const int *p, int n, int v) { for (int i = 0; i < n; i++) if (p[i] == v) return i; return -1; }
N unsigned mix(const int *p, int n) { unsigned h = 7; for (int i = 0; i < n; i++) h ^= (unsigned)p[i] << (i & 7); return h; }
N int down(int n) { int s = 0; for (int i = n; i > 0; i -= 2) { s += i & 5; g[i & 63] += s; } return s; }
N int geo(void) { int s = 0; for (int i = 1; i < 300; i *= 3) s = s * 7 + i; return s; }
N int tri(int *p) { int s = 0; for (int i = 0; i < 4; i++) for (int j = i; j < 4; j++) s = s * 5 + p[i * 4 + j]; return s; }
N int once(int *p) { int s = 0; do { s += p[0]; } while (0); for (int i = 5; i < 6; i++) s += p[i]; return s; }
static unsigned h(void) { unsigned r = 0; for (int i = 0; i < 64; i++) r = r * 31 + (unsigned)g[i] + (unsigned)(int)(x[i] * 8); return r; }
int main(void) {
  for (int i = 0; i < 64; i++) { g[i] = (i * 37) % 11 - 3; x[i] = i * 0.5; y[i] = 40 - i; }
  printf("%d %d %d %d %d %d\n", three(g), stop(g, g[4]), stop(g, 99), geo(), tri(g), once(g));
  double m[16]; mat(x, y, m); for (int i = 0; i < 16; i++) printf("%g ", m[i]); puts("");
  for (int n = -1; n < 40; n++) {
    printf("%d: %d %d %d %d %u %d", n, prev(g, n), chain(g, n), first(g, n), until(g, n, 5), mix(g, n), down(n));
    scale(x, y, n); stride(g, n < 13 ? n : 13, 4); printf(" %u\n", h());
  }
  return 0;
}
