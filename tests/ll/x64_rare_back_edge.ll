; The edge back to the top of a loop, taken rarely, brings the next value of a counter: it is no way out of the loop, and the next value is not made there from itself
; (x64, `way_out`).
@.f = private constant [7 x i8] c"%d %d\0A\00"
@d = global [8 x i8] c"aaaabaaa"
declare i32 @printf(ptr, ...)
define i32 @run(ptr %p, i64 %from, i32 %max) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ %from, %entry ], [ %n, %latch ]
  %k = phi i32 [ 0, %entry ], [ %m, %latch ]
  %q = getelementptr i8, ptr %p, i64 %i
  %c = load i8, ptr %q
  %same = icmp eq i8 %c, 97
  br i1 %same, label %latch, label %out
latch:
  %n = add i64 %i, 1
  %m = add i32 %k, 1
  %full = icmp ugt i32 %k, %max
  br i1 %full, label %out, label %loop, !prof !0
out:
  %r = phi i32 [ %k, %loop ], [ -1, %latch ]
  ret i32 %r
}
define i32 @main() {
  %a = call i32 @run(ptr @d, i64 0, i32 100)
  %b = call i32 @run(ptr @d, i64 1, i32 1)
  %x = call i32 (ptr, ...) @printf(ptr @.f, i32 %a, i32 %b)
  ret i32 0
}
!0 = !{!"branch_weights", i32 1000, i32 1}
