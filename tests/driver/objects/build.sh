# -fno-lto: real objects, for the tools and compilers that know nothing of bitcode
for x in a b u m; do $CC $F -fno-lto -fcommon -c $x.c; done
ar rcs libx.a a.o b.o u.o; nm libx.a | grep -q 'T from_a'; $CC $F m.o -o prog1 -L. -lx
ld -r a.o b.o -o ab.o; $CC $F m.o ab.o -o prog2
gcc m.o a.o b.o -o prog3
for x in a b; do objcopy --redefine-sym from_b=from_c $x.o $x-c.o; done; $CC $F m.o a-c.o b-c.o -o prog4
