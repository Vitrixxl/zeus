// Compiled with -g: each address of the stack must give the functions, files and lines clang gives, those of inlined functions too.
#include <algorithm>
#include <cstdio>
#include <execinfo.h>
#include <vector>
#include "price.h"
__attribute__((noinline)) void where(int x) {
  void *at[32];
  int n = backtrace(at, 32);
  printf("%d", x);
  for (int i = 1; i < n; i++) printf(" %p", (char *)at[i] - 1);
  puts("");
}
// After each call, so that none is the last thing its function does.
volatile int calls;
namespace shop {
struct Cart {
  std::vector<int> prices;
  int total(int from) const {
    int s = 0;
    for (size_t i = from; i < prices.size(); i++)
      s += checked(prices[i]);
    return s;
  }
};
}
__attribute__((noinline)) int run(shop::Cart &c, int n) {
  std::sort(c.prices.begin(), c.prices.end(), [](int a, int b) { return a > b; });
  return c.total(n) + 1;
}
template <class T> __attribute__((noinline)) T twice(T x) {
  if (x > 3)
    where(x), calls = calls + 1;
  return x * 2;
}
__attribute__((noinline)) int looped(const int *p, int n) {
  int s = 0;
  for (int i = 0; i < n; i++) {
    s += p[i] * p[i];
    if (s == 14)
      where(s), calls = calls + 1;
  }
  return s;
}
int main(int argc, char **) {
  shop::Cart c;
  for (int i = 0; i < 5; i++) c.prices.push_back(i == 3 ? -argc : i);
  int r = run(c, 0);
  r += twice(7L) + twice(2.5);
  int t[] = {1, 2, 3, 4, 5};
  return (looped(t, argc + 4) + r) & 1;
}
