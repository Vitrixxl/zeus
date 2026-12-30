; Blocks found dead during a walk, that a load still looked at to know where its value comes from: the compiler stopped. Found by csmith 2177162695.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
define i8 @func_1(i1 %0, i32 %1) {
  %3 = icmp ne i64 1, 0
  br i1 %3, label %4, label %5
4:
  br label %14
5:
  switch i32 %1, label %11 [
    i32 0, label %6
    i32 51, label %7
  ]
6:
  br label %7
7:
  br i1 %0, label %8, label %9
8:
  switch i32 %1, label %11 [
    i32 29, label %5
    i32 51, label %7
  ]
9:
  br i1 %0, label %6, label %10
10:
  store i16 0, ptr null, align 2
  br label %11
11:
  switch i32 0, label %14 [
    i32 0, label %12
  ]
12:
  %13 = load i64, ptr null, align 8
  store i64 %13, ptr null, align 8
  br label %14
14:
  ret i8 0
}
define i32 @main() {
  %a = call i8 @func_1(i1 true, i32 0)
  %b = zext i8 %a to i32
  %c = call i32 @putchar(i32 48)
  %d = call i32 @putchar(i32 10)
  ret i32 %b
}
declare i32 @putchar(i32)
