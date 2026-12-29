; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-9/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-1534661-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define void @test() {
  %1 = alloca i64, align 8
  br label %2

2:                                                ; preds = %13, %0
  store i8 0, ptr null, align 1
  br label %3

3:                                                ; preds = %7, %2
  %4 = load i8, ptr null, align 1
  %5 = zext i8 %4 to i32
  %6 = icmp slt i32 %5, 63
  br i1 %6, label %7, label %13

7:                                                ; preds = %3
  %8 = load i64, ptr %1, align 8
  %9 = getelementptr [63 x [63 x i64]], ptr null, i64 0, i64 %8
  %10 = load i8, ptr null, align 1
  %11 = zext i8 %10 to i64
  %12 = getelementptr [63 x i64], ptr %9, i64 0, i64 %11
  store i64 0, ptr %12, align 8
  br label %3

13:                                               ; preds = %3
  %14 = load i64, ptr %1, align 8
  %15 = add i64 %14, 1
  store i64 %15, ptr %1, align 8
  br label %2
}
