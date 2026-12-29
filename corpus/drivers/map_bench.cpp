// Hash and tree maps, integer and string keys. usage: map_bench count
#include "common.h"
#include <map>
#include <string>
#include <unordered_map>
#ifdef DENSE
#include "ankerl/unordered_dense.h"
template <class K, class V> using Map = ankerl::unordered_dense::map<K, V>;
#elif defined TREE
template <class K, class V> using Map = std::map<K, V>;
#else
template <class K, class V> using Map = std::unordered_map<K, V>;
#endif

int main(int, char **argv) {
  size_t n = atol(argv[1]);
  uint64_t s = 0;
  {
    Map<uint64_t, uint32_t> m;
    for (size_t i = 0; i < n; i++) m[rnd() % (2 * n)] += i;
    for (size_t i = 0; i < 4 * n; i++) {
      auto it = m.find(rnd() % (2 * n));
      if (it != m.end()) s += it->second;
    }
    for (size_t i = 0; i < n; i++) s += m.erase(rnd() % (2 * n));
    for (auto &[k, v] : m) s += k ^ v;
  }
  Map<std::string, size_t> m;
  for (size_t i = 0; i < n; i++) {
    auto k = std::to_string(rnd() % (n / 2));
    if (i & 1) k = "a somewhat longer key, on the heap: " + k;
    m[k] += i;
  }
  for (auto &[k, v] : m) s += k.size() * v;
  printf("%zu %llu\n", m.size(), (unsigned long long)s);
}
