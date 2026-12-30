#include <stdio.h>
#include <ucontext.h>
#include <unistd.h>
#include <sys/wait.h>
#include <math.h>
#include <errno.h>
#include <threads.h>
#include <semaphore.h>
#include <pthread.h>
#include <execinfo.h>
static ucontext_t m, c[2]; static char st[2][65536]; static int log_[10], n; static thread_local int tl = 3; static once_flag of = ONCE_FLAG_INIT; static pthread_key_t key; static int freed;
static void co(int k) { for (int i = 0; i < 3; i++) { log_[n++] = k * 10 + i; swapcontext(&c[k], &c[!k]); } } static void once(void) { n += 100; } static void fr(void *p) { freed += *(int *)p; }
static int th(void *p) { call_once(&of, once); pthread_setspecific(key, p); return ++tl + *(int *)p; } 
int main(void) { for (int k = 0; k < 2; k++) { getcontext(&c[k]); c[k].uc_stack.ss_sp = st[k]; c[k].uc_stack.ss_size = sizeof st[k]; c[k].uc_link = &m; makecontext(&c[k], (void (*)(void))co, 1, k); } swapcontext(&m, &c[0]); for (int i = 0; i < n; i++) printf("%d ", log_[i]); puts("");
 pid_t p = vfork(); if (!p) _exit(3); int s; waitpid(p, &s, 0); printf("%d\n", WEXITSTATUS(s));  errno = 0; volatile double q = -1; q = sqrt(q); printf("%d\n", errno == EDOM);
 pthread_key_create(&key, fr); thrd_t t[3]; int v = 7, r, sum = 0; for (int i = 0; i < 3; i++) thrd_create(&t[i], th, &v); for (int i = 0; i < 3; i++) { thrd_join(t[i], &r); sum += r; } printf("%d %d %d %d\n", sum, tl, n, freed); void *bt[10]; printf("%d\n", backtrace(bt, 10) >= 2); return 0; }
