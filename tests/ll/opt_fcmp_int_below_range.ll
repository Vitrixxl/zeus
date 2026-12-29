; An unsigned integer never equals -1.5: comparing against a float below the range of the type. Returns 0.
define i32 @f(i16 %x) noinline {
  %y = uitofp i16 %x to float
  %a = fcmp oeq float %y, -1.5
  %b = fcmp olt float %y, -1.5
  %c = fcmp ole float %y, 70000.0
  %d = fcmp oeq float %y, 70000.0
  %e = fcmp une float %y, -1.5
  %a1 = zext i1 %a to i32
  %b1 = zext i1 %b to i32
  %c0 = xor i1 %c, true
  %c1 = zext i1 %c0 to i32
  %d1 = zext i1 %d to i32
  %e0 = xor i1 %e, true
  %e1 = zext i1 %e0 to i32
  %r1 = or i32 %a1, %b1
  %r2 = or i32 %c1, %d1
  %r3 = or i32 %r1, %r2
  %r = or i32 %r3, %e1
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @f(i16 0)
  %b = call i32 @f(i16 -1)
  %r = or i32 %a, %b
  ret i32 %r
}
