; A decoder: every turn tests limits and has a small copy loop inside. The outer loop had room for the limits, but the header of the inner one chose without knowing it:
; three limits left their register there and came back at the end of each turn (LZ4_decompress_safe: 24 % of its loads). Wanted: no reload on the usual path.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

; Function Attrs: nounwind sspstrong uwtable
define dso_local i64 @dec(ptr noalias nofree noundef writeonly captures(address) %0, ptr noalias nofree noundef readonly captures(address) %1, ptr nofree noundef readnone captures(address) %2, ptr nofree noundef readnone captures(address) %3, ptr nofree noundef readnone captures(address) %4, ptr nofree noundef readnone captures(address) %5, ptr nofree noundef readnone captures(address) %6, ptr nofree noundef readnone captures(address) %7, ptr nofree noundef readnone captures(address) %8, ptr nofree noundef writeonly captures(none) %9, ptr nofree noundef writeonly captures(none) %10, ptr nofree noundef writeonly captures(none) %11) local_unnamed_addr #0 {
  %13 = getelementptr inbounds nuw i8, ptr %1, i64 1
  %14 = icmp ugt ptr %13, %2
  br i1 %14, label %15, label %17

15:                                               ; preds = %63, %12
  %16 = phi i64 [ 0, %12 ], [ %65, %63 ]
  store i64 %16, ptr %9, align 8, !tbaa !9
  br label %68

17:                                               ; preds = %12, %63
  %18 = phi ptr [ %66, %63 ], [ %13, %12 ]
  %19 = phi ptr [ %37, %63 ], [ %0, %12 ]
  %20 = phi i64 [ %65, %63 ], [ 0, %12 ]
  %21 = phi ptr [ %48, %63 ], [ %1, %12 ]
  %22 = load i8, ptr %21, align 1, !tbaa !11
  %23 = zext i8 %22 to i64
  %24 = lshr i64 %23, 4
  %25 = icmp eq i64 %24, 9
  br i1 %25, label %26, label %34

26:                                               ; preds = %17
  %27 = icmp ugt ptr %18, %3
  br i1 %27, label %28, label %29

28:                                               ; preds = %26
  store i64 %20, ptr %10, align 8, !tbaa !9
  br label %68

29:                                               ; preds = %26
  %30 = getelementptr inbounds nuw i8, ptr %21, i64 2
  %31 = load i8, ptr %18, align 1, !tbaa !11
  %32 = zext i8 %31 to i64
  %33 = add nuw nsw i64 %32, 9
  br label %34

34:                                               ; preds = %29, %17
  %35 = phi ptr [ %30, %29 ], [ %18, %17 ]
  %36 = phi i64 [ %33, %29 ], [ %24, %17 ]
  %37 = getelementptr inbounds nuw i8, ptr %19, i64 %36
  %38 = icmp ugt ptr %37, %6
  br i1 %38, label %39, label %40

39:                                               ; preds = %34
  store i64 %20, ptr %11, align 8, !tbaa !9
  br label %68

40:                                               ; preds = %34, %40
  %41 = phi ptr [ %44, %40 ], [ %19, %34 ]
  %42 = phi ptr [ %45, %40 ], [ %35, %34 ]
  %43 = load i128, ptr %42, align 16, !tbaa !12
  store i128 %43, ptr %41, align 16, !tbaa !12
  %44 = getelementptr inbounds nuw i8, ptr %41, i64 16
  %45 = getelementptr inbounds nuw i8, ptr %42, i64 16
  tail call void asm sideeffect "", "~{dirflag},~{fpsr},~{flags}"() #1, !srcloc !14
  %46 = icmp ult ptr %44, %37
  br i1 %46, label %40, label %47, !llvm.loop !15

47:                                               ; preds = %40
  %48 = getelementptr inbounds nuw i8, ptr %35, i64 %36
  %49 = icmp ugt ptr %48, %4
  %50 = icmp ugt ptr %37, %7
  %51 = or i1 %49, %50
  br i1 %51, label %68, label %52

52:                                               ; preds = %47
  %53 = and i64 %23, 15
  %54 = icmp eq i64 %53, 3
  br i1 %54, label %55, label %63

55:                                               ; preds = %52
  %56 = icmp ugt ptr %48, %5
  %57 = icmp ugt ptr %37, %8
  %58 = or i1 %56, %57
  br i1 %58, label %68, label %59

59:                                               ; preds = %55
  %60 = load i8, ptr %48, align 1, !tbaa !11
  %61 = zext i8 %60 to i64
  %62 = add i64 %20, %61
  br label %63

63:                                               ; preds = %52, %59
  %64 = phi i64 [ %62, %59 ], [ %20, %52 ]
  %65 = add i64 %64, %23
  %66 = getelementptr inbounds nuw i8, ptr %48, i64 1
  %67 = icmp ugt ptr %66, %2
  br i1 %67, label %15, label %17, !llvm.loop !18

68:                                               ; preds = %47, %55, %15, %28, %39
  %69 = phi i64 [ 2, %28 ], [ 1, %15 ], [ 3, %39 ], [ %20, %47 ], [ 4, %55 ]
  ret i64 %69
}

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind }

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
!9 = !{!10, !10, i64 0}
!10 = !{!"long", !7, i64 0}
!11 = !{!7, !7, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"__int128", !7, i64 0}
!14 = !{i64 620}
!15 = distinct !{!15, !16, !17}
!16 = !{!"llvm.loop.mustprogress"}
!17 = !{!"llvm.loop.unroll.disable"}
!18 = distinct !{!18, !17}
