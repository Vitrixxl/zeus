/* usage: hash_bench rounds file. Long and short messages. */
#include "common.h"
#ifdef BLAKE3
#include "blake3.h"
static uint64_t hash(const void *p, size_t n, uint64_t s) {
  blake3_hasher h;
  uint64_t r;
  blake3_hasher_init(&h);
  blake3_hasher_update(&h, &s, 8);
  blake3_hasher_update(&h, p, n);
  blake3_hasher_finalize(&h, (uint8_t *)&r, 8);
  return r;
}
#else
#define XXH_INLINE_ALL
#include "xxhash.h"
static uint64_t hash(const void *p, size_t n, uint64_t s) { return XXH3_64bits_withSeed(p, n, s) ^ XXH64(p, n, s) ^ XXH32(p, n, s); }
#endif
int main(int argc, char **argv) {
  size_t n;
  unsigned char *src = load(argv[2], &n);
  uint64_t h = 0;
  for (int r = atoi(argv[1]); r--;) {
    h = hash(src, n, h);
    for (size_t i = 0; i + 300 < n; i += 37 + h % 200) h += hash(src + i, h % 256, h);
  }
  printf("%016llx\n", (unsigned long long)h);
}
