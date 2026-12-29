// tinyxml2: parse, walk, print. usage: xml_bench rounds file
#include "common.h"
#include "tinyxml2.h"
using namespace tinyxml2;

static long nodes, sums;
static void walk(const XMLElement *e) {
  for (; e; e = e->NextSiblingElement()) {
    nodes++;
    sums += e->IntAttribute("id");
    if (e->GetText()) sums += strlen(e->GetText());
    walk(e->FirstChildElement());
  }
}
int main(int, char **argv) {
  size_t n;
  auto *src = load(argv[2], &n);
  uint32_t h = 0;
  for (int r = atoi(argv[1]); r--;) {
    XMLDocument d;
    if (d.Parse((char *)src, n) != XML_SUCCESS) return 1;
    walk(d.RootElement());
    XMLPrinter p;
    d.Print(&p);
    h = sum(p.CStr(), p.CStrSize());
  }
  printf("%ld %ld %08x\n", nodes, sums, h);
}
