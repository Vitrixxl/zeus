; A load that no loop changes, but that only runs when the inner loop does: it stays under that condition, and so must what is computed from it. The
; jam of the outer loop put the `and` before both loops. Prints
; 1 1 0 1.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@rows = global [12 x i8] c"\01\02\03\04\05\06\07\08\09\0A\0B\0C"
@seen = global i64 7
@tab = global [4 x i8] c"\00\03\02\05"
@.str = private constant [17 x i8] c"%lld %d %d %lld\0A\00"
define void @test(i1 %go, ptr %n, i64 %q) noinline {
b0:
  br label %b1
b1:
  %i = phi i8 [ 0, %b0 ], [ %i2, %b4 ]
  %c = icmp ult i8 %i, 12
  br i1 %c, label %b6, label %b5
b6:
  br i1 %go, label %b7, label %b5
b7:
  %a = load i64, ptr %n, align 8
  %b = trunc i64 %a to i8
  br label %b2
b2:
  %k = phi i8 [ %b, %b7 ], [ %k2, %b3 ]
  %d = icmp ult i8 %k, 12
  br i1 %d, label %b3, label %b4
b3:
  %j = zext i8 %i to i64
  %p = getelementptr [12 x i8], ptr @rows, i64 0, i64 %j
  %v = load i8, ptr %p, align 1
  %w = and i8 %v, 1
  store i8 %w, ptr %p, align 1
  %o = getelementptr [4 x i8], ptr @tab, i64 0, i64 %q
  %x = load i8, ptr %o, align 1
  %y = and i8 %x, 1
  %z = zext i8 %y to i64
  store i64 %z, ptr @seen, align 8
  %k2 = add i8 %k, 1
  br label %b2
b4:
  %i2 = add i8 %i, 1
  br label %b1
b5:
  ret void
}
define i32 @main() {
  %n = alloca i64, align 8
  store i64 3, ptr %n, align 8
  call void @test(i1 true, ptr %n, i64 1)
  %a = load i64, ptr @seen, align 8
  %b = load i8, ptr @rows, align 1
  %c = load i8, ptr getelementptr (i8, ptr @rows, i64 11), align 1
  store i64 1, ptr @seen, align 8
  store i64 200, ptr %n, align 8
  call void @test(i1 true, ptr %n, i64 1000000000000)
  %d = load i64, ptr @seen, align 8
  %e = zext i8 %b to i32
  %f = zext i8 %c to i32
  %g = call i32 (ptr, ...) @printf(ptr @.str, i64 %a, i32 %e, i32 %f, i64 %d)
  ret i32 0
}
declare i32 @printf(ptr, ...)
