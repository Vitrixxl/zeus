$CXX $F -std=c++20 -fPIC -c a.cpp -o a.o && $CXX $F -shared a.o -o liba.so && $CXX $F -std=c++20 m.cpp -o prog -L. -la -Wl,-rpath,'$ORIGIN' -pthread
$CXX $F -std=c++20 -static a.cpp m.cpp -o prog2 -pthread
