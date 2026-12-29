; The accumulator takes the value of the parameter at each level, base cases need not be neutral, and several calls can have
; different factors. Checked against the values the plain recursion gives. Returns 0.
define i32 @factorial(i32 %i) noinline {
  %c = icmp slt i32 %i, 2
  br i1 %c, label %base, label %go
base:
  ret i32 %i
go:
  %m = sub nsw i32 %i, 1
  %r = call i32 @factorial(i32 %m)
  %p = mul nsw i32 %i, %r
  ret i32 %p
}
; Two base cases, three recursive calls: two that add, one that subtracts and must stay a call.
define i32 @mix(i32 %n) noinline {
  %m = sub i32 %n, 1
  switch i32 %n, label %more [
    i32 0, label %zero
    i32 1, label %one
  ]
zero:
  ret i32 5
one:
  ret i32 11
more:
  %k = urem i32 %n, 3
  switch i32 %k, label %a [
    i32 1, label %b
    i32 2, label %s
  ]
a:
  %ra = call i32 @mix(i32 %m)
  %xa = add nsw i32 %ra, %n
  ret i32 %xa
b:
  %rb = call i32 @mix(i32 %m)
  %xb = add nsw i32 100, %rb
  ret i32 %xb
s:
  %rs = call i32 @mix(i32 %m)
  %xs = sub nsw i32 %n, %rs
  ret i32 %xs
}
; Floats: the order of the operations matters.
define double @sum(i32 %n, double %x) noinline {
  %c = icmp eq i32 %n, 0
  br i1 %c, label %base, label %go
base:
  ret double 1.0
go:
  %m = sub i32 %n, 1
  %y = fmul double %x, 3.0
  %r = call double @sum(i32 %m, double %y)
  %s = fadd double %r, %x
  ret double %s
}
define i32 @main() {
  %f = call i32 @factorial(i32 5)
  %f3 = call i32 @factorial(i32 3)
  %a = icmp ne i32 %f, 120
  %b = icmp ne i32 %f3, 6
; mix: 0 -> 5, 1 -> 11, 2 -> -9, 3 -> -6, 4 -> 94, 5 -> -89, 6 -> -83, 7 -> 17
  %m = call i32 @mix(i32 7)
  %c = icmp ne i32 %m, 17
  %x = call double @sum(i32 3, double 0.1)
  %d = fcmp une double %x, 0x4002666666666667
  %e = or i1 %a, %b
  %g = or i1 %e, %c
  %r = zext i1 %g to i32
  ret i32 %r
}
