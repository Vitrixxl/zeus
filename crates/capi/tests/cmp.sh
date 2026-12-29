#!/bin/sh
# Builds each C program against the reference LLVM, runs the same binary with it and with Zeus, and compares what they print.
#
#   crates/capi/tests/cmp.sh <directory of our libLLVM.so.23.1> [program.c...]
#
# From the workspace root. Exit status: number of programs that differ.
ours=$1; shift
L=$PWD/outils/llvm/usr
[ $# -gt 0 ] || set -- crates/capi/tests/c/*.c
work=${CARGO_TARGET_DIR:-target/capi}/cmp
mkdir -p "$work"
one() {
    n=$(basename "$1" .c)
    gcc -w -g -I"$L/include" "$1" -o "$work/$n" -L"$L/lib" -Wl,--allow-shlib-undefined -lLLVM-23 -ldl -lm || { echo "BUILD $n"; return 1; }
    LD_LIBRARY_PATH=$L/lib timeout 60 "$work/$n" 2>&1 | sed 's/0x[0-9a-f]\{12\}/PTR/g; s|/tmp/zeusjit[A-Za-z0-9]*|TMP|g' >"$work/$n.ref"
    LD_LIBRARY_PATH=$ours timeout 60 "$work/$n" 2>&1 | sed 's/0x[0-9a-f]\{12\}/PTR/g; s|/tmp/zeusjit[A-Za-z0-9]*|TMP|g' >"$work/$n.out"
    if cmp -s "$work/$n.ref" "$work/$n.out"; then echo "same  $n ($(wc -l <"$work/$n.ref") lines)"; else echo "DIFF  $n: diff $work/$n.ref $work/$n.out"; return 1; fi
}
# Six at a time, reported in order.
for p in "$@"; do
    n=$(basename "$p" .c)
    (one "$p" >"$work/$n.say"; echo $? >"$work/$n.rc") &
    i=$((i + 1)); [ $((i % 6)) -ne 0 ] || wait
done
wait
bad=0
for p in "$@"; do n=$work/$(basename "$p" .c); cat "$n.say"; [ "$(cat "$n.rc")" = 0 ] || bad=$((bad + 1)); done
exit $bad
