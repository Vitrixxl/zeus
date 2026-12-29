#!/bin/bash
# sqr.sh [args zllc] : jsonExtractFunc par zllc, le reste par LLVM
cd /home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus/target/x64/sqr; t=$(mktemp -d); ../debug/examples/zllc "$@" f.ll -o $t/f.o && gcc $t/f.o rest.o main.o -o $t/s -lm && (LD_PRELOAD=${SEGV:-} timeout 60 $t/s --size 1 --verify --testset json :memory: 2>$t/err | sed -E 's/ *[0-9]+\.[0-9]+s//; s/\.{2,}//' | cmp -s - json.ref && echo "$* ok" || { echo "$* KO"; head -12 $t/err; [ -n "$KEEP" ] && cp $t/s $KEEP; }); rm -rf $t
