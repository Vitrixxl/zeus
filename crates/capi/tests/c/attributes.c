// Attribute kinds, and every intrinsic: number, name, signature, attributes.
#include "common.h"
int main() {
  setup("attributes");
  printf("last %u\n", LLVMGetLastEnumAttributeKind());
  const char *names[] = {"alwaysinline", "noinline", "nounwind", "readnone", "zeroext", "signext", "noreturn", "cold", "optnone", "sspstrong", "willreturn", "mustprogress", "naked", "minsize", "optsize", "nofree", "nosync", "speculatable", "returns_twice", "uwtable", "alignstack", "bogus", "", "sret", "byval", "elementtype", "align", "dereferenceable", "memory", "captures", "range", "nofpclass", "allocsize", "vscale_range", "allockind", "dereferenceable_or_null", "inreg", "nest", "returned", "swiftself", "swifterror", "noundef", "nonnull", "noalias", "writeonly", "readonly", "immarg", "nocapture", "denormal_fpenv", "dead_on_return", "byref", "inalloca", "preallocated"};
  for (int i = 0; i < sizeof names / sizeof *names; i++) printf("%s %u\n", names[i], LLVMGetEnumAttributeKindForName(names[i], strlen(names[i])));
#define K(s) LLVMGetEnumAttributeKindForName(s, strlen(s))
#define E(s, v) LLVMCreateEnumAttribute(c, K(s), v)
  T ps[] = {i32, ptr, ptr, i64};
  V f = LLVMAddFunction(m, "f", LLVMFunctionType(ptr, ps, 4, 1));
  const char *fe[] = {"noinline", "nounwind", "cold", "optnone", "sspstrong", "willreturn", "norecurse", "noredzone", "strictfp"};
  for (int i = 0; i < 9; i++) LLVMAddAttributeAtIndex(f, LLVMAttributeFunctionIndex, E(fe[i], 0));
  LLVMAddAttributeAtIndex(f, -1, E("uwtable", 2)); LLVMAddAttributeAtIndex(f, -1, E("alignstack", 16)); LLVMAddAttributeAtIndex(f, -1, E("allocsize", (1ull << 32) | 0xffffffff)); LLVMAddAttributeAtIndex(f, -1, E("vscale_range", (1ull << 32) | 16));
  LLVMAddAttributeAtIndex(f, -1, LLVMCreateStringAttribute(c, "zeta", 4, "1", 1)); LLVMAddAttributeAtIndex(f, -1, LLVMCreateStringAttribute(c, "alpha", 5, "", 0)); LLVMAddTargetDependentFunctionAttr(f, "target-cpu", "haswell"); LLVMAddAttributeAtIndex(f, -1, LLVMCreateStringAttribute(c, "zeta", 4, "2", 1));
  LLVMAddAttributeAtIndex(f, 0, E("noalias", 0)); LLVMAddAttributeAtIndex(f, 0, E("align", 16)); LLVMAddAttributeAtIndex(f, 0, E("dereferenceable", 8)); LLVMAddAttributeAtIndex(f, 0, E("noundef", 0));
  LLVMAddAttributeAtIndex(f, 1, E("zeroext", 0)); LLVMAddAttributeAtIndex(f, 1, LLVMCreateConstantRangeAttribute(c, K("range"), 32, (uint64_t[]){0xfffffff0}, (uint64_t[]){10}));
  LLVMAddAttributeAtIndex(f, 2, LLVMCreateTypeAttribute(c, K("sret"), LLVMStructTypeInContext(c, ps, 2, 0))); LLVMSetParamAlignment(LLVMGetParam(f, 1), 8); LLVMAddAttributeAtIndex(f, 3, LLVMCreateTypeAttribute(c, K("byval"), i64)); LLVMAddAttributeAtIndex(f, 3, E("dereferenceable_or_null", 24)); LLVMAddAttributeAtIndex(f, 2, E("nofpclass", 3));
  for (int i = 0; i < 128; i++) { V g = LLVMAddFunction(m, "mem", LLVMFunctionType(vd, ps + 1, 1, 0)); LLVMAddAttributeAtIndex(g, -1, E("memory", i * 33 & 255)); LLVMAddAttributeAtIndex(g, 1, E("captures", i * 7 & 255)); LLVMAddAttributeAtIndex(g, 0, E("nofpclass", i * 57 & 1023)); LLVMAddAttributeAtIndex(g, -1, E("allockind", i & 63)); }
  for (int i = 0; i < 16; i++) { V g = LLVMAddFunction(m, "den", LLVMFunctionType(vd, 0, 0, 0)); LLVMAddAttributeAtIndex(g, -1, LLVMCreateDenormalFPEnvAttribute(c, i & 3, i >> 2, (i * 7) & 3, (i * 5 >> 2) & 3)); }
  for (int x = -1; x < 6; x++) { unsigned n = LLVMGetAttributeCountAtIndex(f, x); LLVMAttributeRef l[64]; LLVMGetAttributesAtIndex(f, x, l); printf("at %d: %u", x, n);
    for (int i = 0; i < n; i++) if (LLVMIsStringAttribute(l[i])) { unsigned a, z; const char *k = LLVMGetStringAttributeKind(l[i], &a), *v = LLVMGetStringAttributeValue(l[i], &z); printf(" '%.*s'='%.*s'", a, k, z, v); } else printf(" %u:%d%d=%llu", LLVMGetEnumAttributeKind(l[i]), LLVMIsEnumAttribute(l[i]), LLVMIsTypeAttribute(l[i]), LLVMIsTypeAttribute(l[i]) ? 0ull : LLVMIsEnumAttribute(l[i]) ? LLVMGetEnumAttributeValue(l[i]) : 1ull); puts(""); }
  pt("sret", LLVMGetTypeAttributeValue(LLVMGetEnumAttributeAtIndex(f, 2, K("sret"))));
  LLVMRemoveEnumAttributeAtIndex(f, -1, K("cold")); LLVMRemoveStringAttributeAtIndex(f, -1, "zeta", 4); printf("%p %p\n", LLVMGetEnumAttributeAtIndex(f, -1, K("cold")), LLVMGetStringAttributeAtIndex(f, -1, "zeta", 4));
  V h = fn("caller", vd, 4, ps); V args[] = {LLVMGetParam(h, 0), LLVMGetParam(h, 1), LLVMGetParam(h, 2), LLVMGetParam(h, 3)}; V call = LLVMBuildCall2(b, LLVMGlobalGetValueType(f), f, args, 4, "r"); LLVMAddCallSiteAttribute(call, -1, E("nounwind", 0)); LLVMAddCallSiteAttribute(call, 0, E("nonnull", 0)); LLVMAddCallSiteAttribute(call, 1, E("signext", 0)); LLVMSetInstrParamAlignment(call, 2, 4); LLVMSetInstructionCallConv(call, LLVMFastCallConv); printf("%u %u\n", LLVMGetCallSiteAttributeCount(call, -1), LLVMGetInstructionCallConv(call)); LLVMBuildCall2(b, LLVMGlobalGetValueType(f), f, args, 4, "r"); LLVMRemoveCallSiteEnumAttribute(call, 0, K("nonnull")); LLVMBuildRetVoid(b); LLVMSetFunctionCallConv(h, LLVMColdCallConv);
  // Intrinsics: the independent ones and those of x86.
  T over[] = {i32, i32, i32, i32}, fo[] = {f64, f64, f64, f64}, po[] = {ptr, ptr, i64, i64}, vo[] = {LLVMVectorType(i32, 4), ptr, ptr, i32};
  int seen = 0;
  for (unsigned id = 1; id < 20000; id++) {
    size_t n; if (id > 480 && id < 14000) continue; if (id >= 16424) break;
    const char *s = LLVMIntrinsicGetName(id, &n); char name[200]; sprintf(name, "%.*s", (int)n, s);
    if (id > 480 && strncmp(name, "llvm.x86", 8)) continue;
    int o = LLVMIntrinsicIsOverloaded(id); printf("%u %s %d %d\n", id, name, o, LLVMLookupIntrinsicID(name, n) == id);
    if (!o) { V d = LLVMGetIntrinsicDeclaration(m, id, 0, 0); pt("type", LLVMIntrinsicGetType(c, id, 0, 0)); printf("%u\n", LLVMGetIntrinsicID(d)); seen++; }
  }
  const char *os[] = {"llvm.memcpy", "llvm.memmove", "llvm.sadd.with.overflow", "llvm.ctpop", "llvm.fshl", "llvm.sqrt", "llvm.powi", "llvm.fptosi.sat", "llvm.masked.load", "llvm.masked.store", "llvm.vector.reduce.add", "llvm.vector.reduce.fadd", "llvm.lifetime.start", "llvm.va_start", "llvm.objectsize", "llvm.expect", "llvm.ptrmask", "llvm.is.constant", "llvm.smul.fix", "llvm.masked.gather", "llvm.threadlocal.address"};
  T *ov[] = {po, po, over, over, over, fo, (T[]){f32, i32}, (T[]){i32, f64}, vo, vo, vo, (T[]){LLVMVectorType(f32, 8)}, po, po, (T[]){i64, ptr}, over, (T[]){ptr, i64}, over, over, (T[]){LLVMVectorType(f32, 4), LLVMVectorType(ptr, 4)}, po}; int on[] = {3, 3, 1, 1, 1, 1, 2, 2, 2, 2, 1, 1, 1, 1, 2, 1, 2, 1, 1, 2, 1};
  for (int i = 0; i < 21; i++) { unsigned id = LLVMLookupIntrinsicID(os[i], strlen(os[i])); size_t n; char *s = LLVMIntrinsicCopyOverloadedName(id, ov[i], on[i], &n); printf("%s %zu\n", s, n); pv("decl", LLVMGetIntrinsicDeclaration(m, id, ov[i], on[i])); }
  V k = LLVMAddFunction(m, "llvm.bogus.i32", LLVMFunctionType(vd, 0, 0, 0)); printf("%u\n", LLVMGetIntrinsicID(k));
  printf("%d\n", seen); pm(m); done();
}
