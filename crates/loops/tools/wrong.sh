#!/bin/bash
# Exit 0 if the passes PASSES (default: -real) change what the program FILE.ll does. For llvm-reduce:
#   . outils/env.sh; PASSES="-final" llvm-reduce -j 4 --test=crates/loops/tools/wrong.sh bad.ll -o small.ll
# Set TOOL to a copy of loopopt when the sources may be rebuilt meanwhile.
root="$(cd "$(dirname "$0")/../../.." && pwd)"; . "$root/outils/env.sh"
tool=${TOOL:-$root/target/loops/debug/examples/loopopt}
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
grep -qw "undef\|poison" "$1" && exit 1
# The program itself must have one behaviour: the same twice, at -O0 and at -O2.
for o in 0 2; do
  timeout 10 clang -w -O$o "$1" -o "$d/r$o" -lm 2> /dev/null || exit 1
  for i in 1 2; do timeout 5 "$d/r$o" > "$d/o$o$i" 2> /dev/null; echo "exit $?" >> "$d/o$o$i"; done
done
grep -q "exit 1[23][0-9]" "$d/o01" && exit 1
for x in o02 o21 o22; do cmp -s "$d/o01" "$d/$x" || exit 1; done
timeout 20 "$tool" "$1" ${PASSES:--real} > "$d/n.ll" 2> /dev/null || exit 1
timeout 10 clang -w -O1 -Xclang -disable-llvm-passes "$d/n.ll" -o "$d/n" -lm 2> /dev/null || exit 1
timeout 5 "$d/n" > "$d/on" 2> /dev/null; echo "exit $?" >> "$d/on"
! cmp -s "$d/o01" "$d/on"
