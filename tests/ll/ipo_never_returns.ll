; Once @die is inlined, nothing leads to %join any more: phis must forget it. Returns 9.
declare void @exit(i32)
define internal ptr @die() {
  call void @exit(i32 1)
  unreachable
}
define internal i32 @f(i1 %c, ptr %q) {
  br i1 %c, label %a, label %b
a:
  %p = call ptr @die()
  br label %join
join:
  %z = phi ptr [ %p, %a ]
  br label %b
b:
  %r = phi ptr [ %z, %join ], [ %q, %0 ]
  %v = load i32, ptr %r, align 4
  ret i32 %v
}
define i32 @main(i32 %argc) {
  %v = alloca i32, align 4
  store i32 9, ptr %v, align 4
  %c = icmp eq i32 %argc, 100
  %r = call i32 @f(i1 %c, ptr %v)
  ret i32 %r
}
