$CC $F -w -ftrapping-math m.c -o prog -lm && $CC $F -w -ftrapping-math -mavx2 m.c -o prog2 -lm
