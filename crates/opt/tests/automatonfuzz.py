#!/usr/bin/env python3
"""Random state machines (src/automaton.rs), compiled by Zeus and by clang -O0, compared on random texts.
usage: automatonfuzz.py ZEUS [seed] [functions]      a wrong function is named; the C file stays in target/opt/automaton/"""
import os, random, subprocess, sys
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
llvm = root + "/outils/llvm/usr"
env = dict(os.environ, PATH=llvm + "/bin:" + os.environ["PATH"], LD_LIBRARY_PATH=llvm + "/lib")
zeus, seed, count = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 1, int(sys.argv[3]) if len(sys.argv) > 3 else 200
r = random.Random(seed)
d = f"{root}/target/opt/automaton"; os.makedirs(d, exist_ok=True)

def test():
    return r.choice([f"c == {r.randrange(97, 105)}", f"(unsigned)(c - {r.randrange(97, 101)}) < {r.randrange(2, 5)}u", f"(c & {r.choice([1, 2, 4])})",
                     f"c > {r.randrange(97, 104)}", f"n % {r.randrange(2, 6)} == 0", f"a < b", f"(c == 97 || c == {r.randrange(98, 104)})"])
def act():
    return r.choice(["a++;", "b += c;", "a ^= n;", "t[s & 7]++;", "b = b * 3 + a;", "a += *p;", "n += 2;", "", "", "b -= a;", "p++;" if r.random() < .3 else ""])
def nxt(k, n):
    s = lambda: r.randrange(n) if r.random() < .95 else r.randrange(n, n + 3)
    x = r.random()
    if x < .35: return f"s = {s()};"
    if x < .60: return f"if ({test()}) {{ s = {s()}; {act()} }} else {{ {act()} s = {s()}; }}"
    if x < .75: return f"s = {test()} ? {s()} : {s()};"
    if x < .85: return f"if ({test()}) s = {s()};"
    if x < .90: return f"s = {test()} ? {s()} : s;"
    if x < .93: return f"s = t[c & 7] % {n};"                  # not known
    if x < .95: return f"s = (s + 1) % {n};"
    if x < .97: return "goto out;"
    return ""
def function(k):
    n = r.randrange(3, 10)
    values = list(range(n)) if r.random() < .7 else r.sample(range(-40, 90), n)
    # States are numbered 0..n-1 in the text above, `v` gives them other values.
    name = (lambda s: s) if values == list(range(n)) else None
    ty = r.choice(["int", "int", "unsigned char", "short", "long"]) if values == list(range(n)) else "int"
    cases = ""
    for s in range(n):
        if r.random() < .07: continue
        cases += f"      case {s}: {act()} {nxt(s, n)} {act()} {'break;' if r.random() < .93 else 'continue;' if r.random() < .5 else '/* falls */'}\n"
    default = r.choice(["", f"      default: {act()} s = {r.randrange(n)}; break;\n", "      default: b++; break;\n"])
    before = r.choice(["", f"if ({test()}) {{ {act()} continue; }}", f"if ({test()}) break;", f"if (s == {r.randrange(n)}) {{ {act()} break; }}", f"if (s == {r.randrange(n)} && {test()}) {act() or ';'}", "g(s);"])
    after = r.choice(["", "", act(), f"if ({test()}) {act() or ';'}", f"if (s == {r.randrange(n)}) break;"])
    loop, end = r.choice([("while ((c = *p++))", ""), ("for (; (c = *p); p++)", ""), ("for (n = 0; n < 60; n++)", "c = p[n % 23];"), ("do", "")])
    tail = " while (*++p);" if loop == "do" else ""
    if loop == "do": end = "c = *p;"; before = before.replace("continue;", "break;"); cases = cases.replace("continue;", "break;")
    return f"""__attribute__((noinline)) long f{k}(const unsigned char *p, int s0) {{
  unsigned a = 1, b = 2, n = 0; unsigned t[8] = {{0}}; int c = 0; {ty} s = {r.choice(["s0", str(r.randrange(n)), str(r.randrange(n))])};
  {loop} {{ {end} n++; if (n > 500) break; {before}
    switch (s) {{
{cases}{default}    }}
    {after}
  }}{tail}
out:;
  return a * 31l + b * 17l + n + s * 7l + c + t[0] + 3 * t[1] + 5 * t[2] + 7 * t[3] + 9 * t[4] + 11 * t[5];
}}
"""
src = "#include <stdio.h>\nstatic unsigned seen;\n__attribute__((noinline)) void g(int s) { seen = seen * 5 + s; }\n" + "".join(function(k) for k in range(count))
src += "int main(void) { static unsigned char x[40][64]; unsigned long z = 88172645463325252ul;\n  for (int i = 0; i < 40; i++) { int l = i < 3 ? i : 60; for (int j = 0; j < l; j++) { z ^= z << 13; z ^= z >> 7; z ^= z << 17; x[i][j] = 97 + z % (3 + i % 6); } }\n"
src += "".join(f"  {{ unsigned long h = 0; seen = 0; for (int i = 0; i < 40; i++) h = h * 31 + f{k}(x[i], i % 4 == 3 ? i : 0); printf(\"f{k} %lx %x\\n\", h, seen); }}\n" for k in range(count))
src += "}\n"
b = f"{d}/s{seed}"; open(b + ".c", "w").write(src)
def sh(*a): return subprocess.run(a, env=env, check=True, stdout=subprocess.PIPE).stdout.decode()
sh("clang", "-O0", "-w", b + ".c", "-o", b + ".ref")
sh("clang", "-O1", "-w", "-fsanitize=address,undefined", "-fno-sanitize-recover=all", "-fwrapv", b + ".c", "-o", b + ".san"); sh(b + ".san")
sh("clang", "-O2", "-Xclang", "-disable-llvm-passes", "-w", "-emit-llvm", "-c", b + ".c", "-o", b + ".bc")
bad = 0
for level in ("-O1", "-O3"):
    sh(zeus, level, "--verify", "-c", b + ".bc", "-o", b + ".o"); sh("clang", b + ".o", "-o", b + ".z")
    x, y = sh(b + ".ref").split("\n"), sh(b + ".z").split("\n")
    wrong = [p.split()[0] for p, q in zip(x, y) if p != q]
    bad += len(wrong)
    print(f"seed {seed} {level}: {count - len(wrong)} right, {len(wrong)} wrong {' '.join(wrong[:8])}; {sh(zeus, level, '--emit-ll', b + '.bc', '-o', '-').count('  switch ')} switches left")
sys.exit(bad > 0)
