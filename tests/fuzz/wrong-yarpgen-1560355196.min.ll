; ModuleID = '<bc file>'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8
@var_0 = global i16 26618, align 2
@var_1 = global i32 1244913805, align 4
@var_4 = global i8 -6, align 1
@var_6 = global i32 -1712419243, align 4
@var_12 = global i64 4691746978112865525, align 8
@var_13 = global i32 562628125, align 4
@var_16 = global i16 -9699, align 2
@zero = global i32 0, align 4
@arr_0 = global [61 x i32] zeroinitializer, align 16
@arr_1 = global [61 x i32] zeroinitializer, align 16
@arr_4 = global [61 x i16] zeroinitializer, align 16
@arr_5 = global [61 x i8] zeroinitializer, align 16
@arr_9 = global [61 x [61 x i8]] zeroinitializer, align 16
@arr_11 = global [61 x [61 x i32]] zeroinitializer, align 16
@arr_15 = global [61 x [61 x i8]] zeroinitializer, align 16
@arr_16 = global [61 x [61 x i16]] zeroinitializer, align 16
@.str = constant [6 x i8] c"%llu\0A\00", align 1
@arr_2 = global [61 x [61 x i16]] zeroinitializer, align 16
@var_18 = global i16 -14726, align 2
@arr_3 = global [61 x i16] zeroinitializer, align 16
@var_19 = global i8 -39, align 1
@var_20 = global i64 -8465724188542851835, align 8
@arr_17 = global [61 x [61 x i16]] zeroinitializer, align 16
@var_21 = global i32 362119677, align 4
@var_22 = global i16 5846, align 2
@var_23 = global i8 -35, align 1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @init() #0 {
.preheader81.preheader:
  store <4 x i32> splat (i32 -329033862), ptr @arr_0, align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 16), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 32), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 48), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 64), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 80), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 96), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 112), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 128), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 144), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 160), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 176), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 192), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 208), align 16, !tbaa !9
  store <4 x i32> splat (i32 -329033862), ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 224), align 16, !tbaa !9
  store i32 -329033862, ptr getelementptr inbounds nuw (i8, ptr @arr_0, i64 240), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr @arr_1, align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 16), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 32), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 48), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 64), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 80), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 96), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 112), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 128), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 144), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 160), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 176), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 192), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 208), align 16, !tbaa !9
  store <4 x i32> splat (i32 -1049280744), ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 224), align 16, !tbaa !9
  store i32 -1049280744, ptr getelementptr inbounds nuw (i8, ptr @arr_1, i64 240), align 16, !tbaa !9
  store <8 x i16> splat (i16 28529), ptr @arr_4, align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 16), align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 32), align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 48), align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 64), align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 80), align 16, !tbaa !10
  store <8 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 96), align 16, !tbaa !10
  store <4 x i16> splat (i16 28529), ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 112), align 16, !tbaa !10
  store i16 28529, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 120), align 8, !tbaa !10
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(61) @arr_5, i8 89, i64 61, i1 false), !tbaa !12
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(3721) @arr_9, i8 14, i64 3721, i1 false), !tbaa !12
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define void @checksum() #1 {
  %1 = load i16, ptr @var_18, align 2, !tbaa !10
  %2 = sext i16 %1 to i64
  %3 = add nsw i64 %2, 2654435769
  %4 = load i64, ptr @seed, align 8, !tbaa !13
  %5 = shl i64 %4, 6
  %6 = add i64 %3, %5
  %7 = lshr i64 %4, 2
  %8 = add i64 %6, %7
  %9 = xor i64 %8, %4
  %10 = load i8, ptr @var_19, align 1, !tbaa !12
  %11 = zext i8 %10 to i64
  %12 = add nuw nsw i64 %11, 2654435769
  %13 = shl i64 %9, 6
  %14 = add i64 %12, %13
  %15 = lshr i64 %9, 2
  %16 = add i64 %14, %15
  %17 = xor i64 %16, %9
  %18 = load i64, ptr @var_20, align 8, !tbaa !13
  %19 = add i64 %18, 2654435769
  %20 = shl i64 %17, 6
  %21 = add i64 %19, %20
  %22 = lshr i64 %17, 2
  %23 = add i64 %21, %22
  %24 = xor i64 %23, %17
  %25 = load i32, ptr @var_21, align 4, !tbaa !9
  %26 = zext i32 %25 to i64
  %27 = add nuw nsw i64 %26, 2654435769
  %28 = shl i64 %24, 6
  %29 = add i64 %27, %28
  %30 = lshr i64 %24, 2
  %31 = add i64 %29, %30
  %32 = xor i64 %31, %24
  %33 = load i16, ptr @var_22, align 2, !tbaa !10
  %34 = zext i16 %33 to i64
  %35 = add nuw nsw i64 %34, 2654435769
  %36 = shl i64 %32, 6
  %37 = add i64 %35, %36
  %38 = lshr i64 %32, 2
  %39 = add i64 %37, %38
  %40 = xor i64 %39, %32
  %41 = load i8, ptr @var_23, align 1, !tbaa !12
  %42 = zext i8 %41 to i64
  %43 = add nuw nsw i64 %42, 2654435769
  %44 = shl i64 %40, 6
  %45 = add i64 %43, %44
  %46 = lshr i64 %40, 2
  %47 = add i64 %45, %46
  %48 = xor i64 %47, %40
  ret void
}

; Function Attrs: nofree nounwind sspstrong uwtable
define noundef i32 @main() #2 {
  tail call void @init()
  %1 = load i16, ptr @var_0, align 2, !tbaa !10
  %2 = load i32, ptr @var_1, align 4, !tbaa !9
  %3 = load i8, ptr @var_4, align 1, !tbaa !12
  %4 = load i32, ptr @var_6, align 4, !tbaa !9
  %5 = load i64, ptr @var_12, align 8, !tbaa !13
  %6 = load i32, ptr @var_13, align 4, !tbaa !9
  %7 = load i16, ptr @var_16, align 2, !tbaa !10
  tail call void @test(i16 noundef signext %1, i32 noundef %2, i8 noundef zeroext %3, i32 noundef %4, i64 noundef %5, i32 noundef %6, i16 noundef signext %7, i32 poison, ptr noundef nonnull @arr_0, ptr noundef nonnull @arr_1, ptr noundef nonnull @arr_4, ptr noundef nonnull @arr_5, ptr noundef nonnull @arr_9, ptr noundef nonnull @arr_11, ptr noundef nonnull @arr_15, ptr noundef nonnull @arr_16)
  tail call void @checksum()
  %8 = load i64, ptr @seed, align 8, !tbaa !13
  %9 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %8)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable
define void @test(i16 noundef signext %0, i32 noundef %1, i8 noundef zeroext %2, i32 noundef %3, i64 noundef %4, i32 noundef %5, i16 noundef signext %6, i32 %7, ptr nofree noundef readonly captures(none) %8, ptr nofree noundef readonly captures(none) %9, ptr nofree noundef readonly captures(none) %10, ptr nofree noundef readonly captures(none) %11, ptr nofree noundef readonly captures(none) %12, ptr nofree noundef readonly captures(none) %13, ptr nofree noundef readonly captures(none) %14, ptr nofree noundef readonly captures(none) %15) #4 {
.preheader60:
  store i16 -30228, ptr @arr_2, align 16, !tbaa !10
  %16 = load i32, ptr %9, align 4, !tbaa !9
  %17 = load i32, ptr %8, align 4, !tbaa !9
  %18 = icmp ne i32 %16, %17
  %19 = zext i1 %18 to i16
  store i16 %19, ptr @arr_3, align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 496), align 16, !tbaa !10
  %20 = getelementptr inbounds nuw i8, ptr %9, i64 16
  %21 = load i32, ptr %20, align 4, !tbaa !9
  %22 = getelementptr inbounds nuw i8, ptr %8, i64 16
  %23 = load i32, ptr %22, align 4, !tbaa !9
  %24 = icmp ne i32 %21, %23
  %25 = zext i1 %24 to i16
  store i16 %25, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 8), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 992), align 16, !tbaa !10
  %26 = getelementptr inbounds nuw i8, ptr %9, i64 32
  %27 = load i32, ptr %26, align 4, !tbaa !9
  %28 = getelementptr inbounds nuw i8, ptr %8, i64 32
  %29 = load i32, ptr %28, align 4, !tbaa !9
  %30 = icmp ne i32 %27, %29
  %31 = zext i1 %30 to i16
  store i16 %31, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 16), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 1488), align 16, !tbaa !10
  %32 = getelementptr inbounds nuw i8, ptr %9, i64 48
  %33 = load i32, ptr %32, align 4, !tbaa !9
  %34 = getelementptr inbounds nuw i8, ptr %8, i64 48
  %35 = load i32, ptr %34, align 4, !tbaa !9
  %36 = icmp ne i32 %33, %35
  %37 = zext i1 %36 to i16
  store i16 %37, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 24), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 1984), align 16, !tbaa !10
  %38 = getelementptr inbounds nuw i8, ptr %9, i64 64
  %39 = load i32, ptr %38, align 4, !tbaa !9
  %40 = getelementptr inbounds nuw i8, ptr %8, i64 64
  %41 = load i32, ptr %40, align 4, !tbaa !9
  %42 = icmp ne i32 %39, %41
  %43 = zext i1 %42 to i16
  store i16 %43, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 32), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 2480), align 16, !tbaa !10
  %44 = getelementptr inbounds nuw i8, ptr %9, i64 80
  %45 = load i32, ptr %44, align 4, !tbaa !9
  %46 = getelementptr inbounds nuw i8, ptr %8, i64 80
  %47 = load i32, ptr %46, align 4, !tbaa !9
  %48 = icmp ne i32 %45, %47
  %49 = zext i1 %48 to i16
  store i16 %49, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 40), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 2976), align 16, !tbaa !10
  %50 = getelementptr inbounds nuw i8, ptr %9, i64 96
  %51 = load i32, ptr %50, align 4, !tbaa !9
  %52 = getelementptr inbounds nuw i8, ptr %8, i64 96
  %53 = load i32, ptr %52, align 4, !tbaa !9
  %54 = icmp ne i32 %51, %53
  %55 = zext i1 %54 to i16
  store i16 %55, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 48), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 3472), align 16, !tbaa !10
  %56 = getelementptr inbounds nuw i8, ptr %9, i64 112
  %57 = load i32, ptr %56, align 4, !tbaa !9
  %58 = getelementptr inbounds nuw i8, ptr %8, i64 112
  %59 = load i32, ptr %58, align 4, !tbaa !9
  %60 = icmp ne i32 %57, %59
  %61 = zext i1 %60 to i16
  store i16 %61, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 56), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 3968), align 16, !tbaa !10
  %62 = getelementptr inbounds nuw i8, ptr %9, i64 128
  %63 = load i32, ptr %62, align 4, !tbaa !9
  %64 = getelementptr inbounds nuw i8, ptr %8, i64 128
  %65 = load i32, ptr %64, align 4, !tbaa !9
  %66 = icmp ne i32 %63, %65
  %67 = zext i1 %66 to i16
  store i16 %67, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 64), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 4464), align 16, !tbaa !10
  %68 = getelementptr inbounds nuw i8, ptr %9, i64 144
  %69 = load i32, ptr %68, align 4, !tbaa !9
  %70 = getelementptr inbounds nuw i8, ptr %8, i64 144
  %71 = load i32, ptr %70, align 4, !tbaa !9
  %72 = icmp ne i32 %69, %71
  %73 = zext i1 %72 to i16
  store i16 %73, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 72), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 4960), align 16, !tbaa !10
  %74 = getelementptr inbounds nuw i8, ptr %9, i64 160
  %75 = load i32, ptr %74, align 4, !tbaa !9
  %76 = getelementptr inbounds nuw i8, ptr %8, i64 160
  %77 = load i32, ptr %76, align 4, !tbaa !9
  %78 = icmp ne i32 %75, %77
  %79 = zext i1 %78 to i16
  store i16 %79, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 80), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 5456), align 16, !tbaa !10
  %80 = getelementptr inbounds nuw i8, ptr %9, i64 176
  %81 = load i32, ptr %80, align 4, !tbaa !9
  %82 = getelementptr inbounds nuw i8, ptr %8, i64 176
  %83 = load i32, ptr %82, align 4, !tbaa !9
  %84 = icmp ne i32 %81, %83
  %85 = zext i1 %84 to i16
  store i16 %85, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 88), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 5952), align 16, !tbaa !10
  %86 = getelementptr inbounds nuw i8, ptr %9, i64 192
  %87 = load i32, ptr %86, align 4, !tbaa !9
  %88 = getelementptr inbounds nuw i8, ptr %8, i64 192
  %89 = load i32, ptr %88, align 4, !tbaa !9
  %90 = icmp ne i32 %87, %89
  %91 = zext i1 %90 to i16
  store i16 %91, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 96), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 6448), align 16, !tbaa !10
  %92 = getelementptr inbounds nuw i8, ptr %9, i64 208
  %93 = load i32, ptr %92, align 4, !tbaa !9
  %94 = getelementptr inbounds nuw i8, ptr %8, i64 208
  %95 = load i32, ptr %94, align 4, !tbaa !9
  %96 = icmp ne i32 %93, %95
  %97 = zext i1 %96 to i16
  store i16 %97, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 104), align 8, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 6944), align 16, !tbaa !10
  %98 = getelementptr inbounds nuw i8, ptr %9, i64 224
  %99 = load i32, ptr %98, align 4, !tbaa !9
  %100 = getelementptr inbounds nuw i8, ptr %8, i64 224
  %101 = load i32, ptr %100, align 4, !tbaa !9
  %102 = icmp ne i32 %99, %101
  %103 = zext i1 %102 to i16
  store i16 %103, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 112), align 16, !tbaa !10
  store i16 -30228, ptr getelementptr inbounds nuw (i8, ptr @arr_2, i64 7440), align 16, !tbaa !10
  %104 = getelementptr inbounds nuw i8, ptr %9, i64 240
  %105 = load i32, ptr %104, align 4, !tbaa !9
  %106 = getelementptr inbounds nuw i8, ptr %8, i64 240
  %107 = load i32, ptr %106, align 4, !tbaa !9
  %108 = icmp ne i32 %105, %107
  %109 = zext i1 %108 to i16
  store i16 %109, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 120), align 8, !tbaa !10
  %110 = xor i16 %6, %0
  %111 = add i32 %3, 1712419253
  %.masked = zext i16 %110 to i32
  %112 = sext i32 %1 to i64
  %113 = xor i64 %4, %112
  %114 = zext i8 %2 to i32
  %115 = trunc i64 %4 to i16
  %var_22.promoted = load i16, ptr @var_22, align 2, !tbaa !10
  %var_19.promoted72 = load i8, ptr @var_19, align 1, !tbaa !12
  %scevgep = getelementptr i8, ptr %15, i64 7442
  %scevgep86 = getelementptr i8, ptr %10, i64 122
  %scevgep87 = getelementptr i8, ptr %12, i64 3721
  %scevgep100 = getelementptr i8, ptr %14, i64 3721
  %scevgep112 = getelementptr i8, ptr %11, i64 61
  %bound0113 = icmp ule ptr %scevgep112, @var_19
  %bound1114 = icmp uge ptr %11, getelementptr inbounds nuw (i8, ptr @var_19, i64 1)
  %found.conflict115.not = or i1 %bound0113, %bound1114
  %broadcast.splatinsert120 = insertelement <8 x i32> poison, i32 %.masked, i64 0
  %broadcast.splat121 = shufflevector <8 x i32> %broadcast.splatinsert120, <8 x i32> poison, <8 x i32> zeroinitializer
  %broadcast.splatinsert118 = insertelement <8 x i32> poison, i32 %111, i64 0
  %broadcast.splat119 = shufflevector <8 x i32> %broadcast.splatinsert118, <8 x i32> poison, <8 x i32> zeroinitializer
  %116 = getelementptr inbounds nuw i8, ptr %11, i64 8
  %117 = getelementptr inbounds nuw i8, ptr %11, i64 16
  %118 = getelementptr inbounds nuw i8, ptr %11, i64 24
  %119 = getelementptr inbounds nuw i8, ptr %11, i64 32
  %120 = getelementptr inbounds nuw i8, ptr %11, i64 40
  %broadcast.splatinsert131 = insertelement <4 x i32> poison, i32 %.masked, i64 0
  %broadcast.splat132 = shufflevector <4 x i32> %broadcast.splatinsert131, <4 x i32> poison, <4 x i32> zeroinitializer
  %broadcast.splatinsert129 = insertelement <4 x i32> poison, i32 %111, i64 0
  %broadcast.splat130 = shufflevector <4 x i32> %broadcast.splatinsert129, <4 x i32> poison, <4 x i32> zeroinitializer
  %121 = getelementptr inbounds nuw i8, ptr %11, i64 48
  %122 = getelementptr inbounds nuw i8, ptr %11, i64 52
  %123 = getelementptr inbounds nuw i8, ptr %11, i64 56
  %bound0101 = icmp ugt ptr %scevgep100, @arr_17
  %bound1102 = icmp ult ptr %14, getelementptr inbounds nuw (i8, ptr @arr_17, i64 7442)
  %found.conflict103 = and i1 %bound0101, %bound1102
  %broadcast.splatinsert = insertelement <8 x i32> poison, i32 %114, i64 0
  %broadcast.splat = shufflevector <8 x i32> %broadcast.splatinsert, <8 x i32> poison, <8 x i32> zeroinitializer
  %bound0 = icmp ule ptr %scevgep, @var_21
  %bound1 = icmp uge ptr %15, getelementptr inbounds nuw (i8, ptr @var_21, i64 4)
  %found.conflict.not149 = or i1 %bound0, %bound1
  %bound091 = icmp ule ptr %scevgep86, @var_21
  %bound192 = icmp uge ptr %10, getelementptr inbounds nuw (i8, ptr @var_21, i64 4)
  %found.conflict93.not150 = or i1 %bound091, %bound192
  %conflict.rdx.not148 = and i1 %found.conflict.not149, %found.conflict93.not150
  %bound094 = icmp ule ptr %scevgep87, @var_21
  %bound195 = icmp uge ptr %12, getelementptr inbounds nuw (i8, ptr @var_21, i64 4)
  %found.conflict96.not151 = or i1 %bound094, %bound195
  %conflict.rdx97.not = and i1 %conflict.rdx.not148, %found.conflict96.not151
  %124 = getelementptr inbounds nuw i8, ptr %10, i64 112
  br label %vector.memcheck111

vector.memcheck111:                               ; preds = %scalar.ph.prol, %.preheader60
  %indvars.iv84 = phi i64 [ 0, %.preheader60 ], [ %indvars.iv.next85, %scalar.ph.prol ]
  %125 = phi i16 [ %var_22.promoted, %.preheader60 ], [ %316, %scalar.ph.prol ]
  %var_19.promoted7374 = phi i8 [ %var_19.promoted72, %.preheader60 ], [ %.lcssa141, %scalar.ph.prol ]
  br i1 %found.conflict115.not, label %vector.body122, label %vec.epilog.scalar.ph.prol.preheader

vec.epilog.scalar.ph.prol.preheader:              ; preds = %vector.body122, %vector.memcheck111
  %indvars.iv.ph = phi i64 [ 0, %vector.memcheck111 ], [ 60, %vector.body122 ]
  %.ph = phi i8 [ %var_19.promoted7374, %vector.memcheck111 ], [ %181, %vector.body122 ]
  br label %vec.epilog.scalar.ph.prol

vec.epilog.scalar.ph.prol:                        ; preds = %vec.epilog.scalar.ph.prol, %vec.epilog.scalar.ph.prol.preheader
  %indvars.iv.prol = phi i64 [ %indvars.iv.next.prol, %vec.epilog.scalar.ph.prol ], [ %indvars.iv.ph, %vec.epilog.scalar.ph.prol.preheader ]
  %126 = phi i8 [ %133, %vec.epilog.scalar.ph.prol ], [ %.ph, %vec.epilog.scalar.ph.prol.preheader ]
  %prol.iter = phi i64 [ %prol.iter.next, %vec.epilog.scalar.ph.prol ], [ 0, %vec.epilog.scalar.ph.prol.preheader ]
  %127 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv.prol
  %128 = load i8, ptr %127, align 1, !tbaa !12
  %129 = zext i8 %128 to i32
  %130 = lshr i32 %129, %111
  %131 = xor i32 %130, %.masked
  %132 = trunc i32 %131 to i8
  %133 = mul i8 %126, %132
  store i8 %133, ptr @var_19, align 1, !tbaa !12
  %indvars.iv.next.prol = add nuw nsw i64 %indvars.iv.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter, 0
  br i1 %prol.iter.cmp.not, label %vec.epilog.scalar.ph.prol.loopexit, label %vec.epilog.scalar.ph.prol, !llvm.loop !15

vec.epilog.scalar.ph.prol.loopexit:               ; preds = %vec.epilog.scalar.ph.prol
  br i1 %found.conflict115.not, label %.preheader58, label %vec.epilog.scalar.ph

vector.body122:                                   ; preds = %vector.memcheck111
  %134 = insertelement <8 x i8> <i8 poison, i8 1, i8 1, i8 1, i8 1, i8 1, i8 1, i8 1>, i8 %var_19.promoted7374, i64 0
  %wide.load125 = load <8 x i8>, ptr %11, align 1, !tbaa !12, !alias.scope !17
  %wide.load126 = load <8 x i8>, ptr %116, align 1, !tbaa !12, !alias.scope !17
  %135 = zext <8 x i8> %wide.load125 to <8 x i32>
  %136 = zext <8 x i8> %wide.load126 to <8 x i32>
  %137 = lshr <8 x i32> %135, %broadcast.splat119
  %138 = lshr <8 x i32> %136, %broadcast.splat119
  %139 = xor <8 x i32> %137, %broadcast.splat121
  %140 = xor <8 x i32> %138, %broadcast.splat121
  %141 = trunc <8 x i32> %139 to <8 x i8>
  %142 = trunc <8 x i32> %140 to <8 x i8>
  %143 = mul <8 x i8> %134, %141
  %wide.load125.1 = load <8 x i8>, ptr %117, align 1, !tbaa !12, !alias.scope !17
  %wide.load126.1 = load <8 x i8>, ptr %118, align 1, !tbaa !12, !alias.scope !17
  %144 = zext <8 x i8> %wide.load125.1 to <8 x i32>
  %145 = zext <8 x i8> %wide.load126.1 to <8 x i32>
  %146 = lshr <8 x i32> %144, %broadcast.splat119
  %147 = lshr <8 x i32> %145, %broadcast.splat119
  %148 = xor <8 x i32> %146, %broadcast.splat121
  %149 = xor <8 x i32> %147, %broadcast.splat121
  %150 = trunc <8 x i32> %148 to <8 x i8>
  %151 = trunc <8 x i32> %149 to <8 x i8>
  %152 = mul <8 x i8> %143, %150
  %153 = mul <8 x i8> %142, %151
  %wide.load125.2 = load <8 x i8>, ptr %119, align 1, !tbaa !12, !alias.scope !17
  %wide.load126.2 = load <8 x i8>, ptr %120, align 1, !tbaa !12, !alias.scope !17
  %154 = zext <8 x i8> %wide.load125.2 to <8 x i32>
  %155 = zext <8 x i8> %wide.load126.2 to <8 x i32>
  %156 = lshr <8 x i32> %154, %broadcast.splat119
  %157 = lshr <8 x i32> %155, %broadcast.splat119
  %158 = xor <8 x i32> %156, %broadcast.splat121
  %159 = xor <8 x i32> %157, %broadcast.splat121
  %160 = trunc <8 x i32> %158 to <8 x i8>
  %161 = trunc <8 x i32> %159 to <8 x i8>
  %162 = mul <8 x i8> %152, %160
  %163 = mul <8 x i8> %153, %161
  %bin.rdx = mul <8 x i8> %163, %162
  %164 = tail call i8 @llvm.vector.reduce.mul.v8i8(<8 x i8> %bin.rdx)
  store i8 %164, ptr @var_19, align 1, !tbaa !12, !alias.scope !20, !noalias !17
  %165 = insertelement <4 x i8> <i8 poison, i8 1, i8 1, i8 1>, i8 %164, i64 0
  %wide.load135 = load <4 x i8>, ptr %121, align 1, !tbaa !12, !alias.scope !17
  %166 = zext <4 x i8> %wide.load135 to <4 x i32>
  %167 = lshr <4 x i32> %166, %broadcast.splat130
  %168 = xor <4 x i32> %167, %broadcast.splat132
  %169 = trunc <4 x i32> %168 to <4 x i8>
  %170 = mul <4 x i8> %165, %169
  %wide.load135.1 = load <4 x i8>, ptr %122, align 1, !tbaa !12, !alias.scope !17
  %171 = zext <4 x i8> %wide.load135.1 to <4 x i32>
  %172 = lshr <4 x i32> %171, %broadcast.splat130
  %173 = xor <4 x i32> %172, %broadcast.splat132
  %174 = trunc <4 x i32> %173 to <4 x i8>
  %175 = mul <4 x i8> %170, %174
  %wide.load135.2 = load <4 x i8>, ptr %123, align 1, !tbaa !12, !alias.scope !17
  %176 = zext <4 x i8> %wide.load135.2 to <4 x i32>
  %177 = lshr <4 x i32> %176, %broadcast.splat130
  %178 = xor <4 x i32> %177, %broadcast.splat132
  %179 = trunc <4 x i32> %178 to <4 x i8>
  %180 = mul <4 x i8> %175, %179
  %181 = tail call i8 @llvm.vector.reduce.mul.v4i8(<4 x i8> %180)
  store i8 %181, ptr @var_19, align 1, !tbaa !12, !alias.scope !20, !noalias !17
  br label %vec.epilog.scalar.ph.prol.preheader

182:                                              ; preds = %scalar.ph.prol
  %183 = trunc i32 %5 to i8
  store i8 %183, ptr @var_23, align 1, !tbaa !12
  ret void

.preheader58:                                     ; preds = %vec.epilog.scalar.ph, %vec.epilog.scalar.ph.prol.loopexit
  %.lcssa141 = phi i8 [ %133, %vec.epilog.scalar.ph.prol.loopexit ], [ %216, %vec.epilog.scalar.ph ]
  %invariant.gep = getelementptr [4 x i8], ptr %13, i64 %indvars.iv84
  %184 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv84
  br label %262

vec.epilog.scalar.ph:                             ; preds = %vec.epilog.scalar.ph, %vec.epilog.scalar.ph.prol.loopexit
  %indvars.iv = phi i64 [ %indvars.iv.next.3, %vec.epilog.scalar.ph ], [ %indvars.iv.next.prol, %vec.epilog.scalar.ph.prol.loopexit ]
  %185 = phi i8 [ %216, %vec.epilog.scalar.ph ], [ %133, %vec.epilog.scalar.ph.prol.loopexit ]
  %186 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv
  %187 = load i8, ptr %186, align 1, !tbaa !12
  %188 = zext i8 %187 to i32
  %189 = lshr i32 %188, %111
  %190 = xor i32 %189, %.masked
  %191 = trunc i32 %190 to i8
  %192 = mul i8 %185, %191
  store i8 %192, ptr @var_19, align 1, !tbaa !12
  %193 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv
  %194 = getelementptr inbounds nuw i8, ptr %193, i64 1
  %195 = load i8, ptr %194, align 1, !tbaa !12
  %196 = zext i8 %195 to i32
  %197 = lshr i32 %196, %111
  %198 = xor i32 %197, %.masked
  %199 = trunc i32 %198 to i8
  %200 = mul i8 %192, %199
  store i8 %200, ptr @var_19, align 1, !tbaa !12
  %201 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv
  %202 = getelementptr inbounds nuw i8, ptr %201, i64 2
  %203 = load i8, ptr %202, align 1, !tbaa !12
  %204 = zext i8 %203 to i32
  %205 = lshr i32 %204, %111
  %206 = xor i32 %205, %.masked
  %207 = trunc i32 %206 to i8
  %208 = mul i8 %200, %207
  store i8 %208, ptr @var_19, align 1, !tbaa !12
  %209 = getelementptr inbounds nuw i8, ptr %11, i64 %indvars.iv
  %210 = getelementptr inbounds nuw i8, ptr %209, i64 3
  %211 = load i8, ptr %210, align 1, !tbaa !12
  %212 = zext i8 %211 to i32
  %213 = lshr i32 %212, %111
  %214 = xor i32 %213, %.masked
  %215 = trunc i32 %214 to i8
  %216 = mul i8 %208, %215
  store i8 %216, ptr @var_19, align 1, !tbaa !12
  %indvars.iv.next.3 = add nuw nsw i64 %indvars.iv, 4
  %exitcond.not.3 = icmp eq i64 %indvars.iv.next.3, 61
  br i1 %exitcond.not.3, label %.preheader58, label %vec.epilog.scalar.ph, !llvm.loop !22

.preheader57:                                     ; preds = %262
  %invariant.gep64 = getelementptr i8, ptr %14, i64 %indvars.iv84
  %217 = getelementptr inbounds nuw [122 x i8], ptr @arr_17, i64 %indvars.iv84
  br label %vector.body106

scalar.ph104.prol:                                ; preds = %vector.body106
  %gep65.prol = getelementptr [61 x i8], ptr %invariant.gep64, i64 56
  %218 = load i8, ptr %gep65.prol, align 1, !tbaa !12
  %219 = sext i8 %218 to i32
  %220 = xor i32 %219, %114
  %221 = icmp slt i32 %220, 2147483551
  %222 = zext i1 %221 to i16
  %223 = getelementptr inbounds nuw [2 x i8], ptr %217, i64 56
  store i16 %222, ptr %223, align 8, !tbaa !10
  %224 = or disjoint i64 56, 1
  br label %scalar.ph104

vector.body106:                                   ; preds = %.preheader57
  %225 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %226 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %227 = getelementptr i8, ptr %226, i64 61
  %228 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %229 = getelementptr i8, ptr %228, i64 122
  %230 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %231 = getelementptr i8, ptr %230, i64 183
  %232 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %233 = getelementptr i8, ptr %232, i64 244
  %234 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %235 = getelementptr i8, ptr %234, i64 305
  %236 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %237 = getelementptr i8, ptr %236, i64 366
  %238 = getelementptr [61 x i8], ptr %invariant.gep64, i64 0
  %239 = getelementptr i8, ptr %238, i64 427
  %240 = load i8, ptr %225, align 1, !tbaa !12, !alias.scope !25
  %241 = load i8, ptr %227, align 1, !tbaa !12, !alias.scope !25
  %242 = load i8, ptr %229, align 1, !tbaa !12, !alias.scope !25
  %243 = load i8, ptr %231, align 1, !tbaa !12, !alias.scope !25
  %244 = load i8, ptr %233, align 1, !tbaa !12, !alias.scope !25
  %245 = load i8, ptr %235, align 1, !tbaa !12, !alias.scope !25
  %246 = load i8, ptr %237, align 1, !tbaa !12, !alias.scope !25
  %247 = load i8, ptr %239, align 1, !tbaa !12, !alias.scope !25
  %248 = insertelement <8 x i8> poison, i8 %240, i64 0
  %249 = insertelement <8 x i8> %248, i8 %241, i64 1
  %250 = insertelement <8 x i8> %249, i8 %242, i64 2
  %251 = insertelement <8 x i8> %250, i8 %243, i64 3
  %252 = insertelement <8 x i8> %251, i8 %244, i64 4
  %253 = insertelement <8 x i8> %252, i8 %245, i64 5
  %254 = insertelement <8 x i8> %253, i8 %246, i64 6
  %255 = insertelement <8 x i8> %254, i8 %247, i64 7
  %256 = sext <8 x i8> %255 to <8 x i32>
  %257 = xor <8 x i32> %broadcast.splat, %256
  %258 = icmp slt <8 x i32> %257, splat (i32 2147483551)
  %259 = zext <8 x i1> %258 to <8 x i16>
  %260 = getelementptr inbounds nuw [2 x i8], ptr %217, i64 0
  store <8 x i16> %259, ptr %260, align 8, !tbaa !10, !alias.scope !28, !noalias !25
  %index.next108 = add nuw i64 0, 8
  %261 = icmp eq i64 %index.next108, 56
  br label %scalar.ph104.prol, !llvm.loop !30

262:                                              ; preds = %269, %.preheader58
  %indvars.iv78 = phi i64 [ 0, %.preheader58 ], [ %indvars.iv.next79.1, %269 ]
  %gep = getelementptr [244 x i8], ptr %invariant.gep, i64 %indvars.iv78
  %263 = load i32, ptr %gep, align 4, !tbaa !9
  %264 = load i8, ptr %184, align 1, !tbaa !12
  %265 = zext i8 %264 to i32
  %266 = or i32 %263, %265
  %267 = zext i32 %266 to i64
  %268 = or i64 %113, %267
  store i64 %268, ptr @var_20, align 8, !tbaa !13
  %exitcond81.not = icmp eq i64 %indvars.iv78, 60
  br i1 %exitcond81.not, label %.preheader57, label %269

269:                                              ; preds = %262
  %270 = getelementptr [244 x i8], ptr %invariant.gep, i64 %indvars.iv78
  %gep.1 = getelementptr i8, ptr %270, i64 244
  %271 = load i32, ptr %gep.1, align 4, !tbaa !9
  %272 = load i8, ptr %184, align 1, !tbaa !12
  %273 = zext i8 %272 to i32
  %274 = or i32 %271, %273
  %275 = zext i32 %274 to i64
  %276 = or i64 %113, %275
  store i64 %276, ptr @var_20, align 8, !tbaa !13
  %indvars.iv.next79.1 = add nuw nsw i64 %indvars.iv78, 2
  br label %262

.preheader:                                       ; preds = %scalar.ph104
  %invariant.gep67 = getelementptr [2 x i8], ptr %15, i64 %indvars.iv84
  %invariant.gep69 = getelementptr i8, ptr %12, i64 %indvars.iv84
  %277 = getelementptr inbounds nuw [122 x i8], ptr %15, i64 %indvars.iv84
  br i1 %conflict.rdx97.not, label %vector.body, label %scalar.ph.prol

vector.body:                                      ; preds = %.preheader
  %278 = getelementptr i8, ptr %invariant.gep69, i64 3599
  %279 = load i8, ptr %278, align 1, !tbaa !12, !alias.scope !32
  %wide.load = load <4 x i16>, ptr %124, align 2, !tbaa !10, !alias.scope !35
  %280 = getelementptr i8, ptr %invariant.gep67, i64 6832
  %281 = load i16, ptr %280, align 2, !tbaa !10, !alias.scope !37
  %282 = insertelement <4 x i16> poison, i16 %281, i64 0
  %283 = getelementptr i8, ptr %invariant.gep67, i64 6954
  %284 = load i16, ptr %283, align 2, !tbaa !10, !alias.scope !37
  %285 = insertelement <4 x i16> %282, i16 %284, i64 1
  %286 = getelementptr i8, ptr %invariant.gep67, i64 7076
  %287 = load i16, ptr %286, align 2, !tbaa !10, !alias.scope !37
  %288 = insertelement <4 x i16> %285, i16 %287, i64 2
  %289 = getelementptr i8, ptr %invariant.gep67, i64 7198
  %290 = load i16, ptr %289, align 2, !tbaa !10, !alias.scope !37
  %291 = insertelement <4 x i16> %288, i16 %290, i64 3
  %292 = zext <4 x i16> %291 to <4 x i32>
  %293 = sext <4 x i16> %wide.load to <4 x i32>
  %294 = icmp sge <4 x i32> %292, %293
  %295 = extractelement <4 x i1> %294, i64 3
  %296 = getelementptr inbounds nuw i8, ptr %277, i64 118
  %297 = load i16, ptr %296, align 2, !tbaa !10, !alias.scope !39
  %298 = zext i8 %279 to i16
  %299 = icmp ugt i16 %297, %298
  %300 = and i1 %295, %299
  %301 = zext i1 %300 to i32
  store i32 %301, ptr @var_21, align 4, !tbaa !9, !alias.scope !41, !noalias !43
  br label %scalar.ph.prol

scalar.ph.prol:                                   ; preds = %vector.body, %.preheader
  %.071.ph = phi i64 [ 0, %.preheader ], [ 60, %vector.body ]
  %gep68.prol = getelementptr [122 x i8], ptr %invariant.gep67, i64 %.071.ph
  %302 = load i16, ptr %gep68.prol, align 2, !tbaa !10
  %303 = zext i16 %302 to i32
  %304 = getelementptr inbounds nuw [2 x i8], ptr %10, i64 %.071.ph
  %305 = load i16, ptr %304, align 2, !tbaa !10
  %306 = sext i16 %305 to i32
  %307 = icmp sge i32 %303, %306
  %gep70.prol = getelementptr [61 x i8], ptr %invariant.gep69, i64 %.071.ph
  %308 = load i8, ptr %gep70.prol, align 1, !tbaa !12
  %309 = getelementptr inbounds nuw [2 x i8], ptr %277, i64 %.071.ph
  %310 = load i16, ptr %309, align 2, !tbaa !10
  %311 = zext i8 %308 to i16
  %312 = icmp ugt i16 %310, %311
  %313 = and i1 %307, %312
  %314 = zext i1 %313 to i32
  store i32 %314, ptr @var_21, align 4, !tbaa !9
  %315 = or disjoint i64 %.071.ph, 1
  %316 = add i16 %125, %115
  store i16 %316, ptr @var_22, align 2, !tbaa !10
  %indvars.iv.next85 = add nuw nsw i64 %indvars.iv84, 4
  %317 = icmp samesign ult i64 %indvars.iv84, 57
  br i1 %317, label %vector.memcheck111, label %182, !llvm.loop !44

scalar.ph104:                                     ; preds = %scalar.ph104, %scalar.ph104.prol
  %.04966 = phi i64 [ %224, %scalar.ph104.prol ], [ %331, %scalar.ph104 ]
  %gep65 = getelementptr [61 x i8], ptr %invariant.gep64, i64 %.04966
  %318 = load i8, ptr %gep65, align 1, !tbaa !12
  %319 = sext i8 %318 to i32
  %320 = xor i32 %319, %114
  %321 = icmp slt i32 %320, 2147483551
  %322 = zext i1 %321 to i16
  %323 = getelementptr inbounds nuw [2 x i8], ptr %217, i64 %.04966
  store i16 %322, ptr %323, align 2, !tbaa !10
  %324 = add nuw nsw i64 %.04966, 1
  %gep65.1 = getelementptr [61 x i8], ptr %invariant.gep64, i64 %324
  %325 = load i8, ptr %gep65.1, align 1, !tbaa !12
  %326 = sext i8 %325 to i32
  %327 = xor i32 %326, %114
  %328 = icmp slt i32 %327, 2147483551
  %329 = zext i1 %328 to i16
  %330 = getelementptr inbounds nuw [2 x i8], ptr %217, i64 %324
  store i16 %329, ptr %330, align 2, !tbaa !10
  %331 = add nuw nsw i64 %.04966, 2
  %exitcond82.not.1 = icmp eq i64 %331, 61
  br i1 %exitcond82.not.1, label %.preheader, label %scalar.ph104, !llvm.loop !45
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.mul.v8i8(<8 x i8>) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.vector.reduce.mul.v4i8(<4 x i8>) #6

; uselistorder directives
uselistorder ptr @arr_3, { 8, 9, 0, 10, 1, 11, 2, 12, 3, 13, 4, 14, 5, 15, 6, 7 }

attributes #0 = { nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!9 = !{!3, !3, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"short", !4, i64 0}
!12 = !{!4, !4, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"long long", !4, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.unroll.disable"}
!17 = !{!18}
!18 = distinct !{!18, !19}
!19 = distinct !{!19, !"LVerDomain"}
!20 = !{!21}
!21 = distinct !{!21, !19}
!22 = distinct !{!22, !23, !24}
!23 = !{!"llvm.loop.mustprogress"}
!24 = !{!"llvm.loop.isvectorized", i32 1}
!25 = !{!26}
!26 = distinct !{!26, !27}
!27 = distinct !{!27, !"LVerDomain"}
!28 = !{!29}
!29 = distinct !{!29, !27}
!30 = distinct !{!30, !23, !24, !31}
!31 = !{!"llvm.loop.unroll.runtime.disable"}
!32 = !{!33}
!33 = distinct !{!33, !34}
!34 = distinct !{!34, !"LVerDomain"}
!35 = !{!36}
!36 = distinct !{!36, !34}
!37 = !{!38}
!38 = distinct !{!38, !34}
!39 = !{!40}
!40 = distinct !{!40, !34}
!41 = !{!42}
!42 = distinct !{!42, !34}
!43 = !{!40, !38, !36, !33}
!44 = distinct !{!44, !23}
!45 = distinct !{!45, !23, !24}
