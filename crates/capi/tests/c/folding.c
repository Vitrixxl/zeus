// Constant folding in builders and constant expressions.
#include "common.h"
static void pd(const char *w, V v) { pv(w, v); if (LLVMIsAInstruction(v)) LLVMInstructionEraseFromParent(v); }
int main() {
  setup("folding");
  T f_ps[] = {i32, ptr};
  fn("f", vd, 2, f_ps);
  V g = LLVMAddGlobal(m, i64, "g"), w = LLVMAddGlobal(m, i64, "w"), f = LLVMGetNamedFunction(m, "f");
  LLVMSetLinkage(w, LLVMExternalWeakLinkage);
  T ints[] = {i1, i8, i32, i64, i128, LLVMIntTypeInContext(c, 77)};
  long long vals[] = {0, 1, -1, 2, 5, 31, 127, -128, 0x7fffffff};
  int bin[] = {LLVMAdd, LLVMSub, LLVMMul, LLVMUDiv, LLVMSDiv, LLVMURem, LLVMSRem, LLVMShl, LLVMLShr, LLVMAShr, LLVMAnd, LLVMOr, LLVMXor};
  for (int t = 0; t < 6; t++) {
    V k[13]; int n = 0;
    for (int i = 0; i < 9; i++) k[n++] = LLVMConstInt(ints[t], vals[i], 1);
    k[n++] = LLVMGetUndef(ints[t]); k[n++] = LLVMGetPoison(ints[t]);
    k[n++] = LLVMConstPtrToInt(g, ints[t]);
    k[n++] = LLVMConstAdd(LLVMConstPtrToInt(g, ints[t]), LLVMConstInt(ints[t], 3, 0));
    for (int o = 0; o < 13; o++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) if (t || i < 11 && j < 11) {
      printf("%d %d %d %d ", t, bin[o], i, j); pd("", LLVMBuildBinOp(b, bin[o], k[i], k[j], ""));
    }
    for (int p = LLVMIntEQ; p <= LLVMIntSLE; p++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) if (t || i < 11 && j < 11) {
      printf("%d icmp%d %d %d ", t, p, i, j); pd("", LLVMBuildICmp(b, p, k[i], k[j], ""));
    }
  }
  T fl[] = {f16, bf16, f32, f64, f80, f128};
  double fv[] = {0.0, -0.0, 1.0, -1.5, 0.1, 3.14159, 1e30, 1.0 / 0.0, 65504};
  int fb[] = {LLVMFAdd, LLVMFSub, LLVMFMul, LLVMFDiv, LLVMFRem};
  for (int t = 0; t < 6; t++) {
    V k[11]; int n = 0;
    for (int i = 0; i < 9; i++) { k[n] = LLVMConstReal(fl[t], fv[i]); pv("real", k[n]); LLVMBool lost; double d = LLVMConstRealGetDouble(k[n], &lost); printf("%a %d\n", d, lost); n++; }
    k[n++] = LLVMGetUndef(fl[t]); k[n++] = LLVMGetPoison(fl[t]);
    if (t < 4) for (int o = 0; o < 5; o++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
      printf("f%d %d %d %d ", t, fb[o], i, j); pd("", LLVMBuildBinOp(b, fb[o], k[i], k[j], ""));
    }
    if (t < 4) for (int p = 0; p < 16; p++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
      printf("f%d fcmp%d %d %d ", t, p, i, j); pd("", LLVMBuildFCmp(b, p, k[i], k[j], ""));
    }
    for (int i = 0; i < n; i++) pd("fneg", LLVMBuildFNeg(b, k[i], ""));
    for (int u = 0; u < 6; u++) for (int i = 0; i < n; i++) if (fl[u] != fl[t]) {
      printf("cast %d->%d %d ", t, u, i); pd("", LLVMBuildFPCast(b, k[i], fl[u], ""));
    }
    for (int u = 0; u < 6; u++) for (int i = 0; i < n; i++) {
      printf("%d->i%d %d ", t, u, i); pd("si", LLVMBuildFPToSI(b, k[i], ints[u], "")); pd("ui", LLVMBuildFPToUI(b, k[i], ints[u], ""));
    }
    for (int u = 0; u < 6; u++) for (int i = 0; i < 9; i++) {
      V x = LLVMConstInt(ints[u], vals[i], 1);
      printf("i%d->%d %d ", u, t, i); pd("si", LLVMBuildSIToFP(b, x, fl[t], "")); pd("ui", LLVMBuildUIToFP(b, x, fl[t], ""));
    }
  }
  for (int t = 0; t < 6; t++) for (int u = 0; u < 6; u++) for (int i = 0; i < 9; i++) {
    V x = LLVMConstInt(ints[t], vals[i], 1);
    printf("int %d->%d %d ", t, u, i); pd("", LLVMBuildIntCast2(b, x, ints[u], i & 1, ""));
  }
  const char *reals[] = {"0.1", "1", "-2.5e10", "1e-40", "1e400", "123456789.123456789", "6.1e-5", "0x1.8p3", "3.4028236e38", "inf", "1e-4950"};
  for (int t = 0; t < 6; t++) for (int i = 0; i < 11; i++) pv(reals[i], LLVMConstRealOfString(fl[t], reals[i]));
  const char *is[] = {"0", "12345678901234567890123", "-77", "ff"};
  for (int i = 0; i < 4; i++) pv(is[i], LLVMConstIntOfString(i128, is[i], i == 3 ? 16 : 10));
  uint64_t nan[] = {0x7ff0000000000001, 0}, nan2[] = {0xfff8000000000123, 0}, fb2[] = {0x7fc00000, 0}, fb3[] = {0x7f800001}, x80[] = {0x8000000000000000, 0x7fff}, q[] = {1, 0x7fff000000000000};
  pv("nan", LLVMConstFPFromBits(f64, nan)); pv("nan", LLVMConstFPFromBits(f64, nan2)); pv("nan", LLVMConstFPFromBits(f32, fb2)); pv("nan", LLVMConstFPFromBits(f32, fb3)); pv("inf80", LLVMConstFPFromBits(f80, x80)); pv("nan128", LLVMConstFPFromBits(f128, q));
  // Pointers.
  V nul = LLVMConstNull(ptr), ps[] = {nul, g, w, f, LLVMGetUndef(ptr), LLVMConstGEP2(i8, g, &(V){LLVMConstInt(i64, 4, 0)}, 1)};
  for (int p = LLVMIntEQ; p <= LLVMIntSLE; p++) for (int i = 0; i < 6; i++) for (int j = 0; j < 6; j++) {
    printf("ptr icmp%d %d %d ", p, i, j); pd("", LLVMBuildICmp(b, p, ps[i], ps[j], ""));
  }
  for (int i = 0; i < 6; i++) {
    pd("isnull", LLVMBuildIsNull(b, ps[i], "")); pv("ptrtoint", LLVMConstPtrToInt(ps[i], i64)); pv("bitcast", LLVMConstBitCast(ps[i], ptr));
    pv("space", LLVMConstAddrSpaceCast(ps[i], LLVMPointerTypeInContext(c, 3)));
    pv("round trip", LLVMConstIntToPtr(LLVMConstPtrToInt(ps[i], i64), ptr)); pv("trunc", LLVMConstTrunc(LLVMConstPtrToInt(ps[i], i64), i32));
  }
  // Addresses.
  T st = LLVMStructTypeInContext(c, (T[]){i8, i64, LLVMArrayType2(i16, 5)}, 3, 0);
  V z = LLVMConstInt(i32, 0, 0), one = LLVMConstInt(i32, 1, 0), two = LLVMConstInt(i64, 2, 0);
  pv("gep", LLVMConstGEP2(st, g, (V[]){z, two = LLVMConstInt(i32, 2, 0), LLVMConstInt(i64, 3, 0)}, 3));
  pv("gep0", LLVMConstGEP2(st, g, (V[]){z, z}, 2)); pv("gep in", LLVMConstInBoundsGEP2(st, g, (V[]){one, one}, 2));
  pv("gep nuw", LLVMConstGEPWithNoWrapFlags(st, g, (V[]){one, one}, 2, LLVMGEPFlagNUW | LLVMGEPFlagNUSW)); pv("gep null", LLVMConstGEP2(i64, nul, &one, 1));
  pv("gep gep", LLVMConstGEP2(i8, LLVMConstGEP2(i8, g, &one, 1), &one, 1)); pv("gep undef", LLVMConstGEP2(i8, LLVMGetUndef(ptr), &one, 1)); pv("gep poison", LLVMConstGEP2(i8, LLVMGetPoison(ptr), &one, 1));
  pd("build gep", LLVMBuildGEP2(b, st, g, (V[]){z, one}, 2, "")); pd("build struct gep", LLVMBuildStructGEP2(b, st, g, 1, "")); pd("build struct gep0", LLVMBuildStructGEP2(b, st, g, 0, ""));
  pv("gep vec", LLVMConstGEP2(i8, g, (V[]){LLVMConstVector((V[]){one, z}, 2)}, 1));
  // Aggregates and vectors.
  V vec = LLVMConstVector((V[]){one, z, LLVMGetUndef(i32), LLVMConstInt(i32, 9, 0)}, 4), v2 = LLVMConstVector((V[]){one, one, one, one}, 4), vz = LLVMConstNull(LLVMVectorType(i32, 4));
  V agg = LLVMConstStructInContext(c, (V[]){LLVMConstInt(i8, 1, 0), LLVMConstPtrToInt(g, i64), LLVMConstNull(LLVMArrayType2(i16, 5))}, 3, 0);
  V vs[] = {vec, v2, vz, LLVMGetUndef(LLVMVectorType(i32, 4)), LLVMGetPoison(LLVMVectorType(i32, 4)), LLVMConstAllOnes(LLVMVectorType(i32, 4))};
  for (int i = 0; i < 6; i++) {
    pv("vec", vs[i]);
    for (int j = 0; j < 6; j++) for (int o = 0; o < 13; o++) { printf("v %d %d %d ", bin[o], i, j); pd("", LLVMBuildBinOp(b, bin[o], vs[i], vs[j], "")); }
    for (int j = 0; j < 6; j++) { pd("vicmp", LLVMBuildICmp(b, LLVMIntSLT, vs[i], vs[j], "")); }
    for (int e = 0; e < 5; e++) { pd("elt", LLVMBuildExtractElement(b, vs[i], LLVMConstInt(i32, e, 0), "")); pd("ins", LLVMBuildInsertElement(b, vs[i], LLVMConstInt(i32, 7, 0), LLVMConstInt(i32, e, 0), "")); pv("agg elt", LLVMGetAggregateElement(vs[i], e)); }
    for (int j = 0; j < 6; j++) pd("shuf", LLVMBuildShuffleVector(b, vs[i], vs[j], LLVMConstVector((V[]){z, LLVMConstInt(i32, 5, 0), LLVMGetPoison(i32)}, 3), ""));
    pd("zext", LLVMBuildZExt(b, vs[i], LLVMVectorType(i64, 4), "")); pd("trunc", LLVMBuildTrunc(b, vs[i], LLVMVectorType(i8, 4), "")); pd("fp", LLVMBuildSIToFP(b, vs[i], LLVMVectorType(f32, 4), ""));
    pd("not", LLVMBuildNot(b, vs[i], "")); pv("neg", LLVMConstNeg(vs[i])); pv("cnot", LLVMConstNot(vs[i])); printf("null %d\n", LLVMIsNull(vs[i]));
  }
  for (int i = 0; i < 3; i++) { pd("field", LLVMBuildExtractValue(b, agg, i, "")); pv("agg elt", LLVMGetAggregateElement(agg, i)); }
  pd("insert", LLVMBuildInsertValue(b, agg, LLVMConstInt(i8, 77, 0), 0, "")); pd("insert undef", LLVMBuildInsertValue(b, LLVMGetUndef(st), LLVMConstInt(i8, 77, 0), 0, "")); pd("insert poison", LLVMBuildInsertValue(b, LLVMGetPoison(st), LLVMConstInt(i64, 77, 0), 1, "")); pd("insert var", LLVMBuildInsertValue(b, agg, LLVMBuildLoad2(b, i8, g, "ld"), 0, "iv"));
  V sel[] = {LLVMConstInt(i1, 0, 0), LLVMConstInt(i1, 1, 0), LLVMGetUndef(i1), LLVMGetPoison(i1)};
  for (int i = 0; i < 4; i++) { pd("select", LLVMBuildSelect(b, sel[i], one, z, "")); pd("select u", LLVMBuildSelect(b, sel[i], LLVMGetUndef(i32), z, "")); pd("select var", LLVMBuildSelect(b, sel[i], LLVMGetParam(f, 0), z, "s")); }
  // Uniform aggregates.
  pv("arr0", LLVMConstArray2(i32, 0, 0)); pv("arr z", LLVMConstArray2(i32, (V[]){z, z}, 2)); pv("arr u", LLVMConstArray2(i32, (V[]){LLVMGetUndef(i32), LLVMGetUndef(i32)}, 2)); pv("arr p", LLVMConstArray2(i32, (V[]){LLVMGetPoison(i32)}, 1)); pv("arr m", LLVMConstArray2(i32, (V[]){LLVMGetUndef(i32), z}, 2)); pv("arr ptr", LLVMConstArray2(ptr, (V[]){g, nul}, 2)); pv("arr null", LLVMConstArray2(ptr, (V[]){nul, nul}, 2)); pv("arr i1", LLVMConstArray2(i1, sel, 2)); pv("arr half", LLVMConstArray2(f16, (V[]){LLVMConstReal(f16, 1), LLVMConstReal(f16, 0.5)}, 2)); pv("arr i24", LLVMConstArray2(LLVMIntTypeInContext(c, 24), (V[]){LLVMConstInt(LLVMIntTypeInContext(c, 24), 5, 0)}, 1));
  pv("struct0", LLVMConstStructInContext(c, 0, 0, 0)); pv("struct z", LLVMConstStructInContext(c, (V[]){z, nul}, 2, 0)); pv("struct u", LLVMConstStructInContext(c, (V[]){LLVMGetUndef(i32), LLVMGetPoison(i32)}, 2, 1)); pv("packed", LLVMConstStructInContext(c, (V[]){one, LLVMConstReal(f32, 2)}, 2, 1)); pv("data", LLVMConstDataArray(i16, "\1\0\2\0", 4)); pv("string", LLVMConstStringInContext2(c, "a\0b\"\\\x7f\xff", 7, 1)); pv("string0", LLVMConstStringInContext2(c, "", 0, 1)); pv("string nul", LLVMConstStringInContext2(c, "", 0, 0));
  size_t n; V s = LLVMConstStringInContext2(c, "hello", 5, 1); printf("%d %.*s\n", LLVMIsConstantString(s), 5, LLVMGetAsString(s, &n)); printf("%zu\n", n);
  pm(m); done();
}
