#!/bin/bash
# Downloads the reference LLVM 23.1.7 and the measuring tools into outils/llvm/. Tests and benchmarks need them, Zeus does not.
# Nothing is installed on the system. usage: outils/fetch.sh, then `. outils/env.sh`
set -eu
cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p paquets llvm
get() { # <sha256> <package file>
  local name=${2%%-[0-9]*} file="paquets/$2"
  local url=${2%.pkg.tar.zst}
  url="${url%-x86_64}-x86_64.pkg.tar.zst"
  [ -f "$file" ] || curl -sfL --retry 5 --retry-all-errors -o "$file" "https://archive.archlinux.org/packages/${name:0:1}/$name/${url//:/%3A}"
  echo "$1  $file" | sha256sum --check --quiet
}
get 76fc16318206289010c1be7977c94d3ee0b48408d5fe3e558c05615a703aa1f5 capstone-5.0.9-1.pkg.tar.zst &
get f62066607b61528f46cbc080d20cb6ba3073b97627fadb883c345af1ab0a929e clang-23.1.7-4.pkg.tar.zst &
get d8f50f4b27cbce1817430ce26a48eb1ed99da675d9f1c962fb841725caff8903 clang-libs-23.1.7-4.pkg.tar.zst &
get 827c6231e547c6a267ca48d81aa82de8b02bf794fde05021766a776e11365ff5 cmake-4.5.2-1.pkg.tar.zst &
get d1086037797eae56803292acdb8898af1070eb890256bf10789960faa59cec4f compiler-rt-23.1.7-4.pkg.tar.zst &
get 5c8bd9b3881ba9b2bea98eefa95df21d92b026f0c7537105d943857b22388be3 cppdap-1.58.0-3.pkg.tar.zst &
get 9a9fca34b3c9470181dcb2e35e38d82b45220897ffc60c032030d76578edd9c7 debuginfod-0.197-1.pkg.tar.zst &
get 157a4cb9139add5178c347543f3cc48edac0bcae5056d4e84c0d9d387b08caee elfutils-0.197-1.pkg.tar.zst &
get 30a664b7e8e0ef693b3a4d53205bf65dcb4399a03c33397f5d4b8a4aad3a8e20 hyperfine-2.0.0-1.pkg.tar.zst &
get a2ebb9395bfc18a29abd21b6dd756519114e4e6241d6321588ada285ded4d63f json-c-0.19-1.pkg.tar.zst &
get 2b13a7ebfe92e2a7b98475acca628d0a0281fa08360cff2f27ec7337b0d909c6 jsoncpp-1.9.8-1.pkg.tar.zst &
get 3f14dc1512ca84ceffdf73f5019313c3c0afc462ed6cc4a150d06963509bad4c libbpf-1.8.0-1.pkg.tar.zst &
get bbe5ad68cbc5a66bb0b30d9c43be8479a5256b05a3dcfd6d90810273d3755ce7 libclc-23.1.7-4.pkg.tar.zst &
get 70cb736e4fdee330cd0dfab45875f6ea378ae819958dd15748c300b8d7285b42 libedit-20260512_3.1-1.pkg.tar.zst &
get f8341a1e281ffd294d81891c95dfcd7cbcf9b5527b160d4b54848ec79a19abc1 libelf-0.197-1.pkg.tar.zst &
get 430a596f6d2c5cd2af725922f3c21dd0d74b053e4e6d319b6be9b25494223372 libpfm-4.14.1-1.pkg.tar.zst &
get 9afaf9c4224e92022ad058f62f540e4599f4075e27788aae0e881a7e76c35602 libtraceevent-1:1.9.1-1.pkg.tar.zst &
get 7a3106a1ec551d3047bfad524b3a7078058234047292a8fdf8cb5cb481bda5af libunwind-1.8.3-1.pkg.tar.zst &
get f72536a8283b7a4b7d6126e2920496e95defa2b3708b1289ab0330d4ff3b9122 libuv-1.53.0-1.pkg.tar.zst &
get b4463cbcd4b6377e8884ba8bd4094cad7044940bd7dcb39f11f4398eee5eed54 llvm-23.1.7-4.pkg.tar.zst &
get 8d705bb85ccee2c95da300fa076782bd736f8d450e6ac6f0f7ff4e16ca5d341c llvm-libs-23.1.7-4.pkg.tar.zst &
get d33224f8f2aad6a4f38cf997f88c23b2a4e4dffba20348a80a50805f98455934 m4-1.4.21-2-x86_64.pkg.tar.zst &
get 9b80390fd681121443a45a51b74e2e2ade245ce22af8769915d63165b727e27c ncurses-6.6-2.pkg.tar.zst &
get 19e12c1a169d27e427c3fa678ed3573825ac2a1043c6d47dd96e76ec3d34236c ninja-1.13.2-3.pkg.tar.zst &
get 699bce74daee11fa49de93999ba4e023f132bc51a7768dec845b2979d54f367d numactl-2.0.19-1.pkg.tar.zst &
get bdf4d37527b5bd327c2727c16e092d979e2ebd0c9f505e686e8c29ff2dccfa25 perf-7.4-1.pkg.tar.zst &
get 877635962b604efa79409c3d423f4fdffc4868776af3e0e804cc94a0b57ca151 popt-1.19-2.pkg.tar.zst &
get f2945f3f9a93cf36ad4ce31ac9f613d88a9030adc979b5180733547382ffe886 rhash-1.4.7-1.pkg.tar.zst &
get 272e4afe2bff678a590d28abbeba8eda95b2041c5d0063e01a8a0f457b13a177 slang-2.3.3-4.pkg.tar.zst &
for job in $(jobs -p); do wait "$job" || { echo "a download failed: run this again" >&2; exit 1; }; done
for file in paquets/*.pkg.tar.zst; do
  tar --force-local -C llvm -xf "$file" --exclude=.PKGINFO --exclude=.MTREE --exclude=.BUILDINFO --exclude=.INSTALL
done
