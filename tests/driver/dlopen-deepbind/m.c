#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#ifdef UNKNOWN
int flags(void);
#else
#define flags() (RTLD_LAZY | RTLD_DEEPBIND)
#endif
int main(void) { void *h = dlopen("./lib.so", flags()); if (!h) { puts(dlerror()); return 1; }
 printf("%d\n", ((int (*)(void))dlsym(h, "length"))()); fflush(stdout);
 ((void (*)(void *))dlsym(h, "drop"))(malloc(40)); return !puts("ok"); }
