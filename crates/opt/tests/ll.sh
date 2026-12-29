#!/bin/bash
# runs each .ll given through our opt alone and compares with clang -O0
cd "$(dirname "$0")/../../.."
export PATH=$PWD/outils/llvm/usr/bin:/usr/bin LD_LIBRARY_PATH=$PWD/outils/llvm/usr/lib
one() { t=$1; w=target/opt/ll/$(basename $t); mkdir -p target/opt/ll
  clang -w -O0 $t -o $w.ref -lm 2>/dev/null || { echo "noref $t"; return; }
  timeout 10 $w.ref > $w.ro 2>/dev/null; r=$?
  timeout 60 ./target/opt/debug/examples/opt $t $w.out.ll 2>$w.err || { echo "CRASH $t: $(grep -A1 panicked $w.err | tr '\n' ' ' | cut -c1-250)"; return; }
  clang -w -O0 $w.out.ll -o $w.exe -lm 2>$w.err || { echo "INVALID $t: $(head -c 300 $w.err)"; return; }
  timeout 10 $w.exe > $w.eo 2>/dev/null; e=$?
  if [ $r != $e ] || ! cmp -s $w.ro $w.eo; then echo "WRONG $t ($r/$e)"; fi; }
export -f one
printf "%s\n" "$@" | xargs -P 10 -I{} bash -c 'one {}'
