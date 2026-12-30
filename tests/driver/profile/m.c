#include <stdio.h>
#include <stdlib.h>
static int hot(int x) { if (x % 100 == 99) return x / 3; return x + 1; }
int main(int c, char **v) { long s = 0; int n = c > 1 ? atoi(v[1]) : 1000; for (int i = 0; i < n; i++) s += hot(i); printf("%ld\n", s); return 0; }
