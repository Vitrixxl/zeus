#pragma once
#include <stdexcept>
#include <string>
#include <typeinfo>
struct __attribute__((visibility("default"))) Base { virtual ~Base(); virtual int f() const = 0; virtual std::string name() const { return "base"; } };
struct Err : std::runtime_error { int code; Err(const std::string &s, int c); ~Err() override; };
Base *make(int); void thrower(int); int guarded(int (*cb)(int), int); extern thread_local std::string tls_s; int &counter();
template <class T> struct Reg { static int n; static int next() { return ++n; } }; template <class T> int Reg<T>::n = 0; int lib_next();
inline int &inl() { static int x = 100; return x; } int lib_inl();
