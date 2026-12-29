#!/bin/bash
# suites.sh : compile zeus+zllc (fast) puis torture et unit : O0 via zeus, et opt -O2 + zllc
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; cd $R
export CARGO_TARGET_DIR=target/x64
cargo build --profile fast -p zeus 2>&1 | grep -E "^error" -A6
cargo build --profile fast -p zeus-x64 --example zllc 2>&1 | grep -E "^error" -A6
unset CARGO_TARGET_DIR; export ZEUS=$R/target/x64/fast/zeus ZLLC=$R/target/x64/fast/examples/zllc; G=$T/cg.sh
timeout 900 bench/zeus-check --suite torture,unit --config zeus-O0 --jobs 2 --list > target/x64/s0.txt 2>&1 &
timeout 900 bench/zeus-check --suite torture,unit --config "zi=$G z {in} {out}" --jobs 3 --list > target/x64/s2.txt 2>&1 &
wait; echo fini; grep -v "^ *$" target/x64/s0.txt target/x64/s2.txt | cut -d: -f2- | cut -c1-200
