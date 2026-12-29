; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-16/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g4 = global [16 x i1] [i1 false, i1 true, i1 true, i1 true, i1 false, i1 false, i1 false, i1 true, i1 true, i1 true, i1 false, i1 true, i1 false, i1 false, i1 false, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f0(i128 %p0, i32 %p1, <4 x i32> %p2, i128 %p3, <8 x i32> %p4, i32 %p5) {
entry:
  %v10 = trunc i128 %p0 to i1
  store i1 %v10, ptr getelementptr inbounds ([16 x i1], ptr @g4, i64 0, i64 11), align 1
  ret i64 0
}

define i32 @main() {
entry:
  %v140 = call i64 @f0(i128 1, i32 -2147483648, <4 x i32> <i32 1073741824, i32 -1, i32 1, i32 -2147483648>, i128 2, <8 x i32> <i32 -2147483648, i32 256, i32 268435456, i32 1, i32 -361898309, i32 -2147483648, i32 2147483647, i32 0>, i32 2147483647)
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 0)
  %v975 = load i1, ptr getelementptr inbounds ([16 x i1], ptr @g4, i64 0, i64 11), align 1
  %v976 = sext i1 %v975 to i64
  %v979 = xor i64 0, %v976
  %v982 = call i64 @llvm.fshl.i64(i64 %v979, i64 %v979, i64 7)
  %v983 = mul i64 %v982, 6364136223846793005
  %v984 = xor i64 %v983, 0
  %v987 = call i64 @llvm.fshl.i64(i64 %v984, i64 %v984, i64 7)
  %v988 = mul i64 %v987, 6364136223846793005
  %v989 = xor i64 %v988, 0
  %v992 = call i64 @llvm.fshl.i64(i64 %v989, i64 %v989, i64 7)
  %v993 = mul i64 %v992, 6364136223846793005
  %v994 = xor i64 %v993, 0
  %v997 = call i64 @llvm.fshl.i64(i64 %v994, i64 %v994, i64 7)
  %v998 = mul i64 %v997, 6364136223846793005
  %v999 = xor i64 %v998, 0
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v999)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; uselistorder directives
uselistorder ptr @printf, { 1, 0 }
uselistorder ptr @llvm.fshl.i64, { 3, 2, 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
