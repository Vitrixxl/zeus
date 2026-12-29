#!/usr/bin/env python3
"""Writes records.json and records.xml: the same bytes on every machine (own generator, no hash order)."""
import os
here = os.path.dirname(os.path.abspath(__file__))
s = 12345
def r(n):
    global s
    s = (s * 6364136223846793005 + 1442695040888963407) & (2**64 - 1)
    return (s >> 33) % n
words = "lorem ipsum dolor sit amet consectetur été naïve 東京 \\\"quoted\\\" tab\\t line\\n sed do eiusmod tempor".split(" ")
cities = ["Paris", "Lyon", "Marseille", "Tokyo", "New York", "São Paulo", "Nantes", "Lille", "Osaka"]
recs, xml = [], []
for i in range(6000):
    name = " ".join(words[r(len(words))] for _ in range(2 + r(6)))
    pts = ", ".join(f"[{r(360) - 180}.{r(1000000):06d}, {r(180) - 90}.{r(1000000):06d}]" for _ in range(r(5)))
    tags = ", ".join(f'"t{r(50)}"' for _ in range(r(6)))
    ok = ["true", "false", "null"][r(3)]
    recs.append(f'{{"id": {i}, "name": "{name}", "city": "{cities[r(9)]}", "score": {r(1000)}.{r(100)}e{r(7) - 3}, "ok": {ok}, "tags": [{tags}], "path": [{pts}]}}')
    xml.append(f'<record id="{i}" city="{cities[r(9)]}"><name>{words[r(6)]} &amp; {words[r(6)]}</name><!-- {r(99)} --><score>{r(1000)}</score><tags>' + "".join(f"<t>{r(50)}</t>" for _ in range(r(6))) + "</tags></record>")
open(f"{here}/records.json", "w").write("[" + ",\n".join(recs) + "]\n")
open(f"{here}/records.xml", "w").write('<?xml version="1.0"?>\n<records>\n' + "\n".join(xml) + "\n</records>\n")
src = os.path.join(here, "../src/mimalloc-bench/bench/espresso/largest.espresso")
if os.path.exists(src):  # one cube out of fourteen: the whole file takes seconds
    lines = open(src).read().split("\n")
    head, cubes = [l for l in lines if l.startswith(".")], [l for l in lines if l and not l.startswith(".")]
    open(f"{here}/small.espresso", "w").write("\n".join([l for l in head if l[1] in "io"] + cubes[::14] + [".e", ""]))
