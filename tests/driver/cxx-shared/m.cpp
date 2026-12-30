#include "a.hpp"
#include <iostream>
#include <memory>
#include <thread>
#include <future>
#include <functional>
#include <map>
#include <atomic>
#include <mutex>
#include <condition_variable>
#include <exception>
#include <optional>
#include <variant>
static int cb(int x) { if (x == 1) throw Err("from main", 77); if (x == 2) throw std::out_of_range("o"); if (x == 3) throw 9L; return x; }
struct Global { Global() { std::cout << "global " << counter() << "\n"; } ~Global() { std::cout << "~global\n"; } } g;
struct A { virtual ~A() {} int a = 1; }; struct B { virtual ~B() {} int b = 2; }; struct C : virtual A, B { int c = 3; };
int noex(int x) noexcept(false) { struct R { ~R() { std::cout << "unwind " << std::uncaught_exceptions() << "\n"; } } r; if (x) thrower(x); return 0; }
int main() { std::unique_ptr<Base> p(make(21)); std::cout << p->f() << p->name() << (dynamic_cast<Base *>(p.get()) != nullptr) << "\n";
 for (int i = 0; i < 5; i++) try { noex(i); std::cout << "fine\n"; } catch (const Err &e) { std::cout << e.what() << e.code << "\n"; } catch (int x) { std::cout << x << "\n"; } catch (std::exception &e) { std::cout << typeid(e).name() << "\n"; } catch (...) { std::cout << "other\n"; }
 for (int i = 0; i < 4; i++) std::cout << guarded(cb, i) << " "; std::cout << "\n"; C c; A *a = &c; std::cout << (dynamic_cast<B *>(a))->b << typeid(*a).name() << "\n";
 tls_s += "!"; std::thread t([] { tls_s += "?"; std::cout << tls_s << "\n"; }); t.join(); std::cout << tls_s << "\n"; counter()++; std::cout << counter() << " " << lib_next() << Reg<int>::next() << lib_next() << " " << lib_inl() << ++inl() << "\n";
 auto f = std::async(std::launch::async, [] { thrower(1); return 1; }); try { f.get(); } catch (Err &e) { std::cout << "future " << e.code << "\n"; } std::exception_ptr ep; try { throw Err("ep", 3); } catch (...) { ep = std::current_exception(); } try { std::rethrow_exception(ep); } catch (std::runtime_error &e) { std::cout << e.what() << "\n"; }
 std::mutex m; std::condition_variable cv; int turn = 0; std::vector<std::thread> v; std::atomic<int> sum{0}; for (int i = 0; i < 4; i++) v.emplace_back([&, i] { std::unique_lock<std::mutex> l(m); cv.wait(l, [&] { return turn == i; }); std::cout << i; turn++; cv.notify_all(); sum += i; }); for (auto &x : v) x.join(); std::cout << " " << sum << "\n";
 std::variant<int, std::string> va = "x"; try { std::get<int>(va); } catch (std::bad_variant_access &) { std::cout << "bva\n"; } std::function<int(int)> fib = [&](int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }; std::cout << fib(15) << "\n"; }
