; `sqrt` of the C library, which may set errno: the instruction in line, the call only for negative numbers and NaN. Prints the results, how
; many times errno was set, and a sum made in a loop.
@fmt = private constant [22 x i8] c"%016lx %08x %d %016lx\00"
@end = private constant [1 x i8] zeroinitializer
@in = constant [8 x double] [double 4.0, double 2.0, double -1.0, double -0.0, double 0x7FF0000000000000, double 0xFFF0000000000000, double 0x7FF8000000000000, double 0x0000000000000001]
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
declare double @sqrt(double)
declare float @sqrtf(float)
declare ptr @__errno_location()
define double @d(double %x) noinline {
  %r = tail call double @sqrt(double %x)
  ret double %r
}
define double @twice(double %x, double %y) noinline {
  %a = call double @sqrt(double %x)
  %b = call double @sqrt(double %y)
  %s = fadd double %a, %b
  %t = fmul double %s, %y
  ret double %t
}
define float @s(float %x) noinline {
  %r = call float @sqrtf(float %x)
  %t = fadd float %r, 1.0
  ret float %t
}
define double @sum(ptr %p, i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %s = phi double [ 0.0, %entry ], [ %t, %loop ]
  %q = getelementptr double, ptr %p, i64 %i
  %x = load double, ptr %q
  %r = call double @sqrt(double %x)
  %t = fadd double %s, %r
  %j = add i64 %i, 1
  %c = icmp ult i64 %j, %n
  br i1 %c, label %loop, label %out
out:
  ret double %t
}
define i32 @main() {
entry:
  %e = call ptr @__errno_location()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %q = getelementptr double, ptr @in, i64 %i
  %x = load double, ptr %q
  store volatile i32 0, ptr %e
  %a = call double @d(double %x)
  %n1 = load volatile i32, ptr %e
  %f = fptrunc double %x to float
  %b = call float @s(float %f)
  %c = call double @twice(double %x, double 9.0)
  %n2 = load volatile i32, ptr %e
  %n = add i32 %n1, %n2
  ; (Which NaN it is does not matter.)
  %nan = fcmp uno double %a, %a
  %a1 = select i1 %nan, double 7.0, double %a
  %ai = bitcast double %a1 to i64
  %bn = fcmp uno float %b, %b
  %b1 = select i1 %bn, float 7.0, float %b
  %bi = bitcast float %b1 to i32
  %cn = fcmp uno double %c, %c
  %c1 = select i1 %cn, double 7.0, double %c
  %ci = bitcast double %c1 to i64
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %ai, i32 %bi, i32 %n, i64 %ci)
  call i32 @puts(ptr @end)
  %j = add i64 %i, 1
  %k = icmp ult i64 %j, 8
  br i1 %k, label %loop, label %out
out:
  %t = call double @sum(ptr @in, i64 2)
  %ti = bitcast double %t to i64
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %ti, i32 0, i32 0, i64 0)
  call i32 @puts(ptr @end)
  ret i32 0
}
