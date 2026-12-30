#!/usr/bin/env python3
"""Intel's intrinsics, `_mm_add_epi8` and the others up to AVX2: each one alone, then random chains of them, compiled by Zeus and by clang -O0, on the same numbers.

  bench/fuzz/intrinsics.py [--zeus BINARY] each            every intrinsic alone: which are refused, which give something else
  bench/fuzz/intrinsics.py [--zeus BINARY] chains N [SEED]  N programs, each a chain of some hundred of them; the wrong ones stay in target/intrinsics
        --sse, after BINARY: without AVX
  bench/fuzz/intrinsics.py [--zeus BINARY] reduce FILE.c [-O1]  the shortest chain that still goes wrong
"""
import os, random, re, subprocess, sys, concurrent.futures as cf

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORK = os.path.join(ROOT, "target/intrinsics")
CLANG = os.path.join(ROOT, "outils/llvm/usr/bin/clang")
ENV = dict(os.environ, LD_LIBRARY_PATH=os.path.join(ROOT, "outils/llvm/usr/lib"))
FLAGS = ["-w", "-mavx2", "-mfma", "-mbmi", "-mbmi2", "-mlzcnt", "-mpopcnt", "-mf16c", "-maes", "-mpclmul", "-msha", "-madx"]
SKIP = re.compile(r"stream|clflush|monitor|mwait|pause|fence|prefetch|_mm_malloc|_mm_free|getcsr|setcsr|_MM_|undefined|zeroall|zeroupper|broadcast_i32x|_rd|xsave|_tile|cvtsh_ss|cvtss_sh|sm3|sm4|_mm512|_mask_|_maskz_|sha512|aesenc.*256|clmulepi64_epi128_si256|load1_pd|maskmove|movdir|enq|_mm_loadu_si|_mm_storeu_si|clevict|hreset|sha1rnds4_")
VEC = {"__m128": ("f", 4), "__m128d": ("d", 2), "__m128i": ("q", 2), "__m256": ("f", 8), "__m256d": ("d", 4), "__m256i": ("q", 4)}
INT = {"int", "unsigned int", "unsigned", "long long", "unsigned long long", "short", "unsigned short", "char", "unsigned char", "signed char", "long", "unsigned long"}


WIDE = True


def sh(args, **k):
    return subprocess.run(args, capture_output=True, text=True, env=ENV, **k)


# Where the intrinsics that these flags give are written; immintrin.h brings those of AVX-512 too.
HEADERS = "xmmintrin emmintrin pmmintrin tmmintrin smmintrin avxintrin avx2intrin fmaintrin f16cintrin bmiintrin bmi2intrin wmmintrin __wmmintrin_aes __wmmintrin_pclmul shaintrin popcntintrin lzcntintrin adxintrin".split()


def signatures():
    """name -> (result, [types]); macros have the types their casts tell, 'imm' for numbers fixed in the code."""
    src = os.path.join(WORK, "all.c")
    open(src, "w").write("#include <immintrin.h>\n")
    text = sh([CLANG, *FLAGS, "-E", "-P", src]).stdout
    out = {}
    for m in re.finditer(r"static __inline__\s+([\w ]+?)\s*__attribute__\(\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)\)\s*(?:constexpr\s+)?(\w+)\s*\(([^)]*)\)\s*\{", text):
        ret, name, params = m[1].strip(), m[2], m[3]
        if not re.match(r"_mm|_[a-z]+_u(32|64)$|_blsr|_blsi|_bzhi|_pext|_pdep|_lzcnt|_tzcnt|_mulx|_popcnt|_bextr|_andn|_addcarry", name) or SKIP.search(name):
            continue
        ps = []
        for p in ([] if params.strip() in ("", "void") else params.split(",")):
            p = re.sub(r"\b__(?!m\d)\w+$|\b\w+$", "", p.strip()).strip() if not p.strip().endswith("*") else p.strip()
            ps.append(p)
        out[name] = (ret, ps)
    folder = os.path.join(sh([CLANG, "-print-resource-dir"]).stdout.strip(), "include")
    ours = set(re.findall(r"\b_\w+", "".join(open(os.path.join(folder, h + ".h")).read() for h in HEADERS)))
    out = {n: s for n, s in out.items() if n in ours}
    macros = sh([CLANG, *FLAGS, "-E", "-dM", src]).stdout
    for m in re.finditer(r"#define (_mm\w+)\(([^)]*)\) (.*)", macros):
        name, args, body = m[1], [a.strip() for a in m[2].split(",")], m[3]
        if name not in ours or SKIP.search(name) or name in out or "extension" in body and "({" in body:
            continue
        r = re.match(r"\(\((__m\d+[di]?|int|float|long long|unsigned|short)\)", body)
        ps = []
        for a in args:
            t = re.search(r"\((__m\d+[di]?)\)\s*\(" + re.escape(a) + r"\)", body)
            q = re.search(r"\((\w[\w ]*(?:const)?\s*\*)\)\s*\(" + re.escape(a) + r"\)", body)
            ps.append(t[1] if t else q[1].strip() if q else "imm")
        if r and "gather" not in name:
            out[name] = (r[1], ps)
    return out


def usable(sig):
    ret, ps = sig
    return (ret in VEC or ret in INT or ret in ("float", "double")) and all(p in VEC or p in INT or p in ("float", "double", "imm") for p in ps) and ps


HEAD = """#include <immintrin.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
typedef unsigned long long u64;
static u64 seed = SEED;
static u64 next(void) { seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17; return seed * 0x9e3779b97f4a7c15ull; }
/* Bytes, words, numbers: random, small, at the ends; floats often ordinary, sometimes not numbers. */
__attribute__((noinline)) void some(void *p, int n, char k) {
  static const float F[] = {0.0f, -0.0f, 1.0f, -1.5f, 3e9f, -3e9f, 1e-40f, 1e38f, __builtin_inff(), -__builtin_inff(), __builtin_nanf(""), 0.5f, 2.5f, -7.25f, 65504.0f, 1e-8f};
  char *c = p;
  if (k == 'f') for (int i = 0; i < n; i += 4) { float x = next() % 3 ? F[next() >> 33 & 15] : (float)(int)next() / 1024; memcpy(c + i, &x, 4); }
  else if (k == 'd') for (int i = 0; i < n; i += 8) { double x = next() % 3 ? F[next() >> 33 & 15] : (double)(long long)next() / 65536; memcpy(c + i, &x, 8); }
  else { u64 how = next() >> 40 & 3; for (int i = 0; i < n; i++) { u64 r = next() >> 20; c[i] = how == 0 ? r : how == 1 ? (r & 1 ? -1 : 0) : how == 2 ? (r % 5 == 0 ? 0x80 : r % 5 == 1 ? 0x7f : r % 5 == 2 ? 1 : r >> 8) : (i % 8 ? 0 : r & 63); } }
}
/* Which bits a result that is not a number has is anybody's choice. */
#ifdef __AVX__
#define CLEAN(x) _Generic((x), __m128: c4f, __m128d: c2d, __m256: c8f, __m256d: c4d, float: cf, double: cd)(x)
static inline __m256 c8f(__m256 x) { return _mm256_blendv_ps(x, _mm256_set1_ps(7), _mm256_cmp_ps(x, x, 3)); }
static inline __m256d c4d(__m256d x) { return _mm256_blendv_pd(x, _mm256_set1_pd(7), _mm256_cmp_pd(x, x, 3)); }
#else
#define CLEAN(x) _Generic((x), __m128: c4f, __m128d: c2d, float: cf, double: cd)(x)
#endif
static inline __m128 c4f(__m128 x) { return _mm_blendv_ps(x, _mm_set1_ps(7), _mm_cmpunord_ps(x, x)); }
static inline __m128d c2d(__m128d x) { return _mm_blendv_pd(x, _mm_set1_pd(7), _mm_cmpunord_pd(x, x)); }
static inline float cf(float x) { return x != x ? 7 : x; }
static inline double cd(double x) { return x != x ? 7 : x; }
static u64 sum = 1;
__attribute__((noinline)) void mix(const void *p, int n, char k) {
  const unsigned char *c = p;
  if (k == 'f') for (int i = 0; i < n; i += 4) { float x; memcpy(&x, c + i, 4); if (x != x) x = 77.0f; unsigned b; memcpy(&b, &x, 4); sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ b; }
  else if (k == 'd') for (int i = 0; i < n; i += 8) { double x; memcpy(&x, c + i, 8); if (x != x) x = 77.0; u64 b; memcpy(&b, &x, 8); sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ b; }
  else for (int i = 0; i < n; i++) sum = (sum << 7 | sum >> 57) * 6364136223846793005ull ^ c[i];
}
"""


def kind(t):
    return VEC[t][0] if t in VEC else "f" if t == "float" else "d" if t == "double" else "q"


def build(src, zeus, config, exe):
    if zeus is None:
        r = sh([CLANG, *FLAGS, config, src, "-o", exe, "-lm"])
        return r.returncode == 0, r.stderr
    bc = src[:-2] + ".bc"
    r = sh([CLANG, *FLAGS, "-O2", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", src, "-o", bc])
    if r.returncode:
        return False, r.stderr
    r = sh([zeus, config, "-c", bc, "-o", exe + ".o"])
    if r.returncode:
        return False, r.stderr
    r = sh([CLANG, exe + ".o", "-o", exe, "-lm"])
    return r.returncode == 0, r.stderr


def each(zeus):
    sigs = {n: s for n, s in signatures().items() if usable(s)}
    print(f"{len(sigs)} intrinsics")
    cases = []
    for n, (ret, ps) in sorted(sigs.items()):
        for imm in ([0, 1, 2, 3, 5, 7, 12, 15, 27, 31, 78, 177, 200, 255] if "imm" in ps else [0]):
            cases.append((n, ret, ps, imm))
    # Which constants are allowed: clang says.
    src = os.path.join(WORK, "try.c")
    lines = HEAD.replace("SEED", "1").count("\n")
    def body(i, c):
        n, ret, ps, imm = c
        args = ", ".join(str(imm) if p == "imm" else f"a{k}" for k, p in enumerate(ps))
        decl = " ".join(f"{p} a{k}; some(&a{k}, sizeof a{k}, '{kind(p)}');" for k, p in enumerate(ps) if p != "imm")
        return f"__attribute__((noinline)) void t{i}(void) {{ for (int i = 0; i < 60; i++) {{ {decl} {ret} r = {n}({args}); mix(&r, sizeof r, '{kind(ret)}'); }} }}\n"
    open(src, "w").write(HEAD.replace("SEED", "1") + "".join(body(i, c) for i, c in enumerate(cases)))
    err = sh([CLANG, *FLAGS, "-fsyntax-only", "-ferror-limit=0", src]).stderr
    bad = {int(m[1]) - lines - 1 for m in re.finditer(r"try\.c:(\d+):\d+: error", err)}
    cases = [c for i, c in enumerate(cases) if i not in bad]
    print(f"{len(cases)} cases with their constants, {len({c[0] for c in cases})} intrinsics")
    def program(cs, path):
        text = HEAD.replace("SEED", "88172645463325252")
        text += "".join(body(i, c) for i, c in enumerate(cs))
        text += "int main() {" + "".join(f' sum = 1; t{i}(); printf("{c[0]} {c[3]} %llx\\n", sum);' for i, c in enumerate(cs)) + " }\n"
        open(path, "w").write(text)
    refused, wrong = {}, {}
    groups = [cases[i:i + 40] for i in range(0, len(cases), 40)]
    def one(job):
        g, cs = job
        path = os.path.join(WORK, f"each{g}.c")
        no, res = {}, {}
        while cs:
            program(cs, path)
            ok, e = build(path, zeus, "-O3", path[:-2] + ".z")
            if ok:
                break
            m = re.search(r"\bt(\d+)\b", e)
            if not m:
                return {"?" + str(g): e[:300]}, {}
            i = int(m[1])
            if "target feature" not in e:
                no[cs[i][0]] = e.strip()[:160]
            cs = [c for c in cs if c[0] != cs[i][0]]
        if not cs:
            return no, {}
        build(path, None, "-O0", path[:-2] + ".c0")
        a, outs = sh([path[:-2] + ".c0"]).stdout.split("\n"), {}
        for conf in ("-O3", "-O0", "-O1"):
            ok, e = build(path, zeus, conf, path[:-2] + ".z")
            b = sh([path[:-2] + ".z"])
            for x, y in zip(a, b.stdout.split("\n") + [f"died {b.returncode}"] * len(a)):
                if x != y:
                    res.setdefault(x.split()[0], []).append(f"{conf} {x} | {y}")
        return no, res
    with cf.ThreadPoolExecutor(6) as ex:
        for no, res in ex.map(one, enumerate(groups)):
            refused.update(no)
            wrong.update(res)
    for n, e in sorted(refused.items()):
        print("refused", n, e)
    for n, e in sorted(wrong.items()):
        print("WRONG", n, e[0], f"({len(e)} cases)")
    print(f"{len(refused)} refused, {len(wrong)} wrong")


def chain(sigs, seed, path):
    r = random.Random(seed)
    names = sorted(sigs)
    pool = {t: [] for t in list(VEC) + ["int", "long long", "float", "double"] if WIDE or "256" not in t}
    text, n = [], 0
    def new(t):
        nonlocal n
        n += 1
        return f"v{n}"
    for t in pool:
        for _ in range(3):
            v = new(t)
            text.append(f"{t} {v}; some(&{v}, sizeof {v}, '{kind(t)}');" + (f" {v} = CLEAN({v});" if kind(t) != "q" else ""))
            pool[t].append(v)
    wide = WIDE and r.random() < .5
    menu = [x for x in names if wide or "256" not in x]
    for _ in range(r.randrange(20, 160)):
        x = r.choice(menu)
        ret, ps = sigs[x]
        args = []
        for p in ps:
            if p == "imm":
                args.append("@")
            elif p in pool:
                args.append(r.choice(pool[p][-8:]))
            else:
                args.append(f"({p}){r.choice(pool['long long'][-8:] if 'long' in p else pool['int'][-8:])}")
        good = ALLOWED.get(x, [0])
        args = [str(r.choice(good)) if a == "@" else a for a in args]
        v = new(ret)
        t = ret if ret in pool else "long long" if "long" in ret else "int"
        call = f"{x}({', '.join(args)})"
        text.append(f"{t} {v} = CLEAN({call});" if kind(t) != "q" else f"{t} {v} = {call};")
        pool[t].append(v)
        # The bits of one kind as another.
        if r.random() < .2:
            a, b = r.choice([("__m128", "__m128i"), ("__m128i", "__m128"), ("__m128d", "__m128i"), ("__m128i", "__m128d")] + [("__m256i", "__m256"), ("__m256", "__m256i"), ("__m256i", "__m256d")] * WIDE)
            v = new(b)
            text.append(f"{b} {v} = CLEAN(({b}){r.choice(pool[a][-8:])});" if kind(b) != "q" else f"{b} {v} = ({b}){r.choice(pool[a][-8:])};")
            pool[b].append(v)
    ends = "".join(f" mix(&{v}, sizeof {v}, '{kind(t)}');" for t in pool for v in pool[t][-4:])
    open(path, "w").write(HEAD.replace("SEED", str(seed * 2654435761 % 2**64 | 1)) + "__attribute__((noinline)) void t(void) {\n  " + "\n  ".join(text) + "\n " + ends + "\n}\nint main() { for (int i = 0; i < 40; i++) { t(); printf(\"%llx\\n\", sum); } }\n")


ALLOWED = {}


def allowed(sigs):
    src = os.path.join(WORK, "imm.c")
    tries = [(n, k) for n, (_, ps) in sorted(sigs.items()) for k in [0] + [1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 15, 16, 17, 27, 31, 33, 49, 78, 99, 128, 177, 200, 228, 255] * ("imm" in ps)]
    text = "#include <immintrin.h>\n" + "".join(
        f"void u{i}({', '.join(f'{p} a{j}' for j, p in enumerate(sigs[n][1]) if p != 'imm')}) {{ (void){n}({', '.join(str(k) if p == 'imm' else f'a{j}' for j, p in enumerate(sigs[n][1]))}); }}\n" for i, (n, k) in enumerate(tries))
    open(src, "w").write(text)
    # What the types refuse, then what the processor is said not to have.
    err = sh([CLANG, *FLAGS, "-fsyntax-only", "-ferror-limit=0", src]).stderr
    lines = text.split("\n")
    for m in re.finditer(r"imm\.c:(\d+):\d+: error", err):
        lines[int(m[1]) - 1] = ""
    open(src, "w").write("\n".join(lines))
    err += sh([CLANG, *FLAGS, "-S", "-emit-llvm", "-o", os.devnull, "-ferror-limit=0", src]).stderr
    bad = {int(m[1]) - 2 for m in re.finditer(r"imm\.c:(\d+):\d+: error", err)}
    for i, (n, k) in enumerate(tries):
        if i not in bad:
            ALLOWED.setdefault(n, []).append(k)


def chains(zeus, count, seed):
    sigs = {n: s for n, s in signatures().items() if usable(s) and not re.search("rcp|rsqrt", n)}
    allowed(sigs)
    sigs = {n: s for n, s in sigs.items() if n in ALLOWED}
    def one(s):
        path = os.path.join(WORK, f"chain{s}.c")
        chain(sigs, s, path)
        ok, e = build(path, None, "-O0", path[:-2] + ".c0")
        if not ok:
            return s, "unusable " + e[:200]
        a = sh([path[:-2] + ".c0"]).stdout
        for conf in ("-O3", "-O1", "-O0"):
            ok, e = build(path, zeus, conf, path[:-2] + ".z")
            if not ok:
                return s, "refused " + e.strip()[:200]
            b = sh([path[:-2] + ".z"])
            if a != b.stdout:
                # clang must agree with itself.
                build(path, None, "-O2", path[:-2] + ".c2")
                if sh([path[:-2] + ".c2"]).stdout != a:
                    return s, "clang disagrees with itself"
                return s, f"WRONG {conf} {path}"
        for x in (".c", ".bc", ".c0", ".z", ".z.o"):
            os.remove(path[:-2] + x)
        return s, None
    tally = {}
    with cf.ThreadPoolExecutor(8) as ex:
        for s, r in ex.map(one, range(seed, seed + count)):
            k = "right" if r is None else r.split()[0]
            tally[k] = tally.get(k, 0) + 1
            if r and not r.startswith("clang"):
                print(s, r, flush=True)
    print(tally)


def reduce(zeus, path, conf):
    """The shortest chain that still goes wrong: statements taken out, or replaced by a variable of the same type."""
    out = path[:-2] + ".min.c"
    text = open(path).read()
    head, rest = text.split("void t(void) {\n", 1)
    body, tail = rest.split("\n}\nint main", 1)
    lines = [l.strip() for l in body.split("\n")]
    last = [m + ";" for m in lines.pop().split(";") if m.strip()]
    lines += [m.strip() for m in last]
    def wrong(ls, k):
        src = out[:-2] + f".{k}.c"
        open(src, "w").write(head + "void t(void) {\n  " + "\n  ".join(ls) + "\n}\nint main" + tail)
        try:
            if not build(src, None, "-O0", src + ".0")[0] or not build(src, zeus, conf, src + ".z")[0]:
                return False
            a = sh([src + ".0"], timeout=20).stdout
            return a != sh([src + ".z"], timeout=20).stdout and build(src, None, "-O2", src + ".2")[0] and sh([src + ".2"], timeout=20).stdout == a
        finally:
            for x in (src, src + ".0", src + ".z", src + ".z.o", src + ".2", src[:-2] + ".bc"):
                if os.path.exists(x):
                    os.remove(x)
    if not wrong(lines, 0):
        print("not wrong"); return
    size = max(1, len(lines) // 2)
    with cf.ThreadPoolExecutor(8) as ex:
        while True:
            smaller = False
            i = 0
            while i < len(lines):
                tries = [lines[:j] + lines[j + size:] for j in range(i, min(len(lines), i + 8 * size), size)]
                good = [t for t, ok in zip(tries, ex.map(wrong, tries, range(1, 9))) if ok]
                if good:
                    lines, smaller = good[0], True
                else:
                    i += 8 * size
            if size > 1:
                size //= 2
            elif not smaller:
                # Values replaced by others of their type.
                tries = []
                for k, l in enumerate(lines):
                    m = re.match(r"(__m\w+|long long|int|float|double) (v\d+) = (.*);$", l)
                    if m and not re.fullmatch(r"v\d+", m[3]):
                        for q in lines[:k]:
                            n = re.match(re.escape(m[1]) + r" (v\d+)\b", q)
                            if n:
                                tries.append(lines[:k] + [f"{m[1]} {m[2]} = {n[1]};"] + lines[k + 1:])
                                break
                hit = next((t for t, ok in zip(tries, ex.map(wrong, tries, range(1, len(tries) + 1))) if ok), None)
                if hit is None:
                    break
                lines = hit
    open(out, "w").write(head + "void t(void) {\n  " + "\n  ".join(lines) + "\n}\nint main" + tail)
    print(out, len(lines), "lines\n  " + "\n  ".join(lines))


if __name__ == "__main__":
    a = sys.argv[1:]
    zeus = os.path.join(ROOT, "target/fast/zeus")
    if a[:1] == ["--zeus"]:
        zeus, a = os.path.abspath(a[1]), a[2:]
    if a[:1] == ["--sse"]:
        # No AVX: other instructions, two operands instead of three.
        WIDE, a = False, a[1:]
        FLAGS = ["-w", "-msse4.2", "-mpopcnt", "-maes", "-mpclmul", "-msha"]
        HEADERS = [h for h in HEADERS if not re.search("avx|fma|f16c|bmi|lzcnt|adx", h)]
        WORK += "-sse"
        # Some of their comparisons only came with AVX.
        SKIP = re.compile(SKIP.pattern + "|_mm_cmp_[sp][sd]$")
    os.makedirs(WORK, exist_ok=True)
    if a[:1] == ["each"]:
        each(zeus)
    elif a[:1] == ["chains"]:
        chains(zeus, int(a[1]), int(a[2]) if len(a) > 2 else random.randrange(1 << 30))
    elif a[:1] == ["reduce"]:
        reduce(zeus, os.path.abspath(a[1]), a[2] if len(a) > 2 else "-O3")
    else:
        print(__doc__)
