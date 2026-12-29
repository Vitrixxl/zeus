; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-756947-9/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g1 = global [8 x i1] [i1 false, i1 false, i1 true, i1 false, i1 false, i1 true, i1 true, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i64 @f1(i8 %p0) {
entry:
  %v223 = getelementptr inbounds i1, ptr @g1, i64 0
  store i1 true, ptr %v223, align 1
  ret i64 0
}

define i32 @main() {
entry:
  %v346 = call i64 @f1(i8 1)
  %v394 = load i1, ptr @g1, align 1
  %v395 = sext i1 %v394 to i64
  %v398 = xor i64 0, %v395
  %v401 = call i64 @llvm.fshl.i64(i64 %v398, i64 %v398, i64 7)
  %v402 = mul i64 %v401, 6364136223846793005
  %v403 = xor i64 %v402, 0
  %v406 = call i64 @llvm.fshl.i64(i64 %v403, i64 %v403, i64 7)
  %v407 = mul i64 %v406, 6364136223846793005
  %v408 = xor i64 %v407, 0
  %v411 = call i64 @llvm.fshl.i64(i64 %v408, i64 %v408, i64 7)
  %v412 = mul i64 %v411, 6364136223846793005
  %v413 = xor i64 %v412, 0
  %v416 = call i64 @llvm.fshl.i64(i64 %v413, i64 %v413, i64 7)
  %v417 = mul i64 %v416, 6364136223846793005
  %v418 = xor i64 %v417, 0
  %v421 = call i64 @llvm.fshl.i64(i64 %v418, i64 %v418, i64 7)
  %v422 = mul i64 %v421, 6364136223846793005
  %v423 = xor i64 %v422, 0
  %v426 = call i64 @llvm.fshl.i64(i64 %v423, i64 %v423, i64 7)
  %v427 = mul i64 %v426, 6364136223846793005
  %v428 = xor i64 %v427, 0
  %v431 = call i64 @llvm.fshl.i64(i64 %v428, i64 %v428, i64 7)
  %v432 = mul i64 %v431, 6364136223846793005
  %v433 = xor i64 %v432, 0
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v433)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

; uselistorder directives
uselistorder ptr @llvm.fshl.i64, { 6, 5, 4, 3, 2, 1, 0 }

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
