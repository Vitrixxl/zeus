// Calls the functions of a module of small.rs on each input and compares what they do with what they must do.
#define _GNU_SOURCE
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#define ARENA 256
typedef struct { unsigned long x, y; unsigned char mem[ARENA]; } In;
typedef struct { unsigned long run, sure, ret; unsigned char ok[ARENA / 8], mem[ARENA]; } Out;
extern void *table[];
extern long call_it(void *f, long x, long y, void *p, void *q);
extern int clobbered;
__asm__(".globl call_it\ncall_it:\n push %rbx\n push %rbp\n push %r12\n push %r13\n push %r14\n push %r15\n sub $8, %rsp\n"
        " mov %rdi, %rax\n mov %rsi, %rdi\n mov %rdx, %rsi\n mov %rcx, %rdx\n mov %r8, %rcx\n"
        " mov $0x5aa1, %rbx\n mov $0x5aa2, %rbp\n mov $0x5aa3, %r12\n mov $0x5aa4, %r13\n mov $0x5aa5, %r14\n mov $0x5aa6, %r15\n call *%rax\n"
        " sub $0x5aa1, %rbx\n sub $0x5aa2, %rbp\n sub $0x5aa3, %r12\n sub $0x5aa4, %r13\n sub $0x5aa5, %r14\n sub $0x5aa6, %r15\n"
        " or %rbp, %rbx\n or %r12, %rbx\n or %r13, %rbx\n or %r14, %rbx\n or %r15, %rbx\n setne %bl\n movzbl %bl, %ebx\n mov %ebx, clobbered(%rip)\n"
        " add $8, %rsp\n pop %r15\n pop %r14\n pop %r13\n pop %r12\n pop %rbp\n pop %rbx\n ret\n"
        ".section .note.GNU-stack,\"\",@progbits\n.text\n");
int clobbered;
static volatile int at, in;
static void dead(int s) {
    char b[64];
    int n = snprintf(b, sizeof b, "%d %d signal %d\n", at, in, s);
    fflush(stdout);
    write(1, b, n);
    _exit(0);
}
int main(int argc, char **argv) {
    static char buffer[1 << 16];
    setvbuf(stdout, buffer, _IOFBF, sizeof buffer);
    FILE *f = fopen(argv[1], "rb");
    int h[2];
    if (!f || fread(h, 4, 2, f) != 2) return 9;
    In *is = malloc(h[1] * sizeof *is);
    Out *os = malloc(h[1] * sizeof *os);
    if (fread(is, sizeof *is, h[1], f) != h[1]) return 9;
    static char stack[1 << 16];
    sigaltstack(&(stack_t){.ss_sp = stack, .ss_size = sizeof stack}, 0);
    struct sigaction sa = {.sa_handler = dead, .sa_flags = SA_ONSTACK};
    for (int s = 0; s < 5; s++) sigaction((int[]){SIGSEGV, SIGILL, SIGFPE, SIGBUS, SIGALRM}[s], &sa, 0);
    alarm(10);
    static _Alignas(64) unsigned char m[ARENA + 128];
    for (int k = argc > 2 ? atoi(argv[2]) : 0; k < h[0]; k++) {
        unsigned q[2];
        fseek(f, 8 + h[1] * sizeof *is + (long)k * (8 + h[1] * sizeof *os), SEEK_SET);
        if (fread(q, 4, 2, f) != 2 || fread(os, sizeof *os, h[1], f) != h[1]) return 9;
        at = k;
        for (int i = 0; i < h[1]; i++) {
            Out *o = &os[i];
            if (!o->run) continue;
            in = i;
            memset(m, 0xc5, sizeof m);
            memcpy(m + 64, is[i].mem, ARENA);
            unsigned long r = call_it(table[k], is[i].x, is[i].y, m + 64, m + 64 + q[0]);
            __asm__("vzeroupper");
            if (clobbered) { printf("%d %d a register is lost\n", k, i); break; }
            if (o->sure && r != o->ret) { printf("%d %d returns %lx, not %lx\n", k, i, r, o->ret); break; }
            int b = -64;
            for (; b < ARENA + 64; b++)
                if (b < 0 || b >= ARENA ? m[b + 64] != 0xc5 : (o->ok[b / 8] >> b % 8 & 1) && m[b + 64] != o->mem[b]) break;
            if (b < ARENA + 64) { printf("%d %d byte %d is %02x, not %02x\n", k, i, b, m[b + 64], b < 0 || b >= ARENA ? 0xc5 : o->mem[b]); break; }
        }
    }
    puts("done");
    return 0;
}
