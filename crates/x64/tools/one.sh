#!/bin/bash
# compile tous les .ll du dossier courant avec zllc, liste les refus
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"
ls ${1:-}*.ll | xargs -P $JOBS -I{} sh -c 'b=$(basename {} .ll); timeout 100 $ZLLC {} -keep -o $b.o > $b.log 2>&1 || echo "$b: CRASH"; [ -s $b.log ] && sed "s/^/$b: /" $b.log | cut -c1-200 | head -12'
true
