; sqrt sets errno for a negative number: a sum of squares is never one, so this is the instruction alone, without a test and a call behind it. And
; without a call in the way, the two divisions become one. Prints
; 0.6 0.8.
target triple = "x86_64-pc-linux-gnu"
@o = global [2 x double] zeroinitializer, align 16
@.str = private constant [7 x i8] c"%g %g\0A\00"
define void @unit(double %x, double %y, ptr %o) noinline {
  %a = call double @llvm.fmuladd.f64(double %x, double %x, double 0.0)
  %b = call double @llvm.fmuladd.f64(double %y, double %y, double %a)
  %r = call double @sqrt(double %b)
  %u = fdiv double %x, %r
  %v = fdiv double %y, %r
  store double %u, ptr %o, align 8
  %p = getelementptr inbounds i8, ptr %o, i64 8
  store double %v, ptr %p, align 8
  ret void
}
define i32 @main() {
  call void @unit(double 3.0, double 4.0, ptr @o)
  %a = load double, ptr @o, align 8
  %b = load double, ptr getelementptr (i8, ptr @o, i64 8), align 8
  %c = call i32 (ptr, ...) @printf(ptr @.str, double %a, double %b)
  ret i32 0
}
declare double @sqrt(double)
declare double @llvm.fmuladd.f64(double, double, double)
declare i32 @printf(ptr, ...)
