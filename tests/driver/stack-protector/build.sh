$CC $F -fstack-protector-all -U_FORTIFY_SOURCE m.c -o prog; cp prog p1; printf "#!/bin/sh\n./p1 2>&1 | tail -1 | cut -c1-30\n" > prog
