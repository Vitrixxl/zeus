#include <stdio.h>
static int gotoasm(int x) { __asm__ goto("test %0,%0\n jz %l[zero]" : : "r"(x) : "cc" : zero); return 1; zero: return 0; }
int main(void) { printf("%d %d\n", gotoasm(0), gotoasm(4)); return 0; }
