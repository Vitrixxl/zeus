; Both results go away as @id gives back its argument. The first call is already void when the second one is looked at. Returns 5.
declare void @abort()
define internal ptr @id(ptr %p, i64 %n) noinline {
  %c = icmp eq i64 %n, 4
  br i1 %c, label %ok, label %bad
bad:
  call void @abort()
  unreachable
ok:
  ret ptr %p
}
define i32 @main(i32 %argc) {
  %v = alloca i32, align 4
  store i32 5, ptr %v, align 4
  %m = zext i32 %argc to i64
  %n = add i64 %m, 3
  %x = call ptr @id(ptr %v, i64 %n)
  %y = call ptr @id(ptr %x, i64 %n)
  %r = load i32, ptr %y, align 4
  ret i32 %r
}
