; A counter that only its own step and the test of its old value read starts one step lower: the value just made is compared right before the jump
; (x64: `shifts`). Bounds at both ends of the range, 32 and 64 bits, steps up and down, constant and variable starts. Prints the number of turns.
@fmt = private constant [6 x i8] c"%llu\0A\00"
declare i32 @printf(ptr, ...)
define i64 @up(i64 %s, i64 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i64 [ %s, %entry ], [ %j, %loop ]
  %t = phi i64 [ 0, %entry ], [ %u, %loop ]
  %u = add i64 %t, 3
  %j = add i64 %i, 1
  %c = icmp ult i64 %i, %n
  br i1 %c, label %loop, label %out
out:
  ret i64 %u
}
define i64 @down(i32 %s, i32 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i32 [ %s, %entry ], [ %j, %loop ]
  %t = phi i64 [ 0, %entry ], [ %u, %loop ]
  %u = add i64 %t, 3
  %j = add i32 %i, -7
  %c = icmp sgt i32 %i, %n
  br i1 %c, label %loop, label %out
out:
  ret i64 %u
}
define i64 @from_zero(i32 %n) noinline {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %j, %loop ]
  %t = phi i64 [ 0, %entry ], [ %u, %loop ]
  %u = add i64 %t, 3
  %j = add i32 %i, 1
  %c = icmp ult i32 %i, %n
  br i1 %c, label %loop, label %out
out:
  ret i64 %u
}
define void @show(i64 %x) {
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %x)
  ret void
}
define i32 @main() {
  %a = call i64 @up(i64 0, i64 5)
  call void @show(i64 %a)
  %b = call i64 @up(i64 -3, i64 -1)
  call void @show(i64 %b)
  %c = call i64 @up(i64 9, i64 5)
  call void @show(i64 %c)
  %d = call i64 @down(i32 -2147483641, i32 -2147483648)
  call void @show(i64 %d)
  %e = call i64 @down(i32 20, i32 -20)
  call void @show(i64 %e)
  %f = call i64 @down(i32 -2147483648, i32 2147483647)
  call void @show(i64 %f)
  %g = call i64 @from_zero(i32 0)
  call void @show(i64 %g)
  %h = call i64 @from_zero(i32 17)
  call void @show(i64 %h)
  ret i32 0
}
