// nlohmann/json: parse, walk, change, print. usage: json_bench rounds file
#include "common.h"
#include "nlohmann/json.hpp"
#include <map>
using json = nlohmann::json;

static double total;
static size_t nodes;
static void walk(const json &j) {
  nodes++;
  if (j.is_number()) total += j.get<double>();
  else if (j.is_structured()) for (auto &x : j) walk(x);
}
int main(int, char **argv) {
  size_t n;
  auto *src = load(argv[2], &n);
  std::string out;
  for (int r = atoi(argv[1]); r--;) {
    json j = json::parse(src, src + n);
    walk(j);
    std::map<std::string, int> count;
    for (auto &x : j) count[x.value("city", "")]++;
    json copy = j;
    for (auto &x : copy) x["n"] = count[x.value("city", "")];
    out = copy.dump();
  }
  printf("%zu %.6f %zu %08x\n", nodes, total, out.size(), sum(out.data(), out.size()));
}
