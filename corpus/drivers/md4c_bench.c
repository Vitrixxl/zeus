/* Markdown to HTML. usage: md4c_bench rounds file */
#include "common.h"
#include "md4c-html.h"

static char out[1 << 22];
static size_t used;
static void put(const MD_CHAR *s, MD_SIZE n, void *u) {
  if (used + n <= sizeof out) memcpy(out + used, s, n), used += n;
}
int main(int argc, char **argv) {
  size_t n;
  unsigned char *src = load(argv[2], &n);
  for (int r = atoi(argv[1]); r--;) {
    used = 0;
    if (md_html((char *)src, n, put, NULL, MD_DIALECT_GITHUB, 0)) return 1;
  }
  printf("%zu %08x\n", used, sum(out, used));
}
