// The few C++ helpers of LLVM's Support library that llvm-c-test takes from libLLVM.so besides the C API.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <new>
namespace llvm {
void report_fatal_error(const char *s, bool) { fprintf(stderr, "LLVM ERROR: %s\n", s); abort(); }
void report_bad_alloc_error(const char *s, bool) { fprintf(stderr, "LLVM ERROR: out of memory %s\n", s); abort(); }
void *allocate_buffer(size_t n, size_t a) { return ::operator new(n, std::align_val_t(a)); }
void deallocate_buffer(void *p, size_t n, size_t a) { ::operator delete(p, n, std::align_val_t(a)); }
template <class Size> class SmallVectorBase {
  void *BeginX; Size Size_ = 0, Capacity;
public:
  void grow_pod(void *First, size_t Min, size_t T);
};
template <class Size> void SmallVectorBase<Size>::grow_pod(void *First, size_t Min, size_t T) {
  size_t n = 2 * (size_t)Capacity + 1; if (n < Min) n = Min;
  void *p;
  if (BeginX == First) { p = malloc(n * T); memcpy(p, BeginX, Size_ * T); } else p = realloc(BeginX, n * T);
  BeginX = p; Capacity = n;
}
template class SmallVectorBase<uint32_t>;
}
