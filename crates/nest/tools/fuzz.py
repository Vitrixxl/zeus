#!/usr/bin/env python3
"""Random loop programs through this crate: `fuzz.py [first seed] [count] [jobs]`. Each program is a few loop nests over small arrays (global or by
pointer, sometimes overlapping), of every type, with conditions, sums, carried values, early exits and odd bounds. What it prints is compared with
clang -O0. Failing programs stay in target/nest/fuzz/<seed>.c; `fuzz.py -k seed` runs one again and
keeps its files, `fuzz.py -l seed...` runs several. With STRAIGHT=1 the programs are straight-line code for the SLP vectorizer: the same computation
on several lanes, more or less alike, in any order, with stores in between that may overlap. With LATE=1 they are plain
loops that keep the counter of the iteration before, a constant, or read what only their first store changes: what `peel.rs` looks for. With FIND=1 they look for something in long arrays and leave early: `search.rs`. With PICK=1 they
move numbers under conditions (`if (x > 0) a[n++] = x;`): `loops/src/web.rs` and the copies of loops with branches."""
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

class Straight:
    """Straight-line code: groups of lanes that compute nearly the same thing from arrays, shared values and earlier groups."""
    def __init__(self, seed):
        self.r = random.Random(seed)

    def template(self, ty, depth=0):
        r, flt = self.r, ty in ("float", "double")
        k = r.random()
        if depth > 3 or k < 0.3 and depth:
            k = r.random()
            groups = [g for g in self.groups if g[1] == ty]
            if k < 0.35 and groups:
                g = r.choice(groups)
                return ("lane", g, r.choice([0, 0, 0, 1, 2]), r.choice([1, 1, 1, -1, 0]))
            if k < 0.45 and self.shared:
                return ("shared", r.choice(self.shared))
            if k < 0.52:
                return ("const", r.choice([0, 1]), r.randint(1, 6))
            arrays = [a for a in self.arrays if a[1] == ty or not flt and r.random() < 0.4 and a[1] not in ("float", "double")] or self.arrays
            return ("ref", r.choice(arrays), r.randint(0, 9), r.choice([1, 1, 1, 1, 2, 3, -1, 0, 2, 4]))
        a, b = self.template(ty, depth + 1), self.template(ty, depth + 1)
        if r.random() < 0.15:
            b = a
        if flt:
            return (r.choice(["+", "-", "*", "+", "-", "*", "/", "sqrt", "?"]), a, b)
        return (r.choice(["+", "-", "*", "^", "&", "|", "+", "-", "<<", ">>", "?"]), a, b)

    def write(self, t, ty, l):
        r, flt = self.r, ty in ("float", "double")
        op = t[0]
        if op == "lane":
            _, (names, _), at, step = t
            return names[(at + l * step) % len(names)]
        if op == "shared":
            return f"({ty}){t[1]}"
        if op == "const":
            return f"({ty}){t[2] + l * t[1]}"
        if op == "ref":
            _, (name, _), at, step = t
            i = at + l * step
            # Sometimes one lane goes elsewhere.
            return f"({ty}){name}[{(i if self.odd > r.random() else i + 1) % 24}]"
        a, b = self.write(t[1], ty, l), self.write(t[2], ty, l)
        if op in "+*" and r.random() < 0.15:
            a, b = b, a
        if op in "+-" and r.random() < 0.1:
            op = "+-"[op == "+"]
        if op == "/":
            return f"({a} / ({b} * {b} + 1))"
        if op == "sqrt":
            return f"{'sqrtf' if ty == 'float' else 'sqrt'}({a} * {a} + 1)"
        if op == "?":
            return f"({a} < {b} ? {a} : {b})"
        if flt:
            return f"({a} {op} {b})"
        u = {"i16": "u16", "i32": "u32", "i64": "u64", "u8": "u8"}[ty]
        if op == "<<":
            return f"({ty})(({u}){a} << {1 + (l if t[1] == t[2] else 0) % 7})"
        if op == ">>":
            return f"({ty})({a} >> 3)"
        return f"({ty})(({'u32' if ty != 'i64' else 'u64'}){a} {op} ({'u32' if ty != 'i64' else 'u64'}){b})"

    def program(self):
        r = self.r
        types = r.sample(["float", "double", "double", "float", "i32", "i64", "i16", "u8"], r.choice([1, 1, 2])) if r.random() < 0.7 else r.sample(["u8", "u8", "i16", "i32"] + ["i16"] * 2, 3)
        self.odd = r.choice([1, 1, 1, 0.95, 0.8])
        self.arrays, args, setup, final, glob, calls = [], [], [], [], [], []
        for i in range(r.randint(2, 4)):
            ty = types[i % len(types)]
            glob.append(f"static {ty} G{i}[40];")
            setup.append(f"for (int k = 0; k < 40; k++) G{i}[k] = ({ty})(k * {r.randint(3, 60)} % {r.randint(5, 120)} + s)" + (" * 0.25;" if ty in ("float", "double") else ";"))
            final.append(f"mix(G{i}, sizeof G{i});")
            if r.random() < 0.4:
                self.arrays.append((f"G{i}", ty))
            else:
                args.append(f"{ty} *{r.choice(['', 'restrict '])}A{i}")
                calls.append((i, ty))
                self.arrays.append((f"A{i}", ty))
        self.groups, self.shared, body, n = [], ["p", "q"], [], 0
        pre, post = [], []
        for _ in range(r.randint(1, 5)):
            ty = r.choice(types)
            lanes = r.choice([2, 2, 3, 4, 4, 5, 8, 8])
            t = self.template(ty)
            small = [a for a in self.arrays if a[1] in ("u8", "i16")]
            if small and ty not in ("float", "double") and r.random() < 0.5:
                # Fields of small structures, side by side.
                step, lanes = r.choice([2, 2, 4]), r.choice([4, 4, 8, 6])
                t = ("ref", r.choice(small), r.randint(0, 3), step)
                if r.random() < 0.5:
                    t = (r.choice("+-*^"), t, ("ref", t[1], r.randint(0, 3), r.choice([step, step, 1])))
            shorts = [a for a in self.arrays if a[1] == "i16"]
            if shorts and r.random() < 0.35:
                # A sum of products of 16-bit numbers, in 32 or 64 bits, in some order.
                (x, _), (y, _), m = r.choice(shorts), r.choice(shorts), r.choice([8, 8, 9, 16, 12])
                i, j, d, w = r.randint(0, 7), r.randint(0, 7), r.choice([1, 1, -1, 2]), r.choice(["i64", "i64", "u32"])
                again = [f"({w}){r.choice([f'{x}[{i + l}]', f'{y}[{(j + l * d) % 24}]'])}" for l in range(m) if r.random() < 0.15]
                part = [f"({w})({' * '.join(r.sample([f'{x}[{i + l}]', f'{y}[{(j + l * d) % 24}]'], 2))})" for l in range(m)]
                if r.random() < 0.3:
                    r.shuffle(part)
                body.append(f"{w} t{n} = " + " + ".join(part + again + [f"({w})n"] * r.randint(0, 1)) + ";")
                self.shared.append(f"(i32)t{n}")
                body.append(f"mix(&t{n}, sizeof t{n});")
                n += 1
                continue
            if r.random() < 0.3:
                # A vector written lane by lane in any order, sometimes one that goes around the loop.
                size = {"u8": 1, "i16": 2, "i32": 4, "float": 4}.get(ty, 8)
                m = r.choice([b // size for b in (8, 16, 16, 32) if b > size])
                order, names = list(range(m)), [f"v{n}[{l}]" for l in range(m)]
                if r.random() < 0.5:
                    r.shuffle(order)
                carried = r.random() < 0.5
                (pre if carried else body).append(f"{ty} v{n} __attribute__((vector_size({m * size}))) = {{{'q' if r.random() < 0.5 else '1'}}};")
                own = r.choice(["+", "-", "*", "?"]) if carried else ""
                w = [self.write(t, ty, l) for l in range(m)]
                w = [x if not own else f"({names[l]} < {x} ? {names[l]} : {x})" if own == "?" else f"({ty})({names[l]} {own} {x})" for l, x in enumerate(w)]
                body += [f"v{n}[{l}] = {w[l]};" for l in order]
                (post if carried else body).append(f"mix(&v{n}, sizeof v{n});")
                self.groups.append((names, ty))
                n += 1
                continue
            k = r.random()
            if k < 0.6:
                names = [f"t{n + l}" for l in range(lanes)]
                n += lanes
                body += [f"{ty} {names[l]} = {self.write(t, ty, l)};" for l in range(lanes)]
                self.groups.append((names, ty))
                if r.random() < 0.15:
                    # Each number, and what is made of it, in one sum.
                    total, low = f"t{n}", r.choice(["0", "0", "3", "p"])
                    n += 1
                    body.append(f"{ty} {total} = " + " + ".join(f"{v} + ({v} {r.choice('<><<')} ({ty}){low} ? {v} : ({ty}){low})" for v in names) + ";")
                    self.shared.append(total)
                if r.random() < 0.3:
                    # A sum in order; it stays so without -ffast-math.
                    total = f"t{n}"
                    n += 1
                    body.append(f"{ty} {total} = " + "".join(f"{r.choice(['+', '-', '+']) if l else ''} {names[l]} " for l in range(lanes)) + ";")
                    self.shared.append(total)
            else:
                name, to = r.choice(self.arrays)
                at, step = r.randint(0, 9), r.choice([1, 1, 1, 1, 2, 3])
                own = r.random() < 0.4
                body += [f"{name}[{(at + l * step) % 24}] = " + (f"{name}[{(at + l * step) % 24}] {'+-'[l % 2 if self.odd < 1 else 0]} " if own else "") + self.write(t, to, l) + ";" for l in range(lanes)]
        for names, ty in self.groups:
            if r.random() < 0.7:
                name, _ = r.choice(self.arrays)
                at = r.randint(0, 12)
                body += [f"{name}[{at + l}] = {v};" for l, v in enumerate(names)]
        loop = r.random() < 0.3
        text = [HEAD.replace("#include <stdio.h>", "#include <math.h>\n#include <stdio.h>")] + glob
        text.append(f"__attribute__((noinline)) void kernel(double p, double q, int n{''.join(', ' + a for a in args)}) {{")
        if loop:
            body = ["for (int i = 0; i < n; i++) {"] + body + ["}"]
        body = pre + body + post
        text += ["  " + b for b in body] + ["}", "int main(void) {", "  for (int s = 0; s < 6; s++) {"] + ["    " + x for x in setup]
        # The same array twice, a little further: no `restrict` lies, or the sanitizers say so only in part.
        shift, ptrs = r.randint(0, 5), []
        alias = r.random() < 0.3 and "restrict" not in " ".join(args)
        for i, ty in calls:
            same = [j for j, t in calls if t == ty and j < i]
            ptrs.append(f"G{same[0]} + {shift}" if alias and same else f"G{i}")
        text += [f"    kernel(s + 0.5, 3 - s, s{''.join(', ' + p for p in ptrs)});"] + ["    " + x for x in final]
        text += ['    printf("%016llx\\n", (unsigned long long)hash);', "  }", "  return 0;", "}"]
        return "\n".join(text) + "\n"

class Late:
    """Loops where only the first iterations are different."""
    def __init__(self, seed):
        self.r = random.Random(seed)

    def program(self):
        r = self.r
        t = r.choice(["float", "double", "i32", "i16", "i64", "u8"])
        iv, step, first = r.choice(["int", "long", "int", "unsigned"]), r.choice([1, 1, 1, 1, 2, 3]), r.choice([0, 0, 0, 1, 3])
        pt = r.choice(["int", "long", "int"])
        size = r.choice([1, 2, 3, 4, 5, 9, 17, 40, 63])
        bound = r.choice(["n", "n", str(size), str(size)])
        # Values kept from one iteration to the next, set at the end or in the middle.
        kept = [f"k{i}" for i in range(r.randint(1, 3))]
        news = []
        for i, k in enumerate(kept):
            news.append(f"{k} = " + (kept[i + 1] if i + 1 < len(kept) and r.random() < 0.8 else r.choice(["i", "i", "i", "i + 1", "i + 2", "5", "(int)p", "i - 1" if first else "i"])) + ";")
        ref = lambda: r.choice(["b[i]", "a[i]" if r.random() < 0.5 else "c[i]", "a[0]", "a[at]", "c[3]", "*q", "b[i + 1]"] + [f"b[{k} + 2]" for k in kept] * 2 + [f"({t}){kept[0]}"])
        ops = ["+", "-", "*"] if t in ("float", "double") else ["+", "-", "^", "&"]
        body = []
        for _ in range(r.randint(1, 3)):
            e = " ".join(f"{r.choice(ops) if j else ''} ({t}){ref()}" for j in range(r.randint(1, 3)))
            k = r.random()
            if k < 0.75:
                body.append(f"{r.choice(['a[i]', 'a[i]', 'd[i]', 'a[i + at]', 'd[i + 1]'])} = {e};")
            elif k < 0.85:
                body.append(f"if (b[i] > 3) d[i] = {e};")
            else:
                body.append(f"s {'+=' if t in ('float', 'double') else '^='} {e};")
        at = r.randint(0, len(body))
        body = body[:at] + news + body[at:] if r.random() < 0.3 else body + news
        q, d = r.choice(["A", "A + at", "B + 1", "A + 7", "D + at"]), r.choice(["D", "D", "D", "D", "A + 70"])
        alone = r.choice(["", "restrict "]) if q[0] == "B" and d == "D" else ""
        text = [HEAD, f"static {t} A[200], B[200], C[200], D[200];",
                f"__attribute__((noinline)) long kernel({t} *{alone}a, {t} *b, {t} *c, {t} *{alone}d, {t} *q, int n, long p, int at) {{",
                f"  {t} s = 1;"] + [f"  {pt} {k} = {r.choice([0, 1, 4, size])};" for k in kept]
        glob = r.random() < 0.6
        if glob:
            text += ["#define a A", "#define b B", "#define c C", "#define d D"]
        text += [f"  for ({iv} i = {first}; i < ({iv}){bound}; i += {step}) {{"] + ["    " + x for x in body] + ["  }"]
        if glob:
            text += ["#undef a", "#undef b", "#undef c", "#undef d"]
        text += ["  mix(&s, sizeof s);", f"  return {' + 3 * '.join(kept) if r.random() < 0.6 else '0'};", "}", "int main(void) {",
                 f"  static const int sizes[] = {{ 0, 1, 2, 3, 4, 5, 7, 8, 9, 12, 16, 17, 23, 31, 33, 63 }};",
                 "  for (int s = 0; s < 16; s++) for (int at = 0; at < 3; at++) {"]
        text += [f"    for (int k = 0; k < 200; k++) {x}[k] = ({t})(k * {r.randint(3, 60)} % {r.randint(5, 120)} + s);" for x in "ABCD"]
        text += [f"    long r = kernel(A, B, C, {d}, {q}, sizes[s], s, at);", "    mix(&r, sizeof r);"]
        text += [f"    mix({x}, sizeof {x});" for x in "ABCD"] + ['    printf("%016llx\\n", (unsigned long long)hash);', "  }", "  return 0;", "}"]
        return "\n".join(text) + "\n"

class Find:
    """Loops left as soon as something is found, in arrays whose length is known."""
    def __init__(self, seed):
        self.r = random.Random(seed)

    def program(self):
        r = self.r
        t, u = r.choice(["float", "double", "i32", "i16", "i64", "u8", "u8"]), r.choice(["float", "i32", "u8", "i16", "i64"])
        n, first, step = r.choice([512, 513, 600, 1000, 1024, 1027]), r.choice([0, 0, 0, 1, 3]), r.choice([1, 1, 1, 1, 2])
        iv = r.choice(["int", "long", "unsigned", "size_t"])
        test = lambda x, k: f"{x} {r.choice(['==', '>', '==', '>=', '!=' if k == 'z' else '==', '<' if k == 'low' else '>'])} {k}"
        a = r.choice(["a[i]", "a[i]", "a[i]", "a[i + 1]", "(i32)a[i] + 1"])
        conds = [r.choice([test(a, "k"), test("a[i]", "k"), test("b[i]", "m"), f"a[i] >= k && b[i] >= m", f"a[i] >= k || b[i] >= m", "a[i] + c > k", "a[i] >= k & 1"])
                 for _ in range(r.randint(1, 2))]
        after = ["r = i;", "v = a[i];", "r = i + 7;", "v = a[i], r = -i;", "w = b[i];", "d[3] = 1;", ";"]
        body = []
        for j, c in enumerate(conds):
            body.append(f"if ({c}) {{ {r.choice(after)} {r.choice(['break;', 'goto done;', 'return i;' if r.random() < 0.4 else 'break;'])} }}")
        if r.random() < 0.15:
            body.insert(r.randint(0, len(body)), r.choice(["d[i] = 2;", "s += b[i];"]))
        glob = r.random() < 0.6
        text = [HEAD, f"static {t} A[{n + 1}]; static {u} B[{n + 1}]; static i32 D[{n + 1}];",
                f"__attribute__((noinline)) long kernel({t} *a, {u} *b, i32 *d, {t} k, {u} m, {t} c) {{", f"  long r = {r.choice([-1, -2, n])}; {t} v = 3; {u} w = 1; i32 s = 0;"]
        if glob:
            text += ["#define a A", "#define b B", "#define d D"]
        text += [f"  for ({iv} i = {first}; i < {n}; i += {step}) {{"] + ["    " + x for x in body] + ["  }", "  done:;"]
        if glob:
            text += ["#undef a", "#undef b", "#undef d"]
        text += ["  mix(&v, sizeof v); mix(&w, sizeof w); mix(&s, sizeof s);", "  return r;", "}", "int main(void) {",
                 f"  for (int s = 0; s < 40; s++) {{", f"    for (int k = 0; k < {n + 1}; k++) A[k] = ({t})(k % 50), B[k] = ({u})(k % 30), D[k] = k;",
                 f"    int at = s < 20 ? s : s < 30 ? {n + 1} - (s - 19) : s < 38 ? s * {r.randint(11, 25)} % {n + 1} : -1, to = s % 3 ? at : (at * 7 + s) % {n + 1};",
                 "    if (at >= 0) A[at] = 100;", "    if (to >= 0 && s % 4) B[to] = 90;", "    long r = kernel(A, B, D, 100, 90, 1);",
                 "    mix(&r, sizeof r); mix(D, sizeof D);", '    printf("%016llx\\n", (unsigned long long)hash);', "  }", "  return 0;", "}"]
        return "\n".join(text) + "\n"

class Pick:
    """Numbers that move under conditions, and are used as indices."""
    def __init__(self, seed):
        self.r = random.Random(seed)

    def program(self):
        r = self.r
        t, it = r.choice(["float", "double", "i32", "i16", "u8", "i64"]), r.choice(["int", "int", "int", "unsigned", "short", "long"])
        n = r.choice(["n", "n", "64", "100", "160", "37"])
        cnt = [f"j{i}" for i in range(r.randint(1, 3))]
        cond = lambda: r.choice([f"b[i] > 3", "b[i] > 100", "b[i] >= 0", "(i & 3) != 1", f"{r.choice(cnt)} < 9", "b[i] < b[i + 1]", f"c[{r.choice(cnt)}] > 5"])
        move = lambda j: r.choice([f"{j}++;", f"{j}++;", f"{j} += 2;", f"{j}--;" if r.random() < 0.3 else f"{j}++;", f"{j} = {r.choice(cnt)} + 1;", f"{j} += st;"])
        def act():
            j = r.choice(cnt)
            return r.choice([f"a[{j}++] = b[i];", f"a[{j}] = b[i]; {move(j)}", f"{move(j)} a[{j}] = b[i];", f"c[{j}] += b[i]; {move(j)}", f"s += c[{j}]; {move(j)}", move(j)])
        body = []
        for _ in range(r.randint(1, 3)):
            k = r.random()
            if k < 0.7:
                body.append(f"if ({cond()}) {{ {act()} }}" + (f" else {{ {act()} }}" if r.random() < 0.3 else ""))
            elif k < 0.85:
                body.append(act())
            else:
                body.append(f"if ({cond()}) {{ if ({cond()}) {{ {act()} }} }}")
        text = [HEAD, f"static {t} A[2000], B[400], C[2000];",
                f"__attribute__((noinline)) long kernel({t} *{'restrict ' if r.random() < 0.3 else ''}a, const {t} *b, {t} *c, int n, int st) {{", "  i64 s = 0;"]
        text += [f"  {it} {j} = {r.choice([0, 0, 1, 5, 20])};" for j in cnt]
        nested = r.random() < 0.3
        if nested:
            text.append("  for (int o = 0; o < 3; o++) {")
            if r.random() < 0.4:
                text.append(f"    {cnt[0]} = o;")
        text += [f"  for (int i = {r.choice([0, 0, 1])}; i < {n}; i++) {{"] + ["    " + x for x in body] + [f"    if ({j} > 600 || {j} < 0) {j} = 30;" for j in cnt if r.random() < 0.9] + ["  }"]
        if nested:
            text.append("  }")
        text += ["  mix(&s, sizeof s);", f"  return {' + 5 * (long)'.join(['(long)' + cnt[0]] + cnt[1:])};", "}", "int main(void) {",
                 "  static const int sizes[] = { 0, 1, 2, 3, 4, 5, 7, 8, 9, 16, 17, 33, 160 };", "  for (int s = 0; s < 13; s++) for (int st = 0; st < 3; st++) {",
                 f"    for (int k = 0; k < 2000; k++) A[k] = ({t})(k % 11), C[k] = ({t})(k * 7 % 13);", f"    for (int k = 0; k < 400; k++) B[k] = ({t})(k * {r.randint(3, 60)} % {r.randint(5, 23)} - (s & 1));",
                 "    long r = kernel(A + 40, B, C + 40, sizes[s], st);", "    mix(&r, sizeof r); mix(A, sizeof A); mix(C, sizeof C);",
                 '    printf("%016llx\\n", (unsigned long long)hash);', "  }", "  return 0;", "}"]
        return "\n".join(text) + "\n"

MODES = {"STRAIGHT": Straight, "LATE": Late, "FIND": Find, "PICK": Pick}
MODE = next((m for m in MODES if os.environ.get(m)), None)

def sh(*cmd, timeout=20):
    return subprocess.run(cmd, env=ENV, capture_output=True, timeout=timeout)

def one(seed, keep=False):
    # Modes may run side by side.
    base = os.path.join(OUT, (MODE or "").lower() + str(seed))
    src = base + ".c"
    with open(src, "w") as f:
        f.write(MODES.get(MODE, Gen)(seed).program())
    files, bad = [src], None
    def path(e):
        files.append(base + e)
        return base + e
    try:
        flags = ["-w", "-ffp-contract=off", "-fno-math-errno"] + ["-fwrapv"] * (seed % 4 == 0)
        ref = sh("clang", *flags, "-O0", "-fsanitize=undefined,address", "-fno-sanitize-recover=all", src, "-o", path(".san"), "-lm")
        if ref.returncode:
            bad = "clang refuses it: " + ref.stderr.decode()[:300]
            skipped.append(seed)
            return seed, None if not keep else bad
        want = sh(base + ".san")
        if want.returncode or want.stderr:
            skipped.append(seed)
            return seed, None if not keep else "undefined behaviour: " + want.stderr.decode()[:300]
        # Reads far out of an array that the sanitizer does not see: another layout, another result.
        sh("clang", *flags, "-O0", src, "-o", path(".O0"), "-lm")
        if sh(base + ".O0").stdout != want.stdout:
            skipped.append(seed)
            return seed, None if not keep else "undefined behaviour: depends on where arrays are"
        sh("clang", *flags, "-O2", "-Xclang", "-disable-llvm-passes", "-emit-llvm", "-c", src, "-o", path(".bc"))
        # The last one is the code with AVX2 copies as an old processor runs it: without the constructor nothing sets the flag, no copy is called.
        for opt, cpu in (("-v3", "x86-64-v3"), ("-v2", "x86-64-v2"), ("-v1", "x86-64"), ("-mv", "x86-64"), ("-mv", "")):
            p = sh(NEST, opt, base + ".bc", path(".ll"))
            if p.returncode:
                e = p.stderr.decode(errors="replace")
                i = e.find("panicked")
                bad = f"{opt}: {e[i:i + 300]}"
                return seed, bad
            if not cpu:
                opt, cpu = "-mv, old processor", "x86-64"
                text = open(base + ".ll").read()
                rest = "".join(x for x in text.splitlines(True) if not x.startswith("@llvm.global_ctors"))
                if rest == text:
                    continue
                open(base + ".ll", "w").write(rest)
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
                sh(NEST, "-none", opt.split(",")[0], base + ".bc", base + ".ll")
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
        with ThreadPoolExecutor(5) as pool:
            for seed, bad in pool.map(one, [int(a) for a in sys.argv[2:]]):
                print(seed, " ".join((bad or "right").split())[:230], flush=True)
        sys.exit()
    first, count, jobs = (int(a) for a in (sys.argv[1:] + ["0", "400", "5"][len(sys.argv) - 1:]))
    wrong = 0
    with ThreadPoolExecutor(jobs) as pool:
        for seed, bad in pool.map(one, range(first, first + count)):
            if bad:
                wrong += 1
                print(seed, " ".join(bad.split())[:230], flush=True)
    print(f"{count} programs, {len(skipped)} without a meaning, {wrong} wrong")
