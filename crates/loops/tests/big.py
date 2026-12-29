#!/usr/bin/env python3
"""Whole C programs of corpus/programs.txt through the loop passes: same output? how many instructions and cycles?
usage: big.py [--passes "-canon"] [--perf] [--jobs N] [--clean] regex...
--perf: also runs pinned, one at a time, against the untouched code (base) and LLVM's -O2 without its vectorizers (llvm)."""
import concurrent.futures as cf, glob, hashlib, os, re, shlex, subprocess, sys
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
corpus, llvm = root + "/corpus", root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
def newest():
    found = [f"{root}/target/loops/{d}/examples/loopopt" for d in ("fast", "debug")]
    found = [f for f in found if os.path.exists(f)]
    best = max(found, key=os.path.getmtime)
    # A stale build would pass every test without testing anything.
    src = [os.path.join(b, x) for b, _, n in os.walk(root + "/crates/loops") for x in n if x.endswith(".rs")]
    late = [f for f in src if os.path.getmtime(f) > os.path.getmtime(best)]
    if late: sys.exit(f"{best} is older than {late[0]}: build it first")
    return best
tool = os.environ.get("LOOPOPT") or newest()
os.nice(19 - os.nice(0))
def once(name):
    """The same binary on the same programs has nothing new to say."""
    key = hashlib.md5(open(tool, "rb").read() + repr((name, sys.argv[1:])).encode()).hexdigest()
    done = f"{root}/target/loops/done"
    if os.path.exists(done) and key in open(done).read():
        print("already right with this very binary: nothing to run"); sys.exit(0)
    return lambda: open(done, "a").write(key + "\n")
PRE = "cgscc(inline),function(sroa,early-cse,simplifycfg,instcombine<no-verify-fixpoint>,simplifycfg,sroa,early-cse)"
CLEAN = "function(instcombine<no-verify-fixpoint>,simplifycfg,early-cse,adce)"
a = sys.argv[1:]
def opt(n, d):
    if n in a: i = a.index(n); v = a[i + 1]; del a[i:i + 2]; return v
    return d
def flag(n): return a.remove(n) is None if n in a else False
passes, jobs, perf = opt("--passes", "-canon -unroll -final").split(), min(5, int(opt("--jobs", "5"))), flag("--perf")
def parse():
    out, tmpl, cur = [], [], None
    for line in open(corpus + "/programs.txt"):
        line = line.rstrip()
        m = re.match(r"\[(\S+)\]\s*(.*)", line)
        if m:
            cur = {"name": m[1], "kind": m[2].split()}
            (tmpl if m[1].startswith("*") else out).append(cur)
        elif cur is not None and line.startswith("  "):
            k, _, v = line.strip().partition(" ")
            cur[k] = (cur[k] + " \0" if k in cur else "") + v.strip()
    for p in out:
        for t in tmpl:
            if p["name"].startswith(t["name"][1:]):
                for k, v in t.items():
                    if k in ("name", "kind"): continue
                    p[k] = p[k] + " \0" + v if k in p and k in ("src", "cflags", "ldflags", "drop") else p.get(k, v)
    return out
def words(p, k):
    d = os.path.join(corpus, p.get("dir", "").replace("{corpus}", corpus))
    return shlex.split(p.get(k, "").replace("\0", "").replace("{corpus}", corpus).replace("{dir}", d)), d
def sh(cmd, t=300, **k): return subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=t, **k)
def prepare(p):
    d = f"{root}/target/loops/big/{p['name']}"; os.makedirs(d, exist_ok=True)
    if os.path.exists(d + "/skip"): return None, open(d + "/skip").read()
    def skip(m): open(d + "/skip", "w").write(m); return None, m
    if os.path.exists(d + "/ref.out"): return d, ""
    src, cwd = words(p, "src"); no, _ = words(p, "not")
    files = [f for s in src for f in sorted(glob.glob(os.path.join(cwd, s)))]
    gone = {f for s in no for f in glob.glob(os.path.join(cwd, s))}
    files = [f for f in files if f not in gone]
    if not files or any(not f.endswith(".c") for f in files): return skip("not C")
    parts, cf_, ld = [], words(p, "cflags")[0], words(p, "ldflags")[0]
    for i, f in enumerate(files):
        o = f"{d}/{i}.bc"
        r = sh(["clang", "-w", "-O2", "-fno-vectorize", "-fno-slp-vectorize", "-Xclang", "-disable-llvm-passes", "-c", "-emit-llvm", f, "-o", o] + cf_, cwd=cwd)
        if r.returncode: return skip("clang " + r.stderr.decode()[-200:])
        parts.append(o)
    r = sh(["llvm-link"] + parts + ["-o", d + "/all.bc"])
    if r.returncode: return skip("llvm-link " + r.stderr.decode()[-200:])
    r = sh(["opt", "-S", "-passes=" + PRE, d + "/all.bc", "-o", d + "/pre.ll"])
    if r.returncode: return skip("opt")
    for f in parts: os.unlink(f)
    e = build(d, d + "/pre.ll", "ref", ld)
    if e: return skip("link " + e)
    x, y = run(p, d, "ref"), run(p, d, "ref")
    # Too slow on a busy machine says nothing: try again next time.
    if b"timeout" in (x, y): return None, "timeout"
    if x != y: return skip("unstable")
    open(d + "/ref.out", "wb").write(x)
    return d, ""
def build(d, ll, name, ld):
    if name == "new" and "-real" in passes:
        # Our own scalar passes did the cleanup.
        open(f"{d}/new.c.ll", "wb").write(open(ll, "rb").read())
    else:
        r = sh(["opt", "-S", "-passes=" + CLEAN, ll, "-o", f"{d}/{name}.c.ll"])
        if r.returncode: return r.stderr.decode()[:400]
    r = sh(["clang", "-w", "-O2", "-Xclang", "-disable-llvm-passes", f"{d}/{name}.c.ll", "-o", f"{d}/{name}"] + ld)
    return r.stderr.decode()[:400] if r.returncode else ""
def command(p, d, name): return [f"{d}/{name}"] + words(p, "run")[0]
def stdin(p):
    s = words(p, "stdin")[0]
    return open(os.path.join(words(p, "stdin")[1], s[0]), "rb") if s else subprocess.DEVNULL
def run(p, d, name):
    w = f"{d}/cwd"; os.makedirs(w, exist_ok=True)
    for f in words(p, "files")[0]:
        for g in glob.glob(os.path.join(words(p, "files")[1], f)):
            t = os.path.join(w, os.path.basename(g))
            if not os.path.exists(t): os.symlink(g, t)
    try: r = sh(command(p, d, name), 60, cwd=w, stdin=stdin(p))
    except subprocess.TimeoutExpired: return b"timeout"
    drop = [x.strip() for x in p.get("drop", "").split("\0") if x.strip()]
    lines = [l for l in r.stdout.split(b"\n") if not any(x.encode() in l for x in drop)]
    return repr(r.returncode).encode() + b"\n" + b"\n".join(lines)
def close(p, x, y):
    if x == y: return True
    # pow(x, 2) may become x * x, as with LLVM: more exact, not the same last bit.
    if "tol" not in p and "float" not in p["kind"]: return False
    t, u, v = float(p.get("tol", "1e-9").split()[0]), re.split(rb"[\s=,()]+", x), re.split(rb"[\s=,()]+", y)
    def eq(i, j):
        if i == j: return True
        try: return abs(float(i) - float(j)) <= t * max(abs(float(i)), abs(float(j)), 1e-30)
        except ValueError: return False
    return len(u) == len(v) and all(map(eq, u, v))
def one(p):
    try:
        d, why = prepare(p)
        if not d: return p, "skip", why
        r = sh([tool, d + "/pre.ll"] + passes)
        if r.returncode: return p, "CRASH", r.stderr.decode(errors="replace")[:500]
        h = hashlib.md5(r.stdout).hexdigest()
        if not os.path.exists(d + "/good") or open(d + "/good").read() != h or not os.path.exists(d + "/new"):
            open(d + "/out.ll", "wb").write(r.stdout)
            e = build(d, d + "/out.ll", "new", words(p, "ldflags")[0])
            if e: return p, "INVALID", e
            got, want = run(p, d, "new"), open(d + "/ref.out", "rb").read()
            if not close(p, got, want): return p, "WRONG", f"{d}\n want {want[:200]}\n got  {got[:200]}"
            open(d + "/good", "w").write(h)
        if perf and not os.path.exists(d + "/llvm"):
            r = sh(["opt", "-S", "-passes=default<O2>", "-vectorize-loops=false", "-vectorize-slp=false", d + "/pre.ll", "-o", d + "/llvm.ll"])
            build(d, d + "/llvm.ll", "llvm", words(p, "ldflags")[0])
        return p, "ok", d
    except Exception as e: return p, "ERROR", f"{type(e).__name__} {e}"
def measure(p, d, name):
    best = None
    for _ in range(2):
        r = sh(["taskset", "-c", "4", "perf", "stat", "-x,", "-e", "instructions:u,cycles:u"] + command(p, d, name), 60, cwd=d + "/cwd", stdin=stdin(p))
        n = [int(l.split(",")[0]) for l in r.stderr.decode(errors="replace").splitlines() if re.match(r"\d+,,\S*(instructions|cycles)", l)]
        if len(n) >= 2: best = n[:2] if best is None else [min(best[0], n[0]), min(best[1], n[1])]
    return best
progs = [p for p in parse() if not a or any(re.search(x, p["name"]) for x in a)]
if "cpp" in a: a.remove("cpp")
count, done = {}, []
remember = (lambda: None) if perf else once("big")
with cf.ThreadPoolExecutor(jobs) as ex:
    for p, k, m in ex.map(one, progs):
        count[k] = count.get(k, 0) + 1
        if k == "ok": done.append((p, m))
        elif k != "skip" or "-v" in sys.argv: print(k, p["name"], m, flush=True)
print(count)
if perf:
    from math import log, exp
    tot = [[], [], [], []]
    print(f"{'program':28} {'Minst':>8} {'new/base':>9} {'new/llvm':>9} {'cycles:':>8} {'/base':>7} {'/llvm':>7}")
    for p, d in done:
        b, n, l = (measure(p, d, x) for x in ("ref", "new", "llvm"))
        if not (b and n and l): continue
        r = [n[0] / b[0], n[0] / l[0], n[1] / b[1], n[1] / l[1]]
        for t, x in zip(tot, r): t.append(log(x))
        print(f"{p['name']:28} {n[0] / 1e6:8.0f} {r[0]:9.3f} {r[1]:9.3f} {'':8} {r[2]:7.3f} {r[3]:7.3f}", flush=True)
    if tot[0]: print("geometric mean", " " * 22, *(f"{exp(sum(t) / len(t)):8.3f}" for t in tot))
bad = any(k in count for k in ("CRASH", "INVALID", "WRONG"))
if not bad: remember()
sys.exit(bad)
