; ModuleID = 'mix-O2.bc'
source_filename = "mix.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }
%struct.S = type { i8, [3 x i64], %struct.anon }
%struct.anon = type { i16, double }

@s = dso_local global { i8, [7 x i8], [3 x i64], { i16, [6 x i8], double } } { i8 1, [7 x i8] zeroinitializer, [3 x i64] [i64 2, i64 3, i64 0], { i16, [6 x i8], double } { i16 4, [6 x i8] zeroinitializer, double 5.500000e+00 } }, align 8
@.str = private unnamed_addr constant [2 x i8] c"a\00", align 1
@.str.1 = private unnamed_addr constant [3 x i8] c"bc\00", align 1
@.str.2 = private unnamed_addr constant [4 x i8] c"def\00", align 1
@names = dso_local local_unnamed_addr constant [3 x ptr] [ptr @.str, ptr @.str.1, ptr @.str.2], align 16
@p = dso_local local_unnamed_addr global ptr getelementptr inbounds nuw (i8, ptr @s, i64 24), align 8
@fp = dso_local local_unnamed_addr global ptr null, align 8
@tl = dso_local thread_local local_unnamed_addr global i32 0, align 4
@go.l = internal unnamed_addr constant [2 x ptr] [ptr blockaddress(@go, %6), ptr blockaddress(@go, %5)], align 16
@common_ = dso_local local_unnamed_addr global [4 x i32] zeroinitializer, align 16
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @init, ptr null }]

@al2 = dso_local alias i32 (i32), ptr @al

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local range(i32 -2147483647, -2147483648) i32 @al(i32 noundef %0) #0 {
  %2 = add nsw i32 %0, 1
  ret i32 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal void @init() #1 {
  %1 = tail call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tl)
  store i32 3, ptr %1, align 4, !tbaa !9
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare nonnull ptr @llvm.threadlocal.address.p0(ptr nonnull) #2

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local noundef <4 x i32> @vec(<4 x i32> noundef %0, <4 x i32> noundef %1) local_unnamed_addr #3 {
  %3 = mul <4 x i32> %1, %0
  %4 = shufflevector <4 x i32> %3, <4 x i32> %0, <4 x i32> <i32 0, i32 5, i32 2, i32 7>
  %5 = add <4 x i32> %4, <i32 1, i32 2, i32 3, i32 4>
  ret <4 x i32> %5
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local range(i32 -2147483647, -2147483648) i32 @sw(i64 noundef %0) local_unnamed_addr #0 {
  switch i64 %0, label %4 [
    i64 1, label %7
    i64 -7, label %2
    i64 1000000000000, label %3
  ]

2:                                                ; preds = %1
  br label %7

3:                                                ; preds = %1
  br label %7

4:                                                ; preds = %1
  %5 = trunc i64 %0 to i32
  %6 = add nsw i32 %5, 1
  br label %7

7:                                                ; preds = %1, %4, %3, %2
  %8 = phi i32 [ %6, %4 ], [ 7, %3 ], [ 6, %2 ], [ 5, %1 ]
  ret i32 %8
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong uwtable
define dso_local i32 @va(i32 noundef %0, ...) local_unnamed_addr #4 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #14
  call void @llvm.va_start.p0(ptr nonnull %2)
  %3 = icmp eq i32 %0, 0
  br i1 %3, label %65, label %4

4:                                                ; preds = %1
  %5 = load i32, ptr %2, align 16
  %6 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %8 = load ptr, ptr %7, align 16
  %9 = load ptr, ptr %6, align 8
  %10 = and i32 %0, 1
  %11 = icmp eq i32 %0, 1
  br i1 %11, label %49, label %12

12:                                               ; preds = %4
  %13 = and i32 %0, -2
  br label %14

14:                                               ; preds = %39, %12
  %15 = phi ptr [ %9, %12 ], [ %40, %39 ]
  %16 = phi i32 [ 0, %12 ], [ %44, %39 ]
  %17 = phi i32 [ %5, %12 ], [ %41, %39 ]
  %18 = phi i32 [ 0, %12 ], [ %45, %39 ]
  %19 = icmp ult i32 %17, 41
  br i1 %19, label %20, label %24

20:                                               ; preds = %14
  %21 = zext nneg i32 %17 to i64
  %22 = getelementptr i8, ptr %8, i64 %21
  %23 = add nuw nsw i32 %17, 8
  store i32 %23, ptr %2, align 16
  br label %26

24:                                               ; preds = %14
  %25 = getelementptr i8, ptr %15, i64 8
  store ptr %25, ptr %6, align 8
  br label %26

26:                                               ; preds = %24, %20
  %27 = phi ptr [ %15, %20 ], [ %25, %24 ]
  %28 = phi i32 [ %23, %20 ], [ %17, %24 ]
  %29 = phi ptr [ %22, %20 ], [ %15, %24 ]
  %30 = load i32, ptr %29, align 4, !tbaa !9
  %31 = add nsw i32 %30, %16
  %32 = icmp ult i32 %28, 41
  br i1 %32, label %35, label %33

33:                                               ; preds = %26
  %34 = getelementptr i8, ptr %27, i64 8
  store ptr %34, ptr %6, align 8
  br label %39

35:                                               ; preds = %26
  %36 = zext nneg i32 %28 to i64
  %37 = getelementptr i8, ptr %8, i64 %36
  %38 = add nuw nsw i32 %28, 8
  store i32 %38, ptr %2, align 16
  br label %39

39:                                               ; preds = %35, %33
  %40 = phi ptr [ %27, %35 ], [ %34, %33 ]
  %41 = phi i32 [ %38, %35 ], [ %28, %33 ]
  %42 = phi ptr [ %37, %35 ], [ %27, %33 ]
  %43 = load i32, ptr %42, align 4, !tbaa !9
  %44 = add nsw i32 %43, %31
  %45 = add i32 %18, 2
  %46 = icmp eq i32 %45, %13
  br i1 %46, label %47, label %14, !llvm.loop !10

47:                                               ; preds = %39
  %48 = icmp eq i32 %10, 0
  br i1 %48, label %65, label %49

49:                                               ; preds = %47, %4
  %50 = phi ptr [ %9, %4 ], [ %40, %47 ]
  %51 = phi i32 [ 0, %4 ], [ %44, %47 ]
  %52 = phi i32 [ %5, %4 ], [ %41, %47 ]
  %53 = trunc i32 %0 to i1
  call void @llvm.assume(i1 %53)
  %54 = icmp ult i32 %52, 41
  br i1 %54, label %57, label %55

55:                                               ; preds = %49
  %56 = getelementptr i8, ptr %50, i64 8
  store ptr %56, ptr %6, align 8
  br label %61

57:                                               ; preds = %49
  %58 = zext nneg i32 %52 to i64
  %59 = getelementptr i8, ptr %8, i64 %58
  %60 = add nuw nsw i32 %52, 8
  store i32 %60, ptr %2, align 16
  br label %61

61:                                               ; preds = %57, %55
  %62 = phi ptr [ %59, %57 ], [ %50, %55 ]
  %63 = load i32, ptr %62, align 4, !tbaa !9
  %64 = add nsw i32 %63, %51
  br label %65

65:                                               ; preds = %61, %47, %1
  %66 = phi i32 [ 0, %1 ], [ %44, %47 ], [ %64, %61 ]
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #14
  ret i32 %66
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #5

; Function Attrs: mustprogress norecurse nounwind sspstrong willreturn uwtable
define dso_local i32 @at(ptr nofree noundef captures(none) %0, ptr nofree noundef captures(none) %1) local_unnamed_addr #7 {
  %3 = atomicrmw add ptr %0, i32 2 seq_cst, align 4
  %4 = load i32, ptr %1, align 4
  %5 = cmpxchg ptr %0, i32 %4, i32 7 seq_cst seq_cst, align 4
  %6 = extractvalue { i32, i1 } %5, 1
  br i1 %6, label %9, label %7

7:                                                ; preds = %2
  %8 = extractvalue { i32, i1 } %5, 0
  store i32 %8, ptr %1, align 4
  br label %9

9:                                                ; preds = %7, %2
  %10 = zext i1 %6 to i32
  %11 = load atomic i32, ptr %0 seq_cst, align 4
  %12 = add nsw i32 %11, %10
  ret i32 %12
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local range(i32 1, 3) i32 @go(i32 noundef %0) local_unnamed_addr #0 {
  %2 = sext i32 %0 to i64
  %3 = getelementptr inbounds [8 x i8], ptr @go.l, i64 %2
  %4 = load ptr, ptr %3, align 8, !tbaa !12
  indirectbr ptr %4, [label %6, label %5]

5:                                                ; preds = %1
  br label %6

6:                                                ; preds = %1, %5
  %7 = phi i32 [ 2, %5 ], [ 1, %1 ]
  ret i32 %7
}

; Function Attrs: nounwind sspstrong uwtable
define dso_local i32 @as(i32 noundef %0) local_unnamed_addr #8 {
  %2 = tail call i32 asm sideeffect "bswap $0", "=r,0,~{cc},~{dirflag},~{fpsr},~{flags}"(i32 %0) #14, !srcloc !14
  ret i32 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable
define dso_local void @by(ptr dead_on_unwind noalias nofree writable writeonly sret(%struct.S) align 8 captures(none) initializes((0, 48)) %0, ptr nofree noundef byval(%struct.S) align 8 captures(none) %1, i32 noundef %2) local_unnamed_addr #9 {
  %4 = sext i32 %2 to i64
  call void @llvm.memset.p0.i64(ptr nonnull align 8 %1, i8 0, i64 %4, i1 false)
  %5 = sitofp i32 %2 to double
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 40
  %7 = load double, ptr %6, align 8, !tbaa !15
  %8 = fadd double %7, %5
  store double %8, ptr %6, align 8, !tbaa !15
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(48) %0, ptr noundef nonnull align 8 dereferenceable(48) %1, i64 48, i1 false), !tbaa.struct !20
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #10

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #5

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(errnomem: write) uwtable
define dso_local double @fl(double noundef %0, float noundef %1) local_unnamed_addr #11 {
  %3 = fpext float %1 to double
  %4 = fcmp ogt double %0, %3
  br i1 %4, label %5, label %7

5:                                                ; preds = %2
  %6 = tail call double @sqrt(double noundef %0) #14
  br label %12

7:                                                ; preds = %2
  %8 = fptosi double %0 to i32
  %9 = sitofp i32 %8 to double
  %10 = fdiv double %0, %3
  %11 = fsub double %9, %10
  br label %12

12:                                               ; preds = %7, %5
  %13 = phi double [ %6, %5 ], [ %11, %7 ]
  ret double %13
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @sqrt(double noundef) local_unnamed_addr #12

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local range(i128 -170141183460469231731687303715884105728, 170141183460469225828729200128827588608) i128 @wide(i128 noundef %0, i8 noundef zeroext %1) local_unnamed_addr #0 {
  %3 = zext i8 %1 to i128
  %4 = mul nsw i128 %0, %3
  %5 = add nsw i128 %4, -5902958103587056517120
  ret i128 %5
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #13

attributes #0 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(write, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable "min-legal-vector-width"="128" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #6 = { nocallback nofree nosync nounwind willreturn }
attributes #7 = { mustprogress norecurse nounwind sspstrong willreturn uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #11 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(errnomem: write) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #12 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #14 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.7"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!6, !6, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = !{!13, !13, i64 0}
!13 = !{!"any pointer", !7, i64 0}
!14 = !{i64 1144}
!15 = !{!16, !19, i64 40}
!16 = !{!"S", !7, i64 0, !7, i64 8, !17, i64 32}
!17 = !{!"", !18, i64 0, !19, i64 8}
!18 = !{!"short", !7, i64 0}
!19 = !{!"double", !7, i64 0}
!20 = !{i64 0, i64 1, !21, i64 8, i64 24, !21, i64 32, i64 2, !22, i64 40, i64 8, !23}
!21 = !{!7, !7, i64 0}
!22 = !{!18, !18, i64 0}
!23 = !{!19, !19, i64 0}
