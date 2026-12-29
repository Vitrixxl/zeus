#!/bin/bash
# essais rapides en parallele : c-testsuite (O0 O2 v3) et les gros programmes ; muet si tout va bien
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R; . outils/env.sh
T=$R/corpus/c-testsuite/tests/single-exec
(for c in ${CFG:-O0 O2 v3}; do for f in $T/*.c; do echo $f $c; done; done) | xargs -P 8 -L1 target/x64/cts.sh | sort > target/x64/cts.log &
(cd target/x64/big; ../one.sh | grep -v "inline assembly\|local but has no" > big.log
gcc lua_*.o -o lua.z -lm -ldl; gcc sqlite3.o sqshell.o -o sq.z -lm
timeout 20 ./lua.z t1.lua > z.out 2>&1; echo "rc $?" >> z.out; timeout 20 ./lua.l t1.lua > l.out 2>&1; echo "rc $?" >> l.out; cmp z.out l.out || echo "LUA diff"
sed 's/hex(randomblob(0))/1/' t1.sql > t2.sql; timeout 20 ./sq.z :memory: < t2.sql > z.out 2>&1; echo "rc $?" >> z.out; timeout 20 ./sq.l :memory: < t2.sql > l.out 2>&1; echo "rc $?" >> l.out; cmp z.out l.out || echo "SQLITE diff"; head -20 big.log) &
wait; cat target/x64/cts.log | head -30; echo "essais finis"
