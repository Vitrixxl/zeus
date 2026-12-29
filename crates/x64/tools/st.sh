#!/bin/bash
# st.sh programme... : perf stat (min de 5) z contre l
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R; G=$T/cg.sh
for p in "$@"; do for c in "z=$G z {in} {out}" "llc2=$G llc {in} {out}"; do cmd=$(bench/zeus-bench --only $p --config "$c" --build $( [ "${c:0:1}" = z ] && echo --fresh) 2>/dev/null | head -1 | cut -f3); eval "${cmd%% && *}" && for i in 1 2 3 4 5; do eval "taskset -c ${CORE:-3} perf stat -x, -e cpu_core/instructions/u,cpu_core/cycles/u ${cmd#* && }" 2>&1 >/dev/null | grep cpu_core | cut -d, -f1 | tr '\n' ' '; echo; done | sort -k2 -n | head -1; cd $R; done | tr '\n' ' ' | awk -v p=$p '{printf "%-28s ins %.3f  cyc %.3f   (%.0fM ins, %.0fM cyc)\n",p,$1/$3,$2/$4,$3/1e6,$4/1e6}'; done
