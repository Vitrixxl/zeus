; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-1247765-0/opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = dso_local local_unnamed_addr global i64 0, align 8
@var_0 = dso_local local_unnamed_addr global i64 189221019946329936, align 8
@var_2 = dso_local local_unnamed_addr global i64 -3756436293463256150, align 8
@var_3 = dso_local local_unnamed_addr global i64 525605086420389829, align 8
@var_4 = dso_local local_unnamed_addr global i16 -31568, align 2
@var_5 = dso_local local_unnamed_addr global i32 -1634260510, align 4
@var_6 = dso_local local_unnamed_addr global i8 -31, align 1
@var_7 = dso_local local_unnamed_addr global i8 101, align 1
@var_9 = dso_local local_unnamed_addr global i8 1, align 1
@var_10 = dso_local local_unnamed_addr global i8 -78, align 1
@var_12 = dso_local local_unnamed_addr global i8 -47, align 1
@var_16 = dso_local local_unnamed_addr global i64 -4253191025619803499, align 8
@var_17 = dso_local local_unnamed_addr global i8 -78, align 1
@var_18 = dso_local local_unnamed_addr global i16 -24330, align 2
@var_19 = dso_local local_unnamed_addr global i64 6630456093365551240, align 8
@zero = dso_local local_unnamed_addr global i32 0, align 4
@arr_5 = dso_local local_unnamed_addr global [59 x i8] zeroinitializer, align 16
@arr_6 = dso_local local_unnamed_addr global [59 x [59 x i8]] zeroinitializer, align 16
@.str = private unnamed_addr constant [6 x i8] c"%llu\0A\00", align 1
@var_20 = dso_local local_unnamed_addr global i64 -6147367206820205883, align 8
@var_21 = dso_local local_unnamed_addr global i8 0, align 1
@var_22 = dso_local local_unnamed_addr global i8 126, align 1
@var_23 = dso_local local_unnamed_addr global i8 31, align 1
@arr_3 = dso_local local_unnamed_addr global [41 x i16] zeroinitializer, align 16
@arr_4 = dso_local local_unnamed_addr global [41 x i64] zeroinitializer, align 16
@var_24 = dso_local local_unnamed_addr global i64 -2512813507853731053, align 8
@var_25 = dso_local local_unnamed_addr global i32 1176699215, align 4
@var_26 = dso_local local_unnamed_addr global i64 -4651537614162140161, align 8
@arr_8 = dso_local local_unnamed_addr global [59 x i8] zeroinitializer, align 16
@arr_11 = dso_local local_unnamed_addr global [59 x [59 x i64]] zeroinitializer, align 16
@var_27 = dso_local local_unnamed_addr global i64 -4003631247135967942, align 8
@var_28 = dso_local local_unnamed_addr global i16 -23456, align 2

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable
define dso_local void @hash(ptr nofree noundef captures(none) %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = add i64 %1, 2654435769
  %4 = load i64, ptr %0, align 8, !tbaa !9
  %5 = shl i64 %4, 6
  %6 = add i64 %3, %5
  %7 = lshr i64 %4, 2
  %8 = add i64 %6, %7
  %9 = xor i64 %8, %4
  store i64 %9, ptr %0, align 8, !tbaa !9
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @init() local_unnamed_addr #1 {
.preheader35.preheader:
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(59) @arr_5, i8 96, i64 59, i1 false), !tbaa !11
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(3481) @arr_6, i8 -17, i64 3481, i1 false), !tbaa !11
  store i16 8654, ptr @arr_3, align 16, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 2), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 4), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 6), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 8), align 8, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 10), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 12), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 14), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 16), align 16, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 18), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 20), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 22), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 24), align 8, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 26), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 28), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 30), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 32), align 16, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 34), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 36), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 38), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 40), align 8, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 42), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 44), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 46), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 48), align 16, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 50), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 52), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 54), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 56), align 8, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 58), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 60), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 62), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 64), align 16, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 66), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 68), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 70), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 72), align 8, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 74), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 76), align 4, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 78), align 2, !tbaa !12
  store i16 8654, ptr getelementptr inbounds nuw (i8, ptr @arr_3, i64 80), align 16, !tbaa !12
  store i64 3063709822307078178, ptr @arr_4, align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 8), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 16), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 24), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 32), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 40), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 48), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 56), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 64), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 72), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 80), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 88), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 96), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 104), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 112), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 120), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 128), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 136), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 144), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 152), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 160), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 168), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 176), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 184), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 192), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 200), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 208), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 216), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 224), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 232), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 240), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 248), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 256), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 264), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 272), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 280), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 288), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 296), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 304), align 16, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 312), align 8, !tbaa !9
  store i64 3063709822307078178, ptr getelementptr inbounds nuw (i8, ptr @arr_4, i64 320), align 16, !tbaa !9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(59) @arr_8, i8 -74, i64 59, i1 false), !tbaa !11
  br label %.preheader

.preheader:                                       ; preds = %.preheader35.preheader, %2
  %.02444 = phi i64 [ %3, %2 ], [ 0, %.preheader35.preheader ]
  %0 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %.02444
  br label %4

1:                                                ; preds = %2
  ret void

2:                                                ; preds = %4
  %3 = add nuw nsw i64 %.02444, 1
  %exitcond45.not = icmp eq i64 %3, 59
  br i1 %exitcond45.not, label %1, label %.preheader, !llvm.loop !14

4:                                                ; preds = %10, %.preheader
  %.043 = phi i64 [ 0, %.preheader ], [ %21, %10 ]
  %5 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  store i64 -6269890572232708043, ptr %5, align 8, !tbaa !9
  %6 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i64 -6269890572232708043, ptr %7, align 8, !tbaa !9
  %8 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %9 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store i64 -6269890572232708043, ptr %9, align 8, !tbaa !9
  %exitcond.not.2 = icmp eq i64 %.043, 56
  br i1 %exitcond.not.2, label %2, label %10

10:                                               ; preds = %4
  %11 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %12 = getelementptr inbounds nuw i8, ptr %11, i64 24
  store i64 -6269890572232708043, ptr %12, align 8, !tbaa !9
  %13 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %14 = getelementptr inbounds nuw i8, ptr %13, i64 32
  store i64 -6269890572232708043, ptr %14, align 8, !tbaa !9
  %15 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %16 = getelementptr inbounds nuw i8, ptr %15, i64 40
  store i64 -6269890572232708043, ptr %16, align 8, !tbaa !9
  %17 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %18 = getelementptr inbounds nuw i8, ptr %17, i64 48
  store i64 -6269890572232708043, ptr %18, align 8, !tbaa !9
  %19 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %.043
  %20 = getelementptr inbounds nuw i8, ptr %19, i64 56
  store i64 -6269890572232708043, ptr %20, align 8, !tbaa !9
  %21 = add nuw nsw i64 %.043, 8
  br label %4
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @checksum() local_unnamed_addr #2 {
  %1 = load i64, ptr @var_20, align 8, !tbaa !9
  %2 = add i64 %1, 2654435769
  %3 = load i64, ptr @seed, align 8, !tbaa !9
  %4 = shl i64 %3, 6
  %5 = add i64 %2, %4
  %6 = lshr i64 %3, 2
  %7 = add i64 %5, %6
  %8 = xor i64 %7, %3
  store i64 %8, ptr @seed, align 8, !tbaa !9
  %9 = load i8, ptr @var_21, align 1, !tbaa !16, !range !18, !noundef !19
  %10 = zext nneg i8 %9 to i64
  %11 = add nuw nsw i64 %10, 2654435769
  %12 = shl i64 %8, 6
  %13 = add i64 %11, %12
  %14 = lshr i64 %8, 2
  %15 = add i64 %13, %14
  %16 = xor i64 %15, %8
  store i64 %16, ptr @seed, align 8, !tbaa !9
  %17 = load i8, ptr @var_22, align 1, !tbaa !11
  %18 = zext i8 %17 to i64
  %19 = add nuw nsw i64 %18, 2654435769
  %20 = shl i64 %16, 6
  %21 = add i64 %19, %20
  %22 = lshr i64 %16, 2
  %23 = add i64 %21, %22
  %24 = xor i64 %23, %16
  store i64 %24, ptr @seed, align 8, !tbaa !9
  %25 = load i8, ptr @var_23, align 1, !tbaa !11
  %26 = zext i8 %25 to i64
  %27 = add nuw nsw i64 %26, 2654435769
  %28 = shl i64 %24, 6
  %29 = add i64 %27, %28
  %30 = lshr i64 %24, 2
  %31 = add i64 %29, %30
  %32 = xor i64 %31, %24
  store i64 %32, ptr @seed, align 8, !tbaa !9
  %33 = load i64, ptr @var_24, align 8, !tbaa !9
  %34 = add i64 %33, 2654435769
  %35 = shl i64 %32, 6
  %36 = add i64 %34, %35
  %37 = lshr i64 %32, 2
  %38 = add i64 %36, %37
  %39 = xor i64 %38, %32
  store i64 %39, ptr @seed, align 8, !tbaa !9
  %40 = load i32, ptr @var_25, align 4, !tbaa !20
  %41 = sext i32 %40 to i64
  %42 = add nsw i64 %41, 2654435769
  %43 = shl i64 %39, 6
  %44 = add i64 %42, %43
  %45 = lshr i64 %39, 2
  %46 = add i64 %44, %45
  %47 = xor i64 %46, %39
  store i64 %47, ptr @seed, align 8, !tbaa !9
  %48 = load i64, ptr @var_26, align 8, !tbaa !9
  %49 = add i64 %48, 2654435769
  %50 = shl i64 %47, 6
  %51 = add i64 %49, %50
  %52 = lshr i64 %47, 2
  %53 = add i64 %51, %52
  %54 = xor i64 %53, %47
  store i64 %54, ptr @seed, align 8, !tbaa !9
  %55 = load i64, ptr @var_27, align 8, !tbaa !9
  %56 = add i64 %55, 2654435769
  %57 = shl i64 %54, 6
  %58 = add i64 %56, %57
  %59 = lshr i64 %54, 2
  %60 = add i64 %58, %59
  %61 = xor i64 %60, %54
  store i64 %61, ptr @seed, align 8, !tbaa !9
  %62 = load i16, ptr @var_28, align 2, !tbaa !12
  %63 = sext i16 %62 to i64
  %64 = add nsw i64 %63, 2654435769
  %65 = shl i64 %61, 6
  %66 = add i64 %64, %65
  %67 = lshr i64 %61, 2
  %68 = add i64 %66, %67
  %69 = xor i64 %68, %61
  store i64 %69, ptr @seed, align 8, !tbaa !9
  br label %70

.preheader21:                                     ; preds = %70
  store i64 %80, ptr @seed, align 8, !tbaa !9
  br label %93

70:                                               ; preds = %81, %0
  %.01822 = phi i64 [ 0, %0 ], [ %92, %81 ]
  %71 = phi i64 [ %69, %0 ], [ %91, %81 ]
  %72 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %.01822
  %73 = load i16, ptr %72, align 4, !tbaa !12
  %74 = sext i16 %73 to i64
  %75 = add nsw i64 %74, 2654435769
  %76 = shl i64 %71, 6
  %77 = add i64 %75, %76
  %78 = lshr i64 %71, 2
  %79 = add i64 %77, %78
  %80 = xor i64 %79, %71
  %exitcond.not = icmp eq i64 %.01822, 40
  br i1 %exitcond.not, label %.preheader21, label %81

81:                                               ; preds = %70
  %82 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %.01822
  %83 = getelementptr inbounds nuw i8, ptr %82, i64 2
  %84 = load i16, ptr %83, align 2, !tbaa !12
  %85 = sext i16 %84 to i64
  %86 = add nsw i64 %85, 2654435769
  %87 = shl i64 %80, 6
  %88 = add i64 %86, %87
  %89 = lshr i64 %80, 2
  %90 = add i64 %88, %89
  %91 = xor i64 %90, %80
  %92 = add nuw nsw i64 %.01822, 2
  br label %70

.preheader20:                                     ; preds = %93
  store i64 %102, ptr @seed, align 8, !tbaa !9
  br label %114

93:                                               ; preds = %103, %.preheader21
  %.01725 = phi i64 [ 0, %.preheader21 ], [ %113, %103 ]
  %94 = phi i64 [ %80, %.preheader21 ], [ %112, %103 ]
  %95 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %.01725
  %96 = load i64, ptr %95, align 16, !tbaa !9
  %97 = add i64 %96, 2654435769
  %98 = shl i64 %94, 6
  %99 = add i64 %97, %98
  %100 = lshr i64 %94, 2
  %101 = add i64 %99, %100
  %102 = xor i64 %101, %94
  %exitcond39.not = icmp eq i64 %.01725, 40
  br i1 %exitcond39.not, label %.preheader20, label %103

103:                                              ; preds = %93
  %104 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %.01725
  %105 = getelementptr inbounds nuw i8, ptr %104, i64 8
  %106 = load i64, ptr %105, align 8, !tbaa !9
  %107 = add i64 %106, 2654435769
  %108 = shl i64 %102, 6
  %109 = add i64 %107, %108
  %110 = lshr i64 %102, 2
  %111 = add i64 %109, %110
  %112 = xor i64 %111, %102
  %113 = add nuw nsw i64 %.01725, 2
  br label %93

.preheader19:                                     ; preds = %114
  store i64 %124, ptr @seed, align 8, !tbaa !9
  br label %.preheader

114:                                              ; preds = %125, %.preheader20
  %.01628 = phi i64 [ 0, %.preheader20 ], [ %136, %125 ]
  %115 = phi i64 [ %102, %.preheader20 ], [ %135, %125 ]
  %116 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %.01628
  %117 = load i8, ptr %116, align 2, !tbaa !11
  %118 = sext i8 %117 to i64
  %119 = add nsw i64 %118, 2654435769
  %120 = shl i64 %115, 6
  %121 = add i64 %119, %120
  %122 = lshr i64 %115, 2
  %123 = add i64 %121, %122
  %124 = xor i64 %123, %115
  %exitcond40.not = icmp eq i64 %.01628, 58
  br i1 %exitcond40.not, label %.preheader19, label %125

125:                                              ; preds = %114
  %126 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %.01628
  %127 = getelementptr inbounds nuw i8, ptr %126, i64 1
  %128 = load i8, ptr %127, align 1, !tbaa !11
  %129 = sext i8 %128 to i64
  %130 = add nsw i64 %129, 2654435769
  %131 = shl i64 %124, 6
  %132 = add i64 %130, %131
  %133 = lshr i64 %124, 2
  %134 = add i64 %132, %133
  %135 = xor i64 %134, %124
  %136 = add nuw nsw i64 %.01628, 2
  br label %114

.preheader:                                       ; preds = %.preheader19, %139
  %.01535 = phi i64 [ 0, %.preheader19 ], [ %140, %139 ]
  %.lcssa303334 = phi i64 [ %124, %.preheader19 ], [ %150, %139 ]
  %137 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %.01535
  br label %141

138:                                              ; preds = %139
  store i64 %150, ptr @seed, align 8, !tbaa !9
  ret void

139:                                              ; preds = %141
  %140 = add nuw nsw i64 %.01535, 1
  %exitcond42.not = icmp eq i64 %140, 59
  br i1 %exitcond42.not, label %138, label %.preheader, !llvm.loop !21

141:                                              ; preds = %151, %.preheader
  %.031 = phi i64 [ 0, %.preheader ], [ %161, %151 ]
  %142 = phi i64 [ %.lcssa303334, %.preheader ], [ %160, %151 ]
  %143 = getelementptr inbounds nuw [8 x i8], ptr %137, i64 %.031
  %144 = load i64, ptr %143, align 8, !tbaa !9
  %145 = add i64 %144, 2654435769
  %146 = shl i64 %142, 6
  %147 = add i64 %145, %146
  %148 = lshr i64 %142, 2
  %149 = add i64 %147, %148
  %150 = xor i64 %149, %142
  %exitcond41.not = icmp eq i64 %.031, 58
  br i1 %exitcond41.not, label %139, label %151

151:                                              ; preds = %141
  %152 = getelementptr inbounds nuw [8 x i8], ptr %137, i64 %.031
  %153 = getelementptr inbounds nuw i8, ptr %152, i64 8
  %154 = load i64, ptr %153, align 8, !tbaa !9
  %155 = add i64 %154, 2654435769
  %156 = shl i64 %150, 6
  %157 = add i64 %155, %156
  %158 = lshr i64 %150, 2
  %159 = add i64 %157, %158
  %160 = xor i64 %159, %150
  %161 = add nuw nsw i64 %.031, 2
  br label %141
}

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #3 {
  tail call void @init()
  %1 = load i64, ptr @var_0, align 8, !tbaa !9
  %2 = load i64, ptr @var_2, align 8, !tbaa !9
  %3 = load i64, ptr @var_3, align 8, !tbaa !9
  %4 = load i16, ptr @var_4, align 2, !tbaa !12
  %5 = load i32, ptr @var_5, align 4, !tbaa !20
  %6 = load i8, ptr @var_6, align 1, !tbaa !11
  %7 = load i8, ptr @var_7, align 1, !tbaa !11
  %8 = load i8, ptr @var_9, align 1, !tbaa !16, !range !18, !noundef !19
  %9 = load i8, ptr @var_10, align 1, !tbaa !11
  %10 = load i8, ptr @var_12, align 1, !tbaa !11
  %11 = load i64, ptr @var_16, align 8, !tbaa !9
  %12 = load i8, ptr @var_17, align 1, !tbaa !11
  %13 = load i16, ptr @var_18, align 2, !tbaa !12
  %14 = load i64, ptr @var_19, align 8, !tbaa !9
  %15 = zext i8 %12 to i64
  %16 = tail call i64 @llvm.smax.i64(i64 %11, i64 %15)
  %17 = zext i8 %7 to i64
  %18 = tail call i64 @llvm.umax.i64(i64 %16, i64 %17)
  store i64 %18, ptr @var_20, align 8, !tbaa !9
  store i8 1, ptr @var_21, align 1, !tbaa !16
  %.not.i = icmp eq i16 %4, 0
  %19 = zext i1 %.not.i to i32
  %20 = sext i8 %9 to i32
  %21 = srem i32 %19, %20
  %22 = trunc nuw nsw i32 %21 to i8
  store i8 %22, ptr @var_22, align 1, !tbaa !11
  %23 = trunc i64 %14 to i8
  store i8 %23, ptr @var_23, align 1, !tbaa !11
  br label %32

.preheader73.i:                                   ; preds = %32
  %24 = zext i8 %7 to i32
  %25 = sext i16 %4 to i32
  %26 = add nsw i32 %25, 2147483647
  %27 = trunc i64 %1 to i32
  %28 = add i32 %27, 571463883
  %29 = lshr i32 %24, %28
  %30 = zext nneg i32 %29 to i64
  %31 = or i64 %2, %30
  %var_26.promoted.i = load i64, ptr @var_26, align 8, !tbaa !9
  store i32 %26, ptr @var_25, align 4, !tbaa !20
  br label %42

32:                                               ; preds = %35, %0
  %indvars.iv.i = phi i64 [ 0, %0 ], [ %indvars.iv.next.i.3, %35 ]
  %33 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.i
  store i16 1, ptr %33, align 8, !tbaa !12
  %34 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.i
  store i64 5679266462827555753, ptr %34, align 16, !tbaa !9
  %exitcond.not.i = icmp eq i64 %indvars.iv.i, 40
  br i1 %exitcond.not.i, label %.preheader73.i, label %35

35:                                               ; preds = %32
  %indvars.iv.next.i = or disjoint i64 %indvars.iv.i, 1
  %36 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next.i
  store i16 1, ptr %36, align 2, !tbaa !12
  %37 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next.i
  store i64 5679266462827555753, ptr %37, align 8, !tbaa !9
  %indvars.iv.next.i.1 = or disjoint i64 %indvars.iv.i, 2
  %38 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next.i.1
  store i16 1, ptr %38, align 4, !tbaa !12
  %39 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next.i.1
  store i64 5679266462827555753, ptr %39, align 16, !tbaa !9
  %indvars.iv.next.i.2 = or disjoint i64 %indvars.iv.i, 3
  %40 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next.i.2
  store i16 1, ptr %40, align 2, !tbaa !12
  %41 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next.i.2
  store i64 5679266462827555753, ptr %41, align 8, !tbaa !9
  %indvars.iv.next.i.3 = add nuw nsw i64 %indvars.iv.i, 4
  br label %32

42:                                               ; preds = %63, %.preheader73.i
  %indvars.iv79.i = phi i64 [ 0, %.preheader73.i ], [ %indvars.iv.next80.i.1, %63 ]
  %43 = phi i64 [ %var_26.promoted.i, %.preheader73.i ], [ %69, %63 ]
  %44 = getelementptr inbounds nuw i8, ptr @arr_5, i64 %indvars.iv79.i
  %45 = load i8, ptr %44, align 2, !tbaa !11
  %46 = sext i8 %45 to i32
  %47 = sext i8 %45 to i64
  %48 = or i64 %31, %47
  %49 = add i64 %48, %43
  %50 = getelementptr inbounds nuw [59 x i8], ptr @arr_6, i64 %indvars.iv79.i
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 %indvars.iv79.i
  %52 = load i8, ptr %51, align 2, !tbaa !11
  %53 = sext i8 %52 to i32
  %54 = add nsw i32 %53, 2147483647
  %55 = add nsw i32 %46, -91
  %56 = lshr i32 %54, %55
  %57 = zext nneg i32 %56 to i64
  %58 = zext i8 %52 to i64
  %59 = or i64 %3, %58
  %60 = and i64 %59, %57
  %61 = trunc i64 %60 to i8
  %62 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %indvars.iv79.i
  store i8 %61, ptr %62, align 2, !tbaa !11
  %exitcond82.not.i = icmp eq i64 %indvars.iv79.i, 58
  br i1 %exitcond82.not.i, label %.preheader72.i.preheader, label %63

63:                                               ; preds = %42
  %indvars.iv.next80.i = or disjoint i64 %indvars.iv79.i, 1
  %64 = getelementptr inbounds nuw i8, ptr @arr_5, i64 %indvars.iv.next80.i
  %65 = load i8, ptr %64, align 1, !tbaa !11
  %66 = sext i8 %65 to i32
  %67 = sext i8 %65 to i64
  %68 = or i64 %31, %67
  %69 = add i64 %68, %49
  %70 = getelementptr inbounds nuw [59 x i8], ptr @arr_6, i64 %indvars.iv.next80.i
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %indvars.iv.next80.i
  %72 = load i8, ptr %71, align 2, !tbaa !11
  %73 = sext i8 %72 to i32
  %74 = add nsw i32 %73, 2147483647
  %75 = add nsw i32 %66, -91
  %76 = lshr i32 %74, %75
  %77 = zext nneg i32 %76 to i64
  %78 = zext i8 %72 to i64
  %79 = or i64 %3, %78
  %80 = and i64 %79, %77
  %81 = trunc i64 %80 to i8
  %82 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %indvars.iv.next80.i
  store i8 %81, ptr %82, align 1, !tbaa !11
  %indvars.iv.next80.i.1 = add nuw nsw i64 %indvars.iv79.i, 2
  br label %42

.preheader72.i.preheader:                         ; preds = %42
  %83 = zext i16 %13 to i32
  %.not71.i.le = icmp sgt i32 %46, %83
  %84 = select i1 %.not71.i.le, i32 0, i32 %24
  %85 = zext nneg i32 %84 to i64
  store i64 %85, ptr @var_24, align 8, !tbaa !9
  store i64 %49, ptr @var_26, align 8, !tbaa !9
  br label %.preheader72.i

.preheader72.i:                                   ; preds = %.preheader72.i.3, %.preheader72.i.preheader
  %indvars.iv83.i = phi i64 [ 0, %.preheader72.i.preheader ], [ %indvars.iv.next84.i.3, %.preheader72.i.3 ]
  %86 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv83.i
  %87 = getelementptr inbounds nuw [8 x i8], ptr %86, i64 %indvars.iv83.i
  store i64 -62, ptr %87, align 16, !tbaa !9
  %indvars.iv.next84.i = or disjoint i64 %indvars.iv83.i, 1
  %88 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84.i
  %89 = getelementptr inbounds nuw [8 x i8], ptr %88, i64 %indvars.iv.next84.i
  store i64 -62, ptr %89, align 16, !tbaa !9
  %indvars.iv.next84.i.1 = or disjoint i64 %indvars.iv83.i, 2
  %90 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84.i.1
  %91 = getelementptr inbounds nuw [8 x i8], ptr %90, i64 %indvars.iv.next84.i.1
  store i64 -62, ptr %91, align 16, !tbaa !9
  %exitcond86.not.i.2 = icmp eq i64 %indvars.iv83.i, 56
  br i1 %exitcond86.not.i.2, label %test.exit, label %.preheader72.i.3

.preheader72.i.3:                                 ; preds = %.preheader72.i
  %indvars.iv.next84.i.2 = or disjoint i64 %indvars.iv83.i, 3
  %92 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84.i.2
  %93 = getelementptr inbounds nuw [8 x i8], ptr %92, i64 %indvars.iv.next84.i.2
  store i64 -62, ptr %93, align 16, !tbaa !9
  %indvars.iv.next84.i.3 = add nuw nsw i64 %indvars.iv83.i, 4
  br label %.preheader72.i

test.exit:                                        ; preds = %.preheader72.i
  %94 = trunc nuw i8 %8 to i1
  %95 = sext i8 %10 to i32
  %96 = add nsw i32 %5, %95
  %97 = icmp eq i8 %6, 0
  %98 = and i1 %97, %94
  %99 = zext i1 %98 to i32
  %100 = icmp slt i32 %96, %99
  %101 = zext i1 %100 to i16
  store i16 %101, ptr @var_28, align 2, !tbaa !12
  %var_27.promoted.i = load i64, ptr @var_27, align 8, !tbaa !9
  %102 = add nsw i32 %95, 2147483647
  %103 = trunc i64 %3 to i32
  %104 = add i32 %103, 1808150587
  %105 = shl i32 %102, %104
  %106 = sext i32 %105 to i64
  %.neg.i = mul nsw i64 %106, -59
  %107 = add i64 %var_27.promoted.i, %.neg.i
  store i64 %107, ptr @var_27, align 8, !tbaa !9
  tail call void @checksum()
  %108 = load i64, ptr @seed, align 8, !tbaa !9
  %109 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %108)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @test(i64 noundef %0, i64 noundef %1, i64 noundef %2, i16 noundef signext %3, i32 noundef %4, i8 noundef zeroext %5, i8 noundef zeroext %6, i1 noundef zeroext %7, i8 noundef signext %8, i8 noundef signext %9, i64 noundef %10, i8 noundef zeroext %11, i16 noundef zeroext %12, i64 noundef %13, i32 noundef %14, ptr nofree noundef readonly captures(none) %15, ptr nofree noundef readonly captures(none) %16) local_unnamed_addr #5 {
  %18 = zext i8 %11 to i64
  %19 = tail call i64 @llvm.smax.i64(i64 %10, i64 %18)
  %20 = zext i8 %6 to i64
  %21 = tail call i64 @llvm.umax.i64(i64 %19, i64 %20)
  store i64 %21, ptr @var_20, align 8, !tbaa !9
  store i8 1, ptr @var_21, align 1, !tbaa !16
  %.not = icmp eq i16 %3, 0
  %22 = zext i1 %.not to i32
  %23 = sext i8 %8 to i32
  %24 = srem i32 %22, %23
  %25 = trunc nuw nsw i32 %24 to i8
  store i8 %25, ptr @var_22, align 1, !tbaa !11
  %26 = trunc i64 %13 to i8
  store i8 %26, ptr @var_23, align 1, !tbaa !11
  br label %36

.preheader73:                                     ; preds = %36
  %27 = zext i16 %12 to i32
  %28 = zext i8 %6 to i32
  %29 = sext i16 %3 to i32
  %30 = add nsw i32 %29, 2147483647
  %31 = trunc i64 %0 to i32
  %32 = add i32 %31, 571463883
  %33 = lshr i32 %28, %32
  %34 = zext nneg i32 %33 to i64
  %35 = or i64 %1, %34
  %var_26.promoted = load i64, ptr @var_26, align 8, !tbaa !9
  br label %46

36:                                               ; preds = %39, %17
  %indvars.iv = phi i64 [ 0, %17 ], [ %indvars.iv.next.3, %39 ]
  %37 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv
  store i16 1, ptr %37, align 8, !tbaa !12
  %38 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv
  store i64 5679266462827555753, ptr %38, align 16, !tbaa !9
  %exitcond.not = icmp eq i64 %indvars.iv, 40
  br i1 %exitcond.not, label %.preheader73, label %39

39:                                               ; preds = %36
  %indvars.iv.next = or disjoint i64 %indvars.iv, 1
  %40 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next
  store i16 1, ptr %40, align 2, !tbaa !12
  %41 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next
  store i64 5679266462827555753, ptr %41, align 8, !tbaa !9
  %indvars.iv.next.1 = or disjoint i64 %indvars.iv, 2
  %42 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next.1
  store i16 1, ptr %42, align 4, !tbaa !12
  %43 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next.1
  store i64 5679266462827555753, ptr %43, align 16, !tbaa !9
  %indvars.iv.next.2 = or disjoint i64 %indvars.iv, 3
  %44 = getelementptr inbounds nuw [2 x i8], ptr @arr_3, i64 %indvars.iv.next.2
  store i16 1, ptr %44, align 2, !tbaa !12
  %45 = getelementptr inbounds nuw [8 x i8], ptr @arr_4, i64 %indvars.iv.next.2
  store i64 5679266462827555753, ptr %45, align 8, !tbaa !9
  %indvars.iv.next.3 = add nuw nsw i64 %indvars.iv, 4
  br label %36

46:                                               ; preds = %.preheader73, %46
  %indvars.iv79 = phi i64 [ 0, %.preheader73 ], [ %indvars.iv.next80, %46 ]
  %47 = phi i64 [ %var_26.promoted, %.preheader73 ], [ %56, %46 ]
  %48 = getelementptr inbounds nuw i8, ptr %15, i64 %indvars.iv79
  %49 = load i8, ptr %48, align 1, !tbaa !11
  %50 = sext i8 %49 to i32
  %.not71 = icmp sgt i32 %50, %27
  %51 = select i1 %.not71, i32 0, i32 %28
  %52 = zext nneg i32 %51 to i64
  store i64 %52, ptr @var_24, align 8, !tbaa !9
  store i32 %30, ptr @var_25, align 4, !tbaa !20
  %53 = load i8, ptr %48, align 1, !tbaa !11
  %54 = sext i8 %53 to i64
  %55 = or i64 %35, %54
  %56 = add i64 %55, %47
  store i64 %56, ptr @var_26, align 8, !tbaa !9
  %57 = getelementptr inbounds nuw [59 x i8], ptr %16, i64 %indvars.iv79
  %58 = getelementptr inbounds nuw i8, ptr %57, i64 %indvars.iv79
  %59 = load i8, ptr %58, align 1, !tbaa !11
  %60 = sext i8 %59 to i32
  %61 = add nsw i32 %60, 2147483647
  %62 = load i8, ptr %48, align 1, !tbaa !11
  %63 = sext i8 %62 to i32
  %64 = add nsw i32 %63, -91
  %65 = lshr i32 %61, %64
  %66 = zext nneg i32 %65 to i64
  %67 = zext i8 %59 to i64
  %68 = or i64 %2, %67
  %69 = and i64 %68, %66
  %70 = trunc i64 %69 to i8
  %71 = getelementptr inbounds nuw i8, ptr @arr_8, i64 %indvars.iv79
  store i8 %70, ptr %71, align 1, !tbaa !11
  %indvars.iv.next80 = add nuw nsw i64 %indvars.iv79, 1
  %exitcond82.not = icmp eq i64 %indvars.iv.next80, 59
  br i1 %exitcond82.not, label %.preheader72, label %46, !llvm.loop !22

.preheader:                                       ; preds = %.preheader72
  %72 = sext i8 %9 to i32
  %73 = add nsw i32 %4, %72
  %74 = icmp eq i8 %5, 0
  %75 = and i1 %74, %7
  %76 = zext i1 %75 to i32
  %77 = icmp slt i32 %73, %76
  %78 = zext i1 %77 to i16
  store i16 %78, ptr @var_28, align 2, !tbaa !12
  %var_27.promoted = load i64, ptr @var_27, align 8, !tbaa !9
  %79 = add nsw i32 %72, 2147483647
  %80 = trunc i64 %2 to i32
  %81 = add i32 %80, 1808150587
  %82 = shl i32 %79, %81
  %83 = sext i32 %82 to i64
  %.neg = mul nsw i64 %83, -59
  %84 = add i64 %.neg, %var_27.promoted
  store i64 %84, ptr @var_27, align 8, !tbaa !9
  ret void

.preheader72:                                     ; preds = %46, %.preheader72.3
  %indvars.iv83 = phi i64 [ %indvars.iv.next84.3, %.preheader72.3 ], [ 0, %46 ]
  %85 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv83
  %86 = getelementptr inbounds nuw [8 x i8], ptr %85, i64 %indvars.iv83
  store i64 -62, ptr %86, align 16, !tbaa !9
  %indvars.iv.next84 = or disjoint i64 %indvars.iv83, 1
  %87 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84
  %88 = getelementptr inbounds nuw [8 x i8], ptr %87, i64 %indvars.iv.next84
  store i64 -62, ptr %88, align 16, !tbaa !9
  %indvars.iv.next84.1 = or disjoint i64 %indvars.iv83, 2
  %89 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84.1
  %90 = getelementptr inbounds nuw [8 x i8], ptr %89, i64 %indvars.iv.next84.1
  store i64 -62, ptr %90, align 16, !tbaa !9
  %exitcond86.not.2 = icmp eq i64 %indvars.iv83, 56
  br i1 %exitcond86.not.2, label %.preheader, label %.preheader72.3

.preheader72.3:                                   ; preds = %.preheader72
  %indvars.iv.next84.2 = or disjoint i64 %indvars.iv83, 3
  %91 = getelementptr inbounds nuw [472 x i8], ptr @arr_11, i64 %indvars.iv.next84.2
  %92 = getelementptr inbounds nuw [8 x i8], ptr %91, i64 %indvars.iv.next84.2
  store i64 -62, ptr %92, align 16, !tbaa !9
  %indvars.iv.next84.3 = add nuw nsw i64 %indvars.iv83, 4
  br label %.preheader72
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #7

attributes #0 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }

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
!10 = !{!"long long", !4, i64 0}
!11 = !{!4, !4, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"short", !4, i64 0}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = !{!17, !17, i64 0}
!17 = !{!"_Bool", !4, i64 0}
!18 = !{i8 0, i8 2}
!19 = !{}
!20 = !{!3, !3, i64 0}
!21 = distinct !{!21, !15}
!22 = distinct !{!22, !15}
