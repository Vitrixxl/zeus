#!/usr/bin/env python3
"""Compiles C/C++ files with our passes then `clang -O0`, and compares what they print with a plain clang build.
usage: diff.py [-j N] [-x EXE] [--keep] set|file...   sets: c torture unit reg fuzz"""
import glob, os, subprocess, sys, hashlib
from concurrent.futures import ThreadPoolExecutor

root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
work = root + "/target/opt/diff"
S = root + "/corpus/src"
sets = {
    "c": S + "/c-testsuite/tests/*/*.c",
    "torture": S + "/gcc-torture-16.2.0/gcc/testsuite/gcc.c-torture/execute/*.c",
    "ieee": S + "/gcc-torture-16.2.0/gcc/testsuite/gcc.c-torture/execute/ieee/*.c",
    "unit": S + "/llvm-test-suite-23.1.7/SingleSource/UnitTests/*.c*",
    "reg": S + "/llvm-test-suite-23.1.7/SingleSource/Regression/C*/**/*.c*",
}
args = sys.argv[1:]
jobs, exe, files = 14, root + "/target/opt/fast/examples/opt", []
while args:
    a = args.pop(0)
    if a == "-j": jobs = int(args.pop(0))
    elif a == "-x": exe = os.path.abspath(args.pop(0))
    elif a in sets: files += sorted(f for f in glob.glob(sets[a], recursive=True) if f.endswith((".c", ".cpp")))
    else: files.append(os.path.abspath(a))
os.makedirs(work, exist_ok=True)

def sh(cmd, t=20, cwd=None):
    try:
        p = subprocess.run(cmd, env=env, cwd=cwd, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=t)
        return p.returncode, p.stdout, p.stderr
    except subprocess.TimeoutExpired:
        return -999, b"", b"timeout"

def test(f):
    n = work + "/" + os.path.basename(f) + "." + hashlib.md5(f.encode()).hexdigest()[:6]
    cc = ["clang++" if f.endswith(".cpp") else "clang", "-w", "-I" + os.path.dirname(f)]
    if not f.endswith(".cpp"): cc.append("-std=gnu17")
    if "torture" in f: cc += ["-fno-strict-aliasing", "-fwrapv"] if "alias" in f else []
    if "csmith" in f: cc.append("-I" + (glob.glob(root + "/target/bench/**/csmith.h", recursive=True) or ["x/y"])[0].rsplit("/", 1)[0])
    if not os.path.exists(n + ".ref"):
        r, _, _ = sh(cc + ["-O0", f, "-o", n + ".ref", "-lm"], 60)
        if r != 0: return f, "skip", ""
    if not os.path.exists(n + ".bc"):
        r, _, e = sh(cc + ["-O1", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", f, "-o", n + ".bc"], 60)
        if r != 0: return f, "skip", e.decode(errors="replace")[:300]
    if not os.path.exists(n + ".out"):
        r, o, _ = sh([n + ".ref"], cwd=work)
        if r == -999: return f, "skip", "reference too slow"
        open(n + ".out", "wb").write(b"%d\n" % r + o)
    want = open(n + ".out", "rb").read()
    r, _, e = sh([exe, n + ".bc", n + ".ll"], 20)
    if r == 2: return f, "unread", e.decode(errors="replace")[:200]
    if r != 0: return f, "CRASH", e.decode(errors="replace")[:600]
    r, _, e = sh([cc[0], "-w", "-O0", "-x", "ir", n + ".ll", "-o", n + ".exe", "-lm"], 60)
    if r != 0: return f, "INVALID", e.decode(errors="replace")[:400]
    r, o, _ = sh([n + ".exe"], cwd=work)
    if b"%d\n" % r + o == want: return f, "ok", ""
    # Does the program itself depend on what is undefined?
    sh(cc + ["-O2", f, "-o", n + ".o2", "-lm"], 60)
    r2, o2, _ = sh([n + ".o2"], cwd=work)
    return f, "WRONG" if b"%d\n" % r2 + o2 == want else "undefined", ""

count = {}
with ThreadPoolExecutor(jobs) as p:
    for f, r, e in p.map(test, files):
        count[r] = count.get(r, 0) + 1
        if r not in ("ok", "skip", "undefined"): print(r, os.path.relpath(f, root), e.replace("\n", "\n    ").rstrip())
print(count)
sys.exit(any(k.isupper() for k in count))
