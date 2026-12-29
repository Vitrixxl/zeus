#!/bin/bash
# [VS=llc] diff.sh programme : instructions par fonction (x 0.2M), $ZBASE (ancien zllc) ou llc contre $ZLLC, sur la meme IR
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; G=$T/cg.sh; d=$(mktemp -d $W/diff.XXXX); export ZBASE
for v in ${VS:-zb} z; do (cmd=$(bench/zeus-bench --only $1 --config "$v=$G $v {in} {out}" --build --fresh 2>/dev/null | head -1 | cut -f3); eval "${cmd%% && *}"; eval "taskset -c $([ $v = z ] && echo 3 || echo 4) perf record -q -m 64 -c 200003 -e cpu_core/instructions/upp -o $d/$v -- ${cmd#* && }" >/dev/null 2>&1
perf report -i $d/$v --stdio --sort symbol -F sample,symbol 2>/dev/null | grep -v "^#\|^ *$" | awk '{print $3"\t"$1}' > $d/$v.t) & done; wait
awk -F'\t' 'NR==FNR{a[$1]+=$2;s+=$2;n[$1];next}{b[$1]+=$2;t+=$2;n[$1]}END{printf "%8d %8d %6d total\n",s,t,t-s; for(k in n)printf "%8d %8d %6d %s\n",a[k],b[k],b[k]-a[k],k}' $d/${VS:-zb}.t $d/z.t | sort -k3 -rn | (head -${2:-6}; echo ...; tail -${2:-6}); rm -r $d
