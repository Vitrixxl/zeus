# Sourced by the other scripts, whatever the current folder. R: the project; T: these scripts; W: where they write (target/x64).
# ZLLC: the newest zllc built there. JOBS: processes at once.
R=$(cd "$(dirname "${BASH_SOURCE[0]}")" && until [ -e Cargo.lock ] || [ "$PWD" = / ]; do cd ..; done; pwd)
[ -e "$R/Cargo.lock" ] || { echo "env.sh: no Cargo.lock above ${BASH_SOURCE[0]}" >&2; exit 2; }
T=$R/crates/x64/tools W=$R/target/x64
. "$R/outils/env.sh"
mkdir -p "$W/one"
export R T W JOBS=${JOBS:-5} ZLLC=${ZLLC:-$(ls -t "$W"/{fast,debug}/examples/zllc 2>/dev/null | head -1)}
[ -s "$W/segv.so" ] || gcc -shared -fPIC -O1 "$T/segv.c" -o "$W/segv.so"
