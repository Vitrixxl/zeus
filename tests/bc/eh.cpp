struct Guard { int *n; ~Guard() { ++*n; } };
struct Error { int code; };
int work(int);
int safe(int x) { int n = 0; try { Guard g{&n}; return work(x); } catch (const Error &e) { return e.code + n; } catch (...) { throw; } }
struct Base { virtual int id() const { return 1; } virtual ~Base() {} };
struct Derived : Base { int id() const override { return 2; } };
Base *make(bool d) { return d ? new Derived : new Base; }
inline int counter() { static int n = work(1); return ++n; }
int twice() { return counter() + counter(); }
template <class T> T most(T a, T b) { return a < b ? b : a; }
template double most(double, double);
thread_local Derived local;
int id() { return local.id(); }
