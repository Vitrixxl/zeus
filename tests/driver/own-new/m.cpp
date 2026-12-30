#include <cstdio>
#include <cstdlib>
#include <new>
#include <string>
#include <sstream>
#include <vector>
static int news, dels; void *operator new(size_t n) { news++; return malloc(n); } void operator delete(void *p) noexcept { dels++; free(p); } void operator delete(void *p, size_t) noexcept { dels++; free(p); }
int main() { { std::ostringstream s; s << std::string(100, 'x') << 42; std::vector<std::string> v(3, s.str()); } printf("%d %d\n", news > 3, news - dels); }
