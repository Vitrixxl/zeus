// Every x86 intrinsic that zeus_ir::lower turns into ordinary operations, on random and extreme values. For round-trip.sh:
// the reference runs the real instructions.
#include <immintrin.h>
#include <stdio.h>
#include <string.h>
static unsigned long seed = 88172645463325252ul;
static unsigned long rnd(void) { seed ^= seed << 13; seed ^= seed >> 7; return seed ^= seed << 17; }
static const float FS[] = {0.0f, -0.0f, 1.0f, -1.0f, 1e30f, -1e30f, 3.5f, 2.5f, __builtin_inff(), -__builtin_inff(), __builtin_nanf(""), 1e-40f};
static const double DS[] = {0.0, -0.0, 1.5, -2.5, 3e9, -3e9, 1e300, 0.5, __builtin_inf(), -__builtin_inf(), __builtin_nan(""), 2147483647.0};
static void fill(void *p, int n, int how) {
    unsigned char *b = p;
    for (int i = 0; i < n; i++) b[i] = rnd();
    if (how == 1) for (int i = 0; i < n / 4; i++) ((float *)p)[i] = FS[rnd() % 12];
    if (how == 2) for (int i = 0; i < n / 8; i++) ((double *)p)[i] = DS[rnd() % 12];
    if (how == 3) for (int i = 0; i < n / 4; i++) ((int *)p)[i] = rnd() % 40;
    if (how == 4) for (int i = 0; i < n / 2; i++) ((short *)p)[i] = (short[]){0, 1, -1, 32767, -32768}[rnd() % 5];
    if (how == 5) memset(p, rnd() % 3 == 0 ? 0 : rnd() % 2 ? 255 : 1, n);
}
static void show(const char *name, const void *p, int n) {
    unsigned long h = 14695981039346656037ul;
    for (int i = 0; i < n; i++) h = (h ^ ((const unsigned char *)p)[i]) * 1099511628211ul;
    printf("%s %016lx\n", name, h);
}
#define T(e) do { __typeof__(e) r_ = (e); show(#e, &r_, sizeof r_); } while (0)
#define F __attribute__((target("avx2,fma,pclmul,aes,sse4.1"), noinline))
F static void ints(__m128i a, __m128i b, __m256i A, __m256i B, int n) {
    T(_mm_slli_epi16(a, 3)); T(_mm_slli_epi32(a, 33)); T(_mm_slli_epi64(a, 7)); T(_mm_srli_epi16(a, 16)); T(_mm_srli_epi32(a, 5));
    T(_mm_srai_epi16(a, 20)); T(_mm_srai_epi32(a, 4)); T(_mm_slli_epi32(a, n)); T(_mm_srai_epi16(a, n)); T(_mm_srli_epi64(a, n));
    T(_mm256_slli_epi16(A, 3)); T(_mm256_slli_epi32(A, n)); T(_mm256_srli_epi64(A, n)); T(_mm256_srai_epi32(A, n)); T(_mm256_srai_epi16(A, 2));
    T(_mm_sll_epi16(a, b)); T(_mm_srl_epi32(a, b)); T(_mm_sra_epi32(a, b)); T(_mm256_sll_epi64(A, b)); T(_mm256_sra_epi16(A, b));
    __m128i c = _mm_cvtsi32_si128(n); T(_mm_sll_epi32(a, c)); T(_mm256_srl_epi16(A, c)); T(_mm256_sra_epi32(A, c));
    T(_mm_sllv_epi32(a, b)); T(_mm256_srlv_epi64(A, B)); T(_mm256_srav_epi32(A, B)); T(_mm256_sllv_epi32(A, B)); T(_mm_srlv_epi64(a, b));
    T(_mm_avg_epu8(a, b)); T(_mm_avg_epu16(a, b)); T(_mm256_avg_epu8(A, B)); T(_mm256_avg_epu16(A, B));
    T(_mm_sign_epi8(a, b)); T(_mm_sign_epi16(a, b)); T(_mm256_sign_epi32(A, B)); T(_mm256_sign_epi8(A, B));
    T(_mm_mulhrs_epi16(a, b)); T(_mm256_mulhrs_epi16(A, B));
    T(_mm_hadd_epi16(a, b)); T(_mm_hadd_epi32(a, b)); T(_mm_hadds_epi16(a, b)); T(_mm_hsub_epi16(a, b)); T(_mm_hsubs_epi16(a, b)); T(_mm_hsub_epi32(a, b));
    T(_mm256_hadd_epi16(A, B)); T(_mm256_hadd_epi32(A, B)); T(_mm256_hadds_epi16(A, B)); T(_mm256_hsub_epi32(A, B)); T(_mm256_hsubs_epi16(A, B));
    T(_mm_testz_si128(a, b)); T(_mm_testc_si128(a, b)); T(_mm_testnzc_si128(a, b)); T(_mm256_testz_si256(A, B)); T(_mm256_testc_si256(A, B)); T(_mm256_testnzc_si256(A, B));
    T(_mm_blendv_epi8(a, b, c)); T(_mm256_blendv_epi8(A, B, _mm256_xor_si256(A, B))); T(_mm_lddqu_si128(&a)); T(_mm256_lddqu_si256(&A));
    T(_mm_clmulepi64_si128(a, b, 0x01)); T(_mm_aesenc_si128(a, b));
    int mem[8] = {1, 2, 3, 4, 5, 6, 7, 8};
    T(_mm_maskload_epi32(mem, b)); T(_mm256_maskload_epi64((long long *)mem, B)); T(_mm256_maskload_epi32(mem, B));
    _mm256_maskstore_epi32(mem, B, A); show("maskstore", mem, 32); _mm_maskstore_epi64((long long *)mem, b, a); show("maskstore", mem, 32);
}
F static void floats(__m128 a, __m128 b, __m256 A, __m256 B, __m128d d, __m128d e, __m256d D, __m256d E, __m128i i, __m256i I) {
    T(_mm_comieq_ss(a, b)); T(_mm_comilt_ss(a, b)); T(_mm_comile_ss(a, b)); T(_mm_comigt_ss(a, b)); T(_mm_comige_ss(a, b)); T(_mm_comineq_ss(a, b));
    T(_mm_ucomieq_sd(d, e)); T(_mm_ucomilt_sd(d, e)); T(_mm_ucomile_sd(d, e)); T(_mm_ucomigt_sd(d, e)); T(_mm_ucomige_sd(d, e)); T(_mm_ucomineq_sd(d, e));
    T(_mm256_min_ps(A, B)); T(_mm256_max_ps(A, B)); T(_mm256_min_pd(D, E)); T(_mm256_max_pd(D, E));
    T(_mm_testz_ps(a, b)); T(_mm_testc_ps(a, b)); T(_mm256_testnzc_ps(A, B)); T(_mm256_testz_pd(D, E)); T(_mm256_testc_pd(D, E)); T(_mm_testnzc_pd(d, e));
    T(_mm_cvtpd_epi32(d)); T(_mm_cvttpd_epi32(d)); T(_mm256_cvtpd_epi32(D)); T(_mm256_cvttpd_epi32(D)); T(_mm256_cvtps_epi32(A)); T(_mm256_cvttps_epi32(A));
    T(_mm_blendv_ps(a, b, _mm_castsi128_ps(i))); T(_mm256_blendv_pd(D, E, _mm256_castsi256_pd(I))); T(_mm256_blendv_ps(A, B, _mm256_castsi256_ps(I)));
    T(_mm_permutevar_ps(a, i)); T(_mm256_permutevar_ps(A, I)); T(_mm256_permutevar_pd(D, I)); T(_mm_permutevar_pd(d, i)); T(_mm256_permutevar_ps(A, _mm256_setr_epi32(3, 2, 1, 0, 1, 1, 2, 7)));
    T(_mm_rcp_ps(a)); T(_mm_rcp_ss(a)); T(_mm256_rsqrt_ps(A)); T(_mm256_rcp_ps(A)); T(_mm_rsqrt_ss(b));
    float mem[8] = {1, 2, 3, 4, 5, 6, 7, 8}; T(_mm_maskload_ps(mem, i)); T(_mm256_maskload_ps(mem, I)); _mm256_maskstore_ps(mem, I, A); show("maskstore", mem, 32);
}
// Only finite values: which NaN comes out of an operation with two of them is up to the compiler.
F static void sums(__m128 a, __m128 b, __m256 A, __m256 B, __m128d d, __m128d e, __m256d D, __m256d E) {
    T(_mm_hadd_ps(a, b)); T(_mm_hsub_ps(a, b)); T(_mm_hadd_pd(d, e)); T(_mm_hsub_pd(d, e)); T(_mm256_hadd_ps(A, B)); T(_mm256_hsub_ps(A, B)); T(_mm256_hadd_pd(D, E)); T(_mm256_hsub_pd(D, E));
    T(_mm_addsub_ps(a, b)); T(_mm_addsub_pd(d, e)); T(_mm256_addsub_ps(A, B)); T(_mm256_addsub_pd(D, E));
    T(_mm_fmaddsub_ps(a, b, a)); T(_mm256_fmaddsub_pd(D, E, D)); T(_mm256_fmsubadd_ps(A, B, A)); T(_mm_cvtpd_ps(d)); T(_mm256_cvtpd_ps(D)); T(_mm_cvtsd_ss(a, d));
}
F int main(void) {
    for (int k = 0; k < 60; k++) {
        __m256i A, B; __m256 P, Q; __m256d D, E;
        fill(&A, 32, k % 6); fill(&B, 32, (int[]){0, 3, 4, 5}[k % 4]); fill(&P, 32, 1); fill(&Q, 32, 1); fill(&D, 32, 2); fill(&E, 32, 2);
        ints(_mm256_castsi256_si128(A), _mm256_castsi256_si128(B), A, B, k);
        floats(_mm256_castps256_ps128(P), _mm256_castps256_ps128(Q), P, Q, _mm256_castpd256_pd128(D), _mm256_castpd256_pd128(E), D, E, _mm256_castsi256_si128(A), A);
        for (int i = 0; i < 8; i++) ((float *)&P)[i] = (int)rnd() / 1024.0f, ((float *)&Q)[i] = (short)rnd() / 256.0f;
        for (int i = 0; i < 4; i++) ((double *)&D)[i] = (int)rnd() / 1024.0, ((double *)&E)[i] = (long)rnd() / 1e9;
        sums(_mm256_castps256_ps128(P), _mm256_castps256_ps128(Q), P, Q, _mm256_castpd256_pd128(D), _mm256_castpd256_pd128(E), D, E);
    }
}
