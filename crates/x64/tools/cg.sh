#!/bin/bash
# cg.sh llc|z entree.bc sortie.o : meme IR (opt -O2, en cache) vers llc -O2 ou zllc
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; . $R/outils/env.sh
C=$R/target/x64/opt; mkdir -p $C; k=$(echo "$2" | sha1sum | cut -c1-16); ll=$C/$k.ll
[ -s $ll ] || { opt -O2 -S "$2" -o $ll.$$ && mv $ll.$$ $ll; } || exit 1
case $1 in
llc) exec llc -O2 -relocation-model=pic -filetype=obj $ll -o "$3";;
z*) exec ${ZLLC:-$R/target/x64/debug/examples/zllc} $ll -o "$3";;
esac
