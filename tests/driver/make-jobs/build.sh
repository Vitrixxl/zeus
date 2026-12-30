# links started by make -j share its jobs, and give all of them back: make says a word at the end if one is missing
printf 'all: prog1 prog2 prog3 prog4 prog5\nprog%%: m.c f.c\n\t$(PLUS)$(CC) $(F) -DN=$* m.c f.c -o $@\n' > Makefile
sed 's/\$(PLUS)/+/' Makefile > recursive.mk
for style in fifo pipe; do for file in Makefile recursive.mk; do rm -f prog?; make -s -j3 --jobserver-style=$style -f $file CC="$CC" F="$F" > said 2>&1; test ! -s said; done; done
