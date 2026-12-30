; A `switch` that nothing reaches, in a loop: its block goes away, but the address of its jump table had gone out of the loop (-O0: a panic in emit.rs). Prints 45.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)

define i32 @sum(i32 %n, i16 %x) noinline {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %j, %next ]
  %s = phi i32 [ 0, %entry ], [ %t, %next ]
  br i1 false, label %dead, label %next
dead:
  switch i16 %x, label %d0 [
    i16 5, label %d1
    i16 0, label %d2
    i16 8, label %d2
    i16 13, label %d1
  ]
d1:
  br label %next
d2:
  br label %next
d0:
  br label %next
next:
  %a = phi i32 [ %i, %loop ], [ 7, %d1 ], [ 8, %d2 ], [ 9, %d0 ]
  %t = add i32 %s, %a
  %j = add i32 %i, 1
  %c = icmp slt i32 %j, %n
  br i1 %c, label %loop, label %end
end:
  ret i32 %t
}
define i32 @main() {
  %r = call i32 @sum(i32 10, i16 5)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %r)
  ret i32 0
}
