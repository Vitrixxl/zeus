#!/bin/bash
# hot.sh programme [n] : instructions et cycles par fonction, zllc contre llc -O2 (meme IR)
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R; . outils/env.sh; W=$R/target/x64/cg.sh; export ZLLC=${ZLLC:-$R/target/x64/fast/examples/zllc}
d=$(mktemp -d target/x64/hot.XXXX); core=${CORE:-4}
bench/zeus-bench --only $1 --config "z=$W z {in} {out}" --build --fresh 2>/dev/null | head -1 | cut -f3 > $d/zc; bench/zeus-bench --only $1 --config "llc2=$W llc {in} {out}" --build 2>/dev/null | head -1 | cut -f3 > $d/lc
for v in z l; do c=$(cat $d/${v}c)
(eval "${c%% && *}"; eval "taskset -c $core perf record -q -m 64 -c 200003 -e cpu_core/instructions/u -o $R/$d/$v.i -- ${c#* && }" >/dev/null 2>&1; eval "taskset -c $core perf record -q -m 64 -c 200003 -e cpu_core/cycles/u -o $R/$d/$v.c -- ${c#* && }" >/dev/null 2>&1)
for e in i c; do perf report -i $d/$v.$e --stdio --sort symbol -F sample,symbol 2>/dev/null | grep -v "^#\|^ *$" | sed 's/ *\[[.k]\] */\t/; s/^ *//; s/ *$//' > $d/$v.$e.t; done; done
awk -F'\t' '{f=FILENAME; sub(/.*\//,"",f); v[f,$2]+=$1; t[f]+=$1; n[$2]=1} END{printf "%10s %10s %6s | %10s %10s %6s\n","ins z","ins l","","cyc z","cyc l",""; printf "%10d %10d %6.3f | %10d %10d %6.3f TOTAL (x0.2M)\n",t["z.i.t"],t["l.i.t"],t["z.i.t"]/t["l.i.t"],t["z.c.t"],t["l.c.t"],t["z.c.t"]/t["l.c.t"]; for(k in n){a=v["z.i.t",k];b=v["l.i.t",k];c=v["z.c.t",k];e=v["l.c.t",k]; printf "%10d %10d %6d | %10d %10d %6d %s\n",a,b,a-b,c,e,c-e,k | "sort -t\"|\" -k2 -rn -k1,1"}}' $d/z.i.t $d/l.i.t $d/z.c.t $d/l.c.t | (read a; read b; echo "$a"; echo "$b"; sort -k3 -rn) | head -${2:-25}; rm -r $d
