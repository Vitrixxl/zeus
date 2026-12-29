; loops (unroll): two short loops in a row, both unrolled. `0 - (0 - x)` in the copy of the second is x, a value of the first that nothing read
; out of it before: it kept the name of an instruction that was gone (panic in dce.rs, yarpgen 1560106996). Prints -5 23.
target triple = "x86_64-pc-linux-gnu"
@s = global i8 0
@fmt = constant [7 x i8] c"%d %d\0A\00"
declare i32 @printf(ptr, ...)
define i64 @test(i8 %x) noinline {
  br label %one
one:
  %i = phi i64 [ 0, %0 ], [ %i1, %one ]
  %a = phi i8 [ %x, %0 ], [ %b, %one ]
  %b = sub i8 0, %a
  %i1 = add i64 %i, 1
  %c = icmp ult i64 %i, 22
  br i1 %c, label %one, label %two
two:
  %j = phi i64 [ %j1, %two ], [ 0, %one ]
  %d = phi i8 [ %e, %two ], [ %b, %one ]
  %e = sub i8 0, %d
  %j1 = add nsw i64 %j, 1
  %f = icmp ult i64 %j, 22
  br i1 %f, label %two, label %end
end:
  store i8 %d, ptr @s, align 1
  ret i64 %j1
}
define i32 @main() {
  %n = call i64 @test(i8 5)
  %m = trunc i64 %n to i32
  %v = load i8, ptr @s
  %w = sext i8 %v to i32
  %p = call i32 (ptr, ...) @printf(ptr @fmt, i32 %w, i32 %m)
  ret i32 0
}
