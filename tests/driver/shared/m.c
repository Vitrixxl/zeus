#include <stdio.h>
#include <pthread.h>
extern __thread int tls_a; extern int counter; int prot(void), call_overridden(void), bump(void); int *addr_a(void);
int overridden(void) { return 42; }
static void *th(void *p) { int r = bump(); printf("thread %d %d %d\n", r, tls_a, addr_a() == &tls_a); return 0; }
int main(void) { pthread_t t; printf("%d %d %d\n", prot(), prot(), call_overridden());
 for (int i = 0; i < 3; i++) printf("%d ", bump()); printf("%d %d\n", counter, tls_a);
 pthread_create(&t, 0, th, 0); pthread_join(t, 0); counter = 100; printf("%d\n", bump()); return 0; }
