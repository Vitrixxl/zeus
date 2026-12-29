; opt (linear): eight steps of a checksum are one read in a table. The check values of CRC-16/ARC, CRC-32 and CRC-16/XMODEM for "123456789".
; Prints bb3d cbf43926 31c3. Random ones: crates/opt/tests/linearfuzz.py.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@.str = private unnamed_addr constant [16 x i8] c"%04x %08x %04x\0A\00", align 1
define dso_local zeroext i16 @crc16(i8 noundef zeroext %0, i16 noundef zeroext %1) #0 {
  br label %3
3:                                                ; preds = %5, %2
  %.010 = phi i16 [ %1, %2 ], [ %.1, %5 ]
  %.09 = phi i32 [ 0, %2 ], [ %12, %5 ]
  %.0 = phi i8 [ %0, %2 ], [ %9, %5 ]
  %4 = icmp samesign ult i32 %.09, 8
  br i1 %4, label %5, label %13
5:                                                ; preds = %3
  %6 = and i8 %.0, 1
  %7 = and i16 %.010, 1
  %8 = zext nneg i8 %6 to i16
  %9 = lshr i8 %.0, 1
  %10 = lshr i16 %.010, 1
  %.not = icmp eq i16 %7, %8
  %11 = xor i16 %10, -24575
  %.1 = select i1 %.not, i16 %10, i16 %11
  %12 = add nuw nsw i32 %.09, 1
  br label %3, !llvm.loop !9
13:                                               ; preds = %3
  ret i16 %.010
}
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1
define dso_local i32 @crc32(i32 noundef %0, i8 noundef zeroext %1) #0 {
  %3 = zext i8 %1 to i32
  %4 = xor i32 %0, %3
  br label %5
5:                                                ; preds = %7, %2
  %.07 = phi i32 [ %4, %2 ], [ %12, %7 ]
  %.0 = phi i32 [ 0, %2 ], [ %13, %7 ]
  %6 = icmp samesign ult i32 %.0, 8
  br i1 %6, label %7, label %14
7:                                                ; preds = %5
  %8 = lshr i32 %.07, 1
  %9 = and i32 %.07, 1
  %10 = icmp eq i32 %9, 0
  %11 = select i1 %10, i32 0, i32 -306674912
  %12 = xor i32 %8, %11
  %13 = add nuw nsw i32 %.0, 1
  br label %5, !llvm.loop !12
14:                                               ; preds = %5
  ret i32 %.07
}
define dso_local zeroext i16 @xmodem(i16 noundef zeroext %0, i8 noundef zeroext %1) #0 {
  %3 = zext i8 %1 to i16
  %4 = shl nuw i16 %3, 8
  %5 = xor i16 %4, %0
  br label %6
6:                                                ; preds = %8, %2
  %.08 = phi i16 [ %5, %2 ], [ %12, %8 ]
  %.0 = phi i32 [ 0, %2 ], [ %13, %8 ]
  %7 = icmp samesign ult i32 %.0, 8
  br i1 %7, label %8, label %14
8:                                                ; preds = %6
  %.not = icmp sgt i16 %.08, -1
  %9 = shl i16 %.08, 1
  %10 = xor i16 %9, 4129
  %11 = shl nuw i16 %.08, 1
  %12 = select i1 %.not, i16 %11, i16 %10
  %13 = add nuw nsw i32 %.0, 1
  br label %6, !llvm.loop !13
14:                                               ; preds = %6
  ret i16 %.08
}
define dso_local i32 @main() #2 {
  br label %1
1:                                                ; preds = %3, %0
  %.014 = phi i16 [ 0, %0 ], [ %5, %3 ]
  %.013 = phi i16 [ 0, %0 ], [ %9, %3 ]
  %.012 = phi i32 [ -1, %0 ], [ %7, %3 ]
  %.0 = phi i32 [ 49, %0 ], [ %10, %3 ]
  %2 = icmp samesign ult i32 %.0, 58
  br i1 %2, label %3, label %11
3:                                                ; preds = %1
  %4 = trunc nuw i32 %.0 to i8
  %5 = call zeroext i16 @crc16(i8 noundef zeroext %4, i16 noundef zeroext %.014)
  %6 = trunc nuw i32 %.0 to i8
  %7 = call i32 @crc32(i32 noundef %.012, i8 noundef zeroext %6)
  %8 = trunc nuw i32 %.0 to i8
  %9 = call zeroext i16 @xmodem(i16 noundef zeroext %.013, i8 noundef zeroext %8)
  %10 = add nuw nsw i32 %.0, 1
  br label %1, !llvm.loop !14
11:                                               ; preds = %1
  %12 = zext i16 %.014 to i32
  %13 = xor i32 %.012, -1
  %14 = zext i16 %.013 to i32
  %15 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %12, i32 noundef %13, i32 noundef %14) #4
  ret i32 0
}
declare i32 @printf(ptr noundef, ...) #3
attributes #0 = { noinline nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
!llvm.module.flags = !{!0, !1, !2}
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
!9 = distinct !{!9, !10, !11}
!10 = !{!"llvm.loop.mustprogress"}
!11 = !{!"llvm.loop.unroll.disable"}
!12 = distinct !{!12, !10, !11}
!13 = distinct !{!13, !10, !11}
!14 = distinct !{!14, !10, !11}
