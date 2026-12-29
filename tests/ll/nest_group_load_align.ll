; nest: the fields of a structure are read by vectors that start at the first field (@a + 12, align 4), not at the one read first (align 16). Prints 1770.
target triple = "x86_64-unknown-linux-gnu"
@a = global [260 x i32] zeroinitializer, align 16
@o = global [60 x i32] zeroinitializer, align 16
@fmt = constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define void @f(ptr noalias %a, ptr noalias %o) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %s = shl nuw nsw i64 %i, 4
  %q = getelementptr i8, ptr %a, i64 %s
  %p1 = getelementptr i8, ptr %q, i64 16
  %x1 = load i32, ptr %p1, align 16
  %p0 = getelementptr i8, ptr %q, i64 12
  %x0 = load i32, ptr %p0, align 4
  %p2 = getelementptr i8, ptr %q, i64 20
  %x2 = load i32, ptr %p2, align 4
  %p3 = getelementptr i8, ptr %q, i64 24
  %x3 = load i32, ptr %p3, align 8
  %y0 = add i32 %x0, %x1
  %y1 = xor i32 %x2, %x3
  %y2 = sub i32 %y0, %y1
  %y3 = add i32 %y2, %x2
  %y = xor i32 %y3, %x0
  %r = getelementptr i32, ptr %o, i64 %i
  store i32 %y, ptr %r, align 4
  %i1 = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %i1, 60
  br i1 %end, label %done, label %loop
done:
  ret void
}
define i32 @main() {
entry:
  br label %set
set:
  %k = phi i64 [ 0, %entry ], [ %k1, %set ]
  %pk = getelementptr [4 x i32], ptr @a, i64 %k
  %pk1 = getelementptr i8, ptr %pk, i64 16
  %v = trunc i64 %k to i32
  store i32 %v, ptr %pk1, align 16
  %k1 = add nuw nsw i64 %k, 1
  %e = icmp eq i64 %k1, 60
  br i1 %e, label %go, label %set
go:
  call void @f(ptr @a, ptr @o)
  br label %sum
sum:
  %j = phi i64 [ 0, %go ], [ %j1, %sum ]
  %t = phi i32 [ 0, %go ], [ %t1, %sum ]
  %pj = getelementptr i32, ptr @o, i64 %j
  %w = load i32, ptr %pj, align 4
  %t1 = add i32 %t, %w
  %j1 = add nuw nsw i64 %j, 1
  %f = icmp eq i64 %j1, 60
  br i1 %f, label %end, label %sum
end:
  %z = call i32 (ptr, ...) @printf(ptr @fmt, i32 %t1)
  ret i32 0
}
