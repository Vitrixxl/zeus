$CC $F -fPIC -shared lib.c -o lib.so && $CC $F m.c -o prog1 && $CC $F -DUNKNOWN m.c flags.c -o prog2 && $CC $F -fno-lto m.c -o prog3
