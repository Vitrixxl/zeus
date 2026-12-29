; Two distances and their inverses, side by side, kept as scalars: nothing here starts a vector but the divisions and the square roots, which cost the
; same for one lane as for two. One divpd and one sqrtpd, no divsd: 13 % to 47 % on programs that compute forces between bodies.
declare double @llvm.sqrt.f64(double)
define double @two(ptr %a, ptr %b, ptr %c, double %dt) {
  %a1 = getelementptr i8, ptr %a, i64 8
  %b1 = getelementptr i8, ptr %b, i64 8
  %c1 = getelementptr i8, ptr %c, i64 8
  %ax = load double, ptr %a, align 8
  %ay = load double, ptr %a1, align 8
  %bx = load double, ptr %b, align 8
  %by = load double, ptr %b1, align 8
  %cx = load double, ptr %c, align 8
  %cy = load double, ptr %c1, align 8
  %dx = fsub double %ax, %bx
  %dy = fsub double %ay, %by
  %ex = fsub double %ax, %cx
  %ey = fsub double %ay, %cy
  %dx2 = fmul double %dx, %dx
  %dy2 = fmul double %dy, %dy
  %d2 = fadd double %dx2, %dy2
  %ex2 = fmul double %ex, %ex
  %ey2 = fmul double %ey, %ey
  %e2 = fadd double %ex2, %ey2
  %d = call double @llvm.sqrt.f64(double %d2)
  %e = call double @llvm.sqrt.f64(double %e2)
  %d3 = fmul double %d2, %d
  %e3 = fmul double %e2, %e
  %p = fdiv double %dt, %d3
  %q = fdiv double %dt, %e3
  %m = fmul double %p, %dx
  %n = fmul double %q, %ey
  %r = fsub double %m, %n
  ret double %r
}
