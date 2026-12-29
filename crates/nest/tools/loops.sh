#!/bin/bash
# loops.sh PATTERN: cycles spent in each function of programs of the bench, for clang -O3, clang v3 and Zeus (second versions counted with
# the first one). ZEUS=path of the compiler. Over 1: faster than clang -O3.
cd "$(dirname "$0")/../../.."
. outils/env.sh 2>/dev/null
t=target/nest/tmp/loops; rm -rf $t; mkdir -p $t
bench/zeus-bench --config O3,native,zeus --only "${1:-tsvc-*}" --build 2>/dev/null | awk -F'\t' 'NF==3' > $t/list
run() { d=$(mktemp -p $4); taskset -c $((SLOT+2)) bash -c "$(echo "$3" | sed "s|&& |\&\& exec perf record -m 32 -q -F 2000 -e cycles:u -o $d |") < /dev/null > /dev/null 2>&1" 2> /dev/null
  DEBUGINFOD_URLS= perf report --no-inline -i $d --stdio -q --sort symbol -F period,symbol 2>/dev/null | awk -v p=$1 -v c=$2 'NF{n=$3; sub(/\.v3\..*/,"",n); print p, c, n, $1}'; rm -f $d; }
export -f run
while IFS=$'\t' read -r name conf cmd; do printf '%s\0%s\0%s\0' "$name" "$conf" "$cmd"; done < $t/list |
  xargs -0 -n 3 -P 4 --process-slot-var=SLOT bash -c 'run "$1" "$2" "$3" '$PWD/$t _ > $t/out
awk '{k=$1" "$3; v[k,$2]+=$4; ks[k]=1; all[$1,$2]+=$4} END{for(k in ks){split(k,a," "); o=v[k,"O3"]; z=v[k,"zeus"]; n=v[k,"native"]; if(o>0.02*all[a[1],"O3"]||z>0.02*all[a[1],"zeus"])
  printf "%-28s %-14s O3 %8.1fM  native %.2f  zeus %.2f\n",a[1],a[2],o/1e6,(n>0?o/n:0),(z>0?o/z:0)}}' $t/out | sort -k8 -n
