#include <stdlib.h>
#include <string.h>
/* With RTLD_DEEPBIND `free` is the C library's, but `strdup` calls the program's `malloc`. */
int length(void) { char *p = strdup("hello"); int n = strlen(p); free(p); return n; }
void drop(void *p) { free(p); }
