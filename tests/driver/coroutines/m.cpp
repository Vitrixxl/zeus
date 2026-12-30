#include <coroutine>
#include <cstdio>
#include <exception>
#include <optional>
struct Gen { struct promise_type { int v; std::exception_ptr e; Gen get_return_object() { return Gen{std::coroutine_handle<promise_type>::from_promise(*this)}; } std::suspend_always initial_suspend() { return {}; } std::suspend_always final_suspend() noexcept { return {}; } std::suspend_always yield_value(int x) { v = x; return {}; } void return_void() {} void unhandled_exception() { e = std::current_exception(); } };
 std::coroutine_handle<promise_type> h; ~Gen() { h.destroy(); } std::optional<int> next() { h.resume(); if (h.promise().e) std::rethrow_exception(h.promise().e); if (h.done()) return {}; return h.promise().v; } };
struct T { int n; T(int n) : n(n) {} ~T() { printf("~T%d ", n); } };
Gen fib(int n) { T t(n); int a = 0, b = 1; for (int i = 0; i < n; i++) { co_yield a; int c = a + b; a = b; b = c; } if (n == 3) throw 5; }
int main() { { Gen g = fib(10); while (auto x = g.next()) printf("%d ", *x); puts(""); } try { Gen g = fib(3); while (auto x = g.next()) printf("%d ", *x); } catch (int e) { printf("caught %d\n", e); } }
