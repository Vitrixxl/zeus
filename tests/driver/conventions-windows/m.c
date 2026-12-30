#include <stdio.h>
__attribute__((ms_abi, noinline)) long ms(long a, double b, long c, long d, long e, float f) { return a + (long)b * 10 + c * 100 + d * 1000 + e * 10000 + (long)f * 100000; }
__attribute__((ms_abi, noinline)) int msv(int n, ...) { __builtin_ms_va_list v; __builtin_ms_va_start(v, n); int s = 0; while (n--) s += __builtin_va_arg(v, int); __builtin_ms_va_end(v); return s; }
int main(void) { printf("%ld %d\n", ms(1, 2, 3, 4, 5, 6), msv(3, 7, 8, 9)); return 0; }
