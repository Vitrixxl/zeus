/* Compresses and decompresses files, with one library per build. usage: codec level rounds file... */
#include "common.h"

#if defined ZLIB
#include <zlib.h>
static size_t bound(size_t n) { return compressBound(n); }
static size_t pack(void *d, size_t cap, const void *s, size_t n, int level) {
  uLongf m = cap;
  return compress2(d, &m, s, n, level) == Z_OK ? m : 0;
}
static size_t unpack(void *d, size_t cap, const void *s, size_t n) {
  uLongf m = cap;
  return uncompress(d, &m, s, n) == Z_OK ? m : 0;
}
#elif defined ZSTD
#include <zstd.h>
static size_t bound(size_t n) { return ZSTD_compressBound(n); }
static size_t pack(void *d, size_t cap, const void *s, size_t n, int level) { return ZSTD_compress(d, cap, s, n, level); }
static size_t unpack(void *d, size_t cap, const void *s, size_t n) { return ZSTD_decompress(d, cap, s, n); }
#elif defined LZ4
#include <lz4.h>
#include <lz4hc.h>
static size_t bound(size_t n) { return LZ4_compressBound(n); }
static size_t pack(void *d, size_t cap, const void *s, size_t n, int level) {
  return level ? LZ4_compress_HC(s, d, n, cap, level) : LZ4_compress_default(s, d, n, cap);
}
static size_t unpack(void *d, size_t cap, const void *s, size_t n) { return LZ4_decompress_safe(s, d, n, cap); }
#elif defined BROTLI
#include <brotli/decode.h>
#include <brotli/encode.h>
static size_t bound(size_t n) { return BrotliEncoderMaxCompressedSize(n) + 64; }
static size_t pack(void *d, size_t cap, const void *s, size_t n, int level) {
  return BrotliEncoderCompress(level, 22, BROTLI_MODE_GENERIC, n, s, &cap, d) ? cap : 0;
}
static size_t unpack(void *d, size_t cap, const void *s, size_t n) {
  return BrotliDecoderDecompress(n, s, &cap, d) == BROTLI_DECODER_RESULT_SUCCESS ? cap : 0;
}
#endif

int main(int argc, char **argv) {
  int level = atoi(argv[1]), rounds = atoi(argv[2]), unpacks = atoi(argv[3]);
  for (int i = 4; i < argc; i++) {
    size_t n, m = 0, k = 0;
    unsigned char *src = load(argv[i], &n), *zip = malloc(bound(n)), *back = malloc(n + 1);
    for (int r = 0; r < rounds; r++) m = pack(zip, bound(n), src, n, level);
    for (int r = 0; r < unpacks; r++) k = unpack(back, n, zip, m);
    if (k != n || memcmp(src, back, n)) return puts("round trip failed"), 1;
    printf("%zu -> %zu %08x\n", n, m, sum(zip, m));
    free(src), free(zip), free(back);
  }
}
