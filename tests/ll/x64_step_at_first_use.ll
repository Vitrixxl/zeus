; A pointer stepped by a constant and read at the old and the new place: in place, not through a copy (`steps::rebase`). A load right after the address that feeds it
; goes first (`steps::early`), so the dependency chain is not one instruction longer than it needs to be.
target triple = "x86_64-unknown-linux-gnu"
@t = global [32 x i8] c"abcdefghijklmnopqrstuvwxyz012345"
@.f = private constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @sum(ptr %p, i64 %n) noinline {
entry:
  %end = getelementptr i8, ptr %p, i64 %n
  br label %loop
loop:
  %q = phi ptr [ %p, %entry ], [ %q1, %loop ]
  %s = phi i32 [ 0, %entry ], [ %s2, %loop ]
  %a = load i8, ptr %q
  %q1 = getelementptr i8, ptr %q, i64 1
  %b = getelementptr i8, ptr %q, i64 2
  %c = load i8, ptr %b
  %za = zext i8 %a to i32
  %zc = zext i8 %c to i32
  %s1 = add i32 %s, %za
  %s2 = add i32 %s1, %zc
  %cond = icmp eq ptr %q1, %end
  br i1 %cond, label %done, label %loop
done:
  ret i32 %s2
}
define i32 @main() {
  %r = call i32 @sum(ptr @t, i64 20)
  %r1 = call i32 (ptr, ...) @printf(ptr @.f, i32 %r)
  ret i32 0
}
