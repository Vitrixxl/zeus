#!/bin/bash
# livre.sh : tout ce qui doit etre vert avant une livraison, en parallele ; resultat dans livre.out
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R; . outils/env.sh
(CARGO_TARGET_DIR=$R/target/x64 cargo build --profile fast -p zeus 2>&1 | grep -E "^error" -A6; CARGO_TARGET_DIR=$R/target/x64 cargo build --profile fast -p zeus-x64 --example zllc 2>&1 | grep -E "^error" -A6)
export ZEUS=$R/target/x64/fast/zeus ZLLC=$R/target/x64/fast/examples/zllc
(timeout 300 bench/zeus-gate 2>&1 | tail -25 | sed 's/^/gate: /') &
(CARGO_TARGET_DIR=$R/target/x64 timeout 300 cargo test -p zeus-legal --test differential 2>&1 | grep -E "test |panicked|FAILED|result|fails" | sed 's/^/diff: /' | cut -c1-200) &
(target/x64/tll.sh $(find tests -name "*.ll") | sort | grep -v "^$\|refused\|RUST_BACK\|LINK" | sed 's/^/ll: /') &
(timeout 300 bench/zeus-check --suite programs --config "zi=$R/target/x64/cg.sh z {in} {out},zeus-O0" --jobs 6 --list 2>&1 | grep -v "no such\|undefined symbol: \(sin\|sqrt\|cbrt\)$" | cut -c1-170 | sed 's/^/prog: /') &
wait; echo fini
