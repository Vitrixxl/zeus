#!/bin/bash
# off.sh f.ll : quels interrupteurs -off rendent le resultat juste
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; D=$R/target/x64/one; b=$(basename $1 .ll); r=""
for o in 0 1 2 4 8 16 32 64 128 256 511; do $R/target/x64/debug/examples/zllc -off=$o $1 -o $D/$b.x$o.o >/dev/null 2>&1 && gcc $D/$b.x$o.o -o $D/$b.x$o -lm 2>/dev/null && { timeout 10 $D/$b.x$o > $D/$b.xo 2>/dev/null; echo "rc $?" >> $D/$b.xo; cmp -s $D/$b.xo $D/$b.ref && r="$r $o"; }; rm -f $D/$b.x$o $D/$b.x$o.o; done; echo "$b : juste avec$r ; $(wc -l < $1) lignes"
