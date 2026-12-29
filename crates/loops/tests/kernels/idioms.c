// Fills, copies and bit counts, near and overlapping, up and down, with every small length.
#include <stdio.h>
#include <string.h>
#define N __attribute__((noinline))
static unsigned char m[400];
static unsigned h(void) { unsigned x = 0; for (int i = 0; i < 400; i++) x = x * 31 + m[i]; return x; }
static void init(void) { for (int i = 0; i < 400; i++) m[i] = (unsigned char)(i * 7 + 3); }
N void fill(unsigned char *p, int n, unsigned char c) { for (int i = 0; i < n; i++) p[i] = c; }
N void zero(int *p, int n) { for (int i = 0; i < n; i++) p[i] = 0; }
N void ones_down(short *p, int n) { for (int i = n - 1; i >= 0; i--) p[i] = -1; }
N void every_other(int *p, int n) { for (int i = 0; i < n; i++) p[2 * i] = 0; }
typedef struct { int a; short b, c; char d[8]; } T;
N void fields(T *p, int n) { for (int i = 0; i < n; i++) { p[i].a = 0; p[i].c = 0; p[i].b = 0; memset(p[i].d, 0, 8); } }
N void some_fields(T *p, int n) { for (int i = 0; i < n; i++) { p[i].a = 0; p[i].c = 0; } }
N void copy(int *restrict a, const int *restrict b, int n) { for (int i = 0; i < n; i++) a[i] = b[i]; }
N void copy_may(char *a, const char *b, int n) { while (n-- > 0) *a++ = *b++; }
N void shift_left(char *a, int n) { for (int i = 0; i < n; i++) a[i] = a[i + 3]; }
N void smear(char *a, int n) { for (int i = 0; i < n; i++) a[i + 3] = a[i]; }
N void shift_right(char *a, int n) { for (int i = n - 1; i >= 0; i--) a[i + 3] = a[i]; }
N int copy_sum(int *restrict a, const int *restrict b, int n) { int s = 0; for (int i = 0; i < n; i++) { a[i] = b[i]; s += b[i]; } return s; }
N int pop(unsigned x) { int n = 0; while (x) { n++; x &= x - 1; } return n; }
N int pop64(unsigned long x) { int n = 5; for (; x; x = (x - 1) & x) n += 3; return n; }
N int len(unsigned x) { int n = 0; while (x >>= 1) n++; return n; }
N int len2(unsigned long x) { int n = 0; do { n++; x >>= 1; } while (x); return n; }
N int each_bit(unsigned x) { int t = 0; while (x) { t = t * 3 + __builtin_ctz(x); x &= x - 1; } return t; }
int main(void) {
  for (int n = -1; n < 24; n++) {
    init(); fill(m + 5, n, 9); printf("%d fill %u", n, h());
    init(); zero((int *)(void *)(m + 8), n); printf(" zero %u", h());
    init(); ones_down((short *)(void *)(m + 8), n); printf(" down %u", h());
    init(); every_other((int *)(void *)(m + 8), n); printf(" other %u", h());
    init(); fields((T *)(void *)(m + 8), n < 20 ? n : 20); printf(" fields %u", h());
    init(); some_fields((T *)(void *)(m + 8), n < 20 ? n : 20); printf(" some %u", h());
    init(); copy((int *)(void *)m, (int *)(void *)(m + 200), n); printf(" copy %u", h());
    for (int d = -5; d < 6; d++) { init(); copy_may((char *)m + 50, (char *)m + 50 + d, n); printf(" may %u", h()); }
    init(); shift_left((char *)m, n); printf(" left %u", h());
    init(); smear((char *)m, n); printf(" smear %u", h());
    init(); shift_right((char *)m, n); printf(" right %u", h());
    init(); printf(" sum %d", copy_sum((int *)(void *)m, (int *)(void *)(m + 200), n)); printf(" %u\n", h());
  }
  unsigned long x = 0;
  for (int i = 0; i < 40; i++) { printf("%d %d %d %d %d\n", pop((unsigned)x), pop64(x), len((unsigned)x), len2(x), each_bit((unsigned)x)); x = x * 6364136223846793005ul + (i < 3 ? (unsigned long)i : 1442695040888963407ul); }
  return 0;
}
