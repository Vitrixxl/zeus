#!/bin/bash
# usage: attribute.sh PROGRAM ARGS...  (after count.py PROGRAM) instructions of clang -O3 (cc), our IR through LLVM (zl), Zeus (zz)
cd "$(dirname "$0")/../../.."
export PATH=$PWD/outils/llvm/usr/bin:/usr/bin LD_LIBRARY_PATH=$PWD/outils/llvm/usr/lib
d=target/opt/count/$1; shift; w=target/opt/attr/$(basename $d); mkdir -p $w
bcs=$(ls $d/*.bc | grep -v "\.in\.bc")
Z=./target/opt/fast/zeus
( $Z -O3 --exe --emit-ll $bcs -o $w/z.ll && clang -w -O3 -Xclang -disable-llvm-passes -c $w/z.ll -o $w/zl.o && clang $w/zl.o -o $w/zl -lm ) &
( $Z -O3 --exe $bcs -o $w/zz.o && clang $w/zz.o -o $w/zz -lm ) &
( for b in $bcs; do clang -w -O3 -c $b -o $w/$(basename $b).c.o & done; wait; clang $w/*.bc.c.o -o $w/cc -lm ) &
wait
i=0
for v in cc zl zz; do i=$((i+1)); (cd $w; taskset -c $i perf stat -x, -o $v.perf -e cpu_core/instructions/u,cpu_core/branches/u,cpu_core/branch-misses/u,cpu_core/cycles/u ./$v "$@" > $v.out 2>$v.err; echo "$v $(grep -v '^#' $v.perf | awk -F, '{printf "%s=%.1fM ", $3, $1/1e6}')"); done
