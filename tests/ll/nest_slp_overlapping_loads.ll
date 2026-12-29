; nest: a[i] * a[i + 1] on four lanes reads twice, one element apart. The second read must stay between the stores that its own lanes are between: in
; @between, a[4] is read, then written, before the other lanes are read. Prints 2 6 12 20 7 / 2 6 12 20 1000.
target triple = "x86_64-unknown-linux-gnu"
@a = global [8 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8], align 16
@b = global [8 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8], align 16
@o = global [8 x i32] zeroinitializer, align 16
@fmt = constant [16 x i8] c"%d %d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define void @plain(ptr noalias %a, ptr noalias %o) noinline {
  %p1 = getelementptr i8, ptr %a, i64 4
  %p2 = getelementptr i8, ptr %a, i64 8
  %p3 = getelementptr i8, ptr %a, i64 12
  %p4 = getelementptr i8, ptr %a, i64 16
  %o1 = getelementptr i8, ptr %o, i64 4
  %o2 = getelementptr i8, ptr %o, i64 8
  %o3 = getelementptr i8, ptr %o, i64 12
  %x0 = load i32, ptr %a, align 4
  %x1 = load i32, ptr %p1, align 4
  %x2 = load i32, ptr %p2, align 4
  %x3 = load i32, ptr %p3, align 4
  %x4 = load i32, ptr %p4, align 4
  %m0 = mul i32 %x0, %x1
  %m1 = mul i32 %x1, %x2
  %m2 = mul i32 %x2, %x3
  %m3 = mul i32 %x3, %x4
  store i32 %m0, ptr %o, align 4
  store i32 %m1, ptr %o1, align 4
  store i32 %m2, ptr %o2, align 4
  store i32 %m3, ptr %o3, align 4
  store i32 7, ptr %p1, align 4
  ret void
}
define void @between(ptr %a, ptr noalias %o) noinline {
  %p1 = getelementptr i8, ptr %a, i64 4
  %p2 = getelementptr i8, ptr %a, i64 8
  %p3 = getelementptr i8, ptr %a, i64 12
  %p4 = getelementptr i8, ptr %a, i64 16
  %o1 = getelementptr i8, ptr %o, i64 4
  %o2 = getelementptr i8, ptr %o, i64 8
  %o3 = getelementptr i8, ptr %o, i64 12
  %x4 = load i32, ptr %p4, align 4
  store i32 1000, ptr %p4, align 4
  %x0 = load i32, ptr %a, align 4
  %x1 = load i32, ptr %p1, align 4
  %x2 = load i32, ptr %p2, align 4
  %x3 = load i32, ptr %p3, align 4
  %m0 = mul i32 %x0, %x1
  %m1 = mul i32 %x1, %x2
  %m2 = mul i32 %x2, %x3
  %m3 = mul i32 %x3, %x4
  store i32 %m0, ptr %o, align 4
  store i32 %m1, ptr %o1, align 4
  store i32 %m2, ptr %o2, align 4
  store i32 %m3, ptr %o3, align 4
  ret void
}
define void @show(ptr %x) noinline {
  %o0 = load i32, ptr @o, align 4
  %o1 = load i32, ptr getelementptr (i8, ptr @o, i64 4), align 4
  %o2 = load i32, ptr getelementptr (i8, ptr @o, i64 8), align 4
  %o3 = load i32, ptr getelementptr (i8, ptr @o, i64 12), align 4
  %l = load i32, ptr %x, align 4
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %o0, i32 %o1, i32 %o2, i32 %o3, i32 %l)
  ret void
}
define i32 @main() {
  call void @plain(ptr @a, ptr @o)
  call void @show(ptr getelementptr (i8, ptr @a, i64 4))
  call void @between(ptr @b, ptr @o)
  call void @show(ptr getelementptr (i8, ptr @b, i64 16))
  ret i32 0
}
