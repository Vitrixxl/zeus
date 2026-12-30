#include <stdio.h>
/* `table` and `helper` are in an archive, and only the text of the assembly speaks of them. */
int read_table(int i) { int r; __asm__("lea table(%%rip), %%rcx\n\tmovl (%%rcx,%q1,4), %0" : "=r"(r) : "r"((long)i) : "rcx"); return r; }
int call_helper(int x) { int r; __asm__ volatile("sub $136, %%rsp\n\tcall helper@PLT\n\tadd $136, %%rsp" : "=a"(r) : "D"(x) : "rcx", "rdx", "rsi", "r8", "r9", "r10", "r11", "memory", "cc"); return r; }
/* b.c has its own `mine`. */
static int mine __attribute__((used)) = 11;
int mine_a(void) { int r; __asm__("movl mine(%%rip), %0" : "=r"(r)); return r; }
int mine_b(void), here(void);
__attribute__((used)) static int only_here(void) { return 5; }
int here(void) { int r; __asm__ volatile("sub $136, %%rsp\n\tcall only_here\n\tadd $136, %%rsp" : "=a"(r) : : "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11", "memory", "cc"); return r; }
int main(void) { printf("%d %d %d %d %d\n", read_table(2), call_helper(4), mine_a(), mine_b(), here()); return 0; }
