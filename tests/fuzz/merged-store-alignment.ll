; Stores aligned on 16, 8, 16, 8: a vector store starting at offset 8 is only aligned on 8, movaps faults.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@a = global [43 x i64] zeroinitializer, align 16
@fmt = constant [10 x i8] c"%lld %lld\00"
declare i32 @printf(ptr, ...)
define void @fill() noinline {
entry:
  br label %head
head:
  %i = phi i64 [ 0, %entry ], [ %i4, %rest ]
  %p0 = getelementptr inbounds nuw [8 x i8], ptr @a, i64 %i
  store i64 7, ptr %p0, align 16
  %last = icmp eq i64 %i, 40
  br i1 %last, label %done, label %rest
rest:
  %i1 = or disjoint i64 %i, 1
  %p1 = getelementptr inbounds nuw [8 x i8], ptr @a, i64 %i1
  store i64 7, ptr %p1, align 8
  %i2 = or disjoint i64 %i, 2
  %p2 = getelementptr inbounds nuw [8 x i8], ptr @a, i64 %i2
  store i64 7, ptr %p2, align 16
  %i3 = or disjoint i64 %i, 3
  %p3 = getelementptr inbounds nuw [8 x i8], ptr @a, i64 %i3
  store i64 7, ptr %p3, align 8
  %i4 = add nuw nsw i64 %i, 4
  br label %head
done:
  ret void
}
define i32 @main() {
  call void @fill()
  %x = load i64, ptr getelementptr inbounds ([43 x i64], ptr @a, i64 0, i64 40)
  %y = load i64, ptr getelementptr inbounds ([43 x i64], ptr @a, i64 0, i64 41)
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i64 %x, i64 %y)
  ret i32 0
}
