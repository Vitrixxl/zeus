; Structures made by a call, field by field, then copied or passed by value: 16 bytes are loaded as two halves, the payload of an enum from the next field on
; (x64, `mem.rs::just_written`). A 16-byte load over two stores still on their way waits for both: ms-bh 26 % slower, ms-08-main 23 %, quickjs 5 to 7 %, rs-markdown 6 %.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.P4 = type { [4 x i64] }
%struct.P2 = type { [2 x i64] }
%struct.P6 = type { [6 x i64] }

@.str = private unnamed_addr constant [5 x i8] c"%lx\0A\00", align 1

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: write) uwtable
define dso_local void @mk4(ptr dead_on_unwind noalias nofree writable writeonly sret(%struct.P4) align 8 captures(none) initializes((0, 32)) %0, i64 noundef %1) local_unnamed_addr #0 {
  store i64 %1, ptr %0, align 8, !tbaa !9
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %4 = mul i64 %1, 3
  store i64 %4, ptr %3, align 8, !tbaa !9
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %6 = xor i64 %1, -1
  store i64 %6, ptr %5, align 8, !tbaa !9
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %8 = shl i64 %1, 40
  store i64 %8, ptr %7, align 8, !tbaa !9
  ret void
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: write) uwtable
define dso_local void @mk2(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %0, i64 noundef %1) local_unnamed_addr #0 {
  %3 = xor i64 %1, 5
  store i64 %3, ptr %0, align 8, !tbaa !9
  %4 = mul i64 %1, 7
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i64 %4, ptr %5, align 8, !tbaa !9
  ret void
}

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: write) uwtable
define dso_local void @mk6(ptr nofree noundef writeonly captures(none) %0, i64 noundef %1) local_unnamed_addr #1 {
  br label %4

3:                                                ; preds = %4
  ret void

4:                                                ; preds = %2, %4
  %5 = phi i64 [ 0, %2 ], [ %9, %4 ]
  %6 = add i64 %1, %5
  %7 = mul i64 %6, 72623859790382856
  %8 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %5
  store i64 %7, ptr %8, align 8, !tbaa !9
  %9 = add nuw nsw i64 %5, 1
  %10 = icmp eq i64 %9, 6
  br i1 %10, label %3, label %4, !llvm.loop !11
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: read) uwtable
define dso_local i64 @by4(i64 noundef %0, ptr nofree noundef readonly byval(%struct.P4) align 8 captures(none) %1) local_unnamed_addr #3 {
  %3 = load i64, ptr %1, align 8, !tbaa !9
  %4 = shl i64 %3, 1
  %5 = add i64 %4, %0
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %7 = load i64, ptr %6, align 8, !tbaa !9
  %8 = mul i64 %7, 3
  %9 = add i64 %5, %8
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %11 = load i64, ptr %10, align 8, !tbaa !9
  %12 = mul i64 %11, 5
  %13 = add i64 %9, %12
  %14 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %15 = load i64, ptr %14, align 8, !tbaa !9
  %16 = mul i64 %15, 7
  %17 = add i64 %13, %16
  ret i64 %17
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(none) uwtable
define dso_local i64 @twice(i64 noundef %0) local_unnamed_addr #4 {
  %2 = alloca %struct.P4, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  call void @mk4(ptr dead_on_unwind nonnull writable sret(%struct.P4) align 8 %2, i64 noundef %0)
  %3 = tail call i64 @by4(i64 noundef 1, ptr noundef nonnull byval(%struct.P4) align 8 %2)
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %5 = load i64, ptr %4, align 8, !tbaa !9
  %6 = add i64 %5, %3
  store i64 %6, ptr %4, align 8, !tbaa !9
  %7 = tail call i64 @by4(i64 noundef %3, ptr noundef nonnull byval(%struct.P4) align 8 %2)
  %8 = xor i64 %7, %3
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  ret i64 %8
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable
define dso_local void @pair(ptr nofree noundef writeonly captures(none) initializes((0, 16)) %0, i64 noundef %1) local_unnamed_addr #5 {
  %3 = alloca %struct.P2, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @mk2(ptr noundef nonnull %3, i64 noundef %1)
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %0, ptr noundef nonnull align 8 dereferenceable(16) %3, i64 16, i1 false), !tbaa.struct !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nofree noinline norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable
define dso_local range(i32 0, 2) i32 @payload(ptr nofree noundef writeonly captures(none) %0, i64 noundef %1) local_unnamed_addr #6 {
  %3 = alloca %struct.P6, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @mk6(ptr noundef nonnull %3, i64 noundef %1)
  %4 = load i8, ptr %3, align 8, !tbaa !15
  %5 = icmp eq i8 %4, 0
  br i1 %5, label %8, label %6

6:                                                ; preds = %2
  %7 = getelementptr inbounds nuw i8, ptr %3, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(45) %0, ptr noundef nonnull align 1 dereferenceable(45) %7, i64 45, i1 false)
  br label %8

8:                                                ; preds = %2, %6
  %9 = phi i32 [ 1, %6 ], [ 0, %2 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  ret i32 %9
}

; Function Attrs: nofree noinline nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #7 {
  %1 = alloca %struct.P2, align 8
  %2 = alloca [48 x i8], align 16
  %3 = getelementptr inbounds nuw i8, ptr %1, i64 8
  br label %6

4:                                                ; preds = %21
  %5 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %31)
  ret i32 0

6:                                                ; preds = %0, %21
  %7 = phi i64 [ 1, %0 ], [ %22, %21 ]
  %8 = phi i64 [ 0, %0 ], [ %31, %21 ]
  %9 = mul i64 %8, 31
  %10 = tail call i64 @twice(i64 noundef %7)
  %11 = add i64 %10, %9
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #10
  call void @pair(ptr noundef nonnull %1, i64 noundef %7)
  %12 = mul i64 %11, 31
  %13 = load i64, ptr %1, align 8, !tbaa !9
  %14 = mul i64 %13, 3
  %15 = add i64 %14, %12
  %16 = load i64, ptr %3, align 8, !tbaa !9
  %17 = add i64 %15, %16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(48) %2, i8 0, i64 48, i1 false)
  %18 = call i32 @payload(ptr noundef nonnull %2, i64 noundef %7)
  %19 = zext nneg i32 %18 to i64
  %20 = add i64 %17, %19
  br label %24

21:                                               ; preds = %24
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #10
  %22 = add nuw nsw i64 %7, 1
  %23 = icmp eq i64 %22, 300
  br i1 %23, label %4, label %6, !llvm.loop !16

24:                                               ; preds = %6, %24
  %25 = phi i64 [ 0, %6 ], [ %32, %24 ]
  %26 = phi i64 [ %20, %6 ], [ %31, %24 ]
  %27 = mul i64 %26, 131
  %28 = getelementptr inbounds nuw i8, ptr %2, i64 %25
  %29 = load i8, ptr %28, align 1, !tbaa !15
  %30 = zext i8 %29 to i64
  %31 = add i64 %27, %30
  %32 = add nuw nsw i64 %25, 1
  %33 = icmp eq i64 %32, 48
  br i1 %33, label %21, label %24, !llvm.loop !17
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #8

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #9

attributes #0 = { mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: write) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree noinline norecurse nosync nounwind sspstrong memory(argmem: write) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nofree noinline norecurse nosync nounwind sspstrong willreturn memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree noinline norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree noinline nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #9 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nounwind }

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
!11 = distinct !{!11, !12, !13}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!"llvm.loop.unroll.disable"}
!14 = !{i64 0, i64 16, !15}
!15 = !{!7, !7, i64 0}
!16 = distinct !{!16, !12, !13}
!17 = distinct !{!17, !12, !13}
