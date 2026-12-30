#include <stddef.h>
#include <string.h>
#include <stdio.h>
#include <stdint.h>
static char pool[1 << 20] __attribute__((aligned(16))); static size_t top; static int n, bad;
void *malloc(size_t s) { n++; size_t *p = (size_t *)(pool + top); top += (s + 31) & ~(size_t)15; *p = s; return p + 2; }
void free(void *p) { if (p && ((char *)p < pool || (char *)p >= pool + sizeof pool)) bad++; }
void *calloc(size_t a, size_t b) { void *p = malloc(a * b); memset(p, 0, a * b); return p; }
void *realloc(void *p, size_t s) { void *q = malloc(s); if (p) memcpy(q, p, ((size_t *)p)[-2] < s ? ((size_t *)p)[-2] : s); return q; }
int main(void) { char *a = strdup("hello"); int inside = a >= pool && a < pool + sizeof pool; free(a); FILE *f = fopen("/dev/null", "r"); int before = n; fclose(f); printf("%d %d %d\n", inside, bad, before > 1); return 0; }
