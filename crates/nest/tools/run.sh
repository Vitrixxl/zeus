#!/bin/bash
# run.sh kernels.c [nestopt options]: builds the file six ways in target/nest/tmp/<name>, all at the same time.
# zeusm: baseline, with second versions of the hot loops.
# ref: scalar passes of LLVM only. o3, native: clang. zeus, zeus3: scalar passes, this crate, then llc; baseline and x86-64-v3.
cd "$(dirname "$0")/../../.."
. outils/env.sh
c=$1; shift
t=target/nest/tmp/$(basename "$c" .c)${TAG}; mkdir -p "$t"; rm -f "$t"/{ref,o3,native,zeus,zeus3,zeusm}
nest=target/nest/${PROFILE:-debug}/examples/nestopt
flags="-fno-math-errno $CFLAGS"
clang -O3 $flags "$c" -o "$t/o3" -lm &
clang -O3 $flags -march=x86-64-v3 "$c" -o "$t/native" -lm &
clang -O2 $flags -Xclang -disable-llvm-passes -emit-llvm -c "$c" -o "$t/raw.bc" || exit 1
opt "-passes=default<O2>" -vectorize-loops=false -vectorize-slp=false -interleave-loops=false ${UNROLL:--disable-loop-unrolling} \
  -disable-loop-idiom-memset -disable-loop-idiom-memcpy -runtime-check-per-loop-load-elim=0 "$t/raw.bc" -S -o "$t/ref.ll" || exit 1
# Until the reader takes flags in this order (tests/ll/uitofp_fast_nneg.ll).
sed -i "s/uitofp contract nneg/uitofp contract/" "$t/ref.ll"
(llc -O2 -relocation-model=pic -filetype=obj "$t/ref.ll" -o "$t/ref.o" && clang "$t/ref.o" -o "$t/ref" -lm) &
one() {
  v=$1; a=; m=; [ $v = zeus3 ] && a=-v3 && m=-mcpu=x86-64-v3; [ $v = zeusm ] && a=-mv
  $nest $a "${@:2}" "$t/ref.ll" "$t/$v.ll" 2> "$t/$v.log" || { tail -5 "$t/$v.log"; return 1; }
  opt "-passes=instcombine<no-verify-fixpoint>,early-cse,loop-mssa(licm),simplifycfg" $m "$t/$v.ll" -S -o "$t/$v.opt.ll" &&
  llc -O2 -relocation-model=pic $m -filetype=obj "$t/$v.opt.ll" -o "$t/$v.o" && clang "$t/$v.o" -o "$t/$v" -lm
}
one zeus "$@" & one zeus3 "$@" & one zeusm "$@" &
wait
[ -x "$t/ref" ] && [ -x "$t/zeus" ] && [ -x "$t/zeus3" ] && [ -x "$t/zeusm" ]
