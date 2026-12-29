# Corpus

Real programs and test suites that Zeus must compile right and fast. Sources are downloaded, pinned to exact versions:

```
corpus/fetch.sh            # everything that is missing (about 180 MB)
python3 corpus/data/make.py  # generated inputs, the same on every machine
```

- `programs.txt`: one entry per program = its build recipe. `bench/zeus-bench --bitcode --only NAME` builds the bitcode and prints
  where it is: one file per source, `clang -O2 -Xclang -disable-llvm-passes`, or per crate for Rust.
- `drivers/`: small mains that call the libraries, and tame programs that measured themselves against a clock.
- `rust/`: the Rust programs, all their crates in `vendor/`, no network. `to-bitcode.sh` keeps what rustc hands to LLVM.
- `polytuned/`: PolyBench kernels with loops transformed by hand, as a target for the loop optimizer. Never part of a comparison.
- `sqlite-…`, `lua-…`, `zlib-…`, `zstd-…`: the first four, next to this file.

**The list is fixed.** It was chosen on 2026-12-29, before Zeus compiled anything, for variety and a running time of 50 to 300 ms.
Programs are never removed or resized because of how Zeus does on them. New ones may be added, with the date.

## Origin and licences

| In `src/` | What | Licence |
|---|---|---|
| llvm-test-suite-23.1.7 | SingleSource and part of MultiSource: Olden, Ptrdist, MiBench, FreeBench, McCat, TSVC, SciMark 2, Bullet, DOE proxy apps, tramp3d… | Apache-2.0 with LLVM exception; each program its own (`LICENSE.TXT` in its folder) |
| gcc-torture-16.2.0 | gcc's `c-torture/execute` | GPL-3.0 |
| c-testsuite | small C programs with expected output | MIT-like, mixed |
| polybench-c-4.2.1 | 30 numerical kernels | Ohio State University licence (BSD-like) |
| coremark-1.01 | EEMBC CoreMark | Apache-2.0 + CoreMark conditions |
| are-we-fast-yet | Richards, DeltaBlue, Json, Havlak, CD… in C++, Lua, JavaScript | MIT, BSD |
| mimalloc-bench | cfrac, espresso | MIT; espresso: University of California; cfrac (Dave Barrett): none stated |
| sqlite-test-3.50.4 | speedtest1.c | public domain |
| quickjs-ng-0.19.0, wasm3-0.5.0 | JavaScript and WebAssembly interpreters | MIT |
| lz4-1.10.0, brotli-1.2.1, xxhash-0.8.4 | compression, hashing | BSD-2, MIT, BSD-2 |
| blake3-1.8.9, monocypher-4.0.3 | cryptography | CC0 or Apache-2.0; BSD-2 or CC0 |
| stb, lodepng | pictures | MIT or public domain; zlib |
| yyjson-0.9.0, json-3.12.0, tinyxml2-11.0.0, md4c-0.5.3 | parsers | MIT, MIT, zlib, MIT |
| box2d-3.2.0, lulesh | physics | MIT; BSD (LLNL) |
| eigen-3.4.0, unordered_dense-4.9.2, pdqsort | C++ libraries | MPL-2.0, MIT, zlib |
| llama2.c + stories260K | inference of a tiny language model | MIT |
| `rust/vendor` | serde_json, regex, miniz_oxide, lz4_flex, pulldown-cmark, sha2, syn, tiny-skia, wasmi, shakmaty, nalgebra, glam and what they use | MIT or Apache-2.0, mostly; tiny-skia BSD-3; shakmaty GPL-3.0; nalgebra Apache-2.0 |

They are only used here for tests and measurements; nothing of them goes into Zeus. n-body, fannkuch, spectral-norm and binary-trees in
`rust/src/bin` follow the Benchmarks Game's algorithms. `rs-collections`, `rs-sort`, `sort_bench`, `map_bench` are our own.
