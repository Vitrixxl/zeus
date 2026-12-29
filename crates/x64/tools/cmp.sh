#!/bin/bash
# cmp.sh programme... : instructions et cycles de $ZBASE (ancien zllc), $ZLLC (nouveau) et llc -O2 sur la meme IR ; JOBS programmes a la fois,
# un coeur rapide chacun. Moyennes geometriques a la fin. Les cycles ne valent que sur une machine calme.
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; export G=$T/cg.sh ZBASE
# ZEUSA et ZEUSB (deux compilateurs complets) : ceux-la, contre clang -O3, a la place des trois autres.
if [ -n "$ZEUSB" ]; then export C1="za=${ZEUSA:?} -O3 -c {in} -o {out}" C2="zb=$ZEUSB -O3 -c {in} -o {out}" C3="${C3:-O3}"
else export C1="zb=$G zb {in} {out}" C2="z=$G z {in} {out}" C3="llc2=$G llc {in} {out}"; fi
one(){ p=$1; n=0; runs=()
for c in "$C1" "$C2" "$C3"; do
cmd=$(bench/zeus-bench --only $p --config "$c" --build $([ "${c:0:1}" = z ] && echo --fresh) 2>/dev/null | head -1 | cut -f3); [ -n "$cmd" ] || { echo "$p: refus ${c%%=*}"; return; }; runs+=("$cmd"); done
# Le meme verrou que zeus-bench : personne d'autre ne mesure sur ce coeur.
while :; do for core in 2 3 4 5 6 7; do exec 9>>/tmp/zeus-core-$core; flock -n 9 && break 2; done; sleep 0.2; done
echo "$p $(for i in $(seq ${ROUNDS:-4}); do for v in 0 1 2; do echo "$v $(eval "${runs[$v]%% && *}"; eval "setarch -R taskset -c $core perf stat -x, -e cpu_core/instructions/u,cpu_core/cycles/u ${runs[$v]#* && }" 2>&1 >/dev/null </dev/null 9>&- | grep cpu_core | cut -d, -f1 | tr '\n' ' ')"; done; done | sort -k1,1n -k3,3n | awk 'BEGIN{l=-1} $1!=l{printf "%s %s ",$2,$3; l=$1}')"; exec 9>&-; }
export -f one; printf '%s\n' "$@" | xargs -P $JOBS -L1 bash -c 'one $0' | sort | awk 'NF!=7{print;next} {printf "%-24s ins/llc %.3f -> %.3f  cyc/llc %.3f -> %.3f  new/old ins %.3f cyc %.3f  (%.0fM cyc)\n",$1,$2/$6,$4/$6,$3/$7,$5/$7,$4/$2,$5/$3,$7/1e6; n++; a+=log($2/$6); b+=log($4/$6); c+=log($3/$7); d+=log($5/$7)} END{if(n)printf "%d programmes : ins %.3f -> %.3f  cyc %.3f -> %.3f\n",n,exp(a/n),exp(b/n),exp(c/n),exp(d/n)}'
