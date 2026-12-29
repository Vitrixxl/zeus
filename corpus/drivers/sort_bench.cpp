// Sorting: pdqsort or the standard library. usage: sort_bench count
#include "common.h"
#include <algorithm>
#include <string>
#include <vector>
#ifdef PDQ
#include "pdqsort.h"
#define SORT pdqsort
#elif defined STABLE
#define SORT std::stable_sort
#else
#define SORT std::sort
#endif

template <class T> static uint64_t check(const std::vector<T> &v, uint64_t (*f)(const T &)) {
  uint64_t h = std::is_sorted(v.begin(), v.end());
  for (auto &x : v) h = h * 31 + f(x);
  return h;
}
int main(int, char **argv) {
  size_t n = atol(argv[1]);
  std::vector<int> v(n);
  for (int kind = 0; kind < 5; kind++) {
    for (size_t i = 0; i < n; i++) v[i] = kind == 0 ? (int)rnd() : kind == 1 ? (int)(rnd() % 16) : kind == 2 ? (int)i : kind == 3 ? (int)(n - i) : (int)(i ^ (rnd() % 64));
    SORT(v.begin(), v.end());
    printf("%d %llx\n", kind, (unsigned long long)check<int>(v, [](const int &x) { return (uint64_t)x; }));
  }
  std::vector<double> d(n);
  for (auto &x : d) x = rnd() * 1e-9;
  SORT(d.begin(), d.end(), [](double a, double b) { return a > b; });
  printf("%.9e %.9e\n", d[0], d[n / 2]);
  std::vector<std::string> s(n / 8);
  for (auto &x : s) x = std::to_string(rnd() % 1000003);
  SORT(s.begin(), s.end());
  printf("%llx\n", (unsigned long long)check<std::string>(s, [](const std::string &x) { return (uint64_t)x.size() * x[0]; }));
}
