#!/usr/bin/env python3
"""Random C programs around memory: small global arrays, unknown indices, loops, pointers to locals, struct copies.
usage: memfuzz.py [-j N] [-x EXE] [-n PROGRAMS] [-s SEED]   Failing programs stay in target/opt/memfuzz."""
import os, random, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
work = root + "/target/opt/memfuzz"
os.makedirs(work, exist_ok=True)
args = sys.argv[1:]
opt = lambda n, d: args[args.index(n) + 1] if n in args else d
jobs, exe, count, seed = int(opt("-j", 6)), opt("-x", root + "/target/opt/debug/examples/opt"), int(opt("-n", 100)), int(opt("-s", random.randrange(10**9)))

HEAD = """#include <stdio.h>
#include <string.h>
#include <stdlib.h>
typedef unsigned char u8; typedef unsigned short u16; typedef unsigned u32; typedef unsigned long u64;
struct S { u32 a; u16 b; u8 c; u64 d; u8 e[4]; };
struct T { struct S s; u32 k; u32 *p; };
u32 G[8]; u8 B[16]; u64 W[4]; u16 H[8]; double D[4]; struct S P, Q; u32 *GP = &G[2]; u32 I, J, K;
static const u32 C[8] = {3, 1, 4, 1, 5, 9, 2, 6};
u64 sum;
__attribute__((noinline)) void see(void *p, int n) { u8 *q = p; for (int i = 0; i < n; i++) sum = sum * 31 + q[i]; }
__attribute__((noinline)) u32 poke(u32 x) { G[x & 7] += x; B[x & 15] ^= x; sum = sum * 33 + x; return x * 7 + 1; }
__attribute__((noinline)) void keep(u32 *p) { GP = p; }
"""

class Gen:
    def __init__(s, r): s.r, s.n = r, 0
    def var(s): s.n += 1; return f"v{s.n}"
    def idx(s, m):
        r = s.r
        return r.choice([str(r.randrange(m)), f"({r.choice(['x', 'y', 'I', 'J', 'K'])} & {m-1})", f"(({r.choice(s.vars)}) & {m-1})", f"({r.choice(['x','y'])} % {m})"])
    def place(s):
        r = s.r
        c = [lambda: f"G[{s.idx(8)}]", lambda: f"B[{s.idx(16)}]", lambda: f"W[{s.idx(4)}]", lambda: f"H[{s.idx(8)}]", lambda: "P." + r.choice("abcd"),
             lambda: "Q." + r.choice("abcd"), lambda: f"l[{s.idx(4)}]", lambda: f"b[{s.idx(16)}]", lambda: "t.s." + r.choice("abcd"), lambda: "t.k", lambda: "o." + r.choice("abcd"),
             lambda: "*p", lambda: "*q", lambda: "*GP", lambda: r.choice("IJK"), lambda: f"P.e[{s.idx(4)}]", lambda: f"o.e[{s.idx(4)}]", lambda: "*z", lambda: "w->b", lambda: "w->a", lambda: "w->d"]
        return r.choice(c)()
    def expr(s, d=0):
        r = s.r
        k = r.randrange(10)
        if d > 2 or k < 2: return r.choice([str(r.randrange(300)), "x", "y", r.choice(s.vars), r.choice(s.vars)])
        if k < 5: return s.place()
        if k == 5: return f"C[{s.idx(8)}]"
        if k == 6: return f"({s.expr(d+1)} {r.choice(['<', '==', '!=', '>'])} {s.expr(d+1)} ? {s.expr(d+1)} : {s.expr(d+1)})"
        return f"({s.expr(d+1)} {r.choice(['+', '-', '*', '^', '&', '|'])} {s.expr(d+1)})"
    def ptr(s): return s.r.choice([f"&G[{s.r.randrange(8)}]", f"&G[{s.idx(8)}]", f"&l[{s.idx(4)}]", "&t.k", "&t.s.a", "&o.a", "&P.a", "&m", "p", "q"])
    def bytes(s, pad):
        """One number written or read byte by byte, in one order or the other, sometimes with something in the way."""
        r = s.r
        n = r.choice([2, 4, 4, 8])
        at = r.choice([f"(u8 *)G + {r.randrange(24)}", f"(u8 *)W + {r.randrange(24)}", f"B + {r.randrange(8)}", f"b + {r.randrange(8)}", f"(u8 *)l + {r.randrange(8)}", f"(u8 *)&G[{s.idx(4)}]"])
        q = r.choice(["B + 3", "b + 1", "(u8 *)G + 5", "(u8 *)&t.k", "(u8 *)l + 2"])
        val = r.choice(["x", "y", "m", "W[1]", "t.s.d", "0x0102030405060708ul"])
        order = [(i, i) for i in range(n)] if r.random() < 0.5 else [(i, n - 1 - i) for i in range(n)]
        if r.random() < 0.3: r.shuffle(order)
        if r.random() < 0.2: order[r.randrange(n)] = (r.randrange(n), r.randrange(n))
        way = r.choice([f"{q}[0] = 7;".replace(q, f"({q})"), f"sum += ({q})[1];", "poke(1);", f"{r.choice(s.vars)}++;"]) if r.random() < 0.35 else ""
        t = f"{pad}{{ u8 *e = {at}; "
        if r.random() < 0.5:
            t += f"u64 o1 = {val}; "
            for k, (i, j) in enumerate(order): t += f"e[{i}] = o1 >> {8*j}; " + (way + " " if k == n // 2 else "")
        elif way:
            t += "u8 c0[8]; "
            for k, (i, j) in enumerate(order): t += f"c0[{k}] = e[{i}]; " + (way + " " if k == n // 2 else "")
            t += "sum ^= " + " | ".join(f"(u64)c0[{k}] << {8*j}" for k, (i, j) in enumerate(order)) + ";"
        else:
            ty = "u32" if n <= 4 else "u64"
            t += f"{r.choice(['sum ^=', 'm =', 'n +='])} " + " | ".join(f"({ty})e[{i}] << {8*j}" for i, j in order) + ";"
        return t + " }\n"
    def fields(s, pad):
        """Fields in a row, from constants or from another struct."""
        r = s.r
        a, c = r.sample(["P", "Q", "o", "t.s", "(*w)"], 2)
        fs = r.sample(["a", "b", "c", "d", "e[0]", "e[1]", "e[2]", "e[3]"], r.randrange(2, 7))
        if r.random() < 0.6: fs.sort()
        if r.random() < 0.5: return pad + " ".join(f"{a}.{x} = {r.choice([0, 0, 1, 255, 4000000000])};" for x in fs) + "\n"
        return pad + " ".join(f"{a}.{x} = {c}.{x};" for x in fs) + "\n"
    def stmt(s, d):
        r = s.r
        k = r.randrange(25)
        pad = "  " * (d + 1)
        if k == 22: return s.bytes(pad)
        if k == 23: return s.bytes(pad)
        if k == 24: return s.fields(pad)
        if k < 8: return f"{pad}{s.place()} = {s.expr()};\n"
        if k < 10: return f"{pad}{r.choice(s.vars)} = {s.expr()};\n"
        if k == 10: return f"{pad}{r.choice('pq')} = {s.ptr()};\n"
        if k == 11: return f"{pad}{r.choice(['P', 'Q', 't.s', 'o', '*w'])} = {r.choice(['P', 'Q', 't.s', 'o', '*w'])};\n"
        if k == 12:
            n = r.choice([1, 2, 3, 4, 7, 8, 12, 16])
            f = r.choice([f"memset({r.choice(['b', 'B', 'G', 'l'])}, {r.choice(['0', '255', 'x', '7'])}, {n})", f"memcpy({r.choice(['b', 'l'])}, {r.choice(['B', 'G', 'W', 'C'])}, {n})",
                          f"memcpy({r.choice(['B', 'G', 'W'])}, {r.choice(['b', 'l'])}, {n})", f"memmove(b + {r.randrange(4)}, b + {r.randrange(4)}, {min(n, 12)})"])
            return f"{pad}{f};\n"
        if k == 13: return f"{pad}{r.choice(s.vars)} = poke({s.expr(2)});\n"
        if k == 14 and r.random() < 0.3: return f"{pad}keep({r.choice(['&l[1]', '&m', '&G[3]', '&G[5]'])});\n"
        if k == 15: return f"{pad}see({r.choice(['l, 16', 'b, 16', '&o.a, 4', '&t.k, 4', 'G, 32', '&P.d, 8'])});\n"
        if k == 16: return f"{pad}{r.choice(['z = &H[' + str(r.randrange(8)) + ']', 'z = &P.b', 'z = &o.b', 'w = &P', 'w = &o', 'w = &t.s', 'w = &Q'])};\n"
        if d >= 3: return f"{pad}sum += {s.expr()};\n"
        if k < 19:
            t = f"{pad}if ({s.expr(1)} {r.choice(['<', '>', '==', '!='])} {s.expr(1)}) {{\n{s.block(d+1)}{pad}}}"
            if r.random() < 0.5: t += f" else {{\n{s.block(d+1)}{pad}}}"
            return t + "\n"
        v = s.var()
        body = s.block(d + 1)
        brk = f"{pad}  if ({s.expr(1)} == {s.expr(1)}) {r.choice(['break', 'continue'])};\n" if r.random() < 0.3 else ""
        body = body.replace("@", v)
        n = r.choice(["3", "2", "(x & 3)", "(y & 3) + 1", "5"])
        if r.random() < 0.7: return f"{pad}for (u32 {v} = 0; {v} < {n}; {v}++) {{\n{brk}{body}{pad}}}\n"
        return f"{pad}{{ u32 {v} = 0; do {{\n{body}{pad}}} while (++{v} < {n}); }}\n"
    def block(s, d): return "".join(s.stmt(d) for _ in range(s.r.randrange(1, 6 - d)))
    def func(s, k):
        s.vars = ["m", "n", "x"]
        body = "".join(s.stmt(0) for _ in range(s.r.randrange(4, 11)))
        return (f"__attribute__((noinline)) u32 f{k}(u32 x, u32 y) {{\n  u32 m = x ^ {s.r.randrange(99)}, n = 3, l[4] = {{x, 1, y, 2}}; u8 b[16] = {{0}}; struct S o = P; struct T t;\n"
                f"  memset(&t, 0, sizeof t); u32 *p = &G[1], *q = &l[2]; u16 *z = &H[2]; struct S *w = &Q;\n{body}"
                f"  sum = sum * 37 + (m ^ n) + l[0] + 3 * l[3] + b[5] + b[9] + t.k + t.s.a + o.a + o.b + o.d + *p + *q + *z + w->a; GP = &G[2];\n  return m + n;\n}}\n")

def program(sd):
    r = random.Random(sd)
    g = Gen(r)
    n = 12
    s = HEAD + "".join(g.func(k) for k in range(n)) + "int main(void) {\n"
    for k in range(n):
        for a, b in [(0, 1), (r.randrange(9), r.randrange(9)), (r.randrange(1000), r.randrange(1000))]:
            s += f"  I = {r.randrange(9)}; J = {r.randrange(9)}; K = {r.randrange(9)};\n  sum += f{k}({a}, {b}); see(G, 32); see(B, 16); see(W, 32); see(H, 16); see(&P.a, 4); see(&Q.d, 8);\n"
        s += f'  printf("f{k} %lx\\n", sum);\n'
    return s + "  return 0;\n}\n"

def sh(cmd, t=30):
    try: return subprocess.run(cmd, env=env, capture_output=True, timeout=t)
    except subprocess.TimeoutExpired: return None

def one(sd):
    b = f"{work}/{sd}"
    open(b + ".c", "w").write(program(sd))
    cc = ["clang", "-w", "-fno-strict-aliasing", "-fwrapv"]
    done = lambda: [os.path.exists(b + e) and os.remove(b + e) for e in (".c", ".bc", ".ll", ".ref", ".o2", ".exe", ".san")]
    if sh(cc + ["-O0", b + ".c", "-o", b + ".ref"]).returncode: return sd, "no compile"
    ref, _ = sh([b + ".ref"], 10), sh(cc + ["-O2", b + ".c", "-o", b + ".o2"])
    o2 = sh([b + ".o2"], 10)
    if not ref or not o2 or ref.stdout != o2.stdout or ref.returncode:
        done(); return sd, "undefined"
    sh(cc + ["-O1", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", b + ".c", "-o", b + ".bc"])
    r = sh([exe, b + ".bc", b + ".ll"], 60)
    if not r or r.returncode: return sd, "CRASH " + (r.stderr.decode()[:200] if r else "timeout")
    r = sh(cc + ["-O0", b + ".ll", "-o", b + ".exe"])
    if r.returncode: return sd, "INVALID " + r.stderr.decode()[:200]
    r = sh([b + ".exe"], 10)
    if not r or r.stdout != ref.stdout:
        # Our fault only if the program has a meaning.
        sh(cc + ["-O0", "-fsanitize=address,undefined", "-fno-sanitize=alignment", "-fno-sanitize-recover=all", b + ".c", "-o", b + ".san"], 60)
        s = sh([b + ".san"], 20)
        if not s or s.returncode or s.stdout != ref.stdout:
            done(); return sd, "undefined"
        a, c = ref.stdout.decode().split("\n"), (r.stdout.decode() if r else "").split("\n")
        return sd, "WRONG " + next((x.split()[0] for x, y in zip(a, c + [""] * 99) if x != y), "?")
    done()
    return sd, "ok"

n = {}
with ThreadPoolExecutor(jobs) as p:
    for sd, r in p.map(one, range(seed, seed + count)):
        n[r.split()[0]] = n.get(r.split()[0], 0) + 1
        if r[0].isupper(): print(sd, r)
print(f"seed {seed}:", n)
