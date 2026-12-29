#!/bin/bash
# corpus.sh [-n N/M] : this crate on every bitcode file the bench kept (one flavour per program), with the IR verified after each step and
# the assertions on. Prints what panics. N/M: only the N-th file out of M.
cd "$(dirname "$0")/../../.."
part=0/1; [ "$1" = -n ] && part=$2
nest=target/nest/${PROFILE:-debug}/examples/nestopt
export nest
one() {
  for o in -v3 -mv; do
    timeout 60 $nest $o "$1" > /dev/null 2> $2.err || echo "$1 $o: $(grep -a 'panicked' -A2 $2.err | grep -av '^note' | tr '\n' ' ' | cut -c1-400)"
  done; rm -f $2.err
}
export -f one
mkdir -p target/nest/tmp/corpus
for d in target/bench/bc/*/; do ls -d $d*/ | head -1; done | while read d; do ls $d*.bc 2>/dev/null | grep -v '\.any\.'; done |
  awk -v n=${part%/*} -v m=${part#*/} 'NR % m == n' | awk -v n=${part%/*} '{print $0, "target/nest/tmp/corpus/" n "_" NR}' | xargs -P ${JOBS:-8} -L 1 bash -c 'one $0 $1' > target/nest/tmp/corpus/out.${part%/*}
sort target/nest/tmp/corpus/out.${part%/*} | sed 's/^\([^ ]*\) /\1\n    /' | awk '/^    /{print f; print; next}{f=$0}' | head -${LINES:-40}
echo "$(wc -l < target/nest/tmp/corpus/out.${part%/*}) failures"
