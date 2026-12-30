#!/bin/bash
# cmp.sh programme... : instructions et cycles de $ZBASE (ancien zllc), $ZLLC (nouveau) et llc -O2 sur la meme IR ; JOBS programmes a la fois,
# un coeur rapide chacun. ALL=1 : tout le corpus. Moyennes geometriques a la fin. Les cycles ne valent que sur une machine calme.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; export G=$T/cg.sh ZBASE
# ZEUSA et ZEUSB (deux compilateurs complets) : ceux-la, contre clang -O3, a la place des trois autres.
if [ -n "$ZEUSB" ]; then export C1="za=${ZEUSA:?} -O3 -c {in} -o {out}" C2="zb=$ZEUSB -O3 -c {in} -o {out}" C3="${C3:-O3}"
else export C1="zb=$G zb {in} {out}" C2="z=$G z {in} {out}" C3="llc2=$G llc {in} {out}"; fi
one(){ p=$1; n=0; runs=()
for c in "$C1" "$C2" "$C3"; do
cmd=$(bench/zeus-bench --only $p --config "$c" --build $([ "${c:0:1}" = z ] && echo --fresh) 2>/dev/null | head -1 | cut -f3); [ -n "$cmd" ] || { echo "$p: refus ${c%%=*}"; return; }; runs+=("$cmd"); done
# Rien n'a change : rien a mesurer.
x0=${runs[0]#* && }; x1=${runs[1]#* && }; cmp -s ${x0%% *} ${x1%% *} && { echo "$p ="; return; }
# Le meme verrou que zeus-bench : personne d'autre ne mesure sur ce coeur.
while :; do for core in 2 3 4 5 6 7; do exec 9>>/tmp/zeus-core-$core; flock -n 9 && break 2; done; sleep 0.2; done
echo "$p $(for i in $(seq ${ROUNDS:-4}); do for v in 0 1 2; do echo "$v $(eval "${runs[$v]%% && *}"; eval "setarch -R taskset -c $core perf stat -x, -e cpu_core/instructions/u,cpu_core/cycles/u,cpu_core/branch-misses/u ${runs[$v]#* && }" 2>&1 >/dev/null </dev/null 9>&- | grep cpu_core | cut -d, -f1 | tr '\n' ' ')"; done; done | sort -k1,1n -k3,3n | awk 'BEGIN{l=-1} $1!=l{printf "%s %s %s ",$2,$3,$4; l=$1}')"; exec 9>&-; }
export -f one; { [ -n "$ALL" ] && sed -n 's/^\[\([^]]*\)\].*/\1/p' corpus/programs.txt || printf '%s\n' "$@"; } | xargs -P $JOBS -L1 bash -c 'one $0' | sort | awk '$2=="="{same++; next} NF!=10{print;next} {printf "%-24s ins/llc %.3f -> %.3f  cyc/llc %.3f -> %.3f  new/old ins %.3f cyc %.3f  (%.0fM cyc)  misses %.2f -> %.2f (%.2f) M\n",$1,$2/$8,$5/$8,$3/$9,$6/$9,$5/$2,$6/$3,$9/1e6,$4/1e6,$7/1e6,$10/1e6; n++; a+=log($2/$8); b+=log($5/$8); c+=log($3/$9); d+=log($6/$9)} END{if(same)print same " programmes identiques"; if(n)printf "%d programmes : ins %.3f -> %.3f  cyc %.3f -> %.3f\n",n,exp(a/n),exp(b/n),exp(c/n),exp(d/n)}'
