# objects made with the optimizer in mind, linked without it: what must be inlined still is
$CXX -O2 -std=c++20 -c m.cpp -o m.o && $CXX -O0 m.o -o prog1
$CXX $F -std=c++20 -c m.cpp -o n.o && $CXX -O0 n.o -o prog2
