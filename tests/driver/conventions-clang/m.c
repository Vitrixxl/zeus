#include <stdio.h>
__attribute__((preserve_most, noinline)) void pm(int *x) { *x += 1; } __attribute__((regcall, noinline)) int rc(int a, int b, int c, int d, int e, int f, int g, int h) { return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8; }
int main(void) { int x = 1; pm(&x); printf("%d %d\n", x, rc(1, 2, 3, 4, 5, 6, 7, 8)); return 0; }
