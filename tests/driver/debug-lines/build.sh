# (`-no-pie`: the addresses of the program are those of the file. A line each, so that one that fails stops all.)
$CXX $F -g -no-pie m.cc -o whole
$CXX $F -g -fno-lto -no-pie m.cc -o apart
$CXX $F -g -no-pie m.cc -o without -Wl,--strip-debug
for w in whole apart; do printf '#!/bin/sh\n./%s | while read x at; do echo "= $x"; addr2line -Csfi -e %s $at | grep -v "^?\\|libc\\|_start"; done\n' $w $w > prog-$w; done
printf '#!/bin/sh\nreadelf -S without | grep -c debug_\n' > prog-without
chmod +x prog-*
