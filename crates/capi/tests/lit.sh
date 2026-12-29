#!/bin/sh
# Runs LLVM's own tests of its C API (llvm/test/Bindings/llvm-c) with its llvm-c-test binary on our library.
#   crates/capi/tests/lit.sh <directory of our libLLVM.so.23.1> <directory of the tests>
ours=$1; tests=$2
B=$PWD/outils/llvm/usr/bin; L=$PWD/outils/llvm/usr/lib
w=$PWD/target/capi/lit; mkdir -p "$w/bin"
g++ -O1 -shared -fPIC crates/capi/tests/tools/support.cpp -o "$w/support.so"
printf '#!/bin/sh\nLD_PRELOAD=%s LD_LIBRARY_PATH=%s:%s exec %s/llvm-c-test "$@"\n' "$w/support.so" "$ours" "$L" "$B" > "$w/bin/llvm-c-test"; chmod +x "$w/bin/llvm-c-test"
bad=0
for t in "$tests"/*.ll "$tests"/*.test; do
    n=$(basename "$t")
    grep -hoE 'RUN: .*' "$t" | sed 's/^RUN: //' | sed -e ':a' -e '/\\$/N; s/\\\n//; ta' | sed "s|%s|$t|g; s|%S|$tests|g; s|%t|$w/$n.tmp|g" > "$w/$n.sh"
    [ -s "$w/$n.sh" ] || continue
    if (export PATH="$w/bin:$B:$PATH" LD_LIBRARY_PATH="$L"; timeout 60 sh -e "$w/$n.sh") > "$w/$n.log" 2>&1; then echo "pass $n"; else echo "FAIL $n"; bad=$((bad + 1)); fi
done
exit $bad
