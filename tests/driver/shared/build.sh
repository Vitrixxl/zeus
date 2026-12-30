$CC $F -fPIC -c a.c -o a.o && $CC $F -shared a.o -o liba.so && $CC $F m.c -o prog -L. -la -Wl,-rpath,'$ORIGIN'
