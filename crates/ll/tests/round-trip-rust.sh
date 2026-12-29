#!/bin/bash
# As round-trip.sh, for one Rust program (its own crate only: std stays as rustc built it).
#   round-trip-rust.sh file.rs name [rustc options...]
cd "$(dirname "$0")/../../.." || exit 1
. outils/env.sh
LL=${LL:-$PWD/target/ll/fast/examples/ll} src=$1 name=$2
d=$PWD/target/ll/rust-$name
shift 2
rm -rf "$d" && mkdir -p "$d/keep"
# The linker rustc calls: keeps the objects and the command for a second link.
cat >"$d/cc.sh" <<'W'
#!/bin/bash
d=$(dirname "$0")
args=()
for a; do
    case $a in *.o) cp "$a" "$d/keep/" && a=$d/keep/$(basename "$a") ;; esac
    args+=("$a")
done
printf '%s\n' "${args[@]}" >"$d/args"
exec cc "$@"
W
chmod +x "$d/cc.sh"
TMPDIR=$d rustc --edition 2024 -C codegen-units=1 "$@" -C linker="$d/cc.sh" --emit=llvm-ir,link --crate-name p --out-dir "$d" "$src" 2>"$d/err" || { grep -m3 ^error "$d/err"; exit 1; }
"$LL" "$d/p.ll" "$d/new.ll" || exit 1
clang -O1 -w -c -o "$d/new.o" "$d/new.ll" || exit 1
sed "s|.*/p\.[^/]*-cgu\.0\.rcgu\.o$|$d/new.o|; s|^$d/p$|$d/new|" "$d/args" >"$d/args2"
grep -q "new.o" "$d/args2" || { echo "no object to replace"; exit 1; }
mapfile -t a <"$d/args2"
cc "${a[@]}" 2>"$d/err" || { grep -m3 error "$d/err"; exit 1; }
"$d/p" >"$d/p.txt" 2>/dev/null; echo "status $?" >>"$d/p.txt"
"$d/new" >"$d/new.txt" 2>/dev/null; echo "status $?" >>"$d/new.txt"
cmp "$d/p.txt" "$d/new.txt" && echo "ok $name: $(wc -l <"$d/p.txt") lines, $(wc -c <"$d/p.ll") bytes of text"
