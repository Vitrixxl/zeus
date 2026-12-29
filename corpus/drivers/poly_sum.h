/* PolyBench prints every live-out array: replace the printing by weighted sums, much cheaper than the kernels. */
#include <stdio.h>
int poly_out(FILE *, const char *, ...);
#define fprintf poly_out
