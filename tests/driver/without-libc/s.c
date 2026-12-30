typedef unsigned long u; static u sys(u n, u a, u b, u c) { u r; __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory"); return r; }
struct big { char c[300]; }; struct big src = {"copied without libc\n"}, dst; void *memcpy(void *d, const void *s, u n) { char *a = d; const char *b = s; while (n--) *a++ = *b++; return d; } void *memset(void *d, int v, u n) { char *a = d; while (n--) *a++ = v; return d; }
static u len(const char *s) { u n = 0; while (s[n]) n++; return n; }
__attribute__((force_align_arg_pointer)) void _start(void) { dst = src; sys(1, 1, (u)dst.c, len(dst.c)); sys(60, 3, 0, 0); __builtin_unreachable(); }
