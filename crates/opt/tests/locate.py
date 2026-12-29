#!/usr/bin/env python3
"""Finds the step of ours that breaks one function. usage: locate.py file.{c,bc,ll} FUNCTION   (prints it before and after that step)"""
import os, subprocess, sys, tempfile
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
src, fn = sys.argv[1:3]
os.makedirs(root + "/target/opt/bisect", exist_ok=True)
w = tempfile.mkdtemp(dir=root + "/target/opt/bisect") + "/x"
sh = lambda c, **k: subprocess.run(c, env=env, capture_output=True, **k)
if src.endswith(".c"):
    sh(["clang", "-w", "-fno-strict-aliasing", "-fwrapv", "-O1", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", src, "-o", w + ".bc"])
    src = w + ".bc"
sh(["clang", "-w", "-O0", "-x", "ir", src, "-o", w + ".ref", "-lm"])
def run(e):
    try: r = sh([e], timeout=10)
    except subprocess.TimeoutExpired: return "timeout"
    return r.returncode, r.stdout
want = run(w + ".ref")
def bad(n):
    r = sh([root + "/target/opt/debug/examples/opt", "-f", fn, "-p", str(n), src, w + ".ll"])
    if r.returncode: return True, r.stderr.decode()
    if sh(["clang", "-w", "-O0", w + ".ll", "-o", w + ".exe", "-lm"]).returncode: return True, "invalid\n" + r.stderr.decode()
    return run(w + ".exe") != want, r.stderr.decode()
if bad(0)[0]: sys.exit("wrong before any step: reader, printer, or the program itself")
lo, hi = 0, 128
if not bad(hi)[0]: sys.exit("this function alone is right")
while hi - lo > 1:
    m = (lo + hi) // 2
    if bad(m)[0]: hi = m
    else: lo = m
print(f"step {hi}:", bad(hi)[1])
