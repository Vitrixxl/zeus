#!/bin/bash
# zmix.sh programme [rang] : la fonction la plus chaude (ou de ce rang) du vrai Zeus ($ZEUSB) et de llc -O2 sur le meme IR final ; ecrit les blocs chauds
# dans /tmp/zmix.{z,l}, affiche les compteurs et les formes d'instructions qui different
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; d=$(mktemp -d /tmp/zmix.XXXX)
printf '#!/bin/sh\n%s -O3 --emit-ll $1 -o $2.ll && llc -O2 -relocation-model=pic -function-sections -filetype=obj $2.ll -o $2\n' $ZEUSB > $W/zl.sh; chmod +x $W/zl.sh
for v in z l; do ([ $v = z ] && c="z=$ZEUSB -O3 -c {in} -o {out}" || c="zl=$W/zl.sh {in} {out}"
cmd=$(bench/zeus-bench --only $1 --config "$c" --build --fresh 2>/dev/null | head -1 | cut -f3); core=$([ $v = z ] && echo 3 || echo 4)
eval "${cmd%% && *}"; eval "taskset -c $core perf stat -x, -e cpu_core/instructions/u,cpu_core/cycles/u,cpu_core/branch-misses/u,cpu_core/ld_blocks.store_forward/u,cpu_core/uops_issued.any/u ${cmd#* && }" 2>&1 >/dev/null </dev/null | grep cpu_core | cut -d, -f1,3 | tr '\n' ' ' > $d/$v.s
eval "taskset -c $core perf record -q -m 64 -c 100003 -e cpu_core/${EV:-instructions/upp} -o $d/$v -- ${cmd#* && }" >/dev/null 2>&1
perf annotate -i $d/$v --stdio --no-source -M intel 2>/dev/null | awk -v r=${2:-1} '/Percent.*Source/{n++} n==r' > $d/$v.a
grep -E '^ +([0-9]+\.[0-9]+)? +: +[0-9a-f]+:' $d/$v.a | sed 's/<[^>]*>//' > $d/$v.b
awk '{p=($1 ~ /^[0-9.]+$/)?$1:0; l[NR]=$0; w[NR]=p} END{for(i=1;i<=NR;i++){s=0;for(k=i-3;k<=i+3;k++)s+=w[k]; if(s>=0.5){if(!on)print "   ----"; on=1; print l[i]} else on=0}}' $d/$v.b | cut -c1-100 > /tmp/zmix.$v
perf report -i $d/$v --stdio --sort symbol -F sample,symbol 2>/dev/null | grep -v "^#\|^ *$" | sed -n "${2:-1}p" > $d/$v.n
grep -E '^ +[0-9]+\.[0-9]+ +: +[0-9a-f]+:' $d/$v.b | sed -E 's/#.*//; s/[a-zA-Z]+ PTR //; s/\[[^]]*(rsp|rbp)[^]]*\]/STK/g; s/\[rip[^]]*\]/RIP/; s/\[[^]]*\]/MEM/g; s/: +[0-9a-f]+:/:/; s/(j[a-z]+ +)[0-9a-f]+/\1L/; s/\b0x[0-9a-f]+\b/N/g; s/\b(r[0-9]+[dwb]?|[re]?[abcd]x|[re]?[sd]i|[re]?bp|rsp|[abcds][lh]|[sd]il|bpl)\b/R/g; s/xmm[0-9]+/X/g; s/ +/ /g; s/^ //' | awk -F' : ' '{gsub(/ $/,"",$2); w[$2]+=$1} END{for(k in w)print w[k]"\t"k}' > $d/$v.t) & done; wait
paste $d/z.s $d/l.s | tr '\t' '\n'; a=$(awk '{print $1}' $d/z.n) b=$(awk '{print $1}' $d/l.n); echo "z: $(cat $d/z.n)  l: $(cat $d/l.n)" | cut -c1-160
awk -F'\t' -v a=$a -v b=$b 'NR==FNR{z[$2]=$1*10*a/b;next}{l[$2]=$1*10} END{for(k in z)n[k]=1;for(k in l)n[k]=1;for(k in n)printf "%7.1f %7.1f %7.1f  %s\n",z[k]-l[k],z[k],l[k],k}' $d/z.t $d/l.t | sort -rn > $d/r; head -${3:-16} $d/r; echo ...; tail -${3:-16} $d/r; rm -r $d
