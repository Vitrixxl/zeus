$CC $F -c sum.S && $CC $F -c two.s && $CC $F -c m.c && $CC $F m.o sum.o two.o -o prog1
$CC $F m.c sum.S two.s -o prog2
cp sum.S sum.txt; $CC $F -c -xassembler-with-cpp sum.txt -o sum3.o && $CC $F m.o sum3.o two.o -o prog3
