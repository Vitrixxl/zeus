/* Decodes a JPEG, halves it, encodes it as PNG, decodes that. usage: stb_bench rounds file.jpg */
#include "common.h"
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

int main(int argc, char **argv) {
  size_t n;
  unsigned char *src = load(argv[2], &n);
  uint32_t h = 0;
  int w, k, c, len;
  long total = 0;
  for (int r = atoi(argv[1]); r--;) {
    unsigned char *img = stbi_load_from_memory(src, n, &w, &k, &c, 3);
    if (!img) return 1;
    int w2 = w / 2, k2 = k / 2;
    unsigned char *small = malloc(w2 * k2 * 3);
    for (int y = 0; y < k2; y++)
      for (int x = 0; x < w2 * 3; x++) {
        const unsigned char *p = img + 2 * y * w * 3 + x / 3 * 6 + x % 3;
        small[y * w2 * 3 + x] = (p[0] + p[3] + p[w * 3] + p[w * 3 + 3] + 2) / 4;
      }
    unsigned char *png = stbi_write_png_to_mem(small, w2 * 3, w2, k2, 3, &len);
    unsigned char *back = stbi_load_from_memory(png, len, &w, &k, &c, 3);
    if (!back || memcmp(back, small, w2 * k2 * 3)) return 2;
    h = sum(img, 1000);
    for (int i = 0; i < w2 * k2 * 3; i++) total += small[i];
    free(img), free(small), free(png), free(back);
  }
  printf("%d %d %08x %ld\n", w, k, h, total);
}
