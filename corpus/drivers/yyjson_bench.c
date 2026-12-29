/* Parses, walks and writes JSON. usage: yyjson_bench rounds file */
#include "common.h"
#include "yyjson.h"

static double total;
static long nodes;
static void walk(yyjson_val *v) {
  size_t i, n;
  yyjson_val *k, *x;
  nodes++;
  if (yyjson_is_num(v)) total += yyjson_get_num(v);
  else if (yyjson_is_arr(v)) { yyjson_arr_foreach(v, i, n, x) walk(x); }
  else if (yyjson_is_obj(v)) { yyjson_obj_foreach(v, i, n, k, x) { nodes += yyjson_get_len(k); walk(x); } }
}
int main(int argc, char **argv) {
  size_t n, m = 0;
  unsigned char *src = load(argv[2], &n);
  uint32_t h = 0;
  for (int r = atoi(argv[1]); r--;) {
    yyjson_doc *d = yyjson_read((char *)src, n, 0);
    if (!d) return 1;
    walk(yyjson_doc_get_root(d));
    char *s = yyjson_write(d, 0, &m);
    h = sum(s, m);
    free(s);
    yyjson_doc_free(d);
  }
  printf("%ld %.6f %zu %08x\n", nodes, total, m, h);
}
