#!/usr/bin/env python3
"""Dynamic instruction counts of corpus programs after our passes, against LLVM's, both through `clang -O0` for the rest.
usage: count.py [-x EXE] [-g 0|2] program...   -g: level of LLVM's code generator (0).
   O2: opt -O2. F: LLVM's function passes only, no inlining nor loops. Z: ours."""
import glob, os, shlex, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
corpus, llvm, work = root + "/corpus", root + "/outils/llvm/usr", root + "/target/opt/count"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
FUNC = ("function(sroa<modify-cfg>,early-cse<memssa>,jump-threading,correlated-propagation,simplifycfg<switch-range-to-icmp>,"
        "instcombine<no-verify-fixpoint>,aggressive-instcombine,tailcallelim,simplifycfg<switch-range-to-icmp>,reassociate,sroa<modify-cfg>,"
        "mldst-motion<no-split-footer-bb>,gvn<>,sccp,bdce,instcombine<no-verify-fixpoint>,jump-threading,correlated-propagation,adce,memcpyopt,dse,"
        "simplifycfg<bonus-inst-threshold=1;forward-switch-cond;switch-range-to-icmp;switch-to-arithmetic;switch-to-lookup;no-keep-loops;hoist-common-insts;sink-common-insts>,"
        "instcombine<no-verify-fixpoint>)")

def parse():
    progs, cur = {}, None
    for l in open(corpus + "/programs.txt"):
        l = l.split("#")[0].rstrip() if l.startswith("#") else l.rstrip()
        if l.startswith("["):
            n = l[1:l.index("]")]
            cur = progs.setdefault(n, {"name": n})
        elif l.strip() and cur is not None:
            k, v = l.split(None, 1) if len(l.split(None, 1)) > 1 else (l.strip(), "")
            cur[k] = (cur.get(k, "") + " " + v).strip()
    for n in [n for n in progs if n.startswith("*")]:
        for p in progs.values():
            if not p["name"].startswith("*") and p["name"].startswith(n[1:]):
                for k, v in progs[n].items():
                    if k != "name": p[k] = (v + " " + p.get(k, "")).strip() if k in ("src", "cflags", "ldflags") else p.get(k, v)
    return progs

def sh(cmd, t=300, **k):
    return subprocess.run(cmd, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=t, **k)

def sources(p):
    d = corpus + "/" + p.get("dir", "")
    find = lambda s: [f for w in s.split() for f in sorted(glob.glob(w.replace("{corpus}", corpus) if "{corpus}" in w else d + "/" + w))]
    bad = set(find(p.get("not", "")))
    return [f for f in find(p["src"]) if f not in bad], d

args, exe, only, gen, names = sys.argv[1:], root + "/target/opt/fast/examples/opt", False, "0", []
while args:
    a = args.pop(0)
    if a == "-x": exe = os.path.abspath(args.pop(0))
    elif a == "-o": only = True
    elif a == "-g": gen = args.pop(0)
    else: names.append(a)
progs = parse()
pool = ThreadPoolExecutor(12)

def obj(job):
    name, mode, f, flags, d = job
    base = f"{work}/{name}/{os.path.relpath(f, corpus).replace('/', '_')}"
    cc = "clang++" if f.endswith((".cpp", ".cc")) else "clang"
    if not os.path.exists(base + ".bc"):
        r = sh([cc, "-w", "-O2", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", f, "-o", base + ".bc"] + flags)
        if r.returncode: return "clang: " + r.stderr.decode()[:300]
    # F and Z start from the same code, inlined by LLVM.
    if not os.path.exists(base + ".in.bc"):
        r = sh(["opt", "-passes=always-inline,cgscc(inline)", base + ".bc", "-o", f"{base}.{mode}.tmp"])
        if r.returncode: return "inline: " + r.stderr.decode()[:300]
        os.replace(f"{base}.{mode}.tmp", base + ".in.bc")
    o = f"{base}.{mode}{gen}.o"
    if mode != "Z" and os.path.exists(o): return None
    ll = f"{base}.{mode}{gen}.ll"
    if mode == "Z": r = sh([exe, base + ".in.bc", ll])
    else: r = sh(["opt", "-S", base + (".bc" if mode == "O2" else ".in.bc"), "-o", ll] + (["-O2"] if mode == "O2" else ["-passes=" + FUNC]))
    if r.returncode: return f"{mode} {f}: " + r.stderr.decode()[:400]
    r = sh(["clang", "-w", "-O" + gen, "-Xclang", "-disable-llvm-passes", "-c", "-x", "ir", ll, "-o", o])
    if r.returncode: return f"{mode} {f}: " + r.stderr.decode()[:400]

plans = {}
jobs = []
for n in names:
    p = progs[n]
    os.makedirs(f"{work}/{n}", exist_ok=True)
    files, d = sources(p)
    flags = [w.replace("{corpus}", corpus).replace("{dir}", d) for w in shlex.split(p.get("cflags", ""))]
    for mode in (["Z"] if only and os.path.exists(f"{work}/{n}/O2{gen}.exe") else ["O2", "F", "Z"]):
        for f in files: jobs.append((n, mode, f, flags, d))
    plans[n] = (files, d, p)
for e in pool.map(obj, jobs):
    if e: print(e)

def run(job):
    n, mode = job
    files, d, p = plans[n]
    x = f"{work}/{n}/{mode}{gen}.exe"
    if mode == "Z" or not os.path.exists(x):
        objs = [f"{work}/{n}/{os.path.relpath(f, corpus).replace('/', '_')}.{mode}{gen}.o" for f in files]
        cc = "clang++" if any(f.endswith((".cpp", ".cc")) for f in files) else "clang"
        r = sh([cc] + objs + ["-o", x] + shlex.split(p.get("ldflags", "")))
        if r.returncode: return "link: " + r.stderr.decode()[:300], b""
    a = [w.replace("{corpus}", corpus).replace("{dir}", d) for w in shlex.split(p.get("run", ""))]
    # One kind of core: each has its own counter, and `perf` extrapolates when a program moves.
    r = sh(["taskset", "-c", str(todo.index(job) % 8), "perf", "stat", "-x,", "-e", "instructions:u", "-o", x + ".perf", x] + a, cwd=f"{work}/{n}")
    c = [int(l.split(",")[0]) for l in open(x + ".perf") if "instructions" in l and l[0].isdigit()]
    drop = [l.strip().encode() for l in p.get("drop", "").split("  ") if l.strip()]
    return sum(c), b"\n".join(l for l in r.stdout.split(b"\n") if not any(w in l for w in p.get("drop", "\0").encode().split())) + b"%d" % r.returncode

todo = [(n, m) for n in names for m in ("O2", "F", "Z")]
res = dict(zip(todo, pool.map(run, todo)))
print(f"{'program':18}{'O2 M':>10}{'F M':>10}{'Z M':>10}{'Z/F':>7}{'Z/O2':>7}")
gf = go = 1.0
k = 0
for n in names:
    a, b, z = (res[n, m] for m in ("O2", "F", "Z"))
    if any(isinstance(v[0], str) for v in (a, b, z)):
        print(n, [v[0] for v in (a, b, z) if isinstance(v[0], str)]); continue
    bad = "" if a[1] == z[1] else "  WRONG OUTPUT"
    print(f"{n:18}{a[0]/1e6:10.1f}{b[0]/1e6:10.1f}{z[0]/1e6:10.1f}{z[0]/max(b[0],1):7.3f}{z[0]/max(a[0],1):7.3f}{bad}")
    gf *= z[0] / max(b[0], 1); go *= z[0] / max(a[0], 1); k += 1
if k: print(f"{'geomean':48}{gf**(1/k):7.3f}{go**(1/k):7.3f}")
