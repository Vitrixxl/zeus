#!/bin/bash
# OLD=... NEW=... pair.sh [-j JOBS] [-r ROUNDS] PATTERNS: OLD against NEW, run in turns on one core, best of ROUNDS each: for a loaded machine. Speed of NEW, over 1 is faster.
cd "$(dirname "$0")/../../.."; . outils/env.sh; jobs=3 rounds=4
while [[ $1 == -* ]]; do case $1 in -j) jobs=$2; shift;; -r) rounds=$2; shift;; esac; shift; done
[ -x "$OLD" ] && [ -x "$NEW" ] || { echo "OLD and NEW: two zeus binaries, absolute paths" >&2; exit 2; }; d=$(mktemp -d /tmp/pair.XXXXXX); trap 'rm -rf $d' EXIT
ZEUS=$NEW taskset -c 14-18 nice -n 19 bench/zeus-bench --only "$1" --config "old=$OLD -O3 -c {in} -o {out},zeus" --build 2>/dev/null > $d/list
one() { p=$1 core=$((2 + 2 * SLOT)); mapfile -t c < <(awk -F'\t' -v p="$p" '$1==p{print $3}' $d/list); [ ${#c[@]} = 2 ] || return
  e=($(for x in "${c[@]}"; do echo "$x" | sed 's/.*&& //' | cut -d' ' -f1; done)); # (To files: objcopy opens /dev/stdout again to write, and would wait for ever on a pipe that nobody reads.)
  for z in 0 1; do objcopy -O binary -j .text ${e[z]} $d/$SLOT.$z; done; cmp -s $d/$SLOT.0 $d/$SLOT.1 && return
  b=(0 0); for ((r=0;r<rounds;r++)); do for z in 0 1; do eval "${c[z]%% && *}"; n=$(eval "timeout 30 taskset -c $core perf stat -x, -o /dev/stderr -e cpu_core/cycles/u -- ${c[z]#* && }" 2>&1 >/dev/null </dev/null | awk -F, '/cycles/{print $1}'); [ -n "$n" ] && { [ ${b[z]} = 0 ] || [ $n -lt ${b[z]} ]; } && b[z]=$n; done; done
  awk -v p=$p -v a=${b[0]} -v b=${b[1]} 'BEGIN{if(a*b) printf "%-28s %8.1fM %8.1fM  %.3f\n",p,a/1e6,b/1e6,a/b}'; }
export -f one; export d rounds; cut -f1 $d/list | sort -u | xargs -P $jobs --process-slot-var=SLOT -I{} bash -c 'one {}' > $d/out; sort -k4 -n $d/out
awk '{s+=log($4);n++} END{printf "%d programs changed, geometric mean %.3f\n", n, exp(s/n)}' $d/out
