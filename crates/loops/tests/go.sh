#!/bin/bash
# Builds, then checks the loop passes on the usual programs, all suites at once. usage: go.sh [passes]
cd "$(dirname "$0")/../../.." || exit 1
export CARGO_TARGET_DIR=target/loops
cargo build -p zeus-loops --example loopopt 2>&1 | grep -E "^error" -A9 && exit 1
export LOOPOPT="$PWD/target/loops/debug/examples/loopopt"
p="${1:--canon -unroll -final}"
python3 crates/loops/tests/check.py --jobs 14 --passes "$p" corpus/c-testsuite/tests/single-exec crates/loops/tests/kernels tests/ll \
  corpus/src/gcc-torture-16.2.0 corpus/src/llvm-test-suite-23.1.7/SingleSource/{UnitTests,Regression} 2>&1 | cut -c1-900
