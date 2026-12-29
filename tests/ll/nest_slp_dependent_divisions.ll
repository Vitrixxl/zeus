; nest: two divisions make one vector only if neither needs the other, through a value or through memory; lanes taken out of a vector may be crossed. Prints
; 0.500000 0.100000 2.000000 4.000000 3.750000 0.625000
target triple = "x86_64-unknown-linux-gnu"
@a = global [6 x double] [double 1.0, double 2.0, double 5.0, double 8.0, double 2.0, double 3.0], align 16
@fmt = constant [31 x i8] c"%.6f %.6f %.6f %.6f %.6f %.6f\0A\00"
declare i32 @printf(ptr, ...)
define void @f(ptr %p, ptr %q) noinline {
  %p1 = getelementptr i8, ptr %p, i64 8
  %p2 = getelementptr i8, ptr %p, i64 16
  %p3 = getelementptr i8, ptr %p, i64 24
  %p4 = getelementptr i8, ptr %p, i64 32
  %p5 = getelementptr i8, ptr %p, i64 40
  %x = load double, ptr %p, align 8
  %y = load double, ptr %p1, align 8
  %z = load double, ptr %p2, align 8
  ; The second division takes the result of the first one.
  %d0 = fdiv double %x, %y
  %d1 = fdiv double %d0, %z
  store double %d0, ptr %p, align 8
  store double %d1, ptr %p1, align 8
  ; %q is %p1: this reads what was just stored there.
  %w = load double, ptr %q, align 8
  %u = load double, ptr %p3, align 8
  %v = load double, ptr %p4, align 8
  %e0 = fmul double %w, 20.0
  store double %e0, ptr %p2, align 8
  %e1 = fdiv double %u, %e0
  store double %e1, ptr %p3, align 8
  ; Lanes of [s, t] in the other order below.
  %t0 = load double, ptr %p5, align 8
  %s = fadd double %v, 0.5
  %t = fadd double %t0, 0.75
  %g0 = fmul double %t, %t
  %g1 = fmul double %s, %s
  %h0 = fdiv double %g0, %t
  %h1 = fdiv double %g1, 10.0
  store double %h0, ptr %p4, align 8
  store double %h1, ptr %p5, align 8
  ret void
}
define i32 @main() {
  call void @f(ptr @a, ptr getelementptr (i8, ptr @a, i64 8))
  %a0 = load double, ptr @a, align 8
  %a1 = load double, ptr getelementptr (i8, ptr @a, i64 8), align 8
  %a2 = load double, ptr getelementptr (i8, ptr @a, i64 16), align 8
  %a3 = load double, ptr getelementptr (i8, ptr @a, i64 24), align 8
  %a4 = load double, ptr getelementptr (i8, ptr @a, i64 32), align 8
  %a5 = load double, ptr getelementptr (i8, ptr @a, i64 40), align 8
  %r = call i32 (ptr, ...) @printf(ptr @fmt, double %a0, double %a1, double %a2, double %a3, double %a4, double %a5)
  ret i32 0
}
