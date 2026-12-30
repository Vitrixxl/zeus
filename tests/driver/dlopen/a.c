#include <stdio.h>
#include <string.h>
int host(int);
static __thread char buf[64];
struct ops { const char *name; int (*f)(int); };
static int tw(int x) { return host(x) * 2; }
const struct ops plugin = { "twice", tw };
const char *say(const char *s) { strcpy(buf, s); strcat(buf, "!"); return buf; }
