#include <stdio.h>
#include <stdint.h>
#include <string.h>
__asm__(".text\n.globl asm_add\n.type asm_add,@function\nasm_add:\n lea (%rdi,%rsi),%rax\n ret\n.size asm_add,.-asm_add\n.data\n.globl asm_var\nasm_var: .long 77\n.text\n");
long asm_add(long, long); extern int asm_var;
int c_from_asm(int x) { return x * 7; }
__asm__(".globl tramp\ntramp:\n sub $8,%rsp\n call c_from_asm@PLT\n add $8,%rsp\n inc %eax\n ret\n"); int tramp(int);
static inline uint32_t rol(uint32_t x, int n) { __asm__("roll %%cl,%0" : "+r"(x) : "c"(n) : "cc"); return x; }
static inline void cpuid(uint32_t l, uint32_t *a, uint32_t *b, uint32_t *c, uint32_t *d) { __asm__ volatile("cpuid" : "=a"(*a), "=b"(*b), "=c"(*c), "=d"(*d) : "a"(l), "c"(0)); }
static uint64_t mul128(uint64_t a, uint64_t b, uint64_t *hi) { uint64_t lo; __asm__("mulq %3" : "=a"(lo), "=d"(*hi) : "a"(a), "rm"(b) : "cc"); return lo; }
static int flag(unsigned a, unsigned b) { int c; __asm__("cmp %2,%1" : "=@ccb"(c) : "r"(a), "r"(b)); return c; }
static void *cpy(void *d, const void *s, size_t n) { void *r = d; __asm__ volatile("rep movsb" : "+D"(d), "+S"(s), "+c"(n) : : "memory"); return r; }
static int xadd(int *p, int v) { __asm__ volatile("lock; xaddl %0,%1" : "+r"(v), "+m"(*p) : : "memory", "cc"); return v; }
static double sq(double x) { __asm__("sqrtsd %1,%0" : "=x"(x) : "xm"(x)); return x; }
static long double ld(long double x) { __asm__("fsqrt" : "+t"(x)); return x; }
static int loop(int n) { int r; __asm__("xor %0,%0\n1: add %1,%0\n dec %1\n jnz 1b" : "=&r"(r), "+r"(n) : : "cc"); return r; }
register unsigned long rsp_ __asm__("rsp");
int main(void);
static int here(void) { char *p; __asm__("lea 0(%%rip), %0" : "=r"(p)); return p > (char *)main - 100000 && p < (char *)main + 100000; }
int main(void) { printf("%d ", here()); uint32_t a, b, c, d; char v[13] = {0}; cpuid(0, &a, &b, &c, &d); memcpy(v, &b, 4); memcpy(v + 4, &d, 4); memcpy(v + 8, &c, 4); printf("%d\n", (int)strlen(v));
 uint64_t hi, lo = mul128(1ull << 63, 6, &hi); char buf[8]; cpy(buf, "abcdefg", 8); int z = 5;
 printf("%ld %d %d %u %llu %llu %d %d %s %d %d\n", asm_add(3, 4), asm_var, tramp(6), rol(0x80000001, 4), (unsigned long long)lo, (unsigned long long)hi, flag(1, 2), flag(2, 1), buf, xadd(&z, 3), z);
 printf("%.3f %.3Lf %d %d\n", sq(2), ld(3), loop(10), rsp_ != 0);
 __asm__ volatile("# %a0 %c1 %P2" : : "p"(&asm_var), "i"(4), "i"(8)); return 0; }
