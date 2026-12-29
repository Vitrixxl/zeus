# Bugs found by the tests, sorted by owner

Kept by the test agent. Each owner takes the open rows of its crate, puts the smallest `.ll` in `tests/ll/`, fixes; the row is closed here after
a retest on a fresh build. Retest everything: `ls tests/fuzz/*.ll | xargs -n1 -P4 bench/zeus-bisect --brief`
(compares with clang -O0 at each level; the crate comes from giving clang the IR after the first bad pass, then what `legal` makes of it).
For one file, `bench/zeus-bisect FILE` also shows what the pass changed.

## Open
