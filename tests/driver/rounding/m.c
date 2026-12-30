#include <fenv.h>
#include <math.h>
#include <stdio.h>
#pragma STDC FENV_ACCESS ON
__attribute__((noinline)) double dv(double a, double b) { return a / b; }
int main(void) {
  fesetround(FE_UPWARD); double u = dv(1, 3); fesetround(FE_DOWNWARD); double d = dv(1, 3); fesetround(FE_TONEAREST);
  feclearexcept(FE_ALL_EXCEPT); volatile double z = dv(1, 0); printf("%d %d %d\n", u > d, fetestexcept(FE_DIVBYZERO) != 0, isinf(z)); return 0;
}
