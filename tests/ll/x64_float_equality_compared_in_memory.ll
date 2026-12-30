; `(x == y) < false`, stored as a byte: the comparison takes two flags, and was refused at -O0. Found by bench/zeus-small.
target triple = "x86_64-pc-linux-gnu"
@b = global [4 x i8] zeroinitializer
@fmt = constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define void @f(double %x, double %y, ptr %p) noinline {
  %a = fcmp une double %x, %y
  %b = icmp slt i1 %a, false
  %c = zext i1 %b to i8
  store i8 %c, ptr %p
  %q = getelementptr i8, ptr %p, i64 1
  %d = fcmp oeq double %x, %y
  %e = icmp eq i1 %d, false
  %g = zext i1 %e to i8
  store i8 %g, ptr %q
  ret void
}
define i32 @main() {
  call void @f(double 1.0, double 2.0, ptr @b)
  call void @f(double 0x7FF8000000000000, double 0x7FF8000000000000, ptr getelementptr (i8, ptr @b, i64 2))
  %a = load i8, ptr @b
  %b = load i8, ptr getelementptr (i8, ptr @b, i64 1)
  %c = load i8, ptr getelementptr (i8, ptr @b, i64 2)
  %d = load i8, ptr getelementptr (i8, ptr @b, i64 3)
  %a1 = zext i8 %a to i32
  %b1 = zext i8 %b to i32
  %c1 = zext i8 %c to i32
  %d1 = zext i8 %d to i32
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a1, i32 %b1, i32 %c1, i32 %d1)
  ret i32 0
}
