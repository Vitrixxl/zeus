#!/bin/bash
# run.sh kernels.c [nestopt options]: builds the file in target/nest/tmp/<name>, four versions at a time.
# o3, native: clang -O3, and for x86-64-v3. ref: Zeus's pipeline without this crate, then llc. zeus, zeus3, zeusm: with this crate, for the
# baseline, for x86-64-v3, and for the baseline with second versions of the hot loops.
cd "$(dirname "$0")/../../.."
. outils/env.sh 2>/dev/null
c=$1; [ -e "$c" ] || c=crates/nest/tools/$c; shift
t=target/nest/tmp/$(basename "$c" .c)${TAG}; mkdir -p "$t"; rm -f "$t"/{ref,o3,native,zeus,zeus3,zeusm,real,real3}
nest=target/nest/${PROFILE:-debug}/examples/nestopt
flags="-fno-math-errno $CFLAGS"
[ -z "$TAG" ] && { clang -O3 $flags "$c" -o "$t/o3" -lm & clang -O3 $flags -march=x86-64-v3 "$c" -o "$t/native" -lm & }
clang -O2 $flags -Xclang -disable-llvm-passes -emit-llvm -c "$c" -o "$t/raw.bc" || exit 1
wait
one() {
  v=$1; a=; m=; case $v in zeus3) a=-v3 m=-mcpu=x86-64-v3;; zeusm) a=-mv;; ref) a=-none;; esac
  $nest $a "${@:2}" "$t/raw.bc" "$t/$v.ll" 2> "$t/$v.log" || { tail -5 "$t/$v.log"; return 1; }
  llc -O2 -relocation-model=pic $m -filetype=obj "$t/$v.ll" -o "$t/$v.o" && clang "$t/$v.o" -o "$t/$v" -lm
}
# The whole of Zeus, code generator included: real, real3.
full() { ${ZEUS:-target/nest/fast/zeus} -O3 $2 "$t/raw.bc" -o "$t/$1.o" && clang "$t/$1.o" -o "$t/$1" -lm; }
[ -n "$REAL" ] && { full real & full real3 -march=x86-64-v3 & wait; }
for v in ref zeus zeus3 zeusm; do one $v "$@" & done
wait
[ -x "$t/ref" ] && [ -x "$t/zeus" ] && [ -x "$t/zeus3" ] && [ -x "$t/zeusm" ]
