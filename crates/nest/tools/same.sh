#!/bin/bash
# same.sh OLD NEW: two builds of `nestopt` on the programs of the bench: which ones change, and by how much. To show that a change made for
# compile time loses no vectorization. The input is the IR just before this crate, made once by OLD (target/nest/tmp/in, to delete to start
# again): the other crates may move meanwhile. Needs the bitcode of the bench: `taskset -c 8-11 bench/zeus-bench --bitcode --only int,float,vec,cpp`.
cd "$(dirname "$0")/../../.."
[ -x "$1" ] && [ -x "$2" ] || { echo "usage: same.sh OLD NEW (two copies of nestopt)" >&2; exit 2; }
OLD=$(realpath "$1") NEW=$(realpath "$2") t=target/nest/tmp; export OLD NEW t
mkdir -p $t/in $t/same
name() { echo "$1" | sed 's|target/bench/bc/||; s|/[0-9a-f]\{16\}/|__|; s|\.bc$||'; }
freeze() { local o; o=$t/in/$(name "$1").ll; [ -e "$o" ] || "$OLD" -before "$1" "$o" 2>/dev/null; }
one() {
  local n v o; n=$(basename "$1" .ll)
  for v in -mv -v3; do
    for o in OLD NEW; do timeout 60 "${!o}" -alone $v "$1" "$t/same/$n$v.$o" 2>/dev/null || echo "$n $v $o: crashed"; done
    cmp -s "$t/same/$n$v.OLD" "$t/same/$n$v.NEW" || printf "%-50s lines %6d -> %6d   with vectors %6d -> %6d\n" "$n$v" $(cat "$t/same/$n$v.OLD" | wc -l) \
      $(cat "$t/same/$n$v.NEW" | wc -l) $(grep -c '<[0-9]* x' "$t/same/$n$v.OLD") $(grep -c '<[0-9]* x' "$t/same/$n$v.NEW")
    rm -f "$t/same/$n$v".{OLD,NEW}
  done
}
export -f name freeze one
ls target/bench/bc/*/*/*.bc | grep -v "poly_sum\|-polybench.bc\|/tuned" | nice -n 19 xargs -P ${JOBS:-5} -I{} bash -c 'freeze {}'
ls $t/in/*.ll | nice -n 19 xargs -P ${JOBS:-5} -I{} bash -c 'one {}' | sort > $t/same/out
cat $t/same/out; echo "$(wc -l < $t/same/out) of $((2 * $(ls $t/in/*.ll | wc -l))) differ"
