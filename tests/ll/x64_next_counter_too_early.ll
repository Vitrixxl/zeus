; The load of a[i], folded in the comparison of the loop's end, reads -8(base, next, 8); but the comparison also reads the old i, so `next = i + 1` was put after it, between `cmp` and `jcc`.
; From Rust's `v.into_iter().eq(0..n)`; found by rayon-core's tests. Published from 4ff4954 (02:02) to bfc9ea5, at every level.
; wanted: exit 5
target triple = "x86_64-pc-linux-gnu"
define i64 @f(ptr %a, ptr %end, i64 %n) noinline {
b0:
  br label %b1
b1:
  %p = phi ptr [ %a, %b0 ], [ %q, %b3 ]
  %i = phi i64 [ 0, %b0 ], [ %next, %b3 ]
  %c0 = icmp eq ptr %end, %p
  br i1 %c0, label %out, label %b2
b2:
  %c1 = icmp eq i64 %n, %i
  br i1 %c1, label %out, label %b3
b3:
  %at = getelementptr [8 x i8], ptr %a, i64 %i
  %x = load i64, ptr %at, align 8
  %c2 = icmp eq i64 %i, %x
  %next = add i64 %i, 1
  %q = getelementptr i8, ptr %p, i64 8
  br i1 %c2, label %b1, label %out
out:
  %r = phi i64 [ %i, %b1 ], [ %i, %b2 ], [ -1, %b3 ]
  ret i64 %r
}
@v = global [6 x i64] [i64 0, i64 1, i64 2, i64 3, i64 4, i64 5]
define i32 @main() {
  %r = call i64 @f(ptr @v, ptr getelementptr (i8, ptr @v, i64 40), i64 9)
  %t = trunc i64 %r to i32
  ret i32 %t
}
