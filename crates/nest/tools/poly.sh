#!/bin/bash
# poly.sh [-t] [-s SIZE] kernel...: PolyBench kernels through the same pipelines as run.sh. Without -t: compares the arrays each version
# prints with those of the scalar one (bit for bit, contraction off). With -t: user cycles of clang -O3, clang v3, and ours.
cd "$(dirname "$0")/../../.."
. outils/env.sh 2>/dev/null
P=corpus/src/polybench-c-4.2.1
time=; size=SMALL
while [[ $1 == -* ]]; do case $1 in -t) time=1; size=MEDIUM;; -s) size=$2; shift;; esac; shift; done
all="2mm 3mm adi atax bicg cholesky correlation covariance deriche doitgen durbin fdtd-2d floyd-warshall gemm gemver gesummv gramschmidt heat-3d jacobi-1d jacobi-2d lu ludcmp mvt nussinov seidel-2d symm syr2k syrk trisolv trmm"
list=${*:-$all}
nest=target/nest/${PROFILE:-debug}/examples/nestopt
dir=target/nest/tmp/poly.${time:+time}$size; mkdir -p $dir
flags="-O3 -fno-math-errno -D${size}_DATASET -I$P/utilities"
[ -z "$time" ] && flags="$flags -DPOLYBENCH_DUMP_ARRAYS -ffp-contract=off"
[ -n "$time" ] && flags="$flags -DPOLYBENCH_TIME"
clang $flags -Dpolybench_timer_start=old1 -Dpolybench_timer_stop=old2 -Dpolybench_timer_print=old3 -c $P/utilities/polybench.c -o $dir/bench.o
clang -O2 -c crates/nest/tools/polytimer.c -o $dir/timer.o && ld -r $dir/bench.o $dir/timer.o -o $dir/polybench.o
build() {
  k=$1; c=$(find $P -name $k.c); t=$dir/$k; rm -f $t.{ref,zeus,zeus3,zeusm,o3,native}
  clang $flags -Xclang -disable-llvm-passes -emit-llvm -c $c -o $t.bc || return
  opt "-passes=default<O2>" -vectorize-loops=false -vectorize-slp=false -interleave-loops=false -disable-loop-unrolling \
    -disable-loop-idiom-memset -disable-loop-idiom-memcpy -runtime-check-per-loop-load-elim=0 $t.bc -S -o $t.ref.ll
  if [ -n "$time" ]; then clang $flags $c $dir/polybench.o -o $t.o3 -lm & clang $flags -march=x86-64-v3 $c $dir/polybench.o -o $t.native -lm &
  else (llc -O2 -relocation-model=pic -filetype=obj $t.ref.ll -o $t.ref.o && clang $t.ref.o $dir/polybench.o -o $t.ref -lm) & fi
  for v in ${VERSIONS:-zeus zeus3}; do (
    a=; m=; [ $v = zeus3 ] && a=-v3 && m=-mcpu=x86-64-v3; [ $v = zeusm ] && a=-mv
    $nest $a -v $t.ref.ll $t.$v.ll 2> $t.$v.log || { echo "$k $v: $(grep -a panicked -A1 $t.$v.log | tr '\n' ' ')"; exit; }
    opt "-passes=instcombine<no-verify-fixpoint>,early-cse,loop-mssa(licm),simplifycfg" $m $t.$v.ll -S -o $t.$v.opt.ll &&
    llc -O2 -relocation-model=pic $m -filetype=obj $t.$v.opt.ll -o $t.$v.o && clang $t.$v.o $dir/polybench.o -o $t.$v -lm ) &
  done; wait
}
export -f build; export dir P nest flags time VERSIONS
printf '%s\n' $list | xargs -P 6 -I{} bash -c 'build {}'
if [ -z "$time" ]; then
  try() { t=$dir/$1; timeout 60 $t.ref 2> $t.ref.out; for v in ${VERSIONS:-zeus zeus3}; do timeout 60 $t.$v 2> $t.$v.out; cmp -s $t.ref.out $t.$v.out && echo "$1 $v ok" || echo "$1 $v DIFFERENT"; done; }
  export -f try
  printf '%s\n' $list | xargs -P 6 -I{} bash -c 'try {}' > $dir/results
  grep -c ok $dir/results; grep DIFF $dir/results | sort
else
  cyc() { for i in ${RUNS:-1 2 3}; do taskset -c ${CORE:-6} "$@"; done | sort -n | head -1; }
  for k in $list; do t=$dir/$k; echo "$k $(for v in o3 native ${VERSIONS:-zeus zeus3}; do cyc $t.$v; done | tr '\n' ' ')"; done |
  awk 'BEGIN{printf "%-15s %9s %9s %9s %9s %8s %8s\n","Mcycles","o3","v3","zeus","zeus3","o3/zeus","v3/zeus3"}
    {printf "%-15s %9.1f %9.1f %9.1f %9.1f %8.2f %8.2f\n",$1,$2/1e6,$3/1e6,$4/1e6,$5/1e6,$2/$4,$3/$5;x+=log($2/$4);y+=log($3/$5);n++}
    END{printf "geometric mean %38s %8.2f %8.2f\n","",exp(x/n),exp(y/n)}'
fi
