$CC $F -fPIC -shared a.c -Wl,--version-script=v.map -o liba.so && $CC $F m.c -o prog -L. -la -Wl,-rpath,'$ORIGIN'
