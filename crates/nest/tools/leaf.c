// Innermost loops of every shape. Each kernel is run on sizes around every vector width, on data that depends on a seed; the
// results are hashed bit by bit, or timed.
#define _GNU_SOURCE
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/mman.h>
#include "cycles.h"
#define K __attribute__((noinline))
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef uint64_t u64;
typedef int8_t i8; typedef int16_t i16; typedef int32_t i32; typedef int64_t i64;

K void saxpy(float *y, const float *x, float a, int n) { for (int i = 0; i < n; i++) y[i] += a * x[i]; }
K void triad(double *restrict a, const double *restrict b, const double *restrict c, double s, long n) { for (long i = 0; i < n; i++) a[i] = b[i] + s * c[i]; }
K i32 sum32(const i32 *a, int n) { i32 s = 0; for (int i = 0; i < n; i++) s += a[i]; return s; }
K i64 sum32to64(const i32 *a, unsigned n) { i64 s = 0; for (unsigned i = 0; i < n; i++) s += a[i]; return s; }
K u32 sum8(const u8 *a, size_t n) { u32 s = 0; for (size_t i = 0; i < n; i++) s += a[i]; return s; }
K i32 dot16(const i16 *a, const i16 *b, int n) { i32 s = 7; for (int i = 0; i < n; i++) s += a[i] * b[i]; return s; }
K i32 max32(const i32 *a, int n) { i32 m = -2147483647; for (int i = 0; i < n; i++) if (a[i] > m) m = a[i]; return m; }
K u8 min8(const u8 *a, int n) { u8 m = 255; for (int i = 0; i < n; i++) m = a[i] < m ? a[i] : m; return m; }
K i32 count_if(const i32 *a, i32 k, int n) { i32 c = 0; for (int i = 0; i < n; i++) if (a[i] == k) c++; return c; }
K i32 sum_if(const i32 *a, const i32 *b, int n) { i32 c = 0; for (int i = 0; i < n; i++) if (a[i] > 0) c += b[i]; return c; }
K void clampf(float *a, float lo, float hi, int n) { for (int i = 0; i < n; i++) { float x = a[i]; a[i] = x < lo ? lo : x > hi ? hi : x; } }
K void cond_store(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) if (b[i] > 3) a[i] = b[i] * 2; }
K void both(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) if (b[i] & 1) a[i] = b[i] + 5; else a[i] = -b[i]; }
K void widen(i32 *a, const u8 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[i] * 3 + 1; }
K void narrow(u8 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) a[i] = (u8)(b[i] >> 3); }
K void reverse(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[n - 1 - i]; }
K void down(float *a, const float *b, int n) { for (int i = n - 1; i >= 0; i--) a[i] = b[i] * 2.0f; }
K void deinter(float *re, float *im, const float *c, int n) { for (int i = 0; i < n; i++) { re[i] = c[2 * i]; im[i] = c[2 * i + 1]; } }
K void inter(float *c, const float *re, const float *im, int n) { for (int i = 0; i < n; i++) { c[2 * i] = re[i]; c[2 * i + 1] = im[i]; } }
K void gray(u8 *g, const u8 *rgb, int n) { for (int i = 0; i < n; i++) g[i] = (rgb[3 * i] * 77 + rgb[3 * i + 1] * 150 + rgb[3 * i + 2] * 29) >> 8; }
K void rgba(u8 *p, int n) { for (int i = 0; i < n; i++) { u8 t = p[4 * i]; p[4 * i] = p[4 * i + 2]; p[4 * i + 2] = t; p[4 * i + 3] = 255; p[4 * i + 1] ^= 1; } }
typedef struct { float x, y, z; } V3;
K void soa(V3 *p, const V3 *v, float dt, int n) { for (int i = 0; i < n; i++) { p[i].x += v[i].x * dt; p[i].y += v[i].y * dt; p[i].z += v[i].z * dt; } }
K float len2(const V3 *p, float *out, int n) { for (int i = 0; i < n; i++) out[i] = p[i].x * p[i].x + p[i].y * p[i].y + p[i].z * p[i].z; return out[0]; }
K void stencil(float *a, const float *b, int n) { for (int i = 1; i < n - 1; i++) a[i] = 0.25f * b[i - 1] + 0.5f * b[i] + 0.25f * b[i + 1]; }
K void shift3(i32 *a, int n) { for (int i = 3; i < n; i++) a[i] = a[i - 3] + 1; }
K void shift16(i32 *a, int n) { for (int i = 16; i < n; i++) a[i] = a[i - 16] + a[i]; }
K void ahead(i32 *a, int n) { for (int i = 0; i + 1 < n; i++) a[i] = a[i + 1] * 3; }
K void iota(i32 *a, int n) { for (int i = 0; i < n; i++) a[i] = i * i + 3; }
K void mixiv(float *a, int n) { for (int i = 0; i < n; i++) a[i] = (float)i * 0.5f; }
K void lookup(i32 *a, const i32 *t, const u8 *ix, int n) { for (int i = 0; i < n; i++) a[i] = t[ix[i]] + 1; }
K void histo(u32 *h, const u8 *a, int n) { for (int i = 0; i < n; i++) h[a[i]]++; }
K void stride5(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[5 * i] * b[i]; }
K u32 xorsum(const u32 *a, const u32 *b, int n) { u32 s = 0; for (int i = 0; i < n; i++) s ^= a[i] + (b[i] >> 2); return s; }
K i32 last(const i32 *a, i32 *b, int n) { i32 x = 0; for (int i = 0; i < n; i++) { x = a[i] * 2; b[i] = x; } return x; }
K int ivout(i32 *a, int n) { int i; for (i = 0; i < n; i++) a[i] = 5; return i; }
K void divs(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[i] / 7; }
K void udivs(u16 *a, const u16 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[i] / 10; }
K void roots(double *a, const double *b, int n) { for (int i = 0; i < n; i++) a[i] = sqrt(b[i]) / (1.0 + b[i]); }
K void toint(i32 *a, const float *b, int n) { for (int i = 0; i < n; i++) a[i] = (i32)b[i]; }
K void todbl(double *a, const i32 *b, int n) { for (int i = 0; i < n; i++) a[i] = b[i] * 0.1; }
K void mul64(u64 *a, const u64 *b, int n) { for (int i = 0; i < n; i++) a[i] = a[i] * b[i] + 1; }
K void avg(u8 *a, const u8 *b, const u8 *c, int n) { for (int i = 0; i < n; i++) a[i] = (b[i] + c[i] + 1) >> 1; }
K void addsat(i16 *a, const i16 *b, int n) { for (int i = 0; i < n; i++) { int x = a[i] + b[i]; a[i] = x > 32767 ? 32767 : x < -32768 ? -32768 : x; } }
K void every4(i32 *a, int n) { for (int i = 0; i < n; i += 4) a[i] += 9; }
K void uneq(i32 *a, i32 *e) { for (; a != e; a++) *a = *a * 5 + 1; }
K void step3ne(i32 *a, int n) { for (int i = 0; i != 3 * n; i += 3) a[i] ^= 77; }
K void le(i32 *a, int n) { for (int i = 1; i <= n; i++) a[i] = a[i] - 4; }
K float fsum(const float *a, int n) { float s = 0; for (int i = 0; i < n; i++) s += a[i]; return s; }
K void abs32(i32 *a, int n) { for (int i = 0; i < n; i++) a[i] = abs(a[i]); }
K void selptr(i32 **p, i32 *a, i32 *b, const u8 *c, int n) { for (int i = 0; i < n; i++) p[i] = c[i] ? a : b; }
K i32 dotmask(const i32 *a, const u8 *m, int n) { i32 s = 0; for (int i = 0; i < n; i++) s += m[i] ? a[i] : 0; return s; }
K i64 sumsq(const i32 *a, int n) { i64 s = 0; for (int i = 0; i < n; i++) s += (i64)a[i] * a[i]; return s; }
K void nested(i32 *a, const i32 *b, int n) { for (int i = 0; i < n; i++) { i32 v = b[i]; if (v > 0) { if (v > 10) v -= 10; else v += 3; } a[i] = v; } }
K void inval(float *a, const float *s, int n) { for (int i = 0; i < n; i++) a[i] = a[i] * *s; }
K int fmaxi(const i32 *a, const i32 *b, int n) { int m = 0; for (int i = 0; i < n; i++) { int d = a[i] - b[i]; if (d < 0) d = -d; if (d > m) m = d; } return m; }
K float before1(float *a, const float *b, int n) { float x = 9; for (int i = 0; i < n; i++) { a[i] = b[i] + x; x = b[i]; } return x; }
K float before2(float *restrict a, const float *restrict b, int n) { float x = 9, y = 8; for (int i = 0; i < n; i++) { a[i] = (b[i] + x + y) * .333f; y = x; x = b[i]; } return x * 3 + y; }
K void before3(i32 *restrict a, const i32 *restrict b, const i32 *restrict c, int n) { i32 s, t = 0; for (int i = 0; i < n; i++) { s = b[i] * c[i]; a[i] = s + t; t = s; } }
K void before4(i32 *restrict a, const i32 *restrict b, int n) { i32 x = 1; for (int i = 0; i < n; i++) { a[i] = x; x = b[i] ^ 7; } }
K void before5(i32 *a, i32 *b, int n) { i32 x = 1; for (int i = 0; i < n; i++) { a[i] = x; x = b[i] + 1; } }
K int last_index(const i32 *a, i32 k, int n) { int j = -7; for (int i = 0; i < n; i++) if (a[i] == k) j = i; return j; }
K long last_index64(const double *a, long n) { long j = 42; for (long i = 0; i < n; i++) if (a[i] > 100) j = i + 1; return j; }
K void step2(i32 *a, const i32 *b, int n) { for (int i = 0; i + 1 < n; i += 2) { a[i] = b[i] + 1; a[i + 1] = b[i + 1] * 3; } }
K u32 sad(const u8 *a, const u8 *b, int n) { u32 s = 3; for (int i = 0; i < n; i++) s += abs(a[i] - b[i]); return s; }
K i64 sum8to64(const u8 *a, long n) { i64 s = -9; for (long i = 0; i < n; i++) s += a[i]; return s; }
K i32 dot8(const u8 *a, const int8_t *b, int n) { i32 s = 0; for (int i = 0; i < n; i++) s += a[i] * b[i]; return s; }
K i32 weigh(const i16 *a, int n) { i32 s = 1; for (int i = 0; i < n; i++) s += a[i] * 300; return s; }
K i32 sum16(const i16 *a, int n) { i32 s = 1; for (int i = 0; i < n; i++) s += a[i]; return s; }
K size_t my_strlen(const char *s) { size_t n = 0; while (s[n]) n++; return n; }
K const char *my_strchr(const char *s, char c) { while (*s && *s != c) s++; return s; }
K long find8(const u8 *a, u8 k, long n) { for (long i = 0; i < n; i++) if (a[i] == k) return i; return -1; }
K int find32(const i32 *a, i32 k, int n) { for (int i = 0; i < n; i++) if (a[i] == k) return i; return n; }
K int findf(const float *a, float k, int n) { int i; for (i = 0; i < n && a[i] <= k; i++); return i; }
K const char *skip(const char *s) { while (*s == ' ' || *s == '\t' || (*s >= 'a' && *s <= 'z')) s++; return s; }
K const u16 *find16(const u16 *a, const u16 *e, u16 k) { for (; a != e; a++) if (*a == k) break; return a; }
static struct { i32 a[2048], pad[3], b[2048], c[2048]; } G;
K int findg(i32 k) { for (int i = 0; i < 2000; i++) if (G.b[i] == k) return i; return -5; }
K int findg2(void) { for (int i = 0; i < 2000; i++) if (G.b[i] > G.c[i] + 30) return i; return -5; }
K void known1(void) { for (int i = 0; i < 1000; i++) G.a[2 * i] = G.b[i] * 3 + G.c[i]; }
K void known2(void) { for (int i = 1; i < 2000; i++) G.a[i] = G.a[0] + G.b[i]; }
K void known3(void) { for (int i = 0; i < 1000; i++) G.b[i] = G.b[2 * i + 7] + 1; }
K void known4(void) { for (int i = 0; i < 1000; i++) G.b[2 * i] = G.b[i] + 1; }
K void known5(void) { for (int i = 0; i < 900; i++) G.c[i + 900] = G.c[i] + G.b[2 * i]; }
#ifdef CHECK
#pragma clang fp reassociate(on)
#else
#pragma clang fp reassociate(on) contract(fast)
#endif
K float fdot(const float *a, const float *b, int n) { float s = 0; for (int i = 0; i < n; i++) s += a[i] * b[i]; return s; }
K double dsum(const double *a, int n) { double s = 1; for (int i = 0; i < n; i++) s += a[i]; return s; }
#pragma clang fp reassociate(off)

enum { MAX = 1 << 16 };
#define NOMIX
static u64 hash = 14695981039346656037ull;
static void mix(const void *p, size_t n) { const u8 *b = p; for (size_t i = 0; i < n; i++) hash = (hash ^ b[i]) * 1099511628211ull; }
static u32 seed;
static u32 rnd(void) { seed ^= seed << 13; seed ^= seed >> 17; return seed ^= seed << 5; }

typedef struct { i32 *a, *b; float *f, *g, *h; double *d, *e; u8 *p, *q; u32 *t; i32 **pp; } Data;
static Data D;
static int used = MAX + 64;
static void fill(void) {
  for (int i = 0; i < used; i++) {
    D.a[i] = (i32)(rnd() % 41) - 20; D.b[i] = (i32)(rnd() % 41) - 20;
    D.f[i] = (i32)(rnd() % 2001 - 1000) / 8.0f; D.g[i] = (i32)(rnd() % 2001 - 1000) / 16.0f; D.h[i] = rnd() % 100;
    D.d[i] = rnd() % 1000 / 7.0; D.e[i] = rnd() % 1000 / 3.0; D.p[i] = rnd(); D.q[i] = rnd() >> 7; 
  }
  memset(D.t, 0, 4096); memset(D.pp, 0, 8 * (MAX + 64));
}
// A string that ends right where the memory does.
static char *page;
static char *text(int n, int o, int q) {
  if (!page) { page = mmap(0, 1 << 20, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0); mprotect(page + (1 << 20) - 4096, 4096, PROT_NONE); }
  char *s = page + (1 << 20) - 4096 - n - 1 - o * 3; memset(s, 'a', n); s[n] = 0; memset(s + n + 1, o ? 'q' : 'z', o * 3); if (q && n > 5) s[n - n / 5] = 'q'; return s;
}
#define KERNELS \
  X(saxpy, saxpy(D.f + o, D.g, 1.5f, n)) X(triad, triad(D.d, D.e + o, D.d + used / 2, 0.3, n)) \
  X(sum32, r = sum32(D.a + o, n)) X(sum32to64, r = sum32to64(D.a, n)) X(sum8, r = sum8(D.p + o, n)) \
  X(dot16, r = dot16((i16 *)D.p, (i16 *)D.q + o, n)) X(max32, r = max32(D.a, n)) X(min8, r = min8(D.p + o, n)) \
  X(count_if, r = count_if(D.a, 3, n)) X(sum_if, r = sum_if(D.a, D.b, n)) X(clampf, clampf(D.f, -20, 30, n)) \
  X(cond_store, cond_store(D.a, D.b + o, n)) X(both, both(D.a, D.b, n)) X(widen, widen(D.a, D.p + o, n)) X(narrow, narrow(D.p + o, D.a, n)) \
  X(reverse, reverse(D.a, D.b, n)) X(down, down(D.f, D.g, n)) X(deinter, deinter(D.f, D.g, D.h, n / 2)) X(inter, inter(D.f, D.g, D.h, n / 2)) \
  X(gray, gray(D.p, D.q + o, n / 3)) X(rgba, rgba(D.p + o, n / 4)) X(soa, soa((V3 *)D.f, (V3 *)D.g, 0.1f, n / 3)) X(len2, len2((V3 *)D.f, D.g, n / 3)) \
  X(stencil, stencil(D.f, D.g, n)) X(shift3, shift3(D.a, n)) X(shift16, shift16(D.a, n)) X(ahead, ahead(D.a, n)) X(iota, iota(D.a, n)) \
  X(mixiv, mixiv(D.f, n)) X(lookup, lookup(D.a, D.b, D.p, n)) X(histo, histo(D.t, D.p, n)) X(stride5, stride5(D.a, D.b, n / 5)) \
  X(xorsum, r = xorsum((u32 *)D.a, (u32 *)D.b, n)) X(last, r = last(D.a, D.b, n)) X(ivout, r = ivout(D.a, n)) X(divs, divs(D.a, D.b, n)) \
  X(udivs, udivs((u16 *)D.p, (u16 *)D.q, n)) X(roots, roots(D.d, D.e, n)) X(toint, toint(D.a, D.f, n)) X(todbl, todbl(D.d, D.a, n)) \
  X(mul64, mul64((u64 *)D.d, (u64 *)D.e, n)) X(avg, avg(D.p, D.q, D.p + 1, n)) X(addsat, addsat((i16 *)D.p, (i16 *)D.q, n)) X(every4, every4(D.a, n)) \
  X(uneq, uneq(D.a, D.a + n)) X(step3ne, step3ne(D.a, n / 3)) X(le, le(D.a, n)) X(fsum, fr = fsum(D.f, n)) X(abs32, abs32(D.a, n)) \
  X(selptr, selptr(D.pp, 0, (i32 *)8, D.p, n)) X(dotmask, r = dotmask(D.a, D.p, n)) X(sumsq, r = sumsq(D.a, n)) X(nested, nested(D.a, D.b, n)) \
  X(inval, inval(D.f, D.g, n)) X(fmaxi, r = fmaxi(D.a, D.b, n)) X(fdot, fr = fdot(D.f, D.g, n)) X(dsum, fr = (float)dsum(D.d, n)) \
  X(before1, fr = before1(D.f, D.g, n)) X(before2, fr = before2(D.f, D.g, n)) X(before3, before3(D.a, D.b, (i32 *)D.t, n)) X(before4, before4(D.a, D.b, n)) \
  X(before5, before5(D.a, D.b, n)) X(before6, before5(D.a, D.a + 1, n)) X(before7, before5(D.a + 1, D.a, n)) X(before8, fr = before1(D.f + 1, D.f, n)) \
  X(last_index, r = last_index(D.a, 3 + 20 * o, n)) X(last_64, r = last_index64(D.d, n)) X(step2, step2(D.a, D.b, n)) \
  X(sad, r = sad(D.p, D.q + o, n)) X(sum8to64, r = sum8to64(D.p + o, n)) X(dot8, r = dot8(D.p, (int8_t *)D.q, n)) X(weigh, r = weigh((i16 *)D.p, n)) X(sum16, r = sum16((i16 *)D.p, n)) \
  X(strlen, r = my_strlen(text(n, o, 0))) X(strchr, r = my_strchr(text(n, o, 1), 'q') - page) X(find8, r = find8((u8 *)text(n, o, 1), 'q', n + o)) \
  X(find8none, r = find8((u8 *)text(n, o, 0), 'q', n)) X(find32, r = find32(D.a, 19 + o, n)) X(find32end, r = find32((i32 *)(text(4 * n + 3, 0, 0)), 19 + o, n)) \
  X(findf, r = findf(D.f, 100 + 10 * o, n)) X(skip, r = skip(text(n, o, 0)) - page) X(find16, r = find16((u16 *)text(2 * n + 1, 0, 0), (u16 *)text(2 * n + 1, 0, 0) + n, 'q' * 257) - (u16 *)page) \
  X(findg, (G.b[n] = 77 * o, r = findg(77), G.b[n] = 0)) X(findg2, (G.b[n] = 77 * o, r = findg2(), G.b[n] = 0)) \
  X(known1, (memcpy(&G, D.a, 8000), known1(), mix(&G, 8000))) X(known2, (memcpy(&G, D.a, 8000), known2(), mix(&G, 8000))) X(known3, (memcpy(G.b, D.a, 8000), known3(), mix(&G, sizeof G))) \
  X(known4, (memcpy(G.b, D.a, 8000), known4(), mix(&G, sizeof G))) X(known5, (memcpy(G.b, D.a, 8000), known5(), mix(&G, sizeof G))) \
  X(alias1, stencil(D.f + 1, D.f, n)) X(alias2, saxpy(D.f + 2, D.f, 1.5f, n)) X(alias3, inval(D.f, D.f + (n > 3 ? 3 : 0), n)) X(alias4, ahead(D.a + 3, n)) \
  X(alias5, widen(D.a, (u8 *)D.a + 5, n)) X(alias6, reverse(D.a, D.a + 7, n)) X(alias7, both(D.a + 9, D.a, n))

int main(int argc, char **argv) {
  void **v = (void **)&D;
  for (int i = 0; i < 11; i++) v[i] = aligned_alloc(64, 8 * (MAX + 64));
  if (argc > 1 && !strcmp(argv[1], "-t")) {
    int n = argc > 2 ? atoi(argv[2]) : 4096, o = 0;
    used = n * 5 + 64 < MAX ? n * 5 + 64 : MAX;
    seed = 12345; fill();
#define X(name, call) { double best = 1e9; for (int rep = 0; rep < 12; rep++) { fill(); i64 r = 0; double fr = 0; int m = 100000 / (n + 20) + 1; \
    double a = cycles(); for (int k = 0; k < m; k++) { call; __asm__ volatile("" : : "r"(r), "x"(fr) : "memory"); } double b = cycles(); \
    double t = (b - a) / m; if (t < best) best = t; } printf("%-10s %9.1f\n", #name, best); }
    KERNELS
#undef X
    return 0;
  }
  used = 2400;
  static const int sizes[] = { 0, 1, 2, 3, 4, 5, 7, 8, 9, 12, 15, 16, 17, 23, 31, 32, 33, 47, 48, 49, 63, 64, 65, 66, 95, 97, 127, 128, 129, 130, 191, 193, 255, 256, 257, 259, 300, 1000, 1023 };
#define X(name, call) { hash = 14695981039346656037ull; for (int s = 0; s < (int)(sizeof sizes / sizeof *sizes); s++) for (int o = 0; o < 3; o++) { \
    int n = sizes[s]; seed = 99 + n * 7 + o; fill(); i64 r = 0; double fr = 0; call; mix(&r, 8); mix(&fr, 8); \
    mix(D.a, 8 * 1100); mix(D.b, 4 * 1100); mix(D.f, 4 * 1100); mix(D.g, 4 * 1100); mix(D.d, 8 * 1100); mix(D.p, 1100); mix(D.t, 1024); mix(D.pp, 8800); } printf("%-10s %016llx\n", #name, (unsigned long long)hash); }
  KERNELS
  return 0;
}
