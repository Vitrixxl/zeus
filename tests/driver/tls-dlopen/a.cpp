#include <cstdio>
struct S { int n; S() : n(1) { puts("S up"); } ~S() { printf("S down %d\n", n); } }; static thread_local S s; extern "C" int touch() { return ++s.n; } __thread char big[5000] = {1}; extern "C" int bigsum() { int t = 0; for (char c : big) t += c; big[4]++; return t; }
