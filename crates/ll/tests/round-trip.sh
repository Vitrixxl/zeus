#!/bin/bash
# Round trip of real programs: source -> .ll (three ways) -> our reader, verifier, printer -> clang -O1 -> run, and compare
# with the same .ll compiled directly.
#   round-trip.sh [-j jobs] files...        one line per problem, then a count
cd "$(dirname "$0")/../../.." || exit 1
root=$PWD
. outils/env.sh
export LL=${LL:-$root/target/ll/fast/examples/ll} OUT=${OUT:-$root/target/ll/rt} FLAGS=${FLAGS:-}
jobs=8
[ "$1" = -j ] && { jobs=$2; shift 2; }
mkdir -p "$OUT"

one() {
    src=$1 cc=clang
    case $src in *.cpp | *.cc | *.C) cc=clang++ ;; esac
    base=$OUT/$(echo "$src" | tr '/ ' '__')
    for mode in O0 pre O3; do
        case $mode in
            O0) opt="-O0" ;;
            pre) opt="-O2 -Xclang -disable-llvm-passes" ;;
            O3) opt="-O3 -march=${MARCH:-x86-64-v3}" ;;
        esac
        d=$base.$mode
        if [ "${src##*.}" = rs ]; then
            case $mode in O0) opt="-C opt-level=0" ;; pre) opt="-C opt-level=3 -C no-prepopulate-passes" ;; O3) opt="-C opt-level=3" ;; esac
            rustc --edition 2024 $opt -C codegen-units=1 --emit=llvm-ir -o "$d.ll" "$src" 2>/dev/null || { echo "skip $mode $src"; continue; }
        else
            $cc $opt -w $FLAGS -S -emit-llvm -o "$d.ll" "$src" 2>/dev/null || { echo "skip $mode $src"; continue; }
        fi
        if ! "$LL" "$d.ll" "$d.out.ll" 2>"$d.err"; then
            echo "READ $mode $src: $(tail -1 "$d.err" | sed 's/.*\.ll: //' | cut -c1-200)"
            continue
        fi
        if [ -n "$NORUN" ]; then
            llvm-as "$d.out.ll" -o /dev/null 2>"$d.err" || echo "LLVM $mode $src: $(grep -m1 error "$d.err" | cut -c1-300)"
        else
            $cc -O1 -w -fuse-ld=mold -o "$d.ref" "$d.ll" -lm 2>"$d.err" || { echo "skip $mode $src (link)"; rm -f "$d".*; continue; }
            if ! $cc -O1 -w -fuse-ld=mold -o "$d.new" "$d.out.ll" -lm 2>"$d.err"; then
                echo "LLVM $mode $src: $(grep -m1 error "$d.err" | cut -c1-300)"
                continue
            fi
            (cd "$OUT" && ulimit -c 0 && timeout 8 "$d.ref" </dev/null >"$d.ref.txt" 2>&1; echo "status $?" >>"$d.ref.txt") 2>/dev/null
            (cd "$OUT" && ulimit -c 0 && timeout 8 "$d.new" </dev/null >"$d.new.txt" 2>&1; echo "status $?" >>"$d.new.txt") 2>/dev/null
            if grep -q "^status 124" "$d.ref.txt"; then
                echo "skip $mode $src (slow)"
                rm -f "$d".*
                continue
            fi
            if ! cmp -s "$d.ref.txt" "$d.new.txt"; then
                grep -q "^status 124" "$d.new.txt" && { echo "SLOW $mode $src"; continue; }
                echo "DIFF $mode $src"
                continue
            fi
        fi
        echo "ok $mode $src"
        rm -f "$d".*
    done
}
export -f one
printf '%s\n' "$@" | xargs -P "$jobs" -d '\n' -I{} bash -c 'one "$1"' _ {} >"$OUT/log.txt"
grep -v '^ok\|^skip' "$OUT/log.txt" | sort
echo "$(grep -c ^ok "$OUT/log.txt") ok, $(grep -c ^skip "$OUT/log.txt") skipped, $(grep -vc '^ok\|^skip' "$OUT/log.txt") bad"
