#include <stdio.h>
__thread int tls_a = 5; __thread int tls_z;
int counter = 1; static int hidden = 3;
__attribute__((visibility("hidden"))) int hid(void) { return hidden++; }
__attribute__((visibility("protected"))) int prot(void) { return hid() + 10; }
int overridden(void) { return 1; }
int call_overridden(void) { return overridden(); }
int *addr_a(void) { return &tls_a; }
int bump(void) { tls_z++; tls_a += 2; return counter += tls_a + tls_z; }
__attribute__((constructor)) static void up(void) { printf("lib up\n"); }
__attribute__((destructor)) static void down(void) { printf("lib down\n"); }
