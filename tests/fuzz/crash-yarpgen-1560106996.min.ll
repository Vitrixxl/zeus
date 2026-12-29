; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-2381375-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@seed = global i64 0, align 8

define dso_local void @test(i64 noundef %0, i8 %1, i32 %2, i16 %3, i16 %4, i1 %5, i8 %6, i8 %7, i16 %8, i8 %9, i1 %10, i32 %11, i8 %12, i32 %13, i32 %14, i64 %15, i32 %16, i32 %17) {
._crit_edge529:
  br label %21

.preheader517.1:                                  ; preds = %21, %.preheader517.1
  %indvars.iv.1 = phi i64 [ %indvars.iv.next.1, %.preheader517.1 ], [ 0, %21 ]
  %18 = phi i8 [ %19, %.preheader517.1 ], [ %23, %21 ]
  %19 = sub i8 0, %18
  %indvars.iv.next.1 = add nsw i64 %indvars.iv.1, 1
  %20 = icmp ult i64 %indvars.iv.1, 22
  br i1 %20, label %.preheader517.1, label %.preheader517.2

.preheader517.2:                                  ; preds = %.preheader517.1
  store i8 %18, ptr null, align 1
  ret void

21:                                               ; preds = %21, %._crit_edge529
  %indvars.iv = phi i64 [ 0, %._crit_edge529 ], [ %indvars.iv.next, %21 ]
  %22 = phi i8 [ 0, %._crit_edge529 ], [ %23, %21 ]
  %23 = sub i8 0, %22
  %indvars.iv.next = add i64 %indvars.iv, 1
  %24 = icmp ult i64 %indvars.iv, 22
  br i1 %24, label %21, label %.preheader517.1
}

!llvm.ident = !{!0}

!0 = !{!"clang version 23.1.7"}
