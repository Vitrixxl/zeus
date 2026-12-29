#!/bin/bash
# asm.sh programme fonction [z|l|zl] : desassemble la fonction dans les deux versions
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R; . outils/env.sh
W=$R/target/x64/cg.sh; mkdir -p target/x64/dis
bench/zeus-bench --bitcode --only $1 2>/dev/null | awk '{print $2}' | while read bc; do k=$(basename $bc .bc); [ -s target/x64/dis/$1-$k.l.o ] || $W llc $bc target/x64/dis/$1-$k.l.o; $W z $bc target/x64/dis/$1-$k.z.o
for v in $(echo ${3:-zl} | grep -o .); do llvm-objdump -d --no-show-raw-insn -M intel --no-leading-addr --symbolize-operands -r --disassemble-symbols=$2 target/x64/dis/$1-$k.$v.o 2>/dev/null | grep -v "^$\|file format\|Disassembly" > /tmp/zz$$; [ -s /tmp/zz$$ ] && { echo "=== $v $k: $(wc -l < /tmp/zz$$)"; cat /tmp/zz$$; }; rm -f /tmp/zz$$; done; done
