; wanted: 40
; (clang -O3 has the same bug: it stops on a misaligned load.)
; nest: a load under a condition, made at every turn because the place is written anyway. Its alignment only held under the condition. Prints 40.
target triple = "x86_64-unknown-linux-gnu"
@a = global [44 x i32] zeroinitializer, align 16
@fmt = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define void @f(ptr %a) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %p = getelementptr i32, ptr %a, i64 %i
  %m = and i64 %i, 3
  %c = icmp eq i64 %m, 3
  br i1 %c, label %yes, label %next
yes:
  %x = load i32, ptr %p, align 16
  %x1 = xor i32 %x, 1
  br label %next
next:
  %y = phi i32 [ 1, %loop ], [ %x1, %yes ]
  store i32 %y, ptr %p, align 4
  %i1 = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %i1, 40
  br i1 %end, label %done, label %loop
done:
  ret void
}
define i32 @main() {
entry:
  call void @f(ptr getelementptr (i8, ptr @a, i64 4))
  br label %sum
sum:
  %j = phi i64 [ 0, %entry ], [ %j1, %sum ]
  %t = phi i32 [ 0, %entry ], [ %t1, %sum ]
  %pj = getelementptr i32, ptr @a, i64 %j
  %w = load i32, ptr %pj, align 4
  %t1 = add i32 %t, %w
  %j1 = add nuw nsw i64 %j, 1
  %f = icmp eq i64 %j1, 44
  br i1 %f, label %end, label %sum
end:
  %z = call i32 (ptr, ...) @printf(ptr @fmt, i32 %t1)
  ret i32 0
}
