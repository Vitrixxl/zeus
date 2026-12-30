if $CC $F -Werror -mavx512f -c m.c -o wide.o 2> log512; then $CC $F -DHAVE_AVX512 m.c wide.o -o prog; else grep -q AVX-512 log512 && $CC $F m.c -o prog; fi
# A processor that has it: built, to run there.
$CC $F -march=x86-64-v4 m.c -c -o other.o
