// The code of a catch, cold and large, was moved to a function of its own with its `llvm.eh.typeid.for`: that number only means something in the function that has the landing pad. The program never ended.
#include <cstdio>
#include <stdexcept>
#include <string>
__attribute__((noinline)) std::string show(const std::exception &e, const char *how) { return std::string(how) + e.what(); }
int main() {
  try { throw std::runtime_error("x"); }
  catch (const std::exception &e) { puts(show(e, "caught ").c_str()); puts(show(e, "again ").c_str()); puts(show(e, "and again ").c_str()); puts(show(e, "at last ").c_str()); }
}
