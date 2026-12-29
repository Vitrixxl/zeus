// print in.ll|in.bc : reads a module through the C API and prints it, or the error.
#include <llvm-c/BitReader.h>
#include <llvm-c/Core.h>
#include <llvm-c/IRReader.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
int main(int argc, char **argv) {
  LLVMContextRef c = LLVMContextCreate(); LLVMMemoryBufferRef b; LLVMModuleRef m; char *e = 0;
  if (LLVMCreateMemoryBufferWithContentsOfFile(argv[1], &b, &e)) { puts(e); return 1; }
  struct timespec t0, t1, t2; clock_gettime(CLOCK_MONOTONIC, &t0);
  if (LLVMParseIRInContext(c, b, &m, &e)) { fputs(e, stdout); return 1; }
  clock_gettime(CLOCK_MONOTONIC, &t1); char *s = LLVMPrintModuleToString(m); clock_gettime(CLOCK_MONOTONIC, &t2);
  fputs(s, stdout);
#define MS(a, b) ((b.tv_sec - a.tv_sec) * 1e3 + (b.tv_nsec - a.tv_nsec) / 1e6)
  if (argc > 2) fprintf(stderr, "read %.1f ms, print %.1f ms\n", MS(t0, t1), MS(t1, t2));
  LLVMDisposeMessage(s); LLVMDisposeModule(m); LLVMContextDispose(c); return 0;
}
