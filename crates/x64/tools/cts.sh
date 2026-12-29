#!/bin/bash
# un essai : $1 = fichier.c, $2 = config (O0, O2, v3)
cd "$(dirname "$0")"; . ../../outils/env.sh
f=$1; c=$2; b=$(basename $f .c); d=cts/$c; mkdir -p $d
case $c in O0) fl="-O0"; z="";; O2) fl="-O2"; z="";; v3) fl="-O3 -march=x86-64-v3"; z="-mcpu=x86-64-v3";; v2) fl="-O3 -march=x86-64-v2"; z="-mcpu=x86-64-v2";; esac
clang -w $fl -S -emit-llvm $f -o $d/$b.ll 2>$d/$b.err || { echo "$c $b clang"; exit 0; }
timeout 60 debug/examples/zllc $z $d/$b.ll -o $d/$b.o >$d/$b.err 2>&1 || { echo "$c $b ZLLC $(head -c 200 $d/$b.err | tr '\n' ' ')"; exit 0; }
gcc $d/$b.o -o $d/$b.exe -lm 2>$d/$b.err || { echo "$c $b LINK $(head -c 200 $d/$b.err)"; exit 0; }
(cd $(dirname $f); timeout 10 $OLDPWD/$d/$b.exe) > $d/$b.out 2>/dev/null; r=$?
if [ -f $f.expected ]; then { [ $r = 0 ] && cmp -s $d/$b.out $f.expected; } || echo "$c $b RUN rc=$r"; fi
