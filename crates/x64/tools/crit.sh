#!/bin/bash
# crit.sh SKIP_MS N PROGRAM ARGS... : critical path of N instructions of PROGRAM after SKIP_MS (PIE or not). For losses that counters call "bound on loads" or "1 port used"
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; D=$(mktemp -d); trap 'rm -r "$D"' EXIT; H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); gcc -O2 -w "$H/step.c" -o "$D/step" || exit 1
ms=$1 n=$2 exe=$(realpath "$3"); shift 3; setarch -R "$D/step" "$D/t" "$ms" "$n" "$exe" "$@" || exit 1
objdump -d --no-show-raw-insn -M intel "$exe" > "$D/s"; python3 "$H/crit.py" "$D/t" "$D/s" "$exe" "${TOP:-30}"
