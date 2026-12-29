#!/bin/bash
# sqr.sh [args zllc] : jsonExtractFunc par zllc, le reste par LLVM
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $W/sqr || exit 1; t=$(mktemp -d); $ZLLC "$@" f.ll -o $t/f.o && gcc $t/f.o rest.o main.o -o $t/s -lm && (LD_PRELOAD=${SEGV:-} timeout 60 $t/s --size 1 --verify --testset json :memory: 2>$t/err | sed -E 's/ *[0-9]+\.[0-9]+s//; s/\.{2,}//' | cmp -s - json.ref && echo "$* ok" || { echo "$* KO"; head -12 $t/err; [ -n "$KEEP" ] && cp $t/s $KEEP; }); rm -rf $t
