#include <stdint.h>
#include <stdio.h>
#include <string.h>
typedef void F(void*, const void*);
extern F *const orig[], *const zeus[];
extern const char *const names[];
extern const int count;
static uint64_t seed = 88172645463325252ull;
static uint64_t rnd(void) { seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17; return seed; }
static _Alignas(64) unsigned char in[2048], a[2048], b[2048];
static void fill(int k) {
    static const uint32_t f32[] = {0, 0x80000000, 0x3f800000, 0xbf800000, 0x7f800000, 0xff800000, 0x7fc00000, 0x4f000000, 0xcf000000, 0x4effffff,
        0x5f000000, 0x3effffff, 0x3f000000, 0xbf000000, 0x4b000001, 1, 0x80000001, 0x00800000, 0x40200000, 0xc0200000, 0x7f7fffff, 0x477fe000, 0x4f800000,
        0x477fefff, 0x33000001, 0x387fe000};
    static const uint64_t f64[] = {0, 1ull << 63, 0x3ff0000000000000, 0xbff8000000000000, 0x7ff0000000000000, 0xfff0000000000000, 0x7ff8000000000000,
        0x41dfffffffc00000, 0xc1e0000000000000, 0x43e0000000000000, 0xc3e0000000000000, 0x43f0000000000000, 0x3fdfffffffffffff, 0x4330000000000001,
        0x4004000000000000, 1, 0x41efffffffe00000, 0x47efffffe0000000, 0x40effc0000000000, 0x3f10020000000001, 0x7fefffffffffffff};
    static const uint16_t f16[] = {0, 0x8000, 0x3c00, 0xbe00, 0x7c00, 0xfc00, 0x7e00, 1, 0x8001, 0x03ff, 0x0400, 0x7bff, 0x3800, 0x4100, 0x7f80, 0xff80, 0x3f80, 0x7fc0};
    for (int i = 0; i < 2048; i += 8) {
        uint64_t r = rnd(), v = r;
        switch (k % 9) {
        case 1: { uint32_t x[2] = {f32[r % 26], f32[(r >> 32) % 26]}; memcpy(&v, x, 8); break; }
        case 2: v = f64[r % 21]; break;
        case 3: { uint16_t x[4]; for (int j = 0; j < 4; j++) x[j] = f16[(r >> 16 * j) % 18]; memcpy(&v, x, 8); break; }
        case 4: { uint32_t x[2] = {r % 9 - 4, (r >> 32) % 9 - 4}; memcpy(&v, x, 8); break; }
        case 5: v = r % 7 == 0 ? rnd() : r % 5 - 2; break;
        case 6: for (int j = 0; j < 8; j++) ((unsigned char*)&v)[j] = "\x00\x01\x7f\x80\xff\xfe\x40\x02"[(r >> 8 * j) & 7]; break;
        case 7: v = k & 16 ? ~0ull : 0; break;
        case 8: v = r & rnd() & rnd(); break;
        }
        memcpy(in + i, &v, 8);
    }
}
int main(void) {
    int bad = 0;
    for (int f = 0; f < count; f++) {
        for (int k = 0; k < 90; k++) {
            fill(k);
            memset(a, 0x5a, sizeof a);
            memset(b, 0x5a, sizeof b);
            orig[f](a, in);
            zeus[f](b, in);
            if (!memcmp(a, b, sizeof a)) continue;
            int i = 0;
            while (a[i] == b[i]) i++;
            i &= ~15;
            printf("%d: %s: input %d, byte %d\n  llvm", f, names[f], k, i);
            for (int j = 0; j < 32; j++) printf(" %02x", a[i + j]);
            printf("\n  zeus");
            for (int j = 0; j < 32; j++) printf(" %02x", b[i + j]);
            for (int o = 0; o < 768; o += 256) { printf("\n  in%d ", o / 256); for (int j = 0; j < 32; j++) printf(" %02x", in[o + j]); }
            printf("\n");
            bad++;
            break;
        }
    }
    return bad != 0;
}
