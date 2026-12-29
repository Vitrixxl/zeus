; The case that returns at once (ss-bg-recursive, 5 % of its cycles): `movsd xmm0, 1.0; ret` for clang. Zeus jumped to a block that held only `ret`: the other
; way into it, which takes the frame down, had already got its copy, and one way in was taken for "it follows" (x64, `finish::duplicate_ends`).
define double @fib(double %n) {
  %c = fcmp olt double %n, 2.0
  br i1 %c, label %out, label %rec
rec:
  %a = fadd double %n, -2.0
  %x = call double @fib(double %a)
  %b = fadd double %n, -1.0
  %y = call double @fib(double %b)
  %s = fadd double %x, %y
  br label %out
out:
  %r = phi double [ 1.0, %0 ], [ %s, %rec ]
  ret double %r
}
