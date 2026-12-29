#!/bin/bash
# As round-trip.sh, for a program made of several files: links it twice, from the original .ll and from ours.
#   round-trip-many.sh outdir "compiler flags" "linker flags" files...     makes outdir/ref and outdir/new
. "$(dirname "$0")/../../../outils/env.sh"
root=$(cd "$(dirname "$0")/../../.." && pwd)
export LL=${LL:-$root/target/ll/fast/examples/ll} OUT=$1 FL=$2
LD=$3
shift 3
mkdir -p "$OUT"
one() {
    o=$OUT/$(echo "$1" | tr '/' '_')
    clang $FL -w -S -emit-llvm -o "$o.ll" "$1" && "$LL" "$o.ll" "$o.out.ll" && clang -O1 -w -c -o "$o.ref.o" "$o.ll" && clang -O1 -w -c -o "$o.new.o" "$o.out.ll" || echo "FAILED $1"
}
export -f one
printf '%s\n' "$@" | xargs -P 5 -d '\n' -I{} bash -c 'one "$1"' _ {}
ref=() new=()
for f; do
    o=$OUT/$(echo "$f" | tr '/' '_')
    ref+=("$o.ref.o") new+=("$o.new.o")
done
clang -o "$OUT/ref" "${ref[@]}" $LD && clang -o "$OUT/new" "${new[@]}" $LD && echo "$OUT linked"
