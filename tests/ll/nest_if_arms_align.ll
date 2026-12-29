; nest: a store on each side of a condition, made one: the address is aligned on 32 only when the second one runs, one time in eight. Prints 1210.
target triple = "x86_64-unknown-linux-gnu"
@a = global [44 x i32] zeroinitializer, align 32
@d = global [40 x i32] zeroinitializer, align 16
@fmt = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define void @f(ptr noalias %a, ptr noalias %b, ptr noalias %d) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %q = getelementptr i32, ptr %b, i64 %i
  %x = load i32, ptr %q, align 4
  %p = getelementptr i32, ptr %a, i64 %i
  %m = and i64 %i, 7
  %c = icmp ne i64 %m, 7
  br i1 %c, label %yes, label %no
yes:
  %x1 = add i32 %x, 30
  store i32 %x1, ptr %p, align 4
  %di = getelementptr i32, ptr %d, i64 %i
  store i32 1, ptr %di, align 4
  br label %next
no:
  %x2 = xor i32 %x, 32
  store i32 %x2, ptr %p, align 32
  br label %next
next:
  %i1 = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %i1, 40
  br i1 %end, label %done, label %loop
done:
  ret void
}
@b = global [40 x i32] zeroinitializer, align 16
define i32 @main() {
entry:
  call void @f(ptr getelementptr (i8, ptr @a, i64 4), ptr @b, ptr @d)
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
