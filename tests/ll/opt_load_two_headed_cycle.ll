; A cycle entered in two places, one of which goes away: the load in %latch must still see what %other brings (opt called it dead: a phi without all
; its entries, or the value of the other path alone).
@m = global i32 0
@fmt = private constant [4 x i8] c"%d\0A\00"
declare i32 @printf(ptr, ...)
define internal i32 @count(i32 %zero, i32 %n, ptr %p) noinline {
  %never = icmp ne i32 %zero, 0
  br i1 %never, label %other, label %first
first:
  store i32 20, ptr %p, align 4
  br label %latch
other:
  %k = phi i32 [ 0, %0 ], [ %j, %latch ]
  %o = load i32, ptr %p, align 4
  %o3 = mul i32 %o, 3
  store i32 %o3, ptr %p, align 4
  br label %latch
latch:
  %i = phi i32 [ 0, %first ], [ %k, %other ]
  %v = load i32, ptr %p, align 4
  %w = add i32 %v, 1
  store i32 %w, ptr %p, align 4
  %j = add i32 %i, 1
  %c = icmp ult i32 %j, %n
  br i1 %c, label %other, label %end
end:
  ret i32 %w
}
; The random program it was found with, reduced. Never called: `--verify` refused what opt made of it.
define i32 @reduced() {
  %1 = call ptr @reduced_too(i32 0)
  ret i32 0
}

define internal ptr @reduced_too(i32 %0) {
  br label %2

2:                                                ; preds = %4, %4, %1
  %3 = icmp ule i32 %0, 0
  br i1 %3, label %4, label %7

4:                                                ; preds = %2
  %5 = load ptr, ptr null, align 8
  store i32 0, ptr %5, align 4
  store i32 20, ptr poison, align 4
  %6 = load i32, ptr poison, align 4
  switch i32 %6, label %12 [
    i32 0, label %2
    i32 10, label %2
    i32 8, label %7
    i32 20, label %9
  ]

7:                                                ; preds = %4, %2
  br label %8

8:                                                ; preds = %9, %7
  store i64 0, ptr poison, align 8
  br label %9

9:                                                ; preds = %8, %4
  %10 = load i32, ptr null, align 4
  %11 = add i32 %10, 1
  store i32 %11, ptr null, align 4
  br label %8

12:                                               ; preds = %4
  ret ptr null
}
define i32 @main() {
  %a = call i32 @count(i32 0, i32 1, ptr @m)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a)
  %b = call i32 @count(i32 0, i32 5, ptr @m)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %b)
  ret i32 0
}
