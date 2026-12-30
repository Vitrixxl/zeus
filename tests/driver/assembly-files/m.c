#include <stdio.h>
long sum(long, long); extern int two; long seen;
__attribute__((naked)) void back(void) { __asm__("mov %rax, seen(%rip)\n ret"); }
int main(void) { printf("%ld %d ", sum(3, 4), two); printf("%ld\n", *(volatile long *)&seen); return 0; }
