// Dumps what the C API exposes as numbers in LLVM 23.1 (attribute kinds, intrinsics) from the reference library.
// Run by gen/tables.sh; the output is committed in src/tables/, nothing here is needed to build Zeus.
#include "llvm/IR/Attributes.h"
#include "llvm/IR/DerivedTypes.h"
#include "llvm/IR/Intrinsics.h"
#include "llvm/IR/LLVMContext.h"
#include <cstdio>
#include <map>
#include <string>
#include <vector>
using namespace llvm;

int main(int argc, char **argv) {
  std::string dir = argv[1];
  FILE *a = fopen((dir + "/attrs.txt").c_str(), "w");
  // id name class (e enum, t type, i int, r range, l range list)
  for (unsigned k = 1; k < Attribute::EndAttrKinds; k++) {
    auto K = (Attribute::AttrKind)k;
    const char *c = Attribute::isTypeAttrKind(K)               ? "t"
                    : Attribute::isIntAttrKind(K)               ? "i"
                    : Attribute::isConstantRangeAttrKind(K)     ? "r"
                    : Attribute::isConstantRangeListAttrKind(K) ? "l"
                                                                : "e";
    fprintf(a, "%u %s %s\n", k, Attribute::getNameFromAttrKind(K).str().c_str(), c);
  }
  fclose(a);

  LLVMContext C;
  std::map<std::string, unsigned> sets;
  std::vector<std::string> names;
  auto set = [&](std::string s) {
    auto [it, fresh] = sets.try_emplace(s, names.size());
    if (fresh) names.push_back(s);
    return it->second;
  };
  set("");
  // Raw kind=value pairs, so that the reader needs no attribute parser.
  auto dump = [&](AttributeSet S) {
    std::string s;
    for (Attribute A : S) {
      if (!s.empty()) s += ' ';
      s += std::to_string((unsigned)A.getKindAsEnum());
      if (A.isIntAttribute()) s += "=" + std::to_string(A.getValueAsInt());
      if (!A.isEnumAttribute() && !A.isIntAttribute()) fprintf(stderr, "attribute skipped: %s\n", A.getAsString().c_str());
    }
    return s;
  };
  std::vector<std::string> lines;
  for (unsigned id = 1; id < 16424; id++) {
    std::string n = Intrinsic::getBaseName(id).str();
    size_t dot = n.find('.', 5);
    std::string family = n.substr(5, dot == std::string::npos ? dot : dot - 5);
    if (Intrinsic::isTargetIntrinsic(id) && family != "x86") continue;
    SmallVector<Intrinsic::IITDescriptor, 16> T;
    auto info = Intrinsic::getIntrinsicInfoTableEntries(id, T);
    std::string d;
    for (auto &x : std::get<0>(info)) {
      if (!d.empty()) d += ' ';
      using D = Intrinsic::IITDescriptor;
      switch (x.Kind) {
      case D::Void: d += "v"; break;
      case D::VarArg: d += "..."; break;
      case D::MMX: d += "m"; break;
      case D::Token: d += "t"; break;
      case D::Metadata: d += "M"; break;
      case D::Half: d += "h"; break;
      case D::BFloat: d += "b"; break;
      case D::Float: d += "f"; break;
      case D::Double: d += "d"; break;
      case D::Quad: d += "q"; break;
      case D::Integer: d += "i" + std::to_string(x.IntegerWidth); break;
      case D::Vector:
        d += (x.VectorWidth.isScalable() ? "S" : "V") + std::to_string(x.VectorWidth.getKnownMinValue());
        break;
      case D::Pointer: d += "p" + std::to_string(x.PointerAddressSpace); break;
      case D::Struct: d += "s" + std::to_string(x.StructNumElements); break;
      case D::AMX: d += "x"; break;
      default: d += "k" + std::to_string((int)x.Kind - (int)D::Overloaded) + ":" + std::to_string(x.OverloadInfo); break;
      }
    }
    if (std::get<2>(info)) d += " ...";
    unsigned na = std::get<1>(info);
    std::vector<Type *> ps(na, PointerType::get(C, 0));
    auto *FT = FunctionType::get(Type::getVoidTy(C), ps, std::get<2>(info));
    AttributeList L = Intrinsic::getAttributes(C, id, FT);
    std::string at = std::to_string(set(dump(L.getFnAttrs())));
    std::string ps_s;
    bool any = false;
    for (unsigned i = 0; i <= na; i++) {
      std::string s = dump(i ? L.getParamAttrs(i - 1) : L.getRetAttrs());
      unsigned n = set(s);
      any |= n != 0;
      ps_s += "," + std::to_string(n);
    }
    if (any) at += ps_s;
    lines.push_back(std::to_string(id) + "|" + n.substr(5) + "|" + (Intrinsic::isOverloaded(id) ? "o" : "") + "|" + d + "|" + at);
  }
  FILE *f = fopen((dir + "/intrinsics.txt").c_str(), "w");
  fprintf(f, "%zu\n", names.size());
  for (auto &s : names) fprintf(f, "%s\n", s.c_str());
  for (auto &s : lines) fprintf(f, "%s\n", s.c_str());
  fclose(f);
}
