; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-2381375-8/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-2381375-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define void @test(ptr %arr_10) {
  %1 = alloca i32, align 4
  br label %2

2:                                                ; preds = %21, %0
  %3 = icmp sge i64 0, 0
  br label %4

4:                                                ; preds = %8, %2
  %5 = load i16, ptr poison, align 2
  %6 = sext i16 %5 to i32
  %7 = icmp slt i32 %6, 0
  br i1 %7, label %8, label %21

8:                                                ; preds = %4
  %9 = load i8, ptr null, align 1
  %10 = sext i8 %9 to i64
  store i64 %10, ptr null, align 8
  %11 = load i16, ptr poison, align 2
  %12 = sext i16 %11 to i64
  %13 = getelementptr [25 x [25 x i64]], ptr %arr_10, i64 0, i64 %12
  %14 = load i32, ptr %1, align 4
  %15 = sext i32 %14 to i64
  %16 = getelementptr [25 x i64], ptr %13, i64 0, i64 %15
  store i64 0, ptr %16, align 8
  %17 = load i16, ptr poison, align 2
  %18 = sext i16 %17 to i32
  %19 = add i32 %18, 1
  %20 = trunc i32 %19 to i16
  store i16 %20, ptr poison, align 2
  br label %4

21:                                               ; preds = %4
  %22 = load i32, ptr %1, align 4
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr %1, align 4
  br label %2
}
