$CXX $F -std=c++20 --precompile hello.cppm -o hello.pcm && $CXX $F -std=c++20 -c hello.pcm -o hello.o && $CXX $F -std=c++20 -fmodule-file=hello=hello.pcm m.cpp hello.o -o prog
