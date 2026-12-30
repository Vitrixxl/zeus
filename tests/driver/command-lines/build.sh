$CC $F -fsyntax-only m.c && test ! -e m.o
$CC $F -M m.c | grep -q 'h.h' && $CC $F -MM m.c > d && grep -q 'm.o: m.c h.h' d
$CC $F -MMD -MP -MF x.d -MT target -c m.c -o m.o && grep -q '^target:' x.d
$CC $F -E m.c -o m.i && $CC $F m.i -o prog1
$CC $F -S m.c -o m.s && $CC $F m.s -o prog2
cat m.c | $CC $F -I. -x c - -o prog3
echo "$F -o prog4 m.c" > args.rsp && $CC @args.rsp
$CC $F -oprog5 m.c
$CC $F -c -om5.o m.c && $CC m5.o -oprog6
mkdir -p sub/dir && $CC $F -c m.c -o sub/dir/m.o && $CC $F sub/dir/m.o -o sub/dir/x && cp sub/dir/x prog7
$CC $F m.c && cp a.out prog8
$CC --version | grep -qi clang; test -n "$($CC -dumpmachine)"; $CC -v 2>&1 | grep -q clang; $CC -print-search-dirs | grep -q libraries
$CC $F -c -emit-llvm m.c -o m.bc && $CC $F m.bc -o prog9
$CC $F -save-temps=obj m.c -o sub/progt && cp sub/progt progA
