#!/bin/bash
# Random programs through the loop passes: IR of bench's generator, csmith, yarpgen (loops over arrays).
# usage: random.sh FIRST_SEED COUNT [passes]
cd "$(dirname "$0")/../../.." || exit 1
. outils/env.sh
export ROOT=$PWD
d=$ROOT/target/loops/random/$1; mkdir -p "$d"
gen() { # seed directory
  local s=$1 d=$2 t=$2/t$1 clang="timeout 20 clang -w -O2 -fno-vectorize -fno-slp-vectorize -std=gnu17 -Xclang -disable-llvm-passes -I$ROOT/outils/fuzz/include -c -emit-llvm"
  local pre='cgscc(inline),function(sroa,early-cse,simplifycfg,instcombine<no-verify-fixpoint>,simplifycfg)'
  mkdir -p "$t"
  case $((s % 4)) in
    0) "$ROOT/target/bench/runner/release/fuzz" gen ir "$s" > "$d/ir$s.ll" 2>/dev/null ;;
    1) timeout 5 "$ROOT/outils/fuzz/bin/csmith" -s "$s" --max-funcs 5 --no-packed-struct -o "$t/c.c" > /dev/null 2>&1 && $clang "$t/c.c" -o "$t/all.bc" ;;
    *) (cd "$t" && timeout 5 "$ROOT/outils/fuzz/bin/yarpgen" --seed=$((s | 1)) --std=c -o "$t" $([ $((s % 4)) = 2 ] && echo --simple-loops=all) > /dev/null 2>&1 \
        && $clang driver.c -o a.bc && $clang func.c -o b.bc && llvm-link a.bc b.bc -o all.bc) ;;
  esac
  [ -e "$t/all.bc" ] && timeout 30 opt -S -passes="$pre" "$t/all.bc" -o "$d/c$s.ll"
  rm -rf "$t"
}
export -f gen
seq "$1" $(($1 + $2 - 1)) | nice -n 19 xargs -P 5 -I{} bash -c 'gen {} '"$d" 2>/dev/null
python3 crates/loops/tests/check.py --jobs 5 --passes "${3:--real}" "$d" 2>&1 | cut -c1-500
