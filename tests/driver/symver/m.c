#include <stdio.h>
#include <dlfcn.h>
int f(void); int g(void); int fo(void); __asm__(".symver fo,f@V1");
int main(void) { printf("%d %d %d %d\n", f(), fo(), g(), dlsym(RTLD_DEFAULT, "helper") != 0); return 0; }
