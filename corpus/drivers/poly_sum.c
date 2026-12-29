#undef fprintf
#include <math.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>

static double sum, weighted, largest;
static long count;
static unsigned long bits;

static void show(void) {
  printf("values %ld sum %.9e weighted %.9e largest %.9e\n", count, sum, weighted, largest);
  if (getenv("POLY_BITS")) printf("bits %016lx\n", bits);
}

int poly_out(FILE *f, const char *format, ...) {
  va_list a;
  if (format[0] != '%') return 0;
  va_start(a, format);
  double v = format[1] == 'd' ? va_arg(a, int) : format[1] == 's' ? 0 : va_arg(a, double);
  va_end(a);
  if (!count++) atexit(show);
  unsigned long u;
  memcpy(&u, &v, 8);
  bits = (bits ^ u) * 1099511628211ul;
  sum += v;
  weighted += v * (1 + count % 1021);
  largest = fmax(largest, fabs(v));
  return 0;
}
