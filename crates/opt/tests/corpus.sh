#!/bin/bash
# our passes alone, IR checked after each one, over the bitcode of target/bench/bc. usage: corpus.sh PART PARTS [MAX_KB]
cd "$(dirname "$0")/../../.."
find target/bench/bc -name "*.bc" -size -${3:-1500}k | sort | awk -v a=$1 -v n=$2 'NR%n==a' > target/opt/corpus.$1
xargs -a target/opt/corpus.$1 -P 12 -I{} bash -c 'timeout 100 ./target/opt/debug/examples/opt {} /dev/null >/dev/null 2>target/opt/corpus.err.$$ || echo "{}: $(grep -v "^$" target/opt/corpus.err.$$ | head -2 | tr "\n" " " | cut -c1-260)"; rm -f target/opt/corpus.err.$$'
