#!/bin/bash
# dmix.sh programme fonction [n] : formes d'instructions executees, z contre l (pour 1000 instructions de l)
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R; . outils/env.sh; W=$R/target/x64/cg.sh; export ZLLC=${ZLLC:-$R/target/x64/fast/examples/zllc}
d=$(mktemp -d /tmp/dmix.XXXX)
for v in z l; do [ $v = z ] && c="z=$W z {in} {out}" || c="llc2=$W llc {in} {out}"
cmd=$(bench/zeus-bench --only $1 --config "$c" --build $([ $v = z ] && echo --fresh) 2>/dev/null | head -1 | cut -f3)
(eval "${cmd%% && *}"; eval "taskset -c ${CORE:-6} perf record -q -m 64 -c 50021 -e cpu_core/instructions/u -o $d/$v -- ${cmd#* && }" >/dev/null 2>&1)
perf annotate -i $d/$v --stdio -s $2 --no-source -M intel 2>/dev/null | grep -E '^ +[0-9]+\.[0-9]+ +: +[0-9a-f]+:' | sed -E 's/<.*>//; s/#.*//; s/[a-zA-Z]+ PTR //; s/\[[^]]*(rsp|rbp)[^]]*\]/STK/g; s/\[rip[^]]*\]/RIP/; s/\[[^]]*\]/MEM/g; s/: +[0-9a-f]+:/:/; s/\b0x[0-9a-f]+\b/N/g; s/\b(r[0-9]+[dwb]?|[re]?[abcd]x|[re]?[sd]i|[re]?bp|rsp|[abcds][lh]|[sd]il|bpl)\b/R/g; s/xmm[0-9]+/X/g; s/ +/ /g; s/^ //' | awk -F' : ' '{gsub(/ $/,"",$2); w[$2]+=$1} END{for(k in w)print w[k]"\t"k}' > $d/$v.t
perf report -i $d/$v --stdio --sort symbol -F sample,symbol 2>/dev/null | grep "\] $2" | head -1 | awk '{print $1}' > $d/$v.n; done
awk -F'\t' -v a=$(cat $d/z.n) -v b=$(cat $d/l.n) 'NR==FNR{z[$2]=$1*10*a/b;next}{l[$2]=$1*10} END{for(k in z)n[k]=1;for(k in l)n[k]=1;for(k in n)printf "%7.1f %7.1f %7.1f  %s\n",z[k]-l[k],z[k],l[k],k}' $d/z.t $d/l.t | sort -rn > $d/r; echo "   diff       z       l  ($2: z/l = $(cat $d/z.n)/$(cat $d/l.n))"; head -${3:-22} $d/r; echo ...; tail -${4:-10} $d/r; rm -r $d
