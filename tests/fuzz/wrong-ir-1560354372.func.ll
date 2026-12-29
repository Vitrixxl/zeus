; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-358802-10/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-358802-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g3 = external global [16 x float]

define i128 @f1(i16 %v87) {
entry:
  %v88 = uitofp i16 %v87 to float
  %v89 = fdiv float 0.000000e+00, %v88
  %v106 = fcmp uno float %v89, %v88
  %v107 = select i1 %v106, float 1.000000e+00, float 0.000000e+00
  store float %v107, ptr getelementptr inbounds ([16 x float], ptr @g3, i64 0, i64 15), align 4
  ret i128 0
}
