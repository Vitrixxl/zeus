#!/bin/bash
# livre.sh : tout ce qui doit etre vert avant une livraison, en parallele ; resultat dans livre.out
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R
(CARGO_TARGET_DIR=$R/target/x64 cargo build --profile fast -p zeus 2>&1 | grep -E "^error" -A6; CARGO_TARGET_DIR=$R/target/x64 cargo build --profile fast -p zeus-x64 --example zllc 2>&1 | grep -E "^error" -A6)
export ZEUS=$R/target/x64/fast/zeus ZLLC=$R/target/x64/fast/examples/zllc
(JOBS=2 timeout 600 bench/zeus-gate 2>&1 | tail -25 | sed 's/^/gate: /') &
(CARGO_TARGET_DIR=$R/target/x64 timeout 300 cargo test -p zeus-legal --test differential 2>&1 | grep -E "test |panicked|FAILED|result|fails" | sed 's/^/diff: /' | cut -c1-200) &
(JOBS=1 $T/tll.sh $(find tests -name "*.ll") | sort | grep -v "^$\|refused\|RUST_BACK\|LINK" | sed 's/^/ll: /') &
(timeout 900 bench/zeus-check --suite programs --config "zi=$T/cg.sh z {in} {out},zeus-O0" --jobs 1 --list 2>&1 | grep -v "no such\|undefined symbol: \(sin\|sqrt\|cbrt\)$" | cut -c1-170 | sed 's/^/prog: /') &
wait; echo fini
