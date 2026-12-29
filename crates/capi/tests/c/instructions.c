// Every builder and every accessor of an instruction.
#include "common.h"
static void info(V i) {
  int o = LLVMGetInstructionOpcode(i);
  printf("  op %d ops %d kind %d term %d", o, LLVMGetNumOperands(i), LLVMGetValueKind(i), !!LLVMIsATerminatorInst(i));
  if (LLVMIsATerminatorInst(i)) { printf(" succ %u:", LLVMGetNumSuccessors(i)); for (int k = 0; k < LLVMGetNumSuccessors(i); k++) printf(" %s", LLVMGetBasicBlockName(LLVMGetSuccessor(i, k))); }
  if (LLVMIsALoadInst(i) || LLVMIsAStoreInst(i) || LLVMIsAAllocaInst(i) || LLVMIsAAtomicRMWInst(i) || LLVMIsAAtomicCmpXchgInst(i)) printf(" align %u", LLVMGetAlignment(i));
  if (LLVMIsALoadInst(i) || LLVMIsAStoreInst(i) || LLVMIsAAtomicRMWInst(i)) printf(" vol %d ord %d", LLVMGetVolatile(i), LLVMGetOrdering(i));
  if (LLVMIsAAtomicRMWInst(i)) printf(" rmw %d single %d", LLVMGetAtomicRMWBinOp(i), LLVMIsAtomicSingleThread(i));
  if (LLVMIsAAtomicCmpXchgInst(i)) printf(" weak %d ok %d fail %d", LLVMGetWeak(i), LLVMGetCmpXchgSuccessOrdering(i), LLVMGetCmpXchgFailureOrdering(i));
  if (LLVMIsACallInst(i) || LLVMIsAInvokeInst(i)) printf(" args %u cc %u tail %d bundles %u", LLVMGetNumArgOperands(i), LLVMGetInstructionCallConv(i), LLVMIsACallInst(i) ? LLVMGetTailCallKind(i) : 0, LLVMGetNumOperandBundles(i));
  if (LLVMIsAPHINode(i)) for (int k = 0; k < LLVMCountIncoming(i); k++) printf(" from %s", LLVMGetBasicBlockName(LLVMGetIncomingBlock(i, k)));
  if (LLVMIsAGetElementPtrInst(i)) printf(" gep %u idx %u in %d", LLVMGEPGetNoWrapFlags(i), LLVMGetNumIndices(i), LLVMIsInBounds(i));
  if (LLVMIsAExtractValueInst(i) || LLVMIsAInsertValueInst(i)) printf(" idx %u %u", LLVMGetNumIndices(i), LLVMGetIndices(i)[0]);
  if (LLVMIsAShuffleVectorInst(i)) { printf(" mask"); for (int k = 0; k < LLVMGetNumMaskElements(i); k++) printf(" %d", LLVMGetMaskValue(i, k)); }
  if (LLVMIsALandingPadInst(i)) printf(" clauses %u cleanup %d", LLVMGetNumClauses(i), LLVMIsCleanup(i));
  if (LLVMCanValueUseFastMathFlags(i)) printf(" fmf %u", LLVMGetFastMathFlags(i));
  if (LLVMIsAICmpInst(i)) printf(" pred %d", LLVMGetICmpPredicate(i));
  if (LLVMIsAFCmpInst(i)) printf(" pred %d", LLVMGetFCmpPredicate(i));
  puts("");
}
int main() {
  setup("instructions");
  T v4 = LLVMVectorType(i32, 4), st = LLVMStructTypeInContext(c, (T[]){i32, f64, LLVMArrayType2(i8, 3)}, 3, 0), i24 = LLVMIntTypeInContext(c, 24);
  T ps[] = {i32, i32, ptr, f64, f32, i1, v4, i64, st, i128, f80};
  T ft = LLVMFunctionType(vd, ps, 11, 0); V f = LLVMAddFunction(m, "f", ft);
  LLVMSetPersonalityFn(f, LLVMAddFunction(m, "pers", LLVMFunctionType(i32, 0, 0, 1)));
  B e = LLVMAppendBasicBlockInContext(c, f, "entry"), t1 = LLVMAppendBasicBlockInContext(c, f, "t1"), t2 = LLVMAppendBasicBlockInContext(c, f, "t2"), t3 = LLVMAppendBasicBlockInContext(c, f, "t3"), lp = LLVMAppendBasicBlockInContext(c, f, "lp"), t5 = LLVMAppendBasicBlockInContext(c, f, "t5"), t6 = LLVMAppendBasicBlockInContext(c, f, "t6"), t7 = LLVMAppendBasicBlockInContext(c, f, "t7"), t8 = LLVMAppendBasicBlockInContext(c, f, "t8");
  LLVMPositionBuilderAtEnd(b, e);
  V p[11]; LLVMGetParams(f, p);
  V a = p[0], d = p[1], q = p[2], x = p[3], y = p[4], k = p[5], v = p[6], l = p[7], s = p[8], w = p[9];
#define BIN(N) LLVMBuild##N(b, a, d, #N);
  BIN(Add) BIN(NSWAdd) BIN(NUWAdd) BIN(Sub) BIN(NSWSub) BIN(NUWSub) BIN(Mul) BIN(NSWMul) BIN(NUWMul) BIN(UDiv) BIN(ExactUDiv) BIN(SDiv) BIN(ExactSDiv) BIN(URem) BIN(SRem) BIN(Shl) BIN(LShr) BIN(AShr) BIN(And) BIN(Or) BIN(Xor)
#define FB(N) LLVMSetFastMathFlags(LLVMBuild##N(b, x, x, #N), fm++ * 13 & 127);
  int fm = 0; FB(FAdd) FB(FSub) FB(FMul) FB(FDiv) FB(FRem)
  for (int i = 0; i < 128; i += 21) LLVMSetFastMathFlags(LLVMBuildFNeg(b, x, "n"), i); LLVMSetFastMathFlags(LLVMBuildFNeg(b, x, "n"), 127);
  LLVMBuildNeg(b, a, "neg"); LLVMBuildNSWNeg(b, a, "neg"); LLVMBuildNUWNeg(b, a, "neg"); LLVMBuildNot(b, v, "not");
  for (int i = LLVMIntEQ; i <= LLVMIntSLE; i++) LLVMBuildICmp(b, i, a, d, "ic"); for (int i = 0; i < 16; i++) LLVMBuildFCmp(b, i, x, x, "fc"); LLVMBuildICmp(b, 33, v, v, "vc");
  V ss = LLVMBuildICmp(b, LLVMIntULT, a, d, "ss"); LLVMSetICmpSameSign(ss, 1);
  V o = LLVMBuildOr(b, a, d, "dis"); LLVMSetIsDisjoint(o, 1); V z = LLVMBuildZExt(b, a, i64, "z"); LLVMSetNNeg(z, 1); V tr = LLVMBuildTrunc(b, l, i32, "tr"); LLVMSetNUW(tr, 1); LLVMSetNSW(tr, 1);
  LLVMBuildSExt(b, a, i128, "sx"); LLVMBuildFPToUI(b, x, i32, "fu"); LLVMBuildFPToSI(b, x, i64, "fs"); LLVMBuildUIToFP(b, a, f32, "uf"); LLVMBuildSIToFP(b, a, f16, "sf"); LLVMBuildFPTrunc(b, x, bf16, "ft"); LLVMBuildFPExt(b, y, f128, "fe"); LLVMBuildPtrToInt(b, q, i64, "pi"); LLVMBuildIntToPtr(b, l, ptr, "ip"); LLVMBuildBitCast(b, a, f32, "bc"); LLVMBuildAddrSpaceCast(b, q, LLVMPointerTypeInContext(c, 1), "as");
  LLVMBuildZExtOrBitCast(b, a, i64, "zb"); LLVMBuildZExtOrBitCast(b, a, f32, "zb"); LLVMBuildSExtOrBitCast(b, a, i64, "sb"); LLVMBuildTruncOrBitCast(b, l, i32, "tb"); LLVMBuildTruncOrBitCast(b, l, f64, "tb"); LLVMBuildPointerCast(b, q, i64, "pc"); LLVMBuildPointerCast(b, q, ptr, "pc"); LLVMBuildIntCast2(b, a, i64, 1, "ic1"); LLVMBuildIntCast2(b, a, i64, 0, "ic0"); LLVMBuildIntCast2(b, l, i32, 0, "ict"); LLVMBuildIntCast(b, a, i64, "ico"); LLVMBuildFPCast(b, x, f32, "fpc"); LLVMBuildFPCast(b, y, f64, "fpc"); LLVMBuildCast(b, LLVMTrunc, l, i8, "cst");
  T cs[] = {i1, i32, i64, f32, f64, ptr, v4, LLVMVectorType(f32, 4), i128, f128};
  for (int i = 0; i < 10; i++) for (int j = 0; j < 10; j++) if ((LLVMGetTypeKind(cs[i]) == LLVMVectorTypeKind) == (LLVMGetTypeKind(cs[j]) == LLVMVectorTypeKind) && !(i == 5 && (j == 3 || j == 4 || j == 9)) && !(j == 5 && (i == 3 || i == 4 || i == 9))) printf("%d ", LLVMGetCastOpcode(LLVMGetUndef(cs[i]), i & 1, cs[j], j & 1)); puts("");
  V al = LLVMBuildAlloca(b, st, "al"); LLVMSetAlignment(al, 32); LLVMBuildAlloca(b, i24, "al"); LLVMBuildArrayAlloca(b, i8, l, "arr"); pt("allocated", LLVMGetAllocatedType(al));
  V ld = LLVMBuildLoad2(b, i32, q, "ld"); LLVMSetVolatile(ld, 1); LLVMSetAlignment(ld, 1); ld = LLVMBuildLoad2(b, i32, q, "ld"); LLVMSetOrdering(ld, LLVMAtomicOrderingAcquire); LLVMSetAtomicSingleThread(ld, 1); LLVMBuildLoad2(b, st, q, "ld"); LLVMBuildLoad2(b, f80, q, "ld"); LLVMBuildLoad2(b, v4, q, "ld");
  V sr = LLVMBuildStore(b, a, q); LLVMSetOrdering(sr, LLVMAtomicOrderingRelease); LLVMSetVolatile(sr, 1); LLVMBuildStore(b, s, q); LLVMBuildStore(b, k, q);
  LLVMBuildGEP2(b, st, q, (V[]){a, LLVMConstInt(i32, 2, 0), l}, 3, "gep"); LLVMBuildInBoundsGEP2(b, i32, q, &a, 1, "gep"); LLVMBuildGEPWithNoWrapFlags(b, i32, q, &a, 1, "gep", LLVMGEPFlagNUSW | LLVMGEPFlagNUW); V g = LLVMBuildStructGEP2(b, st, q, 2, "sg"); LLVMSetIsInBounds(g, 0); LLVMGEPSetNoWrapFlags(LLVMBuildGEP2(b, i8, q, &a, 1, "gep"), 3); LLVMBuildGEP2(b, i8, q, &v, 1, "vgep"); pt("source", LLVMGetGEPSourceElementType(g));
  LLVMBuildFence(b, LLVMAtomicOrderingAcquireRelease, 0, ""); unsigned sc = LLVMGetSyncScopeID(c, "my", 2); LLVMBuildFenceSyncScope(b, LLVMAtomicOrderingAcquire, sc, ""); printf("scope %u %u %u\n", sc, LLVMGetSyncScopeID(c, "", 0), LLVMGetSyncScopeID(c, "singlethread", 12));
  for (int i = 0; i <= LLVMAtomicRMWBinOpFMinimumNum; i++) { int fp = i >= 11 && i <= 14 || i >= 19; LLVMBuildAtomicRMW(b, i, q, fp ? x : a, LLVMAtomicOrderingMonotonic + (i % 5) + ((i % 5) > 0), i & 1); }
  V cx = LLVMBuildAtomicCmpXchg(b, q, l, l, LLVMAtomicOrderingSequentiallyConsistent, LLVMAtomicOrderingMonotonic, 0); LLVMSetWeak(cx, 1); LLVMSetVolatile(cx, 1); LLVMSetCmpXchgFailureOrdering(cx, LLVMAtomicOrderingAcquire); LLVMBuildAtomicCmpXchgSyncScope(b, q, q, q, LLVMAtomicOrderingRelease, LLVMAtomicOrderingMonotonic, sc);
  LLVMBuildSelect(b, k, a, d, "sel"); V fs = LLVMBuildSelect(b, k, x, x, "sel"); LLVMSetFastMathFlags(fs, 2); LLVMBuildVAArg(b, q, f64, "va"); LLVMBuildExtractElement(b, v, a, "xe"); LLVMBuildInsertElement(b, v, a, d, "ie"); LLVMBuildShuffleVector(b, v, v, LLVMConstVector((V[]){LLVMConstInt(i32, 7, 0), LLVMGetPoison(i32), LLVMConstInt(i32, 0, 0)}, 3), "sh"); LLVMBuildShuffleVector(b, v, v, LLVMConstNull(v4), "sh0"); LLVMBuildExtractValue(b, s, 2, "xv"); LLVMBuildInsertValue(b, s, x, 1, "iv"); LLVMBuildFreeze(b, a, "fz"); LLVMBuildIsNull(b, q, "nl"); LLVMBuildIsNotNull(b, a, "nn"); LLVMBuildPtrDiff2(b, i8, q, q, "pd"); LLVMBuildPtrDiff2(b, st, q, q, "pd");
  T vt = LLVMFunctionType(i32, &ptr, 1, 1); V pf = LLVMAddFunction(m, "printf", vt); V cl = LLVMBuildCall2(b, vt, pf, (V[]){q, a, x}, 3, "cl"); LLVMSetTailCallKind(cl, LLVMTailCallKindNoTail); LLVMBuildCall2(b, LLVMFunctionType(vd, 0, 0, 0), q, 0, 0, ""); LLVMOperandBundleRef bu = LLVMCreateOperandBundle("deopt", 5, (V[]){a, q}, 2), bv = LLVMCreateOperandBundle("x", 1, 0, 0); cl = LLVMBuildCallWithOperandBundles(b, vt, pf, &q, 1, (LLVMOperandBundleRef[]){bu, bv}, 2, "bd"); LLVMOperandBundleRef bw = LLVMGetOperandBundleAtIndex(cl, 0); size_t n; const char *tg = LLVMGetOperandBundleTag(bw, &n); printf("%s %u\n", tg, LLVMGetNumOperandBundleArgs(bw)); pv("arg", LLVMGetOperandBundleArgAtIndex(bw, 1)); LLVMDisposeOperandBundle(bu); LLVMDisposeOperandBundle(bv); LLVMDisposeOperandBundle(bw); pt("called", LLVMGetCalledFunctionType(cl)); printf("%d\n", LLVMGetCalledValue(cl) == pf);
  V ia = LLVMGetInlineAsm(LLVMFunctionType(i32, &i32, 1, 0), "mov \"$1\", $0", 12, "=r,r", 4, 1, 1, LLVMInlineAsmDialectIntel, 1); LLVMBuildCall2(b, LLVMFunctionType(i32, &i32, 1, 0), ia, &a, 1, "as"); pv("asm", ia);
  LLVMBuildBr(b, t1);
  LLVMPositionBuilderAtEnd(b, t1); V ph = LLVMBuildPhi(b, i32, "ph"); LLVMAddIncoming(ph, (V[]){a, d}, (B[]){e, t2}, 2); V p2 = LLVMBuildPhi(b, f64, "ph"); LLVMAddIncoming(p2, (V[]){x}, (B[]){e}, 1); LLVMAddIncoming(p2, (V[]){LLVMConstReal(f64, 2)}, (B[]){t2}, 1); LLVMSetFastMathFlags(p2, 127); LLVMBuildCondBr(b, k, t2, t3);
  LLVMPositionBuilderAtEnd(b, t2); V sw = LLVMBuildSwitch(b, a, t1, 1); for (int i = 0; i < 9; i++) LLVMAddCase(sw, LLVMConstInt(i32, i * 3, 0), i & 1 ? t3 : t5); printf("cases %u default %s\n", LLVMGetNumSuccessors(sw), LLVMGetBasicBlockName(LLVMGetSwitchDefaultDest(sw))); pv("case", LLVMGetSwitchCaseValue(sw, 2));
  LLVMPositionBuilderAtEnd(b, t3); V in = LLVMBuildInvoke2(b, vt, pf, (V[]){q, a}, 2, t5, lp, "inv"); LLVMSetNormalDest(in, t6); printf("%s %s\n", LLVMGetBasicBlockName(LLVMGetNormalDest(in)), LLVMGetBasicBlockName(LLVMGetUnwindDest(in)));
  LLVMPositionBuilderAtEnd(b, lp); T lt = LLVMStructTypeInContext(c, (T[]){ptr, i32}, 2, 0); V pad = LLVMBuildLandingPad(b, lt, 0, 2, "lp"); LLVMAddClause(pad, LLVMConstNull(ptr)); LLVMAddClause(pad, LLVMConstArray2(ptr, (V[]){pf}, 1)); LLVMSetCleanup(pad, 1); LLVMBuildResume(b, pad);
  LLVMPositionBuilderAtEnd(b, t5); V ib = LLVMBuildIndirectBr(b, q, 2); LLVMAddDestination(ib, t6); LLVMAddDestination(ib, t7);
  LLVMPositionBuilderAtEnd(b, t6); LLVMBuildUnreachable(b); LLVMPositionBuilderAtEnd(b, t7); LLVMBuildCallBr(b, LLVMFunctionType(vd, 0, 0, 0), LLVMGetInlineAsm(LLVMFunctionType(vd, 0, 0, 0), "", 0, "!i", 2, 1, 0, 0, 0), t8, &t6, 1, 0, 0, 0, 0, ""); LLVMPositionBuilderAtEnd(b, t8); LLVMBuildRetVoid(b);
  V ag = LLVMAddFunction(m, "ag", LLVMFunctionType(LLVMStructTypeInContext(c, ps, 2, 0), ps, 2, 0)); LLVMPositionBuilderAtEnd(b, LLVMAppendBasicBlockInContext(c, ag, "")); LLVMBuildAggregateRet(b, (V[]){LLVMGetParam(ag, 0), LLVMGetParam(ag, 1)}, 2);
  // Windows exceptions.
  V wf = LLVMAddFunction(m, "seh", LLVMFunctionType(vd, 0, 0, 0)); B b1 = LLVMAppendBasicBlockInContext(c, wf, "a"), b2 = LLVMAppendBasicBlockInContext(c, wf, "cs"), b3 = LLVMAppendBasicBlockInContext(c, wf, "cp"), b4 = LLVMAppendBasicBlockInContext(c, wf, "cl"), b5 = LLVMAppendBasicBlockInContext(c, wf, "end"); LLVMPositionBuilderAtEnd(b, b1); LLVMBuildInvoke2(b, LLVMFunctionType(vd, 0, 0, 0), wf, 0, 0, b5, b2, ""); LLVMPositionBuilderAtEnd(b, b2); V csw = LLVMBuildCatchSwitch(b, 0, b4, 1, "cs"); LLVMAddHandler(csw, b3); printf("handlers %u unwind %s\n", LLVMGetNumHandlers(csw), LLVMGetBasicBlockName(LLVMGetUnwindDest(csw))); LLVMPositionBuilderAtEnd(b, b3); V cpd = LLVMBuildCatchPad(b, csw, (V[]){LLVMConstNull(ptr), LLVMConstInt(i32, 64, 0)}, 2, "cp"); printf("%d %u\n", LLVMGetParentCatchSwitch(cpd) == csw, LLVMGetNumArgOperands(cpd)); pv("cp arg", LLVMGetArgOperand(cpd, 1)); LLVMBuildCatchRet(b, cpd, b5); LLVMPositionBuilderAtEnd(b, b4); V cu = LLVMBuildCleanupPad(b, 0, 0, 0, "cu"); LLVMBuildCleanupRet(b, cu, 0); LLVMPositionBuilderAtEnd(b, b5); LLVMBuildRetVoid(b);
  for (V fn = LLVMGetFirstFunction(m); fn; fn = LLVMGetNextFunction(fn)) for (B bb = LLVMGetFirstBasicBlock(fn); bb; bb = LLVMGetNextBasicBlock(bb)) for (V i = LLVMGetFirstInstruction(bb); i; i = LLVMGetNextInstruction(i)) { pv("i", i); info(i); }
  pm(m); done();
}
