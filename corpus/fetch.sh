#!/bin/bash
# Downloads the pinned sources of the corpus into corpus/src/ (nothing to do for what is already there).
# usage: corpus/fetch.sh [name...]
set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$here/src"
tmp="$here/../target/bench/dl"; mkdir -p "$tmp"; tmp="$(cd "$tmp" && pwd)"
want=("$@")

# get <name> <url> <commit> [path...]   paths = sparse checkout, everything when absent
get() {
  local name=$1 url=$2 rev=$3; shift 3
  if [ ${#want[@]} -gt 0 ] && [[ " ${want[*]} " != *" $name "* ]]; then return; fi
  [ -e "$here/src/$name" ] && return
  local d="$tmp/$name"; rm -rf "$d"; mkdir -p "$d"
  (
    cd "$d" && git init -q . && git remote add origin "$url" &&
    if [ $# -gt 0 ]; then git sparse-checkout set --no-cone "$@"; fi &&
    git fetch -q --depth 1 --filter=blob:none origin "$rev" && git checkout -q FETCH_HEAD &&
    [ "$(git rev-parse FETCH_HEAD)" = "$rev" ] && rm -rf .git
  ) && mv "$d" "$here/src/$name" && echo "ok    $name" || echo "FAILED $name" >&2
} # one download per source, all at once

T=https://github.com
get c-testsuite        $T/c-testsuite/c-testsuite             5c7275656d751de0e68b2d340a95b5681858ed07 /tests/single-exec /LICENSE &
get polybench-c-4.2.1  $T/MatthiasJReisinger/PolyBenchC-4.2.1 3e872547cef7e5c9909422ef1e6af03cf4e56072 &
get gcc-torture-16.2.0 $T/gcc-mirror/gcc                      1831ac03fd08e3400c16b29f21762e6b326a618d /gcc/testsuite/gcc.c-torture/execute /COPYING3 &
get llvm-test-suite-23.1.7 $T/llvm/llvm-test-suite            2cf3a654a4c8a884a3c636f696cfd10d36d78b45 \
  /LICENSE.TXT /SingleSource/Benchmarks /SingleSource/Regression/C /SingleSource/Regression/C++ /SingleSource/UnitTests \
  /MultiSource/Benchmarks/{Olden,Ptrdist,MiBench,FreeBench,McCat,Prolangs-C,Prolangs-C++,VersaBench,Trimaran,TSVC,SciMark2-C} \
  /MultiSource/Benchmarks/{Bullet,DOE-ProxyApps-C,DOE-ProxyApps-C++,ASC_Sequoia,nbench,sim,mafft,tramp3d-v4,llubenchmark,Fhourstones,BitBench,mediabench} &
get mimalloc-bench     $T/daanx/mimalloc-bench                897d04bb3e384c105e97216b298b0ba0e4a64c9e /bench/cfrac /bench/espresso /bench/larson /bench/glibc-bench /bench/barnes /LICENSE &
get yyjson-0.9.0       $T/ibireme/yyjson                      a01d1a72c0424fdecf73d5ba3270c08de74d1fec /src /LICENSE &
get lz4-1.10.0         $T/lz4/lz4                             ebb370ca83af193212df4dcbadcc5d87bc0de2f0 /lib /LICENSE &
get quickjs-ng-0.19.0  $T/quickjs-ng/quickjs                  1be9d97be830a174ac53ff64fa3d819d264c62df '/*.c' '/*.h' /LICENSE /tests/microbench.js /gen &
get stb                $T/nothings/stb                        21866938dc8288aec83f31bb02e655a0d3847cd7 '/*.h' '/*.c' /LICENSE &
get lodepng            $T/lvandeve/lodepng                    fd467c099360e7f35e9be8a5d5041d91f7d2f905 '/lodepng.*' /LICENSE &
get md4c-0.5.3         $T/mity/md4c                           093c3f45ce44bd6661849982b1dd7f0e7f385621 /src /test /LICENSE.md &
get monocypher-4.0.3   $T/LoupVaillant/Monocypher             ab2b16dd619ad5f6979a4fbe69cfa324a6fcc35f /src /LICENCE.md &
get box2d-3.2.0        $T/erincatto/box2d                     178495ba35695aefe9c321e569d2277f06db3b90 /src /include /shared /benchmark /LICENSE &
get pdqsort            $T/orlp/pdqsort                        b1ef26a55cdb60d236a5cb199c4234c704f46726 &
get tinyxml2-11.0.0    $T/leethomason/tinyxml2                9148bdf719e997d1f474be6bcc7943881046dba1 '/tinyxml2.*' /LICENSE.txt &
get json-3.12.0        $T/nlohmann/json                       65ee68451d8eb2b5f3a30b410476ab83deb3289b /single_include /LICENSE.MIT &
get unordered_dense-4.9.2 $T/martinus/unordered_dense         a7219d4453e4d46b26e8e2a375429f581a9ef461 /include /LICENSE &
get wasm3-0.5.0        $T/wasm3/wasm3                         6b8bcb1e07bf26ebef09a7211b0a37a446eafd52 /source /test/wasi/coremark /LICENSE &
get blake3-1.8.9       $T/BLAKE3-team/BLAKE3                  3d2992d47ca48a023da9f20dd458d1dadc3ab895 '/c/*.c' '/c/*.h' '/LICENSE*' &
get xxhash-0.8.4       $T/Cyan4973/xxHash                     c87183a77d67f7d37e3d2d1b7eaac5e7c695e4f0 '/*.c' '/*.h' /LICENSE &
get brotli-1.2.1       $T/google/brotli                       db24a98aed38a16de78cc05ca15cdd8dc2a0d92d /c/common /c/dec /c/enc /c/include /LICENSE &
get eigen-3.4.0        https://gitlab.com/libeigen/eigen.git         3147391d946bb4b6c68edd901f2add6ac1f31f8c /Eigen '/COPYING*' &
get lulesh             $T/LLNL/LULESH                         3e01c40b3281aadb7f996525cdd4a3354f6d3801 &
get coremark-1.01      $T/eembc/coremark                      cfa9ab377835911f23d9b0831c7be302ed1f58de &
get are-we-fast-yet    $T/smarr/are-we-fast-yet               18be3568b637d26f84fb6b2d2aa108436cd7cfb9 /benchmarks/Lua /benchmarks/JavaScript /benchmarks/C++ /LICENSE.md &
get llama2.c           $T/karpathy/llama2.c                   350e04fe35433e6d2941dce5a1f53308f87058eb /run.c /runq.c /LICENSE &
get sqlite-test-3.50.4 $T/sqlite/sqlite                       8ed5e7365e6f12f427910188bbf6b254daad2ef6 /test/speedtest1.c /LICENSE.md &
wait

# Weights of a tiny language model for llama2.c.
model() {
  local f="$here/data/$1"
  [ -e "$f" ] || curl -sSfL -o "$f" "https://huggingface.co/karpathy/tinyllamas/resolve/main/stories260K/$1"
  echo "$2  $f" | sha256sum -c --quiet || { rm -f "$f"; echo "FAILED $1" >&2; }
}
model stories260K.bin b0a507e7ad0f626624f17112325e66691f9076d622e1d3274d103d00299f2696
model tok512.bin 037cb335abb25d1fa9e8ecae30ed2a3a8ace9302862ebcdc05d51a6bbb10c312

# Release archives, unpacked next to src/.
archive() { # <folder> <url> <sha256>
  [ -e "$here/$1" ] && return
  local f="$tmp/${2##*/}"
  if curl -sSfL -o "$f" "$2" && echo "$3  $f" | sha256sum -c --quiet; then
    case $f in *.zip) python3 -m zipfile -e "$f" "$here" ;; *) tar -C "$here" -xzf "$f" ;; esac && echo "ok    $1"
  else
    echo "FAILED $1" >&2
  fi
}
archive sqlite-amalgamation-3500400 https://sqlite.org/2025/sqlite-amalgamation-3500400.zip 1d3049dd0f830a025a53105fc79fd2ab9431aea99e137809d064d8ee8356b032 &
archive lua-5.4.8 https://www.lua.org/ftp/lua-5.4.8.tar.gz 4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae &
archive zlib-1.3.1 https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz 9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23 &
archive zstd-1.5.7 https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3 &
wait
