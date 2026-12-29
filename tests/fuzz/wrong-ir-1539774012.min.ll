; ModuleID = '<bc file>'
source_filename = "/home/vitrix/.cache/zeus-fuzz/target/bench/fuzz/reduce-66845-8/best.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@g0 = global [4 x i64] [i64 -1, i64 -1, i64 2, i64 3]
@g1 = global [4 x i1] [i1 false, i1 true, i1 false, i1 false]
@fmt = constant [6 x i8] c"%llx\0A\00"

define i32 @f2(i64 %p0, i32 %p1, i16 %p2, i64 %p3, i32 %p4, i64 %p5, i64 %p6) {
entry:
  %v241 = trunc i32 %p1 to i1
  br label %b244

b244:                                             ; preds = %entry
  br label %b292

b292:                                             ; preds = %b244
  br label %b322

b322:                                             ; preds = %b292
  %v364 = load i64, ptr getelementptr inbounds ([4 x i64], ptr @g0, i64 0, i64 2), align 8
  %v382 = and i64 %v364, 3
  %v383 = getelementptr inbounds i1, ptr @g1, i64 %v382
  store i1 %v241, ptr %v383, align 1
  ret i32 0
}

define i32 @main() {
entry:
  %v570 = call i32 @f2(i64 9223372036854775807, i32 2147483647, i16 3, i64 2, i32 2147483647, i64 9223372036854775807, i64 -1)
  %v609 = load i1, ptr getelementptr inbounds ([4 x i1], ptr @g1, i64 0, i64 2), align 1
  %v610 = sext i1 %v609 to i64
  %v613 = xor i64 0, %v610
  %v616 = call i64 @llvm.fshl.i64(i64 %v613, i64 %v613, i64 7)
  %v617 = mul i64 %v616, 6364136223846793005
  %v618 = xor i64 %v617, 0
  %0 = call i32 (ptr, ...) @printf(ptr @fmt, i64 %v618)
  ret i32 0
}

declare i32 @printf(ptr, ...)

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #0

attributes #0 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
