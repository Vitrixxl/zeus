; %x == 1 is tested before the switch, which has a case 1 too: that case goes, with its edge to %b. Returns 0.
define i32 @f(i64 %x) noinline {
  %c = icmp eq i64 %x, 1
  br i1 %c, label %a, label %s
s:
  switch i64 %x, label %d [
    i64 1, label %b
    i64 2, label %e
    i64 3, label %e
  ]
a:
  ret i32 10
b:
  %p = phi i32 [ 3, %s ]
  br label %d
e:
  ret i32 20
d:
  %q = phi i32 [ 30, %s ], [ %p, %b ]
  ret i32 %q
}
define i32 @main() {
  %a = call i32 @f(i64 1)
  %b = call i32 @f(i64 3)
  %c = call i32 @f(i64 9)
  %a1 = sub i32 %a, 10
  %b1 = sub i32 %b, 20
  %c1 = sub i32 %c, 30
  %o1 = or i32 %a1, %b1
  %o = or i32 %o1, %c1
  ret i32 %o
}
