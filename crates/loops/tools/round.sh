#!/bin/bash
# The whole check before a delivery: small programs, whole ones, random ones, with both pass orders. About 8 minutes, 5 processes, nice 19.
# usage: crates/loops/tools/round.sh [first random seed]      results: target/loops/round/*.log (a step that fails lists its programs)
cd "$(dirname "$0")/../../.." || exit 1
CARGO_TARGET_DIR=target/loops nice -n 19 cargo build -j 4 -p zeus-loops --example loopopt || exit 1
# A copy: the sources can change meanwhile.
cp target/loops/debug/examples/loopopt target/loops/loopopt-round
export LOOPOPT=$PWD/target/loops/loopopt-round
seed=${1:-70000} d=target/loops/round t=crates/loops/tests
small="corpus/c-testsuite/tests/single-exec $t/kernels tests/ll corpus/src/gcc-torture-16.2.0 corpus/src/llvm-test-suite-23.1.7/SingleSource/UnitTests corpus/src/llvm-test-suite-23.1.7/SingleSource/Regression"
rm -rf $d; mkdir -p $d
python3 $t/check.py --passes "-canon -unroll -final" $small > $d/1-small-loops.log 2>&1
python3 $t/check.py --passes "-real" $small > $d/2-small-real.log 2>&1
python3 $t/big.py --passes "-canon -unroll -final" > $d/3-big-loops.log 2>&1
python3 $t/big.py --passes "-real" > $d/4-big-real.log 2>&1
$t/random.sh "$seed" 300 "-canon -unroll -final" > $d/5-random-loops.log 2>&1
$t/random.sh $((seed + 1000)) 300 "-real" > $d/6-random-real.log 2>&1
for f in $d/*.log; do echo "$(basename "$f"): $(grep "'ok'\|already" "$f" | tail -1)"; grep "^CRASH\|^WRONG\|^INVALID\|^SLOW" "$f" | cut -c1-200; done
