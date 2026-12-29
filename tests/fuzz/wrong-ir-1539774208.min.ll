; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-19/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g4 = global [8 x i1] [i1 false, i1 true, i1 false, i1 true, i1 true, i1 false, i1 true, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f5(i64 %p0, i1 %p1, i64 %p2) {
entry:
  %v631 = and i64 %p2, 7
  %v632 = getelementptr inbounds i1, ptr @g4, i64 %v631
  store i1 true, ptr %v632, align 1
  ret i32 -2147483648
}

define i32 @main() {
entry:
  %v680 = call i32 @f5(i64 9223372036854775807, i1 false, i64 5504772938896482749)
  %v982 = load i1, ptr getelementptr inbounds ([8 x i1], ptr @g4, i64 0, i64 5), align 1
  %v983 = sext i1 %v982 to i64
  %v986 = xor i64 0, %v983
  %v989 = call i64 @llvm.fshl.i64(i64 %v986, i64 %v986, i64 7)
  %v990 = mul i64 %v989, 6364136223846793005
  %v991 = xor i64 %v990, 0
  %v994 = call i64 @llvm.fshl.i64(i64 %v991, i64 %v991, i64 7)
  %v995 = mul i64 %v994, 6364136223846793005
  %v996 = xor i64 %v995, 0
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v996)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; uselistorder directives
uselistorder ptr @llvm.fshl.i64, { 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
