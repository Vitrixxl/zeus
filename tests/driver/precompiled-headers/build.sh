$CC $F -x c-header h.h -o h.pch && $CC $F -include-pch h.pch m.c -o prog1
sed 's/#include "h.h"//' m.c > n.c; $CC $F -xc-header h.h -o h.h.pch && $CC $F -include h.h n.c -o prog2
