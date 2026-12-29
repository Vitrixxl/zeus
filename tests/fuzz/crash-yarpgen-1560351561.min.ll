; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-358802-9/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-358802-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #0

define void @test(i64 %0, ptr %1, ptr %arr_8) {
  %3 = alloca i32, align 4
  br label %4

4:                                                ; preds = %21, %2
  call void @llvm.lifetime.start.p0(ptr poison)
  br label %5

5:                                                ; preds = %8, %4
  %6 = load i64, ptr poison, align 8
  %7 = icmp ult i64 %6, %0
  br i1 %7, label %8, label %21

8:                                                ; preds = %5
  %9 = load i32, ptr %3, align 4
  %10 = sext i32 %9 to i64
  %11 = getelementptr [19 x i8], ptr %1, i64 0, i64 %10
  %12 = load i8, ptr %11, align 1
  %13 = sext i8 %12 to i32
  store i32 %13, ptr null, align 4
  %14 = load i64, ptr poison, align 8
  %15 = getelementptr [19 x [19 x [19 x i8]]], ptr %arr_8, i64 0, i64 %14
  %16 = load i32, ptr %3, align 4
  %17 = sext i32 %16 to i64
  %18 = getelementptr [19 x [19 x i8]], ptr %15, i64 0, i64 %17
  store i8 0, ptr %18, align 1
  %19 = load i64, ptr poison, align 8
  %20 = add i64 %19, 1
  store i64 %20, ptr poison, align 8
  br label %5

21:                                               ; preds = %5
  %22 = load i32, ptr %3, align 4
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr %3, align 4
  br label %4
}

attributes #0 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
