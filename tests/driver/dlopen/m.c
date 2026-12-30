#include <stdio.h>
#include <dlfcn.h>
struct ops { const char *name; int (*f)(int); };
int host(int x) { return x + 1; }
int main(void) { void *h = dlopen("./plug.so", RTLD_NOW); if (!h) { puts(dlerror()); return 1; }
 struct ops *o = dlsym(h, "plugin"); const char *(*say)(const char *) = (const char *(*)(const char *))dlsym(h, "say");
 printf("%s %d %s\n", o->name, o->f(20), say("hey"));
 int (*self)(int) = (int (*)(int))dlsym(dlopen(0, RTLD_NOW), "host"); printf("%d\n", self ? self(1) : -1); return dlclose(h); }
