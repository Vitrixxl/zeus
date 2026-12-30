/* Which comparisons raise "invalid" for a NaN: `<` in C does, isless() and the _OQ, _UQ ones of Intel do not. Built with -ftrapping-math. */
#include <fenv.h>
#include <immintrin.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#define N __attribute__((noinline))
#define SCALAR(T, n)                                                                                                                  \
  N int less_##n(T x, T y) { return isless(x, y); }                                                                                   \
  N int loud_##n(T x, T y) { return x < y; }                                                                                          \
  N int least_##n(T x, T y) { return isgreaterequal(x, y); }                                                                          \
  N int unordered_##n(T x, T y) { return !islessequal(x, y); }                                                                        \
  N int same_##n(T x, T y) { return x == y; }                                                                                         \
  N T pick_##n(T x, T y, T a, T b) { return isgreater(x, y) ? a : b; }                                                                \
  N T mask_##n(T x, T y, T a) { return isless(x, y) ? a : 0; }                                                                        \
  N T min_##n(T x, T y) { return isless(x, y) ? x : y; }                                                                              \
  N T sum_##n(const T *p, const T *q, int k) { T s = 0; for (int i = 0; i < k; i++) s += islessgreater(p[i], q[i]) ? 1 : isunordered(p[i], q[i]) ? 2 : 4; return s; } \
  N void each_##n(int *r, const T *p, const T *q, int k) { for (int i = 0; i < k; i++) r[i] = isless(p[i], q[i]) - 3 * isgreaterequal(p[i], q[i]); }
SCALAR(float, f)
SCALAR(double, d)
static void said(const char *what, double r) { printf("%s %g%s%s\n", what, r != r ? -7 : r, fetestexcept(FE_INVALID) ? " invalid" : "", fetestexcept(FE_DIVBYZERO | FE_OVERFLOW) ? " more" : ""); feclearexcept(FE_ALL_EXCEPT); }
#define TELL(e) feclearexcept(FE_ALL_EXCEPT); { double told = (e); said(#e, told); }
#define ALL(T, n) { const T V[] = {1, 2, -0.0, 0, INFINITY, NAN}; for (int i = 0; i < 6; i++) for (int j = 0; j < 6; j++) { volatile T vx = V[i], vy = V[j]; T x = vx, y = vy; printf("%g %g\n", (double)x == x ? x : -7, (double)y == y ? y : -7);      \
  TELL(less_##n(x, y)) TELL(loud_##n(x, y)) TELL(least_##n(x, y)) TELL(unordered_##n(x, y)) TELL(same_##n(x, y)) TELL(pick_##n(x, y, 5, 6)) TELL(mask_##n(x, y, 5)) TELL(min_##n(x, y))                                         \
  T p[9], q[9]; int r[9]; for (int k = 0; k < 9; k++) p[k] = V[k % 5], q[k] = V[(k + j) % 5]; p[i] = x; q[i] = y; TELL(sum_##n(p, q, 9)) TELL((each_##n(r, p, q, 9), r[0] + 10 * r[i] + 100 * r[8])) } }
#ifdef __AVX__
#define WIDE(k) N int ps##k(const float *p, const float *q) { return _mm256_movemask_ps(_mm256_cmp_ps(_mm256_loadu_ps(p), _mm256_loadu_ps(q), k)); } N int pd##k(const double *p, const double *q) { return _mm256_movemask_pd(_mm256_cmp_pd(_mm256_loadu_pd(p), _mm256_loadu_pd(q), k)); }
#define EACH(X) X(0) X(1) X(2) X(3) X(4) X(5) X(6) X(7) X(8) X(9) X(10) X(11) X(12) X(13) X(14) X(15) X(16) X(17) X(18) X(19) X(20) X(21) X(22) X(23) X(24) X(25) X(26) X(27) X(28) X(29) X(30) X(31)
EACH(WIDE)
#define RUN(k) TELL(ps##k(p, q)) TELL(pd##k(pp, qq))
#endif
int main(void) {
  ALL(float, f) ALL(double, d)
#ifdef __AVX__
  float p[8] = {1, 2, NAN, 4, 0, 1, 2, INFINITY}, q[8] = {2, 1, 3, NAN, -0.0f, 1, 3, INFINITY}; double pp[4] = {1, NAN, 2, 3}, qq[4] = {1, 1, 3, 2};
  EACH(RUN)
  p[2] = pp[1] = 0; q[3] = 0; EACH(RUN)
#endif
}
