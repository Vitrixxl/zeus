#!/usr/bin/env python3
"""Makes src/stubs.rs: every function LLVM-C's headers declare and src/api/ does not have, so that any program links.

Usage, from the workspace root: crates/capi/gen/stubs.py [--coverage]
"""
import glob, re, subprocess, sys

INC = "outils/llvm/usr/include/"
C = INC + "llvm-c/"
OUT = "crates/capi/src/stubs.rs"

def strip(s):
    s = re.sub(r"/\*.*?\*/", " ", s, flags=re.S)
    return re.sub(r"//[^\n]*", " ", s)

def header(path):
    s = strip(open(path).read())
    # Functions with a body in the header belong to the program that includes it.
    s = re.sub(r"static inline[^{;]*\{.*?\n\}", " ", s, flags=re.S)
    names = set()
    for m in re.finditer(r"\b((?:LLVM|lto_|thinlto_|llvm_)\w+)\s*\(", s):
        n = m.group(1)
        if n.isupper() or n.startswith("LLVM_") or "##" in s[m.start() - 2:m.end()]:
            continue
        # A declaration, not a function pointer type nor a message.
        if re.search(r"\(\s*\*?\s*$", s[max(0, m.start() - 3):m.start()]) and "(*" in s[max(0, m.start() - 3):m.start()]:
            continue
        names.add(n)
    if path.endswith("/Core.h"):
        names |= {"LLVMIsA" + x for x in re.findall(r"macro\((\w+)\)", s)}
        names -= {n for n in names if n.endswith("IsA")}
    if path.endswith("/Target.h"):
        names = {n for n in names if not n.startswith("LLVMInitialize")}
    return names

def back_ends():
    r = []
    for d, kinds in [("Targets", ["TargetInfo", "Target", "TargetMC"]), ("AsmPrinters", ["AsmPrinter"]),
                     ("AsmParsers", ["AsmParser"]), ("Disassemblers", ["Disassembler"])]:
        for t in re.findall(r"^LLVM_\w+\((\w+)\)", open(INC + f"llvm/Config/{d}.def").read(), re.M):
            r += [f"LLVMInitialize{t}{k}" for k in kinds]
    return r

done = set()
for f in glob.glob("crates/capi/src/api/*.rs"):
    s = re.sub(r"//[^\n]*", "", open(f).read())
    done |= set(re.findall(r"\b(?:LLVM|lto_|thinlto_|llvm_)\w+", s))

# What the reference library really exports: drops what the expressions above mistake for a function.
nm = subprocess.run(["nm", "-D", "--defined-only", "outils/llvm/usr/lib/libLLVM.so.23.1"], capture_output=True, text=True).stdout
lto = subprocess.run(["nm", "-D", "--defined-only", "outils/llvm/usr/lib/libLTO.so.23.1"], capture_output=True, text=True).stdout
exported = {l.split()[-1].split("@")[0] for l in (nm + lto).splitlines()}

headers = {p[len(C):]: header(p) for p in sorted(glob.glob(C + "*.h") + glob.glob(C + "Transforms/*.h"))}
headers = {h: n & exported for h, n in headers.items() if n & exported}
missing = sorted(set().union(*headers.values()) - done)
inits = [n for n in back_ends() if n not in done]

if "--coverage" in sys.argv:
    print("| Header | Implemented | Declared | Abort when called |\n|---|---|---|---|")
    for h, n in headers.items():
        gone = sorted(n - done)
        show = ", ".join(gone[:6]) + (f" and {len(gone) - 6} more" if len(gone) > 6 else "")
        print(f"| {h} | {len(n) - len(gone)} | {len(n)} | {show} |")
    a = set().union(*headers.values())
    print(f"| all | {len(a & done)} | {len(a)} | {len(missing)} |")
    sys.exit()

def table(l):
    out, line = [], "   "
    for n in l:
        if len(line) + len(n) > 130:
            out.append(line)
            line = "   "
        line += " " + n
    return "\n".join(out + [line])

open(OUT, "w").write(f"""//! Exported so that programs link. Made by gen/stubs.py from LLVM's headers: do not edit.

/// Functions Zeus does not have: they stop the program with their name.
macro_rules! missing {{
    ($($n:ident)*) => {{ $(#[unsafe(no_mangle)] pub extern "C" fn $n() {{ crate::api::error::missing(stringify!($n)) }})* }};
}}
/// Initializers of back ends that are not there: LLVMInitializeAll* call them all.
macro_rules! absent {{
    ($($n:ident)*) => {{ $(#[unsafe(no_mangle)] pub extern "C" fn $n() {{}})* }};
}}

missing! {{
{table(missing)}
}}

absent! {{
{table(inits)}
}}
""")
print(f"{len(missing)} stubs, {len(inits)} initializers")
