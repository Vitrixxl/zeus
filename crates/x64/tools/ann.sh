#!/bin/bash
# ann.sh programme fonction z|l [n] : instructions les plus executees (blocs chauds dans l'ordre du code)
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; G=$T/cg.sh
[ $3 = z ] && c="z=$G z {in} {out}" || c="llc2=$G llc {in} {out}"
cmd=$(bench/zeus-bench --only $1 --config "$c" --build $([ $3 = z ] && echo --fresh) 2>/dev/null | head -1 | cut -f3); d=$(mktemp -d /tmp/ann.XXXX)
(eval "${cmd%% && *}"; eval "taskset -c ${CORE:-6} perf record -q -m 64 -c 100003 -e cpu_core/instructions/upp -o $d/p -- ${cmd#* && }" >/dev/null 2>&1)
perf annotate -i $d/p --stdio -s $2 --no-source 2>/dev/null | grep -E '^ +([0-9]+\.[0-9]+)? +: +[0-9a-f]+:' > $d/a
awk -v m=${4:-0.25} '{p=($1 ~ /^[0-9.]+$/)?$1:0; l[NR]=$0; w[NR]=p} END{for(i=1;i<=NR;i++){s=0;for(k=i-3;k<=i+3;k++)s+=w[k]; if(s>=m){if(!on)print "   ----"; on=1; print l[i]} else on=0}}' $d/a | sed 's/<[^>]*>//' | cut -c1-110; rm -r $d
