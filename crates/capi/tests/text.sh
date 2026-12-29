#!/bin/sh
# Reads each .ll or .bc file and prints it again with both libraries: the texts must be the same.
#   crates/capi/tests/text.sh <directory of our libLLVM.so.23.1> file...
ours=$1; shift
L=$PWD/outils/llvm/usr
work=target/capi/text; mkdir -p "$work"
gcc -w -O1 -I"$L/include" crates/capi/tests/tools/print.c -o "$work/print" -L"$L/lib" -Wl,--allow-shlib-undefined -lLLVM-23 || exit 99
bad=0
for f in "$@"; do
    n=$(basename "$f")
    LD_LIBRARY_PATH=$L/lib "$work/print" "$f" >"$work/$n.ref" 2>&1 &
    LD_LIBRARY_PATH=$ours "$work/print" "$f" >"$work/$n.out" 2>&1
    wait
    if cmp -s "$work/$n.ref" "$work/$n.out"; then echo "same  $n ($(wc -l <"$work/$n.ref") lines)"; else echo "DIFF  $n: $(diff "$work/$n.ref" "$work/$n.out" | grep -c '^[<>]') lines"; bad=$((bad + 1)); fi
done
exit $bad
