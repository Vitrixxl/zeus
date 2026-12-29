#!/bin/bash
# net cost of Phase::Main on SQLite, per run: M instructions and M cycles
cd "$(dirname "$0")/../../.."
export PATH=$PWD/outils/llvm/usr/bin:/usr/bin LD_LIBRARY_PATH=$PWD/outils/llvm/usr/lib
E=./target/opt/fast/examples/opt; B=${1:-corpus/bc/sqlite3.pre.bc}
m() { taskset -c ${CPU:-3} perf stat -x, -e cpu_core/instructions/u,cpu_core/cycles/u "$@" 2>&1 | awk -F, '/cpu_core/{print $1}' | tr '\n' ' '; }
a=$(m $E -r $B); z=$(m $E -r -z $B)
echo "$a $z" | awk '{printf "passes: %.0f M instructions, %.0f M cycles per run\n", ($1-$3)/3e6, ($2-$4)/3e6}'
