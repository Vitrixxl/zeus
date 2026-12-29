; A chain of tests on %x becomes a switch, but the result of one test is still read after it, through a phi. Returns 0.
define i32 @f(i32 %x, i32 %y) noinline {
  %a = icmp eq i32 %x, 2
  br i1 %a, label %yes, label %n1
n1:
  %b = icmp eq i32 %x, 3
  br label %n2
n2:
  %p = phi i1 [ %b, %n1 ]
  br i1 %p, label %yes, label %n3
n3:
  %c = icmp eq i32 %x, 4
  br i1 %c, label %four, label %rest
yes:
  %q = phi i1 [ true, %0 ], [ %p, %n2 ]
  %z = add i32 %x, 2
  br label %join
four:
  br label %join
rest:
  %u = mul i32 %y, 7
  br label %join
join:
  %t = phi i1 [ %q, %yes ], [ %p, %four ], [ %p, %rest ]
  %v = phi i32 [ %z, %yes ], [ 100, %four ], [ %u, %rest ]
  %s = select i1 %t, i32 1000, i32 0
  %r = add i32 %s, %v
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @f(i32 2, i32 1)
  %b = call i32 @f(i32 3, i32 1)
  %c = call i32 @f(i32 4, i32 1)
  %d = call i32 @f(i32 5, i32 1)
  %a1 = sub i32 %a, 1004
  %b1 = sub i32 %b, 1005
  %c1 = sub i32 %c, 100
  %d1 = sub i32 %d, 7
  %o1 = or i32 %a1, %b1
  %o2 = or i32 %c1, %d1
  %o = or i32 %o1, %o2
  ret i32 %o
}
