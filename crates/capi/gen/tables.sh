#!/bin/sh
# Regenerates src/tables/ from the reference LLVM (outils/). Usage: crates/capi/gen/tables.sh, from the workspace root.
set -e
L=outils/llvm/usr
mkdir -p target/capi/tmp
g++ -std=c++20 -O1 -fno-rtti -I$L/include crates/capi/gen/tables.cpp -o target/capi/tmp/tables -L$L/lib -Wl,-rpath,"$PWD/$L/lib" -Wl,--allow-shlib-undefined -lLLVM-23
LD_LIBRARY_PATH="$PWD/$L/lib" target/capi/tmp/tables crates/capi/src/tables
grep -hoE 'LLVM_FIXED_MD_KIND\([^)]*\)' $L/include/llvm/IR/FixedMetadataKinds.def -z | tr '\0\n' '\n ' | grep -oE '"[^"]+"' | tr -d '"' > crates/capi/src/tables/mdkinds.txt
wc -lc crates/capi/src/tables/*
LD_LIBRARY_PATH="$PWD/$L/lib" $L/bin/opt --print-passes | awk '/:$/{k=""; if($0~/^Module passes/)k="m"; else if($0~/^CGSCC passes/)k="c"; else if($0~/^Function passes/)k="f"; else if($0~/^Loop(Nest)? passes/)k="l"; p=($0~/params/); next} k!=""{n=$1; sub(/<.*/,"",n); sub(/;.*/,"",n); print k (p?"+":"") " " n}' | sort -u > crates/capi/src/tables/passes.txt
