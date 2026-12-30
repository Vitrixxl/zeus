#include <stdio.h>
int old_f(void) { return 1; } int new_f(void) { return 2; }
__asm__(".symver old_f,f@V1"); __asm__(".symver new_f,f@@V2");
int helper(void) { return 7; } int g(void) { return helper(); }
