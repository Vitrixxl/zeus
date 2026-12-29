// Shared by the comparison programs: everything is printed, so that two libraries can be compared.
#include <llvm-c/Analysis.h>
#include <llvm-c/BitReader.h>
#include <llvm-c/BitWriter.h>
#include <llvm-c/Comdat.h>
#include <llvm-c/Core.h>
#include <llvm-c/DebugInfo.h>
#include <llvm-c/Error.h>
#include <llvm-c/IRReader.h>
#include <llvm-c/Linker.h>
#include <llvm-c/Support.h>
#include <llvm-c/Target.h>
#include <llvm-c/TargetMachine.h>
#include <llvm-c/Transforms/PassBuilder.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef LLVMValueRef V;
typedef LLVMTypeRef T;
typedef LLVMBasicBlockRef B;
typedef LLVMMetadataRef Md;
static LLVMContextRef c;
static LLVMModuleRef m;
static LLVMBuilderRef b;
static T i1, i8, i16, i32, i64, i128, f16, bf16, f32, f64, f80, f128, ptr, vd;
static void setup(const char *name) {
  setvbuf(stdout, 0, _IOLBF, 0);
  c = LLVMContextCreate();
  m = LLVMModuleCreateWithNameInContext(name, c);
  b = LLVMCreateBuilderInContext(c);
  i1 = LLVMInt1TypeInContext(c), i8 = LLVMInt8TypeInContext(c), i16 = LLVMInt16TypeInContext(c), i32 = LLVMInt32TypeInContext(c);
  i64 = LLVMInt64TypeInContext(c), i128 = LLVMInt128TypeInContext(c), f16 = LLVMHalfTypeInContext(c);
  bf16 = LLVMBFloatTypeInContext(c), f32 = LLVMFloatTypeInContext(c), f64 = LLVMDoubleTypeInContext(c);
  f80 = LLVMX86FP80TypeInContext(c), f128 = LLVMFP128TypeInContext(c), ptr = LLVMPointerTypeInContext(c, 0), vd = LLVMVoidTypeInContext(c);
  LLVMSetDataLayout(m, "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128");
  LLVMSetTarget(m, "x86_64-pc-linux-gnu");
}
static void pv(const char *what, V v) {
  if (!v) { printf("%s: (none)\n", what); return; }
  char *s = LLVMPrintValueToString(v);
  printf("%s: %s\n", what, s);
  LLVMDisposeMessage(s);
}
static void pt(const char *what, T t) {
  if (!t) { printf("%s: (none)\n", what); return; }
  char *s = LLVMPrintTypeToString(t);
  printf("%s: %s\n", what, s);
  LLVMDisposeMessage(s);
}
static void pm(LLVMModuleRef m) {
  char *s = LLVMPrintModuleToString(m);
  puts(s);
  LLVMDisposeMessage(s);
}
static V fn(const char *name, T ret, int n, T *ps) {
  V f = LLVMAddFunction(m, name, LLVMFunctionType(ret, ps, n, 0));
  LLVMPositionBuilderAtEnd(b, LLVMAppendBasicBlockInContext(c, f, "entry"));
  return f;
}
static void done(void) {
  LLVMDisposeBuilder(b);
  LLVMDisposeModule(m);
  LLVMContextDispose(c);
}
