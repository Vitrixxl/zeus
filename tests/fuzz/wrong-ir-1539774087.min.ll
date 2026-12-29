; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-11/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g2 = global [4 x i1] [i1 false, i1 false, i1 false, i1 true]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f1(<2 x i64> %p0, i1 %p1, <2 x i32> %p2, <2 x i32> %p3, i64 %p4) {
entry:
  %v208 = lshr i64 6664983728319950106, 2
  %v211 = sub nsw i64 %v208, 0
  br label %b183

b183:                                             ; preds = %entry
  %v212 = phi i64 [ %v211, %entry ]
  %v221 = and i64 %v212, 3
  %v222 = getelementptr inbounds i1, ptr @g2, i64 %v221
  store i1 %p1, ptr %v222, align 1
  ret i64 0
}

define i32 @main() {
entry:
  %v582 = call i64 @f1(<2 x i64> zeroinitializer, i1 true, <2 x i32> <i32 -2147483648, i32 2147483647>, <2 x i32> <i32 268435456, i32 2147483647>, i64 576460752303423488)
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 0)
  %v1296 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g2, i64 0, i64 2), align 1
  %v1297 = sext i1 %v1296 to i64
  %v1300 = xor i64 0, %v1297
  %v1303 = call i64 @llvm.fshl.i64(i64 %v1300, i64 %v1300, i64 7)
  %v1304 = mul i64 %v1303, 6364136223846793005
  %v1305 = xor i64 %v1304, 0
  %1 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v1305)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; uselistorder directives
uselistorder ptr @printf, { 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
