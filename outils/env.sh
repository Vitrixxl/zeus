# source outils/env.sh: reference LLVM 23 tools, for tests and benchmarks only
_d="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/llvm/usr"
export PATH="$_d/bin:$PATH"
export LD_LIBRARY_PATH="$_d/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
