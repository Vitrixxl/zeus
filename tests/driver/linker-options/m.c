#include <stdio.h>
int wrapped(int); int __real_wrapped(int); int __wrap_wrapped(int x) { return __real_wrapped(x) * 100; } int plain(void); int aliased(void); extern char absval[]; extern char __executable_start[], etext[], edata[], end[]; extern int maybe(void) __attribute__((weak)); int get(void);
int main(void) { printf("%d %d %d %d %d %d %d\n", wrapped(1), plain(), aliased(), (int)(long)absval, end > edata, maybe ? 1 : 0, get()); return 0; }
