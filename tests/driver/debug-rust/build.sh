# The backtrace of a panic, each function that was inlined with its line.
if ! command -v rustc > /dev/null; then printf '#!/bin/sh\necho no rustc\n' > prog; chmod +x prog; exit; fi
case $CC in *zeus*) with="-Clinker-plugin-lto" ;; esac
rustc -g -Copt-level=${F#-O} -Clinker=$CC $with p.rs -o panics
printf '#!/bin/sh\nRUST_BACKTRACE=1 ./panics 2>&1 | grep -A1 " p::\\|<p::\\|core::option\\|core::iter" | grep -v "^--"\n' > prog; chmod +x prog
