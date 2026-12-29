; ModuleID = '<bc file>'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8
@var_0 = global i8 -72, align 1
@var_1 = global i32 -722558237, align 4
@var_2 = global i32 -141985363, align 4
@var_3 = global i32 -1121684835, align 4
@var_4 = global i8 -103, align 1
@var_5 = global i8 -37, align 1
@var_6 = global i8 0, align 1
@var_7 = global i32 -305515216, align 4
@var_8 = global i8 -42, align 1
@var_9 = global i64 855300770703558823, align 8
@var_10 = global i16 27992, align 2
@var_11 = global i64 -1279020478518227888, align 8
@var_12 = global i16 -21237, align 2
@var_13 = global i8 113, align 1
@var_14 = global i32 -1719606183, align 4
@zero = global i32 0, align 4
@.str = constant [6 x i8] c"%llu\0A\00", align 1
@arr_16 = global [13 x i8] zeroinitializer, align 1
@var_15 = global i8 -46, align 1
@var_16 = global i32 192358141, align 4
@arr_17 = global [13 x [13 x [13 x [13 x [13 x [13 x i16]]]]]] zeroinitializer, align 16
@arr_23 = global [13 x [13 x i16]] zeroinitializer, align 16
@var_17 = global i16 -23787, align 2
@var_18 = global i16 -2970, align 2
@arr_28 = global [13 x [13 x [13 x [13 x i32]]]] zeroinitializer, align 16
@var_19 = global i16 31047, align 2
@var_20 = global i32 -1466382229, align 4
@arr_41 = global [18 x i16] zeroinitializer, align 16
@arr_42 = global [18 x [18 x [18 x [18 x [18 x i64]]]]] zeroinitializer, align 16
@arr_43 = global [18 x [18 x [18 x [18 x [18 x i64]]]]] zeroinitializer, align 16
@var_21 = global i16 4375, align 2
@arr_50 = global [18 x [18 x [18 x [18 x [18 x [18 x [18 x i32]]]]]]] zeroinitializer, align 16

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define dso_local void @init() #0 {
.preheader154.preheader:
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(13) @arr_16, i8 0, i64 13, i1 false), !tbaa !9
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define void @checksum() #1 {
.preheader151:
  %0 = load i8, ptr @var_15, align 1, !tbaa !11
  %1 = sext i8 %0 to i64
  %2 = add nsw i64 %1, 2654435769
  %3 = load i64, ptr @seed, align 8, !tbaa !12
  %4 = shl i64 %3, 6
  %5 = add i64 %2, %4
  %6 = lshr i64 %3, 2
  %7 = add i64 %5, %6
  %8 = xor i64 %7, %3
  store i64 %8, ptr @seed, align 8, !tbaa !12
  %9 = load i32, ptr @var_16, align 4, !tbaa !14
  %10 = zext i32 %9 to i64
  %11 = add nuw nsw i64 %10, 2654435769
  %12 = shl i64 %8, 6
  %13 = add i64 %11, %12
  %14 = lshr i64 %8, 2
  %15 = add i64 %13, %14
  %16 = xor i64 %15, %8
  store i64 %16, ptr @seed, align 8, !tbaa !12
  %17 = load i16, ptr @var_17, align 2, !tbaa !15
  %18 = sext i16 %17 to i64
  %19 = add nsw i64 %18, 2654435769
  %20 = shl i64 %16, 6
  %21 = add i64 %19, %20
  %22 = lshr i64 %16, 2
  %23 = add i64 %21, %22
  %24 = xor i64 %23, %16
  store i64 %24, ptr @seed, align 8, !tbaa !12
  %25 = load i16, ptr @var_18, align 2, !tbaa !15
  %26 = zext i16 %25 to i64
  %27 = add nuw nsw i64 %26, 2654435769
  %28 = shl i64 %24, 6
  %29 = add i64 %27, %28
  %30 = lshr i64 %24, 2
  %31 = add i64 %29, %30
  %32 = xor i64 %31, %24
  store i64 %32, ptr @seed, align 8, !tbaa !12
  %33 = load i16, ptr @var_19, align 2, !tbaa !15
  %34 = zext i16 %33 to i64
  %35 = add nuw nsw i64 %34, 2654435769
  %36 = shl i64 %32, 6
  %37 = add i64 %35, %36
  %38 = lshr i64 %32, 2
  %39 = add i64 %37, %38
  %40 = xor i64 %39, %32
  store i64 %40, ptr @seed, align 8, !tbaa !12
  %41 = load i32, ptr @var_20, align 4, !tbaa !14
  %42 = zext i32 %41 to i64
  %43 = add nuw nsw i64 %42, 2654435769
  %44 = shl i64 %40, 6
  %45 = add i64 %43, %44
  %46 = lshr i64 %40, 2
  %47 = add i64 %45, %46
  %48 = xor i64 %47, %40
  store i64 %48, ptr @seed, align 8, !tbaa !12
  %49 = load i16, ptr @var_21, align 2, !tbaa !15
  %50 = sext i16 %49 to i64
  %51 = add nsw i64 %50, 2654435769
  %52 = shl i64 %48, 6
  %53 = add i64 %51, %52
  %54 = lshr i64 %48, 2
  %55 = add i64 %53, %54
  %56 = xor i64 %55, %48
  store i64 %56, ptr @seed, align 8, !tbaa !12
  %57 = load i8, ptr @arr_16, align 1, !tbaa !9, !range !17, !noundef !18
  %58 = zext nneg i8 %57 to i64
  %59 = add nuw nsw i64 %58, 2654435769
  %60 = shl i64 %56, 6
  %61 = add i64 %59, %60
  %62 = lshr i64 %56, 2
  %63 = add i64 %61, %62
  %64 = xor i64 %63, %56
  %65 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 1), align 1, !tbaa !9, !range !17, !noundef !18
  %66 = zext nneg i8 %65 to i64
  %67 = add nuw nsw i64 %66, 2654435769
  %68 = shl i64 %64, 6
  %69 = add i64 %67, %68
  %70 = lshr i64 %64, 2
  %71 = add i64 %69, %70
  %72 = xor i64 %71, %64
  %73 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 2), align 1, !tbaa !9, !range !17, !noundef !18
  %74 = zext nneg i8 %73 to i64
  %75 = add nuw nsw i64 %74, 2654435769
  %76 = shl i64 %72, 6
  %77 = add i64 %75, %76
  %78 = lshr i64 %72, 2
  %79 = add i64 %77, %78
  %80 = xor i64 %79, %72
  %81 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 3), align 1, !tbaa !9, !range !17, !noundef !18
  %82 = zext nneg i8 %81 to i64
  %83 = add nuw nsw i64 %82, 2654435769
  %84 = shl i64 %80, 6
  %85 = add i64 %83, %84
  %86 = lshr i64 %80, 2
  %87 = add i64 %85, %86
  %88 = xor i64 %87, %80
  %89 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 4), align 1, !tbaa !9, !range !17, !noundef !18
  %90 = zext nneg i8 %89 to i64
  %91 = add nuw nsw i64 %90, 2654435769
  %92 = shl i64 %88, 6
  %93 = add i64 %91, %92
  %94 = lshr i64 %88, 2
  %95 = add i64 %93, %94
  %96 = xor i64 %95, %88
  %97 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 5), align 1, !tbaa !9, !range !17, !noundef !18
  %98 = zext nneg i8 %97 to i64
  %99 = add nuw nsw i64 %98, 2654435769
  %100 = shl i64 %96, 6
  %101 = add i64 %99, %100
  %102 = lshr i64 %96, 2
  %103 = add i64 %101, %102
  %104 = xor i64 %103, %96
  %105 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 6), align 1, !tbaa !9, !range !17, !noundef !18
  %106 = zext nneg i8 %105 to i64
  %107 = add nuw nsw i64 %106, 2654435769
  %108 = shl i64 %104, 6
  %109 = add i64 %107, %108
  %110 = lshr i64 %104, 2
  %111 = add i64 %109, %110
  %112 = xor i64 %111, %104
  %113 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 7), align 1, !tbaa !9, !range !17, !noundef !18
  %114 = zext nneg i8 %113 to i64
  %115 = add nuw nsw i64 %114, 2654435769
  %116 = shl i64 %112, 6
  %117 = add i64 %115, %116
  %118 = lshr i64 %112, 2
  %119 = add i64 %117, %118
  %120 = xor i64 %119, %112
  %121 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 8), align 1, !tbaa !9, !range !17, !noundef !18
  %122 = zext nneg i8 %121 to i64
  %123 = add nuw nsw i64 %122, 2654435769
  %124 = shl i64 %120, 6
  %125 = add i64 %123, %124
  %126 = lshr i64 %120, 2
  %127 = add i64 %125, %126
  %128 = xor i64 %127, %120
  %129 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 9), align 1, !tbaa !9, !range !17, !noundef !18
  %130 = zext nneg i8 %129 to i64
  %131 = add nuw nsw i64 %130, 2654435769
  %132 = shl i64 %128, 6
  %133 = add i64 %131, %132
  %134 = lshr i64 %128, 2
  %135 = add i64 %133, %134
  %136 = xor i64 %135, %128
  %137 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 10), align 1, !tbaa !9, !range !17, !noundef !18
  %138 = zext nneg i8 %137 to i64
  %139 = add nuw nsw i64 %138, 2654435769
  %140 = shl i64 %136, 6
  %141 = add i64 %139, %140
  %142 = lshr i64 %136, 2
  %143 = add i64 %141, %142
  %144 = xor i64 %143, %136
  %145 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 11), align 1, !tbaa !9, !range !17, !noundef !18
  %146 = zext nneg i8 %145 to i64
  %147 = add nuw nsw i64 %146, 2654435769
  %148 = shl i64 %144, 6
  %149 = add i64 %147, %148
  %150 = lshr i64 %144, 2
  %151 = add i64 %149, %150
  %152 = xor i64 %151, %144
  %153 = load i8, ptr getelementptr inbounds nuw (i8, ptr @arr_16, i64 12), align 1, !tbaa !9, !range !17, !noundef !18
  %154 = zext nneg i8 %153 to i64
  %155 = add nuw nsw i64 %154, 2654435769
  %156 = shl i64 %152, 6
  %157 = add i64 %155, %156
  %158 = lshr i64 %152, 2
  %159 = add i64 %157, %158
  %160 = xor i64 %159, %152
  store i64 %160, ptr @seed, align 8, !tbaa !12
  ret void
}

; Function Attrs: nofree nounwind sspstrong uwtable
define noundef i32 @main() #2 {
  tail call void @init()
  %1 = load i8, ptr @var_0, align 1, !tbaa !11
  %2 = load i32, ptr @var_1, align 4, !tbaa !14
  %3 = load i32, ptr @var_2, align 4, !tbaa !14
  %4 = load i32, ptr @var_3, align 4, !tbaa !14
  %5 = load i8, ptr @var_4, align 1, !tbaa !11
  %6 = load i8, ptr @var_5, align 1, !tbaa !11
  %7 = load i8, ptr @var_6, align 1, !tbaa !9, !range !17, !noundef !18
  %8 = trunc nuw i8 %7 to i1
  %9 = load i32, ptr @var_7, align 4, !tbaa !14
  %10 = load i8, ptr @var_8, align 1, !tbaa !11
  %11 = load i64, ptr @var_9, align 8, !tbaa !12
  %12 = load i16, ptr @var_10, align 2, !tbaa !15
  %13 = load i64, ptr @var_11, align 8, !tbaa !12
  %14 = load i16, ptr @var_12, align 2, !tbaa !15
  %15 = load i8, ptr @var_13, align 1, !tbaa !11
  tail call void @test(i8 noundef signext %1, i32 noundef %2, i32 noundef %3, i32 noundef %4, i8 noundef zeroext %5, i8 noundef signext %6, i1 noundef zeroext %8, i32 noundef %9, i8 noundef signext %10, i64 noundef %11, i16 noundef zeroext %12, i64 noundef %13, i16 noundef zeroext %14, i8 noundef signext %15, i32 poison, i32 poison)
  tail call void @checksum()
  %16 = load i64, ptr @seed, align 8, !tbaa !12
  %17 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %16)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define void @test(i8 noundef signext %0, i32 noundef %1, i32 noundef %2, i32 noundef %3, i8 noundef zeroext %4, i8 noundef signext %5, i1 noundef zeroext %6, i32 noundef %7, i8 noundef signext %8, i64 noundef %9, i16 noundef zeroext %10, i64 noundef %11, i16 noundef zeroext %12, i8 noundef signext %13, i32 %14, i32 %15) #1 {
  %17 = trunc i32 %3 to i16
  %18 = add i16 %17, -29341
  %19 = icmp slt i16 %18, 13
  br label %.preheader305.lr.ph

.preheader305.lr.ph:                              ; preds = %16
  %var_18.promoted353 = load i16, ptr @var_18, align 2
  %var_17.promoted347 = load i16, ptr @var_17, align 2
  %20 = sext i8 %4 to i32
  %21 = add nsw i32 %20, 116
  %22 = icmp sgt i8 %4, -116
  %23 = shl i32 %7, 16
  %sext294322 = add i32 %23, -892338176
  %24 = ashr exact i32 %sext294322, 16
  %25 = icmp slt i32 %24, 13
  %26 = sext i8 %13 to i32
  %27 = zext i16 %10 to i32
  %28 = and i32 %26, 65535
  %29 = tail call i32 @llvm.umin.i32(i32 %28, i32 %27)
  %.not295 = icmp eq i32 %29, 0
  %30 = zext i8 %4 to i32
  %31 = add nsw i32 %30, -25
  %32 = select i1 %.not295, i32 %31, i32 0
  %33 = icmp ult i32 %32, 13
  %.not299 = icmp eq i8 %5, 0
  %.not300 = icmp ne i8 %13, 0
  %34 = or i1 %6, %.not300
  %35 = trunc i64 %11 to i8
  %36 = add i8 %35, -78
  %37 = icmp ugt i8 %36, 10
  %38 = trunc i16 %12 to i8
  %39 = tail call i64 @llvm.smin.i64(i64 %9, i64 1)
  %40 = trunc i64 %39 to i32
  %41 = trunc i64 %9 to i16
  %42 = icmp ne i8 %13, 1
  %43 = zext i1 %42 to i16
  %44 = tail call i16 @llvm.umax.i16(i16 %41, i16 %43)
  %45 = trunc i16 %44 to i8
  %46 = add i8 %45, 90
  %47 = sext i8 %13 to i32
  %48 = zext i16 %10 to i32
  %49 = mul nsw i32 %47, %48
  %50 = sext i8 %0 to i32
  %51 = tail call i32 @llvm.smin.i32(i32 %49, i32 %50)
  %52 = add nsw i32 %51, 73
  %53 = add i32 %2, 141985364
  %.not297.not = icmp eq i8 %4, 0
  %54 = select i1 %.not297.not, i32 10, i32 11
  %55 = icmp ult i32 %53, %54
  %.not298 = icmp eq i16 %12, 0
  %56 = select i1 %.not298, i16 8395, i16 36
  %57 = sext i8 %5 to i32
  %58 = add nsw i32 %57, 41
  %59 = trunc i64 %9 to i32
  %60 = add i32 %59, 46940
  %61 = zext i32 %1 to i64
  %62 = add nsw i64 %61, -3572409059
  %63 = icmp ult i32 %1, -722558224
  %.not296 = icmp eq i64 %11, -1
  %64 = select i1 %.not296, i32 1, i32 -32244
  %65 = zext i32 %32 to i64
  %66 = sext i16 %18 to i64
  %67 = sub nsw i64 0, %61
  %.not388 = xor i1 %34, true
  %68 = or i1 %37, %.not388
  %brmerge = or i1 %68, %.not299
  %xtraiter = and i64 %67, 7
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  %69 = add i32 %1, 722558231
  %70 = icmp ult i32 %69, 7
  br label %.preheader305

.preheader305:                                    ; preds = %.preheader305.lr.ph
  %indvars.iv395 = phi i64 [ %66, %.preheader305.lr.ph ]
  %var_17.promoted352360 = phi i16 [ %var_17.promoted347, %.preheader305.lr.ph ]
  %var_18.promoted358359 = phi i16 [ %var_18.promoted353, %.preheader305.lr.ph ]
  %71 = getelementptr inbounds i8, ptr @arr_16, i64 %indvars.iv395
  %72 = getelementptr inbounds [742586 x i8], ptr @arr_17, i64 %indvars.iv395
  %73 = getelementptr inbounds [26 x i8], ptr @arr_23, i64 %indvars.iv395
  %74 = getelementptr inbounds [8788 x i8], ptr @arr_28, i64 %indvars.iv395
  br label %.preheader304

.preheader304:                                    ; preds = %.preheader305
  %indvars.iv392 = phi i64 [ 2, %.preheader305 ]
  %var_18.promoted357 = phi i16 [ %var_18.promoted358359, %.preheader305 ]
  %var_17.promoted351 = phi i16 [ %var_17.promoted352360, %.preheader305 ]
  %var_17.promoted316339345 = phi i16 [ %var_17.promoted352360, %.preheader305 ]
  %var_18.promoted319343344 = phi i16 [ %var_18.promoted358359, %.preheader305 ]
  br label %._crit_edge310

._crit_edge310:                                   ; preds = %.preheader304
  br label %._crit_edge327

._crit_edge327:                                   ; preds = %._crit_edge310
  %var_18.promoted354 = phi i16 [ %var_18.promoted357, %._crit_edge310 ]
  %var_17.promoted348 = phi i16 [ %var_17.promoted351, %._crit_edge310 ]
  %var_18.promoted319340 = phi i16 [ %var_18.promoted319343344, %._crit_edge310 ]
  %var_17.promoted316336 = phi i16 [ %var_17.promoted316339345, %._crit_edge310 ]
  br label %.lr.ph334

.lr.ph334:                                        ; preds = %._crit_edge327
  %75 = getelementptr inbounds nuw [676 x i8], ptr %74, i64 %indvars.iv392
  br label %.lr.ph334.split

.lr.ph334.split:                                  ; preds = %.lr.ph334
  store i16 1, ptr @var_19, align 2, !tbaa !15
  store i32 %64, ptr @var_20, align 4, !tbaa !14
  br label %.lr.ph330

.lr.ph330:                                        ; preds = %.lr.ph334.split
  %indvars.iv = phi i64 [ %65, %.lr.ph334.split ]
  %76 = getelementptr inbounds nuw [52 x i8], ptr %75, i64 %indvars.iv
  br i1 %lcmp.mod.not, label %.prol.loopexit, label %.prol.preheader

.prol.preheader:                                  ; preds = %.prol.preheader, %.lr.ph330
  %.0271328.prol = phi i64 [ %78, %.prol.preheader ], [ %62, %.lr.ph330 ]
  %prol.iter = phi i64 [ %prol.iter.next, %.prol.preheader ], [ 0, %.lr.ph330 ]
  %77 = getelementptr inbounds [4 x i8], ptr %76, i64 %.0271328.prol
  store i32 1, ptr %77, align 4, !tbaa !14
  %78 = add nsw i64 %.0271328.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %.prol.loopexit, label %.prol.preheader, !llvm.loop !19

.prol.loopexit:                                   ; preds = %.prol.preheader, %.lr.ph330
  %.0271328.unr = phi i64 [ %62, %.lr.ph330 ], [ %78, %.prol.preheader ]
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.umax.i16(i16, i16) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #6

attributes #0 = { nofree norecurse nosync nounwind sspstrong memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }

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
!10 = !{!"_Bool", !4, i64 0}
!11 = !{!4, !4, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"long long", !4, i64 0}
!14 = !{!3, !3, i64 0}
!15 = !{!16, !16, i64 0}
!16 = !{!"short", !4, i64 0}
!17 = !{i8 0, i8 2}
!18 = !{}
!19 = distinct !{!19, !20}
!20 = !{!"llvm.loop.unroll.disable"}
