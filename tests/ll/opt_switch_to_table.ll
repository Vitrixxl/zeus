; Values without a formula: the last phase makes a table, whose index must be checked. Returns 0.
define i32 @f(i32 %x) noinline {
  switch i32 %x, label %d [
    i32 3, label %a
    i32 4, label %b
    i32 5, label %c
    i32 6, label %e
    i32 7, label %g
  ]
a:
  br label %j
b:
  br label %j
c:
  br label %j
e:
  br label %j
g:
  br label %j
d:
  br label %j
j:
  %v = phi i32 [ 1000003, %a ], [ 17, %b ], [ -5, %c ], [ 90001, %e ], [ 12345678, %g ], [ -1, %d ]
  ret i32 %v
}
define i32 @main() {
  %a = call i32 @f(i32 3)
  %b = call i32 @f(i32 7)
  %c = call i32 @f(i32 8)
  %d = call i32 @f(i32 2)
  %e = call i32 @f(i32 -2147483645)
  %a1 = sub i32 %a, 1000003
  %b1 = sub i32 %b, 12345678
  %c1 = add i32 %c, 1
  %d1 = add i32 %d, 1
  %e1 = add i32 %e, 1
  %o1 = or i32 %a1, %b1
  %o2 = or i32 %c1, %d1
  %o3 = or i32 %o1, %o2
  %o = or i32 %o3, %e1
  ret i32 %o
}
