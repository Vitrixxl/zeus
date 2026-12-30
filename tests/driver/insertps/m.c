#include <smmintrin.h>
#include <stdio.h>
#include <string.h>
/* The 256 ways to put a lane of one vector in another, of values and of a vector in memory. */
static float in[8] = {1.5f, -2.25f, 3.75f, -0.0f, 5, 6, 7, 8};
static unsigned long long sum = 1;
__attribute__((noinline)) static void mix(__m128 r) { unsigned char c[16]; memcpy(c, &r, 16); for (int i = 0; i < 16; i++) sum = (sum ^ c[i]) * 0x100000001b3ull; }
#define ONE(k) mix(_mm_insert_ps(a, b, k)); mix(_mm_insert_ps(b, _mm_loadu_ps(in + 1), k)); mix(_mm_insert_ps(a, a, k)); mix(_mm_insert_ps(a, _mm_set_ss(in[k & 7]), k & 63));
#define FOUR(k) ONE(k) ONE(k + 1) ONE(k + 2) ONE(k + 3)
#define MORE(k) FOUR(k) FOUR(k + 4) FOUR(k + 8) FOUR(k + 12) printf("%d %llx\n", k, sum);
__attribute__((noinline)) void all(__m128 a, __m128 b) {
  MORE(0) MORE(16) MORE(32) MORE(48) MORE(64) MORE(80) MORE(96) MORE(112) MORE(128) MORE(144) MORE(160) MORE(176) MORE(192) MORE(208) MORE(224) MORE(240)
}
int main(void) { all(_mm_loadu_ps(in), _mm_loadu_ps(in + 4)); }
