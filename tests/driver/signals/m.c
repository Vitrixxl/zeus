#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/mman.h>
static sigjmp_buf sb; static jmp_buf jb; static volatile sig_atomic_t got; static volatile int depth;
static void segv(int s, siginfo_t *i, void *u) { got = s; siglongjmp(sb, (long)i->si_addr == 0x10 ? 2 : 3); }
static void alrm(int s) { got++; }
static __attribute__((noinline)) int rec(int n) { depth++; if (n == 0) longjmp(jb, 7); return rec(n - 1) + 1; }
static int cmp(const void *a, const void *b) { return *(int *)a - *(int *)b; }
int main(void) { struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_sigaction = segv; sa.sa_flags = SA_SIGINFO; sigaction(SIGSEGV, &sa, 0);
 int r = sigsetjmp(sb, 1); int volatile cnt = 5; if (!r) { cnt = 6; *(volatile int *)0x10 = 1; } printf("%d %d %d\n", r, cnt, got);
 char *p = mmap(0, 4096, PROT_READ, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0); volatile int before = 1; r = sigsetjmp(sb, 1); if (!r) { before = 2; p[5] = 1; before = 3; } printf("%d %d\n", r, before);
 int arr[] = {5, 3, 9, 1}; int j = setjmp(jb); if (!j) rec(10); printf("%d %d\n", j, depth); qsort(arr, 4, 4, cmp); printf("%d %d\n", arr[0], arr[3]);
 got = 0; signal(SIGALRM, alrm); ualarm(2000, 2000); while (got < 5) {} ualarm(0, 0); printf("%d\n", got >= 5);
 stack_t ss = { .ss_sp = malloc(65536), .ss_size = 65536 }; sigaltstack(&ss, 0); sa.sa_flags = SA_SIGINFO | SA_ONSTACK; sigaction(SIGSEGV, &sa, 0); r = sigsetjmp(sb, 1); if (!r) raise(SIGSEGV); printf("%d\n", r != 0); return 0; }
