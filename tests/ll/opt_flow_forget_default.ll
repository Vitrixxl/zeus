; The default of the switch is not needed once its values come from a table; the blocks after it must know it is gone. Returns 0.
define i32 @f(i8 %x, ptr %p) noinline {
  %k = and i8 %x, 3
  switch i8 %k, label %never [
    i8 0, label %a
    i8 1, label %b
    i8 2, label %c
    i8 3, label %d
  ]
never:
  store i32 1, ptr %p
  %n = load i32, ptr %p
  %t = icmp eq i32 %n, 0
  br i1 %t, label %join, label %out
a:
  br label %join
b:
  br label %join
c:
  br label %join
d:
  br label %join
join:
  %v = phi i32 [ 10, %a ], [ 77, %b ], [ 3, %c ], [ 1234567, %d ], [ %n, %never ]
  br label %out
out:
  %r = phi i32 [ %v, %join ], [ 5, %never ]
  ret i32 %r
}
define i32 @main() {
  %p = alloca i32
  %a = call i32 @f(i8 4, ptr %p)
  %b = call i32 @f(i8 7, ptr %p)
  %a1 = sub i32 %a, 10
  %b1 = sub i32 %b, 1234567
  %o = or i32 %a1, %b1
  ret i32 %o
}
