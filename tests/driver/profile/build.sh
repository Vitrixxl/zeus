# a program made with counters, run once, then made again with what it learnt: a folder, a file, or nothing said
merge() { [ "$CC" = clang ] && llvm-profdata merge -o "$2" $1 2> /dev/null || true; }
$CC $F -fprofile-generate=d m.c -o train1 && ./train1 5000 && merge "d/*.profraw" d/default.profdata && $CC $F -fprofile-use=d m.c -o prog1
$CC $F -fprofile-instr-generate=x.prof m.c -o train2 && ./train2 700 && merge x.prof y.prof; [ -e y.prof ] || cp x.prof y.prof; $CC $F -fprofile-instr-use=y.prof m.c -o prog2
# as CPython builds itself for clang: a name with the process in it, several runs, then the merge
P="$(readlink -f "$CC") profdata"; [ "$CC" != clang ] || P=llvm-profdata
$CC $F -fprofile-instr-generate m.c -o train3 && for n in 5000 10; do LLVM_PROFILE_FILE="$PWD/code-%p.profclangr" ./train3 $n; done
test $(ls code-*.profclangr | wc -l) = 2; $P merge -output=code.profclangd *.profclangr 2> /dev/null; $CC $F -fprofile-instr-use=code.profclangd m.c -o prog3
# the profile is given to the compilation of the files, and not to the link: it must reach it. (For clang too the code changes: that is what is seen here.)
$CC $F -c m.c -o plain.o && $CC $F plain.o -o without
$CC $F -fprofile-instr-use=code.profclangd -c m.c -o told.o && $CC $F told.o -o prog4
code() { objdump -d --no-show-raw-insn $1 | sed -n '/<main>:/,/ret/p'; }
case "$F" in *O0*) ;; *) test "$(code without)" != "$(code prog4)";; esac
llvm-nm told.o 2> /dev/null | grep -q 'T main'
