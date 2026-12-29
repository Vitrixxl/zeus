#!/bin/bash
# off.sh f.ll : quels interrupteurs -off rendent le resultat juste
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; D=$W/one; b=$(basename $1 .ll); r=""
for o in 0 1 2 4 8 16 32 64 128 256 512 1024 2047; do $ZLLC -off=$o $1 -o $D/$b.x$o.o >/dev/null 2>&1 && gcc $D/$b.x$o.o -o $D/$b.x$o -lm 2>/dev/null && { timeout 10 $D/$b.x$o > $D/$b.xo 2>/dev/null; echo "rc $?" >> $D/$b.xo; cmp -s $D/$b.xo $D/$b.ref && r="$r $o"; }; rm -f $D/$b.x$o $D/$b.x$o.o; done; echo "$b : juste avec$r ; $(wc -l < $1) lignes"
