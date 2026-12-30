#!/bin/bash
# tll.sh fichier.ll... : zllc -check sur le .ll tel quel, compare a clang -O0
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; D=$W/one
one(){ f=$1; b=$(basename "$f" .ll); grep -q "define.*@main" $f || return
m=$(grep -m1 -oE "x86-64-v[234]" $f); a=$(grep -o 'target-features"="[^"]*' $f | head -1 | sed 's/.*="//')
[ $D/$b.ref -nt $f ] || { clang -w -O0 "$f" -o $D/$b.refx -lm 2>/dev/null && { timeout 10 $D/$b.refx > $D/$b.ref 2>/dev/null; echo "rc $?" >> $D/$b.ref; }; }
timeout 60 $ZLLC $ZF -check $f -o $D/$b.o > $D/$b.log 2>&1 || { echo "$b REFUS $(head -c 200 $D/$b.log)"; return; }
gcc $D/$b.o -o $D/$b.exe -lm 2>$D/$b.log || { echo "$b LINK"; return; }
LD_PRELOAD=$R/target/x64/segv.so timeout 10 $D/$b.exe > $D/$b.out 2>$D/$b.err; echo "rc $?" >> $D/$b.out; cmp -s $D/$b.out $D/$b.ref || echo "$b FAUX ($(tail -1 $D/$b.out) / $(tail -1 $D/$b.ref)) $(head -1 $D/$b.err)"; }
export -f one; export R D ZF; for f in "$@"; do echo "$f"; done | xargs -P $JOBS -d '\n' -I{} bash -c 'one "{}"' 2>/dev/null
