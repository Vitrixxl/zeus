$CXX $F -fPIC -shared a.cpp -o t.so && $CXX $F m.cpp -o prog -pthread
