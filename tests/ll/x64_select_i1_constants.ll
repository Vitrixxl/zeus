; select of i1 constants: true is 1 in a register, not -1.
; exit code 0 expected
define i1 @lt(double %a, double %b) noinline {
  %c = fcmp olt double %a, %b
  %r = select i1 %c, i1 true, i1 false
  ret i1 %r
}
define i1 @ge(double %a, double %b) noinline {
  %c = fcmp olt double %a, %b
  %r = select i1 %c, i1 false, i1 true
  ret i1 %r
}
define i32 @main() {
  %a = call i1 @lt(double 2.0, double 1.0)
  %b = call i1 @ge(double 1.0, double 2.0)
  %o = or i1 %a, %b
  %r = zext i1 %o to i32
  ret i32 %r
}
