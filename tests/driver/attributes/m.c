#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int real_x = 4; extern int al_x __attribute__((alias("real_x")));
static int real_f(int a) { return a * 3; } int al_f(int) __attribute__((alias("real_f")));
int wk(void) __attribute__((weak)); int wk_def(void) __attribute__((weak)); int wk_def(void) { return 9; }
extern int wk_var __attribute__((weak));
static int f1(void) { return 11; } static int f2(void) { return 22; }
static void *res(void) { __builtin_cpu_init(); return __builtin_cpu_supports("sse2") ? (void *)f2 : (void *)f1; }
int ifn(void) __attribute__((ifunc("res")));
struct e { const char *n; int v; };
#define REG(N, V) static const struct e N __attribute__((used, section("my_sec"), aligned(8))) = { #N, V }
REG(one, 1); REG(two, 2); REG(three, 3);
extern const struct e __start_my_sec[], __stop_my_sec[];
__attribute__((constructor(101))) static void c1(void) { puts("c101"); }
__attribute__((constructor(200))) static void c2(void) { puts("c200"); }
__attribute__((constructor)) static void c3(void) { puts("c"); }
__attribute__((destructor(101))) static void d1(void) { puts("d101"); }
__attribute__((destructor)) static void d3(void) { puts("d"); }
__attribute__((section(".text.special"), noinline)) int sp(int x) { return x ^ 5; }
static void clean(int *p) { printf("clean %d\n", *p); }
__attribute__((aligned(64))) static char al[3]; _Alignas(4096) static char pg[10];
typedef int (*fp)(void); static fp volatile vf = ifn;
int main(void) {
 al_x = 8; printf("%d %d %d %d %d\n", real_x, al_f(5), wk ? 1 : 0, wk_def(), &wk_var != 0);
 printf("%d %d\n", ifn(), vf()); int s = 0; for (const struct e *p = __start_my_sec; p < __stop_my_sec; p++) s += p->v + strlen(p->n);
 printf("sec %d %d\n", (int)(__stop_my_sec - __start_my_sec), s); { int k __attribute__((cleanup(clean))) = sp(3); k++; }
 printf("%d %d\n", (int)((size_t)al % 64), (int)((size_t)pg % 4096)); return 0; }
