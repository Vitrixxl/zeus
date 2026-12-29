#!/bin/bash
# check.sh kernels.c [nestopt options]: run.sh, then compares the hashes of every version with those of the scalar one.
cd "$(dirname "$0")/../../.."
CARGO_TARGET_DIR=target/nest cargo build -q -p zeus-nest --example nestopt 2>&1 | grep -E "^error" -A9 && exit 1
export CFLAGS="$CFLAGS -ffp-contract=off -DCHECK" TAG=.check
crates/nest/tools/run.sh "$@" || exit 1
t=target/nest/tmp/$(basename "$1" .c).check
for v in ref zeus zeus3 zeusm; do ("$t/$v" > "$t/$v.out" || echo "$v: crashed") & done; wait
for v in zeus zeus3 zeusm; do diff "$t/ref.out" "$t/$v.out" > "$t/$v.diff" && echo "$v: same results" || { echo "$v:"; grep '^>' "$t/$v.diff" | awk '{print $2}' | tr '\n' ' '; echo; }; done
