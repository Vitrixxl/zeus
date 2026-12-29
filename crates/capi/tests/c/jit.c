// Code made in memory: MCJIT and ORC, from IR built here.
#include "common.h"
#include <llvm-c/ExecutionEngine.h>
#include <llvm-c/LLJIT.h>
#include <math.h>
static void ok(const char *w, LLVMErrorRef e) { if (e) { char *s = LLVMGetErrorMessage(e); printf("%s: %s\n", w, s); LLVMDisposeErrorMessage(s); } else printf("%s: ok\n", w); }
static V fib(void) {
  V f = fn("fib", i32, 1, &i32); V n = LLVMGetParam(f, 0); B r = LLVMAppendBasicBlockInContext(c, f, "ret"), g = LLVMAppendBasicBlockInContext(c, f, "rec");
  LLVMBuildCondBr(b, LLVMBuildICmp(b, LLVMIntSLT, n, LLVMConstInt(i32, 2, 0), ""), r, g); LLVMPositionBuilderAtEnd(b, r); LLVMBuildRet(b, n);
  LLVMPositionBuilderAtEnd(b, g); T ft = LLVMGlobalGetValueType(f); V a = LLVMBuildSub(b, n, LLVMConstInt(i32, 1, 0), ""), d = LLVMBuildSub(b, n, LLVMConstInt(i32, 2, 0), ""); LLVMBuildRet(b, LLVMBuildAdd(b, LLVMBuildCall2(b, ft, f, &a, 1, ""), LLVMBuildCall2(b, ft, f, &d, 1, ""), "")); return f;
}
static void loop(void) { // double poly(double *p, i64 n, double x), with allocas as a front end makes them
  T ps[] = {ptr, i64, f64}; V f = fn("poly", f64, 3, ps); V s = LLVMBuildAlloca(b, f64, "s"), i = LLVMBuildAlloca(b, i64, "i"); LLVMBuildStore(b, LLVMConstReal(f64, 0), s); LLVMBuildStore(b, LLVMConstInt(i64, 0, 0), i);
  B h = LLVMAppendBasicBlockInContext(c, f, "h"), bo = LLVMAppendBasicBlockInContext(c, f, "b"), e = LLVMAppendBasicBlockInContext(c, f, "e"); LLVMBuildBr(b, h); LLVMPositionBuilderAtEnd(b, h);
  V iv = LLVMBuildLoad2(b, i64, i, ""); LLVMBuildCondBr(b, LLVMBuildICmp(b, LLVMIntULT, iv, LLVMGetParam(f, 1), ""), bo, e); LLVMPositionBuilderAtEnd(b, bo); V el = LLVMBuildLoad2(b, f64, LLVMBuildInBoundsGEP2(b, f64, LLVMGetParam(f, 0), &iv, 1, ""), "");
  LLVMBuildStore(b, LLVMBuildFAdd(b, LLVMBuildFMul(b, LLVMBuildLoad2(b, f64, s, ""), LLVMGetParam(f, 2), ""), el, ""), s); LLVMBuildStore(b, LLVMBuildAdd(b, iv, LLVMConstInt(i64, 1, 0), ""), i); LLVMBuildBr(b, h); LLVMPositionBuilderAtEnd(b, e); LLVMBuildRet(b, LLVMBuildLoad2(b, f64, s, ""));
}
static void misc(void) { // calls libc, a string, a switch, a global counter, a struct, a select, sin
  T pt = LLVMFunctionType(i32, (T[]){ptr, i64, ptr}, 3, 1); V sn = LLVMAddFunction(m, "snprintf", pt); V cnt = LLVMAddGlobal(m, i32, "counter"); LLVMSetInitializer(cnt, LLVMConstInt(i32, 100, 0)); V ext = LLVMAddGlobal(m, i32, "outside");
  T ps[] = {ptr, i32, f64}; V f = fn("say", i32, 3, ps); V n = LLVMGetParam(f, 1); V o = LLVMBuildLoad2(b, i32, cnt, ""); V nw = LLVMBuildAdd(b, o, n, ""); LLVMBuildStore(b, nw, cnt); LLVMBuildStore(b, nw, ext);
  T st = LLVMFunctionType(f64, &f64, 1, 0); V si = LLVMAddFunction(m, "llvm.sin.f64", st); V x = LLVMGetParam(f, 2); V y = LLVMBuildCall2(b, st, si, &x, 1, "");
  B d = LLVMAppendBasicBlockInContext(c, f, "d"), j = LLVMAppendBasicBlockInContext(c, f, "j"); V sw = LLVMBuildSwitch(b, n, d, 5); V ph[7]; B from[7]; int k = 0; for (; k < 6; k++) { char s[20]; sprintf(s, "case%d", k); B cb = LLVMAppendBasicBlockInContext(c, f, s); LLVMAddCase(sw, LLVMConstInt(i32, k, 0), cb); LLVMPositionBuilderAtEnd(b, cb); sprintf(s, "<%d>", k * k + 7); ph[k] = LLVMBuildGlobalStringPtr(b, s, "str"); from[k] = cb; LLVMBuildBr(b, j); }
  LLVMPositionBuilderAtEnd(b, d); ph[k] = LLVMBuildGlobalStringPtr(b, "other", "str"); from[k] = d; LLVMBuildBr(b, j); LLVMPositionBuilderAtEnd(b, j); V p = LLVMBuildPhi(b, ptr, ""); LLVMAddIncoming(p, ph, from, 7); V fmt = LLVMBuildGlobalStringPtr(b, "%s %d %.6f %lld", "fmt"); V wide = LLVMBuildSExt(b, LLVMBuildMul(b, n, LLVMConstInt(i32, -3, 1), ""), i64, ""); V args[] = {LLVMGetParam(f, 0), LLVMConstInt(i64, 100, 0), fmt, p, nw, y, wide}; LLVMBuildRet(b, LLVMBuildCall2(b, pt, sn, args, 7, ""));
}
static void build(const char *n) { c = LLVMContextCreate(); setup(n); fib(); loop(); misc(); char *e = 0; if (LLVMVerifyModule(m, LLVMReturnStatusAction, &e)) puts(e); LLVMDisposeMessage(e); LLVMDisposeBuilder(b); }
int outside;
static void use(int (*fb)(int), double (*po)(double *, long, double), int (*sa)(char *, int, double)) {
  for (int i = 0; i < 25; i += 6) printf("fib %d = %d\n", i, fb(i)); double a[9] = {1, 2, 3, 4, 5, 6, 7, 8, 9}; for (int i = 0; i < 10; i += 3) printf("poly %.17g\n", po(a, i, 1.25)); char s[100]; for (int i = -1; i < 7; i++) { int r = sa(s, i, i * 0.5); printf("%d %s | %d\n", r, s, outside); }
}
int main() {
  LLVMLinkInMCJIT(); LLVMInitializeX86TargetInfo(); LLVMInitializeX86Target(); LLVMInitializeX86TargetMC(); LLVMInitializeX86AsmPrinter();
  for (int level = 0; level < 4; level++) {
    build("mc"); char *err = 0; LLVMExecutionEngineRef ee; struct LLVMMCJITCompilerOptions op; LLVMInitializeMCJITCompilerOptions(&op, sizeof op); op.OptLevel = level; if (LLVMCreateMCJITCompilerForModule(&ee, m, &op, sizeof op, &err)) { puts(err); return 1; }
    if (level > 1) { char p[20]; sprintf(p, "default<O%d>", level); ok(p, LLVMRunPasses(m, p, LLVMGetExecutionEngineTargetMachine(ee), LLVMCreatePassBuilderOptions())); }
    LLVMAddGlobalMapping(ee, LLVMGetNamedGlobal(m, "outside"), &outside); use((void *)LLVMGetFunctionAddress(ee, "fib"), (void *)LLVMGetFunctionAddress(ee, "poly"), (void *)LLVMGetFunctionAddress(ee, "say"));
    V f; printf("%d\n", LLVMFindFunction(ee, "fib", &f)); LLVMGenericValueRef g = LLVMCreateGenericValueOfInt(i32, 10, 1), r = LLVMRunFunction(ee, f, 1, &g); printf("run %lld\n", (long long)LLVMGenericValueToInt(r, 1)); printf("%d\n", *(int *)LLVMGetGlobalValueAddress(ee, "counter")); LLVMDisposeExecutionEngine(ee); LLVMContextDispose(c);
  }
  LLVMOrcLLJITRef j; ok("create", LLVMOrcCreateLLJIT(&j, 0)); LLVMOrcJITDylibRef jd = LLVMOrcLLJITGetMainJITDylib(j); LLVMOrcCSymbolMapPair p = {LLVMOrcLLJITMangleAndIntern(j, "outside"), {(uint64_t)&outside, {LLVMJITSymbolGenericFlagsExported, 0}}}; ok("abs", LLVMOrcJITDylibDefine(jd, LLVMOrcAbsoluteSymbols(&p, 1)));
  build("orc"); LLVMOrcThreadSafeContextRef ts = LLVMOrcCreateNewThreadSafeContextFromLLVMContext(c); LLVMOrcThreadSafeModuleRef tm = LLVMOrcCreateNewThreadSafeModule(m, ts); ok("add", LLVMOrcLLJITAddLLVMIRModule(j, jd, tm));
  LLVMModuleRef m2 = m = LLVMModuleCreateWithNameInContext("two", c); b = LLVMCreateBuilderInContext(c); T ft = LLVMFunctionType(i32, &i32, 1, 0); V fb = LLVMAddFunction(m2, "fib", ft), tw = fn("twice", i32, 1, &i32); V q = LLVMGetParam(tw, 0); V x = LLVMBuildCall2(b, ft, fb, &q, 1, ""); LLVMBuildRet(b, LLVMBuildAdd(b, x, x, "")); LLVMDisposeBuilder(b); ok("add2", LLVMOrcLLJITAddLLVMIRModule(j, jd, LLVMOrcCreateNewThreadSafeModule(m2, ts))); LLVMOrcDisposeThreadSafeContext(ts);
  LLVMOrcExecutorAddress a[4]; const char *ns[] = {"fib", "poly", "say", "twice"}; for (int i = 0; i < 4; i++) ok(ns[i], LLVMOrcLLJITLookup(j, &a[i], ns[i])); use((void *)a[0], (void *)a[1], (void *)a[2]); printf("twice %d\n", ((int (*)(int))a[3])(10)); ok("dispose", LLVMOrcDisposeLLJIT(j)); return 0;
}
