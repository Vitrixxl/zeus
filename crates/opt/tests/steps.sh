#!/bin/bash
# cumulated cost of the first N steps of Phase::Main on SQLite (M instructions per run)
cd "$(dirname "$0")/../../.."
export PATH=$PWD/outils/llvm/usr/bin:/usr/bin LD_LIBRARY_PATH=$PWD/outils/llvm/usr/lib
E=./target/opt/fast/examples/opt; B=corpus/bc/sqlite3.pre.bc
m() { c=$1; shift; taskset -c $c perf stat -x, -e cpu_core/instructions/u $E -r "$@" $B 2>&1 | awk -F, '/cpu_core/{print $1}'; }
z=$(m 0 -z)
names=(x clean sroa dce compact combine1 dse thread1 flow1 clean combine2 thread2 flow2 clean combine3 dce clean)
for k in $(seq 1 16); do (echo "$k $(m $((k%6)) -p $k)") & [ $((k%6)) = 0 ] && wait; done | sort -n > target/opt/steps.txt; wait
prev=0; while read k v; do c=$(( (v-z)/3000000 )); printf "%2d %-9s %5d  (+%d)\n" $k ${names[$k]} $c $((c-prev)); prev=$c; done < target/opt/steps.txt
