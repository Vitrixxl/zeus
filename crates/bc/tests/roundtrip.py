#!/usr/bin/env python3
"""Reads bitcode, prints it, builds that text with clang -O1 and compares what both programs do.

usage: roundtrip.py [-j N] [-l O0,pre,O3] [-i] FILE...      (.c, .cpp, .bc; -i: only read, do not run; -I DIR; -x FILE: also link it;
-s: only compare with what zeus-ll gives for the text of llvm-dis)
Needs `. outils/env.sh` and the tool built: cargo build -p zeus-bc --example bc --profile fast
"""
import argparse, ast, collections, concurrent.futures as cf, hashlib, os, re, subprocess, sys, time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = os.path.join(ROOT, "target/bc/roundtrip")
TOOL = os.path.join(ROOT, "target/bc/fast/examples/bc")
DEADLINE = [float("inf")]
EXTRA = []  # -x: more inputs of the linker
LEVELS = {"O0": ["-O0"], "pre": ["-O2", "-Xclang", "-disable-llvm-passes"], "O3": ["-O3"], "bc": []}

def sh(cmd, timeout=60, cwd=None):
    try:
        p = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, timeout=timeout, cwd=cwd)
        return p.returncode, p.stdout, p.stderr.decode(errors="replace")
    except subprocess.TimeoutExpired:
        return "timeout", b"", ""

def one(job):
    if time.time() > DEADLINE[0]:
        return job, "not run", ""
    src, level, only_read, incs = job
    d = os.path.join(OUT, hashlib.md5(src.encode()).hexdigest()[:12] + "-" + level)
    os.makedirs(d, exist_ok=True)
    f = lambda n: os.path.join(d, n)
    cpp = src.endswith((".cpp", ".cc", ".C"))
    if src.endswith(".bc"):
        bc = src
    else:
        bc = f("in.bc")
        cc = "clang++" if cpp else "clang"
        std = [] if cpp else ["-std=gnu11", "-Wno-implicit-function-declaration", "-Wno-implicit-int", "-Wno-int-conversion",
                              "-Wno-incompatible-pointer-types", "-Wno-return-type"]
        r = sh([cc, *LEVELS[level], *std, "-w", "-I", os.path.dirname(src), *incs, "-c", "-emit-llvm", src, "-o", bc])
        if r[0] != 0:
            return job, "nocompile", ""
    if only_read == "same":
        if sh(["llvm-dis", bc, "-o", f("in.ll")])[0] != 0:
            return job, "nodis", ""
        code, _, err = sh([TOOL, "same", bc, f("in.ll")])
        lines = err.strip().split(": ", 1)[-1]
        both = "text reader" in err or "not supported" in err
        return job, "ok" if code == 0 else "refused" if code == 1 and both else "NOTSAME", lines
    code, text, err = sh([TOOL, "print", bc])
    if code != 0:
        return job, "refused" if code == 1 else "CRASH", err.strip().split(": ", 1)[-1]
    open(f("out.ll"), "wb").write(text)
    if only_read:
        code, _, err = sh(["opt", "-passes=verify", "-disable-output", f("out.ll")])
        return job, "ok" if code == 0 else "INVALID", err.strip().split("\n")[0]
    libs = ["-lm", "-lpthread", *(["-lstdc++"] if cpp else [])]
    def build_and_run(name, inp, limit):
        r = sh(["clang", "-O1", "-w", inp, "-o", f(name), *EXTRA, *libs], 120)
        if r[0] != 0:
            return None, r[2].strip().split("\n")[0]
        return sh([f(name)], limit, d)[:2]
    # What clang makes of this bitcode does not change from one run to the next.
    key, known = hashlib.md5(open(bc, "rb").read()).hexdigest(), f("ref.result")
    a = None
    if os.path.exists(known):
        k, *a = ast.literal_eval(open(known).read())
        a = tuple(a) if k == key else None
    if a is None:
        a = build_and_run("ref", bc, 10)
        open(known, "w").write(repr((key, *a)))
    if a[0] is None:
        return job, "nolink", a[1]
    if a[0] == "timeout":
        return job, "slow", ""
    b = build_and_run("our", f("out.ll"), 30)
    if b[0] is None:
        return job, "NOBUILD", b[1]
    return job, "ok" if a == b else "DIFFERENT", f"{a[0]} {b[0]} {d}" if a != b else ""

def main():
    p = argparse.ArgumentParser()
    p.add_argument("-j", type=int, default=10)
    p.add_argument("-l", default="O0,pre,O3")
    p.add_argument("-i", action="store_true")
    p.add_argument("-t", type=float, help="starts nothing more after that many seconds")
    p.add_argument("-x", action="append", default=[])
    p.add_argument("-s", action="store_true")
    p.add_argument("-I", action="append", default=[])
    p.add_argument("files", nargs="+")
    a = p.parse_args()
    EXTRA.extend(a.x)
    if a.t:
        DEADLINE[0] = time.time() + a.t
    incs = [x for i in a.I for x in ("-I", os.path.abspath(i))]
    jobs = [(os.path.abspath(f), l, "same" if a.s else a.i, incs) for f in a.files for l in (["bc"] if f.endswith(".bc") else a.l.split(","))]
    count, why = collections.Counter(), collections.defaultdict(list)
    with cf.ThreadPoolExecutor(a.j) as pool:
        for (src, level, *_), what, msg in pool.map(one, jobs):
            count[what] += 1
            if what not in ("ok", "nocompile", "slow", "nolink", "not run"):
                why[what, re.sub(r"^[\w.$]+: ", "", msg) if what != "DIFFERENT" else ""].append((src, level, msg))
            if what == "nolink" and count[what] == 1:
                print("first that does not link:", src, level, msg[:300])
    print(dict(count))
    for (what, msg), l in sorted(why.items(), key=lambda x: (x[0][0] == "refused", -len(x[1]))):
        print(f"{what} x{len(l)}: {msg[:200]}\n    " + "\n    ".join(f"{s} [{v}] {m if what == 'DIFFERENT' else ''}" for s, v, m in l[:4]))
    sys.exit(any(k[0] != "refused" for k in why))

main()
