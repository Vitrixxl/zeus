; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-8/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

define void @test() {
.preheader192:
  br label %.preheader182

.preheader182:                                    ; preds = %.preheader, %.preheader192
  %indvars.iv262 = phi i64 [ 0, %.preheader192 ], [ %indvars.iv.next263, %.preheader ]
  %0 = getelementptr [126 x i8], ptr null, i64 %indvars.iv262
  br label %1

.preheader:                                       ; preds = %1
  %indvars.iv.next263 = add i64 %indvars.iv262, 1
  br label %.preheader182

1:                                                ; preds = %1, %.preheader182
  %.0156208 = phi i64 [ 0, %.preheader182 ], [ %3, %1 ]
  %2 = getelementptr [2 x i8], ptr %0, i64 %.0156208
  store i16 1, ptr %2, align 2
  %3 = add i64 %.0156208, 1
  %exitcond254.not = icmp eq i64 %.0156208, 63
  br i1 %exitcond254.not, label %.preheader, label %1
}
