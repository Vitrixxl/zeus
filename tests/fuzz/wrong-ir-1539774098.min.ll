; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-14/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g2 = global [4 x i1] [i1 false, i1 false, i1 true, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define float @f3(i32 %p0, i8 %p1) {
entry:
  %v521 = sext i8 %p1 to i64
  %v522 = and i64 %v521, 3
  %v523 = getelementptr inbounds i1, ptr @g2, i64 %v522
  %v524 = trunc i32 1 to i1
  store i1 true, ptr %v523, align 1
  ret float 0.000000e+00
}

define i32 @main() {
entry:
  %v697 = call float @f3(i32 1, i8 127)
  %0 = call i32 (ptr, ...) @printf(ptr null, i64 0)
  %v873 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g2, i64 0, i64 3), align 1
  %v874 = sext i1 %v873 to i64
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v874)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; uselistorder directives
uselistorder ptr @printf, { 1, 0 }
