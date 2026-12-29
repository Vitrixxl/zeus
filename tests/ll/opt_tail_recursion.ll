; wanted: exit 42
; Two accumulating recursions, one of them deep enough to overflow the stack if it stays recursive. Returns 42.
define i64 @sum(i64 %n, ptr noalias %p) noinline {
  %c = icmp eq i64 %n, 0
  br i1 %c, label %end, label %go
go:
  %m = sub i64 %n, 1
  %r = call i64 @sum(i64 %m, ptr %p)
  %s = add i64 %n, %r
  br label %end
end:
  %v = phi i64 [ 0, %0 ], [ %s, %go ]
  ret i64 %v
}
define i32 @gcd(i32 %a, i32 %b) noinline {
  %z = icmp eq i32 %b, 0
  br i1 %z, label %end, label %go
go:
  %m = urem i32 %a, %b
  %r = call i32 @gcd(i32 %b, i32 %m)
  ret i32 %r
end:
  ret i32 %a
}
define i32 @main() {
  %x = call i64 @sum(i64 10000000, ptr null)
  %ok = icmp eq i64 %x, 50000005000000
  %g = call i32 @gcd(i32 294, i32 756)
  %r = select i1 %ok, i32 %g, i32 1
  ret i32 %r
}
