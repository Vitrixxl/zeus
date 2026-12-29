; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-2381375-9/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-2381375-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = external global [32 x i128]

define i32 @f0(i16 %v4) {
entry:
  %v5 = uitofp i16 %v4 to double
  %v6 = fdiv double %v5, 0.000000e+00
  %v9 = fcmp uno double %v5, %v6
  %v11 = select i1 %v9, i64 9223372036854775807, i64 0
  %v17 = and i64 %v11, 31
  %v18 = getelementptr i128, ptr @g1, i64 %v17
  store i128 1, ptr %v18, align 16
  ret i32 0
}
