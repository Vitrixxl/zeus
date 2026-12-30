#include "a.hpp"
#include <vector>
#include <iostream>
Base::~Base() = default; Err::Err(const std::string &s, int c) : std::runtime_error(s), code(c) {} Err::~Err() = default;
struct D : Base { int v; D(int v) : v(v) {} int f() const override { return v * 2; } std::string name() const override { return "derived"; } ~D() override { std::cout << "~D" << std::endl; } };
Base *make(int x) { return new D(x); }
void thrower(int x) { std::vector<std::string> v(3, "abc"); if (x == 1) throw Err("lib " + v[1], 5); if (x == 2) throw 42; if (x == 3) throw std::string("str"); v.at(x); }
int guarded(int (*cb)(int), int x) { try { return cb(x); } catch (const Err &e) { return e.code + 1000; } catch (std::exception &e) { return 2000; } catch (...) { try { throw; } catch (long l) { return (int)l; } } }
thread_local std::string tls_s = "initial"; int &counter() { static int c = 7; return c; } int lib_next() { return Reg<int>::next(); } int lib_inl() { return ++inl(); }
