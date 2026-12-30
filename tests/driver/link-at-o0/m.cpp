#include <cstdio>
#include <string>
// Written in the library's headers to be inlined always: its shared library has no such function.
__attribute__((always_inline)) inline int one(int x) { return x + 1; }
__attribute__((always_inline)) inline int two(int x) { return one(x) * 2 + one(3); }
int main(int c, char **) { std::string s(c, 'a'); s += std::string("bcd"); std::string t = s; t += t; std::printf("%s %zu %d\n", t.c_str(), t.size(), two(c)); }
