$CC $F --coverage m.c -o p1 && ./p1 && test -s *.gcda; echo "echo counted" > prog; chmod +x prog
