; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-11/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define i32 @func_1() {
  %1 = call ptr @func_12(i32 0)
  ret i32 0
}

define internal ptr @func_12(i32 %0) {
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
