$CC $F -fPIC -shared a.c -o plug.so && $CC $F m.c -o prog -rdynamic -ldl
