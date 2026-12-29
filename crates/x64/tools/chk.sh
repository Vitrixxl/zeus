#!/bin/bash
# chk.sh : le verificateur du choix des registres (-check) sur tous les gros .ll deja prepares (target/x64/big, target/x64/opt) ; muet si tout va bien
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; ls $W/big/*.ll $W/opt/*.ll | xargs -P $JOBS -I{} sh -c 'nice -n 19 $ZLLC {} -keep -check -o $(mktemp -u /tmp/chkXXXXXX).o 2>&1 | grep "check:" | head -5 | sed "s|^|$(basename {}): |"'; rm -f /tmp/chk??????.o
