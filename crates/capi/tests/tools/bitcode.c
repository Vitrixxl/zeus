// Reads assembly or bitcode and writes bitcode: bitcode IN OUT. LLVM's own llvm-dis then says whether it is right.
#include <llvm-c/BitWriter.h>
#include <llvm-c/Core.h>
#include <llvm-c/IRReader.h>
#include <stdio.h>
int main(int argc, char **argv) {
  LLVMContextRef c = LLVMContextCreate();
  LLVMMemoryBufferRef b;
  LLVMModuleRef m;
  char *e = 0;
  if (argc < 3 || LLVMCreateMemoryBufferWithContentsOfFile(argv[1], &b, &e) || LLVMParseIRInContext(c, b, &m, &e)) {
    fprintf(stderr, "%s\n", e ? e : "bitcode IN OUT");
    return 1;
  }
  return LLVMWriteBitcodeToFile(m, argv[2]);
}
