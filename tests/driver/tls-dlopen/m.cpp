#include <dlfcn.h>
#include <thread>
#include <cstdio>
int main() { void *h = dlopen("./t.so", RTLD_LAZY); auto f = (int (*)())dlsym(h, "touch"); auto g = (int (*)())dlsym(h, "bigsum"); std::thread([&] { printf("%d %d %d\n", f(), f(), g()); }).join(); printf("%d %d %d\n", f(), g(), g()); }
