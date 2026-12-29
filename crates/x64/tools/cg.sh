#!/bin/bash
# cg.sh llc|z entree.bc sortie.o : meme IR (opt -O2, en cache) vers llc -O2 ou zllc
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
C=$R/target/x64/opt; mkdir -p $C; k=$(echo "$2" | sha1sum | cut -c1-16); ll=$C/$k.ll
[ -s $ll ] || { opt -O2 -S "$2" -o $ll.$$ && mv $ll.$$ $ll; } || exit 1
case $1 in
llc) exec llc -O2 -relocation-model=pic -filetype=obj $ll -o "$3";;
zb) exec ${ZBASE:?} $ll -o "$3";;
z*) exec $ZLLC $ll -o "$3";;
esac
