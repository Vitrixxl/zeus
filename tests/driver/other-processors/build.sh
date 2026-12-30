# Code for another processor: clang makes it, Zeus must say no and leave no x86-64 object with that name.
for t in aarch64-linux-gnu riscv64-linux-gnu; do $CC $F --target=$t -c -fno-lto m.c -o m-$t.o 2> said || grep -q "$t.*not supported" said; test ! -e m-$t.o || test "$(od -An -tx1 -j18 -N1 m-$t.o)" != " 3e"; done
$CC $F --target=x86_64-unknown-linux-gnu m.c -o prog
