// What the verifier says of broken functions and modules.
#include "common.h"
static int n;
static V start(T ret, int np, T *ps) { char s[20]; sprintf(s, "t%d", n++); return fn(s, ret, np, ps); }
static void check(void) {
  char *e = 0; LLVMBool r = LLVMVerifyModule(m, LLVMReturnStatusAction, &e); printf("== %d: %d\n%s\n", n - 1, r, e ? e : "(null)"); LLVMDisposeMessage(e);
  while (LLVMGetFirstFunction(m)) { V f = LLVMGetFirstFunction(m); LLVMReplaceAllUsesWith(f, LLVMGetUndef(ptr)); LLVMDeleteFunction(f); }
}
#define BB(f, s) LLVMAppendBasicBlockInContext(c, f, s)
#define AT(x) LLVMPositionBuilderAtEnd(b, x)
int main() {
  setup("verify"); T ps[] = {i32, i64, ptr, f64, i1, LLVMVectorType(i32, 4)}; V f; V p[6];
#define F(ret) f = start(ret, 6, ps); LLVMGetParams(f, p);
  F(vd) LLVMBuildRetVoid(b); check();
  F(vd) check();
  F(vd) LLVMBuildRet(b, p[0]); check();
  F(i32) LLVMBuildRetVoid(b); check();
  F(i32) LLVMBuildRet(b, p[1]); check();
  F(vd) LLVMBuildRetVoid(b); LLVMBuildRetVoid(b); check();
  F(vd) LLVMSetOperand(LLVMBuildAdd(b, p[0], p[0], "x"), 1, p[1]); LLVMBuildRetVoid(b); check();
  F(vd) LLVMBuildAdd(b, p[3], p[3], "x"); LLVMBuildFAdd(b, p[0], p[0], "y"); LLVMBuildShl(b, p[2], p[2], "z"); LLVMBuildAnd(b, p[3], p[3], "w"); LLVMBuildRetVoid(b); check();
  F(vd) LLVMBuildCondBr(b, p[0], LLVMGetEntryBasicBlock(f), LLVMGetEntryBasicBlock(f)); check();
  F(vd) LLVMBuildBr(b, LLVMGetEntryBasicBlock(f)); check();
  F(vd) { V g = start(vd, 1, ps); LLVMBuildRetVoid(b); AT(LLVMGetEntryBasicBlock(f)); T gt = LLVMFunctionType(vd, ps, 1, 0); LLVMBuildCall2(b, gt, g, p, 0, ""); LLVMBuildCall2(b, gt, g, p + 1, 1, ""); LLVMBuildCall2(b, gt, g, p, 2, ""); LLVMBuildRetVoid(b); } check();
  F(i32) { B x = BB(f, "x"), y = BB(f, "y"), z = BB(f, "z"); LLVMBuildCondBr(b, p[4], x, y); AT(x); V a = LLVMBuildAdd(b, p[0], p[0], "a"); LLVMBuildBr(b, z); AT(y); LLVMBuildBr(b, z); AT(z); LLVMBuildRet(b, a); } check();
  F(i32) { B x = BB(f, "x"); LLVMBuildBr(b, x); AT(x); V ph = LLVMBuildPhi(b, i32, "ph"); LLVMBuildRet(b, ph); } check();
  F(i32) { B x = BB(f, "x"); LLVMBuildBr(b, x); AT(x); V ph = LLVMBuildPhi(b, i32, "ph"); LLVMAddIncoming(ph, p, &x, 1); LLVMBuildRet(b, ph); } check();
  F(i32) { B x = BB(f, "x"); B e = LLVMGetEntryBasicBlock(f); LLVMBuildBr(b, x); AT(x); V ph = LLVMBuildPhi(b, i32, "ph"); LLVMAddIncoming(ph, p + 1, &e, 1); V q = LLVMBuildAdd(b, ph, ph, "q"); V p2 = LLVMBuildPhi(b, i32, "late"); LLVMAddIncoming(p2, p, &e, 1); LLVMBuildRet(b, q); } check();
  F(vd) { V x = LLVMBuildAdd(b, p[0], p[0], "x"), y = LLVMBuildAdd(b, x, p[0], "y"); LLVMSetOperand(x, 0, y); LLVMBuildRetVoid(b); } check();
  F(vd) { V g = start(vd, 1, ps); LLVMBuildAdd(b, p[0], p[0], "x"); V o = LLVMBuildAdd(b, LLVMGetParam(g, 0), LLVMGetParam(g, 0), "o"); LLVMBuildRetVoid(b); AT(LLVMGetEntryBasicBlock(f)); LLVMBuildAdd(b, o, p[0], "u"); LLVMBuildBr(b, LLVMGetEntryBasicBlock(g)); } check();
  F(vd) LLVMBuildLoad2(b, i32, p[0], "l"); LLVMBuildStore(b, p[0], p[1]); LLVMBuildRetVoid(b); check();
  F(vd) { V o; o = LLVMBuildICmp(b, 32, p[0], p[0], "c"); LLVMSetOperand(o, 1, p[1]); o = LLVMBuildFCmp(b, 1, p[3], p[3], "d"); LLVMSetOperand(o, 0, p[0]); LLVMSetOperand(o, 1, p[0]); o = LLVMBuildSelect(b, p[4], p[0], p[0], "s"); LLVMSetOperand(o, 2, p[1]); LLVMBuildRetVoid(b); } check();
  F(vd) LLVMBuildTrunc(b, p[0], i64, "a"); LLVMBuildZExt(b, p[1], i32, "b"); LLVMBuildSExt(b, p[1], f64, "c"); LLVMBuildFPToSI(b, p[0], i32, "d"); LLVMBuildSIToFP(b, p[3], f32, "e"); LLVMBuildFPExt(b, p[3], f32, "f"); LLVMBuildFPTrunc(b, p[3], f128, "g"); LLVMBuildBitCast(b, p[0], i64, "h"); LLVMBuildPtrToInt(b, p[0], i64, "i"); LLVMBuildIntToPtr(b, p[2], ptr, "j"); LLVMBuildAddrSpaceCast(b, p[0], ptr, "k"); LLVMBuildRetVoid(b); check();
  F(vd) LLVMBuildGEP2(b, i32, p[2], &p[3], 1, "g"); LLVMBuildGEP2(b, i32, p[2], (V[]){p[0], p[0]}, 2, "h"); LLVMBuildGEP2(b, i32, p[0], p, 1, "i"); LLVMBuildRetVoid(b); check();
  F(vd) LLVMBuildExtractElement(b, p[0], p[0], "a"); LLVMBuildRetVoid(b); check();
  F(vd) { V s = LLVMBuildSwitch(b, p[0], BB(f, "d"), 1); LLVMAddCase(s, LLVMConstInt(i64, 1, 0), LLVMGetLastBasicBlock(f)); LLVMAddCase(s, LLVMConstInt(i32, 1, 0), LLVMGetLastBasicBlock(f)); LLVMAddCase(s, LLVMConstInt(i32, 1, 0), LLVMGetLastBasicBlock(f)); AT(LLVMGetLastBasicBlock(f)); LLVMBuildRetVoid(b); } check();
  F(vd) LLVMBuildAlloca(b, LLVMStructCreateNamed(c, "opq"), "o"); V al = LLVMBuildAlloca(b, i32, "a"); LLVMSetOperand(al, 0, p[3]); LLVMBuildRetVoid(b); check();
  F(vd) { V a = LLVMBuildAtomicRMW(b, LLVMAtomicRMWBinOpAdd, p[2], p[3], LLVMAtomicOrderingMonotonic, 0); a = LLVMBuildAtomicRMW(b, LLVMAtomicRMWBinOpFAdd, p[2], p[0], LLVMAtomicOrderingMonotonic, 0); V l = LLVMBuildLoad2(b, i32, p[2], "l"); LLVMSetOrdering(l, LLVMAtomicOrderingRelease); l = LLVMBuildStore(b, p[0], p[2]); LLVMSetOrdering(l, LLVMAtomicOrderingAcquire); LLVMBuildAtomicCmpXchg(b, p[2], p[0], p[0], LLVMAtomicOrderingMonotonic, LLVMAtomicOrderingRelease, 0); LLVMBuildFence(b, LLVMAtomicOrderingMonotonic, 0, ""); LLVMBuildRetVoid(b); } check();
  F(vd) { B x = BB(f, "x"), y = BB(f, "y"); V i = LLVMBuildInvoke2(b, LLVMFunctionType(vd, 0, 0, 0), p[2], 0, 0, x, y, ""); AT(x); LLVMBuildLandingPad(b, LLVMStructTypeInContext(c, (T[]){ptr, i32}, 2, 0), 0, 0, "lp"); LLVMBuildRetVoid(b); AT(y); LLVMBuildRetVoid(b); } check();
  F(vd) { B u = BB(f, "un"); LLVMBuildRetVoid(b); AT(u); V z = LLVMBuildAdd(b, p[0], p[0], "z"); LLVMSetOperand(z, 0, z); LLVMBuildBr(b, u); } check();
  F(vd) LLVMSetLinkage(LLVMAddFunction(m, "decl", LLVMFunctionType(vd, 0, 0, 0)), LLVMInternalLinkage); LLVMBuildRetVoid(b); check();
  V g = LLVMAddGlobal(m, i32, "g"); LLVMSetLinkage(g, LLVMInternalLinkage); n++; check(); LLVMSetInitializer(g, LLVMConstInt(i64, 1, 0)); n++; check(); LLVMSetLinkage(g, LLVMCommonLinkage); LLVMSetInitializer(g, LLVMConstInt(i32, 1, 0)); n++; check(); LLVMDeleteGlobal(g);
  F(vd) LLVMBuildRetVoid(b); printf("fn %d\n", LLVMVerifyFunction(f, LLVMReturnStatusAction)); F(vd) printf("fn %d\n", LLVMVerifyFunction(f, LLVMPrintMessageAction)); check(); done();
}
