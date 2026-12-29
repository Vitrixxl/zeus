#!/bin/bash
# t1.sh fichier.bc... : opt -O2 (ou $OPT) + zllc -check, execute, compare a clang -O0
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; D=$W/one
one(){ f=$1; b=$(basename "$f" .bc); b=${b//[^a-zA-Z0-9_.-]/_}; if [ -n "$OPT" ] && [ "$OPT" = none ]; then llvm-dis "$f" -o $D/$b.ll; else opt ${OPT:--O2} -S "$f" -o $D/$b.ll; fi 2>/dev/null
[ -s $D/$b.ref ] || { clang++ -O0 "$f" -o $D/$b.refx -lm 2>/dev/null; timeout 10 $D/$b.refx > $D/$b.ref 2>/dev/null; echo "rc $?" >> $D/$b.ref; }
timeout 60 $ZLLC $ZF -check $D/$b.ll -o $D/$b.o > $D/$b.log 2>&1 || { echo "$b REFUS $(head -c 180 $D/$b.log)"; return; }
g++ $D/$b.o -o $D/$b.exe -lm 2>$D/$b.log || { echo "$b LINK"; return; }
LD_PRELOAD=$R/target/x64/segv.so timeout 10 $D/$b.exe > $D/$b.out 2>$D/$b.err; echo "rc $?" >> $D/$b.out; cmp -s $D/$b.out $D/$b.ref && echo "$b ok" || echo "$b FAUX ($(tail -1 $D/$b.out)) $(head -1 $D/$b.err)"; }
export -f one; export R D OPT ZF; for f in "$@"; do echo "$f"; done | xargs -P $JOBS -d '\n' -I{} bash -c 'one "{}"'
