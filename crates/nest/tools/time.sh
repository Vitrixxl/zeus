#!/bin/bash
# time.sh kernels.c [size]: time of each kernel, after run.sh, one version at a time on one fast core. Ratios: over 1 is faster than clang.
cd "$(dirname "$0")/../../.."
t=target/nest/tmp/$(basename "$1" .c)
for v in o3 native zeus zeus3 zeusm; do taskset -c ${CORE:-6} "$t/$v" -t $2 > "$t/$v.time"; done
paste "$t"/{o3,native,zeus,zeus3,zeusm}.time | awk 'BEGIN{printf "%-12s %10s %10s %10s %10s %10s %8s %8s %8s\n","","o3","v3","zeus","zeus3","zeusm","o3/zeus","v3/zeus3","o3/zeusm"}
{a=$2/$6;b=$4/$8;c=$2/$10;printf "%-12s %10s %10s %10s %10s %10s %8.2f %8.2f %8.2f%s\n",$1,$2,$4,$6,$8,$10,a,b,c,(a<0.95||b<0.95)?"  <":"";x+=log(a);y+=log(b);z+=log(c);n++}
END{printf "geometric mean: o3/zeus %.2f, v3/zeus3 %.2f, o3/zeusm %.2f\n",exp(x/n),exp(y/n),exp(z/n)}'
