; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-358802-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #0

define i16 @func_1(i64 %0, i32 %1, i1 %2) {
  %4 = alloca i64, align 8
  br label %5

5:                                                ; preds = %32, %3
  br label %6

6:                                                ; preds = %33, %5
  br label %7

7:                                                ; preds = %29, %6
  %8 = load ptr, ptr null, align 8
  br label %9

9:                                                ; preds = %24, %7
  %10 = icmp ne i32 0, 0
  br i1 %2, label %11, label %12

11:                                               ; preds = %9
  call void @llvm.lifetime.start.p0(ptr poison)
  br label %13

12:                                               ; preds = %9
  br label %13

13:                                               ; preds = %12, %11
  br label %14

14:                                               ; preds = %20, %13
  %15 = load i64, ptr %4, align 8
  %16 = icmp ult i64 %15, 1
  br i1 %16, label %17, label %21

17:                                               ; preds = %14
  store i32 1, ptr poison, align 4
  br label %18

18:                                               ; preds = %17
  %19 = load i32, ptr poison, align 4
  switch i32 %19, label %22 [
    i32 0, label %20
  ]

20:                                               ; preds = %18
  store i64 0, ptr %4, align 8
  br label %14

21:                                               ; preds = %14
  store i32 18, ptr poison, align 4
  br label %22

22:                                               ; preds = %21, %18
  %23 = load i32, ptr poison, align 4
  switch i32 %23, label %26 [
    i32 0, label %24
    i32 18, label %25
  ]

24:                                               ; preds = %22
  br label %9

25:                                               ; preds = %22
  store i32 0, ptr poison, align 4
  br label %26

26:                                               ; preds = %25, %22
  call void @llvm.lifetime.end.p0(ptr %4)
  %27 = load i32, ptr poison, align 4
  switch i32 %27, label %32 [
    i32 0, label %28
    i32 11, label %29
    i32 9, label %30
  ]

28:                                               ; preds = %26
  br label %29

29:                                               ; preds = %28, %26
  br label %7

30:                                               ; preds = %26
  br label %31

31:                                               ; preds = %31, %30
  br label %31

32:                                               ; preds = %26
  switch i32 0, label %44 [
    i32 5, label %5
    i32 6, label %34
    i32 8, label %33
  ]

33:                                               ; preds = %32
  br label %6

34:                                               ; preds = %32
  br label %35

35:                                               ; preds = %34
  br label %36

36:                                               ; preds = %35
  br label %37

37:                                               ; preds = %40, %36
  br label %38

38:                                               ; preds = %37
  switch i32 0, label %39 [
  ]

39:                                               ; preds = %38
  br i1 false, label %40, label %41

40:                                               ; preds = %39
  br label %37

41:                                               ; preds = %39
  switch i32 0, label %42 [
  ]

42:                                               ; preds = %41
  switch i32 0, label %44 [
    i32 0, label %43
  ]

43:                                               ; preds = %42
  ret i16 0

44:                                               ; preds = %42, %32
  ret i16 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #0

attributes #0 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
