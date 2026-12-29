; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-10/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = global [8 x i1] [i1 false, i1 false, i1 true, i1 false, i1 false, i1 false, i1 false, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

; Function Attrs: noinline
define i64 @f0() #0 {
entry:
  store i1 true, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 5), align 1
  ret i64 0
}

define i32 @main() {
entry:
  %v159 = call i64 @f0()
  %v224 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 5), align 1
  %v225 = sext i1 %v224 to i64
  %v228 = xor i64 0, %v225
  %v231 = call i64 @llvm.fshl.i64(i64 %v228, i64 0, i64 0)
  %v232 = mul i64 %v231, 1
  %v233 = xor i64 %v232, 0
  %v236 = call i64 @llvm.fshl.i64(i64 %v233, i64 0, i64 0)
  %v237 = mul i64 %v236, 1
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v237)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #1

; uselistorder directives
uselistorder ptr getelementptr inbounds ([8 x i1], ptr @g1, i64 0, i64 5), { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 1, 0 }

attributes #0 = { noinline }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
