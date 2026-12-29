#!/bin/sh
# Makes the drop-in replacement of LLVM's library: soname libLLVM.so.23.1, every symbol versioned LLVM_23.1.
#
#   crates/capi/lier.sh [profile] [output directory]
#
# rustc writes its own (anonymous) version script for a cdylib and linkers refuse two, so the static library is linked again here.
set -e
profile=${1:-release}
target=${CARGO_TARGET_DIR:-target}
manifest=${ZEUS_CAPI_MANIFEST:-crates/capi/Cargo.toml}
out=${2:-$target/$profile/llvm}
dir=$profile
strip=-Wl,--strip-debug
if [ "$profile" = dev ]; then dir=debug; strip=; fi
cargo rustc --manifest-path "$manifest" --target-dir "$target" --lib --profile "$profile" --crate-type staticlib
mkdir -p "$out"
cat > "$out/version.map" <<MAP
LLVM_23.1 { global: LLVM*; lto_*; thinlto_*; llvm_*; local: *; };
MAP
${ZEUS_CC:-cc} -shared -o "$out/libLLVM.so.23.1" -Wl,--whole-archive "$target/$dir/libzeus.a" -Wl,--no-whole-archive \
   -Wl,-soname,libLLVM.so.23.1 -Wl,--version-script="$out/version.map" -Wl,--gc-sections $strip -Wl,-z,relro,-z,now \
   -lgcc_s -lm -lc -ldl -lpthread
for n in libLLVM-23.so libLLVM.so; do ln -sf libLLVM.so.23.1 "$out/$n"; done
echo "$out/libLLVM.so.23.1"
