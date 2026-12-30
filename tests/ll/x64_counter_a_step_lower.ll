; Loops whose branch compares the counter as it was before its step. The counter may start a step lower (x64, `shifts`): the addresses add the step, `add; cmp; jcc` instead of
; `cmp; lea; jcc` (ms-yacr2 5 % faster). From 0, downwards, by 3, in 32 bits around zero, read after the loop.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@main.b = internal global [64 x i8] zeroinitializer, align 16
@main.w = internal global [64 x i64] zeroinitializer, align 16
@main.v = internal global [64 x i32] zeroinitializer, align 16
@main.h = internal global [64 x i16] zeroinitializer, align 16
@main.x = internal global [16 x i32] zeroinitializer, align 16
@main.c = internal global [64 x i8] zeroinitializer, align 16
@main.m = internal global [16 x [24 x i8]] zeroinitializer, align 16
@.str = private unnamed_addr constant [9 x i8] c"%lu %lu \00", align 1
@.str.1 = private unnamed_addr constant [9 x i8] c"%lu %ld \00", align 1
@.str.2 = private unnamed_addr constant [8 x i8] c"%lu %u \00", align 1
@.str.3 = private unnamed_addr constant [13 x i8] c"%lu %lu %lu\0A\00", align 1

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i64 @bytes(ptr nofree noundef readonly captures(none) %0, i64 noundef %1) local_unnamed_addr #0 {
  br label %3

3:                                                ; preds = %9, %2
  %4 = phi i64 [ 0, %2 ], [ %10, %9 ]
  %5 = phi i64 [ 0, %2 ], [ %14, %9 ]
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 %4
  %7 = load i8, ptr %6, align 1, !tbaa !9
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %9, label %18

9:                                                ; preds = %3
  %10 = add i64 %4, 1
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 %10
  %12 = load i8, ptr %11, align 1, !tbaa !9
  %13 = zext i8 %12 to i64
  %14 = add i64 %5, %13
  %15 = icmp eq i64 %4, %1
  br i1 %15, label %16, label %3, !llvm.loop !10

16:                                               ; preds = %9
  %17 = add i64 %14, 1000
  br label %18

18:                                               ; preds = %3, %16
  %19 = phi i64 [ %17, %16 ], [ %4, %3 ]
  ret i64 %19
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i64 @words(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #0 {
  br label %4

4:                                                ; preds = %4, %3
  %5 = phi i64 [ 0, %3 ], [ %10, %4 ]
  %6 = phi i64 [ %1, %3 ], [ %12, %4 ]
  %7 = mul i64 %5, 3
  %8 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %6
  %9 = load i64, ptr %8, align 8, !tbaa !12
  %10 = add i64 %9, %7
  %11 = icmp ugt i64 %6, %2
  %12 = add i64 %6, 1
  br i1 %11, label %13, label %4, !llvm.loop !14

13:                                               ; preds = %4
  ret i64 %10
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i64 @down(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #0 {
  br label %4

4:                                                ; preds = %4, %3
  %5 = phi i64 [ %1, %3 ], [ %16, %4 ]
  %6 = phi i64 [ 0, %3 ], [ %15, %4 ]
  %7 = mul nsw i64 %6, 3
  %8 = getelementptr inbounds [4 x i8], ptr %0, i64 %5
  %9 = load i32, ptr %8, align 4, !tbaa !15
  %10 = sext i32 %9 to i64
  %11 = add nsw i64 %7, %10
  %12 = getelementptr i8, ptr %8, i64 8
  %13 = load i32, ptr %12, align 4, !tbaa !15
  %14 = sext i32 %13 to i64
  %15 = sub i64 %11, %14
  %16 = add nsw i64 %5, -1
  %17 = icmp sgt i64 %5, %2
  br i1 %17, label %4, label %18, !llvm.loop !16

18:                                               ; preds = %4
  ret i64 %15
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i64 @three(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #0 {
  br label %4

4:                                                ; preds = %4, %3
  %5 = phi i64 [ %1, %3 ], [ %16, %4 ]
  %6 = phi i64 [ 0, %3 ], [ %15, %4 ]
  %7 = mul i64 %6, 3
  %8 = getelementptr inbounds nuw [2 x i8], ptr %0, i64 %5
  %9 = load i16, ptr %8, align 2, !tbaa !18
  %10 = sext i16 %9 to i64
  %11 = add i64 %7, %10
  %12 = getelementptr i8, ptr %8, i64 2
  %13 = load i16, ptr %12, align 2, !tbaa !18
  %14 = sext i16 %13 to i64
  %15 = xor i64 %11, %14
  %16 = add i64 %5, 3
  %17 = icmp ult i64 %5, %2
  br i1 %17, label %4, label %18, !llvm.loop !20

18:                                               ; preds = %4
  ret i64 %15
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i32 @narrow(ptr nofree noundef readonly captures(none) %0, i32 noundef %1, i32 noundef %2) local_unnamed_addr #0 {
  br label %4

4:                                                ; preds = %4, %3
  %5 = phi i32 [ %1, %3 ], [ %13, %4 ]
  %6 = phi i32 [ 0, %3 ], [ %12, %4 ]
  %7 = mul i32 %6, 3
  %8 = and i32 %5, 15
  %9 = zext nneg i32 %8 to i64
  %10 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %9
  %11 = load i32, ptr %10, align 4, !tbaa !15
  %12 = add i32 %7, %11
  %13 = add i32 %5, 1
  %14 = icmp eq i32 %5, %2
  br i1 %14, label %15, label %4, !llvm.loop !21

15:                                               ; preds = %4
  ret i32 %12
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable
define dso_local i64 @after(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, i64 noundef %2, ptr nofree noundef writeonly captures(none) %3) local_unnamed_addr #2 {
  %5 = tail call i64 @llvm.umax.i64(i64 %2, i64 %1)
  %6 = add i64 %5, 1
  br label %7

7:                                                ; preds = %12, %4
  %8 = phi i64 [ %1, %4 ], [ %13, %12 ]
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 %8
  %10 = load i8, ptr %9, align 1, !tbaa !9
  %11 = icmp eq i8 %10, 7
  br i1 %11, label %15, label %12

12:                                               ; preds = %7
  %13 = add i64 %8, 1
  %14 = icmp eq i64 %8, %5
  br i1 %14, label %15, label %7, !llvm.loop !22

15:                                               ; preds = %7, %12
  %16 = phi i64 [ %8, %7 ], [ %5, %12 ]
  %17 = phi i64 [ %8, %7 ], [ %6, %12 ]
  store i64 %16, ptr %3, align 8, !tbaa !12
  ret i64 %17
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable
define dso_local i64 @column(ptr nofree noundef readonly captures(none) %0, i64 noundef %1, i64 noundef %2, i64 noundef %3) local_unnamed_addr #0 {
  %5 = getelementptr i8, ptr %0, i64 %3
  %6 = tail call i64 @llvm.umax.i64(i64 %2, i64 %1)
  br label %7

7:                                                ; preds = %13, %4
  %8 = phi i64 [ %1, %4 ], [ %16, %13 ]
  %9 = phi i64 [ 0, %4 ], [ %15, %13 ]
  %10 = getelementptr [24 x i8], ptr %5, i64 %8
  %11 = load i8, ptr %10, align 1, !tbaa !9
  %12 = icmp eq i8 %11, 9
  br i1 %12, label %18, label %13

13:                                               ; preds = %7
  %14 = zext i8 %11 to i64
  %15 = add i64 %9, %14
  %16 = add i64 %8, 1
  %17 = icmp eq i64 %8, %6
  br i1 %17, label %18, label %7, !llvm.loop !23

18:                                               ; preds = %13, %7
  %19 = phi i64 [ %8, %7 ], [ %15, %13 ]
  ret i64 %19
}

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #3 {
  %1 = alloca i64, align 8
  br label %2

2:                                                ; preds = %0, %2
  %3 = phi i64 [ 0, %0 ], [ %18, %2 ]
  %4 = mul nuw nsw i64 %3, 77
  %5 = add nuw nsw i64 %4, 3
  %6 = getelementptr inbounds nuw [8 x i8], ptr @main.w, i64 %3
  store i64 %5, ptr %6, align 8, !tbaa !12
  %7 = mul nuw nsw i64 %3, %3
  %8 = trunc nuw i64 %7 to i32
  %9 = add nsw i32 %8, -50
  %10 = getelementptr inbounds nuw [4 x i8], ptr @main.v, i64 %3
  store i32 %9, ptr %10, align 4, !tbaa !15
  %11 = trunc i64 %3 to i16
  %12 = mul nuw i16 %11, 991
  %13 = getelementptr inbounds nuw [2 x i8], ptr @main.h, i64 %3
  store i16 %12, ptr %13, align 2, !tbaa !18
  %14 = trunc nuw nsw i64 %3 to i32
  %15 = urem i32 %14, 11
  %16 = trunc nuw nsw i32 %15 to i8
  %17 = getelementptr inbounds nuw i8, ptr @main.c, i64 %3
  store i8 %16, ptr %17, align 1, !tbaa !9
  %18 = add nuw nsw i64 %3, 1
  %19 = icmp eq i64 %18, 64
  br i1 %19, label %21, label %2, !llvm.loop !24

20:                                               ; preds = %21
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #6
  store i8 1, ptr getelementptr inbounds nuw (i8, ptr @main.b, i64 40), align 8, !tbaa !9
  br label %32

21:                                               ; preds = %2, %21
  %22 = phi i64 [ %26, %21 ], [ 0, %2 ]
  %23 = getelementptr inbounds nuw [4 x i8], ptr @main.x, i64 %22
  %24 = trunc i64 %22 to i32
  %25 = mul i32 %24, 5
  store i32 %25, ptr %23, align 4, !tbaa !15
  %26 = add nuw nsw i64 %22, 1
  %27 = getelementptr inbounds nuw [24 x i8], ptr @main.m, i64 %22
  %28 = getelementptr inbounds nuw i8, ptr %27, i64 3
  %29 = trunc nuw nsw i64 %26 to i8
  store i8 %29, ptr %28, align 1, !tbaa !9
  %30 = icmp eq i64 %26, 16
  br i1 %30, label %20, label %21, !llvm.loop !25

31:                                               ; preds = %32
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #6
  ret i32 0

32:                                               ; preds = %20, %32
  %33 = phi i64 [ 0, %20 ], [ %50, %32 ]
  %34 = tail call i64 @bytes(ptr noundef nonnull @main.b, i64 noundef %33)
  %35 = tail call i64 @words(ptr noundef nonnull @main.w, i64 noundef 0, i64 noundef %33)
  %36 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %34, i64 noundef %35)
  %37 = tail call i64 @words(ptr noundef nonnull @main.w, i64 noundef 5, i64 noundef %33)
  %38 = add nuw nsw i64 %33, 3
  %39 = tail call i64 @down(ptr noundef nonnull @main.v, i64 noundef %38, i64 noundef 0)
  %40 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %37, i64 noundef %39)
  %41 = tail call i64 @three(ptr noundef nonnull @main.h, i64 noundef 0, i64 noundef %33)
  %42 = trunc nuw nsw i64 %33 to i32
  %43 = tail call i32 @narrow(ptr noundef nonnull @main.x, i32 noundef -6, i32 noundef %42)
  %44 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i64 noundef %41, i32 noundef %43)
  %45 = call i64 @after(ptr noundef nonnull @main.c, i64 noundef 0, i64 noundef %33, ptr noundef nonnull %1)
  %46 = load i64, ptr %1, align 8, !tbaa !12
  %47 = and i64 %33, 15
  %48 = tail call i64 @column(ptr noundef nonnull @main.m, i64 noundef 0, i64 noundef %47, i64 noundef 3)
  %49 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i64 noundef %45, i64 noundef %46, i64 noundef %48)
  %50 = add nuw nsw i64 %33, 7
  %51 = icmp samesign ult i64 %33, 43
  br i1 %51, label %32, label %31, !llvm.loop !26
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #5

attributes #0 = { nofree noinline norecurse nosync nounwind sspstrong memory(argmem: read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree noinline norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!7, !7, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.unroll.disable"}
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !7, i64 0}
!14 = distinct !{!14, !11}
!15 = !{!6, !6, i64 0}
!16 = distinct !{!16, !17, !11}
!17 = !{!"llvm.loop.mustprogress"}
!18 = !{!19, !19, i64 0}
!19 = !{!"short", !7, i64 0}
!20 = distinct !{!20, !17, !11}
!21 = distinct !{!21, !17, !11}
!22 = distinct !{!22, !17, !11}
!23 = distinct !{!23, !17, !11}
!24 = distinct !{!24, !17, !11}
!25 = distinct !{!25, !17, !11}
!26 = distinct !{!26, !17, !11}
