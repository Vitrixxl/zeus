// Straight-line code that hides vectors. Same harness as leaf.c.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "cycles.h"
#define K __attribute__((noinline))
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef uint64_t u64;
typedef int16_t i16; typedef int32_t i32; typedef int64_t i64;
typedef struct { float x, y, z, w; } V4;
typedef struct { double x, y, z, m, vx, vy, vz; } Body;

K void add4(V4 *r, const V4 *a, const V4 *b) { r->x = a->x + b->x; r->y = a->y + b->y; r->z = a->z + b->z; r->w = a->w + b->w; }
K void cmul(double *restrict r, const double *restrict a, const double *restrict b) { r[0] = a[0] * b[0] - a[1] * b[1]; r[1] = a[0] * b[1] + a[1] * b[0]; }
K void cmulf(float *restrict r, const float *restrict a, const float *restrict b) { for (int i = 0; i < 8; i += 2) { r[i] = a[i] * b[i] - a[i + 1] * b[i + 1]; r[i + 1] = a[i] * b[i + 1] + a[i + 1] * b[i]; } }
K void mat4(float *restrict r, const float *restrict a, const float *restrict b) {
  for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) r[4 * i + j] = a[4 * i] * b[j] + a[4 * i + 1] * b[4 + j] + a[4 * i + 2] * b[8 + j] + a[4 * i + 3] * b[12 + j]; }
K void mat4v(float *restrict r, const float *restrict m, const float *restrict v) { for (int i = 0; i < 4; i++) r[i] = m[4 * i] * v[0] + m[4 * i + 1] * v[1] + m[4 * i + 2] * v[2] + m[4 * i + 3] * v[3]; }
K void copy(i32 *r, const i32 *a) { r[0] = a[0]; r[1] = a[1]; r[2] = a[2]; r[3] = a[3]; r[4] = a[4]; r[5] = a[5]; r[6] = a[6]; r[7] = a[7]; }
K void swapv(i64 *a, i64 *b) { i64 t0 = a[0], t1 = a[1]; a[0] = b[0]; a[1] = b[1]; b[0] = t0; b[1] = t1; }
K void rev(i32 *restrict r, const i32 *a) { r[0] = a[3]; r[1] = a[2]; r[2] = a[1]; r[3] = a[0]; }
K void init(i32 *r, i32 k) { r[0] = 0; r[1] = 1; r[2] = 2; r[3] = k; }
K void setall(i64 *r, i64 k) { r[0] = k; r[1] = k; r[2] = k; r[3] = k; }
K void adv(Body *b, double dt) { b->x += dt * b->vx; b->y += dt * b->vy; b->z += dt * b->vz; }
K void pair(Body *a, Body *b, double dt) {
  double dx = a->x - b->x, dy = a->y - b->y, dz = a->z - b->z, d2 = dx * dx + dy * dy + dz * dz, mag = dt / (d2 * sqrt(d2));
  a->vx -= dx * b->m * mag; a->vy -= dy * b->m * mag; a->vz -= dz * b->m * mag; b->vx += dx * a->m * mag; b->vy += dy * a->m * mag; b->vz += dz * a->m * mag; }
K i32 sad8(const u8 *a, const u8 *b) { i32 s = 0; for (int i = 0; i < 8; i++) s += abs(a[i] - b[i]); return s; }
K i32 sum8(const i32 *a) { return a[0] + a[1] + a[2] + a[3] + a[4] + a[5] + a[6] + a[7]; }
K i32 dot8(const i16 *a, const i16 *b) { i32 s = 0; for (int i = 0; i < 8; i++) s += a[i] * b[i]; return s; }
K i32 mixsum(const i32 *a, i32 x, i32 y) { return a[0] + x + a[1] + a[2] + y + a[3]; }
K void dct(i32 *d) {
  i32 t0 = d[0] + d[7], t7 = d[0] - d[7], t1 = d[1] + d[6], t6 = d[1] - d[6], t2 = d[2] + d[5], t5 = d[2] - d[5], t3 = d[3] + d[4], t4 = d[3] - d[4];
  i32 a = t0 + t3, b = t0 - t3, c = t1 + t2, e = t1 - t2; d[0] = a + c; d[4] = a - c; d[2] = b + (e >> 1); d[6] = (b >> 1) - e;
  a = t5 + t6 + t7; b = t7 - t5 - t4; c = t7 + t4 - t6; e = t6 + t4 - t5; d[1] = a; d[3] = b + 2; d[5] = c; d[7] = e; }
K void hada(i16 *restrict r, const i16 *restrict a) { for (int i = 0; i < 4; i++) { int p = a[4 * i] + a[4 * i + 1], q = a[4 * i] - a[4 * i + 1], s = a[4 * i + 2] + a[4 * i + 3], t = a[4 * i + 2] - a[4 * i + 3]; r[i] = p + s; r[4 + i] = q + t; r[8 + i] = p - s; r[12 + i] = q - t; } }
K void addsub(double *a, const double *b) { a[0] = a[0] - b[0]; a[1] = a[1] + b[1]; a[2] = a[2] - b[2]; a[3] = a[3] + b[3]; }
K void sel(float *a, const float *b) { a[0] = b[0] > 0 ? b[0] : 1; a[1] = b[1] > 0 ? b[1] : 2; a[2] = b[2] > 0 ? b[2] : 3; a[3] = b[3] > 0 ? b[3] : 4; }
K void chain(double *a, const double *b, int n) { double x = a[0], y = a[1]; for (int i = 0; i < n; i++) { x = x * b[0] + b[2]; y = y * b[1] + b[3]; } a[0] = x; a[1] = y; }
K void rot4(u32 *s) { for (int r = 0; r < 10; r++) { for (int i = 0; i < 4; i++) { s[i] += s[4 + i]; s[12 + i] ^= s[i]; s[12 + i] = s[12 + i] << 16 | s[12 + i] >> 16; s[8 + i] += s[12 + i]; s[4 + i] ^= s[8 + i]; s[4 + i] = s[4 + i] << 12 | s[4 + i] >> 20; } } }
K void chacha(u32 *restrict o, const u32 *restrict in) {
  u32 x[16]; for (int i = 0; i < 16; i++) x[i] = in[i];
#define Q(a, b, c, d) a += b; d ^= a; d = d << 16 | d >> 16; c += d; b ^= c; b = b << 12 | b >> 20; a += b; d ^= a; d = d << 8 | d >> 24; c += d; b ^= c; b = b << 7 | b >> 25;
  for (int i = 0; i < 10; i++) { Q(x[0], x[4], x[8], x[12]) Q(x[1], x[5], x[9], x[13]) Q(x[2], x[6], x[10], x[14]) Q(x[3], x[7], x[11], x[15])
    Q(x[0], x[5], x[10], x[15]) Q(x[1], x[6], x[11], x[12]) Q(x[2], x[7], x[8], x[13]) Q(x[3], x[4], x[9], x[14]) }
  for (int i = 0; i < 16; i++) o[i] = x[i] + in[i]; }
K void overlap(i32 *a) { a[1] = a[0] + 1; a[2] = a[1] + 1; a[3] = a[2] + 1; a[4] = a[3] + 1; }
K void between(i32 *a, i32 *b) { i32 x = a[0]; b[0] = 7; i32 y = a[1]; b[1] = 8; a[4] = x * 3; a[5] = y * 3; a[6] = a[2] * 3; a[7] = a[3] * 3; }
K void toflt(float *f, const i32 *a) { f[0] = a[0]; f[1] = a[1]; f[2] = a[2]; f[3] = a[3]; }
K void u8tof(float *f, const u8 *a) { f[0] = a[0] * 0.5f; f[1] = a[1] * 0.5f; f[2] = a[2] * 0.5f; f[3] = a[3] * 0.5f; }
K double partial(double *a, const double *b) { double p = b[0] * 2, q = b[1] * 2; a[0] = p; a[1] = q; return p + q; }
K void quat(float *restrict r, const float *a, const float *b) { r[0] = a[3] * b[0] + a[0] * b[3] + a[1] * b[2] - a[2] * b[1]; r[1] = a[3] * b[1] - a[0] * b[2] + a[1] * b[3] + a[2] * b[0]; r[2] = a[3] * b[2] + a[0] * b[1] - a[1] * b[0] + a[2] * b[3]; r[3] = a[3] * b[3] - a[0] * b[0] - a[1] * b[1] - a[2] * b[2]; }
K void ptrs(char **p, char *a) { p[0] = a; p[1] = a + 16; p[2] = a + 32; p[3] = a + 48; }
K void divs(double *a, const double *b) { a[0] = b[0] / b[2]; a[1] = b[1] / b[3]; }
K void shl(u32 *a, const u32 *b) { a[0] = b[0] << 1; a[1] = b[1] << 5; a[2] = b[2] << 3; a[3] = b[3] << 7; }
K void forces(Body *b, double dt) { for (int i = 0; i < 2; i++) for (int j = i + 1; j < 4; j++) {
  double dx = b[i].x - b[j].x, dy = b[i].y - b[j].y, dz = b[i].z - b[j].z, d2 = dx * dx + dy * dy + dz * dz, mag = dt / (d2 * sqrt(d2));
  b[i].vx -= dx * b[j].m * mag; b[i].vy -= dy * b[j].m * mag; b[i].vz -= dz * b[j].m * mag; b[j].vx += dx * b[i].m * mag; b[j].vy += dy * b[i].m * mag; b[j].vz += dz * b[i].m * mag; } }
K void planes(u16 *restrict r, const u8 *p) { for (int c = 0; c < 4; c++) for (int i = 0; i < 8; i++) r[8 * c + i] = p[4 * i + c]; }
K void second(u16 *restrict r, const u8 *p) { for (int i = 0; i < 8; i++) r[i] = p[2 * i + 1] * 3; }
K void next(float *restrict r, const float *a) { for (int i = 0; i < 4; i++) r[i] = a[i] * a[i + 1]; }
K void nexts(i32 *a) { for (int i = 0; i < 4; i++) a[i] = a[i] * a[i + 1]; }
K double inorder(const double *a, const double *b) { return a[0] * b[1] + a[1] * b[2] - a[2] * b[3] + a[3] * b[0] + a[4] * b[5] - a[5] * b[4]; }
K void ratios(double *restrict r, const double *a, double k) { double p = k / (a[0] * a[3] + 1), q = k / (a[5] * a[2] + 1), s = p / (a[4] + 1); r[0] = p * 3; r[7] = q + s; r[3] = q; }
static u64 hash = 14695981039346656037ull;
static void mix(const void *p, size_t n) { const u8 *b = p; for (size_t i = 0; i < n; i++) hash = (hash ^ b[i]) * 1099511628211ull; }
static u32 seed;
static u32 rnd(void) { seed ^= seed << 13; seed ^= seed >> 17; return seed ^= seed << 5; }
static _Alignas(64) i32 A[64], B[64]; static _Alignas(64) float F[64], G[64], H[64]; static _Alignas(64) double D[64], E[64], C[64]; static _Alignas(64) Body S[4];
static void fill(void) {
  for (int i = 0; i < 64; i++) { A[i] = rnd(); B[i] = (i32)(rnd() % 2001) - 1000; F[i] = (i32)(rnd() % 2001 - 1000) / 8.0f; G[i] = (i32)(rnd() % 2001 - 1000) / 16.0f; H[i] = 0; D[i] = rnd() % 1000 / 7.0; E[i] = 1 + rnd() % 1000 / 3000.0; C[i] = 0; }
  for (int i = 0; i < 4; i++) S[i] = (Body){ rnd() % 100 / 7., rnd() % 100 / 3., rnd() % 100 / 9., 3 + i, .1, .2, .3 };
}
#define KERNELS \
  X(add4, add4((V4 *)F, (V4 *)G, (V4 *)(H + o))) X(add4b, add4((V4 *)F, (V4 *)(F + o), (V4 *)G)) X(cmul, cmul(C, D, E)) X(cmulf, cmulf(H, F, G)) X(mat4, mat4(H, F, G)) X(mat4v, mat4v(H, F, G)) \
  X(copy, copy(A, B)) X(copyb, copy(A + o, A)) X(swapv, swapv((i64 *)A, (i64 *)(A + o * 2))) X(rev, rev(A, B)) X(init, init(A, o)) X(setall, setall((i64 *)A, o)) X(adv, adv(S, 0.1)) X(pair, pair(S, S + 1, 0.01)) \
  X(sad8, r = sad8((u8 *)A, (u8 *)B)) X(sum8, r = sum8(B)) X(dot8, r = dot8((i16 *)A, (i16 *)B)) X(mixsum, r = mixsum(B, o, 5)) X(dct, dct(B)) X(hada, hada((i16 *)A, (i16 *)B)) \
  X(addsub, addsub(D, E)) X(sel, sel(F, G)) X(chain, chain(D, E, 20)) X(rot4, rot4((u32 *)A)) X(chacha, chacha((u32 *)A, (u32 *)B)) X(overlap, overlap(A)) X(between, between(A, B)) X(betweenb, between(A, A + 1)) \
  X(toflt, toflt(F, A)) X(u8tof, u8tof(F, (u8 *)A)) X(partial, fr = partial(D, E)) X(quat, quat(H, F, G)) X(ptrs, ptrs((char **)D, (char *)64)) X(forces, forces(S, 0.01)) X(planes, planes((u16 *)A, (u8 *)B + o)) X(second, second((u16 *)A, (u8 *)B + o)) X(next, next(H, F + o)) X(nexts, nexts(A + o)) \
  X(inorder, fr = inorder(D, E + o)) X(ratios, ratios(C, D + o, 2)) X(divs, divs(D, E)) X(shl, shl((u32 *)A, (u32 *)B))

int main(int argc, char **argv) {
  if (argc > 1) {
    int o = 0;
#define X(name, call) { double best = 1e9; for (int rep = 0; rep < 15; rep++) { seed = 5; fill(); i64 r = 0; double fr = 0; int m = 2000; \
    double a = cycles(); for (int k = 0; k < m; k++) { call; __asm__ volatile("" : : "r"(r), "x"(fr) : "memory"); } double b = cycles(); if ((b - a) / m < best) best = (b - a) / m; } printf("%-10s %9.1f\n", #name, best); }
    KERNELS
#undef X
    return 0;
  }
#define X(name, call) { hash = 14695981039346656037ull; for (int s = 0; s < 20; s++) for (int o = 0; o < 3; o++) { seed = 99 + s * 7 + o; fill(); i64 r = 0; double fr = 0; call; mix(&r, 8); mix(&fr, 8); \
    mix(A, sizeof A); mix(B, sizeof B); mix(F, sizeof F); mix(G, sizeof G); mix(H, sizeof H); mix(D, sizeof D); mix(E, sizeof E); mix(C, sizeof C); mix(S, sizeof S); } printf("%-10s %016llx\n", #name, (unsigned long long)hash); }
  KERNELS
  return 0;
}
