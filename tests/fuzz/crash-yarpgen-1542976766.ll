; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/run-607293-2/opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = dso_local local_unnamed_addr global i64 0, align 8
@var_0 = dso_local local_unnamed_addr global i8 -121, align 1
@var_1 = dso_local local_unnamed_addr global i8 -125, align 1
@var_2 = dso_local local_unnamed_addr global i8 121, align 1
@var_3 = dso_local local_unnamed_addr global i64 -6223240293548599258, align 8
@var_4 = dso_local local_unnamed_addr global i8 0, align 1
@var_5 = dso_local local_unnamed_addr global i32 185107558, align 4
@var_7 = dso_local local_unnamed_addr global i8 -65, align 1
@var_8 = dso_local local_unnamed_addr global i32 -1843511127, align 4
@var_9 = dso_local local_unnamed_addr global i32 -75965029, align 4
@var_10 = dso_local local_unnamed_addr global i8 1, align 1
@var_11 = dso_local local_unnamed_addr global i8 -26, align 1
@var_12 = dso_local local_unnamed_addr global i8 113, align 1
@var_13 = dso_local local_unnamed_addr global i8 1, align 1
@zero = dso_local local_unnamed_addr global i32 0, align 4
@arr_0 = dso_local global [19 x i8] zeroinitializer, align 16
@arr_1 = dso_local global [19 x i8] zeroinitializer, align 16
@arr_2 = dso_local local_unnamed_addr global [19 x i8] zeroinitializer, align 16
@arr_3 = dso_local global [19 x [19 x i16]] zeroinitializer, align 16
@arr_4 = dso_local global [19 x [19 x [19 x i16]]] zeroinitializer, align 16
@arr_5 = dso_local global [19 x [19 x [19 x i64]]] zeroinitializer, align 16
@arr_6 = dso_local global [19 x [19 x i32]] zeroinitializer, align 16
@arr_7 = dso_local global [19 x [19 x i64]] zeroinitializer, align 16
@arr_8 = dso_local global [19 x [19 x [19 x [19 x [19 x [19 x i32]]]]]] zeroinitializer, align 16
@arr_9 = dso_local global [19 x [19 x [19 x [19 x i32]]]] zeroinitializer, align 16
@arr_10 = dso_local global [19 x [19 x [19 x [19 x [19 x [19 x [19 x i16]]]]]]] zeroinitializer, align 16
@arr_19 = dso_local local_unnamed_addr global [10 x i32] zeroinitializer, align 16
@arr_21 = dso_local local_unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@arr_22 = dso_local local_unnamed_addr global [10 x i8] zeroinitializer, align 1
@arr_23 = dso_local local_unnamed_addr global [10 x [10 x [10 x [10 x i8]]]] zeroinitializer, align 16
@.str = private unnamed_addr constant [6 x i8] c"%llu\0A\00", align 1
@var_14 = dso_local local_unnamed_addr global i8 112, align 1
@var_15 = dso_local local_unnamed_addr global i16 30974, align 2
@var_16 = dso_local local_unnamed_addr global i16 -19267, align 2
@var_17 = dso_local local_unnamed_addr global i32 -1974956602, align 4
@var_18 = dso_local local_unnamed_addr global i8 -8, align 1
@arr_12 = dso_local local_unnamed_addr global [19 x [19 x [19 x [19 x [19 x i16]]]]] zeroinitializer, align 16
@var_19 = dso_local local_unnamed_addr global i64 47486434482231476, align 8
@var_20 = dso_local local_unnamed_addr global i8 -55, align 1
@arr_13 = dso_local local_unnamed_addr global [19 x [19 x [19 x [19 x [19 x [19 x i8]]]]]] zeroinitializer, align 16
@arr_14 = dso_local local_unnamed_addr global [19 x [19 x i16]] zeroinitializer, align 16
@var_21 = dso_local local_unnamed_addr global i8 100, align 1
@var_22 = dso_local local_unnamed_addr global i8 1, align 1
@arr_28 = dso_local local_unnamed_addr global [10 x [10 x [10 x [10 x i16]]]] zeroinitializer, align 16
@var_23 = dso_local local_unnamed_addr global i8 -122, align 1
@var_24 = dso_local local_unnamed_addr global i8 0, align 1
@var_25 = dso_local local_unnamed_addr global i8 0, align 1
@var_26 = dso_local local_unnamed_addr global i64 7304102940845362787, align 8
@arr_36 = dso_local local_unnamed_addr global [10 x [10 x [10 x [10 x [10 x i32]]]]] zeroinitializer, align 16
@var_27 = dso_local local_unnamed_addr global i16 32517, align 2
@arr_37 = dso_local local_unnamed_addr global [10 x i16] zeroinitializer, align 16
@var_28 = dso_local local_unnamed_addr global i8 0, align 1
@arr_42 = dso_local local_unnamed_addr global [12 x i16] zeroinitializer, align 16
@var_29 = dso_local local_unnamed_addr global i8 28, align 1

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
.preheader327.preheader:
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(19) @arr_0, i8 70, i64 19, i1 false), !tbaa !11
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(19) @arr_1, i8 79, i64 19, i1 false), !tbaa !11
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(19) @arr_2, i8 1, i64 19, i1 false), !tbaa !12
  br label %.preheader324

.preheader324:                                    ; preds = %.preheader327.preheader, %.preheader324
  %.0262332 = phi i64 [ %19, %.preheader324 ], [ 0, %.preheader327.preheader ]
  %0 = getelementptr inbounds nuw [38 x i8], ptr @arr_3, i64 %.0262332
  store i16 1617, ptr %0, align 2, !tbaa !14
  %1 = getelementptr inbounds nuw i8, ptr %0, i64 2
  store i16 1617, ptr %1, align 2, !tbaa !14
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 4
  store i16 1617, ptr %2, align 2, !tbaa !14
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 6
  store i16 1617, ptr %3, align 2, !tbaa !14
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i16 1617, ptr %4, align 2, !tbaa !14
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 10
  store i16 1617, ptr %5, align 2, !tbaa !14
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 12
  store i16 1617, ptr %6, align 2, !tbaa !14
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 14
  store i16 1617, ptr %7, align 2, !tbaa !14
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i16 1617, ptr %8, align 2, !tbaa !14
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 18
  store i16 1617, ptr %9, align 2, !tbaa !14
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 20
  store i16 1617, ptr %10, align 2, !tbaa !14
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 22
  store i16 1617, ptr %11, align 2, !tbaa !14
  %12 = getelementptr inbounds nuw i8, ptr %0, i64 24
  store i16 1617, ptr %12, align 2, !tbaa !14
  %13 = getelementptr inbounds nuw i8, ptr %0, i64 26
  store i16 1617, ptr %13, align 2, !tbaa !14
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 28
  store i16 1617, ptr %14, align 2, !tbaa !14
  %15 = getelementptr inbounds nuw i8, ptr %0, i64 30
  store i16 1617, ptr %15, align 2, !tbaa !14
  %16 = getelementptr inbounds nuw i8, ptr %0, i64 32
  store i16 1617, ptr %16, align 2, !tbaa !14
  %17 = getelementptr inbounds nuw i8, ptr %0, i64 34
  store i16 1617, ptr %17, align 2, !tbaa !14
  %18 = getelementptr inbounds nuw i8, ptr %0, i64 36
  store i16 1617, ptr %18, align 2, !tbaa !14
  %19 = add nuw nsw i64 %.0262332, 1
  %exitcond.not = icmp eq i64 %19, 19
  br i1 %exitcond.not, label %.preheader322, label %.preheader324, !llvm.loop !16

.preheader322:                                    ; preds = %.preheader324, %44
  %.0260335 = phi i64 [ %45, %44 ], [ 0, %.preheader324 ]
  %20 = and i64 %.0260335, 1
  %21 = icmp eq i64 %20, 0
  %22 = select i1 %21, i16 12625, i16 -11012
  %23 = getelementptr inbounds nuw [722 x i8], ptr @arr_4, i64 %.0260335
  br label %.preheader321

.preheader321:                                    ; preds = %.preheader322, %.preheader321
  %.0259334 = phi i64 [ 0, %.preheader322 ], [ %43, %.preheader321 ]
  %24 = getelementptr inbounds nuw [38 x i8], ptr %23, i64 %.0259334
  store i16 %22, ptr %24, align 2, !tbaa !14
  %25 = getelementptr inbounds nuw i8, ptr %24, i64 2
  store i16 %22, ptr %25, align 2, !tbaa !14
  %26 = getelementptr inbounds nuw i8, ptr %24, i64 4
  store i16 %22, ptr %26, align 2, !tbaa !14
  %27 = getelementptr inbounds nuw i8, ptr %24, i64 6
  store i16 %22, ptr %27, align 2, !tbaa !14
  %28 = getelementptr inbounds nuw i8, ptr %24, i64 8
  store i16 %22, ptr %28, align 2, !tbaa !14
  %29 = getelementptr inbounds nuw i8, ptr %24, i64 10
  store i16 %22, ptr %29, align 2, !tbaa !14
  %30 = getelementptr inbounds nuw i8, ptr %24, i64 12
  store i16 %22, ptr %30, align 2, !tbaa !14
  %31 = getelementptr inbounds nuw i8, ptr %24, i64 14
  store i16 %22, ptr %31, align 2, !tbaa !14
  %32 = getelementptr inbounds nuw i8, ptr %24, i64 16
  store i16 %22, ptr %32, align 2, !tbaa !14
  %33 = getelementptr inbounds nuw i8, ptr %24, i64 18
  store i16 %22, ptr %33, align 2, !tbaa !14
  %34 = getelementptr inbounds nuw i8, ptr %24, i64 20
  store i16 %22, ptr %34, align 2, !tbaa !14
  %35 = getelementptr inbounds nuw i8, ptr %24, i64 22
  store i16 %22, ptr %35, align 2, !tbaa !14
  %36 = getelementptr inbounds nuw i8, ptr %24, i64 24
  store i16 %22, ptr %36, align 2, !tbaa !14
  %37 = getelementptr inbounds nuw i8, ptr %24, i64 26
  store i16 %22, ptr %37, align 2, !tbaa !14
  %38 = getelementptr inbounds nuw i8, ptr %24, i64 28
  store i16 %22, ptr %38, align 2, !tbaa !14
  %39 = getelementptr inbounds nuw i8, ptr %24, i64 30
  store i16 %22, ptr %39, align 2, !tbaa !14
  %40 = getelementptr inbounds nuw i8, ptr %24, i64 32
  store i16 %22, ptr %40, align 2, !tbaa !14
  %41 = getelementptr inbounds nuw i8, ptr %24, i64 34
  store i16 %22, ptr %41, align 2, !tbaa !14
  %42 = getelementptr inbounds nuw i8, ptr %24, i64 36
  store i16 %22, ptr %42, align 2, !tbaa !14
  %43 = add nuw nsw i64 %.0259334, 1
  %exitcond393.not = icmp eq i64 %43, 19
  br i1 %exitcond393.not, label %44, label %.preheader321, !llvm.loop !18

44:                                               ; preds = %.preheader321
  %45 = add nuw nsw i64 %.0260335, 1
  %exitcond394.not = icmp eq i64 %45, 19
  br i1 %exitcond394.not, label %.preheader319, label %.preheader322, !llvm.loop !19

.preheader319:                                    ; preds = %44, %67
  %.0257338 = phi i64 [ %68, %67 ], [ 0, %44 ]
  %46 = getelementptr inbounds nuw [2888 x i8], ptr @arr_5, i64 %.0257338
  br label %.preheader318

.preheader318:                                    ; preds = %.preheader319, %.preheader318
  %.0256337 = phi i64 [ 0, %.preheader319 ], [ %66, %.preheader318 ]
  %47 = getelementptr inbounds nuw [152 x i8], ptr %46, i64 %.0256337
  store i64 7001595605587594871, ptr %47, align 8, !tbaa !9
  %48 = getelementptr inbounds nuw i8, ptr %47, i64 8
  store i64 7001595605587594871, ptr %48, align 8, !tbaa !9
  %49 = getelementptr inbounds nuw i8, ptr %47, i64 16
  store i64 7001595605587594871, ptr %49, align 8, !tbaa !9
  %50 = getelementptr inbounds nuw i8, ptr %47, i64 24
  store i64 7001595605587594871, ptr %50, align 8, !tbaa !9
  %51 = getelementptr inbounds nuw i8, ptr %47, i64 32
  store i64 7001595605587594871, ptr %51, align 8, !tbaa !9
  %52 = getelementptr inbounds nuw i8, ptr %47, i64 40
  store i64 7001595605587594871, ptr %52, align 8, !tbaa !9
  %53 = getelementptr inbounds nuw i8, ptr %47, i64 48
  store i64 7001595605587594871, ptr %53, align 8, !tbaa !9
  %54 = getelementptr inbounds nuw i8, ptr %47, i64 56
  store i64 7001595605587594871, ptr %54, align 8, !tbaa !9
  %55 = getelementptr inbounds nuw i8, ptr %47, i64 64
  store i64 7001595605587594871, ptr %55, align 8, !tbaa !9
  %56 = getelementptr inbounds nuw i8, ptr %47, i64 72
  store i64 7001595605587594871, ptr %56, align 8, !tbaa !9
  %57 = getelementptr inbounds nuw i8, ptr %47, i64 80
  store i64 7001595605587594871, ptr %57, align 8, !tbaa !9
  %58 = getelementptr inbounds nuw i8, ptr %47, i64 88
  store i64 7001595605587594871, ptr %58, align 8, !tbaa !9
  %59 = getelementptr inbounds nuw i8, ptr %47, i64 96
  store i64 7001595605587594871, ptr %59, align 8, !tbaa !9
  %60 = getelementptr inbounds nuw i8, ptr %47, i64 104
  store i64 7001595605587594871, ptr %60, align 8, !tbaa !9
  %61 = getelementptr inbounds nuw i8, ptr %47, i64 112
  store i64 7001595605587594871, ptr %61, align 8, !tbaa !9
  %62 = getelementptr inbounds nuw i8, ptr %47, i64 120
  store i64 7001595605587594871, ptr %62, align 8, !tbaa !9
  %63 = getelementptr inbounds nuw i8, ptr %47, i64 128
  store i64 7001595605587594871, ptr %63, align 8, !tbaa !9
  %64 = getelementptr inbounds nuw i8, ptr %47, i64 136
  store i64 7001595605587594871, ptr %64, align 8, !tbaa !9
  %65 = getelementptr inbounds nuw i8, ptr %47, i64 144
  store i64 7001595605587594871, ptr %65, align 8, !tbaa !9
  %66 = add nuw nsw i64 %.0256337, 1
  %exitcond396.not = icmp eq i64 %66, 19
  br i1 %exitcond396.not, label %67, label %.preheader318, !llvm.loop !20

67:                                               ; preds = %.preheader318
  %68 = add nuw nsw i64 %.0257338, 1
  %exitcond397.not = icmp eq i64 %68, 19
  br i1 %exitcond397.not, label %.preheader316, label %.preheader319, !llvm.loop !21

.preheader316:                                    ; preds = %67, %.preheader316
  %.0254340 = phi i64 [ %88, %.preheader316 ], [ 0, %67 ]
  %69 = getelementptr inbounds nuw [76 x i8], ptr @arr_6, i64 %.0254340
  store i32 -1330085758, ptr %69, align 4, !tbaa !22
  %70 = getelementptr inbounds nuw i8, ptr %69, i64 4
  store i32 -1709453595, ptr %70, align 4, !tbaa !22
  %71 = getelementptr inbounds nuw i8, ptr %69, i64 8
  store i32 -1330085758, ptr %71, align 4, !tbaa !22
  %72 = getelementptr inbounds nuw i8, ptr %69, i64 12
  store i32 -1709453595, ptr %72, align 4, !tbaa !22
  %73 = getelementptr inbounds nuw i8, ptr %69, i64 16
  store i32 -1330085758, ptr %73, align 4, !tbaa !22
  %74 = getelementptr inbounds nuw i8, ptr %69, i64 20
  store i32 -1709453595, ptr %74, align 4, !tbaa !22
  %75 = getelementptr inbounds nuw i8, ptr %69, i64 24
  store i32 -1330085758, ptr %75, align 4, !tbaa !22
  %76 = getelementptr inbounds nuw i8, ptr %69, i64 28
  store i32 -1709453595, ptr %76, align 4, !tbaa !22
  %77 = getelementptr inbounds nuw i8, ptr %69, i64 32
  store i32 -1330085758, ptr %77, align 4, !tbaa !22
  %78 = getelementptr inbounds nuw i8, ptr %69, i64 36
  store i32 -1709453595, ptr %78, align 4, !tbaa !22
  %79 = getelementptr inbounds nuw i8, ptr %69, i64 40
  store i32 -1330085758, ptr %79, align 4, !tbaa !22
  %80 = getelementptr inbounds nuw i8, ptr %69, i64 44
  store i32 -1709453595, ptr %80, align 4, !tbaa !22
  %81 = getelementptr inbounds nuw i8, ptr %69, i64 48
  store i32 -1330085758, ptr %81, align 4, !tbaa !22
  %82 = getelementptr inbounds nuw i8, ptr %69, i64 52
  store i32 -1709453595, ptr %82, align 4, !tbaa !22
  %83 = getelementptr inbounds nuw i8, ptr %69, i64 56
  store i32 -1330085758, ptr %83, align 4, !tbaa !22
  %84 = getelementptr inbounds nuw i8, ptr %69, i64 60
  store i32 -1709453595, ptr %84, align 4, !tbaa !22
  %85 = getelementptr inbounds nuw i8, ptr %69, i64 64
  store i32 -1330085758, ptr %85, align 4, !tbaa !22
  %86 = getelementptr inbounds nuw i8, ptr %69, i64 68
  store i32 -1709453595, ptr %86, align 4, !tbaa !22
  %87 = getelementptr inbounds nuw i8, ptr %69, i64 72
  store i32 -1330085758, ptr %87, align 4, !tbaa !22
  %88 = add nuw nsw i64 %.0254340, 1
  %exitcond399.not = icmp eq i64 %88, 19
  br i1 %exitcond399.not, label %.preheader314, label %.preheader316, !llvm.loop !23

.preheader314:                                    ; preds = %.preheader316, %.preheader314
  %.0252342 = phi i64 [ %108, %.preheader314 ], [ 0, %.preheader316 ]
  %89 = getelementptr inbounds nuw [152 x i8], ptr @arr_7, i64 %.0252342
  store i64 -5043607227811544355, ptr %89, align 8, !tbaa !9
  %90 = getelementptr inbounds nuw i8, ptr %89, i64 8
  store i64 -5043607227811544355, ptr %90, align 8, !tbaa !9
  %91 = getelementptr inbounds nuw i8, ptr %89, i64 16
  store i64 -5043607227811544355, ptr %91, align 8, !tbaa !9
  %92 = getelementptr inbounds nuw i8, ptr %89, i64 24
  store i64 -5043607227811544355, ptr %92, align 8, !tbaa !9
  %93 = getelementptr inbounds nuw i8, ptr %89, i64 32
  store i64 -5043607227811544355, ptr %93, align 8, !tbaa !9
  %94 = getelementptr inbounds nuw i8, ptr %89, i64 40
  store i64 -5043607227811544355, ptr %94, align 8, !tbaa !9
  %95 = getelementptr inbounds nuw i8, ptr %89, i64 48
  store i64 -5043607227811544355, ptr %95, align 8, !tbaa !9
  %96 = getelementptr inbounds nuw i8, ptr %89, i64 56
  store i64 -5043607227811544355, ptr %96, align 8, !tbaa !9
  %97 = getelementptr inbounds nuw i8, ptr %89, i64 64
  store i64 -5043607227811544355, ptr %97, align 8, !tbaa !9
  %98 = getelementptr inbounds nuw i8, ptr %89, i64 72
  store i64 -5043607227811544355, ptr %98, align 8, !tbaa !9
  %99 = getelementptr inbounds nuw i8, ptr %89, i64 80
  store i64 -5043607227811544355, ptr %99, align 8, !tbaa !9
  %100 = getelementptr inbounds nuw i8, ptr %89, i64 88
  store i64 -5043607227811544355, ptr %100, align 8, !tbaa !9
  %101 = getelementptr inbounds nuw i8, ptr %89, i64 96
  store i64 -5043607227811544355, ptr %101, align 8, !tbaa !9
  %102 = getelementptr inbounds nuw i8, ptr %89, i64 104
  store i64 -5043607227811544355, ptr %102, align 8, !tbaa !9
  %103 = getelementptr inbounds nuw i8, ptr %89, i64 112
  store i64 -5043607227811544355, ptr %103, align 8, !tbaa !9
  %104 = getelementptr inbounds nuw i8, ptr %89, i64 120
  store i64 -5043607227811544355, ptr %104, align 8, !tbaa !9
  %105 = getelementptr inbounds nuw i8, ptr %89, i64 128
  store i64 -5043607227811544355, ptr %105, align 8, !tbaa !9
  %106 = getelementptr inbounds nuw i8, ptr %89, i64 136
  store i64 -5043607227811544355, ptr %106, align 8, !tbaa !9
  %107 = getelementptr inbounds nuw i8, ptr %89, i64 144
  store i64 -5043607227811544355, ptr %107, align 8, !tbaa !9
  %108 = add nuw nsw i64 %.0252342, 1
  %exitcond401.not = icmp eq i64 %108, 19
  br i1 %exitcond401.not, label %.preheader312, label %.preheader314, !llvm.loop !24

.preheader312:                                    ; preds = %.preheader314, %111
  %.0250348 = phi i64 [ %112, %111 ], [ 0, %.preheader314 ]
  %109 = getelementptr inbounds nuw [9904396 x i8], ptr @arr_8, i64 %.0250348
  br label %.preheader311

.preheader311:                                    ; preds = %.preheader312, %114
  %.0249347 = phi i64 [ 0, %.preheader312 ], [ %115, %114 ]
  %110 = getelementptr inbounds nuw [521284 x i8], ptr %109, i64 %.0249347
  br label %.preheader310

111:                                              ; preds = %114
  %112 = add nuw nsw i64 %.0250348, 1
  %exitcond407.not = icmp eq i64 %112, 19
  br i1 %exitcond407.not, label %.preheader306, label %.preheader312, !llvm.loop !25

.preheader310:                                    ; preds = %.preheader311, %117
  %.0248346 = phi i64 [ 0, %.preheader311 ], [ %118, %117 ]
  %113 = getelementptr inbounds nuw [27436 x i8], ptr %110, i64 %.0248346
  br label %.preheader309

114:                                              ; preds = %117
  %115 = add nuw nsw i64 %.0249347, 1
  %exitcond406.not = icmp eq i64 %115, 19
  br i1 %exitcond406.not, label %111, label %.preheader311, !llvm.loop !26

.preheader309:                                    ; preds = %.preheader310, %139
  %.0247345 = phi i64 [ 0, %.preheader310 ], [ %140, %139 ]
  %116 = getelementptr inbounds nuw [1444 x i8], ptr %113, i64 %.0247345
  br label %.preheader308

117:                                              ; preds = %139
  %118 = add nuw nsw i64 %.0248346, 1
  %exitcond405.not = icmp eq i64 %118, 19
  br i1 %exitcond405.not, label %114, label %.preheader310, !llvm.loop !27

.preheader308:                                    ; preds = %.preheader309, %.preheader308
  %.0246344 = phi i64 [ 0, %.preheader309 ], [ %138, %.preheader308 ]
  %119 = getelementptr inbounds nuw [76 x i8], ptr %116, i64 %.0246344
  store i32 -1520014333, ptr %119, align 4, !tbaa !22
  %120 = getelementptr inbounds nuw i8, ptr %119, i64 4
  store i32 -1045091415, ptr %120, align 4, !tbaa !22
  %121 = getelementptr inbounds nuw i8, ptr %119, i64 8
  store i32 -1520014333, ptr %121, align 4, !tbaa !22
  %122 = getelementptr inbounds nuw i8, ptr %119, i64 12
  store i32 -1045091415, ptr %122, align 4, !tbaa !22
  %123 = getelementptr inbounds nuw i8, ptr %119, i64 16
  store i32 -1520014333, ptr %123, align 4, !tbaa !22
  %124 = getelementptr inbounds nuw i8, ptr %119, i64 20
  store i32 -1045091415, ptr %124, align 4, !tbaa !22
  %125 = getelementptr inbounds nuw i8, ptr %119, i64 24
  store i32 -1520014333, ptr %125, align 4, !tbaa !22
  %126 = getelementptr inbounds nuw i8, ptr %119, i64 28
  store i32 -1045091415, ptr %126, align 4, !tbaa !22
  %127 = getelementptr inbounds nuw i8, ptr %119, i64 32
  store i32 -1520014333, ptr %127, align 4, !tbaa !22
  %128 = getelementptr inbounds nuw i8, ptr %119, i64 36
  store i32 -1045091415, ptr %128, align 4, !tbaa !22
  %129 = getelementptr inbounds nuw i8, ptr %119, i64 40
  store i32 -1520014333, ptr %129, align 4, !tbaa !22
  %130 = getelementptr inbounds nuw i8, ptr %119, i64 44
  store i32 -1045091415, ptr %130, align 4, !tbaa !22
  %131 = getelementptr inbounds nuw i8, ptr %119, i64 48
  store i32 -1520014333, ptr %131, align 4, !tbaa !22
  %132 = getelementptr inbounds nuw i8, ptr %119, i64 52
  store i32 -1045091415, ptr %132, align 4, !tbaa !22
  %133 = getelementptr inbounds nuw i8, ptr %119, i64 56
  store i32 -1520014333, ptr %133, align 4, !tbaa !22
  %134 = getelementptr inbounds nuw i8, ptr %119, i64 60
  store i32 -1045091415, ptr %134, align 4, !tbaa !22
  %135 = getelementptr inbounds nuw i8, ptr %119, i64 64
  store i32 -1520014333, ptr %135, align 4, !tbaa !22
  %136 = getelementptr inbounds nuw i8, ptr %119, i64 68
  store i32 -1045091415, ptr %136, align 4, !tbaa !22
  %137 = getelementptr inbounds nuw i8, ptr %119, i64 72
  store i32 -1520014333, ptr %137, align 4, !tbaa !22
  %138 = add nuw nsw i64 %.0246344, 1
  %exitcond403.not = icmp eq i64 %138, 19
  br i1 %exitcond403.not, label %139, label %.preheader308, !llvm.loop !28

139:                                              ; preds = %.preheader308
  %140 = add nuw nsw i64 %.0247345, 1
  %exitcond404.not = icmp eq i64 %140, 19
  br i1 %exitcond404.not, label %117, label %.preheader309, !llvm.loop !29

.preheader306:                                    ; preds = %111, %146
  %.0244352 = phi i64 [ %147, %146 ], [ 0, %111 ]
  %141 = getelementptr inbounds nuw [27436 x i8], ptr @arr_9, i64 %.0244352
  br label %.preheader305

.preheader305:                                    ; preds = %.preheader306, %168
  %.0243351 = phi i64 [ 0, %.preheader306 ], [ %169, %168 ]
  %142 = and i64 %.0243351, 1
  %143 = icmp eq i64 %142, 0
  %144 = select i1 %143, i32 -104795881, i32 -2072549622
  %145 = getelementptr inbounds nuw [1444 x i8], ptr %141, i64 %.0243351
  br label %.preheader304

146:                                              ; preds = %168
  %147 = add nuw nsw i64 %.0244352, 1
  %exitcond411.not = icmp eq i64 %147, 19
  br i1 %exitcond411.not, label %.preheader302, label %.preheader306, !llvm.loop !30

.preheader304:                                    ; preds = %.preheader305, %.preheader304
  %.0242350 = phi i64 [ 0, %.preheader305 ], [ %167, %.preheader304 ]
  %148 = getelementptr inbounds nuw [76 x i8], ptr %145, i64 %.0242350
  store i32 %144, ptr %148, align 4, !tbaa !22
  %149 = getelementptr inbounds nuw i8, ptr %148, i64 4
  store i32 %144, ptr %149, align 4, !tbaa !22
  %150 = getelementptr inbounds nuw i8, ptr %148, i64 8
  store i32 %144, ptr %150, align 4, !tbaa !22
  %151 = getelementptr inbounds nuw i8, ptr %148, i64 12
  store i32 %144, ptr %151, align 4, !tbaa !22
  %152 = getelementptr inbounds nuw i8, ptr %148, i64 16
  store i32 %144, ptr %152, align 4, !tbaa !22
  %153 = getelementptr inbounds nuw i8, ptr %148, i64 20
  store i32 %144, ptr %153, align 4, !tbaa !22
  %154 = getelementptr inbounds nuw i8, ptr %148, i64 24
  store i32 %144, ptr %154, align 4, !tbaa !22
  %155 = getelementptr inbounds nuw i8, ptr %148, i64 28
  store i32 %144, ptr %155, align 4, !tbaa !22
  %156 = getelementptr inbounds nuw i8, ptr %148, i64 32
  store i32 %144, ptr %156, align 4, !tbaa !22
  %157 = getelementptr inbounds nuw i8, ptr %148, i64 36
  store i32 %144, ptr %157, align 4, !tbaa !22
  %158 = getelementptr inbounds nuw i8, ptr %148, i64 40
  store i32 %144, ptr %158, align 4, !tbaa !22
  %159 = getelementptr inbounds nuw i8, ptr %148, i64 44
  store i32 %144, ptr %159, align 4, !tbaa !22
  %160 = getelementptr inbounds nuw i8, ptr %148, i64 48
  store i32 %144, ptr %160, align 4, !tbaa !22
  %161 = getelementptr inbounds nuw i8, ptr %148, i64 52
  store i32 %144, ptr %161, align 4, !tbaa !22
  %162 = getelementptr inbounds nuw i8, ptr %148, i64 56
  store i32 %144, ptr %162, align 4, !tbaa !22
  %163 = getelementptr inbounds nuw i8, ptr %148, i64 60
  store i32 %144, ptr %163, align 4, !tbaa !22
  %164 = getelementptr inbounds nuw i8, ptr %148, i64 64
  store i32 %144, ptr %164, align 4, !tbaa !22
  %165 = getelementptr inbounds nuw i8, ptr %148, i64 68
  store i32 %144, ptr %165, align 4, !tbaa !22
  %166 = getelementptr inbounds nuw i8, ptr %148, i64 72
  store i32 %144, ptr %166, align 4, !tbaa !22
  %167 = add nuw nsw i64 %.0242350, 1
  %exitcond409.not = icmp eq i64 %167, 19
  br i1 %exitcond409.not, label %168, label %.preheader304, !llvm.loop !31

168:                                              ; preds = %.preheader304
  %169 = add nuw nsw i64 %.0243351, 1
  %exitcond410.not = icmp eq i64 %169, 19
  br i1 %exitcond410.not, label %146, label %.preheader305, !llvm.loop !32

.preheader302:                                    ; preds = %146, %172
  %.0240359 = phi i64 [ %173, %172 ], [ 0, %146 ]
  %170 = getelementptr inbounds nuw [94091762 x i8], ptr @arr_10, i64 %.0240359
  br label %.preheader301

.preheader301:                                    ; preds = %.preheader302, %175
  %.0239358 = phi i64 [ 0, %.preheader302 ], [ %176, %175 ]
  %171 = getelementptr inbounds nuw [4952198 x i8], ptr %170, i64 %.0239358
  br label %.preheader300

172:                                              ; preds = %175
  %173 = add nuw nsw i64 %.0240359, 1
  %exitcond418.not = icmp eq i64 %173, 19
  br i1 %exitcond418.not, label %.preheader296, label %.preheader302, !llvm.loop !33

.preheader300:                                    ; preds = %.preheader301, %178
  %.0238357 = phi i64 [ 0, %.preheader301 ], [ %179, %178 ]
  %174 = getelementptr inbounds nuw [260642 x i8], ptr %171, i64 %.0238357
  br label %.preheader299

175:                                              ; preds = %178
  %176 = add nuw nsw i64 %.0239358, 1
  %exitcond417.not = icmp eq i64 %176, 19
  br i1 %exitcond417.not, label %172, label %.preheader301, !llvm.loop !34

.preheader299:                                    ; preds = %.preheader300, %181
  %.0237356 = phi i64 [ 0, %.preheader300 ], [ %182, %181 ]
  %177 = getelementptr inbounds nuw [13718 x i8], ptr %174, i64 %.0237356
  br label %.preheader298

178:                                              ; preds = %181
  %179 = add nuw nsw i64 %.0238357, 1
  %exitcond416.not = icmp eq i64 %179, 19
  br i1 %exitcond416.not, label %175, label %.preheader300, !llvm.loop !35

.preheader298:                                    ; preds = %.preheader299, %203
  %.0236355 = phi i64 [ 0, %.preheader299 ], [ %204, %203 ]
  %180 = getelementptr inbounds nuw [722 x i8], ptr %177, i64 %.0236355
  br label %.preheader297

181:                                              ; preds = %203
  %182 = add nuw nsw i64 %.0237356, 1
  %exitcond415.not = icmp eq i64 %182, 19
  br i1 %exitcond415.not, label %178, label %.preheader299, !llvm.loop !36

.preheader297:                                    ; preds = %.preheader298, %.preheader297
  %.0235354 = phi i64 [ 0, %.preheader298 ], [ %202, %.preheader297 ]
  %183 = getelementptr inbounds nuw [38 x i8], ptr %180, i64 %.0235354
  store i16 -24042, ptr %183, align 2, !tbaa !14
  %184 = getelementptr inbounds nuw i8, ptr %183, i64 2
  store i16 -24042, ptr %184, align 2, !tbaa !14
  %185 = getelementptr inbounds nuw i8, ptr %183, i64 4
  store i16 -24042, ptr %185, align 2, !tbaa !14
  %186 = getelementptr inbounds nuw i8, ptr %183, i64 6
  store i16 -24042, ptr %186, align 2, !tbaa !14
  %187 = getelementptr inbounds nuw i8, ptr %183, i64 8
  store i16 -24042, ptr %187, align 2, !tbaa !14
  %188 = getelementptr inbounds nuw i8, ptr %183, i64 10
  store i16 -24042, ptr %188, align 2, !tbaa !14
  %189 = getelementptr inbounds nuw i8, ptr %183, i64 12
  store i16 -24042, ptr %189, align 2, !tbaa !14
  %190 = getelementptr inbounds nuw i8, ptr %183, i64 14
  store i16 -24042, ptr %190, align 2, !tbaa !14
  %191 = getelementptr inbounds nuw i8, ptr %183, i64 16
  store i16 -24042, ptr %191, align 2, !tbaa !14
  %192 = getelementptr inbounds nuw i8, ptr %183, i64 18
  store i16 -24042, ptr %192, align 2, !tbaa !14
  %193 = getelementptr inbounds nuw i8, ptr %183, i64 20
  store i16 -24042, ptr %193, align 2, !tbaa !14
  %194 = getelementptr inbounds nuw i8, ptr %183, i64 22
  store i16 -24042, ptr %194, align 2, !tbaa !14
  %195 = getelementptr inbounds nuw i8, ptr %183, i64 24
  store i16 -24042, ptr %195, align 2, !tbaa !14
  %196 = getelementptr inbounds nuw i8, ptr %183, i64 26
  store i16 -24042, ptr %196, align 2, !tbaa !14
  %197 = getelementptr inbounds nuw i8, ptr %183, i64 28
  store i16 -24042, ptr %197, align 2, !tbaa !14
  %198 = getelementptr inbounds nuw i8, ptr %183, i64 30
  store i16 -24042, ptr %198, align 2, !tbaa !14
  %199 = getelementptr inbounds nuw i8, ptr %183, i64 32
  store i16 -24042, ptr %199, align 2, !tbaa !14
  %200 = getelementptr inbounds nuw i8, ptr %183, i64 34
  store i16 -24042, ptr %200, align 2, !tbaa !14
  %201 = getelementptr inbounds nuw i8, ptr %183, i64 36
  store i16 -24042, ptr %201, align 2, !tbaa !14
  %202 = add nuw nsw i64 %.0235354, 1
  %exitcond413.not = icmp eq i64 %202, 19
  br i1 %exitcond413.not, label %203, label %.preheader297, !llvm.loop !37

203:                                              ; preds = %.preheader297
  %204 = add nuw nsw i64 %.0236355, 1
  %exitcond414.not = icmp eq i64 %204, 19
  br i1 %exitcond414.not, label %181, label %.preheader298, !llvm.loop !38

.preheader296:                                    ; preds = %172
  store i32 1525022686, ptr @arr_19, align 16, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 4), align 4, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 8), align 8, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 12), align 4, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 16), align 16, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 20), align 4, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 24), align 8, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 28), align 4, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 32), align 16, !tbaa !22
  store i32 1525022686, ptr getelementptr inbounds nuw (i8, ptr @arr_19, i64 36), align 4, !tbaa !22
  store i32 -545889451, ptr @arr_21, align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 4), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 8), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 12), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 16), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 20), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 24), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 28), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 32), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 36), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 40), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 44), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 48), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 52), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 56), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 60), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 64), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 68), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 72), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 76), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 80), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 84), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 88), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 92), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 96), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 100), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 104), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 108), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 112), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 116), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 120), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 124), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 128), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 132), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 136), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 140), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 144), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 148), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 152), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 156), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 160), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 164), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 168), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 172), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 176), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 180), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 184), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 188), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 192), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 196), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 200), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 204), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 208), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 212), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 216), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 220), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 224), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 228), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 232), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 236), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 240), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 244), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 248), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 252), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 256), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 260), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 264), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 268), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 272), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 276), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 280), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 284), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 288), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 292), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 296), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 300), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 304), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 308), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 312), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 316), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 320), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 324), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 328), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 332), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 336), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 340), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 344), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 348), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 352), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 356), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 360), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 364), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 368), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 372), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 376), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 380), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 384), align 16, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 388), align 4, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 392), align 8, !tbaa !22
  store i32 -545889451, ptr getelementptr inbounds nuw (i8, ptr @arr_21, i64 396), align 4, !tbaa !22
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(10) @arr_22, i8 -47, i64 10, i1 false), !tbaa !11
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(10000) @arr_23, i8 1, i64 10000, i1 false), !tbaa !12
  br label %.preheader287

.preheader287:                                    ; preds = %.preheader296, %210
  %.0225372 = phi i64 [ %211, %210 ], [ 0, %.preheader296 ]
  %205 = and i64 %.0225372, 1
  %206 = icmp eq i64 %205, 0
  %207 = select i1 %206, i16 5612, i16 9813
  %208 = getelementptr inbounds nuw [260642 x i8], ptr @arr_12, i64 %.0225372
  br label %.preheader286

.preheader286:                                    ; preds = %.preheader287, %213
  %.0224371 = phi i64 [ 0, %.preheader287 ], [ %214, %213 ]
  %209 = getelementptr inbounds nuw [13718 x i8], ptr %208, i64 %.0224371
  br label %.preheader285

210:                                              ; preds = %213
  %211 = add nuw nsw i64 %.0225372, 1
  %exitcond427.not = icmp eq i64 %211, 19
  br i1 %exitcond427.not, label %.preheader282, label %.preheader287, !llvm.loop !39

.preheader285:                                    ; preds = %.preheader286, %235
  %.0223370 = phi i64 [ 0, %.preheader286 ], [ %236, %235 ]
  %212 = getelementptr inbounds nuw [722 x i8], ptr %209, i64 %.0223370
  br label %.preheader284

213:                                              ; preds = %235
  %214 = add nuw nsw i64 %.0224371, 1
  %exitcond426.not = icmp eq i64 %214, 19
  br i1 %exitcond426.not, label %210, label %.preheader286, !llvm.loop !40

.preheader284:                                    ; preds = %.preheader285, %.preheader284
  %.0222369 = phi i64 [ 0, %.preheader285 ], [ %234, %.preheader284 ]
  %215 = getelementptr inbounds nuw [38 x i8], ptr %212, i64 %.0222369
  store i16 %207, ptr %215, align 2, !tbaa !14
  %216 = getelementptr inbounds nuw i8, ptr %215, i64 2
  store i16 %207, ptr %216, align 2, !tbaa !14
  %217 = getelementptr inbounds nuw i8, ptr %215, i64 4
  store i16 %207, ptr %217, align 2, !tbaa !14
  %218 = getelementptr inbounds nuw i8, ptr %215, i64 6
  store i16 %207, ptr %218, align 2, !tbaa !14
  %219 = getelementptr inbounds nuw i8, ptr %215, i64 8
  store i16 %207, ptr %219, align 2, !tbaa !14
  %220 = getelementptr inbounds nuw i8, ptr %215, i64 10
  store i16 %207, ptr %220, align 2, !tbaa !14
  %221 = getelementptr inbounds nuw i8, ptr %215, i64 12
  store i16 %207, ptr %221, align 2, !tbaa !14
  %222 = getelementptr inbounds nuw i8, ptr %215, i64 14
  store i16 %207, ptr %222, align 2, !tbaa !14
  %223 = getelementptr inbounds nuw i8, ptr %215, i64 16
  store i16 %207, ptr %223, align 2, !tbaa !14
  %224 = getelementptr inbounds nuw i8, ptr %215, i64 18
  store i16 %207, ptr %224, align 2, !tbaa !14
  %225 = getelementptr inbounds nuw i8, ptr %215, i64 20
  store i16 %207, ptr %225, align 2, !tbaa !14
  %226 = getelementptr inbounds nuw i8, ptr %215, i64 22
  store i16 %207, ptr %226, align 2, !tbaa !14
  %227 = getelementptr inbounds nuw i8, ptr %215, i64 24
  store i16 %207, ptr %227, align 2, !tbaa !14
  %228 = getelementptr inbounds nuw i8, ptr %215, i64 26
  store i16 %207, ptr %228, align 2, !tbaa !14
  %229 = getelementptr inbounds nuw i8, ptr %215, i64 28
  store i16 %207, ptr %229, align 2, !tbaa !14
  %230 = getelementptr inbounds nuw i8, ptr %215, i64 30
  store i16 %207, ptr %230, align 2, !tbaa !14
  %231 = getelementptr inbounds nuw i8, ptr %215, i64 32
  store i16 %207, ptr %231, align 2, !tbaa !14
  %232 = getelementptr inbounds nuw i8, ptr %215, i64 34
  store i16 %207, ptr %232, align 2, !tbaa !14
  %233 = getelementptr inbounds nuw i8, ptr %215, i64 36
  store i16 %207, ptr %233, align 2, !tbaa !14
  %234 = add nuw nsw i64 %.0222369, 1
  %exitcond424.not = icmp eq i64 %234, 19
  br i1 %exitcond424.not, label %235, label %.preheader284, !llvm.loop !41

235:                                              ; preds = %.preheader284
  %236 = add nuw nsw i64 %.0223370, 1
  %exitcond425.not = icmp eq i64 %236, 19
  br i1 %exitcond425.not, label %213, label %.preheader285, !llvm.loop !42

.preheader282:                                    ; preds = %210, %239
  %.0220378 = phi i64 [ %240, %239 ], [ 0, %210 ]
  %237 = getelementptr inbounds nuw [2476099 x i8], ptr @arr_13, i64 %.0220378
  br label %.preheader281

.preheader281:                                    ; preds = %.preheader282, %242
  %.0219377 = phi i64 [ 0, %.preheader282 ], [ %243, %242 ]
  %238 = getelementptr inbounds nuw [130321 x i8], ptr %237, i64 %.0219377
  br label %.preheader280

239:                                              ; preds = %242
  %240 = add nuw nsw i64 %.0220378, 1
  %exitcond433.not = icmp eq i64 %240, 19
  br i1 %exitcond433.not, label %.preheader276, label %.preheader282, !llvm.loop !43

.preheader280:                                    ; preds = %.preheader281, %245
  %.0218376 = phi i64 [ 0, %.preheader281 ], [ %246, %245 ]
  %241 = getelementptr inbounds nuw [6859 x i8], ptr %238, i64 %.0218376
  br label %.preheader279

242:                                              ; preds = %245
  %243 = add nuw nsw i64 %.0219377, 1
  %exitcond432.not = icmp eq i64 %243, 19
  br i1 %exitcond432.not, label %239, label %.preheader281, !llvm.loop !44

.preheader279:                                    ; preds = %.preheader280, %267
  %.0217375 = phi i64 [ 0, %.preheader280 ], [ %268, %267 ]
  %244 = getelementptr inbounds nuw [361 x i8], ptr %241, i64 %.0217375
  br label %.preheader278

245:                                              ; preds = %267
  %246 = add nuw nsw i64 %.0218376, 1
  %exitcond431.not = icmp eq i64 %246, 19
  br i1 %exitcond431.not, label %242, label %.preheader280, !llvm.loop !45

.preheader278:                                    ; preds = %.preheader279, %.preheader278
  %.0216374 = phi i64 [ 0, %.preheader279 ], [ %266, %.preheader278 ]
  %247 = getelementptr inbounds nuw [19 x i8], ptr %244, i64 %.0216374
  store i8 116, ptr %247, align 1, !tbaa !11
  %248 = getelementptr inbounds nuw i8, ptr %247, i64 1
  store i8 -115, ptr %248, align 1, !tbaa !11
  %249 = getelementptr inbounds nuw i8, ptr %247, i64 2
  store i8 116, ptr %249, align 1, !tbaa !11
  %250 = getelementptr inbounds nuw i8, ptr %247, i64 3
  store i8 -115, ptr %250, align 1, !tbaa !11
  %251 = getelementptr inbounds nuw i8, ptr %247, i64 4
  store i8 116, ptr %251, align 1, !tbaa !11
  %252 = getelementptr inbounds nuw i8, ptr %247, i64 5
  store i8 -115, ptr %252, align 1, !tbaa !11
  %253 = getelementptr inbounds nuw i8, ptr %247, i64 6
  store i8 116, ptr %253, align 1, !tbaa !11
  %254 = getelementptr inbounds nuw i8, ptr %247, i64 7
  store i8 -115, ptr %254, align 1, !tbaa !11
  %255 = getelementptr inbounds nuw i8, ptr %247, i64 8
  store i8 116, ptr %255, align 1, !tbaa !11
  %256 = getelementptr inbounds nuw i8, ptr %247, i64 9
  store i8 -115, ptr %256, align 1, !tbaa !11
  %257 = getelementptr inbounds nuw i8, ptr %247, i64 10
  store i8 116, ptr %257, align 1, !tbaa !11
  %258 = getelementptr inbounds nuw i8, ptr %247, i64 11
  store i8 -115, ptr %258, align 1, !tbaa !11
  %259 = getelementptr inbounds nuw i8, ptr %247, i64 12
  store i8 116, ptr %259, align 1, !tbaa !11
  %260 = getelementptr inbounds nuw i8, ptr %247, i64 13
  store i8 -115, ptr %260, align 1, !tbaa !11
  %261 = getelementptr inbounds nuw i8, ptr %247, i64 14
  store i8 116, ptr %261, align 1, !tbaa !11
  %262 = getelementptr inbounds nuw i8, ptr %247, i64 15
  store i8 -115, ptr %262, align 1, !tbaa !11
  %263 = getelementptr inbounds nuw i8, ptr %247, i64 16
  store i8 116, ptr %263, align 1, !tbaa !11
  %264 = getelementptr inbounds nuw i8, ptr %247, i64 17
  store i8 -115, ptr %264, align 1, !tbaa !11
  %265 = getelementptr inbounds nuw i8, ptr %247, i64 18
  store i8 116, ptr %265, align 1, !tbaa !11
  %266 = add nuw nsw i64 %.0216374, 1
  %exitcond429.not = icmp eq i64 %266, 19
  br i1 %exitcond429.not, label %267, label %.preheader278, !llvm.loop !46

267:                                              ; preds = %.preheader278
  %268 = add nuw nsw i64 %.0217375, 1
  %exitcond430.not = icmp eq i64 %268, 19
  br i1 %exitcond430.not, label %245, label %.preheader279, !llvm.loop !47

.preheader276:                                    ; preds = %239, %.preheader276
  %.0214380 = phi i64 [ %288, %.preheader276 ], [ 0, %239 ]
  %269 = getelementptr inbounds nuw [38 x i8], ptr @arr_14, i64 %.0214380
  store i16 -15020, ptr %269, align 2, !tbaa !14
  %270 = getelementptr inbounds nuw i8, ptr %269, i64 2
  store i16 1112, ptr %270, align 2, !tbaa !14
  %271 = getelementptr inbounds nuw i8, ptr %269, i64 4
  store i16 -15020, ptr %271, align 2, !tbaa !14
  %272 = getelementptr inbounds nuw i8, ptr %269, i64 6
  store i16 1112, ptr %272, align 2, !tbaa !14
  %273 = getelementptr inbounds nuw i8, ptr %269, i64 8
  store i16 -15020, ptr %273, align 2, !tbaa !14
  %274 = getelementptr inbounds nuw i8, ptr %269, i64 10
  store i16 1112, ptr %274, align 2, !tbaa !14
  %275 = getelementptr inbounds nuw i8, ptr %269, i64 12
  store i16 -15020, ptr %275, align 2, !tbaa !14
  %276 = getelementptr inbounds nuw i8, ptr %269, i64 14
  store i16 1112, ptr %276, align 2, !tbaa !14
  %277 = getelementptr inbounds nuw i8, ptr %269, i64 16
  store i16 -15020, ptr %277, align 2, !tbaa !14
  %278 = getelementptr inbounds nuw i8, ptr %269, i64 18
  store i16 1112, ptr %278, align 2, !tbaa !14
  %279 = getelementptr inbounds nuw i8, ptr %269, i64 20
  store i16 -15020, ptr %279, align 2, !tbaa !14
  %280 = getelementptr inbounds nuw i8, ptr %269, i64 22
  store i16 1112, ptr %280, align 2, !tbaa !14
  %281 = getelementptr inbounds nuw i8, ptr %269, i64 24
  store i16 -15020, ptr %281, align 2, !tbaa !14
  %282 = getelementptr inbounds nuw i8, ptr %269, i64 26
  store i16 1112, ptr %282, align 2, !tbaa !14
  %283 = getelementptr inbounds nuw i8, ptr %269, i64 28
  store i16 -15020, ptr %283, align 2, !tbaa !14
  %284 = getelementptr inbounds nuw i8, ptr %269, i64 30
  store i16 1112, ptr %284, align 2, !tbaa !14
  %285 = getelementptr inbounds nuw i8, ptr %269, i64 32
  store i16 -15020, ptr %285, align 2, !tbaa !14
  %286 = getelementptr inbounds nuw i8, ptr %269, i64 34
  store i16 1112, ptr %286, align 2, !tbaa !14
  %287 = getelementptr inbounds nuw i8, ptr %269, i64 36
  store i16 -15020, ptr %287, align 2, !tbaa !14
  %288 = add nuw nsw i64 %.0214380, 1
  %exitcond435.not = icmp eq i64 %288, 19
  br i1 %exitcond435.not, label %.preheader274, label %.preheader276, !llvm.loop !48

.preheader274:                                    ; preds = %.preheader276, %391
  %.0212384 = phi i64 [ %392, %391 ], [ 0, %.preheader276 ]
  %289 = getelementptr inbounds nuw [2000 x i8], ptr @arr_28, i64 %.0212384
  br label %.preheader273

.preheader273:                                    ; preds = %.preheader274, %.preheader273
  %.0211383 = phi i64 [ 0, %.preheader274 ], [ %390, %.preheader273 ]
  %290 = getelementptr inbounds nuw [200 x i8], ptr %289, i64 %.0211383
  store i16 22835, ptr %290, align 8, !tbaa !14
  %291 = getelementptr inbounds nuw i8, ptr %290, i64 2
  store i16 22835, ptr %291, align 2, !tbaa !14
  %292 = getelementptr inbounds nuw i8, ptr %290, i64 4
  store i16 22835, ptr %292, align 4, !tbaa !14
  %293 = getelementptr inbounds nuw i8, ptr %290, i64 6
  store i16 22835, ptr %293, align 2, !tbaa !14
  %294 = getelementptr inbounds nuw i8, ptr %290, i64 8
  store i16 22835, ptr %294, align 8, !tbaa !14
  %295 = getelementptr inbounds nuw i8, ptr %290, i64 10
  store i16 22835, ptr %295, align 2, !tbaa !14
  %296 = getelementptr inbounds nuw i8, ptr %290, i64 12
  store i16 22835, ptr %296, align 4, !tbaa !14
  %297 = getelementptr inbounds nuw i8, ptr %290, i64 14
  store i16 22835, ptr %297, align 2, !tbaa !14
  %298 = getelementptr inbounds nuw i8, ptr %290, i64 16
  store i16 22835, ptr %298, align 8, !tbaa !14
  %299 = getelementptr inbounds nuw i8, ptr %290, i64 18
  store i16 22835, ptr %299, align 2, !tbaa !14
  %300 = getelementptr inbounds nuw i8, ptr %290, i64 20
  store i16 14818, ptr %300, align 4, !tbaa !14
  %301 = getelementptr inbounds nuw i8, ptr %290, i64 22
  store i16 14818, ptr %301, align 2, !tbaa !14
  %302 = getelementptr inbounds nuw i8, ptr %290, i64 24
  store i16 14818, ptr %302, align 8, !tbaa !14
  %303 = getelementptr inbounds nuw i8, ptr %290, i64 26
  store i16 14818, ptr %303, align 2, !tbaa !14
  %304 = getelementptr inbounds nuw i8, ptr %290, i64 28
  store i16 14818, ptr %304, align 4, !tbaa !14
  %305 = getelementptr inbounds nuw i8, ptr %290, i64 30
  store i16 14818, ptr %305, align 2, !tbaa !14
  %306 = getelementptr inbounds nuw i8, ptr %290, i64 32
  store i16 14818, ptr %306, align 8, !tbaa !14
  %307 = getelementptr inbounds nuw i8, ptr %290, i64 34
  store i16 14818, ptr %307, align 2, !tbaa !14
  %308 = getelementptr inbounds nuw i8, ptr %290, i64 36
  store i16 14818, ptr %308, align 4, !tbaa !14
  %309 = getelementptr inbounds nuw i8, ptr %290, i64 38
  store i16 14818, ptr %309, align 2, !tbaa !14
  %310 = getelementptr inbounds nuw i8, ptr %290, i64 40
  store i16 22835, ptr %310, align 8, !tbaa !14
  %311 = getelementptr inbounds nuw i8, ptr %290, i64 42
  store i16 22835, ptr %311, align 2, !tbaa !14
  %312 = getelementptr inbounds nuw i8, ptr %290, i64 44
  store i16 22835, ptr %312, align 4, !tbaa !14
  %313 = getelementptr inbounds nuw i8, ptr %290, i64 46
  store i16 22835, ptr %313, align 2, !tbaa !14
  %314 = getelementptr inbounds nuw i8, ptr %290, i64 48
  store i16 22835, ptr %314, align 8, !tbaa !14
  %315 = getelementptr inbounds nuw i8, ptr %290, i64 50
  store i16 22835, ptr %315, align 2, !tbaa !14
  %316 = getelementptr inbounds nuw i8, ptr %290, i64 52
  store i16 22835, ptr %316, align 4, !tbaa !14
  %317 = getelementptr inbounds nuw i8, ptr %290, i64 54
  store i16 22835, ptr %317, align 2, !tbaa !14
  %318 = getelementptr inbounds nuw i8, ptr %290, i64 56
  store i16 22835, ptr %318, align 8, !tbaa !14
  %319 = getelementptr inbounds nuw i8, ptr %290, i64 58
  store i16 22835, ptr %319, align 2, !tbaa !14
  %320 = getelementptr inbounds nuw i8, ptr %290, i64 60
  store i16 14818, ptr %320, align 4, !tbaa !14
  %321 = getelementptr inbounds nuw i8, ptr %290, i64 62
  store i16 14818, ptr %321, align 2, !tbaa !14
  %322 = getelementptr inbounds nuw i8, ptr %290, i64 64
  store i16 14818, ptr %322, align 8, !tbaa !14
  %323 = getelementptr inbounds nuw i8, ptr %290, i64 66
  store i16 14818, ptr %323, align 2, !tbaa !14
  %324 = getelementptr inbounds nuw i8, ptr %290, i64 68
  store i16 14818, ptr %324, align 4, !tbaa !14
  %325 = getelementptr inbounds nuw i8, ptr %290, i64 70
  store i16 14818, ptr %325, align 2, !tbaa !14
  %326 = getelementptr inbounds nuw i8, ptr %290, i64 72
  store i16 14818, ptr %326, align 8, !tbaa !14
  %327 = getelementptr inbounds nuw i8, ptr %290, i64 74
  store i16 14818, ptr %327, align 2, !tbaa !14
  %328 = getelementptr inbounds nuw i8, ptr %290, i64 76
  store i16 14818, ptr %328, align 4, !tbaa !14
  %329 = getelementptr inbounds nuw i8, ptr %290, i64 78
  store i16 14818, ptr %329, align 2, !tbaa !14
  %330 = getelementptr inbounds nuw i8, ptr %290, i64 80
  store i16 22835, ptr %330, align 8, !tbaa !14
  %331 = getelementptr inbounds nuw i8, ptr %290, i64 82
  store i16 22835, ptr %331, align 2, !tbaa !14
  %332 = getelementptr inbounds nuw i8, ptr %290, i64 84
  store i16 22835, ptr %332, align 4, !tbaa !14
  %333 = getelementptr inbounds nuw i8, ptr %290, i64 86
  store i16 22835, ptr %333, align 2, !tbaa !14
  %334 = getelementptr inbounds nuw i8, ptr %290, i64 88
  store i16 22835, ptr %334, align 8, !tbaa !14
  %335 = getelementptr inbounds nuw i8, ptr %290, i64 90
  store i16 22835, ptr %335, align 2, !tbaa !14
  %336 = getelementptr inbounds nuw i8, ptr %290, i64 92
  store i16 22835, ptr %336, align 4, !tbaa !14
  %337 = getelementptr inbounds nuw i8, ptr %290, i64 94
  store i16 22835, ptr %337, align 2, !tbaa !14
  %338 = getelementptr inbounds nuw i8, ptr %290, i64 96
  store i16 22835, ptr %338, align 8, !tbaa !14
  %339 = getelementptr inbounds nuw i8, ptr %290, i64 98
  store i16 22835, ptr %339, align 2, !tbaa !14
  %340 = getelementptr inbounds nuw i8, ptr %290, i64 100
  store i16 14818, ptr %340, align 4, !tbaa !14
  %341 = getelementptr inbounds nuw i8, ptr %290, i64 102
  store i16 14818, ptr %341, align 2, !tbaa !14
  %342 = getelementptr inbounds nuw i8, ptr %290, i64 104
  store i16 14818, ptr %342, align 8, !tbaa !14
  %343 = getelementptr inbounds nuw i8, ptr %290, i64 106
  store i16 14818, ptr %343, align 2, !tbaa !14
  %344 = getelementptr inbounds nuw i8, ptr %290, i64 108
  store i16 14818, ptr %344, align 4, !tbaa !14
  %345 = getelementptr inbounds nuw i8, ptr %290, i64 110
  store i16 14818, ptr %345, align 2, !tbaa !14
  %346 = getelementptr inbounds nuw i8, ptr %290, i64 112
  store i16 14818, ptr %346, align 8, !tbaa !14
  %347 = getelementptr inbounds nuw i8, ptr %290, i64 114
  store i16 14818, ptr %347, align 2, !tbaa !14
  %348 = getelementptr inbounds nuw i8, ptr %290, i64 116
  store i16 14818, ptr %348, align 4, !tbaa !14
  %349 = getelementptr inbounds nuw i8, ptr %290, i64 118
  store i16 14818, ptr %349, align 2, !tbaa !14
  %350 = getelementptr inbounds nuw i8, ptr %290, i64 120
  store i16 22835, ptr %350, align 8, !tbaa !14
  %351 = getelementptr inbounds nuw i8, ptr %290, i64 122
  store i16 22835, ptr %351, align 2, !tbaa !14
  %352 = getelementptr inbounds nuw i8, ptr %290, i64 124
  store i16 22835, ptr %352, align 4, !tbaa !14
  %353 = getelementptr inbounds nuw i8, ptr %290, i64 126
  store i16 22835, ptr %353, align 2, !tbaa !14
  %354 = getelementptr inbounds nuw i8, ptr %290, i64 128
  store i16 22835, ptr %354, align 8, !tbaa !14
  %355 = getelementptr inbounds nuw i8, ptr %290, i64 130
  store i16 22835, ptr %355, align 2, !tbaa !14
  %356 = getelementptr inbounds nuw i8, ptr %290, i64 132
  store i16 22835, ptr %356, align 4, !tbaa !14
  %357 = getelementptr inbounds nuw i8, ptr %290, i64 134
  store i16 22835, ptr %357, align 2, !tbaa !14
  %358 = getelementptr inbounds nuw i8, ptr %290, i64 136
  store i16 22835, ptr %358, align 8, !tbaa !14
  %359 = getelementptr inbounds nuw i8, ptr %290, i64 138
  store i16 22835, ptr %359, align 2, !tbaa !14
  %360 = getelementptr inbounds nuw i8, ptr %290, i64 140
  store i16 14818, ptr %360, align 4, !tbaa !14
  %361 = getelementptr inbounds nuw i8, ptr %290, i64 142
  store i16 14818, ptr %361, align 2, !tbaa !14
  %362 = getelementptr inbounds nuw i8, ptr %290, i64 144
  store i16 14818, ptr %362, align 8, !tbaa !14
  %363 = getelementptr inbounds nuw i8, ptr %290, i64 146
  store i16 14818, ptr %363, align 2, !tbaa !14
  %364 = getelementptr inbounds nuw i8, ptr %290, i64 148
  store i16 14818, ptr %364, align 4, !tbaa !14
  %365 = getelementptr inbounds nuw i8, ptr %290, i64 150
  store i16 14818, ptr %365, align 2, !tbaa !14
  %366 = getelementptr inbounds nuw i8, ptr %290, i64 152
  store i16 14818, ptr %366, align 8, !tbaa !14
  %367 = getelementptr inbounds nuw i8, ptr %290, i64 154
  store i16 14818, ptr %367, align 2, !tbaa !14
  %368 = getelementptr inbounds nuw i8, ptr %290, i64 156
  store i16 14818, ptr %368, align 4, !tbaa !14
  %369 = getelementptr inbounds nuw i8, ptr %290, i64 158
  store i16 14818, ptr %369, align 2, !tbaa !14
  %370 = getelementptr inbounds nuw i8, ptr %290, i64 160
  store i16 22835, ptr %370, align 8, !tbaa !14
  %371 = getelementptr inbounds nuw i8, ptr %290, i64 162
  store i16 22835, ptr %371, align 2, !tbaa !14
  %372 = getelementptr inbounds nuw i8, ptr %290, i64 164
  store i16 22835, ptr %372, align 4, !tbaa !14
  %373 = getelementptr inbounds nuw i8, ptr %290, i64 166
  store i16 22835, ptr %373, align 2, !tbaa !14
  %374 = getelementptr inbounds nuw i8, ptr %290, i64 168
  store i16 22835, ptr %374, align 8, !tbaa !14
  %375 = getelementptr inbounds nuw i8, ptr %290, i64 170
  store i16 22835, ptr %375, align 2, !tbaa !14
  %376 = getelementptr inbounds nuw i8, ptr %290, i64 172
  store i16 22835, ptr %376, align 4, !tbaa !14
  %377 = getelementptr inbounds nuw i8, ptr %290, i64 174
  store i16 22835, ptr %377, align 2, !tbaa !14
  %378 = getelementptr inbounds nuw i8, ptr %290, i64 176
  store i16 22835, ptr %378, align 8, !tbaa !14
  %379 = getelementptr inbounds nuw i8, ptr %290, i64 178
  store i16 22835, ptr %379, align 2, !tbaa !14
  %380 = getelementptr inbounds nuw i8, ptr %290, i64 180
  store i16 14818, ptr %380, align 4, !tbaa !14
  %381 = getelementptr inbounds nuw i8, ptr %290, i64 182
  store i16 14818, ptr %381, align 2, !tbaa !14
  %382 = getelementptr inbounds nuw i8, ptr %290, i64 184
  store i16 14818, ptr %382, align 8, !tbaa !14
  %383 = getelementptr inbounds nuw i8, ptr %290, i64 186
  store i16 14818, ptr %383, align 2, !tbaa !14
  %384 = getelementptr inbounds nuw i8, ptr %290, i64 188
  store i16 14818, ptr %384, align 4, !tbaa !14
  %385 = getelementptr inbounds nuw i8, ptr %290, i64 190
  store i16 14818, ptr %385, align 2, !tbaa !14
  %386 = getelementptr inbounds nuw i8, ptr %290, i64 192
  store i16 14818, ptr %386, align 8, !tbaa !14
  %387 = getelementptr inbounds nuw i8, ptr %290, i64 194
  store i16 14818, ptr %387, align 2, !tbaa !14
  %388 = getelementptr inbounds nuw i8, ptr %290, i64 196
  store i16 14818, ptr %388, align 4, !tbaa !14
  %389 = getelementptr inbounds nuw i8, ptr %290, i64 198
  store i16 14818, ptr %389, align 2, !tbaa !14
  %390 = add nuw nsw i64 %.0211383, 1
  %exitcond438.not = icmp eq i64 %390, 10
  br i1 %exitcond438.not, label %391, label %.preheader273, !llvm.loop !49

391:                                              ; preds = %.preheader273
  %392 = add nuw nsw i64 %.0212384, 1
  %exitcond439.not = icmp eq i64 %392, 10
  br i1 %exitcond439.not, label %.preheader270, label %.preheader274, !llvm.loop !50

.preheader270:                                    ; preds = %391, %395
  %.0208389 = phi i64 [ %396, %395 ], [ 0, %391 ]
  %393 = getelementptr inbounds nuw [40000 x i8], ptr @arr_36, i64 %.0208389
  br label %.preheader269

.preheader269:                                    ; preds = %.preheader270, %498
  %.0207388 = phi i64 [ 0, %.preheader270 ], [ %499, %498 ]
  %394 = getelementptr inbounds nuw [4000 x i8], ptr %393, i64 %.0207388
  br label %.preheader268

395:                                              ; preds = %498
  %396 = add nuw nsw i64 %.0208389, 1
  %exitcond444.not = icmp eq i64 %396, 10
  br i1 %exitcond444.not, label %.preheader266, label %.preheader270, !llvm.loop !51

.preheader268:                                    ; preds = %.preheader269, %.preheader268
  %.0206387 = phi i64 [ 0, %.preheader269 ], [ %497, %.preheader268 ]
  %397 = getelementptr inbounds nuw [400 x i8], ptr %394, i64 %.0206387
  store i32 -1724650934, ptr %397, align 16, !tbaa !22
  %398 = getelementptr inbounds nuw i8, ptr %397, i64 4
  store i32 -261966108, ptr %398, align 4, !tbaa !22
  %399 = getelementptr inbounds nuw i8, ptr %397, i64 8
  store i32 -1724650934, ptr %399, align 8, !tbaa !22
  %400 = getelementptr inbounds nuw i8, ptr %397, i64 12
  store i32 -261966108, ptr %400, align 4, !tbaa !22
  %401 = getelementptr inbounds nuw i8, ptr %397, i64 16
  store i32 -1724650934, ptr %401, align 16, !tbaa !22
  %402 = getelementptr inbounds nuw i8, ptr %397, i64 20
  store i32 -261966108, ptr %402, align 4, !tbaa !22
  %403 = getelementptr inbounds nuw i8, ptr %397, i64 24
  store i32 -1724650934, ptr %403, align 8, !tbaa !22
  %404 = getelementptr inbounds nuw i8, ptr %397, i64 28
  store i32 -261966108, ptr %404, align 4, !tbaa !22
  %405 = getelementptr inbounds nuw i8, ptr %397, i64 32
  store i32 -1724650934, ptr %405, align 16, !tbaa !22
  %406 = getelementptr inbounds nuw i8, ptr %397, i64 36
  store i32 -261966108, ptr %406, align 4, !tbaa !22
  %407 = getelementptr inbounds nuw i8, ptr %397, i64 40
  store i32 -1724650934, ptr %407, align 8, !tbaa !22
  %408 = getelementptr inbounds nuw i8, ptr %397, i64 44
  store i32 -261966108, ptr %408, align 4, !tbaa !22
  %409 = getelementptr inbounds nuw i8, ptr %397, i64 48
  store i32 -1724650934, ptr %409, align 16, !tbaa !22
  %410 = getelementptr inbounds nuw i8, ptr %397, i64 52
  store i32 -261966108, ptr %410, align 4, !tbaa !22
  %411 = getelementptr inbounds nuw i8, ptr %397, i64 56
  store i32 -1724650934, ptr %411, align 8, !tbaa !22
  %412 = getelementptr inbounds nuw i8, ptr %397, i64 60
  store i32 -261966108, ptr %412, align 4, !tbaa !22
  %413 = getelementptr inbounds nuw i8, ptr %397, i64 64
  store i32 -1724650934, ptr %413, align 16, !tbaa !22
  %414 = getelementptr inbounds nuw i8, ptr %397, i64 68
  store i32 -261966108, ptr %414, align 4, !tbaa !22
  %415 = getelementptr inbounds nuw i8, ptr %397, i64 72
  store i32 -1724650934, ptr %415, align 8, !tbaa !22
  %416 = getelementptr inbounds nuw i8, ptr %397, i64 76
  store i32 -261966108, ptr %416, align 4, !tbaa !22
  %417 = getelementptr inbounds nuw i8, ptr %397, i64 80
  store i32 -1724650934, ptr %417, align 16, !tbaa !22
  %418 = getelementptr inbounds nuw i8, ptr %397, i64 84
  store i32 -261966108, ptr %418, align 4, !tbaa !22
  %419 = getelementptr inbounds nuw i8, ptr %397, i64 88
  store i32 -1724650934, ptr %419, align 8, !tbaa !22
  %420 = getelementptr inbounds nuw i8, ptr %397, i64 92
  store i32 -261966108, ptr %420, align 4, !tbaa !22
  %421 = getelementptr inbounds nuw i8, ptr %397, i64 96
  store i32 -1724650934, ptr %421, align 16, !tbaa !22
  %422 = getelementptr inbounds nuw i8, ptr %397, i64 100
  store i32 -261966108, ptr %422, align 4, !tbaa !22
  %423 = getelementptr inbounds nuw i8, ptr %397, i64 104
  store i32 -1724650934, ptr %423, align 8, !tbaa !22
  %424 = getelementptr inbounds nuw i8, ptr %397, i64 108
  store i32 -261966108, ptr %424, align 4, !tbaa !22
  %425 = getelementptr inbounds nuw i8, ptr %397, i64 112
  store i32 -1724650934, ptr %425, align 16, !tbaa !22
  %426 = getelementptr inbounds nuw i8, ptr %397, i64 116
  store i32 -261966108, ptr %426, align 4, !tbaa !22
  %427 = getelementptr inbounds nuw i8, ptr %397, i64 120
  store i32 -1724650934, ptr %427, align 8, !tbaa !22
  %428 = getelementptr inbounds nuw i8, ptr %397, i64 124
  store i32 -261966108, ptr %428, align 4, !tbaa !22
  %429 = getelementptr inbounds nuw i8, ptr %397, i64 128
  store i32 -1724650934, ptr %429, align 16, !tbaa !22
  %430 = getelementptr inbounds nuw i8, ptr %397, i64 132
  store i32 -261966108, ptr %430, align 4, !tbaa !22
  %431 = getelementptr inbounds nuw i8, ptr %397, i64 136
  store i32 -1724650934, ptr %431, align 8, !tbaa !22
  %432 = getelementptr inbounds nuw i8, ptr %397, i64 140
  store i32 -261966108, ptr %432, align 4, !tbaa !22
  %433 = getelementptr inbounds nuw i8, ptr %397, i64 144
  store i32 -1724650934, ptr %433, align 16, !tbaa !22
  %434 = getelementptr inbounds nuw i8, ptr %397, i64 148
  store i32 -261966108, ptr %434, align 4, !tbaa !22
  %435 = getelementptr inbounds nuw i8, ptr %397, i64 152
  store i32 -1724650934, ptr %435, align 8, !tbaa !22
  %436 = getelementptr inbounds nuw i8, ptr %397, i64 156
  store i32 -261966108, ptr %436, align 4, !tbaa !22
  %437 = getelementptr inbounds nuw i8, ptr %397, i64 160
  store i32 -1724650934, ptr %437, align 16, !tbaa !22
  %438 = getelementptr inbounds nuw i8, ptr %397, i64 164
  store i32 -261966108, ptr %438, align 4, !tbaa !22
  %439 = getelementptr inbounds nuw i8, ptr %397, i64 168
  store i32 -1724650934, ptr %439, align 8, !tbaa !22
  %440 = getelementptr inbounds nuw i8, ptr %397, i64 172
  store i32 -261966108, ptr %440, align 4, !tbaa !22
  %441 = getelementptr inbounds nuw i8, ptr %397, i64 176
  store i32 -1724650934, ptr %441, align 16, !tbaa !22
  %442 = getelementptr inbounds nuw i8, ptr %397, i64 180
  store i32 -261966108, ptr %442, align 4, !tbaa !22
  %443 = getelementptr inbounds nuw i8, ptr %397, i64 184
  store i32 -1724650934, ptr %443, align 8, !tbaa !22
  %444 = getelementptr inbounds nuw i8, ptr %397, i64 188
  store i32 -261966108, ptr %444, align 4, !tbaa !22
  %445 = getelementptr inbounds nuw i8, ptr %397, i64 192
  store i32 -1724650934, ptr %445, align 16, !tbaa !22
  %446 = getelementptr inbounds nuw i8, ptr %397, i64 196
  store i32 -261966108, ptr %446, align 4, !tbaa !22
  %447 = getelementptr inbounds nuw i8, ptr %397, i64 200
  store i32 -1724650934, ptr %447, align 8, !tbaa !22
  %448 = getelementptr inbounds nuw i8, ptr %397, i64 204
  store i32 -261966108, ptr %448, align 4, !tbaa !22
  %449 = getelementptr inbounds nuw i8, ptr %397, i64 208
  store i32 -1724650934, ptr %449, align 16, !tbaa !22
  %450 = getelementptr inbounds nuw i8, ptr %397, i64 212
  store i32 -261966108, ptr %450, align 4, !tbaa !22
  %451 = getelementptr inbounds nuw i8, ptr %397, i64 216
  store i32 -1724650934, ptr %451, align 8, !tbaa !22
  %452 = getelementptr inbounds nuw i8, ptr %397, i64 220
  store i32 -261966108, ptr %452, align 4, !tbaa !22
  %453 = getelementptr inbounds nuw i8, ptr %397, i64 224
  store i32 -1724650934, ptr %453, align 16, !tbaa !22
  %454 = getelementptr inbounds nuw i8, ptr %397, i64 228
  store i32 -261966108, ptr %454, align 4, !tbaa !22
  %455 = getelementptr inbounds nuw i8, ptr %397, i64 232
  store i32 -1724650934, ptr %455, align 8, !tbaa !22
  %456 = getelementptr inbounds nuw i8, ptr %397, i64 236
  store i32 -261966108, ptr %456, align 4, !tbaa !22
  %457 = getelementptr inbounds nuw i8, ptr %397, i64 240
  store i32 -1724650934, ptr %457, align 16, !tbaa !22
  %458 = getelementptr inbounds nuw i8, ptr %397, i64 244
  store i32 -261966108, ptr %458, align 4, !tbaa !22
  %459 = getelementptr inbounds nuw i8, ptr %397, i64 248
  store i32 -1724650934, ptr %459, align 8, !tbaa !22
  %460 = getelementptr inbounds nuw i8, ptr %397, i64 252
  store i32 -261966108, ptr %460, align 4, !tbaa !22
  %461 = getelementptr inbounds nuw i8, ptr %397, i64 256
  store i32 -1724650934, ptr %461, align 16, !tbaa !22
  %462 = getelementptr inbounds nuw i8, ptr %397, i64 260
  store i32 -261966108, ptr %462, align 4, !tbaa !22
  %463 = getelementptr inbounds nuw i8, ptr %397, i64 264
  store i32 -1724650934, ptr %463, align 8, !tbaa !22
  %464 = getelementptr inbounds nuw i8, ptr %397, i64 268
  store i32 -261966108, ptr %464, align 4, !tbaa !22
  %465 = getelementptr inbounds nuw i8, ptr %397, i64 272
  store i32 -1724650934, ptr %465, align 16, !tbaa !22
  %466 = getelementptr inbounds nuw i8, ptr %397, i64 276
  store i32 -261966108, ptr %466, align 4, !tbaa !22
  %467 = getelementptr inbounds nuw i8, ptr %397, i64 280
  store i32 -1724650934, ptr %467, align 8, !tbaa !22
  %468 = getelementptr inbounds nuw i8, ptr %397, i64 284
  store i32 -261966108, ptr %468, align 4, !tbaa !22
  %469 = getelementptr inbounds nuw i8, ptr %397, i64 288
  store i32 -1724650934, ptr %469, align 16, !tbaa !22
  %470 = getelementptr inbounds nuw i8, ptr %397, i64 292
  store i32 -261966108, ptr %470, align 4, !tbaa !22
  %471 = getelementptr inbounds nuw i8, ptr %397, i64 296
  store i32 -1724650934, ptr %471, align 8, !tbaa !22
  %472 = getelementptr inbounds nuw i8, ptr %397, i64 300
  store i32 -261966108, ptr %472, align 4, !tbaa !22
  %473 = getelementptr inbounds nuw i8, ptr %397, i64 304
  store i32 -1724650934, ptr %473, align 16, !tbaa !22
  %474 = getelementptr inbounds nuw i8, ptr %397, i64 308
  store i32 -261966108, ptr %474, align 4, !tbaa !22
  %475 = getelementptr inbounds nuw i8, ptr %397, i64 312
  store i32 -1724650934, ptr %475, align 8, !tbaa !22
  %476 = getelementptr inbounds nuw i8, ptr %397, i64 316
  store i32 -261966108, ptr %476, align 4, !tbaa !22
  %477 = getelementptr inbounds nuw i8, ptr %397, i64 320
  store i32 -1724650934, ptr %477, align 16, !tbaa !22
  %478 = getelementptr inbounds nuw i8, ptr %397, i64 324
  store i32 -261966108, ptr %478, align 4, !tbaa !22
  %479 = getelementptr inbounds nuw i8, ptr %397, i64 328
  store i32 -1724650934, ptr %479, align 8, !tbaa !22
  %480 = getelementptr inbounds nuw i8, ptr %397, i64 332
  store i32 -261966108, ptr %480, align 4, !tbaa !22
  %481 = getelementptr inbounds nuw i8, ptr %397, i64 336
  store i32 -1724650934, ptr %481, align 16, !tbaa !22
  %482 = getelementptr inbounds nuw i8, ptr %397, i64 340
  store i32 -261966108, ptr %482, align 4, !tbaa !22
  %483 = getelementptr inbounds nuw i8, ptr %397, i64 344
  store i32 -1724650934, ptr %483, align 8, !tbaa !22
  %484 = getelementptr inbounds nuw i8, ptr %397, i64 348
  store i32 -261966108, ptr %484, align 4, !tbaa !22
  %485 = getelementptr inbounds nuw i8, ptr %397, i64 352
  store i32 -1724650934, ptr %485, align 16, !tbaa !22
  %486 = getelementptr inbounds nuw i8, ptr %397, i64 356
  store i32 -261966108, ptr %486, align 4, !tbaa !22
  %487 = getelementptr inbounds nuw i8, ptr %397, i64 360
  store i32 -1724650934, ptr %487, align 8, !tbaa !22
  %488 = getelementptr inbounds nuw i8, ptr %397, i64 364
  store i32 -261966108, ptr %488, align 4, !tbaa !22
  %489 = getelementptr inbounds nuw i8, ptr %397, i64 368
  store i32 -1724650934, ptr %489, align 16, !tbaa !22
  %490 = getelementptr inbounds nuw i8, ptr %397, i64 372
  store i32 -261966108, ptr %490, align 4, !tbaa !22
  %491 = getelementptr inbounds nuw i8, ptr %397, i64 376
  store i32 -1724650934, ptr %491, align 8, !tbaa !22
  %492 = getelementptr inbounds nuw i8, ptr %397, i64 380
  store i32 -261966108, ptr %492, align 4, !tbaa !22
  %493 = getelementptr inbounds nuw i8, ptr %397, i64 384
  store i32 -1724650934, ptr %493, align 16, !tbaa !22
  %494 = getelementptr inbounds nuw i8, ptr %397, i64 388
  store i32 -261966108, ptr %494, align 4, !tbaa !22
  %495 = getelementptr inbounds nuw i8, ptr %397, i64 392
  store i32 -1724650934, ptr %495, align 8, !tbaa !22
  %496 = getelementptr inbounds nuw i8, ptr %397, i64 396
  store i32 -261966108, ptr %496, align 4, !tbaa !22
  %497 = add nuw nsw i64 %.0206387, 1
  %exitcond442.not = icmp eq i64 %497, 10
  br i1 %exitcond442.not, label %498, label %.preheader268, !llvm.loop !52

498:                                              ; preds = %.preheader268
  %499 = add nuw nsw i64 %.0207388, 1
  %exitcond443.not = icmp eq i64 %499, 10
  br i1 %exitcond443.not, label %395, label %.preheader269, !llvm.loop !53

.preheader266:                                    ; preds = %395
  store i16 -19370, ptr @arr_37, align 16, !tbaa !14
  store i16 -24410, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 2), align 2, !tbaa !14
  store i16 -19370, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 4), align 4, !tbaa !14
  store i16 -24410, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 6), align 2, !tbaa !14
  store i16 -19370, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 8), align 8, !tbaa !14
  store i16 -24410, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 10), align 2, !tbaa !14
  store i16 -19370, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 12), align 4, !tbaa !14
  store i16 -24410, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 14), align 2, !tbaa !14
  store i16 -19370, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 16), align 16, !tbaa !14
  store i16 -24410, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 18), align 2, !tbaa !14
  store i16 32252, ptr @arr_42, align 16, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 2), align 2, !tbaa !14
  store i16 32252, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 4), align 4, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 6), align 2, !tbaa !14
  store i16 32252, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 8), align 8, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 10), align 2, !tbaa !14
  store i16 32252, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 12), align 4, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 14), align 2, !tbaa !14
  store i16 32252, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 16), align 16, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 18), align 2, !tbaa !14
  store i16 32252, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 20), align 4, !tbaa !14
  store i16 -21834, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 22), align 2, !tbaa !14
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @checksum() local_unnamed_addr #2 {
  %1 = load i8, ptr @var_14, align 1, !tbaa !11
  %2 = sext i8 %1 to i64
  %3 = add nsw i64 %2, 2654435769
  %4 = load i64, ptr @seed, align 8, !tbaa !9
  %5 = shl i64 %4, 6
  %6 = add i64 %3, %5
  %7 = lshr i64 %4, 2
  %8 = add i64 %6, %7
  %9 = xor i64 %8, %4
  store i64 %9, ptr @seed, align 8, !tbaa !9
  %10 = load i16, ptr @var_15, align 2, !tbaa !14
  %11 = sext i16 %10 to i64
  %12 = add nsw i64 %11, 2654435769
  %13 = shl i64 %9, 6
  %14 = add i64 %12, %13
  %15 = lshr i64 %9, 2
  %16 = add i64 %14, %15
  %17 = xor i64 %16, %9
  store i64 %17, ptr @seed, align 8, !tbaa !9
  %18 = load i16, ptr @var_16, align 2, !tbaa !14
  %19 = sext i16 %18 to i64
  %20 = add nsw i64 %19, 2654435769
  %21 = shl i64 %17, 6
  %22 = add i64 %20, %21
  %23 = lshr i64 %17, 2
  %24 = add i64 %22, %23
  %25 = xor i64 %24, %17
  store i64 %25, ptr @seed, align 8, !tbaa !9
  %26 = load i32, ptr @var_17, align 4, !tbaa !22
  %27 = sext i32 %26 to i64
  %28 = add nsw i64 %27, 2654435769
  %29 = shl i64 %25, 6
  %30 = add i64 %28, %29
  %31 = lshr i64 %25, 2
  %32 = add i64 %30, %31
  %33 = xor i64 %32, %25
  store i64 %33, ptr @seed, align 8, !tbaa !9
  %34 = load i8, ptr @var_18, align 1, !tbaa !11
  %35 = sext i8 %34 to i64
  %36 = add nsw i64 %35, 2654435769
  %37 = shl i64 %33, 6
  %38 = add i64 %36, %37
  %39 = lshr i64 %33, 2
  %40 = add i64 %38, %39
  %41 = xor i64 %40, %33
  store i64 %41, ptr @seed, align 8, !tbaa !9
  %42 = load i64, ptr @var_19, align 8, !tbaa !9
  %43 = add i64 %42, 2654435769
  %44 = shl i64 %41, 6
  %45 = add i64 %43, %44
  %46 = lshr i64 %41, 2
  %47 = add i64 %45, %46
  %48 = xor i64 %47, %41
  store i64 %48, ptr @seed, align 8, !tbaa !9
  %49 = load i8, ptr @var_20, align 1, !tbaa !11
  %50 = sext i8 %49 to i64
  %51 = add nsw i64 %50, 2654435769
  %52 = shl i64 %48, 6
  %53 = add i64 %51, %52
  %54 = lshr i64 %48, 2
  %55 = add i64 %53, %54
  %56 = xor i64 %55, %48
  store i64 %56, ptr @seed, align 8, !tbaa !9
  %57 = load i8, ptr @var_21, align 1, !tbaa !11
  %58 = sext i8 %57 to i64
  %59 = add nsw i64 %58, 2654435769
  %60 = shl i64 %56, 6
  %61 = add i64 %59, %60
  %62 = lshr i64 %56, 2
  %63 = add i64 %61, %62
  %64 = xor i64 %63, %56
  store i64 %64, ptr @seed, align 8, !tbaa !9
  %65 = load i8, ptr @var_22, align 1, !tbaa !12, !range !54, !noundef !55
  %66 = zext nneg i8 %65 to i64
  %67 = add nuw nsw i64 %66, 2654435769
  %68 = shl i64 %64, 6
  %69 = add i64 %67, %68
  %70 = lshr i64 %64, 2
  %71 = add i64 %69, %70
  %72 = xor i64 %71, %64
  store i64 %72, ptr @seed, align 8, !tbaa !9
  %73 = load i8, ptr @var_23, align 1, !tbaa !11
  %74 = sext i8 %73 to i64
  %75 = add nsw i64 %74, 2654435769
  %76 = shl i64 %72, 6
  %77 = add i64 %75, %76
  %78 = lshr i64 %72, 2
  %79 = add i64 %77, %78
  %80 = xor i64 %79, %72
  store i64 %80, ptr @seed, align 8, !tbaa !9
  %81 = load i8, ptr @var_24, align 1, !tbaa !12, !range !54, !noundef !55
  %82 = zext nneg i8 %81 to i64
  %83 = add nuw nsw i64 %82, 2654435769
  %84 = shl i64 %80, 6
  %85 = add i64 %83, %84
  %86 = lshr i64 %80, 2
  %87 = add i64 %85, %86
  %88 = xor i64 %87, %80
  store i64 %88, ptr @seed, align 8, !tbaa !9
  %89 = load i8, ptr @var_25, align 1, !tbaa !12, !range !54, !noundef !55
  %90 = zext nneg i8 %89 to i64
  %91 = add nuw nsw i64 %90, 2654435769
  %92 = shl i64 %88, 6
  %93 = add i64 %91, %92
  %94 = lshr i64 %88, 2
  %95 = add i64 %93, %94
  %96 = xor i64 %95, %88
  store i64 %96, ptr @seed, align 8, !tbaa !9
  %97 = load i64, ptr @var_26, align 8, !tbaa !9
  %98 = add i64 %97, 2654435769
  %99 = shl i64 %96, 6
  %100 = add i64 %98, %99
  %101 = lshr i64 %96, 2
  %102 = add i64 %100, %101
  %103 = xor i64 %102, %96
  store i64 %103, ptr @seed, align 8, !tbaa !9
  %104 = load i16, ptr @var_27, align 2, !tbaa !14
  %105 = sext i16 %104 to i64
  %106 = add nsw i64 %105, 2654435769
  %107 = shl i64 %103, 6
  %108 = add i64 %106, %107
  %109 = lshr i64 %103, 2
  %110 = add i64 %108, %109
  %111 = xor i64 %110, %103
  store i64 %111, ptr @seed, align 8, !tbaa !9
  %112 = load i8, ptr @var_28, align 1, !tbaa !12, !range !54, !noundef !55
  %113 = zext nneg i8 %112 to i64
  %114 = add nuw nsw i64 %113, 2654435769
  %115 = shl i64 %111, 6
  %116 = add i64 %114, %115
  %117 = lshr i64 %111, 2
  %118 = add i64 %116, %117
  %119 = xor i64 %118, %111
  store i64 %119, ptr @seed, align 8, !tbaa !9
  %120 = load i8, ptr @var_29, align 1, !tbaa !11
  %121 = sext i8 %120 to i64
  %122 = add nsw i64 %121, 2654435769
  %123 = shl i64 %119, 6
  %124 = add i64 %122, %123
  %125 = lshr i64 %119, 2
  %126 = add i64 %124, %125
  %127 = xor i64 %126, %119
  store i64 %127, ptr @seed, align 8, !tbaa !9
  br label %.preheader116

.preheader116:                                    ; preds = %0, %130
  %.094131 = phi i64 [ 0, %0 ], [ %131, %130 ]
  %.lcssa119.lcssa122.lcssa126.lcssa129130 = phi i64 [ %127, %0 ], [ %150, %130 ]
  %128 = getelementptr inbounds nuw [260642 x i8], ptr @arr_12, i64 %.094131
  br label %.preheader115

.preheader112:                                    ; preds = %130
  store i64 %150, ptr @seed, align 8, !tbaa !9
  br label %.preheader111

.preheader115:                                    ; preds = %.preheader116, %133
  %.093128 = phi i64 [ 0, %.preheader116 ], [ %134, %133 ]
  %.lcssa119.lcssa122.lcssa126127 = phi i64 [ %.lcssa119.lcssa122.lcssa126.lcssa129130, %.preheader116 ], [ %150, %133 ]
  %129 = getelementptr inbounds nuw [13718 x i8], ptr %128, i64 %.093128
  br label %.preheader114

130:                                              ; preds = %133
  %131 = add nuw nsw i64 %.094131, 1
  %exitcond211.not = icmp eq i64 %131, 19
  br i1 %exitcond211.not, label %.preheader112, label %.preheader116, !llvm.loop !56

.preheader114:                                    ; preds = %.preheader115, %136
  %.092124 = phi i64 [ 0, %.preheader115 ], [ %137, %136 ]
  %.lcssa119.lcssa122123 = phi i64 [ %.lcssa119.lcssa122.lcssa126127, %.preheader115 ], [ %150, %136 ]
  %132 = getelementptr inbounds nuw [722 x i8], ptr %129, i64 %.092124
  br label %.preheader113

133:                                              ; preds = %136
  %134 = add nuw nsw i64 %.093128, 1
  %exitcond210.not = icmp eq i64 %134, 19
  br i1 %exitcond210.not, label %130, label %.preheader115, !llvm.loop !57

.preheader113:                                    ; preds = %.preheader114, %138
  %.091121 = phi i64 [ 0, %.preheader114 ], [ %139, %138 ]
  %.lcssa119120 = phi i64 [ %.lcssa119.lcssa122123, %.preheader114 ], [ %150, %138 ]
  %135 = getelementptr inbounds nuw [38 x i8], ptr %132, i64 %.091121
  br label %140

136:                                              ; preds = %138
  %137 = add nuw nsw i64 %.092124, 1
  %exitcond209.not = icmp eq i64 %137, 19
  br i1 %exitcond209.not, label %133, label %.preheader114, !llvm.loop !58

138:                                              ; preds = %140
  %139 = add nuw nsw i64 %.091121, 1
  %exitcond208.not = icmp eq i64 %139, 19
  br i1 %exitcond208.not, label %136, label %.preheader113, !llvm.loop !59

140:                                              ; preds = %151, %.preheader113
  %.090117 = phi i64 [ 0, %.preheader113 ], [ %162, %151 ]
  %141 = phi i64 [ %.lcssa119120, %.preheader113 ], [ %161, %151 ]
  %142 = getelementptr inbounds nuw [2 x i8], ptr %135, i64 %.090117
  %143 = load i16, ptr %142, align 2, !tbaa !14
  %144 = sext i16 %143 to i64
  %145 = add nsw i64 %144, 2654435769
  %146 = shl i64 %141, 6
  %147 = add i64 %145, %146
  %148 = lshr i64 %141, 2
  %149 = add i64 %147, %148
  %150 = xor i64 %149, %141
  %exitcond.not = icmp eq i64 %.090117, 18
  br i1 %exitcond.not, label %138, label %151

151:                                              ; preds = %140
  %152 = getelementptr inbounds nuw [2 x i8], ptr %135, i64 %.090117
  %153 = getelementptr inbounds nuw i8, ptr %152, i64 2
  %154 = load i16, ptr %153, align 2, !tbaa !14
  %155 = sext i16 %154 to i64
  %156 = add nsw i64 %155, 2654435769
  %157 = shl i64 %150, 6
  %158 = add i64 %156, %157
  %159 = lshr i64 %150, 2
  %160 = add i64 %158, %159
  %161 = xor i64 %160, %150
  %162 = add nuw nsw i64 %.090117, 2
  br label %140

.preheader111:                                    ; preds = %.preheader112, %165
  %.089154 = phi i64 [ 0, %.preheader112 ], [ %166, %165 ]
  %.lcssa133136.lcssa140.lcssa144.lcssa148.lcssa152153 = phi i64 [ %150, %.preheader112 ], [ %188, %165 ]
  %163 = getelementptr inbounds nuw [2476099 x i8], ptr @arr_13, i64 %.089154
  br label %.preheader110

.preheader106:                                    ; preds = %165
  store i64 %188, ptr @seed, align 8, !tbaa !9
  br label %.preheader105

.preheader110:                                    ; preds = %.preheader111, %168
  %.088150 = phi i64 [ 0, %.preheader111 ], [ %169, %168 ]
  %.lcssa133136.lcssa140.lcssa144.lcssa148149 = phi i64 [ %.lcssa133136.lcssa140.lcssa144.lcssa148.lcssa152153, %.preheader111 ], [ %188, %168 ]
  %164 = getelementptr inbounds nuw [130321 x i8], ptr %163, i64 %.088150
  br label %.preheader109

165:                                              ; preds = %168
  %166 = add nuw nsw i64 %.089154, 1
  %exitcond217.not = icmp eq i64 %166, 19
  br i1 %exitcond217.not, label %.preheader106, label %.preheader111, !llvm.loop !60

.preheader109:                                    ; preds = %.preheader110, %171
  %.087146 = phi i64 [ 0, %.preheader110 ], [ %172, %171 ]
  %.lcssa133136.lcssa140.lcssa144145 = phi i64 [ %.lcssa133136.lcssa140.lcssa144.lcssa148149, %.preheader110 ], [ %188, %171 ]
  %167 = getelementptr inbounds nuw [6859 x i8], ptr %164, i64 %.087146
  br label %.preheader108

168:                                              ; preds = %171
  %169 = add nuw nsw i64 %.088150, 1
  %exitcond216.not = icmp eq i64 %169, 19
  br i1 %exitcond216.not, label %165, label %.preheader110, !llvm.loop !61

.preheader108:                                    ; preds = %.preheader109, %174
  %.086142 = phi i64 [ 0, %.preheader109 ], [ %175, %174 ]
  %.lcssa133136.lcssa140141 = phi i64 [ %.lcssa133136.lcssa140.lcssa144145, %.preheader109 ], [ %188, %174 ]
  %170 = getelementptr inbounds nuw [361 x i8], ptr %167, i64 %.086142
  br label %.preheader107

171:                                              ; preds = %174
  %172 = add nuw nsw i64 %.087146, 1
  %exitcond215.not = icmp eq i64 %172, 19
  br i1 %exitcond215.not, label %168, label %.preheader109, !llvm.loop !62

.preheader107:                                    ; preds = %.preheader108, %176
  %.085138 = phi i64 [ 0, %.preheader108 ], [ %177, %176 ]
  %.lcssa133136137 = phi i64 [ %.lcssa133136.lcssa140141, %.preheader108 ], [ %188, %176 ]
  %173 = getelementptr inbounds nuw [19 x i8], ptr %170, i64 %.085138
  br label %178

174:                                              ; preds = %176
  %175 = add nuw nsw i64 %.086142, 1
  %exitcond214.not = icmp eq i64 %175, 19
  br i1 %exitcond214.not, label %171, label %.preheader108, !llvm.loop !63

176:                                              ; preds = %178
  %177 = add nuw nsw i64 %.085138, 1
  %exitcond213.not = icmp eq i64 %177, 19
  br i1 %exitcond213.not, label %174, label %.preheader107, !llvm.loop !64

178:                                              ; preds = %189, %.preheader107
  %.084134 = phi i64 [ 0, %.preheader107 ], [ %200, %189 ]
  %179 = phi i64 [ %.lcssa133136137, %.preheader107 ], [ %199, %189 ]
  %180 = getelementptr inbounds nuw i8, ptr %173, i64 %.084134
  %181 = load i8, ptr %180, align 1, !tbaa !11
  %182 = zext i8 %181 to i64
  %183 = add nuw nsw i64 %182, 2654435769
  %184 = shl i64 %179, 6
  %185 = add i64 %183, %184
  %186 = lshr i64 %179, 2
  %187 = add i64 %185, %186
  %188 = xor i64 %187, %179
  %exitcond212.not = icmp eq i64 %.084134, 18
  br i1 %exitcond212.not, label %176, label %189

189:                                              ; preds = %178
  %190 = getelementptr inbounds nuw i8, ptr %173, i64 %.084134
  %191 = getelementptr inbounds nuw i8, ptr %190, i64 1
  %192 = load i8, ptr %191, align 1, !tbaa !11
  %193 = zext i8 %192 to i64
  %194 = add nuw nsw i64 %193, 2654435769
  %195 = shl i64 %188, 6
  %196 = add i64 %194, %195
  %197 = lshr i64 %188, 2
  %198 = add i64 %196, %197
  %199 = xor i64 %198, %188
  %200 = add nuw nsw i64 %.084134, 2
  br label %178

.preheader105:                                    ; preds = %.preheader106, %202
  %.083161 = phi i64 [ 0, %.preheader106 ], [ %203, %202 ]
  %.lcssa156159160 = phi i64 [ %188, %.preheader106 ], [ %214, %202 ]
  %201 = getelementptr inbounds nuw [38 x i8], ptr @arr_14, i64 %.083161
  br label %204

.preheader104:                                    ; preds = %202
  store i64 %214, ptr @seed, align 8, !tbaa !9
  br label %.preheader103

202:                                              ; preds = %204
  %203 = add nuw nsw i64 %.083161, 1
  %exitcond219.not = icmp eq i64 %203, 19
  br i1 %exitcond219.not, label %.preheader104, label %.preheader105, !llvm.loop !65

204:                                              ; preds = %215, %.preheader105
  %.082157 = phi i64 [ 0, %.preheader105 ], [ %226, %215 ]
  %205 = phi i64 [ %.lcssa156159160, %.preheader105 ], [ %225, %215 ]
  %206 = getelementptr inbounds nuw [2 x i8], ptr %201, i64 %.082157
  %207 = load i16, ptr %206, align 2, !tbaa !14
  %208 = sext i16 %207 to i64
  %209 = add nsw i64 %208, 2654435769
  %210 = shl i64 %205, 6
  %211 = add i64 %209, %210
  %212 = lshr i64 %205, 2
  %213 = add i64 %211, %212
  %214 = xor i64 %213, %205
  %exitcond218.not = icmp eq i64 %.082157, 18
  br i1 %exitcond218.not, label %202, label %215

215:                                              ; preds = %204
  %216 = getelementptr inbounds nuw [2 x i8], ptr %201, i64 %.082157
  %217 = getelementptr inbounds nuw i8, ptr %216, i64 2
  %218 = load i16, ptr %217, align 2, !tbaa !14
  %219 = sext i16 %218 to i64
  %220 = add nsw i64 %219, 2654435769
  %221 = shl i64 %214, 6
  %222 = add i64 %220, %221
  %223 = lshr i64 %214, 2
  %224 = add i64 %222, %223
  %225 = xor i64 %224, %214
  %226 = add nuw nsw i64 %.082157, 2
  br label %204

.preheader103:                                    ; preds = %.preheader104, %229
  %.081176 = phi i64 [ 0, %.preheader104 ], [ %230, %229 ]
  %.lcssa163166.lcssa170.lcssa174175 = phi i64 [ %214, %.preheader104 ], [ %320, %229 ]
  %227 = getelementptr inbounds nuw [2000 x i8], ptr @arr_28, i64 %.081176
  br label %.preheader102

.preheader100:                                    ; preds = %229
  store i64 %320, ptr @seed, align 8, !tbaa !9
  br label %.preheader99

.preheader102:                                    ; preds = %.preheader103, %322
  %.080172 = phi i64 [ 0, %.preheader103 ], [ %323, %322 ]
  %.lcssa163166.lcssa170171 = phi i64 [ %.lcssa163166.lcssa170.lcssa174175, %.preheader103 ], [ %320, %322 ]
  %228 = getelementptr inbounds nuw [200 x i8], ptr %227, i64 %.080172
  br label %.preheader101

229:                                              ; preds = %322
  %230 = add nuw nsw i64 %.081176, 1
  %exitcond223.not = icmp eq i64 %230, 10
  br i1 %exitcond223.not, label %.preheader100, label %.preheader103, !llvm.loop !66

.preheader101:                                    ; preds = %.preheader102, %.preheader101
  %.079168 = phi i64 [ 0, %.preheader102 ], [ %321, %.preheader101 ]
  %.lcssa163166167 = phi i64 [ %.lcssa163166.lcssa170171, %.preheader102 ], [ %320, %.preheader101 ]
  %231 = getelementptr inbounds nuw [20 x i8], ptr %228, i64 %.079168
  %232 = load i16, ptr %231, align 4, !tbaa !14
  %233 = sext i16 %232 to i64
  %234 = add nsw i64 %233, 2654435769
  %235 = shl i64 %.lcssa163166167, 6
  %236 = add i64 %234, %235
  %237 = lshr i64 %.lcssa163166167, 2
  %238 = add i64 %236, %237
  %239 = xor i64 %238, %.lcssa163166167
  %240 = getelementptr inbounds nuw i8, ptr %231, i64 2
  %241 = load i16, ptr %240, align 2, !tbaa !14
  %242 = sext i16 %241 to i64
  %243 = add nsw i64 %242, 2654435769
  %244 = shl i64 %239, 6
  %245 = add i64 %243, %244
  %246 = lshr i64 %239, 2
  %247 = add i64 %245, %246
  %248 = xor i64 %247, %239
  %249 = getelementptr inbounds nuw i8, ptr %231, i64 4
  %250 = load i16, ptr %249, align 4, !tbaa !14
  %251 = sext i16 %250 to i64
  %252 = add nsw i64 %251, 2654435769
  %253 = shl i64 %248, 6
  %254 = add i64 %252, %253
  %255 = lshr i64 %248, 2
  %256 = add i64 %254, %255
  %257 = xor i64 %256, %248
  %258 = getelementptr inbounds nuw i8, ptr %231, i64 6
  %259 = load i16, ptr %258, align 2, !tbaa !14
  %260 = sext i16 %259 to i64
  %261 = add nsw i64 %260, 2654435769
  %262 = shl i64 %257, 6
  %263 = add i64 %261, %262
  %264 = lshr i64 %257, 2
  %265 = add i64 %263, %264
  %266 = xor i64 %265, %257
  %267 = getelementptr inbounds nuw i8, ptr %231, i64 8
  %268 = load i16, ptr %267, align 4, !tbaa !14
  %269 = sext i16 %268 to i64
  %270 = add nsw i64 %269, 2654435769
  %271 = shl i64 %266, 6
  %272 = add i64 %270, %271
  %273 = lshr i64 %266, 2
  %274 = add i64 %272, %273
  %275 = xor i64 %274, %266
  %276 = getelementptr inbounds nuw i8, ptr %231, i64 10
  %277 = load i16, ptr %276, align 2, !tbaa !14
  %278 = sext i16 %277 to i64
  %279 = add nsw i64 %278, 2654435769
  %280 = shl i64 %275, 6
  %281 = add i64 %279, %280
  %282 = lshr i64 %275, 2
  %283 = add i64 %281, %282
  %284 = xor i64 %283, %275
  %285 = getelementptr inbounds nuw i8, ptr %231, i64 12
  %286 = load i16, ptr %285, align 4, !tbaa !14
  %287 = sext i16 %286 to i64
  %288 = add nsw i64 %287, 2654435769
  %289 = shl i64 %284, 6
  %290 = add i64 %288, %289
  %291 = lshr i64 %284, 2
  %292 = add i64 %290, %291
  %293 = xor i64 %292, %284
  %294 = getelementptr inbounds nuw i8, ptr %231, i64 14
  %295 = load i16, ptr %294, align 2, !tbaa !14
  %296 = sext i16 %295 to i64
  %297 = add nsw i64 %296, 2654435769
  %298 = shl i64 %293, 6
  %299 = add i64 %297, %298
  %300 = lshr i64 %293, 2
  %301 = add i64 %299, %300
  %302 = xor i64 %301, %293
  %303 = getelementptr inbounds nuw i8, ptr %231, i64 16
  %304 = load i16, ptr %303, align 4, !tbaa !14
  %305 = sext i16 %304 to i64
  %306 = add nsw i64 %305, 2654435769
  %307 = shl i64 %302, 6
  %308 = add i64 %306, %307
  %309 = lshr i64 %302, 2
  %310 = add i64 %308, %309
  %311 = xor i64 %310, %302
  %312 = getelementptr inbounds nuw i8, ptr %231, i64 18
  %313 = load i16, ptr %312, align 2, !tbaa !14
  %314 = sext i16 %313 to i64
  %315 = add nsw i64 %314, 2654435769
  %316 = shl i64 %311, 6
  %317 = add i64 %315, %316
  %318 = lshr i64 %311, 2
  %319 = add i64 %317, %318
  %320 = xor i64 %319, %311
  %321 = add nuw nsw i64 %.079168, 1
  %exitcond221.not = icmp eq i64 %321, 10
  br i1 %exitcond221.not, label %322, label %.preheader101, !llvm.loop !67

322:                                              ; preds = %.preheader101
  %323 = add nuw nsw i64 %.080172, 1
  %exitcond222.not = icmp eq i64 %323, 10
  br i1 %exitcond222.not, label %229, label %.preheader102, !llvm.loop !68

.preheader99:                                     ; preds = %.preheader100, %502
  %.077195 = phi i64 [ 0, %.preheader100 ], [ %503, %502 ]
  %.lcssa178181.lcssa185.lcssa189.lcssa193194 = phi i64 [ %320, %.preheader100 ], [ %596, %502 ]
  %324 = getelementptr inbounds nuw [40000 x i8], ptr @arr_36, i64 %.077195
  br label %.preheader98

.preheader95:                                     ; preds = %502
  store i64 %596, ptr @seed, align 8, !tbaa !9
  %325 = load i16, ptr @arr_37, align 16, !tbaa !14
  %326 = sext i16 %325 to i64
  %327 = add nsw i64 %326, 2654435769
  %328 = shl i64 %596, 6
  %329 = add i64 %327, %328
  %330 = lshr i64 %596, 2
  %331 = add i64 %329, %330
  %332 = xor i64 %331, %596
  %333 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 2), align 2, !tbaa !14
  %334 = sext i16 %333 to i64
  %335 = add nsw i64 %334, 2654435769
  %336 = shl i64 %332, 6
  %337 = add i64 %335, %336
  %338 = lshr i64 %332, 2
  %339 = add i64 %337, %338
  %340 = xor i64 %339, %332
  %341 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 4), align 4, !tbaa !14
  %342 = sext i16 %341 to i64
  %343 = add nsw i64 %342, 2654435769
  %344 = shl i64 %340, 6
  %345 = add i64 %343, %344
  %346 = lshr i64 %340, 2
  %347 = add i64 %345, %346
  %348 = xor i64 %347, %340
  %349 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 6), align 2, !tbaa !14
  %350 = sext i16 %349 to i64
  %351 = add nsw i64 %350, 2654435769
  %352 = shl i64 %348, 6
  %353 = add i64 %351, %352
  %354 = lshr i64 %348, 2
  %355 = add i64 %353, %354
  %356 = xor i64 %355, %348
  %357 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 8), align 8, !tbaa !14
  %358 = sext i16 %357 to i64
  %359 = add nsw i64 %358, 2654435769
  %360 = shl i64 %356, 6
  %361 = add i64 %359, %360
  %362 = lshr i64 %356, 2
  %363 = add i64 %361, %362
  %364 = xor i64 %363, %356
  %365 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 10), align 2, !tbaa !14
  %366 = sext i16 %365 to i64
  %367 = add nsw i64 %366, 2654435769
  %368 = shl i64 %364, 6
  %369 = add i64 %367, %368
  %370 = lshr i64 %364, 2
  %371 = add i64 %369, %370
  %372 = xor i64 %371, %364
  %373 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 12), align 4, !tbaa !14
  %374 = sext i16 %373 to i64
  %375 = add nsw i64 %374, 2654435769
  %376 = shl i64 %372, 6
  %377 = add i64 %375, %376
  %378 = lshr i64 %372, 2
  %379 = add i64 %377, %378
  %380 = xor i64 %379, %372
  %381 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 14), align 2, !tbaa !14
  %382 = sext i16 %381 to i64
  %383 = add nsw i64 %382, 2654435769
  %384 = shl i64 %380, 6
  %385 = add i64 %383, %384
  %386 = lshr i64 %380, 2
  %387 = add i64 %385, %386
  %388 = xor i64 %387, %380
  %389 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 16), align 16, !tbaa !14
  %390 = sext i16 %389 to i64
  %391 = add nsw i64 %390, 2654435769
  %392 = shl i64 %388, 6
  %393 = add i64 %391, %392
  %394 = lshr i64 %388, 2
  %395 = add i64 %393, %394
  %396 = xor i64 %395, %388
  %397 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_37, i64 18), align 2, !tbaa !14
  %398 = sext i16 %397 to i64
  %399 = add nsw i64 %398, 2654435769
  %400 = shl i64 %396, 6
  %401 = add i64 %399, %400
  %402 = lshr i64 %396, 2
  %403 = add i64 %401, %402
  %404 = xor i64 %403, %396
  store i64 %404, ptr @seed, align 8, !tbaa !9
  %405 = load i16, ptr @arr_42, align 16, !tbaa !14
  %406 = sext i16 %405 to i64
  %407 = add nsw i64 %406, 2654435769
  %408 = shl i64 %404, 6
  %409 = add i64 %407, %408
  %410 = lshr i64 %404, 2
  %411 = add i64 %409, %410
  %412 = xor i64 %411, %404
  %413 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 2), align 2, !tbaa !14
  %414 = sext i16 %413 to i64
  %415 = add nsw i64 %414, 2654435769
  %416 = shl i64 %412, 6
  %417 = add i64 %415, %416
  %418 = lshr i64 %412, 2
  %419 = add i64 %417, %418
  %420 = xor i64 %419, %412
  %421 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 4), align 4, !tbaa !14
  %422 = sext i16 %421 to i64
  %423 = add nsw i64 %422, 2654435769
  %424 = shl i64 %420, 6
  %425 = add i64 %423, %424
  %426 = lshr i64 %420, 2
  %427 = add i64 %425, %426
  %428 = xor i64 %427, %420
  %429 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 6), align 2, !tbaa !14
  %430 = sext i16 %429 to i64
  %431 = add nsw i64 %430, 2654435769
  %432 = shl i64 %428, 6
  %433 = add i64 %431, %432
  %434 = lshr i64 %428, 2
  %435 = add i64 %433, %434
  %436 = xor i64 %435, %428
  %437 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 8), align 8, !tbaa !14
  %438 = sext i16 %437 to i64
  %439 = add nsw i64 %438, 2654435769
  %440 = shl i64 %436, 6
  %441 = add i64 %439, %440
  %442 = lshr i64 %436, 2
  %443 = add i64 %441, %442
  %444 = xor i64 %443, %436
  %445 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 10), align 2, !tbaa !14
  %446 = sext i16 %445 to i64
  %447 = add nsw i64 %446, 2654435769
  %448 = shl i64 %444, 6
  %449 = add i64 %447, %448
  %450 = lshr i64 %444, 2
  %451 = add i64 %449, %450
  %452 = xor i64 %451, %444
  %453 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 12), align 4, !tbaa !14
  %454 = sext i16 %453 to i64
  %455 = add nsw i64 %454, 2654435769
  %456 = shl i64 %452, 6
  %457 = add i64 %455, %456
  %458 = lshr i64 %452, 2
  %459 = add i64 %457, %458
  %460 = xor i64 %459, %452
  %461 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 14), align 2, !tbaa !14
  %462 = sext i16 %461 to i64
  %463 = add nsw i64 %462, 2654435769
  %464 = shl i64 %460, 6
  %465 = add i64 %463, %464
  %466 = lshr i64 %460, 2
  %467 = add i64 %465, %466
  %468 = xor i64 %467, %460
  %469 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 16), align 16, !tbaa !14
  %470 = sext i16 %469 to i64
  %471 = add nsw i64 %470, 2654435769
  %472 = shl i64 %468, 6
  %473 = add i64 %471, %472
  %474 = lshr i64 %468, 2
  %475 = add i64 %473, %474
  %476 = xor i64 %475, %468
  %477 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 18), align 2, !tbaa !14
  %478 = sext i16 %477 to i64
  %479 = add nsw i64 %478, 2654435769
  %480 = shl i64 %476, 6
  %481 = add i64 %479, %480
  %482 = lshr i64 %476, 2
  %483 = add i64 %481, %482
  %484 = xor i64 %483, %476
  %485 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 20), align 4, !tbaa !14
  %486 = sext i16 %485 to i64
  %487 = add nsw i64 %486, 2654435769
  %488 = shl i64 %484, 6
  %489 = add i64 %487, %488
  %490 = lshr i64 %484, 2
  %491 = add i64 %489, %490
  %492 = xor i64 %491, %484
  %493 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_42, i64 22), align 2, !tbaa !14
  %494 = sext i16 %493 to i64
  %495 = add nsw i64 %494, 2654435769
  %496 = shl i64 %492, 6
  %497 = add i64 %495, %496
  %498 = lshr i64 %492, 2
  %499 = add i64 %497, %498
  %500 = xor i64 %499, %492
  store i64 %500, ptr @seed, align 8, !tbaa !9
  ret void

.preheader98:                                     ; preds = %.preheader99, %505
  %.076191 = phi i64 [ 0, %.preheader99 ], [ %506, %505 ]
  %.lcssa178181.lcssa185.lcssa189190 = phi i64 [ %.lcssa178181.lcssa185.lcssa189.lcssa193194, %.preheader99 ], [ %596, %505 ]
  %501 = getelementptr inbounds nuw [4000 x i8], ptr %324, i64 %.076191
  br label %.preheader97

502:                                              ; preds = %505
  %503 = add nuw nsw i64 %.077195, 1
  %exitcond228.not = icmp eq i64 %503, 10
  br i1 %exitcond228.not, label %.preheader95, label %.preheader99, !llvm.loop !69

.preheader97:                                     ; preds = %.preheader98, %598
  %.075187 = phi i64 [ 0, %.preheader98 ], [ %599, %598 ]
  %.lcssa178181.lcssa185186 = phi i64 [ %.lcssa178181.lcssa185.lcssa189190, %.preheader98 ], [ %596, %598 ]
  %504 = getelementptr inbounds nuw [400 x i8], ptr %501, i64 %.075187
  br label %.preheader96

505:                                              ; preds = %598
  %506 = add nuw nsw i64 %.076191, 1
  %exitcond227.not = icmp eq i64 %506, 10
  br i1 %exitcond227.not, label %502, label %.preheader98, !llvm.loop !70

.preheader96:                                     ; preds = %.preheader97, %.preheader96
  %.074183 = phi i64 [ 0, %.preheader97 ], [ %597, %.preheader96 ]
  %.lcssa178181182 = phi i64 [ %.lcssa178181.lcssa185186, %.preheader97 ], [ %596, %.preheader96 ]
  %507 = getelementptr inbounds nuw [40 x i8], ptr %504, i64 %.074183
  %508 = load i32, ptr %507, align 8, !tbaa !22
  %509 = sext i32 %508 to i64
  %510 = add nsw i64 %509, 2654435769
  %511 = shl i64 %.lcssa178181182, 6
  %512 = add i64 %510, %511
  %513 = lshr i64 %.lcssa178181182, 2
  %514 = add i64 %512, %513
  %515 = xor i64 %514, %.lcssa178181182
  %516 = getelementptr inbounds nuw i8, ptr %507, i64 4
  %517 = load i32, ptr %516, align 4, !tbaa !22
  %518 = sext i32 %517 to i64
  %519 = add nsw i64 %518, 2654435769
  %520 = shl i64 %515, 6
  %521 = add i64 %519, %520
  %522 = lshr i64 %515, 2
  %523 = add i64 %521, %522
  %524 = xor i64 %523, %515
  %525 = getelementptr inbounds nuw i8, ptr %507, i64 8
  %526 = load i32, ptr %525, align 8, !tbaa !22
  %527 = sext i32 %526 to i64
  %528 = add nsw i64 %527, 2654435769
  %529 = shl i64 %524, 6
  %530 = add i64 %528, %529
  %531 = lshr i64 %524, 2
  %532 = add i64 %530, %531
  %533 = xor i64 %532, %524
  %534 = getelementptr inbounds nuw i8, ptr %507, i64 12
  %535 = load i32, ptr %534, align 4, !tbaa !22
  %536 = sext i32 %535 to i64
  %537 = add nsw i64 %536, 2654435769
  %538 = shl i64 %533, 6
  %539 = add i64 %537, %538
  %540 = lshr i64 %533, 2
  %541 = add i64 %539, %540
  %542 = xor i64 %541, %533
  %543 = getelementptr inbounds nuw i8, ptr %507, i64 16
  %544 = load i32, ptr %543, align 8, !tbaa !22
  %545 = sext i32 %544 to i64
  %546 = add nsw i64 %545, 2654435769
  %547 = shl i64 %542, 6
  %548 = add i64 %546, %547
  %549 = lshr i64 %542, 2
  %550 = add i64 %548, %549
  %551 = xor i64 %550, %542
  %552 = getelementptr inbounds nuw i8, ptr %507, i64 20
  %553 = load i32, ptr %552, align 4, !tbaa !22
  %554 = sext i32 %553 to i64
  %555 = add nsw i64 %554, 2654435769
  %556 = shl i64 %551, 6
  %557 = add i64 %555, %556
  %558 = lshr i64 %551, 2
  %559 = add i64 %557, %558
  %560 = xor i64 %559, %551
  %561 = getelementptr inbounds nuw i8, ptr %507, i64 24
  %562 = load i32, ptr %561, align 8, !tbaa !22
  %563 = sext i32 %562 to i64
  %564 = add nsw i64 %563, 2654435769
  %565 = shl i64 %560, 6
  %566 = add i64 %564, %565
  %567 = lshr i64 %560, 2
  %568 = add i64 %566, %567
  %569 = xor i64 %568, %560
  %570 = getelementptr inbounds nuw i8, ptr %507, i64 28
  %571 = load i32, ptr %570, align 4, !tbaa !22
  %572 = sext i32 %571 to i64
  %573 = add nsw i64 %572, 2654435769
  %574 = shl i64 %569, 6
  %575 = add i64 %573, %574
  %576 = lshr i64 %569, 2
  %577 = add i64 %575, %576
  %578 = xor i64 %577, %569
  %579 = getelementptr inbounds nuw i8, ptr %507, i64 32
  %580 = load i32, ptr %579, align 8, !tbaa !22
  %581 = sext i32 %580 to i64
  %582 = add nsw i64 %581, 2654435769
  %583 = shl i64 %578, 6
  %584 = add i64 %582, %583
  %585 = lshr i64 %578, 2
  %586 = add i64 %584, %585
  %587 = xor i64 %586, %578
  %588 = getelementptr inbounds nuw i8, ptr %507, i64 36
  %589 = load i32, ptr %588, align 4, !tbaa !22
  %590 = sext i32 %589 to i64
  %591 = add nsw i64 %590, 2654435769
  %592 = shl i64 %587, 6
  %593 = add i64 %591, %592
  %594 = lshr i64 %587, 2
  %595 = add i64 %593, %594
  %596 = xor i64 %595, %587
  %597 = add nuw nsw i64 %.074183, 1
  %exitcond225.not = icmp eq i64 %597, 10
  br i1 %exitcond225.not, label %598, label %.preheader96, !llvm.loop !71

598:                                              ; preds = %.preheader96
  %599 = add nuw nsw i64 %.075187, 1
  %exitcond226.not = icmp eq i64 %599, 10
  br i1 %exitcond226.not, label %505, label %.preheader97, !llvm.loop !72
}

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #3 {
  tail call void @init()
  %1 = load i8, ptr @var_0, align 1, !tbaa !11
  %2 = load i8, ptr @var_1, align 1, !tbaa !11
  %3 = load i8, ptr @var_2, align 1, !tbaa !11
  %4 = load i64, ptr @var_3, align 8, !tbaa !9
  %5 = load i8, ptr @var_4, align 1, !tbaa !12, !range !54, !noundef !55
  %6 = trunc nuw i8 %5 to i1
  %7 = load i32, ptr @var_5, align 4, !tbaa !22
  %8 = load i32, ptr @var_8, align 4, !tbaa !22
  %9 = load i32, ptr @var_9, align 4, !tbaa !22
  %10 = load i8, ptr @var_11, align 1, !tbaa !11
  %11 = load i8, ptr @var_12, align 1, !tbaa !11
  %12 = load i8, ptr @var_13, align 1, !tbaa !12, !range !54, !noundef !55
  %13 = trunc nuw i8 %12 to i1
  tail call void @test(i8 noundef signext %1, i8 noundef zeroext %2, i8 noundef signext %3, i64 noundef %4, i1 noundef zeroext %6, i32 noundef %7, i8 signext poison, i32 noundef %8, i32 noundef %9, i1 zeroext poison, i8 noundef signext %10, i8 noundef signext %11, i1 noundef zeroext %13, i32 poison, ptr noundef nonnull @arr_0, ptr noundef nonnull @arr_1, ptr nonnull poison, ptr noundef nonnull @arr_3, ptr noundef nonnull @arr_4, ptr noundef nonnull @arr_5, ptr noundef nonnull @arr_6, ptr noundef nonnull @arr_7, ptr noundef nonnull @arr_8, ptr noundef nonnull @arr_9, ptr noundef nonnull @arr_10, ptr nonnull poison, ptr nonnull poison, ptr nonnull poison, ptr nonnull poison)
  tail call void @checksum()
  %14 = load i64, ptr @seed, align 8, !tbaa !9
  %15 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %14)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @test(i8 noundef signext %0, i8 noundef zeroext %1, i8 noundef signext %2, i64 noundef %3, i1 noundef zeroext %4, i32 noundef %5, i8 signext %6, i32 noundef %7, i32 noundef %8, i1 zeroext %9, i8 noundef signext %10, i8 noundef signext %11, i1 noundef zeroext %12, i32 %13, ptr nofree noundef readonly captures(none) %14, ptr nofree noundef readonly captures(none) %15, ptr nofree readnone captures(none) %16, ptr nofree noundef readonly captures(none) %17, ptr nofree noundef readonly captures(none) %18, ptr nofree noundef readonly captures(none) %19, ptr nofree noundef readonly captures(none) %20, ptr nofree noundef readonly captures(none) %21, ptr nofree noundef readonly captures(none) %22, ptr nofree noundef readonly captures(none) %23, ptr nofree noundef readonly captures(none) %24, ptr nofree readnone captures(none) %25, ptr nofree readnone captures(none) %26, ptr nofree readnone captures(none) %27, ptr nofree readnone captures(none) %28) local_unnamed_addr #5 {
  store i8 16, ptr @var_14, align 1, !tbaa !11
  %30 = zext i1 %12 to i32
  %31 = icmp ne i8 %1, 0
  %.not318362.not = and i1 %31, %12
  br i1 %.not318362.not, label %.preheader333.lr.ph, label %.preheader

.preheader333.lr.ph:                              ; preds = %29
  %var_17.promoted358 = load i32, ptr @var_17, align 4
  %var_16.promoted355 = load i16, ptr @var_16, align 2
  %32 = icmp eq i64 %3, 0
  %33 = zext i8 %1 to i16
  %34 = sdiv i32 %5, -132
  %35 = trunc i32 %34 to i8
  %36 = sext i8 %2 to i32
  %37 = add nsw i32 %36, -121
  %38 = add nsw i32 %7, 1843511146
  %39 = icmp slt i32 %37, %38
  %40 = add i8 %0, 125
  %41 = getelementptr inbounds nuw i8, ptr %22, i64 9904396
  %42 = sext i8 %11 to i32
  %43 = sub nsw i32 0, %7
  br i1 %32, label %.preheader, label %.preheader333.preheader

.preheader333.preheader:                          ; preds = %.preheader333.lr.ph
  %.not325 = icmp eq i32 %5, 0
  %44 = sext i8 %2 to i64
  %45 = add nsw i64 %44, -121
  %46 = add nsw i64 %44, -118
  %47 = sext i32 %38 to i64
  br i1 %.not325, label %53, label %48

48:                                               ; preds = %.preheader333.preheader
  %49 = load i16, ptr %18, align 2, !tbaa !14
  %.not326 = icmp eq i16 %49, 0
  br i1 %.not326, label %50, label %53

50:                                               ; preds = %48
  %51 = getelementptr inbounds nuw i8, ptr %19, i64 2248
  %52 = load i64, ptr %51, align 8, !tbaa !9
  br label %53

53:                                               ; preds = %48, %.preheader333.preheader, %50
  %54 = phi i64 [ %52, %50 ], [ 1, %.preheader333.preheader ], [ %3, %48 ]
  %55 = icmp eq i64 %54, 1
  %56 = zext i1 %55 to i16
  store i16 %56, ptr @var_15, align 2, !tbaa !14
  %57 = tail call i16 @llvm.smin.i16(i16 %var_16.promoted355, i16 %33)
  store i16 %57, ptr @var_16, align 2, !tbaa !14
  %58 = sub nsw i32 %var_17.promoted358, %7
  store i32 %58, ptr @var_17, align 4, !tbaa !22
  %59 = load i8, ptr %14, align 1, !tbaa !11
  %60 = or i8 %59, %35
  %61 = icmp sgt i8 %60, 84
  br i1 %61, label %.preheader332, label %..loopexit334_crit_edge

.preheader332:                                    ; preds = %53, %81
  %.0292347 = phi i8 [ %82, %81 ], [ 0, %53 ]
  %62 = sext i8 %.0292347 to i64
  %63 = getelementptr inbounds [13718 x i8], ptr %24, i64 %62
  %invariant.gep343 = getelementptr [27436 x i8], ptr %41, i64 %62
  %invariant.gep345 = getelementptr [1444 x i8], ptr %invariant.gep343, i64 %62
  %gep340 = getelementptr [94091762 x i8], ptr %24, i64 %62
  br label %89

..loopexit334_crit_edge:                          ; preds = %81, %53
  %64 = load i64, ptr %21, align 8, !tbaa !9
  %65 = load i8, ptr %15, align 1, !tbaa !11
  %.not328 = icmp eq i8 %65, 0
  %66 = and i64 %64, 65535
  %67 = icmp ne i64 %66, 1
  %68 = select i1 %.not328, i1 true, i1 %67
  %69 = zext i1 %68 to i16
  %70 = load i16, ptr getelementptr inbounds nuw (i8, ptr @arr_14, i64 2), align 2, !tbaa !14
  %71 = or i16 %70, %69
  store i16 %71, ptr getelementptr inbounds nuw (i8, ptr @arr_14, i64 2), align 2, !tbaa !14
  %72 = load i16, ptr %17, align 2, !tbaa !14
  %73 = trunc i16 %72 to i8
  store i8 %73, ptr @var_21, align 1, !tbaa !11
  %74 = load i16, ptr %18, align 2, !tbaa !14
  %75 = sext i16 %74 to i64
  %76 = tail call i64 @llvm.smin.i64(i64 %64, i64 %75)
  %.not329 = icmp eq i64 %76, 0
  %77 = zext i1 %.not329 to i32
  %78 = tail call i32 @llvm.smax.i32(i32 %77, i32 %43)
  %79 = icmp ne i32 %78, 0
  %80 = zext i1 %79 to i8
  store i8 %80, ptr @var_22, align 1, !tbaa !12
  br label %.preheader

81:                                               ; preds = %._crit_edge
  %82 = add i8 %.0292347, 1
  %83 = sext i8 %82 to i32
  %84 = load i8, ptr %14, align 1, !tbaa !11
  %85 = or i8 %84, %35
  %86 = sext i8 %85 to i32
  %87 = add nsw i32 %86, -84
  %88 = icmp sgt i32 %87, %83
  br i1 %88, label %.preheader332, label %..loopexit334_crit_edge, !llvm.loop !73

89:                                               ; preds = %.preheader332, %._crit_edge
  %.0293342 = phi i8 [ 0, %.preheader332 ], [ %97, %._crit_edge ]
  br i1 %39, label %.lr.ph, label %._crit_edge

.lr.ph:                                           ; preds = %89
  %90 = sext i8 %.0293342 to i64
  %91 = getelementptr inbounds [38 x i8], ptr @arr_12, i64 %90
  %92 = getelementptr inbounds [27436 x i8], ptr %23, i64 %90
  %93 = getelementptr inbounds [1444 x i8], ptr %92, i64 %90
  %94 = getelementptr inbounds [76 x i8], ptr %93, i64 %90
  %95 = getelementptr inbounds [722 x i8], ptr %63, i64 %90
  %gep346 = getelementptr [521284 x i8], ptr %invariant.gep345, i64 %90
  %96 = getelementptr inbounds [76 x i8], ptr %gep346, i64 %90
  br label %99

._crit_edge:                                      ; preds = %124, %89
  %97 = add i8 %40, %.0293342
  %98 = icmp slt i8 %97, 19
  br i1 %98, label %89, label %81, !llvm.loop !74

99:                                               ; preds = %.lr.ph, %124
  %indvars.iv = phi i64 [ %45, %.lr.ph ], [ %indvars.iv.next, %124 ]
  %100 = load i32, ptr %20, align 4, !tbaa !22
  %101 = icmp ne i32 %100, 0
  %102 = zext i1 %101 to i32
  %103 = tail call i32 @llvm.smax.i32(i32 %100, i32 %102)
  %104 = trunc i32 %103 to i8
  store i8 %104, ptr @var_18, align 1, !tbaa !11
  %105 = getelementptr inbounds [2 x i8], ptr %91, i64 %indvars.iv
  store i16 22425, ptr %105, align 2, !tbaa !14
  %106 = load i32, ptr %94, align 4, !tbaa !22
  %107 = sub nsw i32 0, %106
  %108 = sext i32 %107 to i64
  store i64 %108, ptr @var_19, align 8, !tbaa !9
  %109 = getelementptr inbounds [38 x i8], ptr %95, i64 %indvars.iv
  %110 = getelementptr inbounds [2 x i8], ptr %109, i64 %indvars.iv
  %111 = load i16, ptr %110, align 2, !tbaa !14
  %112 = load i8, ptr %14, align 1, !tbaa !11
  %113 = sext i8 %112 to i16
  %114 = icmp sgt i16 %111, %113
  br i1 %114, label %124, label %115

115:                                              ; preds = %99
  %116 = load i32, ptr %96, align 4, !tbaa !22
  %117 = getelementptr inbounds [722 x i8], ptr %gep340, i64 %indvars.iv
  %118 = getelementptr inbounds [38 x i8], ptr %117, i64 %indvars.iv
  %119 = load i16, ptr %118, align 2, !tbaa !14
  %120 = sext i16 %119 to i32
  %121 = mul nsw i32 %120, %42
  %122 = srem i32 %116, %121
  %123 = trunc i32 %122 to i8
  br label %124

124:                                              ; preds = %99, %115
  %125 = phi i8 [ %123, %115 ], [ 1, %99 ]
  store i8 %125, ptr @var_20, align 1, !tbaa !11
  %126 = getelementptr inbounds [2476099 x i8], ptr @arr_13, i64 %indvars.iv
  %127 = getelementptr inbounds [130321 x i8], ptr %126, i64 %indvars.iv
  %128 = getelementptr inbounds [6859 x i8], ptr %127, i64 %indvars.iv
  %129 = getelementptr inbounds [361 x i8], ptr %128, i64 %indvars.iv
  %130 = getelementptr inbounds nuw i8, ptr %129, i64 247
  store i8 1, ptr %130, align 1, !tbaa !11
  %indvars.iv.next = add nsw i64 %indvars.iv, %46
  %131 = icmp slt i64 %indvars.iv.next, %47
  br i1 %131, label %99, label %._crit_edge, !llvm.loop !75

.preheader:                                       ; preds = %..loopexit334_crit_edge, %29, %.preheader333.lr.ph
  %132 = load i8, ptr @var_28, align 1, !tbaa !12, !range !54, !noundef !55
  %133 = select i1 %4, i32 %30, i32 %5
  %134 = and i32 %133, 65535
  %.not = icmp eq i32 %134, 0
  %135 = zext i1 %.not to i8
  %136 = or i8 %132, %135
  store i8 %136, ptr @var_28, align 1, !tbaa !12
  %.not319 = icmp eq i32 %5, 0
  %137 = sext i32 %8 to i64
  %138 = xor i64 %3, %137
  %139 = sext i8 %11 to i32
  %140 = add nsw i32 %139, -101
  %141 = sext i8 %10 to i64
  %142 = add nsw i64 %141, 27
  %143 = getelementptr inbounds nuw i8, ptr %23, i64 25992
  %.not322 = icmp eq i8 %10, 0
  %144 = select i1 %.not322, i32 -32755, i32 -4
  %145 = sext i8 %2 to i32
  %146 = getelementptr inbounds nuw i8, ptr %20, i64 76
  %147 = sext i32 %140 to i64
  br label %149

148:                                              ; preds = %162
  ret void

149:                                              ; preds = %.preheader, %162
  %.0303371 = phi i64 [ 0, %.preheader ], [ %163, %162 ]
  br i1 %.not319, label %155, label %150

150:                                              ; preds = %149
  %151 = getelementptr inbounds [76 x i8], ptr %143, i64 %.0303371
  %152 = getelementptr inbounds [4 x i8], ptr %151, i64 %.0303371
  %153 = load i32, ptr %152, align 4, !tbaa !22
  %154 = sext i32 %153 to i64
  br label %155

155:                                              ; preds = %149, %150
  %156 = phi i64 [ %154, %150 ], [ -11742, %149 ]
  %157 = tail call i64 @llvm.smin.i64(i64 %156, i64 %138)
  %.not320 = icmp eq i64 %157, 0
  %158 = sext i1 %.not320 to i32
  %159 = icmp sgt i32 %140, %158
  br i1 %159, label %.lr.ph368.preheader, label %162

.lr.ph368.preheader:                              ; preds = %155
  %160 = sext i1 %.not320 to i64
  br label %.lr.ph368

._crit_edge369:                                   ; preds = %190
  %161 = trunc i32 %191 to i8
  store i8 %161, ptr @var_29, align 1, !tbaa !11
  br label %162

162:                                              ; preds = %._crit_edge369, %155
  %163 = add nsw i64 %142, %.0303371
  %164 = icmp slt i64 %163, 12
  br i1 %164, label %149, label %148, !llvm.loop !76

.lr.ph368:                                        ; preds = %.lr.ph368.preheader, %190
  %indvars.iv374 = phi i64 [ %160, %.lr.ph368.preheader ], [ %indvars.iv.next375, %190 ]
  %165 = getelementptr inbounds [2 x i8], ptr @arr_42, i64 %indvars.iv374
  store i16 -28978, ptr %165, align 2, !tbaa !14
  %166 = getelementptr inbounds [27436 x i8], ptr %23, i64 %indvars.iv374
  %167 = getelementptr inbounds [1444 x i8], ptr %166, i64 %indvars.iv374
  %168 = getelementptr inbounds [76 x i8], ptr %167, i64 %indvars.iv374
  %169 = getelementptr inbounds nuw i8, ptr %168, i64 40
  %170 = load i32, ptr %169, align 4, !tbaa !22
  %171 = getelementptr inbounds [94091762 x i8], ptr %24, i64 %indvars.iv374
  %172 = getelementptr inbounds [4952198 x i8], ptr %171, i64 %indvars.iv374
  %173 = getelementptr inbounds [260642 x i8], ptr %172, i64 %.0303371
  %174 = getelementptr [722 x i8], ptr %173, i64 %.0303371
  %175 = getelementptr [38 x i8], ptr %174, i64 %.0303371
  %176 = getelementptr i8, ptr %175, i64 13730
  %177 = load i16, ptr %176, align 2, !tbaa !14
  %178 = sext i16 %177 to i32
  %179 = tail call i32 @llvm.smin.i32(i32 %8, i32 %178)
  %180 = tail call i32 @llvm.smax.i32(i32 %170, i32 %179)
  %.not321 = icmp eq i32 %180, 0
  br i1 %.not321, label %181, label %190

181:                                              ; preds = %.lr.ph368
  %182 = getelementptr inbounds [4 x i8], ptr %146, i64 %indvars.iv374
  %183 = load i32, ptr %182, align 4, !tbaa !22
  %184 = tail call i32 @llvm.smax.i32(i32 %183, i32 %145)
  %185 = getelementptr inbounds [4 x i8], ptr %168, i64 %.0303371
  %186 = load i32, ptr %185, align 4, !tbaa !22
  %187 = icmp sgt i32 %186, %5
  %188 = zext i1 %187 to i32
  %189 = tail call i32 @llvm.smax.i32(i32 %184, i32 %188)
  br label %190

190:                                              ; preds = %.lr.ph368, %181
  %191 = phi i32 [ %189, %181 ], [ %144, %.lr.ph368 ]
  %indvars.iv.next375 = add nsw i64 %indvars.iv374, 3
  %192 = icmp slt i64 %indvars.iv.next375, %147
  br i1 %192, label %.lr.ph368, label %._crit_edge369, !llvm.loop !77
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.smin.i16(i16, i16) #6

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
!13 = !{!"_Bool", !4, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"short", !4, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = distinct !{!20, !17}
!21 = distinct !{!21, !17}
!22 = !{!3, !3, i64 0}
!23 = distinct !{!23, !17}
!24 = distinct !{!24, !17}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
!27 = distinct !{!27, !17}
!28 = distinct !{!28, !17}
!29 = distinct !{!29, !17}
!30 = distinct !{!30, !17}
!31 = distinct !{!31, !17}
!32 = distinct !{!32, !17}
!33 = distinct !{!33, !17}
!34 = distinct !{!34, !17}
!35 = distinct !{!35, !17}
!36 = distinct !{!36, !17}
!37 = distinct !{!37, !17}
!38 = distinct !{!38, !17}
!39 = distinct !{!39, !17}
!40 = distinct !{!40, !17}
!41 = distinct !{!41, !17}
!42 = distinct !{!42, !17}
!43 = distinct !{!43, !17}
!44 = distinct !{!44, !17}
!45 = distinct !{!45, !17}
!46 = distinct !{!46, !17}
!47 = distinct !{!47, !17}
!48 = distinct !{!48, !17}
!49 = distinct !{!49, !17}
!50 = distinct !{!50, !17}
!51 = distinct !{!51, !17}
!52 = distinct !{!52, !17}
!53 = distinct !{!53, !17}
!54 = !{i8 0, i8 2}
!55 = !{}
!56 = distinct !{!56, !17}
!57 = distinct !{!57, !17}
!58 = distinct !{!58, !17}
!59 = distinct !{!59, !17}
!60 = distinct !{!60, !17}
!61 = distinct !{!61, !17}
!62 = distinct !{!62, !17}
!63 = distinct !{!63, !17}
!64 = distinct !{!64, !17}
!65 = distinct !{!65, !17}
!66 = distinct !{!66, !17}
!67 = distinct !{!67, !17}
!68 = distinct !{!68, !17}
!69 = distinct !{!69, !17}
!70 = distinct !{!70, !17}
!71 = distinct !{!71, !17}
!72 = distinct !{!72, !17}
!73 = distinct !{!73, !17}
!74 = distinct !{!74, !17}
!75 = distinct !{!75, !17}
!76 = distinct !{!76, !17}
!77 = distinct !{!77, !17}
