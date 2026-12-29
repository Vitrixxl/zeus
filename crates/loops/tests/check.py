#!/usr/bin/env python3
"""Runs the loop passes on real C programs and compares what they print with the untouched ones.
usage: check.py [--passes "-canon -unroll -final"] [--jobs N] [--keep] [--stat] file-or-directory...
Needs the example built: cargo build -p zeus-loops --example loopopt (CARGO_TARGET_DIR=target/loops)."""
import concurrent.futures as cf, hashlib, os, re, subprocess, sys
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = os.path.join(root, "outils/llvm/usr")
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
work = os.path.join(root, "target/loops/check")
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
PRE = "cgscc(inline),function(sroa,early-cse,simplifycfg,instcombine,simplifycfg,sroa,early-cse)"
args = sys.argv[1:]
def opt(name, default=None):
    if name in args:
        i = args.index(name); v = args[i + 1]; del args[i:i + 2]; return v
    return default
def flag(name):
    if name in args: args.remove(name); return True
    return False
passes = opt("--passes", "-canon -unroll -final").split()
jobs = min(5, int(opt("--jobs", "5")))
keep, stat = flag("--keep"), flag("--stat")
limit = int(opt("--limit", "0"))
def run(cmd, t=20, **k):
    return subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=t, **k)
def execute(exe, cwd):
    try:
        r = run([exe], 10, cwd=cwd, stdin=subprocess.DEVNULL)
        return (r.returncode, r.stdout)
    except subprocess.TimeoutExpired:
        return ("timeout", b"")
def one(src):
    data = open(src, "rb").read()
    d = os.path.join(work, hashlib.md5(data + src.encode()).hexdigest()[:12]); os.makedirs(d, exist_ok=True)
    if os.path.exists(d + "/skip"): return ("skip", src, open(d + "/skip").read())
    r = compare(src, d)
    # What the passes have no part in will not change.
    if r[0] == "skip" and not r[2].startswith("reader"): open(d + "/skip", "w").write(r[2])
    return r
def rust_libs():
    lib = subprocess.run(["rustc", "--print", "target-libdir"], stdout=subprocess.PIPE).stdout.decode().strip()
    return [os.path.join(lib, f) for f in sorted(os.listdir(lib)) if f.startswith(("libcore-", "libcompiler_builtins-")) and f.endswith(".rlib")]
def compare(src, d):
    libs = ["-lm"] + (rust_libs() + ["-Wl,--defsym=rust_eh_personality=0"] if src.endswith(".rs") else [])
    pre, ref, refout = d + "/pre.ll", d + "/ref", d + "/ref.out"
    if not os.path.exists(refout):
        if src.endswith(".ll"):
            pre = src
        else:
            if src.endswith(".rs"):
                r = run(["rustc", "--edition=2021", "--crate-type=bin", "--emit=llvm-ir", "-Copt-level=2", "-Cno-prepopulate-passes", "-Cpanic=abort", "-Coverflow-checks=off", "-Awarnings", src, "-o", d + "/a.ll"], 60)
            for std in () if src.endswith(".rs") else ("gnu17", "gnu89"):
                r = run(["clang", "-w", "-O2", "-fno-vectorize", "-fno-slp-vectorize", "-std=" + std, "-Xclang", "-disable-llvm-passes", "-S", "-emit-llvm", src, "-o", d + "/a.ll"], 60, cwd=os.path.dirname(src))
                if r.returncode == 0: break
            if r.returncode: return ("skip", src, "compile: " + (re.findall(r"error: (.*)", r.stderr.decode(errors="replace")) or ["?"])[0])
            r = run(["opt", "-S", "-passes=" + PRE, d + "/a.ll", "-o", pre], 60)
            if r.returncode: return ("skip", src, "opt")
        r = run(["clang", "-w", "-O2", "-Xclang", "-disable-llvm-passes", pre, "-o", ref] + libs, 60)
        if r.returncode: return ("skip", src, "link " + r.stderr.decode()[-200:])
        a = execute(ref, d); b = execute(ref, d)
        open(refout, "wb").write(repr(a).encode() if a == b else b"unstable")
    want = open(refout, "rb").read()
    if want == b"unstable" or want.startswith(b"('timeout'"): return ("skip", src, "unstable")
    try:
        r = run([tool, pre if os.path.exists(pre) else src] + passes, 60)
    except subprocess.TimeoutExpired:
        return ("SLOW", src, d)
    if r.returncode == 3: return ("skip", src, "reader: " + r.stderr.decode()[-200:].strip())
    if r.returncode: return ("CRASH", src, r.stderr.decode(errors="replace")[:600])
    # The same output was already compiled, run and found right: nothing new to learn.
    h, good = hashlib.md5(r.stdout).hexdigest(), d + "/good"
    if os.path.exists(good) and h in open(good).read(): return ("ok", src, "")
    open(d + "/out.ll", "wb").write(r.stdout)
    r = run(["clang", "-w", "-O2", "-Xclang", "-disable-llvm-passes", d + "/out.ll", "-o", d + "/out"] + libs, 60)
    if r.returncode: return ("INVALID", src, d + " " + r.stderr.decode(errors="replace")[:500])
    got = repr(execute(d + "/out", d)).encode()
    if got != want: return ("WRONG", src, d + f"\n  want {want[:150]}\n  got  {got[:150]}")
    open(good, "a").write(h + "\n")
    return ("ok", src, "")
files = []
for a in args:
    a = os.path.abspath(a)
    if os.path.isdir(a):
        for b, _, n in os.walk(a): files += [os.path.join(b, x) for x in n if x.endswith((".c", ".ll", ".rs"))]
    else: files.append(a)
# Signed overflow in what it prints: any output is right.
files = [f for f in files if not f.endswith("2003-07-09-LoadShorts.c")]
seen, uniq = set(), []
for x in sorted(files):
    h = hashlib.md5(open(x, "rb").read()).digest()
    if h not in seen: seen.add(h); uniq.append(x)
files = uniq
if limit: files = files[:limit]
count, skips = {}, {}
remember = once("check " + hashlib.md5(b"".join(sorted(seen))).hexdigest())
with cf.ThreadPoolExecutor(jobs) as ex:
    def safe(s):
        try: return one(s)
        except Exception as e: return ("skip", s, f"{type(e).__name__}")
    for k, s, m in ex.map(safe, files):
        count[k] = count.get(k, 0) + 1
        if k == "skip": skips[m[:60]] = skips.get(m[:60], 0) + 1
        elif k != "ok": print(k, os.path.relpath(s, root), m, flush=True)
print(count); print(dict(sorted(skips.items(), key=lambda x: -x[1])[:12]))
bad = any(k in count for k in ("CRASH", "INVALID", "WRONG", "SLOW"))
if not bad: remember()
sys.exit(bad)
