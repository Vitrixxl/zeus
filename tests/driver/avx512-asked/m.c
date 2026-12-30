/* A project with a copy of a function for AVX-512, made when the compiler takes the option: Zeus must say no to the option, not to the function. */
#include <immintrin.h>
#include <stdio.h>
int count(const int *p, int n, int least);
#ifdef __AVX512F__
int count_avx512(const int *p, int n, int least) { int c = 0;
  for (; n >= 16; p += 16, n -= 16) c += __builtin_popcount(_mm512_mask_cmp_epi32_mask(-1, _mm512_loadu_si512(p), _mm512_set1_epi32(least), _MM_CMPINT_NLT));
  return c + count(p, n, least); }
#else
int count(const int *p, int n, int least) { int c = 0; while (n--) c += *p++ >= least; return c; }
#ifdef HAVE_AVX512
int count_avx512(const int *p, int n, int least);
#endif
int main(void) { int t[100]; for (int i = 0; i < 100; i++) t[i] = i * 37 % 101;
#ifdef HAVE_AVX512
  if (__builtin_cpu_supports("avx512f")) return !printf("%d\n", count_avx512(t, 100, 40));
#endif
  return !printf("%d\n", count(t, 100, 40)); }
#endif
