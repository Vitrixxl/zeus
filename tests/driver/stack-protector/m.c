#include <stdio.h>
#include <string.h>
__attribute__((noinline)) void f(const char *s) { char b[8]; strcpy(b, s); printf("%s\n", b); } int main(int c, char **v) { f("ok"); char big[64]; memset(big, 'A', 40); big[40] = 0; f(big); return 0; }
