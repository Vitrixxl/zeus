; nest: a store on each side of a condition, made one: it must not keep only the type (TBAA) of the side that never runs here, or nothing says that it meets the
; load of the next turn. Prints 40.
target triple = "x86_64-unknown-linux-gnu"
@a = global [44 x i32] zeroinitializer, align 16
@c = global [40 x i32] zeroinitializer, align 16
@d = global [40 x i32] zeroinitializer, align 16
@fmt = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define void @f(ptr %q, ptr %p, ptr noalias %c, ptr noalias %d) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %qi = getelementptr i32, ptr %q, i64 %i
  %x = load i32, ptr %qi, align 4, !tbaa !0
  %pi = getelementptr i32, ptr %p, i64 %i
  %ci = getelementptr i32, ptr %c, i64 %i
  %w = load i32, ptr %ci, align 4
  %t = icmp eq i32 %w, 0
  br i1 %t, label %yes, label %no
yes:
  %x1 = add i32 %x, 1
  store i32 %x1, ptr %pi, align 4, !tbaa !0
  %di = getelementptr i32, ptr %d, i64 %i
  store i32 1, ptr %di, align 4
  br label %next
no:
  store i32 7, ptr %pi, align 4, !tbaa !2
  br label %next
next:
  %i1 = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %i1, 40
  br i1 %end, label %done, label %loop
done:
  ret void
}
define i32 @main() {
  call void @f(ptr @a, ptr getelementptr (i8, ptr @a, i64 4), ptr @c, ptr @d)
  %x = load i32, ptr getelementptr (i8, ptr @a, i64 160), align 4
  %z = call i32 (ptr, ...) @printf(ptr @fmt, i32 %x)
  ret i32 0
}
!0 = !{!1, !1, i64 0}
!1 = !{!"int", !4, i64 0}
!2 = !{!3, !3, i64 0}
!3 = !{!"float", !4, i64 0}
!4 = !{!"root"}
