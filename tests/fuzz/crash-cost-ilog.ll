; nest/cost.rs:201: the cost of an extension is asked with a result narrower than its operand (tb / fb = 0).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@seed = global i64 0, align 8
define dso_local void @test(i16 zeroext %0, i16 %1, i64 %2, i64 %3, i8 %4, i32 %5, i32 %6, ptr %7, ptr %8, ptr %9, ptr %10, ptr %11, ptr %12, ptr %13, ptr %14, ptr %15, ptr %16) {
.preheader81:
  br label %17
.preheader:                                       ; preds = %17
  store i32 %23, ptr null, align 4
  ret void
17:                                               ; preds = %17, %.preheader81
  %indvars.iv = phi i64 [ 0, %.preheader81 ], [ %indvars.iv.next, %17 ]
  %18 = phi i32 [ 0, %.preheader81 ], [ %23, %17 ]
  %gep = getelementptr [480 x i8], ptr null, i64 %indvars.iv
  %19 = load i64, ptr %gep, align 8
  %20 = add i64 %19, 1
  %21 = trunc i64 %20 to i32
  %22 = and i32 %21, 1
  %23 = sub i32 %18, %22
  %indvars.iv.next = add i64 %indvars.iv, 1
  %exitcond99.not = icmp eq i64 %indvars.iv, 60
  br i1 %exitcond99.not, label %.preheader, label %17
}
