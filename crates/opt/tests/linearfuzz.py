#!/usr/bin/env python3
"""Random checksums made bit by bit (src/linear.rs), compiled by Zeus and by clang -O0, compared on random inputs.
usage: linearfuzz.py ZEUS [seed] [functions]      a wrong function is named; the C file stays in target/opt/linear/"""
import os, random, subprocess, sys
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
zeus, seed, count = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 1, int(sys.argv[3]) if len(sys.argv) > 3 else 300
r = random.Random(seed)
d = f"{root}/target/opt/linear"; os.makedirs(d, exist_ok=True)

def function(k):
    w, dw = r.choice([8, 16, 32, 64]), r.choice([8, 8, 16, 32])
    steps = r.choice([5, 7, 8, 8, 8, 8, 9, 16, 24, 32])
    poly = r.getrandbits(w) | r.choice([0, 1, 1 << (w - 1)])
    down = r.random() < .6
    top = f"((c >> {w - 1}) & 1)"; low = "(c & 1)"
    bit = low if down else top
    move = "c >> 1" if down else "c << 1"
    data = f"((d >> {'i' if down else f'({dw - 1} - i)'}) & 1)" if r.random() < .5 else None
    body = []
    if data and steps > dw: steps = dw
    t = f"uint{w}_t"
    if data: body.append(f"uint32_t b = (uint32_t){bit} ^ (uint32_t){data};")
    else: body.append(f"uint32_t b = (uint32_t){bit};")
    p = f"({t}){poly}ull"
    body.append(r.choice([
        f"c = ({t})({move}); if (b) c ^= {p};",
        f"c = b ? ({t})(({move}) ^ {p}) : ({t})({move});",
        f"c = ({t})(({move}) ^ (({t})0 - ({t})b & {p}));",
        f"c = ({t})(({move}) ^ (({t})b * {p}));",
        f"if (b == 1) {{ c ^= {p}; b = 1; }} else b = 0; c = ({t})({move}); if (b) c ^= ({t})1 << {r.randrange(w)};",
    ]))
    if r.random() < .1: body.append(f"c += {r.randrange(1, 9)};")          # not linear
    if r.random() < .1: body.append(f"c = ({t})~c;")
    if r.random() < .1: body.append(f"c &= ({t}){r.getrandbits(w) | r.getrandbits(w)}ull;")
    start = "" if data else r.choice(["c ^= d;", f"c ^= ({t})(({t})d << {max(0, w - dw)});", ""])
    keep = r.random() < .15
    if keep: body.append("all += c;")
    return f"""__attribute__((noinline)) uint64_t f{k}(uint{w}_t c, uint{dw}_t d) {{
  uint64_t all = 0; {start}
  for (int i = 0; i < {steps}; i++) {{ {' '.join(body)} }}
  return c + all;
}}
"""
src = "#include <stdint.h>\n#include <stdio.h>\n" + "".join(function(k) for k in range(count))
src += "int main(void) { uint64_t x = 88172645463325252ull;\n"
src += "".join(f"  {{ uint64_t h = 0; for (int i = 0; i < 300; i++) {{ x ^= x << 13; x ^= x >> 7; x ^= x << 17; h = h * 31 + f{k}(i < 40 ? i * 7 : x, i < 20 ? i : x >> 32); }} printf(\"f{k} %llx\\n\", (unsigned long long)h); }}\n" for k in range(count))
src += "}\n"
c = f"{d}/s{seed}.c"; open(c, "w").write(src)
def sh(*a): return subprocess.run(a, env=env, check=True, stdout=subprocess.PIPE).stdout.decode()
b = c[:-2]
sh("clang", "-O0", "-w", c, "-o", b + ".ref")
sh("clang", "-O2", "-Xclang", "-disable-llvm-passes", "-w", "-emit-llvm", "-c", c, "-o", b + ".bc")
bad = 0
for level in ("-O1", "-O3"):
    sh(zeus, level, "--verify", "-c", b + ".bc", "-o", b + ".o"); sh("clang", b + ".o", "-o", b + ".z")
    x, y = sh(b + ".ref").split("\n"), sh(b + ".z").split("\n")
    wrong = [p.split()[0] for p, q in zip(x, y) if p != q]
    bad += len(wrong)
    ll = sh(zeus, level, "--emit-ll", b + ".bc", "-o", "-")
    print(f"seed {seed} {level}: {count - len(wrong)} right, {len(wrong)} wrong {' '.join(wrong[:8])}; {ll.count('= private unnamed_addr constant')} tables")
sys.exit(bad > 0)
