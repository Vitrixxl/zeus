// Made by bench/fuzz/intrinsics.py: those that have an instruction of their own, a kind given by a number, or registers of their own.
#include <immintrin.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
typedef unsigned long long u64;
static u64 seed = 88172645463325252;
static u64 next(void) { seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17; return seed * 0x9e3779b97f4a7c15ull; }
/* Bytes, words, numbers: random, small, at the ends; floats often ordinary, sometimes not numbers. */
__attribute__((noinline)) void some(void *p, int n, char k) {
  static const float F[] = {0.0f, -0.0f, 1.0f, -1.5f, 3e9f, -3e9f, 1e-40f, 1e38f, __builtin_inff(), -__builtin_inff(), __builtin_nanf(""), 0.5f, 2.5f, -7.25f, 65504.0f, 1e-8f};
  char *c = p;
  if (k == 'f') for (int i = 0; i < n; i += 4) { float x = next() % 3 ? F[next() >> 33 & 15] : (float)(int)next() / 1024; memcpy(c + i, &x, 4); }
  else if (k == 'd') for (int i = 0; i < n; i += 8) { double x = next() % 3 ? F[next() >> 33 & 15] : (double)(long long)next() / 65536; memcpy(c + i, &x, 8); }
  else { u64 how = next() >> 40 & 3; for (int i = 0; i < n; i++) { u64 r = next() >> 20; c[i] = how == 0 ? r : how == 1 ? (r & 1 ? -1 : 0) : how == 2 ? (r % 5 == 0 ? 0x80 : r % 5 == 1 ? 0x7f : r % 5 == 2 ? 1 : r >> 8) : (i % 8 ? 0 : r & 63); } }
}
/* Which bits a result that is not a number has is anybody's choice. */
#ifdef __AVX__
#define CLEAN(x) _Generic((x), __m128: c4f, __m128d: c2d, __m256: c8f, __m256d: c4d, float: cf, double: cd)(x)
static inline __m256 c8f(__m256 x) { return _mm256_blendv_ps(x, _mm256_set1_ps(7), _mm256_cmp_ps(x, x, 3)); }
static inline __m256d c4d(__m256d x) { return _mm256_blendv_pd(x, _mm256_set1_pd(7), _mm256_cmp_pd(x, x, 3)); }
#else
#define CLEAN(x) _Generic((x), __m128: c4f, __m128d: c2d, float: cf, double: cd)(x)
#endif
static inline __m128 c4f(__m128 x) { return _mm_blendv_ps(x, _mm_set1_ps(7), _mm_cmpunord_ps(x, x)); }
static inline __m128d c2d(__m128d x) { return _mm_blendv_pd(x, _mm_set1_pd(7), _mm_cmpunord_pd(x, x)); }
static inline float cf(float x) { return x != x ? 7 : x; }
static inline double cd(double x) { return x != x ? 7 : x; }
static u64 sum = 1;
__attribute__((noinline)) void mix(const void *p, int n, char k) {
  const unsigned char *c = p;
  if (k == 'f') for (int i = 0; i < n; i += 4) { float x; memcpy(&x, c + i, 4); if (x != x) x = 77.0f; unsigned b; memcpy(&b, &x, 4); sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ b; }
  else if (k == 'd') for (int i = 0; i < n; i += 8) { double x; memcpy(&x, c + i, 8); if (x != x) x = 77.0; u64 b; memcpy(&b, &x, 8); sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ b; }
  else for (int i = 0; i < n; i++) sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ c[i];
}
__attribute__((noinline)) void t0(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t1(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t2(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t3(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t4(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t5(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t6(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t7(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm256_cvtps_ph(a0, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t8(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 0); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t9(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 3); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t10(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 6); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t11(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 11); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t12(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 16); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t13(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 31); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t14(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 78); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t15(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 a1; some(&a1, sizeof a1, 'f'); __m256 r = _mm256_dp_ps(a0, a1, 177); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t16(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t17(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t18(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t19(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t20(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t21(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t22(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t23(void) { for (int i = 0; i < 40; i++) { __m256i a0; some(&a0, sizeof a0, 'q'); __m256i a1; some(&a1, sizeof a1, 'q'); __m256i r = _mm256_mpsadbw_epu8(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t24(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 0); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t25(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 3); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t26(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 6); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t27(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 11); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t28(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 16); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t29(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 31); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t30(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 78); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t31(void) { for (int i = 0; i < 40; i++) { __m256d a0; some(&a0, sizeof a0, 'd'); __m256d r = _mm256_round_pd(a0, 177); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t32(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 0); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t33(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 3); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t34(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 6); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t35(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 11); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t36(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 16); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t37(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 31); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t38(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 78); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t39(void) { for (int i = 0; i < 40; i++) { __m256 a0; some(&a0, sizeof a0, 'f'); __m256 r = _mm256_round_ps(a0, 177); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t40(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t41(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t42(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t43(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t44(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t45(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t46(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t47(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestra(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t48(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t49(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t50(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t51(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t52(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t53(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t54(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t55(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrc(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t56(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t57(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t58(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t59(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t60(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t61(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t62(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t63(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestri(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t64(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t65(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t66(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t67(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t68(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t69(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t70(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t71(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_cmpestrm(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t72(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t73(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t74(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t75(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t76(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t77(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t78(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t79(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestro(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t80(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t81(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t82(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t83(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t84(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t85(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t86(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t87(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrs(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t88(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 0, a2, 0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t89(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 3, a2, 3, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t90(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 6, a2, 6, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t91(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 11, a2, 11, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t92(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 16, a2, 16, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t93(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 31, a2, 31, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t94(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 78, a2, 78, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t95(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); int r = _mm_cmpestrz(a0, 177, a2, 177, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t96(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t97(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t98(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t99(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t100(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t101(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t102(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t103(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistra(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t104(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t105(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t106(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t107(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t108(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t109(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t110(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t111(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrc(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t112(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t113(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t114(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t115(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t116(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t117(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t118(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t119(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistri(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t120(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t121(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t122(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t123(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t124(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t125(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t126(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t127(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_cmpistrm(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t128(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t129(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t130(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t131(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t132(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t133(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t134(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t135(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistro(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t136(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t137(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t138(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t139(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t140(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t141(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t142(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t143(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrs(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t144(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t145(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t146(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t147(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t148(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t149(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t150(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t151(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); int r = _mm_cmpistrz(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t152(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t153(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t154(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t155(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t156(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t157(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t158(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t159(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128i r = _mm_cvtps_ph(a0, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t160(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 0); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t161(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 3); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t162(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 6); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t163(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 11); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t164(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 16); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t165(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 31); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t166(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 78); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t167(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_dp_pd(a0, a1, 177); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t168(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 0); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t169(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 3); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t170(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 6); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t171(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 11); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t172(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 16); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t173(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 31); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t174(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 78); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t175(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_dp_ps(a0, a1, 177); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t176(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i r = _mm_minpos_epu16(a0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t177(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 0); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t178(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 3); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t179(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 6); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t180(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 11); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t181(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 16); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t182(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 31); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t183(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 78); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t184(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_mpsadbw_epu8(a0, a1, 177); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t185(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 0); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t186(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 3); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t187(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 6); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t188(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 11); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t189(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 16); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t190(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 31); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t191(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 78); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t192(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d r = _mm_round_pd(a0, 177); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t193(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 0); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t194(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 3); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t195(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 6); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t196(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 11); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t197(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 16); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t198(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 31); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t199(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 78); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t200(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 r = _mm_round_ps(a0, 177); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t201(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 0); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t202(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 3); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t203(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 6); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t204(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 11); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t205(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 16); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t206(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 31); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t207(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 78); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t208(void) { for (int i = 0; i < 40; i++) { __m128d a0; some(&a0, sizeof a0, 'd'); __m128d a1; some(&a1, sizeof a1, 'd'); __m128d r = _mm_round_sd(a0, a1, 177); mix(&r, sizeof r, 'd'); } }
__attribute__((noinline)) void t209(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 0); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t210(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 3); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t211(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 6); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t212(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 11); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t213(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 16); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t214(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 31); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t215(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 78); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t216(void) { for (int i = 0; i < 40; i++) { __m128 a0; some(&a0, sizeof a0, 'f'); __m128 a1; some(&a1, sizeof a1, 'f'); __m128 r = _mm_round_ss(a0, a1, 177); mix(&r, sizeof r, 'f'); } }
__attribute__((noinline)) void t217(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_sha1msg1_epu32(a0, a1); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t218(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_sha1msg2_epu32(a0, a1); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t219(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_sha1nexte_epu32(a0, a1); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t220(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_sha256msg1_epu32(a0, a1); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t221(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i r = _mm_sha256msg2_epu32(a0, a1); mix(&r, sizeof r, 'q'); } }
__attribute__((noinline)) void t222(void) { for (int i = 0; i < 40; i++) { __m128i a0; some(&a0, sizeof a0, 'q'); __m128i a1; some(&a1, sizeof a1, 'q'); __m128i a2; some(&a2, sizeof a2, 'q'); __m128i r = _mm_sha256rnds2_epu32(a0, a1, a2); mix(&r, sizeof r, 'q'); } }
int main() {
  sum = 1; t0(); printf("_mm256_cvtps_ph 0 %llx\n", sum);
  sum = 1; t1(); printf("_mm256_cvtps_ph 3 %llx\n", sum);
  sum = 1; t2(); printf("_mm256_cvtps_ph 6 %llx\n", sum);
  sum = 1; t3(); printf("_mm256_cvtps_ph 11 %llx\n", sum);
  sum = 1; t4(); printf("_mm256_cvtps_ph 16 %llx\n", sum);
  sum = 1; t5(); printf("_mm256_cvtps_ph 31 %llx\n", sum);
  sum = 1; t6(); printf("_mm256_cvtps_ph 78 %llx\n", sum);
  sum = 1; t7(); printf("_mm256_cvtps_ph 177 %llx\n", sum);
  sum = 1; t8(); printf("_mm256_dp_ps 0 %llx\n", sum);
  sum = 1; t9(); printf("_mm256_dp_ps 3 %llx\n", sum);
  sum = 1; t10(); printf("_mm256_dp_ps 6 %llx\n", sum);
  sum = 1; t11(); printf("_mm256_dp_ps 11 %llx\n", sum);
  sum = 1; t12(); printf("_mm256_dp_ps 16 %llx\n", sum);
  sum = 1; t13(); printf("_mm256_dp_ps 31 %llx\n", sum);
  sum = 1; t14(); printf("_mm256_dp_ps 78 %llx\n", sum);
  sum = 1; t15(); printf("_mm256_dp_ps 177 %llx\n", sum);
  sum = 1; t16(); printf("_mm256_mpsadbw_epu8 0 %llx\n", sum);
  sum = 1; t17(); printf("_mm256_mpsadbw_epu8 3 %llx\n", sum);
  sum = 1; t18(); printf("_mm256_mpsadbw_epu8 6 %llx\n", sum);
  sum = 1; t19(); printf("_mm256_mpsadbw_epu8 11 %llx\n", sum);
  sum = 1; t20(); printf("_mm256_mpsadbw_epu8 16 %llx\n", sum);
  sum = 1; t21(); printf("_mm256_mpsadbw_epu8 31 %llx\n", sum);
  sum = 1; t22(); printf("_mm256_mpsadbw_epu8 78 %llx\n", sum);
  sum = 1; t23(); printf("_mm256_mpsadbw_epu8 177 %llx\n", sum);
  sum = 1; t24(); printf("_mm256_round_pd 0 %llx\n", sum);
  sum = 1; t25(); printf("_mm256_round_pd 3 %llx\n", sum);
  sum = 1; t26(); printf("_mm256_round_pd 6 %llx\n", sum);
  sum = 1; t27(); printf("_mm256_round_pd 11 %llx\n", sum);
  sum = 1; t28(); printf("_mm256_round_pd 16 %llx\n", sum);
  sum = 1; t29(); printf("_mm256_round_pd 31 %llx\n", sum);
  sum = 1; t30(); printf("_mm256_round_pd 78 %llx\n", sum);
  sum = 1; t31(); printf("_mm256_round_pd 177 %llx\n", sum);
  sum = 1; t32(); printf("_mm256_round_ps 0 %llx\n", sum);
  sum = 1; t33(); printf("_mm256_round_ps 3 %llx\n", sum);
  sum = 1; t34(); printf("_mm256_round_ps 6 %llx\n", sum);
  sum = 1; t35(); printf("_mm256_round_ps 11 %llx\n", sum);
  sum = 1; t36(); printf("_mm256_round_ps 16 %llx\n", sum);
  sum = 1; t37(); printf("_mm256_round_ps 31 %llx\n", sum);
  sum = 1; t38(); printf("_mm256_round_ps 78 %llx\n", sum);
  sum = 1; t39(); printf("_mm256_round_ps 177 %llx\n", sum);
  sum = 1; t40(); printf("_mm_cmpestra 0 %llx\n", sum);
  sum = 1; t41(); printf("_mm_cmpestra 3 %llx\n", sum);
  sum = 1; t42(); printf("_mm_cmpestra 6 %llx\n", sum);
  sum = 1; t43(); printf("_mm_cmpestra 11 %llx\n", sum);
  sum = 1; t44(); printf("_mm_cmpestra 16 %llx\n", sum);
  sum = 1; t45(); printf("_mm_cmpestra 31 %llx\n", sum);
  sum = 1; t46(); printf("_mm_cmpestra 78 %llx\n", sum);
  sum = 1; t47(); printf("_mm_cmpestra 177 %llx\n", sum);
  sum = 1; t48(); printf("_mm_cmpestrc 0 %llx\n", sum);
  sum = 1; t49(); printf("_mm_cmpestrc 3 %llx\n", sum);
  sum = 1; t50(); printf("_mm_cmpestrc 6 %llx\n", sum);
  sum = 1; t51(); printf("_mm_cmpestrc 11 %llx\n", sum);
  sum = 1; t52(); printf("_mm_cmpestrc 16 %llx\n", sum);
  sum = 1; t53(); printf("_mm_cmpestrc 31 %llx\n", sum);
  sum = 1; t54(); printf("_mm_cmpestrc 78 %llx\n", sum);
  sum = 1; t55(); printf("_mm_cmpestrc 177 %llx\n", sum);
  sum = 1; t56(); printf("_mm_cmpestri 0 %llx\n", sum);
  sum = 1; t57(); printf("_mm_cmpestri 3 %llx\n", sum);
  sum = 1; t58(); printf("_mm_cmpestri 6 %llx\n", sum);
  sum = 1; t59(); printf("_mm_cmpestri 11 %llx\n", sum);
  sum = 1; t60(); printf("_mm_cmpestri 16 %llx\n", sum);
  sum = 1; t61(); printf("_mm_cmpestri 31 %llx\n", sum);
  sum = 1; t62(); printf("_mm_cmpestri 78 %llx\n", sum);
  sum = 1; t63(); printf("_mm_cmpestri 177 %llx\n", sum);
  sum = 1; t64(); printf("_mm_cmpestrm 0 %llx\n", sum);
  sum = 1; t65(); printf("_mm_cmpestrm 3 %llx\n", sum);
  sum = 1; t66(); printf("_mm_cmpestrm 6 %llx\n", sum);
  sum = 1; t67(); printf("_mm_cmpestrm 11 %llx\n", sum);
  sum = 1; t68(); printf("_mm_cmpestrm 16 %llx\n", sum);
  sum = 1; t69(); printf("_mm_cmpestrm 31 %llx\n", sum);
  sum = 1; t70(); printf("_mm_cmpestrm 78 %llx\n", sum);
  sum = 1; t71(); printf("_mm_cmpestrm 177 %llx\n", sum);
  sum = 1; t72(); printf("_mm_cmpestro 0 %llx\n", sum);
  sum = 1; t73(); printf("_mm_cmpestro 3 %llx\n", sum);
  sum = 1; t74(); printf("_mm_cmpestro 6 %llx\n", sum);
  sum = 1; t75(); printf("_mm_cmpestro 11 %llx\n", sum);
  sum = 1; t76(); printf("_mm_cmpestro 16 %llx\n", sum);
  sum = 1; t77(); printf("_mm_cmpestro 31 %llx\n", sum);
  sum = 1; t78(); printf("_mm_cmpestro 78 %llx\n", sum);
  sum = 1; t79(); printf("_mm_cmpestro 177 %llx\n", sum);
  sum = 1; t80(); printf("_mm_cmpestrs 0 %llx\n", sum);
  sum = 1; t81(); printf("_mm_cmpestrs 3 %llx\n", sum);
  sum = 1; t82(); printf("_mm_cmpestrs 6 %llx\n", sum);
  sum = 1; t83(); printf("_mm_cmpestrs 11 %llx\n", sum);
  sum = 1; t84(); printf("_mm_cmpestrs 16 %llx\n", sum);
  sum = 1; t85(); printf("_mm_cmpestrs 31 %llx\n", sum);
  sum = 1; t86(); printf("_mm_cmpestrs 78 %llx\n", sum);
  sum = 1; t87(); printf("_mm_cmpestrs 177 %llx\n", sum);
  sum = 1; t88(); printf("_mm_cmpestrz 0 %llx\n", sum);
  sum = 1; t89(); printf("_mm_cmpestrz 3 %llx\n", sum);
  sum = 1; t90(); printf("_mm_cmpestrz 6 %llx\n", sum);
  sum = 1; t91(); printf("_mm_cmpestrz 11 %llx\n", sum);
  sum = 1; t92(); printf("_mm_cmpestrz 16 %llx\n", sum);
  sum = 1; t93(); printf("_mm_cmpestrz 31 %llx\n", sum);
  sum = 1; t94(); printf("_mm_cmpestrz 78 %llx\n", sum);
  sum = 1; t95(); printf("_mm_cmpestrz 177 %llx\n", sum);
  sum = 1; t96(); printf("_mm_cmpistra 0 %llx\n", sum);
  sum = 1; t97(); printf("_mm_cmpistra 3 %llx\n", sum);
  sum = 1; t98(); printf("_mm_cmpistra 6 %llx\n", sum);
  sum = 1; t99(); printf("_mm_cmpistra 11 %llx\n", sum);
  sum = 1; t100(); printf("_mm_cmpistra 16 %llx\n", sum);
  sum = 1; t101(); printf("_mm_cmpistra 31 %llx\n", sum);
  sum = 1; t102(); printf("_mm_cmpistra 78 %llx\n", sum);
  sum = 1; t103(); printf("_mm_cmpistra 177 %llx\n", sum);
  sum = 1; t104(); printf("_mm_cmpistrc 0 %llx\n", sum);
  sum = 1; t105(); printf("_mm_cmpistrc 3 %llx\n", sum);
  sum = 1; t106(); printf("_mm_cmpistrc 6 %llx\n", sum);
  sum = 1; t107(); printf("_mm_cmpistrc 11 %llx\n", sum);
  sum = 1; t108(); printf("_mm_cmpistrc 16 %llx\n", sum);
  sum = 1; t109(); printf("_mm_cmpistrc 31 %llx\n", sum);
  sum = 1; t110(); printf("_mm_cmpistrc 78 %llx\n", sum);
  sum = 1; t111(); printf("_mm_cmpistrc 177 %llx\n", sum);
  sum = 1; t112(); printf("_mm_cmpistri 0 %llx\n", sum);
  sum = 1; t113(); printf("_mm_cmpistri 3 %llx\n", sum);
  sum = 1; t114(); printf("_mm_cmpistri 6 %llx\n", sum);
  sum = 1; t115(); printf("_mm_cmpistri 11 %llx\n", sum);
  sum = 1; t116(); printf("_mm_cmpistri 16 %llx\n", sum);
  sum = 1; t117(); printf("_mm_cmpistri 31 %llx\n", sum);
  sum = 1; t118(); printf("_mm_cmpistri 78 %llx\n", sum);
  sum = 1; t119(); printf("_mm_cmpistri 177 %llx\n", sum);
  sum = 1; t120(); printf("_mm_cmpistrm 0 %llx\n", sum);
  sum = 1; t121(); printf("_mm_cmpistrm 3 %llx\n", sum);
  sum = 1; t122(); printf("_mm_cmpistrm 6 %llx\n", sum);
  sum = 1; t123(); printf("_mm_cmpistrm 11 %llx\n", sum);
  sum = 1; t124(); printf("_mm_cmpistrm 16 %llx\n", sum);
  sum = 1; t125(); printf("_mm_cmpistrm 31 %llx\n", sum);
  sum = 1; t126(); printf("_mm_cmpistrm 78 %llx\n", sum);
  sum = 1; t127(); printf("_mm_cmpistrm 177 %llx\n", sum);
  sum = 1; t128(); printf("_mm_cmpistro 0 %llx\n", sum);
  sum = 1; t129(); printf("_mm_cmpistro 3 %llx\n", sum);
  sum = 1; t130(); printf("_mm_cmpistro 6 %llx\n", sum);
  sum = 1; t131(); printf("_mm_cmpistro 11 %llx\n", sum);
  sum = 1; t132(); printf("_mm_cmpistro 16 %llx\n", sum);
  sum = 1; t133(); printf("_mm_cmpistro 31 %llx\n", sum);
  sum = 1; t134(); printf("_mm_cmpistro 78 %llx\n", sum);
  sum = 1; t135(); printf("_mm_cmpistro 177 %llx\n", sum);
  sum = 1; t136(); printf("_mm_cmpistrs 0 %llx\n", sum);
  sum = 1; t137(); printf("_mm_cmpistrs 3 %llx\n", sum);
  sum = 1; t138(); printf("_mm_cmpistrs 6 %llx\n", sum);
  sum = 1; t139(); printf("_mm_cmpistrs 11 %llx\n", sum);
  sum = 1; t140(); printf("_mm_cmpistrs 16 %llx\n", sum);
  sum = 1; t141(); printf("_mm_cmpistrs 31 %llx\n", sum);
  sum = 1; t142(); printf("_mm_cmpistrs 78 %llx\n", sum);
  sum = 1; t143(); printf("_mm_cmpistrs 177 %llx\n", sum);
  sum = 1; t144(); printf("_mm_cmpistrz 0 %llx\n", sum);
  sum = 1; t145(); printf("_mm_cmpistrz 3 %llx\n", sum);
  sum = 1; t146(); printf("_mm_cmpistrz 6 %llx\n", sum);
  sum = 1; t147(); printf("_mm_cmpistrz 11 %llx\n", sum);
  sum = 1; t148(); printf("_mm_cmpistrz 16 %llx\n", sum);
  sum = 1; t149(); printf("_mm_cmpistrz 31 %llx\n", sum);
  sum = 1; t150(); printf("_mm_cmpistrz 78 %llx\n", sum);
  sum = 1; t151(); printf("_mm_cmpistrz 177 %llx\n", sum);
  sum = 1; t152(); printf("_mm_cvtps_ph 0 %llx\n", sum);
  sum = 1; t153(); printf("_mm_cvtps_ph 3 %llx\n", sum);
  sum = 1; t154(); printf("_mm_cvtps_ph 6 %llx\n", sum);
  sum = 1; t155(); printf("_mm_cvtps_ph 11 %llx\n", sum);
  sum = 1; t156(); printf("_mm_cvtps_ph 16 %llx\n", sum);
  sum = 1; t157(); printf("_mm_cvtps_ph 31 %llx\n", sum);
  sum = 1; t158(); printf("_mm_cvtps_ph 78 %llx\n", sum);
  sum = 1; t159(); printf("_mm_cvtps_ph 177 %llx\n", sum);
  sum = 1; t160(); printf("_mm_dp_pd 0 %llx\n", sum);
  sum = 1; t161(); printf("_mm_dp_pd 3 %llx\n", sum);
  sum = 1; t162(); printf("_mm_dp_pd 6 %llx\n", sum);
  sum = 1; t163(); printf("_mm_dp_pd 11 %llx\n", sum);
  sum = 1; t164(); printf("_mm_dp_pd 16 %llx\n", sum);
  sum = 1; t165(); printf("_mm_dp_pd 31 %llx\n", sum);
  sum = 1; t166(); printf("_mm_dp_pd 78 %llx\n", sum);
  sum = 1; t167(); printf("_mm_dp_pd 177 %llx\n", sum);
  sum = 1; t168(); printf("_mm_dp_ps 0 %llx\n", sum);
  sum = 1; t169(); printf("_mm_dp_ps 3 %llx\n", sum);
  sum = 1; t170(); printf("_mm_dp_ps 6 %llx\n", sum);
  sum = 1; t171(); printf("_mm_dp_ps 11 %llx\n", sum);
  sum = 1; t172(); printf("_mm_dp_ps 16 %llx\n", sum);
  sum = 1; t173(); printf("_mm_dp_ps 31 %llx\n", sum);
  sum = 1; t174(); printf("_mm_dp_ps 78 %llx\n", sum);
  sum = 1; t175(); printf("_mm_dp_ps 177 %llx\n", sum);
  sum = 1; t176(); printf("_mm_minpos_epu16 0 %llx\n", sum);
  sum = 1; t177(); printf("_mm_mpsadbw_epu8 0 %llx\n", sum);
  sum = 1; t178(); printf("_mm_mpsadbw_epu8 3 %llx\n", sum);
  sum = 1; t179(); printf("_mm_mpsadbw_epu8 6 %llx\n", sum);
  sum = 1; t180(); printf("_mm_mpsadbw_epu8 11 %llx\n", sum);
  sum = 1; t181(); printf("_mm_mpsadbw_epu8 16 %llx\n", sum);
  sum = 1; t182(); printf("_mm_mpsadbw_epu8 31 %llx\n", sum);
  sum = 1; t183(); printf("_mm_mpsadbw_epu8 78 %llx\n", sum);
  sum = 1; t184(); printf("_mm_mpsadbw_epu8 177 %llx\n", sum);
  sum = 1; t185(); printf("_mm_round_pd 0 %llx\n", sum);
  sum = 1; t186(); printf("_mm_round_pd 3 %llx\n", sum);
  sum = 1; t187(); printf("_mm_round_pd 6 %llx\n", sum);
  sum = 1; t188(); printf("_mm_round_pd 11 %llx\n", sum);
  sum = 1; t189(); printf("_mm_round_pd 16 %llx\n", sum);
  sum = 1; t190(); printf("_mm_round_pd 31 %llx\n", sum);
  sum = 1; t191(); printf("_mm_round_pd 78 %llx\n", sum);
  sum = 1; t192(); printf("_mm_round_pd 177 %llx\n", sum);
  sum = 1; t193(); printf("_mm_round_ps 0 %llx\n", sum);
  sum = 1; t194(); printf("_mm_round_ps 3 %llx\n", sum);
  sum = 1; t195(); printf("_mm_round_ps 6 %llx\n", sum);
  sum = 1; t196(); printf("_mm_round_ps 11 %llx\n", sum);
  sum = 1; t197(); printf("_mm_round_ps 16 %llx\n", sum);
  sum = 1; t198(); printf("_mm_round_ps 31 %llx\n", sum);
  sum = 1; t199(); printf("_mm_round_ps 78 %llx\n", sum);
  sum = 1; t200(); printf("_mm_round_ps 177 %llx\n", sum);
  sum = 1; t201(); printf("_mm_round_sd 0 %llx\n", sum);
  sum = 1; t202(); printf("_mm_round_sd 3 %llx\n", sum);
  sum = 1; t203(); printf("_mm_round_sd 6 %llx\n", sum);
  sum = 1; t204(); printf("_mm_round_sd 11 %llx\n", sum);
  sum = 1; t205(); printf("_mm_round_sd 16 %llx\n", sum);
  sum = 1; t206(); printf("_mm_round_sd 31 %llx\n", sum);
  sum = 1; t207(); printf("_mm_round_sd 78 %llx\n", sum);
  sum = 1; t208(); printf("_mm_round_sd 177 %llx\n", sum);
  sum = 1; t209(); printf("_mm_round_ss 0 %llx\n", sum);
  sum = 1; t210(); printf("_mm_round_ss 3 %llx\n", sum);
  sum = 1; t211(); printf("_mm_round_ss 6 %llx\n", sum);
  sum = 1; t212(); printf("_mm_round_ss 11 %llx\n", sum);
  sum = 1; t213(); printf("_mm_round_ss 16 %llx\n", sum);
  sum = 1; t214(); printf("_mm_round_ss 31 %llx\n", sum);
  sum = 1; t215(); printf("_mm_round_ss 78 %llx\n", sum);
  sum = 1; t216(); printf("_mm_round_ss 177 %llx\n", sum);
  sum = 1; t217(); printf("_mm_sha1msg1_epu32 0 %llx\n", sum);
  sum = 1; t218(); printf("_mm_sha1msg2_epu32 0 %llx\n", sum);
  sum = 1; t219(); printf("_mm_sha1nexte_epu32 0 %llx\n", sum);
  sum = 1; t220(); printf("_mm_sha256msg1_epu32 0 %llx\n", sum);
  sum = 1; t221(); printf("_mm_sha256msg2_epu32 0 %llx\n", sum);
  sum = 1; t222(); printf("_mm_sha256rnds2_epu32 0 %llx\n", sum);
}
