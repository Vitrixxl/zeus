#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdlib.h>
int flags(void) { const char *s = getenv("NO_DEEPBIND"); return RTLD_LAZY | (s ? 0 : RTLD_DEEPBIND); }
