// lodepng: encode and decode a picture made of gradients, flat areas and noise. usage: png_bench size
#include "common.h"
#include "lodepng.h"

int main(int, char **argv) {
  unsigned n = atoi(argv[1]), w, h;
  std::vector<unsigned char> img(n * n * 4), png, back;
  for (unsigned y = 0; y < n; y++)
    for (unsigned x = 0; x < n; x++) {
      unsigned char *p = &img[(y * n + x) * 4];
      p[0] = x * 255 / n, p[1] = y * 255 / n, p[2] = (x / 32 + y / 32) % 2 ? 200 : x ^ y, p[3] = 255;
      if (x > n / 2 && y > n / 2) p[1] = rnd() & 15;
    }
  if (lodepng::encode(png, img, n, n)) return 1;
  for (int r = 0; r < 4; r++) {
    back.clear();
    if (lodepng::decode(back, w, h, png) || back != img) return 2;
  }
  printf("%zu %08x\n", png.size(), sum(png.data(), png.size()));
}
