; The block after a call that does not return loses its only way in: its phi must go with it, and with the phis it feeds. Returns 3.
declare void @exit(i32) noreturn nounwind
define i32 @f(i32 %x) noinline {
  %c = icmp eq i32 %x, 0
  br i1 %c, label %die, label %ok
die:
  call void @exit(i32 1) noreturn
  br label %after
after:
  %p = phi i32 [ 5, %die ]
  %d = icmp eq i32 %p, %x
  br i1 %d, label %a, label %join
a:
  br label %join
ok:
  %y = add i32 %x, 1
  br label %join
join:
  %r = phi i32 [ %p, %after ], [ 9, %a ], [ %y, %ok ]
  ret i32 %r
}
define i32 @main() {
  %r = call i32 @f(i32 2)
  ret i32 %r
}
