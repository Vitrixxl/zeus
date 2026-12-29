#!/bin/sh
# Writes each .ll or .bc file as bitcode with Zeus, then compares what LLVM's llvm-dis reads in it with the original.
#   crates/capi/tests/bitcode.sh <directory of our libLLVM.so.23.1> file...
ours=$1; shift
L=$PWD/outils/llvm/usr
work=$PWD/target/capi/bitcode; mkdir -p "$work"
gcc -w -O1 -I"$L/include" crates/capi/tests/tools/bitcode.c -o "$work/bitcode" -L"$L/lib" -Wl,--allow-shlib-undefined -lLLVM-23 || exit 99
dis() { LD_LIBRARY_PATH=$L/lib "$L/bin/llvm-dis" -o - "$1" 2>&1 | grep -v "^; ModuleID"; }
one() {
    n=$(basename "$1")
    case $1 in *.ll) LD_LIBRARY_PATH=$L/lib "$L/bin/llvm-as" "$1" -o "$work/$n.ref.bc" || { echo "skip  $n"; return; } ;; *) cp "$1" "$work/$n.ref.bc" ;; esac
    LD_LIBRARY_PATH=$ours "$work/bitcode" "$1" "$work/$n.bc" 2>"$work/$n.err" || { echo "FAIL  $n: $(head -c 200 "$work/$n.err")"; return; }
    [ "$(head -c 2 "$work/$n.bc")" = BC ] || { echo "TEXT  $n"; return; }
    dis "$work/$n.ref.bc" >"$work/$n.ref"; dis "$work/$n.bc" >"$work/$n.out"
    if cmp -s "$work/$n.ref" "$work/$n.out"; then echo "same  $n ($(wc -l <"$work/$n.ref") lines, $(stat -c %s "$work/$n.ref.bc") -> $(stat -c %s "$work/$n.bc") bytes)"
    else echo "DIFF  $n: $(diff "$work/$n.ref" "$work/$n.out" | grep -c '^[<>]') lines, $(diff "$work/$n.ref" "$work/$n.out" | sed -n 2p | cut -c1-150)"; fi
}
i=0
for f in "$@"; do one "$f" & i=$((i + 1)); [ $((i % 6)) -ne 0 ] || wait; done
wait
