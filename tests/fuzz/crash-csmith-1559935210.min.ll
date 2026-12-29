; ModuleID = '<bc file>'
source_filename = "/home/vitrix/dev/zeus/target/bench/fuzz/reduce-1359834-5/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define i32 @func_1(i1 %0) {
  %2 = alloca i32, align 4
  %3 = icmp ne i32 1, 0
  br i1 %3, label %4, label %5

4:                                                ; preds = %1
  ret i32 0

5:                                                ; preds = %1
  %6 = trunc i64 0 to i32
  store i32 %6, ptr %2, align 4
  br i1 %0, label %7, label %8

7:                                                ; preds = %5
  store i32 0, ptr %2, align 4
  br label %12

8:                                                ; preds = %5
  br i1 %0, label %.critedge, label %9

9:                                                ; preds = %8
  br label %10

10:                                               ; preds = %11, %9
  br i1 %0, label %11, label %12

.critedge:                                        ; preds = %8
  br label %11

11:                                               ; preds = %.critedge, %10
  br label %10

12:                                               ; preds = %10, %7
  %13 = load i32, ptr %2, align 4
  ret i32 %13
}
