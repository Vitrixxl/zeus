// Compilers give each thread its own context: the code made must not depend on what the other threads do.
#include <llvm-c/Core.h>
#include <llvm-c/IRReader.h>
#include <llvm-c/Target.h>
#include <llvm-c/TargetMachine.h>
#include <llvm-c/Transforms/PassBuilder.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
static unsigned long hashes[16];
static void *work(void *p) {
  long id = (long)p; unsigned long h = 1469598103934665603ul;
  for (int round = 0; round < 6; round++) {
    LLVMContextRef c = LLVMContextCreate(); LLVMModuleRef m = LLVMModuleCreateWithNameInContext("m", c); LLVMBuilderRef b = LLVMCreateBuilderInContext(c); LLVMTypeRef i64 = LLVMInt64TypeInContext(c), t = LLVMFunctionType(i64, &i64, 1, 0);
    for (int k = 0; k < 40; k++) {
      char n[20]; sprintf(n, "f%d", k); LLVMValueRef f = LLVMAddFunction(m, n, t); LLVMPositionBuilderAtEnd(b, LLVMAppendBasicBlockInContext(c, f, "e"));
      LLVMValueRef v = LLVMGetParam(f, 0); for (int i = 0; i < 20; i++) v = LLVMBuildXor(b, LLVMBuildMul(b, v, LLVMConstInt(i64, i * k + 3, 0), "m"), LLVMGetParam(f, 0), "x"); LLVMBuildRet(b, v);
    }
    LLVMDisposeBuilder(b); LLVMTargetRef target; char *e = 0; LLVMGetTargetFromTriple("x86_64-pc-linux-gnu", &target, &e); LLVMTargetMachineRef tm = LLVMCreateTargetMachine(target, "x86_64-pc-linux-gnu", "x86-64", "", 2, LLVMRelocPIC, 0);
    LLVMPassBuilderOptionsRef o = LLVMCreatePassBuilderOptions(); LLVMRunPasses(m, "default<O2>", tm, o); LLVMDisposePassBuilderOptions(o); if (round & 1) LLVMDisposeMessage(LLVMPrintModuleToString(m));
    LLVMMemoryBufferRef obj; if (LLVMTargetMachineEmitToMemoryBuffer(tm, m, LLVMObjectFile, &e, &obj)) { puts(e); return 0; }
    const unsigned char *d = (void *)LLVMGetBufferStart(obj); for (size_t i = 0; i < LLVMGetBufferSize(obj); i++) h = (h ^ d[i]) * 1099511628211ul;
    LLVMDisposeMemoryBuffer(obj); LLVMDisposeTargetMachine(tm); LLVMDisposeModule(m); LLVMContextDispose(c);
  }
  hashes[id] = h; return 0;
}
int main() {
  LLVMInitializeX86TargetInfo(); LLVMInitializeX86Target(); LLVMInitializeX86TargetMC(); LLVMInitializeX86AsmPrinter();
  pthread_t t[16]; work(0); unsigned long alone = hashes[0];
  for (long i = 0; i < 16; i++) pthread_create(&t[i], 0, work, (void *)i);
  for (int i = 0; i < 16; i++) pthread_join(t[i], 0);
  int same = 0; for (int i = 0; i < 16; i++) same += hashes[i] == alone; printf("%d threads made the same code\n", same);
}
