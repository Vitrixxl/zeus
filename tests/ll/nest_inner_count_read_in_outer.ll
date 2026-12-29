; nest: the inner loop runs len[i] times: iterations of the outer loop cannot go side by side (zlib, build_tree: bi_reverse inlined).
; RUN: exit code 0
target triple = "x86_64-unknown-linux-gnu"
@len = global [16 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 1, i32 3, i32 5, i32 7, i32 2, i32 4, i32 6, i32 8]
@out = global [16 x i32] zeroinitializer
define void @f(i64 %n) noinline {
entry:
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %p = getelementptr i32, ptr @len, i64 %i
  %l = load i32, ptr %p, align 4
  br label %inner
inner:
  %k = phi i32 [ %l, %outer ], [ %k1, %inner ]
  %c = phi i32 [ 77, %outer ], [ %c1, %inner ]
  %r = phi i32 [ 0, %outer ], [ %r2, %inner ]
  %b = and i32 %c, 1
  %r1 = or i32 %r, %b
  %c1 = lshr i32 %c, 1
  %r2 = shl i32 %r1, 1
  %k1 = add nsw i32 %k, -1
  %m = icmp sgt i32 %k, 1
  br i1 %m, label %inner, label %next
next:
  %q = getelementptr i32, ptr @out, i64 %i
  store i32 %r1, ptr %q, align 4
  %i1 = add nuw nsw i64 %i, 1
  %d = icmp ult i64 %i1, %n
  br i1 %d, label %outer, label %end
end:
  ret void
}
define i32 @main() {
  call void @f(i64 16)
  %a = load i32, ptr @out, align 4
  %b = load i32, ptr getelementptr (i32, ptr @out, i64 3), align 4
  %c = load i32, ptr getelementptr (i32, ptr @out, i64 7), align 4
  %x = icmp ne i32 %a, 1
  %y = icmp ne i32 %b, 11
  %z = icmp ne i32 %c, 178
  %t = or i1 %x, %y
  %u = or i1 %t, %z
  %e = zext i1 %u to i32
  ret i32 %e
}
