; ModuleID = '/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-12/best.ll'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-12/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = external global [4 x i32]

define double @f2(i128 %p0, i1 %p1, i64 %p2, i128 %p4) {
entry:
  %v300 = trunc i128 %p4 to i32
  %v302 = urem i32 %v300, -1
  store i32 %v302, ptr @g1, align 4
  ret double 0.000000e+00
}
