/* Small helpers shared by the drivers: they only load data, call the library and print checksums. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char *load(const char *path, size_t *n) {
  FILE *f = fopen(path, "rb");
  if (!f) { perror(path); exit(1); }
  fseek(f, 0, SEEK_END);
  *n = ftell(f);
  rewind(f);
  unsigned char *p = (unsigned char *)malloc(*n + 1);
  if (fread(p, 1, *n, f) != *n) exit(1);
  p[*n] = 0;
  fclose(f);
  return p;
}

static uint32_t sum(const void *data, size_t n) {
  const unsigned char *p = (const unsigned char *)data;
  uint32_t h = 2166136261u;
  while (n--) h = (h ^ *p++) * 16777619u;
  return h;
}

static uint64_t seed = 88172645463325252ull;
static inline uint64_t rnd(void) {
  seed ^= seed << 13;
  seed ^= seed >> 7;
  seed ^= seed << 17;
  return seed;
}
