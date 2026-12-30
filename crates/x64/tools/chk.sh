#!/bin/bash
# chk.sh : le verificateur du choix des registres (-check) sur les gros .ll deja prepares (target/x64/big, opt, ir) et sur tous ceux de tests/ ; muet si tout va bien
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; { ls $W/big/*.ll $W/opt/*.ll $W/ir/*.ll 2>/dev/null; find $R/tests -name "*.ll"; } | xargs -P $JOBS -n 12 sh -c 'for f in "$@"; do nice -n 19 $ZLLC $f -keep -check -o /tmp/chk$$.o 2>&1 | grep "check:" | head -5 | sed "s|^|$(basename $f): |"; done; rm -f /tmp/chk$$.o' sh
