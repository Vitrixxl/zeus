for x in a b c d; do $CC $F -c $x.c; done
ar rcs libx.a c.o d.o 2> /dev/null; $CC $F a.o b.o -o prog1 -L. -lx
$CC $F b.o a.o libx.a -o prog2
$CC $F -fPIC -shared c.c d.c -o /dev/null
