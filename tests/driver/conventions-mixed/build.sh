# the caller from clang and the callee from $CC, then the reverse, then both
clang -w -O2 -c a.c -o a.o; clang -w -O2 -c b.c -o b.o
$CC $F -w a.o b.c -o prog1
$CC $F -w a.c b.o -o prog2
$CC $F -w a.c b.c -o prog3
