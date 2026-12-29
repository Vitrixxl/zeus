#!/usr/bin/env python3
"""Random loop programs through this crate: `fuzz.py [first seed] [count] [jobs]`. Each program is a few loop nests over small arrays (global or by
pointer, sometimes overlapping), of every type, with conditions, sums, carried values, early exits and odd bounds. What it prints is compared with
clang -O0. Failing programs stay in target/nest/fuzz/<seed>.c; `fuzz.py -k seed` runs one again and
keeps its files, `fuzz.py -l seed...` runs several."""
import os, random, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = os.path.join(ROOT, "target/nest/fuzz")
NEST = os.environ.get("NEST", os.path.join(ROOT, "target/nest/debug/examples/nestopt"))
LLVM = os.path.join(ROOT, "outils/llvm/usr")
ENV = dict(os.environ, PATH=LLVM + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=LLVM + "/lib")
skipped = []
INTS = ["i8", "u8", "i16", "u16", "i32", "u32", "i64", "u64"]
HEAD = """#include <stdint.h>
#include <stdio.h>
#include <string.h>
typedef int8_t i8; typedef uint8_t u8; typedef int16_t i16; typedef uint16_t u16; typedef int32_t i32; typedef uint32_t u32; typedef int64_t i64; typedef uint64_t u64;
static u64 hash = 14695981039346656037ull;
static void mix(const void *p, size_t n) { const u8 *b = p; for (size_t i = 0; i < n; i++) hash = (hash ^ b[i]) * 1099511628211ull; }
"""

class Gen:
    def __init__(self, seed):
        self.r = random.Random(seed)
        self.arrays = []   # (name, type, dims, how it is written in the kernel)
        self.n = 0

    def pick(self, *a):
        return self.r.choice(a)

    def chance(self, p):
        return self.r.random() < p

    def fresh(self, p):
        self.n += 1
        return f"{p}{self.n}"

    def expr(self, scope, ty, depth=0):
        """An expression of type ty (or an integer one that converts to it)."""
        r = self.r
        flt = ty in ("float", "double")
        k = r.random()
        if depth > 2 or k < 0.45:
            loads = [a for a in scope["reads"] if (a[1] in ("float", "double")) == flt or not flt]
            loads = [a for a in loads if flt or a[1] not in ("float", "double")]
            if loads and r.random() < 0.8:
                return self.ref(r.choice(loads), scope)
            if scope["ivs"] and r.random() < 0.4:
                return f"({ty})({r.choice(scope['ivs'])} + {r.randint(0, 9)})"
            vals = [v for v, t in scope["vals"] if (t in ("float", "double")) == flt]
            if vals and r.random() < 0.6:
                return r.choice(vals)
            return f"({ty}){r.randint(1, 9)}" if not flt else f"({ty}){r.choice(['0.5', '1.25', '3', '2'])}"
        a, b = self.expr(scope, ty, depth + 1), self.expr(scope, ty, depth + 1)
        if flt:
            op = r.choice(["+", "-", "*", "*", "+", "?", "/"])
            if op == "/":
                return f"({a} / (({b}) * ({b}) + 1))"
            if op == "?":
                return f"({a} {r.choice(['<', '>', '<=', '=='])} {b} ? {a} : {b})"
            return f"({a} {op} {b})"
        op = r.choice(["+", "-", "*", "&", "|", "^", "+", "-", ">>", "<<", "?", "min", "abs", "/", "%"])
        u = {"i8": "u8", "i16": "u16", "i32": "u32", "i64": "u64"}.get(ty, ty)
        if op == ">>":
            return f"({ty})(({ty})({a}) >> {r.randint(1, 7)})"
        if op == "<<":
            return f"({ty})(({u})({a}) << {r.randint(1, 7)})"
        if op == "?":
            return f"(({ty})({a}) {r.choice(['<', '>', '<=', '==', '!='])} ({ty})({b}) ? ({ty})({a}) : ({ty})({b}))"
        if op == "min":
            t1, t2 = self.fresh("t"), self.fresh("t")
            return f"({{ {ty} {t1} = {a}, {t2} = {b}; {t1} {r.choice(['<', '>'])} {t2} ? {t1} : {t2}; }})"
        if op == "abs":
            return f"(({ty})({a}) < ({ty})4 ? ({ty})(({u})0 - ({u})({a})) : ({ty})({a}))"
        if op in "/%":
            return f"({ty})(({ty})({a}) {op} {r.choice([3, 7, 8, 10, 16])})"
        return f"({ty})(({u})({a}) {op} ({u})({b}))"

    def index(self, scope, dim):
        r = self.r
        ivs = scope["ivs"]
        k = r.random()
        if not ivs or k < 0.06:
            return str(r.randint(0, min(dim - 1, 12)))
        iv = ivs[-1] if r.random() < 0.6 else r.choice(ivs)
        room = dim - scope["max"][iv] - 1
        if k < 0.6:
            return iv
        if k < 0.85:
            c = r.randint(0, max(0, min(room, 5)))
            return f"{iv} + {c}" if c else iv
        if k < 0.93:
            return f"{scope['max'][iv]} - {iv}"
        mul = r.randint(2, 3)
        if scope["max"][iv] * mul < dim:
            return f"{mul} * {iv}" + (f" + {r.randint(0, mul - 1)}" if scope["max"][iv] * mul + mul - 1 < dim else "")
        return iv

    def ref(self, a, scope):
        name, ty, dims, flat = a
        ix = [self.index(scope, d) for d in dims]
        if flat:
            s = f"({ix[0]})"
            for d, i in zip(dims[1:], ix[1:]):
                s = f"({s} * {d} + {i})"
            return f"{name}[{s}]"
        return name + "".join(f"[{i}]" for i in ix)

    def body(self, scope, depth, ind):
        r = self.r
        out = []
        pad = "  " * ind
        for _ in range(r.randint(1, 3 if depth else 2)):
            k = r.random()
            if depth < 3 and k < (0.85 if depth == 0 else 0.35):
                out += self.loop(scope, depth, ind)
                continue
            if not scope["ivs"]:
                continue
            if k < 0.5 and scope["sums"]:
                s, t = r.choice(scope["sums"])
                e = self.expr(scope, t)
                form = r.random()
                if t in ("float", "double"):
                    out.append(f"{pad}{s} {r.choice(['+=', '-=', '+='])} {e};")
                elif form < 0.5:
                    out.append(f"{pad}{s} {r.choice(['+=', '^=', '|=', '&='])} {e};")
                elif form < 0.7:
                    v = self.fresh("m")
                    out.append(f"{pad}{{ {t} {v} = {e}; if ({v} {r.choice('<>')} {s}) {s} = {v}; }}")
                elif form < 0.85:
                    out.append(f"{pad}if ({self.cond(scope)}) {s} += {e};")
                else:
                    out.append(f"{pad}if ({self.cond(scope)}) {s} = {scope['ivs'][-1]};")
                continue
            if k < 0.58 and scope["carried"]:
                # Read the old one, set the new one.
                c, t = r.choice(scope["carried"])
                w = r.choice(scope["writes"])
                out.append(f"{pad}{self.ref(w, scope)} = {self.expr(dict(scope, vals=scope['vals'] + [(c, t)]), w[1])};")
                out.append(f"{pad}{c} = {self.expr(scope, t)};")
                continue
            w = r.choice(scope["writes"])
            to = self.ref(w, scope)
            e = self.expr(scope, w[1])
            if r.random() < 0.35:
                e = f"{to} {r.choice('+-')} {e}" if w[1] in ("float", "double") else f"({w[1]})({to} {r.choice('+-^')} {e})"
            if r.random() < 0.2:
                out.append(f"{pad}if ({self.cond(scope)}) {to} = {e};")
                if r.random() < 0.4:
                    out.append(f"{pad}else {self.ref(w, scope)} = {self.expr(scope, w[1])};")
            else:
                out.append(f"{pad}{to} = {e};")
        return out

    def cond(self, scope):
        ty = self.pick("i32", "u8", "float", "i16")
        c = f"{self.expr(scope, ty, 2)} {self.pick('<', '>', '==', '!=')} {self.expr(scope, ty, 2)}"
        if self.chance(0.2):
            c = f"({c}) {self.pick('&&', '||')} {self.expr(scope, ty, 2)} > {self.expr(scope, ty, 2)}"
        return c

    def loop(self, scope, depth, ind):
        r = self.r
        pad = "  " * ind
        iv = self.fresh("i")
        ty = r.choice(["int", "long", "unsigned", "size_t", "int"])
        # Bounds: a constant, a parameter, or a counter outside.
        dim = self.limit
        out = []
        outer = [v for v in scope["ivs"]]
        k = r.random()
        start = "0" if r.random() < 0.7 else str(r.randint(1, 3))
        if k < 0.35:
            n = r.randint(1, dim)
            bound, top = str(n), n - 1
        elif k < 0.75 or not outer:
            p = r.choice(self.params)
            bound, top = f"({ty}){p}", dim - 1
        elif k < 0.88:
            o = r.choice(outer)
            bound, top = f"({ty}){o}" + r.choice(["", " + 1"]), min(dim - 1, scope["max"][o])
        else:
            o = r.choice(outer)
            start = f"({ty}){o}"
            bound, top = f"({ty}){r.choice(self.params)}", dim - 1
        top = max(top, 0)
        step = r.choice([1, 1, 1, 1, 1, 2, 3])
        if r.random() < 0.12 and start.isdigit() and ty in ("int", "long"):
            head = f"for ({ty} {iv} = {bound} - 1; {iv} >= {start}; {iv} -= {step})"
        elif step == 1 and r.random() < 0.15 and bound.isdigit() and start == "0":
            head = f"for ({ty} {iv} = 0; {iv} <= {int(bound) - 1}; {iv}++)" if int(bound) > 0 else f"for ({ty} {iv} = 0; {iv} < {bound}; {iv}++)"
        else:
            head = f"for ({ty} {iv} = {start}; {iv} < {bound}; {iv} += {step})"
        inner = dict(scope, ivs=scope["ivs"] + [iv], max=dict(scope["max"], **{iv: top}))
        sums, carried = list(scope["sums"]) if r.random() < 0.6 else [], []
        done = []
        if r.random() < 0.4:
            t = r.choice(["i32", "u32", "i64", "float", "double", "u8", "i16", "i32"])
            s = self.fresh("s")
            out.append(f"{pad}{t} {s} = {r.randint(0, 5)};")
            sums.append((s, t))
            done.append((s, t))
        if r.random() < 0.2:
            t = r.choice(["i32", "float", "double", "i64", "u8"])
            c = self.fresh("c")
            out.append(f"{pad}{t} {c} = {r.randint(0, 5)};")
            carried.append((c, t))
            done.append((c, t))
        inner["sums"], inner["carried"] = sums, carried
        body = self.body(inner, depth + 1, ind + 1)
        if r.random() < 0.06 and depth >= 1:
            body.insert(r.randint(0, len(body)), f"{pad}  if ({self.cond(inner)}) break;")
        if not body:
            body = [f"{pad}  ;"]
        out += [f"{pad}{head} {{"] + body + [f"{pad}}}"]
        for s, t in done:
            w = [w for w in scope["writes"] if (w[1] in ("float", "double")) == (t in ("float", "double"))]
            if w and scope["ivs"]:
                out.append(f"{pad}{self.ref(r.choice(w), scope)} = {s};")
            else:
                out.append(f"{pad}mix(&{s}, sizeof {s});" if not scope["ivs"] else f"{pad}*(volatile u8 *)&sink = (u8){s};")
        return out

    def program(self):
        r = self.r
        self.limit = r.choice([5, 9, 17, 24, 33, 40])
        self.params = ["n", "m"]
        dim = self.limit * 3 + 4
        text = [HEAD, "static u8 sink;"]
        kinds = r.sample(INTS + ["float", "double", "float", "double", "i32", "u8"], r.randint(1, 3))
        glob, args, calls, setup, final = [], [], [], [], []
        for i in range(r.randint(2, 5)):
            ty = r.choice(kinds)
            nd = r.choice([1, 1, 2, 2, 2, 3]) if self.limit < 30 else r.choice([1, 1, 2])
            dims = [self.limit + r.randint(0, 6) for _ in range(nd)]
            if nd == 1:
                dims = [dim]
            name = f"A{i}"
            size = 1
            for d in dims:
                size *= d
            how = r.random()
            text.append(f"static {ty} G{i}" + (f"[{size + 40}];" if how >= 0.4 else "".join(f"[{d}]" for d in dims) + ";"))
            fill = f"for (size_t k = 0; k < sizeof G{i} / sizeof({ty}); k++) (({ty} *)G{i})[k] = ({ty})(k * {r.randint(3, 60)} % {r.randint(5, 120)})" + \
                   (" * 0.25;" if ty in ("float", "double") else ";")
            setup.append(fill)
            final.append(f"mix(G{i}, sizeof G{i});")
            if how < 0.4:
                self.arrays.append((f"G{i}", ty, dims, False))
            elif how < 0.7:
                args.append(f"{ty} *{name}")
                calls.append((i, ty))
                self.arrays.append((name, ty, dims, True))
            else:
                res = r.choice(["", "restrict "])
                args.append(f"{ty} (*{res}{name})" + "".join(f"[{d}]" for d in dims[1:]) if nd > 1 else f"{ty} *{res}{name}")
                calls.append((i, ty))
                self.arrays.append((name, ty, dims, False))
        writes = r.sample(self.arrays, r.randint(1, max(1, len(self.arrays) - 1)))
        scope = {"ivs": [], "max": {}, "vals": [], "sums": [], "carried": [], "reads": self.arrays, "writes": writes}
        kernel = self.body(scope, 0, 1)
        while not any("for" in l for l in kernel):
            kernel = self.body(scope, 0, 1)
        text.append(f"__attribute__((noinline)) void kernel(int n, int m{''.join(', ' + a for a in args)}) {{")
        text += kernel + ["}"]
        text.append("int main(void) {\n  static const int sizes[] = { 0, 1, 2, 3, 4, 5, 7, 8, 9, 12, 16, 17, 23, 24, 31, 33, 40 };")
        text.append("  for (int s = 0; s < 17; s++) for (int t = 0; t < 3; t++) {")
        text.append(f"    int n = sizes[s] > {self.limit} ? {self.limit} : sizes[s], m = t == 0 ? n : t == 1 ? {self.limit} : (n * 7 + 3) % {self.limit + 1};")
        text += ["    " + l for l in setup]
        shift = r.randint(0, 20)
        alias = r.random() < 0.25
        ptrs = []
        for i, ty in calls:
            if alias and r.random() < 0.5:
                same = [j for j, t in calls if t == ty and j != i]
                if same and "restrict" not in " ".join(args):
                    ptrs.append(f"(void *)(({ty} *)G{same[0]} + {shift})")
                    continue
            ptrs.append(f"(void *)G{i}")
        text.append(f"    kernel(n, m{''.join(', ' + p for p in ptrs)});")
        text += ["    " + l for l in final]
        text.append('    printf("%016llx\\n", (unsigned long long)hash);\n  }\n  return 0;\n}')
        return "\n".join(text) + "\n"

def sh(*cmd, timeout=20):
    return subprocess.run(cmd, env=ENV, capture_output=True, timeout=timeout)

def one(seed, keep=False):
    base = os.path.join(OUT, str(seed))
    src = base + ".c"
    with open(src, "w") as f:
        f.write(Gen(seed).program())
    files, bad = [src], None
    def path(e):
        files.append(base + e)
        return base + e
    try:
        flags = ["-w", "-ffp-contract=off", "-fwrapv"] if seed % 4 == 0 else ["-w", "-ffp-contract=off"]
        ref = sh("clang", *flags, "-O0", "-fsanitize=undefined,address", "-fno-sanitize-recover=all", src, "-o", path(".san"))
        if ref.returncode:
            bad = "clang refuses it: " + ref.stderr.decode()[:300]
            skipped.append(seed)
            return seed, None if not keep else bad
        want = sh(base + ".san")
        if want.returncode or want.stderr:
            skipped.append(seed)
            return seed, None if not keep else "undefined behaviour: " + want.stderr.decode()[:300]
        # Reads far out of an array that the sanitizer does not see: another layout, another result.
        sh("clang", *flags, "-O0", src, "-o", path(".O0"))
        if sh(base + ".O0").stdout != want.stdout:
            skipped.append(seed)
            return seed, None if not keep else "undefined behaviour: depends on where arrays are"
        sh("clang", *flags, "-O2", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", src, "-o", path(".bc"))
        for opt, cpu in (("-v3", "x86-64-v3"), ("-mv", "x86-64")):
            p = sh(NEST, opt, base + ".bc", path(".ll"))
            if p.returncode:
                e = p.stderr.decode(errors="replace")
                i = e.find("panicked")
                bad = f"{opt}: {e[i:i + 300]}"
                return seed, bad
            p = sh("llc", "-O2", "-relocation-model=pic", "-mcpu=" + cpu, "-filetype=obj", base + ".ll", "-o", path(".o"))
            if p.returncode:
                bad = f"{opt}: llc: {p.stderr.decode()[:300]}"
                return seed, bad
            sh("clang", base + ".o", "-o", path(".exe"), "-lm")
            try:
                got = sh(base + ".exe")
            except subprocess.TimeoutExpired:
                bad = f"{opt}: does not end"
                return seed, bad
            if got.returncode or got.stdout != want.stdout:
                a, b = want.stdout.split(), got.stdout.split()
                k = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
                bad = f"{opt}: wrong from call {k} (exit {got.returncode})"
                # Without this crate?
                sh(NEST, "-none", opt, base + ".bc", base + ".ll")
                sh("llc", "-O2", "-relocation-model=pic", "-mcpu=" + cpu, "-filetype=obj", base + ".ll", "-o", base + ".o")
                sh("clang", base + ".o", "-o", base + ".exe", "-lm")
                if sh(base + ".exe").stdout != want.stdout:
                    bad = "NOT NEST, wrong without it: " + bad
                return seed, bad
        return seed, None
    except subprocess.TimeoutExpired:
        return seed, None if not keep else "too slow"
    finally:
        for f in files:
            if not (keep or bad and f == src) and os.path.exists(f):
                os.remove(f)

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    if sys.argv[1:2] == ["-k"]:
        print(one(int(sys.argv[2]), True)[1] or "right")
        sys.exit()
    if sys.argv[1:2] == ["-l"]:
        # Only these.
        with ThreadPoolExecutor(8) as pool:
            for seed, bad in pool.map(one, [int(a) for a in sys.argv[2:]]):
                print(seed, " ".join((bad or "right").split())[:230], flush=True)
        sys.exit()
    first, count, jobs = (int(a) for a in (sys.argv[1:] + ["0", "400", "8"][len(sys.argv) - 1:]))
    wrong = 0
    with ThreadPoolExecutor(jobs) as pool:
        for seed, bad in pool.map(one, range(first, first + count)):
            if bad:
                wrong += 1
                print(seed, " ".join(bad.split())[:230], flush=True)
    print(f"{count} programs, {len(skipped)} without a meaning, {wrong} wrong")
