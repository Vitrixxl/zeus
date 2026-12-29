; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-3973000-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f3() {
entry:
  %v411 = urem i32 0, 0
  switch i8 0, label %b414 [
  ]

b414:                                             ; preds = %entry
  ret i32 %v411
}

define i32 @main() {
entry:
  %v628 = call i32 @f3()
  %v629 = zext i32 %v628 to i64
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v629)
  ret i32 0
}

declare i32 @printf(ptr, ...)
