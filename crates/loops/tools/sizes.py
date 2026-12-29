#!/usr/bin/env python3
"""Which pass of the whole compiler makes the code grow? usage: sizes.py ZEUS FILE.bc [number of passes]
Runs `zeus -O3 --passes=N --emit-ll` for each N and prints the passes that change the number of lines by more than a tenth."""
import concurrent.futures as cf, os, subprocess, sys, tempfile
zeus, f, count = sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 100
os.nice(19)
tmp = tempfile.mkdtemp()
def one(n):
    o = f"{tmp}/{n}.ll"
    e = subprocess.run([zeus, "-O3", f"--passes={n}", "--emit-ll", f, "-o", o], capture_output=True).stderr.decode().strip()
    if not e: return n, None, 0
    size = sum(1 for _ in open(o)); os.unlink(o)
    return n, e.splitlines()[-1], size
prev = 0
with cf.ThreadPoolExecutor(4) as ex:
    for n, name, size in ex.map(one, range(1, count)):
        if name is None: break
        if prev and abs(size - prev) > max(20, prev * 0.1): print(n, name, prev, "->", size)
        prev = size
os.system(f"rm -rf {tmp}")
