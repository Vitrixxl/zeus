; irgen 132747122, 2695575218 and 3443141347. A call through a table becomes, while the function is being combined, a call to a function that touches no memory. It was given a place at the start of the
; chain of memory versions, but the loads after it still went back through it: they missed what was written before the call. In every version before; a virtual call that turns out to be a getter is
; enough.
@fmt = private constant [6 x i8] c"%lld\0A\00"
@table = internal constant [2 x ptr] [ptr @pure, ptr @writes]
@g = internal global i64 11
@seen = global i64 0
declare i32 @printf(ptr, ...)

define internal i64 @pure(i64 %x) noinline {
  %y = mul i64 %x, 3
  ret i64 %y
}
define internal i64 @writes(i64 %x) noinline {
  %v = load i64, ptr @g
  store i64 %v, ptr @seen
  store i64 %x, ptr @g
  ret i64 %v
}
define internal i64 @through(i64 %k, i64 %x) alwaysinline {
  %i = and i64 %k, 1
  %p = getelementptr [2 x ptr], ptr @table, i64 0, i64 %i
  %f = load ptr, ptr %p
  %r = call i64 %f(i64 %x)
  ret i64 %r
}
define i64 @two(ptr %q) noinline {
  %a = load i64, ptr @g
  store i64 %a, ptr %q
  store i64 5, ptr @g
  %r = call i64 @through(i64 0, i64 9)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %r)
  %b = load i64, ptr @g
  %s = call i64 @through(i64 1, i64 %r)
  %c = mul i64 %b, 1000
  %d = add i64 %c, %s
  ret i64 %d
}
define i32 @main() {
  %q = alloca i64
  %a = call i64 @two(ptr %q)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a)
  %b = call i64 @two(ptr %q)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %b)
  %c = load i64, ptr %q
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %c)
  ret i32 0
}
