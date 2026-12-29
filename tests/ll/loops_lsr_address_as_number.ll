; loops (lsr): a value read as a number was made from a counter and a pointer as if both were numbers: `add i64 %x, ptr %p` (yarpgen 1559933886).
; Only compiled, with --verify by hand: nothing runs it.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define void @test(ptr %0, ptr %1, ptr %2) {
  %4 = alloca i64, align 8
  br label %5

5:                                                ; preds = %30, %3
  store i64 0, ptr poison, align 8
  br label %6

6:                                                ; preds = %24, %5
  %7 = load i64, ptr poison, align 8
  %8 = icmp slt i64 %7, 38
  br i1 %8, label %9, label %30

9:                                                ; preds = %6
  %10 = load i16, ptr poison, align 2
  %11 = sext i16 %10 to i64
  %12 = getelementptr [38 x i8], ptr %1, i64 %11
  %13 = load i64, ptr %4, align 8
  %14 = getelementptr [38 x i8], ptr %12, i64 0, i64 %13
  %15 = load i8, ptr %14, align 1
  %16 = zext i8 %15 to i64
  store i64 %16, ptr %0, align 8, !tbaa !0
  %17 = load i64, ptr %4, align 8
  %18 = getelementptr [38 x i32], ptr %2, i64 %17
  %19 = load i32, ptr %18, align 4, !tbaa !4
  %20 = icmp ne i32 %19, 0
  br i1 %20, label %24, label %21

21:                                               ; preds = %9
  %22 = load i32, ptr null, align 4
  %23 = icmp ne i32 %22, 0
  br label %24

24:                                               ; preds = %21, %9
  %25 = phi i1 [ false, %9 ], [ %23, %21 ]
  %26 = zext i1 %25 to i32
  %27 = sext i32 %26 to i64
  store i64 %27, ptr null, align 8
  %28 = load i64, ptr poison, align 8
  %29 = add i64 %28, 1
  store i64 %29, ptr poison, align 8
  br label %6

30:                                               ; preds = %6
  %31 = load i64, ptr %4, align 8
  %32 = add i64 %31, 1
  store i64 %32, ptr %4, align 8
  br label %5
}

!0 = !{!1, !1, i64 0}
!1 = !{!"long long", !2, i64 0}
!2 = !{!"omnipotent char", !3, i64 0}
!3 = !{!"Simple C/C++ TBAA"}
!4 = !{!5, !5, i64 0}
!5 = !{!"int", !2, i64 0}
