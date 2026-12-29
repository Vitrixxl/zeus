#!/usr/bin/env python3
"""Makes src/tables/bcattrs.txt: name of the attribute of each number used in bitcode, one per line, from 0. From the workspace root."""
import re
I = "outils/llvm/usr/include/llvm/"
codes = dict((int(n), k) for k, n in re.findall(r"ATTR_KIND_(\w+)\s*=\s*(\d+)", open(I + "Bitcode/LLVMBitCodes.h").read()))
names = re.findall(r"^ATTRIBUTE_ENUM\((\w+),(\w+)\)", open(I + "IR/Attributes.inc").read(), re.M)
norm = lambda s: s.lower().replace("_", "")
by = {norm(a): b for a, b in names}
by.update({norm(b): b for a, b in names})
odd = {"UW_TABLE": "uwtable", "S_EXT": "signext", "Z_EXT": "zeroext", "STRUCT_RET": "sret", "IN_REG": "inreg", "NO_CAPTURE": "nocapture",
       "ARGMEMONLY": "argmemonly", "INACCESSIBLEMEM_ONLY": "inaccessiblememonly",
       "INACCESSIBLEMEM_OR_ARGMEMONLY": "inaccessiblemem_or_argmemonly", "NULL_POINTER_IS_VALID": "null_pointer_is_valid"}
out = []
for i in range(max(codes) + 1):
    k = codes.get(i, "")
    n = odd.get(k) or by.get(norm(k), "")
    if k and not n:
        print("no attribute for", i, k)
    out.append(n)
open("crates/capi/src/tables/bcattrs.txt", "w").write("\n".join(out) + "\n")
print(len(out), "numbers")
