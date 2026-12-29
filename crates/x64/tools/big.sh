#!/bin/bash
# big.sh : prepare target/x64/big une fois (Lua, SQLite, zlib, zstd en .ll par clang -O2, et les references lua.l et sq.l)
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; B=$W/big; [ -e $B/ready ] && exit; mkdir -p $B; cd $B || exit 1
S=$R/corpus/sqlite-amalgamation-3500400 Z=$R/corpus/zstd-1.5.7/lib
(for f in $R/corpus/lua-5.4.8/src/*.c; do b=$(basename $f .c); [ $b = luac ] || echo "-DLUA_USE_LINUX $f -o lua_$b.ll"; done
echo "$S/sqlite3.c -o sqlite3.ll"; echo "$S/shell.c -o sqshell.ll"
for f in $R/corpus/zlib-1.3.1/*.c; do echo "-DHAVE_UNISTD_H $f -o zlib_$(basename $f .c).ll"; done
for f in $Z/{common,compress,decompress,dictBuilder}/*.c; do echo "-DZSTD_DISABLE_ASM $f -o zstd_$(basename $f .c).ll"; done) | xargs -P $JOBS -L1 nice -n 19 clang -w -O2 -S -emit-llvm || exit 1
nice -n 19 clang -w -O1 lua_*.ll -o lua.l -lm -ldl && nice -n 19 clang -w -O1 sqlite3.ll sqshell.ll -o sq.l -lm && touch ready
