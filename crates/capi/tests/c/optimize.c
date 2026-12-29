// Optimize, then keep using the module: look at it, change it, run it. What the optimizer chose is not compared, only what
// a program may rely on.
#include <string.h>
#include <llvm-c/Core.h>
#include <llvm-c/Analysis.h>
#include <llvm-c/BitReader.h>
#include <llvm-c/BitWriter.h>
#include <llvm-c/ExecutionEngine.h>
#include <llvm-c/IRReader.h>
#include <llvm-c/Target.h>
#include <llvm-c/TargetMachine.h>
#include <llvm-c/Transforms/PassBuilder.h>
#include <stdio.h>
#include <stdlib.h>
static const char *src =
"%Pair = type { i64, double }\n%Node = type { ptr, i64, i64 }\n"
"@msg = private unnamed_addr constant [4 x i8] c\"%d\\0A\\00\"\n@count = global i64 0\n@table = internal constant [4 x i64] [i64 3, i64 5, i64 7, i64 11]\n"
"@hook = global ptr @square\n@alias = alias i64 (i64), ptr @square\n"
"declare i32 @printf(ptr, ...)\ndeclare ptr @malloc(i64)\n"
"define i64 @square(i64 %x) {\n  %r = mul i64 %x, %x\n  ret i64 %r\n}\n"
"define internal i64 @helper(i64 %i) {\n  %m = and i64 %i, 3\n  %p = getelementptr [4 x i64], ptr @table, i64 0, i64 %m\n  %v = load i64, ptr %p\n  ret i64 %v\n}\n"
"define i64 @sum(i64 %n) {\nentry:\n  %i = alloca i64\n  %s = alloca i64\n  store i64 0, ptr %i\n  store i64 0, ptr %s\n  br label %head\n"
"head:\n  %a = load i64, ptr %i\n  %c = icmp slt i64 %a, %n\n  br i1 %c, label %body, label %done\n"
"body:\n  %h = call i64 @helper(i64 %a)\n  %q = call i64 @square(i64 %h)\n  %t = load i64, ptr %s\n  %u = add i64 %t, %q\n  store i64 %u, ptr %s\n  %a1 = add i64 %a, 1\n  store i64 %a1, ptr %i\n  br label %head\n"
"done:\n  %z = load i64, ptr %s\n  store i64 %z, ptr @count\n  ret i64 %z\n}\n"
"define %Pair @pair(i64 %x, ptr byval(%Node) align 8 %n) {\n  %f = getelementptr %Node, ptr %n, i32 0, i32 1\n  %v = load i64, ptr %f\n  %w = add i64 %v, %x\n  %d = sitofp i64 %w to double\n  %p = insertvalue %Pair undef, i64 %w, 0\n  %r = insertvalue %Pair %p, double %d, 1\n  ret %Pair %r\n}\n"
"define i64 @choose(i64 %x) {\n  switch i64 %x, label %d [\n    i64 0, label %a\n    i64 1, label %b\n    i64 2, label %a\n  ]\na:\n  ret i64 10\nb:\n  ret i64 20\nd:\n  %h = load ptr, ptr @hook\n  %r = tail call i64 %h(i64 %x)\n  ret i64 %r\n}\n";
static LLVMModuleRef parse(LLVMContextRef c, const char *s) {
  char *e = 0; LLVMModuleRef m;
  if (LLVMParseIRInContext(c, LLVMCreateMemoryBufferWithMemoryRangeCopy(s, strlen(s), "src"), &m, &e)) { printf("parse: %s\n", e); exit(1); }
  return m;
}
static void check(LLVMModuleRef m, const char *what) { char *e = 0; printf("%s: %s\n", what, LLVMVerifyModule(m, LLVMReturnStatusAction, &e) ? e : "valid"); LLVMDisposeMessage(e); }
// Passes on functions: nothing disappears, even what nobody uses yet, and other functions may be unfinished.
static const char *parts =
"@0 = private constant [3 x i64] [i64 4, i64 5, i64 6]\n@state = internal global i64 1\n@jump = internal constant [2 x ptr] [ptr blockaddress(@goes, %a), ptr blockaddress(@goes, %b)]\n"
"define internal i64 @lonely(i64 %x) {\n  %p = alloca i64\n  store i64 %x, ptr %p\n  %v = load i64, ptr %p\n  %r = add i64 %v, 1\n  ret i64 %r\n}\n"
"define internal void @bump() {\n  %v = load i64, ptr @state\n  %w = mul i64 %v, 3\n  store i64 %w, ptr @state\n  ret void\n}\n"
"define i64 @reads(i64 %x) {\n  %p = getelementptr [3 x i64], ptr @0, i64 0, i64 1\n  %v = load i64, ptr %p\n  call void @bump()\n  %s = load i64, ptr @state\n  %r = add i64 %v, %s\n  %q = call i64 @lonely(i64 %r)\n  ret i64 %q\n}\n"
"define i64 @goes(i64 %x) {\n  %p = getelementptr [2 x ptr], ptr @jump, i64 0, i64 %x\n  %t = load ptr, ptr %p\n  indirectbr ptr %t, [label %a, label %b]\na:\n  ret i64 100\nb:\n  ret i64 200\n}\n"
"define linkonce_odr i64 @once() {\n  ret i64 9\n}\n";
static void functions(int alone) {
  LLVMContextRef c = LLVMContextCreate(); LLVMModuleRef m = parse(c, parts); LLVMTypeRef i64 = LLVMInt64TypeInContext(c);
  const char *names[] = {"lonely", "bump", "reads", "goes", "once"}; LLVMValueRef f[5], z = LLVMGetFirstGlobal(m), open = LLVMAddFunction(m, "open", LLVMFunctionType(i64, &i64, 1, 0));
  LLVMBuilderRef b = LLVMCreateBuilderInContext(c); LLVMPositionBuilderAtEnd(b, LLVMAppendBasicBlockInContext(c, open, "entry")); LLVMValueRef arg = LLVMGetParam(open, 0), half = LLVMBuildMul(b, arg, arg, "half");
  LLVMPassBuilderOptionsRef o = LLVMCreatePassBuilderOptions(); LLVMErrorRef e;
  for (int i = 0; i < 5; i++) f[i] = LLVMGetNamedFunction(m, names[i]);
  printf("--- functions, %s\n", alone ? "one by one" : "all");
  if (!alone) { LLVMBuildRet(b, half); if ((e = LLVMRunPasses(m, "mem2reg,instcombine,simplifycfg", 0, o))) puts(LLVMGetErrorMessage(e)); }
  for (int i = 0; i < 5; i++) {
    if (alone && (e = LLVMRunPassesOnFunction(f[i], "mem2reg,instcombine,simplifycfg", 0, o))) puts(LLVMGetErrorMessage(e));
    char *s = LLVMPrintValueToString(f[i]); printf("%s: %d blocks, alloca %d, same %d, linkage %d, verified %d\n", names[i], LLVMCountBasicBlocks(f[i]), strstr(s, "alloca") != 0, f[i] == LLVMGetNamedFunction(m, names[i]), LLVMGetLinkage(f[i]), !LLVMVerifyFunction(f[i], LLVMPrintMessageAction)); LLVMDisposeMessage(s);
  }
  // The variable without a name, the unfinished function and a function nobody calls are still what they were.
  printf("%s %zu\n", LLVMPrintTypeToString(LLVMTypeOf(z)), strlen(LLVMGetValueName(z)));
  if (alone) { LLVMValueRef r = LLVMBuildCall2(b, LLVMGlobalGetValueType(f[0]), f[0], &half, 1, "r"), l = LLVMBuildLoad2(b, i64, z, "l"); LLVMBuildRet(b, LLVMBuildAdd(b, r, l, "")); }
  check(m, "whole"); char *t = LLVMPrintModuleToString(m); LLVMModuleRef again = parse(c, t); check(again, "again"); LLVMDisposeMessage(t); LLVMDisposeModule(again);
  LLVMExecutionEngineRef x; char *err = 0; struct LLVMMCJITCompilerOptions mo; LLVMInitializeMCJITCompilerOptions(&mo, sizeof mo); mo.OptLevel = 2;
  if (LLVMCreateMCJITCompilerForModule(&x, m, &mo, sizeof mo, &err)) { puts(err); return; }
  long (*reads)(long) = (void *)LLVMGetFunctionAddress(x, "reads"), (*goes)(long) = (void *)LLVMGetFunctionAddress(x, "goes"), (*op)(long) = (void *)LLVMGetFunctionAddress(x, "open");
  printf("run: %ld %ld %ld %ld %ld\n", reads(0), reads(0), goes(0), goes(1), op(7));
  LLVMDisposeBuilder(b); LLVMDisposeExecutionEngine(x); LLVMDisposePassBuilderOptions(o); LLVMContextDispose(c);
}
int main(int argc, char **argv) {
  LLVMInitializeX86TargetInfo(); LLVMInitializeX86Target(); LLVMInitializeX86TargetMC(); LLVMInitializeX86AsmPrinter(); LLVMInitializeX86AsmParser(); LLVMLinkInMCJIT(); setvbuf(stdout, 0, _IOLBF, 0);
  functions(1); functions(0);
  const char *levels[] = {"default<O0>", "default<O1>", "default<O2>", "default<O3>", "mem2reg,instcombine"};
  for (int l = 0; l < 5; l++) for (int again = 0; again < 2; again++) {
    LLVMContextRef c = LLVMContextCreate(); LLVMModuleRef m = parse(c, src);
    printf("--- %s %d\n", levels[l], again);
    LLVMValueRef sum = LLVMGetNamedFunction(m, "sum"), square = LLVMGetNamedFunction(m, "square"), pair = LLVMGetNamedFunction(m, "pair"), count = LLVMGetNamedGlobal(m, "count"), arg = LLVMGetParam(sum, 0);
    LLVMPassBuilderOptionsRef o = LLVMCreatePassBuilderOptions();
    for (int k = 0; k <= again; k++) {
      LLVMErrorRef e = LLVMRunPasses(m, levels[l], 0, o); if (e) puts(LLVMGetErrorMessage(e));
      char *t = LLVMPrintModuleToString(m); check(m, "optimized");
      if (argc > 1) { char p[200]; sprintf(p, "%s/opt%d%d.ll", argv[1], l, k); FILE *f = fopen(p, "w"); fputs(t, f); fclose(f); }
      LLVMModuleRef m2 = parse(c, t); check(m2, "read again"); LLVMDisposeModule(m2); LLVMDisposeMessage(t);
    }
    printf("same handles: %d %d %d %d\n", sum == LLVMGetNamedFunction(m, "sum"), square == LLVMGetNamedFunction(m, "square"), pair == LLVMGetNamedFunction(m, "pair"), count == LLVMGetNamedGlobal(m, "count"));
    printf("arg: %d %s %d\n", arg == LLVMGetParam(sum, 0), LLVMGetValueName(sum), LLVMCountParams(pair));
    // More code after the passes, calling what they made.
    LLVMTypeRef i64 = LLVMInt64TypeInContext(c); LLVMValueRef f = LLVMAddFunction(m, "after", LLVMFunctionType(i64, &i64, 1, 0));
    LLVMBuilderRef b = LLVMCreateBuilderInContext(c); LLVMPositionBuilderAtEnd(b, LLVMAppendBasicBlockInContext(c, f, "entry"));
    LLVMValueRef p = LLVMGetParam(f, 0), r = LLVMBuildCall2(b, LLVMGlobalGetValueType(sum), sum, &p, 1, "s");
    r = LLVMBuildAdd(b, r, LLVMBuildLoad2(b, i64, count, "c"), "r"); LLVMBuildRet(b, r); LLVMDisposeBuilder(b); check(m, "changed");
    // Bitcode of the optimized module is the same program.
    LLVMMemoryBufferRef bc = LLVMWriteBitcodeToMemoryBuffer(m); LLVMModuleRef m3; printf("bitcode: %d\n", LLVMParseBitcodeInContext2(c, bc, &m3)); check(m3, "from bitcode"); LLVMDisposeMemoryBuffer(bc);
    LLVMModuleRef both[2] = {m, m3};
    for (int k = 0; k < 2; k++) {
      LLVMExecutionEngineRef e; char *err = 0; struct LLVMMCJITCompilerOptions mo; LLVMInitializeMCJITCompilerOptions(&mo, sizeof mo); mo.OptLevel = k * 2;
      if (LLVMCreateMCJITCompilerForModule(&e, both[k], &mo, sizeof mo, &err)) { puts(err); return 1; }
      long (*after)(long) = (void *)LLVMGetFunctionAddress(e, "after"), (*choose)(long) = (void *)LLVMGetFunctionAddress(e, "choose"), (*alias)(long) = (void *)LLVMGetFunctionAddress(e, "alias");
      struct node { void *p; long v, w; } n = {0, 40, 1}; struct pair { long a; double b; } (*pr)(long, struct node) = (void *)LLVMGetFunctionAddress(e, "pair");
      struct pair q = pr(2, n);
      printf("run: %ld %ld %ld %ld %ld %ld %g\n", after(10), choose(0), choose(1), choose(9), alias ? alias(6) : -1, q.a, q.b);
      LLVMDisposeExecutionEngine(e);
    }
    LLVMDisposePassBuilderOptions(o); LLVMContextDispose(c);
  }
}
