# -c writes bitcode: archives without an index of it, thin ones, whole ones, a partial link, an object of gcc among the others
for x in a b u m; do $CC $F -fcommon -c $x.c; done
ar rcs libx.a a.o b.o u.o 2> /dev/null && $CC $F m.o -o prog1 -L. -lx
ar rcsT thin.a a.o b.o u.o 2> /dev/null && $CC $F m.o thin.a -o prog2
ar rcs liby.a a.o b.o 2> /dev/null && $CC $F m.o -Wl,--whole-archive -L. -ly -Wl,--no-whole-archive -o prog3
$CC -r a.o b.o -o ab.o && $CC $F m.o ab.o -o prog4
gcc -O2 -fcommon -c a.c -o gcc-a.o && $CC $F m.o gcc-a.o b.o -o prog5
$CC $F -s m.o a.o b.o -o prog6
