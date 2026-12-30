#include <immintrin.h>
#include <stdio.h>
#include <string.h>
/* Every read with a register of indexes: whole, by mask, each scale, and with the same register asked for several operands. */
static unsigned char bytes[4096];
static unsigned long long sum = 1;
__attribute__((noinline)) static void mix(const void *p, int n) {
  for (const unsigned char *c = p; n--; c++) sum = (sum ^ *c) * 0x100000001b3ull;
}
static int at32[8];
static long long at64[4];
static unsigned mask[8];
#define L(T, p) (*(const T *)(p))
/* name, type, mask's type, index, base */
#define ONE(fn, W, M, I, at, B, S)                                              \
  do {                                                                          \
    W r = fn((const B *)(bytes + 1024), L(I, at), S); mix(&r, sizeof r);        \
    W s = L(W, bytes + 3000);                                                   \
    r = M(s, (const B *)(bytes + 1024), L(I, at), L(W, mask), S); mix(&r, sizeof r); mix(mask, sizeof mask); \
    r = M(L(W, mask), (const B *)(bytes + 1024), L(I, at), L(W, mask), S); mix(&r, sizeof r); \
  } while (0)
#define ALL(fn, W, M, I, at, B) ONE(fn, W, M, I, at, B, 1); ONE(fn, W, M, I, at, B, 2); ONE(fn, W, M, I, at, B, 4); ONE(fn, W, M, I, at, B, 8); printf("%s %llx\n", #fn, sum)
typedef __m128i_u X; typedef __m256i_u Y; typedef __m128_u XF; typedef __m256_u YF; typedef __m128d_u XD; typedef __m256d_u YD;
__attribute__((noinline)) long long total(const int *t, const int *k, int n) {
  __m256i s = _mm256_setzero_si256();
  for (int i = 0; i + 8 <= n; i += 8) s = _mm256_add_epi32(s, _mm256_i32gather_epi32(t, L(Y, k + i), 4));
  int r[8]; memcpy(r, &s, 32); long long all = 0;
  for (int i = 0; i < 8; i++) all += r[i];
  return all;
}
int main(void) {
  unsigned x = 1;
  for (int i = 0; i < 4096; i++) x = x * 1664525 + 1013904223, bytes[i] = x >> 24;
  for (int turn = 0; turn < 20; turn++) {
    for (int i = 0; i < 8; i++) x = x * 1664525 + 1013904223, at32[i] = (int)(x >> 20 & 255) - 100, x = x * 1664525 + 1013904223, mask[i] = x;
    for (int i = 0; i < 4; i++) x = x * 1664525 + 1013904223, at64[i] = (int)(x >> 20 & 255) - 100;
    ALL(_mm_i32gather_epi32, X, _mm_mask_i32gather_epi32, X, at32, int);
    ALL(_mm256_i32gather_epi32, Y, _mm256_mask_i32gather_epi32, Y, at32, int);
    ALL(_mm_i64gather_epi32, X, _mm_mask_i64gather_epi32, X, at64, int);
    ALL(_mm256_i64gather_epi32, X, _mm256_mask_i64gather_epi32, Y, at64, int);
    ALL(_mm_i32gather_epi64, X, _mm_mask_i32gather_epi64, X, at32, long long);
    ALL(_mm256_i32gather_epi64, Y, _mm256_mask_i32gather_epi64, X, at32, long long);
    ALL(_mm_i64gather_epi64, X, _mm_mask_i64gather_epi64, X, at64, long long);
    ALL(_mm256_i64gather_epi64, Y, _mm256_mask_i64gather_epi64, Y, at64, long long);
    ALL(_mm_i32gather_ps, XF, _mm_mask_i32gather_ps, X, at32, float);
    ALL(_mm256_i32gather_ps, YF, _mm256_mask_i32gather_ps, Y, at32, float);
    ALL(_mm_i64gather_ps, XF, _mm_mask_i64gather_ps, X, at64, float);
    ALL(_mm256_i64gather_ps, XF, _mm256_mask_i64gather_ps, Y, at64, float);
    ALL(_mm_i32gather_pd, XD, _mm_mask_i32gather_pd, X, at32, double);
    ALL(_mm256_i32gather_pd, YD, _mm256_mask_i32gather_pd, X, at32, double);
    ALL(_mm_i64gather_pd, XD, _mm_mask_i64gather_pd, X, at64, double);
    ALL(_mm256_i64gather_pd, YD, _mm256_mask_i64gather_pd, Y, at64, double);
  }
  static int k[4096 / 4], n = 0;
  for (; n < 1024; n++) k[n] = n * 37 & 1023;
  printf("%lld\n", total((const int *)bytes, k, n));
}
