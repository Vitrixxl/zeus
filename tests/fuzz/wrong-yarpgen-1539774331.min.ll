; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-22/best.ll'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8
@var_0 = global i8 0, align 1
@var_2 = global i16 -21508, align 2
@var_3 = global i32 1014412710, align 4
@var_5 = global i32 1837924107, align 4
@var_6 = global i8 29, align 1
@var_7 = global i32 61477948, align 4
@var_8 = global i16 -5689, align 2
@var_9 = global i64 -997578919015072931, align 8
@var_10 = global i8 0, align 1
@var_11 = global i64 -4776365309200129953, align 8
@var_12 = global i32 -1183399673, align 4
@zero = global i32 0, align 4
@.str = constant [6 x i8] c"%llu\0A\00", align 1
@var_13 = global i32 -2098217641, align 4
@var_14 = global i64 -2370138743896215007, align 8
@var_15 = global i16 8693, align 2
@var_16 = global i32 1549540064, align 4
@var_17 = global i8 100, align 1
@arr_11 = global [23 x [23 x [23 x i64]]] zeroinitializer, align 16
@var_18 = global i16 967, align 2
@var_19 = global i32 218767958, align 4
@var_20 = global i64 3385408315814893845, align 8
@var_21 = global i64 -630057115443109871, align 8

; Function Attrs: nounwind sspstrong uwtable
define void @hash(ptr noundef %0, i64 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8, !tbaa !9
  store i64 %1, ptr %4, align 8, !tbaa !12
  %5 = load i64, ptr %4, align 8, !tbaa !12
  %6 = add i64 %5, 2654435769
  %7 = load ptr, ptr %3, align 8, !tbaa !9
  %8 = load i64, ptr %7, align 8, !tbaa !12
  %9 = shl i64 %8, 6
  %10 = add i64 %6, %9
  %11 = load ptr, ptr %3, align 8, !tbaa !9
  %12 = load i64, ptr %11, align 8, !tbaa !12
  %13 = lshr i64 %12, 2
  %14 = add i64 %10, %13
  %15 = load ptr, ptr %3, align 8, !tbaa !9
  %16 = load i64, ptr %15, align 8, !tbaa !12
  %17 = xor i64 %16, %14
  store i64 %17, ptr %15, align 8, !tbaa !12
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define void @init() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %5

5:                                                ; preds = %39, %0
  %6 = load i64, ptr %1, align 8, !tbaa !14
  %7 = icmp ult i64 %6, 23
  br i1 %7, label %9, label %8

8:                                                ; preds = %5
  store i32 2, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %42

9:                                                ; preds = %5
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i64 0, ptr %3, align 8, !tbaa !14
  br label %10

10:                                               ; preds = %35, %9
  %11 = load i64, ptr %3, align 8, !tbaa !14
  %12 = icmp ult i64 %11, 23
  br i1 %12, label %14, label %13

13:                                               ; preds = %10
  store i32 5, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %38

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i64 0, ptr %4, align 8, !tbaa !14
  br label %15

15:                                               ; preds = %31, %14
  %16 = load i64, ptr %4, align 8, !tbaa !14
  %17 = icmp ult i64 %16, 23
  br i1 %17, label %19, label %18

18:                                               ; preds = %15
  store i32 8, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %34

19:                                               ; preds = %15
  %20 = load i64, ptr %3, align 8, !tbaa !14
  %21 = urem i64 %20, 2
  %22 = icmp eq i64 %21, 0
  %23 = zext i1 %22 to i64
  %24 = select i1 %22, i64 7205475402292591793, i64 7399226678987790642
  %25 = load i64, ptr %1, align 8, !tbaa !14
  %26 = getelementptr inbounds nuw [23 x [23 x [23 x i64]]], ptr @arr_11, i64 0, i64 %25
  %27 = load i64, ptr %3, align 8, !tbaa !14
  %28 = getelementptr inbounds nuw [23 x [23 x i64]], ptr %26, i64 0, i64 %27
  %29 = load i64, ptr %4, align 8, !tbaa !14
  %30 = getelementptr inbounds nuw [23 x i64], ptr %28, i64 0, i64 %29
  store i64 %24, ptr %30, align 8, !tbaa !12
  br label %31

31:                                               ; preds = %19
  %32 = load i64, ptr %4, align 8, !tbaa !14
  %33 = add i64 %32, 1
  store i64 %33, ptr %4, align 8, !tbaa !14
  br label %15, !llvm.loop !16

34:                                               ; preds = %18
  br label %35

35:                                               ; preds = %34
  %36 = load i64, ptr %3, align 8, !tbaa !14
  %37 = add i64 %36, 1
  store i64 %37, ptr %3, align 8, !tbaa !14
  br label %10, !llvm.loop !18

38:                                               ; preds = %13
  br label %39

39:                                               ; preds = %38
  %40 = load i64, ptr %1, align 8, !tbaa !14
  %41 = add i64 %40, 1
  store i64 %41, ptr %1, align 8, !tbaa !14
  br label %5, !llvm.loop !19

42:                                               ; preds = %8
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind sspstrong uwtable
define void @checksum() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = load i32, ptr @var_13, align 4, !tbaa !20
  %6 = zext i32 %5 to i64
  call void @hash(ptr noundef @seed, i64 noundef %6)
  %7 = load i64, ptr @var_14, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %7)
  %8 = load i16, ptr @var_15, align 2, !tbaa !21
  %9 = zext i16 %8 to i64
  call void @hash(ptr noundef @seed, i64 noundef %9)
  %10 = load i32, ptr @var_16, align 4, !tbaa !20
  %11 = sext i32 %10 to i64
  call void @hash(ptr noundef @seed, i64 noundef %11)
  %12 = load i8, ptr @var_17, align 1, !tbaa !23
  %13 = zext i8 %12 to i64
  call void @hash(ptr noundef @seed, i64 noundef %13)
  %14 = load i16, ptr @var_18, align 2, !tbaa !21
  %15 = zext i16 %14 to i64
  call void @hash(ptr noundef @seed, i64 noundef %15)
  %16 = load i32, ptr @var_19, align 4, !tbaa !20
  %17 = zext i32 %16 to i64
  call void @hash(ptr noundef @seed, i64 noundef %17)
  %18 = load i64, ptr @var_20, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %18)
  %19 = load i64, ptr @var_21, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %19)
  call void @llvm.lifetime.start.p0(ptr %1) #3
  store i64 0, ptr %1, align 8, !tbaa !14
  br label %20

20:                                               ; preds = %50, %0
  %21 = load i64, ptr %1, align 8, !tbaa !14
  %22 = icmp ult i64 %21, 23
  br i1 %22, label %24, label %23

23:                                               ; preds = %20
  store i32 2, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %1) #3
  br label %53

24:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i64 0, ptr %3, align 8, !tbaa !14
  br label %25

25:                                               ; preds = %46, %24
  %26 = load i64, ptr %3, align 8, !tbaa !14
  %27 = icmp ult i64 %26, 23
  br i1 %27, label %29, label %28

28:                                               ; preds = %25
  store i32 5, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %49

29:                                               ; preds = %25
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i64 0, ptr %4, align 8, !tbaa !14
  br label %30

30:                                               ; preds = %42, %29
  %31 = load i64, ptr %4, align 8, !tbaa !14
  %32 = icmp ult i64 %31, 23
  br i1 %32, label %34, label %33

33:                                               ; preds = %30
  store i32 8, ptr %2, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %45

34:                                               ; preds = %30
  %35 = load i64, ptr %1, align 8, !tbaa !14
  %36 = getelementptr inbounds nuw [23 x [23 x [23 x i64]]], ptr @arr_11, i64 0, i64 %35
  %37 = load i64, ptr %3, align 8, !tbaa !14
  %38 = getelementptr inbounds nuw [23 x [23 x i64]], ptr %36, i64 0, i64 %37
  %39 = load i64, ptr %4, align 8, !tbaa !14
  %40 = getelementptr inbounds nuw [23 x i64], ptr %38, i64 0, i64 %39
  %41 = load i64, ptr %40, align 8, !tbaa !12
  call void @hash(ptr noundef @seed, i64 noundef %41)
  br label %42

42:                                               ; preds = %34
  %43 = load i64, ptr %4, align 8, !tbaa !14
  %44 = add i64 %43, 1
  store i64 %44, ptr %4, align 8, !tbaa !14
  br label %30, !llvm.loop !24

45:                                               ; preds = %33
  br label %46

46:                                               ; preds = %45
  %47 = load i64, ptr %3, align 8, !tbaa !14
  %48 = add i64 %47, 1
  store i64 %48, ptr %3, align 8, !tbaa !14
  br label %25, !llvm.loop !25

49:                                               ; preds = %28
  br label %50

50:                                               ; preds = %49
  %51 = load i64, ptr %1, align 8, !tbaa !14
  %52 = add i64 %51, 1
  store i64 %52, ptr %1, align 8, !tbaa !14
  br label %20, !llvm.loop !26

53:                                               ; preds = %23
  ret void
}

; Function Attrs: nounwind sspstrong uwtable
define i32 @main() #0 {
  call void @init()
  %1 = load i8, ptr @var_0, align 1, !tbaa !27, !range !29, !noundef !30
  %2 = trunc i8 %1 to i1
  %3 = load i16, ptr @var_2, align 2, !tbaa !21
  %4 = load i32, ptr @var_3, align 4, !tbaa !20
  %5 = load i32, ptr @var_5, align 4, !tbaa !20
  %6 = load i8, ptr @var_6, align 1, !tbaa !23
  %7 = load i32, ptr @var_7, align 4, !tbaa !20
  %8 = load i16, ptr @var_8, align 2, !tbaa !21
  %9 = load i64, ptr @var_9, align 8, !tbaa !12
  %10 = load i8, ptr @var_10, align 1, !tbaa !27, !range !29, !noundef !30
  %11 = trunc i8 %10 to i1
  %12 = load i64, ptr @var_11, align 8, !tbaa !12
  %13 = load i32, ptr @var_12, align 4, !tbaa !20
  %14 = load i32, ptr @zero, align 4, !tbaa !20
  call void @test(i1 noundef zeroext %2, i16 noundef zeroext %3, i32 noundef %4, i32 noundef %5, i8 noundef zeroext %6, i32 noundef %7, i16 noundef signext %8, i64 noundef %9, i1 noundef zeroext %11, i64 noundef %12, i32 noundef %13, i32 noundef %14)
  call void @checksum()
  %15 = load i64, ptr @seed, align 8, !tbaa !12
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %15)
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind sspstrong uwtable
define void @test(i1 noundef zeroext %0, i16 noundef zeroext %1, i32 noundef %2, i32 noundef %3, i8 noundef zeroext %4, i32 noundef %5, i16 noundef signext %6, i64 noundef %7, i1 noundef zeroext %8, i64 noundef %9, i32 noundef %10, i32 noundef %11) #0 {
  %13 = alloca i8, align 1
  %14 = alloca i16, align 2
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i8, align 1
  %18 = alloca i32, align 4
  %19 = alloca i16, align 2
  %20 = alloca i64, align 8
  %21 = alloca i8, align 1
  %22 = alloca i64, align 8
  %23 = alloca i32, align 4
  %24 = alloca i32, align 4
  %25 = alloca i64, align 8
  %26 = alloca i32, align 4
  %27 = alloca i16, align 2
  %28 = alloca i64, align 8
  %29 = alloca i64, align 8
  %30 = alloca i64, align 8
  %31 = alloca i32, align 4
  %32 = alloca i32, align 4
  %33 = alloca i32, align 4
  %34 = alloca i64, align 8
  %35 = alloca i64, align 8
  %36 = alloca i64, align 8
  %37 = alloca i64, align 8
  %38 = alloca i64, align 8
  %39 = zext i1 %0 to i8
  store i8 %39, ptr %13, align 1, !tbaa !27
  store i16 %1, ptr %14, align 2, !tbaa !21
  store i32 %2, ptr %15, align 4, !tbaa !20
  store i32 %3, ptr %16, align 4, !tbaa !20
  store i8 %4, ptr %17, align 1, !tbaa !23
  store i32 %5, ptr %18, align 4, !tbaa !20
  store i16 %6, ptr %19, align 2, !tbaa !21
  store i64 %7, ptr %20, align 8, !tbaa !12
  %40 = zext i1 %8 to i8
  store i8 %40, ptr %21, align 1, !tbaa !27
  store i64 %9, ptr %22, align 8, !tbaa !12
  store i32 %10, ptr %23, align 4, !tbaa !20
  store i32 %11, ptr %24, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %25) #3
  %41 = load i32, ptr %23, align 4, !tbaa !20
  %42 = sext i32 %41 to i64
  %43 = add nsw i64 %42, 1183399673
  store i64 %43, ptr %25, align 8, !tbaa !12
  br label %44

44:                                               ; preds = %84, %12
  %45 = load i64, ptr %25, align 8, !tbaa !12
  %46 = icmp slt i64 %45, 17
  br i1 %46, label %48, label %47

47:                                               ; preds = %44
  store i32 2, ptr %26, align 4
  call void @llvm.lifetime.end.p0(ptr %25) #3
  br label %91

48:                                               ; preds = %44
  call void @llvm.lifetime.start.p0(ptr %27) #3
  %49 = load i32, ptr %18, align 4, !tbaa !20
  %50 = trunc i32 %49 to i16
  %51 = zext i16 %50 to i32
  %52 = sub nsw i32 %51, 5180
  %53 = trunc i32 %52 to i16
  store i16 %53, ptr %27, align 2, !tbaa !21
  br label %54

54:                                               ; preds = %78, %48
  %55 = load i16, ptr %27, align 2, !tbaa !21
  %56 = zext i16 %55 to i32
  %57 = load i64, ptr %20, align 8, !tbaa !12
  %58 = trunc i64 %57 to i16
  %59 = zext i16 %58 to i32
  %60 = sub nsw i32 %59, 15180
  %61 = icmp slt i32 %56, %60
  br i1 %61, label %63, label %62

62:                                               ; preds = %54
  store i32 5, ptr %26, align 4
  call void @llvm.lifetime.end.p0(ptr %27) #3
  br label %83

63:                                               ; preds = %54
  %64 = load i32, ptr %18, align 4, !tbaa !20
  %65 = load i32, ptr @var_13, align 4, !tbaa !20
  %66 = sub i32 %65, %64
  store i32 %66, ptr @var_13, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %28) #3
  %67 = load i64, ptr @var_14, align 8, !tbaa !12
  store i64 %67, ptr %28, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %29) #3
  store i64 0, ptr %29, align 8, !tbaa !12
  %68 = load i64, ptr %28, align 8, !tbaa !12
  %69 = load i64, ptr %29, align 8, !tbaa !12
  %70 = icmp ugt i64 %68, %69
  br i1 %70, label %71, label %73

71:                                               ; preds = %63
  %72 = load i64, ptr %28, align 8, !tbaa !12
  br label %75

73:                                               ; preds = %63
  %74 = load i64, ptr %29, align 8, !tbaa !12
  br label %75

75:                                               ; preds = %73, %71
  %76 = phi i64 [ %72, %71 ], [ %74, %73 ]
  store i64 %76, ptr %30, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %29) #3
  call void @llvm.lifetime.end.p0(ptr %28) #3
  %77 = load i64, ptr %30, align 8, !tbaa !12
  store i64 %77, ptr @var_14, align 8, !tbaa !12
  br label %78

78:                                               ; preds = %75
  %79 = load i16, ptr %27, align 2, !tbaa !21
  %80 = zext i16 %79 to i32
  %81 = add nsw i32 %80, 1
  %82 = trunc i32 %81 to i16
  store i16 %82, ptr %27, align 2, !tbaa !21
  br label %54, !llvm.loop !31

83:                                               ; preds = %62
  br label %84

84:                                               ; preds = %83
  %85 = load i8, ptr %13, align 1, !tbaa !27, !range !29, !noundef !30
  %86 = trunc i8 %85 to i1
  %87 = zext i1 %86 to i64
  %88 = add nsw i64 %87, 3
  %89 = load i64, ptr %25, align 8, !tbaa !12
  %90 = add nsw i64 %89, %88
  store i64 %90, ptr %25, align 8, !tbaa !12
  br label %44, !llvm.loop !32

91:                                               ; preds = %47
  call void @llvm.lifetime.start.p0(ptr %31) #3
  store i32 -668119122, ptr %31, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %32) #3
  %92 = load i8, ptr %21, align 1, !tbaa !27, !range !29, !noundef !30
  %93 = trunc i8 %92 to i1
  %94 = zext i1 %93 to i32
  store i32 %94, ptr %32, align 4, !tbaa !20
  %95 = load i32, ptr %31, align 4, !tbaa !20
  %96 = load i32, ptr %32, align 4, !tbaa !20
  %97 = icmp sgt i32 %95, %96
  br i1 %97, label %98, label %100

98:                                               ; preds = %91
  %99 = load i32, ptr %31, align 4, !tbaa !20
  br label %102

100:                                              ; preds = %91
  %101 = load i32, ptr %32, align 4, !tbaa !20
  br label %102

102:                                              ; preds = %100, %98
  %103 = phi i32 [ %99, %98 ], [ %101, %100 ]
  store i32 %103, ptr %33, align 4, !tbaa !20
  call void @llvm.lifetime.end.p0(ptr %32) #3
  call void @llvm.lifetime.end.p0(ptr %31) #3
  %104 = load i32, ptr %33, align 4, !tbaa !20
  %105 = load i16, ptr %19, align 2, !tbaa !21
  %106 = sext i16 %105 to i32
  %107 = add nsw i32 %106, 5695
  %108 = shl i32 %104, %107
  %109 = trunc i32 %108 to i16
  store i16 %109, ptr @var_15, align 2, !tbaa !21
  %110 = load i8, ptr %17, align 1, !tbaa !23
  %111 = zext i8 %110 to i32
  store i32 %111, ptr @var_16, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %34) #3
  %112 = load i32, ptr %18, align 4, !tbaa !20
  %113 = zext i32 %112 to i64
  %114 = sub nsw i64 %113, 61477948
  store i64 %114, ptr %34, align 8, !tbaa !12
  br label %115

115:                                              ; preds = %147, %102
  %116 = load i64, ptr %34, align 8, !tbaa !12
  %117 = load i8, ptr %17, align 1, !tbaa !23
  %118 = zext i8 %117 to i64
  %119 = sub nsw i64 %118, 6
  %120 = icmp slt i64 %116, %119
  br i1 %120, label %122, label %121

121:                                              ; preds = %115
  store i32 8, ptr %26, align 4
  call void @llvm.lifetime.end.p0(ptr %34) #3
  br label %150

122:                                              ; preds = %115
  call void @llvm.lifetime.start.p0(ptr %35) #3
  %123 = load i8, ptr %21, align 1, !tbaa !27, !range !29, !noundef !30
  %124 = trunc i8 %123 to i1
  %125 = zext i1 %124 to i32
  %126 = sub nsw i32 0, %125
  %127 = sext i32 %126 to i64
  %128 = add i64 %127, 3
  store i64 %128, ptr %35, align 8, !tbaa !12
  br label %129

129:                                              ; preds = %143, %122
  %130 = load i64, ptr %35, align 8, !tbaa !12
  %131 = load i16, ptr %19, align 2, !tbaa !21
  %132 = sext i16 %131 to i64
  %133 = sub i64 %132, -5708
  %134 = icmp ult i64 %130, %133
  br i1 %134, label %136, label %135

135:                                              ; preds = %129
  store i32 11, ptr %26, align 4
  call void @llvm.lifetime.end.p0(ptr %35) #3
  br label %146

136:                                              ; preds = %129
  store i8 0, ptr @var_17, align 1, !tbaa !23
  %137 = load i64, ptr %34, align 8, !tbaa !12
  %138 = getelementptr inbounds [23 x [23 x [23 x i64]]], ptr @arr_11, i64 0, i64 %137
  %139 = load i64, ptr %34, align 8, !tbaa !12
  %140 = getelementptr inbounds [23 x [23 x i64]], ptr %138, i64 0, i64 %139
  %141 = load i64, ptr %35, align 8, !tbaa !12
  %142 = getelementptr inbounds nuw [23 x i64], ptr %140, i64 0, i64 %141
  store i64 1194413492, ptr %142, align 8, !tbaa !12
  br label %143

143:                                              ; preds = %136
  %144 = load i64, ptr %35, align 8, !tbaa !12
  %145 = add i64 %144, 4
  store i64 %145, ptr %35, align 8, !tbaa !12
  br label %129, !llvm.loop !33

146:                                              ; preds = %135
  br label %147

147:                                              ; preds = %146
  %148 = load i64, ptr %34, align 8, !tbaa !12
  %149 = add nsw i64 %148, 3
  store i64 %149, ptr %34, align 8, !tbaa !12
  br label %115, !llvm.loop !34

150:                                              ; preds = %121
  %151 = load i16, ptr @var_18, align 2, !tbaa !21
  %152 = zext i16 %151 to i32
  %153 = sub nsw i32 %152, 4953
  %154 = trunc i32 %153 to i16
  store i16 %154, ptr @var_18, align 2, !tbaa !21
  %155 = load i8, ptr %21, align 1, !tbaa !27, !range !29, !noundef !30
  %156 = trunc i8 %155 to i1
  br i1 %156, label %157, label %158

157:                                              ; preds = %150
  br label %163

158:                                              ; preds = %150
  %159 = load i8, ptr %13, align 1, !tbaa !27, !range !29, !noundef !30
  %160 = trunc i8 %159 to i1
  %161 = zext i1 %160 to i64
  %162 = select i1 %160, i64 529074448251294539, i64 529074448251294553
  br label %163

163:                                              ; preds = %158, %157
  %164 = phi i64 [ -5838, %157 ], [ %162, %158 ]
  %165 = icmp ne i64 %164, 0
  br i1 %165, label %166, label %167

166:                                              ; preds = %163
  br label %171

167:                                              ; preds = %163
  %168 = load i32, ptr %18, align 4, !tbaa !20
  %169 = mul i32 103, %168
  %170 = or i32 %169, -1
  br label %171

171:                                              ; preds = %167, %166
  %172 = phi i32 [ 32750, %166 ], [ %170, %167 ]
  %173 = load i32, ptr @var_19, align 4, !tbaa !20
  %174 = xor i32 %173, %172
  store i32 %174, ptr @var_19, align 4, !tbaa !20
  store i64 59698, ptr @var_20, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %36) #3
  %175 = load i16, ptr %14, align 2, !tbaa !21
  %176 = zext i16 %175 to i32
  %177 = icmp slt i32 %176, -93
  %178 = zext i1 %177 to i32
  %179 = sext i32 %178 to i64
  %180 = load i8, ptr %21, align 1, !tbaa !27, !range !29, !noundef !30
  %181 = trunc i8 %180 to i1
  %182 = zext i1 %181 to i64
  %183 = select i1 %181, i64 -529074448251294553, i64 1
  %184 = or i64 %179, %183
  store i64 %184, ptr %36, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %37) #3
  %185 = load i8, ptr %13, align 1, !tbaa !27, !range !29, !noundef !30
  %186 = trunc i8 %185 to i1
  br i1 %186, label %187, label %193

187:                                              ; preds = %171
  %188 = load i32, ptr %16, align 4, !tbaa !20
  %189 = icmp ne i32 %188, 0
  %190 = zext i1 %189 to i64
  %191 = select i1 %189, i32 -1, i32 80
  %192 = zext i32 %191 to i64
  br label %194

193:                                              ; preds = %171
  br label %194

194:                                              ; preds = %193, %187
  %195 = phi i64 [ %192, %187 ], [ 1216894004695640631, %193 ]
  store i64 %195, ptr %37, align 8, !tbaa !12
  %196 = load i64, ptr %36, align 8, !tbaa !12
  %197 = load i64, ptr %37, align 8, !tbaa !12
  %198 = icmp ult i64 %196, %197
  br i1 %198, label %199, label %201

199:                                              ; preds = %194
  %200 = load i64, ptr %36, align 8, !tbaa !12
  br label %203

201:                                              ; preds = %194
  %202 = load i64, ptr %37, align 8, !tbaa !12
  br label %203

203:                                              ; preds = %201, %199
  %204 = phi i64 [ %200, %199 ], [ %202, %201 ]
  store i64 %204, ptr %38, align 8, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr %37) #3
  call void @llvm.lifetime.end.p0(ptr %36) #3
  %205 = load i64, ptr %38, align 8, !tbaa !12
  store i64 %205, ptr @var_21, align 8, !tbaa !12
  ret void
}

; uselistorder directives
uselistorder ptr @llvm.lifetime.start.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 14, 13 }
uselistorder ptr @llvm.lifetime.end.p0, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 14, 13 }

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.ident = !{!0}
!llvm.errno.tbaa = !{!1}
!llvm.module.flags = !{!6, !7, !8}

!0 = !{!"clang version 23.1.7"}
!1 = !{!2, !3, i64 0}
!2 = !{!"__libc_errno", !3, i64 0}
!3 = !{!"int", !4, i64 0}
!4 = !{!"omnipotent char", !5, i64 0}
!5 = !{!"Simple C/C++ TBAA"}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{!10, !10, i64 0}
!10 = !{!"p1 long long", !11, i64 0}
!11 = !{!"any pointer", !4, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"long long", !4, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !4, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = !{!3, !3, i64 0}
!21 = !{!22, !22, i64 0}
!22 = !{!"short", !4, i64 0}
!23 = !{!4, !4, i64 0}
!24 = distinct !{!24, !17}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
!27 = !{!28, !28, i64 0}
!28 = !{!"_Bool", !4, i64 0}
!29 = !{i8 0, i8 2}
!30 = !{}
!31 = distinct !{!31, !17}
!32 = distinct !{!32, !17}
!33 = distinct !{!33, !17}
!34 = distinct !{!34, !17}
