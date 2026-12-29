; nest: four neighbouring stores become vectors that start at the least aligned one (@a + 8 here), not at the one written last (align 16). Prints 7 0.
target triple = "x86_64-unknown-linux-gnu"
@a = global [43 x i64] zeroinitializer, align 16
@fmt = constant [11 x i8] c"%lld %lld\0A\00"
declare i32 @printf(ptr, ...)
define void @fill() noinline {
entry:
  br label %head
head:
  %i = phi i64 [ 0, %entry ], [ %i4, %rest ]
  %p0 = getelementptr [8 x i8], ptr @a, i64 %i
  store i64 7, ptr %p0, align 16
  %last = icmp eq i64 %i, 40
  br i1 %last, label %done, label %rest
rest:
  %i1 = or disjoint i64 %i, 1
  %p1 = getelementptr [8 x i8], ptr @a, i64 %i1
  store i64 7, ptr %p1, align 8
  %i2 = or disjoint i64 %i, 2
  %p2 = getelementptr [8 x i8], ptr @a, i64 %i2
  store i64 7, ptr %p2, align 16
  %i3 = or disjoint i64 %i, 3
  %p3 = getelementptr [8 x i8], ptr @a, i64 %i3
  store i64 7, ptr %p3, align 8
  %i4 = add nuw nsw i64 %i, 4
  br label %head
done:
  ret void
}
define i32 @main() {
  call void @fill()
  %x = load i64, ptr getelementptr (i8, ptr @a, i64 320)
  %y = load i64, ptr getelementptr (i8, ptr @a, i64 328)
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i64 %x, i64 %y)
  ret i32 0
}
