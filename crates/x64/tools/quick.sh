#!/bin/bash
# essais rapides en parallele : c-testsuite (O0 O2 v3) et les gros programmes ; muet si tout va bien
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; $T/big.sh; echo "zllc : $ZLLC ($(date -r "$ZLLC" +%T))"
C=$R/corpus/c-testsuite/tests/single-exec
(for c in ${CFG:-O0 O2 v3}; do for f in $C/*.c; do echo $f $c; done; done) | xargs -P $((JOBS * 3 / 5)) -L1 nice -n 19 $T/cts.sh | sort > $W/cts.log &
(cd $W/big; JOBS=$((JOBS * 2 / 5)) nice -n 19 $T/one.sh | grep -v "inline assembly\|local but has no" > big.log
gcc lua_*.o -o lua.z -lm -ldl; gcc sqlite3.o sqshell.o -o sq.z -lm
timeout 20 ./lua.z $T/t1.lua > z.out 2>&1; echo "rc $?" >> z.out; timeout 20 ./lua.l $T/t1.lua > l.out 2>&1; echo "rc $?" >> l.out; cmp z.out l.out || echo "LUA diff"
timeout 20 ./sq.z :memory: < $T/t1.sql > sz.out 2>&1; echo "rc $?" >> sz.out; timeout 20 ./sq.l :memory: < $T/t1.sql > sl.out 2>&1; echo "rc $?" >> sl.out; cmp sz.out sl.out || echo "SQLITE diff"; head -20 big.log) &
wait; head -30 $W/cts.log; echo "essais finis : $(ls $W/cts/*/*.exe 2>/dev/null | wc -l) programmes, lua $(wc -l < $W/big/z.out) lignes, sqlite $(wc -l < $W/big/sz.out)"
