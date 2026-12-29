#!/bin/bash
# suites.sh : compile zeus+zllc (fast) puis torture et unit : O0 via zeus, et opt -O2 + zllc
R=/home/vitrix/.t3/scratch/2026-12-29-je-veux-que-tu-creer-ee86ee76/zeus; cd $R
export CARGO_TARGET_DIR=target/x64
cargo build --profile fast -p zeus 2>&1 | grep -E "^error" -A6
cargo build --profile fast -p zeus-x64 --example zllc 2>&1 | grep -E "^error" -A6
unset CARGO_TARGET_DIR; export ZEUS=$R/target/x64/fast/zeus ZLLC=$R/target/x64/fast/examples/zllc; W=$R/target/x64/cg.sh
timeout 900 bench/zeus-check --suite torture,unit --config zeus-O0 --jobs 5 --list > target/x64/s0.txt 2>&1 &
timeout 900 bench/zeus-check --suite torture,unit --config "zi=$W z {in} {out}" --jobs 6 --list > target/x64/s2.txt 2>&1 &
wait; echo fini; grep -v "^ *$" target/x64/s0.txt target/x64/s2.txt | cut -d: -f2- | cut -c1-200
